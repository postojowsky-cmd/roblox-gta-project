local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")
local route = RS:WaitForChild("CityHeistDeliveryRoute")
local money = player:WaitForChild("leaderstats"):WaitForChild("Money")

local function make(class, name, host, props)
    local object = Instance.new(class)
    object.Name = name
    for property, value in pairs(props) do object[property] = value end
    object.Parent = host
    return object
end
local dark = Color3.fromRGB(19, 24, 31)
local white = Color3.fromRGB(243, 246, 251)
local gold = Color3.fromRGB(255, 197, 90)
local function label(host, name, position, size, fontSize)
    return make("TextLabel", name, host, {
        Position = position, Size = size, BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.GothamMedium, TextSize = fontSize, TextColor3 = white,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
    })
end
local function round(object)
    make("UICorner", "Corner", object, {CornerRadius = UDim.new(0, 9)})
end
local gui = make("ScreenGui", "CityHeistStatusGUI", parent, {ResetOnSpawn = false, Enabled = false, DisplayOrder = 8})
local card = make("Frame", "Status", gui, {
    Position = UDim2.fromOffset(14, 14), Size = UDim2.new(0.82, 0, 0, 104),
    BackgroundColor3 = dark, BackgroundTransparency = 0.1, BorderSizePixel = 0,
})
make("UISizeConstraint", "Size", card, {MaxSize = Vector2.new(320, 104)})
round(card)
local cash = label(card, "Balance", UDim2.fromOffset(14, 4), UDim2.new(1, -28, 0, 27), 19)
cash.TextColor3 = gold
local vitals = label(card, "Vitals", UDim2.fromOffset(14, 30), UDim2.new(1, -28, 0, 25), 14)
local objective = label(card, "Objective", UDim2.fromOffset(14, 56), UDim2.new(1, -72, 0, 44), 13)
local mapButton = make("TextButton", "MapButton", card, {
    Position = UDim2.new(1, -55, 1, -44), Size = UDim2.fromOffset(46, 34),
    Text = "Mapa", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = dark, BackgroundColor3 = gold,
})
round(mapButton)
local vehicle = label(gui, "Vehicle", UDim2.new(0, 16, 1, -62), UDim2.new(0.85, 0, 0, 47), 17)
vehicle.TextStrokeTransparency = 0.25
local notice = label(gui, "Notice", UDim2.new(0, 16, 1, -116), UDim2.new(0.85, 0, 0, 48), 16)
notice.TextColor3 = gold
notice.TextStrokeTransparency = 0.3
local sequence = 0
player:GetAttributeChangedSignal("DeliveryNotice"):Connect(function()
    sequence += 1
    local id = sequence
    notice.Text = player:GetAttribute("DeliveryNotice") or ""
    task.delay(4, function() if sequence == id then notice.Text = "" end end)
end)

local map = make("Frame", "CityMap", gui, {
    Position = UDim2.fromScale(0.5, 0.55), AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromScale(0.89, 0.8), Visible = false, BackgroundColor3 = dark, BorderSizePixel = 0,
})
make("UISizeConstraint", "Size", map, {MaxSize = Vector2.new(480, 480)})
round(map)
label(map, "Title", UDim2.fromScale(0.06, 0.015), UDim2.fromScale(0.88, 0.1), 15).Text = "Mapa schematyczna · północ u góry"
local plot = make("Frame", "Plot", map, {
    Position = UDim2.fromScale(0.05, 0.14), Size = UDim2.fromScale(0.9, 0.69),
    BackgroundColor3 = Color3.fromRGB(32, 43, 55), ClipsDescendants = true, BorderSizePixel = 0,
})
local waypoint, waypointName
local function mapPosition(x, z)
    return UDim2.fromScale(math.clamp((x + 950) / 1900, 0.025, 0.975), math.clamp((z + 900) / 1800, 0.045, 0.955))
