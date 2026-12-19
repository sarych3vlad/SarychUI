-- SarychUI Cooldowns and Timers extension options
local moduleName = "cc"
local DEFAULT_TEXT_COLOR = {1, 1, 1, 1}
local module = SarychUI:GetModule(moduleName)

-- Localization
local L = SarychUI.L


-- Helpers
local function isEnabled()
    local db = SarychUI:GetModuleProfile(moduleName)
    if db and db.enabled ~= nil then
        return db.enabled
    end
    return true
end

local function GetSetting(key, default)
    local db = SarychUI:GetModuleProfile(moduleName)
    if db and db[key] ~= nil then return db[key] end
    return default
end

local function SetAndApply(key, value)
    local db = SarychUI:GetModuleProfile(moduleName)
    if not db then return end
    db[key] = value
    local dragging = SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging()
    if module and module.ApplySettings then
        module:ApplySettings()
    end
    -- While dragging, fonts update via SetLiveValue/RefreshStyle only.
    if dragging then
        return
    end
    if SarychUI.CooldownTextPreview and SarychUI.CooldownTextPreview.RefreshAll then
        SarychUI.CooldownTextPreview:RefreshAll()
    end
    if SarychUI.GcdCooldownPreview and SarychUI.GcdCooldownPreview.RefreshAll then
        SarychUI.GcdCooldownPreview:RefreshAll()
    end
end

local function SetAndPreview(key, value)
    SetAndApply(key, value)
    if key == "fontSizeSmall" or key == "fontSizeMedium" or key == "fontSizeLarge" then
        local tracker = SarychUI.extensions and SarychUI.extensions.party_abilities
        local view = tracker and tracker.Standalone
        if view and view._layoutStyle == "Aesa" then view._layoutValid = false end
    end
    if SarychUI.CooldownTextPreview and SarychUI.CooldownTextPreview.SetLiveValue then
        SarychUI.CooldownTextPreview:SetLiveValue(key, value)
    end
    if SarychUI.GcdCooldownPreview and SarychUI.GcdCooldownPreview.SetLiveValue then
        SarychUI.GcdCooldownPreview:SetLiveValue(key, value)
    end
end

local function RefreshGCDOptions()
    if SarychUI.GcdCooldownPreview then
        SarychUI.GcdCooldownPreview:ClearLiveValue("minDuration")
        SarychUI.GcdCooldownPreview:RefreshAll()
    end
    if SarychUI.CastbarTimerPreview then SarychUI.CastbarTimerPreview:RefreshAll() end
    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
end

local function GCDField(key, name, order, min, max, step, default, percent)
    return {
        type = "range", name = name, order = order, width = "full",
        min = min, max = max, step = step, isPercent = percent,
        get = function()
            local value = module:GetGCDConfig()[key]
            if value == nil then return default end
            return value
        end,
        set = function(_, value)
            module:GetGCDConfig()[key] = value
            module:ApplySettings()
            RefreshGCDOptions()
        end,
    }
end

local function SoundDisabled()
    local flash = SarychUI_FlashWindowRuntime
    return not (isEnabled() and flash and flash.HasCS2 and flash:HasCS2())
end

local function timerToggleGet(key, default)
    return function()
        local value = GetSetting(key, default or 1)
        return value == 1 or value == true
    end
end

local function timerToggleSet(key, applyFn)
    return function(_, val)
        local db = SarychUI:GetModuleProfile(moduleName)
        if not db then return end
        if key == "inviteSoundCS2" and SoundDisabled() then return end
        if key == "enableInviteCountdown" and not isEnabled() then return end
        db[key] = val and 1 or 0
        local tools = SarychUI and SarychUI.modules and SarychUI.modules.cc
        if tools and applyFn and tools[applyFn] then
            tools[applyFn](tools)
        end
        if key == "enableInviteCountdown" and SarychUI.CountdownTimerPreview and SarychUI.CountdownTimerPreview.RefreshAll then
            SarychUI.CountdownTimerPreview:RefreshAll()
        end
        -- The two invite toggles do not change the page structure.
        if key ~= "enableArenaCountdown" then return end
        -- Arena settings also control the visibility of the offset slider.
        if SarychUI.NotifySarychUIOptionsChange then
            SarychUI:NotifySarychUIOptionsChange()
        elseif SarychUI.RefreshConfig then
            SarychUI:RefreshConfig()
        end
    end
