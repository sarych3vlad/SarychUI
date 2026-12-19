-- SarychUI Frame Module Options
-- Options UI for frame positioning, text and visuals

local moduleName = "frame"
local L = SarychUI.L

-- Get module
local module = SarychUI:GetModule(moduleName)
if not module then return end

-- Early exit if AceConfig not available
if not LibStub or not LibStub("AceConfig-3.0", true) then
    return
end

local function isEnabled()
    return SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName] and SarychUI.db.profile.modules[moduleName].enabled
end

local function FrameDB()
    return SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules.frame
end

local function isOn(key)
    local db = FrameDB()
    if not db then return false end
    local v = db[key]
    return v == 1 or v == true
end

local function RefreshFramePreviews()
    if SarychUI.UnitFramePreview then SarychUI.UnitFramePreview:RefreshAll() end
end

local function RefreshConfig()
    RefreshFramePreviews()
    if SarychUI and SarychUI.NotifySarychUIOptionsChange then
        SarychUI:NotifySarychUIOptionsChange()
    elseif SarychUI and SarychUI.RefreshConfig then
        SarychUI:RefreshConfig()
    end
end

-- The client CVar remains the sole setting. The section master switches
-- between the stock 64px render target and a useful enabled size (128px).
local PORTRAIT_ICON = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
local portraitSizes = {64, 128, 256}
local portraitSizeAllowed = {}
for _, size in ipairs(portraitSizes) do portraitSizeAllowed[size] = true end

local function VisualAPI()
    return SarychUI.NativeAPI and SarychUI.NativeAPI.Visuals
end

local function PortraitResolutionAvailable()
    local compat = SarychUI.Compatibility
    if not compat or not compat.IsAwesomeWotlkEnabled or not compat:IsAwesomeWotlkEnabled() then return false end
    local api = VisualAPI()
    return api and type(api.HasExtensions) == "function" and api:HasExtensions("portraits")
        and type(api.IsCVarAvailable) == "function" and api:IsCVarAvailable("sarychPortraitTexelSize") or false
end

local function PortraitResolution()
    if not PortraitResolutionAvailable() then return 64 end
    return VisualAPI():ReadCVarNumber("sarychPortraitTexelSize", 64)
end

local function SetPortraitResolution(value)
    if not isEnabled() or not PortraitResolutionAvailable() or not portraitSizeAllowed[value] then return end
    if PortraitResolution() == value then return end
    if VisualAPI():WriteCVar("sarychPortraitTexelSize", value) then
        if module.SchedulePortraitResolutionRefresh then module:SchedulePortraitResolutionRefresh() end
        RefreshConfig()
    end
end

local function GetPortraitResolutionOptions()
    local function Unavailable() return not isEnabled() or not PortraitResolutionAvailable() end
    local api = VisualAPI()
    if api and type(api.WatchCVars) == "function" then api:WatchCVars({"sarychPortraitTexelSize"}) end
    return {
        type = "group", name = function() return PORTRAIT_ICON .. SarychUI:T("ui.unit_frames.portrait_resolution") end, order = 0,
        suiLiveBodyDisabled = true,
        suiBodyDisabled = function() return Unavailable() or PortraitResolution() <= 64 end,
        suiDetailTitleHighlight = true, suiClientModeNote = true,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                desc = "ui.unit_frames.portrait_resolution_enabled_desc",
                disabled = Unavailable,
                get = function() return PortraitResolutionAvailable() and PortraitResolution() > 64 end,
                set = function(_, value) SetPortraitResolution(value and 128 or 64) end,
            },
            settings = {
                type = "group", name = "", inline = true, order = 1,
                args = {
                    resolution = {
                        type = "select", name = "ui.unit_frames.portrait_resolution_size", order = 1,
                        disabled = function() return Unavailable() or PortraitResolution() <= 64 end,
                        values = function()
                            local values = {__order = portraitSizes}
                            for _, size in ipairs(portraitSizes) do values[size] = tostring(size) .. " x " .. tostring(size) end
                            return values
                        end,
                        get = PortraitResolution,
                        set = function(_, value) SetPortraitResolution(tonumber(value)) end,
                    },
                },
            },
        },
    }
end

local function ApplyFrameSettings()
    local db = FrameDB()
    if db and module:IsAppearanceSectionEnabled("portraits") and db.classIconEnabled == 1 and db.classIconStyle == "replace" then
        db.hideFrameLevel = 0
    end
    if SarychUI.ApplyLiveModule then
        SarychUI.ApplyLiveModule(module)
    elseif module.ApplySettings then
        module:ApplySettings()
    end
    if SarychUI.UnitFramePreview then SarychUI.UnitFramePreview:RefreshAll() end
end

-- Read Blizzard CVars directly: there is no second copy in the profile.
local statusTextCVars = {
    playerStatusText = "STATUS_TEXT_PLAYER",
    petStatusText = "STATUS_TEXT_PET",
    partyStatusText = "STATUS_TEXT_PARTY",
    targetStatusText = "STATUS_TEXT_TARGET",
    statusTextPercentage = "STATUS_TEXT_PERCENT",
}
local statusTextEvents = {}
for cvar, event in pairs(statusTextCVars) do
    statusTextEvents[string.lower(cvar)] = true
    statusTextEvents[string.lower(event)] = true
end
local statusTextWatcher = CreateFrame("Frame")
statusTextWatcher:RegisterEvent("CVAR_UPDATE")
local function StatusTextChanged(name)
    local key = string.lower(tostring(name))
    if not statusTextEvents[key] then return end
    local groups = SarychUI.modules and SarychUI.modules.group_frames
    if groups and groups.OnClassicTextCVar and (key == "partystatustext" or key == "status_text_party"
        or key == "statustextpercentage" or key == "status_text_percent") then
        groups:OnClassicTextCVar(key == "partystatustext" or key == "status_text_party")
    end
    if module.RefreshStatusText then module:RefreshStatusText() end
    RefreshConfig()
end
statusTextWatcher:SetScript("OnEvent", function(_, _, name) StatusTextChanged(name) end)
-- SetCVar without its optional event argument is also used by other addons.
hooksecurefunc("SetCVar", StatusTextChanged)

local function StatusTextOption(cvar, name, order)
    return {
        type = "toggle", name = name, order = order,
        get = function() return GetCVar(cvar) == "1" end,
        set = function(_, value)
            SetCVar(cvar, value and "1" or "0", statusTextCVars[cvar])
        end,
    }
end

local function IsUnitFrameLayersEnabled()
    return SarychUI.UnitFrameLayers and SarychUI.UnitFrameLayers:IsEnabled()
end

local function UnitFrameLayersDB()
    return SarychUI.UnitFrameLayers and SarychUI.UnitFrameLayers:Settings()
end

local function FrameForUnit(unit)
    if unit == "player" then return PlayerFrame end
    if unit == "target" then return TargetFrame end
    if unit == "focus" then return FocusFrame end
    local n = type(unit) == "string" and unit:match("^party(%d+)$")
    if n then return _G["PartyMemberFrame" .. n] end
    return _G[unit .. "Frame"]
end

local function RefreshUnitFrameLayersHealthColors()
    if type(UpdateHealthBarColor) ~= "function" then return end
    local units = { "player", "target", "focus", "party1", "party2", "party3", "party4" }
    for i = 1, #units do
        local unit = units[i]
        local frame = FrameForUnit(unit)
        -- Native frames own their unit field. Even assigning the same value
        -- taints reads in PlayerFrameDropDown_Initialize and secure UI paths.
        if frame and frame.unit then
            if not frame.healthbar then
                local name = frame.GetName and frame:GetName()
                frame.healthbar = name and _G[name .. "HealthBar"] or nil
            end
            -- РўРѕР»СЊРєРѕ РїРµСЂРµРєСЂР°СЃРєР°: UnitFrameHealthBar_Update РїРѕСЃР»Рµ РЅРµС‘ СЃРЅРѕРІР° СЃС‚Р°РІРёС‚ Р·РµР»С‘РЅС‹Р№.
            UpdateHealthBarColor(frame)
        end
    end
    -- РџСЂСЏРјРѕР№ РїСЂРѕС…РѕРґ РїРѕ РёР·РІРµСЃС‚РЅС‹Рј Р±Р°СЂР°Рј (РЅР° СЃР»СѓС‡Р°Р№ СЂР°СЃСЃРёРЅС…СЂРѕРЅР° frame.healthbar)
    local bars = {
        { PlayerFrame, PlayerFrameHealthBar, "player" },
        { TargetFrame, TargetFrameHealthBar, "target" },
        { FocusFrame, FocusFrameHealthBar, "focus" },
    }
    for i = 1, #bars do
        local frame, bar = bars[i][1], bars[i][2]
        if frame and bar and frame.unit then
            if frame.healthbar ~= bar then frame.healthbar = bar end
            UpdateHealthBarColor(frame)
        end
    end
    local preview = SarychUI.FramePvpPreview
    if preview and preview.SetLiveValue then
        local db = UnitFrameLayersDB()
        if db then
            preview:SetLiveValue("classColorHP", db.classColorHP ~= false)
            preview:SetLiveValue("playerClassColorHP", db.playerClassColorHP == true)
        else
            preview:RefreshAll()
        end
    elseif preview and preview.RefreshAll then
        preview:RefreshAll()
    end
    if SarychUI.UnitFramePreview then SarychUI.UnitFramePreview:RefreshAll() end
end

local function ApplyPositionDrag()
    if module.ApplyPositionDragMode then
        module:ApplyPositionDragMode()
    end
end

local function ToggleFrameDrag(frameId, enabled)
    if enabled then
        local db = FrameDB()
        for id, flag in pairs({ playerFrame = "showPlayerDragFrame", targetFrame = "showTargetDragFrame",
            focusFrame = "showFocusDragFrame", petFrame = "showPetDragFrame",
            targetTargetFrame = "showTargetTargetDragFrame", focusTargetFrame = "showFocusTargetDragFrame" }) do
            if db and id ~= frameId then db[flag] = 0 end
        end
    end
    local panel = SarychUI and (SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel)
    if panel and panel.Toggle then
        panel:Toggle(frameId, enabled)
        return
    end
    ApplyPositionDrag()
end

local function FrameDefault(key, fallback)
	local d = SarychUI.defaults and SarychUI.defaults.profile.modules.frame
	if d and d[key] ~= nil then
		return d[key]
	end
	return fallback
end

