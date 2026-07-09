if Config.Framework ~= "esx" and not (
    Config.Framework == "auto" and 
    GetResourceState('es_extended'):match('start') 
) then return end


Framework = {}
Framework.Name = "ESX"
Framework.Resource = 'es_extended'


Framework.GetPlayerJob = function ()
    local ESX = exports[Framework.Resource]:getSharedObject()
    return ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name or nil
end