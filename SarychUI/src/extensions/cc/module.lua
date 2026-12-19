-- SarychUI Cooldowns and Timers extension
local min, max = math.min, math.max

local moduleName = "cc"
local module = {}

-- Register extension
SarychUI:RegisterExtension(moduleName, module)

-- Cached DB accessor
local function DB()
    return SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
end

-- Internal state
local isEnabledFlag = true
local hooksInstalled = false

-- Helpers to access settings with sane fallbacks
local function getSetting(key, default)
    local db = DB()
    if db and db[key] ~= nil then return db[key] end
    return default
end

-- Keep the existing bar settings in place so saved dimensions and profiles survive
-- the move from castbar settings to the shared GCD page.
function module:GetGCDConfig()
    local modules = SarychUI.db.profile.modules
    modules.castbar = modules.castbar or {}
    modules.castbar.gcd = modules.castbar.gcd or {}
    return modules.castbar.gcd
end

function module:IsGCDBarEnabled()
    return isEnabledFlag and getSetting("enabled", true) and self:GetGCDConfig().enabled == true
end

-- The same ray artwork and rotation are used by circular cooldowns elsewhere.
-- Only our own hosts receive textures; native protected cooldowns are untouched.
function module:PaintGCDEdge(host, anchor, remainingFraction)
    if not host.gcdEdgeTexture then
        host.gcdEdgeTexture = host:CreateTexture(nil, "OVERLAY")
        host.gcdEdgeTexture:SetBlendMode("ADD")
    end
    SarychUI.TextureCooldown.SetCircularEdge(host.gcdEdgeTexture, anchor, math.pi * 2 * remainingFraction)
    host.gcdEdgeTexture:Show()
end

local function RefreshGCDBar()
    local castbar = SarychUI.modules.castbar
    if castbar and castbar.ApplyAttackTimers then castbar:ApplyAttackTimers() end
end

local timerContexts = setmetatable({}, { __mode = "k" })
local function SizeExempt(frame, context)
    return frame and (((context or timerContexts[frame]) == "auraTracking" and getSetting("auraTrackingExempt", true))
        or (frame.__sary_partyAbility and getSetting("partyAbilitiesExempt", true))
        or (frame.__sary_personalResource and getSetting("personalResourcesExempt", true)))
end

local function WithinDisplayLimit(remaining)
    return SarychUI.CooldownText.WithinDisplayLimit(remaining, DB() or {})
end

local function ResolveFontPath(fontNameOrPath)
    if type(fontNameOrPath) == "string" and fontNameOrPath:find("\\") then
        return fontNameOrPath
    end
    if SarychUI and SarychUI.Media and SarychUI.Media.GetFont then
        local path = SarychUI.Media.GetFont(fontNameOrPath or "Friz Quadrata TT")
        if path and path ~= "" then return path end
    end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM and fontNameOrPath then
        local path = LSM:Fetch("font", fontNameOrPath, true)
        if path and path ~= "" then return path end
    end
    return "Fonts\\FRIZQT__.TTF"
end

-- Context labels and runtime routing share the same keys. Default precision
-- locations are resolved by CooldownText; disabling one never hides its timer.
module.TimerContexts = {
    "actionBars", "petBar", "forms", "spellbook", "items", "playerAuras",
    "unitAuras", "groupAuras", "auraTracking", "nameplateAuras", "trackedCooldowns", "personalResources", "arena",
    "diminishings", "petLifetime", "internalCooldowns", "castbar", "nameplateGCD", "other",
}
function module:SetTimerContext(frame, context)
    if frame then timerContexts[frame] = context end
end

function module:GetTimerContext(frame)
    -- Side table only: never write metadata onto protected Blizzard widgets.
    for _ = 1, 6 do
        if not frame then break end
        if timerContexts[frame] then return timerContexts[frame] end
        if frame.__sary_nameplateGCD then return "nameplateGCD" end
        if frame.__sary_petLifetime then return "petLifetime" end
        if frame.__sary_arenaDR then return "diminishings" end
        if frame.__sary_arenaTrinket then return "arena" end
        if frame.__sary_partyAbility then return "trackedCooldowns" end
        if frame.__sary_personalResource then return "personalResources" end
        local name = frame.GetName and frame:GetName() or ""
        if name:match("^PetActionButton") then return "petBar" end
        if name:match("^ShapeshiftButton") then return "forms" end
        if name:match("^SpellButton") then return "spellbook" end
        if name:match("^ActionButton") or name:match("^MultiBar") or name:match("^BonusActionButton")
            or name:match("^VehicleMenuBarActionButton") or name:match("^SarychUIActionButton")
            or name:match("^SarychUI_CreatedBar") then return "actionBars" end
        if name:match("^ContainerFrame") or name:match("^Character.*Slot") then return "items" end
        if name:match("^BuffButton") or name:match("^DebuffButton") or name:match("^TempEnchant") then return "playerAuras" end
        if name:match("^TargetFrame") or name:match("^FocusFrame") or name:match("^PetFrame") then return "unitAuras" end
        frame = frame.GetParent and frame:GetParent()
    end
    return "other"
