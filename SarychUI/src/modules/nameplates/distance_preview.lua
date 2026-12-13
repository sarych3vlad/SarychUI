-- SarychUI Health Indicators - live preview for nameplate distance text (autolos).

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local pairs = pairs
local ipairs = ipairs
local type = type
local tonumber = tonumber
local tostring = tostring
local tinsert = table.insert
local pcall = pcall

SarychUI = SarychUI or {}
SarychUI.NameplateDistancePreview = SarychUI.NameplateDistancePreview or {}
local Preview = SarychUI.NameplateDistancePreview

local function Tr(s)
	if type(s) ~= "string" or s == "" then return s end
	if SarychUI.T then return SarychUI:T(s) end
	return s
end

local PREVIEW_H = 110
local NOTICE_H = 18
local PLATE_W = 128
local PLATE_H = 32
-- Real autolos offsets, relative to the whole classic plate (not its health bar).
local DEFAULT_OFFSET_X = -95
local DEFAULT_OFFSET_Y = -9

-- Fixed build-12340 sample, taken from the approved in-game capture.
-- No live plate inspection or SavedVariables cache is needed to render it.
local CLASSIC_GEOMETRY = {
	width = 156.651185208989, height = 39.16279630224725,
	health = {
		width = 125.947559980909, height = 11.00474545893343,
		texture = "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill",
		points = {{"BOTTOMLEFT", "root", "BOTTOMLEFT", 4.856186627682293, 4.895349537780906}},
	},
	border = {
		width = 128, height = 32, coords = {0, 0, 0, 1, 1, 0, 1, 1},
		points = {{"TOPLEFT", "root", "TOPLEFT", 0, 0}, {"BOTTOMRIGHT", "root", "BOTTOMRIGHT", 0, 0}},
	},
	name = {
		font = {"Fonts\\FRIZQT__.TTF", 15.66511808322057, ""},
		points = {{"BOTTOM", "root", "CENTER", 0, 0}},
	},
	level = {
		font = {"Fonts\\FRIZQT__.TTF", 14.09860605605935, ""},
		points = {{"CENTER", "root", "BOTTOMRIGHT", -14.41190933684826, 11.12223473632719}},
	},
}
local PREVIEW_SCALE = 0.7

Preview._instances = Preview._instances or {}
Preview._live = Preview._live or {}
Preview._totemSampleKind = Preview._totemSampleKind or "e6"

function Preview:SetTotemSample(kind)
	if kind ~= "e6" and kind ~= "w1" then return end
	self._totemSampleKind = kind
end

local function Module()
	return SarychUI and SarychUI.GetModule and SarychUI:GetModule("health_indicators")
end

local function ActiveProfile()
	local mod = Module()
	if mod and mod.EnsureAutolosProfiles then
		mod:EnsureAutolosProfiles()
	end
	if mod and mod.GetAutolosProfile then
		return mod:GetAutolosProfile() or {}
	end
	if _G.Autolos and _G.Autolos.GetActiveProfile then
		return _G.Autolos.GetActiveProfile() or {}
	end
	return {}
end

local function ModeNotice()
	local mod = Module()
	local mode = mod and mod.GetAutolosProfileMode and mod:GetAutolosProfileMode() or "classic"
	local L = SarychUI and SarychUI.L
	local label
	if mode == "elvui" then
		label = L and (L["ElvUI Nameplates"] or SarychUI:T("ui.options_e75dd9a064")) or SarychUI:T("ui.options_e75dd9a064")
		return Tr(SarychUI:T("ui.options_a5fe99b009")) .. "|cff00ff00" .. Tr(label) .. "|r"
	end
	label = mode == "legion" and SarychUI:T("ui.action_bars.blizzard_interface") .. " (Legion)" or SarychUI:T("ui.action_bars.blizzard_interface")
	return Tr(SarychUI:T("ui.options_a5fe99b009")) .. "|cFFFFD700" .. Tr(label) .. "|r"
end

local function Num(v, fallback)
	v = tonumber(v)
	if v == nil then return fallback end
	return v
end

local function ResolveFontPath(fontName)
	if _G.Autolos and _G.Autolos.ResolveFontPath then
		local path = _G.Autolos.ResolveFontPath({ font = fontName })
		if path and path ~= "" then return path end
	end
	if SarychUI and SarychUI.Media and SarychUI.Media.GetFont then
		local path = SarychUI.Media:GetFont(fontName)
		if path and path ~= "" then return path end
	end
	return "Fonts\\FRIZQT__.TTF"
end

local function ResolveOutline(profile)
	if _G.Autolos and _G.Autolos.ResolveFontOutline then
		return _G.Autolos.ResolveFontOutline(profile)
	end
	local outline = profile and (profile.fontOutline or profile.fontFlags) or "NONE"
	if outline == "NONE" or outline == "" or outline == nil then
		return ""
	end
	return outline
end

local inversePoints = {TOP="BOTTOM", BOTTOM="TOP", LEFT="RIGHT", RIGHT="LEFT",
	TOPLEFT="BOTTOMLEFT", TOPRIGHT="BOTTOMRIGHT", BOTTOMLEFT="TOPLEFT", BOTTOMRIGHT="TOPRIGHT", CENTER="CENTER"}

