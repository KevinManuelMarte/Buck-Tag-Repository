-------------------SERVICES
const Players = game:GetService("Players")
const GroupService = game:GetService("GroupService")
const TweenService = game:GetService("TweenService")

------------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")
const ShopUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/ShopUI_Module")

----------------------VARIABLES
const LocalPlayer = Players.LocalPlayer

const SpawnArea = workspace.Lobby.SpawnArea
const CheckOutSkinsPlatform = SpawnArea.CheckOutSkinsPlatform
const CheckOutSkinsTouchPart: Part = CheckOutSkinsPlatform:WaitForChild("CheckOutSkinsTouchPart")
const CheckOutSkinsHead: MeshPart = CheckOutSkinsPlatform:WaitForChild("CheckOutSkinsHEAD")

local TouchPartDebounce = false
-----------------FUNCTIONS

const function TouchedEffect(part: Part)
    MiscUtility:TouchedPartEffect(part)
    MiscUtility:CreateAndPlaySound("InviteFriendsPlatform")
end

-------------------MODULE
const CheckOutSkinsPlatform_Module = {}

function CheckOutSkinsPlatform_Module:Init()
    CheckOutSkinsTouchPart.Touched:Connect(function(hit: Instance)
        if (not hit.Parent) then return end
        if (hit.Name ~= "PlayerHitbox") then return end
        if (hit.Parent ~= LocalPlayer.Character) then return end
        if (TouchPartDebounce == true) then
            TouchPartDebounce =false
            return
        else
            TouchPartDebounce = true
        end
        
        
        TouchedEffect(CheckOutSkinsTouchPart)
        task.wait(0.4)

        ShopUI_Module:ShowSection("ChickenSkins")
    end)

--[[     const UpPosition = CheckOutSkinsHead.Position + Vector3.new(0, 1, 0)
    const AnimateInviteHeadTweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
    const AnimateInviteHeadTween = TweenService:Create(CheckOutSkinsHead, AnimateInviteHeadTweenInfo, {Position = UpPosition})

    AnimateInviteHeadTween:Play() ]]
end

return CheckOutSkinsPlatform_Module