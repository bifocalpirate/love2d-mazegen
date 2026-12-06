if os.getenv("LOCAL_LUA_DEBUGGER_VSCODE") == "1" then
  require("lldebugger").start()
end

local GAME_STATE       = require("game_state")
local Menu             = require("ui.menu")
local MazeBuilder      = require("lib.maze_builder")
local SHARED_FONTS     = require("fonts.shared_fonts")
local CELL_STATE       = require("lib.cell_state")
local Grid             = require("lib.grid")
local AStar2           = require("lib.astar")
local SEARCH_RESULT    = require("lib.search_result")
local timer            = 0
local game_state       = GAME_STATE.MENU
local CELL_SIZE        = 50
local CELL_SQUARE_SIZE = CELL_SIZE / 4
local WIDTH            = love.graphics.getWidth()
local HEIGHT           = love.graphics.getHeight()

local COLS             = math.floor(WIDTH / CELL_SIZE)
local ROWS             = math.floor(HEIGHT / CELL_SIZE)

local grid             = {}
local mazeBuilder      = {}
local mazeSolver       = {}
local menu_options     = {
  { label = "New Game", action = function() game_state = GAME_STATE.CREATING_MAZE end },
  { label = "Quit",     action = love.event.quit }
}
local menu             = Menu.new(menu_options, "MAZE GEN")

-- Fill colours per cell state
local COLORS           = {
  [CELL_STATE.WALL]    = { 1, 0, 0.5 },
  [CELL_STATE.PATH]    = { 0, 0, 1 },
  [CELL_STATE.CURRENT] = { 0, 0.5, 1 },
  [CELL_STATE.IN_OPEN] = { 0, 0.6, 0 },
  [CELL_STATE.CLOSED]  = { 0.1, 0.5, 0.1 },
  [CELL_STATE.START]   = { 0, 1, 0 },
  [CELL_STATE.GOAL]    = { 0, 0, 1 },
  [CELL_STATE.EMPTY]   = { 0.5, 0.5, 0.5 },
  [CELL_STATE.VISITED] = { 1, 0, 0.3 }
}

local SEARCH_STATES    = {
  [CELL_STATE.IN_OPEN] = true,
  [CELL_STATE.CLOSED]  = true,
  [CELL_STATE.PATH]    = true,
  [CELL_STATE.CURRENT] = true,
}
----------------------------------------------------------------------
-- LÖVE callbacks
----------------------------------------------------------------------


local function cellAt(row, col)
  return grid.new_cells[row][col]
end

local function reset()
  grid:reset()
  mazeBuilder = MazeBuilder:new(grid)
  mazeSolver = AStar2:new(grid)
end

function love.load()
  grid = Grid:new(ROWS, COLS)
  reset()
  SHARED_FONTS.menu_font = love.graphics.newFont("fonts/04B_30__.TTF", 30)
  SHARED_FONTS.title_font = love.graphics.newFont("fonts/04B_30__.TTF", 40)
end

function love.update(dt)
  if game_state == GAME_STATE.CREATING_MAZE then
    if not mazeBuilder:executeStep() then
      --running
    else
      --now we send it to the solver
      game_state = GAME_STATE.SOLVING_MAZE
      mazeSolver:initialize()
    end
  elseif game_state == GAME_STATE.MENU then
  elseif game_state == GAME_STATE.SOLVING_MAZE then
    local status, current, inOpen, closed, path = mazeSolver:executeStep()

    for row = 1, ROWS do
      for col = 1, COLS do
        local cell = grid.new_cells[row][col]
        if cell.cell_state == CELL_STATE.IN_OPEN
            or cell.cell_state == CELL_STATE.CLOSED
            or cell.cell_state == CELL_STATE.CURRENT
            or cell.cell_state == CELL_STATE.PATH then
          cell.cell_state = CELL_STATE.EMPTY
        end
      end
    end

    for _, cell in pairs(inOpen or {}) do
      cell:setCellState(grid, CELL_STATE.IN_OPEN)
    end
    for _, cell in pairs(closed or {}) do
      if cell.cell_state ~= CELL_STATE.START and cell.cell_state ~= CELL_STATE.GOAL then
        cell:setCellState(grid, CELL_STATE.CLOSED)
      end
    end
    if current and current.cell_state ~= CELL_STATE.START and current.cell_state ~= CELL_STATE.GOAL then
      current:setCellState(grid, CELL_STATE.CURRENT)
    end
    if path then
      for _, cell in ipairs(path) do
        if cell.cell_state ~= CELL_STATE.START and cell.cell_state ~= CELL_STATE.GOAL then
          cell:setCellState(grid, CELL_STATE.PATH)
        end
      end
    end
    if status == SEARCH_RESULT.FOUND then
      game_state = GAME_STATE.GAME_OVER
    end
  end
