--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║  RDE Placeable Items — client/client.lua  v1.0.0-alpha            ║
    ║  ✅ Clientside entities (non-networked)                      ║
    ║  ✅ Proximity-based loading (2s loop)                       ║
    ║  ✅ Gaze-detection 3D text (100ms raycast)                  ║
    ║  ✅ ox_target pickup + admin options                        ║
    ║  ✅ Wall-mode placement toggle                              ║
    ║  ✅ Admin CRUD menu with teleport                           ║
    ╚══════════════════════════════════════════════════════════════╝
]]

local Config = require 'config'

-- ─────────────────────────────────────────────────────────────
-- STATE
-- ─────────────────────────────────────────────────────────────
local State = {
    player            = { identifier = nil, isAdmin = false },
    items             = {},
    entities          = {},
    zones             = {},
    entityToId        = {},
    placing           = false,
    placingData       = nil,
    placingWeaponHash = nil,   -- hash of weapon being placed (stays in inventory until confirm)
    placingWeaponAmmo = nil,   -- ammo count at placement start
    placingWeaponTint = nil,   -- tint index at placement start (game state, not metadata)
    gazedId           = nil,
    gazedLabel        = nil,
    ready             = false,
}

-- ─────────────────────────────────────────────────────────────
-- LOGGING
-- ─────────────────────────────────────────────────────────────
local function Log(msg, level)
    if not Config.Debug and level ~= 'ERROR' then return end
    local prefix = level == 'ERROR' and '^1' or level == 'WARN' and '^3' or '^2'
    print(('%s[RDE PlaceItems]^7 %s'):format(prefix, msg))
end

-- ─────────────────────────────────────────────────────────────
-- MODEL LOADING
-- ─────────────────────────────────────────────────────────────
local function LoadModel(model)
    local hash = type(model) == 'string' and joaat(model) or model
    if not IsModelValid(hash) then
        Log(('Invalid model: %s'):format(tostring(model)), 'WARN')
        return false
    end
    if HasModelLoaded(hash) then return true end
    RequestModel(hash)
    local timeout = GetGameTimer() + 10000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(10) end
    return HasModelLoaded(hash)
end

local function UnloadModel(model)
    local hash = type(model) == 'string' and joaat(model) or model
    if HasModelLoaded(hash) then SetModelAsNoLongerNeeded(hash) end
end

-- ─────────────────────────────────────────────────────────────
-- DIRECTION HELPER (for gaze raycast)
-- ─────────────────────────────────────────────────────────────
local function RotationToDirection(rot)
    local z   = math.rad(rot.z)
    local x   = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

-- ─────────────────────────────────────────────────────────────
-- 3D TEXT DRAW (called per-frame inside gaze thread)
-- ─────────────────────────────────────────────────────────────
local function Draw3DText(coords, text)
    local onScreen, sx, sy = World3dToScreen2d(coords.x, coords.y, coords.z + 0.15)
    if not onScreen then return end
    local camPos = GetGameplayCamCoord()
    local dist   = #(camPos - coords)
    if dist > Config.GazeDistance then return end
    local scale = math.max(0.25, math.min(0.55, 1.5 / (dist + 0.1)))
    SetTextScale(scale, scale)
    SetTextFont(4)
    SetTextColour(255, 255, 255, 230)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end

-- ─────────────────────────────────────────────────────────────
-- OX_TARGET ZONE MANAGEMENT
-- ─────────────────────────────────────────────────────────────
local function BuildTargetOptions(id, item)
    local options = {}

    -- Pickup option — owner or admin only
    local isOwner = item.placedBy == State.player.identifier
    if isOwner or State.player.isAdmin then
        options[#options + 1] = {
            name      = 'rde_pi_pickup_' .. id,
            icon      = 'fa-solid fa-hand',
            iconColor = '#22c55e',
            label     = Config.GetString('pickup_item'),
            distance  = Config.PickupRange,
            onSelect  = function()
                TriggerServerEvent('rde_pi:pickup', id)
            end,
        }
    end

    -- Admin options
    if State.player.isAdmin then
        options[#options + 1] = {
            name      = 'rde_pi_respawn_' .. id,
            icon      = 'fa-solid fa-rotate',
            iconColor = item.permanentRespawn and '#22c55e' or '#f59e0b',
            label     = Config.GetString('admin_toggle_respawn') ..
                        (item.permanentRespawn and ' [ON]' or ' [OFF]'),
            distance  = Config.PickupRange,
            onSelect  = function()
                TriggerServerEvent('rde_pi:toggleRespawn', id)
            end,
        }
        options[#options + 1] = {
            name      = 'rde_pi_delete_' .. id,
            icon      = 'fa-solid fa-trash',
            iconColor = '#ef4444',
            label     = Config.GetString('admin_delete'),
            distance  = Config.PickupRange,
            onSelect  = function()
                local confirm = lib.alertDialog({
                    header  = Config.GetString('admin_delete'),
                    content = ('Delete **%s** permanently?'):format(item.itemLabel),
                    centered = true, cancel = true,
                    labels  = { confirm = 'Yes', cancel = 'Cancel' },
                })
                if confirm == 'confirm' then
                    TriggerServerEvent('rde_pi:adminDelete', id)
                end
            end,
        }
    end

    return options