end

function module:GetArenaCountdownOptions()
    return {
        type = "group", inline = true, name = "ui.until_doors_open_8746f383",
        order = 2, suiHeaderToggleKey = "enableArenaCountdown",
        disabled = function() return not isEnabled() end,
        args = {
            enableArenaCountdown = {
                type = "toggle",
                name = "ui.enable_a54eaf37",
                desc = "ui.shows_a_countdown_timer_in_the_screen_center_unt_13b97172",
                order = 2,
                width = "full",
                get = timerToggleGet("enableArenaCountdown"),
                set = timerToggleSet("enableArenaCountdown", "ApplyArenaCountdown"),
            },
            arenaCountdownOffset = {
                type = "range",
                name = "ui.cc.arena_countdown_offset",
                desc = "ui.cc.arena_countdown_offset_desc",
                order = 3,
                width = "full",
                min = -5, max = 5, step = 0.001,
                hidden = function() return not timerToggleGet("enableArenaCountdown")() end,
                get = function() return GetSetting("arenaCountdownOffset", 0) end,
                set = function(_, value)
                    local db = SarychUI:GetModuleProfile(moduleName)
                    if not db then return end
                    db.arenaCountdownOffset = value
                    module:ApplyArenaCountdown()
                end,
            },
        },
    }
end

