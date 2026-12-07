local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")

local player = Players.LocalPlayer
local entry = RS:WaitForChild("CityHeistEntry")
local catalog = require(entry:WaitForChild("CharacterCatalog"))
local request = entry:WaitForChild("EnterCity")
local parent = player:WaitForChild("PlayerGui")
local dark = Color3.fromRGB(19, 24, 31)
local surface = Color3.fromRGB(39, 49, 61)
local white = Color3.fromRGB(243, 246, 251)
local gold = Color3.fromRGB(255, 197, 90)
local muted = Color3.fromRGB(194, 205, 215)

local function make(class, name, host, properties)
    local object = Instance.new(class)
    object.Name = name
    for property, value in pairs(properties) do object[property] = value end
    object.Parent = host
    return object
end

local function text(host, name, value, position, size, fontSize)
    return make("TextLabel", name, host, {
        Text = value, TextSize = fontSize, TextColor3 = white, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium,
        BackgroundTransparency = 1, Position = position, Size = size,
    })
end

local function button(host, name, value, position, size, callback, primary)
    local result = make("TextButton", name, host, {
        Text = value, TextSize = 14, TextWrapped = true, Font = Enum.Font.GothamBold,
        TextColor3 = primary and dark or white, BackgroundColor3 = primary and gold or surface,
        Position = position, Size = size, BorderSizePixel = 0,
    })
    make("UICorner", "Corner", result, {CornerRadius = UDim.new(0, 7)})
    result.Activated:Connect(callback)
    return result
end

local play
local function focus(buttonObject)
    if Input:GetLastInputType().Name:match("^Gamepad") then
        GuiService.SelectedObject = buttonObject
    end
end

local screen = make("ScreenGui", "CityHeistEntryGUI", parent, {ResetOnSpawn = false, DisplayOrder = 90})
local backdrop = make("CanvasGroup", "Backdrop", screen, {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 9, 14),
    BackgroundTransparency = 0.22, BorderSizePixel = 0,
})
local menu = make("Frame", "Menu", backdrop, {
    Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.new(0.92, 0, 0.94, 0), BackgroundColor3 = dark, BorderSizePixel = 0,
})
make("UISizeConstraint", "Size", menu, {MaxSize = Vector2.new(470, 460)})
make("UICorner", "Corner", menu, {CornerRadius = UDim.new(0, 12)})
local title = text(menu, "Title", "CITY HEIST", UDim2.fromScale(0.06, 0.02), UDim2.fromScale(0.88, 0.18), 35)
title.Font = Enum.Font.GothamBlack
title.TextColor3 = gold
local version = text(menu, "Version", "DRIVE ESCAPE  /  v153", UDim2.fromScale(0.06, 0.2), UDim2.fromScale(0.88, 0.08), 14)
version.TextColor3 = muted
local menuStatus = text(menu, "Status", "", UDim2.fromScale(0.06, 0.85), UDim2.fromScale(0.88, 0.13), 13)
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.lookAt(Vector3.new(100, 215, 100), Vector3.new(0, 20, 0))

local helpText = "WASD — poruszanie  •  E — interakcja\nF — wejście do auta  •  Spacja — wyjście z auta\nNa kontrolerze użyj przycisków wskazanych przy interakcjach."
local page = make("Frame", "Details", menu, {
    BackgroundColor3 = dark, BorderSizePixel = 0, Visible = false, ZIndex = 4,
    Position = UDim2.fromScale(0.05, 0.29), Size = UDim2.fromScale(0.9, 0.7),
})
local details = text(page, "Text", "", UDim2.fromScale(0.02, 0.02), UDim2.fromScale(0.96, 0.55), 15)
local reducedMotion = false
local settings
local back = button(page, "Back", "Wróć", UDim2.fromScale(0.02, 0.78), UDim2.fromScale(0.96, 0.18), function()
    page.Visible = false
    focus(play)
end)
settings = button(page, "Motion", "Animacje menu: włączone", UDim2.fromScale(0.02, 0.59), UDim2.fromScale(0.96, 0.17), function()
    reducedMotion = not reducedMotion
    settings.Text = reducedMotion and "Animacje menu: wyłączone" or "Animacje menu: włączone"
end)

