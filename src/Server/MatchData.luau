type MatchData = {
    Gamemode: "NORMAL" | "LAST ONE WINS" | "MEGA BOMB",
    RoundTimeLeft: number,
    BombWaitExplosionTime: number,
    RoundWalkSpeed: number,
    RoundJumpPower: number
}

const MatchData = {
    Gamemode = "NORMAL",
    RoundTimeLeft = 3 * 60,
    BombWaitExplosionTime = 30,
    RoundWalkSpeed = 40,
    RoundJumpPower = 80 ,
}

return MatchData