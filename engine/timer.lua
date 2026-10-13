local Timer = {}

function Timer.load()
    Timer.shotTimer = 0.3
    Timer.shooting = false
    Timer.RoundTitleTimer = 0
    Timer.InRoundTitle = true
end

function Timer.update(dt)
    Timer.shotTimer = Timer.shotTimer + dt
    Timer.RoundTitleTimer = Timer.RoundTitleTimer + dt
    if Timer.shotTimer > 0.3 then
        Timer.shooting = false
    else
        Timer.shooting = true
    end

    if Timer.RoundTitleTimer > 1 then
        Timer.InRoundTitle = false
    else
        Timer.InRoundTitle = true
    end
end

return Timer