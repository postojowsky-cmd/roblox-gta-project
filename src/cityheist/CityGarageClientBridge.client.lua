local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Prompts = game:GetService("ProximityPromptService")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")

local player = Players.LocalPlayer
local owned = player:WaitForChild("OwnedVehicles")
local spawn = RS:WaitForChild("CityHeistGarageSpawnRequest")
local store = RS:WaitForChild("CityHeistGarageStoreRequest")

local ink = Color3.fromRGB(17, 23, 30)
local muted = Color3.fromRGB(186, 200, 213)
local accent = Color3.fromRGB(255, 197, 90)
local white = Color3.fromRGB(246, 248, 251)

local function make(class, name, parent, props)
    local object = Instance.new(class)
    object.Name = name
    for property, value in pairs(props) do object[property] = value end
    object.Parent = parent
    return object
end

local function round(object)
    make("UICorner", "Corner", object, {CornerRadius = UDim.new(0, 8)})
end

local function label(parent, name, text, size, pos, dimensions, color)
    return make("TextLabel", name, parent, {
        BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color,
        Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
        Position = pos, Size = dimensions, TextWrapped = true,
    })
end

local function button(parent, name, text, pos, dimensions, color)
    local result = make("TextButton", name, parent, {
        Text = text, TextSize = 14, Font = Enum.Font.GothamBold,
        TextColor3 = ink, BackgroundColor3 = color, Position = pos, Size = dimensions,
    })
    round(result)
    return result
end

