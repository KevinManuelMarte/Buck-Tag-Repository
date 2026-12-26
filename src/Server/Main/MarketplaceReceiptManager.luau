-------------SERVICES
const Players = game:GetService("Players")
const MarketplaceService = game:GetService("MarketplaceService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")


-------------MODULES
const PlayersDataManager = require("./PlayerDataManager")
const LeaderboardManager = require("./LeaderboardManager")
const MiscUtility = require("@game/ReplicatedStorage/Shared/ModuleScripts/Misc/MiscUtility")

-------------EVENTS
const PlayerDonate = ReplicatedStorage.Shared.Events.PlayerDonate
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

-------------DONATION DEV PRODUCTS LIST
const DonationDevProducts = {
    ["Donation_10"] = {
        ProductID = 3728519289,
        Type = "Donations",
        Amount = 10
    },
    ["Donation_50"] = {
        ProductID = 3728519818,
        Type = "Donations",
        Amount = 50
    },
    ["Donation_100"] = {
        ProductID = 3728519885,
        Type = "Donations",
        Amount = 100
    },
    ["Donation_500"] = {
        ProductID = 3728519932,
        Type = "Donations",
        Amount = 500
    },

    ["50 Coins"] = {
        ProductID = 3738545503,
        Type = "Coins",
        Amount = 50
    },
    
    ["100 Coins"] = {
        ProductID = 3738545733,
        Type = "Coins",
        Amount = 100
    },
    
    ["200 Coins"] = {
        ProductID = 3738545733,
        Type = "Coins",
        Amount = 200
    },
    
    ["500 Coins"] = {
        ProductID = 3738545860,
        Type = "Coins",
        Amount = 500
    },

}
-------------VARIABLES
const TextChannels = TextChatService:WaitForChild("TextChannels")
const GeneralChannel: TextChannel = TextChannels:WaitForChild("RBXGeneral")

------------FUNCTIONS
const function HandleDonationRequest(Player: Player, DonationName: string)
    const DonationData = DonationDevProducts[DonationName]
	const ProductID: number =  DonationData.ProductID

    MarketplaceService:PromptProductPurchase(Player, ProductID)
end 

const function HandleDonationProcessReceipt(RecipientInfo)
    const ProductID = RecipientInfo.ProductId 
	const PlayerID = RecipientInfo.PlayerId
	local Section: any?
	
	local Player = Players:GetPlayerByUserId(PlayerID)
	
	if (not Player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	
	for i, section in DonationDevProducts do
		if (section.ProductID == ProductID) then
			Section = section
		end
	end

    if (not Section) then return warn("DONATIONS SECTION NOT FOUND") end 
	
    const Profile = PlayersDataManager:GetProfile(Player)

    if (not Profile) then return end
    
    if (Section.Type == "Donations") then 
        Profile.Data["Donation Points"] += Section.Amount
        PlayersDataManager:UpdatePlayerGlobalStats(Player)
        ServerMessage:FireAllClients(`<font color="#FF5555">{Player.DisplayName}</font> has donated <font color="#00e600">{Section.Amount}</font> robux! <font color="#00e600">Thanks for the contribution!</font>`)
        MiscUtility:CreateAndPlaySound('DonationDoneNotif')
    else 
        Profile.Data["Coins"] += Section.Amount
        ServerMessage:FireAllClients(`<font color="#FF5555">{Player.DisplayName}</font> has bought <font color="#ffd900">{Section.Amount}</font> coins! <font color="#0000ff">Thanks for the contribution!</font>`)
        MiscUtility:CreateAndPlaySound('CoinsBoughtNotif')
    end 
     
    LeaderboardManager:UpdatePlayerStats(Player)
    
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-------------MODULE
const DonationsManager = {}

function DonationsManager:Init()
    PlayerDonate.OnServerEvent:Connect(HandleDonationRequest)
    MarketplaceService.ProcessReceipt = HandleDonationProcessReceipt
end 

return DonationsManager