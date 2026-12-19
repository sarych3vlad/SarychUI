-- Options: Кастбар (after Action Bar, before Player resources).

local moduleName = "castbar"
local module = SarychUI and SarychUI.modules and SarychUI.modules[moduleName]
if not module then return end

local function DB()
	return SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
end

local function NotifyOptionsChange()
	if SarychUI.CastbarTimerPreview then SarychUI.CastbarTimerPreview:RefreshAll() end
	if SarychUI.NotifySarychUIOptionsChange then
		SarychUI:NotifySarychUIOptionsChange()
	elseif SarychUI.RefreshConfig then
		SarychUI:RefreshConfig()
	end
end

local function GetTimerSetting(key, default)
	local db = DB()
	if db and db[key] ~= nil then
		return db[key]
	end
	return default
end

local function isTimerOn(key)
	local v = GetTimerSetting(key, 1)
	return v == 1 or v == true
end

local function GetBarStyle()
	local db = DB()
	return (db and db.barStyle) or "classic"
end

local function IsDragonflightStyle()
	return GetBarStyle() == "dragonflight"
end

local function ApplyScale()
	if module.ApplyScale then
		module:ApplyScale()
	end
end

local function ApplyPlayerTimerOffset()
	if module.ApplyPlayerTimerOffset then
		module:ApplyPlayerTimerOffset()
	end
	if SarychUI.CastbarTimerPreview and SarychUI.CastbarTimerPreview.RefreshAll then
		SarychUI.CastbarTimerPreview:RefreshAll()
	end
end

local DF_FIRST_SCALE = 0.9
local DF_FIRST_TIMER_Y = 40

local function SeedDragonflightDefaults(db)
	if not db or db.dragonflightDefaultsApplied then
		return false
	end
	db.scale = DF_FIRST_SCALE
	db.playerTimerOffsetY = DF_FIRST_TIMER_Y
	db.dragonflightDefaultsApplied = true
	return true
end

local function UnseedDragonflightDefaults(db)
	if not db then
		return
	end
	db.scale = 1
	db.playerTimerOffsetY = 0
	db.dragonflightDefaultsApplied = nil
end

local function timerToggleGet(key)
	return function()
		return isTimerOn(key)
	end
end

local function timerToggleSet(key)
	return function(_, val)
		local db = DB()
		if not db then return end
		db[key] = val and 1 or 0
		local tools = SarychUI and SarychUI.modules and SarychUI.modules
		if tools and SarychUI.modules.castbar.ApplyCastbarTimers then
			SarychUI.modules.castbar:ApplyCastbarTimers()
		end
		if SarychUI.CastbarTimerPreview and SarychUI.CastbarTimerPreview.RefreshAll then
			SarychUI.CastbarTimerPreview:RefreshAll()
		end
		NotifyOptionsChange()
	end
end

local function tickToggleGet(key)
	return function()
		return isTimerOn(key)
	end
end

local function tickToggleSet(key)
	return function(_, val)
		local db = DB()
		if not db then return end
		db[key] = val and 1 or 0
		if module.ApplyChannelTicks then
			module:ApplyChannelTicks()
		end
		NotifyOptionsChange()
	end
end

-- The two styles expose the same positioning policy, with separate saved values.
local function PositionOptions(style, description)
    local prefix = style .. "Castbar"
    local key = prefix .. "OffsetY"
    local function IsOn()
        return isTimerOn("layoutEnabled")
    end
    local function Hidden() return not IsOn() end
    local function Apply()
        if style == "classic" then module:ApplyClassicCastbarOffset()
        else module:ApplyDragonflightCastbarOffset() end
    end
    local function SetOffset(_, value)
        local db = DB(); if not db then return end
        db[prefix .. "PositionEnabled"] = true
        db[key] = value
        Apply()
    end
    return {
        type = "group", name = "ui.text_2597b987", order = 1,
        inline = true, suiTwoCol = true,
        hidden = function() return GetBarStyle() ~= style end,
        args = {
            [key] = {
                type = "range", name = "ui.y_offset_f7f3fdd7", desc = description,
                min = -300, max = 300, step = 1, order = 2, hidden = Hidden,
                get = function() local db = DB(); return db and db[key] or 0 end,
                set = SetOffset,
            },
            resetPosition = {
                type = "execute", name = "ui.options_469631cb16", order = 3,
                suiTrailingFit = true, hidden = Hidden,
                func = function()
                    local defaults = SarychUI.defaults and SarychUI.defaults.profile
                    defaults = defaults and defaults.modules and defaults.modules.castbar
                    SetOffset(nil, defaults and defaults[key] or 0)
                    if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues()
                    else NotifyOptionsChange() end
                end,
            },
            ignoreStandardOffset = {
                type = "toggle", name = "ui.castbar.ignore_standard_offset",
                desc = "ui.castbar.ignore_standard_offset_desc", order = 4,
                width = "full", suiFullRow = true, hidden = Hidden,
                get = function()
                    local value = GetTimerSetting(prefix .. "IgnoreStandardOffset", false)
                    return value == true or value == 1
                end,
                set = function(_, value)
                    local db = DB(); if not db then return end
                    db[prefix .. "IgnoreStandardOffset"] = value and true or false
                    Apply()
                end,
            },
        },
    }
