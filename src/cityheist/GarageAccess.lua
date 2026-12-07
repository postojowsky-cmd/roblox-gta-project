local Garage = {}

function Garage.nearPlayer(player, garageId)
    if typeof(garageId) ~= "string" then return nil end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return nil end

    local city = workspace:FindFirstChild("CityBlockout")
    local garages = city and city:FindFirstChild("CityGarages")
    local garage = garages and garages:FindFirstChild(garageId)
    local terminal = garage and garage:FindFirstChild("GarageTerminal", true)
    local prompt = terminal and terminal:FindFirstChild("OpenGaragePrompt")
    if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled
        and terminal:IsA("BasePart")
        and (terminal.Position - root.Position).Magnitude <= prompt.MaxActivationDistance + 3 then
        return garage, terminal
    end
    return nil
end

function Garage.slots(garage)
    local slots = {}
    for _, part in ipairs(garage:GetDescendants()) do
        if part:IsA("BasePart") and part.Name:match("^VehicleSpawn_%d+$") then
            table.insert(slots, part)
        end
    end
    table.sort(slots, function(a, b) return a.Name < b.Name end)
    return slots
end

return Garage
