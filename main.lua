-- TODO:
-- add fullscreen mode
-- add a pause menu
-- add a saving system
local Duck        = require("logic.Duck")
local Shotgun     = require("logic.Shotgun")
local BoundingBox = require("engine.BoundingBox")
local Timer       = require("engine.timer")
local ducks
local screenWidth
local screenHeight
local score       = 0
local highscore   = 0
local round
local hit
local spawned
local state
local titulo      = "Temporada de pato"
local pause       = false
function love.load()
    ducks = {}
    Shotgun.load()
    Timer.load()
    screenWidth  = love.graphics.getWidth()
    screenHeight = love.graphics.getHeight()
    score        = 0
    round        = 1
    hit          = 0
    spawned      = 0
    titulo       = "Temporada de pato"
    state        = "menu"
    love.window.setTitle(titulo)
end

function love.update(dt)
    if state == "playing" then
        if not pause then
            for index, duck in ipairs(ducks) do
                duck:update(dt)
                if duck.escapingDir == 2 then
                    if duck.x + duck.width < 0 then
                        table.remove(ducks, index)
                    end
                else
                    if duck.x > screenWidth then
                        table.remove(ducks, index)
                    end
                end
                if duck.y + duck.height < 0 then
                    table.remove(ducks, index)
                end
            end
            Shotgun.update(dt)
            if score > highscore then
                highscore = score
            end
            if #ducks == 0 then
                for i = 1, 2, 1 do
                    table.insert(ducks, Duck.new(math.random(0, screenWidth - 50), screenHeight / 2, round))
                    spawned = spawned + 1
                end
                Shotgun.bullets = 3
            end

            if #ducks > 0 and Shotgun.bullets == 0 then
                state = "gameover"
            end

            if spawned == 10 then
                if hit == 0 then
                    state = "gameover"
                end
                spawned = 0
                round = round + 1
                hit = 0
            end

            Timer.update(dt)
        end
    end
end

function love.draw()
    if state == "playing" then
        love.graphics.setBackgroundColor(0, 0.643137255, 0.901960784)
        for index, duck in ipairs(ducks) do
            duck:draw()
        end
        Shotgun.draw()

        -- timer
        if Timer.shooting then
            love.graphics.setBackgroundColor(0, 0, 0)
        end

        -- ui
        love.graphics.print("Quantidade de patos: " .. #ducks, 0, 0)
        love.graphics.print("score: " .. score, 0, 10)
        love.graphics.print("highScore: " .. highscore, 0, 20)
        love.graphics.print("R: " .. round, 0, 30)
        love.graphics.print("hit: " .. hit, 0, 40)
        love.graphics.print("timer shot: " .. Timer.shotTimer, 0, 50)
        if pause then
            love.graphics.print("PAUSE", screenWidth/2, screenHeight/2, 0, 3, 3, love.graphics.getFont():getWidth("PAUSE")/2, love.graphics.getFont():getHeight("PAUSE")/2)
        end
    elseif state == "gameover" then
        local gameover = "Game Over"
        local gameoverY = screenHeight / 2
        local gameoverS = 3
        love.graphics.setBackgroundColor(1, 0, 0)
        love.graphics.print(gameover, screenWidth / 2, screenHeight / 2, 0, gameoverS, gameoverS,
            love.graphics.getFont():getWidth(gameover) / 2, love.graphics.getFont():getHeight(gameover) / 2)
        love.graphics.print("Aperte qualquer botão do mouse para voltar para o jogo", screenWidth / 2, gameoverY + 40, 0,
            2, 2, love.graphics.getFont():getWidth("Aperte qualquer botão do mouse para voltar para o jogo") / 2,
            love.graphics.getFont():getHeight("Aperte qualquer botão do mouse para voltar para o jogo") / 2)
        love.graphics.print("HighScore: " .. highscore, 10, 10, 0, 2, 2)
    elseif state == "menu" then
        love.graphics.setBackgroundColor(0, 0.643137255, 0.901960784)
        love.graphics.print(titulo, screenWidth / 2, screenHeight / 2 - 100, 0, 3, 3,
            love.graphics.getFont():getWidth(titulo) / 2, love.graphics.getFont():getHeight(titulo) / 2)
        love.graphics.print("Aperte qualquer do mouse para começar", screenWidth / 2, screenHeight / 2 + 50, 0, 2, 2,
            love.graphics.getFont():getWidth("Aperte qualquer do mouse para começar") / 2,
            love.graphics.getFont():getHeight("Aperte qualquer do mouse para começar") / 2)
    end
end

function love.keypressed(key)
    if state == "playing" then
        if key == "p" or key == "escape" then
            if not pause then
                pause = true
            else
                pause = false
            end
        end
    end
end

function love.mousepressed(x, y, button)
    if state == "playing" then
        if not pause then
            if not Timer.shooting then
                if button == 1 and Shotgun.bullets > 0 then
                    for index, duck in ipairs(ducks) do
                        if BoundingBox.collision(duck.x, duck.y, duck.width, duck.height, x, y, 10, 10) then
                            table.remove(ducks, index)
                            score = score + duck.points
                            hit = hit + 1
                        end
                    end
                    Shotgun.bullets = Shotgun.bullets - 1
                    Timer.shotTimer = 0
                end
            end
        end
    elseif state == "gameover" then
        love.load()
        state = "playing"
    elseif state == "menu" then
        state = "playing"
    end
end
