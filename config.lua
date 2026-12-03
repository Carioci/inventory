Config = {}

Config.EnableBlur = true -- enable blur screen while inventory is open
Config.OpenInventoryKey = 'I'
Config.OpenHotbarKey = 'TAB'

Config.ChestSaveTime = 30 -- in minutes

Config.DefaultChestMaxWeight = 30
Config.Chests = {

}

Config.Depozite = {
};

Config.DefaultTrunkWeight = 60

Config.Trunks = {
    ["speedo"] = 150,
    ["terbyte"] = 300,
    ["gburrito2"] = 150,
    ["rumpo"] = 150,
    ["youga2"] = 150,

    ["luxor2"] = 100,
    ["luxor"] = 100,
    ["dodo"] = 400,
    ["cuban800"] = 250,
    ["velum"] = 200,

    ['tug'] = 3000,
    ['hellion'] = 100,
    ['squaddie'] = 175,
    ['youga3'] = 300,
    ['manchez2'] = 25,
    ['rumpo3'] = 300,
    ['trophytruck'] = 75,
    ['chiron17'] = 25,

    ['submersible'] = 500,
    ['submersible2'] = 500,
    ['sr650fly'] = 300,
    ['Seashark'] = 25,
    
    ["brickade2"] = 250,
    ["terbyte"] = 400,
    ["oiltanker"] = 300,
}

Config.DefaultGloveboxWeight = 5
Config.Gloveboxes = {
    ["sultanrs"] = 5
}