end

local function CreateZone(id, entity, item)
    if State.zones[id] then
        pcall(function() exports.ox_target:removeZone(State.zones[id]) end)
        State.zones[id] = nil
    end
    if not DoesEntityExist(entity) then return end

    local coords = GetEntityCoords(entity)
    -- Sphere radius is intentionally tiny (0.3m, entity-tight) to prevent zone
    -- overlap when multiple weapons hang close together. The per-option `distance`
    -- (Config.PickupRange) controls when the label becomes visible.
    local ok, zoneId = pcall(function()
        return exports.ox_target:addSphereZone({
            coords  = coords,
            radius  = 0.3,
            debug   = Config.Debug,
            options = BuildTargetOptions(id, item),
        })
    end)
    if ok and zoneId then
        State.zones[id] = zoneId
    end
end

local function RemoveZone(id)
    if not State.zones[id] then return end
    pcall(function() exports.ox_target:removeZone(State.zones[id]) end)
    State.zones[id] = nil
end

-- ─────────────────────────────────────────────────────────────
-- ENTITY MANAGEMENT
-- ─────────────────────────────────────────────────────────────
local function SpawnEntity(id, item)
    if State.entities[id] then return end
    local def = Config.PlaceableItems[item.itemName]
    if not def then return end

    if not LoadModel(def.model) then
        Log(('Model load failed: %s for item %s'):format(def.model, id), 'WARN')
        return
    end

    local p   = item.position
    local r   = item.rotation
    local ent

    if def.category == 'weapon' then
        -- Request weapon asset load before creating the object.
        -- After server restart / rejoin the weapon model may not be streamed yet.
        -- GiveWeaponComponentToWeaponObject silently fails on unloaded assets.
        -- Request weapon + component variation assets (31,31 loads attachments + VARMOD textures)
        local weapHash = GetHashKey(item.itemName)
        if not HasWeaponAssetLoaded(weapHash) then
            RequestWeaponAsset(weapHash, 31, 31)
            local timeout = 0
            while not HasWeaponAssetLoaded(weapHash) and timeout < 200 do
                Wait(0)
                timeout = timeout + 1
            end
        end

        ent = CreateWeaponObject(weapHash, 0, p.x, p.y, p.z, true, 1.0)
        Wait(0) Wait(0) Wait(0)

        -- First apply: before any positioning calls (catches some engine states)
        if ent and DoesEntityExist(ent) then
            local meta0 = item.itemMetadata or {}
            if meta0.components then
                for _, cn in ipairs(meta0.components) do
                    pcall(function()
                        local cd = exports.ox_inventory:Items(cn)
                        if cd and cd.client and cd.client.component then
                            for _, ch in ipairs(cd.client.component) do
                                local h = type(ch) == 'string' and GetHashKey(ch) or ch
                                if DoesWeaponTakeWeaponComponent(weapHash, h) then
                                    GiveWeaponComponentToWeaponObject(ent, h)
                                end
                            end
                        end
                    end)
                end
            end
            local t0 = tonumber(meta0.tint)
            if t0 and t0 > 0 then pcall(SetWeaponObjectTintIndex, ent, t0) end
        end
    else
        ent = CreateObject(
            joaat(def.model),
            p.x, p.y, p.z,
            false, false, false
        )
    end

    if not ent or not DoesEntityExist(ent) then
        Log(('Entity create failed: %s'):format(id), 'WARN')
        return
    end

    SetEntityRotation(ent, r.x, r.y, r.z, 2, true)
    local hasCol = item.collision == true
    SetEntityCollision(ent, hasCol, hasCol)
    FreezeEntityPosition(ent, true)
    SetEntityAsMissionEntity(ent, false, true)

    -- Apply weapon components + tint AFTER all positioning calls.
    -- SetEntityRotation / FreezeEntityPosition reset the weapon object visual state,
    -- so components must be applied last to actually render.
    if def.category == 'weapon' and ent and DoesEntityExist(ent) then
        local wHash = GetHashKey(item.itemName)
        local meta   = item.itemMetadata or {}

        local function ApplyWeaponVisuals(targetEnt)
            if not DoesEntityExist(targetEnt) then return end
            if meta.components and type(meta.components) == 'table' then
                for _, compName in ipairs(meta.components) do
                    pcall(function()
                        local compDef = exports.ox_inventory:Items(compName)
                        if compDef and compDef.client and compDef.client.component then
                            for _, compHash in ipairs(compDef.client.component) do
                                local hash = type(compHash) == 'string' and GetHashKey(compHash) or compHash
                                -- Only apply if this component is valid for this specific weapon
                                -- Applying invalid components corrupts the weapon object visual state
                                local canTake = DoesWeaponTakeWeaponComponent(wHash, hash)
                                if canTake then
                                    GiveWeaponComponentToWeaponObject(targetEnt, hash)
                                end
                            end
                        end
                    end)
                end
            end
            local t = tonumber(meta.tint)
            if t and t > 0 then
                pcall(SetWeaponObjectTintIndex, targetEnt, t)
            end
        end

        -- Immediate apply
        ApplyWeaponVisuals(ent)

        -- Deferred re-apply: covers timing on rejoin/restart (slow asset streaming)
        -- Delays: 300ms, 800ms, 2000ms, 4000ms — entity check bails early if despawned
        local deferEnt = ent
        CreateThread(function()
            for _, delay in ipairs({ 300, 800, 2000, 4000 }) do
                Wait(delay)
                ApplyWeaponVisuals(deferEnt)
            end
        end)
    end

    State.entities[id]    = ent
    State.entityToId[ent] = id
    CreateZone(id, ent, item)
    UnloadModel(def.model)
    Log(('Entity spawned: %s (%s)'):format(id, def.model), 'INFO')
