local SUI = SarychUI
local style = SUI.extensions.interface_style

local function RefreshDisabledBody()
	if SUI.OptionsCore and SUI.OptionsCore.ScheduleSmartRefresh then
		SUI.OptionsCore:ScheduleSmartRefresh(true)
	end
end

local function ReloadAfterChange(revert)
	SUI:NotifySarychUIOptionsChange()
	RefreshDisabledBody()
	if SUI.ShowReloadPopup then
		SUI:ShowReloadPopup(SarychUI:T("ui.options_842b8d48e3"), function()
			revert()
			SUI:NotifySarychUIOptionsChange()
			RefreshDisabledBody()
		end)
	end
end

local function RefreshStylePreviews()
	if SUI.ActionBarTextPreview then SUI.ActionBarTextPreview:RefreshAll() end
	if SUI.ActionBarAppearancePreview then SUI.ActionBarAppearancePreview:RefreshAll() end
	if SUI.ActionBarColorPreview then SUI.ActionBarColorPreview:RefreshAll() end
	if SUI.ActionBarTransparencyPreview then SUI.ActionBarTransparencyPreview:RefreshAll() end
	if SUI.AurasPreview then SUI.AurasPreview:RefreshAll() end
end

function style:GetOptions()
	local menu = SUI.modules and SUI.modules.mainmenubar
	local function HideDarkSettings() return style:GetAppearance() ~= "dark" end
	local function HideNameplateBorderColor()
		local mode = SUI.GetNameplateMode and SUI:GetNameplateMode() or "classic"
		return HideDarkSettings() or mode ~= "classic"
	end
	local options = {
		type = "group",
		name = "ui.text_afb43adf",
		suiBodyDisabled = function()
			local db = style:GetDB()
			return not (db and db.enabled)
		end,
		args = {
			borderBox = menu and menu.GetButtonBorderOptions and menu:GetButtonBorderOptions(4, function()
				local db = style:GetDB()
				return not (db and db.enabled)
			end),
			enabled = {
				type = "toggle", name = "ui.enable_a54eaf37", order = 1,
				get = function()
					local db = style:GetDB()
					return db and db.enabled == true or false
				end,
				set = function(_, value)
					local db = style:GetDB()
					if not db or db.enabled == (value == true) then return end
					local previous = db.enabled
					db.enabled = value == true
					if style:GetAppearance() == "dark" then
						ReloadAfterChange(function() db.enabled = previous end)
					else
						style:Apply()
						SUI:NotifySarychUIOptionsChange()
						RefreshDisabledBody()
					end
				end,
			},
			appearanceType = {
				type = "group", name = "ui.action_bars.appearance_type", order = 2, inline = true,
				args = {
					style = {
						type = "select", name = "ui.action_bars.appearance_type", order = 1, width = "full",
						values = function() return {
							blizzard = "|cffffd700" .. SUI:T("ui.action_bars.blizzard_interface") .. "|r",
							dark = SUI:T("ui.interface_style.dark"),
						} end,
						get = function() return style:GetAppearance() end,
						set = function(_, value)
							local db = style:GetDB()
							if not db or style:GetAppearance() == value then return end
							local previous = db.appearance
							db.appearance = value
							ReloadAfterChange(function() db.appearance = previous end)
						end,
					},
				},
			},
			appearance = {
				type = "group", name = "", order = 3, inline = true,
				hidden = HideDarkSettings,
				args = {
					styleColor = {
						type = "color", name = "ui.texture_color_26df450e", order = 1,
						hasAlpha = true,
						disabled = function()
							local db = style:GetDB()
							return not (db and db.enabled)
						end,
						get = function() return style.GetColor() end,
						set = function(_, r, g, b, a)
							local db = style:GetDB()
							if not db then return end
							db.styleColor = { r = r, g = g, b = b, a = a or 1 }
							style:RefreshColor()
							RefreshStylePreviews()
							SUI:NotifySarychUIOptionsChange()
						end,
					},
					nameplateBorderColor = {
						type = "color", name = "ui.interface_style.nameplate_border_color", order = 2,
						hidden = HideNameplateBorderColor,
						hasAlpha = true,
						disabled = function()
							local db = style:GetDB()
							return not (db and db.enabled)
						end,
						get = function() return style.GetNameplateBorderColor() end,
						set = function(_, r, g, b, a)
							local db = style:GetDB()
							if not db or HideNameplateBorderColor() then return end
							db.nameplateBorderColor = { r = r, g = g, b = b, a = a or 1 }
							style:RefreshNameplateBorders()
							SUI:NotifySarychUIOptionsChange()
						end,
					},
					nameplateAuraBorders = {
						type = "toggle", name = "ui.interface_style.nameplate_aura_borders", order = 3, width = "full",
						disabled = function()
							local db = style:GetDB()
							return not (db and db.enabled)
						end,
						get = function()
							local db = style:GetDB()
							return db and db.nameplateAuraBorders == true or false
						end,
						set = function(_, value)
							local db = style:GetDB()
							if not db then return end
							db.nameplateAuraBorders = value == true
							style:RefreshPlateAuraBorders()
							SUI:NotifySarychUIOptionsChange()
						end,
					},
				},
			},
			icons = {
				type = "group", name = "ui.icons_f52d3f2f", order = 3.5, inline = true,
				hidden = HideDarkSettings,
				args = {
					debuffOriginalColor = {
						type = "toggle", name = "ui.text_5ce3cbc6", order = 2,
						disabled = function()
							local db = style:GetDB()
							return not (db and db.enabled)
						end,
						get = function() return style:GetDebuffOriginalColor() end,
						set = function(_, value)
							local db = style:GetDB()
							if not db then return end
							db.debuffOriginalColor = value == true
							if style.RefreshAuras then style:RefreshAuras() end
							RefreshStylePreviews()
							SUI:NotifySarychUIOptionsChange()
						end,
					},
				},
			},
		},
	}
	if options.args.borderBox then
		local wasHidden = options.args.borderBox.hidden
		options.args.borderBox.hidden = function()
			return HideDarkSettings() or (wasHidden and wasHidden())
		end
	end
	local function MediaGroup(name, order, enabledKey, valueKey, default, values, selectionName)
		local function Unavailable() return not style:IsNativeMediaEnabled() end
		local function IsOff()
			local db = style:GetDB()
			return Unavailable() or not (db and db.enabled and db[enabledKey] == true)
		end
		local function Changed(key, value)
			if Unavailable() then return end
			local db = style:GetDB()
			if not db then return end
			local previous = db[key]
			db[key] = value
			if not style:ApplySystemMedia() then db[key] = previous end
			SUI:NotifySarychUIOptionsChange()
		end
		local dragon = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
		local function Heading() return dragon .. SUI:T(name) end
		local page = {
			type = "group", name = Heading, order = 1,
			suiDetailTitleHighlight = true, suiClientModeNote = true, suiTitleAccent = true,
			suiLiveBodyDisabled = true, suiMuted = Unavailable, suiBodyDisabled = IsOff,
			args = {
				enabled = {
					type = "toggle", name = "ui.enable_a54eaf37", order = 1, width = "full",
					disabled = Unavailable,
					get = function() return style:GetDB()[enabledKey] == true end,
					set = function(_, value) Changed(enabledKey, value == true) end,
				},
				selection = {
					type = "select", name = selectionName or "ui.font_23997845",
                    order = 2, width = "full", values = values,
					disabled = IsOff,
					get = function()
						if valueKey == "systemFont" then return style:GetNativeFontSelection() end
						return style:GetDB()[valueKey] or default
					end,
					set = function(_, value) Changed(valueKey, value) end,
				},
			},
		}
		page.suiTabBarExtra = {
			type = "execute", name = "ui.common.reset",
			suiButtonStyle = {fitTextWidth = true, paddingX = 8, compact = true}, disabled = IsOff,
			func = function()
				if IsOff() or not SUI.ShowReloadPopup then return end
				local db, backend = style:GetDB(), _G.SarychNativeStyle
				local message = string.format(SUI:T("ui.nameplates.flexible.reset_confirm"), SUI:T(name))
				SUI:ShowReloadPopup(message, nil, function()
					if IsOff() or style:GetDB() ~= db or _G.SarychNativeStyle ~= backend then return end
					local defaults = SUI.defaults and SUI.defaults.profile and SUI.defaults.profile.modules
					defaults = defaults and defaults.interface_style
					Changed(valueKey, defaults and defaults[valueKey] or default)
				end)
			end,
		}
		return {type = "group", name = Heading, order = order,
			suiTwoPane = true, suiSingleDetail = true, suiFitDetailHeight = true,
			suiMuted = Unavailable, args = {settings = page}}
	end
	options.args.systemFont = MediaGroup("ui.interface_style.system_font", 6,
		"systemFontEnabled", "systemFont", "Expressway", function()
			return style:GetNativeFontValues()
		end)
	options.args.barTextures = MediaGroup("ui.interface_style.bar_textures", 7,
		"barTexturesEnabled", "barTexture", "smooth", function() return {
			blizzard = "|cffffd700" .. SUI:T("ui.action_bars.blizzard_interface") .. "|r",
			smooth = SUI:T("ui.interface_style.smooth"),
		} end, "ui.text_0d7f9c9f")
	return options
end
