-------------SERVICES
const Players = game:GetService("Players")

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const MovementButtonsUI: Frame = GameUI.MovementButtonsUI


--------------FUNCTIONS

--------------MODULE
const MovementButtonsUI_Module = {}

function MovementButtonsUI_Module:ToggleVisibility()
    MovementButtonsUI.Visible = not MovementButtonsUI.Visible
end

return MovementButtonsUI_Module