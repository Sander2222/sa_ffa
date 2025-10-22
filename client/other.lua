CreateThread(function()
    if Config.NPC.active then
        -- Wait for framework to be ready
        while not FrameworkName do
            Wait(100)
        end
          
        RequestModel(GetHashKey(Config.NPC.model))
        while not HasModelLoaded(GetHashKey(Config.NPC.model)) do
            Wait(15)
        end

        local ped = CreatePed(4, GetHashKey(Config.NPC.model), Config.EnterCoords[1], Config.EnterCoords[2], Config.EnterCoords[3] - 1, 3374176, false, true)
        SetEntityHeading(ped, Config.NPC.heading)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        exports.ox_target:addModel(Config.NPC.model, {
            {
                distance = 2,
                onSelect = function()
                    print("^2[DEBUG] ox_target triggered, calling FFAUISearch()^7")
                    FFAUISearch()
                end,
                icon = "fa-solid fa-skull",
                label = 'Open deathmatch',
            },
        })
    
    end

    if Config.Blip.active then
        local blip = AddBlipForCoord(Config.EnterCoords[1], Config.EnterCoords[2], Config.EnterCoords[3])
        SetBlipSprite(blip, Config.Blip.id)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blip.scale)
        SetBlipColour(blip, Config.Blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Blip.text)
        EndTextCommandSetBlipName(blip)
    end
end)



CreateThread(function()
    while Config.Sphere.Active do
        Wait(1)

        if IsInDimension then
            DrawSphere(ActiveMapInfo.ActiveMapCenter.x, ActiveMapInfo.ActiveMapCenter.y, ActiveMapInfo.ActiveMapCenter.z, ActiveMapInfo.ActiveMapRadius + .0, Config.Sphere.r, Config.Sphere.g, Config.Sphere.b, Config.Sphere.opacity)
        else
            Wait(1000)
        end
    end
end)

CreateThread(function()
    while Config.DisableRadar do 
        if IsInDimension then
            DisplayRadar(false)
            Wait(1)
        else
            Wait(1000)
        end
    end
end)

if Config.Debug then

    RegisterCommand('kills', function(source, args)
        PlayerStats.kills = args[1]
    end)

    RegisterCommand('deaths', function(source, args)
        PlayerStats.deaths = args[1]
    end)

    RegisterCommand('game', function(source, args)
        print(json.encode(ActiveClientGame, {indent = true}))
    end)

    if Config.Debug then
        RegisterCommand('2', function(source, args)
            FFAUISearch()
        end)
        Wait(1)
    end
end


function ChangeBlipState(State)
    if Config.DisableBlip then
        local blips = {}
        for k = 0, 826, 1 do -- build 2372
            local blip = GetFirstBlipInfoId(k)
            if DoesBlipExist(blip) then
                table.insert(blips, blip)
                while true do
                    local blip = GetNextBlipInfoId(k)
                    if DoesBlipExist(blip) then
                        table.insert(blips, blip)
                    else
                        break
                    end
                end
            end
        end
        
        if State == 'hide' then
            for k, v in pairs(blips) do
                SetBlipDisplay(v, 0)
            end
        elseif State == 'show' then
            for k, v in pairs(blips) do
                SetBlipDisplay(v, 2)
            end
        end
    end
end

CreateThread(function()
    while true do
        if IsInDimension then
            UpdateKDA(PlayerStats.deaths, PlayerStats.kills)
            Wait(100)
        else 
            Wait(2000)
        end
        Wait(1)
    end
end)

if FrameworkName == 'ESX' then
    AddEventHandler('esx:onPlayerDeath', function(data)
        Config.AfterDeath(data)
    end)
elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
    AddEventHandler('gameEventTriggered', function(name, args)
        if name == 'CEventNetworkEntityDamage' then
            local victim = args[1]
            local attacker = args[2]
            if victim == PlayerPedId() and IsEntityDead(victim) then
                local data = {
                    killerServerId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(attacker))
                }
                Config.AfterDeath(data)
            end
        end
    end)
end