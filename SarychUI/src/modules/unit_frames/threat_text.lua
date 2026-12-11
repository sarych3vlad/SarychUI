local module = SarychUI:GetModule("frame")
local texts, driver, active = {}, nil, false
local units = {"target", "focus"}
local events = {"UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE",
    "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "PLAYER_ENTERING_WORLD",
    "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "UNIT_FLAGS", "UNIT_FACTION", "UNIT_HEALTH"}

local function Settings()
    return SarychUI:GetModuleProfile("frame") or {}
end

local function Prefix(unit)
    return unit == "target" and "threatTextTarget" or "threatTextFocus"
end

function module:IsThreatTextEnabled(unit)
    local db = Settings()
    return db.enabled ~= false and db.threatTextEnabled == true and db[Prefix(unit)] ~= false
end

function module:FormatThreatText(percent)
    if type(percent) ~= "number" or percent ~= percent or percent <= 0 then return end
    percent = math.min(100, percent)
    local r, g, b = 0.6, 0.6, 0.6
    if percent > 80 then
        local t = (percent - 80) / 20
        r, g, b = 1, 0.78 + (0.1 - 0.78) * t, 0.1
    elseif percent > 30 then
        local t = (percent - 30) / 50
        r, g, b = 0.6 + 0.4 * t, 0.6 + 0.18 * t, 0.6 - 0.5 * t
    end
    -- A small positive value must not produce a visible "0%" label.
    return math.max(1, math.floor(percent + 0.5)) .. "%", r, g, b
end

function module:LayoutThreatText(text, portrait, unit, geometryScale, fontScale)
    local db, key = Settings(), Prefix(unit)
    local scale = geometryScale or 1
    text:ClearAllPoints()
    text:SetPoint("BOTTOM", portrait, "TOP", (tonumber(db[key .. "X"]) or 0) * scale,
        (tonumber(db[key .. "Y"]) or 4) * scale)
    local path = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    if db.percentFont and SarychUI.Media then path = SarychUI.Media:GetFont(db.percentFont) or path end
    local size = math.max(0.5, math.min(3, tonumber(db[key .. "Scale"]) or 0.9))
    text:SetFont(path, 12 * size * (fontScale or 1), "OUTLINE")
    text:SetJustifyH("CENTER")
    text:SetShadowColor(0, 0, 0, 1)
    text:SetShadowOffset(1, -1)
end

local function GetText(unit)
    if texts[unit] then return texts[unit] end
    local frame = _G[unit == "target" and "TargetFrame" or "FocusFrame"]
    if not frame then return end
    local portrait = frame.portrait or _G[unit == "target" and "TargetFramePortrait" or "FocusFramePortrait"]
    if not portrait then return end
    -- A FontString inherits the native frame's visibility and scale without
    -- adding a clickable child or changing secure unit attributes/scripts.
    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    module:LayoutThreatText(text, portrait, unit)
    texts[unit] = {text=text, portrait=portrait}
    return texts[unit]
end

local function Update(unit)
    local state = texts[unit]
    if not module:IsThreatTextEnabled(unit) then
        if state then state.text:Hide(); state.percent = nil end
        return
    end
    local percent
    if UnitDetailedThreatSituation and UnitExists(unit) and UnitCanAttack("player", unit)
        and not UnitIsDeadOrGhost("player") and not UnitIsDeadOrGhost(unit)
        and (UnitAffectingCombat("player") or UnitAffectingCombat(unit)) then
        -- Third return is normalized to the aggro-pull threshold (100%).
        local _, _, scaled = UnitDetailedThreatSituation("player", unit)
        percent = scaled
    end
    local label, r, g, b = module:FormatThreatText(percent)
    if not label then
        if state then state.text:Hide(); state.percent = nil end
        return
    end
    state = state or GetText(unit)
    if not state then return end
    if state.percent ~= percent then
        state.text:SetText(label)
        state.text:SetTextColor(r, g, b)
        state.percent = percent
    end
    state.text:Show()
end

function module:DisableThreatText()
    active = false
    if driver then driver:UnregisterAllEvents() end
    for _, state in pairs(texts) do state.text:Hide(); state.percent = nil end
end

function module:ApplyThreatText()
    if not self:IsThreatTextEnabled("target") and not self:IsThreatTextEnabled("focus") then
        self:DisableThreatText()
        return
    end
    if not driver then
        driver = CreateFrame("Frame")
        driver:SetScript("OnEvent", function(_, event, unit)
            if not active then return end
            if event:sub(1, 5) == "UNIT_" and unit ~= "player" then
                for _, token in ipairs(units) do
                    if unit == token or (unit and UnitIsUnit(unit, token)) then Update(token) end
                end
            else
                for _, token in ipairs(units) do Update(token) end
            end
        end)
    end
    if not active then
        for _, event in ipairs(events) do driver:RegisterEvent(event) end
        active = true
    end
    for _, unit in ipairs(units) do
        local state = texts[unit]
        if state then self:LayoutThreatText(state.text, state.portrait, unit) end
        Update(unit)
    end
end
