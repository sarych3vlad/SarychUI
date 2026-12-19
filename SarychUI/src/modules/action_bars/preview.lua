-- SarychUI MainMenuBar - action button text preview (hotkeys / macro names).

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local ipairs = ipairs
local tinsert = table.insert
local ceil = math.ceil

SarychUI = SarychUI or {}

local function Tr(s)
	if type(s) ~= "string" or s == "" then
		return s
	end
	if SarychUI.T then
		return SarychUI:T(s)
	end
	return s
end

local function LayoutPreviewIcon(icon, button)
	local style = SarychUI_InterfaceStyle
	if style and style.enabled then
		style:FitMatte(button, icon, style:GetButtonBorderAlpha())
		SarychUI.Frameworks.ApplyButtonIconCrop(icon, button, style:ButtonCrop(button))
	else
		if style then style:HideMatte(button) end
		icon:ClearAllPoints()
		icon:SetSize(36, 36)
		icon:SetPoint("CENTER", button, "CENTER", 0, 0)
		icon:SetTexCoord(0, 1, 0, 1)
	end
end

local SAMPLE_ICONS = {
	"Interface\\Icons\\Spell_Holy_FlashHeal",
	"Interface\\Icons\\Spell_Fire_Fireball02",
	"Interface\\Icons\\Ability_Warrior_Charge",
	"Interface\\Icons\\Spell_Nature_StarFall",
}

local SAMPLE_HOTKEYS = { "1", "2", "3", "4" }
local SAMPLE_MACROS = { SarychUI:T("ui.options_d1e17ed1ea"), SarychUI:T("ui.options_330856c40b"), SarychUI:T("ui.options_b38424012a"), SarychUI:T("ui.options_cc32b393d7") }


local function GetMMBDB()
	local modules = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return modules and modules.mainmenubar
end

local function GetSetting(key, default)
	local db = GetMMBDB()
	local owner = SarychUI.modules and SarychUI.modules.mainmenubar
	if owner and owner.ResolveAppearanceSetting then
		local value = db and db[key]
		if value == nil then value = default end
		return owner:ResolveAppearanceSetting(key, value, db, true)
	end
	if db and db[key] ~= nil then return db[key] end
	return default
end

local function GetIndicationColor(key)
    return SarychUI.ActionBars.GetIndicationColor(GetMMBDB(), key)
end

--------------------------------------------------------------------
SarychUI.ActionBarTextPreview = SarychUI.ActionBarTextPreview or {}
local Preview = SarychUI.ActionBarTextPreview
Preview._instances = Preview._instances or {}

local function TrackInstance(host)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(Preview, host) else tinsert(Preview._instances, host) end
end

local function RefreshBucket()
	local alive = {}
	for _, inst in ipairs(Preview._instances) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then inst:Refresh() end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	Preview._instances = alive
end

function Preview:RefreshAll()
	RefreshBucket()
end

function Preview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	for _, inst in ipairs(Preview._instances) do
		if inst then
			if inst.SetBackdrop then
				inst:SetBackdrop(nil)
			end
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	Preview._instances = {}
end

local function MakePreviewButton(parent, index)
	local btn = CreateFrame("Frame", nil, parent, nil, "action_bars.preview:1")
	btn:SetSize(44, 44)

	local slot = btn:CreateTexture(nil, "OVERLAY")
	slot:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	slot:SetSize(64, 64)
	slot:SetPoint("CENTER", btn, "CENTER", 0, 0)
	btn._slot = slot

	local icon = btn:CreateTexture(nil, "ARTWORK")
	btn._equipmentSet = index == 4
	icon:SetTexture(btn._equipmentSet and "Interface\\ICONS\\INV_Shoulder_116Black.blp" or SAMPLE_ICONS[index] or SAMPLE_ICONS[1])
	icon:SetSize(36, 36)
	icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
	icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	btn._icon = icon

	-- Hotkey (top-right), like Blizzard ActionButton HotKey.
	local hotkey = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
	hotkey:SetPoint("TOPRIGHT", icon, "TOPRIGHT", 1, -1)
	hotkey:SetJustifyH("RIGHT")
	hotkey:SetText(SAMPLE_HOTKEYS[index] or tostring(index))
	hotkey:SetTextColor(0.75, 0.75, 0.75)
	btn._hotkey = hotkey

	-- Macro name (bottom), like Blizzard ActionButton Name.
	local macro = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmallOutline")
	macro:SetPoint("BOTTOM", icon, "BOTTOM", 0, 1)
	macro:SetJustifyH("CENTER")
	macro:SetWidth(40)
	macro:SetText(Tr(btn._equipmentSet and "ui.action_bars.equipment_set_sample" or SAMPLE_MACROS[index] or ""))
	macro:SetTextColor(1, 1, 1)
	btn._macro = macro

	return btn
end

function Preview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 72)

	local buttons = {}
	local gap = 10
	local btnSize = 44
	local totalW = btnSize * 4 + gap * 3
	local startX = -totalW / 2 + btnSize / 2
	for i = 1, 4 do
		local btn = MakePreviewButton(stage, i)
		btn:SetPoint("CENTER", stage, "CENTER", startX + (i - 1) * (btnSize + gap), 0)
		buttons[i] = btn
	end
	host._buttons = buttons

	local function Layout()
		local hotkeyEnabled = GetSetting("hotkeyTextEnabled",
			GetSetting("hotkeyTextMode", "hide") == "custom" or GetSetting("hideHotkeysEnabled", true))
		local macroEnabled = GetSetting("macroTextEnabled",
			GetSetting("macroTextMode", "hide") == "custom" or GetSetting("hideMacroNames", true))
		local hotkeyMode = hotkeyEnabled and GetSetting("hideHotkeysEnabled", true) and "hide" or "default"
		local macroMode = macroEnabled and GetSetting("hideMacroNames", true) and "hide" or "default"
		local hideSets = GetSetting("equipmentSetTextEnabled", false) and GetSetting("hideEquipmentSetNames", false)
		for _, btn in ipairs(buttons) do
			local bar = SarychUI.modules and SarychUI.modules.mainmenubar
			if bar and bar.ApplyButtonTextFont then
				bar:ApplyButtonTextFont(btn._hotkey, "hotkey")
				bar:ApplyButtonTextFont(btn._macro, "macro")
			end
			local style = SarychUI_InterfaceStyle
			if style and style.enabled then
				local black = style:GetTextureMode() == "black"
				btn._slot:SetTexture(black and style.normalTexture or "Interface\\Buttons\\UI-Quickslot2")
				btn._slot:SetSize(black and 44 or 64, black and 44 or 64)
				btn._slot:SetVertexColor(style:GetButtonBorderColor())
				btn._slot:SetAlpha(style:GetButtonBorderAlpha())
				LayoutPreviewIcon(btn._icon, btn)
			else
				btn._slot:SetTexture("Interface\\Buttons\\UI-Quickslot2")
				btn._slot:SetSize(64, 64)
				btn._slot:SetVertexColor(1, 1, 1, 1)
				btn._slot:SetAlpha(SarychUI.Frameworks.ButtonBorderAlpha(
					GetSetting("buttonBorderAlphaEnabled", false), GetSetting("buttonBorderAlpha", 0.4)))
				LayoutPreviewIcon(btn._icon, btn)
			end
			if hotkeyMode == "hide" then
				btn._hotkey:SetAlpha(0)
			else
				btn._hotkey:SetAlpha(1)
			end
			if (btn._equipmentSet and hideSets) or (not btn._equipmentSet and macroMode == "hide") then
				btn._macro:Hide()
			else
				btn._macro:Show()
			end
		end
	end

	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	TrackInstance(host)
	Layout()
	return host
end

--------------------------------------------------------------------
-- Color indication preview: 4 buttons (cooldown / mana / range / unusable)
--------------------------------------------------------------------
SarychUI.ActionBarColorPreview = SarychUI.ActionBarColorPreview or {}
local ColorPreview = SarychUI.ActionBarColorPreview
ColorPreview._instances = ColorPreview._instances or {}

local COLOR_LABELS = { SarychUI:T("ui.options_66182d457f"), SarychUI:T("ui.options_6af92380f7"), SarychUI:T("ui.options_3dfacb0e17"), SarychUI:T("ui.options_949ac1f255") }

local function TrackColorInstance(host)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(ColorPreview, host) else tinsert(ColorPreview._instances, host) end
end

local function RefreshColorBucket()
	local alive = {}
	for _, inst in ipairs(ColorPreview._instances) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then inst:Refresh() end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	ColorPreview._instances = alive
end

function ColorPreview:RefreshAll()
	RefreshColorBucket()
end

function ColorPreview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	for _, inst in ipairs(ColorPreview._instances) do
		if inst then
			if inst.SetBackdrop then
				inst:SetBackdrop(nil)
			end
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	ColorPreview._instances = {}
end

local function MakeColorPreviewButton(parent, index)
	local btn = CreateFrame("Frame", nil, parent, nil, "action_bars.preview:2")
	btn:SetSize(44, 44)

	local slot = btn:CreateTexture(nil, "OVERLAY")
	slot:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	slot:SetSize(64, 64)
	slot:SetPoint("CENTER", btn, "CENTER", 0, 0)
	btn._slot = slot

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(SAMPLE_ICONS[index] or SAMPLE_ICONS[1])
	icon:SetSize(36, 36)
	icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
	icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	btn._icon = icon

	return btn
end

local function ResetIconNormal(icon)
	icon:SetDesaturated(false)
	icon:SetVertexColor(1, 1, 1)
	icon:SetAlpha(1)
end

-- Matches panelColor.lua indication colors.
local function ApplyCooldownLook(icon, enabled, r, g, b, alpha)
	if enabled then
		icon:SetDesaturated(true)
		icon:SetVertexColor(r, g, b)
		icon:SetAlpha(alpha or 1)
	else
		ResetIconNormal(icon)
	end
end

