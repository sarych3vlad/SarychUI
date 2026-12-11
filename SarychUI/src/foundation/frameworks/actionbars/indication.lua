-- The live buttons, options and preview share profile fallback rules.
local defaults = {
    colorCooldownColor = { 0.4, 0.4, 0.4, 0.6 },
    colorManaColor = { 0.1, 0.1, 1.0, 1.0 },
    colorRangeColor = { 0.8, 0.2, 0.2, 1.0 },
    colorUnusableColor = { 0.2, 0.2, 0.2, 1.0 },
}

function SarychUI.ActionBars.GetIndicationColor(db, key)
    local color = db and db[key]
    local fallback = defaults[key]
    local r = type(color) == "table" and color[1] or nil
    local g = type(color) == "table" and color[2] or nil
    local b = type(color) == "table" and color[3] or nil
    local a = type(color) == "table" and color[4] or nil
    if r == nil then r = fallback[1] end
    if g == nil then g = fallback[2] end
    if b == nil then b = fallback[3] end
    if a == nil and key == "colorCooldownColor" and db then
        a = db.colorCooldownAlpha
    end
    if a == nil then a = fallback[4] end
    return r, g, b, a
end
