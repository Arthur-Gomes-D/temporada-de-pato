local G           = {}
local Duck        = require("logic.Duck")
local Shotgun     = require("logic.Shotgun")
local BoundingBox = require("engine.BoundingBox")
local Timer       = require("engine.timer")
local config      = require("config")
G.highscore       = 0
function G.load()
    G.ducks = {}
    Shotgun.load()
    Timer.load()
    G.score     = 0
    G.round     = 1
    G.hit       = 0
    G.spawned   = 0
    G.state     = "menu"
    G.pause     = false
    G.highscore = tonumber(love.filesystem.read("save.txt"), 10)
    config.load()
end

function G.getDuckAliveCount()
    local AliveCount = 0
    for key, duck in pairs(G.ducks) do
        if duck.alive then
            AliveCount = AliveCount + 1
        end
    end
    return AliveCount
end

function G.update(dt)
    if G.state == "playing" then
        if not G.pause then
            for index, duck in ipairs(G.ducks) do
                duck:update(dt)
                if duck.escapingDir == 2 then
                    if duck.x + duck.width < 0 then
                        table.remove(G.ducks, index)
                    end
                else
                    if duck.x > config.screenWidth then
                        table.remove(G.ducks, index)
                    end
                end
                if duck.y + duck.height < 0 then
                    table.remove(G.ducks, index)
                end
                if duck.y > config.screenHeight / 2 then
                    table.remove(G.ducks, index)
                end
            end
            Shotgun.update(dt)
            if G.score > G.highscore then
                G.highscore = G.score
                love.filesystem.write("save.txt", G.highscore)
            end
            if #G.ducks == 0 then
                for i = 1, 2, 1 do
                    table.insert(G.ducks,
                        Duck.new(math.random(0, config.screenWidth - 50), config.screenHeight / 2, G.round))
                    G.spawned = G.spawned + 1
                end
                Shotgun.bullets = 3
            end

            if G.getDuckAliveCount() > 0 and Shotgun.bullets == 0 then
                G.state = "gameover"
            end

            if G.spawned == 10 then
                if G.hit == 0 then
                    G.state = "gameover"
                end
                G.spawned = 0
                G.round = G.round + 1
                G.hit = 0
                Timer.RoundTitleTimer = 0
            end
            Timer.update(dt)
        end
    end
    config.reloadScreenSize()
end

function G.draw()
    if G.state == "playing" then
        love.graphics.setBackgroundColor(0, 0.643137255, 0.901960784)
        if not Timer.InRoundTitle then
            for index, duck in ipairs(G.ducks) do
                duck:draw()
            end
            Shotgun.draw()

            -- timer
            if Timer.shooting then
                love.graphics.setBackgroundColor(0, 0, 0)
            end

            -- ui
            love.graphics.print("Quantidade de patos: " .. #G.ducks, 0, 0)
            love.graphics.print("score: " .. G.score, 0, 10)
            love.graphics.print("highScore: " .. G.highscore, 0, 20)
            love.graphics.print("R: " .. G.round, 0, 30)
            love.graphics.print("hit: " .. G.hit, 0, 40)
            love.graphics.print("timer shot: " .. Timer.shotTimer, 0, 50)
            if G.pause then
                local menuWidth = 400
                local menuHeight = 300

                love.graphics.setColor(0, 0, 0)
                love.graphics.rectangle("fill", (config.screenWidth / 2) - (menuHeight / 2),
                    (config.screenHeight / 2) - (menuWidth / 2),
                    menuHeight, menuWidth)
                love.graphics.setColor(1, 1, 1)
                love.graphics.print("PAUSE", config.screenWidth / 2, (config.screenHeight / 2) - menuHeight / 2, 0, 3, 3,
                    love.graphics.getFont():getWidth("PAUSE") / 2, love.graphics.getFont():getHeight("PAUSE") / 2)
            end
        else
            local roundText = "Round: " .. G.round
            love.graphics.print(roundText, config.screenWidth / 2, config.screenHeight / 2, 0, 2, 2,
                love.graphics.getFont():getWidth(roundText) / 2, love.graphics.getFont():getHeight(roundText) / 2)
        end
    elseif G.state == "gameover" then
        local gameover = "Game Over"
        local gameoverY = config.screenHeight / 2
        local gameoverS = 3
        love.graphics.setBackgroundColor(1, 0, 0)
        love.graphics.print(gameover, config.screenWidth / 2, config.screenHeight / 2, 0, gameoverS, gameoverS,
            love.graphics.getFont():getWidth(gameover) / 2, love.graphics.getFont():getHeight(gameover) / 2)
        love.graphics.print("Aperte qualquer botão do mouse para voltar para o jogo", config.screenWidth / 2,
            gameoverY + 40,
            0,
            2, 2, love.graphics.getFont():getWidth("Aperte qualquer botão do mouse para voltar para o jogo") / 2,
            love.graphics.getFont():getHeight("Aperte qualquer botão do mouse para voltar para o jogo") / 2)
        love.graphics.print("HighScore: " .. G.highscore, 10, 10, 0, 2, 2)
    elseif G.state == "menu" then
        love.graphics.setBackgroundColor(0, 0.643137255, 0.901960784)
        love.graphics.print(config.title, config.screenWidth / 2, config.screenHeight / 2 - 100, 0, 3, 3,
            love.graphics.getFont():getWidth(config.title) / 2, love.graphics.getFont():getHeight(config.title) / 2)
        love.graphics.print("Aperte qualquer do mouse para começar", config.screenWidth / 2, config.screenHeight / 2 + 50,
            0, 2, 2,
            love.graphics.getFont():getWidth("Aperte qualquer do mouse para começar") / 2,
            love.graphics.getFont():getHeight("Aperte qualquer do mouse para começar") / 2)
    end
end

function G.keypressed(key, scancode, isrepeat)
    if G.state == "playing" then
        if key == "p" or key == "escape" then
            if not G.pause then
                G.pause = true
            else
                G.pause = false
            end
        end
    end
end

function G.mousepressed(x, y, button, istouch, presses)
    if G.state == "playing" then
        if not G.pause then
            if not Timer.shooting then
                if button == 1 and Shotgun.bullets > 0 then
                    for index, duck in ipairs(G.ducks) do
                        if duck.alive then
                            if BoundingBox.collision(duck.x, duck.y, duck.width, duck.height, x, y, 10, 10) then
                                duck.alive = false
                                G.score = G.score + duck.points
                                G.hit = G.hit + 1
                            end
                        end
                    end
                    Shotgun.bullets = Shotgun.bullets - 1
                    Timer.shotTimer = 0
                end
                Shotgun.mousepressed(x, y, button, istouch, presses)
            end
        end
    elseif G.state == "gameover" then
        G.load()
        G.state = "playing"
    elseif G.state == "menu" then
        G.state = "playing"
    end
end

return G
