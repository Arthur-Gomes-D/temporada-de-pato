local Timer = require("engine.timer")
local config = require("config")
local Duck = {}
Duck.__index = Duck

function Duck.new(x, y, mult)
    local self = setmetatable({}, Duck)

    self.x = x
    self.y = y
    self.height = 50
    self.width = 50
    self.alive = true
    self.newX = math.random(0, config.screenWidth - self.width)
    self.newY = math.random(0, config.screenHeight / 2)
    self.type = math.random(1, 3)
    self.timer = 0
    self.speed = 100 + (0.5 * mult)
    self.escapingDir = 0
    self.points = 500 * self.type

    return self
end

function Duck:update(dt)
    if not Timer.shooting then
        if self.alive then
            if self.timer < 5 then
                if math.abs(self.x - self.newX) < 5 then
                    self.newX = math.random(0, config.screenWidth - self.width)
                elseif math.abs(self.y - self.newY) < 5 then
                    self.newY = math.random(0, config.screenHeight / 2)
                else
                    if self.x < self.newX then
                        self.x = self.x + self.speed * (self.type / 2) * dt
                    end
                    if self.x > self.newX then
                        self.x = self.x - self.speed * (self.type / 2) * dt
                    end
                    if self.y < self.newY then
                        self.y = self.y + self.speed * (self.type / 2) * dt
                    end
                    if self.y > self.newY then
                        self.y = self.y - self.speed * (self.type / 2) * dt
                    end
                end
            else
                local dirRanX = math.random(1, 2)
                self.escapingDir = dirRanX
                if dirRanX == 1 then
                    self.newX = math.random(config.screenWidth, config.screenWidth + 100)
                else
                    self.newX = math.random(0, -100)
                end
                self.newY = math.random(0, -100)
                self.timer = 0
            end
            self.timer = self.timer + dt
        else
            self.y = self.y + 400 * dt
        end
    end
end

function Duck:draw()
    -- duck types
    if not Timer.shooting then
        if self.type == 1 then
            love.graphics.setColor(0.219607843, 0.878431373, 0.396078431)
        elseif self.type == 2 then
            love.graphics.setColor(0.901960784, 0.423529412, 0.125490196)
        else
            love.graphics.setColor(0.890196078, 0.090196078, 0.062745098)
        end
    else
        love.graphics.setColor(1, 1, 1)
    end
    love.graphics.rectangle("fill", self.x, self.y, self.height, self.width)
    love.graphics.setColor(1, 1, 1)
end

return Duck
