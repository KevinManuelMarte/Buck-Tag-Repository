type DailyReward = {
    Name: string,
    Type: "ChatTitle" | "Coins" | "BombSkin",
    ImageID: number,
    Amount: number,
}

const DailyRewards: {[number]: DailyReward} = {
    [1] = {
        Name = "20 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 20
    },
    [2] = {
        Name = "20 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 20
    },
    [3] = {
        Name = "Random Chat Title",
        Type = "ChatTitle",
        ImageID = 91685524750291,
        Amount = 0
    },
    [4] = {
        Name = "40 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 40
    },
    [5] = {
        Name = "20 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 20
    },
    [6] = {
        Name = "20 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 20
    },
    [7] = {
        Name = "Random Bomb Skin",
        Type = "BombSkin",
        ImageID = 123735788353931,
        Amount = 0
    },
    [8] = {
        Name = "60 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 60
    },
    [9] = {
        Name = "80 Coins",
        Type = "Coins",
        ImageID = 99505784813205,
        Amount = 80
    },
    [10] = {
        Name = "Random Bomb Skin",
        Type = "BombSkin",
        ImageID = 123735788353931,
        Amount = 0
    },
}

return DailyRewards