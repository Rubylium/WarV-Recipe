Sounds = {}
Sounds.Cache = {}
Sounds.CacheId = {}

function PlayCustomSound(soundFile, soundVolume, loop, isMusic)
    return Sounds.PlaySound(soundFile, soundVolume, loop, isMusic)
end

function PlayCustomSoundWithId(soundId, soundFile, soundVolume, loop)
    return Sounds.PlaySound(soundFile, soundVolume, loop, false, soundId)
end

function PlayCustomSoundSequence(soundId, startFile, loopFile, soundVolume)
    SendNUIMessage({
        transactionType = 'playSoundSequence',
        soundId = soundId,
        startFile = startFile,
        loopFile = loopFile,
        transactionVolume = soundVolume,
    })
end

function StopCustomSound(soundId)
    SendNUIMessage({
        transactionType = 'stopSound',
        soundId = soundId,
    })
end


function StopAllSounds()
    Sounds.StopAllSounds()
end

function Sounds.SetMusicVolume(volume)
    SendNUIMessage({
        transactionType = 'setMusicVolume',
        transactionVolume = volume,
    })
end

function Sounds.StopAllSounds()
    SendNUIMessage({
        transactionType = 'yes',
    })
end

function Sounds.RemoveSoundFromCache(id)
    if Sounds.CacheId[id] ~= nil then
        local info = Sounds.CacheId[id]
        Sounds.Cache[info.name] = nil
        Sounds.CacheId[id] = nil
    end
end

function Sounds.PlaySound(soundFile, soundVolume, loop, isMusic, soundId)
    if loop == nil then
        loop = false
    end
    SendNUIMessage({
        transactionType = 'playSound',
        transactionFile = soundFile,
        transactionVolume = soundVolume,
        loop = loop,
        isMusic = isMusic == true,
        soundId = soundId,
    })

    return soundId
end

function Sounds.NewPlaySound(soundNameId, soundName, isLooped, volume)
    local soundID = soundNameId..math.random(1,999999)
    local configuredVolume = Settings.GetScaledVolume(Settings.interfaceSoundVolume, volume, 0.05)
    Sounds.Cache[soundNameId] = {
        id = soundID,
        name = soundName,
        isLooped = isLooped,
        volume = configuredVolume,
    }
    Sounds.CacheId[soundID] = {
        id = soundNameId,
        name = soundName,
        isLooped = isLooped,
        volume = configuredVolume,
    }

    SendNUIMessage({
        type = 'playNormalSound',

        soundId      = soundID,
        soundName    = soundName,
        isLooped     = isLooped,
        volume       = configuredVolume,
    })
end


AddEventHandler('PlaySound', function(soundFile, soundVolume)
    PlayCustomSound(soundFile,
        Settings.GetScaledVolume(Settings.interfaceSoundVolume, soundVolume, 0.05))
end)

RegisterNetEvent('sounds:PlaySoundForDomination')
AddEventHandler('sounds:PlaySoundForDomination', function(soundFile, soundVolume, loop)
    PlayCustomSound("gamemode/domination/"..soundFile..".ogg",
        Settings.GetScaledVolume(Settings.effectsSoundVolume, soundVolume, 0.05), loop)
end)

RegisterNetEvent('StopSound')
AddEventHandler('StopSound', function(soundFile, soundVolume)
    Sounds.StopAllSounds()
end)

RegisterNUICallback('soundEnded', function(data, cb)
    Sounds.RemoveSoundFromCache(data.soundId)
end)


function Sounds.GetSoundForDistance(maxVolume, minVolume, maxDistance, distance)
    if distance > maxDistance then
        return 0.0
    else
        local volume = maxVolume - (distance / maxDistance) * maxVolume
        if volume < minVolume then
            volume = minVolume
        end

        if volume > maxVolume then
            volume = maxVolume
        end
        return volume
    end
end

Citizen.CreateThread(function()
    local sentCoord = vector3(0.0, 0.0, 0.0)
    local sentRot = vector3(0.0, 0.0, 0.0)

    while true do
        local pCoord = GetEntityCoords(Gamemode.utils.GetPed())
        local pRot = GetGameplayCamRot(0)

        if #(pCoord - sentCoord) > 0.05 or #(pRot - sentRot) > 0.05 then
            sentCoord = pCoord
            sentRot = pRot
            SendNUIMessage({
                transactionType = 'update',
                pedCoord = pCoord,
                pedRot = pRot,
            })
        end

        Wait(1)
    end
end)

