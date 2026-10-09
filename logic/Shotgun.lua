local Timer = require("engine.timer")
local config = require("config")

local Shotgun = {}

function Shotgun.load()
    config.load()
    Shotgun.sprite = love.graphics.newImage("assets/shotgun.png")
    Shotgun.rotation = 0
    Shotgun.x = config.screenWidth / 2
    Shotgun.y = config.screenHeight
    Shotgun.bullets = 3
    Shotgun.width = Shotgun.sprite:getWidth()
    Shotgun.height = Shotgun.sprite:getHeight()
    Shotgun.size = 0.5
    Shotgun.shellSprite = love.graphics.newImage("assets/shell.png")
end

function Shotgun.update(dt)
    if not Timer.shooting then
        local mouseX, mouseY = love.mouse.getPosition()
        Shotgun.rotation = math.atan2((mouseY - Shotgun.y), (mouseX - Shotgun.x))
    end
end

function Shotgun.draw()
    love.graphics.draw(Shotgun.sprite, Shotgun.x, Shotgun.y, Shotgun.rotation, Shotgun.size, Shotgun.size,
        Shotgun.width / 2, Shotgun.height / 2)
    for i = 1, Shotgun.bullets, 1 do
        love.graphics.draw(Shotgun.shellSprite, 30 * i, config.screenHeight - 40, 0, 0.1, 0.1,
            Shotgun.shellSprite:getWidth() / 2, Shotgun.shellSprite:getHeight() / 2)
    end
end

return Shotgun
