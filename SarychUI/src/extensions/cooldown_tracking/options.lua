local SUI = SarychUI
local extension = SUI.extensions.party_abilities
local L = SUI.L
local CLASS_LABEL_KEYS = {
	WARRIOR = "ui.options_4c5f0585f4", PALADIN = "ui.options_ddbc81acaf",
	HUNTER = "ui.options_c690f9f1ef", ROGUE = "ui.options_047fc6fcde",
	PRIEST = "ui.options_73b4a59c4e", DEATHKNIGHT = "ui.options_41ef8737e1",
	SHAMAN = "ui.options_a7c3a865fc", MAGE = "ui.options_b9a2d8a9c3",
	WARLOCK = "ui.options_a0ec787cf6", DRUID = "ui.options_3aece036e2",
}
local TAB_ICON = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
local selectedSpell, newSpellID, viewClass = nil, "", nil
local classes = { "DEATHKNIGHT", "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR", "OTHER" }

local function DB() return extension:GetDB() end
local function CopyList(source)
    local result = {}
    for key, value in pairs(source) do
        result[key] = type(value) == "table" and CopyList(value) or value
    end
    return result
end
local function EditingEnemies()
    return extension.spellAudience == "enemies"
end
local function SpellList()
    local db = DB()
    if not db.enemySpells then db.enemySpells = CopyList(db.spells or {}) end
    if extension.spellAudience == "interrupts" then return extension:GetSeparateInterrupts(db) or db.enemySpells end
    return EditingEnemies() and db.enemySpells or db.spells
end
local function NewSpellLookup()
	local enemy = SUI.Data and SUI.Data.EnemyAbilities
	-- Keep ranks distinct. The selected ID is the one saved in the tracker.
	return SUI.OptionsSearch:NewSpellLookup(function() return SpellList() end, nil, enemy and enemy.Catalog)
end

-- Class tabs exclude General, which also lists racial and profession abilities.
local function SpellbookClass(id)
	if not (GetNumSpellTabs and GetSpellTabInfo and GetSpellLink and UnitClass) then return end
	for tab = 2, GetNumSpellTabs() do
		local _, _, offset, count = GetSpellTabInfo(tab)
		if offset and count then
			for i = offset + 1, offset + count do
				local link = GetSpellLink(i, "spell")
				if link and tonumber(link:match("spell:(%d+)")) == id then
					local _, class = UnitClass("player")
					if CLASS_LABEL_KEYS[class] then return class end
				end
			end
		end
	end
end

local function SpellClass(id)
	local data = SUI.Data or {}
	local party, enemy = data.PartyAbilities, data.EnemyAbilities
	if party and party.items and party.items[id] then return "OTHER" end
	local canonical = enemy and enemy.Aliases and enemy.Aliases[id] or id
	local record = enemy and enemy.Catalog and enemy.Catalog[canonical]
	if record and record.class then
		return CLASS_LABEL_KEYS[record.class] and record.class or "OTHER"
	end
	-- A lower rank may be absent from the alias table. For ranked spells
	-- only, accept a unique class with the same localized name and icon.
	local name, rank, icon = GetSpellInfo(id)
	local candidate
	local function Check(other, class)
		if other == id or other == canonical then return class end
		if not rank or rank == "" or not icon or candidate == "OTHER" then return end
		local otherName, _, otherIcon = GetSpellInfo(other)
		if name == otherName and icon == otherIcon then
			candidate = (candidate and candidate ~= class) and "OTHER" or class
		end
	end
	for class, list in pairs(party and party.presets or {}) do
		for _, preset in ipairs(list) do
			if Check(preset[1], class) then return class end
		end
	end
	for class, list in pairs(SUI.NameplateGCDSpells or {}) do
		for _, spell in ipairs(list) do
			if Check(spell, class) then return class end
		end
	end
	return SpellbookClass(id) or candidate or "OTHER"
end

