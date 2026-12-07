local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Prompts = game:GetService("ProximityPromptService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local catalog = require(RS:WaitForChild("CityHeistEntry"):WaitForChild("CharacterCatalog"))
local request = RS:WaitForChild("CityWardrobeAction")

local dark = Color3.fromRGB(19, 24, 31)
local gold = Color3.fromRGB(255, 197, 90)
local white = Color3.fromRGB(243, 246, 251)
local surface = Color3.fromRGB(39, 49, 61)
local function make(class, name, host, props)
    local object = Instance.new(class)
    object.Name = name
    for property, value in pairs(props) do object[property] = value end
    object.Parent = host
    return object
end
local function label(host, name, pos, size, text, fontSize)
    return make("TextLabel", name, host, {
        Position = pos, Size = size, BackgroundTransparency = 1, Text = text,
        TextColor3 = white, Font = Enum.Font.GothamMedium, TextSize = fontSize, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end
local function button(host, name, text, x, y, width, height, activated, primary)
    local object = make("TextButton", name, host, {
        Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(width, height),
        Text = text, TextColor3 = primary and dark or white, BackgroundColor3 = primary and gold or surface,
        Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true, BorderSizePixel = 0,
    })
    make("UICorner", "Corner", object, {CornerRadius = UDim.new(0, 7)})
    object.Activated:Connect(activated)
    return object
end

local gui = make("ScreenGui", "CityWardrobeGUI", player:WaitForChild("PlayerGui"), {
    Enabled = false, ResetOnSpawn = false, DisplayOrder = 31,
})
local panel = make("Frame", "Panel", gui, {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.51),
    Size = UDim2.fromScale(0.93, 0.87), BackgroundColor3 = dark, BorderSizePixel = 0,
})
make("UICorner", "Corner", panel, {CornerRadius = UDim.new(0, 11)})
make("UISizeConstraint", "Size", panel, {MaxSize = Vector2.new(660, 460)})
local title = label(panel, "Title", UDim2.fromScale(0.04, 0.019), UDim2.fromScale(0.65, 0.11), "", 23)
title.TextColor3 = gold
local viewport = make("ViewportFrame", "Preview", panel, {
    Position = UDim2.fromScale(0.04, 0.15), Size = UDim2.fromScale(0.43, 0.64),
    BackgroundColor3 = surface, BorderSizePixel = 0, Ambient = Color3.fromRGB(207, 212, 226),
})
local world = make("WorldModel", "Studio", viewport, {})
local camera = make("Camera", "Camera", viewport, {
    CFrame = CFrame.lookAt(Vector3.new(2.1, 0, -8), Vector3.new(0, -0.15, 0)),
})
viewport.CurrentCamera = camera
local status = label(panel, "Status", UDim2.fromScale(0.04, 0.82), UDim2.fromScale(0.43, 0.15), "", 13)
local details = label(panel, "Offer", UDim2.fromScale(0.51, 0.33), UDim2.fromScale(0.45, 0.14), "", 14)

local current, station
local category, index, slot = "tops", 1, 1
local presetIndex, presetPreview = 0, false
local working, revision = false, 0
local selected, purchase, savedSlot, presetButton, applyPreset

local function read(attribute)
    local value = player:GetAttribute(attribute)
    if typeof(value) ~= "string" then return {} end
    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, value)
    return ok and typeof(decoded) == "table" and decoded or {}
end

local function redraw()
    if not gui.Enabled then return end
    local profile = catalog.restore(read("CityHeistCharacter"))
    if not profile then return end
    local entry = catalog[category][index]
    local owned = catalog.owns(read("CityWardrobeOwned"), category, index)
    selected.Text = entry[1] .. "  ›"
    details.Text = owned and "W kolekcji" or ("Cena w grze · " .. entry[3] .. " $")
    purchase.Text = owned and "Załóż" or "Kup"
    purchase.Visible = owned or station == "Shop"
    local saved = read("CityWardrobeSlots")[tostring(slot)]
    savedSlot.Text = "Zestaw " .. slot .. (saved and " · zapisany" or " · pusty")
    profile[category] = index
    local preset = catalog.presets[presetIndex]
    presetButton.Text = preset and (preset.label .. "  ›") or "Przeglądaj zestawy"
    applyPreset.Visible = station == "Shop" and preset ~= nil
    if preset and presetPreview then
        profile.styles, profile.tops, profile.pants = preset.styles, preset.tops, preset.pants
    end

    revision += 1
    local expected = revision
    task.delay(0.16, function()
        if expected ~= revision or not gui.Enabled then return end
        local description = catalog.description(profile)
        local ok, model = pcall(Players.CreateHumanoidModelFromDescriptionAsync, Players, description, Enum.HumanoidRigType.R15)
        description:Destroy()
        if not ok then return end
        if expected ~= revision or not gui.Enabled then model:Destroy(); return end
        world:ClearAllChildren()
        model:PivotTo(CFrame.new())
        model.Parent = world
    end)
end

local function action(kind)
    if working or not station then return end
    working = true
    local target = if kind == "save" or kind == "load" then slot elseif kind == "preset" then presetIndex else index
    local ok, accepted, message = pcall(request.InvokeServer, request, station, kind, category, target)
    working = false
    status.Text = ok and message or "Serwer nie odpowiedział."
    status.TextColor3 = ok and accepted and Color3.fromRGB(150, 232, 175) or Color3.fromRGB(255, 156, 140)
    if ok and accepted and kind == "load" then
        local outfit = read("CityWardrobeSlots")[tostring(target)]
        if outfit and catalog[category][outfit[category]] then index = outfit[category] end
    end
    if ok and accepted and kind == "preset" then index = catalog.presets[target][category] end
    redraw()
end

local function close()
    gui.Enabled = false
    current, station = nil, nil
    world:ClearAllChildren()
end
button(panel, "Close", "Zamknij", 0.74, 0.025, 0.22, 0.095, close)
button(panel, "Category", "Góra / spodnie", 0.51, 0.15, 0.45, 0.075, function()
    presetPreview = false
    category = category == "tops" and "pants" or "tops"
    index = 1
    redraw()
end)
selected = button(panel, "Select", "", 0.51, 0.24, 0.45, 0.088, function()
    presetPreview = false
    index = index % #catalog[category] + 1
    redraw()
end)
purchase = button(panel, "Purchase", "", 0.51, 0.49, 0.45, 0.102, function()
    action(catalog.owns(read("CityWardrobeOwned"), category, index) and "wear" or "buy")
end, true)
savedSlot = button(panel, "Slot", "", 0.51, 0.67, 0.45, 0.1, function()
    slot = slot % 3 + 1
    redraw()
end)
local save = button(panel, "SaveSlot", "Zapisz", 0.51, 0.8, 0.21, 0.11, function() action("save") end)
local load = button(panel, "LoadSlot", "Załóż zestaw", 0.74, 0.8, 0.22, 0.11, function() action("load") end)
presetButton = button(panel, "Preset", "Przeglądaj zestawy", 0.51, 0.67, 0.45, 0.1, function()
    presetIndex = presetIndex % #catalog.presets + 1
    presetPreview = true
    redraw()
end)
applyPreset = button(panel, "ApplyPreset", "Załóż gotowy zestaw", 0.51, 0.8, 0.45, 0.11, function()
    if presetIndex > 0 then action("preset") end
end, true)

Prompts.PromptTriggered:Connect(function(prompt)
    local part = prompt.Parent
    if prompt.Name ~= "WardrobePrompt" or not part or part.Parent ~= workspace:FindFirstChild("CityWardrobePoints") then return end
    current, station = prompt, part.Name
    title.Text = station == "Shop" and "CITY THREADS" or "GARDEROBA"
    status.Text = ""
    savedSlot.Visible = station == "Wardrobe"
    save.Visible = savedSlot.Visible
    load.Visible = savedSlot.Visible
    presetButton.Visible = not savedSlot.Visible
    presetIndex, presetPreview = 0, false
    gui.Enabled = true
    local profile = catalog.restore(read("CityHeistCharacter"))
    category, index, slot = "tops", profile and profile.tops or 1, 1
    redraw()
end)
Prompts.PromptHidden:Connect(function(prompt) if prompt == current then close() end end)
player.CharacterRemoving:Connect(close)
