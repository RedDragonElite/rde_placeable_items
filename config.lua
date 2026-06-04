--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║  RDE Placeable Items — config.lua  v1.0.0-alpha                   ║
    ║  Keys UPPERCASE — match ox_inventory weapon item names      ║
    ╚══════════════════════════════════════════════════════════════╝
]]

local Config = {}

-- ============================================================
-- 🐛 DEBUG
-- ============================================================
Config.Debug = false

-- ============================================================
-- 🔐 ADMIN
-- ============================================================
Config.AllowAcePermissions = true
Config.AdminGroups = {
    ['admin']      = true,
    ['superadmin'] = true,
    ['moderator']  = true,
    ['owner']      = true,
}

-- ============================================================
-- 🗄️ DATABASE
-- ============================================================
Config.DatabaseTable  = 'rde_placeable_items'
Config.StatebagPrefix = 'rde_pi_'

-- ============================================================
-- 🎯 GAMEPLAY
-- ============================================================
Config.RenderDistance       = 150.0
Config.ProximityCheckRate   = 2000
Config.PickupRange          = 2.5
Config.GazeDistance         = 4.0
Config.GazeCheckRate        = 100
Config.PlacementCooldown    = 2000
Config.DefaultRespawnDelay  = 60000

-- ============================================================
-- 📍 LIMITS
-- ============================================================
Config.MaxPerPlayer = 50
Config.AdminLimit   = 500

-- ============================================================
-- 🎨 COLORS
-- ============================================================
Config.HexColors = {
    primary = '#8b5cf6',
    success = '#22c55e',
    error   = '#ef4444',
    warning = '#f59e0b',
    info    = '#3b82f6',
    admin   = '#fbbf24',
}

