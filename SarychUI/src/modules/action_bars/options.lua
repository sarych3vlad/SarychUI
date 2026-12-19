-- SarychUI MainMenuBar Module Options
-- Options interface for main menu bar customization

local moduleName = "mainmenubar"
local L = SarychUI.L

local function NotifyOptionsChange()
	if SarychUI.NotifySarychUIOptionsChange then
		SarychUI:NotifySarychUIOptionsChange()
	elseif SarychUI.RefreshConfig then
		SarychUI:RefreshConfig()
	end
end

local function ToolsDB()
    local modules = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
    return modules and modules.tools
end

local function ToolsFpsEnabled()
    local db = ToolsDB()
    return db and (db.enableAltFPS == 1 or db.enableAltFPS == true) or false
end

local function RefreshStylePreviews()
	if SarychUI.ActionBarOverviewPreview and SarychUI.ActionBarOverviewPreview.RefreshAll then
		SarychUI.ActionBarOverviewPreview:RefreshAll()
	end
	if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
		SarychUI.ActionBarAppearancePreview:RefreshAll()
	end
	if SarychUI.ActionBarBarsPreview and SarychUI.ActionBarBarsPreview.RefreshAll then
		SarychUI.ActionBarBarsPreview:RefreshAll()
	end
end

local function TextDB()
    return SarychUI.db.profile.modules.mainmenubar
end

local function HideHotkeyVisibilityOptions()
    return not TextDB().hideHotkeysEnabled
end

local function RefreshActionBarText()
    local bar = SarychUI.modules and SarychUI.modules.mainmenubar
    if bar then
        bar:UpdateAllHotkeys()
        bar:UpdateAllMacroNames()
    end
    if SarychUI.ActionBarTextPreview and SarychUI.ActionBarTextPreview.RefreshAll then
        SarychUI.ActionBarTextPreview:RefreshAll()
    end
end

local function ButtonTextOptions()
    local function FontValues()
        local values = {}
        if SarychUI.Media and SarychUI.Media.GetFonts then
            for _, name in ipairs(SarychUI.Media.GetFonts()) do values[name] = name end
        end
        if not next(values) then values["Friz Quadrata TT"] = "Friz Quadrata TT" end
        return values
    end
    local function OutlineValues()
        if SarychUI_FontOutlineValues and SarychUI_FontOutlineValues.GetSelectValues then
            return SarychUI_FontOutlineValues.GetSelectValues(L)
        end
        return { NONE = SarychUI:T("ui.options_ce7c59f91a"), OUTLINE = "OUTLINE",
            THICKOUTLINE = "THICKOUTLINE", MONOCHROMEOUTLINE = "MONOCHROMEOUTLINE" }
    end
    local function FontGroup(prefix, name, order)
        local function Control(kind, label, suffix, fallback, position)
            return {
                type = kind, name = label, order = position, width = "full",
                get = function() return TextDB()[prefix .. suffix] or fallback end,
                set = function(_, value)
                    TextDB()[prefix .. suffix] = value
                    RefreshActionBarText()
                end,
            }
        end
        local font = Control("select", "ui.font_23997845", "Font", "Friz Quadrata TT", 1)
        font.values = FontValues
        local size = Control("range", "ui.text_fbbfdb37", "FontSize", 12, 2)
        size.min, size.max, size.step = 6, 32, 1
        local outline = Control("select", "ui.text_854b2110", "FontOutline",
            prefix == "macro" and "OUTLINE" or "NONE", 3)
        outline.values = OutlineValues
        return { type = "group", name = name, order = order, inline = true,
            args = { font = font, fontSize = size, fontOutline = outline } }
    end
    return {
        type = "group", name = "ui.action_bars.text", order = 40,
        suiDetailTitle = "ui.action_bars.text_settings", suiTitleAccent = true,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 1,
                get = function() return TextDB().buttonTextStyleEnabled == true end,
                set = function(_, value)
                    TextDB().buttonTextStyleEnabled = value
                    RefreshActionBarText()
                    NotifyOptionsChange()
                end,
            },
            hotkeys = FontGroup("hotkey", "ui.action_bars.hotkey_text", 10),
            macros = FontGroup("macro", "ui.action_bars.macro_text", 20),
        },
    }
end

local function GetIndicationColor(key)
    return SarychUI.ActionBars.GetIndicationColor(SarychUI.db.profile.modules.mainmenubar, key)
end

local function SetIndicationColor(key, r, g, b, a)
    local db = SarychUI.db.profile.modules.mainmenubar
    db[key] = { r, g, b, a }
    -- Keep the retired standalone cooldown-alpha value synchronized for old
    -- profiles and external consumers that may still read it.
    if key == "colorCooldownColor" then
        db.colorCooldownAlpha = a
    end
    if SarychUI.modules and SarychUI.modules.mainmenubar then
        SarychUI.modules.mainmenubar:UpdateColorIndication()
    end
    if SarychUI.ActionBarColorPreview and SarychUI.ActionBarColorPreview.RefreshAll then
        SarychUI.ActionBarColorPreview:RefreshAll()
    end
end

