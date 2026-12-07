local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local catalog = require(script.Parent.MarketCatalog)
local inventory = require(script.Parent.InventoryState)

local api = Instance.new("Folder")
api.Name = "CityMarket"
script.Parent.MarketCatalog:Clone().Parent = api
script.Parent.InventoryState:Clone().Parent = api
local action = Instance.new("RemoteFunction", api)
action.Name = "Action"
local show = Instance.new("RemoteEvent", api)
show.Name = "Show"
api.Parent = RS

local market = Instance.new("Folder", workspace)
market.Name = "CityMarketNPC"
market:SetAttribute("Enabled", catalog.enabled)
local contacts = {}
local sessions, rate, buyerCooldown = {}, {}, {}
local rng = Random.new()

local function characterAt(player, position, radius)
    if player:GetAttribute("CityHeistDataReady") ~= true or player:GetAttribute("InPrison")
        or (player:GetAttribute("WantedLevel") or 0) > 0 then return false end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    return root and humanoid and humanoid.Health > 0 and not humanoid.SeatPart
        and (root.Position - position).Magnitude <= radius
end

local function createNpc(role, point)
    local description = Instance.new("HumanoidDescription")
    local supplier = role == "Supplier"
    local skin = supplier and Color3.fromRGB(167, 112, 78) or Color3.fromRGB(215, 166, 120)
    local top = supplier and Color3.fromRGB(49, 51, 65) or Color3.fromRGB(49, 84, 98)
    description.HeadColor = skin
    description.LeftArmColor = skin
    description.RightArmColor = skin
    description.TorsoColor = top
    description.LeftLegColor = Color3.fromRGB(42, 45, 50)
    description.RightLegColor = description.LeftLegColor
    local ok, model = pcall(Players.CreateHumanoidModelFromDescriptionAsync, Players, description, Enum.HumanoidRigType.R15)
    description:Destroy()
    if not ok then
        warn("[CityMarket] Contact spawn failed", model)
        return nil
    end
    model.Name = role
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then model:Destroy(); return nil end
    humanoid.DisplayName = supplier and "Dostawca modułów" or "Kolekcjoner"
    humanoid.WalkSpeed = 7
    model:PivotTo(CFrame.new(point + Vector3.new(0, 3.2, 0)))
    root.Anchored = supplier
    model.Parent = market
    if not supplier and root:CanSetNetworkOwnership() then root:SetNetworkOwner(nil) end
    local prompt = Instance.new("ProximityPrompt", root)
    prompt.ActionText = supplier and "Zobacz ofertę" or "Porozmawiaj"
    prompt.ObjectText = humanoid.DisplayName
    prompt.MaxActivationDistance = 9
    prompt.RequiresLineOfSight = false
    local contact = {model = model, humanoid = humanoid, root = root, target = 2, pauseUntil = 0}
    prompt.Triggered:Connect(function(player)
        if not characterAt(player, root.Position, 11) then return end
        sessions[player] = {contact = contact, role = role, untilTime = os.clock() + 30}
        contact.pauseUntil = os.clock() + 8
        if not supplier then humanoid:MoveTo(root.Position) end
        show:FireClient(player, role)
    end)
    return contact
end

