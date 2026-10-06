-- TODO:
-- arrumar menu no pause
-- colocar sistema de score
-- colocar graficaos novos
local shotgun = {}
local mouse = {}
local patos = {}
local BoundingBox = require("BoundingBox")
local pontos = 0
local patoVelocidade = 0
local hit = 0
local round = 0
local tempoUltimoTiro = 0.5
local movendo = 1
local estado = 1
local highScore = 0
local acertados = 0
local pause = false
function love.load()
    shotgun.sprite = love.graphics.newImage("assets/shotgun1.png")
    shotgun.rotation = 0
    shotgun.x = love.graphics.getWidth() / 2
    shotgun.y = love.graphics.getHeight()
    shotgun.balas = 3
    patos = {}
    patoVelocidade = 100
    pontos = 0
    hit = 0
    round = 0
    tempoUltimoTiro = 0.5
    mouse.timer = 0.5
    estado = 3
    acertados = 0
    pause = false
    love.window.setTitle("Temporada de pato")
end

function love.update(dt)
    if estado == 1 then
        if not pause then
            mouse.x, mouse.y = love.mouse.getPosition()
            if mouse.timer > tempoUltimoTiro then
                shotgun.rotation = math.atan2((mouse.y - shotgun.y), (mouse.x - shotgun.x))
            end
            for index, pato in ipairs(patos) do
                if pato.alive then
                    if pato.timer < 5 then
                        if math.abs(pato.x - pato.novoX) < 5 then
                            pato.novoX = math.random(0, love.graphics.getWidth())
                        elseif math.abs(pato.y - pato.novoY) < 5 then
                            pato.novoY = math.random(0, love.graphics.getHeight() / 2)
                        else
                            if pato.x < pato.novoX then
                                pato.x = pato.x + ((patoVelocidade * movendo) * (pato.tipo / 2)) * dt
                            end
                            if pato.x > pato.novoX then
                                pato.x = pato.x - ((patoVelocidade * movendo) * (pato.tipo / 2)) * dt
                            end
                            if pato.y < pato.novoY then
                                pato.y = pato.y + ((patoVelocidade * movendo) * (pato.tipo / 2)) * dt
                            end
                            if pato.y > pato.novoY then
                                pato.y = pato.y - ((patoVelocidade * movendo) * (pato.tipo / 2)) * dt
                            end
                        end
                    end
                    pato.timer = pato.timer + dt
                    if pato.timer > 5 then
                        local direcaoRanX = math.random(1, 2)
                        if direcaoRanX == 1 then
                            pato.novoX = math.random(love.graphics.getWidth(), 100)
                        else
                            pato.novoX = math.random(0, -100)
                        end
                        pato.novoY = math.random(0, -100)
                        pato.timer = 0
                    end
                end
                if pato.x + pato.width < 0 or pato.y + pato.height < 0 then
                    table.remove(patos, index)
                end
            end
            if #patos == 0 then
                for i = 1, 2 do
                    table.insert(patos,
                        {
                            x = math.random(0, love.graphics.getWidth()),
                            y = love.graphics.getHeight() / 2,
                            height = 50,
                            width = 50,
                            alive = true,
                            novoX = math.random(0, love.graphics.getWidth()),
                            novoY = math.random(0, love.graphics.getHeight() / 2),
                            tipo = math.random(1, 3),
                            timer = 0
                        })
                    hit = hit + 1
                end
                if hit == 10 then -- novo round
                    if acertados == 0 then
                        estado = 0
                    end
                    patoVelocidade = patoVelocidade * 1.05
                    hit = 0
                    round = round + 1
                    mouse.timer = tempoUltimoTiro
                end
                shotgun.balas = 3
            end
            if #patos >= 0 and shotgun.balas == 0 then
                estado = 0
            end
            mouse.timer = mouse.timer + dt
            if mouse.timer < tempoUltimoTiro then
                movendo = 0
            else
                movendo = 1
            end
            if pontos > highScore then
                highScore = pontos
            end
        end
    end
end

