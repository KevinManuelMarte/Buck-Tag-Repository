-------------SERVICES
const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

-------------MODULES
const ShopUI_Module = require('@game/ReplicatedStorage/Client/ModuleScripts/Interface/ShopUI_Module')

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const ShopUI = GameUI.ShopUI
const MiscUI = GameUI.MiscUI

const Shop_Button = MiscUI.ShopButton

--------------FUNCTIONS

--------------MODULE
const MiscUI_Module = {}

function MiscUI_Module:Init()
    Shop_Button.Activated:Connect(function(a0: InputObject, a1: number)
        ShopUI_Module:Toggle()
    end)


    LocalPlayer:GetAttributeChangedSignal("Playing"):Connect(function(...)
        const Playing: boolean? = LocalPlayer:GetAttribute("Playing")
        
        if (Playing == true) then
            task.defer(function()
                while ShopUI.Visible do 
                    task.wait()
                end 

                if (LocalPlayer:GetAttribute("Playing")) then return end 
                
                MiscUI.ShopButton.Visible = false
            end)
        else 
            MiscUI.ShopButton.Visible = true
        end
        
    end)
end 


return MiscUI_Module