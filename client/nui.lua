local AllGames = {}

function FFAUISearch()
    Framework.TriggerCallback('sa_ffa:GetAllGames', function(ActiveGames)
        AllGames = ActiveGames
        SetNuiFocus(true, true)
        SendNUIMessage({
            state = 'show', 
            type = 'search',
            notify = Config.UseUINotify
        })
        local PlayerCount = 0
        for k, v in ipairs(ActiveGames) do
            PlayerCount = PlayerCount + v.Players
        end

        local GameCount = 0
        for k, v in ipairs(ActiveGames) do
            if v.PreBuild ~= 1 then
                GameCount = GameCount + 1
            end
        end

        SendNUIMessage({
            state = 'add',
            type = 'LoadData',
            GameCount = GameCount,
            PlayerCount = PlayerCount
        })

        local CreatedGames = 0
        for i,v in ipairs(ActiveGames) do
            if v.PreBuild == 1 then
                local MapName, ModusName  = GiveNamesBack(v.Modus, v.Map)

                SendNUIMessage({
                    state = 'add',
                    type = 'searchprebuild',
                    players = v.Players,
                    maxplayers = v.MaxPlayer,
                    map = MapName,
                    name = v.Name,
                    mode = ModusName
                })
                CreatedGames = CreatedGames + 1
            end
        end

        if CreatedGames == #ActiveGames then
            SendNUIMessage({
                state = 'add',
                type = 'nogamessearch'
            })
        end

        if #ActiveGames > 0 then
        -- Add Games to Gamelist
        for i, v in ipairs(ActiveGames) do
            if v.PreBuild == 0 then
                local MapName, ModusName  = GiveNamesBack(v.Modus, v.Map)

                while ModusName == nil and MapName == nil do
                    Wait(1)
                end

                SendNUIMessage({
                    state = 'add',
                    type = 'search',
                    players = v.Players,
                    maxplayers = v.MaxPlayer,
                    password = v.Password,
                    map = MapName,
                    name = v.Name,
                    modus = ModusName
                })
            end
        end
        else
            SendNUIMessage({
                state = 'add',
                type = 'nogamessearch'
            })
        end

        --Add Mode
        for i, v in ipairs(Config.Modus) do
            local title = string.gsub(v.Name, "%s", "")
            SendNUIMessage({
                state = "add",
                type = "create",
                status = "modus",
                ModeNumber = i,
                ModeName = v.Name,
                Icon = v.Icon,
                Title = title
            })
        end

        --Add Maps
        for i, v in ipairs(Config.Maps) do
            SendNUIMessage({
                state = "add",
                type = "create",
                status = "maps",
                MapNumber = i,
                ModeName = v.Name,
                MapMaxPlayer = v.MaxPlayer
            })
        end
    end)
end

--search Callback
RegisterNUICallback('JoinSearchedMatch', function(data, cb)
    for i, v in ipairs(AllGames) do
        if data.Game == v.Name then
            TriggerServerEvent("sa_ffa:JoinGameServer", v)
            AllGames = {}
        end
    end
    cb('ok')
end)

--Exit
RegisterNUICallback('exit', function(data, cb)
    SendNUIMessage({
        state = 'close'
    })
    Wait(50)
    SetNuiFocus(false, false)
    print("^2[DEBUG] NUI focus cleared^7")
    cb('ok')
end)

RegisterNUICallback('JoinPreBuild', function(data, cb)
    for i, v in ipairs(AllGames) do
        if data.Game == v.Name then
            TriggerServerEvent("sa_ffa:JoinGameServer", v)
            AllGames = {}
        end
    end
    cb('ok')
end)

function UpdateTimerUI(timemin, timesec)
    SendNUIMessage({
        state = 'add',
        type = 'changetimer',
        timemin = timemin,
        timesec = timesec
    }) 
end

function UpdateTimerUIPreBuild()
    SendNUIMessage({
        state = 'add',
        type = 'changetimerprebuild'
    }) 
end

RegisterNUICallback('notify', function(data, cb)
    Config.SendNotifyClient(data.Message)
    cb('ok')
end)

RegisterNUICallback('CreateGame', function(data, cb)

    if not IsInDimension then
        SetNuiFocus(false, false)
        SendNUIMessage({
            state = 'close'
        })
        TriggerServerEvent('sa_ffa:CreateGame', data)
    else
        Config.SendNotifyClient(Config.Local['AlreadyInLobby'])
    end
    cb('ok')
end)

function UpdateKDA(Death, Kill, Name)
        SendNUIMessage({
        state = 'add',
        type = 'score',
        death = Death,
        kill = Kill
    })
end

function ChangeClientscoreboard(State)
    SendNUIMessage({
        state = State,
        type = 'score'
    })
end

--Please dont ask
function GiveNamesBack(Modus, Map)
    local MapName, ModusName

    for i,v in ipairs(Config.Modus) do
        if v.Name == Config.Modus[Modus].Name then
            ModusName = v.Name
        end
    end

    for i,v in ipairs(Config.Maps) do
        if v.Name == Config.Maps[Map].Name then
            MapName = v.Name
        end
    end

    while MapName == nil and ModusName == nil do
        Wait(0)
    end

    return MapName, ModusName
end

exports('FFAUISearch', FFAUISearch)