-- Seed new entries only. The optional client API returns base cooldown and GCD
-- in milliseconds. Never use an active cooldown or the second return value.
local function InitialCooldown(id)
	local getBase = SUI.NativeAPI and SUI.NativeAPI:GetFunction("GetSpellBaseCooldown")
	if getBase then
		local ok, ms = pcall(getBase, id)
		if ok and type(ms) == "number" and ms >= 0 and ms <= 1200000 then
			if ms == 0 then return 0 end
			return math.max(1, math.floor(ms / 1000 + 0.5))
		end
	end
	local data = SUI.Data
	local enemy = data and data.EnemyAbilities
	local canonical = enemy and enemy.Aliases and enemy.Aliases[id] or id
	local party = data and data.PartyAbilities
	local rules = party and party.cooldownRules
	local rule = rules and (rules[id] or rules[canonical])
	local entry = enemy and enemy.Catalog and enemy.Catalog[canonical]
	if rule and rule.base then return rule.base end
	if entry and entry.base then return entry.base end
	local race = party and party.raceBySpell and party.raceBySpell[id]
	local arena = data and data.ArenaTrinkets
	local racial = race and arena and arena.racialSpells[arena.raceFileToKey[race]]
	if racial and (racial.id == id or race == "Draenei" or race == "Orc" or race == "BloodElf") then
		return racial.cd
	end
	for _, list in pairs(party and party.presets or {}) do
		for _, preset in ipairs(list) do
			if preset[1] == id then return preset[2] end
		end
	end
	return 0
end

local function ApplySpell()
	extension:RefreshConfig()
	if SUI.PartyAbilitiesPreview then SUI.PartyAbilitiesPreview:RefreshAll(true) end
end
local function Refresh()
	ApplySpell()
	SUI:NotifySarychUIOptionsChange()
end
local function RefreshAppearance()
	extension:RefreshConfig()
	if SUI.PartyAbilitiesPreview then SUI.PartyAbilitiesPreview:RefreshAll() end
end
local function Spell()
	local db = DB()
	return db and selectedSpell and SpellList()[selectedSpell]
end
local function GlowKind()
	local spell = Spell()
	return spell and (spell.glowType or "border") or "border"
end
local function BindSpellControls(controls, spellID)
	local bound = {}
	for key, option in pairs(controls) do
		local copy = {}
		for field, value in pairs(option) do copy[field] = value end
		if type(option.args) == "table" then
			copy.args = BindSpellControls(option.args, spellID)
		end
		for _, field in ipairs({ "get", "set", "hidden", "disabled", "func" }) do
			local callback = option[field]
			if type(callback) == "function" then
				copy[field] = function(...)
					local previous = selectedSpell
					selectedSpell = spellID
					local result = { callback(...) }
					if field ~= "func" then selectedSpell = previous end
					return unpack(result)
				end
			end
		end
		bound[key] = copy
	end
	return bound
end
local function Layout()
	local db = DB()
	local kind = extension:GetLayoutKind()
	db.layouts = db.layouts or {}
	db.layouts[kind] = db.layouts[kind] or {}
	return db.layouts[kind]
end

local function Range(key, label, min, max, step, order)
	return { type = "range", name = function() return L[label] end, min = min, max = max,
		step = step, order = order,
		disabled = key == "perRow" and function() return Layout().adaptiveTwoRows == true end or nil,
		get = function() return tonumber(Layout()[key]) or ({ x = 2, y = 0, size = 24, spacing = 2, perRow = 6 })[key] end,
		set = function(_, value) Layout()[key] = value; Refresh() end }
end

local function ContextToggle(key, label, order)
	return { type = "toggle", name = function() return L[label] end, order = order,
		get = function() return DB().contexts[key] ~= false end,
		set = function(_, value) DB().contexts[key] = value; Refresh() end }
end