local function ApplyManaLook(icon, enabled, r, g, b, alpha)
	if enabled then
		icon:SetDesaturated(false)
		icon:SetVertexColor(r, g, b)
		icon:SetAlpha(alpha or 1)
	else
		ResetIconNormal(icon)
	end
end

local function ApplyRangeLook(icon, enabled, r, g, b, alpha)
	if enabled then
		icon:SetDesaturated(false)
		icon:SetVertexColor(r, g, b)
		icon:SetAlpha(alpha or 1)
	else
		ResetIconNormal(icon)
	end
end

local function ApplyUnusableLook(icon, enabled, r, g, b, alpha)
	if enabled then
		icon:SetDesaturated(false)
		icon:SetVertexColor(r, g, b)
		icon:SetAlpha(alpha or 1)
	else
		ResetIconNormal(icon)
	end
end

function ColorPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 88)

	local buttons = {}
	local gap = 10
	local btnSize = 44
	local totalW = btnSize * 4 + gap * 3
	local startX = -totalW / 2 + btnSize / 2
	for i = 1, 4 do
		local btn = MakeColorPreviewButton(stage, i)
		btn:SetPoint("CENTER", stage, "CENTER", startX + (i - 1) * (btnSize + gap), 6)
		local caption = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		caption:SetPoint("TOP", btn, "BOTTOM", 0, -2)
		caption:SetText(Tr(COLOR_LABELS[i] or ""))
		caption:SetTextColor(0.7, 0.7, 0.7)
		buttons[i] = btn
	end
	host._buttons = buttons

	local function Layout()
		local style = SarychUI_InterfaceStyle
		for _, btn in ipairs(buttons) do
			if style and style.enabled then
				local black = style:GetTextureMode() == "black"
				btn._slot:SetTexture(black and style.normalTexture or "Interface\\Buttons\\UI-Quickslot2")
				btn._slot:SetSize(black and 44 or 64, black and 44 or 64)
				btn._slot:SetVertexColor(style:GetButtonBorderColor())
				btn._slot:SetAlpha(style:GetButtonBorderAlpha())
				LayoutPreviewIcon(btn._icon, btn)
			else
				btn._slot:SetTexture("Interface\\Buttons\\UI-Quickslot2")
				btn._slot:SetSize(64, 64)
				btn._slot:SetVertexColor(1, 1, 1, 1)
				btn._slot:SetAlpha(SarychUI.Frameworks.ButtonBorderAlpha(
					GetSetting("buttonBorderAlphaEnabled", false), GetSetting("buttonBorderAlpha", 0.4)))
				LayoutPreviewIcon(btn._icon, btn)
			end
		end
		local cdOn = GetSetting("colorCooldownEnabled", false)
		local manaOn = GetSetting("colorManaEnabled", false)
		local rangeOn = GetSetting("colorRangeEnabled", false)
		local unusableOn = GetSetting("colorUnusableEnabled", false)
		local cdR, cdG, cdB, cdA = GetIndicationColor("colorCooldownColor")
		local manaR, manaG, manaB, manaA = GetIndicationColor("colorManaColor")
		local rangeR, rangeG, rangeB, rangeA = GetIndicationColor("colorRangeColor")
		local unusableR, unusableG, unusableB, unusableA = GetIndicationColor("colorUnusableColor")

		ApplyCooldownLook(buttons[1]._icon, cdOn, cdR, cdG, cdB, cdA)
		ApplyManaLook(buttons[2]._icon, manaOn, manaR, manaG, manaB, manaA)
		ApplyRangeLook(buttons[3]._icon, rangeOn, rangeR, rangeG, rangeB, rangeA)
		ApplyUnusableLook(buttons[4]._icon, unusableOn, unusableR, unusableG, unusableB, unusableA)
	end

	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	TrackColorInstance(host)
	Layout()
	return host
end

--------------------------------------------------------------------
-- Appearance / visual improvements preview
-- Layout copied from Blizzard 3.3.5 FrameXML/MainMenuBar.xml
-- (+ ActionBarFrame.xml page buttons, MainMenuBarBagButtons.xml keyring,
--   BonusActionBarFrame.xml shapeshift backgrounds). The General overview
-- adds native buttons and a fixed preset layout to this same artwork.
--------------------------------------------------------------------
SarychUI.ActionBarAppearancePreview = SarychUI.ActionBarAppearancePreview or {}
local AppearancePreview = SarychUI.ActionBarAppearancePreview
AppearancePreview._instances = AppearancePreview._instances or {}

-- Original MainMenuBar is 1024 wide; scale to fit options content.
local APPEARANCE_SCALE = 0.42
local BAR_W, BAR_H = 1024, 53
local BFA_MEDIA = [[Interface\AddOns\SarychUI\media\mainmenubar\bfa\]]
local CENTRAL_MULTILEVEL_MEDIA = [[Interface\AddOns\SarychUI\media\mainmenubar\central_multilevel\]]
-- Extra room for EndCaps (128 tall, extend past bar) + shapeshift strip above.
local CANVAS_W, CANVAS_H = 1216, 180

local function TrackAppearanceInstance(bucket, host)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(bucket, host) else tinsert(bucket._instances, host) end
end

local function RefreshAppearanceBucket(bucket)
	local alive = {}
	for _, inst in ipairs(bucket._instances) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then inst:Refresh() end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	bucket._instances = alive
end

function AppearancePreview:RefreshAll()
	RefreshAppearanceBucket(self)
end

function AppearancePreview:ClearStickyHosts()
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

local function SetShown(region, shown)
	if not region then return end
	if shown then region:Show() else region:Hide() end
end

local function MakeTex(parent, layer, file, w, h, point, rel, relPoint, x, y, l, r, t, b)
	local tex = parent:CreateTexture(nil, layer or "ARTWORK")
	tex:SetTexture(file)
	tex:SetSize(w, h)
	tex:SetPoint(point or "BOTTOM", rel or parent, relPoint or point or "BOTTOM", x or 0, y or 0)
	if l then
		tex:SetTexCoord(l, r, t, b)
	end
	return tex
end

local function MakeStatusFill(parent, width, height, r, g, b, fillRatio)
	local fill = parent:CreateTexture(nil, "ARTWORK")
	fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
	fill:SetVertexColor(r, g, b)
	fill:SetSize(width * (fillRatio or 0.55), height)
	fill:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
	return fill
end

local function MakeCentralStatus(parent, y, fill, ratio)
	local frame = CreateFrame("Frame", nil, parent, nil, "action_bars.preview:17")
	frame:SetSize(466, 14)
	frame:SetPoint("BOTTOM", parent, "BOTTOM", 1, y)
	MakeTex(frame, "BACKGROUND", CENTRAL_MULTILEVEL_MEDIA .. "xp\\Background.tga", 466, 14,
		"CENTER", frame, "CENTER", 0, 0, 0, 466 / 842, 0, 1)
	MakeTex(frame, "ARTWORK", CENTRAL_MULTILEVEL_MEDIA .. fill, ratio and 466 * ratio or 258, 14,
		"LEFT", frame, "LEFT", 0, 0)
	MakeTex(frame, "OVERLAY", CENTRAL_MULTILEVEL_MEDIA .. "xp\\Overlay.tga", 466, 16,
		"CENTER", frame, "CENTER", 0, 0, 0, 466 / 842, 0, 1)
	return frame
end