local creator = make("Frame", "Creator", backdrop, {
    Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromScale(0.95, 0.94), BackgroundColor3 = dark, BorderSizePixel = 0, Visible = false,
})
make("UISizeConstraint", "Size", creator, {MaxSize = Vector2.new(840, 620)})
make("UICorner", "Corner", creator, {CornerRadius = UDim.new(0, 12)})
text(creator, "Title", "KREATOR POSTACI", UDim2.fromScale(0.045, 0.015), UDim2.fromScale(0.65, 0.11), 20).TextColor3 = gold
local viewport = make("ViewportFrame", "Preview", creator, {
    Position = UDim2.fromScale(0.04, 0.15), Size = UDim2.fromScale(0.43, 0.58),
    BackgroundColor3 = Color3.fromRGB(28, 35, 44), BorderSizePixel = 0,
    Ambient = Color3.fromRGB(191, 199, 212), LightDirection = Vector3.new(-1, -1, -1),
})
local world = make("WorldModel", "Studio", viewport, {})
local previewCamera = make("Camera", "Camera", viewport, {})
viewport.CurrentCamera = previewCamera
local yaw, closeup = 0, false
local rig
local function updateCamera()
    local target = Vector3.new(0, closeup and 2.25 or 0, 0)
    local distance = closeup and 3.2 or 9
    previewCamera.CFrame = CFrame.lookAt(target + Vector3.new(math.sin(yaw) * distance, 0, -math.cos(yaw) * distance), target)
end
updateCamera()
local state = catalog.defaults()
local rows = {}
local previewRevision = 0
local function redraw()
    for key, row in pairs(rows) do row.Text = catalog[key][state[key]][1] end
    previewRevision += 1
    local revision = previewRevision
    task.delay(0.18, function()
        if revision ~= previewRevision or not creator.Visible then return end
        local description = catalog.description(state)
        local ok, model = pcall(Players.CreateHumanoidModelFromDescriptionAsync, Players, description, Enum.HumanoidRigType.R15)
        description:Destroy()
        if not ok then
            warn("[CharacterEntry] Preview failed", model)
            return
        end
        if revision ~= previewRevision or not creator.Visible then model:Destroy(); return end
        if rig then rig:Destroy() end
        rig = model
        rig:PivotTo(CFrame.new())
        rig.Parent = world
    end)
end

local labels = {"Odcień skóry", "Sylwetka", "Wzrost", "Kolory stroju", "Fryzura", "Twarz", "Bluza"}
local choices = make("ScrollingFrame", "Choices", creator, {
    Position = UDim2.fromScale(0.51, 0.14), Size = UDim2.fromScale(0.45, 0.51),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, #labels * 62), ScrollingDirection = Enum.ScrollingDirection.Y,
})
for index, key in ipairs(catalog.starterFields) do
    local y = (index - 1) * 62
    text(choices, key .. "Label", labels[index], UDim2.fromOffset(0, y), UDim2.new(1, -8, 0, 17), 13).TextColor3 = muted
    rows[key] = button(choices, key, "", UDim2.fromOffset(0, y + 17), UDim2.new(1, -8, 0, 42), function()
        local nextIndex = state[key] % #catalog[key] + 1
        if key == "tops" and not catalog.owns({}, key, nextIndex) then nextIndex = 1 end
        state[key] = nextIndex
        redraw()
    end)
end
button(creator, "Rotate", "Obróć", UDim2.fromScale(0.04, 0.74), UDim2.fromScale(0.205, 0.095), function()
    yaw += math.pi / 4
    updateCamera()
end)
button(creator, "Zoom", "Zbliż / oddal", UDim2.fromScale(0.26, 0.74), UDim2.fromScale(0.21, 0.095), function()
    closeup = not closeup
    updateCamera()
end)
local name = make("TextBox", "CharacterName", creator, {
    Position = UDim2.fromScale(0.51, 0.66), Size = UDim2.fromScale(0.45, 0.08),
    Text = "", PlaceholderText = "Imię (opcjonalne)", TextSize = 14, TextColor3 = white,
    PlaceholderColor3 = muted, BackgroundColor3 = surface, Font = Enum.Font.Gotham,
    ClearTextOnFocus = false, BorderSizePixel = 0,
})
local creatorStatus = text(creator, "Status", "", UDim2.fromScale(0.51, 0.75), UDim2.fromScale(0.45, 0.09), 13)
local busy = false
local guide = make("ScreenGui", "CityHeistGuide", parent, {ResetOnSpawn = false, Enabled = false, DisplayOrder = 22})
local card = make("Frame", "Card", guide, {
    Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromScale(0.89, 0.66), BackgroundColor3 = dark, BorderSizePixel = 0,
})
make("UISizeConstraint", "Size", card, {MaxSize = Vector2.new(510, 325)})
make("UICorner", "Corner", card, {CornerRadius = UDim.new(0, 12)})
text(card, "Title", "Pierwsze kroki", UDim2.fromScale(0.06, 0.04), UDim2.fromScale(0.88, 0.17), 23).TextColor3 = gold
text(card, "Guide", helpText .. "\n\nOdbierz zlecenie kuriera obok startu. Po trzech dostawach kupisz pierwsze auto w City Heist Motors. M otwiera mapę. Napad na bank uruchamia pościg.", UDim2.fromScale(0.06, 0.22), UDim2.fromScale(0.88, 0.54), 14)
button(card, "Dismiss", "Zamknij", UDim2.fromScale(0.06, 0.8), UDim2.fromScale(0.88, 0.15), function()
    guide.Enabled = false
end, true)