function love.draw()
    -- jogo está normal
    if estado == 1 then
        love.graphics.setBackgroundColor(0, 0.6, 1)
        love.graphics.draw(shotgun.sprite, shotgun.x, shotgun.y, shotgun.rotation, 1, 1, shotgun.sprite:getWidth() - 200,
            shotgun.sprite:getHeight() / 2)
        love.graphics.print("Pontos: " .. pontos, 10, 10)
        love.graphics.print("hit: " .. hit, 10, 20)
        love.graphics.print("velocidade de pato: " .. patoVelocidade, 10, 30)
        love.graphics.print("Round: " .. round, 10, 40)
        -- desenhando patos
        for index, value in ipairs(patos) do
            if value.tipo == 1 then
                love.graphics.setColor(1, 1, 1)
                love.graphics.rectangle("fill", value.x, value.y, value.height, value.width)
            elseif value.tipo == 2 then
                if mouse.timer < tempoUltimoTiro then
                    love.graphics.setColor(1, 1, 1)
                else
                    love.graphics.setColor(1, 0.80, 0)
                end
                love.graphics.rectangle("fill", value.x, value.y, value.height, value.width)
            else
                if mouse.timer < tempoUltimoTiro then
                    love.graphics.setColor(1, 1, 1)
                else
                    love.graphics.setColor(1, 0, 0.80)
                end
                love.graphics.rectangle("fill", value.x, value.y, value.height, value.width)
            end
            love.graphics.setColor(1, 1, 1)
        end
        -- desenhando balas
        for i = 1, shotgun.balas do
            if i == 1 then
                love.graphics.rectangle("fill", 20, love.graphics.getHeight() - 60, 30, 50, 10, 30)
            else
                love.graphics.rectangle("fill", 20 * i, love.graphics.getHeight() - 60, 30, 50, 10, 30)
            end
        end
        if mouse.timer < tempoUltimoTiro then
            love.graphics.setBackgroundColor(0, 0, 0, 0)
        end
        if pause then
            -- odeio menus
            love.graphics.setColor(1, 1, 1)
            local pause = "PAUSE"
            local tamanho = 5
            local menuWidth = 300
            local menuHeight = 400
            local botaoWidth = menuWidth - 100
            local botaoHeight = 10
            -- area
            love.graphics.setColor(0, 0, 0)
            love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - (menuWidth / 2),
                love.graphics.getHeight() / 2 - (menuHeight / 2), menuWidth, menuHeight)
            -- pause texto
            love.graphics.setColor(1, 1, 1)
            love.graphics.print(pause, love.graphics.getWidth() / 2, (love.graphics.getHeight() / 2) - menuHeight/2, 0,
                tamanho, tamanho, love.graphics.getFont():getWidth(pause) / 2, love.graphics.getFont():getHeight(pause) /
                2)
            -- botões
            for i=1,3 do
                love.graphics.rectangle("fill", botaoWidth+menuWidth/2, menuHeight, botaoWidth, botaoHeight)
            end
        end
    elseif estado == 0 then
        local gameover = "GAME OVER"
        love.graphics.setBackgroundColor(1, 0, 0)
        love.graphics.print(gameover, love.graphics.getWidth() / 2, love.graphics.getHeight() / 2, 0, 3, 3,
            love.graphics.getFont():getWidth(gameover) / 2)
        love.graphics.print("HighScore: " .. highScore, 10, 10, 0, 2)
        love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - (150 / 2), love.graphics.getHeight() / 2 + 50, 150,
            60)
    elseif estado == 3 then
        love.graphics.setBackgroundColor(0, 0.6, 1)
        local titulo = "Temporada de pato"
        love.graphics.print(titulo, love.graphics.getWidth() / 2, love.graphics.getHeight() - 400, 0, 3, 3,
            love.graphics.getFont():getWidth(titulo) / 2)
        love.graphics.print("Aperte qualquer botão do mouse para começar", love.graphics.getWidth() / 2,
            love.graphics.getHeight() - 100, 0, 2, 2,
            love.graphics.getFont():getWidth("Aperte qualquer botão do mouse para começar") / 2)
    end
end

-- teclas de debug
function love.keypressed(key, scancode, isrepeat)
    if estado == 1 then
        if key == "p" then
            table.insert(patos,
                {
                    x = math.random(0, love.graphics.getWidth()),
                    y = love.graphics.getHeight() / 2,
                    height = 50,
                    width = 50,
                    alive = true,
                    novoX = math.random(0, love.graphics.getWidth()),
                    novoY = math.random(0, love.graphics.getHeight() / 2),
                    tipo = math.random(1, math.random(1, 3))
                })
        end
        if key == "b" then
            shotgun.balas = shotgun.balas + 1
        end
        if key == "n" then
            shotgun.balas = shotgun.balas - 1
        end
        if key == "r" then
            love.load()
        end
        if key == "1" then
            estado = 1
        end
        if key == "3" then
            estado = 3
        end
        if key == "0" then
            estado = 0
        end
        if key == "space" then
            if pause then
                pause = false
            else
                pause = true
            end
        end
    elseif estado == 3 then
        if key == "space" then
            estado = 1
        end
    end
    if key == "g" then
        love.window.setFullscreen(true)
    end
end

function love.mousepressed(x, y, button, istouch, presses)
    if estado == 1 then
        if not pause then
            if mouse.timer < tempoUltimoTiro then

            else
                for index, value in ipairs(patos) do
                    if BoundingBox.collision(value.x, value.y, value.width, value.height, x, y, 15, 15) and shotgun.balas > 0 then
                        table.remove(patos, index)
                        pontos = pontos + (500 * value.tipo)
                        acertados = acertados + 1
                    end
                end
                if shotgun.balas > 0 then
                    shotgun.balas = shotgun.balas - 1
                end
                mouse.timer = 0
            end
        end
    elseif estado == 0 then
        if BoundingBox.collision(love.graphics.getWidth() / 2 - (150 / 2), love.graphics.getHeight() / 2 + 50, 150, 60, x, y, 10, 10) then
            love.load()
            estado = 1
        end
    elseif estado == 3 then
        estado = 1
    end
end