-- Shared native XP/reputation samples for appearance and bar settings.
local function MakeNativeStatusBars(parent, art, showLabels, readSetting)
	local GetSetting = readSetting or GetSetting
	--------------------------------------------------------------------
	-- MainMenuExpBar - TOP of MainMenuBar, 1024x13
	--------------------------------------------------------------------
	local xpBar = CreateFrame("Frame", nil, parent, nil, "action_bars.preview:18")
	xpBar:SetSize(1024, 13)
	xpBar:SetPoint("TOP", art, "TOP", 0, 0)

	local xpBackground = MakeTex(xpBar, "BACKGROUND", nil, 1024, 13, "TOPLEFT", xpBar, "TOPLEFT", 0, 0)
	xpBackground:SetTexture(0, 0, 0, 0.5)
	local rested = MakeTex(xpBar, "BORDER", nil, 1024 * 0.82, 13, "TOPLEFT", xpBar, "TOPLEFT", 0, 0)
	rested:SetTexture(0, 0.39, 0.88, 0.15)
	local xpFill = MakeStatusFill(xpBar, 1024, 13, 0, 0.39, 0.88, 0.62)

	local xpOverlaySlices = {
		{ x = -384, top = 0.79296875, bottom = 0.83203125 },
		{ x = -128, top = 0.54296875, bottom = 0.58203125 },
		{ x = 128, top = 0.29296875, bottom = 0.33203125 },
		{ x = 384, top = 0.04296875, bottom = 0.08203125 },
	}
	local xpOverlayTextures = {}
	for _, slice in ipairs(xpOverlaySlices) do
		xpOverlayTextures[#xpOverlayTextures + 1] = MakeTex(
			xpBar, "OVERLAY",
			"Interface\\MainMenuBar\\UI-MainMenuBar-Dwarf",
			256, 10,
			"BOTTOM", xpBar, "BOTTOM", slice.x, 3,
			0, 1, slice.top, slice.bottom
		)
	end

	local xpLabel = xpBar:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
	xpLabel:SetPoint("CENTER", xpBar, "CENTER", 0, 1)
	xpLabel:SetText(Tr(SarychUI:T("ui.options_c10c712468")))

	--------------------------------------------------------------------
	-- ReputationWatchBar - BOTTOM of MainMenuBar TOP -3, 1024x11
	--------------------------------------------------------------------
	local repBar = CreateFrame("Frame", nil, parent, nil, "action_bars.preview:19")
	repBar:SetSize(1024, 11)
	repBar:SetPoint("BOTTOM", art, "TOP", 0, -3)

	local repStatus = CreateFrame("Frame", nil, repBar, nil, "action_bars.preview:20")
	repStatus:SetSize(1024, 8)
	repStatus:SetPoint("TOP", repBar, "TOP", 0, 0)
	local repBackground = MakeTex(repStatus, "BACKGROUND", nil, 1024, 8, "TOPLEFT", repStatus, "TOPLEFT", 0, 0)
	repBackground:SetTexture(0, 0, 0, 0.5)
	local repFill = MakeStatusFill(repStatus, 1024, 8, 0.26, 1.0, 0.26, 0.48)

	local repOverlay = {
		{ top = 0, bottom = 0.171875 },
		{ top = 0.171875, bottom = 0.34375 },
		{ top = 0.34375, bottom = 0.515625 },
		{ top = 0.515625, bottom = 0.6875 },
	}
	local prevRep
	local repOverlayTextures = {}
	for i, slice in ipairs(repOverlay) do
		local tex = repStatus:CreateTexture(nil, "OVERLAY")
		tex:SetTexture("Interface\\PaperDollInfoFrame\\UI-ReputationWatchBar")
		tex:SetSize(256, 11)
		tex:SetTexCoord(0, 1, slice.top, slice.bottom)
		if i == 1 then
			tex:SetPoint("TOPLEFT", repStatus, "TOPLEFT", 0, 2)
		else
			tex:SetPoint("LEFT", prevRep, "RIGHT", 0, 0)
		end
		repOverlayTextures[i] = tex
		prevRep = tex
	end

	local repLabel = repBar:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
	repLabel:SetPoint("CENTER", repBar, "CENTER", 0, 3)
	repLabel:SetText(Tr(SarychUI:T("ui.options_44ca73a50a")))


	SetShown(xpLabel, showLabels)
	SetShown(repLabel, showLabels)

	-- MainMenuBar.xml: 32x32 ExhaustionTick; MainMenuBar.lua positions it
	-- at current XP + rested XP. Sample values remain visible at max level.
	local tick = CreateFrame("Frame", nil, xpBar, nil, "action_bars.preview:exhaustion")
	tick:SetSize(32, 32)
	tick:SetPoint("CENTER", xpBar, "LEFT", 1024 * 0.82, 0)
	MakeTex(tick, "OVERLAY", "Interface\\MainMenuBar\\UI-ExhaustionTickNormal",
		32, 32, "CENTER", tick, "CENTER", 0, 0)

	local function Refresh()
		local isBFA = GetSetting("barStyle", "classic") == "bfa"
		-- BFA: StyleStatusBars uses an 804x9 XP bar and 804x8 reputation
		-- status bar. Keep both samples visible, including at max player level.
		local width, height = isBFA and 804 or 1024, isBFA and 9 or 11
		xpBar:SetSize(width, height)
		xpBar:ClearAllPoints()
		if isBFA then xpBar:SetPoint("CENTER", art, "CENTER", 0, 22)
		else xpBar:SetPoint("TOP", art, "TOP", 0, 0) end
		xpBackground:SetSize(width, height)
		xpFill:SetSize(width * 0.62, height)
		rested:SetSize(width * 0.82, height)
		tick:ClearAllPoints()
		tick:SetPoint("CENTER", xpBar, "LEFT", width * 0.82, 0)
		repBar:SetWidth(width)
		repBar:ClearAllPoints()
		repBar:SetPoint("BOTTOM", art, "TOP", isBFA and -1 or 0, -3)
		repStatus:SetWidth(width)
		repBackground:SetWidth(width)
		repFill:SetWidth(width * 0.48)
		for i, tex in ipairs(xpOverlayTextures) do
			tex:SetTexture(isBFA and (BFA_MEDIA .. "experience_bar.blp")
				or "Interface\\MainMenuBar\\UI-MainMenuBar-Dwarf")
			tex:SetHeight(isBFA and 10 or 11)
			tex:ClearAllPoints()
			if isBFA then
				-- Same atlas runs as MainMenuXPBarTexture0..3 in BFA.
				tex:SetPoint("CENTER", xpBar, "CENTER", -275 + (i - 1) * 256, i == 1 and -1 or 0)
			else
				tex:SetPoint("BOTTOM", xpBar, "BOTTOM", xpOverlaySlices[i].x, 0)
			end
			SetShown(tex, not GetSetting("hideExperienceOverlayTextures", false))
		end
		for i, tex in ipairs(repOverlayTextures) do
			tex:SetTexture(isBFA and (BFA_MEDIA .. "reputation_bar.blp")
				or "Interface\\PaperDollInfoFrame\\UI-ReputationWatchBar")
			tex:ClearAllPoints()
			if isBFA then
				tex:SetPoint("CENTER", repStatus, "CENTER", 494 - (i - 1) * 256, 1)
			elseif i == 1 then
				tex:SetPoint("TOPLEFT", repStatus, "TOPLEFT", 0, 2)
			else
				tex:SetPoint("LEFT", repOverlayTextures[i - 1], "RIGHT", 0, 0)
			end
			SetShown(tex, not GetSetting("hideReputationOverlayTextures", false))
		end
		SetShown(tick, not GetSetting("hideExhaustionTick", false))
	end
	return xpBar, repBar, Refresh
end

local BuildOverviewControls

-- A preset sample uses only the selected style, never saved visibility,
-- opacity, live CVars or the interface-style extension's button skin.
local function GetOverviewSetting(key, fallback)
	if key == "barStyle" then
		local modules = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
		return modules and modules.mainmenubar and modules.mainmenubar.barStyle or "classic"
	end
	if key == "microMenuStyle" then return "classic" end
	if key:sub(1, 4) == "hide" then return false end
	return fallback
end

