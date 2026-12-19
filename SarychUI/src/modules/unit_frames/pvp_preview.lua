-- SarychUI frame appearance and text previews, using the shared render surface.

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local ipairs = ipairs
local pairs = pairs
local tinsert = table.insert

local FRAME_SCALE = SarychUI.UnitFramePreview.SCALE
local FRAME_W = 232 * FRAME_SCALE
local PREVIEW_H = 110

SarychUI.FramePvpPreview = SarychUI.FramePvpPreview or {}
local Preview = SarychUI.FramePvpPreview
Preview._instances = Preview._instances or {}
Preview._live = Preview._live or {}
Preview._activeKey = nil

function Preview:SetActiveKey(key)
	self._activeKey = key
	self:RefreshAll()
end

function Preview:SetLiveValue(key, value)
	if key == nil then return end
	self._live[key] = value
	self._activeKey = key
	self:RefreshAll()
end

function Preview:ClearLiveValue(key)
	if key then
		self._live[key] = nil
	else
		for k in pairs(self._live) do
			self._live[k] = nil
		end
	end
	self:RefreshAll()
end

function Preview:RefreshAll()
	local alive = {}
	for _, inst in ipairs(self._instances) do
		if inst and inst.GetParent and inst:GetParent() and inst.spacer and inst.spacer:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then inst:Refresh() end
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
			if inst.ClearAllPoints then inst:ClearAllPoints() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	self._instances = {}
end

-- PetFrame.xml: Size 128x53, anchored TOPLEFT of PlayerFrame at 80,-60
local function MakePetPreview(parent)
	local f = CreateFrame("Frame", nil, parent, nil, "unit_frames.appearance.pet:6")
	f:SetSize(128, 53)
	f:SetScale(FRAME_SCALE)

	local portrait = f:CreateTexture(nil, "BACKGROUND")
	portrait:SetSize(37, 37)
	portrait:SetPoint("TOPLEFT", 7, -6)
	f.portrait = portrait
	portrait:SetTexture("Interface\\Icons\\Ability_Hunter_Pet_Wolf")

	local nameFs = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	nameFs:SetPoint("BOTTOMLEFT", 52, 33)
	nameFs:SetText(SarychUI:T("ui.pet_31cd9c45"))

	local health = CreateFrame("StatusBar", nil, f, nil, "unit_frames.appearance.pet:7")
	health:SetSize(69, 8)
	health:SetPoint("TOPLEFT", 47, -22)
	health:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	health:SetMinMaxValues(0, 1)
	health:SetValue(0.8)
	health:SetStatusBarColor(0, 1, 0)
	health:SetFrameLevel(f:GetFrameLevel() + 1)

	local mana = CreateFrame("StatusBar", nil, f, nil, "unit_frames.appearance.pet:8")
	mana:SetSize(69, 8)
	mana:SetPoint("TOPLEFT", 47, -29)
	mana:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	mana:SetMinMaxValues(0, 1)
	mana:SetValue(0.4)
	mana:SetStatusBarColor(0, 0, 1)
	mana:SetFrameLevel(f:GetFrameLevel() + 1)

	local borderFrame = CreateFrame("Frame", nil, f, nil, "unit_frames.appearance.pet:9")
	borderFrame:SetAllPoints()
	borderFrame:SetFrameLevel(f:GetFrameLevel() + 3)
	local border = borderFrame:CreateTexture(nil, "ARTWORK")
	border:SetSize(128, 64)
	border:SetPoint("TOPLEFT", 0, -2)
	border:SetTexture("Interface\\TargetingFrame\\UI-SmallTargetingFrame")
	local style = SarychUI_InterfaceStyle
	if style and style.SetClassicBorder then style:SetClassicBorder(border, true) end

	-- PetHitIndicator: CENTER TOPLEFT 28,-27 ; NumberFontNormalHuge
	local hitFrame = CreateFrame("Frame", nil, f, nil, "unit_frames.appearance.pet:10")
	hitFrame:SetAllPoints()
	hitFrame:SetFrameLevel(f:GetFrameLevel() + 4)
	local hit = hitFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormalHuge")
	hit:SetPoint("CENTER", f, "TOPLEFT", 28, -27)
	hit:SetAlpha(0)
	f.hit = hit

	return f
