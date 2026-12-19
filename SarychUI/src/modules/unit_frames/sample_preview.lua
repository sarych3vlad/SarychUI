-- Shared unit-frame samples: native artwork and the current appearance settings.
-- Consumers add only their own overlays (auras, combat indicators, combo points).

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local ipairs = ipairs
local unpack = unpack
local UnitClass = UnitClass
local UnitFactionGroup = UnitFactionGroup
local UnitSelectionColor = UnitSelectionColor

SarychUI = SarychUI or {}

local function Tr(s)
	if type(s) ~= "string" or s == "" then return s end
	if SarychUI.T then return SarychUI:T(s) end
	return s
end

local RAID_CLASS_COLORS = RAID_CLASS_COLORS

local KEY_TO_SLOT = {
	hidePlayerPVP = "playerIcon",
	hideTargetPVP = "targetIcon",
	hideFocusPVP = "focusIcon",
	hidePVPTimer = "timer",
	pvpTimerOnAlt = "timer",
	classIconPortraits = "portrait",
	classIconPortraitsPlayer = "playerPortrait",
	classIconStyle = "style",
	portrait3D = "portrait3D",
	hideFrameLevel = "level",
	hidePlayerRestState = "restState",
	hideLeaderIcon = "leader",
	classIconEnabled = "style",
	classIconMode = "classIcon",
	classIconMaxLevelOnly = "classIcon",
	classIconPlayer = "playerClassIcon",
	classIconX = "classIcon",
	classIconY = "classIcon",
	classIconPlayerX = "playerClassIcon",
	classIconPlayerY = "playerClassIcon",
	classColoredNames = "className",
	classColoredNamesExcludePlayer = "playerClassName",
	nameBackgroundEnabled = "nameBg",
	nameBackgroundMode = "nameBg",
	nameBackgroundColor = "nameBg",
	nameBackgroundExcludePlayer = "playerNameBg",
	classColorHP = "healthClass",
	playerClassColorHP = "playerHealthClass",
}

local PORTRAIT_PLAYER = "Interface\\CharacterFrame\\TemporaryPortrait-Male-Human"
local PORTRAIT_TARGET = "Interface\\CharacterFrame\\TemporaryPortrait-Female-BloodElf"
local CLASS_CIRCLES = "Interface\\TargetingFrame\\UI-Classes-Circles"
local MINIMAP_RING = "Interface\\Minimap\\MiniMap-TrackingBorder"
-- Blizzard TargetFrameNameBackground uses this file, then tints it with UnitSelectionColor.
-- Friendly player selection color is pure blue (0, 0, 1).
local NAME_BG = "Interface\\TargetingFrame\\UI-TargetingFrame-LevelBackground"
local NAME_BG_CLASS = "Interface\\TargetingFrame\\UI-StatusBar"
local BORDER_NORMAL = "Interface\\TargetingFrame\\UI-TargetingFrame"
local BORDER_NOLEVEL = "Interface\\AddOns\\SarychUI\\media\\frames\\nolevel\\NoLevel-UI-TargetingFrame"

--------------------------------------------------------------------
SarychUI.UnitFramePreview = SarychUI.UnitFramePreview or {}
local Samples = SarychUI.UnitFramePreview
Samples.SCALE = 0.85
Samples._hosts = setmetatable({}, { __mode = "k" })
local context = {}

-- One layout widget owns one render surface for every consumer. Keep the whole
-- sample (models, masks, artwork and overlays) out of ScrollFrame render targets,
-- while its position, visibility, scale and lifetime still follow that widget.
function Samples:CreateHost(parent, height)
    local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, height)
    local renderParent, ancestor = host, parent
    local scrolls = {}
    while ancestor do
        if ancestor:GetObjectType() == "ScrollFrame" then
            scrolls[#scrolls + 1] = ancestor
            renderParent = ancestor:GetParent()
        end
        ancestor = ancestor:GetParent()
    end
    stage:SetParent(renderParent)
    stage:SetFrameLevel(math.max(host:GetFrameLevel(), renderParent:GetFrameLevel()) + 40)
    stage:ClearAllPoints()
    local pad = host._contentPad or 6
    stage:SetPoint("TOPLEFT", host, "TOPLEFT", pad, -pad)
    stage:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -pad, pad)
    stage._suiSkipRelayout = true
    host._sampleStage = stage
    local function SyncSurface()
        local shown = host:IsVisible()
        -- Detached samples must not paint over the title/footer when a detail
        -- pane scrolls them out of view. Compare screen coordinates, not local
        -- coordinates from differently scaled ancestors.
        local scale = host:GetEffectiveScale()
        local top, bottom = host:GetTop(), host:GetBottom()
        if not top or not bottom then shown = false end
        for _, scroll in ipairs(scrolls) do
            local st, sb = scroll:GetTop(), scroll:GetBottom()
            local ss = scroll:GetEffectiveScale()
            if not st or not sb or (top and (top * scale > st * ss + 1
                or bottom * scale < sb * ss - 1)) then shown = false end
        end
        stage:SetScale(scale / renderParent:GetEffectiveScale())
        local alpha, current = 1, host
        while current and current ~= renderParent do
            alpha = alpha * current:GetAlpha()
            current = current:GetParent()
        end
        stage:SetAlpha(alpha)
        if shown then stage:Show() else stage:Hide() end
    end
    host:HookScript("OnHide", function() stage:Hide() end)
    host:HookScript("OnShow", function()
        SyncSurface()
        if host.Refresh then host:Refresh() end
    end)
    host:HookScript("OnUpdate", SyncSurface)
    host.SyncSurface = SyncSurface
    self._hosts[host] = true
    if SarychUI.OptionsPool then
        SarychUI.OptionsPool:OnRelease(host, function() self._hosts[host] = nil end)
    end
    SyncSurface()
    return host, stage