function AppearancePreview:Create(parent, overview)
	self:ClearStickyHosts()
	local GetSetting = overview and GetOverviewSetting or GetSetting
	local canvasWidth, canvasHeight = overview and 1600 or CANVAS_W, overview and 250 or CANVAS_H

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, ceil(canvasHeight * APPEARANCE_SCALE) + 16)

	-- Unscaled canvas; whole composition is scaled to fit the options panel.
	local canvas = CreateFrame("Frame", nil, stage, nil, "action_bars.preview:3")
	canvas:SetSize(canvasWidth, canvasHeight)
	canvas:SetScale(APPEARANCE_SCALE)
	canvas:SetPoint("CENTER", stage, "CENTER", 0, 0)

	-- The same preview also lives in the narrower two-pane settings detail.
	local function FitCanvas()
		local width = stage:GetWidth()
		if width and width > 0 then
			canvas:SetScale(math.min(APPEARANCE_SCALE, math.max(1, width - 16) / canvasWidth))
		end
	end
	stage:SetScript("OnSizeChanged", FitCanvas)
	FitCanvas()

	-- MainMenuBarArtFrame equivalent (1024 x 53), centered in canvas.
	local art = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:4")
	art:SetSize(BAR_W, BAR_H)
	art:SetPoint("BOTTOM", canvas, "BOTTOM", 0, 8)

	--------------------------------------------------------------------
	-- MainMenuBarTexture0..3 - Interface\MainMenuBar\UI-MainMenuBar-Dwarf
	--------------------------------------------------------------------
	local barTex = {}
	local barSlices = {
		{ x = -384, top = 0.83203125, bottom = 1.0 },
		{ x = -128, top = 0.58203125, bottom = 0.75 },
		{ x = 128, top = 0.33203125, bottom = 0.5 },
		{ x = 384, top = 0.08203125, bottom = 0.25 },
	}
	for i, slice in ipairs(barSlices) do
		barTex[i] = MakeTex(
			art, "ARTWORK",
			"Interface\\MainMenuBar\\UI-MainMenuBar-Dwarf",
			256, 43,
			"BOTTOM", art, "BOTTOM", slice.x, 0,
			0, 1, slice.top, slice.bottom
		)
	end

	--------------------------------------------------------------------
	-- BFA-style replacement artwork.  The 806-wide frame mirrors the
	-- in-game layout while the outer 1024-wide frame remains the classic
	-- preview canvas.
	--------------------------------------------------------------------
	local bfaArt = CreateFrame("Frame", nil, art, nil, "action_bars.preview:5")
	bfaArt:SetSize(806, BAR_H)
	bfaArt:SetPoint("BOTTOM", art, "BOTTOM", 0, 0)
	local bfaMain = {
		MakeTex(bfaArt, "ARTWORK", BFA_MEDIA .. "main_bar_left.blp", 256, 256,
			"BOTTOM", bfaArt, "BOTTOM", -275, 0),
		MakeTex(bfaArt, "ARTWORK", BFA_MEDIA .. "main_bar_center.blp", 256, 256,
			"BOTTOM", bfaArt, "BOTTOM", -19, 0),
		MakeTex(bfaArt, "ARTWORK", BFA_MEDIA .. "main_bar_right.blp", 256, 256,
			"BOTTOM", bfaArt, "BOTTOM", 237, 0),
		MakeTex(bfaArt, "ARTWORK", BFA_MEDIA .. "main_bar_endcap.blp", 256, 256,
			"BOTTOMRIGHT", bfaArt, "BOTTOMRIGHT", 2, 0),
	}
	local bfaTray = MakeTex(
		art, "BACKGROUND", BFA_MEDIA .. "right_tray.blp", 512, 256,
		"BOTTOM", art, "BOTTOM", 340, -22
	)

	--------------------------------------------------------------------
	-- End caps (gryphons) - UI-MainMenuBar-EndCap-Dwarf
	--------------------------------------------------------------------
	local leftCap = MakeTex(
		art, "OVERLAY",
		"Interface\\MainMenuBar\\UI-MainMenuBar-EndCap-Dwarf",
		128, 128,
		"BOTTOM", art, "BOTTOM", -544, 0
	)
	local rightCap = MakeTex(
		art, "OVERLAY",
		"Interface\\MainMenuBar\\UI-MainMenuBar-EndCap-Dwarf",
		128, 128,
		"BOTTOM", art, "BOTTOM", 544, 0,
		1, 0, 0, 1
	)

	--------------------------------------------------------------------
	-- Page number - CENTER +30, -5
	--------------------------------------------------------------------
	local pageLayer = art
	if overview then
		-- BFA artwork lives in a child frame, above textures on the main art
		-- frame. Keep page controls above that artwork and the button samples.
		pageLayer = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:overviewPages")
		pageLayer:SetAllPoints(canvas)
		pageLayer:SetFrameLevel(canvas:GetFrameLevel() + 7)
	end
	local pageNum = pageLayer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	pageNum:SetPoint("CENTER", art, "CENTER", 30, -5)
	pageNum:SetText("1")

	--------------------------------------------------------------------
	-- ActionBarUp/Down - TOPLEFT +522, -22 / -42
	--------------------------------------------------------------------
	local pageUp = MakeTex(
		pageLayer, "OVERLAY",
		"Interface\\MainMenuBar\\UI-MainMenu-ScrollUpButton-Up",
		32, 32,
		"CENTER", art, "TOPLEFT", 522, -22
	)
	local pageDown = MakeTex(
		pageLayer, "OVERLAY",
		"Interface\\MainMenuBar\\UI-MainMenu-ScrollDownButton-Up",
		32, 32,
		"CENTER", art, "TOPLEFT", 522, -42
	)

	--------------------------------------------------------------------
	-- KeyRingButton - right of bag slots chain (no bag buttons drawn).
	-- Backpack BOTTOMRIGHT -6,2 size 37; bags 30 wide with -5/-4 gaps;
	-- KeyRing RIGHT of CharacterBag3Slot LEFT -6, size 18x39.
	--------------------------------------------------------------------
	-- backpackLeft = 1024 - 6 - 37 = 981
	-- bag0Left = 981 - 5 - 30 = 946
	-- bag1Left = 946 - 4 - 30 = 912
	-- bag2Left = 912 - 4 - 30 = 878
	-- bag3Left = 878 - 4 - 30 = 844
	-- keyringRight = 844 - 6 = 838 -> left = 820
	local keyring = MakeTex(
		art, "OVERLAY",
		"Interface\\Buttons\\UI-Button-KeyRing",
		18, 39,
		"BOTTOMLEFT", art, "BOTTOMLEFT", 820, 2,
		0, 0.5625, 0, 0.609375
	)

	--------------------------------------------------------------------
	-- MainMenuBarMaxLevelBar - TOP of MainMenuBar -11, height 7
	--------------------------------------------------------------------
	local maxBar = CreateFrame("Frame", nil, art, nil, "action_bars.preview:6")
	maxBar:SetSize(BAR_W, 7)
	maxBar:SetPoint("TOP", art, "TOP", 0, -11)
	local maxSlices = {
		{ top = 0, bottom = 0.21875 },
		{ top = 0.25, bottom = 0.46875 },
		{ top = 0.5, bottom = 0.71875 },
		{ top = 0.75, bottom = 0.96875 },
	}
	local maxPrev
	local maxTextures = {}
	for i, slice in ipairs(maxSlices) do
		local tex = maxBar:CreateTexture(nil, "BACKGROUND")
		tex:SetTexture("Interface\\MainMenuBar\\UI-MainMenuBar-MaxLevel")
		tex:SetSize(256, 7)
		tex:SetTexCoord(0, 1, slice.top, slice.bottom)
		if i == 1 then
			tex:SetPoint("BOTTOM", maxBar, "TOP", -384, 0)
		else
			tex:SetPoint("LEFT", maxPrev, "RIGHT", 0, 0)
		end
		maxTextures[i] = tex
		maxPrev = tex
	end

	--------------------------------------------------------------------
	-- Secondary panel backgrounds (shapeshift / pet / possess)
	-- Artwork and button rims affected by ApplySecondaryPanelsBackgrounds.
	-- Geometry comes from BonusActionBarFrame.xml / ActionButtonTemplate.xml;
	-- UIParent_ManageFramePositions decides which trays are visible.
	--------------------------------------------------------------------
	local secondary = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:7")
	secondary:SetSize(127, 38) -- 47 + 37 + 43
	secondary:SetPoint("BOTTOMLEFT", art, "TOPLEFT", 30, 20)

	local stanceLeft = MakeTex(
		secondary, "BACKGROUND",
		"Interface\\ShapeshiftBar\\ShapeshiftBar",
		47, 38,
		"BOTTOMLEFT", secondary, "BOTTOMLEFT", 0, 0,
		0, 0.734375, 0, 0.296875
	)
	local stanceMid = MakeTex(
		secondary, "BACKGROUND",
		"Interface\\ShapeshiftBar\\ShapeshiftBarMiddle",
		37, 38,
		"LEFT", stanceLeft, "RIGHT", 0, 0,
		0, 1, 0, 1
	)
	local stanceRight = MakeTex(
		secondary, "BORDER",
		"Interface\\ShapeshiftBar\\ShapeshiftBar",
		43, 38,
		"LEFT", stanceMid, "RIGHT", 0, 0,
		0.328125, 1, 0.3125, 0.6015625
	)
	local stanceRims = {}
	for i = 1, 10 do
		stanceRims[i] = MakeTex(secondary, "OVERLAY", "Interface\\Buttons\\UI-Quickslot2",
			64, 64, "CENTER", secondary, "BOTTOMLEFT", 25 + (i - 1) * 37 + (i > 1 and 1 or 0), 17)
	end

	-- Pet sliding bar textures (same secondary-backgrounds toggle).
	local petBar = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:8")
	petBar:SetSize(440, 44)
	petBar:SetPoint("LEFT", secondary, "RIGHT", 12, 0)
	local pet0 = MakeTex(
		petBar, "OVERLAY",
		"Interface\\PetActionBar\\UI-PetBar",
		256, 44,
		"TOPLEFT", petBar, "TOPLEFT", 0, 0,
		0, 1, 0.015625, 0.359375
	)
	MakeTex(
		petBar, "OVERLAY",
		"Interface\\PetActionBar\\UI-PetBar",
		184, 44,
		"LEFT", pet0, "RIGHT", 0, 0,
		0, 0.71875, 0.375, 0.71875
	)

	-- PossessBackground1/2 use the two end pieces without a middle slice.
	-- Keep each affected panel as a separate sample in the texture preview.
	local possess = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:possess")
	possess:SetSize(90, 38)
	possess:SetPoint("LEFT", petBar, "RIGHT", 20, 0)
	local possessLeft = MakeTex(possess, "BACKGROUND", "Interface\\ShapeshiftBar\\ShapeshiftBar",
		47, 38, "BOTTOMLEFT", possess, "BOTTOMLEFT", 0, 0, 0, 0.734375, 0, 0.296875)
	MakeTex(possess, "BORDER", "Interface\\ShapeshiftBar\\ShapeshiftBar",
		43, 38, "LEFT", possessLeft, "RIGHT", 0, 0, 0.328125, 1, 0.3125, 0.6015625)
	local possessRims = {}
	for i = 1, 2 do
		possessRims[i] = MakeTex(possess, "OVERLAY", "Interface\\Buttons\\UI-Quickslot2",
			66, 66, "CENTER", possess, "BOTTOMLEFT", 25 + (i - 1) * 38, 17)
	end

	local xpBar, repBar, RefreshNativeBars = MakeNativeStatusBars(canvas, art, false, GetSetting)
	local LayoutOverview
	if overview then
		LayoutOverview = BuildOverviewControls(canvas, art, bfaArt, bfaTray, secondary, petBar, possess,
			keyring, pageNum, pageUp, pageDown)
	end

	local emptyNotice = stage:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	emptyNotice:SetPoint("CENTER", stage, "CENTER", 0, 0)
	emptyNotice:SetText(Tr(SarychUI:T("ui.options_f848a83ffe")))
	emptyNotice:SetTextColor(0.7, 0.7, 0.7)
	emptyNotice:Hide()

	local function Layout()
		local isBFA = GetSetting("barStyle", "classic") == "bfa"
		local isCentral = overview and (GetSetting("barStyle", "classic") == "dragon" or GetSetting("barStyle", "classic") == "free")
		local modernArrows = GetSetting("barStyle", "classic") == "dragon" or GetSetting("barStyle", "classic") == "free"
		for _, entry in ipairs({{pageUp, "up", "Up"}, {pageDown, "down", "Down"}}) do
			local texture = entry[1]
			if modernArrows and SarychUI.ActionBars and SarychUI.ActionBars.PaintPageArrow then
				SarychUI.ActionBars:PaintPageArrow(texture, entry[2])
			else
				texture:SetTexture("Interface\\MainMenuBar\\UI-MainMenu-Scroll" .. entry[3] .. "Button-Up")
				texture:SetTexCoord(0, 1, 0, 1)
				texture:SetSize(32, 32)
			end
		end
		local hideGryphons = GetSetting("hideGryphons", false)
		local hideBarBg = GetSetting("hideActionBarBackgrounds", false)
		local hideTray = GetSetting("hideBagMicroMenuBackground", true)
		local hideSecondary = GetSetting("hideSecondaryPanelsBackgrounds", false)
		local hideMax = GetSetting("hideMaxLevelBar", false)
		local hideKeyring = GetSetting("hideKeyringButton", false)
		local hidePageBtns = GetSetting("hidePageButtons", false)
		local hidePageNums = GetSetting("hidePageNumbers", false)

		leftCap:ClearAllPoints()
		rightCap:ClearAllPoints()
		if isBFA then
			leftCap:SetSize(115, 115)
			rightCap:SetSize(115, 115)
			leftCap:SetPoint("BOTTOM", bfaArt, "BOTTOM", -431, 0)
			rightCap:SetPoint("BOTTOM", bfaArt, "BOTTOM", 431, 0)
		else
			leftCap:SetSize(128, 128)
			rightCap:SetSize(128, 128)
			leftCap:SetPoint("BOTTOM", art, "BOTTOM", -544, 0)
			rightCap:SetPoint("BOTTOM", art, "BOTTOM", 544, 0)
		end
		SetShown(leftCap, not isCentral and not hideGryphons)
		SetShown(rightCap, not isCentral and not hideGryphons)

		for _, tex in ipairs(barTex) do
			SetShown(tex, not isCentral and not isBFA and not hideBarBg)
		end
		for _, tex in ipairs(bfaMain) do
			SetShown(tex, isBFA and not hideBarBg)
		end
		SetShown(bfaTray, isBFA and GetSetting("microMenuStyle", "dragonflight") == "classic" and not hideTray)

		maxBar:ClearAllPoints()
		if isBFA then
			maxBar:SetSize(256, 9)
			-- Max-level trim replaces XP in game; show its sample below the bar.
			maxBar:SetPoint("CENTER", bfaArt, "BOTTOM", 109, -11)
			for index = 1, 3 do
				local tex = maxTextures[index]
				tex:ClearAllPoints()
				tex:SetTexture(BFA_MEDIA .. "max_level_bar.blp")
				tex:SetSize(256, 7)
				if index == 2 then
					tex:SetTexCoord(0, 1, 0.25, 0.46875)
				else
					tex:SetTexCoord(0, 1, 0, 0.21875)
				end
				if index == 1 then
					tex:SetPoint("BOTTOM", maxBar, "TOP", -384, 0)
				else
					tex:SetPoint("LEFT", maxTextures[index - 1], "RIGHT", 0, 0)
				end
			end
			local cap = maxTextures[4]
			cap:ClearAllPoints()
			cap:SetTexture(BFA_MEDIA .. "max_level_bar_alt.blp")
			cap:SetSize(38, 7)
			cap:SetTexCoord(0, 38 / 256, 0.5, 0.71875)
			cap:SetPoint("LEFT", maxTextures[3], "RIGHT", 0, 0)
		else
			maxBar:SetSize(BAR_W, 7)
			-- Max-level trim normally replaces XP; keep its sample separate.
			maxBar:SetPoint("TOP", art, "BOTTOM", 0, -8)
			for index, tex in ipairs(maxTextures) do
				local slice = maxSlices[index]
				tex:ClearAllPoints()
				tex:SetTexture("Interface\\MainMenuBar\\UI-MainMenuBar-MaxLevel")
				tex:SetSize(256, 7)
				tex:SetTexCoord(0, 1, slice.top, slice.bottom)
				if index == 1 then
					tex:SetPoint("BOTTOM", maxBar, "TOP", -384, 0)
				else
					tex:SetPoint("LEFT", maxTextures[index - 1], "RIGHT", 0, 0)
				end
			end
		end

		local forms = GetNumShapeshiftForms and GetNumShapeshiftForms() or 0
		forms = forms > 0 and math.min(forms, 10) or 3
		local bottomLeftShown = MultiBarBottomLeft and MultiBarBottomLeft:IsShown()
		local petAbove = PetActionBarFrame_IsAboveShapeshift and PetActionBarFrame_IsAboveShapeshift(true)
		local styledButtons = SarychUI_InterfaceStyle and SarychUI_InterfaceStyle.enabled
		if overview then forms, bottomLeftShown, petAbove, styledButtons = 3, false, false, false end
		secondary:SetWidth(forms == 1 and 55 or 90 + math.max(0, forms - 2) * 37)
		stanceMid:SetWidth(math.max(1, forms - 2) * 37)
		stanceMid:SetTexCoord(0, math.max(1, forms - 2), 0, 1)
		stanceRight:ClearAllPoints()
		if forms == 1 then
			stanceRight:SetPoint("LEFT", stanceLeft, "LEFT", 12, 0)
		else
			stanceRight:SetPoint("LEFT", forms == 2 and stanceLeft or stanceMid, "RIGHT", 0, 0)
		end
		SetShown(stanceLeft, not bottomLeftShown)
		SetShown(stanceMid, not bottomLeftShown and forms > 2)
		SetShown(stanceRight, not bottomLeftShown)
		for i, rim in ipairs(stanceRims) do
			rim:SetSize(bottomLeftShown and 50 or 64, bottomLeftShown and 50 or 64)
			rim:ClearAllPoints()
			rim:SetPoint("CENTER", secondary, "BOTTOMLEFT",
				forms == 1 and 27 or 25 + (i - 1) * 37 + (i > 1 and 1 or 0), 17)
			SetShown(rim, i <= forms and not styledButtons)
		end
		for _, rim in ipairs(possessRims) do SetShown(rim, not styledButtons) end
		SetShown(secondary, not isCentral and not hideSecondary)
		SetShown(petBar, not isCentral and not hideSecondary and not bottomLeftShown and not petAbove)
		SetShown(possess, not isCentral and not hideSecondary)
		RefreshNativeBars()
		SetShown(xpBar, not isCentral)
		SetShown(repBar, not isCentral)
		-- The max-level trim replaces XP; the overview shows the XP state.
		SetShown(maxBar, not overview and not hideMax)
		SetShown(keyring, not hideKeyring)
		SetShown(pageUp, not hidePageBtns)
		SetShown(pageDown, not hidePageBtns)
		SetShown(pageNum, not hidePageNums)

		-- Status fills remain as references even when all decorative art is hidden.
		SetShown(emptyNotice, false)
		SetShown(canvas, true)
		if LayoutOverview then LayoutOverview(GetSetting("barStyle", "classic")) end
	end

	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	TrackAppearanceInstance(self, host)
	Layout()
	return host
