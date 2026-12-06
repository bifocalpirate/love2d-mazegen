local CELL_STATE    = require("lib.cell_state")
local DIRECTIONS    = require("lib.directions")
local Stack         = require("lib.stack")
local Utils         = require("lib.utils")
local MazeBuilder   = {}
MazeBuilder.__index = MazeBuilder


function MazeBuilder:new(grid)
    local self = setmetatable({}, MazeBuilder)
    self.grid = grid
    local start, goal = grid:getStartAndGoal()
    self.stack = Stack.new()
    self.current = start
    self.stack:push(self.current)
    return self
end

function MazeBuilder:makeWallBetween(a, b)
    local direction = Utils.getDirection(a, b)
    a:setWall(direction, false)
    b:setWall(Utils.getOpposite(direction), false)
end

function MazeBuilder:executeStep()
    self.current:setVisited()
    if self.stack:count() >= 1 then
        local cur = self.stack:peek()
        cur:addNeighbours(self.grid, false, true)
        local neighbours = cur:getNeighbours()
        if #neighbours >= 1 then
            local next = neighbours[math.random(#neighbours)]
            self:makeWallBetween(cur, next)
            next:setVisited()
            self.stack:push(next)
        else
            self.stack:pop()
        end
        return false
    else
        return true
    end
end

return MazeBuilder
