-- SarychUI Floating Text - error filter options preview (UIErrorsFrame look).
-- Static samples remain readable while the user edits settings.

local ipairs = ipairs
local pairs = pairs
local max = math.max
local min = math.min
local sin = math.sin
local tinsert = table.insert
local tonumber = tonumber

SarychUI = SarychUI or {}

local function Tr(s)
	if type(s) ~= "string" or s == "" then return s end
	if SarychUI.T then return SarychUI:T(s) end
	return s
end

local function FloatingTextDB()
	local mods = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return mods and mods.floating_text
end

--------------------------------------------------------------------
SarychUI.ErrorFilterPreview = SarychUI.ErrorFilterPreview or {}
local Preview = SarychUI.ErrorFilterPreview
Preview._instances = Preview._instances or {}
Preview._live = Preview._live or {}

local function TrackInstance(host)
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(Preview, host) else tinsert(Preview._instances, host) end
end

function Preview:SetLiveValue(key, value)
	self._live[key] = value
	if SarychUI and SarychUI.ApplyOptionsPreviewLive then
		SarychUI.ApplyOptionsPreviewLive(self, key, value)
	else
		self:RefreshAll()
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

function Preview:ClearStickyHosts()
    if SarychUI.OptionsPool then return SarychUI.OptionsPool:ClearPreviews(self) end
	for _, inst in ipairs(Preview._instances) do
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
	Preview._instances = {}
end

function Preview:Create(parent)
    self:ClearStickyHosts()
    local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 72)
    local fs = SarychUI.OptionsPreviews:CreateText(stage, 1, 0.1, 0.1)
    fs:SetPoint("CENTER", stage, "CENTER", 0, 0)
    host._fs = fs
    local function Layout()
        local width = host:GetWidth() - 2 * (host._contentPad or 8)
        fs:SetWidth(max(40, width - 12))
        fs:SetText(Tr("ui.options_b97baee6ae"))
        fs:SetAlpha(1)
    end
    host.Refresh, host.LayoutLive, host.RefreshStyle = Layout, Layout, Layout
    host:SetScript("OnShow", Layout)
    host:SetScript("OnSizeChanged", Layout)
    Layout()
    TrackInstance(host)
    return host
end

--------------------------------------------------------------------
-- System messages / boss emote position previews
--------------------------------------------------------------------
local function MakeBucket(name)
	SarychUI[name] = SarychUI[name] or {}
	local bucket = SarychUI[name]
	bucket._instances = bucket._instances or {}
	bucket._live = bucket._live or {}

	function bucket:SetLiveValue(key, value)
		self._live[key] = value
		if SarychUI and SarychUI.ApplyOptionsPreviewLive then
			SarychUI.ApplyOptionsPreviewLive(self, key, value)
		else
			self:RefreshAll()
		end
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

local function LiveOrDb(live, db, key, fallback)
	local v = tonumber(live and live[key])
	if v ~= nil then return v end
	v = tonumber(db and db[key])
	if v ~= nil then return v end
	return fallback
end

-- Map game offset (-1000..1000) into preview stage pixels.
local function OffsetToPreviewY(offsetY, maxPx)
	maxPx = maxPx or 36
	local y = (tonumber(offsetY) or 0) * 0.08
	if y > maxPx then return maxPx end
	if y < -maxPx then return -maxPx end
	return y
end

--------------------------------------------------------------------
SarychUI.SysMsgPreview = MakeBucket("SysMsgPreview")
local SysPreview = SarychUI.SysMsgPreview

local SYS_SAMPLE_LINES = {
	"ui.options_3106f583e6",
	"ui.options_e1900ada9a",
}

function SysPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 72)

	local lines = {}
	for i, text in ipairs(SYS_SAMPLE_LINES) do
		local fs = SarychUI.OptionsPreviews:CreateText(stage)
		fs:SetJustifyH("CENTER")
		fs:SetText(Tr(text))
		fs:SetTextColor(1.0, 1.0, 0.0)
		fs:SetShadowColor(0, 0, 0, 1)
		fs:SetShadowOffset(1, -1)
		lines[i] = fs
	end
	host._lines = lines

	local function Layout()
		local db = FloatingTextDB() or {}
		local offsetY = LiveOrDb(SysPreview._live, db, "errorSysMsgOffsetY", 0)

		local y = OffsetToPreviewY(offsetY, 10)
		local width = max(40, host:GetWidth() - 2 * (host._contentPad or 8) - 12)
        lines[1]:SetWidth(width)
        lines[2]:SetWidth(width)
        lines[1]:ClearAllPoints()
		lines[1]:SetPoint("CENTER", stage, "CENTER", 0, y + 8)
		lines[2]:ClearAllPoints()
		lines[2]:SetPoint("TOP", lines[1], "BOTTOM", 0, -2)
	end

	host.Refresh = Layout
	host.LayoutLive = Layout
	host:SetScript("OnShow", Layout)
	host:SetScript("OnSizeChanged", Layout)
	Layout()
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host) else tinsert(self._instances, host) end
	return host
end

--------------------------------------------------------------------
SarychUI.BossEmotePreview = MakeBucket("BossEmotePreview")
local BossPreview = SarychUI.BossEmotePreview

function BossPreview:Create(parent)
	self:ClearStickyHosts()

	local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 72)

	local fs = SarychUI.OptionsPreviews:CreateText(stage)
	fs:SetJustifyH("CENTER")
	fs:SetText(Tr(SarychUI:T("ui.options_e0bf580bae")))
	fs:SetTextColor(1.0, 0.82, 0.0)
	fs:SetShadowColor(0, 0, 0, 1)
	fs:SetShadowOffset(1, -1)
	host._fs = fs

	local function Layout()
		local db = FloatingTextDB() or {}
		local offsetY = LiveOrDb(BossPreview._live, db, "raidBossEmoteOffsetY", -600)
		local maxWidth = LiveOrDb(BossPreview._live, db, "raidBossEmoteMaxWidth", 600)

		local y = OffsetToPreviewY(offsetY + 430, 16)
		local stageW = host:GetWidth() - 2 * (host._contentPad or 8)
		if stageW < 40 then stageW = 280 end
		local t = (maxWidth - 200) / 1000
		if t < 0 then t = 0 elseif t > 1 then t = 1 end
		local textW = stageW * (0.40 + 0.55 * t)
		if textW < 80 then textW = 80 end

		fs:ClearAllPoints()
		fs:SetWidth(textW)
		fs:SetPoint("CENTER", stage, "CENTER", 0, y)
		fs:SetAlpha(1)
	end

	host.Refresh = Layout
	host.LayoutLive = Layout
	host:SetScript("OnShow", Layout)
	host:SetScript("OnSizeChanged", Layout)
	Layout()
	if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host) else tinsert(self._instances, host) end
	return host
end

--------------------------------------------------------------------
-- Incoming combat text preview (+ heal / - damage / < procs)
--------------------------------------------------------------------
SarychUI.CombatTextPreview = MakeBucket("CombatTextPreview")
local CombatPreview = SarychUI.CombatTextPreview

local function CombatDb()
	return FloatingTextDB() or {}
end

local function CombatLive(key, fallback)
	local live = CombatPreview._live
	if live[key] ~= nil then
		return live[key]
	end
	local db = CombatDb()
	local v = db[key]
	if v == nil then return fallback end
	return v
end

local function CombatFlag(key, fallback)
	local v = CombatLive(key, fallback)
	return v == 1 or v == true
end

-- Map game offsets into preview pixels relative to a scaled-down screen.
-- Same scale for X/Y (based on width) so -200/-70 keep real proportions.
local function CombatOffsetPx(sw, sh, x, y)
	local screenW = (UIParent and UIParent.GetWidth and UIParent:GetWidth()) or 1920
	if screenW < 100 then screenW = 1920 end
	local scale = sw / screenW
	local sx = (tonumber(x) or 0) * scale
	local sy = (tonumber(y) or 0) * scale
	local maxX = sw * 0.48
	local maxY = sh * 0.48
	if sx > maxX then sx = maxX elseif sx < -maxX then sx = -maxX end
	if sy > maxY then sy = maxY elseif sy < -maxY then sy = -maxY end
	return sx, sy
end

