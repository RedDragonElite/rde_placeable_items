--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║  RDE Placeable Items — server/server.lua  v1.0.0-alpha            ║
    ║  ✅ Persistent (survive restart)                            ║
    ║  ✅ Weapon metadata preserved (ammo, skin, components)      ║
    ║  ✅ Permanent-respawn toggle (admin)                        ║
    ║  ✅ GlobalState statebag sync                               ║
    ╚══════════════════════════════════════════════════════════════╝
    FLOW v1.0.0-alpha:
      F3 pressed  → weapon stays in inventory, RemoveWeaponFromPed only
      Mouse1      → rde_pi:placeWeapon fires → server reads metadata,
                    removes from inventory, writes to DB atomically
      BACKSPACE   → rde_pi:cancelReturn → GiveWeaponToPed client-side,
                    no server call needed (weapon still in inventory)
]]

local Config = require 'config'

-- ─────────────────────────────────────────────────────────────
-- STATE
-- ─────────────────────────────────────────────────────────────
local State = {
    items         = {},
    playerItems   = {},
    ready         = false,
    respawnTimers = {},
}

-- ─────────────────────────────────────────────────────────────
-- LOGGING
-- ─────────────────────────────────────────────────────────────
local function Log(msg, level)
    if not Config.Debug and level ~= 'ERROR' then return end
    local prefix = level == 'ERROR' and '^1' or level == 'WARN' and '^3' or '^2'
    print(string.format('%s[RDE PlaceItems]^7 %s', prefix, msg))
end

-- ─────────────────────────────────────────────────────────────
-- HELPERS
-- ─────────────────────────────────────────────────────────────
local function DbBool(v) return (v == true or v == 1) and 1 or 0 end
local function BoolDb(v) return v == 1 or v == '1' or v == true end

local function GenerateId()
    return string.format('pi_%x%x', os.time(), math.random(100000, 999999))
end

local function GetIdentifier(source)
    local player = Ox.GetPlayer(source)
    if not player then return nil end
    if player.stateId  then return player.stateId end
    if player.charId   then return tostring(player.charId) end
    if player.userId   then return tostring(player.userId) end
    return nil
end

local function IsAdmin(source)
    if not source or source == 0 then return true end
    if Config.AllowAcePermissions then
        if IsPlayerAceAllowed(source, 'command') then return true end
        if IsPlayerAceAllowed(source, 'admin')   then return true end
    end
    local player = Ox.GetPlayer(source)
    if not player then return false end
    if player.hasPermission and player.hasPermission('admin') then return true end
    if player.getGroups then
        local groups = player.getGroups()
        if groups then
            for g in pairs(groups) do
                if Config.AdminGroups[g] then return true end
            end
        end
    end
    return false
end
exports('isAdmin', IsAdmin)

local NotifCache = {}
local function Notify(source, title, desc, ntype)
    if source == 0 then return end
    local hash = ('%d:%s:%s'):format(source, title, desc)
    local now  = GetGameTimer()
    if NotifCache[hash] and (now - NotifCache[hash] < 2000) then return end
    NotifCache[hash] = now
    TriggerClientEvent('ox_lib:notify', source, { title = title, description = desc, type = ntype })
end

local PlacementLocks = {}
local function CanPlace(source)
    local now  = GetGameTimer()
    local last = PlacementLocks[source]
    if last and (now - last) < Config.PlacementCooldown then
        return false, math.ceil((Config.PlacementCooldown - (now - last)) / 1000)
    end
    return true, 0
end
local function LockPlacement(source) PlacementLocks[source] = GetGameTimer() end

local function CountPlayerItems(identifier)
    local n = 0
    if State.playerItems[identifier] then
        for _ in pairs(State.playerItems[identifier]) do n = n + 1 end
    end
    return n
end