end

-- Saved settings are shared; transient hover/slider values remain scoped to
-- their editing page through InContext below.
function Samples:RefreshAll()
    for host in pairs(self._hosts) do
        if host:GetParent() and host.Refresh then host:Refresh() end
    end
end

-- Construction and repainting are synchronous; scope hover/live settings to the
-- owning preview so an appearance hover never leaks into combat or aura samples.
local function InContext(options, callback, ...)
    local previous = context
    context = options or {}
    local ok, result = pcall(callback, ...)
    context = previous
    if not ok then error(result, 0) end
    return result
end

local function FrameDB()
	local mods = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return mods and mods.frame or {}
end

local function UnitFrameLayersDB()
    return SarychUI.UnitFrameLayers and SarychUI.UnitFrameLayers:Settings()
end

local function LiveOr(key, fallback)
	local live = context.preview and context.preview._live or {}
	if live[key] ~= nil then
		return live[key]
	end
	local db = FrameDB()
	local v = db[key]
	if v == nil then return fallback end
	return v
end

local function LiveFlag(key, fallback)
	if FrameDB().enabled == false then return false end
	local sections = FrameDB().appearanceSections or {}
	if (key == "hidePlayerPVP" or key == "hideTargetPVP" or key == "hideFocusPVP" or key == "hidePVPTimer") and sections.pvpIcons == false then return false end
	if (key == "classIconEnabled" or key == "portrait3D") and sections.portraits == false then return false end
	local v = LiveOr(key, fallback)
	return v == 1 or v == true
end

-- UnitFrameLayers color settings belong to the shared framework.
local function LiveUFLFlag(key, defaultOn)
	if FrameDB().enabled == false then return false end
	local sections = FrameDB().appearanceSections
	if sections and sections.health == false then return false end
	local live = context.preview and context.preview._live or {}
	if live[key] ~= nil then
		if defaultOn then
			return live[key] ~= false
		end
		return live[key] == true
	end
	local db = UnitFrameLayersDB()
	if not db or db[key] == nil then
		return defaultOn and true or false
	end
	if defaultOn then
		return db[key] ~= false
	end
	return db[key] == true
end

local function IsActive(slotName)
	local key = context.preview and context.preview._activeKey
	if not key then return false end
	return KEY_TO_SLOT[key] == slotName
end

local function ApplyIconHighlight(wrap, active)
	if not wrap or not wrap.tex then return end
	if active then
		wrap.tex:SetVertexColor(1, 0.92, 0.35)
		if wrap._glow then
			wrap._glow:Show()
		end
	else
		wrap.tex:SetVertexColor(1, 1, 1)
		if wrap._glow then
			wrap._glow:Hide()
		end
	end
end

local function ApplyTimerHighlight(wrap, active)
	if not wrap or not wrap.fs then return end
	if active then
		wrap.fs:SetTextColor(1, 0.95, 0.4)
	else
		wrap.fs:SetTextColor(1, 0.82, 0)
	end
end

local function ApplyLevelHighlight(wrap, active)
	if not wrap or not wrap.fs then return end
	if active then
		wrap.fs:SetTextColor(1, 0.95, 0.4)
	else
		wrap.fs:SetTextColor(1.0, 0.82, 0)
	end
end

local function S(n)
	return n * (context.scale or 1)
end

local function FactionTexture()
	local faction = "Alliance"
	if UnitFactionGroup then
		local fg = UnitFactionGroup("player")
		if fg == "Horde" or fg == "Alliance" then
			faction = fg
		end
	end
	return "Interface\\TargetingFrame\\UI-PVP-" .. faction
end

local function MakeLevel(parent, x, y)
	local wrap = CreateFrame("Frame", nil, parent, nil, "unit_frames.sample:1")
	wrap:SetSize(S(32), S(16))
	wrap:SetPoint("CENTER", parent, "CENTER", x, y)
	wrap:SetFrameLevel(parent:GetFrameLevel() + 5)

	local fs = wrap:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	fs:SetPoint("CENTER")
	fs:SetText("80")
	fs:SetTextColor(1.0, 0.82, 0)
	wrap.fs = fs

	local ring = wrap:CreateTexture(nil, "OVERLAY")
	ring:SetSize(S(52), S(52))
	ring:SetTexture(MINIMAP_RING)
	ring:Hide()
	wrap.ring = ring

	local icon = wrap:CreateTexture(nil, "ARTWORK")
	icon:SetSize(S(20), S(20))
	icon:SetPoint("CENTER")
	icon:Hide()
	wrap.icon = icon
	return wrap
end

local function MakePvpIcon(parent, point, x, y)
	local pvpWrap = CreateFrame("Frame", nil, parent, nil, "unit_frames.sample:2")
	pvpWrap:SetSize(S(64), S(64))
	pvpWrap:SetPoint(point, parent, point, x, y)
	pvpWrap:SetFrameLevel(parent:GetFrameLevel() + 8)

	local texPath = FactionTexture()
	local pvpIcon = pvpWrap:CreateTexture(nil, "ARTWORK")
	pvpIcon:SetAllPoints()
	pvpIcon:SetTexture(texPath)
	pvpWrap.tex = pvpIcon

	local pvpGlow = pvpWrap:CreateTexture(nil, "OVERLAY")
	pvpGlow:SetAllPoints(pvpIcon)
	pvpGlow:SetTexture(texPath)
	pvpGlow:SetBlendMode("ADD")
	pvpGlow:SetVertexColor(1, 0.85, 0.2)
	pvpGlow:SetAlpha(0.55)
	pvpGlow:Hide()
	pvpWrap._glow = pvpGlow
	return pvpWrap
