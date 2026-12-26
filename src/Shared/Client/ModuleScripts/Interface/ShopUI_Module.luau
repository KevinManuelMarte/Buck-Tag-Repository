-------------SERVICES
const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-------------MODULES
const ShopItemsInfo = require("@game/ReplicatedStorage/Shared/ModuleScripts/ShopItemsInfo")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS
const ShopItemEquipped: RemoteEvent = ReplicatedStorage.Shared.Events.ShopItemEquipped
const ShopItemsBought: RemoteEvent = ReplicatedStorage.Shared.Events.ShopItemsBought
const UpdatePlayerLocalStatsUI: RemoteEvent = ReplicatedStorage.Shared.Events.UpdatePlayerLocalStatsUI

-------------REMOTE FUNCITONS
const EquipShopItem: RemoteFunction = ReplicatedStorage.Shared.RemoteFunctions.EquipShopItem

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const ShopUI = GameUI.ShopUI
const CoinsText = ShopUI.CoinsFrame.CoinsText

const Main = ShopUI.Main
const BackArrow = Main.BackArrow
const CloseShopButton = ShopUI.CloseShopButton

const OpenSectionsButtons_List: {[ImageButton]: ScrollingFrame} = {
    [Main.OpenSectionsButtons.BombsSkins] = Main.BombSkins,
    [Main.OpenSectionsButtons.ChickenSkins] = Main.ChickenSkins,
    [Main.OpenSectionsButtons.ChatTitles] = Main.ChatTitles,
    [Main.OpenSectionsButtons.OpenCoins] = Main.Coins
}


local _CurrentShopSection: ScrollingFrame? 

const ShopItemTemplate = ShopUI.ShopItemTemplate
const ItemAssets: {[string]: typeof(ShopItemTemplate)} = {}

const NonEquippedTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 2, true)

--------------FUNCTIONS
const function UpdateBoughtItems(Items: {[string]: boolean}) 

    for ItemName, asset in ItemAssets do 
        if (not Items[ItemName]) then continue end 

        asset.ItemBuyButton_Coins.Visible = false

    end 

end 

local function ItemEquipped(ItemName: string, Type: "BombSkin" | "ChatTitle")

    for i, asset in ItemAssets do 
        if (asset:GetAttribute("Type") ~= Type) then continue end 

        asset.BG.BorderColor3 = Color3.new()
        asset.ItemBuyButton.BackgroundColor3 = Color3.fromRGB(214, 194, 176)
        asset.ItemBuyButton.Text = "EQUIP"
    end 


    if (not ItemAssets[ItemName]) then return end 
    ItemAssets[ItemName].BG.BorderColor3 = Color3.new(0.305882, 1, 0.654902)
    ItemAssets[ItemName].ItemBuyButton.BackgroundColor3 = Color3.new(0.305882, 1, 0.654902)
    ItemAssets[ItemName].ItemBuyButton_Coins.Visible = false
    ItemAssets[ItemName].ItemBuyButton.Text = "EQUIPPED"
end 

--------------MODULE
const ShopUI_Module = {}