function module:GetOptions()
    local addonOptions = {}
    local timerAddons = self:GetTimerAddons()
    for order, addon in ipairs(timerAddons) do
        local key = addon.name
        addonOptions[key] = {
            type = "toggle", name = addon.title, order = order,
            desc = "ui.cc.addon_timers_desc",
            get = function() return GetSetting("addonTimers", {})[key] == true end,
            set = function(_, value)
                local settings = {}
                for k, v in pairs(GetSetting("addonTimers", {})) do settings[k] = v end
                settings[key] = value
                SetAndApply("addonTimers", settings)
            end,
        }
    end
    if #timerAddons == 0 then
        addonOptions.empty = { type = "description", name = "ui.cc.addon_timers_empty", order = 1, width = "full" }
    end
    local locationOptions = {
        help = { type = "description", name = "ui.cc.tenths_locations_help", order = 0, width = "full" },
    }
    for order, context in ipairs(self.TimerContexts) do
        local key = context
        locationOptions[key] = {
            type = "toggle", name = "ui.cc.location." .. key, order = order,
            get = function() return not SarychUI.CooldownText.IsTenthsLocationEnabled(GetSetting("tenthsLocations", {}), key) end,
            set = function(_, value)
                local locations = {}
                for k, v in pairs(GetSetting("tenthsLocations", {})) do locations[k] = v end
                locations[key] = value
                SetAndApply("tenthsLocations", locations)
            end,
        }
    end
    return {
        type = "group",
        name = L and (L["Cooldown Text"] or SarychUI:T("ui.options_3911356ba6")) or SarychUI:T("ui.options_3911356ba6"),
        desc = L and (L["CooldownText_Description"] or SarychUI:T("ui.options_7b235925d8")) or SarychUI:T("ui.options_7b235925d8"),
        suiBodyDisabled = function() return not isEnabled() end,
        suiDetailFooter = "ui.cc.aura_text_hint",
        suiDetailFooterAction = { name = "ui.common.go_to", tab = "general", group = "conditionsBox" },
        childGroups = "tab",
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                get = isEnabled,
                set = function(_, value)
                    if value then SarychUI:EnableModule(moduleName)
                    else SarychUI:DisableModule(moduleName) end
                    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                end,
            },
            -- General
            general = {
                type = "group",
                name = L and (L["General"] or SarychUI:T("ui.general_b250a3d6")) or SarychUI:T("ui.general_b250a3d6"),
                order = 1,
                args = {
                    appearanceBox = {
                        type = "group",
                        name = L and (L["Cooldown_Text"] or SarychUI:T("ui.options_e47c642670")) or SarychUI:T("ui.options_e47c642670"),
                        order = 10,
                        inline = true,
                        suiTwoCol = true,
                        disabled = function() return not isEnabled() end,
                        args = {
                            preview = {
                                type = "description",
                                name = "",
                                order = 0,
                                width = "full",
                                suiFullRow = true,
                                suiPreview = "CooldownTextPreview",
                            },
                            font = {
                                type = "select",
                                style = "dropdown",
                                name = L and (L["Font"] or SarychUI:T("ui.font_23997845")) or SarychUI:T("ui.font_23997845"),
                                order = 1,
                                values = function()
                                    local values = {}
                                    if SarychUI and SarychUI.Media and SarychUI.Media.GetFonts then
                                        for _, name in ipairs(SarychUI.Media.GetFonts()) do
                                            values[name] = name
                                        end
                                    end
                                    if not next(values) then
                                        values["Friz Quadrata TT"] = "Friz Quadrata TT"
                                    end
                                    return values
                                end,
                                get = function() return GetSetting("font", "Friz Quadrata TT") end,
                                set = function(_, v) SetAndPreview("font", v) end,
                            },
                            fontFlags = {
                                type = "select",
                                style = "dropdown",
                                name = L and (L["Font_Flags"] or SarychUI:T("ui.options_63a10b583e")) or SarychUI:T("ui.options_63a10b583e"),
                                desc = L and (L["Font_Flags_Desc"] or SarychUI:T("ui.options_7c755932a8")) or SarychUI:T("ui.options_7c755932a8"),
                                values = function()
                                    if SarychUI_FontOutlineValues and SarychUI_FontOutlineValues.GetSelectValues then
                                        return SarychUI_FontOutlineValues.GetSelectValues(L)
                                    end
                                    return {
                                        ["NONE"] = "NONE",
                                        ["OUTLINE"] = "OUTLINE",
                                        ["THICKOUTLINE"] = "THICKOUTLINE",
                                        ["MONOCHROMEOUTLINE"] = "MONOCHROMEOUTLINE",
                                    }
                                end,
                                order = 2,
                                get = function() return GetSetting("fontFlags", "OUTLINE") end,
                                set = function(_, v) SetAndPreview("fontFlags", v) end,
                            },
                            fontSizeSmall = {
                                type = "range",
                                name = L and (L["Font_Size_Small"] or SarychUI:T("ui.options_b5750a4f36")) or SarychUI:T("ui.options_b5750a4f36"),
                                desc = L and (L["Font_Size_Small_Desc"] or SarychUI:T("ui.options_f4140d1032")) or SarychUI:T("ui.options_f4140d1032"),
                                min = 6, max = 32, step = 1,
                                order = 3,
                                width = "full",
                                suiFullRow = true,
                                suiPreviewKey = "fontSizeSmall",
                                get = function() return GetSetting("fontSizeSmall", 14) end,
                                set = function(_, v) SetAndPreview("fontSizeSmall", v) end,
                            },
                            fontSizeMedium = {
                                type = "range",
                                name = L and (L["Font_Size_Medium"] or SarychUI:T("ui.options_6c97783056")) or SarychUI:T("ui.options_6c97783056"),
                                desc = L and (L["Font_Size_Medium_Desc"] or SarychUI:T("ui.options_7b679d13be")) or SarychUI:T("ui.options_7b679d13be"),
                                min = 6, max = 32, step = 1,
                                order = 4,
                                width = "full",
                                suiFullRow = true,
                                suiPreviewKey = "fontSizeMedium",
                                get = function() return GetSetting("fontSizeMedium", 12) end,
                                set = function(_, v) SetAndPreview("fontSizeMedium", v) end,
                            },
                            fontSizeLarge = {
                                type = "range",
                                name = L and (L["Font_Size_Large"] or SarychUI:T("ui.options_07fb4be23e")) or SarychUI:T("ui.options_07fb4be23e"),
                                desc = L and (L["Font_Size_Large_Desc"] or SarychUI:T("ui.options_1a9725134c")) or SarychUI:T("ui.options_1a9725134c"),
                                min = 6, max = 32, step = 1,
                                order = 5,
                                width = "full",
                                suiFullRow = true,
                                suiPreviewKey = "fontSizeLarge",
                                get = function() return GetSetting("fontSizeLarge", 12) end,
                                set = function(_, v) SetAndPreview("fontSizeLarge", v) end,
                            },
                            defaultColor = {
                                suiResetColor = DEFAULT_TEXT_COLOR,
                                type = "color",
                                name = L and (L["Default_Color"] or SarychUI:T("ui.options_a4ea8f8010")) or SarychUI:T("ui.options_a4ea8f8010"),
                                hasAlpha = true,
                                order = 6,
                                width = "full",
                                suiFullRow = true,
                                get = function()
                                    local c = GetSetting("defaultColor", DEFAULT_TEXT_COLOR)
                                    return c[1], c[2], c[3], c[4]
                                end,
                                set = function(_, r, g, b, a)
                                    SetAndPreview("defaultColor", {r, g, b, a})
                                end,
                            },
                            compactMinutes = {
                                type = "toggle", name = "ui.cc.compact_minutes",
                                desc = "ui.cc.compact_minutes_desc",
                                order = 6.5, width = "full", suiFullRow = true,
                                get = function() return GetSetting("compactMinutes", false) end,
                                set = function(_, value) SetAndApply("compactMinutes", value) end,
                            },
                            lastFiveSecondsRed = {
                                type = "toggle", name = "ui.cc.last_five_red",
                                order = 7, width = "full", suiFullRow = true,
                                get = function() return GetSetting("lastFiveSecondsRed", false) end,
                                set = function(_, value)
                                    SetAndApply("lastFiveSecondsRed", value)
                                    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                                end,
                            },
                            redThreshold = {
                                type = "range", name = "ui.cc.red_threshold",
                                order = 7.5, min = 1, max = 30, step = 1,
                                width = "full", suiFullRow = true,
                                hidden = function() return not GetSetting("lastFiveSecondsRed", false) end,
                                get = function() return GetSetting("redThreshold", 5) end,
                                set = function(_, value) SetAndApply("redThreshold", value) end,
                            },
                            showTenths = {
                                type = "toggle", name = "ui.cc.show_tenths",
                                order = 8, width = "full", suiFullRow = true,
                                get = function() return GetSetting("showTenths", false) end,
                                set = function(_, value)
                                    SetAndApply("showTenths", value)
                                    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                                end,
                            },
                            tenthsSettings = {
                                type = "group", name = "", order = 9, inline = true,
                                hidden = function() return not GetSetting("showTenths", false) end,
                                args = {
                                    tenthsThreshold = {
                                        type = "range", name = "ui.cc.tenths_threshold",
                                        order = 9, min = 1, max = 10, step = 1,
                                        width = "full", suiFullRow = true,
                                        hidden = function() return not GetSetting("showTenths", false) end,
                                        get = function() return GetSetting("tenthsThreshold", 3) end,
                                        set = function(_, value) SetAndApply("tenthsThreshold", value) end,
                                    },
                                    showTenthsExceptions = {
                                        type = "toggle", name = "ui.cc.show_tenths_exceptions",
                                        order = 9.5, width = "full", suiFullRow = true,
                                        hidden = function() return not GetSetting("showTenths", false) end,
                                        get = function() return GetSetting("showTenthsExceptions", false) == true end,
                                        set = function(_, value)
                                            local db = SarychUI:GetModuleProfile(moduleName)
                                            if not db then return end
                                            db.showTenthsExceptions = value
                                            if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                                        end,
                                    },
                                    tenthsLocations = {
                                        type = "group", name = "ui.cc.tenths_exceptions",
                                        order = 10, inline = true, suiTwoCol = true,
                                        hidden = function()
                                            return not GetSetting("showTenths", false) or not GetSetting("showTenthsExceptions", false)
                                        end,
                                        args = locationOptions,
                                    },
                                },
                            },
                        },
                    },

                    conditionsBox = {
                        type = "group",
                        name = "ui.unit_frames.display_conditions",
                        order = 20,
                        inline = true,
                        suiTwoCol = true,
                        disabled = function() return not isEnabled() end,
                        args = {
                            sizeSettings = {
                                type = "group",
                                name = "",
                                order = 1,
                                inline = true,
                                suiTwoCol = true,
                                args = {
                                    minScale = {
                                        type = "range",
                                        name = L and (L["Min_Scale"] or SarychUI:T("ui.options_74a0b56dc5")) or SarychUI:T("ui.options_74a0b56dc5"),
                                        desc = L and (L["Min_Scale_Desc"] or SarychUI:T("ui.options_9152e2ebcc")) or "",
                                        min = 0.1, max = 2.0, step = 0.05,
                                        order = 1,
                                        get = function() return GetSetting("minScale", 0.5) end,
                                        set = function(_, v) SetAndApply("minScale", v) end,
                                    },
                                    minIconSize = {
                                        type = "range",
                                        name = L and (L["Min_Icon_Size"] or SarychUI:T("ui.options_cbd4b83753")) or SarychUI:T("ui.options_cbd4b83753"),
                                        desc = L and (L["Min_Icon_Size_Desc"] or SarychUI:T("ui.options_8f97405999")) or SarychUI:T("ui.options_8f97405999"),
                                        min = 8, max = 64, step = 1,
                                        order = 2,
                                        get = function() return GetSetting("minIconSize", 23) end,
                                        set = function(_, v) SetAndApply("minIconSize", v) end,
                                    },
                                    partyAbilitiesExempt = {
                                        type = "toggle",
                                        name = L and L["CC_PartyAbilitiesExempt"] or SarychUI:T("ui.options_ad29df6958"),
                                        desc = L and L["CC_PartyAbilitiesExempt_Desc"] or SarychUI:T("ui.options_ce260ee48d"),
                                        order = 3,
                                        width = "full",
                                        suiFullRow = true,
                                        get = function() return GetSetting("partyAbilitiesExempt", true) and true or false end,
                                        set = function(_, v) SetAndApply("partyAbilitiesExempt", v and true or false) end,
                                    },
                                    personalResourcesExempt = {
                                        type = "toggle", name = "ui.cc.personal_resources_exempt",
                                        desc = "ui.cc.personal_resources_exempt_desc",
                                        order = 4, width = "full", suiFullRow = true,
                                        get = function() return GetSetting("personalResourcesExempt", true) and true or false end,
                                        set = function(_, v) SetAndApply("personalResourcesExempt", v and true or false) end,
                                    },
                                    nameplateAurasExempt = {
                                        type = "toggle", name = "ui.cc.nameplate_auras_exempt",
                                        desc = "ui.cc.nameplate_auras_exempt_desc",
                                        order = 5, width = "full", suiFullRow = true,
                                        get = function() return GetSetting("nameplateAurasExempt", true) and true or false end,
                                        set = function(_, v) SetAndApply("nameplateAurasExempt", v and true or false) end,
                                    },
                                    auraTrackingExempt = {
                                        type = "toggle", name = "ui.cc.aura_tracking_exempt",
                                        desc = "ui.cc.aura_tracking_exempt_desc",
                                        order = 6, width = "full", suiFullRow = true,
                                        get = function() return GetSetting("auraTrackingExempt", true) and true or false end,
                                        set = function(_, v) SetAndApply("auraTrackingExempt", v and true or false) end,
                                    },
                                },
                            },
                            timerLimitEnabled = {
                                type = "toggle", name = "ui.cc.timer_limit_enabled",
                                order = 6, width = "full", suiFullRow = true,
                                get = function() return GetSetting("timerLimitEnabled", false) == true end,
                                set = function(_, value)
                                    SetAndApply("timerLimitEnabled", value)
                                    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                                end,
                            },
                            timerLimit = {
                                type = "range", name = "ui.cc.timer_limit",
                                order = 7, min = 0, max = 600, step = 1,
                                width = "full", suiFullRow = true,
                                hidden = function() return GetSetting("timerLimitEnabled", false) ~= true end,
                                get = function() return GetSetting("timerLimit", 0) end,
                                set = function(_, value) SetAndApply("timerLimit", value) end,
                            },
                        },
                    },
                },
            },

            gcd = {
                type = "group", name = "GCD", order = 2,
                args = {
                    preview = {
                        type = "description", name = "", order = 0, width = "full",
                        suiPreview = "GcdCooldownPreview",
                    },
                    timer = {
                        type = "toggle", name = "ui.cc.gcd_timer", order = 1, width = "full",
                        get = function() return SarychUI.CooldownText.MinimumDuration(GetSetting("minDuration")) < 1.5 end,
                        set = function(_, value)
                            SetAndApply("minDuration", value and 0 or 1.5)
                            RefreshGCDOptions()
                        end,
                    },
                    edge = {
                        type = "toggle", name = "ui.cc.gcd_edge", desc = "ui.cc.gcd_edge_desc", order = 2, width = "full",
                        get = function() return GetSetting("gcdEdge", false) == true end,
                        set = function(_, value)
                            SetAndApply("gcdEdge", value)
                            RefreshGCDOptions()
                        end,
                    },
                    barTitle = {
                        type = "header", name = "ui.cc.gcd_bar_display", order = 3, suiTitleAccent = true,
                        suiHeaderAction = {
                            type = "toggle", name = "ui.enable_a54eaf37",
                            get = function() return module:GetGCDConfig().enabled == true end,
                            set = function(_, value)
                                module:GetGCDConfig().enabled = value
                                module:ApplySettings()
                                RefreshGCDOptions()
                            end,
                        },
                    },
                    bar = {
                        type = "group", name = "", order = 4, inline = true,
                        hidden = function() return module:GetGCDConfig().enabled ~= true end,
                        args = {
                            preview = { type = "description", name = "", order = 0, width = "full", suiPreview = "CastbarTimerPreview" },
                            width = GCDField("width", "ui.attack.relative_width", 1, .2, 1, .05, 1, true),
                            height = GCDField("height", "ui.attack.height", 2, 2, 12, 1, 4),
                            offsetY = GCDField("offsetY", "ui.y_offset_f7f3fdd7", 3, -60, 20, 1, 0),
                            alpha = GCDField("alpha", "ui.attack.opacity", 4, .1, 1, .05, 1, true),
                        },
                    },
                },
            },

            -- Timers (invite countdown; castbar timers live under Кастбар)
            timers = {
                type = "group",
                name = "ui.timers_46d928b9",
                suiClientModeNote = true, suiClientModeFeature = "ui.cc.invite_sound_cs2",
                order = 3,
                disabled = function() return not isEnabled() end,
                args = {
                    countdownBox = {
                        type = "group",
                        suiHeaderAction = {
                            type = "execute", name = "ui.options_ec1868c5a7",
                            suiTestActive = function() return SarychUI_FlashWindowRuntime and SarychUI_FlashWindowRuntime.test ~= nil end,
                            func = function() if not SoundDisabled() then SarychUI_FlashWindowRuntime:ToggleTest() end end,
                            disabled = SoundDisabled,
                        },
                        name = "ui.countdown_1f080ebd",
                        desc = "ui.shows_a_countdown_on_party_raid_invite_and_dunge_ea691b2e",
                        order = 1,
                        inline = true,
                        args = {
                            preview = {
                                type = "description",
                                name = "",
                                order = 0,
                                width = "full",
                                suiPreview = "CountdownTimerPreview",
                            },
                            inviteSoundCS2 = {
                                disabled = SoundDisabled, suiFadeDisabledRow = true, suiRowHighlight = true,
                                type = "toggle", order = 2, width = "full",
                                name = "ui.cc.invite_sound_cs2", desc = "ui.cc.invite_sound_cs2_desc",
                                suiSoundIcon = true,
                                get = timerToggleGet("inviteSoundCS2", 0),
                                set = timerToggleSet("inviteSoundCS2"),
                            },
                            enableInviteCountdown = {
                                disabled = function() return not isEnabled() end,
                                type = "toggle",
                                name = "ui.on_invites_7cf9b0df",
                                desc = "ui.shows_a_countdown_on_party_raid_invite_and_dunge_ea691b2e",
                                order = 1,
                                width = "full",
                                get = timerToggleGet("enableInviteCountdown"),
                                set = timerToggleSet("enableInviteCountdown", "ApplyInviteCountdown"),
                            },
                        },
                    },
                },
            },
            addonManagement = {
                type = "group", name = "ui.cc.addon_management", order = 4,
                suiBorderless = #timerAddons == 0,
                disabled = function() return not isEnabled() end,
                args = #timerAddons == 0 and addonOptions or {
                    addons = {
                        type = "group", name = "ui.cc.addon_timers", order = 1, inline = true, suiTwoCol = true,
                        args = addonOptions,
                    },
                },
            },
        },
    }
end
