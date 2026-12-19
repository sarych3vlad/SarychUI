-- SarychUI Auras - live options preview (Target / Focus / ToT + aura icons).

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local ipairs = ipairs
local pairs = pairs
local tinsert = table.insert
local tonumber = tonumber

SarychUI = SarychUI or {}

local function MakeBucket(name)
	SarychUI[name] = SarychUI[name] or {}
	local bucket = SarychUI[name]
	bucket._instances = bucket._instances or {}
	bucket._live = bucket._live or {}

	function bucket:SetLiveValue(key, value)
		self._live[key] = value
		self:RefreshAll()
	end

	function bucket:ClearLiveValue(key)
		if key then
			self._live[key] = nil
		else
			for k in pairs(self._live) do
				self._live[k] = nil
			end
		end
	end

	function bucket:RefreshAll()
		local alive = {}
		for _, inst in ipairs(self._instances) do
			if inst and inst.GetParent and inst:GetParent() then
				tinsert(alive, inst)
				if inst.Refresh then inst:Refresh() end
			elseif inst then
				if inst.Hide then inst:Hide() end
				if inst.SetParent then inst:SetParent(nil) end
			end
		end
		self._instances = alive
	end

	function bucket:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
		for _, inst in ipairs(self._instances) do
			if inst then
				if inst.SetScript then
					inst:SetScript("OnUpdate", nil)
					inst:SetScript("OnShow", nil)
					inst:SetScript("OnSizeChanged", nil)
				end
				if inst.SetBackdrop then
					inst:SetBackdrop(nil)
				end
				if inst.Hide then inst:Hide() end
				if inst.ClearAllPoints then inst:ClearAllPoints() end
				if inst.SetParent then inst:SetParent(nil) end
			end
		end
		self._instances = {}
	end

	return bucket
end

--------------------------------------------------------------------
SarychUI.AurasPreview = MakeBucket("AurasPreview")
local Preview = SarychUI.AurasPreview

-- Blizzard TargetFrame.lua aura layout constants (3.3.5).
-- LARGE_AURA_SIZE=21, SMALL_AURA_SIZE=17 - most target auras use small.
local AURA_START_X = 5
local AURA_START_Y = 32
local AURA_OFFSET_Y = 3
local AURA_SIZE = 17
local BLIZZ_SMALL = 17
local BLIZZ_LARGE = 21
local BLIZZ_ROW = 122
local TOT_AURA_ROW_WIDTH = 101
local NUM_TOT_AURA_ROWS = 2
local BUFF_OFFSET_X = 3
local DEBUFF_OFFSET_X = 4
local TOT_DEBUFF_SIZE = 12



local BUFF_ICONS = {
	"Interface\\Icons\\Spell_Holy_FlashHeal",
	"Interface\\Icons\\Spell_Nature_Rejuvenation",
	"Interface\\Icons\\Ability_Warrior_BattleShout",
	"Interface\\Icons\\Spell_Magic_LesserInvisibilty",
	"Interface\\Icons\\Spell_Holy_PowerWordShield",
}

local DEBUFF_ICONS = {
	"Interface\\Icons\\Spell_Shadow_ShadowWordPain",
	"Interface\\Icons\\Spell_Frost_FrostBolt02",
	"Interface\\Icons\\Ability_DualWield",
	"Interface\\Icons\\Spell_Nature_FaerieFire",
}

-- DebuffTypeColor-style borders (Blizzard DebuffTypeColor).
local DEBUFF_COLORS = {
	{ 0.80, 0.00, 0.00 }, -- none / physical
	{ 0.20, 0.60, 1.00 }, -- Magic (dispellable)
	{ 0.00, 0.60, 0.00 }, -- Poison
	{ 0.60, 0.00, 1.00 }, -- Curse
}

local function AurasDB()
	local mods = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return mods and mods.auras or {}
end

local function Live(key, fallback)
	local live = Preview._live
	if live[key] ~= nil then
		return live[key]
	end
	local db = AurasDB()
	local v = db[key]
	if v == nil then return fallback end
	return v
end

local function LiveFlag(key, fallback)
	if (key == "hideTargetAuras" or key == "hideFocusAuras" or key == "hideTargetOfTargetAuras")
		and AurasDB().frameAuraHidingEnabled == false then return false end
	local v = Live(key, fallback)
	return v == 1 or v == true
end

-- One aura icon (buff or debuff). Optional Stealable glow / debuff border.
local function UseStyleTextures()
	local style = SarychUI_InterfaceStyle
	if not (style and style.enabled and style.UseStyleTextures()) then
		return false
	end
	return true