local gui = make("ScreenGui", "CityHeistGarage", player:WaitForChild("PlayerGui"), {
    Enabled = false, ResetOnSpawn = false, DisplayOrder = 28,
})
local panel = make("Frame", "GaragePanel", gui, {
    Size = UDim2.new(0.94, 0, 0.9, 0), Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = ink,
})
round(panel)
make("UISizeConstraint", "Size", panel, {MaxSize = Vector2.new(520, 400)})
make("UIStroke", "Outline", panel, {Color = Color3.fromRGB(70, 83, 95)})
local title = label(panel, "Title", "GARAŻ", 24, UDim2.fromOffset(16, 8), UDim2.new(1, -130, 0, 42), accent)
local close = button(panel, "Close", "Zamknij", UDim2.new(1, -104, 0, 8), UDim2.fromOffset(88, 44), muted)
local slots = label(panel, "Slots", "", 15, UDim2.fromOffset(16, 52), UDim2.new(1, -32, 0, 32), muted)
local list = make("ScrollingFrame", "VehicleList", panel, {
    BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(16, 86),
    Size = UDim2.new(1, -32, 1, -155), ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
make("UIListLayout", "Layout", list, {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.Name})
local status = label(panel, "Status", "", 14, UDim2.new(0, 16, 1, -63), UDim2.new(1, -32, 0, 53), muted)

local garageId, currentPrompt, activeVehicle
local requestAt = -math.huge
local function request(remote, ...)
    local now = os.clock()
    if now - requestAt < 0.5 then return end
    requestAt = now
    remote:FireServer(...)
end

local function isGamepad()
    return Input:GetLastInputType().Name:match("^Gamepad") ~= nil
end

local function hide()
    if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
        GuiService.SelectedObject = nil
    end
    gui.Enabled = false
    currentPrompt = nil
    garageId = nil
end

local function refresh()
    local selected = GuiService.SelectedObject
    local selectRow = selected and selected:IsDescendantOf(list)
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    local first
    for _, vehicle in ipairs(owned:GetChildren()) do
        if not vehicle:IsA("StringValue") then continue end
        local name = vehicle.Name
        local returning = name == activeVehicle
        local row = make("Frame", name, list, {
            Size = UDim2.new(1, -6, 0, returning and 96 or 62), BackgroundColor3 = Color3.fromRGB(34, 44, 54),
        })
        round(row)
        label(row, "VehicleName", name, 15, UDim2.fromOffset(10, 0),
            returning and UDim2.new(1, -20, 0, 39) or UDim2.new(1, -112, 1, 0), white)
        local action = button(row, "VehicleAction", "Wyjmij",
            UDim2.new(1, -96, 0, returning and 43 or 9), UDim2.fromOffset(88, 44), returning and muted or accent)
        action.Activated:Connect(function() request(spawn, name, garageId) end)
        if returning then
            local park = button(row, "StoreVehicle", "Schowaj", UDim2.new(1, -192, 0, 43), UDim2.fromOffset(88, 44), accent)
            park.Activated:Connect(function() request(store, garageId) end)
            first = first or park
        end
        first = first or action
    end
    if not first then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local direction = root and root.Position.Z >= 0 and "na południu (X −69, Z 488)" or "na północy (X −69, Z −512)"
        label(list, "Empty", "Nie masz jeszcze samochodu. Podejdź do wystawionego Saaba w City Heist Motors "
            .. direction .. " i wybierz opcję zakupu.", 15,
            UDim2.fromOffset(0, 0), UDim2.new(1, -6, 0, 96), muted)
    end
    if gui.Enabled and isGamepad() and (selectRow or not GuiService.SelectedObject) then
        GuiService.SelectedObject = first or close
    end
end

close.Activated:Connect(hide)
Input.InputBegan:Connect(function(input)
    if gui.Enabled and (input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape) then hide() end
end)
player.CharacterRemoving:Connect(hide)
owned.ChildAdded:Connect(refresh)
owned.ChildRemoved:Connect(refresh)

local function garageForPrompt(prompt)
    local terminal = prompt.Parent
    local garage = terminal and terminal.Parent
    local garages = garage and garage.Parent
    local city = garages and garages.Parent
    if prompt.Name ~= "OpenGaragePrompt" or not terminal or terminal.Name ~= "GarageTerminal"
        or not garages or garages.Name ~= "CityGarages"
        or not city or city.Name ~= "CityBlockout" or city.Parent ~= workspace then return end
    return garage
end

local hints = {}
gui:GetPropertyChangedSignal("Enabled"):Connect(function()
    for _, hint in pairs(hints) do hint.Enabled = not gui.Enabled end
end)

Prompts.PromptShown:Connect(function(prompt, inputType)
    if not garageForPrompt(prompt) then return end
    local hint = make("ScreenGui", "GaragePrompt", gui.Parent, {
        DisplayOrder = 27, ResetOnSpawn = false, Enabled = not gui.Enabled,
    })
    hints[prompt] = hint
    local text = "E  —  Otwórz garaż"
    if inputType == Enum.ProximityPromptInputType.Gamepad then
        text = "X  —  Otwórz garaż"
    elseif inputType == Enum.ProximityPromptInputType.Touch then
        text = "Otwórz garaż"
    end
    local open = button(hint, "Open", text, UDim2.fromScale(0.5, 0.88), UDim2.fromOffset(196, 44), accent)
    open.AnchorPoint = Vector2.new(0.5, 0.5)
    open.Selectable = false
    open.Activated:Connect(function()
        prompt:InputHoldBegin()
        prompt:InputHoldEnd()
    end)
end)

Prompts.PromptTriggered:Connect(function(prompt)
    local garage = garageForPrompt(prompt)
    if not garage then return end
    currentPrompt, garageId = prompt, garage.Name
    activeVehicle = nil
    title.Text = "GARAŻ  " .. garageId
    slots.Text = "Sprawdzanie miejsc…"
    status.Text = ""
    gui.Enabled = true
    refresh()
    request(spawn, nil, garageId)
end)

Prompts.PromptHidden:Connect(function(prompt)
    if hints[prompt] then
        hints[prompt]:Destroy()
        hints[prompt] = nil
    end
    if prompt == currentPrompt then hide() end
end)

spawn.OnClientEvent:Connect(function(ok, message, id, free, total, deployed)
    if not gui.Enabled or garageId ~= id then return end
    if free then
        slots.Text = string.format("Wolne miejsca  %d / %d  ·  zajęte  %d", free, total, total - free)
        activeVehicle = deployed
        refresh()
    end
    if message then
        status.Text = message
        status.TextColor3 = ok and Color3.fromRGB(145, 231, 173) or Color3.fromRGB(255, 156, 140)
    end
end)

store.OnClientEvent:Connect(function(ok, message, id)
    if not gui.Enabled or garageId ~= id then return end
    status.Text = message
    status.TextColor3 = ok and Color3.fromRGB(145, 231, 173) or Color3.fromRGB(255, 156, 140)
    if ok then
        activeVehicle = nil
        refresh()
        task.delay(0.5, function()
            if garageId == id then request(spawn, nil, id) end
        end)
    end
end)