end
local locations = {
    {"K", "Kurier Downtown", 100, 111}, {"S", "Spawn", 100, 100},
    {"U", "City Threads", -80, 66}, {"W", "Garderoba", 124, 113},
    {"X", "Skład fikcyjnych modułów", -451, 126},
    {"B", "Bank północno-zachodni", -500, -508}, {"B", "Bank północno-wschodni", 500, -508},
    {"B", "Bank południowo-wschodni", 500, 493},
    {"M", "City Heist Motors — północ", -69, -512}, {"M", "City Heist Motors — południe", -69, 488},
    {"G1", "Garaż G01", -528, 538}, {"G3", "Garaż G03", -340, -93},
    {"G4", "Garaż G04", 679, -90}, {"G6", "Garaż G06", 672, -525},
    {"G7", "Garaż G07", -368, 538}, {"G8", "Garaż G08", 13, -759},
}
local legend = label(map, "Legend", UDim2.fromScale(0.05, 0.83), UDim2.fromScale(0.9, 0.15), 13)
legend.Text = "K kurier  B bank  M salon  G garaż  U ubrania  W garderoba  X skład"
for _, point in ipairs(locations) do
    local mark = make("TextButton", point[2], plot, {
        Position = mapPosition(point[3], point[4]), Size = UDim2.fromOffset(28, 24),
        AnchorPoint = Vector2.new(0.5, 0.5), Text = point[1], Font = Enum.Font.GothamBold,
        TextSize = 12, TextColor3 = dark, BackgroundColor3 = gold, BorderSizePixel = 0,
    })
    if point[1] == "S" then mark.Position += UDim2.fromOffset(-22, 0) end
    if point[1] == "W" then mark.Position += UDim2.fromOffset(23, 0) end
    round(mark)
    mark.Activated:Connect(function()
        waypoint, waypointName = Vector3.new(point[3], 0, point[4]), point[2]
        legend.Text = waypointName
        map.Visible = false
    end)
end
local dot = make("Frame", "Player", plot, {
    Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3,
    BackgroundColor3 = Color3.fromRGB(94, 227, 255), BorderSizePixel = 0,
})
round(dot)
local function toggleMap()
    if gui.Enabled then map.Visible = not map.Visible end
end
mapButton.Activated:Connect(toggleMap)
Input.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.M then toggleMap() end
end)

local directions = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
local function bearing(root, target)
    local dx, dz = target.X - root.Position.X, target.Z - root.Position.Z
    local heading = math.floor(math.deg(math.atan2(dx, -dz)) / 45 + 0.5) % 8 + 1
    return string.format("%s · %d m", directions[heading], math.round(math.sqrt(dx * dx + dz * dz) * 0.28))
end

while gui.Parent do
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    gui.Enabled = humanoid ~= nil and root ~= nil
    if gui.Enabled then
        cash.Text = string.format("$ %d", money.Value)
        vitals.Text = string.format("Zdrowie %d%%  ·  Wanted %d/5",
            math.ceil(100 * humanoid.Health / math.max(humanoid.MaxHealth, 1)), player:GetAttribute("WantedLevel") or 0)
        dot.Position = mapPosition(root.Position.X, root.Position.Z)
        local delivery = player:GetAttribute("DeliveryPoint")
        local target, name = waypoint, waypointName
        if delivery then
            target, name = route:GetAttribute("Point" .. delivery), "Przesyłka " .. (delivery - 1) .. "/3"
        elseif not target and not player:GetAttribute("StarterDeliveryDone") then
            target, name = route:GetAttribute("Point1"), "Pierwsze zlecenie · Kurier"
        end
        objective.Text = target and (name .. "\n" .. bearing(root, target)) or "Wybierz cel na mapie"
        local seat = humanoid.SeatPart
        local car = seat and seat.Parent
        local modelName = car and car:GetAttribute("VehicleName")
        vehicle.Text = modelName and string.format("%d km/h   ·   %s\nSpacja — wysiądź",
            math.round(seat.AssemblyLinearVelocity.Magnitude * 0.28 * 3.6), modelName) or ""
    end
    task.wait(0.2)
end