local COMBAT_SAMPLES = {
    plus = { "+1256", "+482", "+2100" },
    minus = { "-1520", "-340", "-891" },
    less = { "ui.options_5ee724029c", "ui.options_e683954705", "ui.options_81772be4d8" },
}
local COMBAT_KINDS = {
    { "plus", "healShiftPlus", "healPlusX", "healPlusY", -467, -45, 0.1, 1, 0.1, "healPlusScale" },
    { "minus", "healShiftMinus", "healMinusX", "healMinusY", 0, -50, 1, 0.1, 0.1, "healMinusScale" },
    { "less", "healShiftLess", "healLessX", "healLessY", -250, -30, 1, 0.82, 0, "healLessScale" },
}

-- Keep the preview baseline relative to the options theme. Do not rewrite
-- fonts on every sample or change the decorative artwork outside the page.
local function SizeSample(text, key, active)
    local scale = active and CombatFlag(key .. "Enabled") and CombatLive(key, 1) or 1
    local size = SarychUI.OptionsTheme.sizes.fontSize * scale
    local path, current, flags = text:GetFont()
    if current ~= size then text:SetFont(path, size, flags) end
end

-- Reuse the combat-preview lease so navigation does not retain a second pool.
local function CreateEventPreview(parent)
    local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 96)
    local lines = {}
    for index = 1, 4 do
        lines[index] = SarychUI.OptionsPreviews:CreateText(stage)
        lines[index]:SetWordWrap(false)
    end
    host._lines, host._stage = lines, stage
    local function Layout()
        local db = CombatDb()
        local module = SarychUI.modules.floating_text
        local spell = GetSpellInfo(17) or Tr("ui.floating_text.sample_effect")
        local kinds = { "stolen", "dispelled", "removed" }
        local showInterrupt = db.combatEventsInterrupts == true
        local visible = { db.combatEventsOffensive ~= false,
            db.combatEventsOffensive ~= false or db.combatEventsDefensive ~= false, db.combatEventsIncoming ~= false, showInterrupt }
        host:SetHeight(showInterrupt and 120 or 96)
        for index, text in ipairs(lines) do
            text:ClearAllPoints()
            if index <= 3 then
                local keys = module.combatEventScaleKeys
                local key = index == 1 and keys.plus or index == 3 and keys.minus
                    or (db.combatEventsDefensive ~= false and keys.defensive or keys.dispel)
                SizeSample(text, key, db.combatEventsEnabled and visible[index])
            end
            text:SetPoint("CENTER", stage, "CENTER", 0, ((showInterrupt and 2.5 or 2) - index) * 24)
            text:SetWidth(max(40, host:GetWidth() - 2 * (host._contentPad or 8) - 12))
            if index == 4 then
                text:SetText(module:FormatInterruptMessage(GetSpellInfo(133) or Tr("ui.floating_text.sample_cast"), 133))
                text:SetTextColor(1, 1, 0)
            else
                text:SetText(module:FormatCombatEvent(kinds[index], spell, 17))
                text:SetTextColor(module:CombatEventColor(kinds[index]))
            end
            if visible[index] then text:Show() else text:Hide() end
        end
    end
    host.Refresh, host.LayoutLive, host.RefreshStyle = Layout, Layout, Layout
    host:SetScript("OnShow", Layout)
    host:SetScript("OnSizeChanged", Layout)
    Layout()
    if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(CombatPreview, host)
    else tinsert(CombatPreview._instances, host) end
    return host
end

