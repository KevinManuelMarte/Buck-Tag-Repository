type ShopItemInfo = {
    ZIndex: number,
    ItemColor: Color3,
    Type: "BombSkin" | "ChatTitle" | "Coins" | "ChickenSkin",
    ImageID: string?,
    Parts: {[string]: {
        ["Color"]: Color3,
        ["Material"]: Enum.Material
    }
}?,
    GamepassID: number?,
    ProductID: number?,
    WinsRequired: number?,
    BadgeID: number?,
    CoinsRequired: number?

}

const BombSkinsInfo: {[string]: ShopItemInfo} = {
    ["Roof Tiles"] = {
        ZIndex = 1,
        ItemColor = Color3.fromRGB(218, 133, 65):ToHex(),
        Type = "BombSkin",
        ImageID = "139604079066557",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.Metal,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(218, 133, 65),
                Material = Enum.Material.ClayRoofTiles,
            },
        },
        GamepassID = 2121697769,
        WinsRequired = 25,
        CoinsRequired = 300,
    },
    ["Cracked Lava"] = {
        ZIndex = 1,
        ItemColor = Color3.fromRGB(213, 115, 61):ToHex(),
        Type = "BombSkin",
        ImageID = "80430302013334",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.Metal,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(213, 115, 61),
                Material = Enum.Material.CrackedLava,
            },
        },
        GamepassID = 2121697769,
        WinsRequired = 25,
        CoinsRequired = 300,
    },
    ["Cobblestone"] = {
        ZIndex = 1,
        ItemColor = Color3.fromRGB(99, 95, 98):ToHex(),
        Type = "BombSkin",
        ImageID = "106499187376618",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.Metal,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.Cobblestone,
            },
        },
        GamepassID = 2121697769,
        WinsRequired = 25,
        CoinsRequired = 300,
    },
    ["Diamond Plate"] = {
        ZIndex = 1,
        ItemColor = Color3.fromRGB(99, 95, 98):ToHex(),
        Type = "BombSkin",
        ImageID = "95148796237385",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.Metal,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.DiamondPlate,
            },
        },
        GamepassID = 2121697769,
        WinsRequired = 25,
        CoinsRequired = 300,
    },
    ["Neon Orange"] = {
        ZIndex = 1,
        ItemColor = Color3.fromHex("#D5733D"),
        Type = "BombSkin",
        ImageID = "123772669938078",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(247, 237, 245),
                Material = Enum.Material.Neon,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(213, 115, 61),
                Material = Enum.Material.Neon,
            },
        },
        GamepassID = 2102147022,
        WinsRequired = 75,
        CoinsRequired = 300,
    },
    ["Neon Green"] = {
        ZIndex = 2,
        ItemColor = Color3.fromHex("#00FF00"),
        ImageID = "81949843939928",
        Type = "BombSkin",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(247, 237, 245),
                Material = Enum.Material.Neon,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(0, 255, 0),
                Material = Enum.Material.Neon,
            },
        },
        GamepassID = 2102147022,
        WinsRequired = 75,
        CoinsRequired = 300,
    },
    ["Neon Pink"] = {
        ZIndex = 3,
        ItemColor = Color3.fromHex("#FF00BF"),
        ImageID = "108962914395320",
        Type = "BombSkin",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(247, 237, 245),
                Material = Enum.Material.Neon,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(255, 0, 191),
                Material = Enum.Material.Neon,
            },
        },
        GamepassID = 2102147022,
        WinsRequired = 35,
        CoinsRequired = 300,
    },
    ["Neon Red"] = {
        ZIndex = 4,
        ItemColor = Color3.fromHex("#FF5959"),
        ImageID = "111089101238315",
        Type = "BombSkin",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(247, 237, 245),
                Material = Enum.Material.Neon,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(255, 89, 89),
                Material = Enum.Material.Neon,
            },
        },
        GamepassID = 2102147022,
        WinsRequired = 75,
        CoinsRequired = 300,
    },
    ["Neon Cyan"] = {
        ZIndex = 5,
        ItemColor = Color3.fromHex("#04AFEC"),
        ImageID = "102326123517184",
        Type = "BombSkin",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(247, 237, 245),
                Material = Enum.Material.Neon,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Neon,
            },
            BombSphere = {
                Color = Color3.fromRGB(4, 175, 236),
                Material = Enum.Material.Neon,
            },
        },
        GamepassID = 2102147022,
        WinsRequired = 75,
        CoinsRequired = 300,
    },
    JoinGroup = {
        ZIndex = 6,
        ItemColor = Color3.fromHex("#AA5500"),
        ImageID = "83469395283545",
        Type = "BombSkin",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(247, 237, 245),
                Material = Enum.Material.Metal,
            },
            BombCord = {
                Color = Color3.fromRGB(255, 255, 204),
                Material = Enum.Material.Metal,
            },
            BombSphere = {
                Color = Color3.fromRGB(170, 85, 0),
                Material = Enum.Material.Metal,
            },
        },
        GamepassID = nil,
        WinsRequired = nil,
    },
    Default = {
        ZIndex = 7,
        ItemColor = Color3.fromHex("#111111"),
        ImageID = "131491107271645",
        Type = "BombSkin",
        Parts = {
            BombExtraDecoration = {
                Color = Color3.fromRGB(99, 95, 98),
                Material = Enum.Material.Plastic,
            },
            BombCord = {
                Color = Color3.fromRGB(248, 217, 109),
                Material = Enum.Material.Plastic,
            },
            BombSphere = {
                Color = Color3.fromRGB(17, 17, 17),
                Material = Enum.Material.Plastic,
            },
        },
        GamepassID = nil,
        WinsRequired = nil,
    },

    -- TITLES
    ["Default Title"] = {
        ZIndex = 8,
        ItemColor = Color3.fromHex("#CC24FF"),
        Type = "ChatTitle",
        ImageID = "",
    },
    ["Member"] = {
        ZIndex = 9,
        ItemColor = Color3.fromHex("#FFC977"),
        Type = "ChatTitle",
        ImageID = "108528264089323",
    },
    ["Runner"] = {
        ZIndex = 10,
        ItemColor = Color3.fromHex("#FF9E77"),
        Type = "ChatTitle",
        ImageID = "74787697175915",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Tagger"] = {
        ZIndex = 11,
        ItemColor = Color3.fromHex("#FF5555"),
        Type = "ChatTitle",
        ImageID = "97170836630285",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Untouchable"] = {
        ZIndex = 12,
        ItemColor = Color3.fromHex("#24D6FF"),
        Type = "ChatTitle",
        ImageID = "103268356954060",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Survivor"] = {
        ZIndex = 13,
        ItemColor = Color3.fromHex("#65D67B"),
        Type = "ChatTitle",
        ImageID = "71831093553897",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Speedster"] = {
        ZIndex = 14,
        ItemColor = Color3.fromHex("#D800FF"),
        Type = "ChatTitle",
        ImageID = "132146673908499",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Escape Artist"] = {
        ZIndex = 15,
        ItemColor = Color3.fromHex("#B58CFF"),
        Type = "ChatTitle",
        ImageID = "119036339072359",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Quick Feet"] = {
        ZIndex = 16,
        ItemColor = Color3.fromHex("#75E6DA"),
        Type = "ChatTitle",
        ImageID = "119543913659286",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Untagged"] = {
        ZIndex = 17,
        ItemColor = Color3.fromHex("#0020FF"),
        Type = "ChatTitle",
        ImageID = "96840774349177",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },
    ["Evasive"] = {
        ZIndex = 18,
        ItemColor = Color3.fromHex("#FF8AC7"),
        Type = "ChatTitle",
        ImageID = "70704304953575",
        GamepassID = 2107822465,
        CoinsRequired = 60,
    },

    -- COINS
    ["50 Coins"] = {
        ZIndex = 19,
        ItemColor = Color3.fromHex("#FFC977"),
        Type = "Coins",
        ImageID = "120127131252388",
        ProductID = 3738545503,
    },
    ["100 Coins"] = {
        ZIndex = 20,
        ItemColor = Color3.fromHex("#FFD45C"),
        Type = "Coins",
        ImageID = "88366615344134",
        ProductID = 3738545604,
    },
    ["200 Coins"] = {
        ZIndex = 21,
        ItemColor = Color3.fromHex("#FFB52E"),
        Type = "Coins",
        ImageID = "112266529584801",
        ProductID = 3738545733,
    },
    ["500 Coins"] = {
        ZIndex = 22,
        ItemColor = Color3.fromHex("#FF9500"),
        Type = "Coins",
        ImageID = "128354824655434",
        ProductID = 3738545860,
    },

    ----------------CHICKENS SKINS
    ["Default Chicken Skin"] = {
        ZIndex = 1,
        ItemColor = Color3.fromHex("#CC24FF"),
        Type = "ChickenSkin",
        ImageID = "92579332583472",
    },
    ["Elegant Flow"] = {
        ZIndex = 2,
        ItemColor = Color3.fromHex("#D5733D"),
        Type = "ChickenSkin",
        ImageID = "129706830980681",
        GamepassID = 2122104361,
        WinsRequired = 75,
        CoinsRequired = 700,
    },
    ["King"] = {
        ZIndex = 3,
        ItemColor = Color3.fromHex("#D5733D"),
        Type = "ChickenSkin",
        ImageID = "139436209262809",
        GamepassID = 2122104361,
        WinsRequired = 50,
        CoinsRequired = 600,
    },
    ["Military"] = {
        ZIndex = 4,
        ItemColor = Color3.fromHex("#D5733D"),
        Type = "ChickenSkin",
        ImageID = "78888151682256",
        GamepassID = 2122104361,
        WinsRequired = 35,
        CoinsRequired = 450,
    },
    ["Dark Knight"] = {
        ZIndex = 5,
        ItemColor = Color3.fromHex("#D5733D"),
        Type = "ChickenSkin",
        ImageID = "108961851602056",
        GamepassID = 2122104361,
        WinsRequired = 25,
        CoinsRequired = 350,
    },
    ["Mysterious"] = {
        ZIndex = 6,
        ItemColor = Color3.fromHex("#D5733D"),
        Type = "ChickenSkin",
        ImageID = "135077073918628",
        GamepassID = 2122104361,
        WinsRequired = 15,
        CoinsRequired = 300,
    },
    ["Star"] = {
        ZIndex = 19,
        ItemColor = Color3.fromHex("#ffdc4e"),
        Type = "ChickenSkin",
        ImageID = "110648946872841",
        GamepassID = 2122104361,
        WinsRequired = 30,
        CoinsRequired = 400,
    },
    ["Tree"] = {
        ZIndex = 20,
        ItemColor = Color3.fromHex("#ffdc4e"),
        Type = "ChickenSkin",
        ImageID = "76731500800470",
        GamepassID = 2122104361,
        WinsRequired = 30,
        CoinsRequired = 400,
    },
}

 
return BombSkinsInfo