-- ─────────────────────────────────────────────────────────────
-- STATEBAG SYNC
-- ─────────────────────────────────────────────────────────────
local function UpdateStatebag(id, data)
    if not id then return end
    local key = Config.StatebagPrefix .. id
    if data then
        GlobalState[key] = data
        TriggerClientEvent('rde_pi:statebagUpdate', -1, id, data)
    else
        GlobalState[key] = { _deleted = true }
        TriggerClientEvent('rde_pi:statebagDelete', -1, id)
        SetTimeout(1000, function() GlobalState[key] = nil end)
    end
end

-- ─────────────────────────────────────────────────────────────
-- PERMANENT RESPAWN
-- ─────────────────────────────────────────────────────────────
local function ScheduleRespawn(id)
    if State.respawnTimers[id] then return end
    local item  = State.items[id]
    if not item or not item.permanentRespawn then return end
    local delay = item.respawnDelay or Config.DefaultRespawnDelay
    State.respawnTimers[id] = SetTimeout(delay, function()
        State.respawnTimers[id] = nil
        if State.items[id] then UpdateStatebag(id, State.items[id]) end
    end)
end

-- ─────────────────────────────────────────────────────────────
-- DATABASE
-- ─────────────────────────────────────────────────────────────
local function LoadAll(callback)
    MySQL.query('SELECT * FROM ' .. Config.DatabaseTable, {}, function(rows)
        if not rows then
            State.ready = true
            if callback then callback() end
            return
        end
        local loaded = 0
        for _, row in ipairs(rows) do
            local pos = json.decode(row.position)
            local rot = json.decode(row.rotation)
            if pos and rot then
                local d = {
                    id               = row.id,
                    itemName         = row.item_name,
                    itemLabel        = row.item_label,
                    position         = pos,
                    rotation         = rot,
                    itemMetadata     = row.item_metadata and json.decode(row.item_metadata) or {},
                    collision        = BoolDb(row.collision),
                    placedBy         = row.placed_by,
                    permanentRespawn = BoolDb(row.permanent_respawn),
                    respawnDelay     = row.respawn_delay,
                    createdAt        = row.created_at,
                }
                State.items[row.id] = d
                if not State.playerItems[row.placed_by] then
                    State.playerItems[row.placed_by] = {}
                end
                State.playerItems[row.placed_by][row.id] = true
                UpdateStatebag(row.id, d)
                loaded = loaded + 1
            end
        end
        State.ready = true
        Log(('Loaded %d placed items'):format(loaded), 'INFO')
        if callback then callback() end
    end)
end