function CombatPreview:Create(parent, variant, decoration)
    -- Each page/detail owns its lease. A new detail must not release the
    -- module's decorative instance, which uses the same samples and animation.
    if variant == "events" then return CreateEventPreview(parent) end
    local host, stage = SarychUI.OptionsPreviews:CreateHost(parent, 150)
    -- The renderer already sizes the parent before creating its controls.
    -- Seed the host too; the inset stage's native anchors may still report 0.
    host:SetWidth(max(40, parent:GetWidth()))
    host._decoration = decoration and true or false
    if decoration then
        local window = SarychUI._activeOptionsWindow or SarychUI.OptionsWindow
        local viewport = window and window.content or parent
        -- Keep page ownership in the pool while drawing outside the scroll area.
        host:SetParent(viewport)
        host._suiSkipRelayout = true
        host:SetSize(198, 198)
        host:SetPoint("BOTTOMLEFT", viewport, "BOTTOMLEFT", 13, 13)
        host:SetFrameLevel(viewport:GetFrameLevel())
        host:SetBackdrop(nil)
        host:EnableMouse(false)
    end
    -- A small origin cross is enough to explain the position controls.
    if not decoration then
        local crossH = stage:CreateTexture(nil, "BACKGROUND")
        crossH:SetSize(16, 1)
        crossH:SetPoint("CENTER", stage, "CENTER", 0, 0)
        crossH:SetTexture("Interface\\Buttons\\WHITE8X8")
        crossH:SetVertexColor(0.5, 0.5, 0.5, 0.4)
        local crossV = stage:CreateTexture(nil, "BACKGROUND")
        crossV:SetSize(1, 16)
        crossV:SetPoint("CENTER", stage, "CENTER", 0, 0)
        crossV:SetTexture("Interface\\Buttons\\WHITE8X8")
        crossV:SetVertexColor(0.5, 0.5, 0.5, 0.4)
    end

    local lines = {}
    for _, spec in ipairs(COMBAT_KINDS) do
        local kind = spec[1]
        if not variant or variant == kind or (variant == "incoming" and kind ~= "less") then
            local fs = SarychUI.OptionsPreviews:CreateText(stage, spec[7], spec[8], spec[9])
            host["_" .. kind] = fs
            lines[#lines + 1] = { text = fs, spec = spec, x = 0, y = 0, shown = true }
        end
    end
    host._lines, host._stage = lines, stage
    local phase, sample = 0, 1
    local function Place(line, bob)
        line.text:ClearAllPoints()
        line.text:SetPoint("CENTER", stage, "CENTER", line.x, line.y + bob)
    end
    local function Layout()
        local master = CombatFlag("enableHealCombatTextAdjust", true)
        local db = CombatDb()
        -- Use one resolved rectangle for both scaling and edge clamping, even
        -- before the stage catches up with its parent's first layout/resize.
        local inset = 2 * (host._contentPad or 0)
        local width = max(40, host:GetWidth() - inset)
        local height = max(40, host:GetHeight() - inset)
        for index, line in ipairs(lines) do
            local spec = line.spec
            local text = Tr(COMBAT_SAMPLES[spec[1]][sample])
            if master and db.incomingGrouping == true and spec[1] ~= "less" then
                text = SarychUI.modules.floating_text:FormatIncomingAmount(text, db.incomingSeparator)
            end
            if line.text:GetText() ~= text then line.text:SetText(text) end
            local shifted = master and CombatFlag(spec[2], true)
            line.shown = not (spec[1] == "less" and master and CombatFlag("healHideLess", true))
            if not decoration then
                SizeSample(line.text, spec[10], master and (spec[1] ~= "less" or (shifted and line.shown)))
            end
            line.x = 0
            line.y = variant == "incoming" and (1.5 - index) * 28 or (variant and 0 or (2 - index) * 18)
            if shifted then
                line.x, line.y = CombatOffsetPx(width, height, CombatLive(spec[3], spec[5]), CombatLive(spec[4], spec[6]))
            end
            -- Reserve room for the label and the animation at every edge.
            local textWidth = min(width - 12, max(80, line.text:GetStringWidth() + 8))
            local limitX = max(0, (width - textWidth) / 2 - 6)
            local limitY = max(0, height / 2 - 16)
            line.x = max(-limitX, min(limitX, line.x))
            line.y = max(-limitY, min(limitY, line.y))
            line.text:SetWidth(textWidth)
            line.text:SetAlpha(line.shown and 1 or 0)
            Place(line, 0)
        end
    end
    local function Animate(_, elapsed)
        phase = phase + elapsed
        if phase >= 1.4 then
            phase = phase % 1.4
            sample = sample % 3 + 1
            Layout()
        end
        local bob = sin(phase * 2.2) * 3
        for _, line in ipairs(lines) do
            if line.shown then Place(line, bob) end
        end
    end
    host.Refresh, host.LayoutLive = Layout, Layout
    host:SetScript("OnShow", Layout)
    host:SetScript("OnSizeChanged", Layout)
    if SarychUI.BindOptionsPreviewAnim then SarychUI.BindOptionsPreviewAnim(host, Animate)
    else host:SetScript("OnUpdate", Animate) end
    Layout()
    if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host) else tinsert(self._instances, host) end
    return host
end
