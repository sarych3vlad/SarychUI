-- Combat indicator preview: only the selected settings page, using native anchors.

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local ipairs = ipairs
local pairs = pairs
local tinsert = table.insert
local tonumber = tonumber

SarychUI = SarychUI or {}


-- One compact row; special offsets compare two samples side by side.
local FRAME_SCALE = SarychUI.UnitFramePreview.SCALE
local FRAME_W = 232 * FRAME_SCALE
local FRAME_H = 100 * FRAME_SCALE
local PREVIEW_H = 110

--------------------------------------------------------------------
SarychUI.CombatIndicatorPreview = SarychUI.CombatIndicatorPreview or {}
local Preview = SarychUI.CombatIndicatorPreview
Preview._instances = Preview._instances or {}
Preview._live = Preview._live or {}
Preview._activeKey = nil

local function FrameDB()
	local mods = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return mods and mods.frame or {}
end

local function LiveOr(key, fallback)
	local live = Preview._live
	if live[key] ~= nil then
		return live[key]
	end
	local db = FrameDB()
	local v = db[key]
	if v == nil then return fallback end
	return v
end

local function LiveFlag(key, fallback)
	local v = LiveOr(key, fallback)
	return v == 1 or v == true
end

local function Num(v, fallback)
	v = tonumber(v)
	if v == nil then return fallback end
	return v
end

-- Shared widgets still notify hover keys; selection owns the preview now.
function Preview:SetActiveKey(key)
    self._activeKey = key
end

function Preview:SetLiveValue(key, value)
	if key == nil then return end
	self._live[key] = value
	self._activeKey = key
	-- Update the existing sample without rebuilding its settings page.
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

local function S(n)
	return n * FRAME_SCALE
end

-- Blizzard ComboFrame.xml: TOPRIGHT of TargetFrame -44,-9; points chain TOP->BOTTOM.
local function MakeComboPoints(parent)
	local combo = CreateFrame("Frame", nil, parent, nil, "unit_frames.preview:6")
	combo:SetSize(S(40), S(90))
	combo:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -S(44), -S(9))
	combo:SetFrameLevel(parent:GetFrameLevel() + 6)

	local prev
	for i = 1, 5 do
		local cp = CreateFrame("Frame", nil, combo, nil, "unit_frames.preview:7")
		if i == 5 then
			cp:SetSize(S(15), S(18))
		else
			cp:SetSize(S(12), S(12))
		end

		if i == 1 then
			cp:SetPoint("TOPRIGHT", combo, "TOPRIGHT", 0, 0)
		else
			-- Exact Blizzard chain offsets from ComboFrame.xml
			local ox, oy
			if i == 2 then
				ox, oy = S(7), S(4)
			elseif i == 3 then
				ox, oy = S(5), S(2)
			elseif i == 4 then
				ox, oy = S(2), S(1)
			else
				ox, oy = 0, S(1)
			end
			cp:SetPoint("TOP", prev, "BOTTOM", ox, oy)
		end

		local bg = cp:CreateTexture(nil, "BACKGROUND")
		bg:SetSize(S(12), S(16))
		bg:SetPoint("TOPLEFT")
		bg:SetTexture("Interface\\ComboFrame\\ComboPoint")
		bg:SetTexCoord(0, 0.375, 0, 1)

		local highlight = cp:CreateTexture(nil, "ARTWORK")
		highlight:SetSize(S(8), S(16))
		highlight:SetPoint("TOPLEFT", S(2), 0)
		highlight:SetTexture("Interface\\ComboFrame\\ComboPoint")
		highlight:SetTexCoord(0.375, 0.5625, 0, 1)

		-- First 3 filled (active), last 2 empty - like having 3 combo points.
		if i > 3 then
			highlight:SetAlpha(0)
			bg:SetVertexColor(0.45, 0.45, 0.45, 0.85)
		else
			highlight:SetAlpha(1)
		end

		prev = cp
	end
	return combo
end

local function MakeCombatIcon(parent)
	local frame = CreateFrame("Frame", nil, parent, nil, "unit_frames.preview:12")
	frame:SetSize(18, 18)
	frame:SetFrameLevel(parent:GetFrameLevel() + 12)

	local t = frame:CreateTexture(nil, "BORDER")
	t:SetAllPoints()
	t:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
	t:SetTexCoord(0.5, 1.0, 0, 0.48)

	local glow = frame:CreateTexture(nil, "OVERLAY")
	glow:SetAllPoints()
	glow:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
	glow:SetTexCoord(0.5, 1.0, 0.5, 1.0)
	glow:SetBlendMode("ADD")
	glow:SetAlpha(0.65)

	-- Soft ADD glow clipped to the same icon texture (no oversized box).
	local hlGlow = frame:CreateTexture(nil, "OVERLAY")
	hlGlow:SetAllPoints(t)
	hlGlow:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
	hlGlow:SetTexCoord(0.5, 1.0, 0, 0.48)
	hlGlow:SetBlendMode("ADD")
	hlGlow:SetVertexColor(1, 0.85, 0.2)
	hlGlow:SetAlpha(0.55)
	hlGlow:Hide()

	frame._icon = t
	frame._glow = glow
	frame._hlGlow = hlGlow

	return frame