-- Read the same profile and media as the live ElvUI renderer. The sample is a
-- druid (targeted when friendly health is normally shown only on target).
local function ElvuiStyle(root, bar, name, level, background, unitType)
    for _,edge in ipairs(bar.legionEdges or {}) do edge:Hide() end
	local pack = _G.SarychUI_ElvUI_NamePlates
	local engine = pack and pack[1]
	local np = engine and engine.GetModule and engine:GetModule("NamePlates", true)
	local db = engine and engine.db and engine.db.nameplates or np and np.db
		or pack and pack[4] and pack[4].nameplates or {}
	local unit = db.units and db.units[unitType] or {}
	local hp, nd, ld = unit.health or {}, unit.name or {}, unit.level or {}
	local friendly = unitType == "FRIENDLY_PLAYER"
	local player = friendly or unitType == "ENEMY_PLAYER"
	local shown = hp.enable ~= false or (friendly and db.alwaysShowTargetHealth)
	local width, height = hp.width or 150, hp.height or 10
	local size = db.plateSize or {}
	local pad = np and np.GetClickableNamePad and np:GetClickableNamePad({UnitType=unitType}) or 0
	root:SetSize((friendly and size.friendlyWidth or size.enemyWidth) or width,
		((friendly and size.friendlyHeight or size.enemyHeight) or 30) + pad)
	bar:ClearAllPoints()
	bar:SetSize(width, height)
	bar:SetPoint("TOP", root, "TOP", 0, hp.enable ~= false and -pad or 0)
	local lsm = engine and engine.Libs and engine.Libs.LSM
	local texture = lsm and lsm:Fetch("statusbar", db.statusbar or "ElvUI Norm")
	bar:SetStatusBarTexture(texture or "Interface\\TargetingFrame\\UI-StatusBar")
	if np and np.StyleFrame then
		np:StyleFrame(bar)
		background:Hide()
		if bar.backdrop then bar.backdrop:SetTexture(unpack(engine.media.backdropfadecolor)); bar.backdrop:Show() end
		for _, key in ipairs({"bordertop", "borderbottom", "borderleft", "borderright"}) do
			local edge = bar[key]
			if edge then
				edge:SetTexture(unpack(engine.media.bordercolor)); edge:Show()
				if edge.backdrop then edge.backdrop:Show() end
			end
		end
	end
	local colors = db.colors and db.colors.reactions or {}
	local class = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {}).DRUID or {r=1,g=.49,b=.04}
	local reaction = friendly and (colors.friendlyPlayer or {r=.31,g=.45,b=.63}) or (colors.bad or {r=.78,g=.25,b=.25})
	local color = player and hp.useClassColor and class or reaction
	bar:SetStatusBarColor(color.r, color.g, color.b)
	if shown then bar:Show() else bar:Hide() end
	local function Font(fs, spec)
		local path = lsm and lsm:Fetch("font", spec.font or db.font) or ResolveFontPath(spec.font or db.font)
		local flags = spec.fontOutline or db.fontOutline or "OUTLINE"
		fs:SetFont(path, spec.fontSize or db.fontSize or 11, flags == "NONE" and "" or flags)
		fs:SetShadowColor(0, 0, 0, 1); fs:SetShadowOffset(1, -1)
	end
	local function Anchor(fs, spec)
		local position = spec.position or "CENTER"
		local parent = spec.parent == "Nameplate" and root or spec.parent == "Name" and name or bar
		fs:ClearAllPoints()
		fs:SetPoint(inversePoints[position] or "CENTER", parent, position, spec.xOffset or 0, spec.yOffset or 0)
	end
	Font(name, nd); Font(level, ld)
	if shown then Anchor(name, nd); name:SetJustifyH("LEFT")
	else name:ClearAllPoints(); name:SetPoint("TOP", root, "TOP"); name:SetJustifyH("CENTER") end
	color = player and nd.useClassColor and class or (not shown and reaction) or {r=1,g=1,b=1}
	name:SetTextColor(color.r, color.g, color.b)
	if nd.enable ~= false then name:Show() else name:Hide() end
	if ld.enable then
		if shown then Anchor(level, ld); level:SetText("80"); level:SetJustifyH("RIGHT")
		else level:ClearAllPoints(); level:SetPoint("LEFT", name, "RIGHT"); level:SetText(" [80]"); level:SetJustifyH("LEFT") end
		level:SetTextColor(1, 1, 0); level:Show()
	else level:Hide() end
	bar.Text = bar.Text or bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	local text = hp.text or {}
	if shown and text.enable then
		Font(bar.Text, text); Anchor(bar.Text, text)
		bar.Text:SetText(engine and engine.GetFormattedText and engine:GetFormattedText(text.format, 23400, 30000) or "78%")
		bar.Text:Show()
	else bar.Text:Hide() end
	root._suiPreviewHealthWidth = width
	root._suiPreviewVisualCenterY = root:GetHeight()/2
		- (shown and ((hp.enable ~= false and pad or 0) + height/2) or (nd.fontSize or db.fontSize or 11)/2)
	local nameWidth = nd.enable ~= false and name:GetStringWidth() or 0
	local parentWidth = nd.parent == "Nameplate" and root:GetWidth() or width
	local position = nd.position or "CENTER"
	local x = nd.xOffset or 0
	local left = not shown and -nameWidth/2
		or (position:find("LEFT") and -parentWidth/2 + x)
		or (position:find("RIGHT") and parentWidth/2 + x - nameWidth) or x - nameWidth/2
	if position == "LEFT" and shown then left = -parentWidth/2 + x - nameWidth
	elseif position == "RIGHT" and shown then left = parentWidth/2 + x end
	root._suiPreviewNameLeft, root._suiPreviewNameRight = left, left + nameWidth
end

local function HideElvuiStyle(bar, background)
    for _,edge in ipairs(bar.legionEdges or {}) do edge:Hide() end
	background:Show()
	for _, key in ipairs({"backdrop", "bordertop", "borderbottom", "borderleft", "borderright", "Text"}) do
		local region = bar[key]
		if region then region:Hide(); if region.backdrop then region.backdrop:Hide() end end
	end
	bar:Show()
end

-- Hovering a distance option does not change the sample's appearance.
-- Shared native plate for previews which attach their own elements (auras).
-- Uses exactly the same Classic geometry and ElvUI profile renderer above.
SarychUI.NameplatePreview = SarychUI.NameplatePreview or {}
function SarychUI.NameplatePreview:Create(parent, unitType)
	local root = CreateFrame("Frame", nil, parent, nil, "nameplates.shared_preview")
	root._unitType = unitType or "ENEMY_NPC"
	local bar = CreateFrame("StatusBar", nil, root, nil, "nameplates.shared_preview:health")
	bar:SetMinMaxValues(0, 1); bar:SetValue(.78)
	local background = bar:CreateTexture(nil, "BACKGROUND")
	background:SetAllPoints(); background:SetTexture("Interface\\Buttons\\WHITE8X8")
	background:SetVertexColor(0, 0, 0, .65)
	local chrome = CreateFrame("Frame", nil, root, nil, "nameplates.shared_preview:chrome")
	chrome:SetAllPoints(); chrome:SetFrameLevel(bar:GetFrameLevel() + 1)
	root.health, root.background = bar, background
	root.border = chrome:CreateTexture(nil, "ARTWORK")
	root.nameFs = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	root.level = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	root.distance = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	root.nameFs:SetText(Tr("ui.plates_auras.preview_enemy"))
	root.nameFs:SetShadowColor(0, 0, 0, 1); root.nameFs:SetShadowOffset(1, -1)
	root.level:SetText("80")
	root.Health, root.Name = bar, root.nameFs
	root.UnitType = root._unitType
	return root
