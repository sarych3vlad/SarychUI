-- SarychUI «Перезарядка и таймеры» - options previews.
-- Layouts match Blizzard 3.3.5 FrameXML (CastingBarFrame / TargetSpellBar / LFDDungeonReadyDialog)
-- and SarychUI timer offsets from src/modules/tools/module.lua.

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local pairs = pairs
local ipairs = ipairs
local type = type
local tonumber = tonumber
local tostring = tostring
local format = string.format
local floor = math.floor
local min, max = math.min, math.max
local tinsert = table.insert
local pcall = pcall
local next = next

SarychUI = SarychUI or {}

local function Tr(s)
	if type(s) ~= "string" or s == "" then return s end
	if SarychUI.T then return SarychUI:T(s) end
	return s
end

local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"
local DEFAULT_FONT_NAME = "Friz Quadrata TT"
-- Glowing Twilight Scale (54589) for cooldown text preview buttons.
local COOLDOWN_PREVIEW_ITEM_ID = 54589
local COOLDOWN_PREVIEW_ICON = "Interface\\Icons\\INV_Misc_RubySanctum1"

local function ResolveCooldownPreviewIcon()
	if GetItemIcon then
		local path = GetItemIcon(COOLDOWN_PREVIEW_ITEM_ID)
		if path and path ~= "" then return path end
	end
	if GetItemInfo then
		local _, _, _, _, _, _, _, _, _, texture = GetItemInfo(COOLDOWN_PREVIEW_ITEM_ID)
		if texture and texture ~= "" then return texture end
	end
	return COOLDOWN_PREVIEW_ICON
end


local function GetCcDB()
	local modules = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return modules and modules.cc
end

local function GetSetting(key, default)
	local db = GetCcDB()
	if db and db[key] ~= nil then return db[key] end
	return default
end

local function ResolveFontPath(fontNameOrPath)
	if type(fontNameOrPath) == "string" and fontNameOrPath:find("\\") then
		return fontNameOrPath
	end
	if SarychUI and SarychUI.Media and SarychUI.Media.GetFont then
		local path = SarychUI.Media.GetFont(fontNameOrPath or DEFAULT_FONT_NAME)
		if path and path ~= "" then return path end
	end
	local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
	if LSM and fontNameOrPath then
		local path = LSM:Fetch("font", fontNameOrPath, true)
		if path and path ~= "" then return path end
	end
	return FALLBACK_FONT
end


local function SafeSetFont(fs, path, size, flags)
	if not fs then return end
	local ok = pcall(fs.SetFont, fs, path or FALLBACK_FONT, size or 12, flags or "OUTLINE")
	if not ok then
		pcall(fs.SetFont, fs, FALLBACK_FONT, size or 12, flags or "OUTLINE")
	end
end

local function FormatCooldownPreview(seconds)
	local text, color, _, size = SarychUI.CooldownText.Format(seconds, GetCcDB() or {}, nil, "preview")
	return text, color, size
end

local function TrackInstance(bucket, host)
	bucket._instances = bucket._instances or {}
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(bucket, host) else tinsert(bucket._instances, host) end
end

local function IsOptionsSliderDragging()
	return SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging()
end

local function BindAnim(host, onUpdate)
	if SarychUI and SarychUI.BindOptionsPreviewAnim then
		SarychUI.BindOptionsPreviewAnim(host, onUpdate)
	else
		host:SetScript("OnUpdate", onUpdate)
	end
end

local function RefreshBucket(bucket, styleOnly)
	local alive = {}
	for _, inst in ipairs(bucket._instances or {}) do
		if inst and inst.GetParent and inst:GetParent() then
			tinsert(alive, inst)
			if styleOnly and inst.RefreshStyle then
				inst:RefreshStyle()
			elseif inst.Refresh then
				inst:Refresh()
			end
		elseif inst then
			if inst.Hide then inst:Hide() end
			if inst.SetParent then inst:SetParent(nil) end
		end
	end
	bucket._instances = alive
end

local function ClearBucket(bucket)
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(bucket) end
	for _, inst in ipairs(bucket._instances or {}) do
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
	bucket._instances = {}
end

--------------------------------------------------------------------
-- 1) Cooldown text: 3 action buttons (<60s / 1-10m / >10m)
--------------------------------------------------------------------
SarychUI.CooldownTextPreview = SarychUI.CooldownTextPreview or {}
local CdPreview = SarychUI.CooldownTextPreview
CdPreview._instances = CdPreview._instances or {}
CdPreview._live = CdPreview._live or {}

