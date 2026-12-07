local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local positions = {
    Vector3.new(100, 1.8, 111),
    Vector3.new(155, 1.8, 125),
    Vector3.new(125, 1.8, 76),
    Vector3.new(100, 1.8, 89),
}
local points = Instance.new("Folder")
points.Name = "CityHeistDelivery"
local registry = Instance.new("Folder")
registry.Name = "CityHeistDeliveryRoute"
local sessions = {}
local completed = {}

local function allowed(player, position)
    if not player:GetAttribute("CityHeistDataReady") or player:GetAttribute("InPrison")
        or (player:GetAttribute("WantedLevel") or 0) > 0 then return false end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    return root and humanoid and humanoid.Health > 0 and (root.Position - position).Magnitude <= 12
end

for index, position in ipairs(positions) do
    registry:SetAttribute("Point" .. index, position)
    local post = Instance.new("Part")
    post.Name = "DeliveryPoint" .. index
    post.Position = position
    post.Size = Vector3.one
    post.Anchored = true
    post.Transparency = 1
    post.CanCollide = false
    post.CanQuery = false
    post.CanTouch = false
    post.Parent = points
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "CourierPrompt"
    prompt.ActionText = index == 1 and "Odbierz zlecenie" or "Dostarcz przesyłkę"
    prompt.ObjectText = index == 1 and "Kurier Downtown" or "Kurier · punkt " .. (index - 1)
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 9
    prompt.Parent = post
    prompt.Triggered:Connect(function(player)
        if not allowed(player, position) then return end
        if index == 1 then
            if sessions[player] or os.clock() - (completed[player] or -math.huge) < 120 then return end
            sessions[player] = {point = 2, character = player.Character}
            player:SetAttribute("DeliveryPoint", 2)
            player:SetAttribute("DeliveryNotice", "Zlecenie przyjęte. Dostarcz trzy przesyłki.")
            return
        end
        local session = sessions[player]
        if not session or session.point ~= index or session.character ~= player.Character then return end
        if index < #positions then
            session.point += 1
            player:SetAttribute("DeliveryPoint", session.point)
            player:SetAttribute("DeliveryNotice", string.format("Dostarczono %d z 3 przesyłek.", index - 1))
            return
        end
        local stats = player:FindFirstChild("leaderstats")
        local money = stats and stats:FindFirstChild("Money")
        if not money or not money:IsA("IntValue") then return end
        sessions[player] = nil
        completed[player] = os.clock()
        local reward = player:GetAttribute("StarterDeliveryDone") and 1800 or 40000
        player:SetAttribute("StarterDeliveryDone", true)
        money.Value += reward
        player:SetAttribute("DeliveryPoint", nil)
        player:SetAttribute("DeliveryNotice", "Ukończono zlecenie · +" .. reward .. " $")
    end)
end

local function setup(player)
    player.CharacterRemoving:Connect(function()
        sessions[player] = nil
        player:SetAttribute("DeliveryPoint", nil)
    end)
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(player)
    sessions[player] = nil
    completed[player] = nil
end)
for _, player in Players:GetPlayers() do setup(player) end
points.Parent = workspace
registry.Parent = RS
