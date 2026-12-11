-- Native nameplate layout settings. The client CVars remain the only store.
local module = SarychUI and SarychUI.modules and SarychUI.modules.health_indicators
if not module then return end

local prefix = "ui.nameplates.flexible."
local DRAGON = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
local function Heading(key)
	return function() return DRAGON .. SarychUI:T(prefix .. key) end
end
local stackingModes = {
	__order = {0, 1, 2, 3, -1, -2, -3},
	[0] = prefix .. "overlap", [1] = prefix .. "stack_all",
	[2] = prefix .. "stack_enemies", [3] = prefix .. "stack_friends",
	[-1] = prefix .. "smart_all", [-2] = prefix .. "smart_enemies", [-3] = prefix .. "smart_friends",
}
local mouseModes = {
	__order = {0, 1, 2, 3, 4, 5, 6, 7, 8},
	[0] = prefix .. "mouse_default", [1] = prefix .. "mouse_enemy_through",
	[2] = prefix .. "mouse_enemy_through_raise", [3] = prefix .. "mouse_enemy_through_combat",
	[4] = prefix .. "mouse_friendly_through", [5] = prefix .. "mouse_friendly_through_raise",
	[6] = prefix .. "mouse_friendly_through_combat", [7] = prefix .. "mouse_raise",
	[8] = prefix .. "mouse_raise_combat",
}
local clampModes = {
	__order = {0, 1, 2, 3, 4},
	[0] = prefix .. "disabled", [1] = prefix .. "clamp_all", [2] = prefix .. "clamp_bosses",
	[3] = prefix .. "clamp_all_edges", [4] = prefix .. "clamp_bosses_edges",
}
local anchorModes = {__order = {0, 1, 2}, [0] = prefix .. "top", [1] = prefix .. "center", [2] = prefix .. "bottom"}
local occlusionModes = {__order = {0, 1}, [0] = prefix .. "always", [1] = prefix .. "out_of_combat"}

-- Range/mode definitions follow AwesomeCVar's Nameplates page. Defaults below
-- only keep unavailable controls readable; reset always asks the actual client.
local pages = {
	{key = "placement", enabled = "sarychLayoutActive", controls = {
		{name = "sarychViewRadius", label = "distance", min = 40, max = 100, step = 1, fallback = 40},
		{name = "sarychAnchorLift", label = "placement_offset", min = -1, max = 2, step = 0.01, fallback = 0},
	}},
	{key = "stacking", enabled = "sarychOverlapActive", controls = {
		{name = "sarychOverlapPolicy", label = "stacking_mode", values = stackingModes, fallback = 0},
		{name = "sarychHorizontalGap", label = "spacing_x", min = 0.1, max = 1, step = 0.01, fallback = 0.7},
		{name = "sarychVerticalGap", label = "spacing_y", min = 0.1, max = 1.5, step = 0.01, fallback = 1},
		{name = "sarychLiftLimit", label = "raise_distance", min = 1, max = 20, step = 0.25, fallback = 8},
		{name = "sarychReturnThreshold", label = "pull_distance", min = 0, max = 0.75, step = 0.01, fallback = 0.25},
		{name = "sarychOverlapMemory", label = "hysteresis", min = 0.25, max = 30, step = 0.05, fallback = 1},
	}},
	{key = "movement", enabled = "sarychMotionActive", controls = {
		{name = "sarychAscentRate", label = "raise_speed", min = 1, max = 250, step = 1, fallback = 100},
		{name = "sarychDescentRate", label = "lower_speed", min = 1, max = 250, step = 1, fallback = 100},
		{name = "sarychReturnRate", label = "pull_speed", min = 1, max = 250, step = 1, fallback = 50},
		{name = "sarychMotionDamping", label = "inertia", min = 0, max = 20, step = 0.1, fallback = 1},
	}},
	{key = "visibility", enabled = "sarychFadingActive", controls = {
		{name = "sarychObstructionPolicy", label = "occlusion_mode", values = occlusionModes, fallback = 0},
		{name = "sarychObstructedOpacity", label = "occlusion_alpha", min = -1, max = 1, step = 0.01, fallback = 1},
		{name = "sarychPeripheralOpacity", label = "non_target_alpha", min = 0, max = 1, step = 0.01, fallback = 0.5},
		{name = "sarychFadeRate", label = "alpha_speed", min = 0.01, max = 1, step = 0.01, fallback = 1},
	}},
	{key = "clamping", enabled = "sarychViewportActive", controls = {
		{name = "sarychViewportPolicy", label = "clamp_mode", values = clampModes, fallback = 0},
		{name = "sarychTopInset", label = "clamp_vertical", min = 0, max = 0.15, step = 0.01, fallback = 0.1},
		{name = "sarychSideInset", label = "clamp_horizontal", min = 0, max = 0.15, step = 0.01, fallback = 0.01},
	}},
	{key = "mouse", enabled = "sarychPointerActive", controls = {
		{name = "sarychPointerPolicy", label = "mouse_mode", values = mouseModes, fallback = 0},
		{name = "sarychClickOrigin", label = "hitbox_anchor", values = anchorModes, fallback = 1},
		{name = "sarychHostileClickHeight", label = "enemy_height", min = 0, max = 1, step = 0.01, fallback = 1},
		{name = "sarychHostileClickWidth", label = "enemy_width", min = 0, max = 1, step = 0.01, fallback = 1},
		{name = "sarychFriendlyClickHeight", label = "friendly_height", min = 0, max = 1, step = 0.01, fallback = 1},
		{name = "sarychFriendlyClickWidth", label = "friendly_width", min = 0, max = 1, step = 0.01, fallback = 1},
	}},
}

