local HttpService = game:GetService("HttpService")
local catalog = require(script.Parent.MarketCatalog)
local Inventory = {attribute = "CityMarketProfile"}

local function number(value, lower, upper)
    if typeof(value) ~= "number" or value ~= value then return lower end
    return math.clamp(math.floor(value), lower, upper)
end

function Inventory.normalize(raw)
    local data = {items = {}, reputation = 0, sales = 0}
    if typeof(raw) ~= "table" then return data end
    data.reputation = number(raw.reputation, 0, 1000000)
    data.sales = number(raw.sales, 0, 1000000)
    local available = catalog.capacity
    if typeof(raw.items) == "table" then
        for _, name in ipairs(catalog.order) do
            local count = number(raw.items[name], 0, math.min(available, catalog.goods[name].maximum))
            if count > 0 then data.items[name] = count end
            available -= count
        end
    end
    return data
end

function Inventory.decode(encoded)
    if typeof(encoded) == "string" and #encoded <= 512 then
        local ok, value = pcall(HttpService.JSONDecode, HttpService, encoded)
        if ok then return Inventory.normalize(value) end
    end
    return Inventory.normalize(nil)
end

function Inventory.encode(data)
    return HttpService:JSONEncode(data)
end

function Inventory.count(data)
    local total = 0
    for _, value in pairs(data.items) do total += value end
    return total
end

return Inventory
