local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local HttpService = game:GetService("HttpService")
local catalog = require(script.Parent.CharacterCatalog)
local lease = require(script.Parent.ProfileLease)
local inventory = require(script.Parent.InventoryState)

if RunService:IsStudio() then
    local function prepare(player)
        player:SetAttribute("CityHeistDataReady", true)
    end
    Players.PlayerAdded:Connect(prepare)
    for _, player in Players:GetPlayers() do prepare(player) end
    return
end

local store = DataStoreService:GetDataStore("CityHeist_PlayerData_V1")

local sessions = {}
local AUTOSAVE_INTERVAL = 60
local LEASE_DURATION = 240

local function retry(operation)
    local success, result
    for attempt = 1, 3 do
        success, result = pcall(operation)
        if success then return true, result end
        if attempt < 3 then task.wait(attempt) end
    end
    return false, result
end

local function getKey(player)
    return "Player_" .. player.UserId
end

local function getObjects(player)
    local stats = player:WaitForChild("leaderstats", 15)
    local money = stats and stats:WaitForChild("Money", 15)
    local garage = player:WaitForChild("OwnedVehicles", 15)

    if not money or not garage then
        return nil, nil
    end

    return money, garage
end

local function serialize(player)
    local money, garage = getObjects(player)
    if not money then return nil end

    local vehicles = {}

    for _, vehicle in ipairs(garage:GetChildren()) do
        if vehicle:IsA("StringValue") then
            table.insert(vehicles, {
                Name = vehicle.Name,
                PurchasePrice = vehicle:GetAttribute("PurchasePrice") or 0
            })
        end
    end

    return {
        Version = 2,
        Character = player:GetAttribute("CityHeistCharacter"),
        StarterDeliveryDone = player:GetAttribute("StarterDeliveryDone") == true,
        WardrobeOwned = player:GetAttribute("CityWardrobeOwned"),
        WardrobeSlots = player:GetAttribute("CityWardrobeSlots"),
        MarketProfile = player:GetAttribute(inventory.attribute),
        Money = money.Value,
        Vehicles = vehicles
    }
end

local function savePlayer(player, release)
    local session = sessions[player]

    if not session or not session.Loaded then
        return false
    end

    if session.Closed or (session.Closing and not release) then
        return false
    end
    if release then
        session.Closing = true
        local deadline = os.clock() + 10
        while session.Saving and os.clock() < deadline do task.wait(0.1) end
    end
    if session.Saving or session.Closed then return false end

    session.Saving = true

    local data = serialize(player)

    if not data then
        session.Saving = false
        return false
    end

    local success, written = retry(function()
        return lease.save(store, getKey(player), session.Token, os.time, LEASE_DURATION, data, release)
    end)

    session.Saving = false
    if release and success and written then session.Closed = true end
    if success and not written and not release and player.Parent == Players then
        player:Kick("Sesja profilu wygasła. Dołącz ponownie, aby bezpiecznie wczytać zapis.")
    end

    if success and written then
        print("[DATASTORE] Zapisano:", player.Name,
            "Money:", data.Money,
            "Pojazdy:", #data.Vehicles)
    else
        warn("[DATASTORE] Zapis nie został zatwierdzony:", player.UserId, written)
    end

    return success and written ~= nil
end

local function loadPlayer(player)
    local session = {
        Loaded = false,
        Saving = false,
        Token = HttpService:GenerateGUID(false),
    }

    sessions[player] = session

    local money, garage = getObjects(player)

    if not money or not garage then
        warn("[DATASTORE] Brak obiektow:", player.Name)
        return
    end

    local success, data = retry(function()
        return lease.acquire(store, getKey(player), session.Token, os.time, LEASE_DURATION, function()
            return player.Parent == Players
        end)
    end)

    if not success or not data then
        warn("[DATASTORE] Nie udalo sie odczytac danych:", player.Name, data)
        return
    end

    if type(data) == "table" then
        if typeof(data.MarketProfile) == "string" then
            player:SetAttribute(inventory.attribute, inventory.encode(inventory.decode(data.MarketProfile)))
        end
        player:SetAttribute("StarterDeliveryDone", data.StarterDeliveryDone == true)
        if typeof(data.Character) == "string" and #data.Character <= 512 then
            local parsed, decoded = pcall(HttpService.JSONDecode, HttpService, data.Character)
            local profile = parsed and catalog.restore(decoded)
            if profile then
                player:SetAttribute("CityHeistCharacter", HttpService:JSONEncode(profile))
            end
        end
        for key, attribute in pairs({WardrobeOwned = "CityWardrobeOwned", WardrobeSlots = "CityWardrobeSlots"}) do
            if typeof(data[key]) == "string" and #data[key] <= 1024 then
                local ok, decoded = pcall(HttpService.JSONDecode, HttpService, data[key])
                if ok and typeof(decoded) == "table" then player:SetAttribute(attribute, data[key]) end
            end
        end
        if type(data.Money) == "number" then
            money.Value = math.max(0, math.floor(data.Money))
        end

        if type(data.Vehicles) == "table" then
            for _, vehicleData in ipairs(data.Vehicles) do
                if type(vehicleData) == "table"
                    and type(vehicleData.Name) == "string"
                    and not garage:FindFirstChild(vehicleData.Name) then

                    local owned = Instance.new("StringValue")
                    owned.Name = vehicleData.Name
                    owned.Value = vehicleData.Name
                    owned:SetAttribute(
                        "PurchasePrice",
                        tonumber(vehicleData.PurchasePrice) or 0
                    )
                    owned.Parent = garage
                end
            end
        end

        print("[DATASTORE] Wczytano:", player.Name,
            "Money:", money.Value,
            "Pojazdy:", #garage:GetChildren())
    else
        print("[DATASTORE] Nowy gracz:", player.Name)
    end

    session.Loaded = true
    player:SetAttribute("CityHeistDataReady", true)
    if player.Parent ~= Players then savePlayer(player, true) end
end

Players.PlayerAdded:Connect(loadPlayer)

Players.PlayerRemoving:Connect(function(player)
    savePlayer(player, true)
    sessions[player] = nil
end)

game:BindToClose(function()
    local pending = {}

    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(pending, player)
    end

    local remaining = #pending

    for _, player in ipairs(pending) do
        task.spawn(function()
            savePlayer(player, true)
            remaining -= 1
        end)
    end

    local started = os.clock()

    while remaining > 0 and os.clock() - started < 25 do
        task.wait(0.1)
    end
end)

task.spawn(function()
    while true do
        task.wait(AUTOSAVE_INTERVAL)

        for _, player in ipairs(Players:GetPlayers()) do
            task.spawn(savePlayer, player)
        end
    end
end)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(loadPlayer, player)
end

print("[CITY HEIST] DataStore V2 aktywny!")
