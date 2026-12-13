-- SarychUI Position Drag Panel
-- Mini floating editor for free-move (combat text, frames, minimap, auras).

SarychUI = SarychUI or {}
SarychUI.PositionDragPanel = SarychUI.PositionDragPanel or {}
local Panel = SarychUI.PositionDragPanel
-- Back-compat alias used by floating_text / tools.
SarychUI.CombatTextDragPanel = Panel

local CreateFrame = CreateFrame
local UIParent = UIParent
local tonumber = tonumber
local floor = math.floor
local pairs = pairs

local FRAME_MAP = {
	-- Floating text (combat)
	combatTextPlus = {
		title = "+ Текст боя",
		moduleKey = "floating_text",
		xKey = "healPlusX",
		yKey = "healPlusY",
		dragFlag = "combatTextPlusDrag",
		defaultX = -467,
		defaultY = -45,
		min = -1000,
		max = 1000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local tools = SarychUI and SarychUI.modules and SarychUI.modules.floating_text
			if tools and SarychUI.modules.floating_text.ApplyCombatTextAdjust then
				SarychUI.modules.floating_text:ApplyCombatTextAdjust()
			end
		end,
		notifyPreview = function(xKey, yKey, x, y)
			local preview = SarychUI and SarychUI.CombatTextPreview
			if not preview then return end
			if preview.SetLiveValue then
				if xKey then preview:SetLiveValue(xKey, x) end
				if yKey then preview:SetLiveValue(yKey, y) end
			elseif preview.RefreshAll then
				preview:RefreshAll()
			end
		end,
		clearPreview = function(xKey, yKey)
			local preview = SarychUI and SarychUI.CombatTextPreview
			if not preview then return end
			if preview.ClearLiveValue then
				if xKey then preview:ClearLiveValue(xKey) end
				if yKey then preview:ClearLiveValue(yKey) end
			end
			if preview.RefreshAll then preview:RefreshAll() end
		end,
	},
	combatTextMinus = {
		title = "- Текст боя",
		moduleKey = "floating_text",
		xKey = "healMinusX",
		yKey = "healMinusY",
		dragFlag = "combatTextMinusDrag",
		defaultX = 0,
		defaultY = -50,
		min = -1000,
		max = 1000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local tools = SarychUI and SarychUI.modules and SarychUI.modules.floating_text
			if tools and SarychUI.modules.floating_text.ApplyCombatTextAdjust then
				SarychUI.modules.floating_text:ApplyCombatTextAdjust()
			end
		end,
		notifyPreview = function(xKey, yKey, x, y)
			local preview = SarychUI and SarychUI.CombatTextPreview
			if not preview then return end
			if preview.SetLiveValue then
				if xKey then preview:SetLiveValue(xKey, x) end
				if yKey then preview:SetLiveValue(yKey, y) end
			elseif preview.RefreshAll then
				preview:RefreshAll()
			end
		end,
		clearPreview = function(xKey, yKey)
			local preview = SarychUI and SarychUI.CombatTextPreview
			if not preview then return end
			if preview.ClearLiveValue then
				if xKey then preview:ClearLiveValue(xKey) end
				if yKey then preview:ClearLiveValue(yKey) end
			end
			if preview.RefreshAll then preview:RefreshAll() end
		end,
	},
	combatTextLess = {
		title = "< Текст боя",
		moduleKey = "floating_text",
		xKey = "healLessX",
		yKey = "healLessY",
		dragFlag = "combatTextLessDrag",
		defaultX = -250,
		defaultY = -30,
		min = -1000,
		max = 1000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local tools = SarychUI and SarychUI.modules and SarychUI.modules.floating_text
			if tools and SarychUI.modules.floating_text.ApplyCombatTextAdjust then
				SarychUI.modules.floating_text:ApplyCombatTextAdjust()
			end
		end,
		notifyPreview = function(xKey, yKey, x, y)
			local preview = SarychUI and SarychUI.CombatTextPreview
			if not preview then return end
			if preview.SetLiveValue then
				if xKey then preview:SetLiveValue(xKey, x) end
				if yKey then preview:SetLiveValue(yKey, y) end
			elseif preview.RefreshAll then
				preview:RefreshAll()
			end
		end,
		clearPreview = function(xKey, yKey)
			local preview = SarychUI and SarychUI.CombatTextPreview
			if not preview then return end
			if preview.ClearLiveValue then
				if xKey then preview:ClearLiveValue(xKey) end
				if yKey then preview:ClearLiveValue(yKey) end
			end
			if preview.RefreshAll then preview:RefreshAll() end
		end,
	},

	-- Frames
	arenaContainer = {
		title = "Фреймы арены",
		moduleKey = "arena",
		xKey = "arenaX", yKey = "arenaY",
		aKey = "arenaA", rKey = "arenaR",
		dragFlag = "showDragFrame", gridFlag = "showGrid",
		defaultX = -311, defaultY = 131,
		defaultA = "RIGHT", defaultR = "RIGHT",
		min = -2000, max = 2000,
		onApply = function()
			local m = SarychUI and SarychUI.modules and SarychUI.modules.arena
			if m and m.ApplyContainerPosition then m:ApplyContainerPosition() end
		end,
	},
	playerFrame = {
		title = "Фрейм игрока",
		moduleKey = "frame",
		xKey = "playerFrameX",
		yKey = "playerFrameY",
		dragFlag = "showPlayerDragFrame",
		defaultX = -514,
		defaultY = 200,
		min = -2000,
		max = 2000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("frame", true)
			if m and m.ApplySettings then m:ApplySettings() end
		end,
	},
	targetFrame = {
		title = "Фрейм цели",
		moduleKey = "frame",
		xKey = "targetFrameX",
		yKey = "targetFrameY",
		dragFlag = "showTargetDragFrame",
		defaultX = -240,
		defaultY = 200,
		min = -2000,
		max = 2000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("frame", true)
			if m and m.ApplySettings then m:ApplySettings() end
		end,
	},
	focusFrame = {
		title = "Фрейм фокуса",
		moduleKey = "frame",
		xKey = "focusFrameX",
		yKey = "focusFrameY",
		dragFlag = "showFocusDragFrame",
		defaultX = 350,
		defaultY = -150,
		min = -2000,
		max = 2000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("frame", true)
			if m and m.ApplySettings then m:ApplySettings() end
		end,
	},
	petFrame = {
		title = "ui.unit_frames.pet_frame",
		moduleKey = "frame",
		xKey = "petFrameX",
		yKey = "petFrameY",
		dragFlag = "showPetDragFrame",
		defaultX = -514,
		defaultY = 100,
		min = -2000,
		max = 2000,
		point = "CENTER",
		relativePoint = "CENTER",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("frame", true)
			if m and m.ApplySettings then m:ApplySettings() end
		end,
	},

	-- Minimap
	minimap = {
		title = "Миникарта",
		moduleKey = "minimap",
		xKey = "offsetX",
		yKey = "offsetY",
		aKey = "minimapA",
		rKey = "minimapR",
		alsoX = { "minimapX", "minimapSavedX" },
		alsoY = { "minimapY", "minimapSavedY" },
		alsoA = { "minimapSavedA" },
		alsoR = { "minimapSavedR" },
		dragFlag = "showDragFrame",
		defaultX = -5,
		defaultY = -5,
		defaultA = "TOPRIGHT",
		defaultR = "TOPRIGHT",
		getRange = function(axis, point, relativePoint)
			local m = SarychUI:GetModule("minimap", true)
			if m and m.GetPositionRange then return m:GetPositionRange(axis, point, relativePoint) end
			return 0, 0
		end,
		point = "TOPRIGHT",
		relativePoint = "TOPRIGHT",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("minimap", true)
			if m and m.ApplySettings then m:ApplySettings() end
		end,
	},

	-- Auras (player buffs)
	buffFrame = {
		title = "Ауры персонажа",
		moduleKey = "auras",
		xKey = "buffFrameX",
		yKey = "buffFrameY",
		aKey = "buffFrameA",
		rKey = "buffFrameR",
		dragFlag = "showBuffDragFrame",
		gridFlag = "showBuffGrid",
		defaultX = -205,
		defaultY = -13,
		defaultA = "TOPRIGHT",
		defaultR = "TOPRIGHT",
		min = -5000,
		max = 5000,
		point = "TOPRIGHT",
		relativePoint = "TOPRIGHT",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("auras", true)
			if m and m.ApplyBuffManagement then m:ApplyBuffManagement() end
		end,
	},
	debuffFrame = {
		title = "Дебафы",
		moduleKey = "auras",
		xKey = "debuffFrameX",
		yKey = "debuffFrameY",
		aKey = "debuffFrameA",
		rKey = "debuffFrameR",
		dragFlag = "showDebuffDragFrame",
		gridFlag = "showDebuffGrid",
		defaultX = -205,
		defaultY = -105,
		defaultA = "TOPRIGHT",
		defaultR = "TOPRIGHT",
		min = -5000,
		max = 5000,
		point = "TOPRIGHT",
		relativePoint = "TOPRIGHT",
		onApply = function()
			local m = SarychUI and SarychUI:GetModule("auras", true)
			if m and m.ApplyBuffManagement then m:ApplyBuffManagement() end
		end,
	},

	-- Player resources (nested module DB: plate / runes / …)
	playerPlate = {
		title = "Панель игрока",
		moduleKey = "player_resources",
		subKey = "plate",
		xKey = "x",
		yKey = "y",
		aKey = "point",
		rKey = "relativePoint",
		dragFlag = "showDragFrame",
		gridFlag = "showGrid",
		alwaysPosition = true,
		defaultX = 0,
		defaultY = -120,
		defaultA = "CENTER",
		defaultR = "CENTER",
		min = -800,
		max = 800,
		onApply = function()
			local m = SarychUI and SarychUI.modules and SarychUI.modules.player_resources
			if m and m.RefreshPlate then m:RefreshPlate() end
		end,
	},
	playerShield = {
		title = "Индикатор щита",
		moduleKey = "player_resources",
		subKey = "shield",
		xKey = "x",
		yKey = "y",
		aKey = "point",
		rKey = "relativePoint",
		dragFlag = "showDragFrame",
		gridFlag = "showGrid",
		requireEnabled = "enabled",
		defaultX = -98,
		defaultY = -120,
		defaultA = "CENTER",
		defaultR = "CENTER",
		min = -800,
		max = 800,
		onApply = function()
			local m = SarychUI and SarychUI.modules and SarychUI.modules.player_resources
			if m and m.RefreshShield then m:RefreshShield() end
		end,
	},
	playerRunes = {
		title = "Руны",
		moduleKey = "player_resources",
		subKey = "runes",
		xKey = "x",
		yKey = "y",
		aKey = "point",
		rKey = "relativePoint",
		dragFlag = "showDragFrame",
		gridFlag = "showGrid",
		requireEnabled = "enabled",
		alwaysPosition = true,
		defaultX = 0,
		defaultY = -294,
		defaultA = "CENTER",
		defaultR = "CENTER",
		min = -800,
		max = 800,
		onApply = function()
			local m = SarychUI and SarychUI.modules and SarychUI.modules.player_resources
			if m and m.RefreshRunes then m:RefreshRunes() end
		end,
	},
	-- Quest tracker (tools / Dragonflight layout)
	questTracker = {
		title = "Трекер заданий",
		moduleKey = "tools",
		xKey = "questTrackerX",
		yKey = "questTrackerY",
		dragFlag = "questTrackerShowDragFrame",
		gridFlag = "questTrackerShowGrid",
		defaultX = 0,
		defaultY = -260,
		min = -600,
		max = 0,
		point = "TOPRIGHT",
		relativePoint = "TOPRIGHT",
		-- Use the tracker's native reservations for both preview and live placement.
		resolveFramePosition = function(x, y)
			local tracker = _G.SarychUI_QuestTracker
			if tracker and tracker.ResolveFramePosition then
				return tracker.ResolveFramePosition(tonumber(x) or 0, tonumber(y) or -260)
			end
			local barX = tonumber(CONTAINER_OFFSET_X) or 0
			return (tonumber(x) or 0) - barX, tonumber(y) or -260
		end,
		onApply = function()
			if _G.SarychUI_QuestTracker and _G.SarychUI_QuestTracker.Refresh then
				_G.SarychUI_QuestTracker.Refresh()
			else
				local m = SarychUI and (SarychUI.modules.floating_text or (SarychUI.modules and SarychUI.modules.floating_text))
				if m and m.RefreshQuestTracker then
					m:RefreshQuestTracker()
				end
			end
		end,
	},
}

