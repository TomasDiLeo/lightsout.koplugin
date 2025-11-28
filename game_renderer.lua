-- lightsout.koplugin/game_renderer.lua
-- Lights Out puzzle renderer

local GridRenderer = require("kopuzzle/components/grid/grid_renderer")

local Blitbuffer = require("ffi/blitbuffer")

local LightsOutRenderer = GridRenderer:extend{}

function LightsOutRenderer:paintCell(bb, x, y, size, row, col)
    local is_lit = self.game:getCellState(row, col)
    
    if is_lit then
        -- Draw lit cell (yellow/bright)
        bb:paintRect(x + 2, y + 2, size - 4, size - 4, Blitbuffer.COLOR_GRAY_E)
    else
        -- Draw unlit cell (dark)
        bb:paintRect(x + 2, y + 2, size - 4, size - 4, Blitbuffer.COLOR_GRAY_2)
    end
end

return LightsOutRenderer