end

local function MakeAuraIcon(parent, size, iconPath, opts)
	opts = opts or {}
	local f = CreateFrame("Frame", nil, parent, nil, "auras.preview:1")
	f:SetSize(size, size)
	f._selfAura = opts.selfAura and true or false

	local dark = UseStyleTextures()
	local icon = f:CreateTexture(nil, "BACKGROUND")
	if dark then
		SarychUI.Frameworks.ApplyButtonIconCrop(icon, f, SarychUI_InterfaceStyle:ButtonCrop(f))
	else
		icon:SetAllPoints()
		icon:SetTexCoord(0, 1, 0, 1)
	end
	icon:SetTexture(iconPath)

	if dark or opts.debuffColor then
		local border = f:CreateTexture(nil, "OVERLAY")
		local c = opts.debuffColor
		if dark then
			local style = SarychUI_InterfaceStyle
			style:FitMatte(f, icon)
			border:SetTexture(style.normalTexture)
			border:SetTexCoord(0, 1, 0, 1)
			border:SetAllPoints(f)
			if c and style:GetDebuffOriginalColor() then
				local _, _, _, a = style.GetColor()
				border:SetVertexColor(c[1], c[2], c[3], a)
			else
				border:SetVertexColor(style:GetButtonBorderColor())
			end
		else
			border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays")
			border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
			border:SetPoint("TOPLEFT", -1, 1)
			border:SetPoint("BOTTOMRIGHT", 1, -1)
			border:SetVertexColor(c[1], c[2], c[3])
		end
		f.border = border
	else
		f.border = nil
	end

	if opts.stealable then
		local steal = f:CreateTexture(nil, "OVERLAY")
		steal:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Stealable")
		steal:SetBlendMode("ADD")
		steal:SetSize(size + 3, size + 3)
		steal:SetPoint("CENTER", 0, 0)
		f.stealable = steal
	end

	function f:ApplySize(newSize)
		self:SetSize(newSize, newSize)
		if dark then
			SarychUI.Frameworks.ApplyButtonIconCrop(icon, self, SarychUI_InterfaceStyle:ButtonCrop(self))
			SarychUI_InterfaceStyle:FitMatte(self, icon)
		end
		if self.stealable then
			self.stealable:SetSize(newSize + 3, newSize + 3)
		end
	end

	return f
end

local function AuraPreviewSizes()
	local custom = LiveFlag("changeFrameAuraSize", false)
	local small = custom and tonumber(Live("frameAuraOtherSize", 23)) or BLIZZ_SMALL
	local large = custom and tonumber(Live("frameAuraSelfSize", 23)) or BLIZZ_LARGE
	local maxRow = custom and tonumber(Live("frameAuraRowWidth", 122)) or BLIZZ_ROW
	return small or BLIZZ_SMALL, large or BLIZZ_LARGE, maxRow or BLIZZ_ROW
end

-- TargetFrame_UpdateBuffAnchor / TargetFrame_UpdateDebuffAnchor (3.3.5).
-- Grow-up flips TOPLEFT/BOTTOMLEFT so new rows stack above the frame.
local function AuraGrowPoints()
	if LiveFlag("frameAurasGrowUp", false) then
		return "BOTTOM", "TOP", tonumber(Live("frameAurasGrowUpY", -17)) or -17
	end
	return "TOP", "BOTTOM", AURA_START_Y
end

local function UpdateBuffAnchor(unitFrame, icons, index, numDebuffs, anchorIndex, size, offsetX, offsetY)
	local buff = icons[index]
	if not buff then return end
	buff:ApplySize(size)
	buff:ClearAllPoints()
	local buffs = unitFrame.buffs
	local debuffs = unitFrame.debuffs
	local point, relativePoint, startY = AuraGrowPoints()
	local stackY = LiveFlag("frameAurasGrowUp", false) and offsetY or -offsetY
	local containerY = LiveFlag("frameAurasGrowUp", false) and AURA_OFFSET_Y or -AURA_OFFSET_Y

	if index == 1 then
		if unitFrame._friendly or numDebuffs == 0 then
			buff:SetPoint(point .. "LEFT", unitFrame, relativePoint .. "LEFT", AURA_START_X, startY)
		else
			buff:SetPoint(point .. "LEFT", debuffs, relativePoint .. "LEFT", 0, stackY)
		end
		buffs:ClearAllPoints()
		buffs:SetPoint(point .. "LEFT", buff, point .. "LEFT", 0, 0)
		buffs:SetPoint(relativePoint .. "LEFT", buff, relativePoint .. "LEFT", 0, containerY)
	elseif anchorIndex ~= (index - 1) then
		buff:SetPoint(point .. "LEFT", icons[anchorIndex], relativePoint .. "LEFT", 0, stackY)
		buffs:SetPoint(relativePoint .. "LEFT", buff, relativePoint .. "LEFT", 0, containerY)
	else
		buff:SetPoint(point .. "LEFT", icons[anchorIndex], point .. "RIGHT", offsetX, 0)
	end