local session = nil -- { frameId, snapshot, draft, gridWasOn }

-- Extensions may register their own freely positioned frames with the shared
-- coordinate editor instead of creating another drag panel.
function Panel:RegisterFrame(frameId, meta)
	if frameId and type(meta) == "table" then FRAME_MAP[frameId] = meta end
end

function Panel:UnregisterFrame(frameId)
	if not frameId then return end
	if session and session.frameId == frameId then self:Close(false) end
	FRAME_MAP[frameId] = nil
end

local function ModuleDB(moduleKey)
	local mods = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return mods and mods[moduleKey]
end

local function ConfigDB(meta)
	-- Embedded addons may keep their settings outside the module profile.
	if meta and type(meta.getConfig) == "function" then return meta.getConfig() end
	local db = meta and ModuleDB(meta.moduleKey)
	if not db then
		return nil
	end
	if meta.subKey then
		-- Dotted sub keys walk nested configuration tables.
		local t = db
		for part in string.gmatch(meta.subKey, "[^%.]+") do
			t = t and t[part]
			if type(t) ~= "table" then
				return nil
			end
		end
		return t
	end
	return db
end

-- Arena drag/grid flags belong to the module, coordinates to its active style.
local function PositionDB(meta)
	if meta == FRAME_MAP.arenaContainer then
		local arena = SarychUI.modules and SarychUI.modules.arena
		if arena and arena.GetStyleSettings then return arena:GetStyleSettings() end
	end
	return ConfigDB(meta)
