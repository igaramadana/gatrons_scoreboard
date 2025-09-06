local config = require 'config.server'
GlobalState.illegalActions = config.illegalActions

lib.callback.register('gatrons_scoreboard:server:getScoreboardData', function()
    local totalPlayers = 0
    local policeCount = 0
    local ambulanceCount = 0
    local mechanicCount = 0
    local onDutyAdmins = {}

    local jobCounts = {
        police = 0,
        ambulance = 0,
        mechanic = 0,
        government = 0,
    }

    for _, v in pairs(exports.qbx_core:GetQBPlayers()) do
        if v then
            totalPlayers += 1

            local jobName = v.PlayerData.job.name
            if v.PlayerData.job.onduty then
                if jobName == 'police' then
                    policeCount += 1
                    jobCounts.police += 1
                elseif jobName == 'ambulance' then
                    ambulanceCount += 1
                    jobCounts.ambulance += 1
                elseif jobName == 'mechanic' then
                    mechanicCount += 1
                elseif jobName == 'government' or jobName == 'gov' then
                    jobCounts.government += 1
                end
            end

            onDutyAdmins[v.PlayerData.source] = IsPlayerAceAllowed(v.PlayerData.source, 'admin') and v.PlayerData.optin and
                true or nil
        end
    end

    return totalPlayers, policeCount, ambulanceCount, mechanicCount, onDutyAdmins, jobCounts
end)

local function setActivityBusy(name, bool)
    local illegalActions = GlobalState.illegalActions
    illegalActions[name].busy = bool
    GlobalState.illegalActions = illegalActions
end

---@deprecated use the setActivityBusy export instead
RegisterNetEvent('qb-scoreboard:server:SetActivityBusy', setActivityBusy)
exports('SetActivityBusy', setActivityBusy)

RegisterServerEvent('gatrons_scoreboard:server:closeScoreboard')
AddEventHandler('gatrons_scoreboard:server:closeScoreboard', function()
end)

-- API untuk release focus
RegisterServerEvent('gatrons_scoreboard:server:releaseFocus')
AddEventHandler('gatrons_scoreboard:server:releaseFocus', function(source)
    -- Trigger client event untuk melepas focus
    TriggerClientEvent('gatrons_scoreboard:client:releaseFocus', source)
end)
