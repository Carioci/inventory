local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP","vrp_inventory")
INclient = Tunnel.getInterface("vrp_inventory","vrp_inventory")

local inventory_cfg = module("vrp", "cfg/inventory")

RegisterServerEvent('iulica$oferaBani',function()
    local player = source
    local user_id = vRP.getUserId({player})
    if user_id then
        vRPclient.getNearestPlayer(player,{10},function(nplayer)
            if nplayer then
                local nuser_id = vRP.getUserId({nplayer})
                if nuser_id then
                    vRP.prompt({player,"Ofera bani","",function(_, amount)
                        local amount = parseInt(amount)
                        if amount > 2000000 then return vRPclient.notify(player, {"Nu poti oferi mai mult de 2.000.000$ cash!"}) end
                        if amount > 0 and vRP.tryPayment({user_id,amount}) then
                            vRP.giveMoney({nuser_id,amount})
                            vRPclient.notify(player,{"Ai oferit $"..vRP.formatMoney({amount})})
                            vRPclient.notify(nplayer,{"Ai primit $"..vRP.formatMoney({amount})})
                        else
                            vRPclient.notify(player,{"Nu ai bani suficienti!"})
                        end
                    end})
                else
                    vRPclient.notify(player,{"Niciun jucator prin jurul tau!"})
                end
            else
                vRPclient.notify(player,{"Niciun jucator prin jurul tau!"})
            end
        end)
    end
end)

RegisterServerEvent("vrp_inventory:cerePortbagaj", function()
    local player = source
    local user_id = vRP.getUserId({player})
    if not user_id then return end
    
    vRPclient.getNearestPlayer(player, {10}, function(target_src)
        if not target_src then return vRPclient.notify(player, {"Nu ai un jucator in apropiere!", "error"}) end
        local target_id = vRP.getUserId({target_src})
        if not target_id then return end

        vRP.request({target_src, "Deschide Portbagaj<br>Vrei sa permiti accesul la portbagaj?", 15, function(_, ok)
            if ok then
                vRPclient.getNearestOwnedVehicle(target_src, {20}, function(theCar)
                    if not theCar then return vRPclient.notify(player, {"Jucatorul nu are o masina in apropiere!", "error"}) end
                    openTrunk(player, user_id, target_id, tostring(theCar), theCar)
                end)
            else
                vRPclient.notify(player, {"Jucatorul a refuzat!", "error"})
            end
        end})
    end)
end)

RegisterServerEvent("vrp_inventory:cereTorpedou", function()
    local player = source
    local user_id = vRP.getUserId({player})
    if not user_id then return end
    
    vRPclient.getNearestPlayer(player, {10}, function(target_src)
        if not target_src then return vRPclient.notify(player, {"Nu ai un jucator in apropiere!", "error"}) end
        local target_id = vRP.getUserId({target_src})
        if not target_id then return end

        vRP.request({target_src, "Deschide Torpedou<br>Vrei sa permiti accesul la torpedou?", 15, function(_, ok)
            if ok then
                vRPclient.getNearestOwnedVehicle(target_src, {20}, function(theCar)
                    if not theCar then return vRPclient.notify(player, {"Jucatorul nu are o masina in apropiere!", "error"}) end
                    openGlovebox(player, user_id, target_id, tostring(theCar))
                end)
            else
                vRPclient.notify(player, {"Jucatorul a refuzat!", "error"})
            end
        end})
    end)
end)

RegisterServerEvent("vrp_inventory:perchezitioneaza", function()
    local player = source
    local user_id = vRP.getUserId({player})
    if not user_id then return end
    
    vRPclient.getNearestPlayer(player, {10}, function(target_src)
        if not target_src then return vRPclient.notify(player, {"Nu ai un jucator in apropiere!", "error"}) end
        local target_id = vRP.getUserId({target_src})
        if not target_id then return end

        vRP.request({target_src, "Perchezitie<br>Doresti sa permiti o perchezitie?", 15, function(_, ok)
            if ok then
                local items, weight, maxWeight = vRPin.getAllInventoryItems(target_src)
                
                local targetMoney = vRP.getMoney({target_id})
                INclient.openInventory(player, {"CASH: $"..vRP.formatMoney({targetMoney})})
                INclient.setSecondInventoryItems(player, {items, weight, maxWeight, "Jucator"})
                openInventories[user_id] = "u:" .. target_id
                vRPclient.playAnim(player, {true, {{"mini@repair","fixing_a_player",1}},true})
            else
                vRPclient.notify(player, {"Jucatorul a refuzat perchezitia!", "error"})
            end
        end})
    end)
end)