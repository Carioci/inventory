vRPin = {}
Tunnel.bindInterface("vrp_inventory",vRPin)
vRPserver = Tunnel.getInterface("vRP","vrp_inventory")
INserver = Tunnel.getInterface("vrp_inventory","vrp_inventory")
vRP = Proxy.getInterface("vRP")

local isInInventory = false
local currentInventoryType = nil
local isInHotbar = false
local useDee = 0

eqWeap = {}

checkInventory = function()
    return isInInventory
end
bypassffa = false

RegisterNetEvent("iulica:ffa")
AddEventHandler("iulica:ffa", function(b)
  bypassffa = b
end)

LocalPlayer.state.togInventory = false;
RegisterCommand('iulica:inventory',function()
    if not bypassffa then
    if isInInventory then return end
    if GlobalState['disabledInventory'] then return vRP.notify({"Nu poti accesa inventarul in acest moment!"}) end;
    if LocalPlayer.state['togInventory'] then return vRP.notify({"Nu poti accesa inventarul in acest moment!"}) end;

    if not vRP.isInComa() and not vRP.isHandcuffed() and (vRP.getHealth({}) > 105) then
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

            local playerSource = GetPlayerServerId(PlayerId())
            INserver.inventoryOpened({playerSource})

    end
end
end)
RegisterKeyMapping('iulica:inventory', 'Open Inventory', 'keyboard', 'I')

for i=1, 5 do 
    RegisterCommand('slot' .. i,function()
        if not bypassffa then
        if (useDee or 0) > GetGameTimer() then return end
        useDee = GetGameTimer() + 1;
        if not vRP.isInComa() and not vRP.isHandcuffed() then
            INserver.useHotbarItem({i})
        end
    end
    end)
    RegisterKeyMapping('slot' .. i, 'Uses the item in slot ' .. i, 'keyboard', i)
end

function vRPin.openInventory(type)
    isInInventory = true
    currentInventoryType = type
    local playerId = PlayerId()
    local playerSource = GetPlayerServerId(playerId)
    INserver.getInventoryItems({playerSource}, function(items, hotbarItems, weight, maxWeight, money)
        if not isInInventory then return end
        local formattedItems = {}
        for k,v in ipairs(items or {}) do
            formattedItems[#formattedItems+1] = {
                name = v.name,
                slot = k,
                label = v.label,
                amount = math.floor(v.count),
                weight = v.weight or 0,
                description = v.description or "Fara descriere",
            }
        end
        local formattedHotbar = {}
        for _, v in ipairs(hotbarItems or {}) do
            formattedHotbar["slot-" .. v.slot] = { name = v.name, amount = math.floor(v.count or 1) }
        end
        SendNUIMessage({
            action = "openInventory",
            inventory = formattedItems,
            totalWeight = math.floor(weight or 0),
            maxWeight = math.floor(maxWeight or 100),
            other = false,
            playerData = { money = money or 0 },
            isInVehicle = IsPedInAnyVehicle(PlayerPedId(), false),
            hotbar = formattedHotbar,
        })
    end)
    SetNuiFocus(true, true)
end

function closeInventory(type)
    if not isInInventory then return end
    Wait(100)
    isInInventory = false
    currentInventoryType = nil
    SendNUIMessage({ action = "close" })
    SetNuiFocus(false, false)
    INserver.closeInventory({type})
    TriggerScreenblurFadeOut(0)
    vRP.stopAnim({false})
    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)
    local vehicles = GetGamePool('CVehicle')
    local nearestVehicle = nil
    local minDistance = 5.0 
    for _, vehicle in ipairs(vehicles) do
        local vehicleCoords = GetEntityCoords(vehicle)
        local distance = #(playerCoords - vehicleCoords)
        if distance <= minDistance then
            minDistance = distance
            nearestVehicle = vehicle
        end
    end
    if nearestVehicle then
        SetVehicleDoorShut(nearestVehicle, 5, false)
    end
