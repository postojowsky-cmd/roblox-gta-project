local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

local prison = workspace:WaitForChild("CityPrison")
local jobs = prison:WaitForChild("Jobs")
local remote = RS:WaitForChild("PrisonJobEvent")
local reward = SSS:WaitForChild("PrisonJobReward")

local active = {}
local cooldown = {}
local rng = Random.new()

local TASKS = {
    Cleaning = {steps=4, duration=20},
    Packages = {steps=3, duration=25},
    Repairs = {steps=5, duration=25}
}

local function send(player, action, ...)
    remote:FireClient(player, action, ...)
end

for _, station in ipairs(jobs:GetChildren()) do
    local prompt = station:FindFirstChildOfClass("ProximityPrompt")
    local config = TASKS[station.Name]

    if prompt and config then
        prompt.ActionText = "Rozpocznij prace"

        prompt.Triggered:Connect(function(player)
            if player:GetAttribute("InPrison") ~= true then
                return
            end

            if active[player] then
                return
            end

            local last = cooldown[player]
                and cooldown[player][station.Name] or -math.huge

            if os.clock() - last < 12 then
                send(player, "MESSAGE", "Stanowisko jest na cooldownie")
                return
            end

            local root = player.Character
                and player.Character:FindFirstChild("HumanoidRootPart")

            if not root or
                (root.Position - station.Position).Magnitude > 12 then
                return
            end

            active[player] = {
                station = station,
                steps = config.steps,
                completed = 0,
                deadline = os.clock() + config.duration
            }

            send(player, "START", station.Name,
                config.steps, config.duration)
        end)
    end
end

remote.OnServerEvent:Connect(function(player, action)
    if action ~= "STEP" then return end

    local state = active[player]
    if not state then return end

    if player:GetAttribute("InPrison") ~= true then
        active[player] = nil
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local now = os.clock()
    if not root or not humanoid or humanoid.Health <= 0
        or not state.station:IsDescendantOf(jobs)
        or (root.Position - state.station.Position).Magnitude > 12
        or now > state.deadline then
        active[player] = nil
        send(player, "FAILED")
        return
    end

    if now - (state.lastStep or -math.huge) < 0.45 then return end
    state.lastStep = now
    state.completed += 1

    if state.completed >= state.steps then
        cooldown[player] = cooldown[player] or {}
        cooldown[player][state.station.Name] = os.clock()

        active[player] = nil
        reward:Fire(player, state.station.Name)
        send(player, "DONE")
    else
        send(player, "PROGRESS",
            state.completed, state.steps)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    active[player] = nil
    cooldown[player] = nil
end)

print("PrisonJobsService aktywny!")
