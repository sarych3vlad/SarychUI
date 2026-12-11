-- SarychUI Health Indicators module options

local format = string.format

local moduleName = "health_indicators"
local L = SarychUI.L

local module = SarychUI:GetModule(moduleName)
if not module then return end

local function DB()
	if SarychUI.GetModuleProfile then
		return SarychUI:GetModuleProfile(moduleName)
	end
	local profile = SarychUI.db and SarychUI.db.profile
	return profile and profile.modules and profile.modules[moduleName]
end

local function IsModuleEnabled()
	local db = DB()
	return db and db.enabled ~= false
end

-- Match the shared extended-mode opt-in; no visible plate is required.
function module:IsAutolosSettingsAvailable()
	local compat = SarychUI.Compatibility
	return IsModuleEnabled() and compat and compat.IsAwesomeWotlkEnabled
		and compat:IsAwesomeWotlkEnabled() or false
end

local function ShowReloadPopup(onCancel, text)
	if SarychUI and SarychUI.ShowReloadPopup then
		SarychUI:ShowReloadPopup(text, onCancel)
		return
	end
end

local function IsElvUINamePlatesRuntimeEnabled() return module:IsNamePlatesRunning() end
local function SetElvUINamePlatesRuntime(enable) module:ApplyNamePlates(enable) end

local function GetCurrentNameplateMode()
	if SarychUI.GetNameplateMode then
		return SarychUI:GetNameplateMode()
	end
	return IsElvUINamePlatesRuntimeEnabled() and "elvui" or "classic"
end

local function ApplyNameplateMode(mode)
	if SarychUI.SetNameplateMode then
		SarychUI:SetNameplateMode(mode)
	else
		SetElvUINamePlatesRuntime(mode == "elvui")
	end
end

local function GetProfileModeLabel()
	local mode = module.GetAutolosProfileMode and module:GetAutolosProfileMode() or "classic"
	if mode == "legion" then return SarychUI:T("ui.action_bars.blizzard_interface") .. " (Legion)" end
	if mode == "elvui" then
		return L and (L["ElvUI Nameplates"] or SarychUI:T("ui.options_e75dd9a064")) or SarychUI:T("ui.options_e75dd9a064")
	end
	return SarychUI:T("ui.action_bars.blizzard_interface")
end

local function ProfileModeInfoText()
	local mode = module.GetAutolosProfileMode and module:GetAutolosProfileMode() or "classic"
	local modeLabel = GetProfileModeLabel()
	local modeColor = (mode == "elvui") and "|cff00ff00" or "|cFFFFD700"
	return SarychUI:T("ui.options_a5fe99b009") .. modeColor .. tostring(modeLabel) .. "|r"
end

local function IsElvUIAutolosMode()
	return (module.GetAutolosProfileMode and module:GetAutolosProfileMode()) == "elvui"
end

local function GetAutolosProfile()
	if module.EnsureAutolosProfiles then
		module:EnsureAutolosProfiles()
	end
	local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons and SarychUI.db.profile.addons.autolos
	if not db or not db.profiles then return {} end
	local mode = module.GetAutolosProfileMode and module:GetAutolosProfileMode() or "classic"
	db.profiles[mode] = db.profiles[mode] or {}
	return db.profiles[mode]
end

local function GetFontValues()
	local values = {}
	if SarychUI and SarychUI.Media and SarychUI.Media.GetFonts then
		for _, name in ipairs(SarychUI.Media.GetFonts()) do
			values[name] = name
		end
	end
	if not next(values) then
		values["Fonts\\FRIZQT__.TTF"] = "Fonts\\FRIZQT__.TTF"
	end
	return values
end

local function ApplyAutolosAndNotify()
	if SarychUI and SarychUI.NotifySarychUIOptionsChange then
		SarychUI:NotifySarychUIOptionsChange()
		return
	end
	local AceConfigRegistry = LibStub and LibStub("AceConfigRegistry-3.0", true)
	if AceConfigRegistry then
		AceConfigRegistry:NotifyChange("SarychUI")
	end
end

local function SyncNameplateControls()
	if SarychUI and SarychUI.SyncOpenOptionsValues then
		SarychUI:SyncOpenOptionsValues()
	end
end

local function RefreshDistancePreview()
	local preview = SarychUI and SarychUI.NameplateDistancePreview
	if preview and preview.RefreshAll then preview:RefreshAll() end
end

local function ApplyAutolosTextStyle()
	if module.ApplyAutolosTextStyle then
		module:ApplyAutolosTextStyle()
	end
	local preview = SarychUI.NameplateDistancePreview
	if preview and preview.RefreshAll then
		preview:RefreshAll()
	end
end

