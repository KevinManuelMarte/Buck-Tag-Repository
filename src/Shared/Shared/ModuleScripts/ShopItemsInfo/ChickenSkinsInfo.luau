const Accesories = game.ReplicatedStorage.Shared.Assets.Skins_Accesories

type SkinPart = {
    ChickenPartName: string,
    AccesoryModel: Model
}
const ChickensSkinsInfo: {[string]: {SkinPart}} = {
    ["Elegant Flow"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.ElegantFlow.ElegantFlow_CapAndGlases
        }
    },
    ["King"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.King.King_Crown
        }
    },
    ["Military"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.Military.Military_Helmet
        }
    },
    ["Dark Knight"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.DarkNight.DarkKnight_Helmet
        }
    },
    ["Mysterious"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.Mysterious.Mysterious_BasicHelmet
        }
    },
    ["Star"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.Star.Star_Hat
        }
    },
    ["Tree"] = {
        {
            ChickenPartName = "Head",
            AccesoryModel = Accesories.Tree.Tree_Hat
        }
    },
    ["Default Chicken Skin"] = {
    }
}

return ChickensSkinsInfo