end

local function CoordinateRange(meta, axis, draft)
	if meta and meta.getRange then
		return meta.getRange(axis, draft and draft.point, draft and draft.relativePoint)
	end
	return (meta and meta.min) or -1000, (meta and meta.max) or 1000
end

local function Clamp(v, lo, hi, precise)
	v = tonumber(v) or 0
	if v < lo then return lo end
	if v > hi then return hi end
	return precise and v or floor(v + 0.5)
end

local function FormatCoordinate(value)
	local text = string.format("%.2f", tonumber(value) or 0)
	text = text:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
	return tonumber(text) == 0 and "0" or text
end

local function SetCoordinateText(edit, value)
	edit:SetText(FormatCoordinate(value))
	if edit.SetCursorPosition then edit:SetCursorPosition(0) end
end

local function ApplyTheme(frame, bg, border)
	local T = SarychUI and SarychUI.OptionsTheme
	if T and T.ApplyFlat then
		T:ApplyFlat(frame, bg or T.colors.panelBg, border or T.colors.border)
		return
	end
	if not frame.SetBackdrop then return end
	frame:SetBackdrop({
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Buttons\\WHITE8X8",
		tile = false,
		edgeSize = 1,
		insets = { left = 1, right = 1, top = 1, bottom = 1 },
	})
	bg = bg or { 0.09, 0.09, 0.10, 0.97 }
	border = border or { 0.32, 0.32, 0.35, 1 }
	frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
	frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

local function SoftRefreshOptions()
	if not (SarychUI and SarychUI.OptionsCore and SarychUI.OptionsCore._open) then
		return
	end
	if SarychUI.IsOptionsInteractBusy and SarychUI.IsOptionsInteractBusy() then
		SarychUI._pendingOptionsRefresh = true
		return
	end
	-- Prefer lightweight value sync so drag doesn't rebuild the whole /sui page.
	if SarychUI.SyncOpenOptionsValues then
		SarychUI:SyncOpenOptionsValues()
		return
	end
	if SarychUI.OptionsCore.Refresh then
		SarychUI.OptionsCore:Refresh()
	end
end

local function SetAnchorPosition(frameId, meta, x, y, point, relativePoint)
	if not (SarychUI and SarychUI.DragMode and SarychUI.DragMode.SetFramePosition) then
		return
	end
	point = point or meta.point or "CENTER"
	relativePoint = relativePoint or meta.relativePoint or point
	if meta.resolveFramePosition then
		x, y = meta.resolveFramePosition(x, y)
	end
	SarychUI.DragMode:SetFramePosition(frameId, point, relativePoint, x, y)
end

local function NotifyPreview(meta, x, y)
	if meta and meta.notifyPreview then
		meta.notifyPreview(meta.xKey, meta.yKey, x, y)
	end
end

local function ClearPreview(meta)
	if meta and meta.clearPreview then
		meta.clearPreview(meta.xKey, meta.yKey)
	end
end

local function AnyOtherDragActive(exceptId)
	for id, meta in pairs(FRAME_MAP) do
		if id ~= exceptId and meta.dragFlag and (meta.moduleKey or meta.getConfig) then
			local db = ConfigDB(meta)
			local flag = db and db[meta.dragFlag]
			if flag == 1 or flag == true then
				return true
			end
		end
	end
	return false
end

local function WriteDraftToDB(meta, draft, commitGrid)
	local db = PositionDB(meta)
	if not db then return end
	db[meta.xKey] = draft.x
	db[meta.yKey] = draft.y
	if meta.aKey then
		db[meta.aKey] = draft.point or meta.defaultA or meta.point
	end
	if meta.rKey then
		db[meta.rKey] = draft.relativePoint or meta.defaultR or meta.relativePoint
	end
	if meta.alsoX then
		for i = 1, #meta.alsoX do
			db[meta.alsoX[i]] = draft.x
		end
	end
	if meta.alsoY then
		for i = 1, #meta.alsoY do
			db[meta.alsoY[i]] = draft.y
		end
	end
	if meta.alsoA and draft.point then
		for i = 1, #meta.alsoA do
			db[meta.alsoA[i]] = draft.point
		end
	end
	if meta.alsoR and draft.relativePoint then
		for i = 1, #meta.alsoR do
			db[meta.alsoR[i]] = draft.relativePoint
		end
	end
	if commitGrid and meta.gridFlag then
		-- leave grid flag as-is; cleared on close
	end
end

local function LiveSyncDraftToOptions(meta, draft)
	if not meta or not draft then
		return
	end
	WriteDraftToDB(meta, draft)
	if SarychUI and SarychUI.SyncOpenOptionsValues then
		SarychUI:SyncOpenOptionsValues()
	else
		SoftRefreshOptions()
	end
