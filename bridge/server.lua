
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

function Framework.GetPlayer(source)
    if FrameworkName == 'ESX' then
        return ESX.GetPlayerFromId(source)
    elseif FrameworkName == 'QBCore' then
        return QBCore.Functions.GetPlayer(source)
    elseif FrameworkName == 'QBox' then
        return exports.qbx_core:GetPlayer(source)
    end
end

function Framework.GetIdentifier(Player)
    if FrameworkName == 'ESX' then
        return Player.getIdentifier()
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        return Player.PlayerData.citizenid
    end
end

function Framework.GetName(Player)
    if FrameworkName == 'ESX' then
        return Player.getName()
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        return Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    end
end

function Framework.GetLoadout(Player)
    if FrameworkName == 'ESX' then
        return Player.getLoadout()
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        local weapons = {}
        local playerWeapons = Player.PlayerData.items
        for k, v in pairs(playerWeapons) do
            if v.type == 'weapon' then
                table.insert(weapons, {
                    name = v.name,
                    ammo = v.info.ammo or 0,
                    components = v.info.attachments or {}
                })
            end
        end
        return weapons
    end
end

function Framework.RemoveWeapon(Player, weapon)
    if FrameworkName == 'ESX' then
        Player.removeWeapon(weapon)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        Player.Functions.RemoveItem(weapon, 1)
    end
end

function Framework.AddWeapon(Player, weapon, ammo)
    if FrameworkName == 'ESX' then
        Player.addWeapon(weapon, ammo or 0)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        Player.Functions.AddItem(weapon, 1, false, {ammo = ammo or 0})
    end
end

function Framework.AddWeaponAmmo(Player, weapon, ammo)
    if FrameworkName == 'ESX' then
        Player.addWeaponAmmo(weapon, ammo)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        local weaponItem = Player.Functions.GetItemByName(weapon)
        if weaponItem then
            weaponItem.info.ammo = (weaponItem.info.ammo or 0) + ammo
            Player.Functions.SetInventory(Player.PlayerData.items)
        end
    end
end

function Framework.AddWeaponComponent(Player, weapon, component)
    if FrameworkName == 'ESX' then
        Player.addWeaponComponent(weapon, component)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        local weaponItem = Player.Functions.GetItemByName(weapon)
        if weaponItem then
            if not weaponItem.info.attachments then
                weaponItem.info.attachments = {}
            end
            table.insert(weaponItem.info.attachments, component)
            Player.Functions.SetInventory(Player.PlayerData.items)
        end
    end
end

function Framework.ShowNotification(source, message)
    if FrameworkName == 'ESX' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            xPlayer.showNotification(message)
        end
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        TriggerClientEvent('QBCore:Notify', source, message, 'primary')
    end
end

function Framework.RegisterCallback(name, cb)
    if FrameworkName == 'ESX' then
        ESX.RegisterServerCallback(name, cb)
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        QBCore.Functions.CreateCallback(name, cb)
    end
end

function Framework.GetPlayerDataFromDB(identifier)
    if FrameworkName == 'ESX' then
        return MySQL.query.await('SELECT firstname, lastname FROM users WHERE identifier = ?', {identifier})
    elseif FrameworkName == 'QBCore' or FrameworkName == 'QBox' then
        return MySQL.query.await('SELECT JSON_EXTRACT(charinfo, "$.firstname") as firstname, JSON_EXTRACT(charinfo, "$.lastname") as lastname FROM players WHERE citizenid = ?', {identifier})
    end
end
