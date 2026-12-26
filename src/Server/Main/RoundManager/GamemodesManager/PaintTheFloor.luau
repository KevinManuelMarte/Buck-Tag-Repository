-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")
const Players = game:GetService("Players")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")


-------------EVENTS

-------------VARIABLES
local PaintTheFloorPointsBillboard = ReplicatedStorage.Shared.Assets.PaintTheFloorTextBillboard

const CurrentMap = workspace.Game.CurrentMap
const CurrentMap_Assets = CurrentMap.Assets

local PlayersInRound: {Player} = {}

local FloorColors: {Color3} = {
    Color3.fromRGB(231, 76, 60),
    Color3.fromRGB(230, 126, 34),
    Color3.fromRGB(241, 196, 15),
    Color3.fromRGB(46, 204, 113),
    Color3.fromRGB(26, 188, 156),
    Color3.fromRGB(52, 152, 219),
    Color3.fromRGB(41, 128, 185),
    Color3.fromRGB(155, 89, 182),
    Color3.fromRGB(142, 68, 173),
    Color3.fromRGB(233, 30, 99),
    Color3.fromRGB(255, 152, 0),
    Color3.fromRGB(205, 220, 57),
    Color3.fromRGB(139, 195, 74),
    Color3.fromRGB(0, 188, 212),
    Color3.fromRGB(3, 169, 244),
    Color3.fromRGB(121, 85, 72),
    Color3.fromRGB(96, 125, 139),
    Color3.fromRGB(189, 195, 199),
    Color3.fromRGB(52, 73, 94),
    Color3.fromRGB(255, 255, 255),
}

local GamemodeStarted = false

const FallingBlockTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 3, true)

------------FNCTION
local function CheckForPlayersInRound()
    table.clear(PlayersInRound)

    for i, player in Players:GetPlayers() do 
        if (not player:GetAttribute("Playing")) then continue end 

        table.insert(PlayersInRound, player)
    end 
end 

-------------MODULE
local PlayersPointsMarkers: {[Player]: typeof(PaintTheFloorPointsBillboard)} = {}

const PaintTheFloor = {}

function PaintTheFloor:StartGamemode()
    GamemodeStarted = true 

    local PlayerPoints: {[Player]: number} = {}
    local PlayerColors: {[Player]: Color3} = {}
    
    PlayersPointsMarkers = {}

    CheckForPlayersInRound()
    const PaintTheFloorFolder = CurrentMap_Assets:WaitForChild("PaintTheFloorBlocks", 7)

    if (not PaintTheFloorFolder) then
        warn("Could not find PaintTheFloorBlocks in workspace.CurrentMap.Assets, not starting gamemode")
         return 
    end 

    const PaintBlocks: {Part | MeshPart} = {}
    const CheckFloorBlockParams = RaycastParams.new()
    CheckFloorBlockParams.FilterType = Enum.RaycastFilterType.Include
    CheckFloorBlockParams:AddToFilter(PaintTheFloorFolder)

    for i, instance in PaintTheFloorFolder:GetChildren() do 
        if (not instance:IsA("Part") and not instance:IsA("MeshPart")) then continue end 
        table.insert(PaintBlocks, instance)
    end 

    for i, player in PlayersInRound do 
        PlayerColors[player] = FloorColors[i]
    end 

    task.defer(function()
        while GamemodeStarted == true do
            task.wait(0.1)

            for i, player in PlayersInRound do 
                if (not player.Character) then continue end 
                if (not player:GetAttribute("Playing")) then continue end 
                if (not PlayersPointsMarkers[player]) then 
                    const NewBillboard = PaintTheFloorPointsBillboard:Clone()
                    NewBillboard.Text.TextColor3 = PlayerColors[player]
                    NewBillboard.Parent = player.Character.Head 

                    PlayersPointsMarkers[player] = NewBillboard
                end 

                const FloorColor: Color3 = PlayerColors[player]
                const CharacterPos: Vector3 = player.Character:GetPivot().Position
                const FloorRay = workspace:Raycast(CharacterPos, Vector3.new(0,-6,0), CheckFloorBlockParams)
                
                if (not FloorRay) then continue end 
                
                const Floor: Part = FloorRay.Instance
                Floor.Color = FloorColor

                const FloorOwnerID: Player = Floor:GetAttribute("Owner") :: Player
                if (FloorOwnerID == player.UserId) then continue end 

                const FloorOwner = Players:GetPlayerByUserId(FloorOwnerID or 0)
                if (FloorOwnerID and FloorOwnerID ~= player.UserId and PlayerPoints[FloorOwner]) then 
                    PlayerPoints[FloorOwner] -= 5
                    FloorOwner:SetAttribute("PaintFloorPoints", PlayerPoints[FloorOwner]) 
                    if (FloorOwner:GetAttribute("Playing") and PlayersPointsMarkers[FloorOwner].Parent ~= nil) then 
                        PlayersPointsMarkers[FloorOwner].Text.Text = PlayerPoints[FloorOwner]
                     end 
                    
                end 

                --If player points doesnt exist, then the default will be 5. Otherwise increase poitns by 5
                PlayerPoints[player] = not PlayerPoints[player] and 5 or PlayerPoints[player] + 5
                player:SetAttribute("PaintFloorPoints", PlayerPoints[player])
                Floor:SetAttribute("Owner", player.UserId)

                PlayersPointsMarkers[player].Text.Text = PlayerPoints[player]

            end 
           
        end 
    end)   
end 

function PaintTheFloor:StopGamemode ()
    GamemodeStarted = false

        for i, marker in PlayersPointsMarkers do 
        marker:Destroy()
    end 
    
    for i, player in Players:GetPlayers() do 
        player:SetAttribute("Points", nil)

        if (not player.Character) then continue end 

        if (player.Character:FindFirstChild(PaintTheFloorPointsBillboard.Name)) then 
            player.Character[PaintTheFloorPointsBillboard.Name]:Destroy()
        end 
    end 



    PlayersPointsMarkers = {}
end 
return PaintTheFloor