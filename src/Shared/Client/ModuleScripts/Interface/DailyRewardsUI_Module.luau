-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

-------------MODULES
const DailyRewardsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/DailyRewardsInfo")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const DailyRewardsUI = GameUI.DailyRewardsUI
const RewardsList = DailyRewardsUI.RewardsList

const DailyRewardUITemplate = DailyRewardsUI.DailyRewardTemplate

--------------FUNCTIONS
const DailyRewardClaim = ReplicatedStorage.Shared.Events.DailyRewardsClaim
const SendDailyRewardsInfo = ReplicatedStorage.Shared.Events.SendDailyRewardsInfo

--------------MODULE
const DailyRewardsUI_Module = {}

function DailyRewardsUI_Module:Init()


    
    for index, reward in DailyRewardsInfo do 
        const NewRewardFrame = DailyRewardUITemplate:Clone()
        NewRewardFrame.Visible = true
        NewRewardFrame.Name = index
        NewRewardFrame.RewardName.Text = reward.Name
        NewRewardFrame.RewardImage.Image = `rbxassetid://{reward.ImageID}`
        NewRewardFrame.ClaimButton.Visible = false 
        NewRewardFrame.Parent = RewardsList
    end 

    SendDailyRewardsInfo.OnClientEvent:Connect(function(DailyStreak: number, CanClaimReward: boolean)
        if (not CanClaimReward) then return end 

        DailyRewardsUI.Visible = CanClaimReward
        const RewardFrame: typeof(DailyRewardUITemplate) = RewardsList:WaitForChild(tostring(DailyStreak), 10)

        if (not RewardFrame) then 
            return warn(`Daily reward {DailyStreak} not found!`)
        end 

        RewardFrame.ClaimButton.Visible = true 

        RewardFrame.ClaimButton.Activated:Connect(function(a0: InputObject, a1: number)
            DailyRewardClaim:FireServer(DailyStreak)



            MiscUtility:CreateAndPlaySound("UI_Reward")
            
            const SizeTween = TweenService:Create(RewardFrame.ClaimButton, TweenInfo.new(0.1), {Size = UDim2.fromScale(0, 0)})
            
            const TransparencyTween = TweenService:Create(DailyRewardsUI, TweenInfo.new(0.5), {GroupTransparency = 1})
            TransparencyTween.Completed:Connect(function(a0: Enum.PlaybackState)
                DailyRewardsUI.Visible = false

            end)
            
            SizeTween.Completed:Connect(function(a0: Enum.PlaybackState)
                TransparencyTween:Play()
                 RewardFrame.ClaimButton.Visible = false
            end)

            SizeTween:Play()
            
        end)

        return
    end)
end 

function DailyRewardsUI_Module:ToggleVisibility()
    DailyRewardsUI.Visible = not DailyRewardsUI.Visible
end

return DailyRewardsUI_Module