-- Runtime owned by castbar; legacy tools profile keys are preserved.
local S = {}
local floor, max, min = math.floor, math.max, math.min

local format = string.format

local GetTime = GetTime

function S.CastbarTimersDB()
	local modules = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return modules and modules.castbar
end

-- A private driver lets us detach OnUpdate completely without touching
-- another addon's bar.timer, updateInterval or native frame scripts.
local drivers = {}

local function CreateCastingBarTimer(parentFrame, offsetX, offsetY, fontSize)
    if not parentFrame then return nil end
    local timer = parentFrame:CreateFontString(nil, "OVERLAY")
    timer:SetFont("Fonts\\FRIZQT__.TTF", fontSize, "")
    timer:SetShadowOffset(1, -1)
    timer:SetShadowColor(0, 0, 0, 1)
    timer:SetPoint("CENTER", parentFrame, "CENTER", offsetX, offsetY)
    timer:SetAlpha(1)
    return timer
end

function S.GetCastbarModule()
    return SarychUI and SarychUI.modules and SarychUI.modules.castbar
end

function S.GetCastbarStyleFrame(unitType)
    local castbarMod = S.GetCastbarModule()
    if castbarMod and castbarMod.GetStyleFrame then
        return castbarMod:GetStyleFrame(unitType)
    end
    if unitType == "player" then
        return CastingBarFrame
    elseif unitType == "target" then
        return TargetFrameSpellBar
    elseif unitType == "focus" then
        return FocusFrameSpellBar
    end
    return nil
end

function S.ResolveCastbarUnit(bar)
    if not bar then return nil end
    if bar == CastingBarFrame or bar == S.GetCastbarStyleFrame("player") then
        return "player"
    elseif bar == TargetFrameSpellBar or bar == S.GetCastbarStyleFrame("target") then
        return "target"
    elseif bar == FocusFrameSpellBar or bar == S.GetCastbarStyleFrame("focus") then
        return "focus"
    end
    return nil
end

function S.HideCastbarTimer(bar)
    local driver = drivers[bar]
    if driver then
        driver:SetScript("OnUpdate", nil)
        driver.timer:Hide()
        driver:Hide()
    end
end

local function UpdateCastingBar(driver, elapsed)
    local self = driver:GetParent()
    local db = S.CastbarTimersDB()
    if not db or not db.enabled or db.castbarsEnabled == false then return end

    local unitType = S.ResolveCastbarUnit(self)
    local function IsCastbarEnabled()
        if db.enableCastbarTimers ~= 1 then return false end
        if unitType == "player" then
            return db.enableCastbarPlayer == 1
        elseif unitType == "target" then
            return db.enableCastbarTarget == 1
        elseif unitType == "focus" then
            return db.enableCastbarFocus == 1
        end
        return true
    end

    if not IsCastbarEnabled() then
        driver.timer:SetText("")
        return
    end

    driver.remaining = driver.remaining - elapsed
    if driver.remaining > 0 then return end
    driver.remaining = 0.1

    local timeLeft, maxValue, casting, channeling
    if self.castingEx or self.channelingEx then
        maxValue = (self.endTime or 0) - (self.startTime or 0)
        if maxValue <= 0 then
            driver.timer:SetText("")
            return
        end
        if self.channelingEx then
            timeLeft = max((self.endTime or 0) - GetTime(), 0)
            channeling = true
        else
            timeLeft = max((self.endTime or 0) - GetTime(), 0)
            casting = true
        end
    elseif self.casting then
        timeLeft = max((self.maxValue or 0) - (self.value or 0), 0)
        maxValue = self.maxValue or 0
        casting = true
    elseif self.channeling then
        timeLeft = max(self.value or 0, 0)
        maxValue = self.maxValue or 0
        channeling = true
    else
        driver.timer:SetText("")
        return
    end

    local formatter = SarychUI.CooldownText
    local compact = formatter and formatter.CompactMinutes(timeLeft)
    local maximum = formatter and formatter.CompactMinutes(maxValue)
    if casting then
        if unitType == "player" then
            driver.timer:SetText(format(" %s / %s ", compact or format("%2.1f", timeLeft), maximum or format("%1.1f", maxValue)))
        else
            driver.timer:SetText(compact and (" "..compact.." ") or format(" %.1f ", timeLeft))
        end
    elseif channeling then
        driver.timer:SetText(compact and (" "..compact.." ") or format(" %.1f ", timeLeft))
    else
        driver.timer:SetText("")
    end
