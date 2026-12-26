-------------SERVICES
const TweenService = game:GetService("TweenService")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS

-------------VARIABLES
const CurrentMap = workspace.Game.CurrentMap
const CurrentMap_Assets = CurrentMap.Assets

local GamemodeStarted = false

const FallingBlockTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 3, true)

-------------MODULE
const FallingFloor = {}

function FallingFloor:StartGamemode()
    GamemodeStarted = true 

    const FallingFloorFolder = CurrentMap_Assets:WaitForChild("FallingFloorBlocks", 7)
    if (not FallingFloorFolder) then
        warn("Could not find FallingBloorBlocks in workspace.CurrentMap.Assets, not starting gamemode")
         return 
        end 

    const FallingBlocks: {Part | MeshPart} = {}

    for i, instance in FallingFloorFolder:GetChildren() do 
        if (not instance:IsA("Part") and not instance:IsA("MeshPart")) then continue end 
        table.insert(FallingBlocks, instance)
    end 


    task.defer(function()
        while GamemodeStarted == true do
            task.wait(3)
            if (#FallingBlocks <= 0) then break end 

            const SelectedIndex = math.random(1, #FallingBlocks)
            const SelectedBlock = FallingBlocks[SelectedIndex]

            table.remove(FallingBlocks, SelectedIndex)
            const BeforeFallingTween = TweenService:Create(SelectedBlock, FallingBlockTweenInfo, {Position = SelectedBlock.Position - Vector3.new(0, 3, 0)})
            
            BeforeFallingTween.Completed:Connect(function(a0: Enum.PlaybackState)
                task.wait(0.1)
                MiscUtility:CreateAndPlaySound("FallingFloor_Fall", nil, SelectedBlock.Position)
                SelectedBlock.Anchored = false 
                task.wait(3)
                SelectedBlock:Destroy()
            end)

            BeforeFallingTween:Play()
            
        end 
    end)   
end 

function FallingFloor:StopGamemode ()
    GamemodeStarted = false
end 
return FallingFloor