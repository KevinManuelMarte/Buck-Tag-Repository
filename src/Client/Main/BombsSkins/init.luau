-------------SERVICES
const Players = game:GetService("Players")
const GroupService = game:GetService("GroupService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES

-------------REMOTE FUNCTIONS
const SelectBombSkin = ReplicatedStorage.Shared.RemoteFunctions.SelectBombSkin

------------EVENTS
const SendBombSkinEquippedInfo = ReplicatedStorage.Shared.Events.SendBombSkinEquippedInfo

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const BombSkinsFolder = workspace:WaitForChild("BombSkins")

type BombSkinAsset = typeof(BombSkinsFolder.NeonCyan)

------------FUNCTIONS
local function SkinEquipped (Asset: BombSkinAsset) 
    for i, SkinAsset: BombSkinAsset in BombSkinsFolder:GetChildren() do 
        SkinAsset.BombSphere.EquippedUI.Enabled = false 
    end 

    Asset.BombSphere.EquippedUI.Enabled = true 
end

-------------MODULE
const BombSkins = {}

function BombSkins:Init()
    SendBombSkinEquippedInfo.OnClientEvent:Connect(function(BombSkinName: string)
        const BombSkinAsset = BombSkinsFolder:WaitForChild(BombSkinName, 6)

        if (not BombSkinAsset) then return end 

        SkinEquipped(BombSkinAsset)
    end)

    for i, SkinAsset: BombSkinAsset in BombSkinsFolder:GetChildren() do 
        const ActivatePrompt = SkinAsset.BombSphere.ActivatePrompt
        ActivatePrompt.TriggerEnded:Connect(function(player: Player)
            if (player ~= LocalPlayer) then return end 

            const EquippedSuccesfully: boolean, Message: string? = SelectBombSkin:InvokeServer(SkinAsset.Name)

            if (Message == "JoinGroup") then 
                GroupService:PromptJoinAsync(537476045)
                return
            end 

            if (not EquippedSuccesfully) then return end 

            SkinEquipped(SkinAsset)
        end)

    end 
end 

return BombSkins