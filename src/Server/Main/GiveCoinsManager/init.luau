-------------SERVICES
const ServerScriptService = game:GetService("ServerScriptService")
-------------MODULES
const PlayerDataManager = require("./PlayerDataManager")
const LeaderboardManager = require("./LeaderboardManager")

-------------EVENTS
const GiveCoinsToPlayer_Event = ServerScriptService.GiveCoinsToPlayer

-------------VARIABLES
const SourcesCoins = {
    ["Tag"] = 2,
}
------------FUNCTIONS
local function GiveCoinsToPlayer (Player: Player, Source: "Win" | "Tag") 
    task.defer(function()
        const PlayerProfile = PlayerDataManager:GetProfile(Player)
        if (not PlayerProfile) then return end 

        PlayerProfile.Data.Coins += SourcesCoins[Source]  
        
        LeaderboardManager:UpdatePlayerStats(Player)
    end)

end 

-------------MODULE
const GiveCoinsManager = {}

function GiveCoinsManager:Init()
    GiveCoinsToPlayer_Event.Event:Connect(GiveCoinsToPlayer)
end 

return GiveCoinsManager