end

SarychUI.ActionBarOverviewPreview = SarychUI.ActionBarOverviewPreview or { _instances = {} }
local OverviewPreview = SarychUI.ActionBarOverviewPreview
OverviewPreview.RefreshAll = AppearancePreview.RefreshAll
OverviewPreview.ClearStickyHosts = AppearancePreview.ClearStickyHosts
function OverviewPreview:Create(parent)
	return AppearancePreview.Create(self, parent, true)
end

--------------------------------------------------------------------
-- Transparency preview: action button border + full micro menu
--------------------------------------------------------------------
SarychUI.ActionBarTransparencyPreview = SarychUI.ActionBarTransparencyPreview or {}
local TransparencyPreview = SarychUI.ActionBarTransparencyPreview
TransparencyPreview._instances = TransparencyPreview._instances or {}

-- Order matches MainMenuBarMicroButtons.xml (3.3.5).
local MICRO_DF_TEX = [[Interface\AddOns\SarychUI\media\micromenu\uimicromenu2x]]
local MICRO_BUTTONS = {
	{ file = "Interface\\Buttons\\UI-MicroButtonCharacter-Up", portrait = true, dfKey = "character" },
	{ file = "Interface\\Buttons\\UI-MicroButton-Spellbook-Up", dfKey = "spellbook" },
	{ file = "Interface\\Buttons\\UI-MicroButton-Talents-Up", dfKey = "talent" },
	{ file = "Interface\\Buttons\\UI-MicroButton-Achievement-Up", dfKey = "achievement" },
	{ file = "Interface\\Buttons\\UI-MicroButton-Quest-Up", dfKey = "questlog" },
	{ file = "Interface\\Buttons\\UI-MicroButton-Socials-Up", dfKey = "socials" },
	{ file = "Interface\\Buttons\\UI-MicroButton-PVP-Up", dfKey = "pvp" },
	{ file = "Interface\\Buttons\\UI-MicroButton-LFG-Up", dfKey = "lfd" },
	{ file = "Interface\\Buttons\\UI-MicroButton-MainMenu-Up", dfKey = "mainmenu" },
	{ file = "Interface\\Buttons\\UI-MicroButton-Help-Up", dfKey = "help" },
}

