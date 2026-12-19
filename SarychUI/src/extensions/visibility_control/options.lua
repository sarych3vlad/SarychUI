local SUI = SarychUI
local extension = SUI.extensions.visibility_control

local function ModuleDB(key)
	local modules = SUI.db and SUI.db.profile and SUI.db.profile.modules
	return modules and modules[key]
end

local function VisibilityDB(moduleKey, field)
	local db = ModuleDB(moduleKey)
	if not db then return end
	if type(db[field]) ~= "table" then
		local defaults = SUI.defaults.profile.modules[moduleKey][field]
		db[field] = defaults and CopyTable(defaults) or {}
	end
	return db[field]
end

local function ModuleInactive(key)
	local db = ModuleDB(key)
	return not db or (db.enabled ~= true and db.enabled ~= 1)
end

local function ModuleDisabled(key)
	return not extension:IsEnabled() or ModuleInactive(key)
end

local function AuraBlacklistDisabled()
    local auras, groups = ModuleDB("auras"), ModuleDB("group_frames")
    local activeAuras = not ModuleInactive("auras") and auras and (auras.playerAuraBlacklistEnabled or auras.frameAuraBlacklistEnabled)
    local activeGroups = not ModuleInactive("group_frames") and groups and groups.auraBlacklistEnabled
    return not (activeAuras or activeGroups)
end

local function FrameAurasDisabled()
	local auras = SUI.modules and SUI.modules.auras
	return ModuleInactive("auras") or not (auras and auras:HasFrameAuraSelection())
end

-- Prerequisite hints depend on the source, not on the extension master.
local auraUnavailable = {
	blacklistVisibility = AuraBlacklistDisabled,
	frameAuraVisibility = FrameAurasDisabled,
}

local function ControlDisabled(moduleKey, field)
	local unavailable = auraUnavailable[field]
	if unavailable then return not extension:IsEnabled() or unavailable() end
	return ModuleDisabled(moduleKey)
end

local function Apply(moduleKey, method)
	local module = SUI.modules and SUI.modules[moduleKey]
	if module and module[method] then module[method](module) end
end

local function IsOn(v)
	return v == true or v == 1
end

local function EnabledOption(moduleKey, field, method, description)
	return {
		type = "toggle", name = "ui.enable_a54eaf37",
		desc = description, order = 1, width = "full",
		disabled = function() return ControlDisabled(moduleKey, field) end,
		get = function()
			local db = VisibilityDB(moduleKey, field)
			return db and IsOn(db.enabled)
		end,
		set = function(_, value)
			local db = VisibilityDB(moduleKey, field)
			if not db then return end
			db.enabled = value and 1 or 0
			Apply(moduleKey, method)
		end,
	}
end

local function KeyOption(moduleKey, field, method, label, description)
	return {
		type = "keybinding", name = label, desc = description,
		order = 2, width = "full",
		disabled = function() return ControlDisabled(moduleKey, field) end,
		get = function()
			local db = VisibilityDB(moduleKey, field)
			return db and db.key
		end,
		set = function(_, value)
			local db = VisibilityDB(moduleKey, field)
			if not db then return end
			db.key = value
			Apply(moduleKey, method)
		end,
	}
end

local function Choice(moduleKey, field, method, key, label, order)
	return {
		type = "toggle", name = label, order = order,
		disabled = function() return ControlDisabled(moduleKey, field) end,
		get = function()
			local db = VisibilityDB(moduleKey, field)
			return db and IsOn(db[key])
		end,
		set = function(_, value)
			local db = VisibilityDB(moduleKey, field)
			if not db then return end
			db[key] = value and 1 or 0
			Apply(moduleKey, method)
		end,
	}
end

-- Each aura source has its own master and binding. Either can use the
-- same key as another controller through the shared dispatcher.
local function AuraSection(title, order, field, method, toggleDesc, keyDesc, hint)
	local enabled = EnabledOption("auras", field, method, toggleDesc)
	local binding = KeyOption("auras", field, method, "ui.visibility.blacklist_key", keyDesc)
	local function inactive() return enabled.disabled() or not enabled.get() end
	binding.disabled = inactive
	return {
		type = "group", name = title, order = order, inline = true,
		suiHeaderToggleKey = "enabled", suiBodyDisabled = inactive,
		args = {
			enabled = enabled, key = binding,
			hint = {
				type = "description", name = hint, order = 3, width = "full",
				hidden = function() return not auraUnavailable[field]() end,
			},
		},
	}
end