end

local SPEC_TRIM = 0.08
-- Same icon / ring size as the class icon beside the level badge.
local BADGE_SIZE = 20
local MODEL_BACK = "Interface\\AddOns\\SarychUI\\media\\portraits\\adapt_back"
local MODEL_MASK = "Interface\\AddOns\\SarychUI\\media\\portraits\\adapt_mask"

-- Spec icon of a preview unit: the real one for the player, a fixed sample for the target.
local function PreviewSpecIcon(classToken, spec)
	local specs = SarychUI.FrameSpecs
	if not specs or not classToken then return nil end
	return specs:GetIcon(classToken, spec)
end

-- Square icon -> round (same call the live frames use).
local function SetRoundIcon(tex, path)
	if type(SetPortraitToTexture) == "function" then
		SetPortraitToTexture(tex, path)
		tex:SetTexCoord(0, 1, 0, 1)
	else
		tex:SetTexture(path)
		tex:SetTexCoord(SPEC_TRIM, 1 - SPEC_TRIM, SPEC_TRIM, 1 - SPEC_TRIM)
	end
end

local function SetClassCircle(tex, classToken)
	local coords = classToken and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classToken]
	tex:SetTexture(CLASS_CIRCLES)
	if coords then
		tex:SetTexCoord(unpack(coords))
	else
		tex:SetTexCoord(0, 1, 0, 1)
	end
end

-- Corner spec badge of the "badge" style (parented to the preview frame, above its border art).
local function PaintBadge(f, point, specIcon, highlight)
	local badge = f._badge
	if not badge then
		badge = CreateFrame("Frame", nil, f, nil, "unit_frames.sample:3")
		badge:SetSize(S(BADGE_SIZE), S(BADGE_SIZE))
		badge:SetFrameLevel(f:GetFrameLevel() + 6)
		badge.icon = badge:CreateTexture(nil, "ARTWORK")
		badge.icon:SetAllPoints()
		local k = S(BADGE_SIZE) / S(20)
		badge.ring = badge:CreateTexture(nil, "OVERLAY")
		badge.ring:SetTexture(MINIMAP_RING)
		badge.ring:SetSize(S(52) * k, S(52) * k)
		badge.ring:SetPoint("TOPLEFT", badge.icon, "CENTER", -S(15) * k, S(16) * k)
		f._badge = badge
	end
	if not specIcon then
		badge:Hide()
		return
	end
	badge:ClearAllPoints()
	badge:SetPoint(point, f.portrait, point, 0, 0)
	SetRoundIcon(badge.icon, specIcon)
	if highlight then
		badge.icon:SetVertexColor(1, 0.92, 0.35)
		badge.ring:SetVertexColor(1, 0.92, 0.35)
	else
		badge.icon:SetVertexColor(1, 1, 1)
		local L = SarychUI_InterfaceStyle
		if L and L.IsSettingOn and L.IsSettingOn() and L.GetColor then
			local r, g, b, a = L.GetColor()
			badge.ring:SetVertexColor(r, g, b, a or 1)
		else
			badge.ring:SetVertexColor(1, 1, 1)
		end
	end
	badge:Show()
end

-- 3D portrait of the "model" style: dark back (the portrait texture itself), PlayerModel above it,
-- ring mask above the model, all under the preview border.
local function PaintModel(f, unit, show)
	local model = f._model
	if not show then
		if model then
			model:Hide()
			f._modelMask:Hide()
		end
		return
	end
	if not model then
		local size = f.portrait:GetWidth()
		model = CreateFrame("PlayerModel", nil, f, nil, "unit_frames.sample:4")
		model:EnableMouse(false)
		model:SetFrameLevel(f:GetFrameLevel() + 1)
		model:SetSize(size * 0.75, size * 0.75)
		model:SetPoint("CENTER", f.portrait, "CENTER", 0, -S(2))
		model:SetScript("OnShow", function(self) self:SetCamera(0) end)
		local maskHost = CreateFrame("Frame", nil, f, nil, "unit_frames.sample:5")
		maskHost:EnableMouse(false)
		maskHost:SetFrameLevel(f:GetFrameLevel() + 2)
		maskHost:SetSize(size, size)
		maskHost:SetPoint("CENTER", f.portrait, "CENTER", 0, 0)
		local mask = maskHost:CreateTexture(nil, "ARTWORK")
		mask:SetSize(size - 2.5, size)
		mask:SetPoint("CENTER", maskHost, "CENTER", -0.5, -1.5)
		mask:SetTexture(MODEL_MASK)
		mask:SetVertexColor(0, 0, 0, 1)
		f._model = model
		f._modelMask = maskHost
	end
	model:Show()
	f._modelMask:Show()
	if model._unit ~= unit then
		model._unit = unit
		model:SetUnit(unit)
	end
	model:SetCamera(0)
end