-- The overview shares the appearance artwork above and the native micro-menu
-- atlas below. Only the preset's button/tray arrangement is added here.
BuildOverviewControls = function(canvas, art, bfaArt, tray, stance, pet, possess, keyring, page, up, down)
	local controls = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:overviewControls")
	controls:SetAllPoints(canvas)
	controls:SetFrameLevel(canvas:GetFrameLevel() + 6)
	local function Slot(parent, size, rimSize)
		local button = CreateFrame("Frame", nil, parent, nil, "action_bars.preview:overviewSlot")
		button:SetSize(size, size)
		local rim = MakeTex(button, "OVERLAY", "Interface\\Buttons\\UI-Quickslot2",
			rimSize, rimSize, "CENTER", button, "CENTER", 0, -1)
		rim:SetAlpha(1)
		return button
	end
	local function Place(frame, point, relative, relativePoint, x, y)
		frame:ClearAllPoints()
		frame:SetPoint(point, relative, relativePoint, x, y)
	end
	local buttons = {}
	for i = 1, 36 do buttons[i] = Slot(controls, 36, 66) end
	local petButtons = {}
	for i = 1, 10 do petButtons[i] = Slot(controls, 30, 54) end
	local centralStance = {}
	for i = 1, 3 do centralStance[i] = Slot(controls, 30, 50) end
	local micro = CreateFrame("Frame", nil, controls, nil, "action_bars.preview:overviewMicro")
	micro:SetSize(253, 58)
	for i, info in ipairs(MICRO_BUTTONS) do
		local button = CreateFrame("Frame", nil, micro, nil, "action_bars.preview:overviewMicroButton")
		button:SetSize(28, 58)
		button:SetPoint("BOTTOMLEFT", micro, "BOTTOMLEFT", (i - 1) * 25, 0)
		MakeTex(button, "ARTWORK", info.dfKey == "pvp" and MICRO_BUTTONS[1].file or info.file,
			28, 58, "CENTER", button, "CENTER", 0, 0)
		if info.portrait then
			MakeTex(button, "OVERLAY", "Interface\\CharacterFrame\\TemporaryPortrait-Male-Human",
				18, 25, "TOP", button, "TOP", 0, -28, 0.2, 0.8, 0.0666, 0.9)
		elseif info.dfKey == "pvp" then
			local faction = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
			MakeTex(button, "OVERLAY", "Interface\\TargetingFrame\\UI-PVP-" .. (faction or "Alliance"),
				36, 36, "TOP", button, "TOP", 6, -30)
		elseif info.dfKey == "mainmenu" then
			local performance = MakeTex(button, "OVERLAY", "Interface\\MainMenuBar\\UI-MainMenuBar-PerformanceBar",
				14, 7, "TOPLEFT", button, "TOPLEFT", 10, -34)
			performance:SetVertexColor(0, 1, 0)
		end
	end
	local backpack = Slot(controls, 37, 64)
	MakeTex(backpack, "ARTWORK", "Interface\\Buttons\\Button-Backpack-Up", 37, 37,
		"CENTER", backpack, "CENTER", 0, 0)
	local bags = {}
	for i = 1, 4 do
		bags[i] = Slot(controls, 30, 50)
		MakeTex(bags[i], "ARTWORK", "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag", 30, 30,
			"CENTER", bags[i], "CENTER", 0, 0)
	end
	-- Central multilevel uses its own compact status bars, not Blizzard's art.
	local centralBars = CreateFrame("Frame", nil, controls, nil, "action_bars.preview:overviewStatus")
	centralBars:SetSize(466, 30)
	local centralXp = MakeCentralStatus(centralBars, 0, "xp\\Main.tga", 0.62)
	local centralRep = MakeCentralStatus(centralBars, 16, "reputation\\RepGreen.tga", 0.48)
	-- Decorative only: preview selections never register with the live DragMode.
	local grid = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:overviewGrid")
	grid:SetAllPoints(canvas)
	grid:SetFrameLevel(canvas:GetFrameLevel())
	grid:EnableMouse(false)
	for axis = 1, 2 do
		local extent = axis == 1 and canvas:GetWidth() or canvas:GetHeight()
		for offset = -math.floor(extent / 64) * 32, extent / 2, 32 do
			local line = grid:CreateTexture(nil, "BACKGROUND")
			line:SetTexture("Interface\\Buttons\\WHITE8X8")
			local centre = offset == 0
			line:SetVertexColor(1, centre and 0.4 or 1, centre and 0.4 or 1, centre and 0.35 or 0.08)
			line:SetSize(axis == 1 and 1 or canvas:GetWidth(), axis == 1 and canvas:GetHeight() or 1)
			line:SetPoint("CENTER", grid, "CENTER", axis == 1 and offset or 0, axis == 2 and offset or 0)
		end
	end
	local selections = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:overviewSelections")
	selections:SetAllPoints(canvas)
	selections:SetFrameLevel(controls:GetFrameLevel() + 4)
	selections:EnableMouse(false)
	selections.movers = {}
	canvas.freePreviewGrid, canvas.freePreviewSelections = grid, selections
	local function Selection(label, first, last, padding)
		local frame = CreateFrame("Frame", nil, selections, nil, "action_bars.preview:overviewSelection")
		frame:EnableMouse(false)
		local p = padding or 2
		frame:SetPoint("TOPLEFT", first, "TOPLEFT", -p, p)
		frame:SetPoint("BOTTOMRIGHT", last or first, "BOTTOMRIGHT", p, -p)
		local fill = frame:CreateTexture(nil, "BACKGROUND")
		fill:SetAllPoints(frame)
		fill:SetTexture(0.2, 1, 0.35, 0.07)
		for _, side in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
			local line = frame:CreateTexture(nil, "OVERLAY")
			line:SetTexture(0.2, 1, 0.35, 0.95)
			if side == "TOP" or side == "BOTTOM" then
				line:SetHeight(1.5)
				line:SetPoint(side .. "LEFT", frame, side .. "LEFT", 0, 0)
				line:SetPoint(side .. "RIGHT", frame, side .. "RIGHT", 0, 0)
			else
				line:SetWidth(1.5)
				line:SetPoint("TOP" .. side, frame, "TOP" .. side, 0, 0)
				line:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side, 0, 0)
			end
		end
		for i = 1, 2 do
			local stroke = frame:CreateTexture(nil, "OVERLAY")
			stroke:SetTexture(0.2, 1, 0.35, 0.95)
			stroke:SetSize(i == 1 and 8 or 0.8, i == 1 and 0.8 or 8)
			stroke:SetPoint("CENTER", frame, "CENTER", 0, 0)
		end
		local text = frame:CreateFontString(nil, "OVERLAY")
		text:SetFont("Interface\\AddOns\\SarychUI\\media\\fonts\\Homespun.ttf", 12, "")
		text:SetText(Tr(label))
		text:SetTextColor(0.2, 1, 0.35, 0.95)
		text:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -2)
		frame.label = text
		tinsert(selections.movers, frame)
		return frame
	end
	for row, number in ipairs({1, 6, 5}) do
		Selection(SarychUI:T("ui.created_bars.panel", number), buttons[(row - 1) * 12 + 1], buttons[row * 12])
	end
	Selection("ui.cc.location.petBar", petButtons[1], petButtons[10])
	Selection("ui.options_2c489e3d4f", centralStance[1], centralStance[3])
	Selection("ui.micro_menu_0fc8f435", micro)
	local bagSelection = Selection("ui.bags_a5b99f75", keyring, backpack)
	bagSelection:ClearAllPoints()
	bagSelection:SetPoint("TOPLEFT", keyring, "LEFT", -2, 37 / 2 + 2)
	bagSelection:SetPoint("BOTTOMRIGHT", backpack, "BOTTOMRIGHT", 2, -2)
	Selection("ui.experience_bar_166a7881", centralXp, nil, 0)
	Selection("ui.reputation_bar_af35bfcb", centralRep, nil, 0)
	local pageSelection = Selection("ui.action_bars.page_switching", up, down)
	pageSelection.label:ClearAllPoints()
	pageSelection.label:SetPoint("RIGHT", pageSelection, "LEFT", -5, 0)
	return function(style)
		local classic, bfa, central = style == "classic", style == "bfa", style == "dragon" or style == "free"
		SetShown(grid, style == "free")
		SetShown(selections, style == "free")
		Place(art, "BOTTOM", canvas, "BOTTOM", classic and 0 or -180, 18)
		local base = bfa and bfaArt or art
		-- Classic and BFA overviews show both tracking bars. Reserve the full
		-- 11-pixel reputation strip above the usual upper action-row position.
		local upperRowY = (classic and 57 or 58) + 11
		for i, button in ipairs(buttons) do
			local x, y
			if central then
				x, y = -249 + ((i - 1) % 12) * 42, 40 + math.floor((i - 1) / 12) * 42
				Place(button, "BOTTOMLEFT", art, "BOTTOM", x, y)
			else
				if i <= 12 then x, y = 8 + (i - 1) * 42, 4
				elseif i <= 24 then x, y = 8 + (i - 13) * 42, upperRowY
				elseif bfa then x, y = 550.8 + ((i - 25) % 6) * 42, i <= 30 and upperRowY or 4
				else x, y = 518 + (i - 25) * 42, upperRowY end
				Place(button, "BOTTOMLEFT", base, "BOTTOMLEFT", x, y)
			end
		end
		-- Show forms, pet and possession as separate samples: these conditional
		-- FrameXML trays cannot all be activated simultaneously on a live player.
		Place(stance, "BOTTOMLEFT", base, "BOTTOMLEFT", 30, 124)
		Place(pet, "LEFT", stance, "RIGHT", 12, 0)
		Place(possess, "LEFT", pet, "RIGHT", 20, 0)
		for i, button in ipairs(petButtons) do
			if central then Place(button, "BOTTOMLEFT", art, "BOTTOM", -105 + (i - 1) * 36, 166)
			else Place(button, "BOTTOMLEFT", pet, "BOTTOMLEFT", 36 + (i - 1) * 38, 2) end
		end
		for i, button in ipairs(centralStance) do
			SetShown(button, central)
			Place(button, "BOTTOMLEFT", art, "BOTTOM", -249 + (i - 1) * 36, 166)
		end
		SetShown(centralBars, central)
		Place(centralBars, "BOTTOM", art, "BOTTOM", 0, 7)
		if classic then
			Place(micro, "BOTTOMLEFT", art, "BOTTOMLEFT", 552, 2)
			Place(backpack, "BOTTOMRIGHT", art, "BOTTOMRIGHT", -6, 2)
			for i, bag in ipairs(bags) do
				bag:SetScale(1)
				Place(bag, "RIGHT", i == 1 and backpack or bags[i - 1], "LEFT", i == 1 and -5 or -4, 0)
			end
			Place(keyring, "BOTTOMLEFT", art, "BOTTOMLEFT", 820, 2)
			Place(page, "CENTER", art, "CENTER", 30, -5)
			Place(up, "CENTER", art, "TOPLEFT", 522, -22)
			Place(down, "CENTER", art, "TOPLEFT", 522, -42)
		else
			local preset = SarychUI.ActionBars.AuxiliaryLayouts.bottomRight
			Place(backpack, "BOTTOMRIGHT", canvas, "BOTTOMRIGHT", -preset.rightInset, preset.bottom + 18)
			for i, bag in ipairs(bags) do
				bag:SetScale(preset.bagScale)
				if i == 1 then
					local anchor = preset.firstBag
					Place(bag, anchor.point, backpack, anchor.relativePoint, anchor.x, anchor.y)
				else Place(bag, "CENTER", bags[1], "CENTER", preset.bagOffsets[i - 1], 0) end
			end
			Place(micro, "BOTTOMLEFT", canvas, "BOTTOMRIGHT",
				-preset.rightInset - 37 / 2 + preset.microX, 18 + preset.bottom + 37 / 2 + preset.microY)
			Place(tray, "CENTER", backpack, "CENTER", -125, -22)
			Place(keyring, "RIGHT", bags[4], "LEFT", -6, 0)
			Place(page, "CENTER", bfaArt, "TOPRIGHT", -266, -31)
			Place(up, "CENTER", bfaArt, "BOTTOMLEFT", 521.9, 31.2)
			Place(down, "CENTER", bfaArt, "BOTTOMLEFT", 521.9, 12)
		end
		if central then
			-- Main holder is 502x42 at (0,38), with page controls on its left.
			-- Art is centered inside the native 32x32 button hit areas.
			Place(up, "CENTER", art, "BOTTOM", -265, 72)
			Place(down, "CENTER", art, "BOTTOM", -265, 50)
			Place(page, "CENTER", down, "CENTER", -1, 12)
		end
		SetShown(up, true)
		SetShown(down, true)
	end
