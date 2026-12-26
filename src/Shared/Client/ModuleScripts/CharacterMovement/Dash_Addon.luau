-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")


-------------MODULES

-------------EVENTS
const DashUsedEvent = ReplicatedStorage.Client.Events.DashUsed
const CreatePlayerEffect = ReplicatedStorage.Shared.Events.Misc.CreatePlayerEffect 

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const DashCooldown: number = 3

local DashAvailable: boolean = true
-------------MODULE
const Dash_Addon = {}

Dash_Addon.Cooldown = DashCooldown

--Returns true if dash was used succesfully, false if it wasnt for whatever reason
function Dash_Addon:UseDash() 
    --if (not LocalPlayer:GetAttribute("Playing")) then return false end
    if (not DashAvailable) then return false end 
    const LocalCharacter = LocalPlayer.Character
    const RootPart: Part = LocalCharacter.PrimaryPart
    const Humanoid: Humanoid = LocalCharacter:FindFirstChildWhichIsA("Humanoid")

    if (not RootPart or not Humanoid) then return false end 

    CreatePlayerEffect:FireServer("DashUsed")
    Humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
    RootPart.AssemblyLinearVelocity = ((RootPart.CFrame.LookVector ) * 120) + Vector3.new(0, 50, 0)
    DashUsedEvent:Fire()
    DashAvailable = false 

    LocalPlayer:SetAttribute("Dashed", true)

    task.delay(DashCooldown, function()
        DashAvailable = true
        LocalPlayer:SetAttribute("Dashed", nil)
    end)

    local event 
    event = Humanoid.StateChanged:Connect(function(_)
        if (Humanoid:GetState() == Enum.HumanoidStateType.Landed or Humanoid:GetState() == Enum.HumanoidStateType.Flying) then
            task.wait() 
            Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)


            event:Disconnect()
        end
    end)

    
    return true 
end 



return Dash_Addon