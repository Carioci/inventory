vRP = Proxy.getInterface("vRP")
INserver = Tunnel.getInterface("vrp_inventory","vrp_inventory")

local EquipedItems = {}

RegisterNUICallback("GiveMoney", function(data, cb)
    TriggerServerEvent("iulica$oferaBani")
    cb("ok")
end)

RegisterNUICallback("CerePortbagaj", function(data, cb)
    TriggerServerEvent("vrp_inventory:cerePortbagaj")
    cb("ok")
end)

RegisterNUICallback("CereTorpedou", function(data, cb)
    TriggerServerEvent("vrp_inventory:cereTorpedou")
    cb("ok")
end)

RegisterNUICallback("Perchezitioneaza", function(data, cb)
    TriggerServerEvent("vrp_inventory:perchezitioneaza")
    cb("ok")
end)

RegisterNUICallback("EquipItem", function(data, cb)
    EquipedItems[data.tip] = { name = data.name, amount = 1 }
    local slotNum = tonumber(data.tip:match("%d+"))
    if slotNum then
        INserver.requestPutHotbar({data.name, 1, slotNum, nil})
    end
    cb(true)
end)

RegisterNUICallback("UnequipItem", function(data, cb)
    EquipedItems[data.tip] = nil
    local slotNum = tonumber(data.tip:match("%d+"))
    if slotNum then
        INserver.requestRemoveHotbar({slotNum})
    end
    cb(true)
end)

RegisterNUICallback("GetItems", function(data, cb)
    if data then
        INserver.getHotbarItems({}, function(hotbarItems)
            local result = {}
            for _, item in ipairs(hotbarItems or {}) do
                local slot = "slot-" .. item.slot
                result[slot] = { name = item.name, amount = item.count or 1 }
            end
            cb(result)
        end)
    end
end)

local clothingCommands = {
    palarie = "hat", masca = "mask", ochelari = "glasses",
    tricou = "shirt", jacheta = "shirt", vesta = "vest",
    pantaloni = "pants", papuci = "shoes",
    lant = "shirt", manusi = "shirt",
}

RegisterNUICallback("ChangeVariation", function(data, cb)
    local cmd = clothingCommands[data.component]
    if cmd then ExecuteCommand(cmd) end
    cb("ok")
end)

RegisterNUICallback("storeUserWeapons", function(_, cb)
    TriggerServerEvent("vRP:storeWeapons")
    cb("ok")
end)

RegisterNUICallback("StrangeArmele", function(data, cb)
    TriggerServerEvent("vRP:storeWeapons")
    cb("ok")
end)

RegisterNUICallback("DropItem", function(data, cb)
    if data.item and data.amount then
        local amount = tonumber(data.amount) or 1
        TriggerServerEvent("vrp-inventory:DropItem", data.item, amount)
    end
    cb("ok")
end)

RegisterNUICallback("SetInventoryData", function(data, cb)
    if data.frominventory == "player" then
        INserver.putIntoChest({data.item, tonumber(data.amount) or 1})
    elseif data.frominventory == "other" then
        INserver.takeFromChest({data.item, tonumber(data.amount) or 1})
    end
    cb("ok")
end)

RegisterNUICallback("GetInventory", function(data, cb)
    local playerId = PlayerId()
    local playerSource = GetPlayerServerId(playerId)
    INserver.getInventoryItems({playerSource}, function(items, hotbarItems, weight, maxWeight, money)
        local formattedItems = {}
        for k,v in ipairs(items or {}) do
            formattedItems[#formattedItems+1] = {
                name = v.name, slot = k, label = v.label,
                amount = math.floor(v.count), weight = v.weight or 0,
                description = v.description or "Fara descriere",
            }
        end
        local result = {
            inventory = formattedItems,
            totalWeight = math.floor(weight or 0),
            maxWeight = math.floor(maxWeight or 100),
            other = nil,
        }
        cb(result)
    end)
end)