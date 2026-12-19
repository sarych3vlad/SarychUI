local SuiTimer = select(2, ...).Compat.Timer
-- SarychUI Frame Module
-- Integrates former sarFrame behaviors under SarychUI framework

local select = select
local format = string.format

local moduleName = "frame"
local module = {}

-- Register module
SarychUI:RegisterModule(moduleName, module)

-- Embed Ace libraries
local AceEvent = LibStub("AceEvent-3.0")
local AceTimer = LibStub("AceTimer-3.0")
local AceHook = LibStub("AceHook-3.0")
local AceBucket = LibStub("AceBucket-3.0")

AceEvent:Embed(module)
AceTimer:Embed(module)
AceHook:Embed(module)
AceBucket:Embed(module)

-- Local references
local L = SarychUI.L

-- Local variables
local defaultPositions = {}

-- Font settings
local percentFontSize = 10.5
local defaultFontPath, defaultFontHeight, defaultFontFlags = GameFontNormalSmall:GetFont()
local targetPercentOffsetX, targetPercentOffsetY = -8, 0
local focusPercentOffsetX, focusPercentOffsetY = -8, 0

-- LibSharedMedia for fonts
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

-- Combat indicator variables
local CTT, CFT, CTP
local isRogue = select(2, UnitClass("player")) == "ROGUE"
-- Cache last positions to avoid unnecessary updates
local lastCombatIndicatorPositions = {
    target = { x = nil, y = nil },
    focus = { x = nil, y = nil },
    player = { x = nil, y = nil }
}

-- === ALT show/hide for HP/MP text (Blizzard-safe state machine) ===

-- Перечисляем бары для управления
local bars = {
    PlayerFrameHealthBar, PlayerFrameManaBar,
    TargetFrameHealthBar, TargetFrameManaBar,
    PetFrameHealthBar, PetFrameManaBar,
    FocusFrameHealthBar, FocusFrameManaBar,
}

-- Для надёжности: в некоторых билдах бары также доступны как поля frame.healthbar/manabar
local function NormalizeBars()
    if not PlayerFrameHealthBar and PlayerFrame and PlayerFrame.healthbar then
        PlayerFrameHealthBar = PlayerFrame.healthbar
    end
    if not PlayerFrameManaBar and PlayerFrame and PlayerFrame.manabar then
        PlayerFrameManaBar = PlayerFrame.manabar
    end
    if not TargetFrameHealthBar and TargetFrame and TargetFrame.healthbar then
        TargetFrameHealthBar = TargetFrame.healthbar
    end
    if not TargetFrameManaBar and TargetFrame and TargetFrame.manabar then
        TargetFrameManaBar = TargetFrame.manabar
    end
    if not PetFrameHealthBar and PetFrame and PetFrame.healthbar then
        PetFrameHealthBar = PetFrame.healthbar
    end
    if not PetFrameManaBar and PetFrame and PetFrame.manabar then
        PetFrameManaBar = PetFrame.manabar
    end
    if not FocusFrameHealthBar and FocusFrame and FocusFrame.healthbar then
        FocusFrameHealthBar = FocusFrame.healthbar
    end
    if not FocusFrameManaBar and FocusFrame and FocusFrame.manabar then
        FocusFrameManaBar = FocusFrame.manabar
    end
    -- Обновляем список баров после нормализации
    bars = {
        PlayerFrameHealthBar, PlayerFrameManaBar,
        TargetFrameHealthBar, TargetFrameManaBar,
        PetFrameHealthBar, PetFrameManaBar,
        FocusFrameHealthBar, FocusFrameManaBar,
    }
end

-- Состояния по каждому бару: bar -> {alt=false, hover=false, combat=false, shown=false}
local st = setmetatable({}, { __mode = "k" })

-- Helper function to get settings - always reads active profile (no cached db).
local function GetSetting(key, default)
    local db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile(moduleName)
        or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])
    if db and db[key] ~= nil then
        return db[key]
    end
    return default
end

local function SettingOn(key, default)
    local v = GetSetting(key, default)
    return v == 1 or v == true
end

function module:IsFrameLayoutEnabled(frameId)
    return SettingOn(frameId .. "LayoutEnabled", 1)
end

function module:IsCombatSectionEnabled(section)
    if section == "focusCombo" then return SettingOn("enableFocusComboPoints", 0) end
    local flags = GetSetting("combatIndicatorSections", {})
    return flags[section] ~= false and flags[section] ~= 0
end

-- Missing entries keep the original all-frames timer behaviour.
function module:IsCombatTimerSelected(unit)
    local flags = GetSetting("combatIndicatorTimerUnits")
    return not flags or (flags[unit] ~= false and flags[unit] ~= 0)
end

function module:IsTextSectionEnabled(section)
    local flags = GetSetting("textIndicatorSections", {})
    if section == "visibility" and flags[section] == nil then
        -- Legacy SarychUI profiles keep their hover/Alt/combat behavior;
        -- new and existing Blizzard profiles retain native CVar visibility.
        return GetSetting("textIndicatorMode", "show") == "hide"
    end
    return flags[section] ~= false and flags[section] ~= 0
end

function module:IsAppearanceSectionEnabled(section)
    local flags = GetSetting("appearanceSections", {})
    return flags[section] ~= false
end

function module:IsFramePositionEnabled(frameId, ignorePage)
    if not ignorePage and frameId == "petFrame" and self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then return false end
    if not ignorePage and not self:IsFrameLayoutEnabled(frameId) then return false end
    if frameId == "petFrame" then return SettingOn("changePetPosition", 0) end
    -- Old profiles retain their shared preference until a frame is toggled.
    return SettingOn(frameId .. "PositionEnabled", GetSetting("changePositions", 0))
end

function module:IsFrameScaleEnabled(frameId, ignorePage)
    if not ignorePage and frameId == "petFrame" and self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then return false end
    if not ignorePage and not self:IsFrameLayoutEnabled(frameId) then return false end
    if frameId == "petFrame" then return SettingOn("changePetScale", 0) end
    local legacy = (frameId == "playerFrame" or frameId == "targetFrame" or frameId == "focusFrame")
        and GetSetting("changeScale", 0) or 0
    return SettingOn(frameId .. "ScaleEnabled", legacy)
end

function module:GetFrameScaleValue(frameId)
    local legacy = (frameId == "playerFrame" or frameId == "targetFrame" or frameId == "focusFrame")
        and GetSetting("frameScale", 1) or 1
    return math.max(0.5, math.min(2, tonumber(GetSetting(frameId .. "Scale", legacy)) or 1))
end

local function GetPVPTimerElement()
    return _G["PlayerPVPTimerText"] or _G["PVPTimerText"] or _G["PlayerFramePVPTimerText"] or _G["PlayerFrameTextureFramePVPTimerText"]
end

local function GetPVPIconElements()
    return {
        { tex = _G["PlayerPVPIcon"] or _G["PlayerFramePVPIcon"], hideKey = "hidePlayerPVP" },
        { tex = _G["TargetFrameTextureFramePVPIcon"] or _G["TargetFramePVPIcon"], hideKey = "hideTargetPVP" },
        { tex = _G["FocusFrameTextureFramePVPIcon"] or _G["FocusFramePVPIcon"], hideKey = "hideFocusPVP" },
    }
end

local NOLEVEL_MEDIA = [[Interface\AddOns\SarychUI\media\frames\nolevel\]]
local NOLEVEL_BORDER = {
    normal = NOLEVEL_MEDIA .. "NoLevel-UI-TargetingFrame",
    elite = NOLEVEL_MEDIA .. "NoLevel-UI-TargetingFrame-Elite",
    worldboss = NOLEVEL_MEDIA .. "NoLevel-UI-TargetingFrame-Elite",
    rare = NOLEVEL_MEDIA .. "NoLevel-UI-TargetingFrame-Rare",
    rareelite = NOLEVEL_MEDIA .. "NoLevel-UI-TargetingFrame-Rare-Elite",
}
local BLIZZARD_BORDER = {
    normal = [[Interface\TargetingFrame\UI-TargetingFrame]],
    elite = [[Interface\TargetingFrame\UI-TargetingFrame-Elite]],
    worldboss = [[Interface\TargetingFrame\UI-TargetingFrame-Elite]],
    rare = [[Interface\TargetingFrame\UI-TargetingFrame-Rare]],
    rareelite = [[Interface\TargetingFrame\UI-TargetingFrame-Rare-Elite]],
}
local NOLEVEL_FLASH = NOLEVEL_MEDIA .. "ui-targetingframe-flash"
local BLIZZARD_FLASH = [[Interface\TargetingFrame\UI-TargetingFrame-Flash]]
local PLAYER_BORDER_TCOORDS = { 1.0, 0.09375, 0, 0.78125 }
local TARGET_BORDER_TCOORDS = { 0.09375, 1.0, 0, 0.78125 }

local function GetLevelElements()
    return {
        _G["PlayerLevelText"],
        _G["TargetFrameTextureFrameLevelText"] or (TargetFrame and TargetFrame.levelText),
        _G["FocusFrameTextureFrameLevelText"] or (FocusFrame and FocusFrame.levelText),
        _G["TargetFrameTextureFrameHighLevelTexture"] or (TargetFrame and TargetFrame.highLevelTexture),
        _G["FocusFrameTextureFrameHighLevelTexture"] or (FocusFrame and FocusFrame.highLevelTexture),
    }
end

local function ClassificationKey(unit)
    if not unit or not UnitExists or not UnitExists(unit) or not UnitClassification then
        return "normal"
    end
    local classification = UnitClassification(unit)
    if classification and NOLEVEL_BORDER[classification] then
        return classification
    end
    return "normal"
end

local function GetNameBackgrounds()
    return {
        { tex = (TargetFrame and TargetFrame.nameBackground) or _G["TargetFrameNameBackground"], unit = "target" },
        { tex = (FocusFrame and FocusFrame.nameBackground) or _G["FocusFrameNameBackground"], unit = "focus" },
    }
end

local NAME_BG_DEFAULT = [[Interface\TargetingFrame\UI-TargetingFrame-LevelBackground]]
local NAME_BG_CLASS = [[Interface\TargetingFrame\UI-StatusBar]]

local function ClassRGBA(unit)
    if not unit or not UnitIsPlayer or not UnitIsPlayer(unit) then
        return nil
    end
    local _, class = UnitClass(unit)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if not c then return nil end
    return c.r, c.g, c.b, 1
end

local function UnpackNameBgColor()
    local c = GetSetting("nameBackgroundColor", { 0, 0, 0, 0 })
    if type(c) ~= "table" then
        return 0, 0, 0, 0
    end
    local r, g, b, a = c[1], c[2], c[3], c[4]
    if r == nil then r = 0 end
    if g == nil then g = 0 end
    if b == nil then b = 0 end
    if a == nil then a = 0 end
    return r, g, b, a
end

local function PaintNameBackground(tex, unit)
    if not tex then return end
    if not SettingOn("nameBackgroundEnabled", 0) then
        tex:SetTexture(NAME_BG_DEFAULT)
        if unit and UnitExists(unit) then
            if not UnitPlayerControlled(unit) and UnitIsTapped(unit) and not UnitIsTappedByPlayer(unit)
                and not (UnitIsTappedByAllThreatList and UnitIsTappedByAllThreatList(unit)) then
                tex:SetVertexColor(0.5, 0.5, 0.5)
            elseif UnitSelectionColor then
                tex:SetVertexColor(UnitSelectionColor(unit))
            else
                tex:SetVertexColor(0, 0, 1)
            end
        else
            tex:SetVertexColor(0, 0, 1)
        end
        return
    end
    if GetSetting("nameBackgroundMode", "custom") == "class" then
        tex:SetTexture(NAME_BG_CLASS)
        local r, g, b, a = ClassRGBA(unit)
        if r then
            tex:SetVertexColor(r, g, b, a)
        else
            tex:SetVertexColor(0, 0, 0, 0.5)
        end
        return
    end
    tex:SetTexture(NAME_BG_DEFAULT)
    -- Blizzard recolors this texture from TargetFrame_CheckFaction with a
    -- three-component SetVertexColor call. Keep the configured opacity on the
    -- region itself so a faction/target refresh cannot make it opaque again.
    local r, g, b, a = UnpackNameBgColor()
    tex:SetVertexColor(r, g, b, 1)
    tex:SetAlpha(a)
end

local function SetBorderTexture(tex, path, coords)
    if not tex or not path then return end
    tex:SetTexture(path)
    if coords then
        tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    end
end

-- Получение текстового элемента из бара
local function GetBarText(bar)
    if not bar then return nil end
    if bar.TextString then return bar.TextString end
    local barName = bar:GetName()
    if not barName then return nil end
    
    -- Маппинг баров на их текстовые элементы
    if bar == PlayerFrameHealthBar then
        return PlayerFrameHealthBarText
    elseif bar == PlayerFrameManaBar then
        return PlayerFrameManaBarText
    elseif bar == TargetFrameHealthBar then
        return TargetFrameTextureFrameHealthBarText
    elseif bar == TargetFrameManaBar then
        return TargetFrameTextureFrameManaBarText
    elseif bar == PetFrameHealthBar then
        return PetFrameHealthBarText
    elseif bar == PetFrameManaBar then
        return PetFrameManaBarText
    elseif bar == FocusFrameHealthBar then
        return FocusFrameHealthBarText
    elseif bar == FocusFrameManaBar then
        return FocusFrameManaBarText
    end
    return nil
end

local function want_visible(s)
    return s.alt or s.hover or s.combat
end

-- Visibility is an optional section of the standard Blizzard style.
-- "hide" remains a backwards-compatible alias for old SarychUI profiles.
local function IsBarTextControlEnabled()
    local mode = GetSetting("textIndicatorMode", "show")
    return mode ~= "bfa" and module:IsTextSectionEnabled("visibility")
end

local function IsNativeVehicleStatusBar(bar)
    local native = module.IsNativePlayerVehicleMode and module:IsNativePlayerVehicleMode()
    -- UFL can refresh before this module's Initialize. Consult the same saved
    -- request/availability until the UI generation's mode has been latched.
    if not native and module._nativeVehicleModeLatched == nil then
        native = module.IsNativePlayerVehicleAllowed
            and module:IsNativePlayerVehicleAllowed()
    end
    return native and (bar == PlayerFrameHealthBar or bar == PlayerFrameManaBar
        or bar == PetFrameHealthBar or bar == PetFrameManaBar) or false
end