local function ApplyPortrait(tex, useClass, classToken, highlight, style, specIcon)
	if not tex then return end
	if useClass and style == "model" then
		tex:SetTexture(MODEL_BACK)
		tex:SetTexCoord(0, 1, 0, 1)
		if highlight then
			tex:SetVertexColor(1, 0.92, 0.35)
		else
			tex:SetVertexColor(0.1, 0.1, 0.1)
		end
		return
	end
	if useClass then
		if style == "spec" and specIcon then
			SetRoundIcon(tex, specIcon)
		else
			SetClassCircle(tex, classToken)
		end
	else
		tex:SetTexture(tex._defaultPortrait)
		tex:SetTexCoord(0, 1, 0, 1)
	end
	if highlight then
		tex:SetVertexColor(1, 0.92, 0.35)
	else
		tex:SetVertexColor(1, 1, 1)
	end
end

local function ApplyBorder(border, hideLevel, flipped)
	if not border then return end
	border:SetTexture(hideLevel and BORDER_NOLEVEL or BORDER_NORMAL)
	if flipped then
		border:SetTexCoord(1.0, 0.09375, 0, 0.78125)
	else
		border:SetTexCoord(0.09375, 1.0, 0, 0.78125)
	end
end

local function ClassRGB(classToken)
	local c = RAID_CLASS_COLORS and classToken and RAID_CLASS_COLORS[classToken]
	if c then return c.r, c.g, c.b end
	return nil
end

local function PaintPreviewHealth(bar, classToken, isPlayer)
	if not bar then return end
	local classHP = LiveUFLFlag("classColorHP", true)
	local playerClassHP = LiveUFLFlag("playerClassColorHP", false)
	local active = (isPlayer and IsActive("playerHealthClass")) or ((not isPlayer) and IsActive("healthClass"))
	local useClass = classHP and ((not isPlayer) or playerClassHP)
	if active then
		bar:SetStatusBarColor(1, 0.92, 0.35)
		return
	end
	if useClass then
		local r, g, b = ClassRGB(classToken)
		if r then
			bar:SetStatusBarColor(r, g, b)
			return
		end
	end
	bar:SetStatusBarColor(0, 1, 0)
end

local function PaintPreviewName(fs, classToken, isPlayer)
	if not fs then return end
	local skipPlayer = LiveFlag("classColoredNamesExcludePlayer", false)
	if isPlayer and skipPlayer then
		if IsActive("playerClassName") then
			fs:SetTextColor(1, 0.92, 0.35)
		else
			fs:SetTextColor(1.0, 0.82, 0)
		end
		return
	end
	if IsActive("className") then
		fs:SetTextColor(1, 0.92, 0.35)
		return
	end
	if LiveFlag("classColoredNames", false) then
		local r, g, b = ClassRGB(classToken)
		if r then
			fs:SetTextColor(r, g, b)
			return
		end
	end
	fs:SetTextColor(1.0, 0.82, 0)
end

local function PaintPreviewNameBg(tex, classToken, isPlayer)
	if not tex then return end
	local enabled = LiveFlag("nameBackgroundEnabled", false)
	local mode = LiveOr("nameBackgroundMode", "custom")
	local skipPlayer = LiveFlag("nameBackgroundExcludePlayer", false)
	local active = IsActive("nameBg")
	local activePlayer = IsActive("playerNameBg")

	if isPlayer and skipPlayer then
		if activePlayer then
			tex:Show()
			tex:SetTexture(NAME_BG_CLASS)
			tex:SetVertexColor(1, 0.92, 0.35)
		else
			tex:Hide()
		end
		return
	end

	if not enabled then
		if isPlayer then
			tex:Hide()
			return
		end
		tex:Show()
		tex:SetTexture(NAME_BG)
		if active then
			tex:SetVertexColor(1, 0.92, 0.35)
		else
			tex:SetVertexColor(tex._nameBgR or 0, tex._nameBgG or 0, tex._nameBgB or 1)
		end
		return
	end

	if mode == "class" then
		tex:Show()
		tex:SetTexture(NAME_BG_CLASS)
		local c = RAID_CLASS_COLORS and classToken and RAID_CLASS_COLORS[classToken]
		local r, g, b = 0.5, 0.5, 0.5
		if c then
			r, g, b = c.r, c.g, c.b
		end
		if active then
			tex:SetVertexColor(1, 0.92, 0.35)
		else
			tex:SetVertexColor(r, g, b, 1)
		end
		return
	end

	if isPlayer then
		tex:Hide()
		return
	end
	tex:Show()
	tex:SetTexture(NAME_BG)
	local col = LiveOr("nameBackgroundColor", { 0, 0, 0, 0 })
	local r, g, b, a = 0, 0, 0, 0
	if type(col) == "table" then
		if col[1] ~= nil then r = col[1] end
		if col[2] ~= nil then g = col[2] end
		if col[3] ~= nil then b = col[3] end
		if col[4] ~= nil then a = col[4] end
	end
	if active then
		tex:SetVertexColor(1, 0.92, 0.35, math.max(a, 0.45))
	else
		tex:SetVertexColor(r, g, b, a)
	end
end

local function MakeLeaderIcon(parent, point, x, y)
	local icon = parent:CreateTexture(nil, "OVERLAY")
	icon:SetSize(S(16), S(16))
	icon:SetPoint(point, x, y)
	icon:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
	return icon
end

local function StylePreviewBorder(border)
	local style = SarychUI_InterfaceStyle
	if style and style.SetClassicBorder then style:SetClassicBorder(border, true) end
end