end

function module:GetTimerColor(seconds, baseColor)
    return SarychUI.CooldownText.Color(seconds, DB() or {}, baseColor)
end

local function formatCooldownText(seconds, appearance, owner)
    local context = appearance and appearance.context or module:GetTimerContext(owner)
    return SarychUI.CooldownText.Format(seconds, DB() or {}, appearance, context)
end

-- Shared formatting for cooldown views (bars and icon lists).
module.FormatTime = formatCooldownText

function module:GetTimerFont(size)
    return ResolveFontPath(getSetting("font", "Friz Quadrata TT")), size or getSetting("fontSizeSmall", 14), getSetting("fontFlags", "OUTLINE")
end

-- Render into an existing native label, without registering a second cooldown
-- overlay. The owning view controls its geometry and which auras have timers;
-- icon-size/min-duration filters only apply to the generic cooldown overlay.
function module:UpdateNativeTimerText(text, remaining, appearance)
    if not isEnabledFlag or not getSetting("enabled", true) or not remaining or remaining <= 0
        or not WithinDisplayLimit(remaining) then
        text:SetText("")
        text:Hide()
        return false
    end
    local value, color, _, size = formatCooldownText(remaining, appearance)
    if appearance and appearance.trimPadding then value = value:match("^%s*(.-)%s*$") end
    text:SetText(value)
    text:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    text:Show()
    return true, color, size
end

-- Native bar/list views keep their text anchor but use the same timer settings.
-- No Cooldown widget or second countdown is created for these text-only views.
function module:UpdateTimerText(text, remaining, duration, owner, preserveAppearance, timerOptions, iconWidth)
    local size = owner:GetHeight()
    -- Periodic ticks are not cooldowns: show their short cycle through its
    -- final fraction of a second, while retaining the shared text settings.
    local periodic = timerOptions and timerOptions.periodic
    -- Diminished control effects can be shorter than the global cooldown.
    local context = timerOptions and timerOptions.context
    local allowed = isEnabledFlag and getSetting("enabled", true)
        and remaining > 0
        and WithinDisplayLimit(remaining)
        and (periodic or context == "auraTracking" or duration > SarychUI.CooldownText.MinimumDuration(getSetting("minDuration")))
    local plateExempt = timerOptions and timerOptions.context == "nameplateAuras"
        and getSetting("nameplateAurasExempt", true)
    if allowed and not plateExempt and not SizeExempt(owner, context) then
        allowed = size >= getSetting("minIconSize", 23)
            and owner:GetEffectiveScale() / UIParent:GetEffectiveScale() >= getSetting("minScale", 0.5)
    end
    if not allowed then text:Hide(); return false end
    local value, color, _, fontSize = formatCooldownText(remaining, timerOptions, owner)
    if preserveAppearance and iconWidth then
        -- Adjacent labels keep the view's typeface and color. The row can be
        -- much wider than its icon, so the view supplies the icon width.
        local height = SarychUI.CooldownText.IconFontSize(fontSize, iconWidth)
        if text._ccSize ~= height then
            text:SetTextHeight(height)
            text._ccSize = height
        end
    elseif not preserveAppearance then
        local font, _, flags = self:GetTimerFont(fontSize)
        local adjustedSize = SarychUI.CooldownText.IconFontSize(fontSize, iconWidth or owner:GetWidth())
        if text._ccFont ~= font or text._ccSize ~= adjustedSize or text._ccFlags ~= flags then
            text:SetFont(font, adjustedSize, flags)
            text._ccFont, text._ccSize, text._ccFlags = font, adjustedSize, flags
        end
        text:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    end
    text:SetText(value)
    text:Show()
    return true
end

-- State stays off the cooldown widget. Writing fields, children or scripts onto
-- a Blizzard cooldown taints the parent action button, and combat Show/Hide is
-- then blocked as SarychUI.
local ccState = setmetatable({}, { __mode = "k" })
local activeCountdowns = setmetatable({}, { __mode = "k" })
local actionCountdowns = setmetatable({}, { __mode = "k" })
local freeCountdownHosts = {}
local freeGCDEdgeHosts = {}