function module:IsNativeVehicleStatusBar(bar)
    return IsNativeVehicleStatusBar(bar)
end

-- Stock PetFrame_Update can reach the formatter inside the shared vehicle
-- animation callback. Never write its lockShow/isZero/prefix inputs from an
-- addon refresh: draw text on the FontString and keep our visibility in st.
function module:RenderNativeStatusBarText(bar)
    if not IsNativeVehicleStatusBar(bar) then return false end
    local text = GetBarText(bar)
    if not text then return true end
    local value = bar:GetValue()
    local _, maximum = bar:GetMinMaxValues()
    if bar.pauseUpdates or value == nil or not maximum or maximum <= 0 then
        text:SetText("")
        text:Hide()
        return true
    end
    local zero = value == 0 and bar.zeroText
    local formatted
    if zero then
        formatted = zero
    elseif (GetCVarBool("statusTextPercentage") or bar.showPercentage) and not bar.showNumeric then
        formatted = math.ceil(value / maximum * 100) .. "%"
    else
        local current, limit = value, maximum
        if bar.capNumericDisplay then
            current = TextStatusBar_CapDisplayOfNumericValue(current)
            limit = TextStatusBar_CapDisplayOfNumericValue(limit)
        end
        formatted = current .. " / " .. limit
    end
    local nativeVisible = bar.cvar and GetCVar(bar.cvar) == "1" and bar.textLockable
    if not zero and bar.prefix and (bar.alwaysPrefix or not nativeVisible) then
        formatted = bar.prefix .. " " .. formatted
    end
    text:SetText(formatted)
    local controls = self.db and self.db.enabled and IsBarTextControlEnabled() and st[bar] ~= nil
    -- While SUI owns visibility, alpha/fades are driven by apply(). Show the
    -- formatted string even when the native CVar is off, without a hover lock.
    if controls or zero or nativeVisible or bar.forceShow
        or ((bar.lockShow or 0) > 0 and not bar.forceHideText) then text:Show()
    else text:Hide() end
    return true
end

function module:RefreshStatusBarText(bar)
    if self:RenderNativeStatusBarText(bar) then
        if self.UpdateStatusTextBarVisual then self:UpdateStatusTextBarVisual(bar, true) end
    elseif TextStatusBar_UpdateTextString then
        TextStatusBar_UpdateTextString(bar)
    end
end

local function ShowBarText(bar)
    if IsNativeVehicleStatusBar(bar) then module:RefreshStatusBarText(bar)
    else ShowTextStatusBarText(bar) end
end

local function HideBarText(bar)
    if IsNativeVehicleStatusBar(bar) then module:RefreshStatusBarText(bar)
    else HideTextStatusBarText(bar) end
end

-- One inventory for native text styling and SUI's visibility adapter.
function module:ForEachTextStatusBar(callback, includeParty)
    NormalizeBars()
    for _, bar in pairs(bars) do callback(bar, GetBarText(bar)) end
    if includeParty then
        for i = 1, 4 do
            local frame = _G["PartyMemberFrame" .. i]
            for _, suffix in ipairs({ "HealthBar", "ManaBar" }) do
                local bar = _G["PartyMemberFrame" .. i .. suffix]
                    or (frame and frame[suffix == "HealthBar" and "healthbar" or "manabar"])
                if bar then callback(bar, bar.TextString) end
            end
        end
    end
end

-- Универсальная функция анимации альфы
local function AnimateAlpha(frame, duration, fromA, toA)
    if not frame or not frame.SetAlpha then return end
    if duration <= 0 then
        frame:SetAlpha(toA or 1)
        return
    end

    -- Снимем любые системные фейды
    if UIFrameFadeRemoveFrame then
        UIFrameFadeRemoveFrame(frame)
    end

    frame:Show()
    frame:SetAlpha(fromA or 0)

    -- Используем встроенную анимацию WoW
    if UIFrameFadeIn and toA == 1 then
        UIFrameFadeIn(frame, duration, fromA or 0, toA or 1)
    elseif UIFrameFadeOut and toA == 0 then
        UIFrameFadeOut(frame, duration, fromA or 1, toA or 0)
    else
        frame:SetAlpha(toA or 1)
    end
end

local function apply(bar, useAnimation)
    if not bar then return end
    if not IsBarTextControlEnabled() then return end
    local s = st[bar]
    if not s then
        s = {alt=false, hover=false, combat=false, shown=false}
        st[bar] = s
    end
    local want = want_visible(s)
    local textElement = GetBarText(bar)
    
    -- Синхронизируем состояние: если хотим показать и не показано - показываем
    -- Если не хотим показать и показано - скрываем
    -- Это нужно, чтобы синхронизировать состояние при релоаде, когда CVars могут показывать текст
    if want and not s.shown then
        ShowBarText(bar)
        if TextStatusBar_UpdateTextString then
            module:RefreshStatusBarText(bar)
        end
        
        -- Плавное появление текста
        if textElement and useAnimation then
            local fadeEnabled = GetSetting('textIndicatorsFadeAfterCombat', false)
            local fadeTime = GetSetting('textIndicatorsFadeTime', 0.4) or 0.4
            if fadeEnabled and fadeTime > 0 then
                AnimateAlpha(textElement, fadeTime, 0, 1)
            else
                if textElement.SetAlpha then
                    textElement:SetAlpha(1)
                end
            end
        elseif textElement and textElement.SetAlpha then
            textElement:SetAlpha(1)
        end
        
        s.shown = true
    elseif not want then
        -- Если не хотим показать, всегда скрываем (даже если s.shown уже false)
        -- Это нужно для синхронизации при релоаде, когда CVars могут показывать текст
        if s.shown then
            HideBarText(bar)
            if TextStatusBar_UpdateTextString then
                module:RefreshStatusBarText(bar)
            end
        else
            -- Если текст уже скрыт в нашем состоянии, но виден из-за CVars, скрываем его явно
            -- Проверяем, виден ли текст через альфу текстового элемента
            if textElement and textElement.GetAlpha then
                local currentAlpha = textElement:GetAlpha() or 1
                if currentAlpha > 0 then
                    -- Текст виден из-за CVars, скрываем его
                    HideBarText(bar)
                    if TextStatusBar_UpdateTextString then
                        module:RefreshStatusBarText(bar)
                    end
                    if textElement.SetAlpha then
                        textElement:SetAlpha(0)
                    end
                end
            else
                -- Если нет текстового элемента, просто скрываем через API
                HideBarText(bar)
                if TextStatusBar_UpdateTextString then
                    module:RefreshStatusBarText(bar)
                end
            end
        end
        
        -- Плавное исчезновение текста (только если текст был показан)
        if s.shown and textElement and useAnimation then
            local fadeEnabled = GetSetting('textIndicatorsFadeAfterCombat', false)
            local fadeTime = GetSetting('textIndicatorsFadeTime', 0.4) or 0.4
            if fadeEnabled and fadeTime > 0 then
                local currentAlpha = textElement:GetAlpha() or 1
                AnimateAlpha(textElement, fadeTime, currentAlpha, 0)
            else
                if textElement.SetAlpha then
                    textElement:SetAlpha(0)
                end
            end
        elseif s.shown and textElement and textElement.SetAlpha then
            textElement:SetAlpha(0)
        end
        
        s.shown = false
    end
end

local function set_alt(bar, v)
    if not bar then return end
    if not IsBarTextControlEnabled() then return end
    local s = st[bar] or {}
    s.alt = v
    st[bar] = s
    apply(bar, false) -- Alt не использует анимацию
end

local function set_hover(bar, v)
    if not bar then return end
    if not IsBarTextControlEnabled() then return end
    local s = st[bar] or {}
    s.hover = v
    st[bar] = s
    apply(bar, false) -- Hover не использует анимацию
end

local function set_combat(bar, v)
    if not bar then return end
    if not IsBarTextControlEnabled() then return end
    local s = st[bar] or {}
    s.combat = v
    st[bar] = s
    apply(bar, true) -- Combat использует анимацию
end

-- Сохранённые оригинальные скрипты для восстановления
local saved = {}
local savedBars = setmetatable({}, { __mode = "k" })

local function CaptureBarBehavior(bar)
    if not bar then return nil end
    local original = savedBars[bar]
    if original and original.managed then return original end
    original = original or {}
    local mouseEnabled
    if bar.IsMouseEnabled then
        mouseEnabled = not not bar:IsMouseEnabled()
    end
    original.OnEnter = bar:GetScript("OnEnter")
    original.OnLeave = bar:GetScript("OnLeave")
    original.mouseEnabled = mouseEnabled
    original.managed = false
    savedBars[bar] = original
    return original
end

local function FindUnitFrame(frame)
    while frame do
        if frame.unit and (frame == PlayerFrame or frame == TargetFrame
            or frame == PetFrame or frame == FocusFrame) then
            return frame
        end
        frame = frame:GetParent()
    end
    return nil
end

local function WireBarHover(bar)
    if not bar then return end
    local original = CaptureBarBehavior(bar)
    if original.managed then return end

    bar:EnableMouse(true)
    if IsNativeVehicleStatusBar(bar) then
        -- Preserve the original script security identity, including on release.
        -- Its genuine hardware hover may update native lockShow securely.
        if not original.nativeHoverHooked then
            original.nativeHoverHooked = true
            bar:HookScript("OnEnter", function(self)
                if savedBars[self] and savedBars[self].managed then set_hover(self, true) end
            end)
            bar:HookScript("OnLeave", function(self)
                if savedBars[self] and savedBars[self].managed then set_hover(self, false) end
            end)
        end
        original.managed = true
        return
    end
    bar:SetScript("OnEnter", function(self)
        set_hover(self, true)
        local unitFrame = FindUnitFrame(self)
        if unitFrame and unitFrame.unit then
            if UnitFrame_OnEnter then
                UnitFrame_OnEnter(unitFrame)
            elseif saved[unitFrame] and saved[unitFrame].OnEnter then
                saved[unitFrame].OnEnter(unitFrame)
            end
        end
    end)
    bar:SetScript("OnLeave", function(self)
        set_hover(self, false)
        local unitFrame = FindUnitFrame(self)
        if unitFrame and unitFrame.unit then
            if UnitFrame_OnLeave then
                UnitFrame_OnLeave()
            elseif saved[unitFrame] and saved[unitFrame].OnLeave then
                saved[unitFrame].OnLeave()
            end
        end
    end)
    original.managed = true
end

local function ReleaseBarToBlizzard(bar)
    if not bar then return end
    local original = savedBars[bar]
    if not original or not original.managed then return end

    if not IsNativeVehicleStatusBar(bar) then
        bar:SetScript("OnEnter", original.OnEnter)
        bar:SetScript("OnLeave", original.OnLeave)
    end
    if original.mouseEnabled ~= nil then
        bar:EnableMouse(original.mouseEnabled)
    end
    original.managed = false

    st[bar] = nil
    local textElement = GetBarText(bar)
    if textElement then
        if UIFrameFadeRemoveFrame then
            UIFrameFadeRemoveFrame(textElement)
        end
        if textElement.SetAlpha then
            textElement:SetAlpha(1)
        end
    end

    -- Clear SUI's lockShow and immediately let Blizzard resolve visibility
    -- from the bar CVar. Preserve the standard hover state during a live
    -- settings change so the text does not flicker under the cursor.
    if IsNativeVehicleStatusBar(bar) then
        module:RefreshStatusBarText(bar)
        return
    elseif HideTextStatusBarText then
        HideTextStatusBarText(bar)
    else
        bar.lockShow = 0
    end
    if bar.IsMouseOver and bar:IsMouseOver() and ShowTextStatusBarText then
        ShowTextStatusBarText(bar)
    end
    if TextStatusBar_UpdateTextString then
        TextStatusBar_UpdateTextString(bar)
    end
end

function module:UpdateBarTextControl()
    local enabled = IsBarTextControlEnabled()
    self:ForEachTextStatusBar(function(bar)
        if enabled then
            WireBarHover(bar)
        else
            ReleaseBarToBlizzard(bar)
        end
    end)
    return enabled
end

-- Initialize module
function module:Initialize()
    self.db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile(moduleName)
        or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])
    if not self.db or not self.db.enabled then return end

    if self.InitializePlayerVehicleMode then self:InitializePlayerVehicleMode() end
    -- SavedVariables are ready at ADDON_LOADED. Place the native frames here,
    -- before PLAYER_LOGIN: PlayerStatusTexture/PlayerRestGlow already exist
    -- and inherit the player's position. Do not move or animate them separately.
    self:SaveDefaultPositions()
    if SarychUI.DragMode then self:RegisterPositionFrames() end
    self:ApplyFrameScale()
    self:ApplyFramePositions()
    self:EnsurePlayerRestStateHooks()
    self:ApplyPlayerRestState()
end

