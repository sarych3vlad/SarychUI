-- SarychUI Options Theme - Details Cooltip-style textured chrome.
local SUI = SarychUI
SUI.OptionsTheme = SUI.OptionsTheme or {}
local T = SUI.OptionsTheme

local FLAT = "Interface\\Buttons\\WHITE8X8"
-- Same texture as options Cooltip / Details Cooltip Preset(2).
local COOLTIP_BG = "Interface\\AddOns\\SarychUI\\media\\cooltip\\background"

T.textures = {
	flat = FLAT,
	cooltipBg = COOLTIP_BG,
}

-- Colors tint the cooltip background texture (SetBackdropColor multiply).
-- Base gray matches Cooltip Preset(2): {0.37, 0.37, 0.37, 0.95}.
-- Alpha < 1 keeps the cooltip grain while letting the game world show through.
T.colors = {
    tooltipBg = {0.37, 0.37, 0.37, 0.95},
    tooltipText = {1, 0.647, 0, 1},
	rootBg     = { 0.37, 0.37, 0.37, 0.68 },
	-- Extra dialogs (import/export/remap/etc): denser than main options shell.
	dialogBg   = { 0.37, 0.37, 0.37, 0.94 },
	headerBg   = { 0.28, 0.28, 0.28, 1 },
	footerBg   = { 0.28, 0.28, 0.28, 0.55 },
	navBg      = { 0.30, 0.30, 0.30, 0.65 },
	navHover   = { 0.42, 0.42, 0.42, 0.82 },
	navActive  = { 0.48, 0.42, 0.28, 0.85 },
	contentBg  = { 0.34, 0.34, 0.34, 0.60 },
	panelBg    = { 0.32, 0.32, 0.32, 0.55 },
	-- Floating select lists / nested dialog panels.
	dropdownBg = { 0.26, 0.26, 0.26, 0.96 },
	tabBg      = { 0.30, 0.30, 0.30, 0.70 },
	tabActive  = { 0.46, 0.40, 0.26, 0.80 },
	border     = { 0.20, 0.20, 0.20, 1 },
	borderSoft = { 0.20, 0.20, 0.20, 1 },
	text       = { 0.92, 0.92, 0.92, 1 },
	textDim    = { 0.65, 0.65, 0.68, 1 },
	footerCredit = { 0.42, 0.42, 0.45, 0.50 },
	title      = { 0.95, 0.82, 0.20, 1 },
	accentTitle = { 0.95, 0.82, 0.20, 1 },
	accent     = { 0.95, 0.78, 0.15, 1 },
	footerGlow = { 0, 0, 0, 0.60 },
	buttonBg   = { 0.28, 0.28, 0.28, 0.92 },
	buttonHover= { 0.42, 0.42, 0.42, 0.96 },
	inputBg    = { 0.22, 0.22, 0.22, 0.94 },
	disabled   = { 0.45, 0.45, 0.45, 1 },
	scrollTrack= { 0.24, 0.24, 0.24, 0.65 },
	scrollThumb= { 0.42, 0.42, 0.42, 0.80 },
	scrollThumbHover = { 0.52, 0.48, 0.32, 0.90 },
}

-- Compact rows with enough height for the full left navigation list.
T.sizes = {
    buttonHeight = 24, buttonWidth = 120,
    tooltipPadding = 8, tooltipLineHeight = 16,
	windowW = 900,
	windowH = 600,
	navW = 200,
	headerH = SUI.WindowChrome.titleHeight,
	footerH = SUI.WindowChrome.titleHeight,
	tabH = 24,
	pad = 8,
	panelPad = 8,
	-- Shell owns the outer margin; renderer adds only panel interior padding.
    pageInset = 12, tabRowGap = 4, tabContentGap = 4, tabTextPad = 10,
    tabButtonGap = 2, tabExtraGap = 10,
    scrollbarW = 6, scrollbarGap = 3, scrollStep = 28,
	contentPad = 0,
	rowH = 22,
	headerAccentW = 3, headerAccentH = 14, headerAccentGap = 6,
	rowGap = 4,
	controlH = 20,
	moduleSwitchH = 20,
	navItemH = 22,
	navFontSize = 11,
	navHeaderFontSize = 12,
	controlW = 180,
	controlMaxW = 320,
	addonListW = 200,
	fontSize = 12,
}

T.fonts = {
	title = "GameFontNormal",
	normal = "GameFontHighlightSmall",
	small = "GameFontHighlightSmall",
	nav = "GameFontHighlightSmall",
}

-- Cooltip Preset(2) backdrop: tiled background.tga + 1px WHITE8X8 edge.
local COOLTIP_BD = {
	bgFile = COOLTIP_BG,
	edgeFile = FLAT,
	tile = true,
	tileSize = 16,
	edgeSize = 1,
	insets = { left = 0, right = 0, top = 0, bottom = 0 },
}

function T:ApplyFlat(frame, bg, border)
	if not frame or not frame.SetBackdrop then
		return
	end
	frame:SetBackdrop(COOLTIP_BD)
	bg = bg or self.colors.rootBg
	border = border or self.colors.border
	frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
	frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

function T:SetTextColor(fs, key)
	local c = self.colors[key or "text"]
	if fs and c and fs.SetTextColor then
		fs:SetTextColor(c[1], c[2], c[3], c[4] or 1)
	end
end

function T:SetSelectionStrip(button, active)
	button._active = active and true or false
	button:SetBackdrop(nil)
	local strip = button._activeStrip
	if not strip then
		strip = button:CreateTexture(nil, "ARTWORK")
		SUI.WindowChrome:ApplyGoldStrip(strip, 6)
		button._activeStrip = strip
	end
	-- End at atlas row 376, before the stray gold line at row 377.
	-- Inset the visible gold edges by 1px at both ends of the button.
	local height = math.max(1, button:GetHeight() - 2)
	strip:ClearAllPoints()
	strip:SetPoint("TOPLEFT", button, "TOPLEFT", 0, height * 3 / 43 - 1)
	strip:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 1 - height * 4 / 43)
	if active then
		strip:Show()
	else
		strip:Hide()
	end
end

function T:StyleTabButton(button, active, isSub)
	self:SetSelectionStrip(button, active)
	if active then
		self:SetTextColor(button.label, "accentTitle")
	else
		self:ApplyFlat(button, isSub and self.colors.panelBg or self.colors.tabBg, self.colors.borderSoft)
		self:SetTextColor(button.label, "textDim")
	end
end

function T:Backdrop()
	return COOLTIP_BD
end