end

--------------------------------------------------------------------
-- UI
--------------------------------------------------------------------
local root

local function RaisePanel(f)
	if not f then return end
	f:SetFrameStrata("TOOLTIP")
	f:SetFrameLevel(500)
	f:SetToplevel(true)
	if f.Raise then f:Raise() end
	-- This pooled control is created after the other children. Raising the
	-- window can leave its level below the mouse-enabled panel on 3.3.5.
	if f.enableSwitch then f.enableSwitch:SetFrameLevel(f:GetFrameLevel()+25) end
end

local panelWidth, panelHeight = 260, 146
local function EnsureUI()
	if root then
		RaisePanel(root)
		return root
	end

	local f = CreateFrame("Frame", "SarychUI_PositionDragPanel", UIParent)
	f:SetSize(panelWidth, panelHeight)
	f:SetPoint("TOP", UIParent, "TOP", 0, -80)
	RaisePanel(f)
	f:EnableMouse(true)
	f:SetMovable(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", function(self) self:StartMoving() end)
	f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
	f:SetScript("OnShow", function(self) RaisePanel(self) end)
	f:Hide()
	ApplyTheme(f)

	local close = CreateFrame("Button", nil, f)
	SarychUI.WindowChrome:ApplyCloseButton(close)
	close:SetPoint("TOPRIGHT", -8, -8)
	f.closeBtn = close

	local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("TOPLEFT", 10, -10)
	title:SetPoint("RIGHT", close, "LEFT", -6, 0)
	title:SetJustifyH("LEFT")
	title:SetText("Позиция")
	f.title = title

	local function MakeSlider(width, lo, hi, step)
		local slider = CreateFrame("Slider", nil, f)
		slider:SetSize(width, 16)
		slider:SetOrientation("HORIZONTAL")
		slider:SetMinMaxValues(lo, hi)
		slider:SetValueStep(step)
		local thumb = slider:CreateTexture(nil, "OVERLAY")
		thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
		thumb:SetSize(8, 14)
		thumb:SetVertexColor(0.95, 0.82, 0.20, 1)
		slider:SetThumbTexture(thumb)
		slider.thumb = thumb
		local track = slider:CreateTexture(nil, "BACKGROUND")
		track:SetTexture("Interface\\Buttons\\WHITE8X8")
		track:SetHeight(3)
		track:SetPoint("LEFT", slider, "LEFT", 0, 0)
		track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
		track:SetVertexColor(0.28, 0.28, 0.32, 1)
		return slider
	end

	-- About three UI pixels per unit. The edit fields retain the full range.
	local fineRadius = 25
	local function MakeRow(labelText, y)
		local label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		label:SetPoint("TOPLEFT", 10, y)
		label:SetWidth(12)
		label:SetJustifyH("LEFT")
		label:SetText(labelText)

		local edit = CreateFrame("EditBox", nil, f)
		edit:SetSize(50, 20)
		edit:SetPoint("LEFT", label, "RIGHT", 6, 0)
		edit:SetAutoFocus(false)
		edit:SetFontObject(GameFontHighlightSmall)
		edit:SetTextInsets(4, 4, 0, 0)
		edit:SetNumeric(false)
		ApplyTheme(edit, { 0.06, 0.06, 0.07, 1 }, { 0.24, 0.24, 0.26, 1 })

		local slider = MakeSlider(panelWidth - 98, -fineRadius, fineRadius, 1)
		slider:SetPoint("LEFT", edit, "RIGHT", 8, 0)

		return label, edit, slider
	end

	local _, xEdit, xSlider = MakeRow("X", -34)
	local _, yEdit, ySlider = MakeRow("Y", -59)
	f.xEdit, f.xSlider = xEdit, xSlider
	f.yEdit, f.ySlider = yEdit, ySlider

	local gridBtn = CreateFrame("Button", nil, f)
	gridBtn:SetSize(16, 16)
	gridBtn:SetPoint("TOPLEFT", 10, -83)
	ApplyTheme(gridBtn, { 0.06, 0.06, 0.07, 1 }, { 0.32, 0.32, 0.35, 1 })
	local check = gridBtn:CreateTexture(nil, "OVERLAY")
	check:SetTexture("Interface\\Buttons\\WHITE8X8")
	check:SetPoint("TOPLEFT", 3, -3)
	check:SetPoint("BOTTOMRIGHT", -3, 3)
	check:SetVertexColor(0.95, 0.82, 0.20, 1)
	check:Hide()
	gridBtn.check = check

	local gridLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	gridLabel:SetPoint("LEFT", gridBtn, "RIGHT", 6, 0)
	gridLabel:SetText("Сетка")
	f.gridBtn = gridBtn

	-- Шаг сетки (общая настройка SarychUI.DragMode, как в FrostAtomUI).
	local gridLo, gridHi, gridStep = 8, 128, 4
	if SarychUI.DragMode and SarychUI.DragMode.GetGridSizeRange then
		gridLo, gridHi, gridStep = SarychUI.DragMode:GetGridSizeRange()
	end

	local stepLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	stepLabel:SetPoint("LEFT", gridLabel, "RIGHT", 12, 0)
	stepLabel:SetJustifyH("LEFT")
	stepLabel:SetText("Шаг")

	local stepEdit = CreateFrame("EditBox", nil, f)
	stepEdit:SetSize(36, 20)
	stepEdit:SetPoint("LEFT", stepLabel, "RIGHT", 6, 0)
	stepEdit:SetAutoFocus(false)
	stepEdit:SetFontObject(GameFontHighlightSmall)
	stepEdit:SetTextInsets(4, 4, 0, 0)
	stepEdit:SetNumeric(true)
	stepEdit:SetMaxLetters(3)
	ApplyTheme(stepEdit, { 0.06, 0.06, 0.07, 1 }, { 0.24, 0.24, 0.26, 1 })

	local stepSlider = MakeSlider(100, gridLo, gridHi, gridStep)
	stepSlider:SetPoint("LEFT", stepEdit, "RIGHT", 8, 0)
	stepSlider:SetPoint("RIGHT", f, "RIGHT", -12, 0)
	f.stepLabel, f.stepEdit, f.stepSlider = stepLabel, stepEdit, stepSlider

	local function SyncGridStep()
		if not SarychUI.DragMode then return end
		local on = SarychUI.DragMode:IsGridVisible() and true or false
		local size = SarychUI.DragMode.GetGridSize and SarychUI.DragMode:GetGridSize() or 32
		f._suppressStep = true
		stepSlider:SetValue(size)
		stepEdit:SetText(tostring(size))
		f._suppressStep = false
		local alpha = on and 1 or 0.4
		stepLabel:SetAlpha(alpha)
		stepEdit:SetAlpha(alpha)
		stepSlider:SetAlpha(alpha)
		stepEdit:EnableMouse(on)
		stepSlider:EnableMouse(on)
		if not on then
			stepEdit:ClearFocus()
		end
	end
	f.SyncGridStep = SyncGridStep

	local function CommitGridStep(raw)
		if f._suppressStep or not SarychUI.DragMode or not SarychUI.DragMode.SetGridSize then return end
		local n = tonumber(raw)
		if not n then
			SyncGridStep()
			return
		end
		SarychUI.DragMode:SetGridSize(n)
		SyncGridStep()
	end

	stepSlider:SetScript("OnValueChanged", function(_, value)
		if f._suppressStep then return end
		CommitGridStep(value)
	end)
	stepEdit:SetScript("OnEnterPressed", function(self)
		CommitGridStep(self:GetText())
		self:ClearFocus()
	end)
	stepEdit:SetScript("OnEditFocusLost", function(self)
		CommitGridStep(self:GetText())
	end)
	stepEdit:SetScript("OnEscapePressed", function(self)
		CommitGridStep(self:GetText())
		self:ClearFocus()
		Panel:Close(true)
	end)

	local function MakeButton(text, x)
		local btn = CreateFrame("Button", nil, f)
		btn:SetSize((panelWidth - 32) / 2, 24)
		btn:SetPoint("BOTTOMLEFT", x, 10)
		ApplyTheme(btn, { 0.16, 0.16, 0.18, 1 }, { 0.24, 0.24, 0.26, 1 })
		local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		fs:SetPoint("CENTER")
		fs:SetText(text)
		btn:SetScript("OnEnter", function(self)
			ApplyTheme(self, { 0.22, 0.22, 0.25, 1 }, { 0.95, 0.78, 0.15, 1 })
		end)
		btn:SetScript("OnLeave", function(self)
			ApplyTheme(self, { 0.16, 0.16, 0.18, 1 }, { 0.24, 0.24, 0.26, 1 })
		end)
		return btn
	end

	f.applyBtn = MakeButton("Применить", 12)
	f.resetBtn = MakeButton("Сброс", panelWidth / 2 + 4)
	f.detachBtn = MakeButton(SarychUI:T("ui.action_bars.detach"), 12)
	f.detachBtn:SetWidth(panelWidth - 24)
	f.detachBtn:ClearAllPoints()
	f.detachBtn:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 40)
	f.detachBtn:Hide()
	f.detachBtn:SetScript("OnClick", function()
		if not session or InCombatLockdown() then return end
		local meta = FRAME_MAP[session.frameId]
		if meta and meta.canDetach and meta.canDetach() and meta.onDetach then meta.onDetach() end
		Panel:RefreshActions()
	end)

	local kids = { f.xEdit, f.xSlider, f.yEdit, f.ySlider, f.gridBtn, f.stepEdit, f.stepSlider, f.applyBtn, f.resetBtn, f.detachBtn, f.closeBtn }
	for i = 1, #kids do
		local k = kids[i]
		if k and k.SetFrameLevel then
			k:SetFrameLevel((f:GetFrameLevel() or 500) + 10 + i)
		end
	end

	f._suppress = false

	-- Retain the thumb position on release. Rebase only for a new position
	-- outside the visible range, changed bounds, or a fresh editor session.
	local function SyncAxis(slider, value, lo, hi)
		if slider.adjusting then return end
		local center = floor(value + 0.5)
		if slider.boundLo ~= lo or slider.boundHi ~= hi
			or center < slider.leftValue or center > slider.rightValue then
			local span = math.min(2 * fineRadius, hi - lo)
			local left = math.max(lo, math.min(center - fineRadius, hi - span))
			slider.boundLo, slider.boundHi = lo, hi
			slider.leftValue, slider.rightValue = left, left + span
			if span > 0 then slider:SetMinMaxValues(left, left + span) end
		end
		slider:SetValue(center)
	end

	local function SyncEditsFromDraft()
		if not session then return end
		Panel:RefreshActions()
		local meta = FRAME_MAP[session.frameId]
		local minX, maxX = CoordinateRange(meta, "x", session.draft)
		local minY, maxY = CoordinateRange(meta, "y", session.draft)
		f._suppress = true
		local x, y = session.draft.x, session.draft.y
		SyncAxis(xSlider, x, minX, maxX)
		SyncAxis(ySlider, y, minY, maxY)
		SetCoordinateText(xEdit, x)
		SetCoordinateText(yEdit, y)
		local xEnabled = not meta or meta.lockX == nil
		xEdit:EnableMouse(xEnabled); xSlider:EnableMouse(xEnabled)
		xEdit:SetAlpha(xEnabled and 1 or .4); xSlider:SetAlpha(xEnabled and 1 or .4)
		if not xEnabled then xEdit:ClearFocus() end
		local gridOn = SarychUI.DragMode and SarychUI.DragMode:IsGridVisible()
		if gridOn then check:Show() else check:Hide() end
		f._suppress = false
		SyncGridStep()
	end
	f.SyncEditsFromDraft = SyncEditsFromDraft

	local function CommitAxis(which, raw)
		if not session or f._suppress then return end
		-- Focusing/leaving an unchanged field must not round the stored position.
		if raw == FormatCoordinate(session.draft[which]) then return end
		local meta = FRAME_MAP[session.frameId]
		local lo, hi = CoordinateRange(meta, which, session.draft)
		local n = Clamp(raw, lo, hi, meta.preciseOffsets)
		if which == "x" then
			session.draft.x = n
		else
			session.draft.y = n
		end
		Panel:SetDraft(session.draft.x, session.draft.y, true)
		SyncEditsFromDraft()
	end

	local function BindAxis(slider, edit, axis)
		local function Change(self, value)
			if f._suppress or not session then return end
			local meta = FRAME_MAP[session.frameId]
			local lo, hi = CoordinateRange(meta, axis, session.draft)
			local n = Clamp(value, lo, hi)
			if n == floor(session.draft[axis] + 0.5) then return end
			session.draft[axis] = n
			self.adjusting = true
			Panel:SetDraft(session.draft.x, session.draft.y, true)
			SetCoordinateText(edit, session.draft[axis])
		end
		-- Beyond the track, pan by cursor displacement only. Holding still
		-- at either edge must never keep moving the selected frame.
		local function Extend(self)
			if not session or not self.boundLo then return end
			local x = GetCursorPosition() / self:GetEffectiveScale()
			local outside = x - math.max(self:GetLeft(), math.min(x, self:GetRight()))
			if outside * (self.overrun or 0) < 0 then self.overrun = nil end
			local delta = outside - (self.overrun or 0)
			if outside == 0 then self.overrun = nil; return end
			if delta * outside <= 0 then return end
			local steps = floor(math.abs(delta) / 3)
			if steps == 0 then return end
			local shift = outside < 0 and -steps or steps
			self.overrun = (self.overrun or 0) + shift * 3
			shift = math.max(self.boundLo - self.leftValue, math.min(shift, self.boundHi - self.rightValue))
			if shift == 0 then return end
			self.leftValue, self.rightValue = self.leftValue + shift, self.rightValue + shift
			local edge = shift < 0 and self.leftValue or self.rightValue
			f._suppress = true
			self:SetMinMaxValues(self.leftValue, self.rightValue)
			self:SetValue(edge)
			f._suppress = false
			Change(self, edge)
		end
		local function Stop(self)
			self:SetScript("OnUpdate", nil)
			self.adjusting, self.overrun = nil, nil
		end
		slider:SetScript("OnValueChanged", Change)
		slider:SetScript("OnMouseDown", function(self, button)
			if button == "LeftButton" then self:SetScript("OnUpdate", Extend) end
		end)
		slider:SetScript("OnMouseUp", function(self, button)
			if button ~= "LeftButton" then return end
			Stop(self)
			SyncEditsFromDraft()
		end)
		slider:SetScript("OnHide", function(self)
			Stop(self)
			self.boundLo, self.boundHi = nil, nil
		end)
	end
	BindAxis(xSlider, xEdit, "x")
	BindAxis(ySlider, yEdit, "y")

	local function BindEdit(edit, which)
		edit:SetScript("OnEnterPressed", function(self)
			CommitAxis(which, self:GetText())
			self:ClearFocus()
		end)
		edit:SetScript("OnEditFocusLost", function(self)
			CommitAxis(which, self:GetText())
		end)
		edit:SetScript("OnEscapePressed", function(self)
			CommitAxis(which, self:GetText())
			self:ClearFocus()
			Panel:Close(true)
		end)
	end
	BindEdit(xEdit, "x")
	BindEdit(yEdit, "y")

	gridBtn:SetScript("OnClick", function()
		if not SarychUI or not SarychUI.DragMode then return end
		local on = not SarychUI.DragMode:IsGridVisible()
		if session then session.gridVisible = on end
		SarychUI.DragMode:ShowGrid(on)
		if on then check:Show() else check:Hide() end
		SyncGridStep()
	end)

	f.applyBtn:SetScript("OnClick", function()
		Panel:Close(true)
	end)
	f.resetBtn:SetScript("OnClick", function()
		Panel:Reset()
	end)
	f.closeBtn:SetScript("OnClick", function()
		Panel:Close(true)
	end)

	-- ESC and the X keep the current position, exactly like Apply.
	if UISpecialFrames then
		table.insert(UISpecialFrames, f:GetName())
	end
	f:SetScript("OnHide", function()
		if session and not session._closing then
			Panel:Close(true)
		end
	end)

	root = f
	return f
