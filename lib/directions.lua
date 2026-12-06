local DIRECTIONS = {
    NORTH = { -1, 0 }, --minus 1 row, don't add/subtract a col
    EAST = { 0, 1 },
    WEST = { 0, -1 },
    SOUTH = { 1, 0 },

    NORTH_EAST = { -1, 1 },
    NORTH_WEST = { -1, -1 },
    SOUTH_EAST = { 1, 1 },
    SOUTH_WEST = { 1, -1 }
}

return DIRECTIONS
