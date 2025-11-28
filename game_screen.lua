-- lightsout.koplugin/game_screen.lua
-- Lights Out puzzle screen

local PuzzleScreen = require("kopuzzle/core/puzzle_screen")

local InfoMessage = require("ui/widget/infomessage")
local UIManager = require("ui/uimanager")
local T = require("ffi/util").template
local _ = require("gettext")

local LightsOutScreen = PuzzleScreen:extend{}

function LightsOutScreen:init()
    -- Setup renderer callbacks
    self.renderer.onSelectionChanged = function(row, col)
        self:updateStatus()
    end
    
    self.renderer.onCellActivated = function(row, col)
        self:onCellTapped(row, col)
    end
    
    -- Call parent init
    PuzzleScreen.init(self)
end

function LightsOutScreen:getInitialStatus()
    return _("Turn all lights off!")
end

function LightsOutScreen:updateStatus(message)
    if message then
        PuzzleScreen.updateStatus(self, message)
        return
    end
    
    local row, col = self.game:getSelection()
    local moves = self.game.moves
    local status = T(_("Cell %1,%2 · Moves: %3"), row, col, moves)
    
    if self.game:checkWinCondition() then
        status = status .. "\n" .. T(_("Solved in %1 moves!"), moves)
    end
    
    PuzzleScreen.updateStatus(self, status)
end

function LightsOutScreen:onCellTapped(row, col)

    if self.game.state == false then
        self:updateStatus(_("Puzzle already solved! Start a new game"))
        return
    end 

    local ok, err = self.game:applyMove({row = row, col = col})
    
    if not ok then
        self:updateStatus(err)
        return
    end
    
    self.renderer:refresh()
    self.plugin:saveState()
    
    if self.game:checkWinCondition() then
        UIManager:show(InfoMessage:new{
            text = T(_("Puzzle solved in %1 moves!"), self.game.moves),
            timeout = 3,
        })
    end
    
    self:updateStatus()
end

function LightsOutScreen:onNewGame()
    self.game:generatePuzzle()
    self.renderer:updateMetrics()
    self.renderer:refresh()
    self.plugin:saveState()
    self:updateStatus(self.getInitialStatus(self))
end

function LightsOutScreen:onRestart()
    self.game:resetState()
    self.renderer:refresh()
    self.plugin:saveState()
    self:updateStatus(_("Puzzle restarted!"))
end

function PuzzleScreen:getTopButtons()
    return {
        {
            {
                text = _("New game"),
                callback = function() self:onNewGame() end,
            },
            {
                text = _("Close"),
                callback = function()
                    self:onClose()
                    UIManager:close(self)
                    UIManager:setDirty(nil, "full")
                end,
            },
        },
    }
end

return LightsOutScreen