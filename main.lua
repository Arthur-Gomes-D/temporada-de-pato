-- TODO:
-- FIX the resize screen kills
-- FIX Ducks moving during the round screen
-- ADD a pause menu
-- ADD a highScore system where the user can submit their 3 letters nickname
local G = require("game")
function love.load()
    G.load()
end

function love.update(dt)
    G.update(dt)
end

function love.draw()
    G.draw()
end

function love.keypressed(key, scancode, isrepeat)
    G.keypressed(key, scancode, isrepeat)
end

function love.mousepressed(x, y, button, istouch, presses)
    G.mousepressed(x, y, button, istouch, presses)
end
