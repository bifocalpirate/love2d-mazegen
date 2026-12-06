local CELL_STATE = require('lib.cell_state')
local DIRECTIONS = require("lib.directions")
Node = {}
Node.__index = Node

function Node.new(r, c)
    local self      = setmetatable({}, Node)

    self.row        = r
    self.col        = c

    self.f          = 0
    self.g          = 0
    self.h          = 0

    self.n          = true
    self.e          = true
    self.w          = true
    self.s          = true

    self.visited    = false

    self.unique_id  = r .. "," .. c

    self.neighbours = {}
    self.parent     = nil
    self.cell_state = CELL_STATE.EMPTY
    return self
end

function Node:getCellData()
    return {
        cell_state = self.cell_state,
        h = self.h,
        g = self.g,
        f = self.f,
        row = self.row,
        col = self.col,
        id = self.unique_id
    }
end

function Node:setGH(g, h)
    self.g = g
    self.h = h
    self.f = g + h
end

local function isWall(cell)
    return cell.cell_state == CELL_STATE.WALL
end

function Node:addNeighbours(grid, allow_diagonals, for_maze)
    allow_diagonals = allow_diagonals or false
    for_maze = for_maze or false

    -- Reset so calling this more than once never creates duplicates
    self.neighbours = {}

    local row, col = self.row, self.col
    local rows, cols = grid:getGridMetrics()
    local cells = grid.new_cells

    -- Orthogonal neighbours (1-based indexing)
    local orthogonal = {
        { 0,  1 },  -- right
        { 0,  -1 }, -- left
        { 1,  0 },  -- down
        { -1, 0 },  -- up
    }

    if for_maze then
        for _, d in ipairs(orthogonal) do
            local nr, nc = row + d[1], col + d[2]
            if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
                local neighbour = cells[nr][nc]
                if not neighbour.visited then
                    self.neighbours[#self.neighbours + 1] = neighbour
                end
            end
        end
        if allow_diagonals then
            local diagonal = {
                { -1, -1 },
                { -1, 1 },
                { 1,  1 },
                { 1,  -1 },
            }
            for _, d in ipairs(diagonal) do
                local nr, nc = row + d[1], col + d[2]
                if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
                    local neighbour = cells[nr][nc]
                    -- Block "corner cutting": both adjacent orthogonal cells must be open
                    local side_a = cells[row + d[1]][col]
                    local side_b = cells[row][col + d[2]]
                    if not neighbour.visited then
                        self.neighbours[#self.neighbours + 1] = neighbour
                    end
                end
            end
        end
    else
        for _, d in ipairs(orthogonal) do
            local nr, nc = row + d[1], col + d[2]
            if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
                local neighbour = cells[nr][nc]
                local passage_is_open = false
                if d[1] == 1 then
                    passage_is_open = not self.s and not neighbour.n
                elseif d[1] == -1 then
                    passage_is_open = not self.n and not neighbour.s
                elseif d[2] == 1 then
                    passage_is_open = not self.e and not neighbour.w
                elseif d[2] == -1 then
                    passage_is_open = not self.w and not neighbour.e
                end
                if not isWall(neighbour) and passage_is_open then
                    self.neighbours[#self.neighbours + 1] = neighbour
                end
            end
        end


        if allow_diagonals then
            local diagonal = {
                { -1, -1 },
                { -1, 1 },
                { 1,  1 },
                { 1,  -1 },
            }

            for _, d in ipairs(diagonal) do
                local nr, nc = row + d[1], col + d[2]
                if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
                    local neighbour = cells[nr][nc]
                    -- Block "corner cutting": both adjacent orthogonal cells must be open
                    local side_a = cells[row + d[1]][col]
                    local side_b = cells[row][col + d[2]]
                    if not isWall(neighbour) and not isWall(side_a) and not isWall(side_b) then
                        self.neighbours[#self.neighbours + 1] = neighbour
                    end
                end
            end
        end
    end
end

function Node:getNeighbours()
    return self.neighbours
end

function Node:setWall(direction, is_open)
    if (direction == DIRECTIONS.NORTH) then
        self.n = is_open
    end
    if (direction == DIRECTIONS.SOUTH) then
        self.s = is_open
    end
    if (direction == DIRECTIONS.WEST) then
        self.w = is_open
    end
    if (direction == DIRECTIONS.EAST) then
        self.e = is_open
    end
end

-- Clears every cell in the grid that currently has `state`, resetting it to EMPTY
local function clearState(grid, state)
    local col_count = grid:getColCount()
    local row_count = grid:getRowCount()
    for col = 1, col_count do
        for row = 1, row_count do
            local cell = grid.new_cells[row][col]
            if cell.cell_state == state then
                cell.cell_state = CELL_STATE.EMPTY
            end
        end
    end
end

function Node:setCellState(grid, cell_state)
    if cell_state == CELL_STATE.START then
        self:setStartNode(grid)
    elseif cell_state == CELL_STATE.GOAL then
        self:setGoalNode(grid)
    elseif cell_state == CELL_STATE.CURRENT then
        self:setCurrentNode(grid)
    else
        self.cell_state = cell_state
    end
end

function Node:setVisited()
    self.visited = true
end

-- There can only be one START, one GOAL and one CURRENT cell at a time.
-- Each setter clears the previous holder, then claims the state for this cell.
function Node:setStartNode(grid)
    clearState(grid, CELL_STATE.START)
    self.cell_state = CELL_STATE.START
end

function Node:setCurrentNode(grid)
    clearState(grid, CELL_STATE.CURRENT)
    self.cell_state = CELL_STATE.CURRENT
end

function Node:setGoalNode(grid)
    clearState(grid, CELL_STATE.GOAL)
    self.cell_state = CELL_STATE.GOAL
end

return Node
