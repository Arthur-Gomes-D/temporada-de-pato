local Timer = {}

function Timer.load()
    Timer.shotTimer = 0.3
    Timer.shooting = false
end

function Timer.update(dt)
    Timer.shotTimer = Timer.shotTimer + dt
    if Timer.shotTimer > 0.3 then
        Timer.shooting = false
    else
        Timer.shooting = true
    end
end

return Timer