end

function Preview:Create(parent, selection)
    self:ClearStickyHosts()
    selection = selection or "player"
    local host, stage = SarychUI.UnitFramePreview:CreateHost(parent, PREVIEW_H)
    host._selection = selection
    host._samples, host._icons = {}, {}
    local group = CreateFrame("Frame", nil, stage, nil, "unit_frames.preview:15")
    group:SetPoint("CENTER", stage, "CENTER", 0, 0)
    local slots = { selection == "focusCombo" and "focus" or (selection == "rogue" and "combo" or selection) }
    local width = #slots * FRAME_W + (#slots - 1) * 12
    group:SetSize(width, FRAME_H)

    local labels = {
        player = "ui.player_f54f58cf", target = "ui.target_1d6ae787", focus = "ui.focus_1913a1d2",
        elite = "ui.options_3dc3c25900", combo = "ui.options_8cb8ded24d",
    }
    for index, slot in ipairs(slots) do
        local unit = slot == "player" and "player" or slot == "focus" and "focus" or "target"
        local sample = SarychUI.UnitFramePreview:Create(group, unit,
            { scale = FRAME_SCALE, label = labels[slot], elite = slot == "elite" })
        if slot == "combo" or slot == "focus" then sample._combo = MakeComboPoints(sample) end
        sample:SetPoint("CENTER", group, "CENTER", (index - (#slots + 1)/2) * (FRAME_W + 12), 0)
        host._samples[slot] = sample
        if selection ~= "focusCombo" then
            local icon = MakeCombatIcon(sample)
            icon._icon:SetVertexColor(1, 0.92, 0.35)
            icon._hlGlow:Show()
            host._icons[slot] = icon
        end
    end

    local function Layout()
        local available = math.max(80, (host:GetWidth() or parent:GetWidth() or width) - 24)
        group:SetScale(math.min(1, available / width))
        local size = 32 * Num(LiveOr("combatIndicatorScale", 0.85), 0.85) * FRAME_SCALE
        local enabled = LiveFlag("enableCombatIndicator", true)
        local owner = SarychUI.modules and SarychUI.modules.frame
        local function SectionEnabled(section)
            return not owner or not owner.IsCombatSectionEnabled or owner:IsCombatSectionEnabled(section)
        end
        for slot, sample in pairs(host._samples) do
            SarychUI.UnitFramePreview:Refresh(sample)
            local prefix = slot == "player" and "Player" or (slot == "focus" and "Focus" or "Target")
            local x = Num(LiveOr("combatIndicator" .. prefix .. "X", slot == "player" and 33 or 57), 0)
            local y = Num(LiveOr("combatIndicator" .. prefix .. "Y", slot == "player" and 38 or 0), 0)
            if slot == "player" then x = x - 24 end
            if slot == "elite" and not LiveFlag("hideEliteBorder", false) and SectionEnabled("elite") then x = x + Num(LiveOr("combatIndicatorEliteOffset", 30), 30) end
            if slot == "combo" and SectionEnabled("rogue") then x = x + Num(LiveOr("combatIndicatorRogueOffset", 10), 10) end
            local icon = host._icons[slot]
            if icon then
                icon:SetSize(size, size)
                if owner and owner.CombatTimer then owner.CombatTimer:Layout(icon, LiveOr, FRAME_SCALE, true, slot) end
                icon:ClearAllPoints()
                icon:SetPoint("CENTER", slot == "player" and sample or sample.portrait,
                    slot == "player" and "LEFT" or "CENTER", x * FRAME_SCALE, y * FRAME_SCALE)
                local unitEnabled = (slot == "elite" or slot == "combo") or SectionEnabled(slot)
                if enabled and unitEnabled then icon:Show() else icon:Hide() end
            end
            if slot == "focus" and sample._combo then
                if LiveFlag("enableFocusComboPoints", false) then sample._combo:Show()
                else sample._combo:Hide() end
            end
        end
    end
    host.LayoutLive, host.RefreshLayout, host.Refresh = Layout, Layout, Layout
    host:SetScript("OnSizeChanged", Layout)
    Layout()
    if SarychUI.OptionsPool then SarychUI.OptionsPool:TrackPreview(self, host)
    else tinsert(self._instances, host) end
    return host
end