-- Enable module
function module:Enable()
    -- Also covers enabling the module later and the writable profile selected
    -- at login. Reuse the same layout path as early initialization.
    self:Initialize()
    if not self.db or not self.db.enabled then return end
	if SarychUI.UnitFrameLayers then
        SarychUI.UnitFrameLayers:SetUnitFrameColorsEnabled(true)
        SarychUI.UnitFrameLayers._unitFrameEffectsDisabled = nil
        SarychUI.UnitFrameLayers:RefreshCharacterEffects()
    end
	self:ApplyFrameVisibilitySettings()

    -- Keep both native frames in the same stationary player/pet mode.
    if not (self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode()) then
        self:SetStationaryVehicleMode(true)
    end
    
    -- Hook RegisterEvent to prevent Blizzard from re-registering vehicle events
    if PlayerFrame and not (self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode())
        and not self:IsHooked(PlayerFrame, "RegisterEvent") then
        self:SecureHook(PlayerFrame, "RegisterEvent", function(frame, event)
            if self._petVehicleEvents and (event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_ENTERING_VEHICLE" or
               event == "UNIT_EXITING_VEHICLE" or event == "UNIT_EXITED_VEHICLE") then
                frame:UnregisterEvent(event)
            end
        end)
    end

    -- Register events using AceEvent
    self:RegisterEvent("PLAYER_ENTERING_WORLD", "OnEvent")
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA", "OnEvent")
    self:RegisterEvent("PLAYER_UNGHOST", "OnEvent")
    self:RegisterEvent("PLAYER_ALIVE", "OnEvent")
    self:RegisterEvent("PLAYER_LOGIN", "OnEvent")
    self:RegisterEvent("UNIT_PORTRAIT_UPDATE", "OnEvent")
    self:RegisterEvent("UNIT_PET", "OnEvent")
    self:RegisterEvent("PET_UI_UPDATE", "OnEvent")
    self:RegisterEvent("PLAYER_REGEN_DISABLED", "OnEvent")
    self:RegisterEvent("PLAYER_REGEN_ENABLED", "OnEvent")
    self:RegisterEvent("PLAYER_UPDATE_RESTING", "OnEvent")
    self:RegisterEvent("UNIT_ENTERED_VEHICLE", "OnEvent")
    self:RegisterEvent("UNIT_EXITED_VEHICLE", "OnEvent")
    self:RegisterEvent("PLAYER_TARGET_CHANGED", "OnEvent")
    self:RegisterEvent("PLAYER_FOCUS_CHANGED", "OnEvent")
    self:RegisterEvent("UNIT_COMBO_POINTS", "OnEvent")
    self:RegisterEvent("UNIT_FACTION", "OnEvent")
    self:RegisterEvent("UNIT_LEVEL", "OnEvent")
    self:RegisterEvent("UNIT_CLASSIFICATION_CHANGED", "OnEvent")
    self:RegisterEvent("PLAYER_FLAGS_CHANGED", "OnEvent")
    -- Use bucket events for frequent events to reduce load
    self:RegisterBucketEvent("UNIT_HEALTH", 0.2, "OnHealthUpdate")
    self:RegisterBucketEvent("UNIT_MAXHEALTH", 0.2, "OnHealthUpdate")
    
    -- Register Alt Mode callback for percent updates
    self:RegisterAltModeCallback()
    
    -- Normalize bars (ensure they exist)
    NormalizeBars()
    
    -- Remember the unit-frame tooltip handlers for the managed bar-hover
    -- fallback. Do not replace the unit frames' own scripts.
    for _, fr in ipairs({PlayerFrame, TargetFrame, PetFrame, FocusFrame}) do
        if fr then
            saved[fr] = saved[fr] or {
                OnEnter = fr:GetScript("OnEnter"),
                OnLeave = fr:GetScript("OnLeave"),
            }
        end
    end
    
    -- Own bar hover/visibility only while an SUI-specific display mode is on.
    self:UpdateBarTextControl()
    
    -- Create text indicators first
    self:CreateTextIndicators()
    
    -- Apply all frame modifications
    self:ApplyTextIndicators()
    self:ApplyVisualSettings()
    self:ApplyCombatIndicator()
    if self.UpdateFocusComboPoints then
        self:UpdateFocusComboPoints()
    end
    if self.Enable3DPortraitEvents then
        self:Enable3DPortraitEvents()
    end

    -- Pet name shortening runtime lives in tools; setting owned by this module.
    local toolsModule = SarychUI.modules
    if toolsModule and SarychUI.modules.frame.ApplyPetNameShortening then
        SarychUI.modules.frame:ApplyPetNameShortening()
    end
    
    -- Инициализируем текстовые индикаторы
    self:UpdateTextIndicators()
    
    -- Обновляем состояние боя для текстовых индикаторов
    self:UpdateCombatState()
    
    -- Synchronize only while SUI owns the text. With both visibility modes
    -- disabled Blizzard remains untouched.
    if IsBarTextControlEnabled() then
        for _, bar in ipairs(bars) do
            if bar then
                apply(bar, false)
            end
        end
    end
end

-- Disable module
function module:Disable()
	if self.DisableThreatText then self:DisableThreatText() end
	if self.ResetStatusTextStyle then self:ResetStatusTextStyle() end
	if SarychUI.UnitFrameLayers then
        SarychUI.UnitFrameLayers:SetUnitFrameColorsEnabled(false)
        SarychUI.UnitFrameLayers._unitFrameEffectsDisabled = true
        SarychUI.UnitFrameLayers:RefreshCharacterEffects()
    end
	self:DisableFrameVisibility()
    self._pvpHooksInstalled = false
    self._levelHooksInstalled = false
    self._playerRestStateHooksInstalled = false
    -- Unregister Alt Mode callback
    if SarychUI.AltMode then
        SarychUI.AltMode:UnregisterCallback(moduleName)
    end
    
    -- Unregister all events (AceEvent handles this automatically)
    self:UnregisterAllEvents()
    
    self:UnregisterAllBuckets()
    self:StopLeaderIconWatcher()
    
    -- Unhook all hooks (AceHook handles this automatically)
    self:UnhookAll()
    if self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then
        self:DisableNativePlayerVehiclePosition()
    else
        self:SetStationaryVehicleMode(false)
    end
    
    -- Reset all frame modifications
    self:ResetFramePositions()
    self:ResetFrameScale()
    self:HideTextIndicators()
    self:ResetVisualSettings()
    self:HideCombatIndicator()
    if self.HideFocusComboPoints then
        self:HideFocusComboPoints()
    end
    if self.Disable3DPortraitEvents then
        self:Disable3DPortraitEvents()
    end

    -- Pet name shortening runtime lives in tools; setting owned by this module.
    local toolsModule = SarychUI.modules
    if toolsModule and SarychUI.modules.frame.DisablePetNameShortening then
        SarychUI.modules.frame:DisablePetNameShortening()
    end
    
    if self.ApplySecondaryPositionDragMode then self:ApplySecondaryPositionDragMode(true) end

    -- Отключаем drag mode для позиционирования
    if SarychUI.DragMode then
        if PlayerFrame then
            SarychUI.DragMode:EnableEditMode("playerFrame", false, false, false)
        end
        if TargetFrame then
            SarychUI.DragMode:EnableEditMode("targetFrame", false, false, false)
        end
        if FocusFrame then
            SarychUI.DragMode:EnableEditMode("focusFrame", false, false, false)
        end
        if PetFrame then
            SarychUI.DragMode:EnableEditMode("petFrame", false, false, false)
        end
        SarychUI.DragMode:ShowGrid(false)
    end
    
    -- Restore the exact Blizzard behavior captured before SUI took ownership.
    for _, bar in ipairs(bars) do
        if bar then
            ReleaseBarToBlizzard(bar)
        end
    end
    
    -- Force reset all elements to ensure complete restoration
    self:ForceResetAllElements()
end

-- Refresh configuration
function module:RefreshConfig()
    if SarychUI.InvalidateModuleProfileCaches then
        SarychUI:InvalidateModuleProfileCaches()
    end
    if not SarychUI.db or not SarychUI.db.profile then return end
    self:Disable()
    self:Enable()
end

-- Alt Mode callback registration (only for percent updates)
function module:RegisterAltModeCallback()
    if SarychUI.AltMode then
        SarychUI.AltMode:RegisterCallback(moduleName, function(isAltPressed)
            self:OnAltStateChanged(isAltPressed)
        end)
    end
end

-- Helper function to get Alt state
local function IsAltPressed()
    if SarychUI and SarychUI.AltMode and SarychUI.AltMode.IsAltPressed then
        local v = SarychUI.AltMode:IsAltPressed()
        if v ~= nil then return v end
    end
    return IsAltKeyDown()
end

-- Alt state change handler (updates percents and HP/MP text via state machine)
function module:SyncBarAltFlags(pressed)
    if not IsBarTextControlEnabled() then return end
    if pressed == nil then
        pressed = IsAltPressed()
    end
    local showOnAlt = SettingOn("showOnAlt", 1)
    for _, bar in ipairs(bars) do
        set_alt(bar, showOnAlt and pressed)
    end
end

function module:OnAltStateChanged(pressed)
    local preview = SarychUI.FrameTextPreview
    if preview and next(preview._instances) then preview:RefreshAll() end
    self:SyncBarAltFlags(pressed)
    self:UpdateTextIndicators()
    self:HidePVPTimer()
end

-- Обновление состояния боя для всех баров
function module:UpdateCombatState()
    if not IsBarTextControlEnabled() then return end
    local showInCombat = GetSetting('showTextIndicatorsInCombat', false) == true
    local isInCombat = UnitAffectingCombat("player")
    for _, bar in ipairs(bars) do
        set_combat(bar, showInCombat and isInCombat)
    end
end

-- Обработчик входа в бой
function module:OnEnterCombat()
    local showInCombat = GetSetting('showTextIndicatorsInCombat', false)
    if showInCombat ~= true then return end
    
    -- Показываем все бары с плавной анимацией
    for _, bar in ipairs(bars) do
        set_combat(bar, true)
    end
end

-- Обработчик выхода из боя
function module:OnLeaveCombat()
    local showInCombat = GetSetting('showTextIndicatorsInCombat', false)
    if showInCombat ~= true then return end
    
    -- Скрываем все бары с плавной анимацией (если нет других флагов)
    for _, bar in ipairs(bars) do
        set_combat(bar, false)
    end
end

-- Apply settings (called from options)
function module:ApplySettings()
    self.db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile(moduleName)
        or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])
        or self.db
    if self.db and self.db.enabled then
		self:ApplyFrameVisibilitySettings()
        local sliderBusy = SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging()
        -- Keep the pet's screen position while changing its scale, then apply
        -- saved offsets at the new scale.
        self:ApplyFrameScale(true)
        self:ApplyFramePositions()
        -- During slider drag: only move frames. Re-running EnableEditMode recreates
        -- mouse-enabled drag chrome and steals LMB from the options slider.
        if not sliderBusy then
            self:ApplyPositionDragMode()
        end
        if not sliderBusy then
            self:ApplyTextIndicators()
            self:ApplyVisualSettings()
        end
        self:ApplyCombatIndicator()
        if not sliderBusy and self.UpdateFocusComboPoints then
            self:UpdateFocusComboPoints()
        end
        if not sliderBusy and self.Apply3DPortraits then
            self:Apply3DPortraits()
        end
    end
end

function module:ApplyFrameVisibilitySettings()
	if _G.SarychUI_FrameVisibility then
		_G.SarychUI_FrameVisibility.ApplySettings()
	end
end

function module:DisableFrameVisibility()
	if _G.SarychUI_FrameVisibility then
		_G.SarychUI_FrameVisibility.Disable()
	end
end


-- Event registration is now done directly in Enable() using AceEvent

