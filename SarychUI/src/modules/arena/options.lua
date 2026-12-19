-- SarychUI Arena Module Options

local moduleName = "arena"
local L = SarychUI.L
local ACR = LibStub and LibStub("AceConfigRegistry-3.0", true)

-- Get module
local module = SarychUI and SarychUI.modules and SarychUI.modules[moduleName]
if not module then return end

local function RefreshArenaOptions()
	if SarychUI and SarychUI.NotifySarychUIOptionsChange then
		SarychUI:NotifySarychUIOptionsChange()
	elseif ACR then
		ACR:NotifyChange("SarychUI")
	end
end

local function NotifyArenaPreview(key, value, clear)
	local preview = SarychUI and SarychUI.ArenaPreview
	if type(key) == "string" and (key:find("^arenaNumbers") or key == "hideGroupRaidText") then
		preview = SarychUI and SarychUI.ArenaNumbersPreview
	end
	if not preview then return end
	if clear and key and preview.ClearLiveValue then
		preview:ClearLiveValue(key)
		if preview.RefreshAll then preview:RefreshAll() end
		return
	end
	if key ~= nil and preview.SetLiveValue then
		preview:SetLiveValue(key, value)
	elseif preview.RefreshAll then
		preview:RefreshAll()
	end
end

local function GetDB()
	local root = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return root and root[moduleName]
end

local function DRExtensionEnabled()
	return module:ArenaFeatureEnabled("diminishings")
end

local function PrimaryContentValues()
	local db = GetDB()
	local values = { none=SarychUI:T("ui.options_ad938f88fe"), procTrinkets=SarychUI:T("ui.options_8811f150aa"),
		__order={"none","procTrinkets"} }
	if db and db.Trinkets and db.Trinkets.enabled then
		values.racial = SarychUI:T("ui.text_c08220b0")
		values.__order = {"none","racial","procTrinkets"}
	end
	return values
end

local function LeftContentValues()
	local values = { none = SarychUI:T("ui.options_ad938f88fe"), procTrinkets = SarychUI:T("ui.options_8811f150aa") }
	values.__order = { "none", "procTrinkets" }
	if DRExtensionEnabled() then
		values.diminishings = SarychUI:T("ui.text_8cb12044")
		values.__order = { "none", "diminishings", "procTrinkets" }
	end
	return values
end

local function RightContentValues()
	local values = { none = SarychUI:T("ui.options_ad938f88fe"), enemyAbilities = SarychUI:T("ui.text_b0df4811"),
		procTrinkets = SarychUI:T("ui.options_8811f150aa") }
	values.__order = { "none", "enemyAbilities", "procTrinkets" }
	if DRExtensionEnabled() then
		values.diminishings = SarychUI:T("ui.text_8cb12044")
		values.__order = { "none", "enemyAbilities", "procTrinkets", "diminishings" }
	end
	if not module:ArenaFeatureEnabled("enemyAbilities") then
		values.enemyAbilities = nil
		table.remove(values.__order, 2)
	end
	return values
end

local function ProcTrinketsSelected()
	local db = GetDB()
	if not db then return false end
	if db.frameType == "gladius" then
		return module:GetGladiusPrimaryContent() == "procTrinkets"
			or module:GetGladiusLeftContent() == "procTrinkets"
			or module:GetGladiusRightContent() == "procTrinkets"
	end
	return module:GetClassicPrimaryContent() == "procTrinkets"
		or module:GetClassicLeftContent() == "procTrinkets"
		or module:GetClassicRightContent() == "procTrinkets"
end

local function GetToolsDB()
	local root = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return root and root.tools
end

local function StyleSettings()
	return module:GetStyleSettings()
end

local function SetDRDisplay(value)
	local db = GetDB()
	if not db then return end
	for _, kind in ipairs({ "classic", "gladius" }) do
		local style = module:GetStyleSettings(kind)
		if style.diminishingDisplay == nil then
			style.diminishingDisplay = db.diminishingDisplay == "show" and "show" or "none"
		end
	end
	StyleSettings().diminishingDisplay = value
	db.diminishingDisplay = value
end

local function EnemySettings()
	return module:GetEnemyAbilitySettings()
end

local function DRSettings()
	return module:GetDRSettings()
end

local function SetEnemySide(side)
	local settings = EnemySettings()
	if not settings or not settings.layout then return end
	settings.layout.side = side
	settings.layout.growth = side
	local offset = math.abs(tonumber(settings.layout.autoX) or 7)
	settings.layout.autoX = side == "LEFT" and -offset or offset
	settings.layout._signedAutoX = true
end


local function DRSide()
	local cfg = DRSettings()
	return cfg and cfg.side == "RIGHT" and "RIGHT" or "LEFT"
end

local function SetDRSide(side)
	local cfg = DRSettings()
	if not cfg then return end
	local db = GetDB()
	if db and db.frameType == "classic" then
		cfg.sideOffsets = cfg.sideOffsets or {}
		local previous = cfg.side == "RIGHT" and "RIGHT" or "LEFT"
		if previous ~= side then
			cfg.sideOffsets[previous] = { x = cfg.x, y = cfg.y }
			local saved = cfg.sideOffsets[side]
			cfg.x = saved and saved.x or (side == "RIGHT" and 2 or -2)
			cfg.y = saved and saved.y or 0
		end
	end
	cfg.side, cfg.growth = side, side
	local offset = math.abs(tonumber(cfg.x) or 2)
	if side == "RIGHT" and offset == 0 then offset = 2 end
	cfg.x = side == "LEFT" and -offset or offset
end

local function RefreshDR()
	if module.Diminishings and module.Diminishings.ResetPreview then
		module.Diminishings:ResetPreview()
	end
	if module.Diminishings then module.Diminishings:Refresh() end
	RefreshArenaOptions()
end

local RefreshEnemyAbilities

local function DRRange(key, name, minimum, maximum, step, order, default)
	return {
		type = "range", name = name, order = order, width = "full",
		min = minimum, max = maximum, step = step,
		get = function()
			local cfg = DRSettings()
			if key == "size" then
				local settings = module:GetEnemyAbilitySettings("classic")
				return settings and tonumber(settings.layout.size) or default
			end
			return cfg and tonumber(cfg[key]) or default
		end,
		set = function(_, value)
			local cfg = DRSettings(); if not cfg then return end
			cfg[key] = value
			if key == "size" then
				local settings = module:GetEnemyAbilitySettings("classic")
				if settings then settings.layout.size = value end
				RefreshEnemyAbilities()
				NotifyArenaPreview()
			end
			RefreshDR()
		end,
	}
end

RefreshEnemyAbilities = function()
	local extension = SarychUI.extensions and SarychUI.extensions.party_abilities
	if extension and extension.RefreshConfig then extension:RefreshConfig() end
	local preview = SarychUI.PartyAbilitiesPreview
	if preview and preview.RefreshAll then preview:RefreshAll() end
end

local function EnemyRange(key, label, minimum, maximum, order)
	local defaults = { x = 2, y = 6, autoX = 7, autoY = 0, size = 24, spacing = 5, perRow = 5 }
	return {
		type = "range", name = function() return L[label] end,
		min = minimum, max = maximum, step = 1, order = order,
		get = function()
			local settings = EnemySettings()
			local actual = (key == "x" or key == "y") and (key == "x" and "autoX" or "autoY") or key
			return settings and tonumber(settings.layout[actual]) or defaults[actual]
		end,
		set = function(_, value)
			local settings = EnemySettings()
			if not settings then return end
			local actual = (key == "x" or key == "y") and (key == "x" and "autoX" or "autoY") or key
			settings.layout[actual] = value
			if key == "size" then
				local db = GetDB()
				if db and db.frameType == "classic" then
					local cfg = DRSettings()
					if cfg then cfg.size = value end
					RefreshDR()
					NotifyArenaPreview()
				end
			end
			RefreshEnemyAbilities()
		end,
	}
end

-- Options table
local function GladiusOnly()
	local db = GetDB()
	return not db or db.frameType ~= "gladius"
end

-- Use the same full-width titled panels as the player position page.
local function Panel(title, order, args)
	for _, control in pairs(args) do
		control.suiFullRow = true
		if control.type ~= "group" then control.width = "full" end
	end
	return {type="group", inline=true, name=title, order=order, args=args}
end