end

local function StylePreviewBorder(border, mode)
	local style = SarychUI_InterfaceStyle
	if style and style.SetClassicBorder then style:SetClassicBorder(border, mode == "classic") end
end

function SarychUI.NameplatePreview:Refresh(root, mode)
    local hi=Module()
    if hi and hi.ClearLegionPreview then hi:ClearLegionPreview(root,root.nameFs) end
	root:SetScale(1)
	local bar, name, level, border = root.health, root.nameFs, root.level, root.border
	local db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile("health_indicators")
	if mode == "elvui" then
		border:Hide()
		ElvuiStyle(root, bar, name, level, root.background, root._unitType)
	else
		HideElvuiStyle(bar, root.background)
		root:SetSize(CLASSIC_GEOMETRY.width, CLASSIC_GEOMETRY.height)
		local nodes = {root=root, health=bar, border=border, name=name, level=level}
		for _, key in ipairs({"health", "border", "name", "level"}) do
			local region, data = nodes[key], CLASSIC_GEOMETRY[key]
			region:ClearAllPoints(); region:Show()
			if data.width then region:SetSize(data.width, data.height) end
			for _, point in ipairs(data.points) do region:SetPoint(point[1], nodes[point[2]], point[3], point[4], point[5]) end
			if data.font then region:SetFont(unpack(data.font)) end
			if data.coords then region:SetTexCoord(unpack(data.coords)) end
		end
		bar:SetStatusBarTexture(CLASSIC_GEOMETRY.health.texture); bar:SetStatusBarColor(1, 0, 0)
		border:SetTexture(db and db.enabled ~= false and db.classicLevelBackground == "hide"
			and "Interface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\Nameplate-Border-nolvl"
			or "Interface\\Tooltips\\Nameplate-Border")
		name:SetTextColor(1, .82, 0); level:SetTextColor(1, .82, 0)
	end
	StylePreviewBorder(border, mode)
	if mode == "classic" and db and db.enabled ~= false and db.classicHideLevel then level:Hide() end
	if mode == "legion" then Module():StyleLegionPreview(root,bar,name,level,border,root.background) end
	local mod, distance = Module(), root.distance
	local profile = ActiveProfile()
	local size,textScale=profile.fontSize or 12,1
	if mode=="legion" then size,textScale=mod:GetLegionDistanceMetrics(distance,size,true) end
	distance:SetFont(ResolveFontPath(profile.font), size, ResolveOutline(profile))
	distance:SetShadowColor(0, 0, 0, 1)
	distance:SetShadowOffset((profile.shadowX or .5)*textScale, (profile.shadowY or -.5)*textScale)
	distance:SetTextColor(1, 1, 1); distance:SetText(" 43.0 ")
	distance:ClearAllPoints()
	if profile.anchorToName then
		distance:SetPoint("RIGHT", mode=="legion" and mod:GetLegionNameAnchor(name) or name, "LEFT", 0, 0)
	elseif mode == "elvui" then
		distance:SetPoint("RIGHT", bar, "LEFT", profile.offsetX or -8, profile.offsetY or 0)
	else distance:SetPoint("CENTER", root, "CENTER", profile.offsetX or DEFAULT_OFFSET_X, profile.offsetY or DEFAULT_OFFSET_Y) end
	if (not db or db.enabled ~= false) and mod and mod.IsAutolosEnabled and mod:IsAutolosEnabled() then
		distance:Show()
	else distance:Hide() end
end

function Preview:SetActiveKey() end

function Preview:SetLiveValue(key, value)
	local mod = Module()
	if not (mod and mod.IsAutolosSettingsAvailable and mod:IsAutolosSettingsAvailable()
		and mod:IsAutolosEnabled()) then
		self:ClearLiveValue(key)
		self:RefreshAll()
		return
	end
	self._live[key] = value
	if SarychUI and SarychUI.ApplyOptionsPreviewLive then
		SarychUI.ApplyOptionsPreviewLive(self, key, value)
	else
		for _, inst in ipairs(self._instances) do
			if inst and inst.LayoutLive then
				inst:LayoutLive(key)
			elseif inst and inst.Refresh then
				inst:Refresh()
			end
		end
	end
end

function Preview:ClearLiveValue(key)
	if key then
		self._live[key] = nil
	else
		for k in pairs(self._live) do
			self._live[k] = nil
		end
	end
end

function Preview:RefreshAll()
	local alive = {}
	for _, inst in ipairs(self._instances) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then
				inst:Refresh()
			end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	self._instances = alive
end

function Preview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	for _, inst in ipairs(self._instances) do
		if inst then
			if inst.SetBackdrop then
				inst:SetBackdrop(nil)
			end
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	self._instances = {}
end

