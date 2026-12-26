
-------------SERVICES
const DataStoreService = game:GetService("DataStoreService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

-------------MODULES

-------------EVENTS

-------------VARIABLES
const GlobalWinsData = DataStoreService:GetOrderedDataStore("GlobalWinsData")
const GlobalDonationsData = DataStoreService:GetOrderedDataStore("GlobalDonationsData")
const GlobalUsersData = DataStoreService:GetDataStore("GlobalUsersData")

--Global leaderboards assets
const GlobalLeaderboardUser_UITemplate = ReplicatedStorage.Shared.Assets.GlobalLeaderboardUserTemplate

const GlobalLeaderboards_Boards = workspace.Lobby.GlobalLeaderboards
const GlobalLeaderboardsTimer = GlobalLeaderboards_Boards.TimerPart
const GlobalTimer_TextLabel = GlobalLeaderboardsTimer.TimerUI.TimerText
const GlobalWins_List = GlobalLeaderboards_Boards.Wins.SurfaceUI.UI.UsersList
const GlobalDonations_List = GlobalLeaderboards_Boards.Donations.SurfaceUI.UI.UsersList

const PlayersProfilesData: {[string]: UserProfileData} = {}

--Types
type GlobalLeaderboardUser = {
    Username: string,
    DisplayName: string,
    UserImage: string,
    Value: number,
    Type: "Wins" | "Donations",
    Position: number
}

type UserProfileData = {
    Username: string,
    DisplayName: string,
    UserImage: string
}

--Colors for people in the 3rd, 2nd and 1rd place
const PositionsColors = {
    [1] = Color3.new(1, 0.94902, 0.384314),
    [2] = Color3.new(0.572549, 0.572549, 0.572549),
    [3] = Color3.new(0.501961, 0.380392, 0.152941)
}
------------FUNCTIONS
const function GetPlayerProfileData(UserID: string): UserProfileData?

    if (PlayersProfilesData[UserID]) then return PlayersProfilesData[UserID] end

    local UserSucess, UserData =   pcall(function()
		return GlobalUsersData:GetAsync(UserID)
	end)

	if (UserSucess == false or UserData == nil) then return end
		
	--{Image, DisplayName, player.Name,  profile.Data.Studs, profile.Data.TimeSpent, profile.Data.Coins}
    const ProfileData: UserProfileData = {
        Username = UserData[1],
        DisplayName = UserData[2],
        UserImage = UserData[3]
    }

    PlayersProfilesData[UserID] = ProfileData

    return ProfileData
end

const function GetGlobalLeaderboardsData ()
    const Sucess_Wins, WinsPage = pcall(function(...)
        return GlobalWinsData:GetSortedAsync(false, 30)
    end)
    const Sucess_Donations, DonationsPage = pcall(function(...)
        return GlobalDonationsData:GetSortedAsync(false, 30)
    end)


    const GlobalLeaderboardsUsers = {}

    const function InserDataIntoTable(UserID: string, Value: number, Position: number, Type: "Wins" | "Donations") 
        const ProfileData = GetPlayerProfileData(UserID)

        if (not ProfileData) then return  end 

        const Data: GlobalLeaderboardUser = {
            Username = ProfileData.Username,
            DisplayName = ProfileData.DisplayName,
            UserImage = ProfileData.UserImage,
            Value = Value,
            Type = Type,
            Position = Position
        }

        table.insert(GlobalLeaderboardsUsers, Data)
    end

    if (Sucess_Wins) then 
        const Page = WinsPage:GetCurrentPage()

        for Position: number, Data in Page do 
            const UserID = Data.key 
            InserDataIntoTable(UserID, Data.value, Position, "Wins")
        end 
    end

    if (Sucess_Donations) then 
        const Page = DonationsPage:GetCurrentPage()
        for Position: number, Data in Page do 
            const UserID = Data.key 
            InserDataIntoTable(UserID, Data.value, Position, "Donations")
        end
    end

    return GlobalLeaderboardsUsers
end

const function CreateGlobalLeaderboardUserFrame(UserData: GlobalLeaderboardUser): typeof(GlobalLeaderboardUser_UITemplate)
    const NewUserFrame = GlobalLeaderboardUser_UITemplate:Clone()
    NewUserFrame.UserPhoto.Image = UserData.UserImage
    NewUserFrame.Container.UserName.Text = `{UserData.DisplayName} @{UserData.Username}`
    NewUserFrame.Container.Value.Text = UserData.Value

    NewUserFrame.UserPhoto.ImageTransparency = 1
    NewUserFrame.UserPhoto.BackgroundTransparency = 1
    NewUserFrame.Container.UserName.TextTransparency = 1
    NewUserFrame.Container.Value.TextTransparency = 1

    if (PositionsColors[UserData.Position]) then  
        NewUserFrame.BackgroundColor3 = PositionsColors[UserData.Position]
    end 

    return NewUserFrame
end


local function RefreshGlobalLeaderboards()
    for i, instance in GlobalDonations_List:GetChildren() do 
        if (instance:IsA("UIListLayout")) then continue end 
        instance:Destroy()
    end 

    for i, instance in GlobalWins_List:GetChildren() do 
        if (instance:IsA("UIListLayout")) then continue end 
        instance:Destroy()
    end 

    const GlobalLeaderboardsData = GetGlobalLeaderboardsData()

    task.defer(function()
        for i, UserData in GlobalLeaderboardsData do
            const NewFrame = CreateGlobalLeaderboardUserFrame(UserData)

            if (UserData.Type == "Donations") then 
                NewFrame.Parent = GlobalDonations_List
            else 
                NewFrame.Parent = GlobalWins_List
            end

            for i, instance in NewFrame:GetDescendants() do
                if (instance:IsA("TextLabel")) then 
                    TweenService:Create(instance, TweenInfo.new(1), {TextTransparency = 0}):Play()
                elseif (instance:IsA("ImageLabel")) then 
                    TweenService:Create(instance, TweenInfo.new(1), {BackgroundTransparency = 0, ImageTransparency = 0}):Play()
                end 
            end

            task.wait(0.1)
        end
    end)

end 
-------------MODULE
const GlobalLeaderboardsManager = {}

function GlobalLeaderboardsManager:Init()
    RefreshGlobalLeaderboards()

    task.spawn(function()
        local TimeBeforeReset = 30

        while task.wait(1) do 
            TimeBeforeReset -= 1
            const Minutes = math.floor(TimeBeforeReset / 60)
            const RemainingSeconds = math.floor(TimeBeforeReset % 60)

            GlobalTimer_TextLabel.Text = `{string.format("%02d:%02d", Minutes, RemainingSeconds)} until reset`
            if (TimeBeforeReset <= 0) then 
                RefreshGlobalLeaderboards()
                TimeBeforeReset = 2 * 60
            end 
        end 
    end)

end
return GlobalLeaderboardsManager