-- ============================================================
-- 🔫 PLACEABLE ITEMS REGISTRY
-- ============================================================
-- Keys are UPPERCASE to match ox_inventory item names exactly.
-- model = GTA prop model name (w_pi_pistol etc.)
-- category: 'weapon' shows Equip / Place menu; 'item'/'prop' goes straight to placement
-- isWallAllowed: true = W key activates wall mode during placement
-- wallRotation / floorRotation: default rotation snapped when toggling mode
-- wallOffset: meters the entity is pushed away from the wall surface
-- ============================================================
Config.PlaceableItems = {

    -- ── PISTOLS ──────────────────────────────────────────────
    ['WEAPON_PISTOL'] = {
        label = 'Pistol', model = 'w_pi_pistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_PISTOL_MK2'] = {
        label = 'Pistol Mk II', model = 'w_pi_pistolmk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_COMBATPISTOL'] = {
        label = 'Combat Pistol', model = 'w_pi_combatpistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_APPISTOL'] = {
        label = 'AP Pistol', model = 'w_pi_appistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_PISTOL50'] = {
        label = 'Pistol .50', model = 'w_pi_pistol50', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_SNSPISTOL'] = {
        label = 'SNS Pistol', model = 'w_pi_snspistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_SNSPISTOL_MK2'] = {
        label = 'SNS Pistol MK2', model = 'w_pi_snspistolmk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_HEAVYPISTOL'] = {
        label = 'Heavy Pistol', model = 'w_pi_heavypistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_VINTAGEPISTOL'] = {
        label = 'Vintage Pistol', model = 'w_pi_vintagepistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_REVOLVER'] = {
        label = 'Revolver', model = 'w_pi_revolver', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_REVOLVER_MK2'] = {
        label = 'Revolver MK2', model = 'w_pi_revolvermk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_DOUBLEACTION'] = {
        label = 'Double Action Revolver', model = 'w_pi_doubleaction', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_NAVYREVOLVER'] = {
        label = 'Navy Revolver', model = 'w_pi_revolver', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_CERAMICPISTOL'] = {
        label = 'Ceramic Pistol', model = 'w_pi_ceramicpistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_MARKSMANPISTOL'] = {
        label = 'Marksman Pistol', model = 'w_pi_marksmanpistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_FLAREGUN'] = {
        label = 'Flare Gun', model = 'w_pi_flaregun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_GADGETPISTOL'] = {
        label = 'Perico Pistol', model = 'w_pi_vintagepistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_RAYPISTOL'] = {
        label = 'Up-n-Atomizer', model = 'w_pi_heavypistol', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_STUNGUN'] = {
        label = 'Tazer', model = 'w_pi_stungun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_PISTOLXM3'] = {
        label = 'WM 29 Pistol', model = 'w_pi_pistol50', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },

    -- ── SMGs ─────────────────────────────────────────────────
    ['WEAPON_MICROSMG'] = {
        label = 'Micro SMG', model = 'w_sb_microsmg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_SMG'] = {
        label = 'SMG', model = 'w_sb_smg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.07,
    },
    ['WEAPON_SMG_MK2'] = {
        label = 'SMG Mk2', model = 'w_sb_smgmk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.07,
    },
    ['WEAPON_ASSAULTSMG'] = {
        label = 'Assault SMG', model = 'w_sb_assaultsmg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.07,
    },
    ['WEAPON_COMBATPDW'] = {
        label = 'Combat PDW', model = 'w_sb_pdw', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.07,
    },
    ['WEAPON_MINISMG'] = {
        label = 'Mini SMG', model = 'w_sb_minismg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_MACHINEPISTOL'] = {
        label = 'Machine Pistol', model = 'w_sb_minismg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },
    ['WEAPON_RAYCARBINE'] = {
        label = 'Unholy Hellbringer', model = 'w_sb_assaultsmg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.08,
    },
    ['WEAPON_TECPISTOL'] = {
        label = 'Tactical SMG', model = 'w_sb_microsmg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.06,
    },

    -- ── ASSAULT RIFLES ────────────────────────────────────────
    ['WEAPON_ASSAULTRIFLE'] = {
        label = 'Assault Rifle', model = 'w_ar_assaultrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_ASSAULTRIFLE_MK2'] = {
        label = 'Assault Rifle MK2', model = 'w_ar_assaultriflemk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_CARBINERIFLE'] = {
        label = 'Carbine Rifle', model = 'w_ar_carbinerifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_CARBINERIFLE_MK2'] = {
        label = 'Carbine Rifle MK2', model = 'w_ar_carbineriflemk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_ADVANCEDRIFLE'] = {
        label = 'Advanced Rifle', model = 'w_ar_advancedrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.09,
    },
    ['WEAPON_SPECIALCARBINE'] = {
        label = 'Special Carbine', model = 'w_ar_specialcarbine', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_SPECIALCARBINE_MK2'] = {
        label = 'Special Carbine MK2', model = 'w_ar_specialcarbinemk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_BULLPUPRIFLE'] = {
        label = 'Bullpup Rifle', model = 'w_ar_bullpuprifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.09,
    },
    ['WEAPON_BULLPUPRIFLE_MK2'] = {
        label = 'Bullpup Rifle MK2', model = 'w_ar_bullpupriflemk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.09,
    },
    ['WEAPON_MILITARYRIFLE'] = {
        label = 'Military Rifle', model = 'w_ar_militaryrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_HEAVYRIFLE'] = {
        label = 'Heavy Rifle', model = 'w_ar_assaultrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_TACTICALRIFLE'] = {
        label = 'Tactical Rifle', model = 'w_ar_carbinerifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_BATTLERIFLE'] = {
        label = 'Battle Rifle', model = 'w_ar_carbinerifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.11,
    },
    ['WEAPON_COMPACTRIFLE'] = {
        label = 'Compact Rifle', model = 'w_ar_assaultrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.09,
    },

    -- ── SHOTGUNS ──────────────────────────────────────────────
    ['WEAPON_PUMPSHOTGUN'] = {
        label = 'Pump Shotgun', model = 'w_sg_pumpshotgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_PUMPSHOTGUN_MK2'] = {
        label = 'Pump Shotgun MK2', model = 'w_sg_pumpshotgunmk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_SAWNOFFSHOTGUN'] = {
        label = 'Sawn Off Shotgun', model = 'w_sg_sawnoff', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.07,
    },
    ['WEAPON_ASSAULTSHOTGUN'] = {
        label = 'Assault Shotgun', model = 'w_sg_assaultshotgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_BULLPUPSHOTGUN'] = {
        label = 'Bullpup Shotgun', model = 'w_sg_bullpupshotgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.09,
    },
    ['WEAPON_HEAVYSHOTGUN'] = {
        label = 'Heavy Shotgun', model = 'w_sg_heavyshotgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_DBSHOTGUN'] = {
        label = 'Double Barrel Shotgun', model = 'w_sg_doublebarrel', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.09,
    },
    ['WEAPON_MUSKET'] = {
        label = 'Musket', model = 'w_sg_musket', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 90.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_AUTOSHOTGUN'] = {
        label = 'Sweeper Shotgun', model = 'w_sg_autoshotgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_COMBATSHOTGUN'] = {
        label = 'Combat Shotgun', model = 'w_sg_combatshotgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },

    -- ── SNIPER RIFLES ─────────────────────────────────────────
    ['WEAPON_SNIPERRIFLE'] = {
        label = 'Sniper Rifle', model = 'w_sr_sniperrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_HEAVYSNIPER'] = {
        label = 'Heavy Sniper', model = 'w_sr_heavysniper', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.13,
    },
    ['WEAPON_HEAVYSNIPER_MK2'] = {
        label = 'Heavy Sniper MK2', model = 'w_sr_heavysnipermk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.13,
    },
    ['WEAPON_MARKSMANRIFLE'] = {
        label = 'Marksman Rifle', model = 'w_sr_marksmanrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_MARKSMANRIFLE_MK2'] = {
        label = 'Marksman Rifle MK2', model = 'w_sr_marksmanriflemk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_PRECISIONRIFLE'] = {
        label = 'Precision Rifle', model = 'w_sr_sniperrifle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },

    -- ── LMGs ─────────────────────────────────────────────────
    ['WEAPON_MG'] = {
        label = 'Machine Gun', model = 'w_mg_mg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_COMBATMG'] = {
        label = 'Combat MG', model = 'w_mg_combatmg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_COMBATMG_MK2'] = {
        label = 'Combat MG MK2', model = 'w_mg_combatmgmk2', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_GUSENBERG'] = {
        label = 'Gusenberg', model = 'w_mg_gusenberg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_MINIGUN'] = {
        label = 'Minigun', model = 'w_mg_minigun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.18,
    },
    ['WEAPON_RAYMINIGUN'] = {
        label = 'Widowmaker', model = 'w_mg_minigun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.18,
    },

    -- ── HEAVY / LAUNCHERS ─────────────────────────────────────
    ['WEAPON_RPG'] = {
        label = 'RPG', model = 'w_la_rpg', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.14,
    },
    ['WEAPON_GRENADELAUNCHER'] = {
        label = 'Grenade Launcher', model = 'w_la_grenadelauncher', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_HOMINGLAUNCHER'] = {
        label = 'Homing Launcher', model = 'w_la_hominglauncher', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.14,
    },
    ['WEAPON_COMPACTLAUNCHER'] = {
        label = 'Compact Grenade Launcher', model = 'w_la_compactlauncher', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },
    ['WEAPON_RAILGUN'] = {
        label = 'Railgun', model = 'w_la_railgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_RAILGUNXM3'] = {
        label = 'Railgun XM3', model = 'w_la_railgun', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.12,
    },
    ['WEAPON_EMPLAUNCHER'] = {
        label = 'Compact EMP Launcher', model = 'w_la_grenadelauncher', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.1,
    },

    -- ── MELEE ─────────────────────────────────────────────────
    ['WEAPON_KNIFE'] = {
        label = 'Knife', model = 'w_me_knife', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.03,
    },
    ['WEAPON_DAGGER'] = {
        label = 'Dagger', model = 'w_me_dagger', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.03,
    },
    ['WEAPON_SWITCHBLADE'] = {
        label = 'Switchblade', model = 'w_me_switchblade', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.02,
    },
    ['WEAPON_MACHETE'] = {
        label = 'Machete', model = 'w_me_machete', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.03,
    },
    ['WEAPON_HATCHET'] = {
        label = 'Hatchet', model = 'w_me_hatchet', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_BATTLEAXE'] = {
        label = 'Battle Axe', model = 'w_me_battleaxe', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.07,
    },
    ['WEAPON_STONE_HATCHET'] = {
        label = 'Stone Hatchet', model = 'w_me_stonehatchet', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_HAMMER'] = {
        label = 'Hammer', model = 'w_me_hammer', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_BAT'] = {
        label = 'Bat', model = 'w_me_bat', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 90.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_CROWBAR'] = {
        label = 'Crowbar', model = 'w_me_crowbar', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 90.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_NIGHTSTICK'] = {
        label = 'Nightstick', model = 'w_me_nightstick', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 90.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_WRENCH'] = {
        label = 'Wrench', model = 'w_me_wrench', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.05,
    },
    ['WEAPON_POOLCUE'] = {
        label = 'Pool Cue', model = 'w_me_poolcue', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 90.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_GOLFCLUB'] = {
        label = 'Golf Club', model = 'w_me_golfclub', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 90.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },
    ['WEAPON_KNUCKLE'] = {
        label = 'Knuckle Dusters', model = 'w_me_knuckle', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.02,
    },
    ['WEAPON_FLASHLIGHT'] = {
        label = 'Flashlight', model = 'w_me_flashlight', category = 'weapon',
        isWallAllowed = true,
        wallRotation  = vector3(-90.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.04,
    },

    -- ── THROWABLES (floor only) ───────────────────────────────
    ['WEAPON_GRENADE'] = {
        label = 'Grenade', model = 'w_ex_grenade', category = 'weapon',
        isWallAllowed = false,
        wallRotation  = vector3(0.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.0,
    },
    ['WEAPON_STICKYBOMB'] = {
        label = 'Sticky Bomb', model = 'w_ex_stickybomb', category = 'weapon',
        isWallAllowed = false,
        wallRotation  = vector3(0.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.0,
    },
    ['WEAPON_MOLOTOV'] = {
        label = 'Molotov', model = 'w_ex_molotov', category = 'weapon',
        isWallAllowed = false,
        wallRotation  = vector3(0.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.0,
    },

    -- ── MISC ──────────────────────────────────────────────────
    ['WEAPON_PETROLCAN'] = {
        label = 'Jerry Can', model = 'w_am_petrolcan', category = 'item',
        isWallAllowed = false,
        wallRotation  = vector3(0.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.0,
    },
    ['WEAPON_FIREEXTINGUISHER'] = {
        label = 'Fire Extinguisher', model = 'w_am_extinguisher', category = 'item',
        isWallAllowed = true,
        wallRotation  = vector3(0.0, 0.0, 0.0), floorRotation = vector3(0.0, 0.0, 0.0),
        wallOffset = 0.08,
    },

    -- ── CUSTOM / NON-WEAPON PLACEABLE ITEMS ───────────────────
    -- Add your own items below. Set category = 'item', isWallAllowed = false for floor-only.
    -- ['MY_ITEM'] = {
    --     label = 'My Item', model = 'prop_some_model', category = 'item',
    --     isWallAllowed = false, wallRotation = vector3(0,0,0), floorRotation = vector3(0,0,0),
    --     wallOffset = 0.0,
    -- },
}

-- ============================================================
-- 🌍 LOCALES
-- ============================================================
Config.DefaultLanguage = 'en'
Config.Locales = {
    en = {
        place_item           = '📌 Place Item',
        cancel_placement     = '❌ Cancel',
        item_placed          = '✅ %s placed',
        placement_cancelled  = 'Placement cancelled',
        already_placing      = 'Already placing an item',
        limit_reached        = 'Placement limit reached (%d)',
        not_placeable        = 'This item cannot be placed',
        wall_mode_on         = '🧱 Wall mode enabled',
        wall_mode_off        = '🗺️ Floor mode enabled',
        pickup_item          = '🤲 Pick Up',
        item_picked_up       = '✅ %s picked up',
        equip_weapon         = '🔫 Equip',
        place_weapon         = '📌 Mount / Place',
        label_wall           = '%s',
        admin_panel          = '👑 Placed Items (Admin)',
        admin_teleport       = '📍 Teleport',
        admin_delete         = '🗑️ Delete',
        admin_toggle_respawn = '♻️ Toggle Permanent Respawn',
        admin_deleted        = '✅ Item deleted',
        admin_respawn_on     = '♻️ Permanent respawn ENABLED',
        admin_respawn_off    = '♻️ Permanent respawn DISABLED',
        no_items_placed      = 'No items placed in world',
        no_permission        = 'No permission',
        item_not_found       = 'Item not found',
        error                = '❌ Error',
        too_far              = 'Too far away',
        cooldown             = 'Wait %ds',
    },
    de = {
        place_item           = '📌 Item platzieren',
        cancel_placement     = '❌ Abbrechen',
        item_placed          = '✅ %s platziert',
        placement_cancelled  = 'Platzierung abgebrochen',
        already_placing      = 'Du platzierst bereits ein Item',
        limit_reached        = 'Platzierungslimit erreicht (%d)',
        not_placeable        = 'Dieses Item kann nicht platziert werden',
        wall_mode_on         = '🧱 Wandmodus aktiviert',
        wall_mode_off        = '🗺️ Bodenmodus aktiviert',
        pickup_item          = '🤲 Aufheben',
        item_picked_up       = '✅ %s aufgehoben',
        equip_weapon         = '🔫 Ausrüsten',
        place_weapon         = '📌 Aufhängen / Platzieren',
        label_wall           = '%s',
        admin_panel          = '👑 Platzierte Items (Admin)',
        admin_teleport       = '📍 Teleportieren',
        admin_delete         = '🗑️ Löschen',
        admin_toggle_respawn = '♻️ Permanenten Respawn umschalten',
        admin_deleted        = '✅ Item gelöscht',
        admin_respawn_on     = '♻️ Permanenter Respawn AKTIV',
        admin_respawn_off    = '♻️ Permanenter Respawn DEAKTIVIERT',
        no_items_placed      = 'Keine Items in der Welt platziert',
        no_permission        = 'Keine Berechtigung',
        item_not_found       = 'Item nicht gefunden',
        error                = '❌ Fehler',
        too_far              = 'Zu weit entfernt',
        cooldown             = 'Warte %ds',
    },
}

function Config.GetString(key, ...)
    local lang = Config.Locales[Config.DefaultLanguage] or Config.Locales['en']
    local str  = lang[key] or key
    if ... then return string.format(str, ...) end
    return str
end

return Config
