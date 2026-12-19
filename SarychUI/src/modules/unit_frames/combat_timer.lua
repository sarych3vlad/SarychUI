-- Wrath has no authoritative leave-combat deadline. Only the unit flags
-- decide visibility. Combat-log events refine the estimate for visible units.
local owner = SarychUI.modules.frame
local Timer = {}
owner.CombatTimer = Timer
local iconPath = [[Interface\Icons\Ability_DualWield]]
local atlas = [[Interface\CharacterFrame\UI-StateIcon]]
local anchors = {
    TOP={"BOTTOM","TOP",0,2}, BOTTOM={"TOP","BOTTOM",0,-2},
    RIGHT={"LEFT","RIGHT",2,0}, LEFT={"RIGHT","LEFT",-2,0},
    CENTER={"CENTER","CENTER",0,0},
}
local duration = 5.5
local units = {"player", "target", "focus"}
local states = {player={}, target={}, focus={}}
local ignored = {[2070]=true,[6770]=true,[11297]=true,[51724]=true,[36554]=true}
local drops = {[1856]=true,[1857]=true,[26889]=true,[58984]=true,[5384]=true}
local hits = {SWING_DAMAGE=true, RANGE_DAMAGE=true, SPELL_DAMAGE=true, DAMAGE_SHIELD=true,
    DAMAGE_SPLIT=true, SPELL_BUILDING_DAMAGE=true}
local attempts = {SPELL_INTERRUPT=true, SPELL_MISSED=true, SWING_MISSED=true, RANGE_MISSED=true}
local assist = {SPELL_AURA_APPLIED=true, SPELL_AURA_REFRESH=true, SPELL_DISPEL=true, SPELL_STOLEN=true}
local band = bit and bit.band

-- Use the same Blizzard clock as personal resource auras. All three units
-- sample the same phase, including when the native buff frame is hidden.
local clock, lastTick
local function FlashAlpha(now)
    if BuffFrame and BuffFrame:IsVisible() then
        lastTick = nil
        return BuffFrame.BuffAlphaValue or 1
    end
    if not BuffFrame_OnUpdate then return 1 end
    if lastTick ~= now then
        clock = clock or {BuffFrameUpdateTime=0, BuffFrameFlashTime=0, BuffFrameFlashState=1, BuffAlphaValue=1}
        BuffFrame_OnUpdate(clock, lastTick and (now-lastTick) or 0)
        lastTick = now
    end
    return clock.BuffAlphaValue
end

local function SetFlash(state, frame, alpha)
    if state.flashing and (not alpha or state.flashing ~= frame) then
        state.flashing:SetAlpha(1)
        state.flashing = nil
    end
    if alpha then
        frame:SetAlpha(alpha)
        state.flashing = frame
    end
end

local function Clear()
    clock, lastTick = nil, nil
    for _, state in pairs(states) do
        SetFlash(state)
        state.guid, state.deadline, state.off, state.drop = nil, nil, nil, nil
    end
end

