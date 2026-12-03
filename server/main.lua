local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRPin = {}
Tunnel.bindInterface("vrp_inventory",vRPin)
Proxy.addInterface("vrp_inventory",vRPin)
INclient = Tunnel.getInterface("vrp_inventory","vrp_inventory")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP","vrp_inventory")

GlobalState['disabledInventory'] = false;

openInventories = {}
Hotbars = {}
vTypes = {}
local weaponState = {}
local throwables = {

    ["WEAPON_MOLOTOV"] = GetHashKey("WEAPON_MOLOTOV"),
    ["WEAPON_THERMITE"] = GetHashKey("WEAPON_THERMITE"),
    ["WEAPON_STICKYBOMB"] = GetHashKey("WEAPON_STICKYBOMB"),
    ["WEAPON_BZGAS"] = GetHashKey("WEAPON_FLMGAS"),
    ["WEAPON_GRENADE"] = GetHashKey("WEAPON_GRENADE"),
	["WEAPON_PIPEBOMB"] = GetHashKey("WEAPON_PIPEBOMB"),

}

for wep in pairs(throwables) do
    throwables[GetHashKey(wep)] = wep
end

AddEventHandler("startProjectileEvent", function(...)
	local args = {...}
	print(table.unpack(args))
end)

function vRPin.removeThrowable(weap)
	if not throwables[weap] then return end
	local player = source
	local user_id = vRP.getUserId({player})

	vRP.tryGetInventoryItem({user_id, weap, 1, false})
end

AddEventHandler("onResourceStart", function(x)
	if x == GetCurrentResourceName() then
		for _, v in ipairs(GetPlayers()) do
			local user_id = vRP.getUserId({v})
			if user_id then
				local uData = vRP.getUserData({user_id, "weaponState"})
				weaponState[user_id] = json.decode(uData or '[]') or {}
				TriggerClientEvent("vrp-inventory:setWeaponState", v, weaponState[user_id])
			end	
		end
	end
end)


AddEventHandler("vRP:playerSpawn", function(user_id, player, fs, extraData)
	if not fs then return end
	weaponState[user_id] = json.decode(extraData.weaponState or '[]') or {};
	TriggerClientEvent("vrp-inventory:setWeaponState", player, weaponState[user_id])
end)

Citizen.CreateThread(function()
	Wait(1000)
	for _, src in pairs(GetPlayers()) do
		local user_id = vRP.getUserId({src}); if not user_id then return end
		local wData = vRP.getUserData({user_id, "weaponState"});
		TriggerClientEvent("vrp-inventory:setWeaponState", src, json.decode(wData or '[]') or {})
	end
end)


local PoliceWeps = {
    ["WEAPON_PISTOL50"] = true,
    ["WEAPON_NIGHTSTICK"] = true,
    ["WEAPON_COMBATPDW"] = true,
    ["WEAPON_BULLPUPRIFLE"] = true,
    ["WEAPON_CARBINERIFLE"] = true,
    ["WEAPON_MILITARYRIFLE"] = true,
}

function vRPin.requestItemGive(idname, amount)
    local _source = source
    local user_id = vRP.getUserId({_source})
    local player = vRP.getUserSource({user_id})
    
    if user_id ~= nil then
        vRPclient.getNearestPlayer(player, {10}, function(nplayer)
            local nuser_id = vRP.getUserId({nplayer})
            if nuser_id ~= nil then
                local new_weight = vRP.getInventoryWeight({nuser_id}) + (vRP.getItemWeight({idname}) * amount)
                
                if new_weight <= vRP.getInventoryMaxWeight({nuser_id}) then

                    if PoliceWeps[idname] then
                        return vRPclient.notify(player, {"Nu poti oferii acest timp de arma !"})
                    end

                    if vRP.tryGetInventoryItem({user_id, idname, amount, true}) then
                        vRP.giveInventoryItem({nuser_id, idname, amount, true})
    
                        vRP.sendToDiscord({"inventar", "Jucatorul cu **ID: "..user_id.."** i-a oferit jucatorului cu **ID: "..nuser_id.."** item-ul `"..idname.." (x"..amount..")`"})

                        vRPclient.playAnim(player, {true, {{"mp_common", "givetake2_a", 1}}, false})
                        vRPclient.playAnim(nplayer, {true, {{"mp_common", "givetake2_a", 1}}, false})
                    end
                else
                    vRPclient.notify(player, {"Inventarul sau este plin."})
                end
            end
        end)
    end
  
    INclient.loadPlayerInventory(player)
end


