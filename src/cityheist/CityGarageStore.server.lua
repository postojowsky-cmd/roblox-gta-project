local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remote = ReplicatedStorage:FindFirstChild("CityHeistGarageStoreRequest")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "CityHeistGarageStoreRequest"
    remote.Parent = ReplicatedStorage
end
local active = Workspace:WaitForChild("CityHeistGarageSpawned")
local lastRequest = {}
local Garage = require(script.Parent:WaitForChild("GarageAccess"))

remote.OnServerEvent:Connect(function(player, garageId)
    local now = os.clock()
    if lastRequest[player] and now - lastRequest[player] < 0.4 then return end
    lastRequest[player] = now
    local function respond(ok, message)
        remote:FireClient(player, ok, message, garageId)
    end
    local garage = Garage.nearPlayer(player, garageId)
    if not garage then
        respond(false, "Podejdź do terminala garażu.")
        return
    end
    local car = active:FindFirstChild("Vehicle_" .. player.UserId)
    if not car or not car:IsA("Model") or car:GetAttribute("OwnerUserId") ~= player.UserId then
        respond(false, "Nie masz aktywnego samochodu.")
        return
    end
    local owned = player:FindFirstChild("OwnedVehicles")
    local vehicleName = car:GetAttribute("VehicleName")
    local entry = typeof(vehicleName) == "string" and owned and owned:FindFirstChild(vehicleName)
    if not entry or not entry:IsA("StringValue") then
        respond(false, "Nie posiadasz tego samochodu.")
        return
    end
    local position = car:GetPivot().Position
    local parked = false
    for _, slot in ipairs(Garage.slots(garage)) do
        if (slot.Position - position).Magnitude <= 24 then
            parked = true
            break
        end
    end
    if not parked then
        respond(false, "Zaparkuj samochód na placu tego garażu.")
        return
    end
    for _, inst in ipairs(car:GetDescendants()) do
        if (inst:IsA("Seat") or inst:IsA("VehicleSeat")) and inst.Occupant then
            respond(false, "Najpierw wszyscy muszą wysiąść.")
            return
        end
    end
    car:Destroy()
    respond(true, "Samochód schowany do garażu.")
    print("[CityGarageStore]", player.Name, garage.Name)
end)
Players.PlayerRemoving:Connect(function(player)
    lastRequest[player] = nil
end)
