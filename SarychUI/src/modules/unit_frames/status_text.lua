local module = SarychUI:GetModule("frame")
local ApplyFontScale = SarychUI.Frameworks.ApplyFontScale
local states = {}
local active, hooked, shortActive = false, false, false

local function Settings()
    return SarychUI:GetModuleProfile("frame")
end

function module:GetStatusTextScale(saved)
    if not saved and not self:IsTextSectionEnabled("scale") then return 1 end
    local db = Settings()
    return math.max(0.5, math.min(1.5, tonumber(db and db.statusTextScale) or 1))
end

local function ShortNumber(value, db)
    if value < 1000 then return tostring(value) end
    local divisor, suffix = 1000, db.shortValueSuffix == "k" and "k" or "K"
    if value >= 999950 then divisor, suffix = 1000000, "M" end
    local tenths = math.floor(value * 10 / divisor + 0.5)
    local whole, fraction = math.floor(tenths / 10), tenths % 10
    if fraction == 0 then return whole .. suffix end
    return whole .. (db.shortValueDecimal == "," and "," or ".") .. fraction .. suffix
end

local function ShortValuesEnabled(db)
    return db.enabled and db.shortStatusValues == true
end

local function ShortPair(value, maximum, db)
    return ShortNumber(value, db) .. " / " .. ShortNumber(maximum, db)
end

-- Shared text values for live BFA bars and the settings sample. Standard
-- values follow FrameXML/TextStatusBar.lua (percent or current / maximum).
function module:FormatStatusText(value, maximum, bar, mode)
    local db = Settings() or {}
    local percent = GetCVar("statusTextPercentage") == "1" and not bar.showNumeric
    if mode == "bfa" then
        local supportsPercent = (not bar.powerType or bar.powerType == 0)
            and (not bar.powerToken or bar.powerToken == "MANA")
        local left = percent and supportsPercent and (math.ceil(value / maximum * 100) .. "%") or nil
        local right = value
        if ShortValuesEnabled(db) then
            right = ShortNumber(value, db)
        elseif db.bfaThousandsSeparator then
            right = SarychUI.Frameworks.FormatThousands(value)
        elseif bar.capNumericDisplay then
            right = TextStatusBar_CapDisplayOfNumericValue(value)
        end
        -- Pad each displayed BFA value, including percent and resource text.
        return nil, left and (" " .. left .. " "), " " .. tostring(right) .. " "
    end
    if percent or (bar.showPercentage and not bar.showNumeric) then return math.ceil(value / maximum * 100) .. "%" end
    if ShortValuesEnabled(db) then return ShortPair(value, maximum, db) end
    if bar.capNumericDisplay then
        value = TextStatusBar_CapDisplayOfNumericValue(value)
        maximum = TextStatusBar_CapDisplayOfNumericValue(maximum)
    end
    return value .. " / " .. maximum
end

local function HideSides(state)
    if state.left then
        state.left:Hide()
        state.right:Hide()
    end
end

local function CreateSide(bar, state, point, offset)
    local text = state.center:GetParent():CreateFontString(nil, "OVERLAY")
    text:SetPoint(point, bar, point, offset, 0)
    text:SetJustifyH(point)
    text:SetShadowColor(state.center:GetShadowColor())
    text:SetShadowOffset(state.center:GetShadowOffset())
    text:Hide()
    return text
end

-- Run after the original 3.3.5 formatter, preserving its CVars, hover locks,
-- zeroText and paused/invalid-bar handling. Layout follows 8.3 TextStatusBar's
-- BOTH mode: percentage on the left, current value on the right.
local function UpdateBar(bar, nativeRendered)
    if not nativeRendered then module:RenderNativeStatusBarText(bar) end
    if not active then return end
    local state = states[bar]
    if not state then return end
    HideSides(state)
    local db = Settings()
    if not db or not db.enabled then return end
    local standard = db.textIndicatorMode ~= "bfa"
    if standard and not shortActive then return end
    local value = bar:GetValue()
    local _, maximum = bar:GetMinMaxValues()
    if bar.pauseUpdates or not value or not maximum or maximum <= 0
        or (value == 0 and bar.zeroText) or not state.center:IsShown() then return end

    if standard then
        -- FrameXML already handled visibility, zero text and percentage mode.
        if (bar.showPercentage or GetCVarBool("statusTextPercentage")) and not bar.showNumeric then return end
        local text = ShortPair(value, maximum, db)
        if bar.prefix and (bar.alwaysPrefix or not (bar.cvar and GetCVar(bar.cvar) == "1" and bar.textLockable)) then
            text = bar.prefix .. " " .. text
        end
        state.center:SetText(text)
        return
    end

    if not state.left then
        state.left = CreateSide(bar, state, "LEFT", 2)
        state.right = CreateSide(bar, state, "RIGHT", -2)
    end
    local scale = module:GetStatusTextScale()
    for _, text in ipairs({ state.left, state.right }) do
        ApplyFontScale(text, state.font, scale)
        text:SetTextColor(state.center:GetTextColor())
        text:SetAlpha(state.center:GetAlpha())
    end
    local _, left, right = module:FormatStatusText(value, maximum, bar, "bfa")
    if left then
        state.left:SetText(left)
        state.left:Show()
    end
    state.right:SetText(right)
    state.right:Show()
    state.center:Hide()
end

function module:UpdateStatusTextBarVisual(bar, nativeRendered)
    UpdateBar(bar, nativeRendered)
end

function module:RefreshStatusText()
    if not active then return end
    local db = Settings()
    if not db then return end
    local short = ShortValuesEnabled(db) and true or false
    if db.textIndicatorMode ~= "bfa" and not short and not shortActive then return end
    shortActive = short
    for bar in pairs(states) do module:RefreshStatusBarText(bar) end
end

function module:ApplyStatusTextStyle()
    local db = Settings()
    if not db or not db.enabled then return end
    active = true
    if not hooked then
        hooksecurefunc("TextStatusBar_UpdateTextString", UpdateBar)
        hooked = true
    end
    local scale = self:GetStatusTextScale()
    local short = ShortValuesEnabled(db) and true or false
    -- Rebuild the center when switching from BFA with shortening still on.
    local refresh = short or shortActive or db.textIndicatorMode == "bfa" or not self:IsTextSectionEnabled("visibility")
    shortActive = short
    self:ForEachTextStatusBar(function(bar, center)
        if not center then return end
        local state = states[bar]
        if not state then
            state = { center = center }
            states[bar] = state
        end
        state.font = ApplyFontScale(center, state.font, scale)
        -- The visibility section owns fades; resizing must preserve them.
        HideSides(state)
        if refresh then module:RefreshStatusBarText(bar) end
    end)
end

function module:ResetStatusTextStyle()
    active, shortActive = false, false
    for bar, state in pairs(states) do
        HideSides(state)
        if state.font then ApplyFontScale(state.center, state.font, 1) end
        state.font = nil
        module:RefreshStatusBarText(bar)
    end
end
