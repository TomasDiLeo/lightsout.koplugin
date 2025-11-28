-- lightsout.koplugin/game_logic.lua
-- Lights Out puzzle game logic

local GridGame = require("kopuzzle/components/grid/grid_game")
local _ = require("gettext")

local LightsOutGame = GridGame:extend()

function LightsOutGame:new()
    local game = GridGame.new(self)
    game.title = _("Lights Out")
    game.moves = 0
    return game
end

function LightsOutGame:initialize(config)
    config = config or {}
    self.rows = config.rows or 5
    self.cols = config.cols or 5
    self:resetState()
end

function LightsOutGame:resetState()
    self.grid = self:createEmptyGrid(self.rows, self.cols, false)
    self.selected = {row = 1, col = 1}
    self.moves = 0
    self.state = true
end

function LightsOutGame:generatePuzzle(params)
    params = params or {}
    local size = params.size or 5
    self.rows = size
    self.cols = size
    
    self:resetState()
    
    -- Generate solvable puzzle by simulating random moves
    local num_shuffles = params.shuffles or (size * 3)
    for _ = 1, num_shuffles do
        local row = math.random(1, self.rows)
        local col = math.random(1, self.cols)
        self:toggleLights(row, col, true)
    end
    
    self.moves = 0
end

function LightsOutGame:toggleLights(row, col, silent)
    if row < 1 or row > self.rows or col < 1 or col > self.cols then
        return false
    end
    
    -- Toggle center
    self.grid[row][col] = not self.grid[row][col]
    
    -- Toggle adjacent cells
    if row > 1 then
        self.grid[row-1][col] = not self.grid[row-1][col]
    end
    if row < self.rows then
        self.grid[row+1][col] = not self.grid[row+1][col]
    end
    if col > 1 then
        self.grid[row][col-1] = not self.grid[row][col-1]
    end
    if col < self.cols then
        self.grid[row][col+1] = not self.grid[row][col+1]
    end
    
    if not silent then
        self.moves = self.moves + 1
    end
    
    return true
end

function LightsOutGame:validateMove(move)
    if not move or not move.row or not move.col then
        return false, _("Invalid move")
    end
    return true
end

function LightsOutGame:applyMove(move)
    local ok, err = self:validateMove(move)
    if not ok then
        return false, err
    end
    
    self:toggleLights(move.row, move.col)
    return true
end

function LightsOutGame:checkWinCondition()
    for r = 1, self.rows do
        for c = 1, self.cols do
            if self.grid[r][c] then
                return false
            end
        end
    end

    self.state = false
    return true
end

function LightsOutGame:serialize()
    return {
        rows = self.rows,
        cols = self.cols,
        grid = self:copyGrid(self.grid),
        selected = {row = self.selected.row, col = self.selected.col},
        moves = self.moves,
        title = self.title,
    }
end

function LightsOutGame:deserialize(data)
    if type(data) ~= "table" then
        return false
    end
    
    self.rows = data.rows or 5
    self.cols = data.cols or 5
    self.moves = data.moves or 0
    self.title = data.title or _("Lights Out")
    
    local grid = self:validateGrid(data.grid, self.rows, self.cols)
    if grid then
        self.grid = grid
    else
        self:resetState()
    end
    
    if data.selected then
        self:setSelection(data.selected.row or 1, data.selected.col or 1)
    end
    
    return true
end

return LightsOutGame