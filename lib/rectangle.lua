local Rectangle = {}
Rectangle.__index = Rectangle

function Rectangle.new(x, y, w, h)
    return setmetatable({
        x = x,
        y = y,
        w = w,
        h = h,
    }, Rectangle)
end

function Rectangle:scale(factor)
    assert(factor >= 0, "Rectangle scale must be non-negative")

    local center_x = self.x + self.w / 2
    local center_y = self.y + self.h / 2
    self.w = self.w * factor
    self.h = self.h * factor
    self.x = center_x - self.w / 2
    self.y = center_y - self.h / 2
    return self
end

-- Returns true if `other` is fully inside `self`
function Rectangle:encloses(other)
    return other.x >= self.x
        and other.y >= self.y
        and other.x + other.w <= self.x + self.w
        and other.y + other.h <= self.y + self.h
end

-- Returns true if `self` and `other` overlap (AABB)
function Rectangle:collides(other)
    return self.x < other.x + other.w
        and self.x + self.w > other.x
        and self.y < other.y + other.h
        and self.y + self.h > other.y
end

return Rectangle