-- Event handler
function module:OnEvent(event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        self:RefreshVehiclePet()
        self:ApplyFrameScale()
        self:ApplyFramePositions()
        -- Инициализируем текстовые индикаторы
        self:UpdateTextIndicators()
        -- Принудительно обновляем отображение процентов
        self:ForceUpdateTargetPercentDisplay()
        -- Проверяем состояние боя при входе в мир
        self:UpdateCombatState()
        if self.Apply3DPortraits then
            self:Apply3DPortraits()
        end
        if self.SchedulePortraitRefresh then
            self:SchedulePortraitRefresh()
        end
        if self.UpdateFocusComboPoints then
            self:UpdateFocusComboPoints()
        end
        
        -- Synchronize only while an SUI visibility mode owns the bars.
        if IsBarTextControlEnabled() then
            for _, bar in ipairs(bars) do
                if bar then
                    apply(bar, false)
                end
            end
        end
    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_UNGHOST" or event == "PLAYER_ALIVE" or event == "PLAYER_LOGIN" then
        -- Применяем настройки позиций при смене зоны, воскрешении и т.д.
        self:ApplyFrameScale()
        self:ApplyFramePositions()
    elseif event == "UNIT_PET" then
        local unit = ...
        if unit == "player" then self:RefreshVehiclePet() end
        if unit == "player" and (self:IsFramePositionEnabled("petFrame")
            or self:IsFrameScaleEnabled("petFrame")) then
            -- Let FrameXML finish updating the pet before restoring its saved anchor.
            SuiTimer.After(0, function()
                if self.db and self.db.enabled then
                    self:ApplyFrameScale()
                    self:ApplyFramePositions()
                end
            end)
        end
    elseif event == "PET_UI_UPDATE" then
        self:RefreshVehiclePet()
    elseif event == "UNIT_PORTRAIT_UPDATE" then
        -- Portrait/model changes are already handled by portraits.lua for all
        -- registered slots. Do not force a second model reload for this event.
        self:ApplyFramePositions()
    elseif event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        self:HandleVehicleEvents(event, ...)
    elseif event == "PLAYER_TARGET_CHANGED" then
        self:OnTargetChanged()
    elseif event == "PLAYER_FOCUS_CHANGED" then
        self:OnFocusChanged()
        if self.UpdateFocusComboPoints then
            self:UpdateFocusComboPoints()
        end
    elseif event == "UNIT_COMBO_POINTS" then
        if self.UpdateFocusComboPoints then
            self:UpdateFocusComboPoints()
        end
    elseif event == "PLAYER_UPDATE_RESTING" then
        self:RefreshCombatIndicatorState()
    elseif event == "UNIT_FACTION" or event == "PLAYER_FLAGS_CHANGED" then
        self:HidePVPIcons()
        self:HidePVPTimer()
        self:HideFrameLevels()
    elseif event == "UNIT_LEVEL" or event == "UNIT_CLASSIFICATION_CHANGED" then
        local unit = ...
        if unit == "target" or unit == "focus" then
            self:HideFrameLevels(true)
            self:ApplyClassNames()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- Вход в бой - показываем текстовые индикаторы
        self:OnEnterCombat()
        self:RefreshCombatIndicatorState()
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- Выход из боя - скрываем текстовые индикаторы
        self:OnLeaveCombat()
        self:RefreshCombatIndicatorState()
        if self._pendingFrameScale then
            self:ApplyFrameScale()
        end
        if self._pendingSecondaryPositions and self.ApplySecondaryFramePositions then
            self:ApplySecondaryFramePositions()
        end
        if self._pendingSecondaryDrag and self.ApplySecondaryPositionDragMode then
            self:ApplySecondaryPositionDragMode()
        end
        if self._pendingFramePositions then
            self:ApplyFramePositions()
        end
    end
end

-- Bucket event handlers for frequent events
function module:OnHealthUpdate(units)
    -- Update health bar percentages for target and focus
    if units then
        for unit in pairs(units) do
            if unit == "target" then
                self:UpdateHealthBarPercent(TargetFrameHealthBarPercent, "target")
                self:ForceUpdateTargetPercentDisplay()
            elseif unit == "focus" then
                self:UpdateHealthBarPercent(FocusFrameHealthBarPercent, "focus")
            end
        end
    end
end


-- Initialize frames
function module:InitializeFrames()
    self:SaveDefaultPositions()
    self:CreateTextIndicators()
    self:ApplyFrameScale()
    self:ApplyFramePositions()
    self:ApplyTextIndicators()
    self:ApplyVisualSettings()
    self:ApplyCombatIndicator()
    if self.Apply3DPortraits then
        self:Apply3DPortraits()
    end
end


-- Vehicle event handlers
function module:HandleVehicleEvents(event, unit)
    if not self._petVehicleEvents then return end
    self:UnregisterVehicleEvents()
    if unit == "player" then self:RefreshVehiclePet() end
end

function module:RefreshVehiclePet()
    if not self._petVehicleEvents then return end
    -- PetFrame_Update is also the native art/debuff/name refresh. In combat
    -- call only its already-visible branch: root Show/Hide belongs to UnitWatch.
    -- Never call UnitFrame_SetUnit from a pet/vehicle event.
    if not InCombatLockdown() or (PetFrame:IsShown() and UnitIsVisible("pet")) then
        PetFrame_Update(PetFrame)
    end
end

local petVehicleEvents = { "UNIT_PET", "PET_UI_UPDATE" }
function module:SetStationaryVehicleMode(enabled)
    self._stationaryVehicleModeWanted = enabled
    -- A module/profile toggle can happen in combat. Defer the whole ownership
    -- change, not an individual vehicle exit. This listener survives Disable's
    -- UnregisterAllEvents and always applies the latest requested mode.
    if InCombatLockdown() then
        if not self._vehicleModeDeferred then
            self._vehicleModeDeferred = CreateFrame("Frame")
            self._vehicleModeDeferred:SetScript("OnEvent", function()
                self:SetStationaryVehicleMode(self._stationaryVehicleModeWanted)
            end)
        end
        self._vehicleModeDeferred:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    if self._vehicleModeDeferred then self._vehicleModeDeferred:UnregisterAllEvents() end
    if not PlayerFrame or not PetFrame then return end

    if enabled then
        self:UnregisterVehicleEvents()
        if not self._petVehicleEvents then
            self._petVehicleEvents = {}
            -- Stock PetFrame selects "player" on these two events while in a
            -- vehicle. That conflicts with our stationary PlayerFrame and can
            -- leave a duplicate after exit when its finalizer is disabled.
            for _, event in ipairs(petVehicleEvents) do
                if PetFrame:IsEventRegistered(event) then self._petVehicleEvents[event] = true end
                PetFrame:UnregisterEvent(event)
            end
            if PetFrame.unit ~= "pet" or PetFrame:GetAttribute("unit") ~= "pet"
                or PetFrameHealthBar.unit ~= "pet" or PetFrameManaBar.unit ~= "pet" then
                UnitFrame_SetUnit(PetFrame, "pet", PetFrameHealthBar, PetFrameManaBar)
            end
            -- In this client "pet" addresses the controlled vehicle too. Keep
            -- that unit fixed; the stock secure driver handles combat visibility.
            self._petVehicleOwnsWatch = not UnitWatchRegistered(PetFrame)
            if self._petVehicleOwnsWatch then RegisterUnitWatch(PetFrame) end
        end
        self:RefreshVehiclePet()
    else
        if self._petVehicleEvents then
            if self._petVehicleOwnsWatch then UnregisterUnitWatch(PetFrame) end
            for event in pairs(self._petVehicleEvents) do PetFrame:RegisterEvent(event) end
            self._petVehicleEvents = nil
            self._petVehicleOwnsWatch = nil
            -- Return unit selection/visibility to FrameXML on module shutdown.
            PetFrame_OnEvent(PetFrame, "PET_UI_UPDATE")
        end
        self:RestoreVehicleEvents()
    end
end

local vehicleEvents = { "UNIT_ENTERED_VEHICLE", "UNIT_ENTERING_VEHICLE", "UNIT_EXITING_VEHICLE", "UNIT_EXITED_VEHICLE" }
function module:UnregisterVehicleEvents()
    if not PlayerFrame then return end
    self._vehicleEvents = self._vehicleEvents or {}
    for _, event in ipairs(vehicleEvents) do
        if PlayerFrame:IsEventRegistered(event) then self._vehicleEvents[event] = true end
        PlayerFrame:UnregisterEvent(event)
    end
end

function module:RestoreVehicleEvents()
    if PlayerFrame and self._vehicleEvents then
        for event in pairs(self._vehicleEvents) do PlayerFrame:RegisterEvent(event) end
    end
    self._vehicleEvents = nil
end

-- Frame positioning functions
function module:InitializePetPosition()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
        and SarychUI.db.profile.modules.frame
    if not db or (db.petFrameX ~= nil and db.petFrameY ~= nil) then return end

    -- Capture the current Blizzard position before switching to a screen anchor.
    local x, y = PetFrame and PetFrame:GetCenter()
    local parentX, parentY = UIParent:GetCenter()
    local petScale = PetFrame and PetFrame:GetEffectiveScale()
    local parentScale = UIParent:GetEffectiveScale()
    if x and y and parentX and parentY and petScale and petScale > 0 and parentScale then
        db.petFrameX = math.floor(((x * petScale - parentX * parentScale) / petScale) + 0.5)
        db.petFrameY = math.floor(((y * petScale - parentY * parentScale) / petScale) + 0.5)
    else
        db.petFrameX = GetSetting('playerFrameX', -514)
        db.petFrameY = GetSetting('playerFrameY', 200) - 100
    end
    db.petFrameDefaultX = db.petFrameDefaultX or db.petFrameX
    db.petFrameDefaultY = db.petFrameDefaultY or db.petFrameY
end

function module:SaveDefaultPositions()
    -- Capture before the first custom placement, never after entering the world
    -- (by then GetPoint returns our saved coordinates, not FrameXML's defaults).
    for _, name in ipairs({ "PlayerFrame", "TargetFrame", "FocusFrame", "PetFrame" }) do
        local frame = _G[name]
        if frame and not defaultPositions[name] then
            defaultPositions[name] = { frame:GetPoint() }
        end
    end
    defaultPositions.PetFrameRelative = defaultPositions.PetFrameRelative or defaultPositions.PetFrame
end

function module:ApplyFramePositions()
    if self.ApplySecondaryFramePositions then self:ApplySecondaryFramePositions() end
    if InCombatLockdown and InCombatLockdown() then
        self._pendingFramePositions = true
        -- A reload recreates the native roots. Submit the saved guide once.
        -- Control alone can recognize its last applied layout for this player.
        -- All protected Lua placement and subsequent edits still wait for regen.
        if not self._playerPlacementStarted and self.IsNativePlayerVehicleMode
            and self:IsNativePlayerVehicleMode() and self:IsFramePositionEnabled("playerFrame") then
            self:ApplyNativePlayerVehiclePosition(GetSetting("playerFrameX", -514), GetSetting("playerFrameY", 200))
        end
        return
    end
    self._pendingFramePositions = false
    
    local function IsDragBusy(frameId)
        if not SarychUI.DragMode then return false end
        local data = SarychUI.DragMode:GetFrameData(frameId)
        return data and (data.justDragged or data.isMoving) and true or false
    end

    local function ApplyOne(frame, frameId, xKey, yKey, defX, defY)
        if not frame or not self:IsFramePositionEnabled(frameId) or IsDragBusy(frameId) then return end
        local x, y = GetSetting(xKey, defX), GetSetting(yKey, defY)
        if self:MatchesFramePosition(frame, x, y) then return end
        -- Prefer raw SetPoint: DragMode may intercept and re-apply getPoint().
        local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(frameId)
        if data and data.frame == frame and data.ApplyAnchor then
            data:ApplyAnchor("CENTER", "CENTER", x, y, UIParent)
        else
            local setPoint = (data and data.originalSetPoint) or frame.SetPoint
            frame:ClearAllPoints()
            setPoint(frame, "CENTER", UIParent, "CENTER", x, y)
        end
    end

    if self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then
        if not IsDragBusy("playerFrame") then
            self:ApplyNativePlayerVehiclePosition(GetSetting("playerFrameX", -514), GetSetting("playerFrameY", 200))
        end
    else
        ApplyOne(PlayerFrame, "playerFrame", "playerFrameX", "playerFrameY", -514, 200)
    end
    ApplyOne(TargetFrame, "targetFrame", "targetFrameX", "targetFrameY", -240, 200)
    ApplyOne(FocusFrame, "focusFrame", "focusFrameX", "focusFrameY", 350, -150)
    if not (self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode()) and self:IsFramePositionEnabled("petFrame") then
        self:InitializePetPosition()
        ApplyOne(PetFrame, "petFrame", "petFrameX", "petFrameY", -514, 100)
    end
end

-- GetPoint returns client floats, while the profile holds Lua doubles.
-- Ignore sub-pixel round trips on login and world entry for both layout paths.
function module:MatchesFramePosition(frame, x, y)
    if frame:GetNumPoints() ~= 1 then return false end
    local point, parent, relative, oldX, oldY = frame:GetPoint(1)
    return point == "CENTER" and parent == UIParent and relative == "CENTER"
        and math.abs(oldX - x) < .001 and math.abs(oldY - y) < .001
end

function module:ResetFramePositions()
    if self.ApplySecondaryFramePositions then self:ApplySecondaryFramePositions(true) end
    -- FrameXML defaults: PlayerFrame.xml / TargetFrame.xml / FocusFrame.xml
    if self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then
        self:DisableNativePlayerVehiclePosition()
    elseif PlayerFrame then
        PlayerFrame:ClearAllPoints()
        PlayerFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -19, -4)
    end
    
    if TargetFrame then
        TargetFrame:ClearAllPoints()
        TargetFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 250, -4)
    end
    
    if FocusFrame then
        FocusFrame:ClearAllPoints()
        FocusFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 12, -395)
    end
end

-- Restore default frame positions (same as ResetFramePositions but with different name for clarity)
function module:RestoreDefaultFramePositions()
    if self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then
        self:DisableNativePlayerVehiclePosition()
    elseif PlayerFrame and defaultPositions.PlayerFrame then
        PlayerFrame:ClearAllPoints()
        PlayerFrame:SetPoint(unpack(defaultPositions.PlayerFrame))
    end
    
    if TargetFrame and defaultPositions.TargetFrame then
        TargetFrame:ClearAllPoints()
        TargetFrame:SetPoint(unpack(defaultPositions.TargetFrame))
    end
    
    if FocusFrame and defaultPositions.FocusFrame then
        FocusFrame:ClearAllPoints()
        FocusFrame:SetPoint(unpack(defaultPositions.FocusFrame))
    end
end

-- Restore Blizzard default frame positions (hardcoded default positions)
function module:RestoreBlizzardDefaultPositions()
    -- FrameXML defaults: PlayerFrame.xml / TargetFrame.xml / FocusFrame.xml
    if self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then
        self:DisableNativePlayerVehiclePosition()
    elseif PlayerFrame then
        PlayerFrame:ClearAllPoints()
        PlayerFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -19, -4)
    end
    
    if TargetFrame then
        TargetFrame:ClearAllPoints()
        TargetFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 250, -4)
    end
    
    if FocusFrame then
        FocusFrame:ClearAllPoints()
        FocusFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 12, -395)
    end
end

-- Frame scaling functions
local function ApplyPetFrameScale(playerScale, petScale)
    if not PetFrame then return end

    -- FrameXML/PetFrame.xml creates PetFrame with parent="PlayerFrame".  Its
    -- effective scale already includes the player's scale. Divide by that
    -- scale when the pet has its own setting so its visible scale is independent.
    if PlayerFrame and PetFrame:GetParent() == PlayerFrame then
        PetFrame:SetScale(petScale and petScale / playerScale or 1.0)
    else
        PetFrame:SetScale(petScale or playerScale)
    end
end

function module:ApplyFrameScale(preservePetPosition)
    if InCombatLockdown and InCombatLockdown() then
        self._pendingFrameScale = true
        return
    end
    self._pendingFrameScale = false
    local petScaleEnabled = self:IsFrameScaleEnabled("petFrame")
    local petPositionEnabled = self:IsFramePositionEnabled("petFrame")
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
        and SarychUI.db.profile.modules.frame
    -- With positioning disabled, keep the pet centred at a fixed visible
    -- offset from the player. FrameXML's original anchor scales its offset.
    if petScaleEnabled and not petPositionEnabled and db and PlayerFrame and PetFrame
        and (db.petScaleRelativeX == nil or db.petScaleRelativeY == nil) then
        local petX, petY = PetFrame:GetCenter()
        local playerX, playerY = PlayerFrame:GetCenter()
        local petEffective = PetFrame:GetEffectiveScale()
        local playerEffective = PlayerFrame:GetEffectiveScale()
        local uiEffective = UIParent:GetEffectiveScale()
        if petX and petY and playerX and playerY and petEffective and playerEffective
            and uiEffective and uiEffective > 0 then
            db.petScaleRelativeX = (petX * petEffective - playerX * playerEffective) / uiEffective
            db.petScaleRelativeY = (petY * petEffective - playerY * playerEffective) / uiEffective
        end
    end
    local preservePet = preservePetPosition and PetFrame and petPositionEnabled
    local oldX, oldY, oldScale, point, relativeTo, relativePoint, offsetX, offsetY
    if preservePet then
        local dragData = SarychUI.DragMode and SarychUI.DragMode:GetFrameData("petFrame")
        if dragData and dragData.isMoving then
            preservePet = false
        else
            oldX, oldY = PetFrame:GetCenter()
            oldScale = PetFrame:GetEffectiveScale()
            point, relativeTo, relativePoint, offsetX, offsetY = PetFrame:GetPoint(1)
        end
    end
    local playerScale = self:IsFrameScaleEnabled("playerFrame") and self:GetFrameScaleValue("playerFrame") or 1
    for _, entry in ipairs({ {"playerFrame", PlayerFrame}, {"targetFrame", TargetFrame}, {"focusFrame", FocusFrame} }) do
        local id, frame = unpack(entry)
        local nativeScale = id == "focusFrame" and frame and frame.smallSize and 0.75 or 1
        local scale = self:IsFrameScaleEnabled(id) and self:GetFrameScaleValue(id) or nativeScale
        if frame and frame:GetScale() ~= scale then frame:SetScale(scale) end
    end
    if self.ApplySecondaryFrameScale then self:ApplySecondaryFrameScale() end
    -- In native mode the smaller frame inherits its original parent scale and
    -- anchor. No addon SetPoint/SetScale/method assignment reaches PetFrame.
    if self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode() then return end
    local petScale = petScaleEnabled and self:GetFrameScaleValue("petFrame") or nil
    ApplyPetFrameScale(playerScale, petScale)
    if PetFrame and not petPositionEnabled then
        if petScaleEnabled and db and db.petScaleRelativeX and db.petScaleRelativeY and PlayerFrame then
            local uiEffective = UIParent:GetEffectiveScale()
            local petEffective = PetFrame:GetEffectiveScale()
            if uiEffective and petEffective and petEffective > 0 then
                PetFrame:ClearAllPoints()
                PetFrame:SetPoint("CENTER", PlayerFrame, "CENTER",
                    db.petScaleRelativeX * uiEffective / petEffective,
                    db.petScaleRelativeY * uiEffective / petEffective)
            end
        elseif self._petScaleWasEnabled and SarychUI.DragMode then
            SarychUI.DragMode:ResetFrameToDefault("petFrame")
        end
    end
    self._petScaleWasEnabled = petScaleEnabled

    if preservePet and oldX and oldY and oldScale and point then
        local newX, newY = PetFrame:GetCenter()
        local newScale = PetFrame:GetEffectiveScale()
        if newX and newY and newScale and newScale > 0 then
            local dx = (oldX * oldScale - newX * newScale) / newScale
            local dy = (oldY * oldScale - newY * newScale) / newScale
            if math.abs(dx) > 0.001 or math.abs(dy) > 0.001 then
                local dragData = SarychUI.DragMode and SarychUI.DragMode:GetFrameData("petFrame")
                local setPoint = (dragData and dragData.originalSetPoint) or PetFrame.SetPoint
                offsetX, offsetY = (offsetX or 0) + dx, (offsetY or 0) + dy
                PetFrame:ClearAllPoints()
                setPoint(PetFrame, point, relativeTo or UIParent, relativePoint or point, offsetX, offsetY)
                if self:IsFramePositionEnabled("petFrame")
                    and point == "CENTER" and (relativeTo == UIParent or relativeTo == nil)
                    and (relativePoint == "CENTER" or relativePoint == nil) then
                    if db then
                        db.petFrameX, db.petFrameY = offsetX, offsetY
                        local panel = SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel
                        if panel and panel.SyncDraftIfOpen then
                            panel:SyncDraftIfOpen("petFrame", offsetX, offsetY)
                        end
                    end
                end
            end
        end
    end
