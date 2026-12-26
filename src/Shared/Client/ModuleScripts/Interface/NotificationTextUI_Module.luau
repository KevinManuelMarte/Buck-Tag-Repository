-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

------------MODULE
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS
const NotificationText_Event: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.NotificationTextEvent

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")

const NotificationTextLabel = ReplicatedStorage.Client.Assets.NotificationText
--------------FUNCTIONS


--------------MODULE
const NotificationTextUI_Module = {}

function NotificationTextUI_Module:Init()
    NotificationText_Event.OnClientEvent:Connect(function(Text: string, Color: Color3, TimeOnScreen: number, SoundEffectName: string?)
        const NewNotifText = NotificationTextLabel:Clone()
        NewNotifText.TextColor3 = Color
        NewNotifText.Parent = GameUI

        const TextTransparencyTween = TweenService:Create(NewNotifText, TweenInfo.new(0.3), {TextTransparency = 1})
        const UIStrokeTransparencyTween = TweenService:Create(NewNotifText.UIStroke, TweenInfo.new(0.3), {Transparency = 1})
        
        if (SoundEffectName) then 
            MiscUtility:CreateAndPlaySound(SoundEffectName)
        end 
        
        task.wait(TimeOnScreen)

        TextTransparencyTween:Play()
        UIStrokeTransparencyTween:Play()

        TextTransparencyTween.Completed:Connect(function(a0: Enum.PlaybackState)
            NewNotifText:Destroy()
        end)
    end)
end 

return NotificationTextUI_Module 