-- Rendering adapters; recognition and display policy live in NameplateTotems.
local module = SarychUI.modules.health_indicators
local Totems = SarychUI.NameplateTotems
local lib = LibStub("LibNameplates-1.0", true)
if not lib then return end
local driver = CreateFrame("Frame")
driver:Hide()
local active = false
local states, hooked = {}, setmetatable({}, {__mode="k"})
local Paint, SyncPolling
local pulseEnabled = false
local pulseKinds = { e6 = false, w1 = false }
local pulseIcons = {}
local awesomeUnits = setmetatable({}, {__mode="k"})
local pulseDriver = CreateFrame("Frame")
pulseDriver:Hide()

local function UseAwesome()
    local compat = SarychUI.Compatibility
    return compat and compat:IsAwesomeWotlkEnabled() or false
end

local function PlateIdentity(root)
    local frame = root.UnitFrame
    if UseAwesome() then
        local unit = awesomeUnits[root] or root.namePlateUnitToken or (frame and frame.unit)
        if unit and UnitExists(unit) and SarychUI.NameplateProvider:GetNamePlateForUnit(unit) == root then
            return UnitName(unit), UnitGUID(unit), UnitIsPlayer(unit)
        end
        awesomeUnits[root] = nil
        unit = root.namePlateUnitToken or (frame and frame.unit)
        if unit and UnitExists(unit) and SarychUI.NameplateProvider:GetNamePlateForUnit(unit) == root then
            return UnitName(unit), UnitGUID(unit), UnitIsPlayer(unit)
        end
    end
    if frame then
        return frame.UnitName, frame.guid or lib:GetGUID(root),
            frame.UnitType ~= "FRIENDLY_NPC" and frame.UnitType ~= "ENEMY_NPC"
    end
    local text = lib:GetNameRegion(root)
    local name = text and text:GetText()
    if not name and lib.plateRegions[root] then name = lib:GetName(root) end
    return name, lib:GetGUID(root), lib:GetType(root) ~= "NPC"
end

local function HidePulse(root)
    local icon = pulseIcons[root]
    if icon then SarychUI.TremorIcon:Hide(icon._suiTremorView) end
    pulseIcons[root] = nil
    if not next(pulseIcons) then pulseDriver:Hide() end
end

local function DrawPulse(root, icon)
    local name, guid, isPlayer = PlateIdentity(root)
    local kind = Totems:Resolve(name, guid, isPlayer)
    if not root:IsShown() or not icon:IsShown() or not pulseKinds[kind] then
        HidePulse(root)
        return
    end
    local now = GetTime()
    local ticks = kind == "w1" and SarychUI.CleansingTicks or SarychUI.TremorTicks
    local record = ticks and ticks:Get(guid, now)
    if record then
        icon._suiTremorView = icon._suiTremorView or SarychUI.TremorIcon:Create(icon, icon.texture)
        SarychUI.TremorIcon:Draw(icon._suiTremorView, record.start, now, "nameplate")
    else
        -- Seeing a plate is not evidence of when the totem was summoned.
        SarychUI.TremorIcon:Hide(icon._suiTremorView)
    end
end

function module:UpdateTotemPulse(root, icon)
    if not pulseEnabled or not icon then HidePulse(root); return end
    if pulseIcons[root] and pulseIcons[root] ~= icon then HidePulse(root) end
    pulseIcons[root] = icon
    DrawPulse(root, icon)
    if next(pulseIcons) then pulseDriver:Show() end
end

local pulseElapsed = 0
pulseDriver:SetScript("OnUpdate", function(_, delta)
    pulseElapsed = pulseElapsed + delta
    if pulseElapsed < .05 then return end
    pulseElapsed = 0
    for root, icon in pairs(pulseIcons) do DrawPulse(root, icon) end
end)

local function SetDistanceAnchor(root, icon)
    if root._suiTotemIconAnchor == icon then return end
    root._suiTotemIconAnchor = icon
    if _G.Autolos and _G.Autolos.RefreshNameplate then
        _G.Autolos.RefreshNameplate(root, {layoutOnly=true})
    end
end

local function Restore(root)
    HidePulse(root)
    SarychUI.NameplateVisibility:SetHidden(root, "totem", false)
    local state = states[root]
    if not state then return end
    if state.icon then state.icon:Hide() end
    SetDistanceAnchor(root, nil)
    if state.host then state.host:SetAlpha(state.alpha); state.host = nil end
end

local function ClassicAction(root)
    local presentation = SarychUI.NameplateNativePresentation
    if presentation then
        local action, texture, key = presentation:Get("totems", root)
        if action and action ~= "hide" then return action, texture, key end
        if presentation:HasOwner(root) and not action then
            presentation:Fallback("totems", root, false)
            return
        end
    end
    local name, guid, isPlayer = PlateIdentity(root)
    if not name or name == "" or (lib.plateChildren and not lib.plateChildren[root]) then
        if presentation then presentation:Fallback("totems", root, true) end
        return
    end
    local action, texture, key = Totems:GetRenderAction(name, guid, isPlayer)
    if presentation then presentation:Fallback("totems", root, action == "icons") end
    return action, texture, key