local function enter(action)
    if busy then return end
    busy = true
    local status = action == "create" and creatorStatus or menuStatus
    status.Text = "Przygotowywanie postaci…"
    local ok, accepted, message = pcall(request.InvokeServer, request, action, state, name.Text)
    busy = false
    if not ok or not accepted then
        status.Text = message or "Brak odpowiedzi serwera. Spróbuj ponownie."
        return
    end
    if not reducedMotion then
        local animation = TweenService:Create(backdrop, TweenInfo.new(0.24), {GroupTransparency = 1})
        animation:Play()
        animation.Completed:Wait()
    end
    camera.CameraType = Enum.CameraType.Custom
    local character = player.Character
    if character then camera.CameraSubject = character:FindFirstChildOfClass("Humanoid") end
    GuiService.SelectedObject = nil
    screen:Destroy()
    if action == "create" then guide.Enabled = true end
    Input.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.H then guide.Enabled = not guide.Enabled end
    end)
end

button(creator, "Back", "Wróć", UDim2.fromScale(0.75, 0.025), UDim2.fromScale(0.21, 0.09), function()
    if busy then return end
    creator.Visible = false
    menu.Visible = true
    focus(play)
end)
button(creator, "Random", "Losuj", UDim2.fromScale(0.04, 0.87), UDim2.fromScale(0.21, 0.10), function()
    for _, key in ipairs(catalog.starterFields) do
        local limit = key == "tops" and 2 or #catalog[key]
        state[key] = math.random(1, limit)
    end
    redraw()
end)
button(creator, "Reset", "Resetuj", UDim2.fromScale(0.26, 0.87), UDim2.fromScale(0.21, 0.10), function()
    state = catalog.defaults()
    name.Text = ""
    redraw()
end)
button(creator, "Confirm", "Wejdź do miasta", UDim2.fromScale(0.51, 0.87), UDim2.fromScale(0.45, 0.1), function()
    enter("create")
end, true)

play = button(menu, "Play", "GRAJ", UDim2.fromScale(0.06, 0.31), UDim2.fromScale(0.88, 0.115), function()
    if player:GetAttribute("CityHeistDataReady") ~= true then
        menuStatus.Text = "Profil jest wczytywany. Jeśli komunikat nie znika, dołącz ponownie."
        return
    end
    if player:GetAttribute("CityHeistCharacter") then
        enter("continue")
    else
        menu.Visible = false
        creator.Visible = true
        redraw()
        focus(rows.skins)
    end
end, true)
local function syncProfile()
    play.Text = player:GetAttribute("CityHeistCharacter") and "KONTYNUUJ" or "GRAJ"
end
player:GetAttributeChangedSignal("CityHeistCharacter"):Connect(syncProfile)
syncProfile()
local function openDetails(value, showSettings)
    details.Text = value
    settings.Visible = showSettings
    page.Visible = true
    focus(back)
end
button(menu, "Settings", "USTAWIENIA", UDim2.fromScale(0.06, 0.45), UDim2.fromScale(0.88, 0.11), function()
    openDetails("Dostosuj przejścia menu do swoich preferencji.", true)
end)
button(menu, "Controls", "STEROWANIE", UDim2.fromScale(0.06, 0.58), UDim2.fromScale(0.88, 0.11), function()
    openDetails(helpText .. "\nH — otwórz instrukcję w mieście.", false)
end)
button(menu, "Info", "INFORMACJE", UDim2.fromScale(0.06, 0.71), UDim2.fromScale(0.88, 0.11), function()
    openDetails("City Heist Drive Escape\nOtwarte miasto, samochody, napady i pościgi. Lokalna wersja deweloperska.", false)
end)
focus(play)