local function ApplyAutolosLayout()
	if module.ApplyAutolosLayout then
		module:ApplyAutolosLayout()
	end
	local preview = SarychUI.NameplateDistancePreview
	if preview and preview.RefreshAll then
		preview:RefreshAll()
	end
end

local function ApplyAutolosFull()
	if module.ApplyAutolosSettings then
		module:ApplyAutolosSettings()
	end
	local preview = SarychUI.NameplateDistancePreview
	if preview and preview.RefreshAll then
		preview:RefreshAll()
	end
end

function module:ConfirmResetAutolosProfile()
	if not self:IsAutolosSettingsAvailable() or not self:IsAutolosEnabled()
		or not SarychUI.ShowReloadPopup then return end
	local db = SarychUI.db.profile.addons.autolos
	local mode = self:GetAutolosProfileMode()
	local message = format(SarychUI:T("ui.nameplates.distance_reset_confirm"), GetProfileModeLabel())
	SarychUI:ShowReloadPopup(message, nil, function()
		-- Keep the confirmation bound to the profile and renderer it opened for.
		if not self:IsAutolosSettingsAvailable() or not self:IsAutolosEnabled() then return end
		if SarychUI.db.profile.addons.autolos ~= db then return end
		if not self:ResetAutolosProfile(mode) then return end
		local preview = SarychUI.NameplateDistancePreview
		if preview and preview.ClearLiveValue then preview:ClearLiveValue() end
		RefreshDistancePreview()
		SyncNameplateControls()
		ApplyAutolosAndNotify()
	end)
end

local function OnDistanceSetting(key, value, applyFn)
	local preview = SarychUI.NameplateDistancePreview
	local dragging = SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging()
	if preview and not dragging then
		if preview.ClearLiveValue then
			preview:ClearLiveValue(key)
		end
	end
	if applyFn then
		applyFn()
	end
	if dragging then
		return
	end
	if preview and preview.RefreshAll then
		preview:RefreshAll()
	end
end

-- The module lifecycle applies nameplates, distance and the remaining runtime
-- settings. Resolve ownership once, then let the shared options wrapper rebuild
-- the tabs after the switch has settled.
local function SetModuleEnabled(value)
	local db = DB()
	if not db then return end
	value = value and true or false
	if (db.enabled ~= false) == value then return end

	local preferredMode = db.nameplateMode or GetCurrentNameplateMode()
	if preferredMode ~= "elvui" and preferredMode ~= "classic" and preferredMode ~= "legion" then
		preferredMode = "elvui"
	end
	db.nameplateMode = preferredMode
	db.enabled = value
	SyncNameplateControls()
	if SarychUI.ResolveFeatureConflicts then
		SarychUI:ResolveFeatureConflicts()
	end
	if value then
		SarychUI:EnableModule(moduleName)
	else
		SarychUI:DisableModule(moduleName)
	end
end

local function RefreshModuleOptions()
	if SarychUI.OptionsCore and SarychUI.OptionsCore.ScheduleSmartRefresh then
		SarychUI.OptionsCore:ScheduleSmartRefresh(true)
	end
	ApplyAutolosAndNotify()
end

