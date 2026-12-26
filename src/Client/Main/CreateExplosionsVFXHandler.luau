-------------SERVICES
const ReplicatedStorage = game:GetService("ReplicatedStorage")
-------------MODULES

-------------EVENTS
const CreateExplosionVFX_Event: RemoteEvent = ReplicatedStorage.Shared.Events.Misc.CreateExplosionVFX

-------------VARIABLES
const ExplosionATT = ReplicatedStorage.Shared.Assets.ExplosionATT

--Skins VFXs info
const VFXsInfo = {
    ["Neon Cyan"] = {
        ["orange"] = {
            Color  = ColorSequence.new(Color3.new(0, 0.815686, 1)),
            Brightness = 20,
            Texture = "rbxassetid://5234388158"
        },
        ["smoke"] = {
            Transparency = NumberSequence.new(1)
        },
        ["sparks"] = {
            Transparency = NumberSequence.new(1)
        }
    },
    ["Neon Orange"] = {
        ["orange"] = {
            Color  = ColorSequence.new(Color3.new(1, 0.584314, 0)),
            Brightness = 20,
            Texture = "rbxassetid://5234388158"
        },
        ["smoke"] = {
            Transparency = NumberSequence.new(1)
        },
        ["sparks"] = {
            Transparency = NumberSequence.new(1)
        }
    },
    ["Neon Green"] = {
        ["orange"] = {
            Color  = ColorSequence.new(Color3.new(0, 1, 0.05098)),
            Brightness = 20,
            Texture = "rbxassetid://5234388158"
        },
        ["smoke"] = {
            Transparency = NumberSequence.new(1)
        },
        ["sparks"] = {
            Transparency = NumberSequence.new(1)
        }
    },
    ["Neon Red"] = {
        ["orange"] = {
            Color  = ColorSequence.new(Color3.new(1, 0, 0)),
            Brightness = 20,
            Texture = "rbxassetid://5234388158"
        },
        ["smoke"] = {
            Transparency = NumberSequence.new(1)
        },
        ["sparks"] = {
            Transparency = NumberSequence.new(1)
        }
    },
    ["Neon Pink"] = {
        ["orange"] = {
            Color  = ColorSequence.new(Color3.new(1, 0, 0.917647)),
            Brightness = 20,
            Texture = "rbxassetid://5234388158"
        },
        ["smoke"] = {
            Transparency = NumberSequence.new(1)
        },
        ["sparks"] = {
            Transparency = NumberSequence.new(1)
        }
    }
}

-------------MODULE
const CreateExplosionsVFXHandler = {}

function CreateExplosionsVFXHandler:Init()
    CreateExplosionVFX_Event.OnClientEvent:Connect(function(Position: string, SelectedBombSkin: string, CurrentGamemodeIsMegaBomb: boolean)
        const NewExplosionAtt = ExplosionATT:Clone()
        NewExplosionAtt.WorldPosition = Position

        const VFXInfo = VFXsInfo[SelectedBombSkin]

        if (VFXInfo) then 
            for Part: string, Properties in VFXInfo do 
                for PropertyName: string, PropertyValue in Properties do 
                    const ExplosionPart: Instance = NewExplosionAtt[Part]
                    ExplosionPart[PropertyName] = PropertyValue
                end 
            end 
        end 

        NewExplosionAtt.Parent = workspace


        if (CurrentGamemodeIsMegaBomb) then 
            for i, particle: Instance in NewExplosionAtt:GetChildren() do 
                if (not particle:IsA("ParticleEmitter")) then continue end 
                particle.Size = NumberSequence.new(10)
            end 
        end 

        
        NewExplosionAtt.glare:Emit(20)
        NewExplosionAtt.glow:Emit(2.5)
        NewExplosionAtt.orange:Emit(100)
        NewExplosionAtt.shockwave:Emit(2.5)
        NewExplosionAtt.smoke:Emit(100)
        NewExplosionAtt.sparks:Emit(100)

        task.delay(10, function()
            NewExplosionAtt:Destroy()
        end)
    end)
end 

return CreateExplosionsVFXHandler