end

function module:ResetFrameScale()
    if PlayerFrame then PlayerFrame:SetScale(1.0) end
    if TargetFrame then TargetFrame:SetScale(1.0) end
    if FocusFrame then FocusFrame:SetScale(1.0) end
    if not (self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode()) then ApplyPetFrameScale(1.0) end
    if self.ApplySecondaryFrameScale then self:ApplySecondaryFrameScale(true) end
end

-- Text indicators functions
function module:CreateTextIndicators()
    self:CreateTargetFrameTexts()
    self:CreateFocusFrameTexts()
end

function module:CreateTargetFrameTexts()
    if TargetFrame and TargetFrame.healthbar then
        if not TargetFrameHealthBarPercent then
            TargetFrameHealthBarPercent = TargetFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            TargetFrameHealthBarPercent:SetPoint("RIGHT", TargetFrame.healthbar, "LEFT", targetPercentOffsetX, targetPercentOffsetY)
            TargetFrameHealthBarPercent:SetJustifyH("RIGHT")
        end
    end
end

function module:CreateFocusFrameTexts()
    if FocusFrame and FocusFrame.healthbar and FocusFrame.manabar then
        FocusFrameHealthBarText = FocusFrame.healthbar.TextString or FocusFrameHealthBarText
        FocusFrameManaBarText = FocusFrame.manabar.TextString or FocusFrameManaBarText
        if not FocusFrameHealthBarText then
            FocusFrameHealthBarText = FocusFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            FocusFrameHealthBarText:SetPoint("CENTER", FocusFrame.healthbar, "CENTER", 0, 0)
        end
        if not FocusFrameManaBarText then
            FocusFrameManaBarText = FocusFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            FocusFrameManaBarText:SetPoint("CENTER", FocusFrame.manabar, "CENTER", 0, 0)
        end
        if not FocusFrameHealthBarPercent then
            FocusFrameHealthBarPercent = FocusFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            FocusFrameHealthBarPercent:SetPoint("RIGHT", FocusFrame.healthbar, "LEFT", focusPercentOffsetX, focusPercentOffsetY)
            FocusFrameHealthBarPercent:SetJustifyH("RIGHT")
        end
    end
end

function module:ApplyTextIndicators()
    if self.ApplyThreatText then self:ApplyThreatText() end
    -- Update fonts if LibSharedMedia is available
    self:UpdateTextIndicatorFonts()
    local controlsVisibility = self:UpdateBarTextControl()
    if self.ApplyStatusTextStyle then self:ApplyStatusTextStyle() end
    if not controlsVisibility then
        self:UpdateTextIndicators()
        return
    end
    self:SyncBarAltFlags()
    self:UpdateTextIndicators()
    -- Update combat state to show/hide text indicators in combat
    self:UpdateCombatState()
end

function module:GetHealthPercentFontSize()
    if not SettingOn("healthPercentScaleEnabled", false) then return percentFontSize end
    local scale = tonumber(GetSetting("healthPercentScale", 1)) or 1
    return percentFontSize * math.max(0.5, math.min(2, scale))
end

function module:UpdateTextIndicatorFonts()
    local customFont = GetSetting("percentFont")
    local fontPath = customFont and LSM and SarychUI.Media and SarychUI.Media:GetFont(customFont) or defaultFontPath
    local size = self:GetHealthPercentFontSize()
    if TargetFrameHealthBarPercent then
        TargetFrameHealthBarPercent:SetFont(fontPath, size, defaultFontFlags)
    end
    if FocusFrameHealthBarPercent then
        FocusFrameHealthBarPercent:SetFont(fontPath, size, defaultFontFlags)
    end
end

function module:UpdateTextIndicators()
    if GetSetting("textIndicatorMode", "show") == "bfa" or not self:IsTextSectionEnabled("percentages") then
        self:HideTextIndicators()
        self:HidePVPTimer()
        return
    end
    local pctOnAlt = SettingOn("showPercentagesOnAlt", 1)
    local isAltPressed = IsAltPressed()

    local function ShouldShowPercent(enabled)
        if not enabled then
            return false
        end
        if pctOnAlt then
            return isAltPressed
        end
        return true
    end

    if FocusFrameHealthBarPercent then
        if ShouldShowPercent(SettingOn("showFocusPercent", 1)) then
            FocusFrameHealthBarPercent:Show()
            self:UpdateHealthBarPercent(FocusFrameHealthBarPercent, "focus")
        else
            FocusFrameHealthBarPercent:Hide()
        end
    end

    self:ForceUpdateTargetPercentDisplay()
    self:HidePVPTimer()
end

function module:HideTextIndicators()
    if TargetFrameHealthBarPercent then TargetFrameHealthBarPercent:Hide() end
    if FocusFrameHealthBarPercent then FocusFrameHealthBarPercent:Hide() end
end

-- Функция для получения процента здоровья цели
function module:GetTargetHealthPercent()
    if UnitExists("target") then
        local health = UnitHealth("target")
        local maxHealth = UnitHealthMax("target")
        if maxHealth > 0 then
            return (health / maxHealth) * 100
        end
    end
    return 0
end


-- Функция для проверки класса игрока
local function GetPlayerClass()
    local _, playerClass = UnitClass("player")
    return playerClass
end

-- Функция для проверки, должен ли чернокнижник всегда показывать проценты
function module:ShouldWarlockAlwaysShowPercent(samplePercent)
	if not self:IsTextSectionEnabled("classRules") then return false end
	local playerClass = GetPlayerClass()
	if playerClass == "WARLOCK" then
		local warlockAlways = GetSetting('warlockAlways', 0) == 1
		if warlockAlways then
			local targetHealthPercent = samplePercent or self:GetTargetHealthPercent()
			local warlockThreshold = GetSetting('warlockThreshold', 25) or 25
			return targetHealthPercent <= warlockThreshold and targetHealthPercent >= 0.1
		end
	end
	return false
end

-- Общая функция для проверки, должен ли класс всегда показывать проценты
-- Только для чернокнижника
function module:ShouldClassAlwaysShowPercent()
	return self:ShouldWarlockAlwaysShowPercent()
end

-- Функция для принудительного обновления отображения процентов цели
function module:ForceUpdateTargetPercentDisplay()
    if not TargetFrameHealthBarPercent then return end
    if GetSetting("textIndicatorMode", "show") == "bfa" or not self:IsTextSectionEnabled("percentages") then
        TargetFrameHealthBarPercent:Hide()
        return
    end
    local shouldShowTargetPercent = false
    local classAlwaysShow = self:ShouldClassAlwaysShowPercent()
    local isAltPressed = IsAltPressed()
    local pctOnAlt = SettingOn("showPercentagesOnAlt", 1)

    if classAlwaysShow then
        shouldShowTargetPercent = SettingOn("showTargetPercent", 1)
    elseif pctOnAlt then
        shouldShowTargetPercent = isAltPressed and SettingOn("showTargetPercent", 1)
    else
        shouldShowTargetPercent = SettingOn("showTargetPercent", 1)
    end

    if shouldShowTargetPercent then
        TargetFrameHealthBarPercent:Show()
        self:UpdateHealthBarPercent(TargetFrameHealthBarPercent, "target")
    else
        TargetFrameHealthBarPercent:Hide()
    end
end

function module:UpdateHealthBarPercent(frame, unit)
    if GetSetting("textIndicatorMode", "show") == "bfa" or not self:IsTextSectionEnabled("percentages") then
        if frame then frame:Hide() end
        return
    end
    if frame and unit then
        local health = UnitHealth(unit)
        local maxHealth = UnitHealthMax(unit)
        if maxHealth > 0 then
            local percent = (health / maxHealth) * 100
            -- Скрываем текст если процент меньше или равен 0.00 (мертвая цель)
            if percent <= 0.00 then
                frame:SetText("")
            else
                frame:SetText(format("%d%%", percent))
            end
        else
            frame:SetText("")
        end
    end
end

-- Функция для управления видимостью PVP-таймера
function module:SetPlayerPVPTimerTextVisibility(enable)
    self:HidePVPTimer()
end

function module:ApplyVisualSettings()
    self:EnsurePVPHooks()
    self:EnsureLevelHooks()
    self:EnsureClassColorHooks()
    self:EnsurePlayerRestStateHooks()
    self:EnsureLeaderIconWatcher()
    self:HidePVPIcons()
    self:HidePVPTimer()
    self:HideFrameLevels()
    self:ApplyPlayerRestState()
    self:ApplyLeaderIcons()
    self:ApplyNameBackground()
    self:ApplyClassNames()
    self:ResetClassOutlines()
    self:DisableHitIndicators()
end

-- PlayerStatusTexture is shared by the resting and combat states, while the
-- state icons themselves use separate regions of UI-StateIcon.  Suppress the
-- status border and only the resting regions; PlayerAttackIcon,
-- PlayerAttackGlow and PlayerAttackBackground are managed separately by the combat indicator.
function module:ApplyPlayerRestState()
    local waitingForAnchor = self._playerPlacementPending and IsResting()
    if not waitingForAnchor and not SettingOn("hidePlayerRestState", 0) then
        if self._playerRestStateSuppressed then
            self._playerRestStateSuppressed = false
            if _G.PlayerFrame_UpdateStatus and not self._restStateRestoring then
                self._restStateRestoring = true
                _G.PlayerFrame_UpdateStatus()
                self._restStateRestoring = false
            end
        end
        return
    end

    self._playerRestStateSuppressed = true
    local restElementNames = {
        "PlayerStatusTexture",
        "PlayerRestIcon",
        "PlayerRestGlow",
    }
    for i = 1, #restElementNames do
        local element = _G[restElementNames[i]]
        if element then
            element:Hide()
        end
    end
end

local function EachLeaderIcon(callback)
    local names = {
        "PlayerLeaderIcon",
        "PlayerGuideIcon",
        "TargetFrameTextureFrameLeaderIcon",
        "FocusFrameTextureFrameLeaderIcon",
    }
    local i
    for i = 1, #names do
        callback(_G[names[i]])
    end
    local partyCount = MAX_PARTY_MEMBERS or 4
    for i = 1, partyCount do
        local prefix = "PartyMemberFrame" .. i
        callback(_G[prefix .. "LeaderIcon"])
        callback(_G[prefix .. "GuideIcon"])
    end
    local bossCount = MAX_BOSS_FRAMES or 5
    for i = 1, bossCount do
        callback(_G["Boss" .. i .. "TargetFrameTextureFrameLeaderIcon"])
    end
end

local function RestoreUnitLeaderIcon(frame)
    local icon = frame and frame.leaderIcon
    if not icon or not frame.unit or not frame.showLeader then return end
    if UnitIsPartyLeader(frame.unit) and (UnitInParty(frame.unit) or UnitInRaid(frame.unit)) then
        if type(HasLFGRestrictions) == "function" and HasLFGRestrictions() then
            icon:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES")
            icon:SetTexCoord(0, 0.296875, 0.015625, 0.3125)
        else
            icon:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
            icon:SetTexCoord(0, 1, 0, 1)
        end
        icon:Show()
    else
        icon:Hide()
    end
end

function module:ApplyLeaderIcons(forceShow)
    if not forceShow and SettingOn("hideLeaderIcon", 0) then
        EachLeaderIcon(function(icon)
            if not icon then return end
            icon:SetAlpha(0)
            icon:Hide()
        end)
        return
    end

    EachLeaderIcon(function(icon)
        if icon then icon:SetAlpha(1) end
    end)
    if _G.PlayerFrame_UpdatePartyLeader then
        _G.PlayerFrame_UpdatePartyLeader()
    end
    if _G.PartyMemberFrame_UpdateLeader then
        local partyCount = MAX_PARTY_MEMBERS or 4
        local i
        for i = 1, partyCount do
            local frame = _G["PartyMemberFrame" .. i]
            if frame then
                _G.PartyMemberFrame_UpdateLeader(frame)
            end
        end
    end
    RestoreUnitLeaderIcon(_G.TargetFrame)
    RestoreUnitLeaderIcon(_G.FocusFrame)
    local bossCount = MAX_BOSS_FRAMES or 5
    local i
    for i = 1, bossCount do
        RestoreUnitLeaderIcon(_G["Boss" .. i .. "TargetFrame"])
    end
end

