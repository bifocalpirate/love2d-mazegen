local SEARCH_RESULT = require('lib.search_result')
local MinHeap       = require("lib.minheap")

local AStar2        = {}
AStar2.__index      = AStar2

-- Manhattan distance: admissible for 4-directional movement with unit cost
local function heuristic(a, b)
    return math.abs(a.row - b.row) + math.abs(a.col - b.col)
end

function AStar2:new(grid)
    local self = setmetatable({}, AStar2)
    self.initialized = false
    self.grid = grid
    return self
end

function AStar2:grid_is_valid()
    if self.grid == nil then
        print("grid is nil")
        return false
    end

    local cells = self.grid:getCellData()
    if cells == nil or #cells == 0 then
        return false
    end

    local s, g = self.grid:getStartAndGoal()
    if s == nil or g == nil then
        print("start or goal is missing")
        return false
    end

    self.start_node = s
    self.goal_node  = g
    return true
end

function AStar2:initialize()
    if not self:grid_is_valid() then
        print("GRID IS INVALID")
        return
    end

    self.open     = MinHeap.new()
    self.g_score  = { [self.start_node.unique_id] = 0 }
    self.cameFrom = {}
    self.closed   = {} -- id -> node
    self.inOpen   = {} -- id -> node
    self.status   = SEARCH_RESULT.RUNNING
    self.current  = nil
    self.path     = nil
    self.rows     = self.grid:getRowCount()
    self.cols     = self.grid:getColCount()

    -- Build fresh neighbour lists (4-directional) and h values for every node.
    -- Done here so walls edited since the last search are always respected.
    for row = 1, self.rows do
        for col = 1, self.cols do
            local node = self.grid.new_cells[row][col]
            node:addNeighbours(self.grid, false)
            node:setGH(0, heuristic(node, self.goal_node))
        end
    end

    self.open:push(self.start_node, self.start_node.h)
    self.inOpen[self.start_node.unique_id] = self.start_node
    self.initialized = true   
end

function AStar2:is_initialized()
    return self.initialized
end

-- Returns: result, current node, inOpen (id -> node), closed (id -> node), path (list of nodes)
-- This function never changes cell states; the caller decides how to draw the search.
function AStar2:executeStep()
    if self.status ~= SEARCH_RESULT.RUNNING then     
        return self.status, self.current, self.inOpen, self.closed, self.path
    end

    local cur, ck

    repeat
        -- pop the best node; stale duplicates of closed nodes are skipped
        cur = self.open:pop()

        if not cur then
            self.current = nil
            self.status  = SEARCH_RESULT.NO_SOLUTION
            print("No solution found.")
            return self.status, self.current, self.inOpen, self.closed, self.path
        end
        ck = cur.unique_id
    until not self.closed[ck]

    self.current    = cur
    self.inOpen[ck] = nil
    self.closed[ck] = cur

    if ck == self.goal_node.unique_id then
        local path = { cur }
        local k = ck
        while self.cameFrom[k] do
            local prev = self.cameFrom[k]
            table.insert(path, 1, prev)
            k = prev.unique_id
        end
        self.path   = path
        self.status = SEARCH_RESULT.FOUND
        print("Solution was found!")
        return self.status, self.current, self.inOpen, self.closed, self.path
    end

    local tentative = self.g_score[ck] + 1
    for _, n in ipairs(cur:getNeighbours()) do
        local nk = n.unique_id
        if not self.closed[nk] then
            if not self.g_score[nk] or tentative < self.g_score[nk] then
                local h           = heuristic(n, self.goal_node)
                self.g_score[nk]  = tentative
                self.cameFrom[nk] = cur
                n:setGH(tentative, h)
                self.open:push(n, tentative + h) -- f = g + h
                self.inOpen[nk] = n
            end
        end
    end
    return SEARCH_RESULT.RUNNING, self.current, self.inOpen, self.closed, self.path
end

return AStar2
