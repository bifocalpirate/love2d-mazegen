Stack = {}
Stack.__index = Stack

function Stack.new()
    local self = setmetatable({ stack = {} }, Stack)
    return self
end

function Stack:peek()
    if #self.stack > 0 then
        return self.stack[#self.stack]
    end
    return nil
end

function Stack:count()
    return #self.stack
end

function Stack:push(item)
    if self.stack then
        self.stack[#self.stack + 1] = item
    else
        self.stack[1] = item
    end
end

function Stack:pop()
    if #self.stack > 0 then
        local t = self.stack[#self.stack]
        self.stack[#self.stack] = nil
        return t
    else
        return nil
    end
end

return Stack
