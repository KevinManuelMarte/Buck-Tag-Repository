-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

-------------MODULES
const ShopItemsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo")
const PlayerDataManager = require("./PlayerDataManager")

-------------EVENTS

-------------VARIABLES
const SelectedChickenSkins: {[string]: string} = {}
const ChickenColors: {[string]: Color3} = {}

const AllChickenColors = {
    Color3.fromRGB(255, 255, 255), -- White
    Color3.fromRGB(245, 235, 215), -- Ivory
    Color3.fromRGB(230, 210, 175), -- Cream
    Color3.fromRGB(210, 180, 140), -- Beige
    Color3.fromRGB(190, 150, 110), -- Tan
    Color3.fromRGB(165, 120, 80),  -- Light Brown
    Color3.fromRGB(130, 85, 55),   -- Brown
    Color3.fromRGB(100, 65, 45),   -- Dark Brown
    Color3.fromRGB(65, 50, 45),    -- Dark Chocolate
    Color3.fromRGB(180, 170, 155), -- Light Gray
    Color3.fromRGB(140, 135, 130), -- Gray
    Color3.fromRGB(95, 90, 85),    -- Dark Gray
    Color3.fromRGB(220, 190, 130), -- Golden
    Color3.fromRGB(200, 155, 95),  -- Honey
    Color3.fromRGB(190, 120, 75),  -- Copper
    Color3.fromRGB(210, 165, 155), -- Blush
    Color3.fromRGB(180, 125, 115), -- Dusty Rose
    Color3.fromRGB(160, 145, 115), -- Olive
    Color3.fromRGB(125, 145, 120), -- Sage Green
    Color3.fromRGB(120, 145, 165), -- Slate Blue
}
-------------FUNCTIONS



const function CharacterAdded(Player: Player?, Character: Model)

    if (Character:FindFirstChild("ChickenChar")) then end 

    const CharacterHead = Character:WaitForChild("Head") :: Part
    const UserDataUI = CharacterHead:WaitForChild("UserDataUI") :: BillboardGui
    const UserDisplayNameUI = UserDataUI:WaitForChild("DisplayName") :: TextLabel

    --The reason player can be nil is because this function is also used for chicken bots
    const ChickenName = Player and Player.Name or Character.Name

    if (Player) then 
        UserDisplayNameUI.Text = Player.DisplayName 
    end 
    

    
    if (not ChickenColors[ChickenName]) then 
        ChickenColors[ChickenName] = AllChickenColors[math.random(1, #AllChickenColors)]
    end 

    for i, part in Character:GetChildren() do 
        if (not part:IsA("Part") and not part:IsA("MeshPart") and not part:IsA("UnionOperation")) then continue end 

        if (part:GetAttribute("SkinColor") and ChickenColors[ChickenName]) then 
            part.Color = ChickenColors[ChickenName]
        end 

        if (part.Name == "CollisionPart") then continue end 

        part.CanCollide = false

    end 

end 

-------------MODULE
const PlayersCharactersManager = {}

function PlayersCharactersManager:Init()
    for i, player in Players:GetPlayers() do
        if (not player.Character) then continue end 

        CharacterAdded(player, player.Character) 
    end 

    Players.PlayerAdded:Connect(function(player: Player)
        player.CharacterAdded:Connect(function(a0: Model)
            print("what")
            CharacterAdded(player, a0)
        end)

    end)

    Workspace.Game.Bots.ChildAdded:Connect(function(AddedBotModel: Model)
        CharacterAdded(nil, AddedBotModel)
    end)
end 

return PlayersCharactersManager