end

local function DespawnEntity(id)
    local ent = State.entities[id]
    if ent and DoesEntityExist(ent) then
        RemoveZone(id)
        State.entityToId[ent] = nil
        DeleteEntity(ent)
    end
    State.entities[id] = nil
    if State.gazedId == id then
        State.gazedId    = nil
        State.gazedLabel = nil
    end
    Log(('Entity despawned: %s'):format(id), 'INFO')
end

-- ─────────────────────────────────────────────────────────────
-- PROXIMITY LOADING THREAD
-- Checks every 2s — spawns entities in range, despawns out-of-range
-- ─────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(Config.ProximityCheckRate)
        if not State.ready then goto continue end

        local myPos = GetEntityCoords(cache.ped)
        for id, item in pairs(State.items) do
            local pos  = item.position
            local dist = #(myPos - vector3(pos.x, pos.y, pos.z))
            if dist <= Config.RenderDistance then
                if not State.entities[id] then
                    SpawnEntity(id, item)
                end
            else
                if State.entities[id] then
                    DespawnEntity(id)
                end
            end
        end
        ::continue::
    end
end)

-- ─────────────────────────────────────────────────────────────
-- GAZE DETECTION THREAD (every 100ms)
-- Casts a short ray from camera — checks if we look at a placed item
-- ─────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(Config.GazeCheckRate)
        if not State.ready then goto continue end

        local camPos = GetGameplayCamCoord()
        local camRot = GetGameplayCamRot(2)
        local dir    = RotationToDirection(camRot)
        local endPos = camPos + dir * Config.GazeDistance

        local ray = StartShapeTestRay(
            camPos.x, camPos.y, camPos.z,
            endPos.x, endPos.y, endPos.z,
            6, -- 4 = objects, 6 = objects + water? Actually flag 4 for objects
            cache.ped, 0
        )
        local _, hit, _, _, entity = GetShapeTestResult(ray)

        if hit == 1 and DoesEntityExist(entity) and State.entityToId[entity] then
            local id   = State.entityToId[entity]
            local item = State.items[id]
            if item then
                State.gazedId    = id
                State.gazedLabel = item.itemLabel
            else
                State.gazedId    = nil
                State.gazedLabel = nil
            end
        else
            State.gazedId    = nil
            State.gazedLabel = nil
        end
        ::continue::
    end
end)

