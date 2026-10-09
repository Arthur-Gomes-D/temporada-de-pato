local config = {}

function config.load()
    config.screenWidth = love.graphics.getWidth()
    config.screenHeight = love.graphics.getHeight()
    config.title = "Temporada de pato"
    love.window.setTitle(config.title)
end

function config.reloadScreenSize()
    config.screenWidth = love.graphics.getWidth()
    config.screenHeight = love.graphics.getHeight()
end

return config
