-- SarychUI Plates Auras - live layout preview for options (sizes / positions).
-- One module-wide native plate; the selected settings group owns the highlight.

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local pairs = pairs
local ipairs = ipairs
local type = type
local tonumber = tonumber
local tostring = tostring
local tinsert = table.insert
local pcall = pcall
local math_max = math.max
local math_min = math.min
local math_floor = math.floor

SarychUI = SarychUI or {}
SarychUI.PlatesAurasLayoutPreview = SarychUI.PlatesAurasLayoutPreview or {}
local Preview = SarychUI.PlatesAurasLayoutPreview

local PREVIEW_H = 138
local PREVIEW_MAX_H = 180
local NOTICE_H = 18
local PLATE_W = 128
local PLATE_H = 12
local DIM_A = 0.40
local ACTIVE_A = 1
local ACTIVE_BORDER = { 1, 0.82, 0.2, 1 }
local DIM_BORDER = { 0.35, 0.35, 0.38, 0.7 }
local SLOT_FILL = { 0.12, 0.12, 0.14, 0.95 }
local ACTIVE_FILL = { 0.32, 0.26, 0.06, 0.98 }

local SAMPLE_ICONS = {
	control = "Interface\\Icons\\Spell_Nature_Polymorph",
	cast = "Interface\\Icons\\Spell_Shadow_PsychicScream",
	mobility = "Interface\\Icons\\Ability_Rogue_Trip",
	other = "Interface\\Icons\\Spell_Holy_DivineIntervention",
	player = "Interface\\Icons\\Ability_Warrior_Charge",
}

local RESPONSIVE_SCALE_DEFAULTS = {
	center = { enabled = true, factor = 0.55, maxBonus = 0.20 },
}

Preview._instances = Preview._instances or {}
Preview._activeKey = nil
Preview._live = Preview._live or {}

local function Module()
	return SarychUI and SarychUI.GetModule and SarychUI:GetModule("plates_auras")
end

local function DisplayProfile()
	local mod = Module()
	if mod and mod.EnsureProfiles then
		mod:EnsureProfiles()
	end
	if mod and mod.GetActiveDisplayProfile then
		return mod:GetActiveDisplayProfile()
	end
	return nil
end

local function ReadSizes()
	local p = DisplayProfile()
	return (p and p.sizes) or {}
end

local function ReadPositions()
	local p = DisplayProfile()
	return (p and p.positions) or {}
end

local function ReadDisplay()
	local p = DisplayProfile()
	return (p and p.display) or {}
end

local function ReadPlayerSpacing()
	local p = DisplayProfile()
	local layout = p and p.layout and p.layout.player
	return (layout and layout.spacing) or 2
end

local function IsElvUIPreviewMode()
	local mod = Module()
	return mod and mod.GetActiveProfileMode and mod:GetActiveProfileMode() == "elvui"
end

local function ReadLayoutSlot(slotName)
	local p = DisplayProfile()
	local layout = p and p.layout and p.layout[slotName]
	return layout or {}
end

local function ReadResponsiveScale(slotName)
	local p = DisplayProfile()
	local cfg = p and p.plateResponsiveScale and p.plateResponsiveScale[slotName]
	local defaults = RESPONSIVE_SCALE_DEFAULTS[slotName] or {}
	if type(cfg) ~= "table" then
		return {
			enabled = defaults.enabled,
			factor = defaults.factor,
			maxBonus = defaults.maxBonus,
		}
	end
	local enabled = cfg.enabled
	if enabled == nil then enabled = defaults.enabled end
	local factor = cfg.factor
	if factor == nil then factor = defaults.factor end
	local maxBonus = cfg.maxBonus
	if maxBonus == nil then maxBonus = defaults.maxBonus end
	return {
		enabled = enabled,
		factor = factor,
		maxBonus = maxBonus,
	}
end

local function LiveOrSlot(slotName, key, fallback)
	local compound = tostring(slotName) .. "." .. tostring(key)
	local live = Preview._live[compound]
	if live ~= nil then
		return live
	end
	return fallback
end

local function LiveOr(key, fallback)
	local live = Preview._live[key]
	if live ~= nil then
		return live
	end
	return fallback
end

local function Num(v, default)
	v = tonumber(v)
	if v == nil then return default end
	return v
end

-- Checkbox widgets push 1/0 (and 0 is truthy in Lua). Only true/1 count as on.
local function FlagOn(v)
	return v == true or v == 1
end

local function ResponsiveBonus(slotName, plateScale)
	local defaults = RESPONSIVE_SCALE_DEFAULTS[slotName] or {}
	local cfg = ReadResponsiveScale(slotName)
	local enabled = LiveOrSlot(slotName, "enabled", cfg.enabled)
	if enabled == nil then
		enabled = defaults.enabled
	end
	if enabled == false then
		return 0
	end
	local factor = Num(LiveOrSlot(slotName, "factor", cfg.factor), defaults.factor or 0)
	local maxBonus = Num(LiveOrSlot(slotName, "maxBonus", cfg.maxBonus), defaults.maxBonus or 0)
	local delta = math_max(0, (plateScale or 1) - 1)
	return math_min(maxBonus, delta * factor)
