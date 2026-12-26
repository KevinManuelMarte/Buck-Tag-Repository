-------------SERVICES
const Players = game:GetService("Players")
const SoundService = game:GetService("SoundService")
const TweenService = game:GetService("TweenService")

-------------MODULES

-------------EVENTS

-------------VARIABLES
const RoundStarted: BoolValue = workspace.Game.RoundStarted
const LocalPlayer = Players.LocalPlayer

const Music: {Sound} = SoundService.Music:GetChildren()
const PlayMusic = workspace.PlayMusic
const LobbyMusic = workspace.Lobby.LobbyMusicPart.LobbyMusic

local MusicEnabled: boolean = true
const StartTime = tick()
------------FUNCTIONS
function PlayOneRandomRoundMusic() 
    math.randomseed((tick() - StartTime) + math.random(1, 100300))
    PlayMusic.SoundId = Music[math.random(1, #Music)].SoundId
    PlayMusic.Volume = 0
    PlayMusic:Play()

    TweenService:Create(PlayMusic, TweenInfo.new(1.5), {Volume = 0.5}):Play()
end 

function ResumeCurrentMusic()
    PlayMusic:Play()
    TweenService:Create(PlayMusic, TweenInfo.new(4.5), {Volume = 0.5}):Play()
    TweenService:Create(LobbyMusic, TweenInfo.new(4.5), {Volume = 0.5}):Play()
end 

function StopPlayingMusic(StopLobbyMusic: boolean)
    TweenService:Create(PlayMusic, TweenInfo.new(4.5), {Volume = 0}):Play()

    if (StopLobbyMusic) then 
        TweenService:Create(LobbyMusic, TweenInfo.new(4.5), {Volume = 0}):Play()
    end
end 

function CheckForPlayerStatus()

    if (not RoundStarted.Value) then 
        StopPlayingMusic(false)
        return
    end

    if (not MusicEnabled) then
        --Select one in case player decides to turn on music later
        PlayMusic.SoundId = Music[math.random(1, #Music)].SoundId
    else 
        if (PlayMusic.Volume > 0) then return end  
        PlayOneRandomRoundMusic()
    end 
end 

-------------MODULE
const GameMusicManager = {}

function GameMusicManager:Init()
    PlayMusic.Volume = 0

    RoundStarted.Changed:Connect(CheckForPlayerStatus)
end 

function GameMusicManager:ToggleMusic()
    MusicEnabled = not MusicEnabled

    if (not MusicEnabled) then 
        StopPlayingMusic(true)
    else
        ResumeCurrentMusic()
    end 
end 



return GameMusicManager