local function VisualAPI()
	return SarychUI.NativeAPI and SarychUI.NativeAPI.Visuals
end

local function HasExtensions()
	local api = VisualAPI()
	return api and api:HasExtensions() or false
end

local function ModeUnavailable()
	local compat = SarychUI.Compatibility
	return not (HasExtensions() and compat and compat.IsAwesomeWotlkEnabled
		and compat:IsAwesomeWotlkEnabled())
end

local function Available(name)
	local api = VisualAPI()
	return HasExtensions() and api:IsCVarAvailable(name) or false
end

local function Control(definition, order, IsEnabled)
	local name = definition.name
	return {
		type = definition.values and "select" or "range", name = prefix .. definition.label,
		order = order, width = "full", values = definition.values,
		min = definition.min, max = definition.max, step = definition.step,
		suiFadeDisabledRow = true,
		disabled = function() return not IsEnabled() or not Available(name) end,
		get = function()
			if not Available(name) then return definition.fallback end
			return VisualAPI():ReadCVarNumber(name, definition.fallback)
		end,
		set = function(_, value)
			if not IsEnabled() or not Available(name) then return end
			value = tonumber(value)
			if not value or value ~= value or value == math.huge or value == -math.huge then return end
			if definition.values then
				if not definition.values[value] then return end
			else
				value = math.max(definition.min, math.min(definition.max, value))
			end
			VisualAPI():WriteCVar(name, value)
		end,
	}
end