local function SetupDatabase()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS ]] .. Config.DatabaseTable .. [[ (
            `id`               VARCHAR(64)  NOT NULL PRIMARY KEY,
            `item_name`        VARCHAR(128) NOT NULL,
            `item_label`       VARCHAR(128) NOT NULL,
            `position`         JSON         NOT NULL,
            `rotation`         JSON         NOT NULL,
            `item_metadata`    JSON         DEFAULT NULL,
            `collision`        TINYINT(1)   DEFAULT 0,
            `placed_by`        VARCHAR(64)  NOT NULL,
            `permanent_respawn` TINYINT(1)  DEFAULT 0,
            `respawn_delay`    INT          DEFAULT 60000,
            `created_at`       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
            INDEX `idx_placed_by` (`placed_by`),
            INDEX `idx_item_name` (`item_name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]], function()
        -- Safe migration for existing tables
        MySQL.query('ALTER TABLE ' .. Config.DatabaseTable .. ' ADD COLUMN IF NOT EXISTS `item_metadata` JSON DEFAULT NULL', {})
        MySQL.query('ALTER TABLE ' .. Config.DatabaseTable .. ' ADD COLUMN IF NOT EXISTS `collision` TINYINT(1) DEFAULT 0', {})
        LoadAll(function()
            for _, pid in ipairs(GetPlayers()) do
                TriggerEvent('rde_pi:init', tonumber(pid))
            end
        end)
    end)
end

-- ─────────────────────────────────────────────────────────────
-- EVENTS
-- ─────────────────────────────────────────────────────────────

RegisterNetEvent('rde_pi:init', function()
    local source = source
    while not State.ready do Wait(100) end
    local identifier = GetIdentifier(source)
    local isAdm      = IsAdmin(source)
    if not identifier then return end
    TriggerClientEvent('rde_pi:setPlayer', source, { identifier = identifier, isAdmin = isAdm })
    TriggerClientEvent('rde_pi:loadAll', source, State.items)
end)

-- ─────────────────────────────────────────────────────────────
-- PLACE WEAPON (new safe flow — weapon removed on confirm)
-- Client sends this when Mouse1 is pressed in placement mode.
-- Weapon is still in player's inventory at this point.
-- ─────────────────────────────────────────────────────────────
RegisterNetEvent('rde_pi:placeWeapon', function(data)
    local source = source
    if not data or not data.itemName or not data.position then return end

    local ok, rem = CanPlace(source)
    if not ok then
        Notify(source, '⏱️', Config.GetString('cooldown', rem), 'warning')
        TriggerClientEvent('rde_pi:placeFailed', source, data.itemName, data.ammo)
        return
    end

    local identifier = GetIdentifier(source)
    if not identifier then return end

    if not Config.PlaceableItems[data.itemName] then
        Notify(source, Config.GetString('error'), Config.GetString('not_placeable'), 'error')
        TriggerClientEvent('rde_pi:placeFailed', source, data.itemName, data.ammo)
        return
    end

    local isAdm = IsAdmin(source)
    local limit = isAdm and Config.AdminLimit or Config.MaxPerPlayer
    if CountPlayerItems(identifier) >= limit then
        Notify(source, Config.GetString('error'), Config.GetString('limit_reached', limit), 'error')
        TriggerClientEvent('rde_pi:placeFailed', source, data.itemName, data.ammo)
        return
    end

    -- ── Read full weapon metadata BEFORE removal ──────────────
    -- GetSlotWithItem is now safe to call: we no longer call SetCurrentPedWeapon
    -- (which triggered ox_inventory's weapon monitor → JS crash).
    -- Weapon is in inventory, player is in placement mode (controls blocked),
    -- ox_inventory's weapon state is stable — no competing operations.
    local itemMeta = {}
    pcall(function()
        local slot = exports.ox_inventory:GetSlotWithItem(source, data.itemName)
        if slot and type(slot) == 'table' and slot.metadata then
            itemMeta = slot.metadata
        end
    end)

    -- Override ammo with current game state (more accurate than stored metadata)
    if data.ammo and data.ammo > 0 then
        itemMeta.ammo = data.ammo
    end
    -- Override tint with current game state (bulletproof — same pattern as ammo)
    if data.tint ~= nil and tonumber(data.tint) then
        itemMeta.tint = tonumber(data.tint)
    end

    Log(('Place: %s meta captured: %s'):format(data.itemName, json.encode(itemMeta)), 'INFO')
    LockPlacement(source)

    -- ── Remove from inventory ──────────────────────────────────
    local removed = exports.ox_inventory:RemoveItem(source, data.itemName, 1)
    if not removed then
        Notify(source, Config.GetString('error'), 'Waffe nicht im Inventar', 'error')
        TriggerClientEvent('rde_pi:placeFailed', source, data.itemName, data.ammo)
        return
    end

    -- ── Write to DB ────────────────────────────────────────────
    local id  = GenerateId()
    local def = Config.PlaceableItems[data.itemName]
    local item = {
        id               = id,
        itemName         = data.itemName,
        itemLabel        = def.label,
        position         = data.position,
        rotation         = data.rotation,
        itemMetadata     = itemMeta,
        collision        = data.collision == true,
        placedBy         = identifier,
        permanentRespawn = false,
        respawnDelay     = Config.DefaultRespawnDelay,
        createdAt        = os.time(),
    }

    local success = MySQL.query.await(
        'INSERT INTO ' .. Config.DatabaseTable ..
        ' (id, item_name, item_label, position, rotation, placed_by, permanent_respawn, respawn_delay, item_metadata, collision)' ..
        ' VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        {
            id, item.itemName, item.itemLabel,
            json.encode(item.position), json.encode(item.rotation),
            identifier, 0, Config.DefaultRespawnDelay,
            next(itemMeta) and json.encode(itemMeta) or nil,
            DbBool(item.collision),
        }
    )

    if success then
        State.items[id] = item
        if not State.playerItems[identifier] then State.playerItems[identifier] = {} end
        State.playerItems[identifier][id] = true
        UpdateStatebag(id, item)
        Notify(source, '✅', Config.GetString('item_placed', item.itemLabel), 'success')
        Log(('Placed: %s | ammo=%s'):format(id, tostring(itemMeta.ammo)), 'INFO')
    else
        -- DB failed — give weapon back with metadata
        exports.ox_inventory:AddItem(source, data.itemName, 1, nil, next(itemMeta) and itemMeta or nil)
        Notify(source, Config.GetString('error'), 'Database error', 'error')
        Log(('DB insert failed for %s'):format(id), 'ERROR')
    end
end)

-- Pickup item
RegisterNetEvent('rde_pi:pickup', function(id)
    local source = source
    local item   = State.items[id]
    if not item then
        Notify(source, Config.GetString('error'), Config.GetString('item_not_found'), 'error')
        return
    end

    local identifier = GetIdentifier(source)
    local isAdm      = IsAdmin(source)
    if item.placedBy ~= identifier and not isAdm then
        Notify(source, Config.GetString('error'), Config.GetString('no_permission'), 'error')
        return
    end

    -- Give item back — add WITHOUT metadata (passing metadata to AddItem crashes JS frontend)
    local ok, slotData = exports.ox_inventory:AddItem(source, item.itemName, 1)
    if not ok then
        Notify(source, Config.GetString('error'), 'Inventar voll', 'error')
        return
    end

    -- Restore full metadata: skin, components, ammo, serial, quality
    local meta = item.itemMetadata
    Log(('Pickup: itemName=%s meta=%s'):format(item.itemName, json.encode(meta or {})), 'INFO')

    if meta and next(meta) then
        -- Get slot from AddItem return value or scan inventory
        local slot = type(slotData) == 'table' and slotData.slot or nil
        Log(('AddItem returned slot=%s slotData type=%s'):format(tostring(slot), type(slotData)), 'INFO')

        SetTimeout(250, function()
            pcall(function()
                -- Fallback: scan inventory for the item if slot wasn't returned
                if not slot then
                    local inv = exports.ox_inventory:GetInventoryItems(source)
                    if inv then
                        for _, s in pairs(inv) do
                            if s.name == item.itemName then
                                slot = s.slot
                                Log(('Slot found via scan: %s'):format(tostring(slot)), 'INFO')
                                break
                            end
                        end
                    end
                end

                if slot then
                    exports.ox_inventory:SetMetadata(source, slot, meta)
                    Log(('SetMetadata OK: slot=%s components=%s tint=%s'):format(
                        tostring(slot),
                        json.encode(meta.components or {}),
                        tostring(meta.tint or 0)
                    ), 'INFO')
                else
                    Log(('SetMetadata FAILED: slot not found for %s'):format(item.itemName), 'ERROR')
                end
            end)
            -- Always restore ammo to ped if weapon gets equipped after pickup
            if meta.ammo and meta.ammo > 0 then
                TriggerClientEvent('rde_pi:restoreAmmo', source, item.itemName, meta.ammo)
            end
        end)
    end

    if item.permanentRespawn then
        UpdateStatebag(id, nil)
        ScheduleRespawn(id)
    else
        MySQL.query.await('DELETE FROM ' .. Config.DatabaseTable .. ' WHERE id = ?', { id })
        State.items[id] = nil
        if State.playerItems[item.placedBy] then
            State.playerItems[item.placedBy][id] = nil
        end
        UpdateStatebag(id, nil)
    end

    Notify(source, '✅', Config.GetString('item_picked_up', item.itemLabel), 'success')
    Log(('Picked up: %s meta=%s'):format(id, json.encode(meta or {})), 'INFO')
end)

-- Admin: delete
RegisterNetEvent('rde_pi:adminDelete', function(id)
    local source = source
    if not IsAdmin(source) then
        Notify(source, Config.GetString('error'), Config.GetString('no_permission'), 'error')
        return
    end
    local item = State.items[id]
    if not item then return end
    if State.respawnTimers[id] then State.respawnTimers[id] = nil end
    MySQL.query.await('DELETE FROM ' .. Config.DatabaseTable .. ' WHERE id = ?', { id })
    if State.playerItems[item.placedBy] then State.playerItems[item.placedBy][id] = nil end
    State.items[id] = nil
    UpdateStatebag(id, nil)
    Notify(source, '✅', Config.GetString('admin_deleted'), 'success')
end)

-- Admin: toggle respawn
RegisterNetEvent('rde_pi:toggleRespawn', function(id)
    local source = source
    if not IsAdmin(source) then
        Notify(source, Config.GetString('error'), Config.GetString('no_permission'), 'error')
        return
    end
    local item = State.items[id]
    if not item then return end
    local newVal = not item.permanentRespawn
    MySQL.query.await(
        'UPDATE ' .. Config.DatabaseTable .. ' SET permanent_respawn = ? WHERE id = ?',
        { DbBool(newVal), id }
    )
    item.permanentRespawn = newVal
    State.items[id]       = item
    UpdateStatebag(id, item)
    local msg = newVal and Config.GetString('admin_respawn_on') or Config.GetString('admin_respawn_off')
    Notify(source, '♻️', msg, 'inform')
end)

lib.callback.register('rde_pi:getAll', function(source)
    if not IsAdmin(source) then return {} end
    local list = {}
    for _, item in pairs(State.items) do list[#list + 1] = item end
    return list
end)

-- ─────────────────────────────────────────────────────────────
-- STARTUP / SHUTDOWN
-- ─────────────────────────────────────────────────────────────
AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    local attempts = 0
    while not Ox and attempts < 100 do Wait(100); attempts = attempts + 1 end
    if not Ox then Log('ox_core not found!', 'ERROR'); return end
    math.randomseed(os.time())
    SetupDatabase()
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for key in pairs(GlobalState) do
        if key:find(Config.StatebagPrefix, 1, true) then GlobalState[key] = nil end
    end
end)

-- Cleanup thread
CreateThread(function()
    while true do
        Wait(300000)
        local now    = GetGameTimer()
        local cutoff = now - 600000
        for k, ts in pairs(PlacementLocks) do
            if ts < cutoff then PlacementLocks[k] = nil end
        end
        for k, ts in pairs(NotifCache) do
            if ts < cutoff then NotifCache[k] = nil end
        end
        Log('Cleanup done', 'INFO')
    end
end)

RegisterCommand('placedstats', function(source)
    if source ~= 0 and not IsAdmin(source) then return end
    local total, respawn = 0, 0
    for _, item in pairs(State.items) do
        total = total + 1
        if item.permanentRespawn then respawn = respawn + 1 end
    end
    local msg = ('Total: %d | Permanent-respawn: %d'):format(total, respawn)
    if source > 0 then
        Notify(source, '📊 Stats', msg, 'info')
    else
        print('^2[RDE | PlaceItems]^7 ' .. msg)
    end
end, false)

print('^2[RDE | PlaceItems]^7 Server v1.0.0-alpha loaded ✅')