end

-- DF atlas "up" coords (same as panelVisual)
local MICRO_DF_UP = {
	character = { 1 / 256, 39 / 256, 325 / 512, 377 / 512 },
	spellbook = { 121 / 256, 159 / 256, 55 / 512, 107 / 512 },
	talent = { 161 / 256, 199 / 256, 1 / 512, 53 / 512 },
	achievement = { 161 / 256, 199 / 256, 109 / 512, 161 / 512 },
	questlog = { 201 / 256, 239 / 256, 271 / 512, 323 / 512 },
	socials = { 41 / 256, 79 / 256, 55 / 512, 107 / 512 },
	pvp = { 1 / 256, 39 / 256, 271 / 512, 323 / 512 },
	lfd = { 1 / 256, 39 / 256, 163 / 512, 215 / 512 },
	mainmenu = { 1 / 256, 39 / 256, 109 / 512, 161 / 512 },
	help = { 201 / 256, 239 / 256, 217 / 512, 269 / 512 },
}

local function TrackTransparencyInstance(host)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(TransparencyPreview, host) else tinsert(TransparencyPreview._instances, host) end
end

local function RefreshTransparencyBucket()
	local alive = {}
	for _, inst in ipairs(TransparencyPreview._instances) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then inst:Refresh() end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	TransparencyPreview._instances = alive
end

function TransparencyPreview:RefreshAll()
	RefreshTransparencyBucket()
end

function TransparencyPreview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	for _, inst in ipairs(TransparencyPreview._instances) do
		if inst then
			if inst.SetBackdrop then
				inst:SetBackdrop(nil)
			end
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	TransparencyPreview._instances = {}
end

function TransparencyPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 168)

	--------------------------------------------------------------------
	-- Action button sample (icon + NormalTexture border = UI-Quickslot2)
	--------------------------------------------------------------------
	local actionWrap = CreateFrame("Frame", nil, stage, nil, "action_bars.preview:9")
	actionWrap:SetSize(44, 44)
	actionWrap:SetPoint("LEFT", stage, "LEFT", 16, 8)

	local actionCaption = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	actionCaption:SetPoint("BOTTOM", actionWrap, "TOP", 0, 4)
	actionCaption:SetText(Tr(SarychUI:T("ui.options_1cee14f351")))
	actionCaption:SetTextColor(0.7, 0.7, 0.7)

	local icon = actionWrap:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(SAMPLE_ICONS[2] or SAMPLE_ICONS[1])
	icon:SetSize(36, 36)
	icon:SetPoint("CENTER", actionWrap, "CENTER", 0, 0)
	icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	-- Border / NormalTexture - this is what buttonBorderAlpha changes.
	local border = actionWrap:CreateTexture(nil, "OVERLAY")
	border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	border:SetSize(64, 64)
	border:SetPoint("CENTER", actionWrap, "CENTER", 0, 0)
	actionWrap._border = border

	--------------------------------------------------------------------
	-- Micro menu row - original 28x58 buttons, -3 overlap between them
	--------------------------------------------------------------------
	local microWrap = CreateFrame("Frame", nil, stage, nil, "action_bars.preview:10")
	-- 10 * 28 + 9 * (-3) = 280 - 27 = 253
	microWrap:SetSize(253, 58)
	microWrap:SetPoint("TOPLEFT", actionWrap, "TOPRIGHT", 36, 7)

	local microCaption = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	microCaption:SetPoint("BOTTOM", microWrap, "TOP", 0, 4)
	microCaption:SetText(Tr(SarychUI:T("ui.micro_menu_0fc8f435")))
	microCaption:SetTextColor(0.7, 0.7, 0.7)

	local microTextures = {}
	local microButtons = {}
	local prev
	-- Classic button frames stay 28x58; DF only resizes the drawn texture.
	local classicW, classicH, classicGap = 28, 58, -3
	local dfTexW, dfTexH = 14 * 1.4, 19 * 1.4
	microWrap:SetSize(253, 58)

	for i, info in ipairs(MICRO_BUTTONS) do
		local btn = CreateFrame("Frame", nil, microWrap, nil, "action_bars.preview:11")
		btn:SetSize(classicW, classicH)
		if i == 1 then
			btn:SetPoint("BOTTOMLEFT", microWrap, "BOTTOMLEFT", 0, 0)
		else
			btn:SetPoint("BOTTOMLEFT", prev, "BOTTOMRIGHT", classicGap, 0)
		end

		local tex = btn:CreateTexture(nil, "ARTWORK")
		tex:SetTexture(info.file)
		tex:SetAllPoints(btn)
		btn._tex = tex
		btn._info = info
		tinsert(microTextures, tex)
		tinsert(microButtons, btn)

		if info.portrait then
			local portrait = btn:CreateTexture(nil, "OVERLAY")
			portrait:SetTexture("Interface\\CharacterFrame\\TemporaryPortrait-Male-Human")
			portrait:SetSize(18, 25)
			portrait:SetPoint("TOP", btn, "TOP", 0, -28)
			portrait:SetTexCoord(0.2, 0.8, 0.0666, 0.9)
			btn._portrait = portrait
		end

		prev = btn
	end

	--------------------------------------------------------------------
	-- Bag bar sample: backpack + 4 bag slots
	--------------------------------------------------------------------
	local BAG_PREVIEW = {
		"Interface\\Buttons\\Button-Backpack-Up",
		"Interface\\Icons\\INV_Misc_Bag_08",
		"Interface\\Icons\\INV_Misc_Bag_09",
		"Interface\\Icons\\INV_Misc_Bag_10",
		"Interface\\Icons\\INV_Misc_Bag_11",
	}
	local bagWrap = CreateFrame("Frame", nil, stage, nil, "action_bars.preview:12")
	local bagSize, bagGap = 28, 2
	bagWrap:SetSize(#BAG_PREVIEW * bagSize + (#BAG_PREVIEW - 1) * bagGap, bagSize)
	bagWrap:SetPoint("TOPLEFT", actionWrap, "BOTTOMLEFT", -6, -18)

	local bagCaption = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	bagCaption:SetPoint("BOTTOM", bagWrap, "TOP", 0, 4)
	bagCaption:SetText(Tr(SarychUI:T("ui.bags_a5b99f75")))
	bagCaption:SetTextColor(0.7, 0.7, 0.7)

	local bagButtons = {}
	prev = nil
	for i, file in ipairs(BAG_PREVIEW) do
		local btn = CreateFrame("Frame", nil, bagWrap, nil, "action_bars.preview:13")
		btn:SetSize(bagSize, bagSize)
		if i == 1 then
			btn:SetPoint("LEFT", bagWrap, "LEFT", 0, 0)
		else
			btn:SetPoint("LEFT", prev, "RIGHT", bagGap, 0)
		end

		local icon = btn:CreateTexture(nil, "ARTWORK")
		icon:SetTexture(file)
		icon:SetPoint("TOPLEFT", 2, -2)
		icon:SetPoint("BOTTOMRIGHT", -2, 2)
		if i > 1 then
			icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		end

		local rim = btn:CreateTexture(nil, "OVERLAY")
		rim:SetTexture("Interface\\Buttons\\UI-Quickslot2")
		rim:SetPoint("CENTER")
		rim:SetSize(bagSize + 14, bagSize + 14)
		btn._icon = icon
		btn._rim = rim
		tinsert(bagButtons, btn)
		prev = btn
	end

	local function Layout()
		local borderOn = GetSetting("buttonBorderAlphaEnabled", false)
		local borderAlpha = GetSetting("buttonBorderAlpha", 0.4) or 0.4
		local style = SarychUI_InterfaceStyle
		local newTextures = style and style.enabled and style:GetTextureMode() == "black"
		local rimPath = newTextures and style.normalTexture or "Interface\\Buttons\\UI-Quickslot2"
		local function SetRim(rim, classicSize, isBag)
			rim:SetTexture(rimPath)
			local size = isBag and newTextures and bagSize or classicSize
			rim:SetSize(size, size)
			if style and style.enabled then
				local r, g, b, a = style.GetColor()
				if newTextures then
					rim:SetVertexColor(style:GetButtonBorderColor())
				else
					rim:SetVertexColor(r, g, b, a)
				end
			else
				rim:SetVertexColor(1, 1, 1, 1)
			end
			rim:SetAlpha(SarychUI.Frameworks.ButtonBorderAlpha(borderOn, borderAlpha))
		end
		SetRim(border, newTextures and 44 or 64)
		LayoutPreviewIcon(icon, actionWrap)

		local useDf = GetSetting("microMenuStyle", "dragonflight") == "dragonflight"
		for _, btn in ipairs(microButtons) do
			local info = btn._info
			local tex = btn._tex
			tex:ClearAllPoints()
			if useDf then
				local c = info and MICRO_DF_UP[info.dfKey]
				if c then
					tex:SetTexture(MICRO_DF_TEX)
					tex:SetTexCoord(c[1], c[2], c[3], c[4])
				end
				tex:SetWidth(dfTexW)
				tex:SetHeight(dfTexH)
				tex:SetPoint("BOTTOM", btn, "BOTTOM", 0, 0)
				if btn._portrait then
					btn._portrait:SetAlpha(0)
				end
			else
				tex:SetTexture(info.file)
				tex:SetTexCoord(0, 1, 0, 1)
				tex:SetAllPoints(btn)
				if btn._portrait then
					btn._portrait:SetAlpha(1)
				end
			end
		end

		local microOn = GetSetting("microMenuAlphaEnabled", false)
		local microAlpha = GetSetting("microMenuAlpha", 0.95) or 0.95
		local a = microOn and microAlpha or 1
		for _, tex in ipairs(microTextures) do
			tex:SetAlpha(a)
		end

		local bagOn = GetSetting("bagAlphaEnabled", false)
		local bagAlpha = GetSetting("bagAlpha", 0.95) or 0.95
		local bagA = bagOn and bagAlpha or 1
		for _, btn in ipairs(bagButtons) do
			btn:SetAlpha(bagA)
			if btn._icon then
				if style and style.enabled then
					style:FitMatte(btn, btn._icon, style:GetButtonBorderAlpha())
					btn._iconCrop = SarychUI.Frameworks.SetIconCrop(btn._icon, btn._iconCrop, true, btn, style:ButtonCrop(btn))
				else
					if style then style:HideMatte(btn) end
					btn._iconCrop = SarychUI.Frameworks.SetIconCrop(nil, btn._iconCrop, false)
				end
			end
			if btn._rim then
				SetRim(btn._rim, bagSize + 14, true)
			end
		end
	end

	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	TrackTransparencyInstance(host)
	Layout()
	return host
end

--------------------------------------------------------------------
-- Bars preview: MainMenuExpBar + ReputationWatchBar (3.3.5 FrameXML)
--------------------------------------------------------------------
SarychUI.ActionBarBarsPreview = SarychUI.ActionBarBarsPreview or {}
local BarsPreview = SarychUI.ActionBarBarsPreview
BarsPreview._instances = BarsPreview._instances or {}

local BARS_SCALE = 0.42
local BARS_CANVAS_W, BARS_CANVAS_H = 1024, 90

local function TrackBarsInstance(host)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(BarsPreview, host) else tinsert(BarsPreview._instances, host) end
end

local function RefreshBarsBucket()
	local alive = {}
	for _, inst in ipairs(BarsPreview._instances) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if inst.Refresh then inst:Refresh() end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	BarsPreview._instances = alive
end

function BarsPreview:RefreshAll()
	RefreshBarsBucket()
end

function BarsPreview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	for _, inst in ipairs(BarsPreview._instances) do
		if inst then
			if inst.SetBackdrop then
				inst:SetBackdrop(nil)
			end
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	BarsPreview._instances = {}
end


local function CreateFreeTexturePreview(parent, adapter)
    local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 140)
    local canvas = CreateFrame("Frame", nil, stage, nil, "action_bars.preview:freeTextures")
    canvas:SetPoint("CENTER", stage, "CENTER", 0, 0)
    local bars = {}
    local sample = {value=62, maximum=100, rested=20}
    for i, key in ipairs({"experience", "reputation"}) do
        local bar = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:freeStatus")
        bar:SetPoint("TOP", canvas, "TOP", 0, i == 1 and -30 or -95)
        bar.Background = bar:CreateTexture(nil, "BACKGROUND")
        bar.Background:SetAllPoints(bar)
        if key == "experience" then
            bar.Rested = CreateFrame("StatusBar", nil, bar, nil, "action_bars.preview:freeRested")
            bar.Rested:SetAllPoints(bar)
            bar.Rested:SetFrameLevel(bar:GetFrameLevel() + 1)
            bar.Rested:SetMinMaxValues(0, 100)
            bar.Rested:SetValue(82)
        end
        bar.Bar = CreateFrame("StatusBar", nil, bar, nil, "action_bars.preview:freeFill")
        bar.Bar:SetAllPoints(bar)
        bar.Bar:SetFrameLevel(bar:GetFrameLevel() + 2)
        bar.Bar:SetMinMaxValues(0, 100)
        bar.Bar:SetValue(key == "experience" and 62 or 48)
        bar.Border = bar.Bar:CreateTexture(nil, "OVERLAY")
        bar.Border:SetTexture(CENTRAL_MULTILEVEL_MEDIA .. "xp\\Overlay")
        bar.Border:SetTexCoord(0, 466 / 842, 0, 1)
        bar.Border:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 1)
        bar.Border:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, -1)
        bar.OverlaySlices = {}
        for j = 1, 4 do bar.OverlaySlices[j] = bar.Bar:CreateTexture(nil, "OVERLAY") end
        if key == "experience" then
            -- Draw above the child status bars and their overlay textures.
            local markerLayer = CreateFrame("Frame", nil, bar.Bar, nil, "action_bars.preview:freeRestedMarker")
            markerLayer:SetAllPoints(bar)
            markerLayer:SetFrameLevel(bar.Bar:GetFrameLevel() + 1)
            bar.Mark = markerLayer:CreateTexture(nil, "OVERLAY")
        end
        local label = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("BOTTOM", bar, "TOP", 0, 8)
        label:SetText(Tr(key == "experience" and "ui.experience_bar_166a7881" or "ui.reputation_bar_af35bfcb"))
        bars[key] = bar
    end
    local function Layout()
        local widest = 466
        for key, bar in pairs(bars) do
            bar.Bar:SetStatusBarTexture(CENTRAL_MULTILEVEL_MEDIA .. (key == "experience" and "xp\\Main" or "reputation\\RepGreen.tga"))
            adapter:ApplyStatusBarAppearance(bar, key, sample)
            widest = math.max(widest, bar:GetWidth())
        end
        canvas:SetSize(widest, 130)
        canvas:SetScale(math.min(1, math.max(240, (parent:GetWidth() or 420) - 32) / widest))
    end
    host.Refresh = Layout
    host:SetScript("OnShow", Layout)
    host:HookScript("OnSizeChanged", Layout)
    TrackBarsInstance(host)
    Layout()
    return host