local function Page(definition, order)
	local function IsEnabled()
		if ModeUnavailable() then return false end
		-- The exclusive contract requires the section switch as well as its controls.
		if not Available(definition.enabled) then return false end
		return VisualAPI():ReadCVarNumber(definition.enabled, 1) ~= 0
	end
	local page = {
		type = "group", name = Heading(definition.key), order = order,
		suiDetailTitleHighlight = true, suiClientModeNote = true, suiMuted = ModeUnavailable,
		suiTitleAccent = true, suiLiveBodyDisabled = true,
		suiBodyDisabled = function() return not IsEnabled() end, args = {},
	}
	page.args.enabled = {
		type = "toggle", name = "ui.enable_a54eaf37", order = 0,
		disabled = function() return ModeUnavailable() or not Available(definition.enabled) end,
		get = IsEnabled,
		set = function(_, value)
			if ModeUnavailable() or not Available(definition.enabled) then return end
			VisualAPI():WriteCVar(definition.enabled, value and 1 or 0)
			if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
		end,
	}
	local function HasAvailable()
		for _, control in ipairs(definition.controls) do
			if Available(control.name) then return true end
		end
		return false
	end
	page.suiTabBarExtra = {
		type = "execute", name = "ui.common.reset",
		suiButtonStyle = {fitTextWidth = true, paddingX = 8, compact = true},
		disabled = function() return not IsEnabled() or not HasAvailable() end,
		func = function()
			if not IsEnabled() or not HasAvailable() or not SarychUI.ShowReloadPopup then return end
			local api, owner, backend = VisualAPI(), SarychUI.NativeAPI, _G.Sarych
			local message = string.format(SarychUI:T(prefix .. "reset_confirm"), SarychUI:T(prefix .. definition.key))
			SarychUI:ShowReloadPopup(message, nil, function()
				-- The mode or native backend can change while confirmation is open.
				if not IsEnabled() or VisualAPI() ~= api or SarychUI.NativeAPI ~= owner or _G.Sarych ~= backend then return end
				for _, control in ipairs(definition.controls) do
					if Available(control.name) then
						local value = api:ReadCVarDefaultNumber(control.name)
						if value ~= nil then api:WriteCVar(control.name, value) end
					end
				end
				if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
			end)
		end,
	}
	local split = definition.key == "stacking" or definition.key == "visibility" or definition.key == "clamping"
	local defaultExpanded = definition.key == "movement" or definition.key == "mouse"
	local function DeepExpanded()
		local state = module._nameplateDeepSettingsExpanded
		local value = state and state[definition.key]
		if value == nil then return defaultExpanded end
		return value == true
	end
	for index, control in ipairs(definition.controls) do
		local option = Control(control, index * 2, IsEnabled)
		if definition.key == "placement" or (split and index == 1) then
			page.args[control.name .. "Heading"] = {
				type = "header", name = option.name, order = index * 2 - 1, suiTitleAccent = true,
			}
			option.name = ""
			-- Headers are siblings of the bordered controls, never inside their panel.
			page.args[control.name .. "Box"] = {
				type = "group", name = "", inline = true, order = index * 2,
				args = {[control.name] = option},
			}
		else
			if not page.args.deepSettingsBox then
				page.args.deepSettingsBox = {
					type = "group", name = "", inline = true, order = split and 4 or 2,
					hidden = function() return not DeepExpanded() end,
					args = {},
				}
			end
			page.args.deepSettingsBox.args[control.name] = option
		end
	end
	if page.args.deepSettingsBox then
		page.args.deepSettingsHeading = {
			type = "header", name = prefix .. "deep_settings", order = split and 3 or 1, suiTitleAccent = true,
			suiHeaderAction = {
				type = "toggle", name = "ui.enable_a54eaf37",
				disabled = function() return not IsEnabled() end,
				get = DeepExpanded,
				set = function(_, value)
					if not IsEnabled() then return end
					-- UI visibility only, independent for each page; native CVars stay intact.
					module._nameplateDeepSettingsExpanded = module._nameplateDeepSettingsExpanded or {}
					module._nameplateDeepSettingsExpanded[definition.key] = value and true or false
					local core = SarychUI.OptionsCore
					if core and core.ScheduleSmartRefresh then core:ScheduleSmartRefresh(true) end
				end,
			},
		}
	end
	return page
end

function module:GetFlexibleNameplateOptions()
	local options = {
		type = "group", name = Heading("title"), order = 2,
		childGroups = "tree", suiTwoPane = true, suiListSort = "order", suiShowEnabledState = true,
		suiMuted = ModeUnavailable, args = {},
	}
	local names = {}
	for index, definition in ipairs(pages) do
		options.args[definition.key] = Page(definition, index)
		names[#names + 1] = definition.enabled
		for _, control in ipairs(definition.controls) do names[#names + 1] = control.name end
	end
	if VisualAPI() then VisualAPI():WatchCVars(names) end
	return options
end
