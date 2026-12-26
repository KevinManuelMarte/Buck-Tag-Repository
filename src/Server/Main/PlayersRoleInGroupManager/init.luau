-------------SERVICES
const Players = game:GetService("Players")
const GroupService = game:GetService("GroupService")
-------------MODULES

-------------EVENTS

-------------VARIABLES


-------------FUNCTIONS
local function PlayerAdded(player: Player)
    
    const sucess, result = pcall(function(...)
        return GroupService:GetRolesInGroupAsync(player.UserId, 537476045)
    end)

    if (not sucess) then return end 
    if (not result.IsMember) then return end 

    player:SetAttribute("RoleInGroup", result.Roles[1].Name)
end 

-------------MODULE
const PlayersRoleInGroupManager = {}

function PlayersRoleInGroupManager:Init()
    for i, player in Players:GetPlayers() do 
        PlayerAdded(player)
    end 

    Players.PlayerAdded:Connect(function(player: Player)
        PlayerAdded(player)
    end)
end 

return PlayersRoleInGroupManager