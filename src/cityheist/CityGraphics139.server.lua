-- Step 139A: visual preset only; no map or gameplay changes.
local L = game:GetService("Lighting")
local W = workspace
if W:GetAttribute("CityHeistBaked132") ~= true then return end

local function effect(class, name, parent)
    local obj = parent:FindFirstChildOfClass(class)
    if not obj then
        obj = Instance.new(class)
        obj.Name = name
        obj.Parent = parent
    end
    return obj
end

-- LightingStyle and PrioritizeLightingQuality are configured in Studio.
-- Prevent duplicate synced scripts from applying the preset twice per server.
local lock = game:GetService("ServerScriptService")
if lock:FindFirstChild("CityGraphics139RuntimeLock") then return end
local marker = Instance.new("Folder")
marker.Name = "CityGraphics139RuntimeLock"
marker.Parent = lock

L.Brightness = 2.5
L.ClockTime = 15.75
L.GlobalShadows = true
L.ShadowSoftness = 0.3
L.ExposureCompensation = -0.1
L.Ambient = Color3.fromRGB(65, 65, 73)
L.OutdoorAmbient = Color3.fromRGB(115, 119, 130)
L.EnvironmentDiffuseScale = 1
L.EnvironmentSpecularScale = 1

local atmosphere = effect("Atmosphere", "CityAtmosphere139", L)
atmosphere.Density = 0.27
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(205, 220, 240)
atmosphere.Decay = Color3.fromRGB(135, 145, 165)
atmosphere.Glare = 0.12
atmosphere.Haze = 1.15

local color = effect("ColorCorrectionEffect", "CityColor139", L)
color.Enabled = true
color.Brightness = 0
color.Contrast = 0.08
color.Saturation = 0.04
color.TintColor = Color3.fromRGB(255, 249, 242)

local bloom = effect("BloomEffect", "CityBloom139", L)
bloom.Enabled = true
bloom.Intensity = 0.18
bloom.Size = 24
bloom.Threshold = 1.7

local rays = effect("SunRaysEffect", "CitySunRays139", L)
rays.Enabled = true
rays.Intensity = 0.045
rays.Spread = 0.75

for _, obj in ipairs(L:GetChildren()) do
    if obj:IsA("DepthOfFieldEffect") then obj.Enabled = false end
end

local clouds = effect("Clouds", "CityClouds139", W.Terrain)
clouds.Enabled = true
clouds.Cover = 0.32
clouds.Density = 0.55
clouds.Color = Color3.fromRGB(245, 245, 250)

print("[Graphics139] READY: realistic daytime preset")