-- [shopType] => positions can be more than one 
-- items => item = price
Config.Shops = {
    ["Ghiozdane"] = {
        positions = {
            vec3(421.07086181641,-809.66650390625,29.491149902344),
        };
        -- blipId = 0,
        -- blipColor = 0,
        markerId = 25,
        markerColor=  {255,255,255},
        items = {
            ['rucsac2'] = 35000,
            ['rucsac'] = 20000,
        },
    },
      ["Ammu-Nation"] = {
        positions = {
            vector3(-662.180, -934.961, 21.829),
            vector3(810.25, -2157.60, 29.62),
            vector3(1693.44, 3760.16, 34.71),
            vector3(-330.24, 6083.88, 31.45),
            vector3(252.63, -50.00, 69.94),
            vector3(22.56, -1109.89, 29.80),
            vector3(2567.69, 294.38, 108.73),
            vector3(-1117.58, 2698.61, 18.55),
            vector3(842.44, -1033.42, 28.19),
        },
        blipId = 110,
        blipColor = 1,
        markerId = 25,
        markerColor = {255,125,125},
        items = {
            ["scope"] = 50000,
            ["grip"] = 50000,
            ["suppressor"] = 50000,
            ["WEAPON_BAT"] = 100000,
            ["body_armor"] = 50000,
            ["WEAPON_KNUCKLE"] = 100000,
                 ["ammo-pistol"] = 0,
            ["ammo-rifle"] = 0,
            ["ammo-shotgun"] = 0,
        }
    },

    ['BLACK-MARCKET'] = {
        blipId = 110,
        blipColor = 1,
        markerId = 25,
        markerColor = {255,125,125},
        positions = {
            vector3(1664.3228759766,-28.130661010742,182.76962280273),
        },
        items = {
            ['thermal_charge'] = 20000,
            ['thermite_bombN'] = 20000,
            ['laptop_h'] = 25000,
            ['lockpick'] = 20000,
            ['secure_card'] = 550,
            ['folieplastic'] = 550,
            ['acidsulfuric'] = 550,
        }
    },

    ['Sindicat'] = {
        blipId = 110,
        blipColor = 1,
        markerId = 25,
        markerColor = {255,125,125},
        permission = "Sindicat",
        positions = {
            vector3(543.05249023438,-2783.4143066406,6.0984396934509),
        },
        items = {
            ['WEAPON_GOLFCLUB'] = 0,
            ['WEAPON_MARKSMANPISTOL'] = 0,
            ['WEAPON_TACTICALRIFLE'] = 0,
            ['WEAPON_COMBATMG_MK2'] = 0,
            ['ammo-rifle'] = 0,
            ['ammo-pistol'] = 0,
            ["WEAPON_GADGETPISTOL"] = 0,
            ["WEAPON_NAVYREVOLVER"] = 0,
            ["WEAPON_MACHINEPISTOL"] = 0,
            ["WEAPON_DOUBLEACTION"] = 0,
            ["WEAPON_SWITCHBLADE"] = 0,
            ['WEAPON_COMBATMG'] = 0,
            ["body_armor"] = 0,
            ["adrenaline"] = 0,
            ["medkit"] = 0,
        }
    },
    ["Politie"] = {
        positions = {
            vector3(482.59432983398,-995.61120605469,30.689647674561),
        },
        blipColor = 1,
        markerId = 25,
        markerColor = {0,0,255},
        permission = "Politie",
        items = {
            ["WEAPON_STUNGUN"] = 0,
            ["WEAPON_NIGHTSTICK"] = 0,
            ['WEAPON_PISTOL50'] = 0,
     
            ["WEAPON_MILITARYRIFLE"] = 0,
            ["WEAPON_SPECIALCARBINE"] = 0,
            ["WEAPON_SMG"] = 0,
            ['adrenaline'] = 0,
            ["ammo-pistol"] = 0,
            ["ammo-rifle"] = 0,
            ["medkit"] = 0,
            ["lanterna"] = 0,
            ["extended"] = 0,
            ["suppressor"] = 0,
            ["grip"] = 0, 
            ["scope"] = 0,
            ["bandaj"] = 0,
            ["body_armor"] = 0
        }
    },

    ["Armament Oficiale"] = {
        positions = {
            vector3(608.61010742188, -459.55480957031, 24.744892120361),
        },
        blipId = 84, -- 84 este un craniu, 110 e un pistol
        blipColor = 1, -- Rosu
        markerId = 27,
        markerColor = {255,255,255},
        factionType = "Mafie", -- toate facctiunile de tip Mafie pot accesa
        factionOfficial = 1,
        giveAmmo = false,
        items = {
            ["ammo-pistol"] = 0,
            ["ammo-rifle"] = 0,
            ["WEAPON_GADGETPISTOL"] = 200000000,
            ["WEAPON_NAVYREVOLVER"] = 100000000,
            ["WEAPON_MACHINEPISTOL"] = 100000000,
            ["WEAPON_DOUBLEACTION"] = 10000000,
            ["WEAPON_SWITCHBLADE"] = 100000,
            ['WEAPON_COMBATMG'] = 1000000,
            ["body_armor"] = 1000,
            ["adrenaline"] = 0,
             ["medkit"] = 50000,
        }
    },

    ["Smurd"] = {
        positions = {
            vector3(-819.74542236328,-1243.2111816406,7.3452363014221),
        },
        blipColor = 1,
        markerId = 25,
        markerColor = {0,0,255},
        permission = "Smurd",
        items = {
            ["medkit"] = 0,
            ["bandaj"] = 0,
            ["adrenaline"] = 0,
        }
    },

    ["Armament Neoficiale"] = {
        positions = {
            vector3(-14.517598152161,-1427.4254150391,31.10147857666),
        },
        blipId = 84,
        blipColor = 1,
        markerId = 27,
        markerColor = {255,255,255},
        factionType = "Mafie",
        factionOfficial = 0, -- 0 = doar pentru mafiile neoficiale (create prin /creazamafie)
        giveAmmo = false,
        items = {
            ["ammo-pistol"] = 0,
            ["ammo-rifle"] = 0,
            ["WEAPON_PISTOL"] = 50000000,
            ["WEAPON_MICROSMG"] = 100000000,
            ["WEAPON_ASSAULTRIFLE"] = 150000000,
            ["WEAPON_SWITCHBLADE"] = 500000,
            ["body_armor"] = 25000,
            ["adrenaline"] = 0,
            ["medkit"] = 75000,
        }
    },
}