local function MakePlayer(parent)
	local f = CreateFrame("Frame", nil, parent, nil, "unit_frames.sample:6")
	f:SetSize(S(232), S(100))

	local bg = f:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(S(119), S(41))
	bg:SetPoint("TOPLEFT", S(106), -S(22))
	bg:SetTexture("Interface\\Buttons\\WHITE8X8")
	bg:SetVertexColor(0, 0, 0, 0.5)

	-- RougeUI ClassBG overlay: TOPLEFT PlayerFrameBackground / BOTTOMRIGHT 0,22 (119x19 name strip).
	local nameBg = f:CreateTexture(nil, "BORDER")
	nameBg:SetSize(S(119), S(19))
	nameBg:SetPoint("TOPLEFT", S(106), -S(22))
	nameBg:SetTexture(NAME_BG_CLASS)
	nameBg:Hide()
	f.nameBg = nameBg

	local portrait = f:CreateTexture(nil, "ARTWORK")
	portrait:SetSize(S(64), S(64))
	portrait:SetPoint("TOPLEFT", S(42), -S(12))
	portrait:SetTexture(PORTRAIT_PLAYER)
	portrait._defaultPortrait = PORTRAIT_PLAYER
	f.portrait = portrait

	local nameFs = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nameFs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", S(10), "")
    nameFs:SetShadowColor(0, 0, 0, 1)
    nameFs:SetShadowOffset(S(1), -S(1))
	nameFs:SetSize(S(100), S(10))
	nameFs:SetPoint("CENTER", S(50), S(19))
	nameFs:SetText(Tr(SarychUI:T("ui.player_f54f58cf")))
	nameFs:SetJustifyH("CENTER")
	nameFs:SetTextColor(1.0, 0.82, 0)
	f.name = nameFs

	local health = CreateFrame("StatusBar", nil, f, nil, "unit_frames.sample:7")
	health:SetSize(S(119), S(12))
	health:SetPoint("TOPLEFT", S(106), -S(41))
	health:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	health:SetMinMaxValues(0, 1)
	health:SetValue(0.78)
	health:SetStatusBarColor(0, 1, 0)
	health:SetFrameLevel(f:GetFrameLevel() + 1)
	f.health = health

	local mana = CreateFrame("StatusBar", nil, f, nil, "unit_frames.sample:8")
	f.mana = mana
	mana:SetSize(S(119), S(12))
	mana:SetPoint("TOPLEFT", S(106), -S(52))
	mana:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	mana:SetMinMaxValues(0, 1)
	mana:SetValue(0.55)
	mana:SetStatusBarColor(0, 0, 1)
	mana:SetFrameLevel(f:GetFrameLevel() + 1)

	local borderFrame = CreateFrame("Frame", nil, f, nil, "unit_frames.sample:9")
	borderFrame:SetAllPoints()
	borderFrame:SetFrameLevel(f:GetFrameLevel() + 3)
	local border = borderFrame:CreateTexture(nil, "BACKGROUND")
	border:SetAllPoints()
	border:SetTexture(BORDER_NORMAL)
	border:SetTexCoord(1.0, 0.09375, 0, 0.78125)
	f.border = border
	StylePreviewBorder(border)

	-- Resting-state artwork from PlayerFrame.xml.  The combat artwork uses
	-- separate textures and is intentionally not part of this preview group.
	local restState = CreateFrame("Frame", nil, f, nil, "unit_frames.sample:10")
	restState:SetAllPoints()
	restState:SetFrameLevel(borderFrame:GetFrameLevel())

	-- PlayerFrame.xml places the border (BACKGROUND) and status (ARTWORK)
	-- on the same frame. Scale every native dimension exactly once, like the portrait.
	local status = borderFrame:CreateTexture(nil, "ARTWORK")
	status:SetSize(S(190), S(66))
	status:SetPoint("TOPLEFT", borderFrame, "TOPLEFT", S(35), -S(8))
	status:SetTexture("Interface\\CharacterFrame\\UI-Player-Status")
	status:SetTexCoord(0, 0.74609375, 0, 0.53125)
	status:SetBlendMode("ADD")

	local restIcon = restState:CreateTexture(nil, "OVERLAY")
	restIcon:SetSize(S(31), S(33))
	restIcon:SetPoint("TOPLEFT", S(37), -S(49))
	restIcon:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
	restIcon:SetTexCoord(0, 0.5, 0, 0.421875)

	local restGlow = restState:CreateTexture(nil, "OVERLAY")
	restGlow:SetSize(S(32), S(32))
	restGlow:SetPoint("TOPLEFT", S(37), -S(49))
	restGlow:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
	restGlow:SetTexCoord(0, 0.5, 0.5, 1)
	restGlow:SetBlendMode("ADD")

	restState.status = status
	restState.icon = restIcon
	restState.glow = restGlow
	f.restState = restState

	-- PlayerFrame.xml: PlayerLeaderIcon 16x16 TOPLEFT 40,-12
	f.leaderIcon = MakeLeaderIcon(borderFrame, "TOPLEFT", S(40), -S(12))

	-- PlayerFrame.xml: PlayerLevelText CENTER -63, -16
	f.levelWrap = MakeLevel(f, S(-63), S(-16))

	-- Blizzard PlayerPVPIcon: TOPLEFT 18,-20, 64x64
	f.pvpIcon = MakePvpIcon(f, "TOPLEFT", S(18), -S(20))

	-- Blizzard PlayerPVPTimerText: CENTER of TOPLEFT at 38,-8
	local timerWrap = CreateFrame("Frame", nil, f, nil, "unit_frames.sample:11")
	timerWrap:SetSize(S(48), S(16))
	timerWrap:SetPoint("CENTER", f, "TOPLEFT", S(38), -S(8))
	timerWrap:SetFrameLevel(f:GetFrameLevel() + 9)

	local timerFs = timerWrap:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	timerFs:SetPoint("CENTER")
	timerFs:SetText("4:59")
	timerFs:SetTextColor(1, 0.82, 0)
	timerWrap.fs = timerFs
	f.pvpTimer = timerWrap

	return f