end

function module:GetOptions()
	local options = {
		type = "group",
		name = "ui.cast_bar_f9f01465",
		desc = "ui.settings_for_player_target_and_focus_cast_bars_761b073e",
		childGroups = "tab",
		args = {
			general = {
				type = "group",
				name = "ui.general_b250a3d6",
				order = 1,
				args = {
					enabled = {
						suiModuleEnable = true,
						type = "toggle",
						name = "ui.enable_module_b623b573",
						desc = "ui.enable_or_disable_the_cast_bar_module_427a9b60",
						order = 1,
						width = "full",
						get = function()
							return DB() and DB().enabled
						end,
						set = function(_, v)
							local db = DB()
							if not db then return end
							db.enabled = v and true or false
							if v then
								SarychUI:EnableModule(moduleName)
							else
								SarychUI:DisableModule(moduleName)
							end
							NotifyOptionsChange()
						end,
					},
					typeRow = {
						type = "group",
						name = "ui.cast_bar_type_54a6b97c",
						order = 10,
						inline = true,
						args = {
							select = {
								type = "select",
								name = "ui.appearance_c407960b",
								desc = "ui.classic_wow_cast_bars_or_dragonflight_artwork_ch_3cbe3d83",
								order = 1,
								values = {
									__order = { "classic", "dragonflight" },
									classic = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
									dragonflight = "Dragonflight",
								},
								get = function()
									return GetBarStyle()
								end,
								set = function(_, value)
									local db = DB()
									if not db then return end
									local previous = db.barStyle or "classic"
									if previous == value then return end
									db.barStyle = value
									local seeded = value == "dragonflight" and SeedDragonflightDefaults(db)
									NotifyOptionsChange()
									local function revert()
										db.barStyle = previous
										if seeded then
											UnseedDragonflightDefaults(db)
										end
										NotifyOptionsChange()
									end
									local text = SarychUI:T("ui.options_a6b263348d")
									if SarychUI.T then text = SarychUI:T(text) end
									if SarychUI.ShowReloadPopup then
										SarychUI:ShowReloadPopup(text, revert)
									end
								end,
							},
						},
					},
					modeHint = {
						type = "description",
						name = "ui.cffffd700warning_r_changing_the_cast_bar_type_re_e4466ce0",
						suiWarningCursor = true,
						order = 30,
						width = "full",
					},
				},
			},
			settings = {
				type = "group",
				name = "ui.settings_985b5e0f",
				order = 2,
				disabled = function()
					local db = DB()
					return not (db and db.enabled)
				end,
				args = {
					appearanceBox = {
						type = "group",
						name = "ui.cast_bars_3981d22b",
						order = 2,
						inline = true,
						hidden = function() return not IsDragonflightStyle() end,
						args = {
							scale = {
								type = "range",
								name = "ui.scale_e037e967",
								desc = "ui.dragonflight_cast_bar_scale_fe0381dc",
								min = 0.5,
								max = 2.0,
								step = 0.05,
								order = 1,
								width = "full",
								suiFullRow = true,
								get = function()
									local db = DB()
									return db and db.scale or 1
								end,
								set = function(_, val)
									local db = DB()
									if not db then return end
									db.scale = val
									ApplyScale()
								end,
							},
							showPlayerIcon = {
								type = "toggle",
								name = "ui.text_cb5e77c2",
								desc = "ui.text_ce053e70",
								order = 2,
								width = "full",
								get = function()
									local db = DB()
									return db and (db.showPlayerIcon == true or db.showPlayerIcon == 1) or false
								end,
								set = function(_, val)
									local db = DB()
									if not db then return end
									db.showPlayerIcon = val and true or false
									if module.ApplyPlayerIcon then
										module:ApplyPlayerIcon()
									end
									NotifyOptionsChange()
								end,
							},
							showPlayerIconCooldown = {
								type = "toggle",
								name = "ui.text_b7abef91",
								desc = "ui.text_00375055",
								order = 3,
								width = "full",
								hidden = function()
									local db = DB()
									return not (db and (db.showPlayerIcon == true or db.showPlayerIcon == 1))
								end,
								get = function()
									local db = DB()
									return not db or db.showPlayerIconCooldown ~= false
								end,
								set = function(_, val)
									local db = DB()
									if not db then return end
									db.showPlayerIconCooldown = val and true or false
									if module.ApplyPlayerIconCooldown then
										module:ApplyPlayerIconCooldown()
									end
									NotifyOptionsChange()
								end,
							},
						},
					},
					playerTimerBox = {
						type = "group",
						name = "ui.player_timer_26e9a94a",
						order = 2,
						inline = true,
						hidden = function() return not IsDragonflightStyle() end,
						args = {
							playerTimerOffsetX = {
								type = "range",
								name = "ui.x_offset_0b923c73",
								desc = "ui.horizontal_offset_of_the_player_timer_from_its_c_907abb0a",
								min = -200,
								max = 200,
								step = 1,
								order = 1,
								get = function()
									local db = DB()
									return db and db.playerTimerOffsetX or 0
								end,
								set = function(_, val)
									local db = DB()
									if not db then return end
									db.playerTimerOffsetX = val
									ApplyPlayerTimerOffset()
								end,
							},
							playerTimerOffsetY = {
								type = "range",
								name = "ui.y_offset_f7f3fdd7",
								desc = "ui.vertical_offset_of_the_player_timer_from_its_cur_b5978d49",
								min = -200,
								max = 200,
								step = 1,
								order = 2,
								get = function()
									local db = DB()
									return db and db.playerTimerOffsetY or 0
								end,
								set = function(_, val)
									local db = DB()
									if not db then return end
									db.playerTimerOffsetY = val
									ApplyPlayerTimerOffset()
								end,
							},
						},
					},
                    classicCastbarBox = PositionOptions("classic", "ui.blizzard_bcc570e6"),
                    dragonflightCastbarBox = PositionOptions("dragonflight", "ui.dragonflight_blizzard_335b5722"),
				},
			},
			timers = {
				type = "group",
				name = "ui.timers_46d928b9",
				order = 3,
				disabled = function()
					local db = DB()
					return not (db and db.enabled)
				end,
				args = {
					castbarBox = {
						type = "group",
						name = "ui.timers_on_cast_bars_05596314",
						desc = "ui.settings_for_timers_on_spell_cast_bars_fc2652df",
						order = 1,
						inline = true,
						args = {
							preview = {
								type = "description",
								name = "",
								order = 0,
								width = "full",
								suiPreview = "CastbarTimerPreview",
							},
							enableCastbarTimers = {
								type = "toggle",
								name = "ui.enable_a54eaf37",
								desc = "ui.enable_timers_on_cast_bars_fbf818d1",
								order = 1,
								width = "full",
								get = timerToggleGet("enableCastbarTimers"),
								set = timerToggleSet("enableCastbarTimers"),
							},
							castbarTargets = {
								type = "group",
								name = "ui.display_on_1d702810",
								order = 2,
								inline = true,
								disabled = function() return not isTimerOn("enableCastbarTimers") end,
								args = {
									enableCastbarPlayer = {
										type = "toggle",
										name = "ui.player_f54f58cf",
										desc = "ui.show_timer_on_the_player_cast_bar_1e84cf71",
										order = 1,
										width = "full",
										disabled = function() return not isTimerOn("enableCastbarTimers") end,
										get = timerToggleGet("enableCastbarPlayer"),
										set = timerToggleSet("enableCastbarPlayer"),
									},
									enableCastbarTarget = {
										type = "toggle",
										name = "ui.target_1d6ae787",
										desc = "ui.show_timer_on_the_target_cast_bar_d453d24f",
										order = 2,
										width = "full",
										disabled = function() return not isTimerOn("enableCastbarTimers") end,
										get = timerToggleGet("enableCastbarTarget"),
										set = timerToggleSet("enableCastbarTarget"),
									},
									enableCastbarFocus = {
										type = "toggle",
										name = "ui.focus_1913a1d2",
										desc = "ui.show_timer_on_the_focus_cast_bar_937e6901",
										order = 3,
										width = "full",
										disabled = function() return not isTimerOn("enableCastbarTimers") end,
										get = timerToggleGet("enableCastbarFocus"),
										set = timerToggleSet("enableCastbarFocus"),
									},
								},
							},
						},
					},
					ticksBox = {
						type = "group",
						name = "ui.castbar_tick_marks",
						desc = "ui.vertical_tick_marks_on_channeled_spells_same_ide_1110cd00",
						order = 2,
						inline = true,
						args = {
							enableCastbarTicks = {
								type = "toggle",
								name = "ui.show_castbar_tick_marks",
								desc = "ui.show_ticks_on_player_target_and_focus_channeled__134fb19e",
								order = 1,
								width = "full",
								get = tickToggleGet("enableCastbarTicks"),
								set = tickToggleSet("enableCastbarTicks"),
							},
							tickTargets = {
								type = "group",
								name = "ui.display_on_1d702810",
								order = 2,
								inline = true,
								disabled = function() return not isTimerOn("enableCastbarTicks") end,
								args = {
									enableCastbarTicksPlayer = {
										type = "toggle",
										name = "ui.player_f54f58cf",
										desc = "ui.ticks_on_the_player_cast_bar_f635e56e",
										order = 1,
										width = "full",
										get = tickToggleGet("enableCastbarTicksPlayer"),
										set = tickToggleSet("enableCastbarTicksPlayer"),
									},
									enableCastbarTicksTarget = {
										type = "toggle",
										name = "ui.target_1d6ae787",
										desc = "ui.ticks_on_the_target_cast_bar_bb2f0d31",
										order = 2,
										width = "full",
										get = tickToggleGet("enableCastbarTicksTarget"),
										set = tickToggleSet("enableCastbarTicksTarget"),
									},
									enableCastbarTicksFocus = {
										type = "toggle",
										name = "ui.focus_1913a1d2",
										desc = "ui.ticks_on_the_focus_cast_bar_988f412a",
										order = 3,
										width = "full",
										get = tickToggleGet("enableCastbarTicksFocus"),
										set = tickToggleSet("enableCastbarTicksFocus"),
									},
								},
							},
							castbarTickColor = {
								type = "color",
								name = "ui.tick_color_65da6335",
								desc = "ui.color_of_the_vertical_tick_marks_on_the_channel__4b22d224",
								order = 3,
								hasAlpha = true,
								disabled = function() return not isTimerOn("enableCastbarTicks") end,
								get = function()
									local db = DB()
									local c = db and db.castbarTickColor
									if not c then
										return 1, 1, 1, 0.9
									end
									return c.r or 1, c.g or 1, c.b or 1, c.a or 0.9
								end,
								set = function(_, r, g, b, a)
									local db = DB()
									if not db then return end
									db.castbarTickColor = db.castbarTickColor or {}
									db.castbarTickColor.r = r
									db.castbarTickColor.g = g
									db.castbarTickColor.b = b
									db.castbarTickColor.a = a or 0.8
									if module.ApplyChannelTicks then
										module:ApplyChannelTicks()
									end
								end,
							},
							castbarTickWidth = {
								type = "range",
								name = "ui.thickness_3c149a80",
								desc = "ui.width_of_each_vertical_tick_mark_2725e403",
								order = 4,
								min = 1,
								max = 6,
								step = 1,
								disabled = function() return not isTimerOn("enableCastbarTicks") end,
								get = function()
									local db = DB()
									return db and db.castbarTickWidth or 2
								end,
								set = function(_, val)
									local db = DB()
									if not db then return end
									db.castbarTickWidth = val
									if module.ApplyChannelTicks then
										module:ApplyChannelTicks()
									end
								end,
							},

						},
					},
				},
			},
		},
	}
    local tickBox = options.args.timers.args.ticksBox
    tickBox.suiTwoCol = true
    tickBox.args.enableCastbarTicks.suiFullRow = true
    tickBox.args.resetWidth = {
        type = "execute",
        name = "ui.options_469631cb16",
        order = 5,
        width = "full", suiFullRow = true,
        disabled = tickBox.args.castbarTickWidth.disabled,
        func = function()
            local defaults = SarychUI.defaults and SarychUI.defaults.profile
            defaults = defaults and defaults.modules and defaults.modules.castbar
            tickBox.args.castbarTickWidth.set(nil, defaults and defaults.castbarTickWidth or 2)
            if SarychUI.SyncOpenOptionsValues then
                SarychUI:SyncOpenOptionsValues()
            else
                NotifyOptionsChange()
            end
        end,
    }
    local settings = options.args.settings
    local current = settings.args
    local timers = options.args.timers
    timers.args.ticksBox = nil
    timers.args.playerTimerBox = current.playerTimerBox
    timers.args.playerTimerBox.order = 2

    local appearance = current.appearanceBox
    local icons = {
        type = "group", name = "ui.castbar.player_icon_group", order = 2, inline = true,
        hidden = appearance.hidden,
        args = {
            showPlayerIcon = appearance.args.showPlayerIcon,
            iconCooldownBox = {
                type = "group", name = "", order = 3, inline = true,
                hidden = appearance.args.showPlayerIconCooldown.hidden,
                args = {
                    showPlayerIconCooldown = appearance.args.showPlayerIconCooldown,
                    showPlayerIconTimer = {
                        type = "toggle", name = SarychUI:T("Show Timer"), order = 4, width = "full",
                        disabled = function() return not isTimerOn("showPlayerIconCooldown") end,
                        get = function() return isTimerOn("showPlayerIconTimer") end,
                        set = function(_, value)
                            local db = DB()
                            if not db then return end
                            db.showPlayerIconTimer = value == true
                            module:ApplyPlayerIconCooldown(true)
                            local attack = module.AttackTimers
                            if attack and attack.showTestCast then attack:LayoutGCD() end
                        end,
                    },
                },
            },
        },
    }
    appearance.args.showPlayerIcon = nil
    appearance.args.showPlayerIconCooldown = nil
    appearance.name = "ui.scale_e037e967"
    tickBox.order = 1

    local latencyBox = {
        type = "group", name = "ui.castbar.latency_title", order = 3, inline = true,
        args = {
            enableCastbarLatency = {
                type = "toggle", name = "ui.castbar.latency_enable", order = 1, width = "full",
                desc = "ui.castbar.latency_desc",
                get = function()
                    local value = GetTimerSetting("enableCastbarLatency", false)
                    return value == true or value == 1
                end,
                set = function(_, value)
                    local db = DB()
                    if not db then return end
                    db.enableCastbarLatency = value and true or false
                    module:ApplyLatency()
                    NotifyOptionsChange()
                end,
            },
            textBox = {
                type = "group", name = "", order = 2, inline = true,
                hidden = function()
                    local value = GetTimerSetting("enableCastbarLatency", false)
                    return value ~= true and value ~= 1
                end,
                args = {
                    castbarLatencyTextPosition = {
                        type = "select", name = "ui.castbar.latency_text_position", order = 2, width = "full",
                        values = function() return {
                            __order = { "above", "below" },
                            above = SarychUI:T("ui.castbar.latency_above"),
                            below = SarychUI:T("ui.castbar.latency_below"),
                        } end,
                        get = function() return GetTimerSetting("castbarLatencyTextPosition", "above") end,
                        set = function(_, value)
                            local db = DB()
                            if not db then return end
                            db.castbarLatencyTextPosition = value
                            module:ApplyLatency()
                        end,
                    },
                    castbarLatencyTextAlpha = {
                        type = "range", name = "ui.castbar.latency_text_alpha", order = 3, width = "full",
                        min = 0, max = 1, step = 0.05,
                        get = function() return GetTimerSetting("castbarLatencyTextAlpha", 0.7) end,
                        set = function(_, value)
                            local db = DB()
                            if not db then return end
                            db.castbarLatencyTextAlpha = value
                            module:ApplyLatency()
                        end,
                    },
                },
            },
        },
    }

    local function Page(title, order, enabled, args, hidden)
        enabled.name, enabled.order = "ui.enable_a54eaf37", 0
        local set = enabled.set
        enabled.set = function(info, value)
            set(info, value)
            NotifyOptionsChange()
        end
        args.enabled = enabled
        return {
            type = "group", name = title, order = order, hidden = hidden,
            disabled = settings.disabled,
            suiLiveBodyDisabled = true, suiBodyDisabled = function() return not enabled.get() end,
            args = args,
        }
    end
    local positionEnabled = {
        type = "toggle",
        get = function() return isTimerOn("layoutEnabled") end,
        set = function(_, value)
            local db = DB(); if not db then return end
            db.layoutEnabled = value == true
            if value then db[GetBarStyle() .. "CastbarPositionEnabled"] = true end
            module:ApplyDragonflightCastbarOffset()
            ApplyScale()
        end,
    }
    local tickEnabled = tickBox.args.enableCastbarTicks
    tickBox.args.enableCastbarTicks = nil
    tickBox.name = ""
    local latencyEnabled = latencyBox.args.enableCastbarLatency
    latencyBox.args.enableCastbarLatency = nil
    -- Keep the disabled controls visible, just as in other two-pane modules.
    latencyBox.args.textBox.hidden = nil
    local timerBox = timers.args.castbarBox
    local timerEnabled = timerBox.args.enableCastbarTimers
    timerBox.args.enableCastbarTimers, timerBox.args.preview = nil, nil
    timerBox.name = ""
    local iconEnabled = icons.args.showPlayerIcon
    icons.args.showPlayerIcon = nil
    icons.args.iconCooldownBox.hidden = nil
    icons.args.iconCooldownBox.args.showPlayerIconCooldown.hidden = nil
    local general = options.args.general.args
    general.typeRow.order = 3
    general.typeRow.name = ""
    general.typeRow.args.select.name = ""
    local function CastDisabled()
        local db = DB()
        return not db or not db.enabled or db.castbarsEnabled == false
    end
    options.suiBodyDisabled = CastDisabled
    general.typeRow.disabled = CastDisabled
    general.typeRow.args.select.disabled = CastDisabled
    general.modeHint.order = 4
    options.childGroups = "tree"
    options.suiTwoPane, options.suiTitleAccent = true, true
    options.suiListSort, options.suiShowEnabledState = "order", true
    local positionArgs = current[GetBarStyle() .. "CastbarBox"].args
    positionArgs.scale = appearance.args.scale
    positionArgs.scale.order = 5
    positionArgs.scale.hidden = function() return not IsDragonflightStyle() or not positionEnabled.get() end
    options.args = {
        enabled = general.enabled,
        title = {
            type = "header", name = "ui.cast_bars_3981d22b", order = -1, suiTitleAccent = true,
            suiHeaderAction = {
                type = "toggle", name = "ui.enable_a54eaf37", disabled = settings.disabled,
                get = function() return isTimerOn("castbarsEnabled") end,
                set = function(_, value)
                    local db = DB()
                    if not db then return end
                    db.castbarsEnabled = value == true
                    module:RefreshConfig()
                    NotifyOptionsChange()
                    if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
                end,
            },
        },
        heading = { type = "header", name = "ui.action_bars.appearance_type", order = 2, suiTitleAccent = true },
        typeRow = general.typeRow,
        modeHint = general.modeHint,
        position = Page(IsDragonflightStyle() and "ui.positions_and_scale_14cee8fd" or "ui.castbar.position", 10, positionEnabled, {
            controls = { type = "group", name = "", inline = true, suiTwoCol = true, order = 1,
                hidden = function() return not positionEnabled.get() end, args = positionArgs },
        }),
        ticks = Page("ui.castbar_tick_marks", 20, tickEnabled, {
            conditions = {
                type = "group", name = "ui.castbar.display_conditions", order = 1,
                args = { tickTargets = tickBox.args.tickTargets },
            },
            appearance = {
                type = "group", name = "ui.appearance_c407960b", order = 2, suiTwoCol = true,
                args = { castbarTickColor = tickBox.args.castbarTickColor,
                    castbarTickWidth = tickBox.args.castbarTickWidth, resetWidth = tickBox.args.resetWidth },
            },
        }),
        latency = Page(latencyBox.name, 30, latencyEnabled, latencyBox.args.textBox.args),
        timers = Page("ui.timers_on_cast_bars_05596314", 40, timerEnabled, {
            castbarTargets = timerBox.args.castbarTargets,
            playerTimerBox = timers.args.playerTimerBox,
        }),
        icons = Page(icons.name, 50, iconEnabled, icons.args, icons.hidden),
    }
    for _, key in ipairs({ "position", "ticks", "latency", "timers", "icons" }) do
        options.args[key].disabled = CastDisabled
    end
    options.args.ticks.childGroups = "tab"
    -- Sliders and colour pickers refresh the same sample without rebuilding it.
    local function BindPreview(option)
        for _, key in ipairs({ "set", "func" }) do
            local callback = option[key]
            if type(callback) == "function" then
                option[key] = function(...)
                    callback(...)
                    if SarychUI.CastbarTimerPreview then SarychUI.CastbarTimerPreview:RefreshAll() end
                end
            end
        end
        for _, child in pairs(option.args or {}) do BindPreview(child) end
    end
    BindPreview(options)
	return options
end