function module:EnsureLeaderIconWatcher()
    if not self.db or not self.db.enabled then return end
    local watcher = self._leaderIconFrame or CreateFrame("Frame")
    if watcher:GetScript("OnUpdate") then return end
    self._leaderIconFrame = watcher
    watcher:Show()
    watcher:RegisterEvent("PARTY_LEADER_CHANGED")
    watcher:RegisterEvent("PARTY_MEMBERS_CHANGED")
    watcher:RegisterEvent("RAID_ROSTER_UPDATE")
    watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    watcher:RegisterEvent("PLAYER_TARGET_CHANGED")
    watcher:RegisterEvent("PLAYER_FOCUS_CHANGED")
    watcher:RegisterEvent("PLAYER_FLAGS_CHANGED")
    local pending = false
    local elapsed = 0
    watcher:SetScript("OnEvent", function()
        pending = true
    end)
    watcher:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + (dt or 0)
        if not pending and elapsed < 0.25 then return end
        elapsed = 0
        pending = false
        if not self.db or not self.db.enabled then return end
        if not SettingOn("hideLeaderIcon", 0) then return end
        self:ApplyLeaderIcons()
    end)
end

function module:StopLeaderIconWatcher()
    local watcher = self._leaderIconFrame
    if not watcher then return end
    watcher:UnregisterAllEvents()
    watcher:SetScript("OnEvent", nil)
    watcher:SetScript("OnUpdate", nil)
    watcher:Hide()
end

function module:EnsurePlayerRestStateHooks()
    if self._playerRestStateHooksInstalled then return end
    self._playerRestStateHooksInstalled = true

    local function reapply()
        if not self.db or not self.db.enabled then return end
        self:ApplyPlayerRestState()
    end
    local function hookShow(element)
        if not element or self:IsHooked(element, "Show") then return end
        self:SecureHook(element, "Show", reapply)
    end

    hookShow(_G.PlayerStatusTexture)
    hookShow(_G.PlayerRestIcon)
    hookShow(_G.PlayerRestGlow)
    if _G.PlayerFrame_UpdateStatus and not self:IsHooked("PlayerFrame_UpdateStatus") then
        self:SecureHook("PlayerFrame_UpdateStatus", reapply)
    end
end

function module:ResetPlayerRestState()
    self._playerRestStateSuppressed = false
    self._restStateRestoring = false
    if _G.PlayerFrame_UpdateStatus then
        _G.PlayerFrame_UpdateStatus()
    else
        if _G.PlayerStatusTexture then _G.PlayerStatusTexture:Show() end
        if _G.PlayerRestIcon then _G.PlayerRestIcon:Show() end
        if _G.PlayerRestGlow then _G.PlayerRestGlow:Show() end
    end
end

function module:HidePVPIcons()
    local icons = GetPVPIconElements()
    for i = 1, #icons do
        local entry = icons[i]
        local tex = entry.tex
        if tex then
            if self:IsAppearanceSectionEnabled("pvpIcons") and SettingOn(entry.hideKey, 0) then
                tex:SetAlpha(0)
            else
                tex:SetAlpha(1)
            end
        end
    end
end

function module:HidePVPTimer()
    local pvpTimerElement = GetPVPTimerElement()
    if not pvpTimerElement then return end
    if not self:IsAppearanceSectionEnabled("pvpIcons") or not SettingOn("hidePVPTimer", 1) then
        pvpTimerElement:SetAlpha(1)
        return
    end
    if SettingOn("pvpTimerOnAlt", 1) and IsAltPressed() then
        pvpTimerElement:SetAlpha(1)
    else
        pvpTimerElement:SetAlpha(0)
    end
end

function module:EnsurePVPHooks()
    if self._pvpHooksInstalled then return end
    self._pvpHooksInstalled = true
    local function reapply()
        if not self.db or not self.db.enabled then return end
        self:HidePVPIcons()
        self:HidePVPTimer()
        self:ApplyNameBackground()
    end
    local function hookShow(tex)
        if not tex or self:IsHooked(tex, "Show") then return end
        self:SecureHook(tex, "Show", reapply)
    end
    local icons = GetPVPIconElements()
    for i = 1, #icons do
        hookShow(icons[i].tex)
    end
    hookShow(GetPVPTimerElement())
    if _G.PlayerFrame_UpdatePvPStatus then
        self:SecureHook("PlayerFrame_UpdatePvPStatus", reapply)
    end
    if _G.PlayerFrame_UpdatePvP then
        self:SecureHook("PlayerFrame_UpdatePvP", reapply)
    end
	if _G.FocusFrame_CheckFaction then
		self:SecureHook("FocusFrame_CheckFaction", reapply)
    end
    if _G.TargetFrame_CheckFaction then
        self:SecureHook("TargetFrame_CheckFaction", reapply)
    end
end

function module:EnsurePlayerNameBackground()
    local bg = self._playerNameBg
    if bg and bg.GetParent and bg:GetParent() then
        return bg
    end
    local pf = _G.PlayerFrame
    local pbg = _G.PlayerFrameBackground
    if not pf or not pbg then
        return nil
    end
    bg = pf:CreateTexture("SarychUI_PlayerNameBackground", "BORDER")
    bg:SetPoint("TOPLEFT", pbg, "TOPLEFT", 0, 0)
    bg:SetPoint("BOTTOMRIGHT", pbg, "BOTTOMRIGHT", 0, 22)
    bg:SetTexture(NAME_BG_CLASS)
    bg:Hide()
    self._playerNameBg = bg
    return bg
end

function module:ApplyNameBackground()
    local list = GetNameBackgrounds()
    for i = 1, #list do
        local tex = list[i].tex
        if tex then
            tex:Show()
            tex:SetAlpha(1)
            PaintNameBackground(tex, list[i].unit)
        end
    end
    local playerBg = self:EnsurePlayerNameBackground()
    if playerBg then
        if SettingOn("nameBackgroundEnabled", 0)
            and GetSetting("nameBackgroundMode", "custom") == "class"
            and not SettingOn("nameBackgroundExcludePlayer", 0) then
            local r, g, b, a = ClassRGBA("player")
            if r then
                playerBg:SetVertexColor(r, g, b, a)
            else
                playerBg:SetVertexColor(0, 0, 0, 0.5)
            end
            playerBg:Show()
        else
            playerBg:Hide()
        end
    end
end

function module:ResetNameBackground()
    local list = GetNameBackgrounds()
    for i = 1, #list do
        local tex = list[i].tex
        local unit = list[i].unit
        if tex then
            tex:SetTexture(NAME_BG_DEFAULT)
            tex:Show()
            tex:SetAlpha(1)
            if unit and UnitExists(unit) and UnitSelectionColor then
                tex:SetVertexColor(UnitSelectionColor(unit))
            else
                tex:SetVertexColor(0, 0, 1)
            end
        end
    end
    local playerBg = self._playerNameBg
    if playerBg then
        playerBg:Hide()
    end
end

local NAME_GOLD_R, NAME_GOLD_G, NAME_GOLD_B = 1, 0.81960791349411, 0

local function GetNameFontStrings()
    return {
        { fs = _G["PlayerName"] or (PlayerFrame and PlayerFrame.name), unit = "player" },
        { fs = _G["TargetName"] or (TargetFrame and TargetFrame.name), unit = "target" },
        { fs = _G["FocusName"] or (FocusFrame and FocusFrame.name) or _G["FocusFrameTextureFrameName"], unit = "focus" },
    }
end

local function PaintUnitName(fs, unit)
    if not fs then return end
    if SettingOn("classColoredNames", 0)
        and not (unit == "player" and SettingOn("classColoredNamesExcludePlayer", 0)) then
        local r, g, b = ClassRGBA(unit)
        if r then
            fs:SetTextColor(r, g, b)
            return
        end
    end
    fs:SetTextColor(NAME_GOLD_R, NAME_GOLD_G, NAME_GOLD_B)
end

function module:ApplyClassNames()
    local list = GetNameFontStrings()
    for i = 1, #list do
        PaintUnitName(list[i].fs, list[i].unit)
    end
end

function module:ResetClassNames()
    local list = GetNameFontStrings()
    for i = 1, #list do
        local fs = list[i].fs
        if fs then
            fs:SetTextColor(NAME_GOLD_R, NAME_GOLD_G, NAME_GOLD_B)
        end
    end
end

function module:ResetClassOutlines()
    local list = self._classOutlines
    if not list then return end
    for _, wrap in pairs(list) do
        if wrap then wrap:Hide() end
    end
end

function module:EnsureClassColorHooks()
    if self._classColorHooksInstalled then return end
    self._classColorHooksInstalled = true
    -- Do not hook TargetFrame_Update itself. Blizzard uses the same function for
    -- protected BossNTargetFrame updates. On 3.3.5 clients, wrapping that entry
    -- point can make INSTANCE_ENCOUNTER_ENGAGE_UNIT reach BossNTargetFrame:Hide()
    -- from an addon-tainted context. PLAYER_TARGET_CHANGED / PLAYER_FOCUS_CHANGED
    -- already give us safe, addon-owned refresh points for name colors.
end

function module:HideFrameLevels(fromBlizzard)
    if self._applyingFrameLevels then return end
    self._applyingFrameLevels = true

    local hideElite = SettingOn("hideEliteBorder", 0)
    local hide = SettingOn("hideFrameLevel", 0)
    -- Imported/saved profiles may still contain both options. Replacement
    -- icons need the original level borders, including after Blizzard updates.
    if hide and self:IsAppearanceSectionEnabled("portraits") and SettingOn("classIconEnabled", 0) and GetSetting("classIconStyle", "class") == "replace" then
        local db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile(moduleName)
            or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])
        if db then db.hideFrameLevel = 0 end
        hide = false
        fromBlizzard = false
    end
    local alpha = hide and 0 or 1
    local elements = GetLevelElements()
    for i = 1, #elements do
        local el = elements[i]
        if el then
            el:SetAlpha(alpha)
        end
    end

    -- FrameXML also sizes the threat flash and sets haveElite for the cast bar.
    if TargetFrame_CheckClassification and not fromBlizzard then
        if TargetFrame then TargetFrame_CheckClassification(TargetFrame, hideElite) end
        if FocusFrame then TargetFrame_CheckClassification(FocusFrame, hideElite) end
    end
    local playerBorder = _G["PlayerFrameTexture"]
    if hide then
        if playerBorder then
            SetBorderTexture(playerBorder, NOLEVEL_BORDER.normal, PLAYER_BORDER_TCOORDS)
        end
        local function ApplyUnitBorder(unit, border, flash)
            if not border then return end
            local key = hideElite and "normal" or ClassificationKey(unit)
            SetBorderTexture(border, NOLEVEL_BORDER[key] or NOLEVEL_BORDER.normal, TARGET_BORDER_TCOORDS)
            if flash then
                flash:SetTexture(NOLEVEL_FLASH)
            end
        end
        ApplyUnitBorder(
            "target",
            _G["TargetFrameTextureFrameTexture"] or (TargetFrame and TargetFrame.borderTexture),
            _G["TargetFrameFlash"] or (TargetFrame and TargetFrame.threatIndicator)
        )
        ApplyUnitBorder(
            "focus",
            _G["FocusFrameTextureFrameTexture"] or (FocusFrame and FocusFrame.borderTexture),
            _G["FocusFrameFlash"] or (FocusFrame and FocusFrame.threatIndicator)
        )
    elseif not fromBlizzard then
        if playerBorder then
            SetBorderTexture(playerBorder, BLIZZARD_BORDER.normal, PLAYER_BORDER_TCOORDS)
        end
        if not TargetFrame_CheckClassification then
            SetBorderTexture(
                _G["TargetFrameTextureFrameTexture"] or (TargetFrame and TargetFrame.borderTexture),
                BLIZZARD_BORDER.normal,
                TARGET_BORDER_TCOORDS
            )
            SetBorderTexture(
                _G["FocusFrameTextureFrameTexture"] or (FocusFrame and FocusFrame.borderTexture),
                BLIZZARD_BORDER.normal,
                TARGET_BORDER_TCOORDS
            )
        end
        local targetFlash = _G["TargetFrameFlash"] or (TargetFrame and TargetFrame.threatIndicator)
        local focusFlash = _G["FocusFrameFlash"] or (FocusFrame and FocusFrame.threatIndicator)
        if targetFlash then targetFlash:SetTexture(BLIZZARD_FLASH) end
        if focusFlash then focusFlash:SetTexture(BLIZZARD_FLASH) end
        for i = 1, #elements do
            local el = elements[i]
            if el then
                el:SetAlpha(1)
            end
        end
    end

    if self.ApplyClassIcons then
        self:ApplyClassIcons()
    end

    self._applyingFrameLevels = false
end

function module:EnsureLevelHooks()
    if self._levelHooksInstalled then return end
    self._levelHooksInstalled = true
    if TargetFrame_CheckClassification then
        self:SecureHook("TargetFrame_CheckClassification", function(frame, forceNormal)
            if self._applyingFrameLevels or not self.db or not self.db.enabled then return end
            if frame ~= TargetFrame and frame ~= FocusFrame then return end
            if not forceNormal and frame.haveElite and SettingOn("hideEliteBorder", 0) then
                TargetFrame_CheckClassification(frame, true)
            elseif SettingOn("hideFrameLevel", 0) then
                self:HideFrameLevels(true)
            end
        end)
    end
    local function reapply()
        if not self.db or not self.db.enabled then return end
        self:HideFrameLevels()
        self:ApplyClassNames()
    end
    local function reapplyKeepArt()
        if not self.db or not self.db.enabled then return end
        self:HideFrameLevels(true)
        self:ApplyClassNames()
    end
    local function hookShow(el)
        if not el or self:IsHooked(el, "Show") then return end
        self:SecureHook(el, "Show", reapplyKeepArt)
    end
    local elements = GetLevelElements()
    for i = 1, #elements do
        hookShow(elements[i])
    end
	if _G.PlayerFrame_ToPlayerArt then
        self:SecureHook("PlayerFrame_ToPlayerArt", reapply)
    end
    if _G.PlayerFrame_Update then
        self:SecureHook("PlayerFrame_Update", reapplyKeepArt)
    end
    if _G.PlayerFrame_UpdateLevel then
        self:SecureHook("PlayerFrame_UpdateLevel", reapplyKeepArt)
    end
end