end

local function UpdateDebuffAnchor(unitFrame, icons, index, numBuffs, anchorIndex, size, offsetX, offsetY)
	local buff = icons[index]
	if not buff then return end
	buff:ApplySize(size)
	buff:ClearAllPoints()
	local buffs = unitFrame.buffs
	local debuffs = unitFrame.debuffs
	local point, relativePoint, startY = AuraGrowPoints()
	local stackY = LiveFlag("frameAurasGrowUp", false) and offsetY or -offsetY
	local containerY = LiveFlag("frameAurasGrowUp", false) and AURA_OFFSET_Y or -AURA_OFFSET_Y

	if index == 1 then
		if unitFrame._friendly and numBuffs > 0 then
			buff:SetPoint(point .. "LEFT", buffs, relativePoint .. "LEFT", 0, stackY)
		else
			buff:SetPoint(point .. "LEFT", unitFrame, relativePoint .. "LEFT", AURA_START_X, startY)
		end
		debuffs:ClearAllPoints()
		debuffs:SetPoint(point .. "LEFT", buff, point .. "LEFT", 0, 0)
		debuffs:SetPoint(relativePoint .. "LEFT", buff, relativePoint .. "LEFT", 0, containerY)
	elseif anchorIndex ~= (index - 1) then
		buff:SetPoint(point .. "LEFT", icons[anchorIndex], relativePoint .. "LEFT", 0, stackY)
		debuffs:SetPoint(relativePoint .. "LEFT", buff, relativePoint .. "LEFT", 0, containerY)
	else
		buff:SetPoint(point .. "LEFT", icons[index - 1], point .. "RIGHT", offsetX, 0)
	end
end

-- TargetFrame_UpdateAuraPositions: wrap by maxRowWidth, chain TOPLEFT.
local function UpdateAuraPositions(unitFrame, icons, numOpposite, updateFunc, maxRowWidth, offsetX, small, large, fullRowWidth)
	local offsetY = AURA_OFFSET_Y
	local rowWidth = 0
	local firstOnRow = 1
	local n = #icons
	for i = 1, n do
		local size
		if icons[i]._selfAura then
			size = large
			offsetY = AURA_OFFSET_Y + AURA_OFFSET_Y
		else
			size = small
		end
		if i == 1 then
			rowWidth = size
			unitFrame.auraRows = (unitFrame.auraRows or 0) + 1
		else
			rowWidth = rowWidth + size + offsetX
		end
		if rowWidth > maxRowWidth then
			updateFunc(unitFrame, icons, i, numOpposite, firstOnRow, size, offsetX, offsetY)
			rowWidth = size
			unitFrame.auraRows = (unitFrame.auraRows or 0) + 1
			firstOnRow = i
			offsetY = AURA_OFFSET_Y
			if unitFrame.auraRows > NUM_TOT_AURA_ROWS then
				maxRowWidth = fullRowWidth
			end
		else
			updateFunc(unitFrame, icons, i, numOpposite, i - 1, size, offsetX, offsetY)
		end
	end
end

local function LayoutUnitAuras(unitFrame, haveToT)
	if not unitFrame or not unitFrame._buffIcons then return end
	local small, large, rowW = AuraPreviewSizes()
	local custom = LiveFlag("changeFrameAuraSize", false)
	local growUp = LiveFlag("frameAurasGrowUp", false)
	local totRow = (haveToT and not custom and not growUp) and TOT_AURA_ROW_WIDTH or rowW
	unitFrame.auraRows = 0

	local buffIcons = unitFrame._buffIcons
	local debuffIcons = unitFrame._debuffIcons
	local numBuffs = #buffIcons
	local numDebuffs = #debuffIcons

	-- Same order as TargetFrame_UpdateAuras: buffs, then debuffs.
	UpdateAuraPositions(unitFrame, buffIcons, numDebuffs, UpdateBuffAnchor, totRow, BUFF_OFFSET_X, small, large, rowW)
	local debuffRow = (haveToT and not custom and not growUp and (unitFrame.auraRows or 0) < NUM_TOT_AURA_ROWS) and TOT_AURA_ROW_WIDTH or rowW
	UpdateAuraPositions(unitFrame, debuffIcons, numBuffs, UpdateDebuffAnchor, debuffRow, DEBUFF_OFFSET_X, small, large, rowW)