end

local function MakeTarget(parent)
	local f = CreateFrame("Frame", nil, parent, nil, "unit_frames.sample:12")
	f:SetSize(S(232), S(100))

	-- TargetFrame.xml BACKGROUND: TargetFrameBackground 119x41 TOPRIGHT -106,-22, Color 0,0,0,0.5 (no file)
	local bg = f:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(S(119), S(41))
	bg:SetPoint("TOPRIGHT", -S(106), -S(22))
	bg:SetTexture("Interface\\Buttons\\WHITE8X8")
	bg:SetVertexColor(0, 0, 0, 0.5)

	-- TargetFrame.xml BORDER: TargetFrameNameBackground
	-- file=Interface\TargetingFrame\UI-TargetingFrame-LevelBackground
	-- 119x19 TOPRIGHT -106,-22; vertex color from TargetFrame_CheckFaction -> UnitSelectionColor
	local nameBg = f:CreateTexture(nil, "BORDER")
	nameBg:SetSize(S(119), S(19))
	nameBg:SetPoint("TOPRIGHT", -S(106), -S(22))
	nameBg:SetTexture(NAME_BG)
	local nr, ng, nb = 0, 0, 1
	if UnitSelectionColor then
		nr, ng, nb = UnitSelectionColor("player")
	end
	nameBg:SetVertexColor(nr or 0, ng or 0, nb or 1)
	f.nameBg = nameBg
	nameBg._nameBgR, nameBg._nameBgG, nameBg._nameBgB = nr or 0, ng or 0, nb or 1

	-- TargetFrame.xml BORDER: TargetPortrait 64x64 TOPRIGHT -42,-12
	local portrait = f:CreateTexture(nil, "BORDER")
	portrait:SetSize(S(64), S(64))
	portrait:SetPoint("TOPRIGHT", -S(42), -S(12))
	portrait:SetTexture(PORTRAIT_TARGET)
	portrait._defaultPortrait = PORTRAIT_TARGET
	f.portrait = portrait

	-- TargetFrame.xml: TargetName GameFontNormalSmall 100x10 CENTER -50,19
	local nameFs = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nameFs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", S(10), "")
    nameFs:SetShadowColor(0, 0, 0, 1)
    nameFs:SetShadowOffset(S(1), -S(1))
	nameFs:SetSize(S(100), S(10))
	nameFs:SetPoint("CENTER", -S(50), S(19))
	nameFs:SetText(Tr(SarychUI:T("ui.target_1d6ae787")))
	nameFs:SetJustifyH("CENTER")
	nameFs:SetTextColor(1.0, 0.82, 0)
	f.name = nameFs

	-- TargetFrameHealthBar 119x12 TOPRIGHT -106,-41
	local health = CreateFrame("StatusBar", nil, f, nil, "unit_frames.sample:13")
	health:SetSize(S(119), S(12))
	health:SetPoint("TOPRIGHT", -S(106), -S(41))
	health:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	health:SetMinMaxValues(0, 1)
	health:SetValue(0.7)
	health:SetStatusBarColor(0, 1, 0)
	health:SetFrameLevel(f:GetFrameLevel() + 1)
	f.health = health

	-- TargetFrameManaBar 119x12 TOPRIGHT -106,-52 BarColor 0,0,1
	local mana = CreateFrame("StatusBar", nil, f, nil, "unit_frames.sample:14")
	f.mana = mana
	mana:SetSize(S(119), S(12))
	mana:SetPoint("TOPRIGHT", -S(106), -S(52))
	mana:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	mana:SetMinMaxValues(0, 1)
	mana:SetValue(0.5)
	mana:SetStatusBarColor(0, 0, 1)
	mana:SetFrameLevel(f:GetFrameLevel() + 1)

	-- TargetFrameTexture UI-TargetingFrame texcoords 0.09375, 1.0, 0, 0.78125
	local borderFrame = CreateFrame("Frame", nil, f, nil, "unit_frames.sample:15")
	borderFrame:SetAllPoints()
	borderFrame:SetFrameLevel(f:GetFrameLevel() + 3)
	local border = borderFrame:CreateTexture(nil, "ARTWORK")
	border:SetAllPoints()
	border:SetTexture(BORDER_NORMAL)
	border:SetTexCoord(0.09375, 1.0, 0, 0.78125)
	f.border = border
	StylePreviewBorder(border)

	-- TargetFrame.xml: LeaderIcon 16x16 TOPRIGHT -44,-10
	f.leaderIcon = MakeLeaderIcon(borderFrame, "TOPRIGHT", -S(44), -S(10))

	-- TargetLevelText CENTER 63,-16
	f.levelWrap = MakeLevel(f, S(63), S(-16))

	-- TargetPVPIcon 64x64 TOPRIGHT 3,-20
	f.pvpIcon = MakePvpIcon(f, "TOPRIGHT", S(3), -S(20))

	return f
end