end

local HIT_SAMPLES = {
	{ "-482", 1, 0.1, 0.1 },
	{ "+1256", 0.1, 1, 0.1 },
	{ "-891", 1, 0.1, 0.1 },
	{ "+340", 0.1, 1, 0.1 },
}

-- Each unit owns its animation state so hiding the pet never hides the player.
local function RefreshHit(state, db)
	local enabled = not db.appearanceSections or db.appearanceSections.combatText ~= false
	local value = db[state.key]
	state.hidden = enabled and (value == 1 or value == true)
	if state.hidden then
		state.elapsed = 0
		state.text:SetAlpha(0)
	end
end

local function TickHit(state, elapsed)
	if state.hidden then return end
	state.elapsed = state.elapsed + elapsed
	if state.elapsed >= 1.85 then
		state.elapsed = state.elapsed % 1.85
		state.sample = state.sample % #HIT_SAMPLES + 1
	end
	local sample = HIT_SAMPLES[state.sample]
	state.text:SetText(sample[1])
	state.text:SetTextColor(sample[2], sample[3], sample[4])
	local t = state.elapsed
	local alpha = t < 0.55 and 0 or (t < 1.4 and 1 or (1.85 - t) / 0.45)
	state.text:SetAlpha(alpha)
end

function Preview:Create(parent)
	self:ClearStickyHosts()
	local host, stage = SarychUI.UnitFramePreview:CreateHost(parent, 136)
	local player = SarychUI.UnitFramePreview:Create(stage, "player", { scale = FRAME_SCALE, preview = Preview, resourcePreview = true })
	player:SetPoint("CENTER", stage, "CENTER", -(FRAME_W / 2) - 6, 12)
	local target = SarychUI.UnitFramePreview:Create(stage, "target", { scale = FRAME_SCALE, preview = Preview, resourcePreview = true, elite = true })
	target:SetPoint("CENTER", stage, "CENTER", (FRAME_W / 2) + 6, 12)
	local pet = MakePetPreview(stage)
	pet:SetPoint("TOPLEFT", player, "TOPLEFT", 80, -60)
	local hitFrame = CreateFrame("Frame", nil, player, nil, "unit_frames.appearance.hit")
	hitFrame:SetAllPoints()
	hitFrame:SetFrameLevel(player:GetFrameLevel() + 8)
	local hit = hitFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormalHuge")
	hit:SetPoint("CENTER", player, "TOPLEFT", 73 * FRAME_SCALE, -42 * FRAME_SCALE)
	local font, size, flags = hit:GetFont()
	if font and size then hit:SetFont(font, size * FRAME_SCALE, flags) end
	hit:SetAlpha(0)
	player.hit = hit
	host._player, host._target, host._pet = player, target, pet
	local playerHit = { text = hit, key = "hidePlayerHitIndicator", elapsed = 0, sample = 1 }
	local petHit = { text = pet.hit, key = "hidePetHitIndicator", elapsed = 0.6, sample = 2 }
	host.Refresh = function()
		SarychUI.UnitFramePreview:Refresh(player)
		SarychUI.UnitFramePreview:Refresh(target)
		local db = SarychUI.db.profile.modules.frame or {}
		RefreshHit(playerHit, db)
		RefreshHit(petHit, db)
	end
	-- Keep the shared surface's position/visibility update installed. Hidden
	-- hosts receive no OnUpdate; clipped detached surfaces must not animate.
	host:HookScript("OnUpdate", function(_, elapsed)
		if not stage:IsVisible() then return end
		TickHit(playerHit, elapsed)
		TickHit(petHit, elapsed)
	end)
	host:Refresh()
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host) else tinsert(self._instances, host) end
	return host
end

-- Text settings use the same frame artwork and scale as Appearance; only
-- the status text and the separate target/focus percentages are added here.
SarychUI.FrameTextPreview = SarychUI.FrameTextPreview or { _instances = {} }
local TextPreview = SarychUI.FrameTextPreview
TextPreview.RefreshAll = Preview.RefreshAll
TextPreview.ClearStickyHosts = Preview.ClearStickyHosts

