-------------SERVICES
const Players = game:GetService("Players")
const SoundService = game:GetService("SoundService")

-------------MODULES

-------------EVENTS

-------------VARIABLES
const GameCamera = workspace.CurrentCamera
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const SpectatorModeUI = LocalGUI.GameUI:WaitForChild("SpectatorModeUI")
const SpectatingRealName = SpectatorModeUI.PlayerSpectatingBG.RealName
const SpectatingDisplayName = SpectatorModeUI.PlayerSpectatingBG.DisplayName

const SpectateButton = SpectatorModeUI.Spectate
const BackButton = SpectatorModeUI.BackButton
const NextButton = SpectatorModeUI.NextButton

local SpectatedPlayer: Player?
local CurrentSpectatingPlayerNumber = 1
------------------------FUNCTIONS
local function GetPlayersInRoundWithCharacter(): {Player}
    const PlayersInRound = table.create(19) 

    for i, player in Players:GetPlayers() do 
        if (not player:GetAttribute("Playing")) then continue end 
        if (not player.Character) then continue end 
        if (not player.Character.PrimaryPart) then continue end 

        table.insert(PlayersInRound, player)
    end 

    return PlayersInRound
end 

local function SpectatePlayer()
    const PlayersInRound = GetPlayersInRoundWithCharacter()
    if (not SpectatorMode.Enabled) then 
        SpectatorMode:StopSpectating()
        return
    end 
    if (#PlayersInRound <= 0) then
        SpectatorMode:StopSpectating()
        return 
    end 
    if (CurrentSpectatingPlayerNumber <= 0) then CurrentSpectatingPlayerNumber = #PlayersInRound end
    if (not PlayersInRound[CurrentSpectatingPlayerNumber]) then CurrentSpectatingPlayerNumber = 1 end 

    const player = PlayersInRound[CurrentSpectatingPlayerNumber]
    if (not player.Character) then return end 

    if (player:GetAttribute("Playing")) then 
    end 

    SpectatedPlayer = player
    --We use the torso instead of the root part because for some reason the bomb explosion physics sends the body flying while
    --the root part stays on the same place for some reaosn
    const SubjectPart = player.Character:FindFirstChild("UpperTorso") or player.Character:FindFirstChild("Torso")
    GameCamera.CameraSubject = SubjectPart

    player.CharacterRemoving:Once(function(a0: Model)
        const PlayersInRound = GetPlayersInRoundWithCharacter()

        if (#PlayersInRound <= 0) then 
            SpectatorMode:StopSpectating()
            return 
        end 

        SpectatePlayer()
    end)

    player:GetAttributeChangedSignal("Playing"):Once(function(...)
        const Playing = player:GetAttribute("Playing")
        if (not Playing) then 

            const PlayersInRound = GetPlayersInRoundWithCharacter()

            if (#PlayersInRound <= 0) then 
                SpectatorMode:StopSpectating()
                return 
            end 

            SpectatePlayer()
            return 
        end 
    end)

    SoundService:SetListener(Enum.ListenerType.Camera)
    SpectatingRealName.Text = `@({player.Name})`
    SpectatingDisplayName.Text = `{player.DisplayName}`
end 
-------------MODULE
SpectatorMode = {}

SpectatorMode.Enabled = false 

function SpectatorMode:Init()
    task.defer(function()    --Rudementary fix for player camera resetting to local cxharacter inmmediately upon spawn
        while task.wait(0.1) do 
            if (#GetPlayersInRoundWithCharacter() > 1 and not LocalPlayer:GetAttribute("Playing")) then 
                SpectatorModeUI.Visible = true 
            else 
                SpectatorModeUI.Visible = false
                SpectatorMode:StopSpectating()
            end 

            const LocalCharacter = LocalPlayer.Character
            if (not LocalCharacter or not LocalCharacter.PrimaryPart) then continue end 
            if (not SpectatorMode.Enabled) then continue end 
            if (GameCamera.CameraSubject.Parent ~= LocalCharacter ) then continue end 

            SpectatePlayer()
        end 
    end)

    LocalPlayer:GetAttributeChangedSignal("Playing"):Connect(function(...)
        const IsPlaying = LocalPlayer:GetAttribute("Playing")

        SpectatorMode:Toggle(not IsPlaying)

        if (not IsPlaying) then 
            BackButton.Visible = true
            NextButton.Visible = true
            SpectatorModeUI.PlayerSpectatingBG.Visible = true
        end 

    end)

    SpectateButton.Activated:Connect(function(a0: InputObject, a1: number)
        SpectatorMode:Toggle(not SpectatorMode.Enabled)

        if (not SpectatorMode.Enabled) then 
            BackButton.Visible = false 
            NextButton.Visible = false 
            SpectatorModeUI.PlayerSpectatingBG.Visible = false 
        else 
            BackButton.Visible = true
            NextButton.Visible = true
            SpectatorModeUI.PlayerSpectatingBG.Visible = true
        end 
    end)

    NextButton.Activated:Connect(function(a0: InputObject, a1: number)
        CurrentSpectatingPlayerNumber += 1
        SpectatePlayer()
    end)
    
    BackButton.Activated:Connect(function(a0: InputObject, a1: number)
        CurrentSpectatingPlayerNumber -= 1
        SpectatePlayer()
    end)
end 

function SpectatorMode:Toggle(value: boolean)
    if (value == true and #GetPlayersInRoundWithCharacter() <= 0) then return end
    SpectatorMode.Enabled = value

    CurrentSpectatingPlayerNumber = 1

    if (value) then 
        SpectatorMode:StartSpectating()
    else 
        SpectatorMode:StopSpectating()
    end

end 

--This wont start spectating from happening again when respawning character if spectator mode .Enabled is set to false,
--give a number to choose a specific player to spectate
function SpectatorMode:StartSpectating()
    SpectatorModeUI.Visible = true 

    for i, part in workspace.Game.CurrentMap:GetDescendants() do 
        if (part:IsA("MeshPart") or part:IsA("UnionOperation") or part:IsA("BasePart")) then part.CanCollide = false end 

        task.wait()
    end 
        
    SpectatePlayer()
end 

--This wont stop spectating from happening again when respawning character if spectator mode .Enabled is set to true
function SpectatorMode:StopSpectating()
    SpectatorModeUI.Visible = false 
    const LocalCharacter: Model? = LocalPlayer.Character

    if (not LocalCharacter or not LocalCharacter.PrimaryPart) then return end 

    SoundService:SetListener(Enum.ListenerType.ObjectPosition, LocalCharacter.PrimaryPart)
    GameCamera.CameraSubject = LocalCharacter:WaitForChild("Humanoid", 3)
end 

return SpectatorMode