end

local function AttachAuras(unitFrame, friendly)
	local lvl = (unitFrame:GetFrameLevel() or 1) + 4
	local buffs = CreateFrame("Frame", nil, unitFrame, nil, "auras.preview:2")
	buffs:SetSize(10, 10)
	buffs:SetFrameLevel(lvl)
	local debuffs = CreateFrame("Frame", nil, unitFrame, nil, "auras.preview:3")
	debuffs:SetSize(10, 10)
	debuffs:SetFrameLevel(lvl)
	unitFrame.buffs = buffs
	unitFrame.debuffs = debuffs
	unitFrame._friendly = friendly and true or false

	-- Hostile frame: debuffs on top. Own (large) auras sit together first,
	-- then other (small) auras - same visual as player DoTs leading the row.
	local buffIcons = {}
	for i = 1, 6 do
		buffIcons[i] = MakeAuraIcon(unitFrame, AURA_SIZE, BUFF_ICONS[((i - 1) % #BUFF_ICONS) + 1], {
			stealable = (i == 2 or i == 4),
			selfAura = false,
		})
		buffIcons[i]:SetFrameLevel(lvl)
	end
	local debuffIcons = {}
	for i = 1, 4 do
		debuffIcons[i] = MakeAuraIcon(unitFrame, AURA_SIZE, DEBUFF_ICONS[((i - 1) % #DEBUFF_ICONS) + 1], {
			debuffColor = DEBUFF_COLORS[((i - 1) % #DEBUFF_COLORS) + 1],
			selfAura = (i <= 2),
		})
		debuffIcons[i]:SetFrameLevel(lvl)
	end
	unitFrame._buffIcons = buffIcons
	unitFrame._debuffIcons = debuffIcons
end

local function SetUnitAurasShown(unitFrame, shown)
	if not unitFrame then return end
	local function setList(list)
		if not list then return end
		for _, icon in ipairs(list) do
			if shown then icon:Show() else icon:Hide() end
		end
	end
	setList(unitFrame._buffIcons)
	setList(unitFrame._debuffIcons)
end

local function SetStealableVisible(unitFrame, show)
	if not unitFrame or not unitFrame._buffIcons then return end
	for _, icon in ipairs(unitFrame._buffIcons) do
		if icon.stealable then
			if show then
				icon.stealable:Show()
			else
				icon.stealable:Hide()
			end
		end
	end
end

local function MakeToTDebuffs(parent)
	local row = CreateFrame("Frame", nil, parent, nil, "auras.preview:4")
	row:SetSize(TOT_DEBUFF_SIZE * 2 + 1, TOT_DEBUFF_SIZE * 2 + 1)
	local icons = {}
	for i = 1, 4 do
		local icon = MakeAuraIcon(row, TOT_DEBUFF_SIZE, DEBUFF_ICONS[((i - 1) % #DEBUFF_ICONS) + 1], {
			debuffColor = DEBUFF_COLORS[1],
		})
		if i == 1 then
			icon:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
		elseif i == 2 then
			icon:SetPoint("LEFT", icons[1], "RIGHT", 1, 0)
		elseif i == 3 then
			icon:SetPoint("TOPLEFT", icons[1], "BOTTOMLEFT", 0, -1)
		else
			icon:SetPoint("LEFT", icons[3], "RIGHT", 1, 0)
		end
		icons[i] = icon
	end
	row._icons = icons
	return row
end

local FRAME_SCALE = SarychUI.UnitFramePreview.SCALE
local FRAME_W = 232
local FRAME_H = 100
local FRAME_GAP = 12
local PREVIEW_H = 158

function Preview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.UnitFramePreview:CreateHost(parent, PREVIEW_H)

	-- Same two-frame row as Frames preview: target left, focus right.
	local wrap = CreateFrame("Frame", nil, stage, nil, "auras.preview:15")
	wrap:SetSize(FRAME_W * 2 + FRAME_GAP, FRAME_H + 72)
	wrap:SetScale(FRAME_SCALE)
	wrap:SetPoint("TOP", stage, "TOP", 0, -2)

	local function Pair(unit, label, childUnit, childLabel)
		local main = SarychUI.UnitFramePreview:Create(wrap, unit, { label = label })
		AttachAuras(main, false)
		local child = SarychUI.UnitFramePreview:Create(wrap, childUnit, { label = childLabel })
		child:SetFrameLevel((main:GetFrameLevel() or 1) + 6)
		local icons = MakeToTDebuffs(child)
		icons:SetPoint("TOPLEFT", child, "TOPRIGHT", 4, -10)
		return main, child, icons
	end
	local target, tot, totAuras = Pair("target", "ui.target_1d6ae787", "targettarget", "ui.unit_frames.target_target")
	local focus, fot, fotAuras = Pair("focus", "ui.focus_1913a1d2", "focustarget", "ui.unit_frames.focus_target")
	host._target, host._tot, host._totAuras = target, tot, totAuras
	host._focus, host._fot, host._fotAuras = focus, fot, fotAuras

	local function Layout()
		local hideFocus = LiveFlag("hideFocusAuras", true)
		local hideTarget = LiveFlag("hideTargetAuras", false)
		local hideToT = LiveFlag("hideTargetOfTargetAuras", true)
		local showDispel = LiveFlag("enableDispelHighlight", true)
		local growUp = LiveFlag("frameAurasGrowUp", false)
		local startY = tonumber(Live("frameAurasGrowUpY", -17)) or -17

		local small, large = AuraPreviewSizes()
		local topPad, bottom = 0, 0
		local function Measure(main, child, icons, live, secondary, hidden)
			SarychUI.UnitFramePreview:Refresh(main)
			SarychUI.UnitFramePreview:Refresh(child)
			if hideToT then icons:Hide() else icons:Show() end
			LayoutUnitAuras(main, child:IsShown() and not growUp)
			SetUnitAurasShown(main, not hidden)
			if not hidden then SetStealableVisible(main, showDispel) end

			-- Read the applied anchor even when the unit is absent. Its offsets
			-- already include the native base and are expressed in child units.
			local x, y = -35, -10
			local parentScale, childScale = 1, 1
			if live and secondary then
				local point, relative, other, dx, dy = secondary:GetPoint(1)
				if point == "BOTTOMRIGHT" and relative == live and other == "BOTTOMRIGHT" then
					x, y = dx or 0, dy or 0
				end
				local uiScale = UIParent:GetEffectiveScale()
				parentScale = live:GetEffectiveScale() / uiScale
				childScale = secondary:GetEffectiveScale() / uiScale
			end
			main:SetScale(parentScale)
			child:SetScale(childScale)
			child:ClearAllPoints()
			child:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", x, y)

			-- Measure both frames in wrap coordinates before fitting the row.
			local w, h = main:GetWidth() * parentScale, main:GetHeight() * parentScale
			local right, base = w + x * childScale, h - y * childScale
			local left = math.min(0, right - child:GetWidth() * childScale)
			local extra = hideToT and 0 or (4 + icons:GetWidth()) * childScale
			topPad = math.max(topPad, child:GetHeight() * childScale - base)
			bottom = math.max(bottom, h, base)
			local rows = not hidden and main.auraRows or 0
			if rows > 0 then
				local auraHeight = rows * (math.max(small, large) + 2 * AURA_OFFSET_Y)
				if growUp then topPad = math.max(topPad, (startY + auraHeight) * parentScale)
				else bottom = math.max(bottom, h + (auraHeight - AURA_START_Y) * parentScale) end
			end
			return math.max(w, right + extra) - left, -left, parentScale
		end
		local tw, tx, ts = Measure(target, tot, totAuras, TargetFrame, TargetFrameToT, hideTarget)
		local fw, fx, fs = Measure(focus, fot, fotAuras, FocusFrame, FocusFrameToT, hideFocus)
		local height = topPad + bottom
		wrap:SetSize(tw + FRAME_GAP + fw, height)
		local width = host:GetWidth()
		if not width or width <= 0 then width = parent:GetWidth() end
		if not width or width <= 0 then width = wrap:GetWidth() * FRAME_SCALE + 12 end
		wrap:SetScale(math.min(FRAME_SCALE, math.max(1, width - 12) / wrap:GetWidth(),
			math.max(1, host:GetHeight() - 16) / height))
		target:ClearAllPoints()
		focus:ClearAllPoints()
		target:SetPoint("TOPLEFT", wrap, "TOPLEFT", tx / ts, -topPad / ts)
		focus:SetPoint("TOPLEFT", wrap, "TOPLEFT", (tw + FRAME_GAP + fx) / fs, -topPad / fs)
	end

	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	host:SetScript("OnSizeChanged", Layout)
	Layout()
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host) else tinsert(self._instances, host) end
	return host
end