end

local function ProportionalExtra(slotName, plateW, plateH)
	local slot = ReadLayoutSlot(slotName)
	local mode = LiveOrSlot(slotName, "offsetMode", slot.offsetMode)
	-- Toggle widgets push boolean live values; profile stores "proportional"/"fixed".
	local proportional = (mode == "proportional") or (mode == true)
	if not proportional then
		return 0, 0
	end
	local wf = Num(LiveOrSlot(slotName, "widthFactor", slot.widthFactor), 0)
	local hf = Num(LiveOrSlot(slotName, "heightFactor", slot.heightFactor), 0)
	return plateW * wf, plateH * hf
end

-- Resolve the composition in stage-local coordinates. Screen bounds can still
-- describe the previous layout during the first show (especially FontStrings).
-- Reading anchors also makes fitting independent of the window's position.
local POINTS = {
	BOTTOMLEFT={0,0}, BOTTOM={.5,0}, BOTTOMRIGHT={1,0},
	LEFT={0,.5}, CENTER={.5,.5}, RIGHT={1,.5},
	TOPLEFT={0,1}, TOP={.5,1}, TOPRIGHT={1,1},
}
local function LocalBounds(stage)
	local scales, rects, visiting = {[stage]=1}, {}, {}
	rects[stage] = {-.5, -.5, 1, 1}
	local function Scale(region)
		if not region then return 1 end
		if scales[region] then return scales[region] end
		local scale = Scale(region:GetParent()) * (region.GetScale and region:GetScale() or 1)
		scales[region] = scale
		return scale
	end
	local function Rect(region)
		if not region then return end
		if rects[region] then return rects[region] end
		if visiting[region] then return end
		visiting[region] = true
		local scale = Scale(region)
		local width, height = region:GetWidth() or 0, region:GetHeight() or 0
		if region:GetObjectType() == "FontString" then
			width, height = region:GetStringWidth(), region:GetStringHeight()
		end
		width, height = width * scale, height * scale
		local x1, y1, px1, py1, x2, y2, px2, py2
		for i = 1, (region:GetNumPoints() or 0) do
			local point, anchor, relative, x, y = region:GetPoint(i)
			-- GetPoint is normalized by the client; accept short forms in mocks.
			if type(anchor) == "number" then
				x, y, anchor, relative = anchor, relative, region:GetParent(), point
			end
			anchor = anchor or region:GetParent()
			local rect = Rect(anchor)
			local p, r = POINTS[point], POINTS[relative or point]
			if rect and p and r then
				local ax, ay = rect[1]+rect[3]*r[1]+(x or 0)*scale,
					rect[2]+rect[4]*r[2]+(y or 0)*scale
				if not x1 then x1, y1, px1, py1 = ax, ay, p[1], p[2]
				else
					if p[1] ~= px1 then x2, px2 = ax, p[1] end
					if p[2] ~= py1 then y2, py2 = ay, p[2] end
				end
			end
		end
		if x1 then
			if x2 then width = (x2-x1)/(px2-px1) end
			if y2 then height = (y2-y1)/(py2-py1) end
			rects[region] = {x1-width*px1, y1-height*py1, width, height}
		end
		visiting[region] = nil
		return rects[region]
	end
	return Rect
end

local function IsActive(slotName)
	local selected = Preview._selectedGroup
	return selected == "all" or selected == slotName
end

local function ApplySlotStyle(frame, active)
	if not frame then return end
	if frame.bg then
		local f = active and ACTIVE_FILL or SLOT_FILL
		frame.bg:SetVertexColor(f[1], f[2], f[3], f[4])
	end
	if frame.borderEdges then
		-- Leave a gap between the editing highlight and the spell's own border.
		local padding = active and Preview._spellMode and 4 or 1
		if frame.selectionBorder._padding ~= padding then
			frame.selectionBorder:ClearAllPoints()
			frame.selectionBorder:SetPoint("TOPLEFT", frame.icon, "TOPLEFT", -padding, padding)
			frame.selectionBorder:SetPoint("BOTTOMRIGHT", frame.icon, "BOTTOMRIGHT", padding, -padding)
			frame.selectionBorder._padding = padding
		end
		local b = active and ACTIVE_BORDER or DIM_BORDER
		for _, edge in ipairs(frame.borderEdges) do
			edge:SetVertexColor(b[1], b[2], b[3], b[4])
		end
	end
	if frame.icon then
		frame.icon:SetDesaturated(false)
		frame.icon:SetAlpha(1)
	end
	if frame.label then
		if active then
			frame.label:SetTextColor(1, 0.82, 0.2, 1)
		else
			frame.label:SetTextColor(0.65, 0.65, 0.68, 0.75)
		end
	end
end

local function ApplySlotIconGeometry(slot, size, width, height)
	local icon = slot.icon
	icon:ClearAllPoints()
	icon:SetPoint("CENTER", slot, "CENTER", 0, 0)
	SarychUI.Frameworks.ApplyAuraIconGeometry(icon, size, width, height)
end

