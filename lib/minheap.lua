MinHeap = {}
MinHeap.__index = MinHeap

--implement a minheap using 1-based array
--p = (i)//2
--lc = 2i
--rc = 2i + 1

function MinHeap.new()
    local self = setmetatable({}, MinHeap)
    self.items = {}
    self.count = 0
    return self
end

function MinHeap:push(data, priority)
    --local p = i
    self.count = self.count + 1
    self.items[self.count] = { node = data, p = priority }    
    local i = self.count --points to the last item
    --walk up the chain until i=1 (the root)
    while i > 1 do
        local parent = math.floor(i / 2)
        --the parent is smaller than current so we can stop walking up
        if self.items[parent].p <= self.items[i].p then break end
        --swap parent with i because parent cannot nobe larger than i
        self.items[parent], self.items[i] = self.items[i], self.items[parent]
        i = parent --point i to the parent and repeat		
    end
end

function MinHeap:peek()
    if self.count == 0 then return nil, nil end
    return self.items[1].node, self.items[1].p
end

function MinHeap:pop()
    if self.count == 0 then return nil, nil end
    local top_priority, top_node = self.items[1].p, self.items[1].node --pop the top item
    self.items[1] = self.items[self.count]                             --swap last with top
    self.items[self.count] = nil
    self.count = self.count - 1
    local i = 1   --starting from top
    while true do --
        local l, r, smallest = i * 2, 2 * i + 1, i
        --parent, it's left and right children and move them into the correct position
        if l <= self.count and self.items[l].p < self.items[smallest].p then smallest = l end
        if r <= self.count and self.items[r].p < self.items[smallest].p then smallest = r end
        if smallest == i then break end --smallest is at the top
        self.items[smallest], self.items[i] = self.items[i], self.items[smallest]
        i = smallest
    end 
    if top_node == nil then
        print("is top node nil?")
    end
    return top_node, top_priority
end

function MinHeap:size()
    return self.count
end

-- end minheap

return MinHeap
