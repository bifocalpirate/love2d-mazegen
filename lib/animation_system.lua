local Animation = {}
Animation.__index = Animation

function Animation.new(images, duration)
    local self = setmetatable({}, Animation)
    self.images = images
    self.frames = {}
    self.duration = duration or 0.1
    self.currentTime = 0
    self.currentFrame = 1
    for i, v in ipairs(images) do
        table.insert(self.frames, images[i])
    end
    return self
end

function Animation:update(dt)
    self.currentTime = self.currentTime + dt
    if self.currentTime >= self.duration then
        self.currentTime = self.currentTime - self.duration
        self.currentFrame = self.currentFrame % #self.frames + 1
    end
end

function Animation:draw(x, y, r, sx, sy)
    love.graphics.draw(self.frames[self.currentFrame], x, y, r or 0, sx, sy)
end

return Animation
