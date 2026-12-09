local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("CityHeistVehicleShop")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CityHeistVehicleShop"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.Parent = playerGui

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.35
overlay.Visible = false
overlay.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "VehiclePanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.new(0.9, 0, 0, 390)
panel.BackgroundColor3 = Color3.fromRGB(12, 18, 30)
panel.BorderSizePixel = 0
panel.Parent = overlay

local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(520, 390)
constraint.Parent = panel

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 220, 255)
stroke.Thickness = 2
stroke.Parent = panel

local function text(name, content, y, height, size, color)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.new(1, -40, 0, height)
    label.Position = UDim2.new(0, 20, 0, y)
    label.BackgroundTransparency = 1
    label.Text = content
    label.TextColor3 = color
    label.Font = Enum.Font.GothamBold
    label.TextSize = size
    label.TextWrapped = true
    label.Parent = panel
    return label
end

text(
    "Header",
    "CITY HEIST MOTORS",
    20, 35, 24,
    Color3.fromRGB(0, 220, 255)
)

local vehicleName = text(
    "VehicleName",
    "SAMOCHOD",
    76, 48, 23,
    Color3.fromRGB(255, 255, 255)
)

local priceLabel = text(
    "Price",
    "CENA: $0",
    140, 35, 22,
    Color3.fromRGB(0, 255, 170)
)

local moneyLabel = text(
    "Balance",
    "TWOJE MONEY: $0",
    187, 28, 17,
    Color3.fromRGB(210, 220, 235)
)

local statusLabel = text(
    "Status",
    "Wybierz opcje ponizej",
    268, 29, 14,
    Color3.fromRGB(180, 195, 210)
)

local specifications = text(
    "Specifications",
    "",
    215, 52, 13,
    Color3.fromRGB(180, 195, 210)
)

local function button(name, caption, x, color)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.new(0.44, 0, 0, 52)
    b.Position = UDim2.new(x, 0, 1, -85)
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.Text = caption
    b.Parent = panel

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 9)
    c.Parent = b

    return b
end

local buy = button(
    "BuyButton",
    "KUP POJAZD",
    0.04,
    Color3.fromRGB(0, 135, 110)
)

local close = button(
    "CloseButton",
    "ZAMKNIJ",
    0.52,
    Color3.fromRGB(65, 75, 95)
)

local selectedPrompt = nil
local selectedName = nil
local selectedPrice = 0
local selectedAvailable = false

local function getMoney()
    local stats = player:FindFirstChild("leaderstats")
    local money = stats and stats:FindFirstChild("Money")
    return money and money.Value or 0
end

local function refreshBalance()
    moneyLabel.Text = "TWOJE MONEY: $" .. getMoney()
end

local function refreshOwnership()
    local ownedVehicles = player:FindFirstChild("OwnedVehicles")
    local owned = selectedName and ownedVehicles and ownedVehicles:FindFirstChild(selectedName)
    if owned then
        statusLabel.Text = "Masz ten samochód w garażu"
    end
    buy.Visible = selectedAvailable and not owned
end

local function openShop(model)
    local name = model:GetAttribute("VehicleName")
    local price = model:GetAttribute("VehiclePrice")

    if typeof(name) ~= "string" then return end
    if typeof(price) ~= "number" then return end

    local available = model:GetAttribute("CityHeistReadyForSale") == true
    selectedName = name
    selectedAvailable = available
    selectedPrice = price

    vehicleName.Text = string.upper(name)
    priceLabel.Text = "CENA: $" .. price
    refreshBalance()

    local design = model:GetAttribute("CityHeistVehicleDesign")
    specifications.Text = typeof(design) == "string" and design or "Dane osiągów w przygotowaniu"
    statusLabel.Text = available and "Samochód dostępny w salonie" or "Wkrótce"
    statusLabel.TextColor3 = Color3.fromRGB(180, 195, 210)
    refreshOwnership()

    overlay.Visible = true
    panel.Size = UDim2.new(0.9, 0, 0, 340)

    TweenService:Create(
        panel,
        TweenInfo.new(0.2, Enum.EasingStyle.Back),
        {Size = UDim2.new(0.9, 0, 0, 390)}
    ):Play()

    print("[SALON] Otworzono:", name, price)
end

close.Activated:Connect(function()
    overlay.Visible = false
end)

buy.Activated:Connect(function()
    if not selectedName or not buy.Visible then return end

    if getMoney() < selectedPrice then
        statusLabel.Text = "BRAK WYSTARCZAJACYCH MONEY!"
        statusLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
    else
        statusLabel.Text = "Wysylanie zamowienia..."
        statusLabel.TextColor3 = Color3.fromRGB(0, 220, 255)
        game:GetService("ReplicatedStorage")
            :WaitForChild("VehiclePurchaseEvent")
            :FireServer(selectedPrompt)
    end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
    if prompt.Name ~= "VehicleInfoPrompt" then
        return
    end

    local model = prompt:FindFirstAncestorOfClass("Model")
    if not model then return end

    if model:GetAttribute("VehicleName") == nil then
        return
    end

    selectedPrompt = prompt
    openShop(model)
end)

local stats = player:WaitForChild("leaderstats", 15)
if stats then
    local money = stats:WaitForChild("Money", 15)
    if money then
        money:GetPropertyChangedSignal("Value"):Connect(refreshBalance)
    end
end

print("[CITY HEIST] VehicleShowroomGUI aktywny!")

-- 7B-18.3G: Odpowiedz serwera zakupow
game:GetService("ReplicatedStorage")
    :WaitForChild("VehiclePurchaseEvent")
    .OnClientEvent:Connect(function(success, message)

        statusLabel.Text = tostring(message)
        statusLabel.TextColor3 = success
            and Color3.fromRGB(0, 255, 170)
            or Color3.fromRGB(255, 100, 100)
        if success then
            task.defer(refreshOwnership)
        end

        print("[ZAKUP ODPOWIEDZ]", success, message)
    end)

task.spawn(function()
    local ownedVehicles = player:WaitForChild("OwnedVehicles")
    ownedVehicles.ChildAdded:Connect(refreshOwnership)
end)