local function OnEvent(_, event, _, kind, src, _, sf, dst, _, df, id)
    if event == "PLAYER_ENTERING_WORLD" then Clear(); return end
    if not src or not kind then return end
    if kind == "SWING_DAMAGE" or kind == "SWING_MISSED" then id = nil end
    if ignored[id] then return end
    local drop = kind == "SPELL_CAST_SUCCESS" and drops[id]
    local released = kind == "SPELL_AURA_REMOVED" and (id == 605 or id == 10911 or id == 10912)
    if not drop and not released and not hits[kind] and not attempts[kind] and not assist[kind] and kind ~= "SPELL_HEAL" then return end
    if not drop and (not dst or src == dst or dst == "0x0000000000000000") then return end
    local involved, helping
    for i=1,3 do
        local state = states[units[i]]
        if state.guid == src or (dst and state.guid == dst) then involved = true end
    end
    if not involved then return end
    local opposing = sf and df and ((band(sf, 0x40) ~= 0 and band(df, 0x10) ~= 0)
        or (band(sf, 0x10) ~= 0 and band(df, 0x40) ~= 0))
    -- A landed hit is evidence even on neutral mobs and training dummies.
    -- Keep reaction checks for misses and auras. Periodic ticks never enter hits.
    local both = hits[kind] or (opposing and (attempts[kind] or assist[kind]))
    if not both and (assist[kind] or kind == "SPELL_HEAL") then
        for i=1,3 do
            if states[units[i]].guid == dst and UnitAffectingCombat(units[i]) then helping = true end
        end
    end
    if not (both or helping or drop or released) then return end
    local now = GetTime()
    for i=1,3 do
        local state = states[units[i]]
        if drop and state.guid == src then
            state.deadline, state.drop = nil, true
        elseif (state.guid == src and (both or helping)) or (state.guid == dst and (both or released)) then
            state.deadline, state.off, state.drop = now + duration, now, nil
        end
    end
end

function Timer:Stop(driver)
    if self.running then
        driver:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        driver:UnregisterEvent("PLAYER_ENTERING_WORLD")
        driver:SetScript("OnEvent", nil)
        Clear()
    end
    self.running, self.custom = false, false
end

function Timer:Configure(driver, get)
    local enabled = get("combatIndicatorTimer", 0)
    local any = false
    for _, unit in ipairs(units) do
        local state = states[unit]
        state.showTimer = (enabled == 1 or enabled == true) and owner:IsCombatTimerSelected(unit)
        if state.showTimer then any = true else SetFlash(state) end
    end
    if any then
        if not self.running then
            driver:SetScript("OnEvent", OnEvent)
            driver:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
            driver:RegisterEvent("PLAYER_ENTERING_WORLD")
            self.running = true
        end
    else
        self:Stop(driver)
    end
    self.custom = states.player.showTimer or get("combatIndicatorStyle", "blizzard") == "icon"
    self.revision = (self.revision or 0) + 1
end

-- Arena pet targets are hints, never evidence of a real combat deadline.
local petClasses = {HUNTER=true, WARLOCK=true, DEATHKNIGHT=true, MAGE=true, SHAMAN=true}
local opponents, pets, targets = {}, {}, {}
for i=1,5 do
    opponents[i], pets[i], targets[i] = "arena"..i, "arenapet"..i, "arenapet"..i.."target"
end

function SarychUI.IsArenaPseudoCombat(unit, db, index)
    local cfg = db and db.combatPseudo
    if not cfg or not cfg.enabled or not db.enabled or db.enableCombatIndicator ~= 1 then return false end
    if not index then
        if select(2, IsInInstance()) ~= "arena" or not UnitExists(unit) then return false end
        for i=1,5 do
            if UnitIsUnit(unit, opponents[i]) then index=i; break end
        end
    end
    if not index or UnitIsDeadOrGhost(unit) then return false end
    local _, class = UnitClass(unit)
    if not petClasses[class] or cfg[class] == false or (class == "SHAMAN" and not cfg[class]) then return false end
    local pet, target = pets[index], targets[index]
    if not UnitExists(pet) or UnitIsDeadOrGhost(pet) then return false end
    if UnitExists(target) then
        return (UnitIsUnit(target,"player") or UnitIsUnit(target,"pet")
            or UnitPlayerOrPetInParty(target) or UnitPlayerOrPetInRaid(target)) and true or false
    end
    return cfg.casting ~= false and (UnitCastingInfo(pet) or UnitChannelInfo(pet)) and true or false
end

function SarychUI.SetCombatIndicatorPseudo(frame, pseudo)
    if (frame.combatPseudo or false) == pseudo then return end
    frame.combatPseudo = pseudo
    local pulse = frame.pulseGroup or frame.pulse
    if pseudo then
        pulse:Stop()
        frame.glow:SetAlpha(0)
    elseif not frame.combatIconStyle and frame:IsVisible() then
        pulse:Play()
    end
    frame:SetAlpha(pseudo and 0.5 or 1)
