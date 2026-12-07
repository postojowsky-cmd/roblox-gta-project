local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local player = Players.LocalPlayer
local api = RS:WaitForChild("CityMarket")
local catalog = require(api.MarketCatalog)
local inventory = require(api.InventoryState)
local request = api.Action
local dark = Color3.fromRGB(19, 24, 31)
local surface = Color3.fromRGB(39, 49, 61)
local gold = Color3.fromRGB(255, 197, 90)
local white = Color3.fromRGB(243, 246, 251)

local function make(class, name, parent, props)
    local object = Instance.new(class)
    object.Name = name
    for property, value in pairs(props) do object[property] = value end
    object.Parent = parent
    return object
end
local function text(parent, name, position, size, weight)
    return make("TextLabel", name, parent, {Position = position, Size = size,
        Text = "", TextWrapped = true, Font = Enum.Font.GothamMedium, TextSize = weight, TextColor3 = white,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1})
end
local function round(object)
    make("UICorner", "Corner", object, {CornerRadius = UDim.new(0, 8)})
end
local function button(parent, name, label, position, size, color, callback)
    local object = make("TextButton", name, parent, {Text = label, Position = position, Size = size,
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = color == gold and dark or white,
        TextWrapped = true, BackgroundColor3 = color, BorderSizePixel = 0})
    round(object)
    object.Activated:Connect(callback)
    return object
end

local gui = make("ScreenGui", "CityMarketGUI", player:WaitForChild("PlayerGui"), {ResetOnSpawn = false, DisplayOrder = 25})
local panel = make("Frame", "Panel", gui, {Visible = false, BorderSizePixel = 0, BackgroundColor3 = dark,
    Size = UDim2.fromScale(0.92, 0.8), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5)})
round(panel)
make("UISizeConstraint", "Size", panel, {MaxSize = Vector2.new(560, 390)})
local title = text(panel, "Title", UDim2.fromScale(0.055, 0.025), UDim2.fromScale(0.62, 0.13), 22)
title.TextColor3 = gold
local overview = text(panel, "Overview", UDim2.fromScale(0.055, 0.16), UDim2.fromScale(0.89, 0.13), 14)
local result = text(panel, "Result", UDim2.fromScale(0.055, 0.77), UDim2.fromScale(0.89, 0.18), 14)
local role, working
local rows = {}

local function refresh()
    if not panel.Visible then return end
    local data = inventory.decode(player:GetAttribute(inventory.attribute))
    overview.Text = ("Ładunek %d/%d  ·  reputacja %d"):format(inventory.count(data), catalog.capacity, data.reputation)
    for _, key in ipairs(catalog.order) do
        local item, row = catalog.goods[key], rows[key]
        local quantity = data.items[key] or 0
        row.label.Text = item.label .. "  ×" .. quantity
        row.detail.Text = item.detail
        row.button.Visible = role ~= nil
        if role == "Supplier" then row.button.Text = ("Kup  ·  %d $"):format(item.cost)
        elseif role == "Buyer" then row.button.Text = ("Sprzedaj  ·  %d $"):format(item.value)
        else row.label.Text ..= "  ·  " .. item.value .. " $" end
    end
end
local function changeMode(mode)
    role = mode
    title.Text = mode == "Supplier" and "SKŁAD MODUŁÓW" or mode == "Buyer" and "KOLEKCJONER" or "EKWIPUNEK"
    result.Text = mode == "Supplier" and "Drugi towar odblokuje się przy 3 punktach reputacji." or ""
    panel.Visible = true
    refresh()
end
local function close()
    role = nil
    panel.Visible = false
end
local function toggle()
    if not player.Character then return end
    if panel.Visible and not role then close() else changeMode(nil) end
end

for i, key in ipairs(catalog.order) do
    local y = 0.3 + (i - 1) * 0.23
    local label = text(panel, key, UDim2.fromScale(0.055, y), UDim2.fromScale(0.6, 0.08), 16)
    local detail = text(panel, key .. "Info", UDim2.fromScale(0.055, y + 0.085), UDim2.fromScale(0.6, 0.11), 12)
    local trade = button(panel, key .. "Trade", "", UDim2.fromScale(0.68, y + 0.015), UDim2.fromScale(0.26, 0.14), gold, function()
        if working or not role then return end
        working = true
        local ok, accepted, message = pcall(request.InvokeServer, request, key)
        working = false
        result.Text = ok and message or "Serwer nie odpowiedział."
        result.TextColor3 = ok and accepted and Color3.fromRGB(152, 234, 178) or Color3.fromRGB(253, 165, 145)
        refresh()
    end)
    rows[key] = {label = label, detail = detail, button = trade}
end
button(panel, "Close", "Zamknij", UDim2.fromScale(0.745, 0.035), UDim2.fromScale(0.2, 0.115), surface, close)
local shortcut = button(gui, "Inventory", "Ekwipunek", UDim2.new(1, -113, 1, -60), UDim2.fromOffset(99, 42), surface, toggle)
shortcut.Visible = player.Character ~= nil
player.CharacterAdded:Connect(function() shortcut.Visible = true end)
player.CharacterRemoving:Connect(function() shortcut.Visible = false; close() end)
player:GetAttributeChangedSignal(inventory.attribute):Connect(refresh)
api.Show.OnClientEvent:Connect(function(mode, count)
    if mode == "Seized" then
        changeMode(nil)
        result.Text = ("Podczas zatrzymania skonfiskowano %d szt. fikcyjnego ładunku."):format(count)
        result.TextColor3 = Color3.fromRGB(253, 165, 145)
    else
        changeMode(mode)
    end
end)
Input.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.I then toggle() end
end)
