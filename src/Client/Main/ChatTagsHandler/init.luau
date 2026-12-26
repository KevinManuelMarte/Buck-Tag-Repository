-------------SERVICES
const Players = game:GetService("Players")
const TextChatService = game:GetService("TextChatService")
-------------MODULES

-------------EVENTS

-------------VARIABLES

const ChatTagsColors = {
    ["Default Title"]= "#cc24ff",
    ["👑 Creator"] = "#CC24FF",
    ["Member"] = "#FFC977",
	["Runner"] = "#fbff00",
    ["Tagger"] = "#FF5555",
    ["Untouchable"] = "#24D6FF",
    ["Survivor"] = "#65D67B",
    ["Last Runner"] = "#FFB347",
	["Speedster"] = "#d800ff",
    ["Escape Artist"] = "#B58CFF",
    ["Quick Feet"] = "#75E6DA",
    ["Untagged"] = "#0020ff",
    ["Evasive"] = "#FF8AC7"
}
-------------MODULE




const ChatTagsHandler = {}

function ChatTagsHandler:Init()
    TextChatService.OnIncomingMessage = function(message: TextChatMessage)
        local textSource = message.TextSource
        if (not textSource) then return end 
        
        local player = Players:GetPlayerByUserId(textSource.UserId)
        if (not player) then return end 

        const ChatTitle: string? = player:GetAttribute("ChatTitle")
        if (not ChatTitle) then return end 

--[[         const RoleInGroup: string? = player:GetAttribute("RoleInGroup")
        if (not RoleInGroup) then return end  ]]
        const Title = ChatTitle == "Default Title" and "" or ChatTitle

        if (Title == "") then return end 

        local overrideProperties = Instance.new("TextChatMessageProperties")
        
        overrideProperties.PrefixText = `<font color="{ChatTagsColors[ChatTitle]}">[{Title}]</font> ` .. message.PrefixText
        return overrideProperties

    end
end 

return ChatTagsHandler