-- Reuse the live options instead of saving a second set of visibility flags.
-- Dota also marks chat shortcuts and announcements. Only these toggles
-- participate in the hold-to-show service.
local visibilityKeys = {
	frame = {show_on_alt=true, show_percentages_on_alt=true, pvp_timer_on_alt=true},
	mainmenubar = {showOnAlt=true, show_on_alt=true, show_page_numbers_on_alt=true,
		show_experience_bar_on_alt=true, show_reputation_bar_on_alt=true,
		show_side_panels_on_alt=true, enableAltFPS=true},
	chat = {altEnabled=true, emotionPickerOnAlt=true, chatBarOnAlt=true, altDefault=true},
	floating_text = {errorShowOriginalOnAlt=true},
	tooltip_control = {showOnAlt=true, tooltipCursorAltOnly=true},
}

local function AltModPage()
	local function enabled()
		local db = extension:GetDB()
		return db and db.altModEnabled ~= false and db.altModEnabled ~= 0
	end
	local function inactive() return not extension:IsEnabled() or not enabled() end
	local function locked() return not extension:IsEnabled() or InCombatLockdown() end
	return {
		type = "group", order = 0, name = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t Alt Mod",
		suiTitleAccent = true, suiLiveBodyDisabled = true, suiBodyDisabled = inactive,
		args = {
			enabled = {
				type = "toggle", name = "ui.enable_a54eaf37", order = 0,
				get = enabled, disabled = locked,
				set = function(_, value)
					extension:GetDB().altModEnabled = value
					SUI.AltMode:ApplySettings()
				end,
			},
			binding = {type="group", inline=true, name="", order=1, args={
				key = {
					type="keybinding", name="ui.visibility.alt_key", order=1, width="full",
					_singleKey=true, disabled=function() return inactive() or InCombatLockdown() end,
					get=function() return SUI.AltMode:KeyLabel(extension:GetDB().altModKey) end,
					set=function(_, key)
						local db = extension:GetDB()
						db.altModKey = SUI.AltMode:NormalizeKey(key)
						SUI.AltMode:ApplySettings()
					end,
				},
				note = {type="description", name="ui.visibility.alt_help", order=2,
					width="full", suiInformationNote=true},
			}},
		},
	}
end

local function Evaluate(value, info)
	if type(value) == "function" then return value(info) end
	return value
end

local function SourceState(source, hidden)
	while source do
		local opt, info = source.opt, source.info
		if hidden and Evaluate(opt.hidden, info) then return true end
		if not hidden and Evaluate(opt.disabled, info) then return true end
		if opt.suiBodyDisabled and (not hidden or Evaluate(opt.suiHideBodyWhenDisabled, info))
			and opt.suiBodyDisabled() then return true end
		source = source.parent
	end
	return false
end

local function Mirror(owner, key, source, order)
	local opt, info = source.opt, source.info
	local function label()
		local context
		if owner == "mainmenubar" and key == "show_on_alt" then context = "ui.hotkeys_13b0a5cc"
		elseif key == "show_page_numbers_on_alt" then context = "ui.action_bars.page_numbers"
		elseif key == "tooltipCursorAltOnly" then context = "ui.show_tooltip_at_cursor_ac465dc3"
		elseif owner == "mainmenubar" and key ~= "enableAltFPS" then
			-- The same label is reused on every bar. Include its actual panel name.
			local node = source.parent
			while node and node.parent and not node.parent.opt.suiTwoPane do node = node.parent end
			if node then context = Evaluate(node.opt.name, node.info) end
		elseif owner == "tooltip_control" then
			local node = source.parent
			while node and not context do
				local title = Evaluate(node.opt.name, node.info)
				if title and title ~= "" then context = title end
				node = node.parent
			end
		elseif key == "show_on_alt" then context = "ui.visibility.alt_text"
		elseif key == "chatBarOnAlt" then context = "ui.visibility.alt_chat"
		end
		if context and context ~= "" then
			return SUI:T(context) .. "  " .. SUI:GetModifierHintText()
		end
		return SUI:T(Evaluate(opt.name, info))
	end
	return {
		type="toggle", name=label, order=order, width="full", suiHelpIcon=opt.suiHelpIcon,
		_liveName=true, desc=function() return Evaluate(opt.desc, info) end,
		get=function() return opt.get(info) end,
		set=function(_, value) opt.set(info, value) end,
		hidden=function() return SourceState(source, true) end,
		disabled=function() return SourceState(source, false) end,
	}
end

local function Section(title, order, rows)
	if not next(rows) then return end
	return {
		type="group", inline=true, name=title, order=order, args=rows,
		hidden=function()
			for _, row in pairs(rows) do if not row.hidden() then return false end end
			return true
		end,
	}
