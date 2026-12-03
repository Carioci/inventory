RegisterNUICallback("BuyItem", function(data, cb)
    local itemName = type(data.item) == "string" and data.item or (data.item and data.item.name)
    local amount = tonumber(data.amount) or tonumber(data.number) or 1
    if itemName and amount > 0 then
        INserver.buyItem({itemName, amount})
    end
    cb("ok")
end)
function Draw3DText(coords, text)
    SetDrawOrigin(coords)
	SetTextScale(0.35, 0.35)
	SetTextFont(4)
	SetTextEntry('STRING')
	SetTextCentre(1)
	AddTextComponentString(text)
	DrawText(0.0, 0.0)
	DrawRect(0.0, 0.0125, 0.03 + text:gsub('~.-~', ''):len() / 360, 0.03, 25, 25, 25, 140)
	ClearDrawOrigin()
end


Citizen.CreateThread(function ()
    for name, shop in pairs(Config.Shops) do
        for _, position in pairs(shop.positions) do
            vRP.addBlip({position.x,position.y,position.z,shop.blipId,shop.blipColor,name})
        end
    end

    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)

        for name, shop in pairs(Config.Shops) do
            for _, pos in pairs(shop.positions) do
                if #(pedCoords - pos) < 5.0 then
                    wait = 1
                    DrawMarker(shop.markerId,pos.x,pos.y,pos.z-0.95,0,0,0,0,0,0,1.0,1.0,1.0,shop.markerColor[1],shop.markerColor[2],shop.markerColor[3],255,false, false, false, true, false, false, false)
                    if #(pedCoords - pos) <= 1.0 then
                        Draw3DText(pos, "Apasa [E]~w~ pentru a deschide " .. name)
                        if IsControlJustPressed(0, 51) then
                            INserver.openShop({name, pos})
                        end
                    end
                end
            end
        end

        Citizen.Wait(wait)
    end
end)