local function MakeToTPreview(parent)
	local f = CreateFrame("Frame", nil, parent, nil, "unit_frames.sample.tot:9")
	f:SetSize(93, 45)

	local portrait = f:CreateTexture(nil, "BACKGROUND")
	portrait:SetSize(35, 35)
	portrait:SetPoint("TOPLEFT", 6, -5)
	portrait:SetTexture(PORTRAIT_TARGET)
	f.portrait = portrait
	portrait._defaultPortrait = PORTRAIT_TARGET

	local nameFs = f:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	nameFs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 10, "")
	nameFs:SetSize(100, 10)
	nameFs:SetJustifyH("LEFT")
	nameFs:SetShadowColor(0, 0, 0, 1)
	nameFs:SetShadowOffset(1, -1)
	nameFs:SetPoint("BOTTOMLEFT", 42, 2)
	nameFs:SetText(Tr("ui.options_aceb0a24a3"))
	nameFs:SetTextColor(1, 0.82, 0)
	f.name = nameFs

	local health = CreateFrame("StatusBar", nil, f, nil, "unit_frames.sample.tot:10")
	health:SetSize(46, 7)
	health:SetPoint("TOPRIGHT", -2, -15)
	health:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	health:SetMinMaxValues(0, 1)
	health:SetValue(0.65)
	f.health = health
	health:SetStatusBarColor(0, 1, 0)
	health:SetFrameLevel(f:GetFrameLevel() + 1)

	local mana = CreateFrame("StatusBar", nil, f, nil, "unit_frames.sample.tot:11")
	mana:SetSize(46, 7)
	mana:SetPoint("TOPRIGHT", -2, -23)
	mana:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	mana:SetMinMaxValues(0, 1)
	mana:SetValue(0.4)
	mana:SetStatusBarColor(0, 0, 1)
	mana:SetFrameLevel(f:GetFrameLevel() + 1)

	local borderFrame = CreateFrame("Frame", nil, f, nil, "unit_frames.sample.tot:12")
	borderFrame:SetAllPoints()
	borderFrame:SetFrameLevel(f:GetFrameLevel() + 3)
	local border = borderFrame:CreateTexture(nil, "ARTWORK")
	border:SetSize(93, 45)
	border:SetPoint("TOPLEFT", 0, 0)
	border:SetTexture("Interface\\TargetingFrame\\UI-TargetofTargetFrame")
	border:SetTexCoord(0.015625, 0.7265625, 0, 0.703125)
	f.border = border
	StylePreviewBorder(border)

	return f
end


