-- Step 139C: conservative road-only material pass on the baked map.
local W = workspace
if W:GetAttribute("CityHeistBaked132") ~= true then return end
-- Texture map properties require Studio/plugin permissions. Verify assets in Edit mode.
local MS = game:GetService("MaterialService")
local city = W:FindFirstChild("CityBlockout")
local roads = city and city:FindFirstChild("Roads")
if not roads then warn("[CityMaterials139] Missing CityBlockout.Roads"); return end
if roads:GetAttribute("CityMaterials139Applied") then return end
local variant = MS:FindFirstChild("CityAsphalt")
local custom = variant and variant:IsA("MaterialVariant")
    and variant.BaseMaterial == Enum.Material.Asphalt
    and variant:GetAttribute("CityHeistPBRVerified") == true
local changed, matched = 0, 0
for _, p in ipairs(roads:GetDescendants()) do
    if not p:IsA("BasePart") or not p.Anchored or p.Transparency ~= 0
        or p.MaterialVariant ~= "" or p:FindFirstChildWhichIsA("SurfaceAppearance")
        or p:FindFirstChildWhichIsA("Texture") or p:FindFirstChildWhichIsA("Decal") then continue end
    local n = p.Name:lower()
    local excluded = false
    for _, word in ipairs({"sidewalk","pavement","plot","block","curb","parking","mark","line","stripe","crosswalk","grass","median","border","shoulder"}) do
        if n:find(word,1,true) then excluded = true; break end
    end
    if excluded then continue end
    local short, long = math.min(p.Size.X,p.Size.Z), math.max(p.Size.X,p.Size.Z)
    local junction = n:find("intersection",1,true) or n:find("junction",1,true) or n:find("crossroad",1,true)
    local named = n:find("road",1,true) or n:find("street",1,true) or junction
    local c = p.Color
    local dark = math.max(c.R,c.G,c.B) <= 0.48 and math.max(c.R,c.G,c.B)-math.min(c.R,c.G,c.B) <= 0.12
    if p.Size.Y > 3 or short < 10 or not dark then continue end
    if not (p.Material == Enum.Material.Asphalt or (named and (junction or (long >= 35 and long >= short*2)))) then continue end
    matched += 1
    if p.Material ~= Enum.Material.Asphalt or custom then
        local physics = p.CurrentPhysicalProperties
        if p.Material ~= Enum.Material.Asphalt then
            p.Material = Enum.Material.Asphalt
            p.CustomPhysicalProperties = physics
        end
        if custom then p.MaterialVariant = variant.Name end
        changed += 1
    end
end
roads:SetAttribute("CityMaterials139Applied", true)
print("[CityMaterials139] Mode:", custom and "CityAsphalt PBR" or "Built-in Asphalt")
print("[CityMaterials139] Matched:", matched, "Changed:", changed)
if matched == 0 then warn("[CityMaterials139] No safe road candidates; map unchanged") end