function CdPreview:SetLiveValue(key, value)
	self._live[key] = value
	-- Style only - never restart SetCooldown on drag.
	if SarychUI and SarychUI.ApplyOptionsPreviewLive then
		SarychUI.ApplyOptionsPreviewLive(self, key, value)
	else
		RefreshBucket(self, true)
	end
end

function CdPreview:ClearLiveValue(key)
	if key then
		self._live[key] = nil
	else
		for k in pairs(self._live) do self._live[k] = nil end
	end
end

function CdPreview:RefreshAll()
	RefreshBucket(self, false)
end

function CdPreview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	ClearBucket(self)
end

local function StartPreviewCooldown(btn, remain)
	if not btn or not btn._cooldown then return end
	remain = tonumber(remain) or 0
	if remain <= 0 then
		btn._cooldown:Hide()
		return
	end
	-- Mid-swipe look: duration a bit longer than remain so the circle is partially filled.
	local duration = remain * 1.35
	local start = GetTime() - (duration - remain)
	btn._cooldown:Show()
	btn._cooldown:SetCooldown(start, duration)
	btn._cdEnds = start + duration
end

local function MakeActionButton(parent)
	local btn = CreateFrame("Frame", nil, parent, nil, "cc.previews:1")
	btn:SetSize(44, 44)
	btn:EnableMouse(false)

	local slot = btn:CreateTexture(nil, "BACKGROUND")
	slot:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	slot:SetSize(64, 64)
	slot:SetPoint("CENTER", btn, "CENTER", 0, 0)

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(ResolveCooldownPreviewIcon())
	icon:SetSize(36, 36)
	icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
	icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	btn._icon = icon

	local cooldown = CreateFrame("Cooldown", nil, btn, nil, "cc.previews:2")
	cooldown:SetAllPoints(icon)
	cooldown:SetFrameLevel(btn:GetFrameLevel() + 1)
	cooldown:EnableMouse(false)
	-- Don't let the live CC hook attach countdown text to this preview swipe.
	cooldown.__sary_cc_noCount = true
	if cooldown.SetDrawEdge then
		cooldown:SetDrawEdge(true)
	end
	btn._cooldown = cooldown

	-- Text above the circular swipe.
	local textHost = CreateFrame("Frame", nil, btn, nil, "cc.previews:3")
	textHost:SetAllPoints(btn)
	textHost:SetFrameLevel(cooldown:GetFrameLevel() + 5)
	textHost:EnableMouse(false)

	local cdText = textHost:CreateFontString(nil, "OVERLAY")
	cdText:SetPoint("CENTER", btn, "CENTER", 0, 1)
	cdText:SetJustifyH("CENTER")
	cdText:SetWidth(50)
	cdText:SetShadowColor(0, 0, 0, 1)
	cdText:SetShadowOffset(1, -1)
	btn._cdText = cdText
	return btn
end

function CdPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 88)

	-- Fixed remain samples for the three size buckets used by formatCooldownText.
	local samples = {
		{ remain = 45, label = SarychUI:T("ui.options_1899492401") },
		{ remain = 185, label = SarychUI:T("ui.options_6142a8a8c7") }, -- 3:05
		{ remain = 720, label = SarychUI:T("ui.options_dcca99d7d9") }, -- 12 м.
	}

	local buttons = {}
	local gap = 28
	local totalW = 44 * 3 + gap * 2
	local startX = -totalW / 2 + 22
	for i, sample in ipairs(samples) do
		local btn = MakeActionButton(stage)
		btn:SetPoint("CENTER", stage, "CENTER", startX + (i - 1) * (44 + gap), 6)
		local caption = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		caption:SetPoint("TOP", btn, "BOTTOM", 0, -2)
		caption:SetText(sample.label)
		caption:SetTextColor(0.7, 0.7, 0.7)
		btn._remain = sample.remain
		buttons[i] = btn
	end
	host._buttons = buttons

	local function EnsureCooldowns()
		if IsOptionsSliderDragging() then return end
		local now = GetTime()
		for _, btn in ipairs(buttons) do
			-- Restart swipe when it finishes so the preview stays "on CD".
			if not btn._cdEnds or now >= (btn._cdEnds - 0.05) then
				StartPreviewCooldown(btn, btn._remain)
			end
		end
	end

	local function ApplyStyle()
		local live = CdPreview._live
        local sample = GetSetting("showTenths", false)
            and (max(1, min(10, tonumber(GetSetting("tenthsThreshold", 3)) or 3)) - .2) or 45
        if buttons[1]._remain ~= sample then
            buttons[1]._remain = sample
            buttons[1]._cdEnds = nil
        end
		local fontName = live.font or GetSetting("font", DEFAULT_FONT_NAME)
		local fontPath = ResolveFontPath(fontName)
		local fontFlags = live.fontFlags or GetSetting("fontFlags", "OUTLINE")

		for _, btn in ipairs(buttons) do
			local text, baseColor, fontSize = FormatCooldownPreview(btn._remain)
			if live.fontSizeSmall and btn._remain < 60 then
				fontSize = tonumber(live.fontSizeSmall) or fontSize
			elseif live.fontSizeMedium and btn._remain >= 60 and btn._remain < 600 then
				fontSize = tonumber(live.fontSizeMedium) or fontSize
			elseif live.fontSizeLarge and btn._remain >= 600 then
				fontSize = tonumber(live.fontSizeLarge) or fontSize
			end
			local useColor = live.defaultColor or baseColor
            local cc = SarychUI:GetModule("cc")
            if cc and cc.GetTimerColor then useColor = cc:GetTimerColor(btn._remain, useColor) end
			SafeSetFont(btn._cdText, fontPath, fontSize, fontFlags)
			btn._cdText:SetText(text)
			if type(useColor) == "table" then
				btn._cdText:SetTextColor(useColor[1] or 1, useColor[2] or 1, useColor[3] or 1, useColor[4] or 1)
			else
				btn._cdText:SetTextColor(1, 1, 1, 1)
			end
		end
	end

	local function Layout()
		ApplyStyle()
		EnsureCooldowns()
	end

	host.RefreshStyle = ApplyStyle
	host.Refresh = Layout
	host:EnableMouse(false)
	host:SetScript("OnShow", function()
		for _, btn in ipairs(buttons) do
			btn._cdEnds = nil
			StartPreviewCooldown(btn, btn._remain)
		end
		Layout()
	end)
	-- Anim only while this preview host is shown (active options tab).
	BindAnim(host, function(self, elapsed)
		self._cdTick = (self._cdTick or 0) + elapsed
		if self._cdTick < 0.5 then return end
		self._cdTick = 0
		EnsureCooldowns()
	end)
	TrackInstance(self, host)
	Layout()
	return host
end

--------------------------------------------------------------------
-- 1b) GCD preview: the native swipe always runs; text and ray are independent.
--------------------------------------------------------------------
SarychUI.GcdCooldownPreview = SarychUI.GcdCooldownPreview or {}
local GcdPreview = SarychUI.GcdCooldownPreview
GcdPreview._instances = GcdPreview._instances or {}
GcdPreview._live = GcdPreview._live or {}

local GCD_PREVIEW_DURATION = 1.0

function GcdPreview:SetLiveValue(key, value)
	self._live[key] = value
	if SarychUI and SarychUI.ApplyOptionsPreviewLive then
		SarychUI.ApplyOptionsPreviewLive(self, key, value)
	else
		RefreshBucket(self, true)
	end
end

function GcdPreview:ClearLiveValue(key)
	if key then
		self._live[key] = nil
	else
		for k in pairs(self._live) do self._live[k] = nil end
	end
end

function GcdPreview:RefreshAll()
	RefreshBucket(self, false)
end

function GcdPreview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	ClearBucket(self)
end

local function IsHideOnGCD()
	local live = GcdPreview._live
	if live.minDuration ~= nil then
		return SarychUI.CooldownText.MinimumDuration(live.minDuration) >= 1.5
	end
	return SarychUI.CooldownText.MinimumDuration(GetSetting("minDuration")) >= 1.5
end

function GcdPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 72)

	local btn = MakeActionButton(stage)
	btn:SetPoint("CENTER", stage, "CENTER", 0, 0)
	host._btn = btn
	btn._cooldown:SetDrawEdge(false)
	local edgeHost = CreateFrame("Frame", nil, btn, nil, "cc.previews:gcdEdge")
	edgeHost:SetAllPoints(btn._icon)
	edgeHost:SetFrameLevel(btn._cooldown:GetFrameLevel() + 1)
	edgeHost:EnableMouse(false)
	host._edgeHost = edgeHost
	local function PaintEdge()
		if GetSetting("gcdEdge", false) then
			local fraction = max(0, min(1, ((btn._gcdEnds or GetTime()) - GetTime()) / GCD_PREVIEW_DURATION))
			SarychUI:GetModule("cc"):PaintGCDEdge(edgeHost, edgeHost, fraction)
			edgeHost:Show()
		else
			edgeHost:Hide()
		end
	end

	local function RestartGcd()
		if IsOptionsSliderDragging() then return end
		local now = GetTime()
		btn._gcdStart = now
		btn._gcdEnds = now + GCD_PREVIEW_DURATION
		StartPreviewCooldown(btn, GCD_PREVIEW_DURATION)
		-- Full swipe from the start (not mid-cycle like the static samples).
		btn._cooldown:SetCooldown(now, GCD_PREVIEW_DURATION)
		btn._cdEnds = now + GCD_PREVIEW_DURATION
	end

	local function ApplyTextStyle()
		local live = GcdPreview._live
		local fontName = live.font or GetSetting("font", DEFAULT_FONT_NAME)
		local fontPath = ResolveFontPath(fontName)
		local fontFlags = live.fontFlags or GetSetting("fontFlags", "OUTLINE")
		local fontSize = tonumber(live.fontSizeSmall) or GetSetting("fontSizeSmall", 14)
		local color = live.defaultColor or GetSetting("defaultColor", { 1, 1, 1, 1 })
        local cc = SarychUI:GetModule("cc")
        if cc and cc.GetTimerColor then color = cc:GetTimerColor(GCD_PREVIEW_DURATION, color) end
		SafeSetFont(btn._cdText, fontPath, fontSize, fontFlags)
		if type(color) == "table" then
			btn._cdText:SetTextColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
		else
			btn._cdText:SetTextColor(1, 1, 1, 1)
		end
	end

	local function ApplyStyle()
		ApplyTextStyle()
		if IsHideOnGCD() then
			btn._cdText:SetText("")
			btn._cdText:Hide()
		else
			btn._cdText:Show()
		end
		PaintEdge()
	end

	local function Layout()
		ApplyStyle()
		if not btn._gcdStart then RestartGcd() end
	end

	host.RefreshStyle = ApplyStyle
	host.Refresh = Layout
	host:EnableMouse(false)
	host:SetScript("OnShow", function()
		btn._gcdStart = nil
		btn._cdEnds = nil
		Layout()
	end)
	BindAnim(host, function(self, elapsed)
		local now = GetTime()
		if not btn._gcdStart or not btn._gcdEnds or now >= btn._gcdEnds then
			RestartGcd()
			now = GetTime()
		end
		PaintEdge()
		if IsHideOnGCD() then return end
		local remain = max(0, (btn._gcdEnds or now) - now)
		local text = SarychUI.CooldownText.Format(remain, GetCcDB() or {}, nil, "actionBars")
		btn._cdText:SetText(text)
	end)
	TrackInstance(self, host)
	Layout()
	return host
end

local function IsCcFlagOn(key)
    local v=GetSetting(key,1)
    return v==1 or v==true
end

--------------------------------------------------------------------
-- 3) LFG countdown - LFDDungeonReadyDialog + animated Enter " (N)" 24->20
--------------------------------------------------------------------
SarychUI.CountdownTimerPreview = SarychUI.CountdownTimerPreview or {}
local CdwnPreview = SarychUI.CountdownTimerPreview
CdwnPreview._instances = CdwnPreview._instances or {}

function CdwnPreview:RefreshAll()
	RefreshBucket(self)
end

function CdwnPreview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	ClearBucket(self)
end

local function MakePanelButton(parent, width, height, label)
	local btn = CreateFrame("Button", nil, parent, nil, "cc.previews:10")
	btn:SetSize(width, height)
	btn:EnableMouse(false)

	local left = btn:CreateTexture(nil, "BACKGROUND")
	left:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
	left:SetTexCoord(0, 0.078125, 0, 0.6875)
	left:SetPoint("TOPLEFT")
	left:SetPoint("BOTTOMLEFT")
	left:SetWidth(12)

	local right = btn:CreateTexture(nil, "BACKGROUND")
	right:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
	right:SetTexCoord(0.625, 0.75, 0, 0.6875)
	right:SetPoint("TOPRIGHT")
	right:SetPoint("BOTTOMRIGHT")
	right:SetWidth(12)

	local mid = btn:CreateTexture(nil, "BACKGROUND")
	mid:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
	mid:SetTexCoord(0.078125, 0.625, 0, 0.6875)
	mid:SetPoint("TOPLEFT", left, "TOPRIGHT")
	mid:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT")

	local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	-- Nudge left so label looks centered on Blizzard panel-button chrome.
	fs:SetPoint("CENTER", btn, "CENTER", -4, 0)
	fs:SetJustifyH("CENTER")
	fs:SetJustifyV("MIDDLE")
	fs:SetText(label or "")
	btn._label = fs
	return btn