local function MakeSlot(parent, iconPath, labelText)
	local f = CreateFrame("Frame", nil, parent, nil, "plates_auras.layout_preview:1")
	f:SetFrameLevel((parent:GetFrameLevel() or 1) + 2)

	local bg = f:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetTexture("Interface\\Buttons\\WHITE8X8")
	bg:SetVertexColor(SLOT_FILL[1], SLOT_FILL[2], SLOT_FILL[3], SLOT_FILL[4])
	f.bg = bg

	local icon = f:CreateTexture(nil, "BORDER")
	icon:SetTexture(iconPath or "Interface\\Icons\\INV_Misc_QuestionMark")
	icon:SetPoint("CENTER", f, "CENTER", 0, 0)
	f.icon = icon
	f.auraIcon = icon
	f._plateAuraPreview = true
	local style = SarychUI_InterfaceStyle
	if style and style.SetPlateAuraActive then
		style:SetPlateAuraActive(f, true)
		local pool = SarychUI.OptionsPool
		if pool and pool.records[f] then
			pool:OnRelease(f, function(owner) style:SetPlateAuraActive(owner, false) end)
		end
	end
	f._sampleTexture = iconPath
	-- Rectangular player textures can extend beyond their slot. Outline the
	-- visible texture on a higher frame level so none of the four sides is covered.
	local border = CreateFrame("Frame", nil, f, nil, "plates_auras.layout_preview:border")
	border:SetFrameLevel(f:GetFrameLevel() + 1)
	border:SetPoint("TOPLEFT", icon, "TOPLEFT", -1, 1)
	border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
	f.selectionBorder, f.borderEdges = border, {}
	local timer = border:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	timer:SetPoint("CENTER", icon, "CENTER", 0, 0)
	timer:Hide()
	f.cooldownText = timer
	for _, side in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
		local edge = border:CreateTexture(nil, "OVERLAY")
		edge:SetTexture("Interface\\Buttons\\WHITE8X8")
		if side == "TOP" or side == "BOTTOM" then
			edge:SetPoint(side .. "LEFT", border, side .. "LEFT", 0, 0)
			edge:SetPoint(side .. "RIGHT", border, side .. "RIGHT", 0, 0)
			edge:SetHeight(1)
		else
			edge:SetPoint("TOP" .. side, border, "TOP" .. side, 0, 0)
			edge:SetPoint("BOTTOM" .. side, border, "BOTTOM" .. side, 0, 0)
			edge:SetWidth(1)
		end
		edge:SetVertexColor(unpack(DIM_BORDER))
		tinsert(f.borderEdges, edge)
	end

	if labelText then
		local fs = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		fs:SetPoint("BOTTOM", f, "TOP", 0, 1)
		fs:SetText(labelText)
		fs:SetTextColor(0.65, 0.65, 0.68, 0.75)
		f.label = fs
	end
	return f
end

local function SampleIcon(slot, spellID)
	local texture = GetSpellInfo and select(3, GetSpellInfo(spellID))
	return texture or SAMPLE_ICONS[slot]
end

-- Hover and slider focus never change the selected aura group.
function Preview:SetActiveKey() end

function Preview:SetSelectedGroup(group, spellMode)
	spellMode = not not spellMode
	local changed = self._selectedGroup ~= group or self._spellMode ~= spellMode or self._selectedSpell ~= nil
	self._selectedGroup = group
	self._spellMode = not not spellMode
	self._selectedSpell = nil
	if changed then self:RefreshAll() end
end

function Preview:SetSelectedSpell(spellID)
	self._selectedSpell = spellID
	self:RefreshSelectedSpell()
end

function Preview:RefreshSelectedSpell()
	for _, host in ipairs(self._instances) do
		if host.RefreshSelectedSpell then host:RefreshSelectedSpell() end
	end
end

function Preview:SetLiveValue(key, value)
	if key == nil then return end
	self._live[key] = value
	if SarychUI and SarychUI.ApplyOptionsPreviewLive then
		SarychUI.ApplyOptionsPreviewLive(self, key, value)
	else
		for _, inst in ipairs(self._instances) do
			if inst and inst.LayoutLive then
				inst:LayoutLive(key)
			elseif inst and inst.RefreshLayout then
				inst:RefreshLayout()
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
	if SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging() then
		return
	end
	self:RefreshAll()
end

function Preview:RefreshAll()
	local alive = {}
	for _, inst in ipairs(self._instances) do
		if inst and inst.GetParent and inst:GetParent() and inst.spacer and inst.spacer:GetParent() then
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