end

--------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------
function Panel:IsOpen()
	return session ~= nil
end

function Panel:GetGridPreference()
    if session and not session._closing then return session.gridVisible end
    return nil
end

function Panel:SetGridPreference(show)
    if session then session.gridVisible = show == true end
    SarychUI.DragMode:ShowGrid(show)
    if root and root.SyncEditsFromDraft then root.SyncEditsFromDraft() end
end

function Panel:GetFrameId()
	return session and session.frameId or nil
end

function Panel:GetDraft()
	if not session then return nil end
	return session.draft.x, session.draft.y, session.draft.point, session.draft.relativePoint
end

function Panel:SetDraft(x, y, fromUI, point, relativePoint, skipAnchor)
	if not session then return end
	local meta = FRAME_MAP[session.frameId]
	if not meta then return end
	if point then session.draft.point = point end
	if relativePoint then session.draft.relativePoint = relativePoint end
	local minX, maxX = CoordinateRange(meta, "x", session.draft)
	local minY, maxY = CoordinateRange(meta, "y", session.draft)
	session.draft.x = meta.lockX ~= nil and meta.lockX or Clamp(x, minX, maxX, meta.preciseOffsets)
	session.draft.y = Clamp(y, minY, maxY, meta.preciseOffsets)
	-- Live-write DB so /sui sliders track drag immediately.
	LiveSyncDraftToOptions(meta, session.draft)
	-- skipAnchor: free-move already SetPoint'd in DragMode - re-anchoring jumps.
	if not skipAnchor or (meta.getRange and (session.draft.x ~= x or session.draft.y ~= y)) then
		SetAnchorPosition(session.frameId, meta, session.draft.x, session.draft.y, session.draft.point, session.draft.relativePoint)
		-- Quest tracker also re-pins WatchFrame after the anchor moves.
		if (session.frameId == "questTracker" or session.frameId == "arenaContainer") and meta.onApply then
			meta.onApply()
			if session.frameId == "arenaContainer" then
				local db = PositionDB(meta)
				if db then
					session.draft.x = tonumber(db[meta.xKey]) or session.draft.x
					session.draft.y = tonumber(db[meta.yKey]) or session.draft.y
				end
			end
		end
	end
	NotifyPreview(meta, session.draft.x, session.draft.y)
	if (not fromUI or session.frameId == "arenaContainer") and root and root.SyncEditsFromDraft then
		root.SyncEditsFromDraft()
	end
