-------------SERVICES
const UserInputService = game:GetService("UserInputService")

-------------MODULES
--Basically TopBarPlus
const Icon_TopBar = require("@game/ReplicatedStorage/Client/ModuleScripts/Libraries/Icon_TopBar")

const GameMusicManager = require("./GameMusicManager")
const CreditsUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/CreditsUI_Module")
const ShopUI_Module = require("@game/ReplicatedStorage/Client/ModuleScripts/Interface/ShopUI_Module")
const SpectatorMode_Module = require("./SpectatorMode")
-------------EVENTS

-------------VARIABLES


-------------MODULE
const TopBarIconsModule = {}

function TopBarIconsModule:Init()
    const Dropdown_Icon = Icon_TopBar.new()
    Dropdown_Icon:setName("Dropdown")
    Dropdown_Icon:setImage("124206850996423")
    Dropdown_Icon:setDropdown({})

    const ToggleMusic_Icon = Icon_TopBar.new()

    ToggleMusic_Icon:setName("MusicButton")
    ToggleMusic_Icon:autoDeselect(false)
    ToggleMusic_Icon:setLabel("Music")
    ToggleMusic_Icon:setImage("73125403871315", "Deselected")
    ToggleMusic_Icon:setImage("135486850269346", "Selected")
    ToggleMusic_Icon:setTextColor(Color3.new(0.627451, 1, 0.639216), "Selected")
    ToggleMusic_Icon:setTextColor(Color3.new(1, 1, 1), "Deselected")
    ToggleMusic_Icon:setCornerRadius(UDim.new(0.4, 0), "Selected")
    ToggleMusic_Icon:select()
    ToggleMusic_Icon:joinDropdown(Dropdown_Icon)
    ToggleMusic_Icon.toggled:Connect(function(a0: boolean, a1: "AutoDeselect" | "HideParentFeature" | "OneClick" | "OutsideClick" | "Overflow" | "User")
        GameMusicManager:ToggleMusic()
    end)

--[[     const ToggleTouchControls_Icon = Icon_TopBar.new()
    ToggleTouchControls_Icon:setName("TouchControls")
    ToggleTouchControls_Icon:autoDeselect(false)
    ToggleTouchControls_Icon:setLabel("Touch Controls")
    ToggleTouchControls_Icon:setTextColor(Color3.new(0.627451, 1, 0.639216), "Selected")
    ToggleTouchControls_Icon:setTextColor(Color3.new(1, 1, 1), "Deselected")
    ToggleTouchControls_Icon:setCornerRadius(UDim.new(0.4, 0), "Selected")
    ToggleTouchControls_Icon:joinDropdown(Dropdown_Icon)
    ToggleTouchControls_Icon.toggled:Connect(function(a0: boolean, a1: "AutoDeselect" | "HideParentFeature" | "OneClick" | "OutsideClick" | "Overflow" | "User")
        MovementsButtonsUI_Module:ToggleVisibility()
    end) ]]


    const Credits_Icon = Icon_TopBar.new()
    Credits_Icon:align("Right")
    Credits_Icon:setName("CreditsButton")
    Credits_Icon:autoDeselect(false)
    Credits_Icon:setLabel("Credits")
    Credits_Icon:joinDropdown(Dropdown_Icon)
    Credits_Icon.toggled:Connect(function(a0: boolean, a1: "AutoDeselect" | "HideParentFeature" | "OneClick" | "OutsideClick" | "Overflow" | "User")
        CreditsUI_Module:ToggleVisibility()
    end)


--[[     if (UserInputService.TouchEnabled) then
        ToggleTouchControls_Icon:select() 
    else 
        ToggleTouchControls_Icon:deselect()
    end  ]]


end

return TopBarIconsModule