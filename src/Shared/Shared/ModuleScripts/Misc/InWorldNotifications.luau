------------MODULES
const TweenService = game:GetService("TweenService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

------------EVENTS
const CreateInWorldNotification: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.CreateInWorldNotification

------------VARIABLES
const NotificationPart = game.ReplicatedStorage.Shared.Assets.InWorldNotificationPart
const SavedNotificationsText = {}

------------MODULE
local InWorldNotifications = {}

--the template's own look; pooled notifications are reset to it unless a Style is given
const TemplateText = NotificationPart.GUI.NotificationText
const DEFAULT_FONT: Font = TemplateText.FontFace
const DEFAULT_STROKE_COLOR: Color3 = TemplateText.UIStroke.Color
const DEFAULT_STROKE_THICKNESS: number = TemplateText.UIStroke.Thickness

export type NotificationStyle = {Font: Font?, StrokeColor: Color3?, StrokeThickness: number?}

function InWorldNotifications:Init()
    CreateInWorldNotification.OnClientEvent:Connect(function(...)
        InWorldNotifications:CreateNotification(...)
    end)
end 

function InWorldNotifications:CreateNotification (Location: Vector3, Text: string, Color: Color3, Style: NotificationStyle?)
    if (RunService:IsServer()) then 
        CreateInWorldNotification:FireAllClients(Location, Text, Color, Style)
        return
    end 
    
    const Notification = SavedNotificationsText[1] or NotificationPart:Clone() 
	Notification.Position = Location 
	Notification.GUI.NotificationText.Text = Text
	Notification.GUI.NotificationText.TextColor3 = Color
	Notification.GUI.NotificationText.TextTransparency = 0
	Notification.GUI.NotificationText.UIStroke.Transparency = 0
	Notification.GUI.NotificationText.FontFace = (Style and Style.Font) or DEFAULT_FONT
	Notification.GUI.NotificationText.UIStroke.Color = (Style and Style.StrokeColor) or DEFAULT_STROKE_COLOR
	Notification.GUI.NotificationText.UIStroke.Thickness = (Style and Style.StrokeThickness) or DEFAULT_STROKE_THICKNESS
	
	Notification.Parent = workspace
	
	if (SavedNotificationsText[1]) then
		table.remove(SavedNotificationsText, 1)
	end

	TweenService:Create(Notification, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Position = Notification.Position + Vector3.new(0, 3, 0)}):Play()
	task.delay(1, function()
		TweenService:Create(Notification.GUI.NotificationText, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = 1}):Play()
		TweenService:Create(Notification.GUI.NotificationText.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 1}):Play()
		task.wait(0.5)
		
		table.insert(SavedNotificationsText, Notification)
		Notification.Parent = nil
	end)
end

return InWorldNotifications