local function RefreshSample(f)
    local opts = context
    local isPlayer = f._unit == "player"
    local _, playerClass = UnitClass("player")
    local class = opts.classToken or (isPlayer and playerClass or "PALADIN")
    PaintPreviewName(f.name, class, isPlayer)
    PaintPreviewHealth(f.health, class, isPlayer)
    if opts.resourcePreview and SarychUI.UnitFrameLayers and SarychUI.UnitFrameLayers.RefreshPowerPreview then
        local ufl = SarychUI.UnitFrameLayers
        local settings = ufl:Settings() or {}
        ufl:RefreshPowerPreview(f, ufl:AreUnitFrameEffectsEnabled(), settings.resourceEffects ~= false,
            settings.resourceGainPrediction ~= false, opts.scale)
    end
    if f._unit == "targettarget" or f._unit == "focustarget" then
        local useModel = LiveFlag("portrait3D", false)
        ApplyPortrait(f.portrait, useModel, class, false, "model")
        local unit = f._unit
        if not (UnitExists and UnitExists(unit) and UnitIsVisible and UnitIsVisible(unit)) then unit = "player" end
        PaintModel(f, unit, useModel)
        return
    end
    PaintPreviewNameBg(f.nameBg, class, isPlayer)
    local hideLevel = LiveFlag("hideFrameLevel", false)
    local enabled = LiveFlag("classIconEnabled", false)
    local iconStyle = LiveOr("classIconStyle", "class")
    if enabled and iconStyle == "replace" then hideLevel = false end
    local portraitStyle = iconStyle == "class" or iconStyle == "spec" or iconStyle == "badge"
    local levelStyle = iconStyle == "separate" or iconStyle == "replace"
    if not portraitStyle and not levelStyle then iconStyle, portraitStyle = "class", true end
    local styleActive = IsActive("style")
    local useIcon = enabled and portraitStyle and (not isPlayer or LiveFlag("classIconPortraitsPlayer", true))
    local useModel = LiveFlag("portrait3D", false) and not useIcon
    local spec = opts.spec or (isPlayer and SarychUI.FrameSpecs and SarychUI.FrameSpecs:Get("player")) or (isPlayer and 1 or 2)
    local specIcon = PreviewSpecIcon(class, spec)
    local highlight = IsActive("portrait") or (styleActive and useIcon) or (isPlayer and IsActive("playerPortrait"))
    if useModel then ApplyPortrait(f.portrait, true, class, IsActive("portrait3D"), "model")
    else ApplyPortrait(f.portrait, useIcon, class, highlight, iconStyle, specIcon) end
    PaintBadge(f, isPlayer and "BOTTOMRIGHT" or "BOTTOMLEFT", useIcon and iconStyle == "badge" and specIcon or nil, highlight)
    local modelUnit = f._unit
    if not (UnitExists and UnitExists(modelUnit) and UnitIsVisible and UnitIsVisible(modelUnit)) then modelUnit = "player" end
    PaintModel(f, modelUnit, useModel)
    ApplyBorder(f.border, hideLevel, isPlayer)
    if opts.elite and not LiveFlag("hideEliteBorder", false) then
        f.border:SetTexture((hideLevel and BORDER_NOLEVEL or BORDER_NORMAL) .. "-Elite")
    end
    if f.restState then
        if LiveFlag("hidePlayerRestState", false) then
            f.restState:Hide()
            f.restState.status:Hide()
        else
            f.restState:Show()
            f.restState.status:Show()
            local r,g,b = 1,1,1
            if IsActive("restState") then r,g,b = 1,.92,.35 end
            -- PlayerFrame_UpdateStatus uses this resting tint with additive blending.
            f.restState.status:SetVertexColor(1, .88, .25, 1)
            f.restState.icon:SetVertexColor(r,g,b)
            f.restState.glow:SetVertexColor(r,g,b)
        end
    end
    if LiveFlag("hideLeaderIcon", false) then f.leaderIcon:Hide()
    else
        f.leaderIcon:Show()
        if IsActive("leader") then f.leaderIcon:SetVertexColor(1,.92,.35)
        else f.leaderIcon:SetVertexColor(1,1,1) end
    end
    local classIconOn = enabled and levelStyle
    local classIconSeparate = iconStyle == "separate"
    local classIconX = tonumber(LiveOr("classIconX", -73)) or -73
    local classIconY = tonumber(LiveOr("classIconY", 43)) or 43
    local playerIconX = tonumber(LiveOr("classIconPlayerX", 73)) or 73
    local playerIconY = tonumber(LiveOr("classIconPlayerY", 43)) or 43
	local function PaintClassIcon(wrap, class, active, side, isPlayer)
		local icon = wrap.icon
		local ring = wrap.ring
		if not icon then return end
		if ring then ring:Hide() end
		if not classIconOn or hideLevel then
			icon:Hide()
			return
		end
		local coords = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
		if not coords then
			icon:Hide()
			return
		end
		icon:SetTexture(CLASS_CIRCLES)
		icon:SetTexCoord(unpack(coords))
		icon:ClearAllPoints()
		if classIconSeparate then
			icon:SetPoint("CENTER", wrap, "CENTER", (side or 0) + S(isPlayer and playerIconX or classIconX), S(isPlayer and playerIconY or classIconY))
			wrap.fs:Show()
			if ring then
				ring:ClearAllPoints()
				ring:SetPoint("TOPLEFT", icon, "CENTER", -S(15), S(16))
				ring:Show()
			end
		else
			icon:SetPoint("CENTER", wrap, "CENTER", 0, 0)
			wrap.fs:Hide()
		end
		icon:Show()
		icon:SetAlpha(1)
		if active then
			icon:SetVertexColor(1, 0.92, 0.35)
			if ring and ring:IsShown() then
				ring:SetVertexColor(1, 0.92, 0.35)
			end
		else
			icon:SetVertexColor(1, 1, 1)
			if ring then
				local L = SarychUI_InterfaceStyle
				if classIconSeparate and L and L.IsSettingOn and L.IsSettingOn() and L.GetColor then
					local r, g, b, a = L.GetColor()
					ring:SetVertexColor(r, g, b, a or 1)
				else
					ring:SetVertexColor(1, 1, 1)
				end
			end
		end
	end


    if hideLevel then f.levelWrap:Hide()
    else
        f.levelWrap:Show(); f.levelWrap.fs:Show()
        ApplyLevelHighlight(f.levelWrap, IsActive("level"))
        local levelHighlight = IsActive("classIcon") or (styleActive and classIconOn)
        local classForLevel = class
        if isPlayer and not LiveFlag("classIconPlayer", true) then classForLevel = nil end
        PaintClassIcon(f.levelWrap, classForLevel, (isPlayer and IsActive("playerClassIcon")) or levelHighlight,
            isPlayer and -S(22) or S(22), isPlayer)
        -- Resting artwork occupies the player's level badge. Do not draw
        -- the sample level over it; the next refresh restores it when hidden.
        if isPlayer and f.restState and f.restState:IsShown() then
            f.levelWrap.fs:Hide()
        end
    end
    local pvpKey = isPlayer and "hidePlayerPVP" or (f._unit == "focus" and "hideFocusPVP" or "hideTargetPVP")
    if LiveFlag(pvpKey, true) then f.pvpIcon:Hide()
    else
        f.pvpIcon:Show(); f.pvpIcon:SetAlpha(1)
        ApplyIconHighlight(f.pvpIcon, IsActive(isPlayer and "playerIcon" or (f._unit == "focus" and "focusIcon" or "targetIcon")))
    end
    if f.pvpTimer then
        if LiveFlag("hidePVPTimer", true) then f.pvpTimer:Hide()
        else
            f.pvpTimer:Show(); f.pvpTimer:SetAlpha(1)
            ApplyTimerHighlight(f.pvpTimer, IsActive("timer"))
        end
    end
end

function Samples:Refresh(frame)
    return InContext(frame._appearanceOptions, RefreshSample, frame)
end

function Samples:Create(parent, unit, options)
    options = options or {}
    return InContext(options, function()
        local frame = unit == "player" and MakePlayer(parent)
            or (unit == "targettarget" or unit == "focustarget") and MakeToTPreview(parent) or MakeTarget(parent)
        frame._unit, frame._appearanceOptions = unit, options
        if options.label then frame.name:SetText(Tr(options.label)) end
        if options.portrait then frame.portrait._defaultPortrait = options.portrait end
        if options.health then frame.health:SetValue(options.health) end
        RefreshSample(frame)
        return frame
    end)
end
