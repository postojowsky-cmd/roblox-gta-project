local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local catalog = require(script.Parent.VehicleCatalog)

local remote = RS:WaitForChild("VehiclePurchaseEvent")
local locations = workspace:WaitForChild("CityBlockout"):WaitForChild("GameplayLocations")

local busy = {}
local lastRequest = {}
local function availableConfig(name)
    local config = catalog[name]
    local templates = ServerStorage:FindFirstChild("CityHeistVehicles")
    local model = config and templates and templates:FindFirstChild(config.Template)
    return model and model:IsA("Model") and config or nil
end
for _, location in locations:GetChildren() do
    if not location.Name:match("^Dealership_%d+$") then continue end
    for _, model in location:GetDescendants() do
        if model:IsA("Model") and model:GetAttribute("VehicleName") then
            local config = availableConfig(model:GetAttribute("VehicleName"))
            model:SetAttribute("CityHeistReadyForSale", config ~= nil)
            if config then model:SetAttribute("VehiclePrice", config.Price) end
        end
    end
end

local function garageFor(player)
    local garage = player:FindFirstChild("OwnedVehicles")
    if not garage then
        garage = Instance.new("Folder")
        garage.Name = "OwnedVehicles"
        garage.Parent = player
    end
    return garage
end

Players.PlayerAdded:Connect(garageFor)

for _, player in ipairs(Players:GetPlayers()) do
    garageFor(player)
end

Players.PlayerRemoving:Connect(function(player)
    busy[player] = nil
    lastRequest[player] = nil
end)

local function respond(player, success, message)
    remote:FireClient(player, success, message)
end

local function getOffer(prompt)
    if typeof(prompt) ~= "Instance"
        or not prompt:IsA("ProximityPrompt")
        or prompt.Name ~= "VehicleInfoPrompt"
    then
        return nil
    end

    for _, dealerName in ipairs({"Dealership_1", "Dealership_2"}) do
        local dealer = locations:FindFirstChild(dealerName)
        if dealer and prompt:IsDescendantOf(dealer) then
            local obj = prompt.Parent
            while obj and obj ~= dealer do
                if obj:IsA("Model")
                    and typeof(obj:GetAttribute("VehicleName")) == "string"
                    and typeof(obj:GetAttribute("VehiclePrice")) == "number"
                then
                    return obj
                end
                obj = obj.Parent
            end
        end
    end

    return nil
end

remote.OnServerEvent:Connect(function(player, prompt)
    local now = os.clock()
    if busy[player] or now - (lastRequest[player] or -math.huge) < 0.6 then return end
    lastRequest[player] = now
    if player:GetAttribute("CityHeistDataReady") ~= true or player:GetAttribute("InPrison") then return end
    busy[player] = true

    local ok, err = pcall(function()
        local vehicle = getOffer(prompt)

        if not vehicle or not prompt.Enabled then
            respond(player, false, "Oferta jest niedostepna.")
            return
        end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local promptPart = prompt.Parent

        if not root or not humanoid or humanoid.Health <= 0 or not promptPart:IsA("BasePart") then
            respond(player, false, "Podejdz do pojazdu.")
            return
        end

        if (root.Position - promptPart.Position).Magnitude
            > prompt.MaxActivationDistance + 4
        then
            respond(player, false, "Jestes za daleko od samochodu.")
            return
        end

        local name = vehicle:GetAttribute("VehicleName")
        local config = availableConfig(name)
        if not config then
            respond(player, false, "Ten model pojawi się w sprzedaży po testach drogowych.")
            return
        end
        local price = config.Price

        if typeof(name) ~= "string"
            or #name < 1
            or #name > 100
            or typeof(price) ~= "number"
            or price ~= price
            or price == math.huge
            or price <= 0
            or price % 1 ~= 0
        then
            respond(player, false, "Nieprawidlowa oferta.")
            return
        end

        local stats = player:FindFirstChild("leaderstats")
        local money = stats and stats:FindFirstChild("Money")

        if not money or not money:IsA("IntValue") then
            respond(player, false, "Brak salda Money.")
            return
        end

        local garage = garageFor(player)

        if garage:FindFirstChild(name) then
            respond(player, false, "Masz juz ten samochod!")
            return
        end

        if money.Value < price then
            respond(player, false, "Za malo Money! Cena: $" .. price)
            return
        end

        money.Value -= price

        local owned = Instance.new("StringValue")
        owned.Name = name
        owned.Value = name
        owned:SetAttribute("PurchasePrice", price)
        owned.Parent = garage

        print("[ZAKUP]", player.Name, name, price)
        respond(player, true, "Kupiono " .. name .. "! Dodano do garazu.")
    end)

    busy[player] = nil

    if not ok then
        warn("[ZAKUP ERROR]", err)
        respond(player, false, "Blad serwera podczas zakupu.")
    end
end)

print("[CITY HEIST] Serwer zakupow aktywny!")
