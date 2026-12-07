local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local remote = RS:WaitForChild("WantedEvent")

local MAX_WANTED = 5
local wanted = {}

local function update(player, level)
    level = math.clamp(level, 0, MAX_WANTED)
    wanted[player].level = level
    player:SetAttribute("WantedLevel", level)
    remote:FireClient(player, level)
end

local function setup(player)
    wanted[player] = {
        level = 0,
        lastCrime = os.clock()
    }

    player:SetAttribute("WantedLevel", 0)

        player:GetAttributeChangedSignal("WantedLevel"):Connect(function()
        local state = wanted[player]
        if not state then return end

        local level = math.clamp(
            player:GetAttribute("WantedLevel") or 0,
            0,
            MAX_WANTED
        )

        state.level = level

        if level == 0 then
            state.lastCrime = os.clock()
        end
    end)

player:GetAttributeChangedSignal("WantedCrime"):Connect(function()
        local state = wanted[player]
        if not state then return end

        state.lastCrime = os.clock()
        update(player, state.level + 2)
    end)

    player:GetAttributeChangedSignal("CityMarketAlert"):Connect(function()
        local state = wanted[player]
        if not state then return end
        state.lastCrime = os.clock()
        update(player, state.level + 1)
    end)

    player:GetAttributeChangedSignal("WantedSuccess"):Connect(function()
        local state = wanted[player]
        if not state then return end

        state.lastCrime = os.clock()
        update(player, state.level + 1)
    end)

    task.spawn(function()
        while player.Parent and wanted[player] do
            task.wait(5)

            local state = wanted[player]
            if not state then break end

            if state.level > 0
                and os.clock() - state.lastCrime >= 60 then

                update(player, state.level - 1)
                state.lastCrime = os.clock() - 30
            end
        end
    end)
end

Players.PlayerAdded:Connect(setup)

for _, player in ipairs(Players:GetPlayers()) do
    setup(player)
end

Players.PlayerRemoving:Connect(function(player)
    wanted[player] = nil
end)

print("CITY HEIST: WantedSystem aktywny!")