-- Move only this unit frame вЂ” other "РџРѕ СѓРјРѕР»С‡Р°РЅРёСЋ" buttons stay put.
local function ApplyOneFramePos(frame, frameId, x, y)
	if not frame or (InCombatLockdown and InCombatLockdown()) then
		return
	end
	if SarychUI.DragMode then
		local data = SarychUI.DragMode:GetFrameData(frameId)
		if data then
			data.justDragged = false
			data.isMoving = false
		end
	end
	if module.SetSecondaryFramePosition and module:SetSecondaryFramePosition(frameId, x, y) then return end
	if frameId == "playerFrame" and module.ApplyNativePlayerVehiclePosition
		and module:ApplyNativePlayerVehiclePosition(x, y) then return end
	if SarychUI.DragMode and SarychUI.DragMode.SetFramePosition then
		SarychUI.DragMode:SetFramePosition(frameId, "CENTER", "CENTER", x, y)
		return
	end
	local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(frameId)
	local setPoint = (data and data.originalSetPoint) or frame.SetPoint
	frame:ClearAllPoints()
	setPoint(frame, "CENTER", UIParent, "CENTER", x, y)
end

local function ResetFramePos(xKey, yKey, xFallback, yFallback, frameId, frame)
	local db = FrameDB()
	if not db then return end
	local x = FrameDefault(xKey, xFallback)
	local y = FrameDefault(yKey, yFallback)
	db[xKey] = x
	db[yKey] = y
	local panel = SarychUI and (SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel)
	if not (panel and panel.SyncDraftIfOpen and panel:SyncDraftIfOpen(frameId, x, y)) then
		ApplyOneFramePos(frame or _G[frameId], frameId, x, y)
	end
	if SarychUI.SyncOpenOptionsValues then
		SarychUI:SyncOpenOptionsValues()
	else
		RefreshConfig()
	end
end

local function NotifyCombatPreview(key, value)
    local preview = SarychUI and SarychUI.CombatIndicatorPreview
    if not preview then return end
    if key ~= nil and preview.SetLiveValue then
        preview:SetLiveValue(key, value)
    elseif preview.RefreshAll then
        preview:RefreshAll()
    end
end

local function OnCombatSetting(key, value)
    -- During slider drag the preview already tracks via SetLiveValue/LayoutLive.
    if SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging() then
        return
    end
    local preview = SarychUI and SarychUI.CombatIndicatorPreview
    if preview then
        if preview.ClearLiveValue then
            preview:ClearLiveValue(key)
        end
        if preview.SetActiveKey then
            preview:SetActiveKey(key)
        end
        if preview.RefreshAll then
            preview:RefreshAll()
        end
    end
end

-- All character-frame position controls use the same editing and reset path.
local function CloseFramePositionEditor(frameId, dragFlag)
    local db = FrameDB()
    if db then db[dragFlag] = 0 end
    local panel = SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel
    if panel and panel.IsOpen and panel:IsOpen()
        and panel.GetFrameId and panel:GetFrameId() == frameId then
        panel:Close(false)
    end
end

local function PositionBox(prefix, title, frameName, dragFlag, defaultX, defaultY, order, xDesc, yDesc, dragDesc)
    local frameId = prefix .. "Frame"
    local function Enabled() return module:IsFramePositionEnabled(frameId) end
    local args = {
        enabled = {
            type = "toggle", name = "ui.enable_a54eaf37", order = 0,
            get = function() return module:IsFramePositionEnabled(frameId, true) end,
            disabled = InCombatLockdown,
            set = function(_, value)
                if InCombatLockdown() then return end
                local db = FrameDB(); if not db then return end
                if frameId == "petFrame" and value and module.InitializePetPosition then module:InitializePetPosition() end
                db[frameId == "petFrame" and "changePetPosition" or frameId .. "PositionEnabled"] = value and 1 or 0
                if not value then
                    CloseFramePositionEditor(frameId, dragFlag)
                end
                ApplyFrameSettings()
                ApplyPositionDrag()
                RefreshConfig()
                if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
            end,
        },
    }
    for index, axis in ipairs({ "X", "Y" }) do
        local key = frameId .. axis
        args[prefix .. "_" .. string.lower(axis)] = {
            type = "range", name = index == 1 and "ui.x_offset_0b923c73" or "ui.y_offset_f7f3fdd7",
            desc = index == 1 and xDesc or yDesc,
            min = -2000, max = 2000, step = 1, order = index,
            hidden = function() return not module:IsFramePositionEnabled(frameId, true) end,
            disabled = function() return not Enabled() or InCombatLockdown() end,
            get = function() local db = FrameDB(); return db and db[key] or 0 end,
            set = function(_, value)
                local db = FrameDB(); if not db then return end
                db[key] = value
                local panel = SarychUI.PositionDragPanel
                if panel and panel.SyncDraftIfOpen then
                    panel:SyncDraftIfOpen(frameId, db[frameId .. "X"] or 0, db[frameId .. "Y"] or 0)
                end
                ApplyFrameSettings()
            end,
        }
    end
    args[prefix .. "Drag"] = {
        type = "execute", order = 3, width = "full", suiFullRow = true, desc = dragDesc,
        hidden = function() return not module:IsFramePositionEnabled(frameId, true) end,
        disabled = function() return not Enabled() or InCombatLockdown() end,
        name = function()
            return SarychUI:T(isOn(dragFlag) and "ui.options_76e4992833" or "ui.options_0510004a87")
        end,
        func = function()
            local db = FrameDB(); if not db then return end
            local enabled = not isOn(dragFlag)
            db[dragFlag] = enabled and 1 or 0
            ToggleFrameDrag(frameId, enabled)
            RefreshConfig()
        end,
        suiResetDefaults = function()
            ResetFramePos(frameId .. "X", frameId .. "Y", defaultX, defaultY, frameId, _G[frameName])
        end,
    }
    return { type = "group", name = title, order = order, inline = true, args = args }
end

local function ScaleBox(frameId)
    return {
        type = "group", name = "ui.frame_scale_6bfd4954", order = 2, inline = true,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 1,
                get = function() return module:IsFrameScaleEnabled(frameId, true) end,
                disabled = InCombatLockdown,
                set = function(_, value)
                    if InCombatLockdown() then return end
                    local db = FrameDB(); if not db then return end
                    db[frameId == "petFrame" and "changePetScale" or frameId .. "ScaleEnabled"] = value and 1 or 0
                    ApplyFrameSettings()
                    RefreshConfig()
                end,
            },
            scale = {
                type = "range", name = "ui.scale_e037e967", order = 2, width = "full",
                min = 0.5, max = 2, step = 0.05, isPercent = true,
                hidden = function() return not module:IsFrameScaleEnabled(frameId, true) end,
                disabled = function() return not module:IsFrameScaleEnabled(frameId) or InCombatLockdown() end,
                get = function() return module:GetFrameScaleValue(frameId) end,
                set = function(_, value)
                    if InCombatLockdown() then return end
                    local db = FrameDB(); if not db then return end
                    db[frameId .. "Scale"] = value
                    ApplyFrameSettings()
                end,
            },
        },
    }
end

local function FramePositionPage(prefix, title, frameName, dragFlag, defaultX, defaultY, order, xDesc, yDesc, dragDesc)
    local frameId = prefix .. "Frame"
    local function Enabled() return module:IsFrameLayoutEnabled(frameId) end
    return { type = "group", name = title, order = order,
        disabled = prefix == "pet" and function() return module.IsNativePlayerVehicleMode and module:IsNativePlayerVehicleMode() end or nil,
        suiDetailFooter = prefix == "pet" and function()
            if module.IsNativePlayerVehicleMode and module:IsNativePlayerVehicleMode() then
                return "ui.unit_frames.vehicle.pet_note"
            end
        end or nil,
        suiLiveBodyDisabled = true, suiBodyDisabled = function() return not Enabled() end, args = {
        enabled = {
            type = "toggle", name = "ui.enable_a54eaf37", order = 0,
            get = Enabled, disabled = InCombatLockdown,
            set = function(_, value)
                if InCombatLockdown() then return end
                local db = FrameDB(); if not db then return end
                db[frameId .. "LayoutEnabled"] = value and 1 or 0
                if not value then CloseFramePositionEditor(frameId, dragFlag) end
                ApplyFrameSettings()
                ApplyPositionDrag()
                RefreshConfig()
            end,
        },
        positionBox = PositionBox(prefix, "ui.change_frame_layout_15df02f4", frameName, dragFlag,
            defaultX, defaultY, 1, xDesc, yDesc, dragDesc),
        scaleBox = ScaleBox(prefix .. "Frame"),
    } }
end

