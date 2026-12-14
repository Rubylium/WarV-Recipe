local defaultLobbyTheme = "lobby_music/warv_AdrenalineProtocol.mp3"

Settings = {}
Settings.hitMarkerVolume = 0.05
Settings.rankupVolume = 0.06
Settings.interfaceSoundVolume = 0.05
Settings.effectsSoundVolume = 0.05
Settings.selectedPlayerSkin = 0
Settings.LobbyTheme = defaultLobbyTheme
Settings.MusicsVolume = 0.02

function Settings.SaveAllSettings()
    local db = rockdb:new()
    db:SaveFloat("SOUND_HIT_MARKER_VOLUME_NEW", Settings.hitMarkerVolume)
    db:SaveFloat("SOUND_RANKUP_VOLUME_NEW", Settings.rankupVolume)
    db:SaveFloat("SOUND_INTERFACE_VOLUME", Settings.interfaceSoundVolume)
    db:SaveFloat("SOUND_EFFECTS_VOLUME", Settings.effectsSoundVolume)
    db:SaveInt("AUDIO_SETTINGS_ZERO_SAFE_V1", 1)
    db:SaveInt("AUDIO_CATEGORIES_V1", 1)
    db:SaveInt("SELECTED_PLAYER_SKIN_NEW", Settings.selectedPlayerSkin)
    db:SaveString("LOBBY_THEME_REVISITED", Settings.LobbyTheme)
    db:SaveFloat("MUSIC_VOLUME_NEW", Settings.MusicsVolume)
end

function Settings.LoadAllSettings()
    local db = rockdb:new()

    local hitMarker = db:GetFloat("SOUND_HIT_MARKER_VOLUME_NEW")
    local rankup = db:GetFloat("SOUND_RANKUP_VOLUME_NEW")
    local interfaceSound = db:GetFloat("SOUND_INTERFACE_VOLUME")
    local effectsSound = db:GetFloat("SOUND_EFFECTS_VOLUME")
    local zeroSafe = db:GetInt("AUDIO_SETTINGS_ZERO_SAFE_V1") == 1
    local categoriesInitialized = db:GetInt("AUDIO_CATEGORIES_V1") == 1
    local selectedPlayerSkin = db:GetInt("SELECTED_PLAYER_SKIN_NEW")
    local musicsVolume = db:GetFloat("MUSIC_VOLUME_NEW")

    if hitMarker == 0.0 and not zeroSafe then
        Settings.hitMarkerVolume = 0.05
    else
        Settings.hitMarkerVolume = hitMarker
    end

    if rankup == 0.0 and not zeroSafe then
        Settings.rankupVolume = 0.06
    else
        Settings.rankupVolume = rankup
    end

    if categoriesInitialized then
        Settings.interfaceSoundVolume = interfaceSound
        Settings.effectsSoundVolume = effectsSound
    else
        Settings.interfaceSoundVolume = 0.05
        Settings.effectsSoundVolume = 0.05
    end

    if selectedPlayerSkin == 0 then
        Settings.selectedPlayerSkin = 0
    else
        Settings.selectedPlayerSkin = selectedPlayerSkin
    end

    Settings.LobbyTheme = defaultLobbyTheme

    if musicsVolume == 0.0 and not zeroSafe then
        Settings.MusicsVolume = 0.02
    else
        Settings.MusicsVolume = musicsVolume
    end
end
Settings.LoadAllSettings()

function Settings.GetScaledVolume(settingVolume, authoredVolume, referenceVolume)
    return math.max(0.0, math.min(1.0, authoredVolume * (settingVolume / referenceVolume)))
end

function Settings.SetHitMarkerVolume(volume)
    Settings.hitMarkerVolume = volume
end

function Settings.SetRankupVolume(volume)
    Settings.rankupVolume = volume
end

function Settings.SetInterfaceSoundVolume(volume)
    Settings.interfaceSoundVolume = volume
end

function Settings.SetEffectsSoundVolume(volume)
    Settings.effectsSoundVolume = volume
end

function Settings.SetPlayerSkin(skin)
    Settings.selectedPlayerSkin = skin
end

function Settings.SetLobbyTheme()
    Settings.LobbyTheme = defaultLobbyTheme
end

function Settings.SetMusicVolume(volume)
    Settings.MusicsVolume = volume
end

