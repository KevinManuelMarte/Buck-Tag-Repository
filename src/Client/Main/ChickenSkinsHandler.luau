-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const ChickenSkinsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo/ChickenSkinsInfo")

-------------EVENTS
const SendSelectedChickenSkinEvent = ReplicatedStorage.Shared.Events.SendSelectedChickenSkin

-------------VARIABLES





-------------FUNCTIONS
const function PutChickenSkin(PlayerUserID: number, SkinName: string)
    const Player = Players:GetPlayerByUserId(PlayerUserID)
    if (not Player) then return end 
    
    if (not Player.Character) then Player.CharacterAdded:Wait() end 
    
    const Character = Player.Character
    if (not Character) then return end 

    const SkinAccesories: Folder? = Character:FindFirstChild("SkinAccesories") :: Folder
    if (not SkinAccesories) then return end 

    SkinAccesories:ClearAllChildren()

    const SkinInfo = ChickenSkinsInfo[SkinName]

    for i, SkinPart in SkinInfo do 
        const ChickenPart = Character:WaitForChild(SkinPart.ChickenPartName, 3) :: Part
        if (not ChickenPart) then 
            print("Didnt find chicken part")
            continue end 
        
        const ClonedAccesory = SkinPart.AccesoryModel:Clone()
        ClonedAccesory:PivotTo(ChickenPart.CFrame)

        const NewWeld = Instance.new("WeldConstraint")
        NewWeld.Part0 = ChickenPart
        NewWeld.Part1 = ClonedAccesory.PrimaryPart

        NewWeld.Parent = ClonedAccesory
        ClonedAccesory.Parent = SkinAccesories
    end 

end 

-------------MODULE
const ChickenSkinsHandler = {}

function ChickenSkinsHandler:Init()
    --SendSelectedChickenSkinEvent.OnClientEvent:Connect(PutChickenSkin)

end 

return ChickenSkinsHandler