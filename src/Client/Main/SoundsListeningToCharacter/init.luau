-------------SERVICES
const Players = game:GetService("Players")
const SoundService = game:GetService("SoundService")

-------------MODULES

-------------EVENTS

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer 

------------FUNCTIONS
const function CharacterAdded(Character: Model) 
    SoundService:SetListener(Enum.ListenerType.ObjectPosition, Character:WaitForChild('HumanoidRootPart'))
end 

-------------MODULE
const SoundsListeningToCharacter = {}

function SoundsListeningToCharacter:Init()
    LocalPlayer.CharacterAdded:Connect(CharacterAdded)

    if (LocalPlayer.Character) then CharacterAdded(LocalPlayer.Character) end 
end

return SoundsListeningToCharacter