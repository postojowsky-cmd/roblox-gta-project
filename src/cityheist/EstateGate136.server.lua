-- Step 136: runtime controller for the permanently baked Step 132 estate gate.
-- The geometry is saved in Workspace; this script never generates the map.
local W = workspace
if W:GetAttribute("CityHeistBaked132") ~= true then return end
local RS = game:GetService("RunService")
local Players = game:GetService("Players")
local estate = W:WaitForChild("CityOwnerEstate105", 30)
local court = estate and estate:FindFirstChild("EstateForecourt127", true)
local control = court and court:FindFirstChild("GateControl127")
local prompt = control and control:FindFirstChildOfClass("ProximityPrompt")
if not prompt then warn("[EstateGate136] Missing saved gate prompt"); return end
local a = Vector3.new(769.430725, control.Position.Y - 3.8, 577.119324)
local b = Vector3.new(773.776123, a.Y, 625.207031)
local right = (b-a).Unit
local uphill = Vector3.new(right.Z, 0, -right.X)
local cf = CFrame.fromMatrix((a+b)/2, right, Vector3.yAxis, -uphill)
local gateHalf, gateZ = 13, 32
local leaves = {}
local seen = {}
for _, model in ipairs(court:GetChildren()) do
    if model:IsA("Model") and model.Name == "OwnerGateLeaf127" then
        local root = model:FindFirstChild("GateBottom")
        if not root or not root:IsA("BasePart") then warn("[EstateGate136] Missing gate rail"); return end
        local side = cf:PointToObjectSpace(root.Position).X > 0 and 1 or -1
        if seen[side] then warn("[EstateGate136] Duplicate gate side"); return end
        seen[side] = true
        local hinge = cf * CFrame.new(side*(gateHalf-.8), 0, gateZ)
        table.insert(leaves, {model=model, hinge=hinge, relative=hinge:ToObjectSpace(model:GetPivot()), side=side})
    end
end
if #leaves ~= 2 then warn("[EstateGate136] Expected two saved gate leaves"); return end
local function owner(p)
    if game.CreatorType == Enum.CreatorType.User and p.UserId == game.CreatorId then return true end
    if game.CreatorType == Enum.CreatorType.Group then
        local ok, rank = pcall(function() return p:GetRankInGroup(game.CreatorId) end)
        if ok and rank == 255 then return true end
    end
    return RS:IsStudio() and #Players:GetPlayers() == 1
end
local opened, busy = false, false
prompt.ActionText = "Otworz brame"
prompt.Enabled = true
prompt.Triggered:Connect(function(p)
    if busy or not owner(p) then return end
    if (p.Character == nil) then return end
    local root = p.Character:FindFirstChild("HumanoidRootPart")
    if not root or (root.Position-control.Position).Magnitude > prompt.MaxActivationDistance+3 then return end
    if opened then
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {court}
        for _, q in ipairs(W:GetPartBoundsInBox(cf*CFrame.new(0,4,gateZ-gateHalf/2), Vector3.new(gateHalf*2+2,9,gateHalf+3), params)) do
            if not q.Anchored or (q.Parent and q.Parent:FindFirstChildOfClass("Humanoid")) then return end
        end
    end
    busy = true
    prompt.Enabled = false
    for i=1,40 do
        local t=i/40
        t=t*t*(3-2*t)
        local angle=(opened and 1-t or t)*math.pi/2
        for _, v in ipairs(leaves) do
            v.model:PivotTo(v.hinge*CFrame.Angles(0,-v.side*angle,0)*v.relative)
        end
        task.wait(.035)
    end
    opened=not opened
    busy=false
    prompt.ActionText=opened and "Zamknij brame" or "Otworz brame"
    prompt.Enabled=true
end)
print("[EstateGate136] READY: 2 leaves")