-- Get options table for this module
local function AuxiliaryOptions(group, title, order, alphaPrefix, frameId)
    local function Bars() return SarychUI.modules.mainmenubar end
    local function Position() return Bars():GetAuxiliaryPosition(group) end
    local function AlphaHidden() return not TextDB()[alphaPrefix .. "AlphaEnabled"] end
    local function PositionHidden()
        return (TextDB().barStyle or "classic") == "classic"
    end
    local function BackpackHidden()
        return group ~= "bags" or PositionHidden()
    end
    local function Apply()
        -- Opacity/hover changes are allowed during combat. A full appearance
        -- pass also shows protected bar parents and rebuilds unrelated layout.
        if group == "micro" then Bars():ApplyMicroMenuAlpha()
        else Bars():ApplyBagAlpha() end
        Bars():UpdateTransparencyHover()
        NotifyOptionsChange()
    end
    local function Combat() return InCombatLockdown() end
    return {
        type = "group", name = title, inline = true, order = order,
        args = {
            backpackOnly = {
                type = "toggle", name = "ui.action_bars.backpack_only", order = 1.5,
                desc = "ui.action_bars.backpack_only_desc", width = "full",
                hidden = BackpackHidden,
                disabled = Combat,
                get = function() return TextDB().backpackOnly == true end,
                set = function(_, value)
                    Bars():SetBackpackOnly(value)
                    NotifyOptionsChange()
                end,
            },
            backpackScaleEnabled = {
                type = "toggle", name = "ui.action_bars.backpack_scale_enabled", order = 1.6,
                width = "full", disabled = Combat,
                hidden = BackpackHidden,
                get = function() return TextDB().backpackScaleEnabled == true end,
                set = function(_, value)
                    Bars():SetBackpackScale(value)
                    NotifyOptionsChange()
                end,
            },
            backpackScale = {
                type = "range", name = "ui.scale_e037e967", order = 1.7,
                min = 0.5, max = 2, step = 0.05, isPercent = true,
                width = "full", disabled = Combat,
                hidden = function()
                    return BackpackHidden() or TextDB().backpackScaleEnabled ~= true
                end,
                get = function() return TextDB().backpackScale or 1 end,
                set = function(_, value) Bars():SetBackpackScale(nil, value) end,
            },
            alphaEnabled = {
                type = "toggle", name = "ui.enable_transparency_33d8cb9a",
                order = 2, width = "full",
                get = function() return TextDB()[alphaPrefix .. "AlphaEnabled"] end,
                set = function(_, value) TextDB()[alphaPrefix .. "AlphaEnabled"] = value; Apply() end,
            },
            alpha = {
                type = "range", name = "ui.transparency_94a43d8b", order = 3,
                min = 0, max = 1, step = 0.05, width = "full", hidden = AlphaHidden,
                disabled = function() return not TextDB()[alphaPrefix .. "AlphaEnabled"] end,
                get = function() return TextDB()[alphaPrefix .. "Alpha"] end,
                set = function(_, value) TextDB()[alphaPrefix .. "Alpha"] = value; Apply() end,
            },
            showOnAlt = {
                type="toggle", name="ui.show_while_holding_cffffd700alt_r_59389ba9", order=3.5, width="full",
                desc="ui.action_bars.show_panel_on_modifier_desc", suiHelpIcon=SarychUI.DOTA_ALT_HELP_ICON,
                hidden=AlphaHidden,
                get=function() return TextDB()[alphaPrefix .. "ShowOnAlt"] == true end,
                set=function(_, value) TextDB()[alphaPrefix .. "ShowOnAlt"]=value; Apply() end,
            },
            mouseover = {
                type = "toggle", name = "ui.text_f3cc55ce", order = 4, width = "full", hidden = AlphaHidden,
                disabled = function() return not TextDB()[alphaPrefix .. "AlphaEnabled"] end,
                get = function() return TextDB()[alphaPrefix .. "ShowOnMouseover"] == true end,
                set = function(_, value) TextDB()[alphaPrefix .. "ShowOnMouseover"] = value; Apply() end,
            },
            hoverFadeTime = {
                type = "range", name = "ui.animation_time_sec_c17fb702", order = 4.1,
                min = 0, max = 2, step = 0.05, width = "full",
                hidden = function()
                    return AlphaHidden() or not TextDB()[alphaPrefix .. "ShowOnMouseover"]
                end,
                disabled = function() return not TextDB()[alphaPrefix .. "AlphaEnabled"] end,
                get = function() return TextDB()[alphaPrefix .. "HoverFadeTime"] or 0.2 end,
                set = function(_, value) TextDB()[alphaPrefix .. "HoverFadeTime"] = value; Apply() end,
            },
            changePosition = {
                type = "toggle", name = "ui.action_bars.change_position", order = 5,
                width = "full", hidden = PositionHidden, disabled = Combat,
                get = function() return Position().enabled == true end,
                set = function(_, value)
                    Bars():SetAuxiliaryPositionEnabled(group, value)
                    NotifyOptionsChange()
                end,
            },
            position = {
                type = "group", name = "ui.position_a70a9ff4", order = 6, inline = true, suiTwoCol = true,
                hidden = function() return PositionHidden() or not Position().enabled end,
                disabled = Combat,
                args = {
                    x = {
                        type = "range", name = "ui.x_offset_0b923c73", order = 1,
                        min = -2000, max = 2000, step = 1,
                        get = function() return Position().x or 0 end,
                        set = function(_, value) Bars():SetAuxiliaryCoordinate(group, "x", value) end,
                    },
                    y = {
                        type = "range", name = "ui.y_offset_f7f3fdd7", order = 2,
                        min = -2000, max = 2000, step = 1,
                        get = function() return Position().y or 0 end,
                        set = function(_, value) Bars():SetAuxiliaryCoordinate(group, "y", value) end,
                    },
                    move = {
                        type = "execute", order = 3, width = "full", suiFullRow = true,
                        name = function()
                            local drag = SarychUI.DragMode
                            return SarychUI:T(drag and drag:IsPositionEditorOpen(frameId)
                                and "ui.options_76e4992833" or "ui.options_0510004a87")
                        end,
                        func = function() Bars():ToggleAuxiliaryMover(group); NotifyOptionsChange() end,
                        suiResetDefaults = function()
                            Bars():SetAuxiliaryPositionEnabled(group, false)
                            NotifyOptionsChange()
                        end,
                    },
                },
            },
        },
    }
end

local function RefreshButtonBorders()
    local style = SarychUI_InterfaceStyle
    local menu = SarychUI.modules.mainmenubar
    if style and style.enabled then
        style:RefreshIconStyle()
    elseif menu.ApplyButtonBorderAlpha then
        menu:ApplyButtonBorderAlpha()
    end
    for _, preview in ipairs({"ActionBarAppearancePreview", "ActionBarColorPreview", "ActionBarTransparencyPreview", "ActionBarTextPreview"}) do
        local owner = SarychUI[preview]
        if owner and owner.RefreshAll then owner:RefreshAll() end
    end
    NotifyOptionsChange()
end

-- One option definition and one saved value shared with interface styling.
local function ButtonBorderOptions(order, hidden)
    return {
        type = "group", name = L["Button_Border_Alpha"], order = order,
        inline = true, hidden = hidden,
        args = {
            button_border_alpha_enabled = {
                type = "toggle", name = "ui.enable_transparency_33d8cb9a",
                desc = L["Button_Border_Alpha_Desc"], order = 1, width = "full",
                get = function() return TextDB().buttonBorderAlphaEnabled end,
                set = function(_, value)
                    TextDB().buttonBorderAlphaEnabled = value
                    RefreshButtonBorders()
                    NotifyOptionsChange()
                end,
            },
            button_border_alpha = {
                type = "range", name = "ui.outline_transparency_c422cce3",
                desc = "ui.button_outline_transparency_0_invisible_1_fully__73691cd0",
                order = 2, min = 0, max = 1, step = 0.05, width = "full",
                hidden = function() return not TextDB().buttonBorderAlphaEnabled end,
                get = function() return TextDB().buttonBorderAlpha end,
                set = function(_, value)
                    TextDB().buttonBorderAlpha = value
                    RefreshButtonBorders()
                end,
            },
        },
    }
end
SarychUI.modules.mainmenubar.GetButtonBorderOptions = function(_, order, hidden)
    return ButtonBorderOptions(order, hidden)
end

