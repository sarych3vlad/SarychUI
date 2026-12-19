-- Native WoW cooldown sweeps. The caller owns the clock, styling and expiry.
-- Keep state on the addon's icon, never on a protected Blizzard button.
local Sweep = {}
SarychUI.CooldownSweep = Sweep

local function Notify(frame, start, duration, enabled, context)
    if SarychUI_NotifyCooldown then
        SarychUI_NotifyCooldown(frame, start, duration, enabled, context)
    end
end

-- Pass the original enable flag through, including disabled item cooldowns.
function Sweep.Set(frame, start, duration, enabled, context)
    CooldownFrame_SetTimer(frame, start, duration, enabled)
    Notify(frame, start, duration, enabled, context)
end

function Sweep.Clear(frame, context)
    Sweep.Set(frame, 0, 0, 0, context)
end

function Sweep.Release(frame, context)
    CooldownFrame_SetTimer(frame, 0, 0, 0)
    if SarychUI_ReleaseCooldown then
        SarychUI_ReleaseCooldown(frame)
    else
        Notify(frame, 0, 0, 0, context)
    end
end

-- A hidden/reused widget can need its visibility restored without a new swipe.
function Sweep.Restore(frame, active)
    if active then
        if frame.Show and (not frame.IsShown or not frame:IsShown()) then frame:Show() end
    elseif frame.Hide and (not frame.IsShown or frame:IsShown()) then
        frame:Hide()
    end
end

-- Auras use a reversed sweep. The shared text renderer may be enabled in the
-- middle of a cooldown, so notify it even when the native timer is unchanged.
function Sweep.SetIcon(icon, start, duration, reverse)
    if not start or not duration or duration <= 0 then start, duration = nil, nil end
    local frame = icon.cooldown
    icon._cooldownEnd = start and start + duration or nil
    reverse = reverse == true
    if icon.timerReverse ~= reverse then
        if frame.SetReverse then frame:SetReverse(reverse) end
        icon.timerReverse = reverse
    end
    local enabled = start and 1 or 0
    Notify(frame, start or 0, duration or 0, enabled)
    if icon.timerStart == start and icon.timerDuration == duration then
        Sweep.Restore(frame, start ~= nil)
        return
    end
    CooldownFrame_SetTimer(frame, start or 0, duration or 0, enabled)
    icon.timerStart, icon.timerDuration = start, duration
end

-- Previews draw their own labels. Use a partial cycle unless given a full duration.
function Sweep.Preview(frame, now, remaining, duration)
    if not remaining or remaining <= 0 then frame:Hide(); return nil end
    duration = duration or remaining * 1.35
    frame:Show()
    frame:SetCooldown(now - (duration - remaining), duration)
    return now + remaining
end
