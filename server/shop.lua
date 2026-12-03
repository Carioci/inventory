local pendingShopPurchases = {}

function vRPin.buyItem(idname, amount)
    local user_id = vRP.getUserId({source})
    local player = vRP.getUserSource({user_id})
    if not user_id then return end

    amount = math.floor(tonumber(amount) or 0)
    if type(idname) ~= "string" or amount < 1 or amount > 1000 then return end
    if pendingShopPurchases[user_id] then return end

    local shop = openInventories[user_id]
    local shopConfig = shop and Config.Shops[shop]
    if not shopConfig or not shopConfig.items or shopConfig.items[idname] == nil then return end

    pendingShopPurchases[user_id] = true

    local function finishPurchase()
        pendingShopPurchases[user_id] = nil
    end

    -- if (vRP.getUserFaction({user_id,"Politia Romana"})) and string.match(idname, "WEAPON_") then
    --     if vRP.getUserHoursPlayed({user_id}) < 0 then
    --         return vRPclient.notify(player, {"Nu ai 0 ore pentru a cumpara arme"})
    --     end
    -- end
    if string.match(idname, "ammo-") then
        local currentAmmo = vRP.getInventoryItemAmount({user_id, idname}) or 0
        local maxAmmo = 300
    
        if currentAmmo >= maxAmmo then
            finishPurchase()
            return vRPclient.notify(player, {"Nu poti cumpara mai multe gloante!"})
        end
    
        if currentAmmo + amount > maxAmmo then
            amount = maxAmmo - currentAmmo
        end
    end
    local price = tonumber(shopConfig.items[idname])
    
    if shopConfig and shopConfig.factionType == "Mafie" then
        local userFaction = vRP.getUserFaction({user_id})
        if userFaction then
            local factionGunshop = vRP.getFactionGunshop({userFaction})
            if factionGunshop and factionGunshop[idname] then
                price = tonumber(factionGunshop[idname].price) or price
            end
        end
    end
    
    if not price or price < 0 then
        finishPurchase()
        return
    end

    local itemWeight = vRP.getItemWeight({idname}) * amount
    if vRP.getInventoryWeight({user_id}) + itemWeight > vRP.getInventoryMaxWeight({user_id}) then
        finishPurchase()
        return vRPclient.notify(player, {"Inventarul este plin."})
    end
    if vRP.tryPayment({user_id, amount * price}) then
        vRP.giveInventoryItem({user_id, idname, amount, true})
        INclient.loadPlayerInventory(player)
    end
    finishPurchase()
end

function openShop(user_id, player, shop)
    INclient.openInventory(player, {"shop", true})
    openInventories[user_id] = shop
    local items = {}
    local shopConfig = Config.Shops[shop]
    
    local factionGunshop = nil
    if shopConfig and shopConfig.factionType == "Mafie" then
        local userFaction = vRP.getUserFaction({user_id})
        if userFaction then
            factionGunshop = vRP.getFactionGunshop({userFaction})
        end
    end

    for item, price in pairs(shopConfig.items) do
        local item_name,description,weight = vRP.getItemDefinition({item})
        if item_name ~= nil then
            local itemPrice = price
            local itemEnabled = true
            
            if factionGunshop and factionGunshop[item] then
                itemEnabled = factionGunshop[item].enabled ~= false
                itemPrice = factionGunshop[item].price or price
            end
            
            if itemEnabled then
                items[#items+1] = {
                    label = item_name,
                    price = itemPrice,
                    description = description,
                    name = item,
                    weight = weight,
                    count = 1
                }
            end
        end
    end

    INclient.setSecondInventoryItems(player, {items, 0, 0, shop})
end

function vRPin.openShop(name, pos)
    local user_id = vRP.getUserId({source})
    if not user_id then return end

    local shop = Config.Shops[name]
    if not shop then return end

    local hasAccess = true

    -- Daca magazinul are restrictii (permission = facctiune exacta / factionType = tip facctiune)
    if shop.permission or shop.factionType then
        hasAccess = false

        -- acces pe nume de facctiune exact (ex: "Politie", "Smurd")
        if shop.permission and vRP.isUserInFaction({user_id, shop.permission}) then
            hasAccess = true
        end

        -- acces pe tip de facctiune (ex: factionType = "Mafie" => toate mafiile)
        if shop.factionType then
            local userFaction = vRP.getUserFaction({user_id})
            if userFaction and vRP.getFactionType({userFaction}) == shop.factionType then
                if shop.factionOfficial ~= nil then
                    local allFactions = vRP.getFactions({}) or {}
                    local factionData = allFactions[userFaction]
                    if factionData then
                        local isOfficial = tonumber(factionData.official) or 0
                        if isOfficial == shop.factionOfficial then
                            hasAccess = true
                        end
                    end
                else
                    hasAccess = true
                end
            end
        end
    end

    if hasAccess then
        openShop(user_id, source, name)
    else
        vRPclient.notify(source, {"Nu ai acces la acest magazin."})
    end
end
