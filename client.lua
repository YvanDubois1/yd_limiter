-- ============================================================
--  LIMITEUR DE VITESSE  (config dans config.lua)
--  Utilise RegisterKeyMapping : pas de conflit avec un autre script,
--  et chaque joueur peut changer les touches dans les parametres FiveM.
-- ============================================================

local MS_TO_UNIT = yd.useMph and 2.236936 or 3.6
local UNIT_LABEL = yd.useMph and 'mph' or 'km/h'

local limiterActive = false
local limitSpeed    = yd.minimumspeed
local limitedVeh    = 0

local screenMsg, screenMsgUntil = nil, 0
local holding = 0          -- 0 = rien, 1 = monte, -1 = descend
local holdStart, lastRepeat = 0, 0

-- Accepte aussi les anciens codes numeriques (83, 172, 173...) en les convertissant
local KEY_NAMES = {
    [83] = 'EQUALS', [84] = 'MINUS', [172] = 'UP', [173] = 'DOWN',
    [174] = 'LEFT', [175] = 'RIGHT', [10] = 'PAGEUP', [11] = 'PAGEDOWN',
    [288] = 'F1', [289] = 'F2', [170] = 'F3', [166] = 'F5', [167] = 'F6', [168] = 'F7',
}

local function keyName(k, fallback)
    if type(k) == 'number' then return KEY_NAMES[k] or fallback end
    return k or fallback
end

local KEY_TOGGLE = keyName(yd.key,     'EQUALS')
local KEY_UP     = keyName(yd.keyup,   'UP')
local KEY_DOWN   = keyName(yd.keydown, 'DOWN')

-- ------------------------------------------------------------
-- Utilitaires
-- ------------------------------------------------------------

local function dbg(...)
    if yd.debug then print('[speed_limiter]', ...) end
end

local function notify(msg)
    screenMsg, screenMsgUntil = msg, GetGameTimer() + 3000
end

local function drawText(text, y, scale)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(255, 255, 255, 220)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.5, y)
end

local function getDriverVehicle()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then return 0 end
    local veh = GetVehiclePedIsIn(ped, false)
    if GetPedInVehicleSeat(veh, -1) ~= ped then return 0 end
    return veh
end

local function resetVehicle(veh)
    if veh ~= 0 and DoesEntityExist(veh) then
        SetEntityMaxSpeed(veh, GetVehicleHandlingFloat(veh, 'CHandlingData', 'fInitialDriveMaxFlatVel'))
    end
end

local function applyLimit(veh)
    SetEntityMaxSpeed(veh, limitSpeed / MS_TO_UNIT)
end

local function disableLimiter(reason)
    resetVehicle(limitedVeh)
    limitedVeh, limiterActive = 0, false
    notify('Limiteur ~r~DÉSACTIVÉ' .. (reason and ('~s~ (' .. reason .. ')') or ''))
end

local function changeLimit(delta)
    if not limiterActive then return end
    local veh = getDriverVehicle()
    if veh == 0 then return end
    limitSpeed = math.max(yd.minimumspeed, math.min(yd.maxspeed, limitSpeed + delta))
    applyLimit(veh)
end

-- ------------------------------------------------------------
-- Commandes + touches
-- ------------------------------------------------------------

RegisterCommand('limiter_toggle', function()
    local ped = PlayerPedId()
    local inVeh = IsPedInAnyVehicle(ped, false)
    local anyVeh = GetVehiclePedIsIn(ped, false)
    print(('[speed_limiter] toggle | dans vehicule: %s | veh: %s | classe: %s | siege conducteur: %s | vitesse: %.1f')
        :format(tostring(inVeh), tostring(anyVeh),
            anyVeh ~= 0 and GetVehicleClass(anyVeh) or 'n/a',
            tostring(anyVeh ~= 0 and GetPedInVehicleSeat(anyVeh, -1) == ped),
            anyVeh ~= 0 and GetEntitySpeed(anyVeh) * MS_TO_UNIT or 0))
    local veh = getDriverVehicle()
    if veh == 0 then
        notify('~r~Tu dois être conducteur d\'un véhicule.')
        return
    end

    if limiterActive then
        disableLimiter()
        return
    end

    local current = GetEntitySpeed(veh) * MS_TO_UNIT
    dbg(('vitesse = %.1f, minimum = %d'):format(current, yd.minimumspeed))
    if current < yd.minimumspeed - yd.tolerance then
        notify(('~r~Vitesse minimum pour activer : %d %s'):format(yd.minimumspeed, UNIT_LABEL))
        return
    end

    limitSpeed = math.floor(current / yd.step + 0.5) * yd.step
    limitSpeed = math.max(yd.minimumspeed, math.min(yd.maxspeed, limitSpeed))
    limiterActive, limitedVeh = true, veh
    applyLimit(veh)
    notify(('Limiteur ~g~ACTIVÉ~s~ : %d %s'):format(limitSpeed, UNIT_LABEL))
end, false)

-- +commande / -commande : appui / relache (permet la repetition en maintenant)
RegisterCommand('+limiter_up', function()
    changeLimit(yd.step)
    holding, holdStart, lastRepeat = 1, GetGameTimer(), GetGameTimer()
end, false)
RegisterCommand('-limiter_up', function() if holding == 1 then holding = 0 end end, false)

RegisterCommand('+limiter_down', function()
    changeLimit(-yd.step)
    holding, holdStart, lastRepeat = -1, GetGameTimer(), GetGameTimer()
end, false)
RegisterCommand('-limiter_down', function() if holding == -1 then holding = 0 end end, false)

RegisterKeyMapping('limiter_toggle', 'Limiteur de vitesse : ON/OFF',     'keyboard', KEY_TOGGLE)
RegisterKeyMapping('+limiter_up',    'Limiteur de vitesse : augmenter',  'keyboard', KEY_UP)
RegisterKeyMapping('+limiter_down',  'Limiteur de vitesse : diminuer',   'keyboard', KEY_DOWN)

-- ------------------------------------------------------------
-- Boucle principale
-- ------------------------------------------------------------

CreateThread(function()
    while true do
        if limiterActive then
            local veh = getDriverVehicle()

            if veh == 0 then
                holding = 0
                disableLimiter('sortie du véhicule')
            else
                if veh ~= limitedVeh then
                    resetVehicle(limitedVeh)
                    limitedVeh = veh
                end
                applyLimit(veh) -- reapplique chaque tick (contre les scripts qui reinitialisent)

                -- Repetition si touche maintenue
                if holding ~= 0 then
                    local now = GetGameTimer()
                    if now - holdStart > 400 and now - lastRepeat > 100 then
                        changeLimit(holding * yd.step)
                        lastRepeat = now
                    end
                end

                drawText(('~g~LIMITEUR~s~ : %d %s'):format(limitSpeed, UNIT_LABEL), 0.94, 0.45)
            end
            Wait(0)
        else
            Wait((screenMsg and GetGameTimer() < screenMsgUntil) and 0 or 250)
        end

        if screenMsg and GetGameTimer() < screenMsgUntil then
            drawText(screenMsg, 0.86, 0.55)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and limitedVeh ~= 0 then
        resetVehicle(limitedVeh)
    end
end)