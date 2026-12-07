local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")

Players.CharacterAutoLoads = false

local entry = Instance.new("Folder")
entry.Name = "CityHeistEntry"
local shared = script.Parent.CharacterCatalog:Clone()
shared.Parent = entry
local catalog = require(shared)
local request = Instance.new("RemoteFunction")
request.Name = "EnterCity"
request.Parent = entry

local sessions = {}
local function loadCharacter(player, session)
    local saved = player:GetAttribute("CityHeistCharacter")
    if typeof(saved) == "string" then
        session.profile = catalog.restore(HttpService:JSONDecode(saved)) or session.profile
    end
    local description = catalog.description(session.profile)
    local ok, err = pcall(player.LoadCharacterWithHumanoidDescriptionAsync, player, description)
    description:Destroy()
    if not ok then
        warn("[CharacterEntry] Spawn failed", player.UserId, err)
        return false
    end
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end
    player.ReplicationFocus = nil
    humanoid.DisplayName = session.name or player.DisplayName
    humanoid.Died:Once(function()
        task.delay(Players.RespawnTime, function()
            while sessions[player] == session and player.Parent == Players do
                if loadCharacter(player, session) then return end
                task.wait(3)
            end
        end)
    end)
    return true
end

local function setup(player)
    if not player.Character then player.ReplicationFocus = workspace:FindFirstChild("SpawnLocation") end
    local gui = player:WaitForChild("PlayerGui")
    for _, templateName in {"CityHeistEntryClient", "CityHeistHUD", "VehicleShowroomGUI", "CityWardrobeClient", "CityMarketClient"} do
        if not gui:FindFirstChild(templateName) then
            script.Parent[templateName]:Clone().Parent = gui
        end
    end
end

local busy = {}
local lastAttempt = {}
request.OnServerInvoke = function(player, action, input, rawName)
    if sessions[player] then return false, "Jesteś już w mieście." end
    if player:GetAttribute("CityHeistDataReady") ~= true then
        return false, "Profil gracza jest niedostępny. Zaczekaj na wczytanie lub połącz się ponownie."
    end
    local now = os.clock()
    if busy[player] or now - (lastAttempt[player] or -math.huge) < 1 then
        return false, "Poczekaj chwilę przed kolejną próbą."
    end
    lastAttempt[player] = now
    busy[player] = true
    local ok, success, message = pcall(function()
        local saved = player:GetAttribute("CityHeistCharacter")
        local profile, name
        if action == "continue" and typeof(saved) == "string" then
            local decoded = HttpService:JSONDecode(saved)
            profile = catalog.restore(decoded)
            name = profile and profile.name
        elseif action == "create" and saved == nil then
            profile = catalog.validate(input)
            if profile then
                for _, field in ipairs(catalog.clothing) do
                    if not catalog.owns({}, field, profile[field]) then
                        return false, "Ten element możesz zdobyć w sklepie w mieście."
                    end
                end
            end
            if typeof(rawName) ~= "string" or #rawName > 48 or not utf8.len(rawName) then
                return false, "Wpisz poprawne imię (do 48 bajtów)."
            end
            local trimmed = rawName:match("^%s*(.-)%s*$")
            if trimmed ~= "" then
                local filtered = TextService:FilterStringAsync(trimmed, player.UserId, Enum.TextFilterContext.PublicChat)
                name = filtered:GetNonChatStringForBroadcastAsync()
            end
        end
        if not profile then return false, "Wybierz prawidłowy wygląd postaci." end
        if player.Parent ~= Players then return false, "Sesja zakończona." end
        local session = {profile = profile, name = name}
        sessions[player] = session
        if not loadCharacter(player, session) then
            sessions[player] = nil
            return false, "Postać nie mogła się pojawić. Spróbuj ponownie."
        end
        if action == "create" then
            profile.name = name
            player:SetAttribute("CityHeistCharacter", HttpService:JSONEncode(profile))
        end
        return true
    end)
    busy[player] = nil
    if ok then return success, message end
    warn("[CharacterEntry] Entry failed", player.UserId, success)
    return false, "Nie udało się przygotować postaci. Spróbuj ponownie."
end

entry.Parent = RS
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(player)
    sessions[player] = nil
    busy[player] = nil
    lastAttempt[player] = nil
end)
for _, player in Players:GetPlayers() do task.spawn(setup, player) end