end

function Panel:Reset()
	if not session then return end
	local meta = FRAME_MAP[session.frameId]
	if not meta then return end
	local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(session.frameId)
	if data and data.ForceStopMoving then data.ForceStopMoving() end
	local x, y, point, relativePoint
	if meta.getDefaultPosition then x, y, point, relativePoint = meta.getDefaultPosition() end
	point = point or meta.defaultA or meta.point or "CENTER"
	relativePoint = relativePoint or meta.defaultR or meta.relativePoint or point
	self:SetDraft(x or meta.defaultX or 0, y or meta.defaultY or 0, false, point, relativePoint)
	if PlaySound then PlaySound("igMiniMapZoomIn") end
end

-- Explicit cancellation for API callers; UI dismissal uses Close instead.
function Panel:Cancel()
	if not session then
		if root then root:Hide() end
		return
	end
	local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(session.frameId)
	if data and data.ForceStopMoving then data.ForceStopMoving() end
	self:SetDraft(session.snapshot.x, session.snapshot.y, false, session.snapshot.point, session.snapshot.relativePoint)
	self:Close(false)
end

function Panel:RefreshEnabledState()
	local switch = root and root.enableSwitch
	local meta = session and FRAME_MAP[session.frameId]
	if not switch or not meta or not meta.getEnabled or not meta.setEnabled then return end
	local locked = not not (InCombatLockdown() or (meta.enabledLocked and meta.enabledLocked()))
	local checked = not not meta.getEnabled()
	if switch._disabled ~= locked or switch._checked ~= checked then switch:SetDisabled(locked) end
	-- A logically enabled button below its parent is visible but cannot receive
	-- clicks. Keep it with the editor controls, above the panel's drag surface.
	if switch:GetFrameLevel() <= root:GetFrameLevel() then
		switch:SetFrameLevel(root:GetFrameLevel()+25)
	end
	-- The widget comes from the options pool. Its logical state and native
	-- button input must agree even when a previous lease disabled input.
	local mouse = switch:IsMouseEnabled()
	if mouse ~= true and mouse ~= 1 then switch:EnableMouse(true) end
	-- The 3.3.5 Button API returns 0/1; zero is truthy in Lua.
	local native = switch:IsEnabled()
	native = native == true or native == 1
	if locked and native then switch:Disable()
	elseif not locked and not native then switch:Enable() end