end

function CdwnPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 210)

	-- Exact LFDDungeonReadyDialog proportions from LFDFrame.xml (306x193).
	local dialog = CreateFrame("Frame", nil, stage, nil, "cc.previews:11")
	dialog:SetSize(306, 193)
	dialog:SetPoint("CENTER", stage, "CENTER", 0, 0)
	dialog:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true,
		tileSize = 32,
		edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})

	local bg = dialog:CreateTexture(nil, "BACKGROUND")
	bg:SetTexture("Interface\\LFGFrame\\UI-LFG-BACKGROUND-RANDOMDUNGEON")
	bg:SetSize(294, 118)
	bg:SetPoint("TOP", dialog, "TOP", 0, -11)
	bg:SetPoint("BOTTOM", dialog, "BOTTOM", 0, 64)

	local filigree = dialog:CreateTexture(nil, "OVERLAY")
	filigree:SetTexture("Interface\\LFGFrame\\UI-LFG-FILIGREE")
	filigree:SetSize(292, 54)
	filigree:SetPoint("TOPLEFT", dialog, "TOPLEFT", 7, -3)
	filigree:SetPoint("TOPRIGHT", dialog, "TOPRIGHT", -7, -3)
	filigree:SetTexCoord(0.02734, 0.59765, 0.578125, 1.0)

	local bottomArt = dialog:CreateTexture(nil, "OVERLAY")
	bottomArt:SetTexture("Interface\\LFGFrame\\UI-LFG-FILIGREE")
	bottomArt:SetSize(287, 72)
	bottomArt:SetPoint("BOTTOM", dialog, "BOTTOM", 0, 55)
	bottomArt:SetTexCoord(0.0, 0.5605, 0.0, 0.5625)

	local label = dialog:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	label:SetSize(150, 0)
	label:SetPoint("TOP", dialog, "TOP", 0, -15)
	label:SetJustifyH("CENTER")
	label:SetText(Tr(SarychUI:T("ui.options_3f7b1ff532")))

	local close = dialog:CreateTexture(nil, "ARTWORK")
	close:SetTexture("Interface\\Buttons\\UI-Panel-HideButton-Up")
	close:SetSize(32, 32)
	close:SetPoint("TOPRIGHT", dialog, "TOPRIGHT", -2, -2)

	local enterBase = Tr(SarychUI:T("ui.options_65b7812b3f"))
	local leaveBase = Tr(SarychUI:T("ui.options_57c52b3222"))

	local enterBtn = MakePanelButton(dialog, 115, 22, enterBase)
	enterBtn:SetPoint("BOTTOMRIGHT", dialog, "BOTTOM", -7, 25)

	local leaveBtn = MakePanelButton(dialog, 115, 22, leaveBase)
	leaveBtn:SetPoint("BOTTOMLEFT", dialog, "BOTTOM", 7, 25)

	host._enterBtn = enterBtn
	host._enterBase = enterBase
	host._cdSec = 24
	host._cdAcc = 0

	local function SetEnterLabel(sec)
		if IsCcFlagOn("enableInviteCountdown") then
			enterBtn._label:SetText(enterBase .. " (" .. tostring(sec) .. ")")
		else
			enterBtn._label:SetText(enterBase)
		end
	end

	local function TickCountdown(self, elapsed)
		if not IsCcFlagOn("enableInviteCountdown") then
			SetEnterLabel(24)
			self._suiPreviewAnim = nil
			self:SetScript("OnUpdate", nil)
			return
		end
		self._cdAcc = (self._cdAcc or 0) + elapsed
		if self._cdAcc < 1 then return end
		self._cdAcc = 0
		self._cdSec = (self._cdSec or 24) - 1
		if self._cdSec < 20 then
			self._cdSec = 24
		end
		SetEnterLabel(self._cdSec)
	end

	local function Layout()
		if IsCcFlagOn("enableInviteCountdown") then
			host._cdSec = host._cdSec or 24
			SetEnterLabel(host._cdSec)
			BindAnim(host, TickCountdown)
		else
			host._suiPreviewAnim = nil
			host:SetScript("OnUpdate", nil)
			SetEnterLabel(24)
		end
	end

	host.Refresh = Layout
	host:EnableMouse(false)
	host:SetScript("OnShow", Layout)
	host:SetScript("OnHide", function(self)
		self._suiPreviewAnim = nil
		self:SetScript("OnUpdate", nil)
	end)
	TrackInstance(self, host)
	Layout()
	return host
end