end

function BarsPreview:Create(parent)
	self:ClearStickyHosts()
	local owner = SarychUI.modules and SarychUI.modules.mainmenubar
	if GetSetting("barStyle", "classic") == "free" and owner and owner.FreeStyle then
		return CreateFreeTexturePreview(parent, owner.FreeStyle)
	end

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, ceil(BARS_CANVAS_H * BARS_SCALE) + 16)

	local canvas = CreateFrame("Frame", nil, stage, nil, "action_bars.preview:14")
	canvas:SetSize(BARS_CANVAS_W, BARS_CANVAS_H)
	canvas:SetScale(BARS_SCALE)
	canvas:SetPoint("CENTER", stage, "CENTER", 0, 0)

	-- MainMenuBar art strip (context under the bars).
	local art = CreateFrame("Frame", nil, canvas, nil, "action_bars.preview:15")
	art:SetSize(1024, 43)
	art:SetPoint("BOTTOM", canvas, "BOTTOM", 0, 0)
	local artSlices = {
		{ x = -384, top = 0.83203125, bottom = 1.0 },
		{ x = -128, top = 0.58203125, bottom = 0.75 },
		{ x = 128, top = 0.33203125, bottom = 0.5 },
		{ x = 384, top = 0.08203125, bottom = 0.25 },
	}
	local classicArt = {}
	for _, slice in ipairs(artSlices) do
		classicArt[#classicArt + 1] = MakeTex(
			art, "ARTWORK",
			"Interface\\MainMenuBar\\UI-MainMenuBar-Dwarf",
			256, 43,
			"BOTTOM", art, "BOTTOM", slice.x, 0,
			0, 1, slice.top, slice.bottom
		)
	end
	local bfaBarsArt = CreateFrame("Frame", nil, art, nil, "action_bars.preview:16")
	bfaBarsArt:SetSize(806, 43)
	bfaBarsArt:SetPoint("BOTTOM", art, "BOTTOM", 0, 0)
	MakeTex(bfaBarsArt, "ARTWORK", BFA_MEDIA .. "main_bar_left.blp", 256, 256,
		"BOTTOM", bfaBarsArt, "BOTTOM", -275, 0)
	MakeTex(bfaBarsArt, "ARTWORK", BFA_MEDIA .. "main_bar_center.blp", 256, 256,
		"BOTTOM", bfaBarsArt, "BOTTOM", -19, 0)
	MakeTex(bfaBarsArt, "ARTWORK", BFA_MEDIA .. "main_bar_right.blp", 256, 256,
		"BOTTOM", bfaBarsArt, "BOTTOM", 237, 0)
	MakeTex(bfaBarsArt, "ARTWORK", BFA_MEDIA .. "main_bar_endcap.blp", 256, 256,
		"BOTTOMRIGHT", bfaBarsArt, "BOTTOMRIGHT", 2, 0)
	local dragonXp = MakeCentralStatus(canvas, 7, "xp\\Main.tga")
	local dragonRep = MakeCentralStatus(canvas, 23, "reputation\\RepGreen.tga")

	local xpBar, repBar, RefreshNativeBars = MakeNativeStatusBars(canvas, art, true)

	local emptyNotice = stage:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	emptyNotice:SetPoint("CENTER", stage, "CENTER", 0, 0)
	emptyNotice:SetText(Tr(SarychUI:T("ui.options_f848a83ffe")))
	emptyNotice:SetTextColor(0.7, 0.7, 0.7)
	emptyNotice:Hide()

	local function Layout()
		local isBFA = GetSetting("barStyle", "classic") == "bfa"
		local isDragon = GetSetting("barStyle", "classic") == "dragon"
		local hideRep = GetSetting("hideReputationBar", false)
		local hideXp = GetSetting("hideExperienceBar", false)

		for _, tex in ipairs(classicArt) do
			SetShown(tex, not isBFA and not isDragon)
		end
		SetShown(bfaBarsArt, isBFA and not isDragon)
		RefreshNativeBars()

		SetShown(repBar, not isDragon and not hideRep)
		SetShown(xpBar, not isDragon and not hideXp)
		dragonRep:ClearAllPoints()
		dragonRep:SetPoint("BOTTOM", canvas, "BOTTOM", 1, hideXp and 7 or 23)
		SetShown(dragonRep, isDragon and not hideRep)
		SetShown(dragonXp, isDragon and not hideXp)

		local allHidden = hideRep and hideXp
		SetShown(emptyNotice, allHidden)
		SetShown(canvas, not allHidden)
	end

	host.Refresh = Layout
	host:SetScript("OnShow", Layout)
	TrackBarsInstance(host)
	Layout()
	return host
end