-- ─────────────────────────────────────────────────────────────
-- 3D TEXT RENDER THREAD
-- Only runs Wait(0) when actively gazing at an item
-- ─────────────────────────────────────────────────────────────
CreateThread(function()
    while true do
        if not State.gazedId or not State.gazedLabel then
            Wait(200)
        else
            -- Draw label above the entity per frame
            local ent = State.entities[State.gazedId]
            if ent and DoesEntityExist(ent) then
                local coords = GetEntityCoords(ent)
                Draw3DText(coords, Config.GetString('label_wall', State.gazedLabel))
            end
            Wait(0)  -- must run per frame for smooth text draw
        end
    end
end)

-- ─────────────────────────────────────────────────────────────
-- PLACEMENT SYSTEM
-- ─────────────────────────────────────────────────────────────
local function ShowPlacementHUD(isWallMode, validHit, rot)
    local mode   = isWallMode and '🧱 Wall' or '🗺️ Floor'
    local status = validHit   and '✅ Valid' or '❌ No surface'
    lib.showTextUI(
        string.format(
            '[ENTER] Place | [BACKSPACE] Cancel | [W] Wall Mode | [← →] Rotate Z | [↑ ↓] Rotate X | [Scroll] Height | [SHIFT] Fast\n%s | %s | Z: %.0f°',
            status, mode, rot.z
        ),
        {
            position = 'bottom-center',
            icon     = 'crosshairs',
            style    = {
                borderRadius     = '10px',
                backgroundColor  = 'rgba(17,24,39,0.92)',
                color            = 'white',
                padding          = '12px 20px',
                border           = '1.5px solid rgba(139,92,246,0.35)',
                fontSize         = '13px',
            },
        }
    )
end

-- ─────────────────────────────────────────────────────────────
-- MOUSE RAYCAST — exact rde_props pattern + surface normal
-- ─────────────────────────────────────────────────────────────
local function GetMouseRaycast()
    local camRot = GetGameplayCamRot(2)
    local camPos = GetGameplayCamCoord()
    local dir    = RotationToDirection(camRot)
    local far    = vec3(
        camPos.x + dir.x * 20.0,
        camPos.y + dir.y * 20.0,
        camPos.z + dir.z * 20.0
    )
    -- Flag 1 = map geometry (walls, floors, buildings)
    local ray = StartShapeTestRay(
        camPos.x, camPos.y, camPos.z,
        far.x, far.y, far.z,
        1, cache.ped, 0
    )
    -- returns: retval, hit, endCoords, surfaceNormal, entity
    local _, hit, coords, surfaceNormal, _ = GetShapeTestResult(ray)
    if hit == 1 and coords then
        return coords, surfaceNormal, true
    end
    -- Fallback: slightly in front of player at eye height
    local fwd = GetEntityForwardVector(cache.ped)
    local pos = GetEntityCoords(cache.ped)
    return pos + fwd * 2.5 + vec3(0.0, 0.0, 0.6), vec3(0.0, 0.0, 1.0), false
end

-- Converts surface normal to a Z (yaw) angle for wall-facing
local function NormalToYaw(normal)
    return math.deg(math.atan2(normal.x, -normal.y))
end

-- Is the surface a wall? (normal mostly horizontal)
local function IsWallSurface(normal)
    return math.abs(normal.z) < 0.4
end

