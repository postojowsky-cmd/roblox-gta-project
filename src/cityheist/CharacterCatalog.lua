local Catalog = {}
Catalog.skins = {
    {"Jasna", Color3.fromRGB(246, 202, 169)},
    {"Ciepła", Color3.fromRGB(201, 145, 105)},
    {"Oliwkowa", Color3.fromRGB(164, 112, 78)},
    {"Brązowa", Color3.fromRGB(115, 73, 52)},
    {"Ciemna", Color3.fromRGB(76, 49, 39)},
}
Catalog.builds = {{"Smukła", 0.88}, {"Klasyczna", 0.96}, {"Atletyczna", 1.03}}
Catalog.heights = {{"Niski", 0.94}, {"Średni", 1}, {"Wysoki", 1.05}}
Catalog.styles = {
    {"Urban Streetwear", Color3.fromRGB(46, 70, 81), Color3.fromRGB(29, 34, 41)},
    {"Black Streetwear", Color3.fromRGB(30, 31, 35), Color3.fromRGB(46, 48, 52)},
    {"Sportswear", Color3.fromRGB(132, 57, 48), Color3.fromRGB(32, 38, 48)},
    {"Luxury Casual", Color3.fromRGB(208, 192, 154), Color3.fromRGB(68, 61, 58)},
}
Catalog.hair = {{"Bez fryzury", 0}, {"Brązowe włosy", 62234425}, {"Lavender Updo", 451220849}}
Catalog.faces = {{"Klasyczna", 0}, {"Man Face", 86487700}, {"Check It", 7074786}}
Catalog.tops = {
    {"Kolor stroju", 0, 0},
    {"Czarna bluza z kapturem", 7192553841, 0},
    {"Jasna kurtka dżinsowa", 8516609675, 475},
    {"Szara kurtka z kapturem", 8516620262, 350},
}
Catalog.pants = {
    {"Kolor stroju", 0, 0},
    {"Czarne joggery", 6984763785, 240},
    {"Brązowe spodnie cargo", 6984740059, 280},
}
Catalog.fields = {"skins", "builds", "heights", "styles", "hair", "faces", "tops", "pants"}
Catalog.starterFields = {"skins", "builds", "heights", "styles", "hair", "faces", "tops"}
Catalog.clothing = {"tops", "pants"}
Catalog.presets = {
    {label = "Urban Streetwear", styles = 1, tops = 2, pants = 1},
    {label = "Black Streetwear", styles = 2, tops = 2, pants = 1},
    {label = "Sportswear", styles = 3, tops = 1, pants = 1},
    {label = "Luxury Casual", styles = 4, tops = 3, pants = 1},
}

function Catalog.defaults()
    return {skins = 2, builds = 2, heights = 2, styles = 1, hair = 1, faces = 1, tops = 1, pants = 1}
end

function Catalog.owns(owned, field, index)
    if field ~= "tops" and field ~= "pants" then return false end
    local entry = Catalog[field][index]
    return entry ~= nil and (entry[3] == 0 or owned[field .. index] == true)
end

function Catalog.validate(input)
    if typeof(input) ~= "table" then return nil end
    local result = {}
    for _, key in ipairs(Catalog.fields) do
        local value = input[key]
        if typeof(value) ~= "number" or value % 1 ~= 0 or not Catalog[key][value] then
            return nil
        end
        result[key] = value
    end
    return result
end

function Catalog.restore(input)
    if typeof(input) ~= "table" then return nil end
    local profile = Catalog.defaults()
    for _, key in ipairs(Catalog.fields) do
        if input[key] ~= nil then profile[key] = input[key] end
    end
    profile = Catalog.validate(profile)
    if profile and typeof(input.name) == "string" and #input.name <= 128 then
        profile.name = input.name
    end
    return profile
end

function Catalog.description(profile)
    local result = Instance.new("HumanoidDescription")
    local skin = Catalog.skins[profile.skins][2]
    local style = Catalog.styles[profile.styles]
    result.HeadColor = skin
    result.LeftArmColor = style[2]
    result.RightArmColor = style[2]
    result.TorsoColor = style[2]
    result.LeftLegColor = style[3]
    result.RightLegColor = style[3]
    result.WidthScale = Catalog.builds[profile.builds][2]
    result.HeightScale = Catalog.heights[profile.heights][2]
    result.Face = Catalog.faces[profile.faces][2]
    local hair = Catalog.hair[profile.hair][2]
    if hair ~= 0 then result.HairAccessory = tostring(hair) end
    local layers = {}
    for index, field in ipairs(Catalog.clothing) do
        local id = Catalog[field][profile[field]][2]
        if id ~= 0 then
            table.insert(layers, {
                AssetId = id,
                AccessoryType = field == "tops" and Enum.AccessoryType.Jacket or Enum.AccessoryType.Pants,
                IsLayered = true,
                Order = index,
            })
        end
    end
    result:SetAccessories(layers, false)
    return result
end

return Catalog
