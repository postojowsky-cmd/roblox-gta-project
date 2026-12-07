local Players = game:GetService("Players")
local Remote = game:GetService("ReplicatedStorage"):FindFirstChild("BankRobberyEvent")

local city = workspace:WaitForChild("CityBlockout")
local locations = city:WaitForChild("GameplayLocations")

local ROBBERY_TIME = 30
local COOLDOWN = 180
local MAX_DISTANCE = 13

local MIN_REWARD = 2500
local MAX_REWARD = 5000

local rng = Random.new()
local states = {}
local activePlayers = {}

local function getMoney(player)
    local stats = player:FindFirstChild("leaderstats")
    return stats and stats:FindFirstChild("Money")
end

local function setAlarm(setup, enabled)
    local alarm = setup:FindFirstChild("AlarmLight")
    local light = alarm and alarm:FindFirstChild("AlarmPointLight")

    if light then
        light.Brightness = enabled and 4 or 0
    end

    if alarm then
        alarm.Color = enabled
            and Color3.fromRGB(255, 25, 25)
            or Color3.fromRGB(150, 20, 20)
    end
end

local function getRoot(player)
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(player)
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function isNearby(player, safe)
    local root = getRoot(player)
    local humanoid = getHumanoid(player)

    return root ~= nil
        and humanoid ~= nil
        and humanoid.Health > 0
        and (root.Position - safe.Position).Magnitude <= MAX_DISTANCE
end

local function startRobbery(player, bank, setup, safe, prompt)
    local state = states[bank]
    if not state then return end

    local now = os.clock()

    if state.active or activePlayers[player] or now < state.cooldownUntil then
        return
    end

    if player:GetAttribute("InPrison") or player:GetAttribute("CityHeistDataReady") ~= true
        or not isNearby(player, safe) then return end
    local character = player.Character
    local function stillEligible()
        return player.Parent == Players and player.Character == character
            and not player:GetAttribute("InPrison") and isNearby(player, safe)
    end

    state.active = true
    activePlayers[player] = true
    prompt.Enabled = false

    setAlarm(setup, true)
    player:SetAttribute("WantedCrime", (player:GetAttribute("WantedCrime") or 0) + 1)
    Remote:FireClient(player, "Start", bank.Name, ROBBERY_TIME)
    print("[ALARM] Napad:", bank.Name, player.Name)

    local successful = true

    for remaining = ROBBERY_TIME, 1, -1 do
        if not stillEligible() then
            successful = false
            break
        end

        if remaining % 5 == 0 then
            print(bank.Name, "Pozostalo:", remaining, "sekund")
        end

        task.wait(1)
        if player.Parent == Players then Remote:FireClient(player, "Tick", remaining - 1) end
    end

    if successful and stillEligible() then
        local money = getMoney(player)

        if money and money:IsA("IntValue") then
            local reward = rng:NextInteger(MIN_REWARD, MAX_REWARD)
            money.Value += reward
            player:SetAttribute("WantedSuccess", (player:GetAttribute("WantedSuccess") or 0) + 1)
            Remote:FireClient(player, "Success", reward, money.Value)

            print("[SUKCES]", player.Name, "otrzymal", reward, "Money")
        end
    else
        if player.Parent == Players then Remote:FireClient(player, "Cancelled") end
        print("[ANULOWANO]", bank.Name)
    end

    setAlarm(setup, false)

    state.active = false
    activePlayers[player] = nil
    state.cooldownUntil = os.clock() + COOLDOWN

    task.delay(COOLDOWN, function()
        if bank.Parent and prompt.Parent then
            prompt.Enabled = true
        end
    end)
end

for i = 1, 3 do
    local bank = locations:WaitForChild("Bank_" .. i)
    local setup = bank.GeneratedInterior:WaitForChild("RobberySetup")
    local safe = setup:WaitForChild("RobberySafe")
    local prompt = safe:WaitForChild("RobberyPrompt")

    states[bank] = {
        active = false,
        cooldownUntil = 0
    }

    prompt.Triggered:Connect(function(player)
        startRobbery(player, bank, setup, safe, prompt)
    end)
end

print("CITY HEIST: System napadow aktywny!")