function module:ResetFrameLevels()
    local elements = GetLevelElements()
    for i = 1, #elements do
        local el = elements[i]
        if el then
            el:SetAlpha(1)
        end
    end
    local playerBorder = _G["PlayerFrameTexture"]
    if playerBorder then
        SetBorderTexture(playerBorder, BLIZZARD_BORDER.normal, PLAYER_BORDER_TCOORDS)
    end
    if _G.TargetFrame_CheckClassification then
        if TargetFrame then TargetFrame_CheckClassification(TargetFrame) end
        if FocusFrame then TargetFrame_CheckClassification(FocusFrame) end
    else
        local targetBorder = _G["TargetFrameTextureFrameTexture"] or (TargetFrame and TargetFrame.borderTexture)
        local focusBorder = _G["FocusFrameTextureFrameTexture"] or (FocusFrame and FocusFrame.borderTexture)
        SetBorderTexture(targetBorder, BLIZZARD_BORDER.normal, TARGET_BORDER_TCOORDS)
        SetBorderTexture(focusBorder, BLIZZARD_BORDER.normal, TARGET_BORDER_TCOORDS)
    end
    local targetFlash = _G["TargetFrameFlash"] or (TargetFrame and TargetFrame.threatIndicator)
    local focusFlash = _G["FocusFrameFlash"] or (FocusFrame and FocusFrame.threatIndicator)
    if targetFlash then targetFlash:SetTexture(BLIZZARD_FLASH) end
    if focusFlash then focusFlash:SetTexture(BLIZZARD_FLASH) end
end

function module:DisableHitIndicators()
    local enabled = self:IsAppearanceSectionEnabled("combatText")
    if enabled and GetSetting('hidePlayerHitIndicator', 0) == 1 and PlayerHitIndicator then
        PlayerHitIndicator:Hide()
        PlayerHitIndicator.Show = function() end
    elseif PlayerHitIndicator then
        PlayerHitIndicator.Show = nil
    end

    if enabled and GetSetting('hidePetHitIndicator', 0) == 1 and PetHitIndicator then
        PetHitIndicator:Hide()
        PetHitIndicator.Show = function() end
    elseif PetHitIndicator then
        PetHitIndicator.Show = nil
    end
end

function module:ResetVisualSettings()
    if PlayerPVPIcon then PlayerPVPIcon:SetAlpha(1) end
    if TargetFrameTextureFramePVPIcon then TargetFrameTextureFramePVPIcon:SetAlpha(1) end
    if FocusFrameTextureFramePVPIcon then FocusFrameTextureFramePVPIcon:SetAlpha(1) end
    
    if PlayerHitIndicator then PlayerHitIndicator.Show = nil end
    if PetHitIndicator then PetHitIndicator.Show = nil end
    self:ResetPlayerRestState()
    self:ApplyLeaderIcons(true)
    self:ResetFrameLevels()
    self:ResetNameBackground()
    self:ResetClassNames()
    self:ResetClassOutlines()
end

-- Base Blizzard combat icon size, scaled by combatIndicatorScale.
local function GetCombatIndicatorSize()
    local scale = tonumber(GetSetting('combatIndicatorScale', 0.85)) or 0.85
    local base = 32
    return base * scale, base * scale
end

local function UpdateCombatIndicatorScale(frame)
    if not frame then return end
    local w, h = GetCombatIndicatorSize()
    frame:SetSize(w, h)
end

function module:ApplyCombatIndicator()
    if GetSetting('enableCombatIndicator', 0) == 0 then 
        self:HideCombatIndicator()
        return 
    end
    
    -- Create indicators if they don't exist
    self:CreateCombatIndicators()
    
    -- Update scale of existing indicators without recreating
    if CTT then
        UpdateCombatIndicatorScale(CTT)
    end
    if CFT then
        UpdateCombatIndicatorScale(CFT)
    end
    if CTP then
        UpdateCombatIndicatorScale(CTP)
    end
    
    -- Update positions with forceUpdate=true to apply changes in real-time
    self:UpdateCombatIndicatorPositions(true)
    self:RefreshCombatIndicatorState()
end

-- Helper function to get combat icon offset with classification logic
local function GetCombatIconOffset(unit)
    local posX = GetSetting('combatIndicatorTargetX', 57)
    if unit == "player" then
        posX = GetSetting('combatIndicatorPlayerX', 33)
    elseif unit == "focus" then
        posX = GetSetting('combatIndicatorFocusX', 57)
    end
    
    if UnitExists(unit) then
        local classification = UnitClassification(unit)

        -- Смещение для всех элитных и редких мобов
        if not SettingOn("hideEliteBorder", 0) and module:IsCombatSectionEnabled("elite") and (classification == "elite" or classification == "rare"
            or classification == "rareelite" or classification == "worldboss") then
            posX = posX + GetSetting('combatIndicatorEliteOffset', 30)
        end

        -- Дополнительное смещение, если игрок разбойник и цель обычный моб
        if isRogue and classification == "normal" and module:IsCombatSectionEnabled("rogue") then
            posX = posX + GetSetting('combatIndicatorRogueOffset', 10)
        end
    end
    return posX
end

-- Create pulsing frame with animation using WoW's built-in animation system.
-- Child of the unit frame only — never SetPoint the parent (Player/Target/Focus).
local function CreatePulsingFrame(parentFrame, point, relativeTo, relativePoint, xOffset, yOffset)
    local frame = CreateFrame("Frame", nil, parentFrame)
    frame:ClearAllPoints()
    frame:SetPoint(point, relativeTo or parentFrame, relativePoint, xOffset, yOffset)
    
    local textureWidth, textureHeight = GetCombatIndicatorSize()
    frame:SetSize(textureWidth, textureHeight)
    frame:SetFrameLevel((parentFrame.GetFrameLevel and parentFrame:GetFrameLevel() or 0) + 10)

    frame.t = frame:CreateTexture(nil, "BORDER")
    frame.t:SetAllPoints()
    frame.t:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
    frame.t:SetTexCoord(0.5, 1.0, 0, 0.48)
    frame.t:Show()

    frame.glow = frame:CreateTexture(nil, "OVERLAY")
    frame.glow:SetAllPoints()
    frame.glow:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
    frame.glow:SetTexCoord(0.5, 1.0, 0.5, 1.0)
    frame.glow:SetBlendMode("ADD")
    frame.glow:SetAlpha(0)

    -- Use WoW's built-in animation system instead of OnUpdate
    -- Create animation group on the glow texture itself
    local pulseGroup = frame.glow:CreateAnimationGroup()
    pulseGroup:SetLooping("REPEAT")
    
    local fadeIn = pulseGroup:CreateAnimation("Alpha")
    fadeIn:SetChange(1) -- Native 3.3.5 alpha animation: 0 -> 1.
    fadeIn:SetDuration(0.5)
    fadeIn:SetOrder(1)
    
    local fadeOut = pulseGroup:CreateAnimation("Alpha")
    fadeOut:SetChange(-1) -- 1 -> 0; the repeating cycle has zero net change.
    fadeOut:SetDuration(0.5)
    fadeOut:SetOrder(2)
    
    frame.pulseGroup = pulseGroup

    frame:SetScript("OnShow", function(self)
        if self.t then self.t:Show() end
        if self.pulseGroup and not self.combatIconStyle and not self.combatPseudo then
            self.pulseGroup:Play()
        end
    end)
    
    frame:SetScript("OnHide", function(self)
        if self.t then self.t:Hide() end
        if self.pulseGroup then
            self.pulseGroup:Stop()
        end
        if self.glow then self.glow:SetAlpha(0) end
    end)

    -- Hide by default - will be shown only in combat
    frame:Hide()

    return frame
end

function module:CreateCombatIndicators()
    if not self.db or not self.db.enabled or GetSetting('enableCombatIndicator', 0) == 0 then return end
    self:StartCombatIndicatorDriver()
    
    -- Проверяем, что основные фреймы WoW готовы
    if not PlayerFrame or not TargetFrame or not FocusFrame then
        return
    end
    
    -- Создаем фреймы только если они еще не созданы
    if not CTT and TargetFrame then
        local posX = GetSetting('combatIndicatorTargetX', 57)
        local posY = GetSetting('combatIndicatorTargetY', 0)
        local rel = TargetFramePortrait or TargetFrame
        CTT = CreatePulsingFrame(TargetFrame, "CENTER", rel, "CENTER", posX, posY)
    end
    
    if not CFT and FocusFrame then
        local posX = GetSetting('combatIndicatorFocusX', 57)
        local posY = GetSetting('combatIndicatorFocusY', 0)
        local rel = FocusFramePortrait or FocusFrame
        CFT = CreatePulsingFrame(FocusFrame, "CENTER", rel, "CENTER", posX, posY)
    end
    
    if not CTP and PlayerFrame then
        -- Was wrongly called as CreatePulsingFrame(..., "CENTER", PlayerFrame, "CENTER", ...)
        -- which passed the frame object as relativePoint and stacked a second SetPoint
        -- without ClearAllPoints. Indicator is a child only — does not move PlayerFrame.
        local posX = GetSetting('combatIndicatorPlayerX', 33)
        local posY = GetSetting('combatIndicatorPlayerY', 38)
        CTP = CreatePulsingFrame(PlayerFrame, "CENTER", PlayerFrame, "LEFT", posX - 24, posY)
    end
end

-- Recreate combat indicators with new scale
function module:RecreateCombatIndicators()
    if GetSetting('enableCombatIndicator', 0) == 0 then return end
    
    -- Удаляем старые фреймы
    if CTT then
        CTT:Hide()
        CTT = nil
    end
    if CFT then
        CFT:Hide()
        CFT = nil
    end
    if CTP then
        CTP:Hide()
        CTP = nil
    end
    
    -- Создаем новые с новым масштабом
    self:CreateCombatIndicators()
end

-- Update icon position with classification logic (only if position changed)
local function UpdateIconPosition(frame, unit)
    if not frame then return end
    
    local xOffset = GetCombatIconOffset(unit)
    local posY = GetSetting('combatIndicatorTargetY', 0)
    if unit == "player" then
        posY = GetSetting('combatIndicatorPlayerY', 38)
    elseif unit == "focus" then
        posY = GetSetting('combatIndicatorFocusY', 0)
    end
    -- A fallback for native autoattack/vehicle state is not a resting state.
    -- Outside rest areas, respect mode always uses Blizzard's original spot.
    local nativeAnchor = unit == "player" and GetSetting('combatIndicatorPlayerRespectResting', 1) ~= 0
        and not IsResting() and PlayerAttackIcon or nil
    if nativeAnchor then xOffset, posY = 0, 0 end
    
    -- Check if position actually changed
    local lastPos = lastCombatIndicatorPositions[unit]
    if lastPos and lastPos.x == xOffset and lastPos.y == posY
        and lastPos.nativeAnchor == nativeAnchor and lastPos.frame == frame then
        return -- Position hasn't changed, skip update
    end
    
    -- Update cached position
    lastCombatIndicatorPositions[unit] = { x = xOffset, y = posY, nativeAnchor = nativeAnchor, frame = frame }
    
    frame:ClearAllPoints()
    if nativeAnchor then
        frame:SetPoint("CENTER", nativeAnchor, "CENTER", 0, 0)
    elseif unit == "target" then
        frame:SetPoint("CENTER", TargetFramePortrait or TargetFrame, "CENTER", xOffset, posY)
    elseif unit == "focus" then
        frame:SetPoint("CENTER", FocusFramePortrait or FocusFrame, "CENTER", xOffset, posY)
    elseif unit == "player" then
        frame:SetPoint("CENTER", PlayerFrame, "LEFT", xOffset - 24, posY)
    end
end

function module:UpdateCombatIndicatorPositions(forceUpdate)
    if GetSetting('enableCombatIndicator', 0) == 0 then
        self:HideCombatIndicator()
        -- Clear cached positions
        lastCombatIndicatorPositions.target = { x = nil, y = nil }
        lastCombatIndicatorPositions.focus = { x = nil, y = nil }
        lastCombatIndicatorPositions.player = { x = nil, y = nil }
        return
    end
    
    -- Only create indicators if they don't exist
    self:CreateCombatIndicators()
    
    -- If forceUpdate is true, clear cache to force position update
    if forceUpdate then
        lastCombatIndicatorPositions.target = { x = nil, y = nil }
        lastCombatIndicatorPositions.focus = { x = nil, y = nil }
        lastCombatIndicatorPositions.player = { x = nil, y = nil }
    end
    
    -- Update positions (will update if changed or if forceUpdate)
    if CTT then
        UpdateIconPosition(CTT, "target")
    end
    if CFT then
        UpdateIconPosition(CFT, "focus")
    end
    if CTP then
        UpdateIconPosition(CTP, "player")
    end
end

local function SetIndicatorShown(frame, shouldShow)
    -- Parent visibility is separate from the child's own shown flag. Clear
    -- hidden children too, before a different target makes their parent show.
    if shouldShow then
        if not frame:IsShown() then
            frame:Show()
        end
    elseif frame:IsShown() then
        frame:Hide()
    end
end

-- One driver for all three combat indicators. Previously each ran its own
-- per-frame handler and resolved the enable setting separately, which cost three
-- DB walks every frame; here the setting is read once per tick and the unit checks
-- are skipped entirely while the feature is off.
local function UpdateOpponentIndicator(frame, unit, enabled)
    if not frame then return end
    local active = enabled and module:IsCombatSectionEnabled(unit)
    if module.CombatTimer then
        SetIndicatorShown(frame, module.CombatTimer:UpdateOpponent(frame, unit, active, module.db))
    else
        SetIndicatorShown(frame, active and UnitAffectingCombat(unit))
    end
end

local COMBAT_INDICATOR_INTERVAL = 0.05

local playerCombatIconSuppressed = false
local playerCombatRegions = { "PlayerAttackIcon", "PlayerAttackGlow", "PlayerAttackBackground" }
local function HideDefaultPlayerCombatIcon()
    if not playerCombatIconSuppressed then return end
    for i = 1, #playerCombatRegions do
        local region = _G[playerCombatRegions[i]]
        if region and region:IsShown() then region:Hide() end
    end
end

local function SetDefaultPlayerCombatIconSuppressed(suppress)
    local changed = playerCombatIconSuppressed ~= suppress
    playerCombatIconSuppressed = suppress
    if suppress then
        HideDefaultPlayerCombatIcon()
    elseif changed and _G.PlayerFrame_UpdateStatus then
        _G.PlayerFrame_UpdateStatus()
    end
end