function vRPin.requestItemUse(idname)
	local player = source
	local user_id = vRP.getUserId({player})
	local choice = vRP.getItemChoices({idname})
	
	if not (choice and user_id) then return end
	
	if string.find(idname, "WEAPON_") then
		if not weaponState[user_id][idname] then weaponState[user_id][idname] = {} end


		INclient.equipWeapon(player, {idname})
	else
		if not type(choice) == 'table' then return end;
		if json.encode(choice or {}) == '[]' then return end

		for key, value in pairs(choice) do 
			if key ~= "Give" and key ~= "Trash" then
				local cb = value[1]
				cb(player,key)
			end
		end
	end
end


function vRPin.requestAmmoForItem(weapon)
    local user_id = vRP.getUserId({source})
    if not user_id then return end

    local ammoItem = Config.Items and Config.Items[weapon] and Config.Items[weapon][5]
    if not ammoItem then return end

    local maxAmmo = math.min(vRP.getInventoryItemAmount({user_id, ammoItem}) or 0, 300)

    return maxAmmo
end


function vRPin.requestReload(weapon, ammo)
	local user_id = vRP.getUserId({source})
	if user_id then
		local ammoItem = Config.Items[weapon][5]

		if ammoItem then
			local maxAmmo = vRP.getInventoryItemAmount({user_id, ammoItem})
			if ammo > maxAmmo then
				ammo = maxAmmo
			end

			-- print(ammo, maxAmmo)
			if ammo > 0 and vRP.tryGetInventoryItem({user_id, ammoItem, ammo, false}) then
				if not weaponState[user_id][weapon] then weaponState[user_id][weapon] = {} end
				weaponState[user_id][weapon].ammo = ammo
				return true, ammo
			end

			if not weaponState[user_id][weapon] then weaponState[user_id][weapon] = {} end
			weaponState[user_id][weapon].ammo = 0
			-- print(":: NO AMMO ::")
			return false
		end
	end
end


AddEventHandler("vRP:playerLeave", function(user_id)
	if weaponState[user_id] then
		vRP.setUserData({user_id, "weaponState", json.encode(weaponState[user_id])})
		weaponState[user_id] = nil
	end
end)

local xxx = {
	["Flashlight"] = "lanterna",
	["Extended"] = "extended",
	["Suppressor"] = "suppressor",
	["Grip"] = "grip",
	["Scope"] = "scope",
}

vRPin.removeAttachments = function(w)
	local player = source
	local user_id = vRP.getUserId({player})

	if not user_id then return end
	if not weaponState[user_id] then weaponState[user_id] = {} end
	if not weaponState[user_id][w] then return end

	INclient.getState(player, {"reset"}, function(x)
		if weaponState[user_id][w]?.attach then
			for _, component in pairs(weaponState[user_id][w].attach) do
				vRP.giveInventoryItem({user_id, xxx[component], 1})
			end
		end
		weaponState[user_id][w] = nil
		
		local ammoItem = Config.Items[string.upper(w)][5]
		if ammoItem and ((x?.ammo or 0) > 0) then
			vRP.giveInventoryItem({user_id, ammoItem, x.ammo})
		end

		TriggerClientEvent("vrp-inventory:setWeaponState", player, weaponState[user_id])
	end)
end

vRPin.removeWeapon = function(weapon)
	local player = source
	local user_id = vRP.getUserId({player})

	if not user_id then return end
	INclient.getState(player, {"ammo"}, function(x)

		local ammoItem = Config.Items[string.upper(weapon)][5]
		if ammoItem and ((x?.ammo or 0) > 0) then
			vRP.giveInventoryItem({user_id, ammoItem, x.ammo})
		end
	end)
end