function Preview:Create(parent, tab, noticeText)
	-- The options window owns this host across the module tabs.
	self:ClearStickyHosts()
	local T = SarychUI.OptionsTheme

	local host = CreateFrame("Frame", nil, parent, nil, "plates_auras.layout_preview:3")
	host:SetHeight(PREVIEW_H)
	host.spacer = host
	if type(noticeText) == "function" then
		host._noticeTextFn = noticeText
		local ok, text = pcall(noticeText)
		noticeText = (ok and text) or ""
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
	local widgets = SarychUI.OptionsWidgets
	if widgets then
		local reset = widgets:Button(host, SarychUI:T("ui.plates_auras.reset_all"), function()
			local mod = Module()
			if mod and mod.ConfirmResetDisplayProfile then mod:ConfirmResetDisplayProfile() end
		end)
		reset:SetPoint("TOPRIGHT", host, "TOPRIGHT", -8, -3)
		reset:SetHeight(NOTICE_H)
		reset.label:SetFontObject(T.fonts.nav)
		reset:SetWidth(math_max(90, reset.label:GetStringWidth() + 20))
		reset:SetFrameLevel(host:GetFrameLevel() + 10)
		notice:ClearAllPoints()
		notice:SetPoint("TOPLEFT", host, "TOPLEFT", 8, -5)
		notice:SetPoint("RIGHT", reset, "LEFT", -8, 0)
		host._resetAll = reset
	end

	local viewport = CreateFrame("Frame", nil, host, nil, "plates_auras.layout_preview:viewport")
	viewport:SetPoint("TOPLEFT", 12, -(NOTICE_H + 8))
	viewport:SetPoint("BOTTOMRIGHT", -12, 12)
	local stage = CreateFrame("Frame", nil, viewport, nil, "plates_auras.layout_preview:4")
	stage:SetSize(1, 1)
	stage:SetPoint("CENTER", viewport, "CENTER", 0, 0)

	local native = SarychUI.NameplatePreview
	local plate = native and native:Create(stage, "ENEMY_NPC")
	if not plate then
		-- Only used when the isolated preview harness has not loaded nameplates.
		plate = CreateFrame("Frame", nil, stage, nil, "plates_auras.layout_preview:5")
		plate:SetSize(PLATE_W, PLATE_H)
	end
	local auraRoot = CreateFrame("Frame", nil, stage, nil, "plates_auras.layout_preview:root")
	auraRoot:SetAllPoints(plate)
	auraRoot.UnitFrame = plate
	host._plate, host._auraRoot, host._stage = plate, auraRoot, stage

	-- Mirror in-game hierarchy: centerContainer / mobilityContainer / playerFrame.
	local centerContainer = CreateFrame("Frame", nil, auraRoot, nil, "plates_auras.layout_preview:6")
	centerContainer:SetFrameLevel((stage:GetFrameLevel() or 1) + 3)
	local control = MakeSlot(centerContainer, SampleIcon("control", 118))
	local secondControl = MakeSlot(centerContainer, SampleIcon("control", 33786))
	local cast = MakeSlot(centerContainer, SampleIcon("cast", 15487))

	local mobilityContainer = CreateFrame("Frame", nil, auraRoot, nil, "plates_auras.layout_preview:7")
	mobilityContainer:SetFrameLevel((stage:GetFrameLevel() or 1) + 3)
	local other = MakeSlot(mobilityContainer, SampleIcon("other", 642))
	local mobility = MakeSlot(mobilityContainer, SampleIcon("mobility", 1715))

	-- Sibling of centerContainer under stage (mirrors in-game unitFrame parenting).
	local playerFrame = CreateFrame("Frame", nil, auraRoot, nil, "plates_auras.layout_preview:8")
	playerFrame:SetFrameLevel((stage:GetFrameLevel() or 1) + 3)
	local playerSlots = {}
	for i = 1, 12 do
		playerSlots[i] = MakeSlot(playerFrame, SAMPLE_ICONS.player)
	end

	auraRoot.centerContainer, auraRoot.mobilityContainer, auraRoot.playerFrame = centerContainer, mobilityContainer, playerFrame
	host._slots = {control=control, secondControl=secondControl, cast=cast, mobility=mobility, other=other, player=playerSlots}
	local glow = SarychUI.PlatesAurasGlow
	local function PaintNativeBorders(selected, resolved)
		local enabled = ReadDisplay().nativeDebuffColors == true
		local apply = SarychUI.Frameworks.ApplyDebuffTypeBorder
		local samples = {control="Magic", secondControl="Magic", cast="Magic", mobility="none", player="none"}
		for group, entry in pairs(host._slots) do
			local slots = group == "player" and entry or {entry}
			for _, slot in ipairs(slots) do
				local debuffType, harmful = samples[group], samples[group] ~= nil
				if slot == selected or slot == host._duplicateSpellIcon then
					local lib = LibStub and LibStub("LibAuraInfo-1.0", true)
					debuffType = lib and lib.GetDebuffType and lib:GetDebuffType(slot.spellID)
					local kind = resolved and resolved.type
					harmful = kind == "cc" or kind == "silence" or kind == "interrupts"
						or kind == "snare" or kind == "roots" or kind == "disarm"
						or (IsHarmfulSpell and IsHarmfulSpell((GetSpellInfo(slot.spellID))))
					-- FrameXML uses the default red border when a debuff has no
					-- available dispel type. Missing library metadata must not hide it.
					if debuffType == "unknown" then debuffType = nil end
				end
				apply(slot, slot.icon, enabled, harmful, debuffType)
			end
		end
	end
	local function StopSelectedSpell()
		if not glow then return end
		if host._selectedSpellIcon then glow.Stop(host._selectedSpellIcon) end
		if host._duplicateSpellIcon then glow.Stop(host._duplicateSpellIcon) end
	end
	local function CanShowSlot(slot)
		if slot == playerSlots[1] then
			return Num(LiveOr("MAX_PLAYER_AURAS", ReadSizes().MAX_PLAYER_AURAS), 6) > 0
		end
		for group, entry in pairs(host._slots) do
			if entry == slot then return SarychUI.IsPlateAuraGroupEnabled(group) end
		end
	end
	local function RestoreSelectedSpell(slot)
		if not slot then return end
		if glow then glow.Stop(slot) end
		slot.icon:SetTexture(slot._sampleTexture)
		slot.spellID = nil
		-- Restore a disabled spell's sample without overriding a hidden player row.
		if CanShowSlot(slot) then
			slot:Show()
		end
	end
	local function PaintSpell(slot, id, resolved, db)
		if not slot then return end
		slot.icon:SetTexture(select(3, GetSpellInfo(id)) or "Interface\\Icons\\INV_Misc_QuestionMark")
		if not slot.border then
			-- Reuse the real aura glow renderer on the existing layout slot.
			-- The thin selection outline remains independent of the spell's glow.
			slot.border = slot:CreateTexture(nil, "OVERLAY")
			slot.border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
			slot.border:SetBlendMode("ADD")
			slot.border:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			slot.border:SetPoint("CENTER", slot.icon, "CENTER", .4, .5)
			slot.border:Hide()
			if glow then
				glow.Install(slot)
				slot:HookScript("OnHide", function(self) glow.Stop(self) end)
			end
		end
		slot.border:SetSize(slot.icon:GetWidth() * 1.67, slot.icon:GetHeight() * 1.67)
		if resolved.removed or resolved.enabled == false or resolved.enabled == 0
			or (db and (db.enabled == false or db.enabled == 0)) then
			slot:Hide()
			if glow then glow.Stop(slot) end
			return
		end
		if CanShowSlot(slot) then
			slot:Show()
		end
		if not host:IsVisible() or not slot:IsVisible() then
			if glow then glow.Stop(slot) end
			return
		end
		if glow then glow.Start(slot, resolved) end
	end
	local function Highlight(slot, group, extra)
		local active = IsActive(group) or slot == extra or slot == host._selectedSpellIcon
		ApplySlotStyle(slot, active)
		slot:SetAlpha(((not Preview._selectedGroup or active) and ACTIVE_A or DIM_A) * (host._layerAlpha or 1))
	end
	local function SlotFor(group)
		if not SarychUI.IsPlateAuraGroupEnabled(group) then return end
		return group == "player" and playerSlots[1] or host._slots[group]
	end
	host.RefreshSelectedSpell = function()
		local owner = Module()
		local id = Preview._spellMode and Preview._selectedSpell
		local data = id and owner and owner:GetSpellData()[id]
		local db = SarychUI.db and SarychUI.db.profile.modules.plates_auras
		local override = id and db and db.spells and db.spells[id]
		local resolved = {}
		for key, value in pairs(data or {}) do resolved[key] = value end
		for key, value in pairs(override or {}) do resolved[key] = value end
		local slot, extra
		if data then
			local groups = SarychUI.PlateAuraGroupByType
			slot = SlotFor(groups[SarychUI.PlateAuraDisplayType(resolved.type)] or Preview._selectedGroup)
			if resolved.duplicateType then extra = SlotFor(groups[resolved.duplicateType]) end
			if extra == slot then extra = nil end
		end
		if host._selectedSpellIcon ~= slot then RestoreSelectedSpell(host._selectedSpellIcon) end
		if host._duplicateSpellIcon ~= extra then RestoreSelectedSpell(host._duplicateSpellIcon) end
		host._selectedSpellIcon, host._duplicateSpellIcon = slot, extra
		if slot then slot.spellID = id end
		if extra then extra.spellID = id end
		Highlight(control, "control", extra)
		Highlight(secondControl, "control", extra)
		Highlight(cast, "cast", extra)
		Highlight(mobility, "mobility", extra)
		Highlight(other, "other", extra)
		for _, player in ipairs(playerSlots) do Highlight(player, "player", extra) end
		PaintNativeBorders(slot, resolved)
		PaintSpell(slot, id, resolved, db)
		PaintSpell(extra, id, resolved, db)
	end
	local cooldownSlots = {control, secondControl, cast, mobility, other}
	for _, slot in ipairs(playerSlots) do tinsert(cooldownSlots, slot) end
	local timerOptions = {context="nameplateAuras"}
	local function ClearSlotSweep(slot)
		if SarychUI.TextureCooldown then SarychUI.TextureCooldown.Clear(slot) end
		-- Keep native/custom borders above the artwork even without a cooldown.
		slot.icon:SetDrawLayer("BORDER")
		slot.bg:Show()
	end
	local function ClearSlotCooldown(slot)
		ClearSlotSweep(slot)
		slot.cooldownText:Hide()
	end
	local function StopCooldownPreview()
		host:SetScript("OnUpdate", nil)
		host._cooldownStarted = nil
		for _, slot in ipairs(cooldownSlots) do ClearSlotCooldown(slot) end
	end
	local function PaintCooldownPreview()
		local progress = ((GetTime() - host._cooldownStarted) % 8) / 8
		local cc = SarychUI.modules and SarychUI.modules.cc
		for _, slot in ipairs(cooldownSlots) do
			if slot:IsVisible() then
				if host._showCooldownSweep then
					-- The production cooldown places the icon below its sweep.
					slot.bg:Hide()
					SarychUI.TextureCooldown.SetProgress(slot, slot.icon, progress)
				else
					ClearSlotSweep(slot)
				end
				if cc and cc.UpdateTimerText then
					cc:UpdateTimerText(slot.cooldownText, 8 * (1-progress), 8, slot, false, timerOptions)
				else
					slot.cooldownText:Hide()
				end
			else
				ClearSlotCooldown(slot)
			end
		end
	end
	local function Layout()
		if host._layoutBusy or host._placingSharedPreview then return end
		host._layoutBusy = true
		local heightChanged = false
		local sizes = ReadSizes()
		local pos = ReadPositions()
		local disp = ReadDisplay()
		local scale = Num(LiveOr("scale", disp.scale), 1)
		local legion=SarychUI.GetNameplateMode and SarychUI:GetNameplateMode()=="legion"
		local hi=legion and SarychUI:GetModule("health_indicators",true)
		if hi and hi.GetLegionAuraScale then scale=scale*hi:GetLegionAuraScale()*hi:GetLegionConfig().scale end
		local alpha = Num(LiveOr("alpha", disp.alpha), 1)
		local elvuiMode = IsElvUIPreviewMode()
		local altRight = FlagOn(LiveOrSlot("player", "altRight", ReadLayoutSlot("player").altRight))
		local standardIcons = FlagOn(LiveOrSlot("player", "standardIcons", ReadLayoutSlot("player").standardIcons))
		if native then native:Refresh(plate, SarychUI.GetNameplateMode and SarychUI:GetNameplateMode() or (elvuiMode and "elvui" or "classic")) end
		local plateScale = 1
		local plateW = plate.health and plate.health:GetWidth() or PLATE_W
		local plateH = plate.health and plate.health:GetHeight() or PLATE_H
		-- Center can grow with plate; player strip stays at base size.
		local centerMult = 1 + (elvuiMode and ResponsiveBonus("center", plateScale) or 0)

		local szControl = Num(LiveOr("ICON_SIZE_CONTROL", sizes.ICON_SIZE_CONTROL), 46) * centerMult
		local szCast = Num(LiveOr("ICON_SIZE_CAST", sizes.ICON_SIZE_CAST), 46) * centerMult
		local szMob = Num(LiveOr("ICON_SIZE_MOBILITY", sizes.ICON_SIZE_MOBILITY), 30)
		local szOther = Num(LiveOr("ICON_SIZE_OTHER", sizes.ICON_SIZE_OTHER), 30)
		local szPlayer = Num(LiveOr("ICON_SIZE_PLAYER", sizes.ICON_SIZE_PLAYER), 28)
		-- Default: strip frame is square-base * 0.67, icon cropped to width/height.
		-- Alt right: whole square icons, like the Mob/Other slots.
		local playerFrameW = szPlayer
		local playerFrameH = (altRight or standardIcons) and szPlayer or (szPlayer * 0.67)
		-- The row contains the complete icon height in either shape.
		local playerRowH = playerFrameH

		local maxPlayer = math_floor(Num(LiveOr("MAX_PLAYER_AURAS", sizes.MAX_PLAYER_AURAS), 6) + 0.5)
		maxPlayer = math_max(0, math_min(12, maxPlayer))
		local spacing = Num(LiveOr("spacing", ReadPlayerSpacing()), 2)

		local centrY = Num(LiveOr("CentrY", pos.CentrY), 47)
		local playerOffY = Num(LiveOr("PlayerOffsetY", pos.PlayerOffsetY), -7)
		local rightX = Num(LiveOr("RightX", pos.RightX), 5)
		local rightY = Num(LiveOr("RightY", pos.RightY), -10)
		local centerExtraX, centerExtraY = 0, 0
		local playerExtraX, playerExtraY = 0, 0
		local rightExtraX, rightExtraY = 0, 0
		if elvuiMode then
			centerExtraX, centerExtraY = ProportionalExtra("center", plateW, plateH)
			playerExtraX, playerExtraY = ProportionalExtra("player", plateW, plateH)
			rightExtraX, rightExtraY = ProportionalExtra("right", plateW, plateH)
		end
		-- Same drop CC/cast use in-game when the player strip is not under them.
		-- Classic hardcodes 30; ElvUI uses layout.center.noPlayerLift.
		local centerLift = not altRight and maxPlayer > 0
            and SarychUI.Frameworks.AuraPlayerRowLift(szPlayer, standardIcons) or 0
		local centerDrop = 0
		if altRight or maxPlayer == 0 then
			if elvuiMode then
				centerDrop = Num(ReadLayoutSlot("center").noPlayerLift, 30)
			else
				centerDrop = 30
			end
		end
		stage:SetScale(1)
		stage:ClearAllPoints(); stage:SetPoint("CENTER", viewport, "CENTER", 0, 0)
		plate:ClearAllPoints(); plate:SetPoint("CENTER", stage, "CENTER", 0, 0)

		-- centerContainer: CENTER of plate TOP + CentrY (in-game).
		-- Preview uses 1:1 offsets; clamp so icons stay inside the stage.
		local enabled = SarychUI.IsPlateAuraGroupEnabled
		local showControl, showCast = enabled("control"), enabled("cast")
		local showOther, showMobility = enabled("other"), enabled("mobility")
		local function PairSize(a, b)
			return math_max(1, a + b + (a > 0 and b > 0 and 4 or 0)), math_max(1, a, b)
		end
		local centerW, centerH = PairSize(showControl and szControl or 0, showCast and szCast or 0)
		local showSecond = showControl and disp.secondControl == true
		if showSecond then centerW = centerW + szControl + 4 end
		centerContainer:SetScale(scale)
		centerContainer:ClearAllPoints()
		centerContainer:SetSize(centerW, centerH)
		centerContainer:SetPoint("CENTER", plate, "TOP", centerExtraX, centrY + centerExtraY - centerDrop + centerLift)
		if hi and hi.AnchorLegionAuras then hi:AnchorLegionAuras(plate,centerContainer,"center",0,centrY-centerDrop+centerLift) end

		control:ClearAllPoints()
		control:SetSize(szControl, szControl)
		ApplySlotIconGeometry(control, szControl)
		control:SetPoint("LEFT", centerContainer, "LEFT", 0, 0)
		secondControl:ClearAllPoints()
		secondControl:SetSize(szControl, szControl)
		ApplySlotIconGeometry(secondControl, szControl)
		secondControl:SetPoint("LEFT", control, "RIGHT", 4, 0)

		cast:ClearAllPoints()
		cast:SetSize(szCast, szCast)
		ApplySlotIconGeometry(cast, szCast)
		cast:SetPoint("RIGHT", centerContainer, "RIGHT", 0, 0)

		-- mobilityContainer: LEFT of plate RIGHT + RightX/RightY.
		-- In-game when both shown: Other then Mobility (left -> right), gap 4.
		local rightW, rightH = PairSize(showOther and szOther or 0, showMobility and szMob or 0)
		mobilityContainer:SetScale(scale)
		mobilityContainer:ClearAllPoints()
		mobilityContainer:SetSize(rightW, rightH)
		mobilityContainer:SetPoint("LEFT", plate, "RIGHT", rightX + rightExtraX, rightY + rightExtraY)
		if hi and hi.AnchorLegionAuras then hi:AnchorLegionAuras(plate,mobilityContainer,"right",rightX,rightY) end

		other:ClearAllPoints()
		other:SetSize(szOther, szOther)
		ApplySlotIconGeometry(other, szOther)
		other:SetPoint("LEFT", mobilityContainer, "LEFT", 0, 0)

		mobility:ClearAllPoints()
		mobility:SetSize(szMob, szMob)
		ApplySlotIconGeometry(mobility, szMob)
		mobility:SetPoint("LEFT", showOther and other or mobilityContainer, showOther and "RIGHT" or "LEFT", showOther and 4 or 0, 0)

		-- playerFrame: TOP of centerContainer BOTTOM + PlayerOffsetY.
		-- Growth bonus is in pixel sizes; SetScale only carries display.scale (like in-game).
		local showPlayer = maxPlayer > 0
		if showPlayer then
			playerFrame:Show()
			playerFrame:SetScale(scale)
			playerFrame:ClearAllPoints()

			if altRight then
				-- Lift the player block only when a right-hand category is visible.
				playerFrame:SetSize(math_max(2 * playerFrameW + spacing, 1), playerFrameH)
				if showOther or showMobility then
					playerFrame:SetPoint("BOTTOMLEFT", mobilityContainer, "TOPLEFT", 0, spacing)
				else
					playerFrame:SetPoint("BOTTOMLEFT", mobilityContainer, "BOTTOMLEFT", 0, 0)
				end
			else
				playerFrame:SetSize(math_max(maxPlayer * playerFrameW, 1), playerRowH)
				playerFrame:SetPoint("TOP", centerContainer, "BOTTOM", playerExtraX, playerOffY + playerExtraY)
			end

			if hi and hi.AnchorLegionAuras then
				hi:AnchorLegionAuras(plate,centerContainer,"center",centerExtraX,centrY,
					{player=playerFrame,visible=not altRight,offsetY=playerOffY+playerExtraY,centerY=centrY+centerExtraY})
			end
			local totalWidth = (maxPlayer - 1) * (playerFrameW + spacing)
			local startX = -totalWidth / 2
			for i = 1, 12 do
				local slot = playerSlots[i]
				if i <= maxPlayer then
					slot:Show()
					slot:ClearAllPoints()
					slot:SetSize(playerFrameW, playerFrameH)
					if altRight then
						local column = (i - 1) % 2
						local row = math_floor((i - 1) / 2)
						slot:SetPoint("BOTTOMLEFT", playerFrame, "BOTTOMLEFT",
							column * (playerFrameW + spacing), row * (playerFrameH + spacing))
						ApplySlotIconGeometry(slot, szPlayer)
                        if standardIcons then slot.icon:SetTexCoord(0, 1, 0, 1) end
					else
						slot:SetPoint("CENTER", playerFrame, "CENTER", startX + (i - 1) * (playerFrameW + spacing), 0)
						if standardIcons then
                            ApplySlotIconGeometry(slot, szPlayer)
                        else
                            ApplySlotIconGeometry(slot, szPlayer, szPlayer, szPlayer * 0.67)
                        end
					end
				else
					slot:Hide()
				end
			end
		else
			playerFrame:Hide()
		end

		local liveLayout = SarychUI.PlatesAurasElvUI
		if elvuiMode and native and liveLayout then
			local function Anchor(container, slotName, offsetX, offsetY)
				local slot = liveLayout.GetSlotConfig(DisplayProfile(), slotName)
				slot.offsetX, slot.offsetY = offsetX, offsetY
				for _, key in ipairs({"offsetMode", "widthFactor", "heightFactor"}) do
					slot[key] = LiveOrSlot(slotName, key, slot[key])
				end
				if slot.offsetMode == true then slot.offsetMode = "proportional"
				elseif slot.offsetMode == false then slot.offsetMode = "fixed" end
				liveLayout.ApplySlotAnchor(container, auraRoot, slotName, slot)
			end
			Anchor(centerContainer, "center", ReadLayoutSlot("center").offsetX or 0, centrY - centerDrop + centerLift)
			Anchor(mobilityContainer, "right", rightX, rightY)
			if not altRight then Anchor(playerFrame, "player", ReadLayoutSlot("player").offsetX or 0, playerOffY) end
		end

		host._layerAlpha = math_max(0, math_min(1, alpha))
		-- Soft-dim whole containers when their group isn't active.
		centerContainer:SetAlpha(1)
		mobilityContainer:SetAlpha(1)
		playerFrame:SetAlpha(1)
		host._showCooldownSweep = FlagOn(LiveOr("cooldownEnabled", disp.cooldownEnabled)) and SarychUI.TextureCooldown ~= nil
		local cc = SarychUI.modules and SarychUI.modules.cc
		if host._showCooldownSweep or (cc and cc.UpdateTimerText) then
			host._cooldownStarted = host._cooldownStarted or (GetTime() - 2)
			PaintCooldownPreview()
			host:SetScript("OnUpdate", PaintCooldownPreview)
		else
			StopCooldownPreview()
		end
		-- Both tabs share the spell editor's content-fitting viewport.
		-- Changing the selected spell only replaces its slot's artwork/glow;
		-- tab selection itself must not change the composition's geometry.
		local bounds = LocalBounds(stage)
		local function Visible(frame, on)
			if on then frame:Show() else frame:Hide() end
		end
		Visible(control, showControl)
		Visible(secondControl, showSecond)
		Visible(cast, showCast)
		Visible(other, showOther)
		Visible(mobility, showMobility)
		local left, right, bottom, top
		local function Include(region)
			if not region or not region:IsShown() then return end
			local rect = bounds(region)
			if not rect then return end
			local l, b = rect[1], rect[2]
			local r, t = l+rect[3], b+rect[4]
			left, right = math_min(left or l, l), math_max(right or r, r)
			bottom, top = math_min(bottom or b, b), math_max(top or t, t)
		end
		if not native then Include(plate) end
		Include(plate.health); Include(plate.border); Include(plate.nameFs); Include(plate.level); Include(plate.distance)
		Include(control); Include(secondControl); Include(cast); Include(other); Include(mobility)
		for i = 1, maxPlayer do Include(playerSlots[i]); Include(playerSlots[i].icon) end
		if left then
			local width, height = math_max(1, right-left), math_max(1, top-bottom)
			local availableWidth = host:GetWidth() - 32
			local widthFit = math_min(1, math_max(1, availableWidth) / width)
			-- Grow vertically before reducing the icons, as in the original spell
			-- preview. Only extreme compositions need to shrink at the height cap.
			local newHeight = math_max(PREVIEW_H,
				math_min(PREVIEW_MAX_H, math.ceil(height * widthFit + NOTICE_H + 24)))
			local fit = math_min(widthFit, (newHeight-NOTICE_H-24) / height)
			local viewX, viewY = -(left+right)/2, -(bottom+top)/2
			if host:GetHeight() ~= newHeight then
				host:SetHeight(newHeight)
				heightChanged = true
			end
			stage:SetScale(fit)
			stage:ClearAllPoints()
			stage:SetPoint("CENTER", viewport, "CENTER", viewX, viewY)
			host._viewScale = fit
			host._contentBounds = {width=width,height=height}
		end
		if heightChanged and host._onPreviewHeightChanged then host:_onPreviewHeightChanged() end
		host:RefreshSelectedSpell()
		host._layoutBusy = nil
	end

	host.LayoutLive = Layout
	host.RefreshLayout = Layout
	host.Refresh = function()
		if host._noticeTextFn then host._notice:SetText(tostring(host._noticeTextFn() or "")) end
		Layout()
	end
	host:SetScript("OnSizeChanged", Layout)
	host:SetScript("OnShow", host.Refresh)
	host:SetScript("OnHide", function()
		StopCooldownPreview()
		StopSelectedSpell()
	end)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(Preview, host) else tinsert(Preview._instances, host) end
	Layout()
	return host
end
