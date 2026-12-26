-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")


-------------MODULES

-------------EVENTS
const CreatePlayerEffect = ReplicatedStorage.Shared.Events.Misc.CreatePlayerEffect 

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const FreefallState = Enum.HumanoidStateType.Freefall

const DoubleJumpCooldown = 0.24

local UsedJumps = 0 
const MaxExtraJumps = 2

local StateEvent: RBXScriptConnection?
-------------MODULE
const DoubleJump_Addon = {}


function DoubleJump_Addon:Init()
    local LastJumpTime = os.clock()

    LocalPlayer:GetAttributeChangedSignal("Dashed"):Connect(function(...)
        if (not LocalPlayer:GetAttribute("Dashed")) then return end 

        --Allow for an extra jump if all jumps were used before dashing 
        if (UsedJumps < MaxExtraJumps) then return end 
        UsedJumps -= 1
    end)

    LocalPlayer.CharacterRemoving:Connect(function(_)
        StateEvent = nil 
        UsedJumps = 0
    end)
   
    UserInputService.JumpRequest:Connect(function()
--[[         if (not LocalPlayer:GetAttribute("Playing")) then return end ]]
        const TimePassed = os.clock() - LastJumpTime
    
        if (UsedJumps >= MaxExtraJumps) then return end 
        if (TimePassed < DoubleJumpCooldown) then return end 

        const LocalCharacter = LocalPlayer.Character
        const Humanoid: Humanoid? = LocalCharacter:FindFirstChildWhichIsA("Humanoid")
        const HumanoidRootPart: BasePart = LocalCharacter:FindFirstChild("HumanoidRootPart") :: BasePart

        if (not HumanoidRootPart or not Humanoid) then 
            UsedJumps = 0
            return 
        end 

        if (StateEvent) then 
            StateEvent:Disconnect()
        end

        StateEvent = Humanoid.StateChanged:Connect(function(State: Enum.HumanoidStateType, a1: Enum.HumanoidStateType)
            if (not StateEvent) then return end --Needed because of some luau intellisense weird stuff, delete
            --this line to see what i m ean

            if (Humanoid:GetState() == Enum.HumanoidStateType.Landed) then 
                UsedJumps = 0
                StateEvent:Disconnect()
                StateEvent = nil
            end 
        end)

        --The first player jump doesnt count
        if (UsedJumps < 1) then 
            UsedJumps = 1
            LastJumpTime = os.clock()
            return
        end 

    const HumanoidState = Humanoid:GetState()
        if (HumanoidState ~= FreefallState) then return end 


        UsedJumps += 1
        LastJumpTime = os.clock()

        print("hm?")
        CreatePlayerEffect:FireServer("DoubleJump")

        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        LocalCharacter.PrimaryPart.AssemblyLinearVelocity *= Vector3.new(1,0,1)
        LocalCharacter.PrimaryPart.AssemblyLinearVelocity += (Vector3.new(0, 55, 0)) + LocalCharacter.PrimaryPart.CFrame.LookVector * 20
    end)
end

return DoubleJump_Addon