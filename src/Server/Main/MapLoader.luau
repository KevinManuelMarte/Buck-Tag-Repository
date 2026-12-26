-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")
const Lighting = game:GetService("Lighting")

const TweenService = game:GetService("TweenService")
local Default = require(ReplicatedStorage.Client.ModuleScripts.Libraries.Icon_TopBar.Features.Themes.Default)
-------------MODULES


-------------VARIABLES
const DefaultSkybox = ReplicatedStorage.Shared.Assets.DefaultSkybox


const CurrentMap = workspace.Game.CurrentMap
const CurrentMap_Center = CurrentMap.Center

------------FUNCTIONS
const function LoadLightingSettings(Map: Folder) 
	const LightingSettings = Map:FindFirstChild("LightingSettings")

	if LightingSettings == nil then 
		warn("Lighting settings module was not found inside map: " .. Map.Name)
		return
	end

    const SettingsToChange = {}
    for setting: string, Value: number in require(LightingSettings) do 
        SettingsToChange[setting] = Value

    end 

    TweenService:Create(Lighting, TweenInfo.new(2), SettingsToChange):Play()
end

const function LoadMapSkybox(Map: Folder) 
    const CurrentSkybox = Lighting:FindFirstChildWhichIsA("Sky")
    if (CurrentSkybox) then CurrentSkybox:Destroy() end

    const MapSky: Sky = Map:FindFirstChildWhichIsA("Sky") or DefaultSkybox
    MapSky:Clone().Parent = Lighting
end 
-------------MODULE
const MapLoader = {}

function MapLoader:LoadRandomMap(MapType: "NormalMaps" | "FallingFloor" | "PaintTheFloor" | "PropHunt")
    const Maps = ServerStorage.Maps[MapType]:GetChildren()
    const MapSelected = Maps[math.random(1, #Maps)]

    if (not MapSelected) then return warn("Wasnt able to find any maps to load!") end 
    if (not MapSelected:IsA("Folder")) then return warn("Map needs to be in a folder") end 
    
    const MapAssets: Model? = MapSelected:FindFirstChild("MapAssets") :: Model?
    if (not MapAssets) then return warn("Map assets need to be grouped in a model called MapAssets!") end 
    if (not MapAssets.PrimaryPart) then return warn("Maps need to have a primary part as their center") end

    MapAssets:PivotTo(CFrame.new(CurrentMap_Center.Position))


    for i, assetsContainer in MapAssets:GetChildren() do
        const CurrentMap_AssetsCont = CurrentMap:FindFirstChild(assetsContainer.Name)
        if (not CurrentMap_AssetsCont) then continue end


        CurrentMap_AssetsCont:ClearAllChildren()

        for i, asset in assetsContainer:GetChildren() do 
            asset:Clone().Parent = CurrentMap_AssetsCont
            task.wait(0.01)
        end
    end

    LoadMapSkybox(MapSelected)
    LoadLightingSettings(MapSelected)



    return
end 



return MapLoader