end

function Timer:UpdateOpponent(frame, unit, enabled, db)
    local real = enabled and UnitAffectingCombat(unit)
    local pseudo = enabled and not real and SarychUI.IsArenaPseudoCombat(unit, db) or false
    if pseudo and not frame.combatPseudo then
        local state = states[unit]
        SetFlash(state)
        state.deadline, state.drop = nil, nil
    end
    SarychUI.SetCombatIndicatorPseudo(frame, pseudo)
    return real or pseudo
end

-- Arena uses the same artwork independently of the unit-frame master and timer.
function SarychUI.ApplyCombatIndicatorStyle(frame, style, preview)
    local icon = style == "icon"
    if not preview and frame.combatIconStyle == icon then return end
    local changed = (frame.combatIconStyle or false) ~= icon
    local texture = frame.t or frame._icon or frame.texture
    frame.combatIconStyle = icon
    if icon then
        texture:SetTexture(iconPath)
        texture:SetTexCoord(0,1,0,1)
    else
        texture:SetTexture(atlas)
        texture:SetTexCoord(0.5,1,0,0.48)
    end
    if preview then
        if icon then
            texture:SetVertexColor(1,1,1)
            frame._glow:Hide(); frame._hlGlow:Hide()
        else
            texture:SetVertexColor(1,0.92,0.35)
            frame._glow:Show(); frame._hlGlow:Show()
        end
    elseif changed and icon then
        local pulse = frame.pulseGroup or frame.pulse
        pulse:Stop()
        frame.glow:SetAlpha(0)
        frame.glow:Hide()
    elseif changed then
        frame.glow:Show()
        local pulse = frame.pulseGroup or frame.pulse
        if not frame.combatPseudo and frame:IsVisible() then pulse:Play() end
    end
end

local timerKeys = { player="combatIndicatorPlayerTimer", target="combatIndicatorTargetTimer",
    focus="combatIndicatorFocusTimer" }

local function NewLabel(parent)
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetTextColor(1,1,1)
    return label
end

-- A fixed string width still allows proportional digits to move the separator.
-- Measure once per font size and anchor all three glyphs independently.
local function PlayerDigits(frame, font, height)
    local row = frame.combatDigits
    if not row then
        row = CreateFrame("Frame", nil, frame)
        row.seconds, row.dot, row.tenths = NewLabel(row), NewLabel(row), NewLabel(row)
        row.dot:SetText(".")
        frame.combatDigits = row
    end
    if row.timerFont == font and row.timerHeight == height then return row end
    row.timerFont, row.timerHeight = font, height
    row.seconds:SetFont(font, height, "")
    row.dot:SetFont(font, height, "")
    row.tenths:SetFont(font, height, "")
    local width = 0
    for i=0,9 do
        row.seconds:SetText(tostring(i))
        width = math.max(width, row.seconds:GetStringWidth())
    end
    width = math.ceil(width)
    local gap = math.ceil(row.dot:GetStringWidth())
    local offset = (width + gap) / 2
    row:SetSize(2 * width + gap, height)
    row.seconds:ClearAllPoints()
    row.dot:ClearAllPoints()
    row.tenths:ClearAllPoints()
    row.seconds:SetPoint("CENTER", row, "CENTER", -offset, 0)
    row.dot:SetPoint("CENTER", row, "CENTER", 0, 0)
    row.tenths:SetPoint("CENTER", row, "CENTER", offset, 0)
    return row
end