end

function love.keypressed(key)
  if game_state == GAME_STATE.SOLVING_MAZE or game_state == GAME_STATE.CREATING_MAZE then
    if key == "q" then
      reset()
      game_state = GAME_STATE.MENU
    end
  elseif game_state == GAME_STATE.MENU then
    if key == "down" then menu:menu_down() end
    if key == "up" then menu:menu_up() end
    if key == "q" then love.event.quit() end
    if key == "return" then
      menu_options[menu:get_selected_item()].action()
    end
  elseif game_state == GAME_STATE.GAME_OVER then
    if key == "r" then
      reset()
      game_state = GAME_STATE.CREATING_MAZE
    elseif key == "q" then
      reset()
      game_state = GAME_STATE.MENU
    end
  end
end

function love.mousepressed(x, y, button)

end

function fill_square(cell)
  local cell_data = cell:getCellData()
  local color = COLORS[cell.cell_state]
  local px, py = (cell_data.col - 1) * CELL_SIZE, (cell_data.row - 1) * CELL_SIZE
  love.graphics.setColor(color)
  love.graphics.rectangle("fill", px + CELL_SQUARE_SIZE / 2, py + CELL_SQUARE_SIZE / 2, CELL_SIZE - CELL_SQUARE_SIZE,
    CELL_SIZE - CELL_SQUARE_SIZE)
end

function draw_game()
  for col = 0, COLS - 1 do
    for row = 0, ROWS - 1 do
      local px, py = (col) * CELL_SIZE, (row) * CELL_SIZE
      local cell = cellAt(row + 1, col + 1)
      local color = COLORS[cell.cell_state]
      if color then
        love.graphics.setColor(1, 1, 1)

        if cell.n then
          love.graphics.line(px, py, px + CELL_SIZE, py)
        end
        if cell.w then
          love.graphics.line(px, py, px, py + CELL_SIZE)
        end
        if cell.e then
          love.graphics.line(px + CELL_SIZE, py, px + CELL_SIZE, py + CELL_SIZE)
        end
        if cell.s then
          love.graphics.line(px, py + CELL_SIZE, px + CELL_SIZE, py + CELL_SIZE)
        end
      end
      if cell.cell_state == CELL_STATE.START
          or cell.cell_state == CELL_STATE.GOAL
          or SEARCH_STATES[cell.cell_state] then
        fill_square(cell)
      end
      --if cell.cell_state == CELL_STATE.VISITED then
      --  fill_square(cell)
      --end

      love.graphics.setColor(1, 1, 1)
    end
  end
end

function love.draw()
  love.graphics.setBackgroundColor(0, 0, 0)
  if game_state == GAME_STATE.SOLVING_MAZE or game_state == GAME_STATE.CREATING_MAZE then
    draw_game()
  elseif game_state == GAME_STATE.MENU then
    menu:draw()
  elseif game_state == GAME_STATE.GAME_OVER then
    draw_game()
    love.graphics.setFont(SHARED_FONTS.menu_font)
    local solution_text = "Solved! Press (r) for another maze."
    local t = love.graphics.newText(SHARED_FONTS.menu_font, solution_text)
    love.graphics.print(solution_text, (love.graphics.getWidth() / 2) - (t:getWidth() / 2), love.graphics.getHeight() / 2)
  else
    draw_game()
  end
end