function StartPlacement(itemName, itemLabel)
    if State.placing then
        lib.notify({ title = '⚠️', description = Config.GetString('already_placing'), type = 'warning' })
        return
    end

    local def = Config.PlaceableItems[itemName]
    if not def then
        lib.notify({ title = Config.GetString('error'), description = Config.GetString('not_placeable'), type = 'error' })
        return
    end

    if not LoadModel(def.model) then
        -- Try joaat-based fallback (weapon hash as model)
        Log(('Model load failed: %s — trying hash fallback'):format(def.model), 'WARN')
        lib.notify({
            title       = '⚠️ Model',
            description = ('Kein Prop für %s (model: %s)'):format(def.label, def.model),
            type        = 'warning',
            duration    = 4000,
        })
        State.placing     = false
        State.placingData = nil
        -- Weapon stays in inventory — give back to ped
        if State.placingWeaponHash then
            SetCurrentPedWeapon(cache.ped, State.placingWeaponHash, true)
            State.placingWeaponHash = nil
        end
        return
    end

    State.placing     = true
    State.placingData = { itemName = itemName, itemLabel = itemLabel, def = def }

    -- Placement state (local to this thread)
    local rotZ        = 0.0
    local rotX        = 0.0
    local heightOff   = 0.0
    local wallMode    = false
    local collision   = false

    -- Preview entity
    -- For weapons: CreateWeaponObject so components + tint render correctly in preview
    local startCoords = GetEntityCoords(cache.ped)
    local previewEnt
    if def.category == 'weapon' then
        -- Ensure model loaded before preview weapon object (same asset-loading fix)
        local prevHash = GetHashKey(itemName)
        if not HasWeaponAssetLoaded(prevHash) then
            RequestWeaponAsset(prevHash, 31, 0)
            local pt = 0
            while not HasWeaponAssetLoaded(prevHash) and pt < 200 do Wait(0) pt = pt + 1 end
        end
        previewEnt = CreateWeaponObject(prevHash, 0, startCoords.x, startCoords.y, startCoords.z, true, 1.0)
        Wait(0) Wait(0) Wait(0)
        if previewEnt and DoesEntityExist(previewEnt) then
            -- Use tint captured from live game state (no need for metadata fetch)
            local previewMeta = {}
            pcall(function()
                local items = exports.ox_inventory:getPlayerItems()
                if items then
                    for _, s in pairs(items) do
                        if s.name == itemName and s.metadata then
                            previewMeta = s.metadata
                            break
                        end
                    end
                end
            end)
            -- Apply components to preview — filter by DoesWeaponTakeWeaponComponent
            local prevWHash = GetHashKey(itemName)
            if previewMeta.components and type(previewMeta.components) == 'table' then
                for _, compName in ipairs(previewMeta.components) do
                    pcall(function()
                        local compDef = exports.ox_inventory:Items(compName)
                        if compDef and compDef.client and compDef.client.component then
                            for _, compHash in ipairs(compDef.client.component) do
                                local hash = type(compHash) == 'string' and GetHashKey(compHash) or compHash
                                if DoesWeaponTakeWeaponComponent(prevWHash, hash) then
                                    GiveWeaponComponentToWeaponObject(previewEnt, hash)
                                end
                            end
                        end
                    end)
                end
            end
            -- Apply tint from live game state (most reliable source)
            local t = State.placingWeaponTint or previewMeta.tint
            if t and tonumber(t) and tonumber(t) > 0 then
                SetWeaponObjectTintIndex(previewEnt, tonumber(t))
            end
        end
    else
        previewEnt = CreateObject(joaat(def.model), startCoords.x, startCoords.y, startCoords.z, false, false, false)
    end
    SetEntityCollision(previewEnt, false, false)
    SetEntityAlpha(previewEnt, 160, false)
    FreezeEntityPosition(previewEnt, true)

    -- ── Placement loop (rde_props style) ─────────────────────
    CreateThread(function()
        while State.placing do
            Wait(0)

            -- Block attack / melee controls (no fist animation)
            DisableControlAction(0, 24,  true)
            DisableControlAction(0, 25,  true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)

            local fast   = IsControlPressed(0, 21)  -- SHIFT
            local rSpeed = fast and 4.0 or 1.5
            local hSpeed = fast and 0.12 or 0.04

            -- W: toggle wall mode
            if IsControlJustPressed(0, 30) then
                wallMode = not wallMode
                if wallMode then
                    -- Snap pitch to wall preset
                    rotX = def.wallRotation and def.wallRotation.x or -90.0
                else
                    rotX = def.floorRotation and def.floorRotation.x or 0.0
                end
                lib.notify({
                    title       = '',
                    description = wallMode and Config.GetString('wall_mode_on') or Config.GetString('wall_mode_off'),
                    type        = 'inform',
                    duration    = 1200,
                })
            end

            -- G: toggle collision
            if IsControlJustPressed(0, 47) then
                collision = not collision
                lib.notify({
                    title       = 'Collision',
                    description = collision and '💥 Enabled' or '👻 Disabled',
                    type        = 'inform',
                    duration    = 1200,
                })
            end

            -- Arrow keys: rotate Z (← →) and X (↑ ↓)
            if IsControlPressed(0, 174) then rotZ = rotZ - rSpeed end
            if IsControlPressed(0, 175) then rotZ = rotZ + rSpeed end
            if IsControlPressed(0, 172) then rotX = rotX + rSpeed end
            if IsControlPressed(0, 173) then rotX = rotX - rSpeed end

            -- Scroll: height offset
            if IsDisabledControlPressed(0, 15) then heightOff = heightOff + hSpeed end
            if IsDisabledControlPressed(0, 14) then heightOff = heightOff - hSpeed end

            -- Raycast: get target position + surface normal
            local hitPos, surfNormal, validHit = GetMouseRaycast()

            -- Detect surface type from normal
            local surfIsWall  = validHit and IsWallSurface(surfNormal)
            local surfIsFloor = validHit and not surfIsWall

            -- Auto-snap to wall mode when looking at a wall (regardless of W toggle)
            -- W key still works as manual override
            local useWallMode = wallMode or surfIsWall

            -- Surface offset: push entity away from surface so it sits ON it
            local surfOffset
            if surfIsWall then
                surfOffset = def.wallOffset or 0.06
            else
                surfOffset = 0.02  -- tiny floor lift
            end

            -- Build final position
            local finalPos
            if validHit then
                finalPos = vec3(
                    hitPos.x + surfNormal.x * surfOffset,
                    hitPos.y + surfNormal.y * surfOffset,
                    hitPos.z + surfNormal.z * surfOffset + heightOff
                )
            else
                local fwd = GetEntityForwardVector(cache.ped)
                local pos = GetEntityCoords(cache.ped)
                finalPos  = pos + fwd * 2.5 + vec3(0.0, 0.0, heightOff + 0.6)
            end

            -- Build final rotation
            local finalRot
            if useWallMode and validHit then
                -- Auto-align yaw to face out of wall + apply wall pitch from config
                local wallYaw = NormalToYaw(surfNormal)
                finalRot = vec3(rotX, 0.0, wallYaw + rotZ)
            else
                finalRot = vec3(rotX, 0.0, rotZ)
            end

            -- Apply to preview
            SetEntityCoordsNoOffset(previewEnt, finalPos.x, finalPos.y, finalPos.z, false, false, false)
            SetEntityRotation(previewEnt, finalRot.x, finalRot.y, finalRot.z, 2, true)

            -- Dynamic HUD showing surface info
            local modeStr = surfIsWall and '🧱 Wall' or '🗺️ Floor'
            local statusStr = validHit and '✅' or '❌ No surface'
            lib.showTextUI(
                string.format(
                    '[LMB / ENTER] Place  [BACKSPACE] Cancel  [W] Wall Mode  [G] Collision\n[← →] Rotate  [↑ ↓] Tilt  [Scroll] Height  [SHIFT] Fast\n%s  %s  Z: %.0f°  X: %.0f°',
                    statusStr, modeStr, rotZ, rotX
                ),
                {
                    position = 'bottom-center',
                    icon     = 'crosshairs',
                    style    = {
                        borderRadius    = '12px',
                        backgroundColor = 'rgba(17,24,39,0.95)',
                        color           = 'white',
                        padding         = '14px 22px',
                        border          = '2px solid rgba(139,92,246,0.35)',
                        fontSize        = '12px',
                    },
                }
            )

            -- ── CONFIRM: Mouse1 OR ENTER ──────────────────────
            local confirmed = IsDisabledControlJustPressed(0, 24)   -- LMB
                           or IsControlJustPressed(0, 191)           -- ENTER fallback
            if confirmed then
                local ep   = GetEntityCoords(previewEnt)
                local ammo = GetAmmoInPedWeapon(cache.ped, joaat(itemName))
                if DoesEntityExist(previewEnt) then DeleteEntity(previewEnt) end
                State.placing     = false
                State.placingData = nil
                lib.hideTextUI()
                TriggerServerEvent('rde_pi:placeWeapon', {
                    itemName  = itemName,
                    position  = { x = ep.x, y = ep.y, z = ep.z },
                    rotation  = { x = finalRot.x, y = finalRot.y, z = finalRot.z },
                    ammo      = ammo,
                    tint      = State.placingWeaponTint,
                    collision = collision,
                })
                break
            end

            -- ── CANCEL: BACKSPACE / ESC ───────────────────────
            if IsControlJustPressed(0, 194) or IsControlJustPressed(0, 200) then
                if DoesEntityExist(previewEnt) then DeleteEntity(previewEnt) end
                State.placing           = false
                State.placingData       = nil
                State.placingWeaponHash = nil
                State.placingWeaponAmmo = nil
                State.placingWeaponTint = nil
                lib.hideTextUI()
                -- Weapon was never removed from inventory or ped — nothing to restore
                lib.notify({ title = '', description = Config.GetString('placement_cancelled'), type = 'inform' })
                break
            end
        end

        -- Safety cleanup
        if DoesEntityExist(previewEnt) then DeleteEntity(previewEnt) end
        State.placing     = false
        State.placingData = nil
        lib.hideTextUI()
        UnloadModel(def and def.model)
    end)