end

local function SourceSections(owner, root, order)
	if not root then return end
	local keys, rows, positions, count = visibilityKeys[owner], {}, {}, 0
	local function visit(opt, key, parent)
		local group = opt.type == "group"
		if not group and not (opt.type == "toggle" and keys[key] and opt.suiHelpIcon
			and opt.suiHelpIcon == SUI.DOTA_ALT_HELP_ICON) then return end
		local info = parent and {unpack(parent.info)} or
			(owner == "tooltip_control" and {"extensions", "registered"} or {"modules"})
		info[#info+1] = key
		info.option, info.options, info.arg, info.type = opt, opt, opt.arg, opt.type
		info.handler = opt.handler or (parent and parent.info.handler)
		local source = {opt=opt, info=info, parent=parent}
		if not group then
			count = count + 1
			local row = Mirror(owner, key, source, count)
			if owner == "chat" and key == "altEnabled" then
				-- Keep the original data-bar callbacks and all parent conditions.
				row.name, row.order = parent.opt.name, parent.opt.order
				row._liveName = nil
				positions[parent.info[#parent.info]] = row
			else
				rows[table.concat(info, "_")] = row
			end
			return
		end
		local children = {}
		for id, child in pairs(opt.args or {}) do
			if child.type == "group" or keys[id] then children[#children+1] = id end
		end
		table.sort(children, function(a,b)
			local x, y = tonumber(opt.args[a].order) or 100, tonumber(opt.args[b].order) or 100
			if x == y then return tostring(a)<tostring(b) end
			return x < y
		end)
		for _, id in ipairs(children) do visit(opt.args[id], id, source) end
	end
	visit(root, owner)
	return Section(root.name, order, rows), Section("ui.chat.data_bar", order + 0.5, positions)
end

-- Called after all extension providers and on structural module changes only.
function extension:PopulateAltMod(page, modules, extensions, changed)
	for order, owner in ipairs({"frame", "mainmenubar", "chat", "floating_text", "tooltip_control"}) do
		if not changed or owner == changed then
			local root = modules[owner] or extensions[owner]
			local section, dataBar = SourceSections(owner, root, order+1)
			page.args[owner] = section
			if owner == "chat" then page.args.dataBar = dataBar end
		end
	end
end

function extension:GetOptions()
	local chatKey, chatField, chatApply = "chat", "chatVisibility", "ApplyChatVisibilitySettings"
	local frameKey, frameField, frameApply = "frame", "frameVisibility", "ApplyFrameVisibilitySettings"
	local minimapKey, minimapField, minimapApply = "minimap", "minimapVisibility", "ApplyVisibilitySettings"
	local barKey, barField, barApply = "mainmenubar", "barVisibility", "ApplyBarVisibilitySettings"
	local options = {
		type = "group", name = "ui.text_09f49033",
		childGroups = "tree", suiTwoPane = true, suiListSort = "order",
		suiListWidth = 120, suiLiveBodyDisabled = true,
		suiTitleAccent = true, suiShowEnabledState = true,
		suiBodyDisabled = function() return not extension:IsEnabled() end,
		args = {
			sharedKeyNote = {
				type = "description", name = "ui.visibility.shared_key_note", order = 0,
				width = "full", suiInformationNote = true,
			},
			enabled = {
				type = "toggle", name = "ui.enable_a54eaf37", order = 1,
				get = function() return extension:IsEnabled() end,
				set = function(_, value)
					local db = extension:GetDB()
					if not db then return end
					db.enabled = value and true or false
					extension:RefreshConfig()
				end,
			},
			characterAuras = {
				type = "group", name = "ui.options_f00ebe5721", order = 7,
				suiTitleAccent = true,
				args = {
					settings = AuraSection("ui.visibility.blacklist", 1, "blacklistVisibility",
						"ApplyBlacklistVisibilitySettings", "ui.visibility.blacklist_toggle_desc",
						"ui.visibility.blacklist_key_desc", "ui.visibility.blacklist_required"),
					frames = AuraSection("ui.options_5e97f7923b", 2, "frameAuraVisibility",
						"ApplyFrameAuraVisibilitySettings", "ui.visibility.frame_auras_desc",
						"ui.visibility.frame_auras_desc", "ui.visibility.frame_auras_required"),
				},
			},
			chat = {
				type = "group", name = "ui.chat_917bb522", order = 1,
				disabled = function() return ModuleDisabled(chatKey) end,
				args = {
					settings = { type = "group", name = "", order = 1, inline = true, args = {
					enabled = EnabledOption(chatKey, chatField, chatApply,
						SarychUI:T("ui.options_79b2efce08")),
					key = KeyOption(chatKey, chatField, chatApply, SarychUI:T("ui.options_a45f302f55"),
						SarychUI:T("ui.options_5193a48961")),
					} },
				},
			},
			frames = {
				type = "group", name = "ui.frames_ce7f103c", order = 2,
				disabled = function() return ModuleDisabled(frameKey) end,
				args = {
					settings = { type = "group", name = "", order = 1, inline = true, args = {
					enabled = EnabledOption(frameKey, frameField, frameApply,
						SarychUI:T("ui.options_d479075562")),
					key = KeyOption(frameKey, frameField, frameApply, SarychUI:T("ui.options_1892ee22c9"),
						SarychUI:T("ui.options_c977ec91f0")),
					player = Choice(frameKey, frameField, frameApply, "player", SarychUI:T("ui.player_f54f58cf"), 3),
					target = Choice(frameKey, frameField, frameApply, "target", SarychUI:T("ui.target_1d6ae787"), 4),
					focus = Choice(frameKey, frameField, frameApply, "focus", SarychUI:T("ui.focus_1913a1d2"), 5),
					} },
				},
			},
			minimap = {
				type = "group", name = "ui.minimap_0caefe45", order = 3,
				disabled = function() return ModuleDisabled(minimapKey) end,
				args = {
					settings = { type = "group", name = "", order = 1, inline = true, args = {
					enabled = EnabledOption(minimapKey, minimapField, minimapApply,
						SarychUI:T("ui.options_e896dc91b2")),
					key = KeyOption(minimapKey, minimapField, minimapApply, SarychUI:T("ui.options_7319085668"),
						SarychUI:T("ui.options_ab787aae35")),
					} },
				},
			},
			actionBars = {
				type = "group", name = "ui.action_bar_0b0a9a7e", order = 4,
				disabled = function() return ModuleDisabled(barKey) end,
				args = {
					settings = { type = "group", name = "", order = 1, inline = true, args = {
					enabled = EnabledOption(barKey, barField, barApply,
						SarychUI:T("ui.options_577eff453b")),
					key = KeyOption(barKey, barField, barApply, SarychUI:T("ui.options_c54c1f3618"),
						SarychUI:T("ui.options_9a4b981d07")),
					stance = Choice(barKey, barField, barApply, "stance", SarychUI:T("ui.options_2c489e3d4f"), 3),
					pet = Choice(barKey, barField, barApply, "pet", SarychUI:T("ui.options_ced4d28ab8"), 4),
					} },
				},
			},
			bags = {
				type = "group", name = "ui.bags_a5b99f75", order = 5,
				disabled = function() return ModuleDisabled(barKey) end,
				args = {
					settings = { type = "group", name = "", order = 1, inline = true, args = {
					enabled = EnabledOption(barKey, "bagsVisibility", barApply,
						SarychUI:T("ui.options_c4eda24a32")),
					key = KeyOption(barKey, "bagsVisibility", barApply, SarychUI:T("ui.options_14ec6fbaac"),
						SarychUI:T("ui.options_1dc2e93777")),
					} },
				},
			},
			micro = {
				type = "group", name = "ui.micro_menu_0fc8f435", order = 6,
				disabled = function() return ModuleDisabled(barKey) end,
				args = {
					settings = { type = "group", name = "", order = 1, inline = true, args = {
					enabled = EnabledOption(barKey, "microVisibility", barApply,
						SarychUI:T("ui.options_e5d1d25361")),
					key = KeyOption(barKey, "microVisibility", barApply, SarychUI:T("ui.options_3b8980991e"),
						SarychUI:T("ui.options_fa9cbea0d9")),
					} },
				},
			},
		},
	}
	for _, page in pairs(options.args) do
		if page.type == "group" and not page.args.settings.suiHeaderToggleKey then
			local settings = page.args.settings
			local enabled = settings.args.enabled
			settings.args.enabled = nil
			page.args.enabled = enabled
			page.suiTitleAccent = true
			page.suiLiveBodyDisabled = true
			page.suiBodyDisabled = function()
				return enabled.disabled() or not enabled.get()
			end
		end
	end
	local auras = options.args.characterAuras
	auras._panelActive = function()
		return not auras.args.settings.suiBodyDisabled() or not auras.args.frames.suiBodyDisabled()
	end
	options.args.altMod = AltModPage()
	return options
end