end

function Panel:RefreshActions()
	if not root or not root.detachBtn or not session then return end
	local meta = FRAME_MAP[session.frameId]
	local visible = meta and meta.onDetach and meta.canDetach and meta.canDetach()
	root:SetHeight(visible and panelHeight + 30 or panelHeight)
	if visible then root.detachBtn:Show() else root.detachBtn:Hide() end
	local canToggle = meta and meta.getEnabled and meta.setEnabled
	local widgets = SarychUI.OptionsWidgets
	if canToggle and not root.enableSwitch and widgets and widgets.Switch then
		root.enableSwitch = widgets:Switch(root, SarychUI:T("ui.action_bars.enable_panel"), function()
			local current = session and FRAME_MAP[session.frameId]
			return current and current.getEnabled and current.getEnabled()
		end, function(value) Panel:SetSelectedEnabled(value) end, nil,
			{compact=true, neutralBorder=true, color={0.72, 0.84, 0.94, 1}})
		root.enableSwitch:SetPoint("RIGHT", root.closeBtn, "LEFT", -6, 0)
		root.enableSwitch:SetFrameLevel(root:GetFrameLevel()+25)
		-- Layout/vehicle animations can briefly lock controls while opening
		-- the editor. Recheck while visible, without reopening the session.
		local elapsed = 0
		root.enableSwitch:SetScript("OnUpdate", function(_, delta)
			elapsed = elapsed + delta
			if elapsed < .1 then return end
			elapsed = 0
			Panel:RefreshEnabledState()
		end)
	end
	local switch = root.enableSwitch
	if switch then
		if canToggle then
			self:RefreshEnabledState()
			switch:Show()
		else switch:Hide() end
	end
	root.title:ClearAllPoints()
	root.title:SetPoint("TOPLEFT", root, "TOPLEFT", 10, -10)
	root.title:SetPoint("RIGHT", canToggle and switch or root.closeBtn, "LEFT", -6, 0)
end

-- Visibility is an immediate setting, independent of the position draft.
-- Keep this session alive so the same switch can restore a hidden panel.
function Panel:SetSelectedEnabled(enabled)
	if not session or InCombatLockdown() then return end
	local id = session.frameId
	local meta = FRAME_MAP[id]
	if not meta or not meta.getEnabled or not meta.setEnabled
		or (meta.enabledLocked and meta.enabledLocked()) then return end
	local drag = SarychUI.DragMode
	drag:FinishFrameMovement(id)
	meta.setEnabled(enabled == true)
	if session and session.frameId == id then
		drag:EnableEditMode(id, true, meta.getEnabled() == true, session.gridVisible)
		self:RefreshActions()
	end
	if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange() end
end

function Panel:Open(frameId)
	local meta = FRAME_MAP[frameId]
	if not meta then return end

	if session and session.frameId == frameId then
		local ui = EnsureUI()
		ui:Show()
		ui.SyncEditsFromDraft()
		return
	end

	if session and session.frameId and session.frameId ~= frameId then
		self:Close(false)
	end

	local db = PositionDB(meta) or {}
	local x = tonumber(db[meta.xKey])
	if x == nil then x = meta.defaultX end
	local y = tonumber(db[meta.yKey])
	if y == nil then y = meta.defaultY end
	local point = (meta.aKey and db[meta.aKey]) or meta.defaultA or meta.point or "CENTER"
	local relativePoint = (meta.rKey and db[meta.rKey]) or meta.defaultR or meta.relativePoint or point

	local gridWasOn = false
	if SarychUI and SarychUI.DragMode and SarychUI.DragMode.IsGridVisible then
		gridWasOn = SarychUI.DragMode:IsGridVisible() and true or false
		SarychUI.DragMode:ShowGrid(true)
	end

	session = {
		frameId = frameId,
		snapshot = { x = x, y = y, point = point, relativePoint = relativePoint },
		draft = { x = x, y = y, point = point, relativePoint = relativePoint },
		gridWasOn = gridWasOn,
		gridVisible = true,
	}

	local ui = EnsureUI()
	ui.title:SetText((SarychUI and SarychUI.T and SarychUI:T(meta.title)) or meta.title)
	ui:Show()
	RaisePanel(ui)
	ui.SyncEditsFromDraft()
	SetAnchorPosition(frameId, meta, x, y, point, relativePoint)
	if (frameId == "questTracker" or frameId == "arenaContainer") and meta.onApply then
		meta.onApply()
		if frameId == "arenaContainer" then
			local live = PositionDB(meta)
			if live then
				session.draft.x = tonumber(live[meta.xKey]) or session.draft.x
				session.draft.y = tonumber(live[meta.yKey]) or session.draft.y
				ui.SyncEditsFromDraft()
			end
		end
	end
	NotifyPreview(meta, x, y)