end
RegisterNetEvent('vrp_inventory:closeInventory',closeInventory)

function vRPin.notify(item, text)
    SendNUIMessage({
        action = "notify",
        item = item,
        text = text 
    })
end

RegisterNetEvent("vrp_inventory:notify")
AddEventHandler("vrp_inventory:notify", function (item, text)
    vRPin.notify(item, text)
end)

RegisterNUICallback("NUIFocusOff", function(data, cb)
    closeInventory(data.type)
    cb("ok")
end)

RegisterNUICallback("CloseInventory", function(data, cb)
    closeInventory()
    cb("ok")
end)

RegisterNUICallback("UseItem", function(data, cb)
    if (useDee or 0) > GetGameTimer() then return end
    useDee = GetGameTimer() + 3500;
    local itemName = data.item
    if type(data.item) == "table" then itemName = data.item.name end
    INserver.requestItemUse({itemName})
    closeInventory()
    cb("ok")
end)

RegisterNUICallback('oferabani',function(data,cb)
    TriggerServerEvent('iulica$oferaBani')
    cb("ok")
end)

RegisterNUICallback("GiveItem", function(data, cb)
    local itemName = data.item
    if type(data.item) == "table" then itemName = data.item.name end
    if string.find(itemName, "WEAPON_") then
        eqWeap[itemName] = nil
    end
    if itemName == "smart_watch" then
        TriggerEvent("useSmartWatch", false)
    end
    if loadedWeapons[itemName] then
        currentWeapon = nil
        loadedWeapons[itemName] = nil
        RemoveAllPedWeapons(PlayerPedId(), true)
        INserver.removeWeapon({itemName})
    end
    local amount = data.amount or tonumber(data.number) or 1
    INserver.requestItemGive({itemName, amount})
    cb("ok")
end)

RegisterNUICallback("GetBuzunar",function(data,cb)
    INserver.getBuzunarData({}, function(data)
        SendNUIMessage({
            action = "buzunar",
            itemList = data,
            hotbarItems = nil,
            weight = 0,
            maxWeight = 0
         })
    end)
end)

RegisterNUICallback("PutIntoHotbar", function(data, cb)
    if string.find(data.item.name, "WEAPON_") then
        eqWeap[data.item.name] = true
    end
    INserver.requestPutHotbar({data.item.name, tonumber(data.number), tonumber(data.slot), data.from})
    cb("ok")
end)

RegisterNUICallback("TakeFromHotbar", function(data, cb) 
    if string.find(data.item.name, "WEAPON_") then
        eqWeap[data.item.name] = nil
    end
    if loadedWeapons[data.item.name] then
        currentWeapon = nil
        RemoveAllPedWeapons(PlayerPedId(), true)
        INserver.removeAttachments({data.item.name})
    end
    INserver.requestRemoveHotbar({tonumber(data.item.slot)})
    cb("ok")
end)

function vRPin.loadPlayerInventory()
    if not isInInventory then return end
    local playerId = PlayerId()
    local playerSource = GetPlayerServerId(playerId)
    INserver.getInventoryItems({playerSource}, function(items, hotbarItems, weight, maxWeight, money)
        if not isInInventory then return end
        local formattedItems = {}
        for k,v in ipairs(items or {}) do
            formattedItems[#formattedItems+1] = {
                name = v.name,
                slot = k,
                label = v.label,
                amount = math.floor(v.count),
                weight = v.weight or 0,
                description = v.description or "Fara descriere",
            }
        end
        local formattedHotbar = {}
        for _, v in ipairs(hotbarItems or {}) do
            formattedHotbar["slot-" .. v.slot] = { name = v.name, amount = math.floor(v.count or 1) }
        end
        SendNUIMessage({
            action = "refresh",
            inventory = formattedItems,
            totalWeight = math.floor(weight or 0),
            maxWeight = math.floor(maxWeight or 100),
            other = false,
            playerData = { money = money or 0 },
            isInVehicle = IsPedInAnyVehicle(PlayerPedId(), false),
            hotbar = formattedHotbar,
        })
    end)