Config.Items = {
    ["ammo-pistol"] = {"Munitie Pistol", "Ammo for your pistols", 0.000,0.000},
    ["ammo-rifle"] = {"Munitie Rifle", "Ammo for your rifles", 0.000,0.000},
    ["ammo-shotgun"] = {"Munitie Shotgun", "Ammo for your shotguns", 0.000,0.000},
    ["ammo-rpg"] = {"Munitie RPG", "Ammo for your RPG", 0.000,0.000},

    ['WEAPON_MILITARYRIFLE'] = {'Military Rifle', 'MILITARY RIFLE', nil, 1, 'ammo-rifle'},
    ["WEAPON_MACHINEPISTOL"] = {"TEC", "A simple TEC", nil, 1, 'ammo-pistol'},
    ["WEAPON_GADGETPISTOL"] = {"Gadget Pistol", "The most powerful weapon.", nil, 1, 'ammo-pistol'},
    ["WEAPON_NAVYREVOLVER"] = {"Navy Revolver", "A navy revolver.", nil, 1, 'ammo-pistol'},
    ["WEAPON_KNIFE"] = {"Knife", "A simple knife", nil, 1},
    ["WEAPON_VINTAGEPISTOL"] = {"Radar", "A simple radar", nil, 1},
    ["WEAPON_DAGGER"] = {"Dagger", "A simple dagger", nil, 1},
    ["WEAPON_BOTTLE"] = {"Broken bottle", "A broken bottle", nil, 1},
    ["WEAPON_HATCHET"] = {"Hatchet", "A simple hatchet", nil, 1},
    ["WEAPON_STONE_HATCHET"] = {"Stone hatchet", "A stone hatchet", nil, 1},
    ["WEAPON_KNUCKLE"] = {"Knuckle", "A simple knuckle", nil, 1},
    ["WEAPON_MACHETE"] = {"Machete", "A simple machete", nil, 1},
    ["WEAPON_SWITCHBLADE"] = {"Switchblade knife", "A switchblade knife", nil, 1},
    ["WEAPON_WRENCH"] = {"Wrench", "A simple wrench", nil, 1},
    ["WEAPON_BATTLEAXE"] = {"Battle Axe", "A battle axe", nil, 1},
    ["WEAPON_FLASHLIGHT"] = {"Flashlight", "A simple flashlight", nil, 1},
    ["WEAPON_NIGHTSTICK"] = {"Nightstick", "A simple nightstick", nil, 1}, 
    ["WEAPON_HAMMER"] = {"Hammer", "A simple hammer", nil, 1},
    ["WEAPON_BAT"] = {"Bat", "A simple bat", nil, 1},
    ["WEAPON_GOLFCLUB"] = {"Golfclub bat", "A simple golf bat", nil, 1},
    ["WEAPON_CROWBAR"] = {"Crowbar", "A simple crowbar", nil, 1},
    ["WEAPON_PISTOL"] = {"Pistol", "A simple pistol", nil, 1, "ammo-pistol"},
    ["WEAPON_COMBATPISTOL"] = {"Combat pistol", "A combat pistol", nil, 1, "ammo-pistol"},
    ["WEAPON_COMPACTRIFLE"] = {"Compact Rifle", "A compact rifle", nil, 1, "ammo-rifle"},
    ["WEAPON_COMBATPDW"] = {"Compact SMG", "Un SMG compact", nil, 1, "ammo-rifle"},
    ["WEAPON_BULLPUPRIFLE"] = {"Bullpup Rifle", "Bullpup rifle", nil, 1, "ammo-rifle"},
    ["WEAPON_APPISTOL"] = {"AP Pistol", "A AP Pistol", nil, 1, "ammo-pistol"},
    ["WEAPON_PISTOL50"] = {"Pistol .50", "A .50 pistol", nil, 1, "ammo-pistol"},
    ["WEAPON_MICROSMG"] = {"Micro SMG", "A micro smg", nil, 1, "ammo-rifle"},
    ["WEAPON_SMG"] = {"SMG", "A SMG", nil, 1, "ammo-rifle"},
    ["WEAPON_COMBATMG"] = {"Combat MG", "A combat MG", nil, 1, "ammo-rifle"},
    ["WEAPON_ASSAULTSMG"] = {"Assault SMG", "An assault SMG", nil, 1, "ammo-rifle"},
    ["WEAPON_ASSAULTRIFLE"] = {"Assault rifle", "An assault rifle", nil, 1, "ammo-rifle"},
    ["WEAPON_CARBINERIFLE"] = {"Caribine rifle", "A simple caribine", nil, 1, "ammo-rifle"},
    ["WEAPON_ADVANCEDRIFLE"] = {"Advanced rifle", "An advanced rifle", nil, 1, "ammo-rifle"},
    ["WEAPON_MG"] = {"MG", "A simple MG", nil, 1, "ammo-rifle"},
    ["WEAPON_DOUBLEACTION"] = {"Double Action", "Revolver cu actiune dubla", nil, 1, "ammo-pistol"},
    ["WEAPON_SPECIALCARBINE"] = {"Special Carabine", "Special Carabine", nil, 1, "ammo-rifle"},
    ["WEAPON_GUSENBERG"] = {"Gusenberg", "Gusenberg", nil, 1, "ammo-rifle"},
    ["WEAPON_PUMPSHOTGUN"] = {"Pump shotgun", "A pump shotgun", nil, 1, "ammo-shotgun"},
    ["WEAPON_SAWNOFFSHOTGUN"] = {"Sawnoff shotgun", "A sawnoff shotgun", nil, 1, "ammo-shotgun"},
    ["WEAPON_ASSAULTSHOTGUN"] = {"Assault shotgun", "An assault shotgun", nil, 1, "ammo-shotgun"},
    ["WEAPON_BULLPUPSHOTGUN"] = {"Bullpup shotgun", "A bullpup shotgun", nil, 1, "ammo-shotgun"},
    ["WEAPON_STUNGUN"] = {"Stungun", "A simple stungun", nil, 1},
    ["WEAPON_SNIPERRIFLE"] = {"Sniper rifle", "A sniper rifle", nil, 1, "ammo-rifle"},
    ["WEAPON_HEAVYSNIPER"] = {"Heavy sniper", "A heavy sniper", nil, 1, "ammo-rifle"},
    ["WEAPON_REMOTESNIPER"] = {"Remote sniper", "A remote sniper", nil, 1, "ammo-rifle"},
    ["WEAPON_GRENADELAUNCHER"] = {"Grenade launcher", "A grenade launcher", nil, 1},
    ["WEAPON_GRENADELAUNCHER_SMOKE"] = {"Grenade launcher smoke", "A simple smoke", nil, 1},
    ["WEAPON_RPG"] = {"RPG", "A big RPG", nil, 1, "ammo-rpg"},
    ["WEAPON_PASSENGER_ROCKET"] = {"Passenger rocket", "A simple passenger rocket", nil, 1},
    ["WEAPON_AIRSTRIKE_ROCKET"] = {"Airstrike rocket", "A simple airstrike rocket", nil, 1},
    ["WEAPON_STINGER"] = {"Stinger", "A simple stinger", nil, 1},
    ["WEAPON_MINIGUN"] = {"Minigun", "A simple minigun", nil, 1},
    ["WEAPON_GRENADE"] = {"Grenade", "A simple grenade", nil, 1},
    ["WEAPON_STICKYBOMB"] = {"Stickybomb", "A simple stickybomb", nil, 1},
    ["WEAPON_PIPEBOMB"] = {"Pipe Bomb", "", nil, 1},
    ["WEAPON_SMOKEGRENADE"] = {"Smokegrenade", "A simple smoke grenade", nil, 1},
    ["WEAPON_BZGAS"] = {"BZGAS", "A simple bzgas", nil, 1},
    ["WEAPON_MOLOTOV"] = {"Molotov", "A simple molotov", nil, 1},
    ["WEAPON_FIREEXTINGUISHER"] = {"Fire extinguisher", "A simple fire extinguisher", nil, 1},
    ["WEAPON_PETROLCAN"] = {"Petrol can", "A simple petrolcan", nil, 1},
    ["WEAPON_DIGISCANNER"] = {"Digiscanner", "A simple digiscanner", nil, 1},
    ["WEAPON_BRIEFCASE"] = {"Briefcase", "A simple briefcase", nil, 1},
    ["WEAPON_BRIEFCASE_02"] = {"Briefcase 2", "A simple briefcase 2", nil, 1},
    ["WEAPON_BALL"] = {"Ball", "A simple ball", nil, 1},
    ["WEAPON_FLARE"] = {"Flare", "A simple flare", nil, 1}
}
