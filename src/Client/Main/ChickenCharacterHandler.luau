-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-------------MODULES
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS

-------------VARIABLES
type ChickenChar = typeof(ReplicatedStorage.Client.Assets.ChickenChar)

const ChickenCharAnims_Script = script.Parent.Parent.ChickenCharAnims
const LocalPlayer = Players.LocalPlayer

const ChickenSounds = {
    ["Jumping"] = {
        SoundId = "rbxassetid://82649481110023"
    },
    ["Landing"] = {
        SoundId = "rbxassetid://96646456302622"
    },
    ["Running"] = {
        SoundId = "rbxassetid://17600293022",
        Volume = 0,
    },
    ["Died"] = {
        Volume = 0,
    }
    
}


-------------FUNCTIONS

const function ReplaceCharacterSounds (Character: ChickenChar)
    const RootPart = Character:WaitForChild("HumanoidRootPart", 5) :: Part

    if (not RootPart) then return end 

    for SoundName, SoundProperties in ChickenSounds do 
        for PropertyName: string, PropertyValue in SoundProperties do
            const Sound: Sound? = RootPart:WaitForChild(SoundName, 5)

            if (not Sound) then continue end 
            Sound[PropertyName] = PropertyValue
        end 
    end 
end

const function CharacterAdded(Character: ChickenChar)
    ReplaceCharacterSounds(Character)

    const NewAnims = ChickenCharAnims_Script:Clone()
    NewAnims.Enabled = true
    NewAnims.Parent = Character
    Character:WaitForChild("Head").UserDataUI.Enabled = false

end 

-------------MODULE
const ChickenCharacterHandler = {}

function ChickenCharacterHandler:Init()
    if (LocalPlayer.Character) then 
        CharacterAdded(LocalPlayer.Character)
    end 

    LocalPlayer.CharacterAdded:Connect(function(a0: Model)
        CharacterAdded(a0)
    end)

    LocalPlayer:GetAttributeChangedSignal("Sprinting"):Connect(function(...)
        if (not LocalPlayer.Character) then return end 
        if (not LocalPlayer.Character.PrimaryPart) then return end 

        const RootPart = LocalPlayer.Character.PrimaryPart
        const IsSprinting: boolean = LocalPlayer:GetAttribute("Sprinting")

        const RunningSound = RootPart:FindFirstChild("Running") :: Sound?
        if (not RunningSound) then return end 

        RunningSound.Volume = IsSprinting and 0.5 or 0

    end)

end 

return ChickenCharacterHandler