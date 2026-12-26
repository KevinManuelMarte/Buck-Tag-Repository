-------------SERVICES
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TextChatService = game:GetService("TextChatService")

-------------EVENTS
const ServerMessage = ReplicatedStorage.Shared.Events.Misc.ServerMessage

-------------DONATION DEV PRODUCTS LIST

-------------VARIABLES
const TextChannels = TextChatService:WaitForChild("TextChannels")
const GeneralChannel: TextChannel = TextChannels:WaitForChild("RBXGeneral")

------------FUNCTIONS


-------------MODULE
const ServerMessagesHandler = {}

function ServerMessagesHandler:Init()
    ServerMessage.OnClientEvent:Connect(function(Message: string)
        GeneralChannel:DisplaySystemMessage(Message)
    end)

    Players.PlayerAdded:Connect(function(player: Player)
        GeneralChannel:DisplaySystemMessage(`<font color="#004d00">{player.DisplayName} has joined!</font>`)
    end)

end 

return ServerMessagesHandler