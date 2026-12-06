local DIRECTIONS = require("lib.directions")
local Utils      = {}

local OPPOSITES  = {
    [DIRECTIONS.NORTH] = DIRECTIONS.SOUTH,
    [DIRECTIONS.SOUTH] = DIRECTIONS.NORTH,
    [DIRECTIONS.EAST] = DIRECTIONS.WEST,
    [DIRECTIONS.WEST] = DIRECTIONS.EAST,
    [DIRECTIONS.NORTH_EAST] = DIRECTIONS.SOUTH_WEST,
    [DIRECTIONS.SOUTH_WEST] = DIRECTIONS.NORTH_EAST,
    [DIRECTIONS.NORTH_WEST] = DIRECTIONS.SOUTH_EAST,
    [DIRECTIONS.SOUTH_EAST] = DIRECTIONS.NORTH_WEST,
}

function Utils.getOpposite(direction)
    return OPPOSITES[direction]
end

function Utils.getDirection(fromCell, toCell)
    local dRow = toCell.row - fromCell.row
    local dCol = toCell.col - fromCell.col

    for name, direction in pairs(DIRECTIONS) do
        if direction[1] == dRow and direction[2] == dCol then
            return direction, name
        end
    end
    return nil
end

return Utils
