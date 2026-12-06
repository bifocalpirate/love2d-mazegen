package.path = package.path .. ";./../?.lua"
local SHARED_FONTS = require("fonts.shared_fonts")
Menu = {}
Menu.__index = Menu

function Menu.new(items, title)
    local self = setmetatable({}, Menu)
    self.items = items
    self.selected_index = 1
    self.x = love.graphics.getWidth() / 2 - love.graphics.getWidth() / 4
    self.y = 280
    self.title = title
    return self
end

function Menu:menu_down()
    if self.selected_index == #self.items then
        self.selected_index = 1
    else
        self.selected_index = self.selected_index + 1
    end
end

function Menu:menu_up()
    if self.selected_index == 1 then
        self.selected_index = #self.items
    else
        self.selected_index = self.selected_index - 1
    end
end

function Menu:get_selected_item()
    return self.selected_index
end

function Menu:update(dt)
end

function Menu:draw()
    love.graphics.clear()
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle('line', self.x, self.y, 430, 300, 30, 30)
    --draw items
    love.graphics.setFont(SHARED_FONTS.title_font)
    love.graphics.print(self.title, self.x + 20, self.y - 60)
    love.graphics.setFont(SHARED_FONTS.menu_font)
    for i, _ in ipairs(self.items) do
        if i == self.selected_index then
            love.graphics.print(">", self.x + 20, 50 + self.y + (i - 1) * 70)
            love.graphics.print(_.label, self.x + 50, 50 + self.y + (i - 1) * 70)
        else
            love.graphics.print(_.label, self.x + 50, 50 + self.y + (i - 1) * 70)
        end
    end
end

return Menu
