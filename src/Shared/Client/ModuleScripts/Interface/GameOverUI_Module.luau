-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

------------MODULE
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS
const GameOver_Event: RemoteEvent = ReplicatedStorage.Shared.Events.GameOver

-------------VARIABLES
const LocalPlayer = Players.LocalPlayer
const LocalGUI = LocalPlayer.PlayerGui

const GameUI = LocalGUI:WaitForChild("GameUI")
const GameOverUI = GameUI.GameOverUI
const WinnersList = GameOverUI.WinnersList
const WinnerTemplate = GameOverUI.WinnerTemplate

const RememberToLikeAndFavorite = GameOverUI.RememberToLikeAndFavorite

const PositionTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0)

local CachedWinnersUI: {typeof(WinnerTemplate)} = {}

local WinTexts = {
    ["BombUsers"] = `<font color="#FF5E5E">Bomb Chickens win!</font>`,
    ["Runners"] = `<font color="#9EF0FF">Runners win!</font>`,
    ["LastOne"] = `<font color="#FF2900">THE LAST ONE STANDING!</font>`,
    ["FALLING BLOCKS"] = `<font color="#C827F5"DID NOT FALL</font>`,
    ["PAINT THE FLOOR"] = `<font color="#9EF0FF">PAINTED THE MOST!</font>`,
    ["None"] = `<font color="#9EF0FF">No chicken won! :(</font>`

}
--------------FUNCTIONS
local function AnimateWinnerUI (WinnerUI: typeof(WinnerTemplate), TransitionTime: number, Transparency: number)
    WinnerUI.GroupTransparency = Transparency == 1 and 0 or 1

    TweenService:Create(WinnerUI, TweenInfo.new(TransitionTime), {GroupTransparency = Transparency}):Play()
end 

local function GetPlayerWins(Player: Player) : number?
    const leaderstats = Player:FindFirstChild("leaderstats")
    if (not leaderstats) then return end 

    const Wins: NumberValue? = leaderstats:FindFirstChild("Wins")
    if (not Wins) then return end 


    return Wins.Value
end 

