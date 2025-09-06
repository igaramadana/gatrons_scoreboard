local config = require 'config.client'
local isScoreboardOpen, onDutyAdmins

local function shouldShowPlayerId(targetServerId)
    if config.idVisibility == 'all' then return true end
    if onDutyAdmins[cache.serverId] then return true end
    if config.idVisibility == 'admin_only' then return false end
    if config.idVisibility == 'admin_excluded' and onDutyAdmins[targetServerId] then return false end
    return true
end

local function drawPlayerNumbers()
    CreateThread(function()
        while isScoreboardOpen do
            local players = cache('nearbyPlayers', function()
                local p = lib.getNearbyPlayers(GetEntityCoords(cache.ped), config.visibilityDistance, true)

                for i = #p, 1, -1 do
                    p[i].serverId = GetPlayerServerId(p[i].id)

                    if not shouldShowPlayerId(p[i].serverId) then
                        p[i] = p[#p]
                        p[#p] = nil
                    end
                end

                return p
            end, 1000)

            for i = 1, #players do
                local player = players[i]
                local pedCoords = GetEntityCoords(player.ped)
                qbx.drawText3d({
                    text = '[' .. player.serverId .. ']',
                    coords = vec3(pedCoords.x, pedCoords.y, pedCoords.z + 1.0),
                })
            end
            Wait(0)
        end
    end)
end

-- Command

local function openScoreboard()
    local players, police, ambulance, mechanic, admins, jobCounts = lib.callback.await(
        'gatrons_scoreboard:server:getScoreboardData')
    onDutyAdmins = admins

    SendNUIMessage({
        action = 'open',
        players = players,
        maxPlayers = config.maxPlayers,
        requiredCops = GlobalState.illegalActions,
        currentCops = police,
        currentAmbulance = ambulance,
        currentMechanic = mechanic,
        jobCounts = jobCounts
    })

    isScoreboardOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    drawPlayerNumbers()
end

local function closeScoreboard()
    SendNUIMessage({
        action = 'close',
    })

    isScoreboardOpen = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    DisplayRadar(true)

    -- Enable semua kontrol player
    EnableAllControlActions(0)
end

if config.toggle then
    lib.addKeybind({
        name = 'scoreboard',
        description = 'Open Scoreboard',
        defaultKey = config.openKey,
        onPressed = function()
            if isScoreboardOpen then
                closeScoreboard()
            else
                openScoreboard()
            end
        end,
    })
else
    lib.addKeybind({
        name = 'scoreboard',
        description = 'Open Scoreboard',
        defaultKey = config.openKey,
        onPressed = openScoreboard,
        onReleased = closeScoreboard
    })
end

-- Register NUI callback untuk handle close dari UI
RegisterNUICallback('closeUI', function(_, cb)
    closeScoreboard()
    cb('ok')
end)

-- Thread untuk memastikan input game tidak terganggu
CreateThread(function()
    while true do
        if isScoreboardOpen then
            -- Hanya nonaktifkan kontrol kamera, biarkan movement tetap aktif
            DisableControlAction(0, 1, true)   -- Disable camera movement (mouse look)
            DisableControlAction(0, 2, true)   -- Disable camera movement (controller look)
            DisableControlAction(0, 106, true) -- Disable vehicle mouse control

            -- Pastikan kontrol movement tetap aktif
            EnableControlAction(0, 30, true) -- A/D
            EnableControlAction(0, 31, true) -- W/S
            EnableControlAction(0, 32, true) -- W
            EnableControlAction(0, 33, true) -- S
            EnableControlAction(0, 34, true) -- A
            EnableControlAction(0, 35, true) -- D
            EnableControlAction(0, 21, true) -- Sprint
            EnableControlAction(0, 22, true) -- Jump
            EnableControlAction(0, 23, true) -- Enter vehicle
            EnableControlAction(0, 75, true) -- Exit vehicle
        else
            Wait(500)
        end
        Wait(0)
    end
end)

-- Threads

CreateThread(function()
    Wait(1000)
    local actions = {}
    for k, v in pairs(GlobalState.illegalActions) do
        actions[k] = v.label
    end
    SendNUIMessage({
        action = 'setup',
        items = actions
    })
end)

-- Event untuk melepas focus dari server
RegisterNetEvent('gatrons_scoreboard:client:releaseFocus', function()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    isScoreboardOpen = false
    DisplayRadar(true)
    EnableAllControlActions(0)
end)
