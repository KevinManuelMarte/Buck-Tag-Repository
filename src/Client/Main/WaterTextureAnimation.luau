-------------SERVICES
const RunService = game:GetService("RunService")
-------------MODULES

-------------VARIABLES
const LobbyDecoration = workspace.Lobby.Decorations
const WaterObjects = LobbyDecoration.PlayArea.Water
const WaterWithTextures: MeshPart = WaterObjects:WaitForChild("WaterWithTextures", 2)

------------MODULE
const WaterTxtAnim = {}

function WaterTxtAnim:InitWaterAnim()
    RunService.Heartbeat:Connect(function(DeltaTime: number)
        for i, texture in WaterWithTextures:GetChildren() do
            if (not texture:IsA("Texture")) then continue end 

            texture.OffsetStudsU += 0.05
        end
    end)
end

return WaterTxtAnim