action.OnServerInvoke = function(player, itemId)
    if typeof(itemId) ~= "string" or #itemId > 24 then return false, "Wybierz towar z katalogu." end
    local item = catalog.goods[itemId]
    if not item then return false, "Towar jest niedostępny." end
    local now = os.clock()
    if now - (rate[player] or -math.huge) < 0.6 then return false, "Poczekaj chwilę." end
    rate[player] = now
    local session = sessions[player]
    if not session or now > session.untilTime or session.contact ~= contacts[session.role]
        or not characterAt(player, session.contact.root.Position, 11) then
        return false, "Zbliż się do rozmówcy poza pościgiem i rozpocznij rozmowę."
    end
    local stats = player:FindFirstChild("leaderstats")
    local money = stats and stats:FindFirstChild("Money")
    if not money or not money:IsA("IntValue") then return false, "Saldo jest niedostępne." end
    local profile = inventory.decode(player:GetAttribute(inventory.attribute))
    local quantity = profile.items[itemId] or 0
    if session.role == "Supplier" then
        if profile.reputation < item.reputation then return false, "Ten towar wymaga wyższej reputacji." end
        if quantity >= item.maximum or inventory.count(profile) >= catalog.capacity then return false, "Brak miejsca." end
        if money.Value < item.cost then return false, "Brak środków." end
        profile.items[itemId] = quantity + 1
        local encoded = inventory.encode(profile)
        money.Value -= item.cost
        player:SetAttribute(inventory.attribute, encoded)
        return true, "Kupiono 1 szt. · −" .. item.cost .. " $"
    end
    if quantity < 1 then return false, "Brak tego przedmiotu w ekwipunku." end
    if now < (buyerCooldown[player] or 0) or now < (session.contact.nextOfferAt or 0) then
        return false, "Kolekcjoner odpoczywa. Wróć później."
    end
    sessions[player] = nil
    buyerCooldown[player] = now + catalog.buyerCooldown
    session.contact.nextOfferAt = now + 8
    local outcome = rng:NextNumber()
    if outcome < catalog.reportChance then
        player:SetAttribute("CityMarketAlert", (player:GetAttribute("CityMarketAlert") or 0) + 1)
        return false, "Kolekcjoner zgłosił wymianę. Wanted wzrósł, towar został w ekwipunku."
    elseif outcome < catalog.reportChance + catalog.declineChance then
        return false, "Kolekcjoner odrzucił ofertę. Towar został w ekwipunku."
    end
    profile.items[itemId] = quantity > 1 and quantity - 1 or nil
    profile.reputation = math.min(profile.reputation + 1, 1000000)
    profile.sales = math.min(profile.sales + 1, 1000000)
    local encoded = inventory.encode(profile)
    money.Value += item.value
    player:SetAttribute(inventory.attribute, encoded)
    return true, "Sprzedano 1 szt. · +" .. item.value .. " $ · +1 reputacji"
end

local function watchArrest(player)
    player:GetAttributeChangedSignal("InPrison"):Connect(function()
        if not player:GetAttribute("InPrison") then return end
        sessions[player] = nil
        local profile = inventory.decode(player:GetAttribute(inventory.attribute))
        local count = inventory.count(profile)
        if count == 0 then return end
        table.clear(profile.items)
        player:SetAttribute(inventory.attribute, inventory.encode(profile))
        show:FireClient(player, "Seized", count)
    end)
end
Players.PlayerAdded:Connect(watchArrest)
for _, player in Players:GetPlayers() do watchArrest(player) end
Players.PlayerRemoving:Connect(function(player)
    sessions[player], rate[player], buyerCooldown[player] = nil, nil, nil
end)

while true do
    local nearby = false
    for _, player in Players:GetPlayers() do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if market:GetAttribute("Enabled") and root and (root.Position - catalog.supplier).Magnitude <= catalog.activationRadius then
            nearby = true
            break
        end
    end
    if nearby then
        contacts.Supplier = contacts.Supplier or createNpc("Supplier", catalog.supplier)
        contacts.Buyer = contacts.Buyer or createNpc("Buyer", catalog.buyerRoute[1])
        local buyer = contacts.Buyer
        if buyer and os.clock() >= buyer.pauseUntil then
            local point = catalog.buyerRoute[buyer.target]
            local root = buyer.root
            local flat = Vector3.new(root.Position.X, point.Y, root.Position.Z)
            if (flat - point).Magnitude < 2 then
                buyer.target = 3 - buyer.target
                buyer.pauseUntil = os.clock() + 2
            else
                buyer.humanoid:MoveTo(point)
            end
        end
    else
        for _, contact in pairs(contacts) do contact.model:Destroy() end
        table.clear(contacts)
        table.clear(sessions)
    end
    task.wait(2)
end
