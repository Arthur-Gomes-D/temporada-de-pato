-- TODO:
-- add fullscreen mode
-- add a pause menu
-- add a saving system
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
