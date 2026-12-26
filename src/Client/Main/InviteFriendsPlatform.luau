-------------------SERVICES
const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const SocialService = game:GetService('SocialService')

------------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

----------------------VARIABLES
const LocalPlayer = Players.LocalPlayer

const SpawnArea = workspace.Lobby.SpawnArea
const InviteFrndsPlatform = SpawnArea.InviteFriendsPlatform
const InviteFriendsTouchPart: Part = InviteFrndsPlatform:WaitForChild("InviteFriendsTouchPart")
const InviteFriendsHead: MeshPart = InviteFrndsPlatform:WaitForChild("InviteFriendsHead")

local TouchPartDebounce = false
-----------------FUNCTIONS

const function TouchedEffect(part: Part)
    MiscUtility:TouchedPartEffect(part)
    MiscUtility:CreateAndPlaySound("InviteFriendsPlatform")
end

-------------------MODULE
const InviteFriendsPlatform = {}

function InviteFriendsPlatform:Init()
    InviteFriendsTouchPart.Touched:Connect(function(hit: Instance)
        if (not hit.Parent) then return end
        if (hit.Name ~= "PlayerHitbox") then return end
        if (hit.Parent ~= LocalPlayer.Character) then return end
        if (TouchPartDebounce == true) then
            TouchPartDebounce =false
            return
        else
            TouchPartDebounce = true
        end
        
        
        TouchedEffect(InviteFriendsTouchPart)
        task.wait(0.4)
        SocialService:PromptGameInvite(LocalPlayer) 
    end)

    const UpPosition = InviteFriendsHead.Position + Vector3.new(0, 1, 0)
    const AnimateInviteHeadTweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
    const AnimateInviteHeadTween = TweenService:Create(InviteFriendsHead, AnimateInviteHeadTweenInfo, {Position = UpPosition})

    AnimateInviteHeadTween:Play()
end

return InviteFriendsPlatform