function extension:GetOptions(forGroupFrames)
	local PopulateSpells, refreshList
	local function Rebuild(id)
		ApplySpell()
		if refreshList then
			PopulateSpells()
			refreshList(id and "spell" .. id)
			if SUI.OptionsSearch then SUI.OptionsSearch:Invalidate() end
			SUI:NotifySarychUIOptionsChange()
		elseif SUI.RefreshExtensionOptions then
			SUI:RefreshExtensionOptions()
		end
	end
	local db = DB()
	local interrupts = self.GetSeparateInterrupts and self:GetSeparateInterrupts(db)
	if self.spellAudience == "interrupts" and not interrupts then self.spellAudience = "enemies" end
	local function VisibleSpell(data)
		return (data.class or "OTHER") == viewClass
	end
	local configured = SpellList()
	if not viewClass then
		viewClass = selectedSpell and configured[selectedSpell] and configured[selectedSpell].class
			or "MAGE"
	end
	if not selectedSpell or not configured[selectedSpell] or not VisibleSpell(configured[selectedSpell]) then
		selectedSpell = nil
		for id, data in pairs(configured) do
			if VisibleSpell(data) then selectedSpell = id; break end
		end
	end
	local classValues = { __order = classes }
	for _, class in ipairs(classes) do
		local label = class == "OTHER" and L["PA_Other"]
			or SUI:T(CLASS_LABEL_KEYS[class] or class)
		local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
		if color then
			label = string.format("|cff%02x%02x%02x%s|r",
				math.floor(color.r * 255 + 0.5), math.floor(color.g * 255 + 0.5),
				math.floor(color.b * 255 + 0.5), label)
		end
		classValues[class] = label
	end
	local group = {
		type = "group", name = function() return TAB_ICON .. L["PA_Title"] end,
		suiBodyDisabled = function() return DB().enabled == false end,
		args = {
			enabled = { type = "toggle", name = function() return L["Enable"] end, order = 1,
				get = function() return DB().enabled ~= false end,
				set = function(_, value)
					DB().enabled = value
					Refresh()
					if SUI.OptionsCore and SUI.OptionsCore.ScheduleSmartRefresh then
						SUI.OptionsCore:ScheduleSmartRefresh(true)
					end
				end },
			description = { type = "description", name = function() return L["PA_Description"] end,
				order = 2, width = "full" },
			general = { type = "group", name = function() return L["PA_General"] end, order = 10, args = {
				display = { type = "select", name = function() return L["PA_Content"] end, order = 1,
					values = { all = L["PA_AllAbilities"], cooldown = L["PA_CooldownAbilities"],
						cooldown_active = L["PA_CooldownOrActiveAbilities"],
						__order = { "all", "cooldown", "cooldown_active" } },
					get = function() return DB().displayMode or "all" end,
					set = function(_, value) DB().displayMode = value; Refresh() end },
				where = { type = "group", inline = true, name = function() return L["PA_Contexts"] end,
					order = 2, args = {
						arena = ContextToggle("arena", "PA_Arena", 1),
						group = ContextToggle("group", "PA_Party", 2),
						raid = ContextToggle("raid", "PA_Raid", 3),
					} },
                trinketsInsideFrame = { type = "toggle", name = "ui.party_abilities.trinkets_inside_frame", order = 3.1,
                    width = "full", suiFullRow = true,
                    get = function() return DB().trinketsInsideFrame == true end,
                    set = function(_, value) DB().trinketsInsideFrame = value and true or false; Refresh() end },
				showPlayer = { type = "toggle", name = function() return L["PA_ShowPlayer"] end, order = 3,
					hidden = function() return extension:PlayerFrameHidden() end,
					get = function() return DB().showPlayer ~= false and not extension:PlayerFrameHidden() end,
					set = function(_, value) DB().showPlayer = value; Refresh() end },
			} },
			position = { type = "group", name = function() return L["PA_Position"] end, order = 20, args = {
				preview = { type = "description", name = "", order = 1, width = "full",
					suiPreview = "PartyAbilitiesPreview" },
				controls = { type = "group", inline = true, name = function() return L["Appearance"] end, order = 2, suiTwoCol = true, args = {
					side = { type = "select", name = function() return L["PA_Side"] end, order = 1,
						values = { LEFT = L["PA_Left"], RIGHT = L["PA_Right"], TOP = L["PA_Up"], BOTTOM = L["PA_Down"],
							__order = { "LEFT", "RIGHT", "TOP", "BOTTOM" } },
						get = function() return Layout().side or "RIGHT" end,
						set = function(_, value) Layout().side = value; Refresh() end },
					growth = { type = "select", name = function() return L["PA_Growth"] end, order = 2,
						values = { LEFT = L["PA_Left"], RIGHT = L["PA_Right"], UP = L["PA_Up"], DOWN = L["PA_Down"],
							__order = { "RIGHT", "LEFT", "UP", "DOWN" } },
						get = function() return Layout().growth or "RIGHT" end,
						set = function(_, value) Layout().growth = value; Refresh() end },
					x = Range("x", "PA_OffsetX", -150, 150, 1, 3),
					y = Range("y", "PA_OffsetY", -150, 150, 1, 4),
					spacing = Range("spacing", "PA_Spacing", 0, 30, 1, 5),
					perRow = Range("perRow", "PA_PerRow", 1, 20, 1, 6),
					size = Range("size", "PA_Size", 12, 128, 1, 7),
					adaptiveTwoRows = { type = "toggle", order = 8,
						name = function() return L["PA_AdaptiveTwoRows"] end,
						desc = function() return L["PA_AdaptiveTwoRowsDesc"] end,
						get = function() return Layout().adaptiveTwoRows == true end,
						set = function(_, value) Layout().adaptiveTwoRows = value and true or false; Refresh() end },
				} },
				cooldownEdge = { type = "toggle", name = function() return L["PA_CooldownEdge"] end, order = 4,
					get = function() return Layout().cooldownEdge == true end,
					set = function(_, value) Layout().cooldownEdge = value; RefreshAppearance() end },
			} },
			spells = { type = "group", name = function() return L["PA_Spells"] end,
				order = 30, suiTwoPane = true, suiKeepEmptyTwoPane = true, args = {
				newID = { type = "input", name = "ui.plates_auras.spell_filter", order = 1,
					_inputSearch = NewSpellLookup,
					get = function() return newSpellID end,
					set = function(_, value) newSpellID = value end },
				add = { type = "execute", name = function() return L["PA_Add"] end, order = 3,
					func = function()
						local id = SUI.OptionsSearch:DraftSpellID(newSpellID)
						if not id or id <= 0 or id > 2147483647 or id ~= math.floor(id) or not GetSpellInfo(id) then
							SUI:Print(L["PA_InvalidID"]); return
						end
						local spells = SpellList()
						if EditingEnemies() and DB().enemyRemoved then DB().enemyRemoved[id] = nil end
						if not spells[id] then
							local party = SUI.Data and SUI.Data.PartyAbilities
							local race = party and party.raceBySpell and party.raceBySpell[id]
							spells[id] = { class = race and "OTHER" or SpellClass(id), race = race,
								cooldown = InitialCooldown(id), order = 100, enabled = true, glowWhen = "cooldown" }
						end
						selectedSpell = id; viewClass = spells[id].class or "OTHER"
						newSpellID = ""; Rebuild(id)
					end },
				remove = { type = "execute", name = function() return L["PA_Remove"] end, order = 99, width = "full",
					disabled = function() return not Spell() end,
					func = function()
                        if not selectedSpell then return end
                        if EditingEnemies() then
                            local db = DB()
                            db.enemyRemoved = db.enemyRemoved or {}
                            db.enemyRemoved[selectedSpell] = true
                        end
                        SpellList()[selectedSpell] = nil
                        selectedSpell = nil
                        Rebuild()
                    end },
				spellEnabled = { type = "toggle", name = function() return L["PA_SpellEnabled"] end, order = 10,
					disabled = function() return not Spell() end,
					get = function() return Spell() and Spell().enabled ~= false end,
					set = function(_, value) Spell().enabled = value; Refresh() end },
				tuning = { type = "group", inline = true, name = "", order = 11, args = {
					cooldown = { type = "range", name = function() return L["PA_Cooldown"] end, order = 1,
						min = 0, max = 1200, step = 1, disabled = function() return not Spell() end,
						get = function()
							local spell = Spell()
							local value = spell and tonumber(spell.cooldown)
							return value or 0
						end,
						set = function(_, value)
							local spell = Spell()
							if not spell then return end
							spell.cooldown = value
							ApplySpell()
						end },
					order = { type = "range", name = function() return L["PA_Order"] end, order = 2,
						min = 1, max = 999, step = 1, disabled = function() return not Spell() end,
						get = function()
							local spell = Spell()
							return (spell and tonumber(spell.order)) or 100
						end,
						set = function(_, value)
							local spell = Spell()
							if not spell then return end
							spell.order = value
							ApplySpell()
						end },
					iconSize = { type = "range", name = function() return L["PA_IconSize"] end, order = 3,
						min = 12, max = 64, step = 1, disabled = function() return not Spell() end,
						get = function()
							local spell = Spell()
							return (spell and tonumber(spell.size)) or (EditingEnemies() and DB().enemyMode == "plates" and (DB().plateLayout and DB().plateLayout.size or 22)) or 24
						end,
						set = function(_, value)
							local spell = Spell()
							if not spell then return end
							spell.size = value
							ApplySpell()
						end },
				} },
				glow = { type = "group", inline = true, name = function() return L["PA_Glow"] end,
					order = 20, suiTwoCol = true, args = {
				enabled = { type = "toggle", name = function() return L["PA_Glow"] end, order = 1,
					disabled = function() return not Spell() end,
					get = function()
						local value = Spell() and Spell().highlight
						return value ~= nil and value ~= false and value ~= 0
					end,
					set = function(_, value) Spell().highlight = value and 1 or 0; Refresh() end },
				glowType = { type = "select", name = function() return L["PA_GlowType"] end, order = 2,
					values = { border = L["PA_Border"], Pixel = L["PA_Pixel"], ACShine = L["PA_AutoCast"],
						buttonOverlay = L["PA_ButtonGlow"], proc = SUI:T("ui.cooldowns.proc_glow"), __order = { "border", "Pixel", "ACShine", "buttonOverlay", "proc" } },
					get = function() return GlowKind() end,
					set = function(_, value) Spell().glowType = value; Refresh() end },
				glowWhen = { type = "select", name = function() return L["PA_GlowWhen"] end, order = 3,
					values = { always = L["PA_Always"], cooldown = L["PA_OnlyCooldown"], ready = L["PA_OnlyReady"],
						active = L["PA_WhileActive"],
						__order = { "always", "cooldown", "ready", "active" } },
					get = function() return Spell() and (Spell().glowWhen or "cooldown") end,
					set = function(_, value) Spell().glowWhen = value; ApplySpell() end },
				useGlowColor = { type = "toggle", name = function() return L["PA_UseGlowColor"] end, order = 4,
					hidden = function() return GlowKind() == "border" end,
					get = function() return Spell() and Spell().useGlowColor and true or false end,
					set = function(_, value) Spell().useGlowColor = value and true or false; Refresh() end },
				glowColor = { type = "color", name = function() return L["PA_GlowColor"] end, order = 5,
					hasAlpha = true,
					disabled = function()
						if GlowKind() == "border" then return false end
						return not (Spell() and Spell().useGlowColor)
					end,
					get = function()
						local c = Spell() and Spell().highlightColor or { 0, 0.7, 1, 1 }
						return c[1] or 0, c[2] or 0.7, c[3] or 1, c[4] or 1
					end,
					set = function(_, r, g, b, a)
						Spell().highlightColor = { r, g, b, a }
						ApplySpell()
					end },
				glowStartAnim = { type = "toggle", name = "ui.glow.start_animation", order = 5.4,
					hidden = function() return GlowKind() ~= "proc" end,
					get = function() return Spell() and Spell().glowStartAnim ~= false end,
					set = function(_, value) Spell().glowStartAnim = not not value; ApplySpell() end },
				glowDuration = { type = "range", name = function() return SUI:T("ui.cooldowns.glow_cycle_duration") end,
                    order = 5.5, min = 0.1, max = 5, step = 0.1,
                    hidden = function() return GlowKind() ~= "proc" end,
                    get = function() return tonumber(Spell() and Spell().glowDuration) or 1 end,
                    set = function(_, value) Spell().glowDuration = value; ApplySpell() end },
				glowLines = { type = "range", name = function() return L["PA_GlowLines"] end, order = 6,
					min = 1, max = 30, step = 1,
					hidden = function()
						local kind = GlowKind()
						return kind == "border" or kind == "buttonOverlay" or kind == "proc"
					end,
					get = function() return Spell() and (tonumber(Spell().glowLines) or 8) or 8 end,
					set = function(_, value) Spell().glowLines = value; ApplySpell() end },
				glowSpeed = { type = "range", name = function() return L["PA_GlowSpeed"] end, order = 7,
					min = -2, max = 2, step = 0.05,
					hidden = function()
						local kind = GlowKind()
						return kind == "border" or kind == "buttonOverlay" or kind == "proc"
					end,
					get = function() return Spell() and (tonumber(Spell().glowFrequency) or 0.25) or 0.25 end,
					set = function(_, value) Spell().glowFrequency = value; ApplySpell() end },
				glowLength = { type = "range", name = function() return L["PA_GlowLength"] end, order = 8,
					min = 1, max = 20, step = 0.05,
					hidden = function() return GlowKind() ~= "Pixel" end,
					get = function() return Spell() and (tonumber(Spell().glowLength) or 10) or 10 end,
					set = function(_, value) Spell().glowLength = value; ApplySpell() end },
				glowThickness = { type = "range", name = function() return L["PA_GlowThickness"] end, order = 9,
					min = 0.05, max = 20, step = 0.05,
					hidden = function() return GlowKind() ~= "Pixel" end,
					get = function() return Spell() and (tonumber(Spell().glowThickness) or 1) or 1 end,
					set = function(_, value) Spell().glowThickness = value; ApplySpell() end },
				glowX = { type = "range", name = function() return L["PA_GlowOffsetX"] end, order = 10,
					min = -100, max = 100, step = 0.5,
					hidden = function()
						local kind = GlowKind()
						return kind == "border" or kind == "buttonOverlay" or kind == "proc"
					end,
					get = function() return Spell() and (tonumber(Spell().glowXOffset) or 0) or 0 end,
					set = function(_, value) Spell().glowXOffset = value; ApplySpell() end },
				glowY = { type = "range", name = function() return L["PA_GlowOffsetY"] end, order = 11,
					min = -100, max = 100, step = 0.5,
					hidden = function()
						local kind = GlowKind()
						return kind == "border" or kind == "buttonOverlay" or kind == "proc"
					end,
					get = function() return Spell() and (tonumber(Spell().glowYOffset) or 0) or 0 end,
					set = function(_, value) Spell().glowYOffset = value; ApplySpell() end },
				glowScale = { type = "range", name = function() return L["PA_GlowScale"] end, order = 12,
					min = 0.05, max = 10, step = 0.05,
					hidden = function() return GlowKind() ~= "ACShine" end,
					get = function() return Spell() and (tonumber(Spell().glowScale) or 1) or 1 end,
					set = function(_, value) Spell().glowScale = value; ApplySpell() end },
				glowBorder = { type = "toggle", name = function() return L["PA_GlowBorder"] end, order = 13,
					hidden = function() return GlowKind() ~= "Pixel" end,
					get = function() return Spell() and Spell().glowBorder and true or false end,
					set = function(_, value) Spell().glowBorder = value and true or false; ApplySpell() end },
				} },
			} },
		},
	}
	if forGroupFrames then
		group.args.position.args.controls.args.size.suiRowBreakAfter = true
		group.args.general.args.enabled = group.args.enabled
		group.args.enabled.name = SarychUI:T("ui.enable_a54eaf37")
		group.args.enabled.order = 0
		return group.args.general, group.args.position
	end
	group.args.general.args = {}
	group.args.general.args.enabled = {
		type = "toggle", name = "ui.enable_module_b623b573", order = 0,
		get = function() return DB().masterEnabled ~= false end,
		set = function(_, value)
			DB().masterEnabled = value
			extension:RefreshConfig()
		end,
	}
	group.args.position = nil
	group.args.enabled = nil
	group.args.description = nil
	group.suiBodyDisabled = nil
	local spells = group.args.spells
	local old = spells.args
	local controls = { enabled = old.spellEnabled }
	controls.enabled.name = function() return L["Enable"] end
	for key, option in pairs(old) do
		if key ~= "newID" and key ~= "add"
			and key ~= "spellEnabled" then controls[key] = option end
	end
	old.newID.suiSaveButton = L["PA_Add"]
	old.newID.suiOnDraft = function(value) newSpellID = value or "" end
	old.newID.set = function(_, value)
		newSpellID = value or ""
		old.add.func()
	end
	local audiences = { allies = "ui.cooldown_tracking.allies", enemies = "ui.cooldown_tracking.enemies",
		__order = {"allies", "enemies"} }
	if interrupts then
		audiences.interrupts = SUI:T("interrupts")
		audiences.__order[3] = "interrupts"
	end
	local shared = {
		audience = { type = "select", order = 0, width = "full", suiFullRow = true,
			name = "ui.cooldown_tracking.audience", values = audiences,
			get = function() return self.spellAudience or "allies" end,
			set = function(_, value)
				self.spellAudience = value
				selectedSpell, newSpellID = nil, ""
				Rebuild()
			end },
		addSpell = { type = "group", inline = true, suiOneRowAdd = true,
			name = function() return L["PA_AddSpell"] end, order = 1,
			args = { spellID = old.newID } },
		configure = { type = "group", inline = true, suiSelectWithButton = true,
			name = function() return L["PA_ConfigureSpells"] end, order = 2,
			args = { select = { type = "select", order = 1,
				name = "", values = classValues,
				get = function() return viewClass end,
				set = function(_, value) viewClass = value; selectedSpell = nil; Rebuild() end },
				button = { type = "execute", order = 2, name = function() return L["PA_Default"] end,
					confirm = function() return L["PA_ResetConfirm"] end,
					func = function() extension:ResetSpellDefaults(self.spellAudience); selectedSpell = nil; Rebuild() end } } },
	}
	spells.suiBindListRefresh = function(refresh)
		refreshList = refresh
		return function()
			if refreshList == refresh then refreshList = nil end
		end
	end
	PopulateSpells = function()
		spells.args = { audience = shared.audience, addSpell = shared.addSpell, configure = shared.configure }
		for id, data in pairs(SpellList()) do
			if VisibleSpell(data) then
				local spellID = id
				spells.args["spell" .. spellID] = { type = "group", order = tonumber(data.order) or 100,
					name = function() return extension:EntryLabel(spellID, SpellList()[spellID]) end,
					icon = function() return extension:EntryIcon(spellID, SpellList()[spellID]) end,
					desc = function()
						local spell = SpellList()[spellID]
						if spell and spell.item then return "Item: " .. spell.item end
						return "ID: " .. spellID
					end,
					suiOnSelect = function() selectedSpell = spellID end,
					args = BindSpellControls(controls, spellID) }
			end
		end
	end
	PopulateSpells()
	if self.AddEnemyDisplayOptions then self:AddEnemyDisplayOptions(group) end
	return group
end
