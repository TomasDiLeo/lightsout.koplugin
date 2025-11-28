-- lightsout.koplugin/main.lua
-- Lights Out puzzle plugin entry point

local PuzzlePlugin = require("kopuzzle/core/puzzle_plugin")

local LightsOutGame = require("game_logic")
local LightsOutRenderer = require("game_renderer")
local LightsOutScreen = require("game_screen")
local _ = require("gettext")

local LightsOut = PuzzlePlugin:extend{
    name = "lightsout",
}

function LightsOut:getMenuText()
    return _("Lights Out")
end

function LightsOut:createGame()
    local game = LightsOutGame:new()
    game:initialize({rows = 5, cols = 5})
    return game
end

function LightsOut:createScreen()
    local game = self:getGame()
    
    local renderer = LightsOutRenderer:new{
        game = game,
    }
    
    return LightsOutScreen:new{
        game = game,
        renderer = renderer,
        plugin = self,
    }
end

return LightsOut