function Timer:Layout(frame, get, scale, preview, unit)
    SarychUI.ApplyCombatIndicatorStyle(frame, get("combatIndicatorStyle","blizzard"), preview)
    local text = frame.combatTime
    local enabled = get("combatIndicatorTimer",0)
    -- Elite and combo previews use the target's layout and visibility.
    if not timerKeys[unit] then unit = "target" end
    if (enabled ~= 1 and enabled ~= true) or not owner:IsCombatTimerSelected(unit) then
        if text then text:Hide() end
        return
    end
    -- Old profiles share a layout until a unit overrides each field.
    local key = timerKeys[unit]
    local pos = anchors[get(key.."Position", get("combatIndicatorTimerPosition","RIGHT"))] or anchors.RIGHT
    local size = tonumber(get(key.."Size", get("combatIndicatorTimerSize",14))) or 14
    -- BuffFrame.xml uses GameFontNormalSmall (native shadow, no outline).
    local font = GameFontNormalSmall and GameFontNormalSmall:GetFont()
    local height = math.max(6, size * scale)
    font = font or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    if unit == "player" and not preview and not frame.combatIconStyle then
        text = PlayerDigits(frame, font, height)
    else
        frame.combatLabel = frame.combatLabel or NewLabel(frame)
        text = frame.combatLabel
        text:SetFont(font, height, "")
        text:SetWidth(math.ceil(2.5 * height))
        text:SetJustifyH(pos[1] == "LEFT" and "LEFT" or pos[1] == "RIGHT" and "RIGHT" or "CENTER")
    end
    if frame.combatTime and frame.combatTime ~= text then frame.combatTime:Hide() end
    frame.combatTime, frame.timerTenths = text, nil
    text:ClearAllPoints()
    text:SetPoint(pos[1],frame,pos[2],(pos[3]+get(key.."X", get("combatIndicatorTimerX",0)))*scale,
        (pos[4]+get(key.."Y", get("combatIndicatorTimerY",0)))*scale)
    if preview then text:SetText("3.2"); text:Show() end
end

function Timer:Update(frame, unit, get)
    if not frame then return end
    if frame.timerRevision ~= self.revision then
        self:Layout(frame, get, 1, false, unit)
        frame.timerRevision = self.revision
    end
    if not self.running then return end
    local state = states[unit]
    local text = state.showTimer and frame.combatTime
    local guid, now = UnitGUID(unit), GetTime()
    if guid ~= state.guid then
        state.guid, state.deadline, state.off, state.drop = guid, nil, nil, nil
        if guid then
            for _, other in pairs(states) do
                if other.guid == guid and other.deadline and not other.off then state.deadline = other.deadline end
            end
        end
    end
    if not guid or not frame:IsShown() or frame.combatPseudo then
        SetFlash(state)
        state.off = state.off or now
        if now - state.off >= 1 then state.deadline, state.drop = nil, nil end
        if text and text:IsShown() then text:Hide() end
        return
    end
    -- Acquiring a unit already in combat tells us nothing about its last hit.
    -- Only infer a fresh countdown when we actually saw it enter combat.
    if not state.deadline and not state.drop and (unit == "player" or state.off) then
        state.deadline = now + duration
    end
    state.off = nil
    -- Keep shared GUID/assist evidence even if this unit has no visible timer.
    if not text then return end
    if state.drop then SetFlash(state); text:Hide(); return end
    local left = state.deadline and (state.deadline - now) or 0
    -- Blizzard swords already pulse. Only the custom icon shares the text flash.
    local icon = frame.combatIconStyle
    local flashing = left <= 3 and (icon or left > 0)
    SetFlash(state, icon and frame or text, flashing and FlashAlpha(now))
    if left <= 0 then
        if text:IsShown() then text:Hide() end
        return
    end
    local tenths = math.ceil(left*10)
    if frame.timerTenths ~= tenths then
        if text == frame.combatDigits then
            text.seconds:SetText(tostring(math.floor(tenths / 10)))
            text.tenths:SetText(tostring(tenths % 10))
        else
            text:SetText(string.format("%.1f", tenths/10))
        end
        frame.timerTenths = tenths
    end
    if not text:IsShown() then text:Show() end
end