function module:GetOptions()
	local options = {
		type = "group",
		name = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t " .. (L and (L["Health Indicators"] or SarychUI:T("ui.options_eebe535d96")) or SarychUI:T("ui.options_eebe535d96")),
		desc = L and (L["Health Indicators Desc"] or SarychUI:T("ui.options_0ad35c3fa3")) or SarychUI:T("ui.options_0ad35c3fa3"),
		childGroups = "tab",
		args = {
			general = {
				type = "group",
				name = "ui.general_b250a3d6",
				order = 1,
				args = {
                    nativePlates = module.GetNativeNameplateOptions and module:GetNativeNameplateOptions(),
					enabled = {
						suiModuleEnable = true,
						type = "toggle",
						name = "ui.enable_module_b623b573",
						desc = "ui.disabling_the_module_switches_indicators_to_clas_6bccb1d6",
						order = 1,
						width = "full",
						get = function()
							return IsModuleEnabled()
						end,
						set = function(_, value)
							value = value and true or false
							if IsModuleEnabled() == value then return end
							SetModuleEnabled(value)
							ShowReloadPopup(function()
								SetModuleEnabled(not value)
								RefreshModuleOptions()
							end, SarychUI:T(value and "ui.options_9a544d2a7b" or "ui.options_17e939dbc8"))
						end,
					},

					typeRow = {
						type = "group",
						name = L and (L["Health Indicator Type"] or SarychUI:T("ui.options_dcfb3b1ca4")) or SarychUI:T("ui.options_dcfb3b1ca4"),
						order = 2,
						inline = true,
						suiSelectWithButton = true,
						args = {
							indicatorType = {
								type = "select",
								name = "",
								desc = L and (L["Health Indicator Type Desc"] or SarychUI:T("ui.options_f38223b85d")) or SarychUI:T("ui.options_f38223b85d"),
								order = 1,
								values = {
									legion = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. " (Legion)|r",
                                    classic = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
									elvui = L and (L["ElvUI Nameplates"] or SarychUI:T("ui.options_e75dd9a064")) or SarychUI:T("ui.options_e75dd9a064"),
								},
								get = function()
									return GetCurrentNameplateMode()
								end,
								set = function(_, value)
									local previous = GetCurrentNameplateMode()
									if value == previous then return end
									ApplyNameplateMode(value)
									ApplyAutolosLayout()
									ApplyAutolosAndNotify()
									ShowReloadPopup(function()
										ApplyNameplateMode(previous)
										ApplyAutolosLayout()
										ApplyAutolosAndNotify()
									end, L and (L["Health Indicators Reload Notice"] or SarychUI:T("ui.options_23d26b80fd")) or SarychUI:T("ui.options_23d26b80fd"))
								end,
							},
							openElvUISettings = {
								type = "execute",
								name = "ui.settings_985b5e0f",
								desc = L and (L["Open ElvUI NamePlates Settings Desc"] or SarychUI:T("ui.options_50a5b8f4ca")) or SarychUI:T("ui.options_50a5b8f4ca"),
								order = 2,
								hidden = function()
									return GetCurrentNameplateMode() ~= "elvui"
								end,
								func = function()
									if not SarychUI then
										return
									end
									if not SarychUI.OpenNamePlatesConfig then
										SarychUI:Print("OpenNamePlatesConfig missing (options.lua not loaded?)")
										return
									end
									SarychUI:OpenNamePlatesConfig()
								end,
							},
						},
					},
					modeHint = {
						type = "description",
						name = "ui.nameplates.mode_reload_hint",
						suiWarningCursor = true,
						order = 2.5,
						width = "full",
					},

				},
			},

            elvuiSettings = {
                type = "group", name = "ui.settings_985b5e0f", order = 1.5, childGroups = "tab",
                hidden = function() return GetCurrentNameplateMode() ~= "elvui" end,
                disabled = function() return not IsModuleEnabled() end,
                args = {
                    totems = {
                        type="group", name="ui.nameplates.totems", order=1,
                        args={totems=module.GetTotemOptions and module:GetTotemOptions("elvui", 1)},
                    },
                    pets = {
                        type="group", name="ui.nameplates.summoned_creatures", order=2,
                        args={summonedCreatures=module.GetPetOptions and module:GetPetOptions("elvui", 1)},
                    },
                },
            },

            classicSettings = {
                type = "group", name = "ui.settings_985b5e0f", order = 1.5, childGroups = "tab",
                hidden = function() return GetCurrentNameplateMode() ~= "classic" end,
                disabled = function() return not IsModuleEnabled() end,
                args = {
                    appearance = {
                        type="group", name="ui.appearance_c407960b", order=1,
                        args={
                            scaleBox = {
                                type = "group",
                                name = "ui.scale_e037e967",
                                order = 3,
                                inline = true,
                                hidden = function()
                                    return GetCurrentNameplateMode() == "elvui" or GetCurrentNameplateMode() == "legion"
                                end,
                                args = {
                                    scale = {
                                        type = "range",
                                        name = "ui.nameplates.indicator_size",
                                        desc = L and (L["Nameplate Scale Desc"] or SarychUI:T("ui.options_6a2779ecd2")) or SarychUI:T("ui.options_6a2779ecd2"),
                                        order = 1,
                                        width = "full",
                                        suiFullRow = true,
                                        min = 0.5,
                                        max = 3,
                                        step = 0.05,
                                        get = function()
                                            if module.GetNameplateScale then
                                                return module:GetNameplateScale()
                                            end
                                            local db = DB()
                                            return (db and db.scale) or .85
                                        end,
                                        set = function(_, value)
                                            local db = DB()
                                            if not db then return end
                                            db.scale = value
                                            if module.ApplyNameplateScale then
                                                module:ApplyNameplateScale()
                                            end
											if SarychUI.NameplateDistancePreview then SarychUI.NameplateDistancePreview:RefreshAll() end
                                        end,
                                    },
                                },
                            },
                            levelBackgroundBox = {
                                type = "group", name = "ui.nameplates.level_background", order = 4, inline = true,
                                hidden = function() return GetCurrentNameplateMode() ~= "classic" end,
                                args = {
                                    levelBackground = {
                                        type = "select", name = "ui.display_205c4b9e", order = 1,
                                        values = {show = "ui.show_d61d6efc", hide = "ui.tooltip.hidden", __order = {"show", "hide"}},
                                        disabled = function() return not IsModuleEnabled() end,
                                        get = function()
                                            local db = DB()
                                            return db and db.classicLevelBackground or "show"
                                        end,
                                        set = function(_, value)
                                            local db = DB(); if not db then return end
                                            db.classicLevelBackground = value
                                            module:ApplyNameplateScale()
                                        end,
                                    },
                                },
                            },
                            friendlyNames = {
                                type = "group", name = "ui.nameplates.friendly_names", order = 6, inline = true,
                                args = {
                                    classColor = {
                                        type = "toggle", name = "ui.nameplates.friendly_class_names", order = 1,
                                        desc = "ui.nameplates.friendly_class_names_desc", width = "full",
                                        get = function() local db = DB(); return db and db.friendlyClassNames == true end,
                                        set = function(_, value)
                                            local db = DB(); if not db then return end
                                            db.friendlyClassNames = value and true or false
											SyncNameplateControls()
                                            module:RefreshFriendlyClassNames()
											if SarychUI.NameplateDistancePreview then SarychUI.NameplateDistancePreview:RefreshAll() end
                                        end,
                                    },
                                },
                            },
                        },
                    },
                    totems = {
                        type="group", name="ui.nameplates.totems", order=2,
                        args={totems=module.GetTotemOptions and module:GetTotemOptions("classic", 1)},
                    },
                    pets = {
                        type="group", name="ui.nameplates.summoned_creatures", order=3,
                        args={summonedCreatures=module.GetPetOptions and module:GetPetOptions()},
                    },
                },
            },

			distance = {
				type = "group",
				name = L and (L["Nameplate Distance Tab"] or SarychUI:T("ui.options_2ab5f13e2e")) or SarychUI:T("ui.options_2ab5f13e2e"),
				order = 2,
				disabled = function()
					return not IsModuleEnabled()
				end,
				args = {
					enableAutolos = {
						type = "toggle",
						name = L and (L["Nameplate Distance"] or SarychUI:T("ui.options_1bdc369057")) or SarychUI:T("ui.options_1bdc369057"),
						desc = L and (L["Nameplate Distance Desc"] or SarychUI:T("ui.options_6e3d564b41")) or SarychUI:T("ui.options_6e3d564b41"),
						order = 1,
						width = "full",
						suiHelpIcon = true,
						get = function()
							return module:IsAutolosEnabled()
						end,
						set = function(_, value)
							if not module:IsAutolosSettingsAvailable() then return end
							module:SetAutolosEnabled(value)
							SyncNameplateControls()
							ApplyAutolosFull()
							ApplyAutolosAndNotify()
						end,
					},

					distancePosition = {
						type = "group",
						name = "ui.position_e0984603",
						order = 3,
						inline = true,
						suiTwoCol = true,
						hidden = function()
							return not module:IsAutolosEnabled()
						end,
						args = {
							anchorToName = {
								type = "toggle",
								name = "ui.anchor_to_name_9cf1406b",
								desc = "ui.distance_to_the_left_of_the_name_all_elvui_plate_ecc83eb9",
								order = 1,
								width = "full",
								suiFullRow = true,
								get = function()
									return GetAutolosProfile().anchorToName == true
								end,
								set = function(_, value)
									GetAutolosProfile().anchorToName = value and true or false
									OnDistanceSetting("anchorToName", value, ApplyAutolosLayout)
								end,
							},
							distanceOffsetX = {
								type = "range",
								name = L and (L["Position X"] or SarychUI:T("ui.position_x_b3623749")) or SarychUI:T("ui.position_x_b3623749"),
								desc = L and (L["Nameplate Distance Offset X Desc"] or SarychUI:T("ui.options_7d88179045")) or SarychUI:T("ui.options_7d88179045"),
								order = 2,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "offsetX",
								hidden = function() return GetAutolosProfile().anchorToName == true end,
								get = function()
									return GetAutolosProfile().offsetX or -95
								end,
								set = function(_, value)
									GetAutolosProfile().offsetX = value
									OnDistanceSetting("offsetX", value, ApplyAutolosLayout)
								end,
							},
							distanceOffsetY = {
								type = "range",
								name = L and (L["Position Y"] or SarychUI:T("ui.position_y_444abafa")) or SarychUI:T("ui.position_y_444abafa"),
								desc = L and (L["Nameplate Distance Offset Y Desc"] or SarychUI:T("ui.options_95109bb3e6")) or SarychUI:T("ui.options_95109bb3e6"),
								order = 3,
								min = -100,
								max = 100,
								step = 1,
								suiPreviewKey = "offsetY",
								hidden = function() return GetAutolosProfile().anchorToName == true end,
								get = function()
									return GetAutolosProfile().offsetY or -9
								end,
								set = function(_, value)
									GetAutolosProfile().offsetY = value
									OnDistanceSetting("offsetY", value, ApplyAutolosLayout)
								end,
							},
						},
					},

					distanceSettings = {
						type = "group",
						name = "ui.display_settings_91ae2667",
						order = 4,
						inline = true,
						suiTwoCol = true,
						hidden = function()
							return not module:IsAutolosEnabled()
						end,
						args = {
							distanceFontSize = {
								type = "range",
								name = L and (L["Font Size"] or SarychUI:T("ui.font_size_9f9d637d")) or SarychUI:T("ui.font_size_9f9d637d"),
								desc = L and (L["Nameplate Distance Font Size Desc"] or SarychUI:T("ui.options_b2cbce1759")) or SarychUI:T("ui.options_b2cbce1759"),
								order = 1,
								min = 6,
								max = 32,
								step = 1,
								suiFullRow = true,
								suiPreviewKey = "fontSize",
								get = function()
									return GetAutolosProfile().fontSize or 12
								end,
								set = function(_, value)
									GetAutolosProfile().fontSize = value
									OnDistanceSetting("fontSize", value, ApplyAutolosTextStyle)
								end,
							},
							distanceFont = {
								type = "select",
								style = "dropdown",
								name = L and (L["Font"] or SarychUI:T("ui.font_23997845")) or SarychUI:T("ui.font_23997845"),
								desc = L and (L["Nameplate Distance Font Desc"] or SarychUI:T("ui.options_84eb7401b7")) or SarychUI:T("ui.options_84eb7401b7"),
								order = 2,
								values = GetFontValues,
								get = function()
									return GetAutolosProfile().font or "Friz Quadrata TT"
								end,
								set = function(_, value)
									GetAutolosProfile().font = value
									OnDistanceSetting("font", value, ApplyAutolosTextStyle)
								end,
							},
							distanceFontOutline = {
								type = "select",
								style = "dropdown",
								name = L and (L["Font Outline"] or SarychUI:T("ui.options_6cb0ac8643")) or SarychUI:T("ui.options_6cb0ac8643"),
								desc = L and (L["Nameplate Distance Font Outline Desc"] or SarychUI:T("ui.options_727a05c58e")) or SarychUI:T("ui.options_727a05c58e"),
								order = 3,
								values = function()
									if AutolosFontFlags and AutolosFontFlags.GetValues then
										return AutolosFontFlags.GetValues(L)
									end
									return {
										NONE = L and (L["None"] or SarychUI:T("ui.options_eea53a085d")) or SarychUI:T("ui.options_eea53a085d"),
										OUTLINE = "OUTLINE",
										MONOCHROME = "MONOCHROME",
										MONOCHROMEOUTLINE = "MONOCHROME OUTLINE",
										THICKOUTLINE = "THICK OUTLINE",
									}
								end,
								get = function()
									local p = GetAutolosProfile()
									return p.fontOutline or p.fontFlags or "NONE"
								end,
								set = function(_, value)
									GetAutolosProfile().fontOutline = value
									OnDistanceSetting("fontOutline", value, ApplyAutolosTextStyle)
								end,
							},
							distanceShadowX = {
								type = "range",
								name = L and (L["Shadow X"] or SarychUI:T("ui.shadow_x_4c4bf6e2")) or SarychUI:T("ui.shadow_x_4c4bf6e2"),
								desc = L and (L["Nameplate Distance Shadow X Desc"] or SarychUI:T("ui.options_76a68b2578")) or SarychUI:T("ui.options_76a68b2578"),
								order = 4,
								min = -5,
								max = 5,
								step = 0.5,
								suiPreviewKey = "shadowX",
								get = function()
									local p = GetAutolosProfile()
									if p.shadowX ~= nil then
										return p.shadowX
									end
									return IsElvUIAutolosMode() and 1 or 0.5
								end,
								set = function(_, value)
									GetAutolosProfile().shadowX = value
									OnDistanceSetting("shadowX", value, ApplyAutolosTextStyle)
								end,
							},
							distanceShadowY = {
								type = "range",
								name = L and (L["Shadow Y"] or SarychUI:T("ui.shadow_y_f6fb3086")) or SarychUI:T("ui.shadow_y_f6fb3086"),
								desc = L and (L["Nameplate Distance Shadow Y Desc"] or SarychUI:T("ui.options_ec3f61f8a2")) or SarychUI:T("ui.options_ec3f61f8a2"),
								order = 5,
								min = -5,
								max = 5,
								step = 0.5,
								suiPreviewKey = "shadowY",
								get = function()
									local p = GetAutolosProfile()
									if p.shadowY ~= nil then
										return p.shadowY
									end
									return IsElvUIAutolosMode() and -1 or -0.5
								end,
								set = function(_, value)
									GetAutolosProfile().shadowY = value
									OnDistanceSetting("shadowY", value, ApplyAutolosTextStyle)
								end,
							},
						},
					},
				},
			},
		},
	}
	local distance = options.args.distance
	local classic = options.args.classicSettings
	local elvui = options.args.elvuiSettings
	local appearance = classic.args.appearance
	local scaleBox = appearance.args.scaleBox
	scaleBox.name = "ui.nameplates.change_scale"
	scaleBox.args.enabled = {
		type = "toggle", name = "ui.enable_a54eaf37", order = 0,
		get = function() local db = DB(); return db and db.classicScaleEnabled ~= false end,
		set = function(_, value)
			local db = DB(); if not db then return end
			db.classicScaleEnabled = value and true or false
			SyncNameplateControls()
			module:ApplyNameplateScale()
			RefreshDistancePreview()
			ApplyAutolosAndNotify()
		end,
	}
	scaleBox.suiBodyDisabled = function() local db = DB(); return db and db.classicScaleEnabled == false end
	scaleBox.suiLiveBodyDisabled = true
	scaleBox.args.scale.disabled = scaleBox.suiBodyDisabled
	scaleBox.args.scale.suiFadeDisabledRow = true
	scaleBox.suiTitleAccent = true
	scaleBox.args.scale.name = "ui.nameplates.indicator_size"
	local levelBox = appearance.args.levelBackgroundBox
	levelBox.name = "ui.nameplates.hide_level_background"
	levelBox.args = {
		enabled = {
			type = "toggle", name = "ui.enable_a54eaf37", order = 0,
			get = function() local db = DB(); return db and db.classicLevelBackground == "hide" end,
			set = function(_, value)
				local db = DB(); if not db then return end
				db.classicLevelBackground = value and "hide" or "show"
				SyncNameplateControls()
				module:ApplyNameplateScale()
				RefreshDistancePreview()
				ApplyAutolosAndNotify()
			end,
		},
	}
	levelBox.suiTitleAccent = true
	local namesBox = appearance.args.friendlyNames
	namesBox.name = "ui.nameplates.friendly_class_name_colors"
	namesBox.args.enabled = namesBox.args.classColor
	namesBox.args.enabled.name = "ui.enable_a54eaf37"
	namesBox.args.classColor = nil
	namesBox.suiTitleAccent = true
	if GetCurrentNameplateMode() == "elvui" then
		local function ElvNameDB()
			local pack = _G.SarychUI_ElvUI_NamePlates
			local engine = pack and pack[1]
			local np = engine and engine:GetModule("NamePlates", true)
			local db = engine and engine.db and engine.db.nameplates or np and np.db
			return db and db.units and db.units.FRIENDLY_PLAYER and db.units.FRIENDLY_PLAYER.name, np
		end
		namesBox.args.enabled.get = function()
			local db = ElvNameDB(); return db and db.useClassColor == true
		end
		namesBox.args.enabled.set = function(_, value)
			local db, np = ElvNameDB(); if not db then return end
			db.useClassColor = value and true or false
			if np and np.ConfigureAll then np:ConfigureAll() end
			SyncNameplateControls()
			RefreshDistancePreview()
		end
	end
	local openElvuiSettings = {}
	for key, value in pairs(options.args.general.args.typeRow.args.openElvUISettings) do
		openElvuiSettings[key] = value
	end
	openElvuiSettings.width = "full"
	openElvuiSettings.name = function() return SarychUI:T("ui.settings_985b5e0f") .. " ElvUI" end
	local settings = {
		type = "group", name = "ui.settings_985b5e0f", order = 1.5,
		childGroups = "tree", suiTwoPane = true, suiListSort = "order",
		suiTitleAccent = true, suiShowEnabledState = true,
		disabled = function() return not IsModuleEnabled() end,
		args = {
			elvuiConfig = {
				type = "group", name = openElvuiSettings.name, order = 2.5,
				suiDetailTitle = "", suiHideDetailTitle = true, suiBorderless = true,
				hidden = function() return GetCurrentNameplateMode() ~= "elvui" end,
				args = {openSettings = openElvuiSettings},
			},
			scaleBox = scaleBox,
			levelBackgroundBox = levelBox,
			friendlyNames = namesBox,
			totems = classic.args.totems,
			pets = classic.args.pets,
		},
	}
	scaleBox.inline = nil; scaleBox.order = 1
	levelBox.inline = nil; levelBox.order = 2
	namesBox.inline = nil; namesBox.order = 3
	settings.args.totems.order = 4
	settings.args.pets.order = 5
	if module.GetLegionOptions then settings.args.legion = module:GetLegionOptions() end
	local totemOptions = GetCurrentNameplateMode() == "elvui"
		and elvui.args.totems.args.totems or classic.args.totems.args.totems or {args = {}}
	local petOptions = GetCurrentNameplateMode() == "elvui"
		and elvui.args.pets.args.summonedCreatures or classic.args.pets.args.summonedCreatures or {args = {}}
	settings.args.totems.args = totemOptions.args
	settings.args.pets.args = petOptions.args
	local totemDisplay = settings.args.totems.args.display
	local petDisplay = settings.args.pets.args.display
	settings.args.totems.args.display = nil
	settings.args.pets.args.display = nil
	for _, display in pairs({totemDisplay, petDisplay}) do
		display.name = ""
		display.values = {
			plates = GetCurrentNameplateMode() == "legion" and "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. " (Legion)|r" or "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
			icons = "ui.nameplates.totem_icons", __order = {"plates", "icons"},
		}
	end
	settings.args.totems.suiTitleAccent = true
	settings.args.pets.suiTitleAccent = true
	settings.args.totems.args.enabled = {
		type = "toggle", name = "ui.enable_a54eaf37", order = 0,
		get = function() local db = DB(); return db and db.totemSettingsEnabled ~= false end,
		set = function(_, value)
			local db = DB(); if not db then return end
			db.totemSettingsEnabled = value and true or false
			SyncNameplateControls()
			module:RefreshTotems()
			if _G.sarPlatesAuras_Rerender then _G.sarPlatesAuras_Rerender() end
			RefreshDistancePreview()
			ApplyAutolosAndNotify()
		end,
	}
	settings.args.totems.suiBodyDisabled = function() local db = DB(); return db and db.totemSettingsEnabled == false end
	settings.args.totems.suiLiveBodyDisabled = true
	settings.args.pets.args.enabled = {
		type = "toggle", name = "ui.enable_a54eaf37", order = 0,
		get = function() local db = DB(); return db and db.petSettingsEnabled ~= false end,
		set = function(_, value)
			local db = DB(); if not db then return end
			db.petSettingsEnabled = value and true or false
			SyncNameplateControls()
			module:RefreshPetIcons()
			RefreshDistancePreview()
			ApplyAutolosAndNotify()
		end,
	}
	settings.args.pets.suiBodyDisabled = function() local db = DB(); return db and db.petSettingsEnabled == false end
	settings.args.pets.suiLiveBodyDisabled = true
	local function AddDetailTabs(page, display, additionalKeys)
		local args = page.args
		local displayArgs = {display = display, selection = args.selection}
		local additionalArgs = {}
		for _, key in ipairs(additionalKeys) do
			additionalArgs[key] = args[key]
		end
		page.childGroups = "tab"
		page.args = {
			enabled = args.enabled,
			displayTab = {type = "group", name = "ui.display_205c4b9e", order = 1, args = displayArgs},
			additionalTab = {
				type = "group", name = "ui.extra_d51dd676", order = 2,
				args = {
					iconOptionsBox = {
						type = "group", name = "", inline = true, order = 1,
						hidden = function() return display.get() ~= "icons" end,
						args = additionalArgs,
					},
				},
			},
		}
	end
	AddDetailTabs(settings.args.totems, totemDisplay, {"tremorAnimation", "cleansingAnimation"})
	AddDetailTabs(settings.args.pets, petDisplay, {"castbars", "targetPlate", "lifetime"})
	local function IconScaleBox(profileKey, enabledKey, kind, apply)
		local function ScaleDB()
			return module.GetIconScaleConfig and module:GetIconScaleConfig(kind) or DB()
		end
		local function Disabled()
			local db = ScaleDB()
			return db and db[enabledKey] == false
		end
		local function ApplyScale()
			apply(module)
			if module.RefreshElvUIIconScales then module:RefreshElvUIIconScales(kind) end
			SyncNameplateControls()
			ApplyAutolosAndNotify()
		end
		return {
			type = "group", name = "ui.nameplates.change_icon_scale", inline = true,
			order = 10,
			args = {
				enabled = {
					type = "toggle", name = "ui.enable_a54eaf37", order = 1,
					get = function() local db = ScaleDB(); return db and db[enabledKey] ~= false end,
					set = function(_, value)
						local db = ScaleDB(); if not db then return end
						db[enabledKey] = value and true or false
						ApplyScale()
					end,
				},
				scale = {
					type = "range", name = "ui.nameplates.icon_scale_offset",
					order = 2, min = -0.5, max = 0.5, step = 0.05,
					hidden = Disabled, disabled = Disabled,
					get = function()
						local db = ScaleDB()
						return math.max(-0.5, math.min(0.5, tonumber(db and db[profileKey]) or 0))
					end,
					set = function(_, value)
						local db = ScaleDB(); if not db then return end
						db[profileKey] = math.max(-0.5, math.min(0.5, tonumber(value) or 0))
						ApplyScale()
					end,
				},
			},
		}
	end
	settings.args.totems.args.additionalTab.args.iconScaleBox = IconScaleBox(
		"totemIconScaleOffset", "totemIconScaleEnabled", "totem", module.RefreshTotems)
	settings.args.pets.args.additionalTab.args.iconScaleBox = IconScaleBox(
		"petIconScaleOffset", "petIconScaleEnabled", "pet", module.RefreshPetIcons)
	local function GuardBodyControls(page, args)
		for key, control in pairs(args) do
			if key ~= "enabled" and type(control) == "table" then
				if control.type == "group" and control.suiToggleSelect then
					local previous = control.disabled
					control.disabled = function(...)
						if page.suiBodyDisabled() then return true end
						if type(previous) == "function" then return previous(...) end
						return previous or false
					end
				elseif control.type == "group" and control.args then
					GuardBodyControls(page, control.args)
				elseif control.type then
					local previous = control.disabled
					control.disabled = function(...)
						if page.suiBodyDisabled() then return true end
						if type(previous) == "function" then return previous(...) end
						return previous or false
					end
					control.suiFadeDisabledRow = true
				end
			end
		end
	end
	GuardBodyControls(settings.args.totems, settings.args.totems.args)
	GuardBodyControls(settings.args.pets, settings.args.pets.args)
	options.args.classicSettings = nil
	options.args.elvuiSettings = nil
	options.args.settings = settings
	local enabled = distance.args.enableAutolos
	enabled.name = "ui.enable_a54eaf37"
	distance.args.enableAutolos = nil
	distance.args.enabled = enabled
	distance.suiTabBarExtra = {
		type = "execute", name = "ui.common.reset",
		suiButtonStyle = { fitTextWidth = true, paddingX = 8, compact = true },
		func = function() module:ConfirmResetAutolosProfile() end,
		disabled = function() return not module:IsAutolosSettingsAvailable() or not module:IsAutolosEnabled() end,
	}
	distance.args.totemSupport = nil
	distance.args.distancePosition.hidden = nil
	distance.args.distanceSettings.hidden = nil
	distance.suiTitleAccent = true
	distance.suiBodyDisabled = function() return not module:IsAutolosSettingsAvailable() or not module:IsAutolosEnabled() end
	distance.suiLiveBodyDisabled = true
	distance.order = 0
	distance.name = function()
		return "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t " .. SarychUI:T("ui.options_2ab5f13e2e")
	end
	distance.suiClientModeNote = true
	distance.suiDetailTitleHighlight = true
	enabled.disabled = function() return not module:IsAutolosSettingsAvailable() end
	GuardBodyControls(distance, distance.args)
	local function GuardDistanceWrites(args)
		for key, control in pairs(args) do
			if key ~= "enabled" and type(control) == "table" then
				if control.args then GuardDistanceWrites(control.args) end
				for _, action in ipairs({"set", "func"}) do
					local previous = control[action]
					if type(previous) == "function" then
						control[action] = function(...)
							if distance.suiBodyDisabled() then
								local preview = SarychUI.NameplateDistancePreview
								if control.suiPreviewKey and preview and preview.ClearLiveValue then
									preview:ClearLiveValue(control.suiPreviewKey)
									if preview.RefreshAll then preview:RefreshAll() end
								end
								return
							end
							return previous(...)
						end
					end
				end
			end
		end
	end
	GuardDistanceWrites(distance.args)
	settings.args.distance = distance
	settings.args.gcd = module.GetGCDOptions and module:GetGCDOptions()
	settings.args.combo = module.GetNameplateComboOptions and module:GetNameplateComboOptions()
	settings.args.unitFrameLayers = module.GetNameplateLayersOptions and module:GetNameplateLayersOptions()
	options.args.distance = nil
	settings.args.layoutPreview = {
		type = "description", name = " ", order = 0, width = "full",
		suiDistancePreview = true, suiDistancePreviewNotice = ProfileModeInfoText,
	}
	options.args.flexible = module.GetFlexibleNameplateOptions and module:GetFlexibleNameplateOptions()
	return options
end
