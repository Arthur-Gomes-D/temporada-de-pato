local Timer = require("engine.timer")
local config = require("config")

local Shotgun = {}

function Shotgun.load()
    config.load()
    Shotgun.sprite = love.graphics.newImage("assets/shotgun.png")
    Shotgun.explosion = love.graphics.newImage("assets/Explosion.png")
    Shotgun.rotation = 0
    Shotgun.bullets = 3
    Shotgun.width = Shotgun.sprite:getWidth()
    Shotgun.height = Shotgun.sprite:getHeight()
    Shotgun.size = 0.5
    Shotgun.shellSprite = love.graphics.newImage("assets/shell.png")
    Shotgun.shots = {}
end

function Shotgun.update(dt)
    if not Timer.shooting then
        local mouseX, mouseY = love.mouse.getPosition()
        Shotgun.rotation = math.atan2((mouseY - config.screenHeight), (mouseX - config.screenWidth / 2))
    end
    for key, value in pairs(Shotgun.shots) do
        if value.timer > 0.1 then
            table.remove(Shotgun.shots, key)
        end
        value.timer = value.timer + dt
    end
end

function Shotgun.draw()
    for key, value in pairs(Shotgun.shots) do
        love.graphics.draw(Shotgun.explosion, value.x, value.y, value.rot, 0.1, 0.1, value.width / 2, value.height / 2)
    end
    love.graphics.draw(Shotgun.sprite, config.screenWidth / 2, config.screenHeight, Shotgun.rotation, Shotgun.size,
        Shotgun.size,
        Shotgun.width / 2, Shotgun.height / 2)
    for i = 1, Shotgun.bullets, 1 do
        love.graphics.draw(Shotgun.shellSprite, 30 * i, config.screenHeight - 40, 0, 0.1, 0.1,
            Shotgun.shellSprite:getWidth() / 2, Shotgun.shellSprite:getHeight() / 2)
    end
end

function Shotgun.mousepressed(x, y, button, istouch, presses)
    if button == 1 then
        table.insert(Shotgun.shots,
            { x = x, y = y, width = Shotgun.explosion:getWidth(), height = Shotgun.explosion:getHeight(), timer = 0, rot = math.random(-200, 200)})
    end
end

return Shotgun
