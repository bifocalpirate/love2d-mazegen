local New        = require('lib.cell')
local CELL_STATE = require('lib.cell_state')

Grid             = {}
Grid.__index     = Grid

function Grid:new(rows, cols)
    local self = setmetatable({}, Grid)
    self.cols  = cols
    self.rows  = rows
    self:loadCells()
    return self
end

function Grid:reset()
    self:loadCells()
end

function Grid:loadCells()
    self.new_cells = {}
    for y = 1, self.rows do
        self.new_cells[y] = {}
        for x = 1, self.cols do
            self.new_cells[y][x] = Node.new(y, x)
        end
    end
end

function Grid:getColCount()
    return self.cols
end

function Grid:getCellData()
    return self.new_cells
end

function Grid:getRowCount()
    return self.rows
end

function Grid:getGridMetrics()
    return self.rows, self.cols
end

function Grid:getStartAndGoal()
    local start = nil
    local goal = nil

    self.new_cells[1][1].cell_state = CELL_STATE.START
    self.new_cells[self.rows][self.cols].cell_state = CELL_STATE.GOAL
    

    for row = 1, self.rows do
        for col = 1, self.cols do
            local c = self.new_cells[row][col]
            if c:getCellData().cell_state == CELL_STATE.START then
                start = c
            end
            if c:getCellData().cell_state == CELL_STATE.GOAL then
                goal = c
            end
        end
    end
    self.start_node = start
    self.goal_node  = goal
    return start, goal
end

return Grid