end

function vRPin.setSecondInventoryItems(items, weight, maxWeight, label)
    SendNUIMessage({
        action = "setSecondInventory",
        itemList = items or {},
        weight = math.floor(weight or 0),
        maxWeight = math.floor(maxWeight or 100),
        label = label or "ALT INVENTAR",
        isVehicle = (currentInventoryType == "trunk" or currentInventoryType == "glovebox"),
        isShop = (currentInventoryType == "shop"),
    })
end

Citizen.CreateThread(function()
    local ped = PlayerPedId()
    while true do
        Citizen.Wait(0)
        if not bypassffa then
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 45, true)
            DisableControlAction(0, 140, true)
            if isInInventory then end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(10000)
        if not bypassffa then
            RemoveAllPickupsOfType(14)
        end
    end
end)

local savedClothing = {}
local cfg = {
    ["hat"] = {
        Emote = { On = {Dict = "mp_masks@standard_car@ds@", Anim = "put_on_mask", Move = 51, Dur = 600}, Off = {Dict = "missheist_agency2ahelmet", Anim = "take_off_helmet_stand", Move = 51, Dur = 1200} },
        type = "prop", id = 0
    },
    ["glasses"] = {
        Emote = { On = {Dict = "clothingspecs", Anim = "take_off", Move = 51, Dur = 1400}, Off = {Dict = "clothingspecs", Anim = "take_off", Move = 51, Dur = 1400} },
        type = "prop", id = 1
    },
    ["watch"] = {
        Emote = { On = {Dict = "nmt_3_rcm-10", Anim = "cs_nigel_dual-10", Move = 51, Dur = 1200}, Off = {Dict = "nmt_3_rcm-10", Anim = "cs_nigel_dual-10", Move = 51, Dur = 1200} },
        type = "prop", id = 6
    },
    ["bracelet"] = {
        Emote = { On = {Dict = "nmt_3_rcm-10", Anim = "cs_nigel_dual-10", Move = 51, Dur = 1200}, Off = {Dict = "nmt_3_rcm-10", Anim = "cs_nigel_dual-10", Move = 51, Dur = 1200} },
        type = "prop", id = 7
    },
    ["mask"] = {
        Emote = {Dict = "mp_masks@standard_car@ds@", Anim = "put_on_mask", Move = 51, Dur = 800},
        type = "drawable", id = 1,
        male = {-1, 0}, female = {-1, 0}
    },
    ["vest"] = {
        Emote = {Dict = "clothingtie", Anim = "try_tie_negative_a", Move = 51, Dur = 1200},
        type = "drawable", id = 9,
        male = {0, 0}, female = {34, 0}
    },
    ["shirt"] = {
        Emote = {Dict = "clothingtie", Anim = "try_tie_negative_a", Move = 51, Dur = 1200},
        type = "multiple",
        male = { [11] = {15, 0}, [8] = {15, 0}, [3] = {15, 0}, [10] = {0, 0} },
        female = { [11] = {187, 0}, [8] = {6, 0}, [3] = {4, 0}, [10] = {0, 0} }
    },
    ["pants"] = {
        Emote = {Dict = "re@construction", Anim = "out_of_breath", Move = 51, Dur = 1300},
        type = "drawable", id = 4,
        male = {14, 1}, female = {15, 0}
    },
    ["shoes"] = {
        Emote = {Dict = "random@domestic", Anim = "pickup_low", Move = 0, Dur = 1200},
        type = "drawable", id = 6,
        male = {99, 0}, female = {51, 0}
    }
}

local cooldown = 0

