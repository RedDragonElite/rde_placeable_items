--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║  RDE Placeable Items — data/items.lua  v1.0.0               ║
    ║  ox_inventory export handlers for every placeable item      ║
    ║                                                             ║
    ║  For weapons: shows context menu (Equip / Place)            ║
    ║  For regular items: directly starts placement               ║
    ╚══════════════════════════════════════════════════════════════╝
]]

-- Runs as client script before client.lua — Config is already loaded.
local Config = require 'config'

-- ─────────────────────────────────────────────────────────────
-- GENERIC HANDLER
-- ─────────────────────────────────────────────────────────────
local function HandleUse(itemName, itemData, slot)
    local def = Config.PlaceableItems[itemName]
    if not def then return end

    if def.category == 'weapon' then
        -- Weapon: show equip vs place choice
        lib.registerContext({
            id      = 'rde_pi_weapon_use_' .. itemName,
            title   = def.label,
            options = {
                {
                    title     = Config.GetString('equip_weapon'),
                    icon      = 'gun',
                    iconColor = '#ef4444',
                    onSelect  = function()
                        -- Equip: give weapon to player ped via useItem confirm
                        exports.ox_inventory:useItem(itemData, function(success)
                            if not success then return end
                            local ped  = cache.ped
                            local hash = GetHashKey(itemName)
                            GiveWeaponToPed(ped, hash, 9999, false, true)
                        end)
                    end,
                },
                {
                    title       = Config.GetString('place_weapon'),
                    description = def.isWallAllowed and '🧱 Wall mode available (press W during placement)' or '🗺️ Floor placement only',
                    icon        = 'thumbtack',
                    iconColor   = '#8b5cf6',
                    onSelect    = function()
                        exports.ox_inventory:useItem(itemData, function(success)
                            if not success then return end
                            -- StartPlacement is defined in client.lua
                            TriggerEvent('rde_pi:startPlacement', itemName, def.label)
                        end)
                    end,
                },
            },
        })
        lib.showContext('rde_pi_weapon_use_' .. itemName)
    else
        -- Non-weapon: directly start placement
        exports.ox_inventory:useItem(itemData, function(success)
            if not success then return end
            TriggerEvent('rde_pi:startPlacement', itemName, def.label)
        end)
    end
end

-- ─────────────────────────────────────────────────────────────
-- LOCAL EVENT BRIDGE (items.lua → client.lua)
-- items.lua and client.lua are separate scripts;
-- we use a local event so StartPlacement is always called
-- in the correct script context.
-- ─────────────────────────────────────────────────────────────
AddEventHandler('rde_pi:startPlacement', function(itemName, itemLabel)
    StartPlacement(itemName, itemLabel)
end)

-- ─────────────────────────────────────────────────────────────
-- EXPORT REGISTRATION
-- One export per placeable item — referenced by ox_inventory items.lua
-- ─────────────────────────────────────────────────────────────
for itemName, def in pairs(Config.PlaceableItems) do
    local capturedName  = itemName
    local capturedLabel = def.label
    exports(('use_%s'):format(itemName), function(itemData, slot)
        HandleUse(capturedName, itemData, slot)
    end)
end

print('^2[RDE | PlaceItems]^7 Item handlers registered for ' .. (function()
    local n = 0
    for _ in pairs(Config.PlaceableItems) do n = n + 1 end
    return n
end)() .. ' items ✅')
