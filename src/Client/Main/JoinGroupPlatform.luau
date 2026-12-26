-------------------SERVICES
const Players = game:GetService("Players")
const GroupService = game:GetService("GroupService")
const TweenService = game:GetService("TweenService")

------------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

----------------------VARIABLES
const LocalPlayer = Players.LocalPlayer

const SpawnArea = workspace.Lobby.SpawnArea
const JoinGroupPlatform = SpawnArea.JoinGroupPlatform
const JoinGroupTouchPart: Part = JoinGroupPlatform:WaitForChild("JoinGroupTouchPart")
const JoinGroupHead: MeshPart = JoinGroupPlatform:WaitForChild("JoinGroupHead")

local TouchPartDebounce = false
-----------------FUNCTIONS

const function TouchedEffect(part: Part)
    MiscUtility:TouchedPartEffect(part)
    MiscUtility:CreateAndPlaySound("InviteFriendsPlatform")
end

-------------------MODULE
const JoinGroupPlatform = {}

function JoinGroupPlatform:Init()
    JoinGroupTouchPart.Touched:Connect(function(hit: Instance)
        if (not hit.Parent) then return end
        if (hit.Name ~= "PlayerHitbox") then return end
        if (hit.Parent ~= LocalPlayer.Character) then return end
        if (TouchPartDebounce == true) then
            TouchPartDebounce =false
            return
        else
            TouchPartDebounce = true
        end
        
        
        TouchedEffect(JoinGroupTouchPart)
        task.wait(0.4)

        GroupService:PromptJoinAsync(537476045)
    end)

    const UpPosition = JoinGroupHead.Position + Vector3.new(0, 1, 0)
    const AnimateInviteHeadTweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
    const AnimateInviteHeadTween = TweenService:Create(JoinGroupHead, AnimateInviteHeadTweenInfo, {Position = UpPosition})

    AnimateInviteHeadTween:Play()
end

return JoinGroupPlatform