local function GetOptions()
    local options = {
        name = L["MainMenuBar"],
        type = "group",
        desc = L and (L["MainMenuBar_Description"] or SarychUI:T("ui.options_1ad4dd9c28")) or SarychUI:T("ui.options_1ad4dd9c28"),
        childGroups = "tab",
        suiTabBarExtra = {
            type="execute", suiTabBarTabSize=true, suiTabBarTextPad=7, suiTabBarGlow="blizzard",
            name=function()
                return SarychUI:T("ui.bindings.title")
            end,
            desc="ui.bindings.help",
            disabled=function() return InCombatLockdown() or not TextDB().enabled end,
            func=function() SarychUI.modules.mainmenubar:ToggleBindingMode() end,
        },
        args = {
            -- General tab
            general = {
                type = "group",
                name = "ui.general_b250a3d6",
                order = 1,
                args = {
						enabled = {
                        suiModuleEnable = true,
                        type = "toggle",
                        name = L["Enable_Module"],
                        desc = "ui.enable_or_disable_the_module_ce99024f",
                        order = 1,
                        width = "full",
                        get = function(info)
                            return SarychUI.db.profile.modules.mainmenubar.enabled
                        end,
                        set = function(info, value)
                            local db = SarychUI.db.profile.modules.mainmenubar
                            db.enabled = value
                            if value then
                                SarychUI:EnableModule(moduleName)
                            else
                                SarychUI:DisableModule(moduleName)
                            end
                            NotifyOptionsChange()
						end,
					},
					preview = {
						type = "description", name = "", order = 5, width = "full",
						suiPreview = "ActionBarOverviewPreview",
					},
					typeRow = {
						type = "group",
						name = "ui.bar_type_34b0f3c3",
						order = 10,
						inline = true,
						args = {
							bar_style = {
								type = "select",
								name = "",
								desc = "ui.reload_aeb62c69",
								order = 1,
								values = {
									__order = { "classic", "bfa", "dragon", "free" },
									classic = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
									bfa = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. " (BFA)|r",
									dragon = "|cffffd700" .. SarychUI:T("ui.action_bars.central_multilevel") .. "|r",
									free = "|cffffffff" .. SarychUI:T("ui.action_bars.free") .. "|r",
								},
								get = function()
									return SarychUI.db.profile.modules.mainmenubar.barStyle or "classic"
								end,
								set = function(_, value)
									local db = SarychUI.db.profile.modules.mainmenubar
									local previous = db.barStyle or "classic"
									if previous == value then return end

									db.barStyle = value
									if SarychUI.RebuildModuleOptions then SarychUI:RebuildModuleOptions(moduleName) end
									RefreshStylePreviews()
									NotifyOptionsChange()

									local function revert()
										db.barStyle = previous
										if SarychUI.RebuildModuleOptions then SarychUI:RebuildModuleOptions(moduleName) end
										RefreshStylePreviews()
										NotifyOptionsChange()
									end
									local text = SarychUI:T("ui.options_42ee50cdd6")
									if SarychUI.T then text = SarychUI:T(text) end
									if SarychUI.ShowReloadPopup then
										SarychUI:ShowReloadPopup(text, revert)
									end
								end,
							},
						},
					},
					nativeBars = {
						type = "group", name = "", inline = true, order = 20,
						args = {
							bars = SarychUI.modules.mainmenubar:GetNativeActionBarOptions(),
						},
					},
					modeHint = {
						type = "description",
						name = "ui.cffffd700warning_r_changing_the_bar_type_require_330931fc",
						suiWarningCursor = true,
						order = 15,
						width = "full",
					},
				},
			},

            -- Button borders and label visibility.
            visual = {
                type = "group",
                name = "ui.action_bars.buttons",
                order = 3,
                disabled = function() return not SarychUI.db.profile.modules.mainmenubar.enabled end,
                args = {
                    preview = {
                        type = "description",
                        name = "",
                        order = 1,
                        width = "full",
                        suiPreview = "ActionBarTextPreview",
                    },

                    hotkeysBox = {
                        type = "group",
                        name = "ui.options_db3d93669b",
                        order = 10,
                        inline = true,
                        suiHideBodyWhenDisabled = true,
                        args = {
                            enabled = {
                                type = "toggle",
                                name = "ui.text_17440b8e",
                                order = 1,
                                width = "full",
                                get = function()
                                    local db = TextDB()
                                    return db.hotkeyTextEnabled ~= false and db.hideHotkeysEnabled == true
                                end,
                                set = function(_, value)
                                    local db = TextDB()
                                    db.hotkeyTextEnabled = value
                                    db.hideHotkeysEnabled = value
                                    RefreshActionBarText()
                                    NotifyOptionsChange()
                                end,
                            },
                            show_in_combat = {
                                type = "toggle",
                                name = L["Show_In_Combat"],
                                desc = L["Show_In_Combat_Desc"],
                                order = 5,
                                width = "full",
                                hidden = HideHotkeyVisibilityOptions,
                                get = function(info)
                                    return SarychUI.db.profile.modules.mainmenubar.showHotkeysInCombat
                                end,
                                set = function(info, value)
                                    SarychUI.db.profile.modules.mainmenubar.showHotkeysInCombat = value
                                    if SarychUI.modules and SarychUI.modules.mainmenubar then
                                        SarychUI.modules.mainmenubar:UpdateAllHotkeys()
                                    end
                                    NotifyOptionsChange()
                                end,
                            },
                            show_on_alt = {
                                type = "toggle",
                                name = "Show_On_Alt",
                                desc = "Show_On_Alt_Desc",
                                order = 3,
                                width = "full",
                                suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                hidden = HideHotkeyVisibilityOptions,
                                get = function(info)
                                    return SarychUI.db.profile.modules.mainmenubar.showHotkeysOnAlt
                                end,
                                set = function(info, value)
                                    SarychUI.db.profile.modules.mainmenubar.showHotkeysOnAlt = value
                                    if SarychUI.modules and SarychUI.modules.mainmenubar then
                                        SarychUI.modules.mainmenubar:UpdateAllHotkeys()
                                    end
                                end,
                            },
                            show_with_target = {
                                type = "toggle",
                                name = L["Show_With_Target"],
                                desc = "Show_With_Target_Desc",
                                order = 4,
                                width = "full",
                                hidden = HideHotkeyVisibilityOptions,
                                get = function(info)
                                    return SarychUI.db.profile.modules.mainmenubar.showHotkeysWithTarget == true
                                end,
                                set = function(info, value)
                                    SarychUI.db.profile.modules.mainmenubar.showHotkeysWithTarget = value
                                    if SarychUI.modules and SarychUI.modules.mainmenubar then
                                        SarychUI.modules.mainmenubar:UpdateAllHotkeys()
                                    end
                                end,
                            },
                            fade_after_combat = {
                                type = "toggle",
                                name = L["Fade_After_Combat"],
                                desc = "Fade_After_Combat_Desc",
                                order = 6,
                                width = "full",
                                hidden = function()
                                    return HideHotkeyVisibilityOptions() or not TextDB().showHotkeysInCombat
                                end,
                                get = function(info)
                                    return SarychUI.db.profile.modules.mainmenubar.hotkeysFadeAfterCombat
                                end,
                                set = function(info, value)
                                    SarychUI.db.profile.modules.mainmenubar.hotkeysFadeAfterCombat = value
                                    if SarychUI.modules and SarychUI.modules.mainmenubar then
                                        SarychUI.modules.mainmenubar:HideHotkeys()
                                    end
                                    NotifyOptionsChange()
                                end,
                            },
                            fade_time = {
                                type = "range",
                                name = L["Fade_Time"],
                                desc = L["Fade_Time_Desc"],
                                order = 7,
                                min = 0.1,
                                max = 2.0,
                                step = 0.1,
                                hidden = function()
                                    return HideHotkeyVisibilityOptions() or not TextDB().showHotkeysInCombat
                                        or not TextDB().hotkeysFadeAfterCombat
                                end,
                                get = function(info)
                                    return SarychUI.db.profile.modules.mainmenubar.hotkeysFadeTime
                                end,
                                set = function(info, value)
                                    SarychUI.db.profile.modules.mainmenubar.hotkeysFadeTime = value
                                    if SarychUI.modules and SarychUI.modules.mainmenubar then
                                        SarychUI.modules.mainmenubar:HideHotkeys()
                                    end
                                end,
                            },
                        },
                    },

                    equipmentSetsBox = {
                        type = "group",
                        name = "ui.action_bars.hide_equipment_set_names",
                        order = 30,
                        args = {
                            enabled = {
                                type = "toggle", name = "ui.enable_a54eaf37", order = 1, width = "full",
                                get = function()
                                    local db = TextDB()
                                    return db.equipmentSetTextEnabled == true and db.hideEquipmentSetNames == true
                                end,
                                set = function(_, value)
                                    local db = TextDB()
                                    db.equipmentSetTextEnabled = value
                                    db.hideEquipmentSetNames = value
                                    RefreshActionBarText()
                                    NotifyOptionsChange()
                                end,
                            },
                        },
                    },
                    macrosBox = {
                        type = "group",
                        name = "ui.options_8f8f9fd6cf",
                        order = 20,
                        inline = true,
                        args = {
                            enabled = {
                                type = "toggle", name = "ui.text_e314385b",
                                order = 1, width = "full",
                                get = function()
                                    local db = TextDB()
                                    return db.macroTextEnabled ~= false and db.hideMacroNames == true
                                end,
                                set = function(_, value)
                                    local db = TextDB()
                                    db.macroTextEnabled = value
                                    db.hideMacroNames = value
                                    RefreshActionBarText()
                                    NotifyOptionsChange()
                                end,
                            },
                        },
                    },
                },
            },
                
                -- Color Indication tab
                colorIndication = {
                    type = "group",
                    name = L["Color Indication"],
                    order = 4,
                    disabled = function() return not SarychUI.db.profile.modules.mainmenubar.enabled end,
                    args = {
                        preview = {
                            type = "description",
                            name = "",
                            order = 1,
                            width = "full",
                            suiPreview = "ActionBarColorPreview",
                        },

                        cooldownBox = {
                            type = "group",
                            name = L["Color_Cooldown_Enabled"],
                            order = 10,
                            inline = true,
                            suiToggleColor = {toggle="color_cooldown_enabled", color="color_cooldown_color"},
                            args = {
                                color_cooldown_enabled = {
                                    type = "toggle",
                                    name = L["Color_Cooldown_Enabled"],
                                    desc = L["Color_Cooldown_Enabled_Desc"],
                                    order = 1,
                                    width = "full",
                                    get = function(info)
                                        return SarychUI.db.profile.modules.mainmenubar.colorCooldownEnabled
                                    end,
                                    set = function(info, value)
                                        SarychUI.db.profile.modules.mainmenubar.colorCooldownEnabled = value
                                        if SarychUI.modules and SarychUI.modules.mainmenubar then
                                            SarychUI.modules.mainmenubar:UpdateColorIndication()
                                        end
                                        if SarychUI.ActionBarColorPreview and SarychUI.ActionBarColorPreview.RefreshAll then
                                            SarychUI.ActionBarColorPreview:RefreshAll()
                                        end
                                        NotifyOptionsChange()
                                    end,
                                },
                                color_cooldown_color = {
                                    type = "color",
                                    name = L["Color_Indication_Color"] or SarychUI:T("ui.options_9f300febe4"),
                                    desc = L["Color_Indication_Color_Desc"] or SarychUI:T("ui.options_f9cc735288"),
                                    hasAlpha = true,
                                    order = 2,
                                    disabled = function()
                                        return not SarychUI.db.profile.modules.mainmenubar.colorCooldownEnabled
                                    end,
                                    get = function()
                                        return GetIndicationColor("colorCooldownColor")
                                    end,
                                    set = function(_, r, g, b, a)
                                        SetIndicationColor("colorCooldownColor", r, g, b, a)
                                    end,
                                },
                            },
                        },

                        manaBox = {
                            type = "group",
                            name = L["Color_Mana_Enabled"],
                            order = 20,
                            inline = true,
                            suiToggleColor = {toggle="color_mana_enabled", color="color_mana_color"},
                            args = {
                                color_mana_enabled = {
                                    type = "toggle",
                                    name = L["Color_Mana_Enabled"],
                                    desc = L["Color_Mana_Enabled_Desc"],
                                    order = 1,
                                    width = "full",
                                    get = function(info)
                                        return SarychUI.db.profile.modules.mainmenubar.colorManaEnabled
                                    end,
                                    set = function(info, value)
                                        SarychUI.db.profile.modules.mainmenubar.colorManaEnabled = value
                                        if SarychUI.modules and SarychUI.modules.mainmenubar then
                                            SarychUI.modules.mainmenubar:UpdateColorIndication()
                                        end
                                        if SarychUI.ActionBarColorPreview and SarychUI.ActionBarColorPreview.RefreshAll then
                                            SarychUI.ActionBarColorPreview:RefreshAll()
                                        end
                                        NotifyOptionsChange()
                                    end,
                                },
                                color_mana_color = {
                                    type = "color",
                                    name = L["Color_Indication_Color"] or SarychUI:T("ui.options_9f300febe4"),
                                    desc = L["Color_Indication_Color_Desc"] or SarychUI:T("ui.options_f9cc735288"),
                                    hasAlpha = true,
                                    order = 2,
                                    disabled = function()
                                        return not SarychUI.db.profile.modules.mainmenubar.colorManaEnabled
                                    end,
                                    get = function()
                                        return GetIndicationColor("colorManaColor")
                                    end,
                                    set = function(_, r, g, b, a)
                                        SetIndicationColor("colorManaColor", r, g, b, a)
                                    end,
                                },
                            },
                        },

                        rangeBox = {
                            type = "group",
                            name = L["Color_Range_Enabled"],
                            order = 30,
                            inline = true,
                            suiToggleColor = {toggle="color_range_enabled", color="color_range_color"},
                            args = {
                                color_range_enabled = {
                                    type = "toggle",
                                    name = L["Color_Range_Enabled"],
                                    desc = L["Color_Range_Enabled_Desc"],
                                    order = 1,
                                    width = "full",
                                    get = function(info)
                                        return SarychUI.db.profile.modules.mainmenubar.colorRangeEnabled
                                    end,
                                    set = function(info, value)
                                        SarychUI.db.profile.modules.mainmenubar.colorRangeEnabled = value
                                        if SarychUI.modules and SarychUI.modules.mainmenubar then
                                            SarychUI.modules.mainmenubar:UpdateColorIndication()
                                        end
                                        if SarychUI.ActionBarColorPreview and SarychUI.ActionBarColorPreview.RefreshAll then
                                            SarychUI.ActionBarColorPreview:RefreshAll()
                                        end
                                        NotifyOptionsChange()
                                    end,
                                },
                                color_range_color = {
                                    type = "color",
                                    name = L["Color_Indication_Color"] or SarychUI:T("ui.options_9f300febe4"),
                                    desc = L["Color_Indication_Color_Desc"] or SarychUI:T("ui.options_f9cc735288"),
                                    hasAlpha = true,
                                    order = 2,
                                    disabled = function()
                                        return not SarychUI.db.profile.modules.mainmenubar.colorRangeEnabled
                                    end,
                                    get = function()
                                        return GetIndicationColor("colorRangeColor")
                                    end,
                                    set = function(_, r, g, b, a)
                                        SetIndicationColor("colorRangeColor", r, g, b, a)
                                    end,
                                },
                            },
                        },

                        unusableBox = {
                            type = "group",
                            name = L["Color_Unusable_Enabled"],
                            order = 40,
                            inline = true,
                            suiToggleColor = {toggle="color_unusable_enabled", color="color_unusable_color"},
                            args = {
                                color_unusable_enabled = {
                                    type = "toggle",
                                    name = L["Color_Unusable_Enabled"],
                                    desc = L["Color_Unusable_Enabled_Desc"],
                                    order = 1,
                                    width = "full",
                                    get = function(info)
                                        return SarychUI.db.profile.modules.mainmenubar.colorUnusableEnabled
                                    end,
                                    set = function(info, value)
                                        SarychUI.db.profile.modules.mainmenubar.colorUnusableEnabled = value
                                        if SarychUI.modules and SarychUI.modules.mainmenubar then
                                            SarychUI.modules.mainmenubar:UpdateColorIndication()
                                        end
                                        if SarychUI.ActionBarColorPreview and SarychUI.ActionBarColorPreview.RefreshAll then
                                            SarychUI.ActionBarColorPreview:RefreshAll()
                                        end
                                        NotifyOptionsChange()
                                    end,
                                },
                                color_unusable_color = {
                                    type = "color",
                                    name = L["Color_Indication_Color"] or SarychUI:T("ui.options_9f300febe4"),
                                    desc = L["Color_Indication_Color_Desc"] or SarychUI:T("ui.options_f9cc735288"),
                                    hasAlpha = true,
                                    order = 2,
                                    disabled = function()
                                        return not SarychUI.db.profile.modules.mainmenubar.colorUnusableEnabled
                                    end,
                                    get = function()
                                        return GetIndicationColor("colorUnusableColor")
                                    end,
                                    set = function(_, r, g, b, a)
                                        SetIndicationColor("colorUnusableColor", r, g, b, a)
                                    end,
                                },
                            },
                        },
                    },
                },
                
                -- Appearance tab
                appearance = {
                    type = "group",
                    name = "ui.settings_985b5e0f",
                    order = 2,
                    disabled = function() return not SarychUI.db.profile.modules.mainmenubar.enabled end,
                    childGroups = "tab",
                    args = {
                        -- Visual improvements tab
                        visual = {
                            type = "group",
                            name = "ui.visual_improvements_dbe067b7",
                            order = 1,
                            args = {
                                preview = {
                                    type = "description",
                                    name = "",
                                    order = 1,
                                    width = "full",
                                    suiPreview = "ActionBarAppearancePreview",
                                    hidden = function()
                                        return SarychUI.db.profile.modules.mainmenubar.barStyle == "dragon"
                                    end,
                                },

                                gryphonsBox = {
                                    type = "group",
                                    name = "ui.griffons_5a1491cb",
                                    order = 10,
                                    inline = true,
                                    hidden = function()
                                        return SarychUI.db.profile.modules.mainmenubar.barStyle == "dragon"
                                    end,
                                    args = {
                                        hide_gryphons = {
                                            type = "toggle",
                                            name = L["Hide_Gryphons"] or SarychUI:T("ui.options_97b36536f2"),
                                            desc = L["Hide_Gryphons_Desc"] or SarychUI:T("ui.options_10050537e7"),
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideGryphons
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideGryphons = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:RefreshVisualImprovements()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
                                            end,
                                        },
                                    },
                                },

                                backgroundsBox = {
                                    type = "group",
                                    name = "ui.background_textures_786ebba2",
                                    order = 20,
                                    inline = true,
                                    hidden = function()
                                        return SarychUI.db.profile.modules.mainmenubar.barStyle == "dragon"
                                    end,
                                    args = {
										hide_actionbar_backgrounds = {
                                            type = "toggle",
                                            name = L["Hide_ActionBar_Backgrounds"],
                                            desc = L["Hide_ActionBar_Backgrounds_Desc"],
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideActionBarBackgrounds
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideActionBarBackgrounds = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:RefreshVisualImprovements()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
											end,
										},
										hide_bag_micro_menu_background = {
											type = "toggle",
											name = "ui.hide_bags_and_micro_menu_background_27874e6c",
											desc = "ui.hides_the_decorative_bfa_tray_behind_the_bags_an_d034b8ee",
											order = 2,
											width = "full",
											hidden = function()
												local db = TextDB()
												return (db.barStyle or "classic") ~= "bfa"
                                                    or SarychUI.modules.mainmenubar:ResolveAppearanceSetting(
                                                        "microMenuStyle", db.microMenuStyle or "dragonflight", db, true) ~= "classic"
											end,
											get = function()
												return SarychUI.db.profile.modules.mainmenubar.hideBagMicroMenuBackground == true
											end,
											set = function(_, value)
												SarychUI.db.profile.modules.mainmenubar.hideBagMicroMenuBackground = value and true or false
												if SarychUI.modules and SarychUI.modules.mainmenubar then
													SarychUI.modules.mainmenubar:RefreshVisualImprovements()
												end
												RefreshStylePreviews()
											end,
										},
										hide_secondary_panels_backgrounds = {
                                            type = "toggle",
                                            name = L["Hide_Secondary_Panels_Backgrounds"],
                                            desc = L["Hide_Secondary_Panels_Backgrounds_Desc"],
											order = 3,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideSecondaryPanelsBackgrounds
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideSecondaryPanelsBackgrounds = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:RefreshVisualImprovements()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
                                            end,
                                        },
                                        hide_maxlevel_bar = {
                                            type = "toggle",
                                            name = L["Hide_MaxLevel_Bar"],
                                            desc = L["Hide_MaxLevel_Bar_Desc"],
											order = 4,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideMaxLevelBar
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideMaxLevelBar = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:RefreshVisualImprovements()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
                                            end,
                                        },
										hide_experience_overlay_textures = {
											type = "toggle",
											name = "ui.text_3935620d",
											desc = "ui.bfa_9429f5ac",
											order = 5,
											width = "full",
											get = function()
												return SarychUI.db.profile.modules.mainmenubar.hideExperienceOverlayTextures == true
											end,
											set = function(_, value)
												SarychUI.db.profile.modules.mainmenubar.hideExperienceOverlayTextures = value and true or false
												local bars = SarychUI.modules and SarychUI.modules.mainmenubar
												if bars and bars.ApplyExperienceOverlayVisibility then
													bars:ApplyExperienceOverlayVisibility()
												end
												RefreshStylePreviews()
											end,
										},
										hide_exhaustion_tick = {
											type = "toggle",
											name = "ui.text_87af228b",
											desc = "ui.exhaustiontick_dd2312e9",
											order = 7,
											width = "full",
											get = function()
												return SarychUI.db.profile.modules.mainmenubar.hideExhaustionTick == true
											end,
											set = function(_, value)
												SarychUI.db.profile.modules.mainmenubar.hideExhaustionTick = value and true or false
												local bars = SarychUI.modules and SarychUI.modules.mainmenubar
												if bars and bars.ApplyExhaustionTickVisibility then
													bars:ApplyExhaustionTickVisibility()
												end
												RefreshStylePreviews()
											end,
										},
										hide_reputation_overlay_textures = {
											type = "toggle",
											name = "ui.text_eb95753f",
											desc = "ui.bfa_343bc453",
											order = 6,
											width = "full",
											get = function()
												return SarychUI.db.profile.modules.mainmenubar.hideReputationOverlayTextures == true
											end,
											set = function(_, value)
												SarychUI.db.profile.modules.mainmenubar.hideReputationOverlayTextures = value and true or false
												local bars = SarychUI.modules and SarychUI.modules.mainmenubar
												if bars and bars.ApplyReputationOverlayVisibility then
													bars:ApplyReputationOverlayVisibility()
												end
												RefreshStylePreviews()
											end,
										},
                                    },
                                },

                                dragonSpacingBox = {
                                    type = "group",
                                    name = "ui.text_b101eb63",
                                    order = 25,
                                    inline = true,
                                    hidden = function()
                                        return SarychUI.db.profile.modules.mainmenubar.barStyle ~= "dragon"
                                    end,
                                    args = {
                                        spacing = {
                                            type = "range",
                                            name = "ui.text_d6887791",
                                            desc = "ui.text_3b94034a",
                                            order = 1,
                                            min = 0,
                                            max = 20,
                                            step = 1,
                                            get = function()
                                                return SarychUI.db.profile.modules.mainmenubar.dragonSpacing or 6
                                            end,
                                            set = function(_, value)
                                                SarychUI.db.profile.modules.mainmenubar.dragonSpacing = value
                                                local bars = SarychUI.modules and SarychUI.modules.mainmenubar
                                                local style = bars and SarychUI.ActionBars:GetActiveStyle(bars)
                                                if style and style.runtime then style.runtime:ApplyLayout() end
                                            end,
                                        },
                                    },
                                },

                                microMenuStyleBox = {
                                    type = "group",
                                    name = "ui.micro_menu_0fc8f435",
                                    order = 28,
                                    inline = true,
                                    args = {
                                        microMenuStyle = {
                                            type = "select",
                                            name = "ui.appearance_c407960b",
                                            desc = "ui.micro_menu_button_textures_position_and_size_sta_9fb84928",
                                            order = 1,
                                            width = "full",
                                            values = {
                                                classic = SarychUI:T("ui.options_03ced8ccad"),
                                                dragonflight = "Dragonflight",
                                            },
                                            get = function()
                                                return SarychUI.db.profile.modules.mainmenubar.microMenuStyle or "dragonflight"
                                            end,
                                            set = function(_, value)
                                                local db = SarychUI.db.profile.modules.mainmenubar
                                                local previous = db.microMenuStyle or "dragonflight"
                                                if previous == value then return end
                                                db.microMenuStyle = value
                                                RefreshStylePreviews()
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                                if SarychUI.ActionBarTransparencyPreview and SarychUI.ActionBarTransparencyPreview.RefreshAll then
                                                    SarychUI.ActionBarTransparencyPreview:RefreshAll()
                                                end
                                                NotifyOptionsChange()
                                                local text = SarychUI:T("ui.options_1a2759db3f")
                                                local function revert()
                                                    db.microMenuStyle = previous
                                                    RefreshStylePreviews()
                                                    if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                        SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                    end
                                                    if SarychUI.ActionBarTransparencyPreview and SarychUI.ActionBarTransparencyPreview.RefreshAll then
                                                        SarychUI.ActionBarTransparencyPreview:RefreshAll()
                                                    end
                                                    NotifyOptionsChange()
                                                end
                                                if SarychUI.ShowReloadPopup then
                                                    SarychUI:ShowReloadPopup(text, revert)
                                                end
                                            end,
                                        },
                                        microMenuHideGreenLatency = {
                                            type = "toggle",
                                            name = "ui.hide_latency_indicator_when_network_is_green_587322e2",
                                            desc = "ui.hides_the_latency_pip_on_the_menu_button_while_p_7794ebb0",
                                            order = 2,
                                            width = "full",
                                            hidden = function()
                                                local db = SarychUI.db.profile.modules.mainmenubar
                                                return (db.microMenuStyle or "dragonflight") ~= "dragonflight"
                                            end,
                                            get = function()
                                                local db = SarychUI.db.profile.modules.mainmenubar
                                                return db.microMenuHideGreenLatency ~= false
                                            end,
                                            set = function(_, value)
                                                SarychUI.db.profile.modules.mainmenubar.microMenuHideGreenLatency = value and true or false
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                            end,
                                        },
                                    },
                                },
                                interfaceBox = {
                                    type = "group",
                                    name = "ui.interface_elements_3a0c9ba0",
                                    order = 30,
                                    inline = true,
                                    args = {
                                        hide_keyring_button = {
                                            type = "toggle",
                                            name = L["Hide_Keyring_Button"],
                                            desc = L["Hide_Keyring_Button_Desc"],
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideKeyringButton
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideKeyringButton = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateKeyringButton()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
                                            end,
                                        },
                                        hide_page_buttons = {
                                            type = "toggle",
                                            name = L["Hide_Page_Buttons"],
                                            desc = L["Hide_Page_Buttons_Desc"],
                                            order = 2,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hidePageButtons
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hidePageButtons = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdatePageButtons()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
                                            end,
                                        },
                                    },
                                },

                                pageNumbersBox = {
                                    type = "group",
                                    name = "ui.page_number_56f18b2b",
                                    order = 40,
                                    inline = true,
                                    args = {
                                        hide_page_numbers = {
                                            type = "toggle",
                                            name = L["Hide_Page_Numbers"],
                                            desc = L["Hide_Page_Numbers_Desc"],
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hidePageNumbers
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hidePageNumbers = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdatePageNumbers()
                                                end
                                                if SarychUI.ActionBarAppearancePreview and SarychUI.ActionBarAppearancePreview.RefreshAll then
                                                    SarychUI.ActionBarAppearancePreview:RefreshAll()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        show_page_numbers_in_combat = {
                                            type = "toggle",
                                            name = L["Show_Page_Numbers_In_Combat"],
                                            desc = L["Show_Page_Numbers_In_Combat_Desc"],
                                            order = 3,
                                            width = "full",
                                            disabled = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hidePageNumbers
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showPageNumbersInCombat
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showPageNumbersInCombat = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        show_page_numbers_on_alt = {
                                            type = "toggle",
                                            name = "Show_Page_Numbers_On_Alt",
                                            desc = "Show_Page_Numbers_On_Alt_Desc",
                                            order = 2,
                                            width = "full",
                                            suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                            disabled = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hidePageNumbers
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showPageNumbersOnAlt
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showPageNumbersOnAlt = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdatePageNumbers()
                                                end
                                            end,
                                        },
                                        page_numbers_fade_after_combat = {
                                            type = "toggle",
                                            name = L["Page_Numbers_Fade_After_Combat"],
                                            desc = L["Page_Numbers_Fade_After_Combat_Desc"],
                                            order = 4,
                                            width = "full",
                                            hidden = function()
                                                return not TextDB().hidePageNumbers or not TextDB().showPageNumbersInCombat
                                            end,
                                            disabled = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hidePageNumbers
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.pageNumbersFadeAfterCombat
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.pageNumbersFadeAfterCombat = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        page_numbers_fade_time = {
                                            type = "range",
                                            name = L["Page_Numbers_Fade_Time"],
                                            desc = L["Page_Numbers_Fade_Time_Desc"],
                                            order = 5,
                                            min = 0.1,
                                            max = 2.0,
                                            step = 0.1,
                                            width = "full",
                                            hidden = function()
                                                return not TextDB().hidePageNumbers or not TextDB().showPageNumbersInCombat
                                                    or not TextDB().pageNumbersFadeAfterCombat
                                            end,
                                            disabled = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hidePageNumbers
                                                    or not SarychUI.db.profile.modules.mainmenubar.pageNumbersFadeAfterCombat
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.pageNumbersFadeTime
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.pageNumbersFadeTime = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                            end,
                                        },
                                    },
                                },

                            },
                        },
                        -- Micro menu and bags tab
                        transparency = {
                            type = "group",
                            name = "ui.action_bars.micro_and_bags",
                            order = 2,
                            args = {
                                microBox = AuxiliaryOptions("micro", "ui.action_bars.micro_settings", 10,
                                    "microMenu", "ActionBarMicroMenu"),
                                bagBox = AuxiliaryOptions("bags", "ui.action_bars.bags_settings", 20,
                                    "bag", "ActionBarBags"),
                            },
                        },
                        
                        -- Bars tab
                        bars = {
                            type = "group",
                            name = "ui.bars_7dc1159f",
                            order = 3,
                            args = {
                                preview = {
                                    type = "description",
                                    name = "",
                                    order = 1,
                                    width = "full",
                                    suiPreview = "ActionBarBarsPreview",
                                },

                                reputationBox = {
                                    type = "group",
                                    name = "ui.reputation_bar_af35bfcb",
                                    order = 10,
                                    inline = true,
                                    args = {
                                        hide_reputation_bar = {
                                            type = "toggle",
                                            name = L["Hide_Reputation_Bar"],
                                            desc = L["Hide_Reputation_Bar_Desc"],
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideReputationBar
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideReputationBar = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateReputationBar()
                                                end
                                                if SarychUI.ActionBarBarsPreview and SarychUI.ActionBarBarsPreview.RefreshAll then
                                                    SarychUI.ActionBarBarsPreview:RefreshAll()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        show_reputation_bar_on_alt = {
                                            type = "toggle",
                                            name = "Show_Reputation_Bar_On_Alt",
                                            desc = "Show_Reputation_Bar_On_Alt_Desc",
                                            order = 2,
                                            width = "full",
                                            suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideReputationBar
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showReputationBarOnAlt
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showReputationBarOnAlt = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateReputationBar()
                                                end
                                            end,
                                        },
                                        show_reputation_bar_on_gain = {
                                            type = "toggle",
                                            name = L["Show_Reputation_Bar_On_Gain"],
                                            desc = L["Show_Reputation_Bar_On_Gain_Desc"],
                                            order = 3,
                                            width = "full",
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideReputationBar
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showReputationBarOnGain
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showReputationBarOnGain = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        reputation_bar_fade_time = {
                                            type = "range",
                                            name = L["Reputation_Bar_Fade_Time"],
                                            desc = L["Reputation_Bar_Fade_Time_Desc"],
                                            order = 4,
                                            min = 0.1,
                                            max = 2.0,
                                            step = 0.1,
                                            width = "full",
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideReputationBar
                                                    or not SarychUI.db.profile.modules.mainmenubar.showReputationBarOnGain
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.reputationBarFadeTime
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.reputationBarFadeTime = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                            end,
                                        },
                                        reputation_bar_show_time = {
                                            type = "range",
                                            name = L["Reputation_Bar_Show_Time"],
                                            desc = L["Reputation_Bar_Show_Time_Desc"],
                                            order = 5,
                                            min = 0.5,
                                            max = 5.0,
                                            step = 0.1,
                                            width = "full",
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideReputationBar
                                                    or not SarychUI.db.profile.modules.mainmenubar.showReputationBarOnGain
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.reputationBarShowTime
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.reputationBarShowTime = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                            end,
                                        },
                                    },
                                },

                                experienceBox = {
                                    type = "group",
                                    name = "ui.experience_bar_166a7881",
                                    order = 20,
                                    inline = true,
                                    args = {
                                        hide_experience_bar = {
                                            type = "toggle",
                                            name = L["Hide_Experience_Bar"],
                                            desc = L["Hide_Experience_Bar_Desc"],
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideExperienceBar
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideExperienceBar = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateExperienceBar()
                                                end
                                                if SarychUI.ActionBarBarsPreview and SarychUI.ActionBarBarsPreview.RefreshAll then
                                                    SarychUI.ActionBarBarsPreview:RefreshAll()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        show_experience_bar_on_alt = {
                                            type = "toggle",
                                            name = "Show_Experience_Bar_On_Alt",
                                            desc = "Show_Experience_Bar_On_Alt_Desc",
                                            order = 2,
                                            width = "full",
                                            suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideExperienceBar
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showExperienceBarOnAlt
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showExperienceBarOnAlt = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateExperienceBar()
                                                end
                                            end,
                                        },
                                        show_experience_bar_on_gain = {
                                            type = "toggle",
                                            name = L["Show_Experience_Bar_On_Gain"],
                                            desc = L["Show_Experience_Bar_On_Gain_Desc"],
                                            order = 3,
                                            width = "full",
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideExperienceBar
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showExperienceBarOnGain
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showExperienceBarOnGain = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        experience_bar_fade_time = {
                                            type = "range",
                                            name = L["Experience_Bar_Fade_Time"],
                                            desc = L["Experience_Bar_Fade_Time_Desc"],
                                            order = 4,
                                            min = 0.1,
                                            max = 2.0,
                                            step = 0.1,
                                            width = "full",
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideExperienceBar
                                                    or not SarychUI.db.profile.modules.mainmenubar.showExperienceBarOnGain
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.experienceBarFadeTime
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.experienceBarFadeTime = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                            end,
                                        },
                                        experience_bar_show_time = {
                                            type = "range",
                                            name = L["Experience_Bar_Show_Time"],
                                            desc = L["Experience_Bar_Show_Time_Desc"],
                                            order = 5,
                                            min = 0.5,
                                            max = 5.0,
                                            step = 0.1,
                                            width = "full",
                                            hidden = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideExperienceBar
                                                    or not SarychUI.db.profile.modules.mainmenubar.showExperienceBarOnGain
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.experienceBarShowTime
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.experienceBarShowTime = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:ApplyAppearanceSettings()
                                                end
                                            end,
                                        },
                                    },
                                },
                            },
                        },
                        
                        -- Other tab
                        other = {
                            type = "group",
                            name = "ui.other_001f75c6",
                            order = 4,
                            args = {
                                fpsBox = {
                                    type = "group",
                                    name = "ui.action_bars.frame_counter",
                                    desc = "ui.fps_indicator_settings_while_alt_is_held_5b753e01",
                                    order = 20,
                                    inline = true,
                                    suiTwoCol = true,
                                    suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                    args = {
                                        enableAltFPS = {
                                            type = "toggle",
                                            name = "ui.show_fps_while_holding_cffffd700alt_r_ef22a0a6",
                                            desc = "ui.shows_fps_in_the_top_left_corner_while_holding_c_edc99e0d",
                                            order = 1,
                                            width = "full",
                                            suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                            get = function() return ToolsFpsEnabled() end,
                                            set = function(_, val)
                                                local db = ToolsDB()
                                                if not db then return end
                                                db.enableAltFPS = val and 1 or 0
                                                local tools = SarychUI.modules and SarychUI.modules
                                                if tools and SarychUI.modules.mainmenubar.ApplyAltFPS then SarychUI.modules.mainmenubar:ApplyAltFPS() end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        fpsScale = {
                                            type = "range",
                                            name = "ui.fps_scale_5c092526",
                                            desc = "ui.fps_indicator_size_while_holding_cffffd700alt_r__4d314bdb",
                                            order = 2,
                                            width = "full",
                                            suiFullRow = true,
                                            min = 0.5, max = 2.0, step = 0.05,
                                            get = function()
                                                local db = ToolsDB()
                                                return (db and db.fpsScale) or 1.0
                                            end,
                                            set = function(_, val)
                                                local db = ToolsDB()
                                                if not db then return end
                                                db.fpsScale = val
                                                local tools = SarychUI.modules and SarychUI.modules
                                                if tools and SarychUI.modules.mainmenubar.ApplyFpsScale then SarychUI.modules.mainmenubar:ApplyFpsScale() end
                                            end,
                                            disabled = function() return not ToolsFpsEnabled() end,
                                        },
                                        fpsExtraOffsetX = {
                                            type = "range",
                                            name = "ui.x_offset_0b923c73",
                                            desc = "ui.extra_fps_indicator_horizontal_offset_from_the_b_b82e5264",
                                            order = 3,
                                            min = -300, max = 300, step = 1,
                                            get = function()
                                                return (SarychUI.modules.mainmenubar:GetFpsOffsets())
                                            end,
                                            set = function(_, val)
                                                local db = ToolsDB()
                                                if not db then return end
                                                db.fpsExtraOffsetX = val
                                                local tools = SarychUI.modules and SarychUI.modules
                                                if tools and SarychUI.modules.mainmenubar.SetFpsPosition then SarychUI.modules.mainmenubar:SetFpsPosition() end
                                            end,
                                            disabled = function() return not ToolsFpsEnabled() end,
                                        },
                                        fpsExtraOffsetY = {
                                            type = "range",
                                            name = "ui.y_offset_f7f3fdd7",
                                            desc = "ui.extra_fps_indicator_vertical_offset_from_the_bas_0d065096",
                                            order = 4,
                                            min = -300, max = 300, step = 1,
                                            get = function()
                                                local _, y = SarychUI.modules.mainmenubar:GetFpsOffsets()
                                                return y
                                            end,
                                            set = function(_, val)
                                                local db = ToolsDB()
                                                if not db then return end
                                                db.fpsExtraOffsetY = val
                                                local tools = SarychUI.modules and SarychUI.modules
                                                if tools and SarychUI.modules.mainmenubar.SetFpsPosition then SarychUI.modules.mainmenubar:SetFpsPosition() end
                                            end,
                                            disabled = function() return not ToolsFpsEnabled() end,
                                        },
                                    },
                                },
                                sidePanelsBox = {
                                    type = "group",
                                    name = "ui.side_panels_d0eaeda0",
                                    order = 10,
                                    inline = true,
                                    args = {
                                        hide_side_panels = {
                                            type = "toggle",
                                            name = L["Hide_Side_Panels"],
                                            desc = L["Hide_Side_Panels_Desc"],
                                            order = 1,
                                            width = "full",
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.hideSidePanels
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.hideSidePanels = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateSidePanels()
                                                end
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        show_side_panels_on_alt = {
                                            type = "toggle",
                                            name = "Show_Side_Panels_On_Alt",
                                            desc = "Show_Side_Panels_On_Alt_Desc",
                                            order = 2,
                                            width = "full",
                                            suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON,
                                            disabled = function()
                                                return not SarychUI.db.profile.modules.mainmenubar.hideSidePanels
                                            end,
                                            get = function(info)
                                                return SarychUI.db.profile.modules.mainmenubar.showSidePanelsOnAlt
                                            end,
                                            set = function(info, value)
                                                SarychUI.db.profile.modules.mainmenubar.showSidePanelsOnAlt = value
                                                if SarychUI.modules and SarychUI.modules.mainmenubar then
                                                    SarychUI.modules.mainmenubar:UpdateSidePanels()
                                                end
                                            end,
                                        },
                                        show_on_mouseover = {
                                            type="toggle", name="ui.text_f3cc55ce", order=3, width="full",
                                            hidden=function() return not TextDB().hideSidePanels end,
                                            get=function() return TextDB().sidePanelsShowOnMouseover ~= false end,
                                            set=function(_, value)
                                                TextDB().sidePanelsShowOnMouseover=value
                                                SarychUI.modules.mainmenubar:UpdateSidePanels()
                                                NotifyOptionsChange()
                                            end,
                                        },
                                        hover_fade_time = {
                                            type="range", name="ui.animation_time_sec_c17fb702", order=4, width="full",
                                            min=0, max=2, step=0.05,
                                            hidden=function()
                                                return not TextDB().hideSidePanels or TextDB().sidePanelsShowOnMouseover == false
                                            end,
                                            get=function() return TextDB().sidePanelsHoverFadeTime or 0.04 end,
                                            set=function(_, value)
                                                TextDB().sidePanelsHoverFadeTime=value
                                                SarychUI.modules.mainmenubar:UpdateSidePanels()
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

    local buttons = options.args.visual
    buttons.childGroups = "tree"
    buttons.suiTwoPane = true
    buttons.suiListSort = "order"
    buttons.suiShowEnabledState = true
    buttons.args.borderBox = ButtonBorderOptions(2)
    buttons.args.textBox = ButtonTextOptions()
    for _, key in ipairs({"hotkeysBox", "macrosBox", "equipmentSetsBox", "textBox"}) do
        local page = buttons.args[key]
        page.inline = nil
        local enabled = page.args.enabled
        enabled.name = "ui.enable_a54eaf37"
        page.suiBodyDisabled = function() return not enabled.get() end
        page.suiLiveBodyDisabled = true
        if page.suiHideBodyWhenDisabled then
            local set = enabled.set
            enabled.set = function(info, value)
                set(info, value)
                if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
            end
        end
    end

    local barStyle = TextDB().barStyle or "classic"
    do
        -- Reuse the extensions' two-pane renderer and the original controls.
        -- All layouts share these sections and auxiliary controls.
        local appearance = options.args.appearance
        local capabilities = SarychUI.modules.mainmenubar:GetPanelSettingsCapabilities(barStyle)
        local previous = appearance.args
        local visual = previous.visual.args
        local bars = previous.bars.args
        local other = previous.other.args
        local function Page(name, order, args)
            return { type = "group", name = name, order = order, args = args }
        end

        local keyring = visual.interfaceBox.args.hide_keyring_button
        visual.interfaceBox.args.hide_keyring_button = nil
        visual.interfaceBox.name = "ui.action_bars.page_buttons"
        visual.microMenuStyleBox.order = 1
        visual.microMenuStyleBox.name = ""
        appearance.childGroups = "tree"
        appearance.suiTwoPane = true
        appearance.suiListSort = "order"
        appearance.suiShowEnabledState = true
        appearance.args = {
            textures = Page("|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t " .. SarychUI:T("ui.text_0d7f9c9f"), 1, {
                preview = visual.preview,
                gryphonsBox = visual.gryphonsBox,
                backgroundsBox = visual.backgroundsBox,
            }),
            sidePanels = Page(other.sidePanelsBox.name, 2, { sidePanelsBox = other.sidePanelsBox }),
            bags = Page("ui.bags_a5b99f75", 3, {
                keyringBox = {
                    type = "group", name = "",
                    inline = true, order = 30,
                    args = { hide_keyring_button = keyring },
                },
            }),
            microMenu = Page("ui.micro_menu_0fc8f435", 4, {
                microMenuStyleBox = visual.microMenuStyleBox,
            }),
            pages = Page("ui.action_bars.page_switching", 5, {
                pageButtonsBox = visual.interfaceBox,
                pageNumbersBox = visual.pageNumbersBox,
            }),
            experience = Page(bars.experienceBox.name, 6, { experienceBox = bars.experienceBox }),
            reputation = Page(bars.reputationBox.name, 7, { reputationBox = bars.reputationBox }),
            fps = Page(other.fpsBox.name, 8, { fpsBox = other.fpsBox }),
        }
        if not capabilities.textures then
            appearance.args.textures = nil
        end
        if capabilities.spacing then
            appearance.args.layout = Page(visual.dragonSpacingBox.name, 1, { spacingBox = visual.dragonSpacingBox })
            visual.dragonSpacingBox.name = ""
        end
        if capabilities.auxiliary then
            appearance.args.microMenu.args.microBox = previous.transparency.args.microBox
            appearance.args.bags.args.bagBox = previous.transparency.args.bagBox
            appearance.args.bags.args.keyringBox.name = "ui.action_bars.keyring"
            for _, spec in ipairs({{"microMenu", "microBox", "micro", "microMenu"}, {"bags", "bagBox", "bags", "bagGroup"}}) do
                local page = appearance.args[spec[1]]
                local controls = page.args[spec[2]].args
                local toggle, position = controls.changePosition, controls.position
                controls.changePosition, controls.position = nil, nil
                position.name = ""
                local positionBox = {
                    type = "group", name = "ui.position_a70a9ff4", inline = true, order = 40,
                    hidden = toggle.hidden,
                    args = { changePosition = toggle, position = position },
                }
                local group, prefix = spec[3], spec[4]
                local scaleBox = {
                    type = "group", name = "ui.scale_e037e967", inline = true, order = 10,
                    args = {
                        enabled = {
                            type = "toggle", name = "ui.action_bars.change_scale", order = 1,
                            disabled = InCombatLockdown,
                            get = function() return TextDB()[prefix .. "ScaleEnabled"] == true end,
                            set = function(_, value)
                                SarychUI.modules.mainmenubar:SetAuxiliaryScale(group, value)
                                NotifyOptionsChange()
                            end,
                        },
                        scale = {
                            type = "range", name = "ui.scale_e037e967", order = 2,
                            min = 0.5, max = 2, step = 0.05, isPercent = true, width = "full",
                            hidden = function() return TextDB()[prefix .. "ScaleEnabled"] ~= true end,
                            disabled = InCombatLockdown,
                            get = function() return TextDB()[prefix .. "Scale"] or 1 end,
                            set = function(_, value) SarychUI.modules.mainmenubar:SetAuxiliaryScale(group, nil, value) end,
                        },
                    },
                }
                local layoutArgs = { positionBox = positionBox, scaleBox = scaleBox }
                if group == "bags" then
                    layoutArgs.backpackScaleBox = {
                        type = "group", name = "ui.action_bars.backpack_scale_enabled", inline = true, order = 20,
                        args = { backpackScaleEnabled = controls.backpackScaleEnabled, backpackScale = controls.backpackScale },
                    }
                    controls.backpackScaleEnabled, controls.backpackScale = nil, nil
                end
                page.childGroups = "tab"
                page.args = {
                    settings = { type = "group", name = "ui.settings_985b5e0f", order = 1, args = page.args },
                    layout = { type = "group", name = "ui.action_bars.position_scale", order = 2, args = layoutArgs },
                }
            end
        end
        other.sidePanelsBox.name = ""
        bars.experienceBox.name = ""
        bars.reputationBox.name = ""
        other.fpsBox.name = ""
        local function RefreshAppearancePage()
            RefreshStylePreviews()
            if SarychUI.ActionBarTransparencyPreview then SarychUI.ActionBarTransparencyPreview:RefreshAll() end
            NotifyOptionsChange()
        end
        local function AddSectionSwitch(key, page)
            local enabled = {
                type = "toggle", order = 0,
                suiNativeCheckbox = key == "sidePanels" and "InterfaceOptionsActionBarsPanelRight" or nil,
                disabled = InCombatLockdown,
                get = function()
                    return SarychUI.modules.mainmenubar:IsAppearanceSectionEnabled(key, TextDB())
                end,
                set = function(_, value)
                    SarychUI.modules.mainmenubar:SetAppearanceSectionEnabled(key, value)
                end,
            }
            enabled.name = "ui.enable_a54eaf37"
            local set = enabled.set
            enabled.set = function(info, value)
                local wasEnabled = enabled.get()
                set(info, value)
                RefreshAppearancePage()
                if key == "microMenu" and wasEnabled and not enabled.get()
                    and (TextDB().microMenuStyle or "dragonflight") == "dragonflight"
                    and SarychUI.ShowReloadPopup then
                    SarychUI:ShowReloadPopup(SarychUI:T("ui.options_1a2759db3f"), function()
                        set(info, wasEnabled)
                        RefreshAppearancePage()
                    end)
                end
            end
            page.args.enabled = enabled
            page.suiLiveBodyDisabled = true
            page.suiBodyDisabled = function() return not enabled.get() end
        end
        for key, page in pairs(appearance.args) do AddSectionSwitch(key, page) end
        appearance.suiTitleAccent = true
        appearance.args = SarychUI.modules.mainmenubar:GetPanelSettingsOptions(appearance.args, barStyle)
        if capabilities.freePanels then
            local native = options.args.general.args.nativeBars.args.bars.args
            SarychUI.modules.mainmenubar.FreeStyle:BindNativePanelOptions(appearance.args, native)
        end
    end

    local owner = SarychUI.modules.mainmenubar
    if owner.GetCreatedPanelOptions then options.args.create = owner:GetCreatedPanelOptions() end
    return options
end

-- Export options function
SarychUI.modules.mainmenubar.GetOptions = GetOptions
