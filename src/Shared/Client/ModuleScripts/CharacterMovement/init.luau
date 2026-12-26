-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const UserInputService = game:GetService("UserInputService")

-------------MODULES
const DoubleJump_Addon = require("@self/DoubleJump_Addon")
const Sprint_Addon = require("@self/Sprint_Addon")
const Dash_Addon = require("@self/Dash_Addon")

-------------EVENTS

-------------VARIABLES
const Inputs = ReplicatedStorage.Client.Inputs
const PlayContext = Inputs.PlayContext
const CharacterDash = PlayContext:WaitForChild("CharacterDash")
const CharacterSprint = PlayContext:WaitForChild("CharacterSprint")

const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui
const GameUI = LocalGUI:WaitForChild("GameUI")
const MovementButtonsUI = GameUI.MovementButtonsUI

type HintImage = typeof(MovementButtonsUI.CharacterDash.HintImage)
const InputsHintImages: {[InputAction]: HintImage} = {
    [CharacterDash] = MovementButtonsUI.CharacterDash.HintImage,
    [CharacterSprint] = MovementButtonsUI.CharacterSprint.HintImage
}

------------FUNCTIONS
local function UpdateHintImage (Action: InputAction, Image: HintImage) 
    const CurrentBinding = Action.PreferredBinding
    if (not CurrentBinding) then return end 
    
    if (not CurrentBinding.DisplayImage) then 
        Image.Visible = false 
        return 
    end 

    Image.Visible = false
    Image.ImageContent = CurrentBinding.DisplayImage

    
    

    if (not CurrentBinding.UIButton) then
        Image.Parent.Visible = false 
    else 
        Image.Parent.Visible = true
    end 
end 

-------------MODULE
const CharacterMovement = {}

function CharacterMovement:Init()
    for Action, Image in InputsHintImages do 
        UpdateHintImage(Action, Image)

        Action:GetPropertyChangedSignal("PreferredBinding"):Connect(function(...)
            UpdateHintImage(Action, Image)
        end)

        Action.Pressed:Connect(function()
            Image.Parent.ImageColor3 = Color3.fromRGB(108, 108, 108)
        end)

        Action.Released:Connect(function()
            Image.Parent.ImageColor3 = Color3.fromRGB(255, 255, 255)
        end)
    end 

    DoubleJump_Addon:Init()
    Sprint_Addon:Init()

    CharacterDash.Pressed:Connect(function()
        Dash_Addon:UseDash()
    end)

    --SPRINTING
    Sprint_Addon.StoppedSprinting.Event:Connect(function(...)
        InputsHintImages[CharacterSprint].Parent.ImageColor3 = Color3.fromRGB(255, 255, 255)
    end)

    CharacterSprint.Pressed:Connect(function()
        Sprint_Addon:StartSprinting()
    end)

    CharacterSprint.Released:Connect(function()
        Sprint_Addon:StopSprinting()
    end)
end 

return CharacterMovement