local combatIndicatorDriver = CreateFrame("Frame")
combatIndicatorDriver.elapsed = 0
combatIndicatorDriver:Hide()
local function UpdateCombatIndicators(self, dt)
    local acc = self.elapsed + (dt or 0)
    if acc < COMBAT_INDICATOR_INTERVAL then
        self.elapsed = acc
        return
    end
    self.elapsed = 0

    local enabled = GetSetting('enableCombatIndicator', 0) == 1

    UpdateOpponentIndicator(CTT, "target", enabled)
    UpdateOpponentIndicator(CFT, "focus", enabled)
    local ignoreResting = GetSetting('combatIndicatorPlayerRespectResting', 1) == 0
    local playerEnabled = enabled and module:IsCombatSectionEnabled("player")
    local inVehicle = (UnitHasVehicleUI and UnitHasVehicleUI("player"))
        or (UnitInVehicle and UnitInVehicle("player"))
    local playerInCombat = playerEnabled and (UnitAffectingCombat("player")
        or (InCombatLockdown and InCombatLockdown())
        or (inVehicle and UnitAffectingCombat("vehicle")))
    -- Blizzard hides its swords in vehicles. On exit its cached inCombat flag
    -- can also lag behind the real state; keep our indicator until it catches up.
    local needsPlayerIndicator = ignoreResting or IsResting() or inVehicle
        or (module.CombatTimer and module.CombatTimer.custom)
        or (playerInCombat and not (PlayerFrame and PlayerFrame.inCombat))
    -- FrameXML's inCombat flag tracks autoattack, not the player's combat
    -- state. Do not hand stale native swords/glow back after combat ends.
    SetDefaultPlayerCombatIconSuppressed(playerEnabled and CTP ~= nil
        and (not playerInCombat or ignoreResting or needsPlayerIndicator) and true or false)
    if CTP then
        if playerEnabled then UpdateIconPosition(CTP, "player") end
        SetIndicatorShown(CTP, playerInCombat and needsPlayerIndicator and true or false)
    end
    local timer = module.CombatTimer
    if timer then
        timer:Update(CTP, "player", GetSetting)
        timer:Update(CTT, "target", GetSetting)
        timer:Update(CFT, "focus", GetSetting)
    end
end

function module:RefreshCombatIndicatorState()
    UpdateCombatIndicators(combatIndicatorDriver, COMBAT_INDICATOR_INTERVAL)
end

function module:StartCombatIndicatorDriver()
    if not self.db or not self.db.enabled then return end
    if not self._playerCombatStatusHooked and _G.PlayerFrame_UpdateStatus then
        hooksecurefunc("PlayerFrame_UpdateStatus", HideDefaultPlayerCombatIcon)
        self._playerCombatStatusHooked = true
    end
    if self.CombatTimer then self.CombatTimer:Configure(combatIndicatorDriver, GetSetting) end
    combatIndicatorDriver:SetScript("OnUpdate", UpdateCombatIndicators)
    combatIndicatorDriver:Show()
end

function module:HideCombatIndicator()
    if self.CombatTimer then self.CombatTimer:Stop(combatIndicatorDriver) end
    SetDefaultPlayerCombatIconSuppressed(false)
    combatIndicatorDriver:SetScript("OnUpdate", nil)
    combatIndicatorDriver.elapsed = 0
    combatIndicatorDriver:Hide()
    if CTT then CTT:Hide() end
    if CFT then CFT:Hide() end
    if CTP then CTP:Hide() end
end

-- Target changed handler
function module:OnTargetChanged()
    -- Reset cached position for target (classification may have changed)
    lastCombatIndicatorPositions.target = { x = nil, y = nil }
    if CTT and GetSetting('enableCombatIndicator', 0) == 1 then
        UpdateIconPosition(CTT, "target")
    end
    -- Reconcile in this event, before a stale icon can reach the next frame.
    self:RefreshCombatIndicatorState()
    self:UpdateHealthBarPercent(TargetFrameHealthBarPercent, "target")
    self:ForceUpdateTargetPercentDisplay()
    if self.Update3DPortraits then
        self:Update3DPortraits(true, "target")
    end
    
    -- Сбрасываем состояние hover для баров цели при смене цели
    if TargetFrameHealthBar then
        set_hover(TargetFrameHealthBar, false)
    end
    if TargetFrameManaBar then
        set_hover(TargetFrameManaBar, false)
    end
    self:HidePVPIcons()
    self:HidePVPTimer()
    self:HideFrameLevels()
    self:ApplyClassNames()
end

-- Focus changed handler
function module:OnFocusChanged()
    -- Reset cached position for focus (classification may have changed)
    lastCombatIndicatorPositions.focus = { x = nil, y = nil }
    if CFT and GetSetting('enableCombatIndicator', 0) == 1 then
        UpdateIconPosition(CFT, "focus")
    end
    self:RefreshCombatIndicatorState()
    self:UpdateHealthBarPercent(FocusFrameHealthBarPercent, "focus")
    if self.Update3DPortraits then
        self:Update3DPortraits(true, "focus")
    end
    self:HidePVPIcons()
    self:HidePVPTimer()
    self:HideFrameLevels()
    self:ApplyClassNames()
end

-- Force reset all elements to ensure complete restoration
function module:ForceResetAllElements()
    -- Reset PVP timer visibility
    if PlayerPVPTimerText then
        PlayerPVPTimerText:SetAlpha(1)
    end
    
    -- Force update all text status bars
    if TextStatusBar_UpdateTextString then
        if PlayerFrameHealthBar then self:RefreshStatusBarText(PlayerFrameHealthBar) end
        if PlayerFrameManaBar then self:RefreshStatusBarText(PlayerFrameManaBar) end
        if TargetFrameHealthBar then self:RefreshStatusBarText(TargetFrameHealthBar) end
        if TargetFrameManaBar then self:RefreshStatusBarText(TargetFrameManaBar) end
        if PetFrameHealthBar then self:RefreshStatusBarText(PetFrameHealthBar) end
        if PetFrameManaBar then self:RefreshStatusBarText(PetFrameManaBar) end
    end
    
    
    -- Reset PVP icons
    if PlayerPVPIcon then PlayerPVPIcon:SetAlpha(1) end
    if TargetFrameTextureFramePVPIcon then TargetFrameTextureFramePVPIcon:SetAlpha(1) end
    if FocusFrameTextureFramePVPIcon then FocusFrameTextureFramePVPIcon:SetAlpha(1) end
    
    -- Reset hit indicators
    if PlayerHitIndicator then PlayerHitIndicator.Show = nil end
    if PetHitIndicator then PetHitIndicator.Show = nil end
    self:ResetFrameLevels()
    self:ResetNameBackground()
    self:ResetClassNames()
    self:ResetClassOutlines()
end

-- Register position frames for drag mode
function module:RegisterPositionFrames()
    if not SarychUI.DragMode then return end
    if self.RegisterSecondaryPositionFrames then self:RegisterSecondaryPositionFrames() end

    local function FrameGetPoint(frameId, xKey, yKey, defX, defY)
        return function()
            local panel = SarychUI and (SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel)
            if panel and panel.IsOpen and panel:IsOpen()
                and panel.GetFrameId and panel:GetFrameId() == frameId
                and panel.GetDraft then
                local dx, dy = panel:GetDraft()
                if dx ~= nil and dy ~= nil then
                    return { "CENTER", UIParent, "CENTER", dx, dy }
                end
            end
            return {
                "CENTER",
                UIParent,
                "CENTER",
                GetSetting(xKey, defX),
                GetSetting(yKey, defY),
            }
        end
    end

    local function FrameOnPositionChanged(frameId, xKey, yKey, point, relativePoint, xOfs, yOfs)
        if frameId == "playerFrame" and self.RequestNativePlayerVehiclePosition then
            self:RequestNativePlayerVehiclePosition(xOfs, yOfs)
        end
        local panel = SarychUI and (SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel)
        if panel and panel.IsOpen and panel:IsOpen() and panel.OnDragPosition then
            if panel:OnDragPosition(frameId, xOfs, yOfs, point, relativePoint) then
                return
            end
        end
        local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
            and SarychUI.db.profile.modules[moduleName]
        if not db then return end
        db[xKey] = xOfs
        db[yKey] = yOfs
        if SarychUI.SyncOpenOptionsValues then
            SarychUI:SyncOpenOptionsValues()
        end
    end

    -- Register PlayerFrame
    if PlayerFrame then
        SarychUI.DragMode:RegisterFrame("playerFrame", self.GetPlayerPositionFrame and self:GetPlayerPositionFrame() or PlayerFrame, {
            dragText = "Игрок",
            dragInsetLeft = 22,
            interceptSetPoint = false,
            getPoint = FrameGetPoint("playerFrame", "playerFrameX", "playerFrameY", -514, 200),
            onDragUpdate = function() if self.SubmitPlayerVehicleGuide then self:SubmitPlayerVehicleGuide() end end,
            onPositionChanged = function(point, relativePoint, xOfs, yOfs)
                FrameOnPositionChanged("playerFrame", "playerFrameX", "playerFrameY", point, relativePoint, xOfs, yOfs)
            end
        })
    end
    
    -- Register TargetFrame
    if TargetFrame then
        SarychUI.DragMode:RegisterFrame("targetFrame", TargetFrame, {
            dragText = "Цель",
            dragInsetRight = 22,
            interceptSetPoint = false,
            getPoint = FrameGetPoint("targetFrame", "targetFrameX", "targetFrameY", -240, 200),
            onPositionChanged = function(point, relativePoint, xOfs, yOfs)
                FrameOnPositionChanged("targetFrame", "targetFrameX", "targetFrameY", point, relativePoint, xOfs, yOfs)
            end
        })
    end
    
    -- Register FocusFrame
    if FocusFrame then
        SarychUI.DragMode:RegisterFrame("focusFrame", FocusFrame, {
            dragText = "Фокус",
            dragInsetRight = 22,
            interceptSetPoint = false,
            getPoint = FrameGetPoint("focusFrame", "focusFrameX", "focusFrameY", 350, -150),
            onPositionChanged = function(point, relativePoint, xOfs, yOfs)
                FrameOnPositionChanged("focusFrame", "focusFrameX", "focusFrameY", point, relativePoint, xOfs, yOfs)
            end
        })
    end
    if PetFrame and not (self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode()) then
        SarychUI.DragMode:RegisterFrame("petFrame", PetFrame, {
            dragText = "Питомец",
            interceptSetPoint = false,
            getPoint = FrameGetPoint("petFrame", "petFrameX", "petFrameY", -514, 100),
            onPositionChanged = function(point, relativePoint, xOfs, yOfs)
                FrameOnPositionChanged("petFrame", "petFrameX", "petFrameY", point, relativePoint, xOfs, yOfs)
            end
        })
    end
end

-- Apply position drag mode settings
function module:ApplyPositionDragMode()
    if not SarychUI.DragMode then return end
    local showGrid = false
    for _, entry in ipairs({
        {"playerFrame", PlayerFrame, "showPlayerDragFrame"},
        {"targetFrame", TargetFrame, "showTargetDragFrame"},
        {"focusFrame", FocusFrame, "showFocusDragFrame"},
    }) do
        local id, frame, flag = unpack(entry)
        local enabled = self:IsFramePositionEnabled(id)
        local show = enabled and (SettingOn(flag, 0) or SettingOn("showPositionDragFrame", 0))
        local grid = enabled and (show or SettingOn("showPositionGrid", 0))
        if frame then SarychUI.DragMode:EnableEditMode(id, enabled, show, grid) end
        showGrid = showGrid or grid
    end

    local petEnabled = self:IsFramePositionEnabled("petFrame")
    local showPet = petEnabled and GetSetting('showPetDragFrame', 0) == 1
    local petData = SarychUI.DragMode:GetFrameData("petFrame")
    if PetFrame and not (self.IsNativePlayerVehicleMode and self:IsNativePlayerVehicleMode())
        and (petEnabled or (petData and petData._suiWasEnabled)) then
        SarychUI.DragMode:EnableEditMode("petFrame", petEnabled, showPet, showPet)
        if petData then petData._suiWasEnabled = petEnabled end
    end
    local secondaryGrid = self.ApplySecondaryPositionDragMode and self:ApplySecondaryPositionDragMode()
    SarychUI.DragMode:ShowGrid(showGrid or showPet or secondaryGrid)
end

-- Export options hook (populated in options.lua)
function module:GetOptions()
    return {}
end

-- BossNTargetFrame:Hide/Show comes from Blizzard's TargetFrame_Update. Once that
-- path is tainted, combat blocks the protected call and spams ADDON_ACTION_BLOCKED.
-- Keep the real methods out of combat. During combat, remember the last request
-- and apply it on PLAYER_REGEN_ENABLED.
local bossVisibilityPending
local bossVisibilityFrame

local function ForEachBossTargetFrame(func)
    for i = 1, 5 do
        local frame = _G["Boss" .. i .. "TargetFrame"]
        if frame then
            func(frame)
        end
    end
end

local function RestoreBossMethods(frame)
    frame.Show = nil
    frame.Hide = nil
end

local function ApplyBossVisibility(frame, action)
    RestoreBossMethods(frame)
    if action == "hide" then
        frame:Hide()
    elseif action == "show" and UnitExists(frame.unit) then
        frame:Show()
    end
end

local function FlushBossVisibility()
    if InCombatLockdown() then
        if bossVisibilityFrame then
            bossVisibilityFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
        return
    end
    ForEachBossTargetFrame(RestoreBossMethods)
    if not bossVisibilityPending then
        return
    end
    local pending = bossVisibilityPending
    bossVisibilityPending = nil
    for frame, action in pairs(pending) do
        ApplyBossVisibility(frame, action)
    end
end

local function RememberBossVisibility(frame, action)
    bossVisibilityPending = bossVisibilityPending or {}
    bossVisibilityPending[frame] = action
    bossVisibilityFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
end

local function InstallBossCombatStubs()
    ForEachBossTargetFrame(function(frame)
        if not frame:IsProtected() then
            return
        end
        frame.Show = function(self)
            RememberBossVisibility(self, "show")
        end
        frame.Hide = function(self)
            RememberBossVisibility(self, "hide")
        end
    end)
end

bossVisibilityFrame = CreateFrame("Frame")
bossVisibilityFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
bossVisibilityFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
bossVisibilityFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        InstallBossCombatStubs()
    else
        FlushBossVisibility()
    end
end)
if InCombatLockdown() then
    InstallBossCombatStubs()
end