vRP.defInventoryItem({"lanterna", "Lanterna", "Lanterna este folosita pentru a imbunatatii vizibilitatea in momentul folosirii armei de foc pe timp de noapte", function(args)
	local choices = {}
	local idname = args[1]
	
	choices["Foloseste"] = {function(player,choice)
	  local user_id = vRP.getUserId({player})
	  if user_id then
		INclient.getEquipedWeapon(player, {}, function(uWeap)
		  if not uWeap then return vRPclient.notify(player, {"Nu ai nici o arma in mana."}) end
		  if GetHashKey(uWeap) ~= -1569615261 then
			if vRP.tryGetInventoryItem({user_id, "lanterna", 1, true}) then


			  Citizen.CreateThread(function()

				if not weaponState[user_id][uWeap] then weaponState[user_id][uWeap] = {} end
				if not weaponState[user_id][uWeap].attach then weaponState[user_id][uWeap].attach = {} end
				weaponState[user_id][uWeap].attach[#weaponState[user_id][uWeap].attach+1] = "Flashlight"
				INclient.addAttachment(player, {"Flashlight"})
			  end)
			end
		  else
			vRPclient.notify(player, {"Poti pune acest atasament doar pe o arma!"})
		  end
		end)
	  end
	end}
	return choices
end, 0.1})

vRP.defInventoryItem({"scope", "Tinta Laser", "", function(args)
	local choices = {}
	local idname = args[1]
	
	choices["Foloseste"] = {function(player,choice)
	  local user_id = vRP.getUserId({player})
	  if user_id then
		INclient.getEquipedWeapon(player, {}, function(uWeap)
		  if not uWeap then return vRPclient.notify(player, {"Nu ai nici o arma in mana."}) end
		  if GetHashKey(uWeap) ~= -1569615261 then
			if vRP.tryGetInventoryItem({user_id, "scope", 1, true}) then
			  vRPclient.playAnim(player, {true,{{"mp_arresting","a_uncuff",1}},false})

			  Citizen.CreateThread(function()

				
				if not weaponState[user_id][uWeap] then weaponState[user_id][uWeap] = {} end
				if not weaponState[user_id][uWeap].attach then weaponState[user_id][uWeap].attach = {} end
				weaponState[user_id][uWeap].attach[#weaponState[user_id][uWeap].attach+1] = "Scope"
				INclient.addAttachment(player, {"Scope"})
			  end)
			end
		  else
			vRPclient.notify(player, {"Poti pune acest atasament doar pe o arma!"})
		  end
		end)
	  end
	end}
	return choices
end, 0.1})

vRP.defInventoryItem({"grip", "Grip", "", function(args)
	local choices = {}
	local idname = args[1]
	
	choices["Foloseste"] = {function(player,choice)
	  local user_id = vRP.getUserId({player})
	  if user_id then
		INclient.getEquipedWeapon(player, {}, function(uWeap)
		  if not uWeap then return vRPclient.notify(player, {"Nu ai nici o arma in mana."}) end
		  if GetHashKey(uWeap) ~= -1569615261 then
			if vRP.tryGetInventoryItem({user_id, "grip", 1, true}) then
			  vRPclient.playAnim(player, {true,{{"mp_arresting","a_uncuff",1}},false})

			  Citizen.CreateThread(function()
				-- Citizen.Wait(1000)
				
				if not weaponState[user_id][uWeap] then weaponState[user_id][uWeap] = {} end
				if not weaponState[user_id][uWeap].attach then weaponState[user_id][uWeap].attach = {} end
				weaponState[user_id][uWeap].attach[#weaponState[user_id][uWeap].attach+1] = "Grip"
				INclient.addAttachment(player, {"Grip"})
			  end)
			end
		  else
			vRPclient.notify(player, {"Poti pune acest atasament doar pe o arma!"})
		  end
		end)
	  end
	end}
	return choices
end, 0.1})

vRP.defInventoryItem({"suppressor", "Suppressor", "", function(args)
	local choices = {}
	local idname = args[1]
	
	choices["Foloseste"] = {function(player,choice)
	  local user_id = vRP.getUserId({player})
	  if user_id then
		INclient.getEquipedWeapon(player, {}, function(uWeap)
		  if not uWeap then return vRPclient.notify(player, {"Nu ai nici o arma in mana."}) end
		  if GetHashKey(uWeap) ~= -1569615261 then
			if vRP.tryGetInventoryItem({user_id, "suppressor", 1, true}) then
			  vRPclient.playAnim(player, {true,{{"mp_arresting","a_uncuff",1}},false})

			  Citizen.CreateThread(function()
				-- Citizen.Wait(1000)
				
				if not weaponState[user_id][uWeap] then weaponState[user_id][uWeap] = {} end
				if not weaponState[user_id][uWeap].attach then weaponState[user_id][uWeap].attach = {} end
				weaponState[user_id][uWeap].attach[#weaponState[user_id][uWeap].attach+1] = "Suppressor"
				-- print("weapon add", user_id, uWeap)
				-- print("adaugat", json.encode(weaponState[user_id]))
				INclient.addAttachment(player, {"Suppressor"})
			  end)
			end
		  else
			vRPclient.notify(player, {"Poti pune acest atasament doar pe o arma!"})
		  end
		end)
	  end
	end}
	return choices
end, 0.1})

vRP.defInventoryItem({"extended", "Extended Magazine", "", function(args)
	local choices = {}
	local idname = args[1]
	
	choices["Foloseste"] = {function(player,choice)
	  local user_id = vRP.getUserId({player})
	  if user_id then
		INclient.getEquipedWeapon(player, {}, function(uWeap)
		  if not uWeap then return vRPclient.notify(player, {"Nu ai nici o arma in mana."}) end
		  if GetHashKey(uWeap) ~= -1569615261 then
			if vRP.tryGetInventoryItem({user_id, "extended", 1, true}) then
			  vRPclient.playAnim(player, {true,{{"mp_arresting","a_uncuff",1}},false})

			  Citizen.CreateThread(function()
				-- Citizen.Wait(1000)
				
				if not weaponState[user_id][uWeap] then weaponState[user_id][uWeap] = {} end
				if not weaponState[user_id][uWeap].attach then weaponState[user_id][uWeap].attach = {} end
				weaponState[user_id][uWeap].attach[#weaponState[user_id][uWeap].attach+1] = "Extended"
				INclient.addAttachment(player, {"Extended"})
			  end)
			end
		  else
			vRPclient.notify(player, {"Poti pune acest atasament doar pe o arma!"})
		  end
		end)
	  end
	end}
	return choices
end, 0.1})

exports("resetHotbars",function(user_id)
	if not user_id then return end;
	if not Hotbars[user_id] then Hotbars[user_id] = {} end;
	Hotbars[user_id] = {};
	weaponState[user_id] = {}
end)
-- RegisterServerEvent('resetHotbars')

function vRPin.requestPutHotbar(idname, amount, slot, from)
	local user_id = vRP.getUserId({source})
	local player = vRP.getUserSource({user_id})
	if user_id ~= nil then
		if from ~= nil then
			Hotbars[user_id][from] = nil
		end

		Hotbars[user_id][slot] = idname

		INclient.loadPlayerInventory(player)
	end
end

function vRPin.requestRemoveHotbar(slot)
	local user_id = vRP.getUserId({source})
	local player = vRP.getUserSource({user_id})
	if user_id ~= nil then
		Hotbars[user_id][slot] = nil
		INclient.loadPlayerInventory(player)
	end
end

AddEventHandler("vRP:playerLeave", function(user_id, _, fs)
	if not fs then
		Hotbars[user_id] = nil
	end
end)

function vRPin.useHotbarItem(slot)
	local player = source
	local user_id = vRP.getUserId({player})

	if user_id ~= nil and Hotbars[user_id] ~= nil then
		local idname = Hotbars[user_id][slot]
		if idname ~= nil then
			vRPin.requestItemUse(idname)
			local amount = vRP.getInventoryItemAmount({user_id,idname})
			if amount < 1 then
				Hotbars[user_id][slot] = nil
			end
		end
	end
end

function vRPin.getHotbarItems(player)
	local user_id = vRP.getUserId({player})
	if user_id ~= nil then
		local hotbarItems = {}
		if Hotbars[user_id] ~= nil then
			for slot, idname in pairs(Hotbars[user_id]) do
				local item_name, description = vRP.getItemDefinition({idname})
				local amount = vRP.getInventoryItemAmount({user_id,idname})
				if amount > 0 then
					hotbarItems[#hotbarItems+1] = {
						label = item_name,
						count = amount,
						description = description,
						name = idname,
						slot = slot
					}
				end
			end
		end

		return hotbarItems
	end
end

local portoafa = {
	["portarma"] = {
		label = "Permis Port Arma",
		count = 1,
		description = "Permisul tau port arma personal.",
		name = "portarma",
	};

	["permis"] = {
		label = "Permis Auto",
		count = 1,
		description = "",
		name = "permis",
	};
}


function vRPin.getBuzunarData()
	local player = source
	local user_id = vRP.getUserId({player})
	if user_id then
		local data = vRP.getUserDataTable({user_id})
		local dataTable = {}
		if data and data.inventory then
			-- dataTable[#dataTable+1] = {}
			table.insert(dataTable, {
				label = "Buletin",
				count = 1,
				description = "Buletin-ul tau personal.",
				name = "Buletin",
			})

			-- print(json.encode(data.licenses))

			if data.licenses then
				for idname in pairs(data.licenses) do
					if portoafa[idname] then
						table.insert(dataTable, portoafa[idname])
					end
				end
			end

			return dataTable
		end
	end
end

function vRPin.closeInventory(type)
	local player = source
	local user_id = vRP.getUserId({player})
	if not user_id then return end
		vRPclient.stopAnim(player, {false})
		if vTypes[user_id] ~= nil then
			vRPclient.vc_closeDoor(vTypes[user_id][1], {vTypes[user_id][2],5})
			vTypes[user_id] = nil
		end

	openInventories[user_id] = nil
end



function vRPin.inventoryOpened(player)
	local user_id = vRP.getUserId({player})
	if user_id ~= nil then
		vRPclient.getNearestOwnedVehicle(player,{3.5},function(found, vname, vtype)
			if found and vname ~= "" then
				INclient.isIsideACar(player, {}, function(inside)
					if inside then
						openGlovebox(player, user_id, user_id, vname)
						return
					else
						openTrunk(player, user_id, user_id, vname, vtype)
						return
					end
				end)
			else
				INclient.openInventory(player, {"drop"})
			end
		end)
	end
end

function vRPin.openGlovebox(vname)
	local player = source
	local user_id = vRP.getUserId({player})
	if not user_id then return end
	local id = "glovebox:user-" .. user_id .. ":" .. string.lower(vname)
	if isChestFree(id) then
		openInventories[user_id] = id
		INclient.openInventory(player, {"glovebox"})
		vRPin.getChestItems(id, player)
		vRPclient.playAnim(player,{true,{{"mini@repair","fixing_a_player",1}},true})
	else
		vRPclient.notify(player,{"Torpedoul este deja deschis!"})
	end
end

RegisterServerEvent('sxint$oferaBani',function()
	local player = source
	local user_id = vRP.getUserId({player})
	if user_id then
	  vRPclient.getNearestPlayer(player,{10},function(nplayer)
		if nplayer ~= nil then
		  local nuser_id = vRP.getUserId({nplayer})
		  if nuser_id ~= nil then
			vRP.prompt({player,"Ofera bani","",function(_, amount)
			  local amount = parseInt(amount)
			  if amount > 2000000 then return vRPclient.notify(player, {"Nu poti oferi mai mult de 2.000.000$ cash!"}) end;
			  if amount > 0 and vRP.tryPayment({user_id,amount}) then
				vRP.giveMoney({nuser_id,amount})
				vRPclient.notify(player,{"Ai oferit $"..vRP.formatMoney{amount}})
				vRPclient.notify(nplayer,{"Ai primit: $"..vRP.formatMoney{amount}});
			

			else
				vRPclient.notify(player,{"Nu ai bani suficienti!"})
			  end
			end})
		  else
			vRPclient.notify(player,{"Nici un jucator prin jurul tau!"})
		  end
		else
		  vRPclient.notify(player,{"Nici un jucator prin jurul tau!"})
		end
	  end)
	end
end)

function vRPin.getInventoryItems(player)
	local user_id = vRP.getUserId({player})
	local data = vRP.getUserDataTable({user_id})

	local weight = vRP.getInventoryWeight({user_id})
	local max_weight = vRP.getInventoryMaxWeight({user_id})

	local items = {}
	local hotbarItems = {}

	if Hotbars[user_id] == nil then
		Hotbars[user_id] = {}
	end
	if not data then data = {} end;
	if not data.inventory then data.inventory = {} end;

	for k,v in pairs(data.inventory) do 
		local item_name, description, weight = vRP.getItemDefinition({k})
		local found = false

		if item_name ~= nil then
			for slot, idname in pairs(Hotbars[user_id]) do
				if idname == k then
					found = true
					hotbarItems[#hotbarItems+1] = {
						label = item_name,
						count = v.amount,
						description = description,
						name = idname,
						weight = weight,
						slot = slot
					}
				end
			end

			if not found then
				items[#items+1] = {
					label = item_name,
					count = v.amount,
					description = description,
					weight = weight,
					name = k
				}
			end
        end

		::skip::
    end

    local money = vRP.getMoney({user_id})
    return items, hotbarItems, weight, max_weight, money
end

function vRPin.getAllInventoryItems(player)
	local player = player
	local user_id = vRP.getUserId{player}
	if not user_id then return end
	
	local data = vRP.getUserDataTable({user_id})
	local weight = vRP.getInventoryWeight({user_id})
	local max_weight = vRP.getInventoryMaxWeight({user_id})
	local items = {}

	for k,v in pairs(data.inventory) do 
		local item_name, description, weight = vRP.getItemDefinition({k})
		if item_name then
			items[#items+1] = {
				label = item_name,
				count = v.amount,
				description = description,
				weight = weight,
				name = k
			}
		end
    end

	return items, weight, max_weight
end

CreateThread(function()
	for k,v in pairs(Config.Items or {}) do
		vRP.defInventoryItem({k,v[1],v[2],false,v[4]})
	end
end)