function ShopUI_Module:Init()
    UpdatePlayerLocalStatsUI.OnClientEvent:Connect(function(Coins: number)
        CoinsText.Text = tostring(Coins)
    end)

    local function GoBack()
        if (not _CurrentShopSection) then return end 

        BackArrow.Visible = false 
        _CurrentShopSection.Visible = false 
        Main.OpenSectionsButtons.Visible = true
    end 

    UserInputService.InputBegan:Connect(function(input: InputObject, a1: boolean)
        if (input.KeyCode == Enum.KeyCode.ButtonB) then 
            GoBack()
        end 
    end)

    
    BackArrow.Activated:Connect(function(a0: InputObject, a1: number)
        GoBack()
    end)

    CloseShopButton.Activated:Connect(function(a0: InputObject, a1: number)
        ShopUI_Module:Toggle()
    end)

    for Button, Section in OpenSectionsButtons_List do 
        Button.Activated:Connect(function(a0: InputObject, a1: number)
            if (_CurrentShopSection) then
                _CurrentShopSection.Visible = false  
            end 

            Section.Visible = true
            _CurrentShopSection = Section
            
            BackArrow.Visible = true
            Main.OpenSectionsButtons.Visible = false
        
        end)
    end 

    for ItemName, ItemInfo in ShopItemsInfo do 
        const ItemUI = ShopItemTemplate:Clone()
        ItemUI.ItemName.Text = ItemName
        ItemUI.ItemImage.Image = `rbxassetid://{ItemInfo.ImageID}`
        ItemUI.Visible = true

        ItemUI.WinsRequired.Text = ItemInfo.WinsRequired and `{ItemInfo.WinsRequired} WINS` or ""
        ItemUI.GamepassRequired.Text = ItemInfo.GamepassID and "GAMEPASS ITEM" or ""

        ItemUI.ItemBuyButton.Text = ItemInfo.Type ~= "Coins" and "Equip" or "Buy"

        ItemUI.ItemBuyButton_Coins.Text = ItemInfo.CoinsRequired and `{ItemInfo.CoinsRequired} COINS` or ""
        ItemUI.ItemBuyButton_Coins.Visible =  (ItemInfo.CoinsRequired and ItemInfo.Type ~= "Coins") and true or false


        ItemUI.LayoutOrder = ItemInfo.ZIndex
        ItemUI:SetAttribute("Type", ItemInfo.Type)

        ItemUI.ItemBuyButton.Activated:Connect(function(a0: InputObject, a1: number)
            const Equipped: boolean = EquipShopItem:InvokeServer(ItemName, ItemInfo.Type, "Equipped")
            MiscUtility:CreateAndPlaySound('UI_Click_ShopItem')
            if (Equipped and ItemInfo.Type ~= "Coins") then ItemEquipped(ItemName, ItemInfo.Type) end 
            if (not Equipped and ItemInfo.Type ~= "Coins") then
                MiscUtility:CreateAndPlaySound("UIError") 
                TweenService:Create(ItemUI.ItemBuyButton, NonEquippedTweenInfo, {BackgroundColor3 = Color3.fromRGB(255, 43, 43)}):Play()
            end 
        end)

        ItemUI.ItemBuyButton_Coins.Activated:Connect(function(a0: InputObject, a1: number)
            const Equipped: boolean = EquipShopItem:InvokeServer(ItemName, ItemInfo.Type, "GetWithCoins")
            MiscUtility:CreateAndPlaySound('UI_Click_ShopItem')
            if (Equipped and ItemInfo.Type ~= "Coins") then ItemEquipped(ItemName, ItemInfo.Type) end 
            if (not Equipped and ItemInfo.Type ~= "Coins") then 
                MiscUtility:CreateAndPlaySound("UIError") 
                TweenService:Create(ItemUI.ItemBuyButton_Coins, NonEquippedTweenInfo, {BackgroundColor3 = Color3.fromRGB(255, 43, 43)}):Play()
            end 
        end)

        if (ItemInfo.Type == "BombSkin") then 
            ItemUI.Parent = Main.BombSkins
        elseif (ItemInfo.Type == "ChatTitle") then 
            ItemUI.Parent = Main.ChatTitles
        elseif (ItemInfo.Type == "Coins") then 
            ItemUI.Parent = Main.Coins
        elseif(ItemInfo.Type == "ChickenSkin") then 
            ItemUI.Parent = Main.ChickenSkins
        end 

        ItemAssets[ItemName] = ItemUI
    end 

    for i, button in ShopUI:GetDescendants() do
        if (not button:IsA("ImageButton")) then continue end 

        button.Activated:Connect(function(_)
            MiscUtility:CreateAndPlaySound('UI_Click')
        end)
    end 
    ShopItemEquipped.OnClientEvent:Connect(ItemEquipped)
    ShopItemsBought.OnClientEvent:Connect(UpdateBoughtItems)


end

function ShopUI_Module:Toggle()
    const Visible = not ShopUI.Visible


    const FinalTransparency = not ShopUI.Visible and 0 or 1
    const InitialTransparency = FinalTransparency == 1 and 0 or 1

    ShopUI.GroupTransparency = InitialTransparency

    
    if (ShopUI.Visible == false) then
        ShopUI.Visible = true 
    end 

    const TransparencyTween = TweenService:Create(ShopUI, TweenInfo.new(0.2), {GroupTransparency = FinalTransparency})
    TransparencyTween.Completed:Connect(function(a0: Enum.PlaybackState)
        if (Visible == false) then 
            ShopUI.Visible = Visible
        end 
    end)
    
    TransparencyTween:Play()
end 

function ShopUI_Module:ShowSection (SectionName: "ChickenSkins")
    if (not ShopUI.Visible) then 
        ShopUI_Module:Toggle()
    end 

    if (_CurrentShopSection) then _CurrentShopSection.Visible = false end 

    BackArrow.Visible = true
    Main.OpenSectionsButtons.Visible = false

    const Section = Main[SectionName] :: ScrollingFrame
    Section.Visible = true 
    _CurrentShopSection = Section
end 

return ShopUI_Module