end

function module:GetTotemDisplay(frame)
    if not active then return end
    local presentation = SarychUI.NameplateNativePresentation
    if presentation then
        local root = frame.GetParent and frame:GetParent()
        local action, texture, key = presentation:Get("totems", root or frame)
        if action and action ~= "hide" then return action, texture, key end
    end
    return Totems:GetRenderAction(frame.UnitName, frame.guid,
        frame.UnitType ~= "FRIENDLY_NPC" and frame.UnitType ~= "ENEMY_NPC")
end

function module:PrepareTotemNameplate(root)
    if not active then return end
    local presentation = SarychUI.NameplateNativePresentation
    if root:IsShown() and presentation and not presentation:ShouldPaint("totems", root) then return end
    if not hooked[root] then
        hooked[root] = true
        root:HookScript("OnShow", function() if active then module:PrepareTotemNameplate(root) end end)
        root:HookScript("OnHide", function()
            if SarychUI.NameplateNativePresentation then SarychUI.NameplateNativePresentation:ForgetVisual("totems", root) end
            awesomeUnits[root] = nil; Restore(root)
        end)
    end
    if active then Paint(root) end
    if SyncPolling then SyncPolling() end
end

Paint = function(root)
    if root.UnitFrame then
        Restore(root)
        local frame = root.UnitFrame
        local action, texture = module:GetTotemDisplay(frame)
        local pack = _G.SarychUI_ElvUI_NamePlates
        local np = pack and pack[1] and pack[1]:GetModule("NamePlates", true)
        if np and (frame._suiTotemAction ~= action or frame._suiTotemTexture ~= texture) then
            np:StyleFilterUpdate(frame, "SARYCHUI_TOTEM")
        end
        module:UpdateTotemPulse(root, frame.IconOnlyChanged and not frame.VisibilityChanged and frame.IconFrame or nil)
        return
    end
    if not active or not root:IsShown() or SarychUI:GetNameplateMode() == "elvui" then Restore(root); return end
    local action, texture = ClassicAction(root)
    local host = root._suiClassicVisual
    if not host or (action ~= "hide" and action ~= "icons") then Restore(root); return end
    local state = states[root]
    if not state then state = {}; states[root] = state end
    if state.host ~= host then
        Restore(root)
        state.host, state.alpha = host, host:GetAlpha()
    end
    host:SetAlpha(0)
    SarychUI.NameplateVisibility:SetHidden(root, "totem", action == "hide")
    if action == "hide" or not texture then
        HidePulse(root)
        if state.icon then state.icon:Hide() end
        SetDistanceAnchor(root, nil)
        return
    end
    if not state.icon then
        local icon = CreateFrame("Frame", nil, root)
        icon._suiPlateAura = true
        icon:EnableMouse(false)
        icon:SetSize(32,32)
        icon:SetPoint("CENTER", root, "CENTER", 0, -6)
        icon.texture = icon:CreateTexture(nil,"ARTWORK")
        icon.texture:SetAllPoints()
        state.icon = icon
    end
    local scale = (module.GetNameplateScale and module:GetNameplateScale() or 1)
        * (module.GetTotemIconScale and module:GetTotemIconScale() or 1)
    if state.icon:GetScale() ~= scale then state.icon:SetScale(scale) end
    local level = root:GetFrameLevel() + 10
    if state.icon:GetFrameLevel() ~= level then state.icon:SetFrameLevel(level) end
    if state.icon.texture:GetTexture() ~= texture then state.icon.texture:SetTexture(texture) end
    if not state.icon:IsShown() then state.icon:Show() end
    SetDistanceAnchor(root, state.icon)
    module:UpdateTotemPulse(root, state.icon)
end

local function Refresh()
    for root in pairs(states) do if not active or not root:IsShown() then Restore(root) end end
    for _, plate in lib:IteratePlates() do
        local root = lib.realPlate[plate] or plate
        module:PrepareTotemNameplate(root)
        if not active then Paint(root) end
    end
    local pack = _G.SarychUI_ElvUI_NamePlates
    local np = pack and pack[1] and pack[1]:GetModule("NamePlates", true)
    if np and np.VisiblePlates then
        for frame in pairs(np.VisiblePlates) do Paint(frame:GetParent()) end
    end
end

