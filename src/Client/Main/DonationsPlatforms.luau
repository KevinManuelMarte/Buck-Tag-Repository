-------------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")


------------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

------------------EVENTS
const PlayerDonate: RemoteEvent = ReplicatedStorage.Shared.Events.PlayerDonate

----------------------VARIABLES
const LocalPlayer = Players.LocalPlayer

const SpawnArea = workspace.Lobby.SpawnArea
const DonationPlatforms = SpawnArea.DonationsPlatforms

local RecentlyTouchedOnePlatform: boolean = false 

-----------------FUNCTIONS
const function TouchedEffect(part: Part)
    MiscUtility:TouchedPartEffect(part)
    MiscUtility:CreateAndPlaySound("DonationPlatformTouched")
end

-------------------MODULE
const DonationsPlatforms = {}

function DonationsPlatforms:Init()
    for i, platform in DonationPlatforms:GetChildren() do 
        if (not platform:IsA("Part")) then continue end 

        platform.Touched:Connect(function(hit: BasePart)
            if (RecentlyTouchedOnePlatform) then return end
            if (not hit.Parent) then return end
            if (hit.Name ~= "PlayerHitbox") then return end
            if (hit.Parent ~= LocalPlayer.Character) then return end

            TouchedEffect(platform)
            task.wait(0.5)
            PlayerDonate:FireServer(platform.Name)

            RecentlyTouchedOnePlatform = true 

            task.delay(1, function()
                RecentlyTouchedOnePlatform = false
            end)
        end)
    end
end

return DonationsPlatforms