local function PaintHealthPercent(text, unit, canvasScale, db)
	local live = unit == "focus" and FocusFrameHealthBarPercent or TargetFrameHealthBarPercent
	local style = live or GameFontNormalSmall
	local font, size, flags = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 10.5, ""
	if style and style.GetFont then
		local path, height, outline = style:GetFont()
		font, flags = path or font, outline or flags
		if live then size = height or size end
	end
	if not live then
		local module = SarychUI.modules.frame
		if module and module.GetHealthPercentFontSize then size = module:GetHealthPercentFontSize() end
	end
	if not live and db.percentFont and SarychUI.Media then
		font = SarychUI.Media:GetFont(db.percentFont) or font
	end
	text:SetFont(font, size / canvasScale, flags)
	text:SetJustifyH("RIGHT")
	-- Pooled FontStrings are reset to white with no shadow. Inheriting a
	-- template alone does not reliably clear these explicit local overrides.
	local r, g, b, a = 1, 0.82, 0, 1
	if style and style.GetTextColor then
		local sr, sg, sb, sa = style:GetTextColor()
		if sr then r, g, b, a = sr, sg, sb, sa or 1 end
	end
	text:SetTextColor(r, g, b, a)
	local sr, sg, sb, sa = 0, 0, 0, 1
	if style and style.GetShadowColor then
		local r, g, b, a = style:GetShadowColor()
		if r then sr, sg, sb, sa = r, g, b, a or 1 end
	end
	text:SetShadowColor(sr, sg, sb, sa)
	local x, y = 1, -1
	if style and style.GetShadowOffset then
		local sx, sy = style:GetShadowOffset()
		if sx then x, y = sx, sy end
	end
	text:SetShadowOffset(x / canvasScale, y / canvasScale)
end