driver:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_LOGOUT" then Totems:SyncNativeSuppression(true); return end
    if event == "NAME_PLATE_UNIT_ADDED" and UseAwesome() then
        local root = SarychUI.NameplateProvider:GetNamePlateForUnit(unit)
        if root then
            awesomeUnits[root] = unit
            if SarychUI.NameplateNativePresentation then SarychUI.NameplateNativePresentation:ForgetVisual("totems", root) end
            module:PrepareTotemNameplate(root)
        end
        -- The event identifies one plate. Late native/classic setup is still
        -- covered by OnShow and the existing periodic reconciliation.
        return
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        for root, token in pairs(awesomeUnits) do
            if token == unit then awesomeUnits[root] = nil; Restore(root) end
        end
        return
    elseif event == "PLAYER_ENTERING_WORLD" then
        wipe(awesomeUnits)
    end
    local presentation = SarychUI.NameplateNativePresentation
    if (event == "PLAYER_TARGET_CHANGED" or event == "UPDATE_MOUSEOVER_UNIT")
        and presentation and not presentation:NeedsFallback("totems") then return end
    Refresh()
end)
local elapsed = 0
local function Reconcile(_, delta)
    elapsed = elapsed + delta
    if elapsed < .1 then return end
    elapsed = 0; Refresh()
    if SyncPolling then SyncPolling() end
end
SyncPolling = function()
    if active and SarychUI:GetNameplateMode() ~= "elvui" then
        driver:SetScript("OnUpdate", Totems:NeedsLuaReconciliation() and Reconcile or nil)
    end
end

function module:RefreshTotems()
    if SarychUI.NameplateNativePresentation then SarychUI.NameplateNativePresentation:InvalidateVisual("totems") end
    Totems:SyncNativeSuppression()
    local db = SarychUI:GetModuleProfile("health_indicators")
    local icons = db and db.enabled ~= false and Totems:GetMode() == "icons"
    pulseKinds.e6 = icons and db.tremorAnimation ~= false
        and (not db.totemEnabled or db.totemEnabled.e6 ~= false) or false
    pulseKinds.w1 = icons and db.cleansingAnimation ~= false
        and (not db.totemEnabled or db.totemEnabled.w1 ~= false) or false
    pulseEnabled = pulseKinds.e6 or pulseKinds.w1
    SarychUI.TremorTicks:SetConsumer("nameplates", pulseKinds.e6)
    if SarychUI.CleansingTicks then
        SarychUI.CleansingTicks:SetConsumer("nameplates", pulseKinds.w1)
    end
    if not pulseEnabled then for root in pairs(pulseIcons) do HidePulse(root) end end
    local configured = db and db.totemDisplay ~= nil
    if db and db.totemEnabled then
        for _, enabled in pairs(db.totemEnabled) do if enabled == false then configured = true; break end end
    end
    active = db and db.enabled ~= false and db.totemSettingsEnabled ~= false and configured or false
    driver:UnregisterAllEvents()
    driver:SetScript("OnUpdate", nil)
    elapsed = 0
    if SarychUI.NameplateNativeSuppression and SarychUI.NameplateNativeSuppression.active then driver:RegisterEvent("PLAYER_LOGOUT") end
    -- ElvUI already calls its style engine on show and identity updates.
    if active and SarychUI:GetNameplateMode() ~= "elvui" then
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
        driver:RegisterEvent("PLAYER_TARGET_CHANGED")
        driver:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
        if UseAwesome() then
            driver:RegisterEvent("NAME_PLATE_UNIT_ADDED")
            driver:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        else
            wipe(awesomeUnits)
        end
        if Totems:NeedsLuaReconciliation() then driver:SetScript("OnUpdate", Reconcile) end
        driver:Show()
    else
        driver:Hide()
    end
    Refresh()
end

function module:DisableTotems()
    Totems:SyncNativeSuppression(true)
    driver:SetScript("OnUpdate", nil)
    wipe(awesomeUnits)
    pulseEnabled = false
    pulseKinds.e6, pulseKinds.w1 = false, false
    for root in pairs(pulseIcons) do HidePulse(root) end
    SarychUI.TremorTicks:SetConsumer("nameplates", false)
    if SarychUI.CleansingTicks then SarychUI.CleansingTicks:SetConsumer("nameplates", false) end
    active = false; elapsed = 0
    driver:UnregisterAllEvents(); driver:Hide()
    Refresh()
end

SarychUI.NameplateProvider:Subscribe("nameplate_totems", function()
    if active then module:RefreshTotems() end
end)

do
local presentation = SarychUI.NameplateNativePresentation
if presentation then
    presentation:RegisterAdapter("totems", function(root)
        if not active then return end
        if root then
            if module.PrepareNativeNameplate then module:PrepareNativeNameplate(root) end
            if root:IsShown() then module:PrepareTotemNameplate(root) end
        else Refresh() end
        driver:SetScript("OnUpdate", Totems:NeedsLuaReconciliation() and Reconcile or nil)
    end)
end
end