local function toggleClothing(clothType, skip)
    if not skip then
        if (cooldown or 0) > GetGameTimer() then return end
    end
    cooldown = GetGameTimer() + 100
    local ped = PlayerPedId() 
    local pedModel = GetEntityModel(ped)
    local isMale = true
    if pedModel == GetHashKey("mp_f_freemode_01") then isMale = false end

    if savedClothing[clothType] then
        if not skip then
            local anim = cfg[clothType].Emote
            if cfg[clothType].Emote.Off then anim = cfg[clothType].Emote.Off end
            RequestAnimDict(anim.Dict)
            while not HasAnimDictLoaded(anim.Dict) do Citizen.Wait(100) end
            TaskPlayAnim(ped, anim.Dict, anim.Anim, 3.0, 3.0, anim.Dur, IsPedInAnyVehicle(ped) and 51 or anim.Move, 0, false, false, false)
            Citizen.Wait(anim.Dur)
        end
        if cfg[clothType].type == "prop" then
            SetPedPropIndex(ped, cfg[clothType].id, savedClothing[clothType][1], savedClothing[clothType][2], true)
        elseif cfg[clothType].type == "drawable" then
            SetPedComponentVariation(ped, cfg[clothType].id, savedClothing[clothType][1], savedClothing[clothType][2])
        else
            for i in pairs(savedClothing[clothType]) do
                SetPedComponentVariation(ped, i, savedClothing[clothType][i][1], savedClothing[clothType][i][2])
            end
        end
        savedClothing[clothType] = nil
    else
        if not skip then
            local anim = cfg[clothType].Emote
            if cfg[clothType].Emote.On then anim = cfg[clothType].Emote.On end
            RequestAnimDict(anim.Dict)
            while not HasAnimDictLoaded(anim.Dict) do Citizen.Wait(100) end
            TaskPlayAnim(ped, anim.Dict, anim.Anim, 3.0, 3.0, anim.Dur, IsPedInAnyVehicle(ped) and 51 or anim.Move, 0, false, false, false)
            Citizen.Wait(anim.Dur)
        end
        if cfg[clothType].type == "prop" then
            local propId = GetPedPropIndex(ped, cfg[clothType].id)
            local textureId = GetPedPropTextureIndex(ped, cfg[clothType].id)
            savedClothing[clothType] = {propId, textureId}
            ClearPedProp(ped, cfg[clothType].id)
        elseif cfg[clothType].type == "drawable" then
            local propId = GetPedDrawableVariation(ped, cfg[clothType].id)
            local textureId = GetPedTextureVariation(ped, cfg[clothType].id)
            savedClothing[clothType] = {propId, textureId}
            if isMale then SetPedComponentVariation(ped, cfg[clothType].id, cfg[clothType].male[1], cfg[clothType].male[2])
            else SetPedComponentVariation(ped, cfg[clothType].id, cfg[clothType].female[1], cfg[clothType].female[2]) end
        else
            if isMale then
                savedClothing[clothType] = {}
                for i in pairs(cfg[clothType].male) do
                    local propId = GetPedDrawableVariation(ped, i)
                    local textureId = GetPedTextureVariation(ped, i)
                    savedClothing[clothType][i] = {propId, textureId}
                    SetPedComponentVariation(ped, i, cfg[clothType].male[i][1], cfg[clothType].male[i][2])
                end
            else
                savedClothing[clothType] = {}
                for i in pairs(cfg[clothType].female) do
                    local propId = GetPedDrawableVariation(ped, i)
                    local textureId = GetPedTextureVariation(ped, i)
                    savedClothing[clothType][i] = {propId, textureId}
                    SetPedComponentVariation(ped, i, cfg[clothType].female[i][1], cfg[clothType].female[i][2])
                end
            end
        end
    end
end

for _, type in next, {'hat', 'glasses', 'shirt', 'pants', 'shoes', 'watch', 'bracelet', 'mask', 'vest'} do
    RegisterCommand(type, function() toggleClothing(type) end);
end

local function resetClothing()
    for clothType in pairs(cfg) do
        if savedClothing[clothType] then toggleClothing(clothType, true) end
    end
end
exports("resetClothing", resetClothing)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() then resetClothing() end
end)