end

function SarychUI.modules.castbar:ApplyCastbarTimers()
    local db = S.CastbarTimersDB()
    if db and db.enabled and db.enableCastbarTimers == 1 and self:IsCastbarEnabled() then
        self:EnableCastbarTimers()
    else
        self:DisableCastbarTimers()
    end
end

function S.GetPlayerCastbarTimerOffset()
    local ox, oy = 0, -20
    local castbarMod = S.GetCastbarModule()
    if castbarMod and castbarMod.IsDragonflight and castbarMod:IsDragonflight() then
        local db = S.CastbarTimersDB()
        ox = ox + (db and tonumber(db.playerTimerOffsetX) or 0)
        oy = oy + (db and tonumber(db.playerTimerOffsetY) or 0)
    end
    return ox, oy
end

function S.ApplyPlayerCastbarTimerOffset()
    local bar = S.GetCastbarStyleFrame("player")
    local driver = drivers[bar]
    if not driver then return end
    local ox, oy = S.GetPlayerCastbarTimerOffset()
    driver.timer:ClearAllPoints()
    driver.timer:SetPoint("CENTER", bar, "CENTER", ox, oy)
end

function S.EnsureCastbarTimer(bar, offsetX, offsetY, fontSize)
    if not bar then return end
    local driver = drivers[bar]
    if not driver then
        driver = CreateFrame("Frame", nil, bar)
        driver.timer = CreateCastingBarTimer(bar, offsetX, offsetY, fontSize)
        drivers[bar] = driver
    else
        driver.timer:ClearAllPoints()
        driver.timer:SetPoint("CENTER", bar, "CENTER", offsetX, offsetY)
    end
    driver.remaining = 0
    driver.timer:SetText("")
    driver.timer:Show()
    driver:Show()
    driver:SetScript("OnUpdate", UpdateCastingBar)
end

function SarychUI.modules.castbar:ApplyPlayerCastbarTimerOffset()
    S.ApplyPlayerCastbarTimerOffset()
end

function SarychUI.modules.castbar:EnableCastbarTimers()
    if not self:IsCastbarEnabled() then return end

    local playerBar = S.GetCastbarStyleFrame("player") or CastingBarFrame
    local targetBar = S.GetCastbarStyleFrame("target") or TargetFrameSpellBar
    local focusBar = S.GetCastbarStyleFrame("focus") or FocusFrameSpellBar

    -- Hide leftover timers on the unused artwork set.
    if playerBar ~= CastingBarFrame then S.HideCastbarTimer(CastingBarFrame) end
    if targetBar ~= TargetFrameSpellBar then S.HideCastbarTimer(TargetFrameSpellBar) end
    if focusBar ~= FocusFrameSpellBar then S.HideCastbarTimer(FocusFrameSpellBar) end
    local castbarMod = S.GetCastbarModule()
    if castbarMod and castbarMod.DF and castbarMod.DF.GetFrame then
        local dfPlayer = castbarMod.DF:GetFrame("player")
        local dfTarget = castbarMod.DF:GetFrame("target")
        local dfFocus = castbarMod.DF:GetFrame("focus")
        if playerBar ~= dfPlayer then S.HideCastbarTimer(dfPlayer) end
        if targetBar ~= dfTarget then S.HideCastbarTimer(dfTarget) end
        if focusBar ~= dfFocus then S.HideCastbarTimer(dfFocus) end
    end

    local playerTimerX, playerTimerY = S.GetPlayerCastbarTimerOffset()
    S.EnsureCastbarTimer(playerBar, playerTimerX, playerTimerY, 13)
    S.EnsureCastbarTimer(targetBar, 92, 0, 12)
    S.EnsureCastbarTimer(focusBar, 92, 0, 12)

end

function SarychUI.modules.castbar:DisableCastbarTimers()
    for bar in pairs(drivers) do S.HideCastbarTimer(bar) end
end