end

-- Restore ammo on ped after pickup (metadata not passed via AddItem due to ox_inventory JS crash)
RegisterNetEvent('rde_pi:restoreAmmo', function(itemName, ammo)
    -- CreateThread required — Wait() directly inside NetEvent blocks Lua thread (RDE Anti-Pattern #2)
    CreateThread(function()
        Wait(500)  -- wait for AddItem to complete on client side first
        local ped  = cache.ped
        local hash = joaat(itemName)
        if HasPedGotWeapon(ped, hash, false) then
            SetPedAmmo(ped, hash, ammo)
        end
    end)
end)

-- Server signals placement failed after Mouse1 confirm
-- Weapon was never removed from inventory — just clear our state
RegisterNetEvent('rde_pi:placeFailed', function(itemName, ammo)
    State.placingWeaponHash = nil
    State.placingWeaponAmmo = nil
    lib.notify({ title = Config.GetString('error'), description = 'Placement failed', type = 'error' })
end)

-- ─────────────────────────────────────────────────────────────
-- ADMIN MENU  (/placedmenu)
-- List all items → teleport / delete / toggle respawn
-- ─────────────────────────────────────────────────────────────
local function OpenAdminMenu()
    if not State.player.isAdmin then
        lib.notify({ title = Config.GetString('error'), description = Config.GetString('no_permission'), type = 'error' })
        return
    end

    local items = lib.callback.await('rde_pi:getAll', false)
    if not items or #items == 0 then
        lib.notify({ title = Config.GetString('admin_panel'), description = Config.GetString('no_items_placed'), type = 'inform' })
        return
    end

    -- Sort by itemLabel for clean display
    table.sort(items, function(a, b) return a.itemLabel < b.itemLabel end)

    local options = {}
    for _, item in ipairs(items) do
        local respawnTag = item.permanentRespawn and ' ♻️' or ''
        options[#options + 1] = {
            title       = item.itemLabel .. respawnTag,
            description = string.format('ID: %s | Owner: %s', item.id, item.placedBy),
            icon        = item.permanentRespawn and 'rotate' or 'location-dot',
            iconColor   = item.permanentRespawn and '#22c55e' or '#8b5cf6',
            onSelect    = function()
                lib.registerContext({
                    id      = 'rde_pi_item_' .. item.id,
                    title   = item.itemLabel,
                    options = {
                        {
                            title     = Config.GetString('admin_teleport'),
                            icon      = 'location-dot',
                            iconColor = '#3b82f6',
                            onSelect  = function()
                                local p = item.position
                                SetEntityCoords(cache.ped, p.x, p.y, p.z + 1.0, false, false, false, false)
                            end,
                        },
                        {
                            title     = Config.GetString('admin_toggle_respawn') ..
                                        (item.permanentRespawn and ' [ON]' or ' [OFF]'),
                            icon      = 'rotate',
                            iconColor = item.permanentRespawn and '#22c55e' or '#f59e0b',
                            onSelect  = function()
                                TriggerServerEvent('rde_pi:toggleRespawn', item.id)
                            end,
                        },
                        {
                            title     = Config.GetString('admin_delete'),
                            icon      = 'trash',
                            iconColor = '#ef4444',
                            onSelect  = function()
                                local confirm = lib.alertDialog({
                                    header   = Config.GetString('admin_delete'),
                                    content  = ('Delete **%s**?'):format(item.itemLabel),
                                    centered = true,
                                    cancel   = true,
                                    labels   = { confirm = 'Delete', cancel = 'Cancel' },
                                })
                                if confirm == 'confirm' then
                                    TriggerServerEvent('rde_pi:adminDelete', item.id)
                                end
                            end,
                        },
                    },
                })
                lib.showContext('rde_pi_item_' .. item.id)
            end,
        }
    end

    lib.registerContext({
        id      = 'rde_pi_admin_menu',
        title   = Config.GetString('admin_panel'),
        options = options,
    })
    lib.showContext('rde_pi_admin_menu')
end

RegisterCommand('placedmenu', function() OpenAdminMenu() end, false)
RegisterCommand('piamenu',    function() OpenAdminMenu() end, false)

-- ─────────────────────────────────────────────────────────────
-- NETWORK EVENTS
-- ─────────────────────────────────────────────────────────────

-- Initial load
RegisterNetEvent('rde_pi:setPlayer', function(data)
    State.player.identifier = data.identifier
    State.player.isAdmin    = data.isAdmin
end)

RegisterNetEvent('rde_pi:loadAll', function(allItems)
    for id, item in pairs(allItems or {}) do
        State.items[id] = item
    end
    -- Delay State.ready until the world is fully loaded.
    -- Weapon objects created during the black-screen / fade-in phase don't
    -- properly accept GiveWeaponComponentToWeaponObject calls visually.
    CreateThread(function()
        -- Wait for screen to finish fading in (world streaming complete)
        local waited = 0
        while not IsScreenFadedIn() and waited < 300 do
            Wait(100)
            waited = waited + 1
        end
        -- Extra buffer: asset streaming continues briefly after fade-in
        Wait(1500)
        State.ready = true
        Log(('World ready — activating %d items'):format(table.count and table.count(State.items) or 0), 'INFO')
    end)
end)

-- Statebag: item placed or updated
RegisterNetEvent('rde_pi:statebagUpdate', function(id, data)
    State.items[id] = data
    -- Proximity loop will handle actual spawning on next tick
    -- But if already spawned → update (e.g. permanentRespawn flag changed)
    if State.entities[id] then
        local ent = State.entities[id]
        if DoesEntityExist(ent) then
            -- CreateThread required — Wait() directly inside NetEvent blocks Lua thread
            CreateThread(function()
                RemoveZone(id)
                Wait(50)
                CreateZone(id, ent, data)
            end)
        end
    end
    Log(('State updated: %s'):format(id), 'INFO')
end)

-- Statebag: item removed
RegisterNetEvent('rde_pi:statebagDelete', function(id)
    State.items[id] = nil
    DespawnEntity(id)
end)

-- StateBag change handler (backup path)
AddStateBagChangeHandler(Config.StatebagPrefix, nil, function(bagName, key, value)
    if not value then return end
    local id = key:gsub(Config.StatebagPrefix, '')
    if value._deleted then
        State.items[id] = nil
        DespawnEntity(id)
    else
        State.items[id] = value
        -- Proximity loop handles spawn
    end
end)

-- ─────────────────────────────────────────────────────────────
-- KEYBIND — F3 while weapon equipped
-- ox_inventory bypasses client.export for weapons internally.
-- Workaround: player equips weapon → presses F3 → server removes
-- it from inventory → placement starts.
-- ─────────────────────────────────────────────────────────────
lib.addKeybind({
    name        = 'rde_pi_mount_weapon',
    description = 'Waffe / Item an Wand montieren / platzieren',
    defaultKey  = 'F3',
    onPressed   = function()
        if State.placing then return end

        local ped        = cache.ped
        local weaponHash = GetSelectedPedWeapon(ped)

        if weaponHash == joaat('weapon_unarmed') then
            lib.notify({
                title       = '',
                description = 'Keine Waffe ausgerüstet',
                type        = 'error',
                duration    = 2000,
            })
            return
        end

        -- Reverse-lookup itemName from weapon hash
        local itemName = nil
        for name in pairs(Config.PlaceableItems) do
            if joaat(name) == weaponHash then
                itemName = name
                break
            end
        end

        if not itemName then
            lib.notify({
                title       = Config.GetString('error'),
                description = Config.GetString('not_placeable'),
                type        = 'error',
                duration    = 2500,
            })
            return
        end

        -- Read current ammo from game state (more accurate than stored metadata)
        local def  = Config.PlaceableItems[itemName]
        local ammo = GetAmmoInPedWeapon(cache.ped, weaponHash)
        local tint = GetPedWeaponTintIndex(cache.ped, weaponHash)

        -- CRITICAL: Never call SetCurrentPedWeapon or RemoveWeaponFromPed here.
        -- ox_inventory's weapon monitor (200ms loop) detects any weapon state change
        -- and calls Weapon.Disarm → TriggerServerEvent('ox_inventory:updateWeapon')
        -- which triggers a slot sync that crashes the JS frontend.
        -- Solution: keep weapon equipped, block attack controls in placement loop.
        -- When Mouse1 confirms, server RemoveItem handles ox_inventory disarm naturally.
        State.placingWeaponHash = weaponHash
        State.placingWeaponAmmo = ammo
        State.placingWeaponTint = tint

        -- Start placement — weapon stays equipped but controls blocked in loop
        StartPlacement(itemName, def.label)
    end,
})

-- ─────────────────────────────────────────────────────────────
-- INIT
-- ─────────────────────────────────────────────────────────────
CreateThread(function()
    while not NetworkIsPlayerActive(PlayerId()) do Wait(500) end
    Wait(2000)
    TriggerServerEvent('rde_pi:init')
end)

print('^2[RDE | PlaceItems]^7 Client v1.0.0-alpha loaded ✅')