local function AddBarSections(sections, display)
	local function tr(id) return SarychUI:T("ui.arena.bars." .. id) end
	local function choices(ids)
		local result = { __order = ids }
		for _, id in ipairs(ids) do result[id] = tr(id) end
		return result
	end
	local function style() return module:GetStyleSettings("gladius") end
	local function commit(key, value, rebuild)
		local s = style()
		s[key] = value
		if not (InCombatLockdown and InCombatLockdown()) then
			if (key == "castEnabled" or key == "showTarget") and module.ApplySettings then module:ApplySettings()
			else module:ApplyGladiusStyle() end
			module:UpdateArenaAppearance()
			module:UpdateTrinketCooldownColors()
			if module.ClampArenaToScreen then module:ClampArenaToScreen() end
		end
		-- Reflow the existing sample without restarting its cooldowns.
		if SarychUI.ApplyOptionsPreviewLive then
			SarychUI.ApplyOptionsPreviewLive(SarychUI.ArenaPreview)
		else
			NotifyArenaPreview()
		end
		if rebuild then
			RefreshArenaOptions()
			if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
		end
	end
	local function textures()
		local values = { DEFAULT="Gladius", FLAT=tr("flat") }
		local order = {"DEFAULT","FLAT"}
		for _, name in ipairs(SarychUI.Media and SarychUI.Media.GetTextures() or {}) do
			if not values[name] then values[name]=name order[#order+1]=name end
		end
		values.__order=order
		return values
	end
	local formats = choices({"full","short","percent","pair","none"})
	local function build(id, order, height, size)
		local cast = id=="cast"
		local geometry, text = {}, {}
		local function option(key, kind, title, order, default, refresh)
			local field = id..key
			local o = {type=kind, name="ui.arena.bars."..title, order=order, width="full",
				get=function()
					local v=style()[field]
					if v~=nil then return v end
					if type(default)=="function" then return default() end
					return default
				end,
				set=function(_,v) commit(field,v,refresh) end,
			}
			if key~="Enabled" then o.disabled=function() return style()[id.."Enabled"]==false end end
			if key=="Width" or key=="Height" or key=="Auto" then geometry[field]=o
			elseif key~="Enabled" then text[field]=o end
			return o
		end
		local function slider(key,title,order,default,lo,hi)
			local o=option(key,"range",title,order,default)
			o.min,o.max,o.step=lo,hi,1
			return o
		end
		local enabled=option("Enabled","toggle","enabled",0,true,true)
		enabled.name="ui.enable_a54eaf37"
		enabled.disabled=function() return InCombatLockdown and InCombatLockdown() end
		local width=slider("Width","width",3,function()
			local s=style()
			return cast and (s.barWidth+41-s.castBarHeight) or s.barWidth
		end,cast and 60 or 80,cast and 390 or 350)
		width.desc="ui.arena.bars.widthHint"
		if cast then
			for _,key in ipairs({"castBarHeight","castBarHeightLeft","castTextSize","castBarPos"}) do
				local o=display[key]
				o.order=key=="castBarPos" and 7 or key=="castTextSize" and 6 or 4
				o.disabled=width.disabled
				local destination = key=="castTextSize" and text or geometry
				destination[key],display[key]=o,nil
			end
			option("Spell","toggle","spell",5,true)
			option("Time","toggle","time",8,true,true)
			local percent=option("Percent","toggle","remaining",8.5,false)
			percent.disabled=function() return width.disabled() or style().castTime==false end
		else
			slider("Height","height",4,height,8,id=="hp" and 60 or 50).desc="ui.arena.bars.heightHint"
			local format = option("Format","select","format",5,id=="hp" and "percent" or "pair",true)
			format.values = formats
			local thousands = option("Thousands","toggle","format",5.5,false)
			thousands.name = "ui.unit_frames.thousands_separator"
			thousands.hidden = function() return format.get() ~= "full" end
			slider("Size","size",6,size,6,24)
			if id=="hp" then
				local name = option("Name","select","name",7,"fullName",true)
				name.values = choices({"fullName","none","spec"})
				name.get = function()
					local mode = style().hpName
					return (mode == "none" or mode == "spec") and mode or "fullName"
				end
			else
				local o=display.showSpecText
				o.disabled=function() return width.disabled() or style().hpName=="spec" end
				o.order=7
				o.desc="ui.arena.bars.specHint"
				text.showSpecText,display.showSpecText=o,nil
			end
		end
		local reset=option("Auto","execute","auto",cast and 9 or 8,nil)
		reset.get,reset.set=nil,nil
		reset.func=function() commit(id.."Width",nil,true) end
		reset.desc="ui.arena.bars.widthHint"
		sections[id] = {
			type="group", name="ui.arena.bars."..id, order=order, hidden=GladiusOnly,
			suiBorderless=true,
			suiBodyDisabled=function() return not enabled.get() or enabled.disabled() end,
			args={
				enabled=enabled,
				geometry=Panel("ui.size_and_position_890068de",1,geometry),
				text=Panel("ui.indicator_text_771c2829",2,text),
			},
		}
	end
	sections.targetHealth = {
		type="group", name="ui.arena.show_target", order=10, hidden=GladiusOnly,
		suiTitleAccent=true,
		args={enabled={
			type="toggle", name="ui.enable_a54eaf37", order=0,
			disabled=function() return InCombatLockdown() end,
			get=function() return style().showTarget == true end,
			set=function(_, value) commit("showTarget", value == true) end,
		}},
	}
	build("hp",2,25,11)
	build("mp",3,15,10)
	build("cast",4,18,10)

	local sampleColor = {0.24, 0.68, 0.98}
	local texture = Panel("",1,{
		barTexture={
			type="select", name="ui.arena.bars.texture", order=1, values=textures,
			suiFlagPathFn=function(key)
				local s = style()
				return module:GladiusTexture(key), s.barCustom and s.barColor or sampleColor
			end,
			get=function() return style().barTexture or "DEFAULT" end,
			set=function(_,v) commit("barTexture",v) end,
		},
	})
	local settings = Panel("ui.arena.fill_settings",2,{
		barOpacity={
			type="range", name="ui.arena.bars.opacity", order=2, min=0, max=100, step=1,
			get=function() return style().barOpacity or 100 end,
			set=function(_,v) commit("barOpacity",v) end,
		},
		barCustom={
			type="toggle", name="ui.arena.bars.custom", order=3,
			get=function() return style().barCustom == true end,
			set=function(_,v)
				if v and not style().barColor then style().barColor={0.18,0.78,0.32} end
				commit("barCustom",v,true)
			end,
		},
		barColor={
			type="color", name="ui.arena.bars.color", order=4,
			hidden=function() return not style().barCustom end,
			get=function() return unpack(style().barColor or {0.18,0.78,0.32}) end,
			set=function(_,r,g,b) commit("barColor",{r,g,b}) end,
		},
	})
	local fill = Panel("ui.arena.bars.fill",4,{
		showDarkBackground=display.showDarkBackground, texture=texture, settings=settings,
	})
	fill.suiBorderless = true
	fill.hidden = GladiusOnly
	return fill
end

local function RefreshArenaLayers()
	local layers = SarychUI.UnitFrameLayers
	if layers and layers.RefreshArenaEffects then layers:RefreshArenaEffects() end
end

local function ResetSection(key, db, kind)
	local defaults = SarychUI.defaults.profile.modules.arena
	local style = StyleSettings()
	local classic = kind == "classic"
	local rebuildIcons = false
	local function restore(target, source, fields)
		for _, field in ipairs(fields) do target[field] = source[field] end
	end
	local function resetStyle(fields) restore(style, defaults.styles[kind], fields) end
	if key == "displayBox" then
		restore(db, defaults, {"showCombatIndicator","rangeCheckEnabled","smoothBars"})
		RefreshArenaLayers()
		resetStyle({"scale","frameSpacing","showCastShield"})
		if classic then
			resetStyle({"fontSize","showSpecText"})
		else
			resetStyle({"showDarkBackground","showPets","showCastShieldIcon","colorProtectedCast",
				"barWidth","barTexture","barCustom","barColor"})
			style.barOpacity = 100 -- do not import legacy fills again
		end
	elseif key == "targetHealth" then
		resetStyle({"showTarget"})
	elseif key == "hp" then
		resetStyle({"hpEnabled","hpWidth","hpHeight","hpSize","hpFormat","hpThousands","hpName"})
	elseif key == "mp" then
		resetStyle({"mpEnabled","mpWidth","mpHeight","mpSize","mpFormat","mpThousands","showSpecText"})
	elseif key == "cast" then
		resetStyle({"castEnabled","castWidth","castBarHeight","castBarPos","castTextSize","castSpell","castTime","castPercent"})
	elseif key == "enemyAbilities" then
		local current = EnemySettings()
		local base = defaults.enemyAbilities.byStyle[kind]
		current.enabled, current.displayMode = true, base.displayMode
		restore(current.layout, base.layout, {"autoX","autoY","size","spacing","perRow",
			"cooldownEdge","largeSingleRow","desaturateOnCooldown"})
		if classic then DRSettings().size = current.layout.size end
		RefreshEnemyAbilities()
	elseif key == "diminishings" then
		local cfg = DRSettings()
		local base = defaults.diminishings.byStyle[kind]
		cfg.enabled, cfg.spacing = true, base.spacing
		cfg.x, cfg.y = base.x, base.y
		if cfg.side == "RIGHT" then
			cfg.x, cfg.y = classic and 2 or math.abs(base.x), 0
		end
		if classic then
			cfg.size = defaults.enemyAbilities.byStyle.classic.layout.size
			EnemySettings().layout.size = cfg.size
		end
		RefreshEnemyAbilities()
	elseif key == "sides" then
		rebuildIcons = not module:IsArenaRacialEnabled()
		SetDRDisplay("show")
		SetDRSide("LEFT")
		SetEnemySide("RIGHT")
		style.leftContent, style.rightPrimary, style.rightContent = nil, "racial", "enemyAbilities"
		RefreshEnemyAbilities()
		RefreshDR()
	elseif key == "trinketsBox" then
		db.Trinkets = db.Trinkets or {}
		rebuildIcons = db.Trinkets.enabled ~= defaults.Trinkets.enabled
		restore(db.Trinkets, defaults.Trinkets, {"enabled","desaturateOnCooldown"})
		if classic then restore(db.Trinkets, defaults.Trinkets, {"layout","spacing","scale"})
		else style.colorTrinket = nil end
	elseif key == "procTrinketsBlock" then
		db.procTrinkets = db.procTrinkets or {}
		restore(db.procTrinkets, defaults.procTrinkets, {"procIconMode","desaturateOnCooldown"})
		if classic then db.procTrinkets.layout = defaults.procTrinkets.layout end
	end
	if rebuildIcons and module.Trinkets then module.Trinkets:RefreshIcons() end
	module:ApplySettings()
	if key == "trinketsBox" and classic then module:UpdateTrinketArrangement() end
	module:UpdateTrinketCooldownColors()
	if SarychUI.ArenaPreview then SarychUI.ArenaPreview:ClearLiveValue() end
	NotifyArenaPreview()
	RefreshArenaOptions()
	if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
end

local function ResetAction(key, title)
	local function locked() return InCombatLockdown and InCombatLockdown() end
	return {
		type="execute", name="ui.common.reset", disabled=locked,
		suiButtonStyle={fitTextWidth=true, paddingX=8, compact=true},
		func=function()
			local db = GetDB()
			if not db or locked() then return end
			local kind = db.frameType
			local question = string.format(SarychUI:T("ui.nameplates.flexible.reset_confirm"), SarychUI:T(title))
			SarychUI:ShowReloadPopup(question, nil, function()
				if GetDB() == db and db.frameType == kind and not locked() then ResetSection(key, db, kind) end
			end)
		end,
	}
end

local function FeatureSwitch(key, settings)
	return {
		type="toggle", name="ui.enable_a54eaf37", order=0,
		get=function() return module:ArenaFeatureEnabled(key) end,
		disabled=function() return not module:ArenaFeatureAvailable(key) end,
		set=function(_, value)
			local cfg = settings()
			if not cfg or not module:ArenaFeatureAvailable(key) then return end
			cfg.enabled = value and true or false
			RefreshEnemyAbilities()
			RefreshDR()
			module:ApplyFrameSpacing()
			NotifyArenaPreview()
			if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
		end,
	}
end

local function ArrangeAppearance(page)
	local sections = page.args
	local display = sections.displayBox.args
	local toggles = sections.appearanceToggles.args
	local trinkets = sections.trinketsBox.args
	local procs = sections.procTrinketsBlock
	local fill = AddBarSections(sections, display)
	page.suiArenaSettingsSplit = true
	page._panelTree = {displayBox=true, hp=true, mp=true, cast=true, enemyAbilities=true}
	sections.arenaPreview = {
		type="description", order=0, width="full", name="", suiPreview="ArenaPreview",
	}
	local function section(title, order, groups)
		return {type="group", name=title, order=order, args=groups}
	end

	sections.appearanceToggles = nil
	display.protectedCastEffects.suiBorderless = true
	sections.displayBox = section("ui.appearance_c407960b", 1, {
		visibility=Panel("ui.arena.general",1,{
			showPets=display.showPets,
			classicSpec=toggles.classicSpec,
			combatIndicator=toggles.combatIndicator,
			rangeCheckEnabled=toggles.rangeCheckEnabled,
			smoothBars={
				type="toggle", name="ui.ufl.name", suiTooltip=function() return "ui.ufl.desc" end, order=4, width="full",
				get=function() local db=GetDB(); return not db or db.smoothBars ~= false end,
				set=function(_, value)
					local db=GetDB(); if not db then return end
					db.smoothBars = value == true
					RefreshArenaLayers()
					if not GladiusOnly() and StyleSettings().showTarget then module:ApplyGladiusStyle() end
				end,
			},
		}),
		protection=Panel("ui.arena.bars.protected",2,{
			showCastShield=display.showCastShield,
			protectedCastEffects=display.protectedCastEffects,
		}),
		geometry=Panel("ui.arena.bars.spacing",3,{
			scale=display.scale, classicFontSize=display.classicFontSize,
			frameSpacing=display.frameSpacing, barWidth=display.barWidth,
		}),
		fill=fill,
	})
	sections.sides = Panel("ui.arena.bars.sides",0.1,{
		diminishingDisplay=display.diminishingDisplay,
		rightPrimary=display.rightPrimary, additionalInfo=display.additionalInfo,
	})
	sections.sides.suiHeaderAction = ResetAction("sides", sections.sides.name)
	local enabled = trinkets.trinketEnabled
	enabled.name, enabled.order = "ui.enable_a54eaf37", 0
	local placement = Panel("ui.position_a70a9ff4",2,{
		trinketLayout=trinkets.trinketLayout, trinketSpacing=trinkets.trinketSpacing,
		trinketsScale=trinkets.trinketsScale,
	})
	placement.hidden = function() return not GladiusOnly() end
	sections.trinketsBox = section("ui.arena.bars.trinkets",6,{
		enabled=enabled,
		display=Panel("",1,{
			colorTrinket=trinkets.colorTrinket, trinketDesaturate=trinkets.trinketDesaturate,
		}),
		placement=placement,
	})
	sections.procTrinketsBlock = section("ui.options_8811f150aa",7,{
		display=Panel("ui.display_205c4b9e",1,procs.args),
	})
	sections.procTrinketsBlock.hidden = procs.hidden
	for key, item in pairs(sections) do
		if item.type == "group" and not item.inline then
			item.suiTabBarExtra = ResetAction(key, item.name)
			local toggle = item.args.enabled
			if toggle and not item.suiBodyDisabled then
				item.suiBodyDisabled = function() return not toggle.get() end
			end
		end
	end
end

local function HeaderLocked()
	local db = GetDB()
	return not db or not db.enabled or (InCombatLockdown and InCombatLockdown()) or false
end

local function TestAction(count)
	return {
		type="execute", name=tostring(count), suiFitText=true, disabled=HeaderLocked,
		suiTestActive=function() local db=GetDB(); return db and db.testMode==count end,
		func=function()
			if HeaderLocked() then return end
			local db = GetDB()
			if db.testMode == count then
				module:StopTestMode()
			else
				module:StartTestMode(count)
			end
			RefreshArenaOptions()
		end,
	}
end

local function ToggleMove()
	if HeaderLocked() then return end
	local db = GetDB()
	local moving = db.showDragFrame ~= 1
	db.showDragFrame = moving and 1 or 0
	module:ApplySettings()
	local panel = SarychUI.PositionDragPanel
	if panel then panel:Toggle("arenaContainer", moving) end
	RefreshArenaOptions()
end

-- Keep references held by the position editor and active trackers, but
-- never attach live settings to a mutable table in the defaults profile.
local function RestoreTable(target, defaults)
	for key in pairs(target) do
		if defaults[key] == nil then target[key] = nil end
	end
	for key, value in pairs(defaults) do
		if type(value) == "table" then
			if type(target[key]) ~= "table" then target[key] = {} end
			RestoreTable(target[key], value)
		else
			target[key] = value
		end
	end
end

local function ResetArena(db, kind)
	local modules = SarychUI.db.profile.modules
	local defaults = SarychUI.defaults.profile.modules
	local base = defaults.arena
	module:StopTestMode()
	if db.showDragFrame == 1 and SarychUI.PositionDragPanel then
		SarychUI.PositionDragPanel:Toggle("arenaContainer", false)
	end
	-- Resolve legacy slot choices before changing shared fallback values.
	local other = module:GetStyleSettings(kind == "classic" and "gladius" or "classic")
	if other.diminishingDisplay == nil then other.diminishingDisplay = db.diminishingDisplay end
	if not other.rightPrimary then
		other.rightPrimary = db.Trinkets and db.Trinkets.racialEnabled and "racial" or "none"
	end
	if not other.rightContent then
		other.rightContent = db.additionalInfo == "enemyAbilities" and "enemyAbilities"
			or (db.procTrinkets and db.procTrinkets.enabled and "procTrinkets" or "none")
	end
	RestoreTable(module:GetStyleSettings(kind), base.styles[kind])
	RestoreTable(module:GetEnemyAbilitySettings(kind), base.enemyAbilities.byStyle[kind])
	RestoreTable(module:GetDRSettings(kind), base.diminishings.byStyle[kind])
	for _, key in ipairs({"Trinkets","procTrinkets","timers"}) do
		db[key] = db[key] or {}
		RestoreTable(db[key], base[key])
	end
	for _, key in ipairs({"showCombatIndicator","rangeCheckEnabled","smoothBars","diminishingDisplay","additionalInfo",
		"showDragFrame","showGrid","testMode","arenaNumbers","arenaNumbersNameplates","arenaNumbersArenaFrames",
		"hideGroupRaidText","retab","hideArenaTeamCountText","showArenaTeamCountOnChange","arenaStartEnabled"}) do
		db[key] = base[key]
	end
	RefreshArenaLayers()
	-- Only these shared controls belong to the arena page.
	if modules.tools then
		modules.tools.enableArenaPointer = defaults.tools.enableArenaPointer
		modules.tools.enablePvpScoreboardClassNames = defaults.tools.enablePvpScoreboardClassNames
		module:ApplyArenaPointer()
		module:ApplyPvpScoreboardClassNames()
	end
	local floating = SarychUI.modules.floating_text
	if modules.floating_text and floating and floating.ApplyArenaAnnouncementFilter then
		modules.floating_text.hideArenaStartAnnouncement = defaults.floating_text.hideArenaStartAnnouncement
		floating:ApplyArenaAnnouncementFilter()
	end
	local cc = SarychUI.modules.cc
	if modules.cc and cc and cc.ApplyArenaCountdown then
		modules.cc.enableArenaCountdown = defaults.cc.enableArenaCountdown
		modules.cc.arenaCountdownOffset = defaults.cc.arenaCountdownOffset
		cc:ApplyArenaCountdown()
	end
	module:ApplyTeamCountFilter()
	if module.Trinkets then module.Trinkets:RefreshIcons() end
	module:ApplySettings()
	module:UpdateTrinketCooldownColors()
	RefreshEnemyAbilities()
	for _, name in ipairs({"ArenaPreview","ArenaNumbersPreview"}) do
		local preview = SarychUI[name]
		if preview then preview:ClearLiveValue(); preview:RefreshAll() end
	end
	RefreshArenaOptions()
	if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
end

local function ConfirmArenaReset()
	if HeaderLocked() then return end
	local db = GetDB()
	local kind = db.frameType or "classic"
	local label = kind == "gladius" and "Gladius" or SarychUI:T("ui.action_bars.blizzard_interface")
	local question = string.format(SarychUI:T("ui.arena.reset_all_confirm"), label)
	SarychUI:ShowReloadPopup(question, nil, function()
		if GetDB() == db and (db.frameType or "classic") == kind and not HeaderLocked() then
			ResetArena(db, kind)
		end
	end)
end

local function ArenaStartOptions()
	local floating, cc = SarychUI.modules.floating_text, SarychUI.modules.cc
	local function enabled()
		local db = GetDB()
		return db and db.arenaStartEnabled ~= false
	end
	local args = {
		enabled = {
			type = "toggle", name = "ui.enable_a54eaf37", order = 0, get = enabled,
			set = function(_, value)
				local db = GetDB()
				if not db then return end
				db.arenaStartEnabled = value and true or false
				if floating and floating.ApplyArenaAnnouncementFilter then floating:ApplyArenaAnnouncementFilter() end
				if cc and cc.ApplyArenaCountdown then cc:ApplyArenaCountdown() end
				RefreshArenaOptions()
			end,
		},
	}
	if floating and floating.GetArenaAnnouncementOptions then
		local spam = floating:GetArenaAnnouncementOptions(1)
		local toggle = spam.args.hideArenaStartAnnouncement
		spam.name, spam.suiHeaderToggleKey = "ui.arena.reduce_spam", "hideArenaStartAnnouncement"
		spam.suiBorderless = true
		spam.suiBodyDisabled = function() return not toggle.get() end
		toggle.name = "ui.enable_a54eaf37"
		spam.args.description = {
			type = "description", name = toggle.desc, order = 2, width = "full",
			suiInformationNote = true, suiNoteColor = "textDim",
		}
		args.spam = spam
	end
	if cc and cc.GetArenaCountdownOptions then
		args.doors = cc:GetArenaCountdownOptions()
	end
	return {
		type = "group", name = "ui.floating_text.arena_start", order = 8, suiBorderless = true,
		suiBodyDisabled = function() return not enabled() end, args = args,
	}
end

function module:GetOptions()
    local options = {
		type = "group",
		name = "ui.arena_cada76b8",
		desc = "ui.arena_frame_settings_aca20932",
		childGroups = "tab",
		args = {
			general = {
				type = "group",
				name = L and L["General"] or "ui.general_b250a3d6",
				order = 1,
				args = {
					enabled = {
						suiModuleEnable = true,
						type = "toggle",
						name = L and (L["Enable_Module"] or SarychUI:T("ui.enable_module_b623b573")) or SarychUI:T("ui.enable_module_b623b573"),
						desc = "ui.enable_or_disable_the_module_ce99024f",
						order = 1,
						width = "full",
						get = function()
							local db = GetDB()
							return db and db.enabled or false
						end,
						set = function(_, value)
							local db = GetDB()
							if db then
								if not value and db.showDragFrame == 1 then ToggleMove() end
								module:SetEnabled(value)
							end
						end,
					},
					arenaExtraTitle = {
						type = "header", name = "ui.arena.extra_title", order = -0.5, suiTitleAccent = true,
					},
					arenaExtraPreview = {
						type = "description",
						name = "",
						order = 0,
						width = "full",
						suiPreview = "ArenaNumbersPreview",
					},
					arenaNumbers = {
						type = "toggle",
						name = "ui.text_2d6755b7",
						desc = "ui.arena1_5_7d808d75",
						order = 1,
						width = "full",
						suiPreviewKey = "arenaNumbers",
						get = function()
							local db = GetDB()
							return db and (db.arenaNumbers == 1 or db.arenaNumbers == true)
						end,
						set = function(_, value)
							local db = GetDB(); if not db then return end
							db.arenaNumbers = value and 1 or 0
							local m = SarychUI.modules[moduleName]
							if m and m.UpdateArenaNameplates then m:UpdateArenaNameplates() end
							NotifyArenaPreview("arenaNumbers", value and 1 or 0)
							RefreshArenaOptions()
						end,
					},
					arenaNumbersNameplates = {
						type = "toggle",
						name = "ui.text_64c22039",
						desc = "ui.arena1_5_090f985d",
						order = 2,
						width = "full",
						suiPreviewKey = "arenaNumbersNameplates",
						disabled = function()
							local db = GetDB()
							return not (db and (db.arenaNumbers == 1 or db.arenaNumbers == true))
						end,
						get = function()
							local db = GetDB()
							return db and (db.arenaNumbersNameplates == nil
								or db.arenaNumbersNameplates == 1 or db.arenaNumbersNameplates == true)
						end,
						set = function(_, value)
							local db = GetDB(); if not db then return end
							db.arenaNumbersNameplates = value and 1 or 0
							local m = SarychUI.modules[moduleName]
							if m and m.UpdateArenaNameplates then m:UpdateArenaNameplates() end
							NotifyArenaPreview("arenaNumbersNameplates", value and 1 or 0)
						end,
					},
					arenaNumbersArenaFrames = {
						type = "toggle",
						name = "ui.text_339d1836",
						desc = "ui.text_fc7f8c42",
						order = 3,
						width = "full",
						suiPreviewKey = "arenaNumbersArenaFrames",
						disabled = function()
							local db = GetDB()
							return not (db and (db.arenaNumbers == 1 or db.arenaNumbers == true))
						end,
						get = function()
							local db = GetDB()
							return db and (db.arenaNumbersArenaFrames == nil
								or db.arenaNumbersArenaFrames == 1 or db.arenaNumbersArenaFrames == true)
						end,
						set = function(_, value)
							local db = GetDB(); if not db then return end
							db.arenaNumbersArenaFrames = value and 1 or 0
							local m = SarychUI.modules[moduleName]
							if m and m.UpdateArenaNameplates then m:UpdateArenaNameplates() end
							NotifyArenaPreview("arenaNumbersArenaFrames", value and 1 or 0)
						end,
					},
					retabBox = {
						type = "group",
						name = "ui.tab_retargeting_0985137c",
						desc = "ui.added_by_request_hannahmckay_c26de524",
						order = 3,
						inline = true,
						args = {
							retab = {
								type = "toggle",
								name = "ui.enable_a54eaf37",
								desc = "ui.arena.tab_binding_description",
								order = 1,
								width = "full",
								get = function()
									local db = GetDB()
									return db and (db.retab == 1 or db.retab == true)
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.retab = value and 1 or 0
									local m = SarychUI.modules[moduleName]
									if m and m.UpdateRetab then
										m:UpdateRetab()
									end
								end,
							},
						},
					},
					hideGroupRaidBox = {
						type = "group",
						name = "ui.hide_party_raid_text_cfcf6ed3",
						order = 2,
						inline = true,
						args = {
							groupTitlesPreview = {
								type = "description",
								name = "",
								order = 0,
								width = "full",
								suiPreview = "ArenaGroupTitlesPreview",
							},
							hideGroupRaidText = {
								type = "toggle",
								name = "ui.enable_a54eaf37",
								desc = "ui.on_arena_hides_the_party_and_raid_labels_above_u_c1060b99",
								order = 1,
								width = "full",
								suiPreviewKey = "hideGroupRaidText",
								get = function()
									local db = GetDB()
									return db and (db.hideGroupRaidText == 1 or db.hideGroupRaidText == true)
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.hideGroupRaidText = value and 1 or 0
									local arenaModule = SarychUI.modules and SarychUI.modules.arena
									if arenaModule and arenaModule.UpdateGroupTitles then
										arenaModule:UpdateGroupTitles()
									end
									NotifyArenaPreview("hideGroupRaidText", value and 1 or 0)
								end,
							},
						},
					},
					pvpScoreboardBox = {
						type = "group",
						name = "ui.class_colored_names_in_the_pvp_scoreboard_a8d2a85c",
						order = 5,
						inline = true,
						disabled = function()
							local db = GetToolsDB()
							return not (db and db.enabled == true)
						end,
						args = {
							enablePvpScoreboardClassNames = {
								type = "toggle",
								name = "ui.enable_a54eaf37",
								desc = "ui.colors_player_names_by_class_on_the_battleground_7bf9a828",
								order = 1,
								width = "full",
								get = function()
									local db = GetToolsDB()
									return db and (db.enablePvpScoreboardClassNames == 1 or db.enablePvpScoreboardClassNames == true)
								end,
								set = function(_, value)
									local db = GetToolsDB(); if not db then return end
									db.enablePvpScoreboardClassNames = value and 1 or 0
									local toolsModule = SarychUI.modules and SarychUI.modules
									if toolsModule and SarychUI.modules.arena.ApplyPvpScoreboardClassNames then
										SarychUI.modules.arena:ApplyPvpScoreboardClassNames()
									end
								end,
							},
						},
					},
					arenaPointsBox = {
						type = "group",
						name = "ui.tinterface_pvpframe_pvp_arenapoints_icon_15_4_15_0a51d461",
						order = 6,
						inline = true,
						disabled = function()
							local db = GetToolsDB()
							return not (db and db.enabled == true)
						end,
						args = {
							enableArenaPointer = {
								type = "toggle",
								name = "ui.enable_a54eaf37",
								desc = "ui.next_to_your_team_rating_on_the_pvp_tab_shows_ho_5a06b2d9",
								order = 1,
								width = "full",
								suiHelpIcon = true,
								get = function()
									local db = GetToolsDB()
									return db and (db.enableArenaPointer == 1 or db.enableArenaPointer == true)
								end,
								set = function(_, value)
									local db = GetToolsDB(); if not db then return end
									db.enableArenaPointer = value and 1 or 0
									local toolsModule = SarychUI.modules and SarychUI.modules
									if toolsModule and SarychUI.modules.arena.ApplyArenaPointer then
										SarychUI.modules.arena:ApplyArenaPointer()
									end
									RefreshArenaOptions()
								end,
							},
						},
					},
					frameAppearance = Panel("ui.text_72c0780f", -1, {
						frameType = {
							type = "select", name = "ui.arena.choose_style", order = 1, width = "full",
							values = {
								classic = "|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
								gladius = "Gladius",
							},
							get = function()
								local db = GetDB()
								return db and db.frameType or "classic"
							end,
							set = function(_, value)
								local db = GetDB()
								if not db or (value ~= "classic" and value ~= "gladius") then return end
								if db.frameType == value then return end
								if db.showDragFrame == 1 then
									if HeaderLocked() then return end
									ToggleMove()
								end
								module:GetStyleSettings(value)
								module:GetEnemyAbilitySettings(value)
								module:GetDRSettings(value)
								local previous = db.frameType or "classic"
								db.frameType = value
								RefreshArenaOptions()
								SarychUI:ShowReloadPopup(SarychUI:T("ui.options_486b12a88c"), function()
									db.frameType = previous
									RefreshArenaOptions()
								end)
							end,
						},
					}),
				},
			},
			appearance = {
				type = "group",
				name = "ui.settings_985b5e0f",
				order = 2,
				childGroups = "tree",
				suiTwoPane = true, suiTitleAccent = true, suiShowEnabledState = true,
				suiListSort = "order",
				disabled = function()
					local db = GetDB()
					return not (db and db.enabled)
				end,
				args = {
					procTrinketsBlock = {
						type = "group",
						name = "",
						order = 0.8,
						inline = true,
						hidden = function()
							local db = GetDB()
							return not ProcTrinketsSelected()
						end,
						args = {
							procTrinkets = {
								type = "toggle", name = "ui.text_156d0d90",
								order = 1, width = "full",
								hidden = function()
									local db = GetDB()
									return true
								end,
								get = function()
									local db = GetDB()
									return db and db.procTrinkets and db.procTrinkets.enabled == true
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.procTrinkets = db.procTrinkets or {}
									db.procTrinkets.enabled = value and true or false
									if module.ProcTrinkets then module.ProcTrinkets:Refresh() end
									NotifyArenaPreview()
									RefreshArenaOptions()
								end,
							},
							procTrinketLayout = {
								type = "select", name = "ui.text_f9374155",
								order = 2, width = "full",
								values = { ROW = SarychUI:T("ui.options_71d6dac6f6"), COLUMN = SarychUI:T("ui.options_388892be39"), __order = { "ROW", "COLUMN" } },
								hidden = function()
									local db = GetDB()
									return not db or db.frameType ~= "classic" or not ProcTrinketsSelected()
								end,
								get = function()
									local db = GetDB()
									return db and db.procTrinkets and db.procTrinkets.layout or "ROW"
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.procTrinkets = db.procTrinkets or {}
									db.procTrinkets.layout = value == "COLUMN" and "COLUMN" or "ROW"
									module:ApplyFrameSpacing()
									if module.ProcTrinkets then module.ProcTrinkets:Refresh() end
									RefreshEnemyAbilities()
									RefreshDR()
									NotifyArenaPreview()
								end,
							},
							procTrinketDesaturate = {
								type = "toggle", name = "ui.text_3fda5970",
								order = 4, width = "full",
								hidden = function()
									return not ProcTrinketsSelected()
								end,
								get = function()
									local db = GetDB()
									return db and db.procTrinkets and db.procTrinkets.desaturateOnCooldown == true
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.procTrinkets = db.procTrinkets or {}
									db.procTrinkets.desaturateOnCooldown = value and true or false
									if module.ProcTrinkets then module.ProcTrinkets:Refresh() end
									NotifyArenaPreview()
								end,
							},
							procTrinketIcon = {
								type = "select", name = "ui.text_00fc77cd",
								order = 3, width = "full",
								values = { PROC = SarychUI:T("ui.options_9ef8b7f5c9"), ITEM = SarychUI:T("ui.options_7a95f3e4b5"),
									__order = { "PROC", "ITEM" } },
								hidden = function()
									return not ProcTrinketsSelected()
								end,
								get = function()
									local db = GetDB()
									return db and db.procTrinkets and db.procTrinkets.procIconMode or "PROC"
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.procTrinkets = db.procTrinkets or {}
									db.procTrinkets.procIconMode = value == "ITEM" and "ITEM" or "PROC"
									if module.ProcTrinkets then module.ProcTrinkets:Refresh() end
									NotifyArenaPreview()
								end,
							},
						},
					},
					appearanceToggles = {
						type = "group",
						name = "",
						order = 0.9,
						inline = true,
						args = {
							combatIndicator = {
								type = "toggle", name = "ui.combat_indicator_302a8b8d",
								order = 1, width = "full",
								get = function()
									local db = GetDB()
									return db and db.showCombatIndicator == true
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.showCombatIndicator = value and true or false
									module:UpdateArenaCombatIndicators()
									NotifyArenaPreview()
								end,
							},

							classicSpec = {
								type = "toggle", name = "ui.text_be9ed157",
								order = 2, width = "full",
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "classic" end,
								get = function()
									local style = module:GetStyleSettings("classic")
									return style and style.showSpecText == true
								end,
								set = function(_, value)
									local style = module:GetStyleSettings("classic"); if not style then return end
									style.showSpecText = value and true or false
									module:UpdateClassicSpecVisuals()
									NotifyArenaPreview()
								end,
							},
							rangeCheckEnabled = {
								type = "toggle",
								name = "ui.text_8d859025",
								desc = "ui.text_1bd5830a",
								order = 3, width = "full",
								get = function()
									local db = GetDB()
									return not db or db.rangeCheckEnabled ~= false
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.rangeCheckEnabled = value and true or false
									if module.ApplySettings then module:ApplySettings() end
									if SarychUI.UnitFrameRange then SarychUI.UnitFrameRange:Refresh() end
									NotifyArenaPreview("rangeCheckEnabled", db.rangeCheckEnabled)
								end,
							},
						},
					},
					displayBox = {
						type = "group",
						name = "ui.display_205c4b9e",
						order = 1,
						inline = true,
						args = {
							showDarkBackground = {
								type = "toggle", name = "ui.arena.dark_background", order = 0.1, width = "full",
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "gladius" end,
								get = function() return module:GetStyleSettings("gladius").showDarkBackground ~= false end,
								set = function(_, value)
									module:GetStyleSettings("gladius").showDarkBackground = value and true or false
									module:UpdateGladiusVisuals()
									NotifyArenaPreview()
								end,
							},
							showCastShield = {
								type = "toggle", name = "ui.arena.protected_cast_texture", order = 0.2, width = "full",
								get = function() return module:GetStyleSettings().showCastShield ~= false end,
								set = function(_, value)
									module:GetStyleSettings().showCastShield = value and true or false
									module:UpdateGladiusVisuals()
									module:UpdateClassicCastShields()
									NotifyArenaPreview()
									RefreshArenaOptions()
								end,
							},
							protectedCastEffects = {
								type = "group", name = "", order = 0.3, inline = true,
								hidden = function()
									local db = GetDB()
									return not db or db.frameType ~= "gladius"
										or module:GetStyleSettings("gladius").showCastShield == false
								end,
								args = {
									showCastShieldIcon = {
										type = "toggle", name = "ui.arena.protected_cast_icon_shield", order = 1, width = "full",
										get = function() return module:GetStyleSettings("gladius").showCastShieldIcon ~= false end,
										set = function(_, value)
											module:GetStyleSettings("gladius").showCastShieldIcon = value and true or false
											module:UpdateGladiusVisuals()
											NotifyArenaPreview()
										end,
									},
									colorProtectedCast = {
										type = "toggle", name = "ui.arena.protected_cast_silver_bar", order = 2, width = "full",
										get = function() return module:GetStyleSettings("gladius").colorProtectedCast ~= false end,
										set = function(_, value)
											module:GetStyleSettings("gladius").colorProtectedCast = value and true or false
											module:UpdateGladiusVisuals()
											NotifyArenaPreview()
										end,
									},
								},
							},
							scale = {
								type = "range",
								name = "ui.frame_scale_6bfd4954",
								desc = "ui.changes_the_scale_of_enemy_arena_frames_deae5396",
								order = 1,
								min = 0.5,
								max = 2.0,
								step = 0.01,
								isPercent = false,
								width = "full",
								get = function()
									local style = StyleSettings()
									return style and (style.scale or 1.0) or 1.0
								end,
								set = function(_, value)
									local m = SarychUI.modules[moduleName]
									if m and m.SetScale then
										m:SetScale(value)
									end
									NotifyArenaPreview("scale", value)
								end,
							},
							classicFontSize = {
							type = "range", name = "ui.arena_classic_font_size",
							order = 1.25, min = 6, max = 20, step = 1, width = "full",
							hidden = function() local db = GetDB(); return not db or db.frameType ~= "classic" end,
							get = function() return module:GetStyleSettings("classic").fontSize or 10 end,
							set = function(_, value)
							module:GetStyleSettings("classic").fontSize = value
							module:UpdateClassicFontSize()
							NotifyArenaPreview()
							end,
							},
							frameSpacing = {
								type = "range",
								name = "ui.text_227a2839",
								desc = "ui.text_a93804a3",
								order = 1.5,
								min = 0, max = 60, step = 1,
								width = "full",
								suiPreviewKey = "frameSpacing",
								get = function()
									local style = StyleSettings()
									return style and (style.frameSpacing or 40) or 40
								end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.frameSpacing = value
									if module.ApplyFrameSpacing then module:ApplyFrameSpacing() end
									NotifyArenaPreview("frameSpacing", value)
								end,
							},
							barWidth = {
								type = "range", name = "ui.text_51274595",
								order = 1.6, min = 80, max = 300, step = 1, width = "full",
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "gladius" end,
								suiPreviewKey = "barWidth",
								get = function() local style = StyleSettings(); return style and style.barWidth or 165 end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.barWidth = value
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("barWidth", value)
								end,
							},
							castBarHeight = {
								type = "range", name = "ui.text_db155dc0",
								order = 1.7, min = 12, max = 30, step = 1, width = "full",
								hidden = function()
									local db, style = GetDB(), StyleSettings()
									return not db or db.frameType ~= "gladius" or (style and style.castBarPos == "LEFT")
								end,
								suiPreviewKey = "castBarHeight",
								get = function() local style = StyleSettings(); return style and style.castBarHeight or 18 end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.castBarHeight = value
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("castBarHeight", value)
								end,
							},
							castBarHeightLeft = {
								type = "range", name = "ui.text_db155dc0",
								order = 1.7, min = 12, max = 40, step = 1, width = "full",
								hidden = function()
									local db, style = GetDB(), StyleSettings()
									return not db or db.frameType ~= "gladius" or not style or style.castBarPos ~= "LEFT"
								end,
								suiPreviewKey = "castBarHeight",
								get = function() local style = StyleSettings(); return style and style.castBarHeight or 18 end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.castBarHeight = value
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("castBarHeight", value)
								end,
							},
							castBarPos = {
								type = "select", name = "ui.text_a7a1a357",
								order = 1.75, width = "full",
								values = { CENTER = SarychUI:T("ui.options_957dfa1dec"), LEFT = SarychUI:T("ui.options_4af2530fc3") },
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "gladius" end,
								suiPreviewKey = "castBarPos",
								get = function() local style = StyleSettings(); return style and style.castBarPos or "CENTER" end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.castBarPos = value == "LEFT" and "LEFT" or "CENTER"
									if style.castBarPos == "CENTER" then
										style.castBarHeight = math.min(30, tonumber(style.castBarHeight) or 18)
									end
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("castBarPos", style.castBarPos)
									NotifyArenaPreview("castBarHeight", style.castBarHeight)
									RefreshArenaOptions()
								end,
							},
							diminishingDisplay = {
								type = "select", name = "ui.text_71cc30ee",
								order = 1.76, width = "full",
								disabled = function()
									local db = GetDB()
									local style = db and StyleSettings()
									return style and style.castEnabled ~= false and style.castBarPos == "LEFT"
								end,
								values = LeftContentValues,
								get = function()
									local db = GetDB()
									if db and db.frameType == "gladius" then
										return module:GetGladiusLeftContent(true)
									end
									return module:GetClassicLeftContent()
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									if value == "diminishings" and not DRExtensionEnabled() then return end
									local wasLeftDR = module:DRSlotSelected() and DRSide() == "LEFT"
									local style = StyleSettings()
									local wasRightProc = db.frameType == "gladius"
										and module:GetGladiusRightContent() == "procTrinkets"
										or db.frameType == "classic" and module:GetClassicRightContent() == "procTrinkets"
									style.leftContent = value == "procTrinkets" and "procTrinkets" or "none"
									if value == "procTrinkets" then
										if style.rightPrimary == "procTrinkets" then style.rightPrimary = "none" end
										if wasRightProc then style.rightContent = "none" end
									end
									if value == "diminishings" and DRExtensionEnabled() then
										local wasRight = module:DRSlotSelected() and DRSide() == "RIGHT"
										SetDRDisplay("show")
										SetDRSide("LEFT")
										if wasRight then StyleSettings().rightContent = "none" end
									elseif wasLeftDR then
										SetDRDisplay("none")
									end
									RefreshDR()
									RefreshEnemyAbilities()
									module:ApplyFrameSpacing()
									if module.ProcTrinkets then module.ProcTrinkets:Refresh() end
									NotifyArenaPreview()
									RefreshArenaOptions()
								end,
							},
							rightPrimary = {
								type = "select", name = "ui.1_fa8032e1",
								order = 1.765, width = "full",
								values = PrimaryContentValues,
								get = function()
									local db = GetDB()
									return db and db.frameType == "gladius"
										and module:GetGladiusPrimaryContent() or module:GetClassicPrimaryContent()
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									local style = StyleSettings(); if not style then return end
									local wasRightProc = db.frameType == "gladius"
										and module:GetGladiusRightContent() == "procTrinkets"
										or db.frameType == "classic" and module:GetClassicRightContent() == "procTrinkets"
									if not PrimaryContentValues()[value] then return end
									style.rightPrimary = (value == "racial" or value == "procTrinkets") and value or "none"
									if style.rightPrimary == "procTrinkets" then
										db.procTrinkets = db.procTrinkets or {}
										if style.leftContent == "procTrinkets" then
											style.leftContent = "none"
										end
										if wasRightProc then style.rightContent = "none" end
									end
									if module.Trinkets then module.Trinkets:RefreshIcons() end
									if db.testMode and db.testMode > 0 then
										module:ShowTestTrinkets(db.testMode, db.Trinkets)
									end
									if module.ApplySettings then module:ApplySettings() end
									local abilities = SarychUI.extensions and SarychUI.extensions.party_abilities
									if abilities and abilities.RefreshConfig then abilities:RefreshConfig() end
									NotifyArenaPreview()
									RefreshArenaOptions()
								end,
							},
							additionalInfo = {
								type = "select", name = "ui.2_bee6348d",
								order = 1.77, width = "full",
								values = RightContentValues,
								get = function()
									local db = GetDB()
									if db and db.frameType == "gladius" then
										return module:GetGladiusRightContent()
									end
									return module:GetClassicRightContent()
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									local style = StyleSettings()
									if not RightContentValues()[value] then return end
									local wasRightDR = module:DRSlotSelected() and DRSide() == "RIGHT"
									style.rightContent = (value == "enemyAbilities" or value == "procTrinkets") and value or "none"
									if value == "diminishings" and DRExtensionEnabled() then
										SetDRDisplay("show")
										SetDRSide("RIGHT")
									elseif wasRightDR then
										SetDRDisplay("none")
									end
									if style.rightContent == "procTrinkets" then
										if style.rightPrimary == "procTrinkets" then style.rightPrimary = "none" end
										if style.leftContent == "procTrinkets" then style.leftContent = "none" end
									end
									if style.rightContent == "enemyAbilities" then SetEnemySide("RIGHT") end
									RefreshEnemyAbilities()
									RefreshDR()
									module:ApplyFrameSpacing()
									if module.ProcTrinkets then module.ProcTrinkets:Refresh() end
									NotifyArenaPreview()
									RefreshArenaOptions()
								end,
							},
							castTextSize = {
								type = "range", name = "ui.text_73237e89",
								order = 1.8, min = 1, max = 20, step = 1, width = "full",
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "gladius" end,
								suiPreviewKey = "castTextSize",
								get = function() local style = StyleSettings(); return style and style.castTextSize or 10 end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.castTextSize = value
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("castTextSize", value)
								end,
							},
							showSpecText = {
								type = "toggle", name = "ui.text_6b248c95",
								order = 1.9, width = "full",
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "gladius" end,
								suiPreviewKey = "showSpecText",
								get = function() local style = StyleSettings(); return not style or style.showSpecText ~= false end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.showSpecText = value and true or false
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("showSpecText", style.showSpecText)
								end,
							},
							showPets = {
								type = "toggle", name = "ui.pets_61161ec5",
								order = 1.95, width = "full",
								hidden = function() local db = GetDB(); return not db or db.frameType ~= "gladius" end,
								suiPreviewKey = "showPets",
								get = function() local style = StyleSettings(); return not style or style.showPets ~= false end,
								set = function(_, value)
									local style = StyleSettings(); if not style then return end
									style.showPets = value and true or false
									if module.ApplySettings then module:ApplySettings() end
									NotifyArenaPreview("showPets", style.showPets)
								end,
							},
						},
					},
					trinketsBox = {
						type = "group",
						name = "ui.display_205c4b9e",
						order = 3,
						inline = true,
						args = {
							colorTrinket = {
								type="toggle", name="ui.arena.bars.trinket", desc="ui.arena.bars.trinketHint",
								order=1.1, width="full",
								hidden=function() local db=GetDB() return not db or db.frameType~="gladius" end,
								disabled=function() local db=GetDB() return not (db and db.Trinkets and db.Trinkets.enabled) end,
								get=function() return StyleSettings().colorTrinket==true end,
								set=function(_,v)
									local db = GetDB()
									if not db or GladiusOnly() then return end
									db.Trinkets = db.Trinkets or {}
									if v or StyleSettings().colorTrinket then db.Trinkets.desaturateOnCooldown=false end
									StyleSettings().colorTrinket=v
									RefreshArenaOptions()
									module:UpdateTrinketCooldownColors()
									NotifyArenaPreview()
								end,
							},
							trinketEnabled = {
								type = "toggle",
								name = "ui.text_4a86d52f",
								desc = "ui.text_ffeaf14e",
								order = 1,
								width = "full",
								get = function()
									local db = GetDB()
									return db and db.Trinkets and db.Trinkets.enabled or false
								end,
								set = function(_, value)
									local db = GetDB()
									if not db then return end
									db.Trinkets = db.Trinkets or {}
									db.Trinkets.enabled = value and true or false
									local m = SarychUI.modules[moduleName]
									if m and m.ApplySettings then
										m:ApplySettings()
									end
									if m and m.Trinkets then m.Trinkets:RefreshIcons() end
									NotifyArenaPreview("trinketEnabled", value and true or false)
									RefreshArenaOptions()
									if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
								end,
							},
							trinketLayout = {
								type = "select", name = "ui.text_f8a147f1",
								order = 2.1, width = "full",
								values = { ROW = SarychUI:T("ui.options_71d6dac6f6"), COLUMN = SarychUI:T("ui.options_388892be39"),
									__order = { "ROW", "COLUMN" } },
								hidden = function()
									local db = GetDB()
									local tr = db and db.Trinkets
									return not db or db.frameType ~= "classic" or not tr
										or not tr.enabled or not module:IsArenaRacialEnabled()
								end,
								get = function()
									local db = GetDB()
									return db and db.Trinkets and db.Trinkets.layout == "COLUMN" and "COLUMN" or "ROW"
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.Trinkets = db.Trinkets or {}
									db.Trinkets.layout = value == "COLUMN" and "COLUMN" or "ROW"
									module:UpdateTrinketArrangement()
									NotifyArenaPreview()
								end,
							},
							trinketSpacing = {
								type = "range", name = "ui.text_728bf07d",
								order = 2.2, width = "full", min = 0, max = 30, step = 1,
								hidden = function()
									local db = GetDB()
									local tr = db and db.Trinkets
									return not db or db.frameType ~= "classic" or not tr
										or not tr.enabled or not module:IsArenaRacialEnabled()
								end,
								get = function()
									local db = GetDB()
									return db and db.Trinkets and tonumber(db.Trinkets.spacing) or 5
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.Trinkets = db.Trinkets or {}
									db.Trinkets.spacing = tonumber(value) or 5
									module:UpdateTrinketArrangement()
									NotifyArenaPreview()
								end,
							},
							trinketsScale = {
								type = "range",
								name = "ui.icon_scale_f9e60300",
								desc = "ui.changes_the_scale_of_trinket_and_racial_ability__0874beee",
								order = 3,
								min = 0.5,
								max = 2.0,
								step = 0.01,
								width = "full",
								hidden = function() local db = GetDB(); return db and db.frameType == "gladius" end,
								suiPreviewKey = "trinketsScale",
								get = function()
									local db = GetDB()
									return db and db.Trinkets and (db.Trinkets.scale or 1.0) or 1.0
								end,
								set = function(_, value)
									local db = GetDB()
									if not db then return end
									db.Trinkets = db.Trinkets or {}
									db.Trinkets.scale = tonumber(value) or 1.0
									local m = SarychUI.modules[moduleName]
									if m and m.ApplySettings then
										m:ApplySettings()
									end
									if m and m.Trinkets then m.Trinkets:RefreshIcons() end
									NotifyArenaPreview("trinketsScale", nil, true)
								end,
							},
							trinketDesaturate = {
								type = "toggle", name = "ui.text_3fda5970",
								order = 4, width = "full",
								get = function()
									local db = GetDB()
									if not GladiusOnly() and StyleSettings().colorTrinket then return false end
									return db and db.Trinkets and db.Trinkets.desaturateOnCooldown == true
								end,
								set = function(_, value)
									local db = GetDB(); if not db then return end
									db.Trinkets = db.Trinkets or {}
									db.Trinkets.desaturateOnCooldown = value and true or false
									if value and not GladiusOnly() then StyleSettings().colorTrinket=false end
									RefreshArenaOptions()
									if module.UpdateTrinketCooldownColors then module:UpdateTrinketCooldownColors() end
									NotifyArenaPreview()
									local preview = SarychUI.PartyAbilitiesPreview
									if preview and preview.RefreshAll then preview:RefreshAll() end
								end,
							},
						},
					},
				},
			},

		},
	}
	-- The module adapter adds its switch at the far right. Extras run right to left.
	options.suiTabBarExtras = {
		{
			type="execute", name="ui.plates_auras.reset_all", disabled=HeaderLocked, func=ConfirmArenaReset,
			suiButtonStyle={fitTextWidth=true, paddingX=8, compact=true},
		},
		{
			type="execute", name="ui.arena.move", disabled=HeaderLocked, func=ToggleMove,
			desc="ui.show_a_green_frame_to_drag_the_arena_container_340acd5f",
			suiButtonStyle={fitTextWidth=true, paddingX=10, compact=true, borderGlow=true,
				borderGlowColor={0.2,1,0.35,0.4}, leadingPlus={color={0.2,1,0.35,0.95}}},
		},
		TestAction(5), TestAction(3), TestAction(2),
	}
	local extraArgs = options.args.general.args
	extraArgs.arenaNumbers.name = SarychUI:T("ui.enable_a54eaf37")
	extraArgs.arenaNumbersNameplates.name = SarychUI:T("ui.options_f0b3349772")
	extraArgs.arenaNumbersArenaFrames.name = SarychUI:T("ui.options_3bcbea5a03")
	extraArgs.arenaNumbersBox = {
		type = "group",
		name = "ui.text_2d6755b7",
		order = 1,
		inline = true,
		suiThreeCol = true,
		args = {
			arenaNumbers = extraArgs.arenaNumbers,
			arenaNumbersNameplates = extraArgs.arenaNumbersNameplates,
			arenaNumbersArenaFrames = extraArgs.arenaNumbersArenaFrames,
		},
	}
	extraArgs.arenaNumbers = nil
	extraArgs.arenaNumbersNameplates = nil
	extraArgs.arenaNumbersArenaFrames = nil
	extraArgs.hideGroupRaidBox.args.groupTitlesPreview = nil
	if module.ArenaTimers then extraArgs.arenaTimers = module.ArenaTimers:GetOptions() end
	local numberOptions = extraArgs.arenaNumbersBox.args
	extraArgs.arenaNumbersBox.desc = SarychUI:T("ui.options_6628847c23")
	for _, option in pairs(numberOptions) do
		option.desc = nil
		option.suiHelpIcon = nil
	end
	numberOptions.arenaNumbers.desc = SarychUI:T("ui.enable_a54eaf37")
	extraArgs.arenaNumbersBox.suiHelpIcon = true
	for _, entry in ipairs({
		{ "hideGroupRaidBox", "hideGroupRaidText" },
		{ "retabBox", "retab" },
		{ "pvpScoreboardBox", "enablePvpScoreboardClassNames" },
		{ "arenaPointsBox", "enableArenaPointer" },
	}) do
		local box = extraArgs[entry[1]]
		local option = box.args[entry[2]]
		box.desc = option.desc
		box.suiHelpIcon = true
		option.desc = SarychUI:T("ui.enable_a54eaf37")
		option.suiHelpIcon = nil
	end
	local appearance = options.args.appearance.args
	appearance.enemyAbilities = {
		type = "group", name = "ui.text_b0df4811", order = 8,
		args = {
			enabled = FeatureSwitch("enemyAbilities", EnemySettings),
			display = {
				type = "select", name = function() return L["PA_Content"] end, order = 2,
				values = { all = SarychUI:T("ui.options_deb9e5d902"), cooldown = L["PA_CooldownAbilities"],
					__order = { "all", "cooldown" } },
				get = function()
					local settings = EnemySettings()
					return settings and settings.displayMode or "cooldown"
				end,
				set = function(_, value)
					local settings = EnemySettings()
					if not settings then return end
					settings.displayMode = value
					RefreshEnemyAbilities()
					RefreshArenaOptions()
				end,
			},
			controls = { type = "group", inline = true, name = "", order = 3, suiTwoCol = true,
				args = {
					x = EnemyRange("x", "PA_OffsetX", -150, 150, 3),
					y = EnemyRange("y", "PA_OffsetY", -150, 150, 4),
					spacing = EnemyRange("spacing", "PA_Spacing", 0, 30, 5),
					perRow = EnemyRange("perRow", "PA_PerRow", 1, 20, 6),
					size = EnemyRange("size", "PA_Size", 12, 128, 7),
					largeSingleRow = {
						type = "toggle", name = "ui.text_cb5f2672", order = 8,
						desc = "ui.text_8f1fd093",
						width = "full",
						get = function()
							local settings = EnemySettings()
							return settings and settings.layout.largeSingleRow == true
						end,
						set = function(_, value)
							local settings = EnemySettings()
							if not settings then return end
							settings.layout.largeSingleRow = value and true or false
							RefreshEnemyAbilities()
						end,
					},
				} },
			cooldownEdge = { type = "toggle", name = function() return L["PA_CooldownEdge"] end, order = 4,
				get = function()
					local settings = EnemySettings()
					return settings and settings.layout.cooldownEdge == true
				end,
				set = function(_, value)
					local settings = EnemySettings()
					if not settings then return end
					settings.layout.cooldownEdge = value
					RefreshEnemyAbilities()
				end },
			desaturateOnCooldown = { type = "toggle", name = "ui.text_3fda5970",
				order = 5,
				hidden = function()
					local settings = EnemySettings()
					return not settings or settings.displayMode ~= "all"
				end,
				get = function()
					local settings = EnemySettings()
					return settings and settings.layout.desaturateOnCooldown == true
				end,
				set = function(_, value)
					local settings = EnemySettings(); if not settings then return end
					settings.layout.desaturateOnCooldown = value and true or false
					RefreshEnemyAbilities()
				end },
			spells = { type = "execute", name = "ui.text_4489c485", order = 99,
				width = "full", suiFullRow = true,
				func = function()
					local core = SarychUI.OptionsCore
					if not core then return end
					local section = core._sections and core._sections["sui:extensions"]
					if not section or not section.path then return end
					local pathKey = table.concat(section.path, "/")
					core._twoPaneSelected = core._twoPaneSelected or {}
					core._twoPaneSelected[pathKey] = "party_abilities"
					core._twoPaneDetailScroll = core._twoPaneDetailScroll or {}
					core._twoPaneDetailScroll[pathKey] = 0
					core._addonListTabState = core._addonListTabState or {}
					local abilities = SarychUI.extensions and SarychUI.extensions.party_abilities
					if abilities then abilities.spellAudience = "enemies" end
					core._addonListTabState.party_abilities = "spells"
					core:SelectSection("sui:extensions")
					core:Refresh()
				end },
		},
	}
	local enemy = appearance.enemyAbilities.args
	appearance.enemyAbilities.args = {
		enabled=enemy.enabled,
		display=Panel("ui.display_205c4b9e",1,{
			display=enemy.display, cooldownEdge=enemy.cooldownEdge,
			desaturateOnCooldown=enemy.desaturateOnCooldown, spells=enemy.spells,
		}),
		controls=Panel("ui.text_626eb562",2,enemy.controls.args),
	}
	appearance.diminishings = {
		type = "group", name = "ui.text_8cb12044", order = 9,
		args = {
			enabled = FeatureSwitch("diminishings", DRSettings),
			layout = Panel("ui.position_a70a9ff4", 1, {
				x = DRRange("x", SarychUI:T("ui.options_a3d6a6c502"), -200, 200, 1, 3, -2),
				y = DRRange("y", SarychUI:T("ui.options_322c955d5f"), -100, 100, 1, 4, 0),
				size = DRRange("size", SarychUI:T("ui.icon_size_040a2fda"), 12, 128, 1, 5, 24),
				spacing = DRRange("spacing", SarychUI:T("ui.spacing_between_icons_a9f8eb20"), 0, 20, 1, 6, 3),
			}),
		},
	}
	appearance.diminishings.args.layout.args.size.hidden = function()
		local db = GetDB(); return db and db.frameType == "gladius"
	end
	-- The shared preview stays above the navigation, as on the frame-aura page.
	local extra = options.args.general
	extra.childGroups = "tree"
	extra.suiTwoPane, extra.suiTitleAccent, extra.suiShowEnabledState = true, true, true
	extra.suiListSort = "order"
	local function ExtraSection(key, toggleKey, order)
		local box = extra.args[key]
		if not box then return end
		local enabled = box.args[toggleKey]
		local title, description, ownerDisabled = box.name, box.desc or enabled.desc, box.disabled
		box.args[toggleKey] = nil
		box.name, box.order, box.desc, box.suiHelpIcon = "", 1, nil, nil
		box.suiThreeCol = nil
		local borderless = key ~= "arenaNumbersBox"
		box.suiBorderless = borderless
		enabled.name, enabled.order, enabled.desc = "ui.enable_a54eaf37", 0, description
		local set = enabled.set
		enabled.set = function(info, value)
			set(info, value)
			local preview = SarychUI.ArenaNumbersPreview
			if preview then preview:ClearLiveValue(); preview:RefreshAll() end
			RefreshArenaOptions()
			if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
		end
		local body = { enabled = enabled }
		if next(box.args) then
			body.settings = box
		elseif description then
			body.description = { type = "description", name = description, order = 1, width = "full" }
		end
		extra.args[key] = {
			type = "group", name = title, order = order, disabled = ownerDisabled,
			suiBorderless = borderless,
			suiBodyDisabled = function()
				return not enabled.get() or (type(ownerDisabled) == "function" and ownerDisabled())
			end,
			args = body,
		}
	end
	ExtraSection("arenaNumbersBox", "arenaNumbers", 1)
	local timerOptions = extra.args.arenaTimers
	if timerOptions then
		for index, key in ipairs({"tremor", "eyes", "mechanics"}) do
			local box = timerOptions.args[key]
			box.args.position.hidden = nil
			box.args.position.suiBorderless = true
			if box.args.display then box.args.display.hidden = nil end
			local entryKey = "timer_" .. key
			extra.args[entryKey] = box
			ExtraSection(entryKey, "enabled", key == "mechanics" and 3.5 or 1 + index)
			local settings = extra.args[entryKey].args.settings
			settings.suiBorderless = nil
			settings.suiTwoCol = true
			for field, option in pairs(settings.args.position.args) do
				settings.args[field] = option
			end
			settings.args.position = nil
			if settings.args.display then settings.args.display.order = 0.5 end
			extra.args[entryKey].suiTabBarExtra = box.suiTabBarExtra
			box.suiTabBarExtra = nil
		end
		extra.args.arenaTimers = nil
	end
	ExtraSection("hideGroupRaidBox", "hideGroupRaidText", 4)
	ExtraSection("retabBox", "retab", 5)
	extra.args.retabBox.args.enabled.desc = nil
	extra.args.retabBox.args.description = {
		type = "description", name = "ui.arena.tab_binding_description", order = 1, width = "full",
		suiInformationNote = true, suiNoteColor = "accent",
	}
	ExtraSection("pvpScoreboardBox", "enablePvpScoreboardClassNames", 6)
	ExtraSection("arenaPointsBox", "enableArenaPointer", 7)
	extra.args.arenaStartBox = ArenaStartOptions()
    extra.args.arenaTeamCountText = {
        type = "group", name = "ui.arena.hide_team_counts", order = 7.5,
        suiBorderless = true,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                get = function()
                    local db = GetDB(); return db and db.hideArenaTeamCountText == true
                end,
                set = function(_, value)
                    local db = GetDB(); if not db then return end
                    db.hideArenaTeamCountText = value and true or false
                    module:ApplyTeamCountFilter()
                    RefreshArenaOptions()
                end,
            },
            showOnChange = {
                type = "toggle", name = "ui.arena.team_counts_on_change", order = 2, width = "full",
                hidden = function()
                    local db = GetDB(); return not (db and db.enabled and db.hideArenaTeamCountText)
                end,
                get = function()
                    local db = GetDB(); return db and db.showArenaTeamCountOnChange == true
                end,
                set = function(_, value)
                    local db = GetDB(); if not db then return end
                    db.showArenaTeamCountOnChange = value and true or false
                    module:ApplyTeamCountFilter()
                end,
            },
            description = {
                type = "description", name = "ui.arena.hide_team_counts_note", order = 1,
                width = "full", suiInformationNote = true, suiNoteColor = "textDim",
            },
        },
    }

	ArrangeAppearance(options.args.appearance)
	return options
end