function module:GetOptions()
    local options = {
        type = "group",
        name = L and (L["Frames"] or SarychUI:T("ui.frames_ce7f103c")) or SarychUI:T("ui.frames_ce7f103c"),
        desc = L and (L["Frames_Description"] or SarychUI:T("ui.options_c2c2b2642f")) or SarychUI:T("ui.options_c2c2b2642f"),
        childGroups = "tab",
        args = {
            -- General tab
            general = {
                type = "group",
                name = L and (L["General"] or SarychUI:T("ui.general_b250a3d6")) or SarychUI:T("ui.general_b250a3d6"),
                order = 1,
                args = {
                    header = {
                        type = "header",
                        name = L and (L["Frames"] or SarychUI:T("ui.frames_ce7f103c")) or SarychUI:T("ui.frames_ce7f103c"),
                        order = 1,
                    },
                    enabled = {
                        suiModuleEnable = true,
                        type = "toggle",
                        name = L and (L["Enable_Module"] or SarychUI:T("ui.enable_module_b623b573")) or SarychUI:T("ui.enable_module_b623b573"),
                        desc = "ui.enable_or_disable_the_module_ce99024f",
                        order = 2,
                        width = "full",
                        get = function()
                            return SarychUI.db.profile.modules[moduleName].enabled
                        end,
                        set = function(info, value)
                            SarychUI.db.profile.modules[moduleName].enabled = value
                            if value then
                                SarychUI:EnableModule(moduleName)
                            else
                                SarychUI:DisableModule(moduleName)
                            end
                        end,
                    },
                },
            },

            -- Each frame owns independent position and scale controls.
            move = {
                type = "group", name = "ui.positions_and_scale_14cee8fd", order = 2,
                disabled = function() return not isEnabled() end,
                childGroups = "tree", suiTwoPane = true, suiListSort = "order", suiShowEnabledState = true,
                suiTitleAccent = true,
                args = {
                    playerBox = FramePositionPage("player", "ui.player_f54f58cf", "PlayerFrame", "showPlayerDragFrame", -514, 200, 1,
                        "ui.player_frame_horizontal_offset_3f787562", "ui.player_frame_vertical_offset_3b0c8bb6", "ui.show_a_frame_and_box_to_drag_the_player_frame_273d79c4"),
                    targetBox = FramePositionPage("target", "ui.target_1d6ae787", "TargetFrame", "showTargetDragFrame", -240, 200, 2,
                        "ui.target_frame_horizontal_offset_b338c1be", "ui.target_frame_vertical_offset_49088333", "ui.show_a_frame_and_box_to_drag_the_target_frame_cc579683"),
                    focusBox = FramePositionPage("focus", "ui.focus_1913a1d2", "FocusFrame", "showFocusDragFrame", 350, -150, 3,
                        "ui.focus_frame_horizontal_offset_e352e819", "ui.focus_frame_vertical_offset_28c9aa48", "ui.show_a_frame_and_box_to_drag_the_focus_frame_85480b1a"),
                    targetTargetBox = FramePositionPage("targetTarget", "ui.unit_frames.target_target", "TargetFrameToT", "showTargetTargetDragFrame", 0, 0, 4,
                        "ui.unit_frames.relative_offset", "ui.unit_frames.relative_offset", "ui.unit_frames.relative_drag"),
                    focusTargetBox = FramePositionPage("focusTarget", "ui.unit_frames.focus_target", "FocusFrameToT", "showFocusTargetDragFrame", 0, 0, 5,
                        "ui.unit_frames.relative_offset", "ui.unit_frames.relative_offset", "ui.unit_frames.relative_drag"),
                    pets = FramePositionPage("pet", "ui.pets_61161ec5", "PetFrame", "showPetDragFrame",
                        (FrameDB() or {}).petFrameDefaultX or -514, (FrameDB() or {}).petFrameDefaultY or 100, 6,
                        "ui.text_2efabbc4", "ui.text_e22a12d7", "ui.text_9970f435"),
                },
            },

            -- Combat Indicator tab
            combat = {
                type = "group",
                name = "|TInterface\\CharacterFrame\\UI-StateIcon:28:28:0:0:256:128:128:256:0:61|t " .. SarychUI:T("ui.combat_indicator_302a8b8d"),
                order = 5,
                disabled = function() return not isEnabled() end,
                args = {
                    preview = {
                        type = "description",
                        name = "",
                        order = 0,
                        width = "full",
                        suiPreview = "CombatIndicatorPreview",
                    },
                    enableBox = {
                        type = "group",
                        name = "ui.combat_indicator_settings_2df3007e",
                        order = 1,
                        inline = true,
                        args = {
                            enable_combat_indicator = {
                                type = "toggle",
                                name = "ui.enable_a54eaf37",
                                desc = "ui.show_the_combat_indicator_on_player_target_and_f_efc174e8",
                                order = 1,
                                width = "full",
                                get = function() return isOn("enableCombatIndicator") end,
                                set = function(_, value)
                                    local db = FrameDB(); if not db then return end
                                    db.enableCombatIndicator = value and 1 or 0
                                    ApplyFrameSettings()
                                    NotifyCombatPreview("enableCombatIndicator", value and 1 or 0)
                                    RefreshConfig()
                                end,
                            },
                            combat_scale = {
                                type = "range",
                                name = "ui.scale_e037e967",
                                desc = "ui.combat_indicator_scale_0_3_30_1_0_100_2_0_200_69def275",
                                min = 0.3, max = 2.0, step = 0.05,
                                order = 2,
                                width = "full",
                                suiPreviewKey = "combatIndicatorScale",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorScale or 0.85
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorScale = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorScale", v)
                                end,
                                hidden = function() return not isOn("enableCombatIndicator") end,
                            },
                        },
                    },
                    playerBox = {
                        type = "group",
                        name = "ui.player_f54f58cf",
                        order = 2,
                        inline = true,
                        suiTwoCol = true,
                        hidden = function() return not isOn("enableCombatIndicator") end,
                        args = {
                            combat_player_resting = {
                                type = "select",
                                name = "ui.combat.safe_zone",
                                order = 0,
                                width = "full",
                                suiFullRow = true,
                                values = {
                                    respect = SarychUI:T("ui.combat.respect_safe_zone"),
                                    ignore = SarychUI:T("ui.combat.ignore_safe_zone"),
                                    __order = { "respect", "ignore" },
                                },
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorPlayerRespectResting == 0 and "ignore" or "respect"
                                end,
                                set = function(_, value)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorPlayerRespectResting = value == "ignore" and 0 or 1
                                    ApplyFrameSettings()
                                    RefreshConfig()
                                end,
                            },
                            combat_player_x = {
                                type = "range",
                                name = "ui.x_offset_0b923c73",
                                desc = "ui.player_combat_indicator_horizontal_offset_b8b4902e",
                                min = -500, max = 500, step = 1,
                                order = 1,
                                suiPreviewKey = "combatIndicatorPlayerX",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorPlayerX or 33
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorPlayerX = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorPlayerX", v)
                                end,
                            },
                            combat_player_y = {
                                type = "range",
                                name = "ui.y_offset_f7f3fdd7",
                                desc = "ui.player_combat_indicator_vertical_offset_f6498e5b",
                                min = -500, max = 500, step = 1,
                                order = 2,
                                suiPreviewKey = "combatIndicatorPlayerY",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorPlayerY or 38
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorPlayerY = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorPlayerY", v)
                                end,
                            },
                        },
                    },
                    targetBox = {
                        type = "group",
                        name = "ui.target_1d6ae787",
                        order = 3,
                        inline = true,
                        suiTwoCol = true,
                        hidden = function() return not isOn("enableCombatIndicator") end,
                        args = {
                            combat_target_x = {
                                type = "range",
                                name = "ui.x_offset_0b923c73",
                                desc = "ui.target_combat_indicator_horizontal_offset_4f3c79b8",
                                min = -500, max = 500, step = 1,
                                order = 1,
                                suiPreviewKey = "combatIndicatorTargetX",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorTargetX or 57
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorTargetX = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorTargetX", v)
                                end,
                            },
                            combat_target_y = {
                                type = "range",
                                name = "ui.y_offset_f7f3fdd7",
                                desc = "ui.target_combat_indicator_vertical_offset_f3e679de",
                                min = -500, max = 500, step = 1,
                                order = 2,
                                suiPreviewKey = "combatIndicatorTargetY",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorTargetY or 0
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorTargetY = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorTargetY", v)
                                end,
                            },
                        },
                    },
                    focusBox = {
                        type = "group",
                        name = "ui.focus_1913a1d2",
                        order = 4,
                        inline = true,
                        suiTwoCol = true,
                        hidden = function() return not isOn("enableCombatIndicator") end,
                        args = {
                            combat_focus_x = {
                                type = "range",
                                name = "ui.x_offset_0b923c73",
                                desc = "ui.focus_combat_indicator_horizontal_offset_725ca9be",
                                min = -500, max = 500, step = 1,
                                order = 1,
                                suiPreviewKey = "combatIndicatorFocusX",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorFocusX or 57
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorFocusX = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorFocusX", v)
                                end,
                            },
                            combat_focus_y = {
                                type = "range",
                                name = "ui.y_offset_f7f3fdd7",
                                desc = "ui.focus_combat_indicator_vertical_offset_4e683b56",
                                min = -500, max = 500, step = 1,
                                order = 2,
                                suiPreviewKey = "combatIndicatorFocusY",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorFocusY or 0
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorFocusY = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorFocusY", v)
                                end,
                            },
                        },
                    },
                    specialBox = {
                        type = "group",
                        name = "ui.special_case_offsets_6580e057",
                        order = 5,
                        inline = true,
                        suiTwoCol = true,
                        hidden = function() return not isOn("enableCombatIndicator") end,
                        args = {
                            combat_elite_offset = {
                                type = "range",
                                name = "ui.elite_mob_offset_a1e8986d",
                                desc = "ui.extra_indicator_offset_for_elite_rare_and_boss_u_1aa497f3",
                                min = 0, max = 100, step = 1,
                                order = 1,
                                suiPreviewKey = "combatIndicatorEliteOffset",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorEliteOffset or 30
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorEliteOffset = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorEliteOffset", v)
                                end,
                            },
                            combat_rogue_offset = {
                                type = "range",
                                name = "ui.rogue_offset_acc825a0",
                                desc = "ui.extra_indicator_offset_for_rogue_vs_normal_mobs__8f6def7f",
                                min = 0, max = 50, step = 1,
                                order = 2,
                                suiPreviewKey = "combatIndicatorRogueOffset",
                                get = function()
                                    local db = FrameDB()
                                    return db and db.combatIndicatorRogueOffset or 10
                                end,
                                set = function(_, v)
                                    local db = FrameDB(); if not db then return end
                                    db.combatIndicatorRogueOffset = v
                                    ApplyFrameSettings()
                                    OnCombatSetting("combatIndicatorRogueOffset", v)
                                end,
                            },
                        },
                    },
                    focusComboBox = {
                        type = "group",
                        name = L and (L["Focus Combo Points"] or SarychUI:T("ui.options_7616685b4b")) or SarychUI:T("ui.options_7616685b4b"),
                        desc = L and (L["Added by suggestion: Hannahmckay"] or SarychUI:T("ui.options_5ab82ee598")) or SarychUI:T("ui.options_5ab82ee598"),
                        order = 6,
                        inline = true,
                        suiHelpIcon = true,
                        args = {
                            enable_focus_combo_points = {
                                type = "toggle",
                                name = L and (L["Enable"] or SarychUI:T("ui.enable_a54eaf37")) or SarychUI:T("ui.enable_a54eaf37"),
                                desc = L and (L["Focus Combo Points Desc"] or SarychUI:T("ui.options_ad7820d635")) or SarychUI:T("ui.options_ad7820d635"),
                                order = 1,
                                width = "full",
                                suiPreviewKey = "enableFocusComboPoints",
                                get = function() return isOn("enableFocusComboPoints") end,
                                set = function(_, value)
                                    local db = FrameDB(); if not db then return end
                                    db.enableFocusComboPoints = value and 1 or 0
                                    ApplyFrameSettings()
                                    NotifyCombatPreview("enableFocusComboPoints", value and 1 or 0)
                                    RefreshConfig()
                                end,
                            },
                        },
                    },
                },
            },

            -- Text tab
            text = {
                type = "group",
                name = "ui.indicator_text_771c2829",
                order = 3,
                disabled = function() return not isEnabled() end,
                args = {
                    textDisplayMode = {
                        type = "select",
                        name = "ui.unit_frames.indicator_type",
                        order = 0,
                        values = {
                            __order = { "show", "bfa" },
                            show = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
                            bfa = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. " (BFA)|r",
                        },
                        get = function() return FrameDB().textIndicatorMode == "bfa" and "bfa" or "show" end,
                        set = function(_, value)
                            local db = FrameDB()
                            db.textIndicatorSections = db.textIndicatorSections or {}
                            if db.textIndicatorSections.visibility == nil then
                                db.textIndicatorSections.visibility = module:IsTextSectionEnabled("visibility")
                            end
                            db.textIndicatorMode = value == "bfa" and "bfa" or "show"
                            ApplyFrameSettings()
                            RefreshConfig()
                        end,
                    },
                    blizzardTextBox = {
                        type = "group",
                        name = "",
                        order = 1,
                        inline = true,
                        suiThreeCol = true,
                        args = {
                            player = StatusTextOption("playerStatusText", "ui.player_f54f58cf", 1),
                            pet = StatusTextOption("petStatusText", "ui.pet_31cd9c45", 2),
                            party = StatusTextOption("partyStatusText", "ui.party_907efbd4", 3),
                            target = StatusTextOption("targetStatusText", "ui.target_1d6ae787", 4),
                            percent = StatusTextOption("statusTextPercentage", "ui.options_1b1725098a", 5),
                            thousandsSeparator = {
                                type = "toggle",
                                name = "ui.unit_frames.thousands_separator",
                                desc = "ui.unit_frames.thousands_separator_desc",
                                order = 6,
                                hidden = function() return FrameDB().textIndicatorMode ~= "bfa" end,
                                disabled = function() return FrameDB().shortStatusValues == true end,
                                get = function() return FrameDB().bfaThousandsSeparator == true end,
                                set = function(_, value)
                                    FrameDB().bfaThousandsSeparator = value and true or false
                                    module:RefreshStatusText()
                                end,
                            },
                        },
                    },
                    visibilityBox = {
                        type = "group",
                        name = "ui.unit_frames.display_conditions",
                        order = 1.5,
                        inline = true,
                        hidden = function()
                            local mode = FrameDB().textIndicatorMode
                            return mode == "bfa"
                        end,
                        args = {
                            show_on_alt = {
                                type = "toggle",
                                name = "ui.show_while_holding_cffffd700alt_r_59389ba9",
                                desc = "ui.show_text_indicators_hp_mp_text_only_while_alt_i_62a2f79f",
                                order = 1,
                                width = "full",
                                suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                get = function() return SarychUI.db.profile.modules.frame.showOnAlt == 1 end,
								set = function(_, v)
									SarychUI.db.profile.modules.frame.showOnAlt = v and 1 or 0
									ApplyFrameSettings()
									RefreshConfig()
								end,
                            },
                            show_in_combat = {
                                type = "toggle",
                                name = "ui.show_during_combat_7ee0fb06",
                                desc = "ui.always_show_text_indicators_hp_mp_text_during_co_a0a7bf5c",
                                order = 2,
                                width = "full",
                                hidden = function() return not isOn("showOnAlt") end,
                                get = function() return SarychUI.db.profile.modules.frame.showTextIndicatorsInCombat == true end,
                                set = function(_, v)
                                    SarychUI.db.profile.modules.frame.showTextIndicatorsInCombat = v and true or false
                                    if module.UpdateCombatState then
                                        module:UpdateCombatState()
                                    end
                                    ApplyFrameSettings()
                                    RefreshConfig()
                                end,
                            },
                            fade_after_combat = {
                                type = "toggle",
                                name = "ui.smooth_fade_in_out_642867f1",
                                desc = "ui.smoothly_fade_text_indicators_in_when_entering_c_f5a16181",
                                order = 3,
                                width = "full",
                                hidden = function()
                                    return not isOn("showOnAlt") or FrameDB().showTextIndicatorsInCombat ~= true
                                end,
                                disabled = function() return SarychUI.db.profile.modules.frame.showTextIndicatorsInCombat ~= true end,
                                get = function() return SarychUI.db.profile.modules.frame.textIndicatorsFadeAfterCombat == true end,
                                set = function(_, v)
                                    SarychUI.db.profile.modules.frame.textIndicatorsFadeAfterCombat = v and true or false
                                    ApplyFrameSettings()
                                    RefreshConfig()
                                end,
                            },
                            fade_time = {
                                type = "range",
                                name = "ui.animation_time_a171576d",
                                desc = "ui.fade_in_out_time_for_text_indicators_seconds_61038a21",
                                min = 0.1,
                                max = 2.0,
                                step = 0.1,
                                order = 4,
                                width = "full",
                                hidden = function()
                                    return not isOn("showOnAlt") or FrameDB().showTextIndicatorsInCombat ~= true
                                        or FrameDB().textIndicatorsFadeAfterCombat ~= true
                                end,
                                disabled = function() return SarychUI.db.profile.modules.frame.showTextIndicatorsInCombat ~= true or SarychUI.db.profile.modules.frame.textIndicatorsFadeAfterCombat ~= true end,
                                get = function() return SarychUI.db.profile.modules.frame.textIndicatorsFadeTime or 0.4 end,
                                set = function(_, v)
                                    SarychUI.db.profile.modules.frame.textIndicatorsFadeTime = v
                                    ApplyFrameSettings()
                                end,
                            },
                        },
                    },
                    textSizeBox = {
                        type = "group",
                        name = "ui.unit_frames.change_text_size",
                        order = 2,
                        inline = true,
                        args = {
                            scale = {
                                type = "range",
                                name = "ui.unit_frames.status_text_scale",
                                desc = "ui.unit_frames.status_text_scale_desc",
                                order = 1,
                                min = 0.5, max = 1.5, step = 0.05,
                                isPercent = true,
                                width = "full",
                                get = function() return module:GetStatusTextScale(true) end,
                                set = function(_, value)
                                    FrameDB().statusTextScale = value
                                    module:ApplyTextIndicators()
                                end,
                            },
                        },
                    },
                    percentagesBox = {
                        type = "group",
                        name = "ui.health_percents_21a5d614",
                        hidden = function() return FrameDB().textIndicatorMode == "bfa" end,
                        order = 3,
                        inline = true,
                        args = {
                            target_percent = {
                                type = "toggle",
                                name = "ui.show_cffffd700target_r_health_percent_98bb6aa1",
                                desc = "ui.show_cffffd700target_r_health_percent_on_the_fra_2cc2e515",
                                order = 1,
                                width = "full",
                                get = function() return SarychUI.db.profile.modules.frame.showTargetPercent == 1 end,
                                set = function(_, v) SarychUI.db.profile.modules.frame.showTargetPercent = v and 1 or 0; ApplyFrameSettings() end,
                            },
                            focus_percent = {
                                type = "toggle",
                                name = "ui.show_cffffd700focus_r_health_percent_b9d9d628",
                                desc = "ui.show_cffffd700focus_r_health_percent_on_the_fram_b5847a0d",
                                order = 2,
                                width = "full",
                                get = function() return SarychUI.db.profile.modules.frame.showFocusPercent == 1 end,
                                set = function(_, v) SarychUI.db.profile.modules.frame.showFocusPercent = v and 1 or 0; ApplyFrameSettings() end,
                            },
                            show_percentages_on_alt = {
                                type = "toggle",
                                name = "ui.show_percents_while_holding_cffffd700alt_r_c645b06e",
                                desc = "ui.show_health_percents_only_while_alt_is_held_720fab1a",
                                order = 3,
                                width = "full",
                                suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                get = function() return SarychUI.db.profile.modules.frame.showPercentagesOnAlt == 1 end,
                                set = function(_, v) SarychUI.db.profile.modules.frame.showPercentagesOnAlt = v and 1 or 0; ApplyFrameSettings() end,
                            },
                        },
                    },
                    classBox = {
                        type = "group",
                        name = "ui.class_rules_for_percent_display_e60e5762",
                        hidden = function() return FrameDB().textIndicatorMode == "bfa" end,
                        order = 4,
                        inline = true,
                        args = {
                            warlock_always = {
                                type = "toggle",
                                name = "ui.cffffd700warlock_r_always_show_until_threshold_a0663dd5",
                                desc = "ui.for_cffffd700warlocks_r_always_show_cffffd700tar_a08386de",
                                order = 1,
                                width = "full",
                                get = function() return SarychUI.db.profile.modules.frame.warlockAlways == 1 end,
                                set = function(_, v) SarychUI.db.profile.modules.frame.warlockAlways = v and 1 or 0; ApplyFrameSettings() end,
                            },
                            warlock_threshold = {
                                type = "range",
                                name = "ui.cffffd700target_r_health_threshold_bb9e97c5",
                                desc = "ui.cffffd700target_r_health_threshold_percent_1_100_c5c99f42",
                                order = 2,
                                min = 1,
                                max = 100,
                                step = 1,
                                width = "full",
                                disabled = function() return SarychUI.db.profile.modules.frame.warlockAlways ~= 1 end,
                                get = function() return SarychUI.db.profile.modules.frame.warlockThreshold or 25 end,
                                set = function(_, v) SarychUI.db.profile.modules.frame.warlockThreshold = v; ApplyFrameSettings() end,
                            },
                        },
                    },
                },
            },

            -- Visual tab
            visual = {
                type = "group",
                name = "ui.appearance_c407960b",
                order = 4,
                disabled = function() return not isEnabled() end,
                childGroups = "tab",
                args = {
                    -- Frames appearance tab (preview + PVP + portraits)
                    pvp = {
                        type = "group",
                        name = "ui.frames_ce7f103c",
                        order = 1,
                        args = {
                            preview = {
                                type = "description",
                                name = "",
                                order = 0,
                                width = "full",
                                suiPreview = "FramePvpPreview",
                            },
                            hideLevelBox = {
                                type = "group",
                                name = "ui.hide_level_on_frames_ed781d3a",
                                order = 1,
                                inline = true,
                                hidden = function()
                                    local db = FrameDB()
                                    return module:IsAppearanceSectionEnabled("portraits") and db.classIconEnabled == 1 and db.classIconStyle == "replace"
                                end,
                                args = {
                                    hide_frame_level = {
                                        type = "toggle",
                                        name = "ui.enable_a54eaf37",
                                        desc = "ui.hides_the_level_number_on_player_target_and_focu_f1b80927",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "hideFrameLevel",
                                        get = function() return SarychUI.db.profile.modules.frame.hideFrameLevel == 1 end,
                                        set = function(_, v) SarychUI.db.profile.modules.frame.hideFrameLevel = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                },
                            },
                            hideEliteBox = {
                                type = "group",
                                name = "ui.hide_elite_border",
                                order = 1.05,
                                inline = true,
                                args = {
                                    hide_elite_border = {
                                        type = "toggle",
                                        name = "ui.enable_a54eaf37",
                                        desc = "ui.hide_elite_border_desc",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "hideEliteBorder",
                                        get = function() return FrameDB().hideEliteBorder == 1 end,
                                        set = function(_, v) FrameDB().hideEliteBorder = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                },
                            },
                            classNamesBox = {
                                type = "group",
                                name = "ui.class_colored_names_07036e8e",
                                order = 1.1,
                                inline = true,
                                args = {
                                    class_colored_names = {
                                        type = "toggle",
                                        name = "ui.enable_a54eaf37",
                                        desc = "ui.colors_names_on_target_and_focus_frames_by_class_2ee662fd",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "classColoredNames",
                                        get = function() return SarychUI.db.profile.modules.frame.classColoredNames == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classColoredNames = v and 1 or 0
                                            ApplyFrameSettings()
                                            RefreshConfig()
                                        end,
                                    },
                                    class_colored_names_exclude_player = {
                                        type = "toggle",
                                        name = "ui.exclude_player_frame_23a89d59",
                                        desc = "ui.do_not_color_the_name_on_the_player_frame_applie_ef2a4fbc",
                                        order = 2,
                                        width = "full",
                                        hidden = function() return SarychUI.db.profile.modules.frame.classColoredNames ~= 1 end,
                                        suiPreviewKey = "classColoredNamesExcludePlayer",
                                        get = function() return SarychUI.db.profile.modules.frame.classColoredNamesExcludePlayer == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classColoredNamesExcludePlayer = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                },
                            },
                            classColorHPBox = {
                                type = "group",
                                name = "ui.class_color_for_health_bar_820c8c62",
                                desc = "ui.text_43d43b39",
                                order = 1.15,
                                inline = true,
                                suiHelpIcon = true,
                                disabled = function() return not IsUnitFrameLayersEnabled() end,
                                args = {
                                    classColorHP = {
                                        type = "toggle",
                                        name = "ui.class_color_for_health_bar_820c8c62",
                                        desc = "ui.colors_the_target_focus_and_other_players_health_940bdce5",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "classColorHP",
                                        get = function()
                                            local db = UnitFrameLayersDB()
                                            local val = db and db.classColorHP
                                            return module:IsAppearanceSectionEnabled("health") and val ~= false
                                        end,
                                        set = function(_, value)
                                            local db = UnitFrameLayersDB()
                                            if not db then return end
                                            db.classColorHP = value and true or false
                                            local frameDb = FrameDB()
                                            frameDb.appearanceSections = frameDb.appearanceSections or {}
                                            frameDb.appearanceSections.health = value == true
                                            if SarychUI.UnitFrameLayers then
                                                SarychUI.UnitFrameLayers:SetUnitFrameColorsEnabled(value)
                                                SarychUI.UnitFrameLayers:RefreshResourcePrediction()
                                            end
                                            RefreshUnitFrameLayersHealthColors()
                                            RefreshConfig()
                                        end,
                                    },
                                    playerClassColorHP = {
                                        type = "toggle",
                                        name = "ui.unit_frames.player_class_color",
                                        desc = "ui.colors_the_player_health_bar_by_class_if_disable_6dce8ef0",
                                        order = 2,
                                        width = "full",
                                        suiPreviewKey = "playerClassColorHP",
                                        hidden = function()
                                            if not IsUnitFrameLayersEnabled() then
                                                return false
                                            end
                                            local db = UnitFrameLayersDB()
                                            return not db or db.classColorHP == false
                                        end,
                                        disabled = function()
                                            if not IsUnitFrameLayersEnabled() then
                                                return true
                                            end
                                            local db = UnitFrameLayersDB()
                                            return not db or db.classColorHP == false
                                        end,
                                        get = function()
                                            local db = UnitFrameLayersDB()
                                            return db and db.playerClassColorHP == true
                                        end,
                                        set = function(_, value)
                                            local db = UnitFrameLayersDB()
                                            if not db then return end
                                            db.playerClassColorHP = value and true or false
                                            RefreshUnitFrameLayersHealthColors()
                                        end,
                                    },

                                },
                            },
							leaderIconBox = {
                                type = "group",
                                name = "ui.unit_frames.disable_leader_icon",
                                order = 1.25,
                                inline = true,
                                args = {
                                    hide_leader_icon = {
                                        type = "toggle",
                                        name = "ui.text_46d6ed48",
                                        desc = "ui.text_b6ce1877",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "hideLeaderIcon",
                                        get = function() return SarychUI.db.profile.modules.frame.hideLeaderIcon == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.hideLeaderIcon = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                },
                            },
                            restStateBox = {
                                type = "group",
                                name = "ui.unit_frames.disable_rest_state",
                                order = 1.2,
                                inline = true,
                                args = {
                                    hide_player_rest_state = {
                                        type = "toggle",
                                        name = "ui.text_2245ae1f",
                                        desc = "ui.text_76f80fdd",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "hidePlayerRestState",
                                        get = function() return SarychUI.db.profile.modules.frame.hidePlayerRestState == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.hidePlayerRestState = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                },
                            },
                            nameBgBox = {
                                type = "group",
                                name = "ui.unit_frames.change_name_background",
                                order = 2,
                                inline = true,
                                suiSelectWithColor = true,
                                args = {
                                    enabled = {
                                        type = "toggle",
                                        name = "ui.enable_a54eaf37",
                                        desc = "ui.replaces_the_default_colored_background_behind_n_a7385018",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "nameBackgroundEnabled",
                                        get = function() return SarychUI.db.profile.modules.frame.nameBackgroundEnabled == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.nameBackgroundEnabled = v and 1 or 0
                                            ApplyFrameSettings()
                                            RefreshConfig()
                                        end,
                                    },
                                    mode = {
                                        type = "select",
                                        name = "",
                                        desc = "ui.custom_background_your_color_and_opacity_class_c_5d363890",
                                        order = 2,
                                        values = {
                                            custom = SarychUI:T("ui.options_d0b5b705b3"),
                                            class = SarychUI:T("ui.options_e670d10107"),
                                            __order = { "custom", "class" },
                                        },
                                        hidden = function() return SarychUI.db.profile.modules.frame.nameBackgroundEnabled ~= 1 end,
                                        suiPreviewKey = "nameBackgroundMode",
                                        get = function() return SarychUI.db.profile.modules.frame.nameBackgroundMode or "custom" end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.nameBackgroundMode = v
                                            ApplyFrameSettings()
                                            RefreshConfig()
                                        end,
                                    },
                                    color = {
                                        type = "color",
                                        name = "",
                                        desc = "ui.color_and_opacity_of_the_background_behind_the_n_8510128f",
                                        hasAlpha = true,
                                        order = 3,
                                        hidden = function()
                                            local db = SarychUI.db.profile.modules.frame
                                            return db.nameBackgroundEnabled ~= 1 or db.nameBackgroundMode ~= "custom"
                                        end,
                                        suiPreviewKey = "nameBackgroundColor",
                                        get = function()
                                            local c = SarychUI.db.profile.modules.frame.nameBackgroundColor or { 0, 0, 0, 0 }
                                            local r, g, b, a = c[1], c[2], c[3], c[4]
                                            if r == nil then r = 0 end
                                            if g == nil then g = 0 end
                                            if b == nil then b = 0 end
                                            if a == nil then a = 0 end
                                            return r, g, b, a
                                        end,
                                        set = function(_, r, g, b, a)
                                            SarychUI.db.profile.modules.frame.nameBackgroundColor = { r, g, b, a }
                                            ApplyFrameSettings()
                                        end,
                                    },
                                    excludePlayer = {
                                        type = "toggle",
                                        name = "ui.exclude_player_frame_23a89d59",
                                        desc = "ui.do_not_change_the_name_background_on_the_player__f708825b",
                                        order = 4,
                                        width = "full",
                                        hidden = function()
                                            local db = SarychUI.db.profile.modules.frame
                                            return db.nameBackgroundEnabled ~= 1 or db.nameBackgroundMode ~= "class"
                                        end,
                                        suiPreviewKey = "nameBackgroundExcludePlayer",
                                        get = function() return SarychUI.db.profile.modules.frame.nameBackgroundExcludePlayer == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.nameBackgroundExcludePlayer = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                },
                            },
                            iconsBox = {
                                type = "group",
                                name = "ui.pvp_icons_bc0c1b5c",
                                order = 4,
                                inline = true,
                                args = {
                                    hide_player_pvp = {
                                        type = "toggle",
                                        name = "ui.hide_cffffd700player_r_pvp_icons_24e7dd7c",
                                        desc = "ui.hide_pvp_icons_on_the_cffffd700player_r_frame_8fe0217e",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "hidePlayerPVP",
                                        get = function() return SarychUI.db.profile.modules.frame.hidePlayerPVP == 1 end,
                                        set = function(_, v) SarychUI.db.profile.modules.frame.hidePlayerPVP = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                    hide_target_pvp = {
                                        type = "toggle",
                                        name = "ui.hide_cffffd700target_r_pvp_icons_789ac413",
                                        desc = "ui.hide_pvp_icons_on_the_cffffd700target_r_frame_21dbbf96",
                                        order = 2,
                                        width = "full",
                                        suiPreviewKey = "hideTargetPVP",
                                        get = function() return SarychUI.db.profile.modules.frame.hideTargetPVP == 1 end,
                                        set = function(_, v) SarychUI.db.profile.modules.frame.hideTargetPVP = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                    hide_focus_pvp = {
                                        type = "toggle",
                                        name = "ui.hide_cffffd700focus_r_pvp_icons_b7ad6da8",
                                        desc = "ui.hide_pvp_icons_on_the_cffffd700focus_r_frame_5975a54b",
                                        order = 3,
                                        width = "full",
                                        suiPreviewKey = "hideFocusPVP",
                                        get = function() return SarychUI.db.profile.modules.frame.hideFocusPVP == 1 end,
                                        set = function(_, v) SarychUI.db.profile.modules.frame.hideFocusPVP = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                },
                            },
                            timerBox = {
                                type = "group",
                                name = "ui.pvp_timer_e22f7336",
                                order = 5,
                                inline = true,
                                args = {
                                    pvp_timer = {
                                        type = "toggle",
                                        name = "ui.hide_pvp_timer_47e95358",
                                        desc = "ui.hide_pvp_status_timer_838184ed",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "hidePVPTimer",
                                        get = function() return SarychUI.db.profile.modules.frame.hidePVPTimer == 1 end,
                                        set = function(_, v) SarychUI.db.profile.modules.frame.hidePVPTimer = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                    pvp_timer_on_alt = {
                                        type = "toggle",
                                        name = "ui.show_pvp_timer_while_holding_cffffd700alt_r_d864049e",
                                        desc = "ui.show_pvp_timer_only_while_alt_is_held_1762e166",
                                        order = 2,
                                        width = "full",
                                        suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                        suiPreviewKey = "pvpTimerOnAlt",
                                        disabled = function() return SarychUI.db.profile.modules.frame.hidePVPTimer ~= 1 end,
                                        get = function() return SarychUI.db.profile.modules.frame.pvpTimerOnAlt == 1 end,
                                        set = function(_, v) SarychUI.db.profile.modules.frame.pvpTimerOnAlt = v and 1 or 0; ApplyFrameSettings() end,
                                    },
                                },
                            },
                            portraitsBox = {
                                type = "group",
                                name = "ui.portrait_changes_6f93c307",
                                desc = "ui.class_spec_icon_instead_of_the_portrait_or_a_cla_b2df8ae9",
                                order = 6,
                                inline = true,
                                suiHelpIcon = true,
                                args = {
                                    portrait3D = {
                                        type = "toggle",
                                        name = "ui.3d_portraits_d165af74",
                                        desc = "ui.animated_3d_models_instead_of_portraits_on_all_f_c872f9a5",
                                        order = 0,
                                        width = "full",
                                        suiPreviewKey = "portrait3D",
                                        get = function() return SarychUI.db.profile.modules.frame.portrait3D == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.portrait3D = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                    classIconEnabled = {
                                        type = "toggle",
                                        name = "ui.enable_a54eaf37",
                                        desc = "ui.changes_the_portrait_to_a_class_spec_icon_or_sho_7cbbb711",
                                        order = 1,
                                        width = "full",
                                        suiPreviewKey = "classIconEnabled",
                                        get = function() return SarychUI.db.profile.modules.frame.classIconEnabled == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classIconEnabled = v and 1 or 0
                                            ApplyFrameSettings()
                                            RefreshConfig()
                                        end,
                                    },
                                    classIconStyle = {
                                        type = "select",
                                        name = "",
                                        desc = "ui.cffffd700class_icon_r_round_class_icon_instead_o_9e362fd5",
                                        order = 2,
                                        width = "full",
                                        values = {
                                            class = SarychUI:T("ui.options_b73f9f0b0b"),
                                            spec = SarychUI:T("ui.options_17291d5a96"),
                                            badge = SarychUI:T("ui.options_1f182fb97a"),
                                            separate = SarychUI:T("ui.options_ddbdbe7e31"),
                                            replace = SarychUI:T("ui.options_75b22b6fcb"),
                                            __order = { "class", "spec", "badge", "separate", "replace" },
                                        },
                                        hidden = function() return SarychUI.db.profile.modules.frame.classIconEnabled ~= 1 end,
                                        suiPreviewKey = "classIconStyle",
                                        get = function() return SarychUI.db.profile.modules.frame.classIconStyle or "class" end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classIconStyle = v
                                            ApplyFrameSettings()
                                            -- Rebuild so the options of the chosen style appear.
                                            RefreshConfig()
                                        end,
                                    },
                                    classIconPortraitsPlayer = {
                                        type = "toggle",
                                        name = "ui.class_icon_on_the_cffffd700player_r_frame_0361e0b9",
                                        desc = "ui.change_the_portrait_on_the_player_frame_if_off_t_31986cd4",
                                        order = 3,
                                        width = "full",
                                        suiPreviewKey = "classIconPortraitsPlayer",
                                        hidden = function()
                                            local db = SarychUI.db.profile.modules.frame
                                            local style = db.classIconStyle or "class"
                                            return db.classIconEnabled ~= 1 or style == "separate" or style == "replace"
                                        end,
                                        get = function() return SarychUI.db.profile.modules.frame.classIconPortraitsPlayer == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classIconPortraitsPlayer = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                    classIconPlayer = {
                                        type = "toggle",
                                        name = "ui.class_icon_on_the_cffffd700player_r_frame_0361e0b9",
                                        desc = "ui.show_the_class_icon_on_the_player_frame_if_off_t_6032551b",
                                        order = 4,
                                        width = "full",
                                        suiPreviewKey = "classIconPlayer",
                                        hidden = function()
                                            local db = SarychUI.db.profile.modules.frame
                                            local style = db.classIconStyle or "class"
                                            return db.classIconEnabled ~= 1 or (style ~= "separate" and style ~= "replace")
                                        end,
                                        get = function() return SarychUI.db.profile.modules.frame.classIconPlayer ~= 0 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classIconPlayer = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                    classIconOffsets = {
                                        type = "group", name = "", order = 5, inline = true,
                                        suiColumnGroups = true,
                                        hidden = function()
                                            local db = FrameDB()
                                            return db.classIconEnabled ~= 1 or db.classIconStyle ~= "separate"
                                        end,
                                        args = {
                                            other = {
                                                type = "group", name = "ui.frame.class_icon_offsets_other", order = 1, inline = true,
                                                args = {
                                                    classIconX = {
                                                        type = "range",
                                                        name = "ui.x_offset_0b923c73", desc = "ui.text_238254c1",
                                                        min = -80, max = 80, step = 1, order = 1, width = "full",
                                                        suiPreviewKey = "classIconX",
                                                        get = function()
                                                            local value = FrameDB().classIconX
                                                            if value == nil then return -73 end
                                                            return value
                                                        end,
                                                        set = function(_, value)
                                                            FrameDB().classIconX = value
                                                            ApplyFrameSettings()
                                                        end,
                                                    },
                                                    classIconY = {
                                                        type = "range",
                                                        name = "ui.y_offset_f7f3fdd7", desc = "ui.text_33112b35",
                                                        min = -80, max = 80, step = 1, order = 2, width = "full",
                                                        suiPreviewKey = "classIconY",
                                                        get = function()
                                                            local value = FrameDB().classIconY
                                                            if value == nil then return 43 end
                                                            return value
                                                        end,
                                                        set = function(_, value)
                                                            FrameDB().classIconY = value
                                                            ApplyFrameSettings()
                                                        end,
                                                    },
                                                },
                                            },
                                            player = {
                                                type = "group", name = "ui.frame.class_icon_offsets_player", order = 2, inline = true,
                                                hidden = function() return FrameDB().classIconPlayer == 0 end,
                                                args = {
                                                    classIconPlayerX = {
                                                        type = "range",
                                                        name = "ui.x_offset_0b923c73", desc = "ui.text_238254c1",
                                                        min = -80, max = 80, step = 1, order = 1, width = "full",
                                                        suiPreviewKey = "classIconPlayerX",
                                                        get = function()
                                                            local value = FrameDB().classIconPlayerX
                                                            if value == nil then return 73 end
                                                            return value
                                                        end,
                                                        set = function(_, value)
                                                            FrameDB().classIconPlayerX = value
                                                            ApplyFrameSettings()
                                                        end,
                                                    },
                                                    classIconPlayerY = {
                                                        type = "range",
                                                        name = "ui.y_offset_f7f3fdd7", desc = "ui.text_33112b35",
                                                        min = -80, max = 80, step = 1, order = 2, width = "full",
                                                        suiPreviewKey = "classIconPlayerY",
                                                        get = function()
                                                            local value = FrameDB().classIconPlayerY
                                                            if value == nil then return 43 end
                                                            return value
                                                        end,
                                                        set = function(_, value)
                                                            FrameDB().classIconPlayerY = value
                                                            ApplyFrameSettings()
                                                        end,
                                                    },
                                                },
                                            },
                                        },
                                    },
                                    classIconMaxLevelOnly = {
                                        type = "toggle",
                                        name = "ui.only_at_max_level_2d422377",
                                        desc = "ui.replace_the_level_with_the_class_icon_only_for_m_c92e9e65",
                                        order = 7,
                                        width = "full",
                                        suiPreviewKey = "classIconMaxLevelOnly",
                                        hidden = function()
                                            local db = SarychUI.db.profile.modules.frame
                                            return db.classIconEnabled ~= 1 or db.classIconStyle ~= "replace"
                                        end,
                                        get = function() return SarychUI.db.profile.modules.frame.classIconMaxLevelOnly == 1 end,
                                        set = function(_, v)
                                            SarychUI.db.profile.modules.frame.classIconMaxLevelOnly = v and 1 or 0
                                            ApplyFrameSettings()
                                        end,
                                    },
                                },
                            },
                        },
                    },

                    -- Pets tab
                    pets = {
                        type = "group",
                        name = "ui.pets_61161ec5",
                        order = 2,
                        args = {
                            petsBox = {
                                type = "group",
                                name = "ui.unit_frames.change_pet_names",
                                order = 1,
                                inline = true,
                                args = {
                                    enablePetNameShortening = {
                                        type = "select",
                                        name = "",
                                        desc = "ui.unit_frames.pet_names_desc",
                                        order = 1,
                                        width = "full",
                                        values = {
                                            [0] = SarychUI:T("ui.unit_frames.pet_names_full"),
                                            [1] = SarychUI:T("ui.shorten_long_pet_names_97c879d9"),
                                            [2] = SarychUI:T("ui.unit_frames.pet_names_hide"),
                                            __order = { 0, 1, 2 },
                                        },
                                        get = function()
                                            return SarychUI.db.profile.modules.frame.enablePetNameShortening or 0
                                        end,
                                        set = function(_, val)
                                            SarychUI.db.profile.modules.frame.enablePetNameShortening = val
                                            if module.ApplyPetNameShortening then
                                                module:ApplyPetNameShortening()
                                            end
                                        end,
                                    },
                                },
                            },
                        },
                    },

                },
            },
        },
    }

    local visual = options.args.visual
    local frameAppearance = visual.args.pvp.args
    local petAppearance = visual.args.pets.args
    visual.childGroups = "tree"
    visual.suiTwoPane = true
    visual.suiTitleAccent = true
    visual.suiListSort = "order"
    visual.suiShowEnabledState = true
    visual.args = { preview = frameAppearance.preview }
    frameAppearance.classNamesBox.args.class_colored_names_exclude_player.hidden = nil
    frameAppearance.nameBgBox.args.mode.hidden = nil
    frameAppearance.nameBgBox.args.color.hidden = function() return FrameDB().nameBackgroundMode ~= "custom" and FrameDB().nameBackgroundMode ~= nil end
    frameAppearance.nameBgBox.args.excludePlayer.hidden = function() return FrameDB().nameBackgroundMode ~= "class" end
    frameAppearance.portraitsBox.args.classIconEnabled.name = "ui.unit_frames.class_spec_icons"
    frameAppearance.pvpBox = {
        type = "group", name = "ui.unit_frames.pvp", inline = true,
        args = { icons = frameAppearance.iconsBox, timer = frameAppearance.timerBox },
    }
    frameAppearance.combatTextBox = {
        type = "group", name = "ui.combat_text_3528d535", inline = true, args = {},
    }
    for order, entry in ipairs({
        {"hidePlayerHitIndicator", "ui.disable_combat_text_on_the_cffffd700player_r_fra_a0a8fca4",
            "ui.hide_damage_and_healing_text_on_the_cffffd700pla_32c58c87"},
        {"hidePetHitIndicator", "ui.disable_combat_text_on_the_cffffd700pet_r_frame_07302073",
            "ui.hide_damage_and_healing_text_on_the_cffffd700pet_c00908fc"},
    }) do
        local key = entry[1]
        frameAppearance.combatTextBox.args[key] = {
            type = "toggle", name = entry[2], desc = entry[3], order = order, width = "full",
            get = function() return isOn(key) end,
            set = function(_, value)
                local db = FrameDB(); if not db then return end
                db[key] = value and 1 or 0
                ApplyFrameSettings()
                RefreshConfig()
            end,
        }
    end
    frameAppearance.smoothingBox = {
        type = "group", name = "ui.ufl.name", inline = true,
        disabled = function() return not IsUnitFrameLayersEnabled() end,
        args = {
            enabled = {
                type = "toggle", suiTooltip = function() return "ui.ufl.desc" end, order = 0,
                get = function() local db = UnitFrameLayersDB(); return not db or db.smoothBars ~= false end,
                set = function(_, value)
                    local db = UnitFrameLayersDB(); if not db then return end
                    db.smoothBars = value == true
                    SarychUI.UnitFrameLayers:RefreshCharacterEffects()
                end,
            },
            resourceEffects = {
                type = "toggle", name = "ui.unit_frames.resource_effects", order = 1, width = "full",
                get = function() local db = UnitFrameLayersDB(); return not db or db.resourceEffects ~= false end,
                set = function(_, value)
                    local db = UnitFrameLayersDB(); if not db then return end
                    db.resourceEffects = value == true
                    SarychUI.UnitFrameLayers:RefreshCharacterEffects()
                    RefreshConfig()
                end,
            },
            resourceGainPrediction = {
                type = "toggle", name = "ui.ufl.resource_gain", desc = "ui.ufl.resource_gain_desc",
                order = 3, width = "full",
                get = function() local db = UnitFrameLayersDB(); return not db or db.resourceGainPrediction ~= false end,
                set = function(_, value)
                    local db = UnitFrameLayersDB(); if not db then return end
                    db.resourceGainPrediction = value and true or false
                    SarychUI.UnitFrameLayers:RefreshResourcePrediction()
                    RefreshConfig()
                end,
            },
        },
    }
    local appearancePages = {
        {"hideLevelBox", "hide_frame_level"},
        {"hideEliteBox", "hide_elite_border"},
        {"classNamesBox", "class_colored_names"},
        {"classColorHPBox", "classColorHP", "health"},
        {"restStateBox", "hide_player_rest_state"},
        {"leaderIconBox", "hide_leader_icon"},
        {"nameBgBox", "enabled"},
        {"pvpBox", nil, "pvpIcons"},
        {"portraitsBox", nil, "portraits"},
        {"petsBox", nil, "petNames"},
        {"combatTextBox", nil, "combatText"},
        {"smoothingBox", "enabled"},
    }
    for order, entry in ipairs(appearancePages) do
        local key, toggleKey, section = entry[1], entry[2], entry[3]
        local settings = frameAppearance[key] or petAppearance[key]
        local title, hidden, disabled = settings.name, settings.hidden, settings.disabled
        settings.name, settings.order, settings.hidden, settings.disabled = "", 1, nil, nil
        local enabled = toggleKey and settings.args[toggleKey]
        if enabled then
            settings.args[toggleKey] = nil
        else
            enabled = {
                type = "toggle", order = 0,
                get = function() return module:IsAppearanceSectionEnabled(section) end,
                set = function(_, value)
                    local db = FrameDB(); if not db then return end
                    db.appearanceSections = db.appearanceSections or {}
                    db.appearanceSections[section] = value == true
                    if section == "health" and SarychUI.UnitFrameLayers then
                        SarychUI.UnitFrameLayers:SetUnitFrameColorsEnabled(value)
                        SarychUI.UnitFrameLayers:RefreshResourcePrediction()
                    end
                    ApplyFrameSettings()
                    if section == "petNames" and module.ApplyPetNameShortening then module:ApplyPetNameShortening() end
                end,
            }
        end
        enabled.name = "ui.enable_a54eaf37"
        local set = enabled.set
        enabled.set = function(info, value)
            set(info, value)
            local preview = SarychUI.FramePvpPreview
            if preview and preview.ClearLiveValue then preview:ClearLiveValue() end
            if preview and preview.SetActiveKey then preview:SetActiveKey(nil) end
            RefreshConfig()
        end
        visual.args[key] = {
            type = "group", name = title, order = order, hidden = hidden, disabled = disabled,
            suiLiveBodyDisabled = true, suiBodyDisabled = function() return not enabled.get() end,
            args = key == "pvpBox"
                and { enabled = enabled, icons = settings.args.icons, timer = settings.args.timer }
                or { enabled = enabled, settings = next(settings.args) and settings or nil },
        }
    end

    visual.args.portraitResolutionBox = GetPortraitResolutionOptions()
    visual.args.portraitsBox.order = 0.5

    local text = options.args.text
    text.args.preview = {
        type = "description", name = "", order = -1, width = "full",
        suiPreview = "FrameTextPreview",
    }
    text.childGroups = "tree"
    text.suiTwoPane = true
    text.suiTitleAccent = true
    text.suiListSort = "order"
    text.suiShowEnabledState = true
    local typeSelect = text.args.textDisplayMode
    typeSelect.name = ""
    text.args.textDisplayMode = {
        type = "group", name = "ui.unit_frames.indicator_type", inline = true, order = 0,
        args = { style = typeSelect },
    }
    local blizzardText = text.args.blizzardTextBox
    blizzardText.name = "ui.text_indicators_612c7caf"
    blizzardText.suiTitleAccent = true
    blizzardText.suiHeaderNote = "ui.unit_frames.blizzard_settings_note"
    blizzardText.suiHeaderNoteClick = function()
        SarychUI.WindowChrome:OpenBlizzardOptions(InterfaceOptionsStatusTextPanel)
    end
    text.args.blizzardTextBox = {
        type = "group", name = "", inline = true, order = 1,
        args = { settings = blizzardText },
    }
    for order, entry in ipairs({ {"visibilityBox", "visibility"}, {"textSizeBox", "scale"},
        {"percentagesBox", "percentages"}, {"classBox", "classRules"} }) do
        local key, section = unpack(entry)
        local settings = text.args[key]
        local title, hidden = settings.name, settings.hidden
        settings.name, settings.order, settings.hidden = "", 1, nil
        local enabled = {
            type = "toggle", name = "ui.enable_a54eaf37", order = 0,
            get = function() return module:IsTextSectionEnabled(section) end,
            set = function(_, value)
                local db = FrameDB(); if not db then return end
                db.textIndicatorSections = db.textIndicatorSections or {}
                db.textIndicatorSections[section] = value == true
                module:ApplyTextIndicators()
                RefreshConfig()
            end,
        }
        text.args[key] = {
            type = "group", name = title, order = order + 1, hidden = hidden,
            suiLiveBodyDisabled = true, suiBodyDisabled = function() return not enabled.get() end,
            args = { enabled = enabled, settings = settings },
        }
    end

    local function HideShortValueChoices()
        return not isEnabled() or not FrameDB().shortStatusValues
    end
    local function ShortValueChoice(key, label, order, values)
        return {
            type = "select", name = label, order = order, values = values, width = "full",
            hidden = HideShortValueChoices,
            get = function() return FrameDB()[key] or values.__order[1] end,
            set = function(_, value)
                FrameDB()[key] = value
                module:RefreshStatusText()
            end,
        }
    end
    text.args.shortValues = {
        type = "group", name = "ui.unit_frames.short_values", order = 7,
        suiLiveBodyDisabled = true, suiHideBodyWhenDisabled = true,
        suiBodyDisabled = HideShortValueChoices,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                get = function() return FrameDB().shortStatusValues == true end,
                set = function(_, value)
                    FrameDB().shortStatusValues = value == true
                    module:RefreshStatusText()
                    RefreshConfig()
                    -- The collapsed page has no field visibility watchers.
                    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                end,
            },
            suffix = ShortValueChoice("shortValueSuffix", "ui.unit_frames.thousands_suffix", 2,
                { __order = { "K", "k" }, K = "K", k = "k" }),
            decimal = ShortValueChoice("shortValueDecimal", "ui.unit_frames.decimal_separator", 3, {
                __order = { ".", "," },
                ["."] = SarychUI:T("ui.unit_frames.decimal_dot"),
                [","] = SarychUI:T("ui.unit_frames.decimal_comma"),
            }),
        },
    }

    text._panelTree = { percentagesBox = true }
    local percentages = text.args.percentagesBox
    percentages.suiBorderless = true
    percentages.args.settings.name = "ui.general_d40de76d"
    percentages.args.scale = {
        type = "group", inline = true, name = "ui.scale_e037e967", order = 2,
        args = {
            enabled = {
                type = "toggle", name = "ui.action_bars.change_scale", order = 1, width = "full",
                get = function() return FrameDB().healthPercentScaleEnabled == true end,
                set = function(_, value)
                    FrameDB().healthPercentScaleEnabled = value == true
                    module:UpdateTextIndicatorFonts()
                    RefreshConfig()
                end,
            },
            value = {
                type = "range", name = "ui.scale_e037e967", order = 2, width = "full",
                min = 0.5, max = 2, step = 0.05, isPercent = true,
                hidden = function() return not FrameDB().healthPercentScaleEnabled end,
                get = function() return FrameDB().healthPercentScale or 1 end,
                set = function(_, value)
                    FrameDB().healthPercentScale = value
                    module:UpdateTextIndicatorFonts()
                end,
            },
        },
    }

    local threat = {
        type = "group", name = "ui.unit_frames.threat_percent", order = 6, childGroups = "tab",
        suiLiveBodyDisabled = true, suiBodyDisabled = function() return not isOn("threatTextEnabled") end,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                get = function() return isOn("threatTextEnabled") end,
                set = function(_, value)
                    FrameDB().threatTextEnabled = value == true
                    module:ApplyTextIndicators()
                    RefreshConfig()
                end,
            },
        },
    }
    for index, entry in ipairs({{"Target", "ui.target_1d6ae787"}, {"Focus", "ui.focus_1913a1d2"}}) do
        local key = "threatText" .. entry[1]
        local args = {
            scale = {
                type = "range", name = "ui.scale_e037e967", order = 3,
                min = 0.5, max = 3, step = 0.05, isPercent = true,
                disabled = function() return FrameDB()[key] == false end,
                get = function() return tonumber(FrameDB()[key .. "Scale"]) or 0.9 end,
                set = function(_, value)
                    FrameDB()[key .. "Scale"] = value
                    module:ApplyTextIndicators()
                end,
            },
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                get = function() return FrameDB()[key] ~= false end,
                set = function(_, value)
                    FrameDB()[key] = value == true
                    module:ApplyTextIndicators()
                    RefreshConfig()
                end,
            },
        }
        for order, axis in ipairs({"X", "Y"}) do
            local field, fallback = key .. axis, axis == "Y" and 4 or 0
            args[axis] = {
                type = "range", name = axis, order = order, min = -200, max = 200, step = 1,
                disabled = function() return FrameDB()[key] == false end,
                get = function() return tonumber(FrameDB()[field]) or fallback end,
                set = function(_, value)
                    FrameDB()[field] = value
                    module:ApplyTextIndicators()
                end,
            }
        end
        args.position = {
            type = "group", name = "", inline = true, suiTwoCol = true, order = 1,
            args = { X = args.X, Y = args.Y },
        }
        args.X, args.Y = nil, nil
        threat.args[entry[1]] = {type="group", name=entry[2], order=index + 1, args=args}
    end
    text.args.threatBox = threat

    -- Every text edit (including sliders and the section masters) updates
    -- the same sample without requiring a page change.
    local function BindTextPreview(group)
        for _, option in pairs(group.args or {}) do
            if option.set then
                local set = option.set
                option.set = function(...)
                    set(...)
                    if SarychUI.FrameTextPreview then SarychUI.FrameTextPreview:RefreshAll() end
                end
            end
            if option.args then BindTextPreview(option) end
        end
    end
    BindTextPreview(text)

    local combat = options.args.combat
    combat.childGroups = "tree"
    combat.suiTwoPane = true
    combat.suiTitleAccent = true
    combat.suiHideEmptyTwoPane = true
    combat.suiListSort = "order"
    combat.suiShowEnabledState = true
    combat.args.preview = nil
    local general = combat.args.enableBox
    combat.args.enableBox = { type = "header", name = "ui.combat_indicator_302a8b8d", order = 0,
        suiTitleAccent = true, suiHeaderAction = general.args.enable_combat_indicator }
    combat.args.scaleBox = { type = "group", name = "", inline = true, order = 1,
        hidden = function() return not isOn("enableCombatIndicator") end,
        args = { combat_scale = general.args.combat_scale } }
    local function IndicatorOption(key, default, opt, legacyKey)
        opt.width = "full"
        if opt.type == "range" then opt.suiPreviewKey = key end
        opt.get = function()
            local db = FrameDB()
            if db and db[key] ~= nil then return db[key] end
            return legacyKey and db and db[legacyKey] or default
        end
        opt.set = function(_, value)
            local db = FrameDB(); if not db then return end
            db[key] = value
            if module.ApplyCombatIndicator then module:ApplyCombatIndicator() end
            OnCombatSetting(key, value)
        end
        return opt
    end
    combat.args.scaleBox.args.style = IndicatorOption("combatIndicatorStyle", "blizzard", {
        type="select", name="ui.action_bars.appearance_type", order=1,
        values=function() return {
            __order={"blizzard","icon"},
            blizzard="|cffffd700"..SarychUI:T("ui.action_bars.blizzard_interface").."|r",
            icon=SarychUI:T("ui.attack.style.icon"),
        } end,
    })
    local special = combat.args.specialBox.args
    combat.args.specialBox = nil
    combat.args.eliteBox = { type = "group", inline = true, name = "ui.elite_mob_offset_a1e8986d", order = 5,
        args = { combat_elite_offset = special.combat_elite_offset } }
    combat.args.rogueBox = { type = "group", inline = true, name = "ui.rogue_offset_acc825a0", order = 6,
        args = { combat_rogue_offset = special.combat_rogue_offset } }
    combat.args.focusComboBox.order = 7
    for _, entry in ipairs({ {"playerBox", "player"}, {"targetBox", "target"},
        {"focusBox", "focus"}, {"eliteBox", "elite"}, {"rogueBox", "rogue"}, {"focusComboBox", "focusCombo"} }) do
        local key, unit = unpack(entry)
        local settings = combat.args[key]
        local title, order = settings.name, settings.order
        settings.name, settings.order = "", 2
        local enabled
        if unit == "focusCombo" then
            enabled = settings.args.enable_focus_combo_points
            settings.args.enable_focus_combo_points = nil
            enabled.name = "ui.enable_a54eaf37"
        else
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                get = function() return module:IsCombatSectionEnabled(unit) end,
                set = function(_, value)
                    local db = FrameDB(); if not db then return end
                    db.combatIndicatorSections = db.combatIndicatorSections or {}
                    db.combatIndicatorSections[unit] = value == true
                    ApplyFrameSettings()
                    NotifyCombatPreview()
                    RefreshConfig()
                end,
            }
        end
        combat.args[key] = {
            type = "group", name = title, order = order,
            hidden = function() return not isOn("enableCombatIndicator") end,
            suiLiveBodyDisabled = true, suiBodyDisabled = function() return not enabled.get() end,
            args = {
                enabled = enabled,
                preview = { type = "description", name = "", order = 1, width = "full",
                    suiPreview = "CombatIndicatorPreview", suiPreviewUnit = unit },
                settings = next(settings.args) and settings or nil,
            },
        }
    end
    local function TimerEnabled() return isOn("combatIndicatorTimer") end
    local function RefreshTimers()
        if module.ApplyCombatIndicator then module:ApplyCombatIndicator() end
        NotifyCombatPreview()
        -- A frame only needs a navigation branch when it has a timer panel.
        if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
    end
    combat._panelTree = {}
    local timerUnits = {}
    local timerArgs = {
        enabled={type="toggle",name="ui.enable_a54eaf37",order=0,desc="ui.frame.combat_timer_hint",
            get=TimerEnabled, set=function(_, value)
                local db=FrameDB(); if not db then return end
                db.combatIndicatorTimer = value and 1 or 0
                RefreshTimers()
            end},
        preview={type="description",name="",order=1,width="full",suiPreview="CombatIndicatorPreview",suiPreviewUnit="target"},
        display={
            type="group", inline=true, name="ui.display_settings_91ae2667", order=2,
            hidden=function() return not TimerEnabled() end,
            args=timerUnits,
        },
    }
    for index, prefix in ipairs({"Player", "Target", "Focus"}) do
        local unit = prefix:lower()
        local page = combat.args[unit.."Box"]
        local function Selected() return module:IsCombatTimerSelected(unit) end
        local function HasTimer() return TimerEnabled() and Selected() end
        combat._panelTree[unit.."Box"] = HasTimer
        timerUnits[unit] = {
            type="toggle", name=page.name, width="full", order=index,
            get=Selected, set=function(_, value)
                local db=FrameDB(); if not db then return end
                db.combatIndicatorTimerUnits = db.combatIndicatorTimerUnits or {}
                db.combatIndicatorTimerUnits[unit] = value == true
                RefreshTimers()
            end,
        }
        local function TimerOption(field, default, opt)
            return IndicatorOption("combatIndicator"..prefix.."Timer"..field, default, opt,
                "combatIndicatorTimer"..field)
        end
        page.args.settings.name = function()
            return HasTimer() and "ui.frame.combat_icon_settings" or ""
        end
        page.args.timerSettings = {
            type="group", inline=true, order=3, name="ui.frame.combat_timer_settings",
            hidden=function() return not HasTimer() end,
            args={
                position=TimerOption("Position","RIGHT", {
                    type="select", name="ui.position_a70a9ff4", order=1,
                    values=function() return {
                        __order={"TOP","BOTTOM","RIGHT","LEFT","CENTER"},
                        TOP=SarychUI:T("ui.attack.position.top"), BOTTOM=SarychUI:T("ui.attack.position.bottom"),
                        LEFT=SarychUI:T("ui.attack.position.left"), RIGHT=SarychUI:T("ui.attack.position.right"),
                        CENTER=SarychUI:T("ui.frame.combat_inside"),
                    } end,
                }),
                x=TimerOption("X",0,{type="range",name="ui.options_a3d6a6c502",order=2,min=-100,max=100,step=1}),
                y=TimerOption("Y",0,{type="range",name="ui.options_322c955d5f",order=3,min=-100,max=100,step=1}),
                size=TimerOption("Size",14,{type="range",name="ui.text_fbbfdb37",order=4,min=8,max=40,step=1}),
            },
        }
    end
    combat.args.timerBox = {
        type="group", name="ui.frame.combat_timer", order=8,
        hidden=function() return not isOn("enableCombatIndicator") end,
        suiBodyDisabled=function() return not TimerEnabled() end,
        args=timerArgs,
    }
    local function PseudoToggle(key, order, default)
        local label = key=="enabled" and "ui.enable_a54eaf37" or "ui.frame.pseudo_"..key
        if key ~= "enabled" and key ~= "casting" then
            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[key]
            local start = color and string.format("|cff%02x%02x%02x", color.r*255+0.5,
                color.g*255+0.5, color.b*255+0.5) or ""
            label = SarychUI:T(label, start, color and "|r" or "")
        end
        return {
            type="toggle", order=order, width="full",
            name=label,
            get=function()
                local db=FrameDB()
                local cfg=db and db.combatPseudo
                if not cfg or cfg[key]==nil then return default end
                return cfg[key]==true
            end,
            set=function(_, value)
                local db=FrameDB()
                if not db then return end
                db.combatPseudo=db.combatPseudo or {}
                db.combatPseudo[key]=value==true
            end,
        }
    end
    local pseudo = PseudoToggle("enabled", 0, false)
    combat.args.pseudoBox = {
        type="group", name="ui.frame.pseudo_title", order=9,
        hidden=function() return not isOn("enableCombatIndicator") end,
        suiLiveBodyDisabled=true, suiBodyDisabled=function() return not pseudo.get() end,
        suiDetailFooter="ui.frame.pseudo_hint",
        args={
            enabled=pseudo,
            HUNTER=PseudoToggle("HUNTER",1,true),
            WARLOCK=PseudoToggle("WARLOCK",2,true),
            DEATHKNIGHT=PseudoToggle("DEATHKNIGHT",3,true),
            MAGE=PseudoToggle("MAGE",4,true),
            SHAMAN=PseudoToggle("SHAMAN",5,false),
            casting=PseudoToggle("casting",6,true),
        },
    }
    return options
end
