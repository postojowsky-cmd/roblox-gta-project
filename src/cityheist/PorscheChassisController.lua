local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local FORWARD_SPEED = 92
local REVERSE_SPEED = 22
local DRIVE_TORQUE = 6000
local BRAKE_TORQUE = 8500
local MAX_STEER = 24

local Controller = {}

function Controller.start(car)
    local seat = car.DriverSeat
    local wheels = {}
    for _, wheel in car.Wheels:GetChildren() do
        local pivot = wheel.Arm:FindFirstChild("SteeringPivot")
        local front = wheel.Name:sub(1, 1) == "F"
        wheels[#wheels + 1] = {
            radius = wheel.Size.Y / 2,
            front = front,
            steering = pivot,
            motor = wheel["#AV"],
            brake = wheel["#BV"],
        }
    end

    local function assignServerOwnership()
        local roots = {}
        for _, part in car:GetDescendants() do
            if not part:IsA("BasePart") then continue end
            local root = part.AssemblyRootPart
            if root and not roots[root] and root:CanSetNetworkOwnership() then
                root:SetNetworkOwner(nil)
                roots[root] = true
            end
        end
    end

    local function authorizedDriver()
        local occupant = seat.Occupant
        local player = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
        if player and player.UserId == car:GetAttribute("OwnerUserId") and occupant.Health > 0 then
            return player
        end
        if occupant then occupant.Sit = false end
        return nil
    end

    assignServerOwnership()
    local driver = authorizedDriver()
    local occupantChanged = seat:GetPropertyChangedSignal("Occupant"):Connect(function()
        driver = authorizedDriver()
        assignServerOwnership()
    end)

    local update = RunService.PreSimulation:Connect(function()
        local throttle = driver and math.clamp(seat.ThrottleFloat, -1, 1) or 0
        local steer = driver and math.clamp(seat.SteerFloat, -1, 1) or 0
        local speed = seat.AssemblyLinearVelocity:Dot(seat.CFrame.LookVector)
        local targetSpeed = throttle * (throttle >= 0 and FORWARD_SPEED or REVERSE_SPEED)
        local braking = math.abs(throttle) < 0.02 or (speed * throttle < 0 and math.abs(speed) > 2)
        local steeringAngle = -steer * MAX_STEER / (1 + math.abs(speed) / 55)

        for _, wheel in wheels do
            if wheel.steering then
                wheel.steering.TargetAngle = wheel.front and steeringAngle or 0
            end
            wheel.motor.AngularVelocity = targetSpeed / wheel.radius
            wheel.motor.MotorMaxTorque = (not wheel.front and not braking) and DRIVE_TORQUE or 0
            wheel.brake.MotorMaxTorque = braking and BRAKE_TORQUE or 0
        end
    end)

    car.Destroying:Once(function()
        update:Disconnect()
        occupantChanged:Disconnect()
    end)
end

return Controller