end

function Panel:Close(commit)
	if not session or session._closing then
		if root and not session then root:Hide() end
		return
	end
	session._closing = true
	if SarychUI.DragMode and SarychUI.DragMode.FinishFrameMovement then
		SarychUI.DragMode:FinishFrameMovement(session.frameId)
	end

	local meta = FRAME_MAP[session.frameId]
	local frameId = session.frameId
	local snap = session.snapshot
	local draft = session.draft

	local db = meta and ConfigDB(meta)

	-- Draft is already live-written on every SetDraft. Close always keeps the
	-- current position; Reset restores built-in defaults, Cancel the snapshot.
	-- `commit` kept for API compatibility (Apply / toggle-off both keep coords).
	if meta and db then
		WriteDraftToDB(meta, draft, true)
		if meta.onApply then meta.onApply() end
		ClearPreview(meta)
	elseif meta and snap then
		SetAnchorPosition(frameId, meta, snap.x, snap.y, snap.point, snap.relativePoint)
		ClearPreview(meta)
	end
	commit = commit -- API compat (unused: live-sync already committed)

	if db and meta then
		if meta.dragFlag then db[meta.dragFlag] = 0 end
		if meta.gridFlag then
			db[meta.gridFlag] = 0
		end
		-- Frames: also clear legacy shared flags
		if meta.moduleKey == "frame" then
			db.showPositionDragFrame = 0
			db.showPositionGrid = 0
		end
		if meta.moduleKey == "minimap" then
			db.showGrid = 0
		end
	end

	if SarychUI.DragMode and SarychUI.DragMode.EnableEditMode and not InCombatLockdown() then
		-- For frames, keep positioning enabled but hide this drag chrome.
		if meta and meta.moduleKey == "frame" then
			local frames = SarychUI.modules and SarychUI.modules.frame
			local posOn = frames and frames.IsFramePositionEnabled and frames:IsFramePositionEnabled(frameId)
			SarychUI.DragMode:EnableEditMode(frameId, posOn and true or false, false, false)
		elseif meta and meta.moduleKey == "minimap" then
			local posOn = db and (db.positioningEnabled == 1)
			SarychUI.DragMode:EnableEditMode(frameId, posOn and true or false, false, false)
		elseif meta and meta.moduleKey == "auras" then
			local posOn = db and (db.manageBuffs == 1)
			if frameId == "debuffFrame" then
				posOn = posOn and db.playerAuraPositionMode == "separate"
			end
			SarychUI.DragMode:EnableEditMode(frameId, posOn and true or false, false, false)
		elseif meta and meta.moduleKey == "tools" and frameId == "questTracker" then
			local posOn = db and db.questTrackerStyle == "dragonflight" and db.questTrackerDragonflightPosition ~= false
			SarychUI.DragMode:EnableEditMode(frameId, posOn and true or false, false, false)
			if posOn and _G.SarychUI_QuestTracker and _G.SarychUI_QuestTracker.Refresh then
				_G.SarychUI_QuestTracker.Refresh()
			end
		elseif meta and meta.moduleKey == "player_resources" and meta.subKey then
			local posOn = meta.alwaysPosition and true or (db and (db[meta.positionFlag or "positioningEnabled"] == 1))
			if meta.requireEnabled and db and db[meta.requireEnabled] ~= 1 then
				posOn = false
			end
			SarychUI.DragMode:EnableEditMode(frameId, posOn and true or false, false, false)
			if meta.onApply then
				meta.onApply()
			end
		else
			SarychUI.DragMode:EnableEditMode(frameId, false, false, false)
		end
	end
	local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(frameId)
	if data and data.dragFrame then
		data.dragFrame:Hide()
	end

	if SarychUI and SarychUI.DragMode then
		if not AnyOtherDragActive(frameId) then
			SarychUI.DragMode:ShowGrid(false)
		end
	end

	session = nil
	if root then root:Hide() end
	if SarychUI.DragMode and SarychUI.DragMode.OnPositionEditorClosed then
		SarychUI.DragMode:OnPositionEditorClosed(frameId)
	end
	if meta and meta.onClosed then meta.onClosed() end
	SoftRefreshOptions()
end

function Panel:OnDragPosition(frameId, x, y, point, relativePoint)
	if not session or session.frameId ~= frameId then return false end
	local meta = FRAME_MAP[frameId]
	if meta and meta.fromFramePosition then
		x, y = meta.fromFramePosition(x, y)
	end
	self:SetDraft(x, y, false, point, relativePoint, true)
	return true
end

function Panel:SyncDraftIfOpen(frameId, x, y, point, relativePoint)
	if not self:IsOpen() or self:GetFrameId() ~= frameId then
		return false
	end
	self:SetDraft(x, y, false, point, relativePoint)
	return true
end

-- Shared helper for options: toggle free-move for a registered DragMode frame.
function Panel:Toggle(frameId, enabled)
	if not SarychUI or not SarychUI.DragMode then return end
	local meta = FRAME_MAP[frameId]
	if not meta then return end

	if enabled then
		if self:IsOpen() and self:GetFrameId() ~= frameId then
			self:Close(false)
		end
		self:Open(frameId)
		SarychUI.DragMode:EnableEditMode(frameId, true, true, true)
	else
		if self:IsOpen() and self:GetFrameId() == frameId then
			self:Close(false)
			return
		end
		SarychUI.DragMode:EnableEditMode(frameId, false, false, false)
		local data = SarychUI.DragMode:GetFrameData(frameId)
		if data and data.dragFrame then data.dragFrame:Hide() end
	end
end