function Preview:Create(parent, noticeText)
	self:ClearStickyHosts()
	local T = SarychUI.OptionsTheme

	-- Single frame (no spacer overlay) - avoids empty gap under the toggle.
	local host = CreateFrame("Frame", nil, parent, nil, "nameplates.distance_preview:1")
	host:SetHeight(PREVIEW_H)
	host.spacer = host -- RefreshAll compatibility

	if type(noticeText) == "function" then
		host._noticeTextFn = noticeText
		local ok, text = pcall(noticeText)
		noticeText = (ok and text) or ""
	elseif noticeText == nil then
		noticeText = ModeNotice()
		host._noticeTextFn = ModeNotice
	end

	if T and T.ApplyFlat then
		T:ApplyFlat(host, T.colors.panelBg or { 0.07, 0.07, 0.09, 0.97 }, T.colors.borderSoft)
	else
		local bg = host:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetTexture("Interface\\Buttons\\WHITE8X8")
		bg:SetVertexColor(0.07, 0.07, 0.09, 0.97)
	end

	local notice = host:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	notice:SetPoint("TOPLEFT", 8, -5)
	notice:SetPoint("TOPRIGHT", -8, -5)
	notice:SetJustifyH("LEFT")
	notice:SetText(tostring(noticeText or ""))
	host._notice = notice

	local stage = CreateFrame("Frame", nil, host, nil, "nameplates.distance_preview:2")
	stage:SetPoint("TOPLEFT", 8, -(NOTICE_H + 2))
	stage:SetPoint("BOTTOMRIGHT", -8, 8)

	local plate = CreateFrame("Frame", nil, stage, nil, "nameplates.distance_preview:3")
	plate:SetSize(PLATE_W, PLATE_H)
	plate:SetFrameLevel((stage:GetFrameLevel() or 1) + 1)
	-- 3.3.5 creates nameplates in the client, not in a NamePlate.xml template.
	-- Layout uses the fixed measured root and region geometry above; the
	-- texture's 128x32 atlas size is not the size of the distance anchor.
	local health = CreateFrame("StatusBar", nil, plate, nil, "nameplates.distance_preview:health")
	health:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	health:SetMinMaxValues(0, 1)
	health:SetValue(.78)
	local background = health:CreateTexture(nil, "BACKGROUND")
	background:SetAllPoints()
	background:SetTexture("Interface\\Buttons\\WHITE8X8")
	background:SetVertexColor(0, 0, 0, .65)
	local chrome = CreateFrame("Frame", nil, plate, nil, "nameplates.distance_preview:chrome")
	chrome:SetAllPoints()
	chrome:SetFrameLevel(health:GetFrameLevel() + 1)
	local border = chrome:CreateTexture(nil, "ARTWORK")
	border:SetTexture("Interface\\Tooltips\\Nameplate-Border")
	border:SetSize(128, 32)
	border:SetTexCoord(0, 1, 0, 1)
	border:SetPoint("TOPLEFT", plate, "TOPLEFT", 0, 0)
	local name = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	name:SetPoint("BOTTOM", health, "TOP", 0, 5)
	name:SetText(Tr(SarychUI:T("ui.nameplates.friendly_preview")))
	name:SetTextColor(1, 1, 1)
	name:SetShadowColor(0, 0, 0, 1)
	name:SetShadowOffset(1, -1)
	local level = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	level:SetPoint("CENTER", border, "TOPLEFT", 116, -23.5)
	level:SetText("80")
	level:SetTextColor(1, .82, 0)
	plate.health, plate.border, plate.nameFs, plate.level = health, border, name, level
	local samples = {}
	for _, kind in ipairs({"totem", "pet"}) do
		local sample = CreateFrame("Frame", nil, stage, nil, "nameplates.distance_preview:" .. kind)
		sample:SetSize(PLATE_W, PLATE_H)
		local art = CreateFrame("Frame", nil, sample, nil, "nameplates.distance_preview:sample_art")
		art:SetAllPoints(sample)
		local bar = CreateFrame("StatusBar", nil, art, nil, "nameplates.distance_preview:sample_health")
		bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
		bar:SetMinMaxValues(0, 1); bar:SetValue(.78)
		bar:SetSize(CLASSIC_GEOMETRY.health.width, CLASSIC_GEOMETRY.health.height)
		bar:SetPoint("BOTTOMLEFT", sample, "BOTTOMLEFT", 4.856186627682293, 4.895349537780906)
		local barBackground = bar:CreateTexture(nil, "BACKGROUND")
		barBackground:SetAllPoints()
		barBackground:SetTexture("Interface\\Buttons\\WHITE8X8")
		barBackground:SetVertexColor(0, 0, 0, .65)
		local chromeSample = CreateFrame("Frame", nil, art, nil, "nameplates.distance_preview:sample_chrome")
		chromeSample:SetAllPoints(sample)
		chromeSample:SetFrameLevel(bar:GetFrameLevel() + 1)
		local edge = chromeSample:CreateTexture(nil, "ARTWORK")
		edge:SetTexture("Interface\\Tooltips\\Nameplate-Border")
		edge:SetSize(128, 32)
		edge:SetPoint("TOPLEFT", sample, "TOPLEFT", 0, 0)
		edge:SetPoint("BOTTOMRIGHT", sample, "BOTTOMRIGHT", 0, 0)
		edge:SetTexCoord(0, 0, 0, 1, 1, 0, 1, 1)
		local label = chromeSample:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		label:SetFont("Fonts\\FRIZQT__.TTF", 15.66, "")
		label:SetPoint("BOTTOM", sample, "CENTER", 0, 0)
		label:SetText(kind == "totem" and ((GetSpellInfo and GetSpellInfo(8143)) or "ID 8143")
			or Tr(SarychUI:T("ui.nameplates.pet.gargoyle")))
		local levelText = chromeSample:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		levelText:SetFont("Fonts\\FRIZQT__.TTF", 14.1, "")
		levelText:SetPoint("CENTER", sample, "BOTTOMRIGHT", -14.41190933684826, 11.12223473632719)
		levelText:SetText("80"); levelText:SetTextColor(1, .82, 0)
		local icon = CreateFrame("Frame", nil, sample, nil, "nameplates.distance_preview:sample_icon")
		icon:SetSize(32, 32); icon:SetPoint("CENTER", sample, "CENTER", 0, -6)
		icon:SetFrameLevel(art:GetFrameLevel() + 10)
		local iconTexture = icon:CreateTexture(nil, "ARTWORK")
		iconTexture:SetAllPoints()
		iconTexture:SetTexCoord(0, 1, 0, 1)
		iconTexture:SetTexture(kind == "totem" and ((GetSpellInfo and select(3, GetSpellInfo(8143))) or "Interface\\Icons\\Spell_Nature_TremorTotem")
			or "Interface\\Icons\\Ability_Hunter_Pet_Bat")
		local tremorView, lifetime
		if kind == "totem" then
			local pulse = CreateFrame("Frame", nil, icon, nil, "nameplates.distance_preview:tremor")
			pulse:SetAllPoints(icon)
			pulse:SetFrameLevel(icon:GetFrameLevel() + 2)
			pulse:EnableMouse(false)
			local shade = pulse:CreateTexture(nil, "ARTWORK")
			shade:SetTexture(0, 0, 0, 0.7)
			shade:SetPoint("TOPLEFT", iconTexture, "TOPLEFT")
			local edgePulse = pulse:CreateTexture(nil, "OVERLAY")
			edgePulse:SetTexture(1, 1, 1, 0.65)
			edgePulse:SetPoint("TOPLEFT", shade, "BOTTOMLEFT")
			local procBorder = pulse:CreateTexture(nil, "OVERLAY")
			procBorder:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
			procBorder:SetBlendMode("ADD")
			procBorder:SetPoint("CENTER", iconTexture, "CENTER")
			procBorder:SetVertexColor(1, 0.82, 0.28)
			local pulseText = pulse:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			pulseText:SetFontObject(GameFontHighlightSmall)
			pulseText:SetJustifyH("CENTER")
			pulseText:SetPoint("BOTTOM", iconTexture, "TOP", 0, 3)
			tremorView = {host=pulse, parent=icon, timerOwner=icon, icon=iconTexture, shade=shade,
				edge=edgePulse, procBorder=procBorder, text=pulseText, origin=GetTime() - 1.5}
			pulse:SetScript("OnUpdate", function()
				if SarychUI.TremorIcon then
					SarychUI.TremorIcon:Draw(tremorView, tremorView.origin, GetTime(), "nameplate")
				end
			end)
			pulse:Hide()
		else
			lifetime = CreateFrame("Cooldown", nil, icon, nil, "nameplates.distance_preview:lifetime")
			lifetime.__sary_petLifetime = true
			lifetime.noCooldownCount = true
			lifetime:SetAllPoints(icon)
			lifetime:SetFrameLevel(icon:GetFrameLevel() + 1)
			lifetime:SetReverse(true)
			lifetime:SetDrawEdge(true)
			lifetime:Hide()
			local sampleStart, duration = GetTime() - 5, 30
			lifetime._sarySampleStart = sampleStart
			lifetime:SetCooldown(sampleStart, duration)
			lifetime:SetScript("OnUpdate", function()
				if not lifetime:IsShown() then return end
				local now = GetTime()
				if now >= sampleStart + duration then
					sampleStart = now - 5
					lifetime._sarySampleStart = sampleStart
					lifetime:SetCooldown(sampleStart, duration)
					if SarychUI_NotifyCooldown then
						SarychUI_NotifyCooldown(lifetime, sampleStart, duration, 1)
					end
				end
			end)
		end
		local distance = sample:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		distance:SetJustifyH("RIGHT")
		distance:SetText(" 43.0 ")
		samples[kind] = {frame=sample, art=art, bar=bar, border=edge,
			name=label, level=levelText, background=barBackground, icon=icon, iconTexture=iconTexture, distance=distance,
			tremorView=tremorView, lifetime=lifetime}
	end
	host._samples = samples

	-- Inherit a real font template so SetText always works; draw immediately.
	local dist = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	dist:SetJustifyH("RIGHT")
	dist:SetTextColor(1, 1, 1, 1)
	dist:SetText(" 43.0 ")
	dist:ClearAllPoints()
	dist:SetPoint("RIGHT", plate, "LEFT", -8, 0)
	host._dist = dist
	host._plate = plate

	local function LiveOr(key, fallback)
		if Preview._live[key] ~= nil then
			return Preview._live[key]
		end
		return fallback
	end

	local function TextWidth(fontString, fontSize)
		if not fontString:IsShown() then return 0 end
		local width = fontString.GetStringWidth and fontString:GetStringWidth()
		return width and width > 0 and width or fontSize * 4
	end
	local function VisualBounds(iconMode, textWidth, rootWidth, rootScale, isElvui, offsetX, anchorToName, root, name)
		if iconMode then
			return rootScale * (textWidth > 0 and (-18 - textWidth) or -16), rootScale * 16
		end
		local half = rootWidth / 2
		local textLeft, textRight
		if isElvui then
			half = (root._suiPreviewHealthWidth or rootWidth) / 2
			textRight = anchorToName and (root._suiPreviewNameLeft or -half / 2) or -half + offsetX
			textLeft = textRight - textWidth
		elseif anchorToName then
			textRight = -TextWidth(name, 15.66) / 2
			textLeft = textRight - textWidth
		else
			textLeft = offsetX - textWidth / 2
			textRight = offsetX + textWidth / 2
		end
		if textWidth <= 0 then textLeft, textRight = 0, 0 end
		return rootScale * math.min(-half, textLeft, isElvui and root._suiPreviewNameLeft or -half),
			rootScale * math.max(half, textRight, isElvui and root._suiPreviewNameRight or half)
	end

	local function Layout()
		local profile = ActiveProfile()
		local mod = Module()
		local mode = mod and mod.GetAutolosProfileMode and mod:GetAutolosProfileMode() or "classic"
		local isElvui = mode == "elvui"
		StylePreviewBorder(border, mode)
		local fontSize = Num(LiveOr("fontSize", profile.fontSize), 12)
		local offsetX = Num(LiveOr("offsetX", profile.offsetX), DEFAULT_OFFSET_X)
		local offsetY = Num(LiveOr("offsetY", profile.offsetY), DEFAULT_OFFSET_Y)
		local shadowX = Num(LiveOr("shadowX", profile.shadowX), isElvui and 1 or 0.5)
		local shadowY = Num(LiveOr("shadowY", profile.shadowY), isElvui and -1 or -0.5)
		local fontPath = ResolveFontPath(LiveOr("font", profile.font) or profile.font)
		local outlineProfile = {
			fontOutline = LiveOr("fontOutline", profile.fontOutline or profile.fontFlags),
			fontFlags = profile.fontFlags,
		}
		local outline = ResolveOutline(outlineProfile)
		-- The sample keeps a fixed size; the scale control affects only live plates.
		if mod and mod.ClearLegionPreview then mod:ClearLegionPreview(plate,name) end
		plate:SetScale(1)

		-- Final horizontal positions are computed after font metrics below.
		plate:ClearAllPoints()
		plate:SetPoint("CENTER", stage, "CENTER", 0, 0)
		local db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile("health_indicators")
		-- The GCD example is an opponent: friendly and hostile ElvUI castbars
		-- have separate profiles (including opposite icon sides).
		local gcdConfig = mod and mod.GetGCDConfig and mod:GetGCDConfig() or (db and db.gcd)
		local enemySample = db and db.enabled ~= false and gcdConfig and gcdConfig.enabled
		local playerType = enemySample and "ENEMY_PLAYER" or "FRIENDLY_PLAYER"
		plate._unitType = playerType
		name:SetText(Tr(SarychUI:T(enemySample and "ui.plates_auras.preview_enemy" or "ui.nameplates.friendly_preview")))
		local showDistance = (not db or db.enabled ~= false)
			and mod and mod.IsAutolosEnabled and mod:IsAutolosEnabled()
		local sampleKind = Preview._totemSampleKind == "w1" and "w1" or "e6"
		local sampleSpell = sampleKind == "w1" and 8170 or 8143
		local sampleName, _, sampleIcon = GetSpellInfo and GetSpellInfo(sampleSpell)
		samples.totem.name:SetText(sampleName or (sampleKind == "w1" and "Cleansing Totem" or "Tremor Totem"))
		samples.totem.iconTexture:SetTexture(sampleIcon or (sampleKind == "w1"
			and "Interface\\Icons\\Spell_Nature_DiseaseCleansingTotem"
			or "Interface\\Icons\\Spell_Nature_TremorTotem"))
		for kind, sample in pairs(samples) do
			local iconMode = db and db.enabled ~= false and (kind == "totem" and SarychUI.NameplateTotems
				and SarychUI.NameplateTotems:GetMode() == "icons"
				or kind == "pet" and mod and mod.GetPetDisplayMode and mod:GetPetDisplayMode() == "icons")
			sample.frame:ClearAllPoints(); sample.frame:SetPoint("CENTER", stage, "CENTER", 0, 0)
			if mod and mod.ClearLegionPreview then mod:ClearLegionPreview(sample.frame,sample.name) end
			sample.frame:SetScale(1)
			StylePreviewBorder(sample.border, mode)
			sample.icon:ClearAllPoints()
			sample.icon:SetScale(1)
			sample.icon:SetPoint("CENTER", sample.frame, "CENTER", 0, -6)
			sample.frame:SetSize(CLASSIC_GEOMETRY.width, CLASSIC_GEOMETRY.height)
			sample.bar:SetStatusBarColor(1, 0, 0)
			sample.bar:ClearAllPoints()
			sample.name:ClearAllPoints()
			if isElvui then
				sample.bar:SetAllPoints(sample.frame)
				sample.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
				sample.name:SetPoint("BOTTOM", sample.bar, "TOP", 0, 5)
			else
				HideElvuiStyle(sample.bar, sample.background)
				sample.name:SetFont("Fonts\\FRIZQT__.TTF", 15.66, "")
				sample.name:SetTextColor(1, .82, 0)
				sample.level:SetFont("Fonts\\FRIZQT__.TTF", 14.1, "")
				sample.level:SetText("80"); sample.level:SetTextColor(1, .82, 0)
				sample.bar:SetSize(CLASSIC_GEOMETRY.health.width, CLASSIC_GEOMETRY.health.height)
				sample.bar:SetPoint("BOTTOMLEFT", sample.frame, "BOTTOMLEFT", 4.856186627682293, 4.895349537780906)
				sample.bar:SetStatusBarTexture(CLASSIC_GEOMETRY.health.texture)
				sample.name:SetPoint("BOTTOM", sample.frame, "CENTER", 0, 0)
			end
			sample.border:SetTexture(db and db.enabled ~= false and db.classicLevelBackground == "hide"
				and "Interface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\Nameplate-Border-nolvl"
				or "Interface\\Tooltips\\Nameplate-Border")
			if iconMode then
				sample.art:Hide(); sample.icon:Show()
			else
				sample.icon:Hide(); sample.art:Show()
				sample.bar:Show(); sample.name:Show()
				if isElvui then sample.border:Hide(); sample.level:Hide()
				else sample.border:Show(); sample.level:Show() end
			end
			if isElvui and not iconMode then
				ElvuiStyle(sample.frame, sample.bar, sample.name, sample.level, sample.background, "ENEMY_NPC")
			end
			if kind == "totem" and sample.tremorView then
				local animate = sampleKind == "w1" and db and db.cleansingAnimation ~= false
					or sampleKind == "e6" and db and db.tremorAnimation ~= false
				if iconMode and animate and SarychUI.TremorIcon then
					SarychUI.TremorIcon:Draw(sample.tremorView, sample.tremorView.origin, GetTime(), "nameplate")
				else
					if SarychUI.TremorIcon then SarychUI.TremorIcon:Hide(sample.tremorView)
					else sample.tremorView.host:Hide() end
				end
			elseif kind == "pet" and sample.lifetime then
				if iconMode and db and db.petIconLifetime == true then
					sample.lifetime:Show()
					if SarychUI_NotifyCooldown then
						local start, duration = sample.lifetime._sarySampleStart, 30
						if not start or start + duration <= GetTime() then
							start = GetTime() - 5
							sample.lifetime._sarySampleStart = start
							sample.lifetime:SetCooldown(start, duration)
						end
						SarychUI_NotifyCooldown(sample.lifetime, start, duration, 1)
					end
				else
					if SarychUI_NotifyCooldown then SarychUI_NotifyCooldown(sample.lifetime, 0, 0, 0) end
					sample.lifetime:Hide()
				end
			end
		end
		health:ClearAllPoints()
		if isElvui then
			border:Hide()
			ElvuiStyle(plate, health, name, level, background, playerType)
		else
			HideElvuiStyle(health, background)
			name:Show(); level:SetText("80"); level:SetTextColor(1, .82, 0)
			if enemySample then health:SetStatusBarColor(1, 0, 0)
			else health:SetStatusBarColor(.12, .72, .12) end
			if not enemySample and db and db.enabled ~= false and db.friendlyClassNames then
				name:SetTextColor(1, .49, .04)
			else
				name:SetTextColor(1, 1, 1)
			end
			border:SetTexture(db and db.enabled ~= false and db.classicLevelBackground == "hide"
				and "Interface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\Nameplate-Border-nolvl"
				or "Interface\\Tooltips\\Nameplate-Border")
			border:Show(); level:Show()
			local native = CLASSIC_GEOMETRY
			do
				plate:SetSize(native.width, native.height)
				local nodes = {root=plate, health=health, border=border, name=name, level=level}
				for _, key in ipairs({"health", "border", "name", "level"}) do
					local region, data = nodes[key], native[key]
					region:ClearAllPoints()
					if key == "health" or key == "border" then region:SetSize(data.width, data.height) end
					for _, p in ipairs(data.points) do region:SetPoint(p[1], nodes[p[2]], p[3], p[4], p[5]) end
					if data.font and data.font[1] then region:SetFont(unpack(data.font)) end
					if data.coords then region:SetTexCoord(unpack(data.coords)) end
				end
				if native.health.texture then health:SetStatusBarTexture(native.health.texture) end
			end
		end


        if mode == "classic" and db and db.enabled ~= false and db.classicHideLevel then
            level:Hide()
            for _, sample in pairs(samples) do sample.level:Hide() end
        end
        if mode == "legion" then
            mod:StyleLegionPreview(plate,health,name,level,border,background)
            for kind,sample in pairs(samples) do
                mod:StyleLegionPreview(sample.frame,sample.bar,sample.name,sample.level,sample.border,sample.background)
                if kind=="pet" and mod.GetPetIconScale then sample.icon:SetScale(mod:GetPetIconScale()) end
                if sample.icon:IsShown() then
                    local cast=sample.frame._suiLegionPreviewCast
                    local pets=SarychUI.NameplatePets
                    local showCast=kind=="pet" and pets and pets:ShowCastBar("icons")
                    if showCast then
                        mod:LayoutLegionPetCast(cast.cast,sample.bar,sample.frame,sample.icon)
                        -- Same reserved space as AnchorPetIcon in the live renderer.
                        sample.icon:ClearAllPoints()
                        sample.icon:SetPoint("BOTTOM",cast.cast,"TOP",0,8)
                    else
                        cast.castOwner:Hide()
                    end
                end
            end
        end
		local gcd = SarychUI.NameplateGCD
		local allyGCD, petGCD
		local distanceLayout = {anchorToName=LiveOr("anchorToName", profile.anchorToName), offsetX=offsetX, offsetY=offsetY}
		if gcd and gcd.PreviewIcon then
			allyGCD = gcd:PreviewIcon(plate, health, nil, playerType, CreateFrame, distanceLayout, name)
			petGCD = gcd:PreviewIcon(samples.pet.frame, samples.pet.bar,
				samples.pet.icon:IsShown() and samples.pet.icon or nil, "ENEMY_NPC", CreateFrame, distanceLayout, samples.pet.name)
		end

		local textScale=1
		if mode=="legion" then fontSize,textScale=mod:GetLegionDistanceMetrics(dist,fontSize,true) end
		shadowX,shadowY=shadowX*textScale,shadowY*textScale
		local okFont = pcall(dist.SetFont, dist, fontPath, fontSize, outline)
		if not okFont then
			pcall(dist.SetFont, dist, "Fonts\\FRIZQT__.TTF", fontSize or 12, outline or "OUTLINE")
		end
		if dist.SetShadowOffset then
			dist:SetShadowOffset(shadowX, shadowY)
			dist:SetShadowColor(0, 0, 0, 1)
		end
		for kind, sample in pairs(samples) do
			local distance = sample.distance
			local okSampleFont = pcall(distance.SetFont, distance, fontPath, fontSize, outline)
			if not okSampleFont then
				pcall(distance.SetFont, distance, "Fonts\\FRIZQT__.TTF", fontSize or 12, outline or "OUTLINE")
			end
			distance:SetShadowOffset(shadowX, shadowY)
			distance:SetShadowColor(0, 0, 0, 1)
			distance:SetText(" 43.0 ")
			if showDistance then distance:Show() else distance:Hide() end
			distance:ClearAllPoints()
			if sample.icon:IsShown() then
				-- Classic uses a sibling text host left of the icon; ElvUI uses IconFrame.
				distance:SetPoint("RIGHT", kind == "pet" and petGCD or sample.icon, "LEFT", -2, 0)
			elseif isElvui and kind == "pet" and petGCD and petGCD:IsShown() and not petGCD.atCastIcon then
				distance:SetPoint("RIGHT", petGCD, "LEFT", -2, 0)
			elseif isElvui then
				local anchor, x, y = SarychUI.NameplateDistanceLayout.ElvUIAnchor(sample.bar, sample.name, distanceLayout)
				distance:SetPoint("RIGHT", anchor, "LEFT", x, y)
			elseif LiveOr("anchorToName", profile.anchorToName) then
				distance:SetPoint("RIGHT", mode=="legion" and mod:GetLegionNameAnchor(sample.name) or sample.name, "LEFT", 0, 0)
			else
				distance:SetPoint("CENTER", sample.frame, "CENTER", offsetX, offsetY)
			end
		end

		-- Same decimal precision and padding as Autolos' " %0.1f " format.
		dist:SetText(" 43.0 ")
		if showDistance then dist:Show() else dist:Hide() end

		-- Mirror Autolos.ApplyLayout exactly:
		-- name    -> RIGHT of text to LEFT of name, for either renderer
		-- classic -> CENTER of nameplate + offset
		-- elvui   -> RIGHT of text to LEFT of health + offset
		dist:ClearAllPoints()
		if isElvui and allyGCD and allyGCD:IsShown() and not allyGCD.atCastIcon then
			dist:SetPoint("RIGHT", allyGCD, "LEFT", -2, 0)
		elseif isElvui then
			local anchor, x, y = SarychUI.NameplateDistanceLayout.ElvUIAnchor(health, name, distanceLayout)
			dist:SetPoint("RIGHT", anchor, "LEFT", x, y)
		elseif LiveOr("anchorToName", profile.anchorToName) then
			dist:SetPoint("RIGHT", mode=="legion" and mod:GetLegionNameAnchor(name) or name, "LEFT", 0, 0)
		else
			dist:SetPoint("CENTER", plate, "CENTER", offsetX, offsetY)
		end
        -- Distance anchors are now settled, including a transition out of pet
        -- icon mode. Attach Legion GCD after them to keep the chain acyclic.
        if mode=="legion" and gcd and gcd.PreviewIcon then
            allyGCD=gcd:PreviewIcon(plate,health,nil,playerType,CreateFrame,distanceLayout,name,dist,showDistance)
            if not samples.pet.icon:IsShown() then
                petGCD=gcd:PreviewIcon(samples.pet.frame,samples.pet.bar,nil,"ENEMY_NPC",CreateFrame,
                    distanceLayout,samples.pet.name,samples.pet.distance,showDistance)
            end
        end
		-- Native plates inherit WorldFrame scale, not the options/UIParent scale.
		local worldScale = WorldFrame and WorldFrame.GetEffectiveScale and WorldFrame:GetEffectiveScale() or 1
		local hostScale = host:GetEffectiveScale() or 1
		local baseScale = PREVIEW_SCALE * worldScale / hostScale
		local rootScale = 1
		local rootWidth = plate:GetWidth()
		local anchorToName = LiveOr("anchorToName", profile.anchorToName)
		local allyLeft, allyRight = VisualBounds(false, TextWidth(dist, fontSize), rootWidth,
			rootScale, isElvui, offsetX, anchorToName, plate, name)
		local totemLeft, totemRight = VisualBounds(samples.totem.icon:IsShown(),
			TextWidth(samples.totem.distance, fontSize), samples.totem.frame:GetWidth(), rootScale, isElvui, offsetX, anchorToName, samples.totem.frame, samples.totem.name)
		local petLeft, petRight = VisualBounds(samples.pet.icon:IsShown(),
			TextWidth(samples.pet.distance, fontSize), samples.pet.frame:GetWidth(), rootScale, isElvui, offsetX, anchorToName, samples.pet.frame, samples.pet.name)
		-- Include GCD space before centering/scaling the three samples. The pet
		-- distance follows the same left neighbour as the live icon-only plate.
		local function GCDBounds(left, right, frame, iconMode)
			if not frame then return left, right end
			if frame.atCastIcon then
				local cast = frame.castIcon:GetParent()
				local _, _, _, castX = cast:GetPoint()
				local point, _, _, iconX = frame.castIcon:GetPoint()
				local edge = (castX or 0) + (iconX or 0)
				if point == "BOTTOMLEFT" then
					edge = edge + cast:GetWidth() / 2
					return math.min(left, edge), math.max(right, edge + frame:GetWidth())
				end
				edge = edge - cast:GetWidth() / 2
				return math.min(left, edge - frame:GetWidth()), math.max(right, edge)
			end
			local extra = frame:GetWidth() + 4
			if iconMode then return left - extra, right end
			if frame.castIcon then return left - extra, right end
			extra = extra + math.abs(frame.x or 0)
			if frame.right then return left, right + extra end
			return left - extra, right
		end
		allyLeft, allyRight = GCDBounds(allyLeft, allyRight, allyGCD)
		petLeft, petRight = GCDBounds(petLeft, petRight, petGCD, samples.pet.icon:IsShown())
        local petCast=mode=="legion" and samples.pet.frame._suiLegionPreviewCast
        if petCast and samples.pet.icon:IsShown() and petCast.castOwner:IsShown() then
            local half=petCast.cast:GetWidth()/2
            petLeft=math.min(petLeft,-half-petCast.castIcon:GetWidth()/2)
            petRight=math.max(petRight,half)
        end
		local gap = 14
		local allyX = -(allyRight - totemLeft + gap)
		local totemX = 0
		local petX = totemRight - petLeft + gap
		local left = allyX + allyLeft
		local right = petX + petRight
		local shift = -(left + right) / 2
		allyX, totemX, petX = allyX + shift, totemX + shift, petX + shift
		-- Keep the visible health bar on the icon centre line, rather than
		-- centring ElvUI's taller invisible clickable frame.
		local function SampleY(root, icon)
			return isElvui and not icon and (-6 - (root._suiPreviewVisualCenterY or 0)) or 0
		end
		plate:ClearAllPoints(); plate:SetPoint("CENTER", stage, "CENTER", allyX, SampleY(plate))
		samples.totem.frame:ClearAllPoints()
		samples.totem.frame:SetPoint("CENTER", stage, "CENTER", totemX, SampleY(samples.totem.frame, samples.totem.icon:IsShown()))
		samples.pet.frame:ClearAllPoints()
		samples.pet.frame:SetPoint("CENTER", stage, "CENTER", petX, SampleY(samples.pet.frame, samples.pet.icon:IsShown()))
		local contentWidth = right - left + 24
		local availableWidth = (host:GetWidth() or 0) - 24
		local viewScale = baseScale
		if availableWidth > 0 and contentWidth > 0 then
			viewScale = math.min(baseScale, availableWidth / contentWidth)
		end
		stage:SetScale(viewScale)
		host._viewScale = viewScale
		host._previewLayout = {
			ally = {x = allyX, left = allyLeft, right = allyRight},
			totem = {x = totemX, left = totemLeft, right = totemRight},
			pet = {x = petX, left = petLeft, right = petRight},
			contentWidth = contentWidth,
		}

		if mod and mod.StyleNameplateLayersPreview then mod:StyleNameplateLayersPreview(plate,health) end
		dist:SetTextColor(1, 1, 1, 1)
		for _, sample in pairs(samples) do
			sample.distance:SetTextColor(1, 1, 1, 1)
		end
	end

	host.LayoutLive = function()
		Layout()
	end
	host.RefreshLayout = Layout
	host.Refresh = function()
		if host._notice and type(host._noticeTextFn) == "function" then
			local ok, text = pcall(host._noticeTextFn)
			if ok and text then
				host._notice:SetText(tostring(text))
			end
		end
		Layout()
	end

	host:SetScript("OnSizeChanged", Layout)
	host:SetScript("OnShow", Layout)
	host:SetScript("OnUpdate", function(self)
		self:SetScript("OnUpdate", nil)
		Layout()
	end)

	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(Preview, host) else tinsert(Preview._instances, host) end
	Layout()
	return host
end