function TextPreview:Create(parent)
	self:ClearStickyHosts()
	local host, stage = SarychUI.UnitFramePreview:CreateHost(parent, PREVIEW_H)
	local canvas = CreateFrame("Frame", nil, stage, nil, "unit_frames.text_preview:canvas")
	-- Leave room to the left of target/focus for the separate percentages.
	local gap = 36
	local width = FRAME_W * 3 + gap * 2
	canvas:SetSize(width, 100 * FRAME_SCALE)
	canvas:SetPoint("CENTER", stage, "CENTER", 0, 0)
	local canvasScale = 1
	local function Fit()
		local available = stage:GetWidth()
		canvasScale = available and available > 0 and math.min(1, available / width) or 1
		canvas:SetScale(canvasScale)
		if host.Refresh then host:Refresh() end
	end
	stage:SetScript("OnSizeChanged", Fit)
	Fit()
	local samples = {}
	host._samples = samples
	local function NewText(overlay, bar, point, offset)
		local text = overlay:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
		text:SetPoint(point, bar, point, offset * FRAME_SCALE, 0)
		text:SetJustifyH(point)
		text:SetTextColor(1, 1, 1)
		return text
	end
	for i, entry in ipairs({
		{ "player", "ui.player_f54f58cf", 0.78 },
		{ "target", "ui.target_1d6ae787", 0.24 },
		{ "focus", "ui.focus_1913a1d2", 0.63 },
	}) do
		local unit, label, health = unpack(entry)
		local frame = SarychUI.UnitFramePreview:Create(canvas, unit,
			{ scale = FRAME_SCALE, label = label, health = health })
		frame:SetPoint("CENTER", canvas, "CENTER", (i - 2) * (FRAME_W + gap), 0)
		samples[unit] = frame
		local overlay = CreateFrame("Frame", nil, frame, nil, "unit_frames.text_preview:overlay")
		overlay:SetAllPoints(frame)
		overlay:SetFrameLevel(frame:GetFrameLevel() + 10)
		frame._statusTexts = {}
		for _, entryBar in ipairs({ { frame.health, health, 40000 }, { frame.mana, 0.55, 20000 } }) do
			local bar, ratio, maximum = unpack(entryBar)
			local text = { bar = bar, value = math.floor(ratio * maximum), maximum = maximum }
			text.center = NewText(overlay, bar, "CENTER", 0)
			text.left = NewText(overlay, bar, "LEFT", 2)
			text.right = NewText(overlay, bar, "RIGHT", -2)
			tinsert(frame._statusTexts, text)
		end
		frame._percent = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		frame._percent:SetPoint("RIGHT", frame.health, "LEFT", -8 * FRAME_SCALE, 0)
		frame._percent:SetText(math.floor(health * 100) .. "%")
		frame._healthPercent = health * 100
		if unit ~= "player" then
			frame._threat = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			frame._threat:Hide()
		end
		frame:EnableMouse(true)
		frame:SetScript("OnEnter", function() frame._textHover = true; host:Refresh() end)
		frame:SetScript("OnLeave", function() frame._textHover = nil; host:Refresh() end)
	end
	-- FrameXML: TextStatusBarText inherits the 10-point outlined font.
	-- Read the font object, not a recycled sample's previously scaled font.
	local textFont, textSize, textFlags = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 10, "OUTLINE"
	if TextStatusBarText and TextStatusBarText.GetFont then
		textFont, textSize, textFlags = TextStatusBarText:GetFont()
	end
	local function Enabled(value) return value == true or value == 1 end
	local function Layout()
		local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules.frame or {}
		local module = SarychUI.modules and SarychUI.modules.frame
		local active = db.enabled ~= false
		local mode = active and db.textIndicatorMode == "bfa" and "bfa" or "show"
		local alt
		if SarychUI.AltMode then alt = SarychUI.AltMode:IsAltPressed()
		elseif IsAltKeyDown then alt = IsAltKeyDown() end
		local combat = UnitAffectingCombat and UnitAffectingCombat("player")
		local function Section(key)
			return active and module and module.IsTextSectionEnabled and module:IsTextSectionEnabled(key)
		end
		local scale = active and module and module.GetStatusTextScale and module:GetStatusTextScale() or 1
		for unit, frame in pairs(samples) do
			SarychUI.UnitFramePreview:Refresh(frame)
			local visible = GetCVar(unit == "player" and "playerStatusText" or "targetStatusText") == "1"
			if mode == "show" and Section("visibility") then
				visible = frame._textHover or (Enabled(db.showOnAlt) and alt)
					or (db.showTextIndicatorsInCombat == true and combat)
			else visible = visible or frame._textHover end
			for index, text in ipairs(frame._statusTexts) do
				local center, left, right
				if module and module.FormatStatusText then
					center, left, right = module:FormatStatusText(text.value, text.maximum,
						{ capNumericDisplay = true, powerType = index == 2 and 0 or nil }, mode)
				end
				for _, key in ipairs({ "center", "left", "right" }) do
					local region = text[key]
					local value = key == "center" and center or key == "left" and left or key == "right" and right
					-- Keep native text size even when the artwork is fitted to the
					-- preview width; only the user's text-scale setting changes it.
					region:SetFont(textFont, textSize * scale / canvasScale, textFlags)
					region:SetText(value or "")
					if visible and value then region:Show() else region:Hide() end
				end
			end
			local percentOn = unit ~= "player" and mode == "show" and Section("percentages")
				and Enabled(db[unit == "focus" and "showFocusPercent" or "showTargetPercent"])
			local classAlways = unit == "target" and module and module.ShouldWarlockAlwaysShowPercent
				and module:ShouldWarlockAlwaysShowPercent(frame._healthPercent)
			local percentVisible = percentOn and (not Enabled(db.showPercentagesOnAlt) or alt or classAlways)
			PaintHealthPercent(frame._percent, unit, canvasScale, db)
			if percentVisible then frame._percent:Show() else frame._percent:Hide() end
			if frame._threat then
				if module and module.IsThreatTextEnabled and module:IsThreatTextEnabled(unit) then
					module:LayoutThreatText(frame._threat, frame.portrait, unit, FRAME_SCALE, 1 / canvasScale)
					local label, r, g, b = module:FormatThreatText(unit == "target" and 85 or 35)
					frame._threat:SetText(label)
					frame._threat:SetTextColor(r, g, b)
					frame._threat:Show()
				else frame._threat:Hide() end
			end
		end
	end
	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	host:SetScript("OnEvent", Layout)
	for _, event in ipairs({ "MODIFIER_STATE_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "CVAR_UPDATE" }) do
		host:RegisterEvent(event)
	end
	Layout()
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host) else tinsert(self._instances, host) end
	return host
end
