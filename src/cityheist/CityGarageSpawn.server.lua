-- City Heist: bezpieczne wyciaganie zakupionego Saaba z garazu.
-- Uruchamiane przez Rojo w ServerScriptService.CityHeistRojo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local Placement = require(script.Parent:WaitForChild("GroundPlacement"))

local EVENT_NAME = "CityHeistGarageSpawnRequest"
local catalog = require(script.Parent.VehicleCatalog)
local Garage = require(script.Parent:WaitForChild("GarageAccess"))
local COOLDOWN = 0.4

local event = ReplicatedStorage:FindFirstChild(EVENT_NAME)
if not event then
    event = Instance.new("RemoteEvent")
    event.Name = EVENT_NAME
    event.Parent = ReplicatedStorage
end

local active = Workspace:FindFirstChild("CityHeistGarageSpawned")
if not active then
    active = Instance.new("Folder")
    active.Name = "CityHeistGarageSpawned"
    active.Parent = Workspace
end

local cooldowns = {}
local function availability(garage)
    local chosen
    local free, total = 0, 0
    local overlap = OverlapParams.new()
    overlap.RespectCanCollide = true
    overlap.FilterDescendantsInstances = {garage}
    local deployed = active:GetChildren()
    for _, slot in ipairs(Garage.slots(garage)) do
        total += 1
        local blocked = false
        for _, vehicle in ipairs(deployed) do
            local offset = slot.CFrame:PointToObjectSpace(vehicle:GetPivot().Position)
            if math.abs(offset.X) < 5 and math.abs(offset.Z) < 8 and math.abs(offset.Y) < 8 then
                blocked = true
                break
            end
        end
        if not blocked then
            local volume = slot.CFrame + Vector3.new(0, 3.5, 0)
            blocked = #Workspace:GetPartBoundsInBox(volume, Vector3.new(8, 5, 14), overlap) > 0
        end
        if not blocked then
            free += 1
            if not chosen or slot:GetAttribute("PreferredGarageSpawn") == true then
                chosen = slot
            end
        end
    end
    return chosen, free, total
end

event.OnServerEvent:Connect(function(player, vehicleName, garageId)
    local now = os.clock()
    if cooldowns[player] and now - cooldowns[player] < COOLDOWN then return end
    cooldowns[player] = now

    local garage = Garage.nearPlayer(player, garageId)
    if not garage then
        event:FireClient(player, false, "Podejdź do terminala garażu.", garageId)
        return
    end
    local slot, free, total = availability(garage)
    local function respond(ok, message)
        local car = active:FindFirstChild("Vehicle_" .. player.UserId)
        event:FireClient(player, ok, message, garageId, free, total, car and car:GetAttribute("VehicleName"))
    end
    if vehicleName == nil then
        respond(true)
        return
    end
    local owned = player:FindFirstChild("OwnedVehicles")
    local entry = typeof(vehicleName) == "string" and owned and owned:FindFirstChild(vehicleName)
    if not entry or not entry:IsA("StringValue") then
        respond(false, "Nie posiadasz tego samochodu.")
        return
    end
    local config = catalog[vehicleName]
    if not config then
        respond(false, "Ten model nie jest jeszcze dostępny do jazdy.")
        return
    end
    if active:FindFirstChild("Vehicle_" .. player.UserId) then
        respond(false, "Masz już samochód poza garażem. Najpierw go schowaj.")
        return
    end
    if not slot then
        respond(false, "Wszystkie miejsca parkingowe są zajęte.")
        return
    end
    local sourceFolder = ServerStorage:FindFirstChild("CityHeistVehicles")
    local source = sourceFolder and sourceFolder:FindFirstChild(config.Template)
    if not source or not source:IsA("Model") then
        respond(false, "Model samochodu jest niedostępny.")
        return
    end

    local car = source:Clone()
    car.Name = "Vehicle_" .. player.UserId
    car:SetAttribute("OwnerUserId", player.UserId)
    car:SetAttribute("VehicleName", vehicleName)
    local chassis = car:FindFirstChild("Chassis")
    local drive = chassis and chassis:FindFirstChild("DriveVelocity")
    if drive and drive:IsA("LinearVelocity") then
        -- Gravity must bring the car back down after crossing a raised road edge.
        local force = drive.MaxForce
        drive.MaxAxesForce = Vector3.new(force, 0, force)
        drive.ForceLimitMode = Enum.ForceLimitMode.PerAxis
    end
    local ok, err = pcall(function()
        local pivot = car:GetPivot()
        local forward = slot.CFrame.LookVector
        local heading = Vector3.new(forward.X, 0, forward.Z)
        if heading.Magnitude > 0 then
            car:PivotTo(CFrame.lookAlong(pivot.Position, heading))
        end
        -- Slot ma srodek ~0.65 nad podlozem; umieszczamy podstawe
        -- PhysicsSupport nieco nad gorna powierzchnia slotu.
        local top = slot.Position.Y + slot.Size.Y / 2
        Placement.place(car, Vector3.new(slot.Position.X, top, slot.Position.Z), config.GroundClearance)
    end)
    if not ok then
        car:Destroy()
        warn("[CityGarageSpawn] " .. tostring(err))
        respond(false, "Nie udało się ustawić pojazdu.")
        return
    end
    local seat = car:FindFirstChild("DriverSeat")
    if seat and seat:IsA("VehicleSeat") then
        local enter = Instance.new("ProximityPrompt")
        enter.Name = "EnterGarageVehicle"
        enter.ActionText = "Wsiądź"
        enter.ObjectText = vehicleName
        enter.MaxActivationDistance = 9
        enter.RequiresLineOfSight = false
        enter.KeyboardKeyCode = Enum.KeyCode.F
        enter.GamepadKeyCode = Enum.KeyCode.ButtonY
        enter.Parent = seat
        enter.Triggered:Connect(function(driver)
            local character = driver.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if driver == player and root and humanoid and humanoid.Health > 0
                and not humanoid.SeatPart and not seat.Occupant
                and (root.Position - seat.Position).Magnitude <= enter.MaxActivationDistance + 2 then
                seat:Sit(humanoid)
            end
        end)
        seat:GetPropertyChangedSignal("Occupant"):Connect(function()
            enter.Enabled = seat.Occupant == nil
        end)
    end
    car.Parent = active
    _, free, total = availability(garage)
    respond(true, "Samochód czeka na parkingu.")
    print("[CityGarageSpawn]", player.Name, garage.Name, slot.Name)
end)

local function clearVehicle(player)
    local car = active:FindFirstChild("Vehicle_" .. player.UserId)
    if car then car:Destroy() end
end
local function watchRespawn(player)
    player.CharacterRemoving:Connect(function() clearVehicle(player) end)
end
Players.PlayerAdded:Connect(watchRespawn)
for _, player in Players:GetPlayers() do watchRespawn(player) end
Players.PlayerRemoving:Connect(function(player)
    cooldowns[player] = nil
    clearVehicle(player)
end)
print("[CityGarageSpawn] Kontroler Saaba gotowy")
