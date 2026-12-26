-------------SERVICES
const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS
const UpdateRoundUI_Event: RemoteEvent = ReplicatedStorage.Shared.Events.UpdateRoundUI_Event

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const RoundUI = GameUI.RoundUI

const RoundUI_State: TextLabel = RoundUI.RoundState
const RoundUI_Timer: TextLabel = RoundUI.RoundTimer
const PlayerStatus: TextLabel = RoundUI.PlayerStatus

const TextScaleTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, true)

--------------FUNCTIONS

const function GetActiveBombUsers(): {Player}
    const Users = {}

    for i, player in Players:GetPlayers() do 
        if (player:GetAttribute("BombUser")) then 
            table.insert(Users, player)
        end 
    end 

    return Users
end 

const function UpdateRoundUI (RoundState: string, RoundTime_Seconds: number) 
    const RoundTime_Minutes: number = math.floor(RoundTime_Seconds / 60)
    local RoundTime_SecondsLeft: number | string = RoundTime_Seconds % 60

    	--We do this to avoid the text to transforming to "3:6", instead it would become "3:06"
	if (RoundTime_SecondsLeft < 10) then
		RoundTime_SecondsLeft = `0{RoundTime_SecondsLeft}`
	end


    RoundUI_State.Text = RoundState
    RoundUI_Timer.Text = `{RoundTime_Minutes}:{RoundTime_SecondsLeft}`

    --This is for feedback
    if (RoundTime_Seconds < 3) then 
        const TimerSize: UDim2 = RoundUI.RoundTimer.Size
        const TweenScaleEnd: UDim2 = UDim2.fromScale(TimerSize.X.Scale * 1.4, TimerSize.Y.Scale * 1.4)
        const ScaleTween: Tween = TweenService:Create(RoundUI_Timer, TextScaleTweenInfo, {Size = TweenScaleEnd})

        MiscUtility:CreateAndPlaySound("Clock_Tick")
        ScaleTween:Play()

    end
end

const function UpdatePlayerStatusText()
    const Playing: boolean = LocalPlayer:GetAttribute("Playing")
    const BombUser: boolean? = LocalPlayer:GetAttribute("BombUser")

    if (not Playing ) then
        PlayerStatus.Text = ""
        PlayerStatus.Visible = false

        const Tween = TweenService:Create(PlayerStatus, TweenInfo.new(0.3), {TextTransparency = 1})
        Tween:Play()

        Tween.Completed:Connect(function(a0: Enum.PlaybackState)
            PlayerStatus.Visible = false
        end)
        return 
    end 


    const Character = LocalPlayer.Character
    if (not Character) then return end 

    const Humanoid = Character:FindFirstChildWhichIsA("Humanoid")
    if (not Humanoid or Humanoid.Health <= 0) then return end 




    if (PlayerStatus.Text == "") then 
        PlayerStatus.TextTransparency = 1
        PlayerStatus.Visible = true
        TweenService:Create(PlayerStatus, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
    end 


    if (BombUser ) then 
        PlayerStatus.Text = `You are a bomb user! Catch the runners!`
        PlayerStatus.TextColor3 = Color3.new(1, 0.176471, 0.176471)
    elseif (not BombUser ) then 
        PlayerStatus.Text = `You are a runner! Escape!`
        PlayerStatus.TextColor3 = Color3.new(0.062745, 0.545098, 1)
    end 
end 
--------------MODULE
const RoundUI_Module = {}

function RoundUI_Module:Init()
    LocalPlayer:GetAttributeChangedSignal("Playing"):Connect(function(...)
        UpdatePlayerStatusText()
    end)

    LocalPlayer:GetAttributeChangedSignal("BombUser"):Connect(function(...)
        UpdatePlayerStatusText()
    end)

    UpdateRoundUI_Event.OnClientEvent:Connect(UpdateRoundUI)
end

return RoundUI_Module