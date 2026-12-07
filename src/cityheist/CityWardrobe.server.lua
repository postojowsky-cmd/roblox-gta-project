local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local catalog = require(script.Parent.CharacterCatalog)

local stations = {
    Shop = {Vector3.new(-80, 2.8, 66), "CITY THREADS", "Otwórz sklep"},
    Wardrobe = {Vector3.new(124, 2.8, 113), "GARDEROBA", "Otwórz garderobę"},
}
local points = Instance.new("Folder")
points.Name = "CityWardrobePoints"
for key, data in pairs(stations) do
    local anchor = Instance.new("Part")
    anchor.Name = key
    anchor.Position = data[1]
    anchor.Size = Vector3.one
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.CanTouch = false
    anchor.CanQuery = false
    anchor.Transparency = 1
    anchor.Parent = points
    local sign = Instance.new("BillboardGui")
    sign.Name = "Sign"
    sign.StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0)
    sign.MaxDistance = 70
    sign.Size = UDim2.fromOffset(155, 34)
    sign.Parent = anchor
    local label = Instance.new("TextLabel")
    label.Text = data[2]
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(19, 24, 31)
    label.TextColor3 = Color3.fromRGB(255, 197, 90)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 15
    label.Parent = sign
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "WardrobePrompt"
    prompt.ActionText = data[3]
    prompt.ObjectText = data[2]
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = anchor
end
points.Parent = workspace

local function read(player, attribute)
    local value = player:GetAttribute(attribute)
    if typeof(value) ~= "string" then return {} end
    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, value)
    return ok and typeof(decoded) == "table" and decoded or {}
end
local function write(player, attribute, value)
    player:SetAttribute(attribute, HttpService:JSONEncode(value))
end

local function canUse(player, station)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not station or not root or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart then return nil end
    if not player:GetAttribute("CityHeistDataReady") or player:GetAttribute("InPrison")
        or (player:GetAttribute("WantedLevel") or 0) > 0 then return nil end
    if (station[1] - root.Position).Magnitude > 13 then return nil end
    return humanoid
end

local function complete(player, station, humanoid, action, field, index)
    local profile = catalog.restore(read(player, "CityHeistCharacter"))
    if not player:GetAttribute("CityHeistCharacter") or not profile then return false, "Najpierw utwórz postać." end
    local owned = read(player, "CityWardrobeOwned")
    local slots = read(player, "CityWardrobeSlots")
    if action == "save" or action == "load" then
        if station ~= stations.Wardrobe or index < 1 or index > 3 then return false, "Wybierz zapis 1–3 w garderobie." end
        if action == "save" then
            slots[tostring(index)] = {styles = profile.styles, tops = profile.tops, pants = profile.pants}
            write(player, "CityWardrobeSlots", slots)
            return true, "Zapisano zestaw " .. index .. "."
        end
        local saved = slots[tostring(index)]
        if typeof(saved) ~= "table" or not catalog.owns(owned, "tops", saved.tops)
            or not catalog.owns(owned, "pants", saved.pants) or not catalog.styles[saved.styles] then
            return false, "W tym miejscu nie ma zapisanego zestawu."
        end
        profile.styles, profile.tops, profile.pants = saved.styles, saved.tops, saved.pants
    elseif action == "preset" then
        local preset = catalog.presets[index]
        if not preset then return false, "Wybierz gotowy zestaw." end
        if not catalog.owns(owned, "tops", preset.tops) or not catalog.owns(owned, "pants", preset.pants) then
            return false, "Do tego zestawu potrzebujesz brakujących ubrań."
        end
        profile.styles, profile.tops, profile.pants = preset.styles, preset.tops, preset.pants
    elseif action == "buy" or action == "wear" then
        if (field ~= "tops" and field ~= "pants") or not catalog[field][index] then return false, "Wybierz ubranie z katalogu." end
        local hasItem = catalog.owns(owned, field, index)
        if action == "buy" then
            if station ~= stations.Shop then return false, "Zakup jest możliwy przy terminalu sklepu." end
            if hasItem then return false, "Masz już ten element." end
            local stats = player:FindFirstChild("leaderstats")
            local money = stats and stats:FindFirstChild("Money")
            local price = catalog[field][index][3]
            if not money or not money:IsA("IntValue") or money.Value < price then return false, "Brak środków." end
            owned[field .. index] = true
            money.Value -= price
            write(player, "CityWardrobeOwned", owned)
            return true, "Kupiono " .. catalog[field][index][1] .. "."
        end
        if not hasItem then return false, "Najpierw kup ten element." end
        profile[field] = index
    else
        return false, "Nieznana czynność."
    end
    local description = catalog.description(profile)
    local ok = pcall(humanoid.ApplyDescriptionResetAsync, humanoid, description)
    description:Destroy()
    if not ok or not humanoid.Parent or humanoid.Parent ~= player.Character then
        return false, "Nie można teraz zmienić wyglądu."
    end
    humanoid.DisplayName = profile.name or player.DisplayName
    write(player, "CityHeistCharacter", profile)
    return true, "Założono wybrany zestaw."
end

local request = Instance.new("RemoteFunction")
request.Name = "CityWardrobeAction"
local lastAttempt, busy = {}, {}
request.OnServerInvoke = function(player, station, action, field, index)
    if typeof(station) ~= "string" or typeof(action) ~= "string" or typeof(field) ~= "string"
        or typeof(index) ~= "number" or index % 1 ~= 0 then return false, "Nieprawidłowy wybór." end
    local now = os.clock()
    if busy[player] or now - (lastAttempt[player] or -math.huge) < 0.4 then return false, "Poczekaj chwilę." end
    lastAttempt[player] = now
    local terminal = stations[station]
    local humanoid = canUse(player, terminal)
    if not humanoid then return false, "Podejdź do terminala. Zmiana stroju jest dostępna poza pościgiem i więzieniem." end
    busy[player] = true
    local ok, success, message = pcall(complete, player, terminal, humanoid, action, field, index)
    busy[player] = nil
    if ok then return success, message end
    warn("[CityWardrobe]", player.UserId, success)
    return false, "Nie udało się wykonać operacji."
end
request.Parent = RS
Players.PlayerRemoving:Connect(function(player)
    busy[player] = nil
    lastAttempt[player] = nil
end)
