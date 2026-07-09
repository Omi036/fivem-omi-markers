if Config.Framework ~= "qb" and not (
    Config.Framework == "auto" and (
        GetResourceState('qbx_core'):match('start') or
        GetResourceState('qb-core'):match('start')
    )
) then return end


Framework = {}
Framework.Name = "QB"
Framework.Resource = GetResourceState('qbx_core'):match('start') and 'qbx_core' or 'qb-core'


Framework.GetPlayerJob = function ()
    local QBCore = exports[Framework.Resource]:GetCoreObject()
    local playerData = QBCore.Functions.GetPlayerData()
    return playerData and playerData.job and playerData.job.name or nil
end