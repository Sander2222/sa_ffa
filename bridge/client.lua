Framework = {}
FrameworkName = nil

local function DetectFramework()
    if GetResourceState('es_extended') == 'started' then
        FrameworkName = 'ESX'
        if Config.UseESX12 then
            ESX = exports["es_extended"]:getSharedObject()
        else
            ESX = exports["es_extended"]:getSharedObject()
        end
        return true
    elseif GetResourceState('qbx_core') == 'started' then
        FrameworkName = 'QBox'
      QBCore = exports['qb-core']:GetCoreObject()
        return true
    elseif GetResourceState('qb-core') == 'started' then
        FrameworkName = 'QBCore'
        QBCore = exports['qb-core']:GetCoreObject()
        return true
    end
    return false
end

CreateThread(function()
    if not DetectFramework() then
        print('^1[ERROR] No supported framework detected! Please install ESX, QBCore, or QBox^7')
        return
    end
    print('^2[sa_ffa] Framework detected: ' .. FrameworkName .. '^7')
end)

function Framework.ShowNotification(message)
    if FrameworkName == 'ESX' then
        ESX.ShowNotification(message)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        QBCore.Functions.Notify(message, 'primary')
    end
end

function Framework.ShowHelpNotification(message)
    if FrameworkName == 'ESX' then
        ESX.ShowHelpNotification(message)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        exports['qb-core']:DrawText(message, 'left')
    end
end

function Framework.Teleport(ped, coords, callback)
    if FrameworkName == 'ESX' then
        ESX.Game.Teleport(ped, coords, callback)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, false)
        if callback then callback() end
    end
end

function Framework.TriggerCallback(name, cb, ...)
    if FrameworkName == 'ESX' then
        ESX.TriggerServerCallback(name, cb, ...)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        QBCore.Functions.TriggerCallback(name, cb, ...)
    end
end
