-------------SERVICES
const Players = game:GetService("Players")

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const CreditsUI: Frame = GameUI.CreditsUI


--------------FUNCTIONS

--------------MODULE
const CreditsUI_Module = {}

function CreditsUI_Module:ToggleVisibility()
    CreditsUI.Visible = not CreditsUI.Visible
end

return CreditsUI_Module