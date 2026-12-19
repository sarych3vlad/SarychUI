-- Shared countdown presentation for live cooldowns, native labels and previews.
local F = {}
SarychUI.CooldownText = F
local floor, ceil, min, max, format = math.floor, math.ceil, math.min, math.max, string.format
local ru = GetLocale and GetLocale() == "ruRU"
local day, hour, minute = ru and " д." or "d", ru and " ч." or "h", ru and "м" or "m"

-- Selective global override for native text-only countdowns. A nil result
-- keeps the owner's existing format outside this option's 1–10 minute range.
-- Read the live profile on each paint so toggles/profile switches need no reload.
function F.CompactMinutes(seconds, settings, suffix)
    settings = settings or (SarychUI.db and SarychUI.db.profile
        and SarychUI.db.profile.modules and SarychUI.db.profile.modules.cc)
    if not settings or settings.enabled == false or not settings.compactMinutes
        or type(seconds) ~= "number" or seconds < 60 or seconds >= 600 then return end
    return format("%d%s", floor(seconds / 60 + .5), suffix or minute)
end

function F.MinimumDuration(value)
    value = tonumber(value)
    -- The GCD toggle used to save 3, hiding real short ability cooldowns.
    -- Interpret that legacy value consistently without rewriting profiles.
    if value == nil or value == 3 then return 1.5 end
    return value
end

function F.IsTenthsLocationEnabled(locations, context)
    -- Checked locations are exceptions: the global switch enables tenths
    -- everywhere else, including new contexts absent from saved profiles.
    return not (locations and locations[context] == true)
end

function F.WithinDisplayLimit(seconds, settings)
    if settings.timerLimitEnabled ~= true then return true end
    local limit = max(0, min(600, tonumber(settings.timerLimit) or 0))
    return limit == 0 or seconds <= limit
end

function F.Color(seconds, settings, baseColor)
    local color = baseColor or settings.defaultColor or {1, 1, 1, 1}
    if settings.lastFiveSecondsRed and seconds > 0 and seconds <= max(1, min(30, tonumber(settings.redThreshold) or 5)) then
        return {1, 0, 0, color[4] or 1}
    end
    return color
end

-- All three settings are font heights at the reference icon width.
-- Use local UI units so a scaled parent affects its icon and label together.
function F.IconFontSize(base, width)
    return max(1, base * width / 36)
end

function F.FontSizes(settings)
    settings = settings or (SarychUI.db and SarychUI.db.profile.modules.cc) or {}
    return settings.fontSizeSmall or 14, settings.fontSizeMedium or 12, settings.fontSizeLarge or 12
end

function F.Format(seconds, settings, appearance, context)
    local color = F.Color(seconds, settings, appearance and appearance.baseColor)
    local small, medium, large = F.FontSizes(settings)
    if not F.WithinDisplayLimit(seconds, settings) then return "", color, 1, large end
    local compact = F.CompactMinutes(seconds, settings, appearance and appearance.minuteSuffix)
    if compact then
        return appearance and appearance.compactUnits and compact or (" "..compact.." "), color, 1, medium
    end
    context = (appearance and appearance.context) or context or "other"
    local threshold = max(1, min(10, tonumber(settings.tenthsThreshold) or 3))
    local tenths = settings.showTenths and F.IsTenthsLocationEnabled(settings.tenthsLocations, context)
    if not settings.showTenths and appearance and appearance.decimalThreshold then
        threshold = appearance.decimalThreshold
        tenths = true
    end
    if tenths and seconds <= threshold then
        -- Never report zero while the countdown is still running.
        return format(" %.1f ", seconds > 0 and max(.1, seconds) or 0), color, .05, small
    end
    if appearance and appearance.compactUnits then
        local size = seconds < 60 and small or seconds < 600 and medium or large
        if seconds <= 60 then
            return format(" %d ", ceil(seconds)), color, .1, size
        elseif seconds <= 3600 then
            return format("%d%s", ceil(seconds / 60), appearance.minuteSuffix or minute), color, 1, size
        end
        return format("%d%s", ceil(seconds / 3600), appearance.hourSuffix or hour), color, 60, large
    end
    if seconds >= 86400 then
        return format(" %d%s ", floor(seconds / 86400 + .5), day), color, 3600, large
    elseif seconds >= 3600 then
        return format(" %d%s ", floor(seconds / 3600 + .5), hour), color, 60, large
    elseif seconds >= 600 then
        return format(" %d%s ", floor(seconds / 60 + .5), minute), color, 10, large
    elseif seconds >= 60 then
        return format(" %d:%02d ", floor(seconds / 60), floor(seconds % 60)), color, 1, medium
    elseif seconds >= 10 then
        return format(" %02d ", floor(seconds + .5)), color, .1, small
    end
    return format(" %d ", seconds > 0 and max(1, floor(seconds + .5)) or 0), color, .1, small
end