const function GameOverUIAnim (WinnersIDs: {number}, WinType: "BombUsers" | "Runners" | "LastOne" | "FALLING BLOCKS" | "PAINT THE FLOOR" | "None", CoinsReward: number)

    GameOverUI.BackgroundTransparency = 1
    GameOverUI.WinText.TextTransparency = 1
    GameOverUI.CoinsReward.TextTransparency = 1
    GameOverUI.WinText.UIStroke.Transparency = 1
    GameOverUI.CoinsReward.UIStroke.Transparency = 1
    
    const BackgroundTransparencyTween = TweenService:Create(GameOverUI, TweenInfo.new(0.25), {BackgroundTransparency = 0.7})
    const WinTextTransparencyTween = TweenService:Create(GameOverUI.WinText, TweenInfo.new(0.5), {TextTransparency = 0})
    const CoinRewardsTextTransparencyTween = TweenService:Create(GameOverUI.CoinsReward, TweenInfo.new(0.5), {TextTransparency = 0})
    const UiStrokeTween = TweenService:Create(GameOverUI.WinText.UIStroke, TweenInfo.new(0.25), {Transparency = 0})
    const UiStroke2Tween = TweenService:Create(GameOverUI.CoinsReward.UIStroke, TweenInfo.new(0.25), {Transparency = 0})
    const RememberLkeFavorite = TweenService:Create(GameOverUI.RememberToLikeAndFavorite, TweenInfo.new(0.5), {GroupTransparency = 0})

    RememberLkeFavorite:Play()
    BackgroundTransparencyTween:Play()
    WinTextTransparencyTween:Play()
    CoinRewardsTextTransparencyTween:Play()
    UiStroke2Tween:Play()
    UiStrokeTween:Play()

    const Text = WinTexts[WinType]

    RememberToLikeAndFavorite.Visible = true 
    GameOverUI.CoinsReward.Visible = table.find(WinnersIDs, LocalPlayer.UserId) and true or false 
    GameOverUI.WinText.Text = Text
    GameOverUI.CoinsReward.Text = `You get <font color="#F5F227">{CoinsReward}</font> coins as a reward!`
    GameOverUI.Visible = true

    for i, ID in WinnersIDs do 
        const Player = Players:GetPlayerByUserId(ID)
        if (not Player) then continue end 
        if (not Player.Character) then continue end 

        const sucess, WinnerImage: string? = pcall(function(...)
            return Players:GetUserThumbnailAsync(ID, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)    
        end)

        if (not sucess) then continue end 

        MiscUtility:CreateAndPlaySound("UI_Simple_Reward")
        const ClonedCharacter = Player.Character:Clone()
        const NewWinnerUI = CachedWinnersUI[1] or WinnerTemplate:Clone()
        table.remove(CachedWinnersUI, 1)

        if (NewWinnerUI.PlayerCharacterViewport:FindFirstChild("WinnerCharacter")) then 
            NewWinnerUI.PlayerCharacterViewport["WinnerCharacter"]:Destroy()
        end 

        if (ClonedCharacter:FindFirstChild("HeadBombModel")) then 
            ClonedCharacter["HeadBombModel"]:Destroy()
        end 

        --Put the cframe to zero in all values for the character to pose correctly
        ClonedCharacter.Name = "WinnerCharacter"
        ClonedCharacter.Parent = NewWinnerUI.PlayerCharacterViewport
        ClonedCharacter:PivotTo(CFrame.new(Vector3.zero))

        const HidingObject = ClonedCharacter:FindFirstChild("HidingObject")
        if (HidingObject) then HidingObject:Destroy() end 

        const PlayerWins: number? = GetPlayerWins(Player)
        NewWinnerUI.RealCharacterImage.Image = WinnerImage
        NewWinnerUI.Username.Text = Player.DisplayName
        NewWinnerUI.Wins.Text = `{(PlayerWins and PlayerWins or 0) + 1} WINS`
        NewWinnerUI.ChickensTagged.Text = `{Player:GetAttribute("ChickensTagged")} CHICKENS TAGGED`
        NewWinnerUI.Visible = true 
        NewWinnerUI.Parent = WinnersList

        AnimateWinnerUI(NewWinnerUI, 0.1, 0)
        task.wait(0.07)
        
    end 
    
    task.wait(3)

    for i, WinnerUI in WinnersList:GetChildren() do 
        if (not WinnerUI:IsA("CanvasGroup")) then continue end 
        AnimateWinnerUI(WinnerUI, 0.1, 1)

        task.wait(0.2)
        WinnerUI.Parent = nil 
        table.insert(CachedWinnersUI, WinnerUI)
    end 

    const BackgroundTransparencyReverseTween = TweenService:Create(GameOverUI, TweenInfo.new(0.65), {BackgroundTransparency = 1})
    const WinTextTransparencyReverseTween = TweenService:Create(GameOverUI.WinText, TweenInfo.new(0.5), {TextTransparency = 1})
    const CoinRewardsTextTransparencyReverseTween = TweenService:Create(GameOverUI.CoinsReward, TweenInfo.new(0.5), {TextTransparency = 1})
    const UiStrokeReverseTween = TweenService:Create(GameOverUI.WinText.UIStroke, TweenInfo.new(0.65), {Transparency = 1})
    const UiStroke2ReverseTween = TweenService:Create(GameOverUI.CoinsReward.UIStroke, TweenInfo.new(0.65), {Transparency = 1})
    const RememberLkeFavorite = TweenService:Create(GameOverUI.RememberToLikeAndFavorite, TweenInfo.new(0.5), {GroupTransparency = 1})

    RememberLkeFavorite:Play()
    BackgroundTransparencyReverseTween:Play()
    WinTextTransparencyReverseTween:Play()
    CoinRewardsTextTransparencyReverseTween:Play()
    UiStroke2ReverseTween:Play()
    UiStrokeReverseTween:Play()

    task.wait(1.5)
    RememberToLikeAndFavorite.Visible = false
    GameOverUI.Visible = false 

end

--------------MODULE
const GameOverUI_Module = {}

function GameOverUI_Module:Init()
    GameOver_Event.OnClientEvent:Connect(GameOverUIAnim)
end

return GameOverUI_Module