-- Addon folder names are stable profile keys; titles are only display labels.
-- The client discovers installed addons at startup, including load-on-demand ones.
local timerAddons
local ignoredTimerFamilies = {
    sarychui = true, wcollections = true, atlasloot = true,
    details = true, awesomecvar = true,
}
function module:GetTimerAddons()
    if timerAddons then return timerAddons end
    local list, families = {}, {}
    if not GetNumAddOns or not GetAddOnInfo then return list end
    for _, addon in ipairs(SarychUI.AddonGrouping.GetInstalled()) do
        local family = addon.family
        if not ignoredTimerFamilies[family:lower()] then
            local entry = families[family]
            if not entry then
                entry = { name = family, title = family }
                families[family] = entry
                list[#list + 1] = entry
            end
            if addon.name == family then entry.title = addon.title end
        end
    end
    table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
    timerAddons = list
    return list
end

local function NamedAddonOwner(frame)
    for _ = 1, 12 do
        if not frame or frame == UIParent then break end
        -- Explicit SUI contexts take precedence over a foreign ancestor.
        if timerContexts[frame] or frame.__sary_partyAbility or frame.__sary_arenaTrinket
            or frame.__sary_arenaDR or frame.__sary_petLifetime or frame.__sary_nameplateGCD then return "SarychUI" end
        local name = frame.GetName and frame:GetName()
        if name then
            if name:lower():match("^sarychui") then return "SarychUI" end
            local addon = SarychUI.AddonGrouping.FindByName(name)
            if addon then return addon.family end
        end
        frame = frame.GetParent and frame:GetParent()
    end
end

local function CaptureAddonOwner(frame, state)
    local parent = frame.GetParent and frame:GetParent()
    if state.addonOwner ~= nil and state.addonParent == parent then return end
    module:GetTimerAddons()
    local owner = NamedAddonOwner(frame)
    if not owner and module:GetTimerContext(frame) ~= "other" then owner = "SarychUI" end
    if not owner and debugstack then
        -- Anonymous icons (notably WeakAuras) have no useful frame name.
        -- Inspect only their first live SetCooldown call, never the render loop.
        -- Skip shared libraries: their install folder need not own the widget.
        local stack = debugstack(2, 20, 0) or ""
        for line in stack:gmatch("[^\n]+") do
            local path = line:gsub("\\", "/"):lower()
            if not path:find("/extensions/cc/module.lua", 1, true)
                and not path:find("/libs/", 1, true) and not path:find("/lib/", 1, true)
                and not path:find("/libraries/", 1, true) then
                local addon = SarychUI.AddonGrouping.FindInPath(path)
                if addon then owner = addon.family end
                if owner then break end
            end
        end
    end
    -- Unknown/Blizzard widgets keep the existing behavior. Cache misses too.
    state.addonOwner, state.addonParent = owner or false, parent
end

local function AddonTimerAllowed(state)
    local settings = getSetting("addonTimers", {})
    -- Listed third-party families require explicit opt-in in the active profile.
    return not state.addonOwner or ignoredTimerFamilies[state.addonOwner:lower()]
        or settings[state.addonOwner] == true
end

local function State(frame)
    local state = ccState[frame]
    if not state then
        state = {}
        ccState[frame] = state
    end
    return state
end

local function HideCountdown(state)
    if state.text then state.text:Hide() end
    if state.host then state.host:Hide() end
end

local function ClearCountdown(state, frame)
    if frame then activeCountdowns[frame] = nil end
    state.start = nil
    state.duration = nil
    state.nextUpdate = nil
    HideCountdown(state)
    if state.edgeHost then state.edgeHost:Hide() end
end

-- One widget can opt out of both native capture and explicit notifications.
-- Keep the flag off protected ActionButtonTemplate regions.
function module:SetTimerSuppressed(frame, suppressed)
    local state = State(frame)
    state.timerSuppressed = suppressed
    if suppressed then ClearCountdown(state, frame) end
end

local ensureText

local function SetCountdownFont(frame, state, text, base)
    -- Native overlays may be parented to UIParent. Convert the sweep's
    -- width to the text host's units exactly once, including button scale.
    local width = frame:GetWidth() * (frame:GetEffectiveScale() / state.host:GetEffectiveScale())
    local size = SarychUI.CooldownText.IconFontSize(base, width)
    local path, _, flags = module:GetTimerFont(base)
    if not state.text or state.fontPath ~= path or state.fontSize ~= size or state.fontFlags ~= flags then
        text:SetFont(path, size, flags)
        state.fontPath, state.fontSize, state.fontFlags = path, size, flags
    end
end

local function SyncCountdownLayer(frame, state)
    if not state.host then return end
    -- Every countdown stays in its cooldown's strata, directly above the sweep.
    -- Raising ordinary aura timers to HIGH makes them cover Blizzard windows.
    local strata = frame:GetFrameStrata() or "MEDIUM"
    -- Bag slots can be raised when an item moves. Track their current level
    -- independently of the text refresh interval (up to 10 seconds).
    local level = (frame:GetFrameLevel() or 0) + 1
    if state.host:GetFrameStrata() ~= strata then
        state.host:SetFrameStrata(strata)
    end
    if state.host:GetFrameLevel() ~= level then
        state.host:SetFrameLevel(level)
    end
end

local function CountdownTextureAlpha(frame, owner)
    -- Countdown text lives on UIParent to avoid tainting protected cooldowns.
    -- It must mirror the button's inherited alpha (including side-bar fades).
    if not (frame.__sary_partyAbility or frame.__sary_arenaTrinket or frame.__sary_arenaDR) then
        return SarychUI.Frameworks.VisibleAlpha(owner)
    end
    local texture = owner.texture or (owner.Icon and owner.Icon.Texture)
    if texture and texture.GetEffectiveAlpha then return texture:GetEffectiveAlpha() end
    local alpha = texture and texture.GetAlpha and texture:GetAlpha() or 1
    if owner.GetEffectiveAlpha then return alpha * owner:GetEffectiveAlpha() end
    return alpha * (owner:GetAlpha() or 1)
end

local function UpdateGCDEdge(frame, state, now)
    if not isEnabledFlag or not getSetting("gcdEdge", false) or not state.start or state.duration > 1.5 then
        if state.edgeHost then state.edgeHost:Hide() end
        return
    end
    local owner = frame:GetParent()
    local context = module:GetTimerContext(frame)
    local alpha = owner and SarychUI.Frameworks.VisibleAlpha(owner) or 0
    local visible = alpha > 0 and state.start + state.duration > now
        and (context == "actionBars" or context == "petBar" or context == "forms")
        and frame:IsVisible()
        and not frame.__sary_cc_noCount and not frame.__sary_controlAura
        and AddonTimerAllowed(state)
    if not visible then
        if state.edgeHost then state.edgeHost:Hide() end
        return
    end
    local host = state.edgeHost
    if not host then
        host = table.remove(freeGCDEdgeHosts) or CreateFrame("Frame", nil, UIParent)
        host:ClearAllPoints()
        host:SetAllPoints(frame)
        host:EnableMouse(false)
        state.edgeHost = host
    end
    local strata, level = frame:GetFrameStrata(), frame:GetFrameLevel() + 1
    if host:GetFrameStrata() ~= strata then host:SetFrameStrata(strata) end
    if host:GetFrameLevel() ~= level then host:SetFrameLevel(level) end
    if host:GetAlpha() ~= alpha then host:SetAlpha(alpha) end
    module:PaintGCDEdge(host, host, min(1, (state.start + state.duration - now) / state.duration))
    host:Show()
end

-- Per-frame update
-- Group aura slots can shrink without changing the cooldown clock. Check
-- their current icon size independently of the text refresh interval.
local function GroupIconTooSmall(frame, owner)
    if not owner then return false end
    if timerContexts[frame] ~= "groupAuras" then
        if not frame.__sary_partyAbility or SizeExempt(frame) then return false end
    end
    local limit = getSetting("minIconSize", 23)
    return owner:GetWidth() < limit or owner:GetHeight() < limit
end

local function cooldown_OnUpdate(frame, elapsed, now)
    local state = ccState[frame]
    local textObj = state and state.text
    if not state or not state.start then return end
    local remain = state.start + state.duration - now
    if remain <= 0 then
        ClearCountdown(state, frame)
        return
    end
    local owner = frame:GetParent()
    -- A valid action slot has its own cooldown clock. The swipe can still
    -- be hidden after a panel reveal; never Show() it from the text driver.
    local textureAlpha = owner and (state.attached and 1 or CountdownTextureAlpha(frame, owner)) or 0
    if not isEnabledFlag or textureAlpha <= 0 or frame.__sary_cc_noCount
        or (not state.action and frame.IsVisible and not frame:IsVisible())
        or not AddonTimerAllowed(state)
        or GroupIconTooSmall(frame, owner)
        or not WithinDisplayLimit(remain)
        or (state.native and frame.noCooldownCount) then
        if state.host and state.host:IsShown() then HideCountdown(state) end
        state.nextUpdate = 0
        return
    end

    SyncCountdownLayer(frame, state)
    if state.host and state.host:GetAlpha() ~= textureAlpha then state.host:SetAlpha(textureAlpha) end

    state.nextUpdate = (state.nextUpdate or 0) - elapsed
    if state.nextUpdate > 0 then return end

    -- Short control effects (including DR) are not global cooldowns.
    if not frame.__sary_controlAura and state.duration <= SarychUI.CooldownText.MinimumDuration(getSetting("minDuration")) then
        HideCountdown(state)
        state.nextUpdate = 0
        return
    end

    if not SizeExempt(frame) then
        local minIconSize = getSetting("minIconSize", 23)
        -- Dedicated nameplate GCD icons are intentionally compact (22 by
        -- default). Their visibility follows the GCD toggle, not this generic
        -- small-icon filter; scale and the other timer settings still apply.
        if not frame.__sary_nameplateGCD and (frame:GetWidth() < minIconSize or frame:GetHeight() < minIconSize) then
            HideCountdown(state)
            state.nextUpdate = 0
            return
        end

        local minScale = getSetting("minScale", 0.5)
        if (frame:GetEffectiveScale() / UIParent:GetEffectiveScale()) < minScale then
            HideCountdown(state)
            state.nextUpdate = 0
            return
        end
    end

    local displayText, color, interval, fontSize = formatCooldownText(remain, nil, frame)
    if textObj then
        SetCountdownFont(frame, state, textObj, fontSize)
    else
        textObj = ensureText(frame, fontSize, textureAlpha)
        if not textObj then
            state.nextUpdate = 0
            return
        end
    end
    if state.displayText ~= displayText then
        textObj:SetText(displayText)
        state.displayText = displayText
    end
    local alpha = color[4] or 1
    local red, green, blue = color[1], color[2], color[3]
    if state.colorR ~= red or state.colorG ~= green or state.colorB ~= blue or state.colorA ~= alpha then
        textObj:SetTextColor(red, green, blue, alpha)
        state.colorR, state.colorG, state.colorB, state.colorA = red, green, blue, alpha
    end
    SyncCountdownLayer(frame, state)
    -- Keep local text alpha at one; the host mirrors the icon texture alpha.
    if textObj:GetAlpha() ~= 1 then textObj:SetAlpha(1) end
    state.host:Show()
    textObj:Show()

    state.nextUpdate = interval
end

ensureText = function(frame, fontSize, textureAlpha)
    local state = State(frame)
    if state.text then return state.text end
    if frame.__sary_cc_noCount then return nil end

    local parent = frame:GetParent()

    -- Owned, unprotected icons carry text anchored to their cooldown. Parent
    -- it to the icon so hiding/dimming only the sweep (e.g. DR) does not dim
    -- the digits. Blizzard widgets retain the detached, non-tainting path.
    state.attached = (frame.__sary_partyAbility or frame.__sary_arenaTrinket or frame.__sary_arenaDR or frame.__sary_petLifetime or frame.__sary_nameplateGCD)
        and not (frame.IsProtected and frame:IsProtected()) or false
    local hostParent = state.attached and parent or UIParent
    local host = state.host or table.remove(freeCountdownHosts)
    if not host then
        host = CreateFrame("Frame", nil, hostParent)
        host.countdownText = host:CreateFontString(nil, "OVERLAY")
    elseif host:GetParent() ~= hostParent then
        host:SetParent(hostParent)
    end
    host:ClearAllPoints()
    host:SetAllPoints(frame)
    host:SetAlpha(state.attached and 1 or textureAlpha or 1)
    host:EnableMouse(false)
    state.host = host
    SyncCountdownLayer(frame, state)

    local text = host.countdownText
    text:ClearAllPoints()
    text:SetPoint("CENTER", host, "CENTER", 0, 1)
    text:SetAlpha(1)

    SetCountdownFont(frame, state, text, fontSize)
    -- A newly created FontString has no inherited font in the 3.3.5 client.
    text:SetText("")

    local color = getSetting("defaultColor", {1, 1, 1, 1})
    text:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    text:SetWidth(0) -- Let large icons display the complete value on one line.
    text:SetJustifyH("CENTER")

    state.text = text
    return text
end

-- Central SetCooldown bridge
local COOLDOWN_CLOCK_WRAP = 2^32 / 1000
local function handleSetCooldown(frame, start, duration, enable, native)
	if not frame then return end
    local state = State(frame)
    if state.timerSuppressed then return end
    state.native = native and true or nil
    state.nativeCaptureSkipped = nil
    if enable == 0 or type(start) ~= "number" or type(duration) ~= "number"
        or start == 0 or duration <= 0 then
        ClearCountdown(state, frame)
        return
    end
    local now = GetTime()
    -- A cooldown begun before the current uptime can have a negative start.
    -- The client may expose it as unsigned milliseconds (about 49.7 days ahead).
    -- Unwrap the timestamp only; actual multi-day durations remain unchanged.
    if start > now + COOLDOWN_CLOCK_WRAP / 2 then
        start = start - COOLDOWN_CLOCK_WRAP
    end
    if start + duration <= now then
        ClearCountdown(state, frame)
        return
    end
    activeCountdowns[frame] = state
    if state.start ~= start or state.duration ~= duration then
        state.start = start
        state.duration = duration
        state.nextUpdate = 0
    end
    return state
end

-- Observe the shared native method, not CooldownFrame_SetTimer or individual
-- protected widgets. The hook only records data in our side table; rendering
-- happens later on the driver, after Blizzard finishes its Show/Hide updates.
local nativeCaptureInstalled = false
local function InstallNativeCapture()
    if nativeCaptureInstalled or not hooksecurefunc then return end
    local sample = _G.ActionButton1Cooldown
    local meta = sample and getmetatable(sample)
    local methods = meta and meta.__index
    if type(methods) ~= "table" or type(methods.SetCooldown) ~= "function" then return end
    hooksecurefunc(methods, "SetCooldown", function(frame, start, duration)
        -- Owners with their own timer can opt out. Explicit SarychUI_NotifyCooldown
        -- calls remain authoritative for SUI views that deliberately use this flag.
        if frame.noCooldownCount or frame.__sary_cc_noCount then
            local state = ccState[frame]
            if state then state.nativeCaptureSkipped = true end
            return
        end
        local state = handleSetCooldown(frame, start, duration, 1, true)
        if state then CaptureAddonOwner(frame, state) end
    end)
    nativeCaptureInstalled = true
end

local BAR_PREFIXES = {
    "ActionButton",
    "MultiBarBottomLeftButton",
    "MultiBarBottomRightButton",
    "MultiBarLeftButton",
    "MultiBarRightButton",
    "BonusActionButton",
    "VehicleMenuBarActionButton",
}

local INVENTORY_SLOT_NAMES = {
    "AmmoSlot", "HeadSlot", "NeckSlot", "ShoulderSlot", "ShirtSlot",
    "ChestSlot", "WaistSlot", "LegsSlot", "FeetSlot", "WristSlot",
    "HandsSlot", "Finger0Slot", "Finger1Slot", "Trinket0Slot",
    "Trinket1Slot", "BackSlot", "MainHandSlot", "SecondaryHandSlot",
    "RangedSlot", "TabardSlot",
}
local inventorySlotIDs = {}
local function ActionIdentity(button)
    local framework = SarychUI.ActionBars
    local stored = framework and framework.storedButtons and framework.storedButtons[button]
    if stored then return stored.enabled and stored.get() or nil end
    return button and button.action
end
local function CaptureActionButton(button, cooldown)
    if not cooldown then return end
    local state = State(cooldown)
    module:SetTimerContext(cooldown, "actionBars")
    state.button = button
    actionCountdowns[cooldown] = button and state or nil
    local action = ActionIdentity(button)
    if state.action ~= action then
        ClearCountdown(state, cooldown)
        state.action = action
    end
    local framework = SarychUI.ActionBars
    if framework and framework.storedButtons and framework.storedButtons[button] then
        local start, duration, enable = 0, 0, 0
        if action then start, duration, enable = framework:GetButtonCooldown(button) end
        handleSetCooldown(cooldown, start, duration, enable, true)
    elseif button and button.action and button.action > 0 and GetActionCooldown then
        local start, duration, enable = GetActionCooldown(button.action)
        -- The action API is authoritative. A reset can turn a long cooldown
        -- into zero (or only the GCD) before its old end time is reached.
        handleSetCooldown(cooldown, start, duration, enable, true)
    else
        handleSetCooldown(cooldown, 0, 0)
    end
end

local function CaptureCooldownSources(reconstructSpellbook)
    if not isEnabledFlag then return end
    for p = 1, #BAR_PREFIXES do
        local prefix = BAR_PREFIXES[p]
        for i = 1, 12 do
            local button = _G[prefix .. i]
            local cooldown = _G[prefix .. i .. "Cooldown"]
            CaptureActionButton(button, cooldown)
        end
    end
    for i = 1, 120 do
        local button = _G["SarychUIActionButton" .. i]
        if button then
            CaptureActionButton(button, button.cooldown or button.Cooldown
                or _G["SarychUIActionButton" .. i .. "Cooldown"])
        end
    end
    for _, button in ipairs(SarychUI.ActionBars and SarychUI.ActionBars.extraButtons or {}) do
        CaptureActionButton(button, button.cooldown or _G[button:GetName() .. "Cooldown"])
    end
    local bars = SarychUI and SarychUI.FrostAtomBars
    if bars and bars.IsActive and bars.IsActive() and bars.ForEachStyledButton then
        bars.ForEachStyledButton(function(button)
            if button then
                local name = button.GetName and button:GetName()
                CaptureActionButton(button, button.cooldown or button.Cooldown
                    or (name and _G[name .. "Cooldown"]))
            end
        end)
    end
    for i = 1, 10 do
        local petCooldown = _G["PetActionButton" .. i .. "Cooldown"]
        if petCooldown and GetPetActionCooldown then
            local start, duration, enable = GetPetActionCooldown(i)
            handleSetCooldown(petCooldown, start, duration, enable, true)
        end
        local formCooldown = _G["ShapeshiftButton" .. i .. "Cooldown"]
        if formCooldown and GetShapeshiftFormCooldown then
            local start, duration, enable = GetShapeshiftFormCooldown(i)
            handleSetCooldown(formCooldown, start, duration, enable, true)
        end
    end
    -- Reconstruct a book that was painted before CC loaded/enabled. Subsequent
    -- page/rank/pet-book updates are covered by the shared SetCooldown hook.
    if SpellBookFrame and SpellBookFrame:IsShown() and SpellBook_GetSpellID and GetSpellCooldown then
        for i = 1, (SPELLS_PER_PAGE or 12) do
            local button = _G["SpellButton" .. i]
            local cooldown = _G["SpellButton" .. i .. "Cooldown"]
            if button and cooldown then
                local id = SpellBook_GetSpellID(button:GetID())
                if id and button:IsShown() and cooldown:IsShown() then
                    local state = ccState[cooldown]
                    -- Native button painting already captured positive values.
                    -- Rebuild on settings/enable, missing capture, or an owner
                    -- opt-out that skipped an intervening native update.
                    if reconstructSpellbook or not nativeCaptureInstalled or not state
                        or not state.native or not state.start or state.nativeCaptureSkipped then
                        local start, duration, enable = GetSpellCooldown(id, SpellBookFrame.bookType)
                        handleSetCooldown(cooldown, start, duration, enable, true)
                    end
                else
                    handleSetCooldown(cooldown, 0, 0)
                end
            end
        end
    end
    if GetInventoryItemCooldown and GetInventorySlotInfo then
        local icd = InternalCooldownsEnabled and LibStub and LibStub("LibInternalCooldowns-1.1", true)
        for i = 1, #INVENTORY_SLOT_NAMES do
            local name = INVENTORY_SLOT_NAMES[i]
            local button = _G["Character" .. name]
            local cooldown = button and (_G["Character" .. name .. "Cooldown"] or button.Cooldown)
            if cooldown then
                local slotID = inventorySlotIDs[name]
                if not slotID then
                    slotID = GetInventorySlotInfo(name)
                    inventorySlotIDs[name] = slotID
                end
                if slotID then
                    local start, duration, enable
                    if icd and icd.GetInventoryItemCooldown and (slotID == 13 or slotID == 14) then
                        start, duration, enable = icd:GetInventoryItemCooldown("player", slotID)
                    else
                        start, duration, enable = GetInventoryItemCooldown("player", slotID)
                    end
                    handleSetCooldown(cooldown, start, duration, enable, true)
                end
            end
        end
    end
end

-- Blizzard updates these cooldowns through CooldownFrame_SetTimer. Read the
-- aura data after its frame update without hooking that shared timer function.
local function CaptureFrameAuras(frame)
    if not isEnabledFlag or (frame ~= TargetFrame and frame ~= FocusFrame) then return end
    local unit = frame.unit
    local frameName = frame:GetName()
    if not unit or not frameName then return end

    local function Capture(kind, count, getter)
        for i = 1, count do
            local button = _G[frameName .. kind .. i]
            local cooldown = _G[frameName .. kind .. i .. "Cooldown"]
            if cooldown then
                if button and button:IsShown() then
                    local _, _, icon, _, _, duration, expirationTime = getter(unit, button:GetID())
                    if icon and duration and duration > 0 and expirationTime then
                        handleSetCooldown(cooldown, expirationTime - duration, duration, 1, true)
                    else
                        handleSetCooldown(cooldown, 0, 0)
                    end
                else
                    handleSetCooldown(cooldown, 0, 0)
                end
            end
        end
    end

    Capture("Buff", MAX_TARGET_BUFFS or 32, UnitBuff)
    Capture("Debuff", MAX_TARGET_DEBUFFS or 16, UnitDebuff)
end

local driver = CreateFrame("Frame")
local activeCheckElapsed = 0
driver:Hide()
driver:SetScript("OnEvent", function(self)
    self.refreshPending = self.refreshPending or true
end)
driver:SetScript("OnUpdate", function(_, elapsed)
    if driver.refreshPending then
        local reconstructSpellbook = driver.refreshPending == "reconstructSpellbook"
        driver.refreshPending = nil
        CaptureCooldownSources(reconstructSpellbook)
    end
    activeCheckElapsed = activeCheckElapsed + elapsed
    local refreshActions = activeCheckElapsed >= 0.5
    if refreshActions then
        activeCheckElapsed = 0
    end
    for frame, state in pairs(actionCountdowns) do
        -- Keep the per-frame page/form guard, including idle action slots.
        if refreshActions or state.action ~= ActionIdentity(state.button) then
            CaptureActionButton(state.button, frame)
        end
    end
    if next(activeCountdowns) then
        local now = GetTime()
        for frame, state in pairs(activeCountdowns) do
            cooldown_OnUpdate(frame, elapsed, now)
            UpdateGCDEdge(frame, state, now)
        end
    end
end)

-- Explicit notifications also support custom widgets that do not use the native
-- Cooldown prototype. API reads recover native buttons already running at startup.
function SarychUI_NotifyCooldown(frame, start, duration, enable, context)
    if context then module:SetTimerContext(frame, context) end
    local state = handleSetCooldown(frame, start, duration, enable)
    if state and (context == "groupAuras" or frame.__sary_partyAbility) and GroupIconTooSmall(frame, frame:GetParent()) then
        HideCountdown(state)
        state.nextUpdate = 0
    end
end

-- Transient cooldown owners can drop their widget without leaving an anchored
-- text host behind for every proc.
function SarychUI_ReleaseCooldown(frame)
    local state = frame and ccState[frame]
    if not state then return end
    ClearCountdown(state, frame)
    if state.edgeHost then
        state.edgeHost:ClearAllPoints()
        freeGCDEdgeHosts[#freeGCDEdgeHosts + 1] = state.edgeHost
    end
    if state.host then
        state.host:ClearAllPoints()
        if state.host:GetParent() ~= UIParent then state.host:SetParent(UIParent) end
        freeCountdownHosts[#freeCountdownHosts + 1] = state.host
    end
    timerContexts[frame] = nil
    ccState[frame] = nil
    actionCountdowns[frame] = nil
end

local function installHooks()
    InstallNativeCapture()
    if hooksInstalled then return end
    hooksInstalled = true
    for _, event in ipairs({
        "ACTIONBAR_UPDATE_COOLDOWN", "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED",
        "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_COOLDOWN",
        "PET_BAR_UPDATE_COOLDOWN", "SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN",
        "UNIT_INVENTORY_CHANGED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_ENTERING_WORLD",
        "PLAYER_LOGIN", "PET_BAR_UPDATE", "UNIT_PET", "UPDATE_SHAPESHIFT_FORMS", "SPELLS_CHANGED",
    }) do
        driver:RegisterEvent(event)
    end
    if TargetFrame_UpdateAuras then
        hooksecurefunc("TargetFrame_UpdateAuras", CaptureFrameAuras)
    end
    if FocusFrame_UpdateAuras then
        hooksecurefunc("FocusFrame_UpdateAuras", CaptureFrameAuras)
    end
    driver:Show()
end

-- Capture initial cooldown updates before PLAYER_LOGIN enables the extension.
-- This never creates text or modifies the Blizzard frame while CC is disabled.
InstallNativeCapture()

function module:ApplySettings()
    isEnabledFlag = DB() and DB().enabled ~= false
    RefreshGCDBar()
    if hooksInstalled then
        if isEnabledFlag then
            driver.refreshPending = "reconstructSpellbook"
            driver:Show()
        else
            driver:Hide()
        end
    end
    for _, state in pairs(ccState) do
        state.nextUpdate = 0
        if state.edgeHost and (not isEnabledFlag or not getSetting("gcdEdge", false)) then state.edgeHost:Hide() end
        if not isEnabledFlag or not AddonTimerAllowed(state)
            or (state.start and not WithinDisplayLimit(state.start + state.duration - GetTime())) then
            HideCountdown(state)
        end
    end
    -- Invite / arena countdown UI lives here; runtime stays in tools.
    local tools = SarychUI and SarychUI.modules and SarychUI.modules
    if tools then
        if SarychUI.modules.cc.ApplyInviteCountdown then SarychUI.modules.cc:ApplyInviteCountdown() end
        if SarychUI.modules.cc.ApplyArenaCountdown then SarychUI.modules.cc:ApplyArenaCountdown() end
    end
end

function module:Enable()
    isEnabledFlag = true
    installHooks()
    driver:Show()
    self:ApplySettings()
end

function module:Disable()
    isEnabledFlag = false
    RefreshGCDBar()
    driver:Hide()
    for _, state in pairs(ccState) do
        HideCountdown(state)
        if state.edgeHost then state.edgeHost:Hide() end
        state.nextUpdate = 0
    end

    -- Invite / arena countdown follow cc enable state.
    local tools = SarychUI and SarychUI.modules and SarychUI.modules
    if tools then
        if SarychUI.modules.cc.DisableInviteCountdown then SarychUI.modules.cc:DisableInviteCountdown() end
        if SarychUI.modules.cc.DisableArenaCountdown then SarychUI.modules.cc:DisableArenaCountdown() end
    end
end


