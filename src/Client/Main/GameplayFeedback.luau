-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

-------------MODULES
const CameraShake = require("@game/ReplicatedStorage/Client/ModuleScripts/CameraShakeUpdated")
local MiscUtility = require(ReplicatedStorage.Shared.ModuleScripts.Misc.MiscUtility)

-------------EVENTS
const BombUserActivated: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.BombUserActivated
const SendPlayerFlying = ReplicatedStorage.Shared.Events.SendPlayerFlying

-------------VARIABLES
const Camera = workspace.Camera

--Particles
const LandedParticleAttch = ReplicatedStorage.Client.Assets.LandedParticleAttach


const LocalPlayer = Players.LocalPlayer
const LocalGUI  = LocalPlayer.PlayerGui
const GameUI = LocalGUI:WaitForChild("GameUI")
const GameplayFeedbackUI = GameUI.GameplayFeedbackUI

const Run_Text = GameplayFeedbackUI.Run_Text

const TaggedTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 1, true)

-------------FUNCTIONS
const function CharacterAdded (Character: typeof(ReplicatedStorage.Client.Assets.ChickenChar))



end 
-------------MODULE
const BombUserActivationFeedback = {}

function BombUserActivationFeedback:Init()
    for i, player in Players:GetPlayers() do 
        if (player.Character) then 
            CharacterAdded(player.Character)
        end 

        player.CharacterAdded:Connect(function(a0: Model)
            CharacterAdded(a0)
        end)
    end 

    LocalPlayer.CharacterAdded:Connect(function(a0: Model)
        CharacterAdded(a0)
    end)

    Players.PlayerAdded:Connect(function(player: Player)
        player.CharacterAdded:Connect(function(a0: Model)
            CharacterAdded(a0)
        end)
    end)


    LocalPlayer:GetAttributeChangedSignal("BombUser"):Connect(function(...)
        const IsBombUser = LocalPlayer:GetAttribute("BombUser")
        if (IsBombUser) then 
            CameraShake.new(0.5, 1.3, 0.2, Vector3.new(1, 1, 1), Vector3.new(4, 0, 0), 0.015)
            if (not LocalPlayer.Character) then return end
            
        end 
    end)

    LocalPlayer:GetAttributeChangedSignal("TaggedSomeoneRecently"):Connect(function(...)
        --We have to use the second argument because TaggedSomeoneRecently can fire multiple times because the attribute 
        --is changed from the server
        const TaggedSomeoneRecently: boolean? = LocalPlayer:GetAttribute("TaggedSomeoneRecently")
        if (not TaggedSomeoneRecently or LocalPlayer:GetAttribute("TaggedSomeoneSound")) then return end 

        MiscUtility:CreateAndPlaySound("TaggedSomeone")
        TweenService:Create(Camera, TaggedTweenInfo, {FieldOfView = 80}):Play()

        LocalPlayer:SetAttribute("TaggedSomeoneSound", true)
        task.delay(0.8, function()
            LocalPlayer:SetAttribute("TaggedSomeoneSound", false)
        end)
    end)

    BombUserActivated.OnClientEvent:Connect(function(BombUser: Player)
        if (not BombUser) then return end 
        if (not BombUser.Character) then return end 

        for i, instance in BombUser.Character:GetChildren() do 
            if (not instance:IsA("Part") and not instance:IsA("MeshPart")) then continue end 
            
            const Anim = TweenService:Create(instance, TweenInfo.new(0.1, Enum.EasingStyle.Linear,  Enum.EasingDirection.InOut, 1, true), {Color = Color3.new(1, 0.333333, 0.333333)})
            Anim:Play()
        end 
    end)

    SendPlayerFlying.OnClientEvent:Connect(function(UserCharacter: typeof(ReplicatedStorage.Client.Assets.ChickenChar), FlyDirection: Vector3)
        const LinearVelAttachment = Instance.new("Attachment")
        const LinearVelocity = Instance.new("LinearVelocity")
        LinearVelocity.Attachment0 = LinearVelAttachment
        LinearVelocity.MaxForce = 240000
        LinearVelocity.VectorVelocity = (FlyDirection * 300) * Vector3.new(1,0,1) + Vector3.new(0, 200, 0)

        const AngularVelocity = Instance.new("AngularVelocity")
        AngularVelocity.AngularVelocity = Vector3.new(math.random(-200, 200), math.random(-200, 200), math.random(-200, 200))
        AngularVelocity.MaxTorque = 100000
        AngularVelocity.Attachment0 = LinearVelAttachment

        const Torso: BasePart? = UserCharacter.PrimaryPart :: BasePart?

        --We have to attach linear velocity to the torsos because putting it into the root parts
        --when the character humanoid health is zero for some reason only ends up moving the root part only

        LinearVelAttachment.Parent = Torso
        LinearVelocity.Parent = Torso 
        AngularVelocity.Parent = Torso

        --UserCharacter.PrimaryPart.AssemblyLinearVelocity =  (FlyDirection * 700) * Vector3.new(1,0,1) + Vector3.new(0, 70, 0)
        print("here")
        task.delay(0.2, function()
            LinearVelocity:Destroy()
        end)
    end)

    RunService.Heartbeat:Connect(function(a0: number)
--[[         task.wait(0.3)

        if (LocalPlayer:GetAttribute("BombUser")) then
            Run_Text.GroupTransparency = 1
            RunParticleFrame.Visible = false
            CameraShake.StopInfiniteShake()
            return 
        end 

        const LocalCharPos: Vector3 = LocalPlayer.Character:GetPivot().Position
        local AtLeastOneBombUserNear: boolean = false

        for i, player in Players:GetPlayers() do 
            if (player == LocalPlayer) then continue end 
            if (not player.Character) then continue end 
            if (not player:GetAttribute("BombUser")) then continue end 

            const PlayerPos: Vector3 = player.Character:GetPivot().Position
            const DistanceFromLocalChar: number = (LocalCharPos - PlayerPos).Magnitude

            if (DistanceFromLocalChar < 65) then 
                AtLeastOneBombUserNear = true 
                break
            end 
        end 

        if (AtLeastOneBombUserNear) then 

            Run_Text.GroupTransparency = 0
            if (not RunTween) then 
                RunTween = TweenService:Create(Run_Text, RunTweenInfo, {Size = UDim2.fromScale(0.23, 0.14), })
                if (not RunTween) then return end 
            
                RunTween.Completed:Connect(function(a0: Enum.PlaybackState)
                    RunTween = nil
                end)
                RunTween:Play()
            end 

            CameraShake.StartInfiniteShake(0.2, 3, Vector3.new(0.3, 0.3, 0.3), Vector3.new(1.5, 0, 0))
        else 
            Run_Text.GroupTransparency = 1
            CameraShake.StopInfiniteShake()
        end  ]]
    end)

end

return BombUserActivationFeedback