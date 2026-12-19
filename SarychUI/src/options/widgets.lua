-- SarychUI Options Widgets - custom controls (no AceGUI visuals).
local SUI = SarychUI
local T = SUI.OptionsTheme
SUI.OptionsWidgets = SUI.OptionsWidgets or {}
local W = SUI.OptionsWidgets

local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
local pairs = pairs
local ipairs = ipairs
local type = type
local tostring = tostring
local tonumber = tonumber
local floor = math.floor
local math = math
local pcall = pcall
local tinsert = table.insert
local sort = table.sort
local UIParent = UIParent

-- EditBox has no :Enable()/:Disable() methods on the 3.3.5 client.  Those
-- methods previously came from LootClicker's global widget-metatable patch,
-- which cannot be loaded without tainting Blizzard protected unit frames.
local function SetEditBoxEnabled(edit, enabled)
	if not edit then return end
	enabled = enabled and true or false
	if not enabled and edit.HasFocus and edit:HasFocus() then
		edit:ClearFocus()
	end
	if edit._suiInputEnabled ~= enabled then
		edit._suiInputEnabled = enabled
		edit:EnableMouse(enabled)
		if edit.EnableKeyboard then edit:EnableKeyboard(enabled) end
	end
end

local function SafeCall(fn, ...)
	if type(fn) ~= "function" then
		return nil
	end
	local ok, a, b, c = pcall(fn, ...)
	if ok then
		return a, b, c
	end
	return nil
end

local function TUI(text)
	if type(text) ~= "string" or text == "" then
		return text
	end
	if SUI and SUI.T then
		return SUI:T(text)
	end
	return text
end

-- Non-interactive updater while a slider is dragged.
-- IMPORTANT: do NOT show an EnableMouse fullscreen capture mid-click - on 3.3.5
-- that steals focus and makes IsMouseButtonDown / phantom MouseUp end the drag
-- while LMB is still held. Release is handled by OnDragStop / OnMouseUp on the hit.
local function GetSliderUpdater()
	if W._sliderUpdater then
		return W._sliderUpdater
	end
	local f = CreateFrame("Frame", "SarychUIOptionsSliderUpdater", UIParent, nil, "widgets:1")
	f:Hide()
	W._sliderUpdater = f
	return f
end

function W:IsColorPickerOpen()
	return ColorPickerFrame and ColorPickerFrame._suiOwner ~= nil
end

local FlushPendingOptionsValueSync

local function FlushPendingOptionsRefresh()
	if not SUI._pendingOptionsRefresh then
		return
	end
	if SUI._optionsSliderDragging or SUI._optionsTextEditing or W:IsColorPickerOpen() then
		return
	end
	-- Nested rebuild while RenderCurrentContent/ClearContent is live tears the window.
	if SUI.OptionsCore and SUI.OptionsCore._rendering then
		return
	end
	-- Clear first so NotifySarychUIOptionsChange does not re-defer.
	SUI._pendingOptionsRefresh = nil
	if SUI.NotifySarychUIOptionsChange then
		SUI:NotifySarychUIOptionsChange()
	end
end

-- Focus-lost on 3.3.5 often fires while ClearContent is destroying the edit box.
-- Flush on the next frame so navigation/rebuild is not re-entered mid-render.
local function ScheduleFlushAfterEdit()
	if W._flushAfterEditScheduled then
		return
	end
	W._flushAfterEditScheduled = true
	local f = W._flushAfterEditFrame or CreateFrame("Frame", nil, nil, nil, "widgets:2")
	W._flushAfterEditFrame = f
	f:SetScript("OnUpdate", function(self)
		self:SetScript("OnUpdate", nil)
		W._flushAfterEditScheduled = nil
		if SUI.OptionsCore and SUI.OptionsCore._rendering then
			return
		end
		FlushPendingOptionsRefresh()
		FlushPendingOptionsValueSync()
	end)
end

local function BeginOptionsTextEdit()
	SUI._optionsTextEditing = true
end

local function EndOptionsTextEdit()
	SUI._optionsTextEditing = nil
	ScheduleFlushAfterEdit()
end

-- Defined below, but the drag updater calls it.
local EndOptionsSliderDrag

local function BeginOptionsSliderDrag(row, onTick, onStop)
	W._activeSliderStop = onStop
	SUI._optionsSliderDragging = true
	SUI._optionsSliderDragRow = row
	local f = GetSliderUpdater()
	f:Show()
	f:SetScript("OnUpdate", function()
		if not row._dragging then
			EndOptionsSliderDrag()
			return
		end
		-- Widget destroyed (tab switch / full rebuild) - end cleanly.
		if not row.GetParent or not row:GetParent() then
			if onStop then
				onStop()
			end
			return
		end
		if onTick then
			onTick()
		end
		-- Never poll IsMouseButtonDown here. On some 3.3.5 / ClassicAPI builds it
		-- false-negatives and ends the drag while LMB is still held.
	end)
	-- Retire old mouse-eating capture if a previous build created one.
	local legacy = W._sliderCapture
	if legacy then
		legacy:SetScript("OnUpdate", nil)
		legacy:SetScript("OnMouseUp", nil)
		legacy:EnableMouse(false)
		legacy:Hide()
	end
end

function EndOptionsSliderDrag(releasing)
	W._activeSliderStop = nil
	local f = W._sliderUpdater
	if f then
		f:SetScript("OnUpdate", nil)
		f:Hide()
	end
	local legacy = W._sliderCapture
	if legacy then
		legacy:SetScript("OnUpdate", nil)
		legacy:SetScript("OnMouseUp", nil)
		legacy:EnableMouse(false)
		legacy:Hide()
	end
	SUI._optionsSliderDragging = nil
	SUI._optionsSliderDragRow = nil
	if releasing then return end
	FlushPendingOptionsRefresh()
	if SUI._pendingOptionsValueSync and SUI.SyncOpenOptionsValues then
		SUI:SyncOpenOptionsValues()
	end
end

function W:FinishActiveSlider()
	local stop = self._activeSliderStop
	if stop then stop(true) else EndOptionsSliderDrag(true) end
end

function SUI.IsOptionsTextEditing()
	return SUI._optionsTextEditing and true or false
end

function SUI.IsOptionsInteractBusy()
	local drag = SUI.DragMode
	return (SUI._optionsSliderDragging or SUI._optionsTextEditing
		or (drag and drag.IsMoving and drag:IsMoving())) and true or false
end

-- Looping preview OnUpdate only while the host is shown (active tab).
-- Leaving the tab hides/destroys the host -> animation stops immediately.
function SUI.BindOptionsPreviewAnim(host, onUpdate)
	if not host or type(onUpdate) ~= "function" then
		return
	end
	host._suiPreviewAnim = onUpdate
	local function sync()
		if host:IsShown() and host._suiPreviewAnim then
			host:SetScript("OnUpdate", function(self, elapsed)
				if SUI.IsOptionsInteractBusy() then
					return
				end
				if not self:IsShown() then
					return
				end
				local fn = self._suiPreviewAnim
				if fn then
					fn(self, elapsed)
				end
			end)
		else
			host:SetScript("OnUpdate", nil)
		end
	end
	-- Rebinding only swaps the tick fn - never stack OnShow/OnHide hooks.
	if not host._suiPreviewAnimBound then
		host._suiPreviewAnimBound = true
		host:HookScript("OnShow", sync)
		host:HookScript("OnHide", sync)
	end
	sync()
end

function SUI.IsOptionsSliderDragging()
	return SUI._optionsSliderDragging and true or false
end

-- Lightweight re-read of open /sui widget values (no full page rebuild).
-- Used by drag-mode so X/Y sliders track the frame immediately.
local function SyncWidgetTree(frame)
	if not frame then
		return
	end
	if type(frame._suiGetDisabled) == "function" and type(frame.SetDisabled) == "function" then
		SafeCall(frame.SetDisabled, frame, frame._suiGetDisabled())
	end
	-- Every widget that can re-read its own value does so here: checkbox, slider,
	-- dropdown, input, color, keybinding, dynamic labels. Each Refresh already
	-- bails out while its own control is busy (focus / drag / waiting for a key).
	if type(frame.Refresh) == "function" then
		if not (frame._dragging or (frame.edit and frame.edit.HasFocus and frame.edit:HasFocus())) then
			SafeCall(frame.Refresh, frame)
		end
	end
	local children = { frame:GetChildren() }
	for i = 1, #children do
		SyncWidgetTree(children[i])
	end
end

function SUI:SyncOpenOptionsValues()
	if not self.OptionsCore or not self.OptionsCore._open then
		return
	end
	if self.IsOptionsInteractBusy() or W:IsColorPickerOpen() then
		self._pendingOptionsValueSync = true
		return
	end
	self._pendingOptionsValueSync = nil
	if self.OptionsWindow and self.OptionsWindow.RefreshTabStates then self.OptionsWindow:RefreshTabStates() end
	local child = self.OptionsWindow and self.OptionsWindow.contentChild
	if child then
		SyncWidgetTree(child)
	end
end

local function SyncExternalWidget(frame, syncKey)
	if not frame then return false end
	if frame._suiExternalSyncKey == syncKey and type(frame.RefreshExternal) == "function" then
		SafeCall(frame.RefreshExternal, frame)
		return true
	end
	local children = { frame:GetChildren() }
	for i = 1, #children do
		if SyncExternalWidget(children[i], syncKey) then
			return true
		end
	end
	return false
end

-- Refresh one value changed outside /sui (for example a minimap-button drag).
-- Unlike the ordinary refresh pass, this intentionally replaces a focused
-- edit value because the external gesture is the user's newer input method.
function SUI:SyncOpenOptionValue(syncKey)
	if not syncKey or not self.OptionsCore or not self.OptionsCore._open then
		return false
	end
	local child = self.OptionsWindow and self.OptionsWindow.contentChild
	return child and SyncExternalWidget(child, syncKey) or false
end

FlushPendingOptionsValueSync = function()
	if SUI._pendingOptionsValueSync and SUI.SyncOpenOptionsValues then
		SUI:SyncOpenOptionsValues()
	end
end

-- Apply a module's live (in-game) settings after an options change.
-- Preview widgets update separately; this is what actually changes the UI.
function SUI.ApplyLiveModule(mod)
	if type(mod) == "string" then
		mod = SUI.GetModule and SUI:GetModule(mod, true) or (SUI.modules and SUI.modules[mod])
	end
	if not mod then
		return
	end
	if type(mod.ApplySettings) == "function" then
		mod:ApplySettings()
	elseif type(mod.ApplyAllSettings) == "function" then
		mod:ApplyAllSettings()
	elseif type(mod.RefreshConfig) == "function" then
		mod:RefreshConfig()
	end
end

-- Cheap live apply on mounted preview instances (LayoutLive / RefreshStyle / Refresh).
function SUI.ApplyOptionsPreviewLive(preview, key, value)
	if not preview then
		return
	end
	if preview._live and key ~= nil then
		preview._live[key] = value
	end
	if key ~= nil then
		preview._activeKey = key
	end
	local list = preview._instances
	if type(list) ~= "table" then
		return
	end
	for i = 1, #list do
		local inst = list[i]
		if inst and inst.GetParent and inst:GetParent() then
			if inst.LayoutLive then
				inst:LayoutLive(key)
			elseif inst.RefreshStyle then
				inst:RefreshStyle()
			elseif inst.RefreshLayout then
				inst:RefreshLayout()
			elseif inst.Refresh then
				inst:Refresh()
			end
		end
	end
end

-- Preview modules that options sliders/checkboxes may notify.
local OPTION_PREVIEW_NAMES = {
	"PlatesAurasLayoutPreview",
	"NameplateDistancePreview",
	"LootRollPreview",
	"CooldownTextPreview",
	"GcdCooldownPreview",
	"ErrorFilterPreview",
	"SysMsgPreview",
	"BossEmotePreview",
	"CombatTextPreview",
	"ArenaPreview",
	"ArenaNumbersPreview",
	"ArenaGroupTitlesPreview",
	"AurasPreview",
	"MinimapPreview",
	"CombatIndicatorPreview",
	"FramePvpPreview",
	"ChatTooltipPreview",
}

local function PreviewIsMounted(preview)
	if not preview then return false end
	local list = preview._instances
	if type(list) ~= "table" then return false end
	for i = 1, #list do
		local inst = list[i]
		if inst and inst.GetParent and inst:GetParent() then
			return true
		end
	end
	return false
end

-- Prefer unique key ownership when several previews happen to be mounted.
local function PreviewNameForKey(key)
	if type(key) ~= "string" then return nil end
	if key == "itemRefIconsEnabled" then return "ChatTooltipPreview" end
	if key:find("^combatIndicator") then return "CombatIndicatorPreview" end
	if key == "enableFocusComboPoints" then return "CombatIndicatorPreview" end
	if key:find("^heal") then return "CombatTextPreview" end
	if key == "errorSysMsgOffsetY" then return "SysMsgPreview" end
	if key:find("^error") then return "ErrorFilterPreview" end
	if key:find("^raidBossEmote") then return "BossEmotePreview" end
	if key:find("^ICON_SIZE_")
		or key == "CentrY" or key == "CastX" or key == "CastY"
		or key == "PlayerOffsetY" or key == "RightX" or key == "RightY"
		or key == "OtherX" or key == "OtherY"
		or key == "MAX_PLAYER_AURAS" or key == "spacing"
		or key:find("^center%.") or key:find("^player%.") or key:find("^right%.")
	then
		return "PlatesAurasLayoutPreview"
	end
	if key:find("PVP") or key:find("^pvp") or key:find("^classIcon") or key == "portrait3D"
		or key == "hideFrameLevel" or key == "hideEliteBorder" or key == "hidePlayerRestState" or key == "hideLeaderIcon"
		or key:find("^nameBackground") or key:find("^classColored") then
		return "FramePvpPreview"
	end
	if key == "hideFocusAuras" or key == "hideTargetAuras" or key == "hideTargetOfTargetAuras" or key == "enableDispelHighlight"
		or key == "changeFrameAuraSize" or key:find("^frameAura") then
		return "AurasPreview"
	end
	if key:find("^trinkets") then return "ArenaPreview" end
	if key:find("^arenaNumbers") then return "ArenaNumbersPreview" end
	if key == "hideGroupRaidText" then return "ArenaNumbersPreview" end
	if key == "fontSizeSmall" or key == "fontSizeMedium" or key == "fontSizeLarge" then
		return "CooldownTextPreview"
	end
	if key == "offsetX" or key == "offsetY" or key == "shadowX" or key == "shadowY" then
		return "NameplateDistancePreview"
	end
	return nil
end

local function DeliverPreview(preview, key, value, live)
	if not preview then return end
	if live then
		-- Prefer targeted live path (moves only the dragged control).
		if preview.SetLiveValue then
			preview:SetLiveValue(key, value)
		else
			SUI.ApplyOptionsPreviewLive(preview, key, value)
		end
	else
		if preview.SetActiveKey then
			preview:SetActiveKey(key)
		elseif preview.RefreshAll then
			preview:RefreshAll()
		end
	end
end

-- Notify only mounted preview(s) for this options page - not every preview module.
function W:NotifyOptionPreview(key, value, live)
	if not key then return end

	local mounted = {}
	for i = 1, #OPTION_PREVIEW_NAMES do
		local name = OPTION_PREVIEW_NAMES[i]
		local preview = SUI[name]
		if PreviewIsMounted(preview) then
			mounted[#mounted + 1] = { name = name, preview = preview }
		end
	end

	if #mounted == 0 then
		return
	end

	if #mounted == 1 then
		DeliverPreview(mounted[1].preview, key, value, live)
		-- Cooldown text + GCD previews share the same CC tab.
		if mounted[1].name == "CooldownTextPreview" and PreviewIsMounted(SUI.GcdCooldownPreview) then
			DeliverPreview(SUI.GcdCooldownPreview, key, value, live)
		end
		return
	end

	local preferred = PreviewNameForKey(key)
	if preferred then
		local hit = false
		for i = 1, #mounted do
			if mounted[i].name == preferred then
				DeliverPreview(mounted[i].preview, key, value, live)
				hit = true
				break
			end
		end
		if hit then
			if preferred == "CooldownTextPreview" and PreviewIsMounted(SUI.GcdCooldownPreview) then
				DeliverPreview(SUI.GcdCooldownPreview, key, value, live)
			end
			return
		end
	end

	for i = 1, #mounted do
		DeliverPreview(mounted[i].preview, key, value, live)
	end
end

local function MakeLabel(parent, text, font)
	font = font or T.fonts.normal
	local fs = parent:CreateFontString(nil, "OVERLAY", font)
	-- Pooled labels must not inherit a previous widget's local font override.
	local baseFont = type(font) == "string" and _G[font] or font
	if baseFont and baseFont.GetFont then
		local path, size, flags = baseFont:GetFont()
		if path and size then fs:SetFont(path, size, flags or "") end
	end
	fs:SetJustifyH("LEFT")
	fs:SetText(text or "")
	T:SetTextColor(fs, "text")
	return fs
end

-- Same gold hover as Talented owned menus / Blizzard UIDropDownMenu.
local DROPDOWN_HL = [[Interface\QuestFrame\UI-QuestTitleHighlight]]

local function EnsureDropdownItemHighlight(item)
	if not item then return end
	local hl = item._suiDropHl
	if not hl then
		hl = item:CreateTexture(nil, "BACKGROUND")
		hl:SetTexture(DROPDOWN_HL)
		hl:SetBlendMode("ADD")
		hl:SetAllPoints(item)
		hl:SetAlpha(0.8)
		item._suiDropHl = hl
	end
	return hl
end

local function DropdownItem_OnEnter(self)
	local hl = EnsureDropdownItemHighlight(self)
	if hl then hl:Show() end
end

local function DropdownItem_OnLeave(self)
	SUI.OptionsTooltip.Hide()
	if self._suiDropHl then
		self._suiDropHl:Hide()
	end
	if self.SetBackdrop then
		self:SetBackdrop(nil)
	end
end

function W:Spacer(parent, height)
	local f = CreateFrame("Frame", nil, parent, nil, "widgets:3")
	f:SetHeight(height or 8)
	f:SetWidth(1)
	return f
end

-- Compact spinning icon (same textures as bag-sort spinner) + label.
function W:SpinnerLabel(parent, text, font)
	local f = CreateFrame("Frame", nil, parent, nil, "widgets:4")
	f:SetHeight(22)

	local size = 16
	local SPINNER_TEX_FRAME = "Interface\\AddOns\\SarychUI\\media\\components\\modules\\bags\\engine\\Media\\Textures\\StreamFrame.blp"
	local SPINNER_TEX_CIRCLE = "Interface\\AddOns\\SarychUI\\media\\components\\modules\\bags\\engine\\Media\\Textures\\StreamCircle.blp"
	local SPINNER_TEX_SPARK = "Interface\\AddOns\\SarychUI\\media\\components\\modules\\bags\\engine\\Media\\Textures\\StreamSpark.blp"

	local icon = CreateFrame("Frame", nil, f, nil, "widgets:5")
	icon:SetSize(size, size)
	icon:SetPoint("LEFT", f, "LEFT", 0, 0)

	local framing = icon:CreateTexture(nil, "ARTWORK")
	framing:SetTexture(SPINNER_TEX_FRAME)
	framing:SetAllPoints()

	local circle = icon:CreateTexture(nil, "ARTWORK")
	circle:SetTexture(SPINNER_TEX_CIRCLE)
	circle:SetVertexColor(1, 0.82, 0)
	circle:SetAllPoints()
	local circleAnim = circle:CreateAnimationGroup()
	circleAnim:SetLooping("REPEAT")
	local circleRot = circleAnim:CreateAnimation("Rotation")
	circleRot:SetDuration(1)
	circleRot:SetDegrees(-360)

	local spark = icon:CreateTexture(nil, "OVERLAY")
	spark:SetTexture(SPINNER_TEX_SPARK)
	spark:SetAllPoints()
	local sparkAnim = spark:CreateAnimationGroup()
	sparkAnim:SetLooping("REPEAT")
	local sparkRot = sparkAnim:CreateAnimation("Rotation")
	sparkRot:SetDuration(1)
	sparkRot:SetDegrees(-360)

	local fs = MakeLabel(f, text, font or T.fonts.title)
	T:SetTextColor(fs, "title")
	fs:SetPoint("LEFT", icon, "RIGHT", 6, 0)
	fs:SetPoint("RIGHT", f, "RIGHT", 0, 0)
	f.label = fs
	f.icon = icon

	f:SetScript("OnShow", function()
		circleAnim:Play()
		sparkAnim:Play()
	end)
	f:SetScript("OnHide", function()
		circleAnim:Stop()
		sparkAnim:Stop()
	end)
	if f:IsVisible() then
		circleAnim:Play()
		sparkAnim:Play()
	end
	return f
end

-- Three values share one fixed-height row; anchors follow the content edges.
function W:TextColumns(parent, values)
    local f = CreateFrame("Frame", nil, parent, nil, "widgets:textColumns")
    f:SetHeight(18)
    f.textColumns = {}
    for i, align in ipairs({"LEFT", "CENTER", "RIGHT"}) do
        local label = MakeLabel(f, "", T.fonts.small)
        T:SetTextColor(label, "textDim")
        label:SetJustifyH(align)
        label:SetJustifyV("MIDDLE")
        label:SetWordWrap(false)
        if label.SetNonSpaceWrap then label:SetNonSpaceWrap(false) end
        label:SetHeight(18)
        label:SetPoint(align, f, align, 0, 0)
        f.textColumns[i] = label
    end
    local function Layout(self)
        local width = math.max(1, (self:GetWidth() or 0) / 3 - 6)
        for _, label in ipairs(self.textColumns) do label:SetWidth(width) end
    end
    function f:SetColumns(texts)
        for i, label in ipairs(self.textColumns) do label:SetText(texts and texts[i] or "") end
        Layout(self)
    end
    f:SetScript("OnSizeChanged", Layout)
    f:SetColumns(values)
    return f
end

function W:Description(parent, text)
	local f = CreateFrame("Frame", nil, parent, nil, "widgets:6")
	local fs = MakeLabel(f, text, T.fonts.small)
	T:SetTextColor(fs, "textDim")
	fs:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
	fs:SetJustifyH("LEFT")
	fs:SetJustifyV("TOP")
	fs:SetWordWrap(true)
	if fs.SetNonSpaceWrap then
		fs:SetNonSpaceWrap(true)
	end
	f.label = fs

	-- Measure wrapped height for a known width (panel may not fire OnSizeChanged yet).
	-- No extra internal padding - parent panel/section pad keeps even insets.
	f.MeasureHeight = function(self, width)
		local w = width or self:GetWidth()
		-- Ignore bogus tiny widths from pre-layout frames (causes huge wrap).
		if not w or w < 80 then
			w = 400
		end
		w = math.max(40, w - 2)
		fs:SetWidth(w)
		local h = fs:GetStringHeight() or 14
		self:SetHeight(math.max(14, h))
		return self:GetHeight()
	end

	local function BubbleHeightChange(self)
		-- Relayout ClearAllPoints orphans an open dropdown anchored to a child button.
		if W.IsDropdownOpen and W:IsDropdownOpen() then
			return
		end
		local p = self:GetParent()
		while p do
			if p._relayoutInline then
				p:_relayoutInline()
			end
			if p._onContentHeightChanged then
				p:_onContentHeightChanged()
				break
			end
			p = p:GetParent()
		end
	end

	f.SetDynamicText = function(self, text)
		text = text or ""
		if fs:GetText() == text then return end
		fs:SetText(text)
		local before = self:GetHeight() or 0
		self:MeasureHeight(self:GetWidth())
		if math.abs((self:GetHeight() or 0) - before) > 0.5 then
			BubbleHeightChange(self)
		end
	end

	f:SetScript("OnSizeChanged", function(self, width)
		if self._measureLock then return end
		-- Skip pre-layout tiny widths - they produce huge wrap that sticks until reselect.
		if width and width < 80 then
			return
		end
		self._measureLock = true
		local before = self:GetHeight() or 0
		self:MeasureHeight(width)
		local after = self:GetHeight() or 0
		self._measureLock = nil
		if math.abs(after - before) > 0.5 then
			BubbleHeightChange(self)
		end
	end)
	f:SetHeight(20)
	return f
end

-- Compact information footnote, shared by page descriptions and panel footers.
function W:InformationNote(parent, text, colorKey, showIcon)
	local note = self:Description(parent, text)
	function note:SetDisabled(disabled)
		self._disabled = disabled and true or false
		self:SetAlpha(disabled and 0.45 or 1)
	end
	if showIcon == false then
		note:EnableMouse(false)
		T:SetTextColor(note.label, colorKey or "textDim")
		return note
	end
	local icon = note:CreateTexture(nil, "ARTWORK")
	icon:SetTexture("Interface\\AddOns\\SarychUI\\media\\components\\modules\\group_frames\\engine\\CompactRaidFrame\\Media\\FriendsFrame\\InformationIcon.blp")
	icon:SetSize(10, 10)
	icon:SetPoint("TOPLEFT", note, "TOPLEFT", 0, 0)
	note.icon = icon
	note.label:ClearAllPoints()
	note.label:SetPoint("TOPLEFT", note, "TOPLEFT", 16, 0)
	local measureText = note.MeasureHeight
	note.MeasureHeight = function(self, width)
		local height = measureText(self, math.max(80, (width or self:GetWidth()) - 16))
		self:SetHeight(math.max(10, height))
		return self:GetHeight()
	end
	note:EnableMouse(false)
	T:SetTextColor(note.label, colorKey or "textDim")
	return note
end

-- Append an unframed text action to the final line of an information note.
-- Use the note's font metrics, including native wrapping, rather than byte lengths.
function W:InformationNoteAction(note, text, onClick)
	local link = CreateFrame("Button", nil, note, nil, "widgets:informationNoteLink")
	local label = MakeLabel(link, text, T.fonts.small)
	label:SetPoint("TOPLEFT", link, "TOPLEFT", 0, 0)
	label:SetWordWrap(false)
	link.label = label
	link:SetSize(label:GetStringWidth(), label:GetStringHeight())
	link:RegisterForClicks("LeftButtonUp")
	link:EnableMouse(true)
	local underline = link:CreateTexture(nil, "OVERLAY")
	underline:SetTexture(T.textures.flat)
	underline:SetVertexColor(unpack(T.colors.textDim))
	underline:SetAlpha(0.7)
	underline:SetHeight(1)
	underline:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -1)
	underline:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", 0, -1)
	link.underline = underline
	local function Rest()
		T:SetTextColor(label, "textDim")
		label:SetAlpha(0.7)
		underline:Hide()
	end
	link:SetScript("OnEnter", function()
		underline:Show()
	end)
	link:SetScript("OnLeave", Rest)
	link:SetScript("OnHide", Rest)
	link:SetScript("OnClick", function() SafeCall(onClick) end)
	Rest()
	note.action = link
	local probe = MakeLabel(note, "", T.fonts.small)
	probe:SetWordWrap(false)
	probe:Hide()
	local measureNote = note.MeasureHeight
	note.MeasureHeight = function(self, width)
		local height = measureNote(self, width)
		local available = self.label:GetWidth()
		local lastLine = ""
		for word in (self.label:GetText() or ""):gmatch("%S+") do
			local candidate = lastLine == "" and word or lastLine .. " " .. word
			probe:SetText(candidate)
			lastLine = probe:GetStringWidth() > available and word or candidate
		end
		probe:SetText(lastLine .. " ")
		local x = probe:GetStringWidth()
		local lineHeight = link:GetHeight()
		local y = math.max(0, self.label:GetStringHeight() - lineHeight)
		if x + link:GetWidth() > available then
			x, y = 0, y + lineHeight
		end
		link:ClearAllPoints()
		link:SetPoint("TOPLEFT", self.label, "TOPLEFT", x, -y)
		self:SetHeight(math.max(height, y + lineHeight + 2))
		return self:GetHeight()
	end
	return link
end

-- Description with a SUI-framed icon and a single-line caption on the right.
local function ResolveIconSpec(spec)
	if type(spec) == "table" then
		return spec.texture or spec.path or spec[1], spec.coords or spec.texCoord
	end
	if type(spec) == "string" and spec ~= "" then
		return spec, nil
	end
	return nil, nil
end

local function ApplyIconTexture(tex, frame, spec)
	local path, coords = ResolveIconSpec(spec)
	if path then
		tex:SetTexture(path)
		if coords then
			tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
		else
			tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		end
		tex:SetVertexColor(1, 1, 1, 1)
		frame:Show()
		return true
	end
	tex:SetTexture(nil)
	frame:Hide()
	return false
end

-- text + optional right-side button / icons (1–2) / label.
-- Layout (right → left): [button?] [primary icon] [secondary icon] [right text?] … [name]
-- iconPath / icon2Path may be a texture string or { texture = "...", coords = {l,r,t,b} }.
-- rightButton = { text=, onClick=, tooltipFn= } — width fits label.
function W:DescriptionRightIcon(parent, text, iconPath, iconSize, rightText, icon2Path, rightButton)
	local f = CreateFrame("Frame", nil, parent, nil, "widgets:7")
	iconSize = tonumber(iconSize) or 24
	local GAP = 8
	local BTN_H = 24

	local function MakeIconSlot()
		local frame = CreateFrame("Frame", nil, f, nil, "widgets:8")
		frame:SetSize(iconSize, iconSize)
		T:ApplyFlat(frame, T.colors.inputBg, T.colors.borderSoft)
		local tex = frame:CreateTexture(nil, "ARTWORK")
		tex:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
		tex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
		tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		return frame, tex
	end

	local actionBtn
	if type(rightButton) == "table" and (rightButton.text or rightButton.name) then
		actionBtn = W:Button(f, rightButton.text or rightButton.name, rightButton.onClick, rightButton.tooltipFn)
		actionBtn:SetHeight(BTN_H)
	end

	local iconFrame, icon = MakeIconSlot()
	local icon2Frame, icon2 = MakeIconSlot()
	icon2Frame:Hide()

	local rightLabel = MakeLabel(f, rightText, T.fonts.normal)
	rightLabel:SetJustifyH("RIGHT")
	rightLabel:SetJustifyV("MIDDLE")

	local fs = MakeLabel(f, text, T.fonts.normal)
	fs:SetJustifyH("LEFT")
	fs:SetJustifyV("MIDDLE")

	local function FitButtonWidth()
		if not actionBtn then
			return 0
		end
		local tw = 0
		if actionBtn.label and actionBtn.label.GetStringWidth then
			tw = actionBtn.label:GetStringWidth() or 0
		end
		local w = math.max(48, math.ceil(tw + 18))
		actionBtn:SetWidth(w)
		return w
	end

	local function LayoutSideText()
		local reserve = 0
		local rightAnchor = f
		local rightPoint = "RIGHT"
		local rightOffset = 0

		if actionBtn then
			local bw = FitButtonWidth()
			actionBtn:ClearAllPoints()
			actionBtn:SetPoint("RIGHT", f, "RIGHT", 0, 0)
			reserve = reserve + bw + GAP
			rightAnchor = actionBtn
			rightPoint = "LEFT"
			rightOffset = -GAP
		end

		local hasPrimary = iconFrame:IsShown()
		local hasSecondary = icon2Frame:IsShown()
		if hasPrimary then
			iconFrame:ClearAllPoints()
			iconFrame:SetPoint("RIGHT", rightAnchor, rightPoint, rightOffset, 0)
			reserve = reserve + iconSize + GAP
			rightAnchor = iconFrame
			rightPoint = "LEFT"
			rightOffset = -GAP
		end
		if hasSecondary then
			icon2Frame:ClearAllPoints()
			icon2Frame:SetPoint("RIGHT", rightAnchor, rightPoint, rightOffset, 0)
			reserve = reserve + iconSize + GAP
			rightAnchor = icon2Frame
			rightPoint = "LEFT"
			rightOffset = -GAP
		end

		local txt = rightLabel:GetText() or ""
		if txt ~= "" then
			rightLabel:Show()
			rightLabel:ClearAllPoints()
			rightLabel:SetPoint("RIGHT", rightAnchor, rightPoint, rightOffset, 0)
			rightLabel:SetWidth(1000)
			local rightW = rightLabel:GetStringWidth() or 0
			if rightW < 1 then
				rightW = 1
			end
			rightLabel:SetWidth(rightW)
			reserve = reserve + rightW + GAP
		else
			rightLabel:Hide()
		end

		fs:ClearAllPoints()
		fs:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -3)
		fs:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -reserve, 3)
	end

	f.label = fs
	f.rightLabel = rightLabel
	f.iconFrame = iconFrame
	f.icon = icon
	f.icon2Frame = icon2Frame
	f.icon2 = icon2
	f.actionBtn = actionBtn

	f.SetDynamicText = function(self, value)
		fs:SetText(value or "")
		LayoutSideText()
	end
	f.SetDynamicRightText = function(self, value)
		rightLabel:SetText(value or "")
		LayoutSideText()
	end
	f.SetDynamicIcon = function(self, path)
		ApplyIconTexture(icon, iconFrame, path)
		LayoutSideText()
	end
	f.SetDynamicIcon2 = function(self, path)
		ApplyIconTexture(icon2, icon2Frame, path)
		LayoutSideText()
	end
	f.MeasureHeight = function(self)
		LayoutSideText()
		local textH = (fs:GetStringHeight() or 12) + 6
		local sideH = iconSize + 2
		if actionBtn then
			sideH = math.max(sideH, BTN_H)
		end
		self:SetHeight(math.max(sideH, textH))
		return self:GetHeight()
	end
	f:SetHeight(math.max(iconSize + 2, actionBtn and BTN_H or 0))
	f:SetDynamicIcon(iconPath)
	f:SetDynamicIcon2(icon2Path)
	LayoutSideText()
	return f
end

function W:Panel(parent, backgroundTexture, backgroundCoords, backgroundDesaturated)
	local f = CreateFrame("Frame", nil, parent, nil, "widgets:9")
	T:ApplyFlat(f, T.colors.panelBg, T.colors.borderSoft)
	if type(backgroundTexture) == "string" and backgroundTexture ~= "" then
		local art = f:CreateTexture(nil, "BACKGROUND")
		art:SetTexture(backgroundTexture)
		if backgroundCoords then art:SetTexCoord(unpack(backgroundCoords))
		else art:SetTexCoord(0, 1, 0, 1) end
		art:SetVertexColor(1, 1, 1, 1)
		art:SetAlpha(1)
		art:SetBlendMode("BLEND")
		-- Keep the original artwork inside the one-pixel frame border.
		art:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
		art:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
		f._suiValueWidget = true
		f.Refresh = function()
			local desaturated = backgroundDesaturated
			if type(desaturated) == "function" then desaturated = SafeCall(desaturated) end
			art:SetDesaturated(desaturated and true or false)
		end
		f:Refresh()
	end
	f._contentPad = (T.sizes and T.sizes.panelPad) or 8
	return f
end

local ShowCooltip, HideCooltip = SUI.OptionsTooltip.Show, SUI.OptionsTooltip.Hide
W.ShowCooltip, W.HideCooltip = ShowCooltip, HideCooltip

-- Shared theme header marker. Return the text inset alongside the texture so
-- every caller uses the same dimensions, colour and spacing.
function W:HeaderAccent(parent)
	local accent = parent:CreateTexture(nil, "ARTWORK")
	accent:SetTexture(T.textures.flat)
	accent:SetVertexColor(unpack(T.colors.accent))
	accent:SetSize(T.sizes.headerAccentW, T.sizes.headerAccentH)
	accent:SetPoint("LEFT", parent, "LEFT", 0, 0)
	return accent, T.sizes.headerAccentW + T.sizes.headerAccentGap
end

function W:Header(parent, text, tooltipFn, iconPath, helpIcon, titleAccent, noteText, noteClick)
	local f = CreateFrame("Frame", nil, parent, nil, "widgets:10")
	f:SetHeight(22)
	local labelAnchor = f
	local labelRelative = "LEFT"
	local labelOffsetX = 0
	if titleAccent then
		local accent, inset = self:HeaderAccent(f)
		f._titleAccent = accent
		labelOffsetX = inset
	end

	if type(iconPath) == "string" and iconPath ~= "" then
		local iconSize = 16
		local icon = f:CreateTexture(nil, "ARTWORK")
		icon:SetSize(iconSize, iconSize)
		icon:SetPoint("LEFT", f, "LEFT", labelOffsetX, 0)
		icon:SetTexture(iconPath)
		icon:SetTexCoord(0, 1, 0, 1)
		icon:SetVertexColor(unpack(titleAccent and T.colors.accentTitle or T.colors.title))
		f.icon = icon
		labelAnchor = icon
		labelRelative = "RIGHT"
		labelOffsetX = 6
	end

	local fs = MakeLabel(f, text, T.fonts.title)
	T:SetTextColor(fs, "title")
	fs:SetPoint("LEFT", labelAnchor, labelRelative, labelOffsetX, 0)
	f.label = fs
	if noteText and noteText ~= "" then
		local note = MakeLabel(f, SUI:T(noteText), T.fonts.small)
		T:SetTextColor(note, "textDim")
		note:SetAlpha(0.65)
		note:SetJustifyH("LEFT")
		note:SetWordWrap(false)
		note:SetPoint("LEFT", fs, "RIGHT", 10, 0)
		note:SetPoint("RIGHT", f, "RIGHT", 0, 0)
		f.note = note
		if type(noteClick) == "function" then
			local link = CreateFrame("Button", nil, f, nil, "widgets:headerNoteLink")
			link:SetPoint("LEFT", note, "LEFT", 0, 0)
			link:SetSize(note:GetStringWidth(), math.max(16, note:GetStringHeight()))
			link:RegisterForClicks("LeftButtonUp")
			link:SetScript("OnEnter", function()
				T:SetTextColor(note, "accentTitle")
			end)
			link:SetScript("OnLeave", function()
				T:SetTextColor(note, "textDim")
				note:SetAlpha(0.65)
			end)
			link:SetScript("OnClick", function() SafeCall(noteClick) end)
			f.noteButton = link
		end
	end

	return f
end

function W:IconButton(parent, text, onClick, tooltipFn, nameFn, artwork)
	local btn = CreateFrame("Button", nil, parent, nil, "widgets:iconButton")
	btn:SetSize(artwork.size or 32, artwork.size or 32)
	-- Native state textures must stay outside the pool's CreateTexture leases:
	-- acquiring a pooled region calls Show(), regardless of the button state.
	local function StateTexture(state, path, layer, blend)
		local texture = btn["Get" .. state .. "Texture"](btn)
		if not path then
			if texture then texture:SetTexture(nil) end
			return
		end
		btn["Set" .. state .. "Texture"](btn, path)
		texture = btn["Get" .. state .. "Texture"](btn)
		texture:ClearAllPoints()
		texture:SetAllPoints(btn)
		texture:SetDrawLayer(layer)
		texture:SetTexCoord(0, 1, 0, 1)
		texture:SetVertexColor(1, 1, 1, 1)
		texture:SetAlpha(1)
		texture:SetDesaturated(false)
		texture:SetBlendMode(blend or "BLEND")
	end
	-- GuildBankTabTemplate keeps IconTexture on BORDER, independently of the
	-- native state textures. A NormalTexture is replaced while pressing.
	StateTexture("Normal", nil, "ARTWORK")
	btn.icon = btn:CreateTexture(nil, "BORDER")
	btn.icon:SetAllPoints(btn)
	btn.icon:SetTexture(artwork.texture)
	StateTexture("Pushed", artwork.pushed, "ARTWORK")
	StateTexture("Highlight", artwork.highlight, "HIGHLIGHT", "ADD")
	btn.label = MakeLabel(btn, text)
	btn.label:Hide()
	btn.Refresh = function(self)
		if nameFn then self.label:SetText(tostring(SafeCall(nameFn) or text or "")) end
	end
	btn:SetScript("OnEnter", function(self)
		if self._disabled then return end
		ShowCooltip(self, {self.label:GetText(), SafeCall(tooltipFn) or ""})
	end)
	btn:SetScript("OnLeave", HideCooltip)
	btn:SetScript("OnHide", HideCooltip)
	btn:SetScript("OnClick", function(self)
		if self._disabled then return end
		HideCooltip()
		if onClick then onClick(self) end
	end)
	btn.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		if disabled then self:Disable() else self:Enable() end
		self:SetAlpha(disabled and .35 or 1)
	end
	return btn
end

function W:Button(parent, text, onClick, tooltipFn, nameFn, appearance)
	if appearance and appearance.iconButton then
		return self:IconButton(parent, text, onClick, tooltipFn, nameFn, appearance.iconButton)
	end
	local btn = CreateFrame("Button", nil, parent, nil, "widgets:11")
	local color = appearance and appearance.color
	btn:SetHeight(appearance and appearance.compact and T.sizes.moduleSwitchH or T.sizes.buttonHeight)
	btn:SetWidth(T.sizes.buttonWidth)
	T:ApplyFlat(btn, T.colors.buttonBg, color or T.colors.borderSoft)
	local fs = MakeLabel(btn, text, T.fonts.normal)
	if appearance and appearance.font then fs:SetFont(appearance.font, appearance.fontSize or 12, "") end
	if color then fs:SetTextColor(unpack(color)) end
	fs:SetPoint("CENTER", btn, "CENTER", 0, appearance and appearance.textOffsetY or 0)
	btn.label = fs
	if appearance and appearance.borderGlow then
		local shadow = CreateFrame("Frame", nil, btn, nil, "widgets:buttonShadow")
		SarychUI.WindowChrome:ApplyButtonBorderGlow(btn, shadow)
	end
	local glowColor = appearance and (appearance.borderGlowColor
		or (appearance.borderGlow == "blizzard" and SarychUI.WindowChrome.blizzardButtonGlow))
	local function SetBorderGlow(multiplier)
		if not btn.borderGlow then return end
		if appearance and type(appearance.borderGlowShown) == "function" and not SafeCall(appearance.borderGlowShown) then
			btn.borderGlow:Hide()
			return
		end
		btn.borderGlow:Show()
		local accent = glowColor or T.colors.accent
		btn.borderGlow:SetBackdropBorderColor(accent[1], accent[2], accent[3], (glowColor and glowColor[4] or 0.24) * multiplier)
	end
	SetBorderGlow(1)
	local plus = appearance and appearance.leadingPlus
	if plus then
		btn.leadingPlus = {}
		for i = 1, 2 do
			local line = btn:CreateTexture(nil, "OVERLAY")
			line:SetTexture(T.textures.flat)
			line:SetVertexColor(unpack(plus.color or T.colors.text))
			line:SetSize(i == 1 and 6 or 0.6, i == 1 and 0.6 or 6)
			line:SetPoint("CENTER", fs, "LEFT", -8, 0)
			btn.leadingPlus[i] = line
		end
	end
	local function FitText()
		if plus then
			local shown = type(plus.shown) ~= "function" or SafeCall(plus.shown)
			btn._leadingIconWidth = shown and 11 or 0
			fs:ClearAllPoints()
			fs:SetPoint("CENTER", btn, "CENTER", btn._leadingIconWidth / 2, appearance.textOffsetY or 0)
			for _, line in ipairs(btn.leadingPlus) do
				if shown then line:Show() else line:Hide() end
			end
		end
		if appearance and appearance.fitText then
			btn:SetSize(fs:GetStringWidth() + (btn._leadingIconWidth or 0) + 2 * (appearance.paddingX or 6),
				fs:GetStringHeight() + 2 * (appearance.paddingY or 2))
		elseif appearance and appearance.fitTextWidth then
			btn:SetWidth(fs:GetStringWidth() + (btn._leadingIconWidth or 0) + 2 * (appearance.paddingX or 6))
		end
	end
	FitText()
	if type(nameFn) == "function" or (appearance and type(appearance.borderGlowShown) == "function") then
		btn._suiValueWidget = true
		btn._nameFn = nameFn
		btn.Refresh = function(self)
			local n
			if type(self._nameFn) == "function" then n = SafeCall(self._nameFn) end
			if n ~= nil and self.label then
				self.label:SetText(tostring(n))
				FitText()
			end
			SetBorderGlow(self._disabled and 0.3 or 1)
		end
	end
	btn:SetScript("OnEnter", function(self)
		if self._disabled then return end
		T:ApplyFlat(self, T.colors.buttonHover, color or T.colors.accent)
		SetBorderGlow(1.25)

	end)
	btn:SetScript("OnLeave", function(self)
		T:ApplyFlat(self, T.colors.buttonBg, color or T.colors.borderSoft)
		SetBorderGlow(self._disabled and 0.3 or 1)
		HideCooltip()
	end)
	btn:SetScript("OnClick", function(self)
		if self._disabled then return end
		HideCooltip()
		if onClick then onClick(self) end
	end)
	btn.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		SetBorderGlow(self._disabled and 0.3 or 1)
		if self.leadingPlus then
			for _, line in ipairs(self.leadingPlus) do line:SetAlpha(disabled and 0.35 or 1) end
		end
		if color then
			self.label:SetTextColor(color[1], color[2], color[3], disabled and 0.35 or (color[4] or 1))
		elseif disabled then
			T:SetTextColor(self.label, "disabled")
		else
			T:SetTextColor(self.label, "text")
		end
	end
	return btn
end

-- Native 3.3.5 stopwatch artwork, with module-owned test state and callbacks.
function W:TestControls(parent, text, isActive, toggle, changed)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:testControls")
	row:SetHeight(24)
	row._suiValueWidget = true
	local play = CreateFrame("Button", nil, row, nil, "widgets:testPlay")
	row.play = play
	play:SetSize(24, 24)
	local normal = play:CreateTexture(nil, "ARTWORK")
	normal:SetAllPoints(play)
	normal:SetTexCoord(0, 1, 0, 1)
	normal:SetVertexColor(1, 1, 1, 1)
	normal:SetDesaturated(false)
	play:SetNormalTexture(normal)
	play.artwork = normal
	local highlight = play:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints(play)
	highlight:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight")
	play:SetHighlightTexture(highlight)
	-- Match FrameXML's alphaMode="ADD" on the texture itself. The pool resets
	-- textures to BLEND, whose black pixels would cover the normal artwork.
	highlight:SetBlendMode("ADD")
	play:SetScript("OnLeave", HideCooltip)
	play:SetScript("OnHide", HideCooltip)
	play:SetPoint("LEFT", row, "LEFT", 0, 0)
	row.label = MakeLabel(row, text)
	row.label:SetPoint("LEFT", play, "RIGHT", 4, 0)
	row:SetWidth(28 + row.label:GetStringWidth())
	function row:Refresh()
		play.artwork:SetTexture(SafeCall(isActive) and "Interface\\TimeManager\\ResetButton"
			or "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
	end
	function row:SetDisabled(disabled)
		self._disabled = disabled and true or false
		if self._disabled then play:Disable() else play:Enable() end
		play:SetAlpha(self._disabled and 0.35 or 1)
		T:SetTextColor(self.label, self._disabled and "disabled" or "text")
	end
	play:SetScript("OnEnter", function(button)
		ShowCooltip(button, {SUI:T(SafeCall(isActive) and "ui.test.stop" or "ui.test.start")})
	end)
	play:SetScript("OnClick", function()
		if row._disabled then return end
		HideCooltip()
		SafeCall(toggle)
		row:Refresh()
		SafeCall(changed)
	end)
	row:Refresh()
	return row
end

-- Left button fills leftover width; right button sizes to its label.
function W:ButtonPair(parent, leftText, leftClick, leftTooltip, leftNameFn, rightText, rightClick, rightTooltip, rightMinWidth, rightNameFn)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:12")
	local buttonHeight = T.sizes.buttonHeight
	local gap = 8
	local rowGap = T.sizes.rowGap or 4
	row:SetHeight(buttonHeight)
	local left = W:Button(row, leftText, leftClick, leftTooltip, leftNameFn)
	local right = W:Button(row, rightText, rightClick, rightTooltip, rightNameFn)
	left:SetPoint("LEFT", row, "LEFT", 0, 0)
	right:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	row.left = left
	row.right = right
	row._suiValueWidget = true
	local function LabelWidth(button)
		local label = button.label
		if not label or not label.GetStringWidth then return 0 end
		label:ClearAllPoints()
		label:SetPoint("CENTER", button, "CENTER", 0, 0)
		local width = label:GetStringWidth() or 0
		label:ClearAllPoints()
		label:SetPoint("LEFT", button, "LEFT", 8, 0)
		label:SetPoint("RIGHT", button, "RIGHT", -8, 0)
		label:SetJustifyH("CENTER")
		label:SetWordWrap(false)
		return width
	end

	row.MeasureHeight = function(self, width)
		width = width or self:GetWidth() or 200
		local rw = math.max(rightMinWidth or 72, math.ceil(LabelWidth(right) + 18))
		local lw = math.max(80, math.ceil(LabelWidth(left) + 18))
		left:ClearAllPoints()
		right:ClearAllPoints()
		if lw + gap + rw > width then
			left:SetPoint("TOPLEFT", self, "TOPLEFT", 0, 0)
			left:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, 0)
			right:SetPoint("TOPLEFT", left, "BOTTOMLEFT", 0, -rowGap)
			right:SetPoint("TOPRIGHT", left, "BOTTOMRIGHT", 0, -rowGap)
			self:SetHeight(buttonHeight * 2 + rowGap)
			return buttonHeight * 2 + rowGap
		end
		left:SetPoint("LEFT", self, "LEFT", 0, 0)
		left:SetPoint("RIGHT", right, "LEFT", -gap, 0)
		right:SetPoint("RIGHT", self, "RIGHT", 0, 0)
		right:SetWidth(rw)
		self:SetHeight(buttonHeight)
		return buttonHeight
	end

	row.Refresh = function(self)
		if left.Refresh then
			left:Refresh()
		end
		if right.Refresh then
			right:Refresh()
		end
	end

	row.SetDisabled = function(self, disabled)
		if left.SetDisabled then
			left:SetDisabled(disabled)
		end
		if right.SetDisabled then
			right:SetDisabled(disabled)
		end
	end

	return row
end

-- Module master switch: state text and a thumb that moves between two sides.
function W:Switch(parent, text, get, set, tooltipFn, appearance)
	local button = CreateFrame("Button", nil, parent, nil, "widgets:moduleSwitch")
	local compact = appearance and appearance.compact
	local thumbSize = compact and 12 or 18
	local labelInset = thumbSize + 6
	button:SetHeight(compact and T.sizes.moduleSwitchH or T.sizes.tabH)
	button:RegisterForClicks("LeftButtonUp")
	button._suiValueWidget = true
	local onText = appearance and appearance.onText or SUI:T("ui.switch_on")
	local offText = appearance and appearance.offText or SUI:T("ui.switch_off")
	local activeColor = appearance and appearance.color or T.colors.accent
	local label = MakeLabel(button, onText)
	local textWidth = label:GetStringWidth()
	label:SetText(offText)
	button:SetWidth(math.max(compact and 64 or 80, math.max(textWidth, label:GetStringWidth()) + thumbSize + 18))
	label:SetJustifyH("CENTER")
	button.label = label
	local thumb = button:CreateTexture(nil, "ARTWORK")
	thumb:SetTexture(T.textures.flat)
	thumb:SetSize(thumbSize, thumbSize)
	button.thumb = thumb
	button.Refresh = function(self)
		self._checked = SafeCall(get) and true or false
		local on = self._checked
		local color = self._disabled and T.colors.disabled or (on and activeColor or T.colors.textDim)
		thumb:SetVertexColor(unpack(color))
		thumb:ClearAllPoints()
		thumb:SetPoint(on and "RIGHT" or "LEFT", self, on and "RIGHT" or "LEFT", on and -3 or 3, 0)
		label:ClearAllPoints()
		label:SetPoint("LEFT", self, "LEFT", on and 3 or labelInset, 0)
		label:SetPoint("RIGHT", self, "RIGHT", on and -labelInset or -3, 0)
		label:SetText(on and onText or offText)
		T:SetTextColor(label, self._disabled and "disabled" or (on and "accentTitle" or "textDim"))
		if on and not self._disabled and appearance and appearance.color then label:SetTextColor(unpack(activeColor)) end
		local borderColor = on and activeColor or T.colors.borderSoft
		if appearance and appearance.neutralBorder then borderColor = T.colors.borderSoft end
		T:ApplyFlat(self, T.colors.inputBg, borderColor)
	end
	button.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		self:Refresh()
	end
	button:SetScript("OnClick", function(self)
		if self._disabled then return end
		SafeCall(set, not self._checked)
		-- The owner may require confirmation; always display the saved state.
		self:Refresh()
	end)
	button:SetScript("OnEnter", function(self)
		if appearance and appearance.tooltipText then
			ShowCooltip(self, {appearance.tooltipText})
			return
		end
		local description = SafeCall(tooltipFn)
		ShowCooltip(self, {text, description or ""})
	end)
	button:SetScript("OnLeave", HideCooltip)
	button:SetScript("OnHide", HideCooltip)
	button:Refresh()
	return button
end

function W:BorderCheckbox(row, indent, helpIcon)
	local inset = 6
	indent = tonumber(indent) or 0
	local width = indent + row.box:GetWidth() + 6 + row.label:GetStringWidth()
		+ (row.help and row.help:GetWidth() + 4 or 0) + inset * 2
	row._fixedWidth = width
	row:SetWidth(width)
	row:SetHeight(math.max(row.box:GetHeight(), row.label:GetStringHeight()) + 8)
	row.box:ClearAllPoints()
	row.box:SetPoint("LEFT", row, "LEFT", inset + indent, 0)
	T:ApplyFlat(row, T.colors.panelBg, T.colors.borderSoft)
end

-- A native options checkbox must receive the hardware click itself. Calling its
-- script, :Click(), or SetValue from an addon would taint its FrameXML globals.
-- Keep leases outside native frames: their Lua fields and scripts stay owned by
-- Blizzard, while only engine-owned geometry/input state is temporarily moved.
local nativeCheckboxRows, nativeCheckboxOwners = {}, {}
local nativeCheckboxHooks, nativeCheckboxParentHooks = {}, {}
local nativeCheckboxEvents

local function ReleaseNativeCheckbox(binding)
	local button, saved = binding.button, binding.saved
	if not button or not saved or nativeCheckboxOwners[button] ~= binding then return end
	nativeCheckboxOwners[button] = nil
	binding.saved = nil
	if binding.row.box then binding.row.box:UnlockHighlight() end
	button:SetParent(saved.parent)
	button:ClearAllPoints()
	button:SetSize(saved.width, saved.height)
	for _, point in ipairs(saved.points) do button:SetPoint(unpack(point)) end
	button:SetFrameStrata(saved.strata)
	button:SetFrameLevel(saved.level)
	button:SetAlpha(saved.alpha)
	button:SetHitRectInsets(unpack(saved.insets))
	button:EnableMouse(saved.mouse)
	if saved.shown then button:Show() else button:Hide() end
end

local function SyncNativeCheckbox(binding)
	local button, row = binding.button, binding.row
	if not button or nativeCheckboxOwners[button] ~= binding then return end
	button:SetChecked(row._checked)
	-- Native dependency callbacks retain ownership of Enable/Disable. Blocking
	-- mouse input is sufficient for SUI's additional combat/section restrictions.
	button:EnableMouse(not row._disabled and not (InCombatLockdown and InCombatLockdown()))
end

local function AcquireNativeCheckbox(binding)
	local row = binding.row
	if not row:IsVisible() then return end
	local button = _G[binding.name]
	if not button or not button.GetChecked or not button.HookScript then return end
	local previous = nativeCheckboxOwners[button]
	if previous == binding then SyncNativeCheckbox(binding); return end
	if previous then ReleaseNativeCheckbox(previous) end
	local parent = button:GetParent()
	-- The native settings window has priority if both windows are open.
	if parent and parent:IsVisible() then return end
	local saved = {
		parent=parent, width=button:GetWidth(), height=button:GetHeight(),
		strata=button:GetFrameStrata(), level=button:GetFrameLevel(),
		alpha=button:GetAlpha(), shown=button:IsShown(),
		mouse=button:IsMouseEnabled(), points={},
		insets={button:GetHitRectInsets()},
	}
	for i = 1, button:GetNumPoints() do saved.points[i] = {button:GetPoint(i)} end
	binding.button, binding.saved = button, saved
	nativeCheckboxOwners[button] = binding
	if not nativeCheckboxHooks[button] then
		nativeCheckboxHooks[button] = true
		button:HookScript("OnClick", function(self)
			local owner = nativeCheckboxOwners[self]
			if owner then owner.row:Refresh() end
		end)
		button:HookScript("OnEnter", function(self)
			local owner = nativeCheckboxOwners[self]
			if owner and owner.row.box then owner.row.box:LockHighlight() end
		end)
		button:HookScript("OnLeave", function(self)
			local owner = nativeCheckboxOwners[self]
			if owner and owner.row.box then owner.row.box:UnlockHighlight() end
		end)
	end
	if parent and not nativeCheckboxParentHooks[parent] then
		nativeCheckboxParentHooks[parent] = true
		parent:HookScript("OnShow", function(self)
			for _, owner in pairs(nativeCheckboxOwners) do
				if owner.saved and owner.saved.parent == self then ReleaseNativeCheckbox(owner) end
			end
		end)
	end
	button:SetParent(row)
	button:ClearAllPoints()
	button:SetAllPoints(row)
	button:SetFrameStrata(row:GetFrameStrata())
	button:SetFrameLevel(row:GetFrameLevel() + 5)
	button:SetHitRectInsets(0, 0, 0, 0)
	button:SetAlpha(0)
	button:EnableMouse(true)
	SyncNativeCheckbox(binding)
	button:Show()
end

function W:BindNativeCheckbox(row, name)
	if not row or type(name) ~= "string" or name == "" or nativeCheckboxRows[row] then return end
	if not nativeCheckboxEvents then
		nativeCheckboxEvents = CreateFrame("Frame", "SarychUIOptionsNativeCheckboxEvents")
		nativeCheckboxEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
		nativeCheckboxEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
		nativeCheckboxEvents:SetScript("OnEvent", function()
			-- Input closes synchronously; deferred options repaint must not leave
			-- a one-frame window for a native settings click after combat starts.
			for _, owner in pairs(nativeCheckboxOwners) do SyncNativeCheckbox(owner) end
		end)
	end
	local binding = {row=row, name=name}
	nativeCheckboxRows[row] = binding
	-- There is deliberately no addon setter fallback, even if the native control
	-- is absent or currently belongs to another visible instance of this option.
	row:SetScript("OnMouseUp", nil)
	if row.box then
		row.box:SetScript("OnClick", nil)
		row.box:EnableMouse(false)
	end
	local refresh, setDisabled = row.Refresh, row.SetDisabled
	row.Refresh = function(self)
		refresh(self)
		SyncNativeCheckbox(binding)
	end
	row.SetDisabled = function(self, disabled)
		local button = _G[name]
		setDisabled(self, disabled or not (button and button.GetChecked and button.HookScript))
	end
	row:HookScript("OnShow", function() AcquireNativeCheckbox(binding) end)
	row:HookScript("OnEnter", function() AcquireNativeCheckbox(binding) end)
	row:HookScript("OnHide", function() ReleaseNativeCheckbox(binding) end)
	if SUI.OptionsPool then
		SUI.OptionsPool:OnRelease(row, function()
			ReleaseNativeCheckbox(binding)
			if nativeCheckboxRows[row] == binding then nativeCheckboxRows[row] = nil end
		end)
	end
	AcquireNativeCheckbox(binding)
end

function W:Checkbox(parent, text, get, set, tooltipFn, helpIcon, previewKey, indent, soundIcon, separateInlineIcons, fullTooltipFn)
	local leadingSpec, trailingSpec
	if separateInlineIcons and type(text) == "string" then
		local spec, remainder = text:match("^%s*|T([^|]+)|t%s*(.*)$")
		if spec then leadingSpec, text = spec, remainder end
		local plain, spec = text:match("^(.-)%s*|T([^|]+)|t%s*$")
		if spec then text, trailingSpec = plain, spec end
	end
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:13")
    row._suiFullLabel = nil
	row:SetHeight(T.sizes.rowH or 22)
	row:EnableMouse(true)
	row._previewKey = previewKey

	local box = CreateFrame("CheckButton", nil, row, nil, "widgets:14")
	box:SetSize(16, 16)
	box:SetPoint("LEFT", row, "LEFT", tonumber(indent) or 0, 0)
	SUI.WindowChrome:ApplyCheckbox(box, row)
	local inlineIcons
	local function AddInlineIcon(spec)
		if not spec then return end
		local fields = {}
		for field in spec:gmatch("[^:]+") do fields[#fields + 1] = field end
		local icon = row:CreateTexture(nil, "ARTWORK")
		icon:SetTexture(fields[1])
		local height = tonumber(fields[2]) or 16
		local width = tonumber(fields[3]) or height
		icon:SetSize(width, height)
		local texW, texH = tonumber(fields[6]), tonumber(fields[7])
		if texW and texH and texW > 0 and texH > 0 and fields[11] then
			icon:SetTexCoord(tonumber(fields[8]) / texW, tonumber(fields[9]) / texW,
				tonumber(fields[10]) / texH, tonumber(fields[11]) / texH)
		end
		inlineIcons = inlineIcons or {}
		inlineIcons[#inlineIcons + 1] = icon
		return icon
	end

	local label = MakeLabel(row, text)
	local leadingIcon = AddInlineIcon(leadingSpec)
	if leadingIcon then
		leadingIcon:SetPoint("LEFT", box, "RIGHT", 6, 0)
		label:SetPoint("LEFT", leadingIcon, "RIGHT", 5, 0)
	else
		label:SetPoint("LEFT", box, "RIGHT", soundIcon and 26 or 6, 0)
	end
	local trailingIcon = AddInlineIcon(trailingSpec)
	if trailingIcon then
		trailingIcon:SetPoint("LEFT", label, "LEFT", label:GetStringWidth() + 4, 0)
	end
	if soundIcon then
		-- Match the layered speaker/waves indicator used by chat-wheel emotes.
		for _, path in ipairs({"Interface\\COMMON\\VOICECHAT-SPEAKER.BLP", "Interface\\COMMON\\VOICECHAT-ON.BLP"}) do
			local icon = row:CreateTexture(nil, "ARTWORK")
			icon:SetTexture(path)
			icon:SetSize(16, 16)
			icon:SetPoint("LEFT", box, "RIGHT", 6, 0)
		end
	end

	row.box = box
	row.label = label
	row.inlineIcons = inlineIcons
	row._checked = false

	local function ApplyVisual(on)
		row._checked = on and true or false
		SUI.WindowChrome:SetCheckboxState(box, row._checked, row._disabled)
	end

	local function NotifyPreview(value, live)
		W:NotifyOptionPreview(row._previewKey, value, live)
	end

	local function OnEnterControl()
        NotifyPreview(nil, false)
    end

	local function OnLeaveRow()
		HideCooltip()
		local key = row._previewKey
		if key then
			local tipPreview = SUI.ChatTooltipPreview
			if tipPreview and tipPreview.SetActiveKey then
				tipPreview:SetActiveKey(nil)
			end
			local pvpPreview = SUI.FramePvpPreview
			if pvpPreview and pvpPreview.SetActiveKey then
				pvpPreview:SetActiveKey(nil)
			end
			local combatIndPreview = SUI.CombatIndicatorPreview
			if combatIndPreview and combatIndPreview.SetActiveKey then
				combatIndPreview:SetActiveKey(nil)
			end
			local arenaNumPreview = SUI.ArenaNumbersPreview
			if arenaNumPreview and arenaNumPreview.SetActiveKey then
				arenaNumPreview:SetActiveKey(nil)
			end
			local groupTitlesPreview = SUI.ArenaGroupTitlesPreview
			if groupTitlesPreview and groupTitlesPreview.SetActiveKey then
				groupTitlesPreview:SetActiveKey(nil)
			end
		end
	end

	-- Optional help icon next to the title (opt-in via helpIcon / suiHelpIcon).
	-- helpIcon: true | texture path string | { path = "...", color = {r,g,b[,a]} }
	if helpIcon and tooltipFn then
		local help = CreateFrame("Button", nil, row, nil, "widgets:15")
		local helpSize = type(helpIcon) == "table" and tonumber(helpIcon.size) or 14
		helpSize = math.max(1, math.min(helpSize or 14, T.sizes.rowH or 22))
		help:SetSize(helpSize, helpSize)
		help:SetPoint("LEFT", label, "RIGHT", 4, 0)
		help:EnableMouse(true)
		local helpTex = help:CreateTexture(nil, "ARTWORK")
		helpTex:SetAllPoints()
		local helpPath = "Interface\\GossipFrame\\AvailableQuestIcon"
		local helpColor = nil
		if type(helpIcon) == "string" and helpIcon ~= "" then
			helpPath = helpIcon
		elseif type(helpIcon) == "table" then
			if type(helpIcon.path) == "string" and helpIcon.path ~= "" then
				helpPath = helpIcon.path
			end
			if type(helpIcon.color) == "table" then
				helpColor = helpIcon.color
			end
		end
		helpTex:SetTexture(helpPath)
		if helpColor then
			helpTex:SetVertexColor(helpColor[1] or 1, helpColor[2] or 1, helpColor[3] or 1, helpColor[4] or 1)
		end
		if separateInlineIcons then row.helpTexture = helpTex end
		help:SetScript("OnEnter", function(self)
			OnEnterControl()
		end)
		help:SetScript("OnLeave", function()
			OnLeaveRow()
		end)
		row.help = help
	else
		label:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	end

	box:SetScript("OnEnter", OnEnterControl)
	box:SetScript("OnLeave", OnLeaveRow)

	row.Refresh = function(self)
		local v = SafeCall(get)
		ApplyVisual(v and true or false)
	end

	local function Toggle()
		if row._disabled then
			return
		end
		local newVal = not row._checked
		ApplyVisual(newVal)
		SafeCall(set, newVal)
		-- Re-sync from get: set handlers may reject or apply partially.
		row:Refresh()
		NotifyPreview(row._checked, true)
	end

	box:SetScript("OnClick", function()
		Toggle()
	end)

	-- Whole row is clickable (label + padding), not only the 16px box.
	row:SetScript("OnMouseUp", function(self, button)
		if button ~= "LeftButton" or row._disabled then
			return
		end
		-- Ignore if the click landed on the box button (it already handled OnClick).
		if GetMouseFocus() == box then
			return
		end
		Toggle()
	end)

	row.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		T:SetTextColor(label, disabled and "disabled" or "text")
		if self.inlineIcons then
			for _, icon in ipairs(self.inlineIcons) do
				icon:SetAlpha(self._disabled and 0.32 or 1)
				icon:SetDesaturated(self._disabled)
			end
		end
		if self.helpTexture then
			self.helpTexture:SetAlpha(self._disabled and 0.32 or 1)
			self.helpTexture:SetDesaturated(self._disabled)
		end
		-- Embedded color codes and textures ignore the plain text color. Fade
		-- their parent row so rich hotkey labels and help icons follow the checkbox.
		if self.help or (type(text) == "string" and (text:find("|c", 1, true) or text:find("|T", 1, true))) then
			self:SetAlpha(self._disabled and 0.45 or 1)
		end
		self:Refresh()
	end

	row._suiTooltip = fullTooltipFn
	SUI.OptionsTooltip.BindCheckbox(row)
	row:Refresh()
	return row
end

-- A borderless list entry: checkbox/name plus an optional select on its right.
function W:CheckboxSelect(parent, name, get, set, values, selectGet, selectSet, selectHidden)
    local fullLabel = name()
    local row = self:Checkbox(parent, fullLabel, get, set, nil, nil, nil, nil, nil, true)
    row._suiFullLabel = fullLabel
    local dropdown = self:Dropdown(row, "", values, selectGet, selectSet)
    row._suiSelect = dropdown
    local measure = MakeLabel(row, "")
    measure:Hide()
    row.label:SetWordWrap(false)

    local lastWidth, lastHidden, lastText, lastIconSpace, lastFont, lastSize, lastFlags
    local function Layout()
        local width = math.max(80, row:GetWidth() or 80)
        local hidden = selectHidden()
        local icon = row.inlineIcons and row.inlineIcons[1]
        local iconSpace = icon and ((icon:GetWidth() or 16) + 5) or 0
        local full = row._suiFullLabel
        local font, size, flags = measure:GetFont()
        if width == lastWidth and hidden == lastHidden and full == lastText and iconSpace == lastIconSpace
            and font == lastFont and size == lastSize and flags == lastFlags then return end
        lastWidth, lastHidden, lastText, lastIconSpace = width, hidden, full, iconSpace
        lastFont, lastSize, lastFlags = font, size, flags
        local selectWidth = hidden and 0 or math.min(170, math.max(90, width - 100))
        dropdown:ClearAllPoints()
        dropdown:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        dropdown:SetWidth(selectWidth)
        if hidden then dropdown:Hide() else dropdown:Show() end
        local available = math.max(1, width - 22 - iconSpace - (hidden and 0 or selectWidth + 6))
        local _, body = full:match("^(|T.-|t%s*)(.*)$")
        body = body or full
        local text = body
        measure:SetText(text)
        if measure:GetStringWidth() > available then
            repeat
                -- Drop a complete UTF-8 character; the icon is a separate texture.
                body = body:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")
                text = body .. "..."
                measure:SetText(text)
            until body == "" or measure:GetStringWidth() <= available
        end
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", icon or row.box, "RIGHT", icon and 5 or 6, 0)
        row.label:SetWidth(available)
        row.label:SetText(text)
    end
    local refresh, disable = row.Refresh, row.SetDisabled
    row.Refresh = function(self)
        -- Resolve dynamic names only on data refresh, not on each layout pass.
        self._suiFullLabel = name()
        refresh(self)
        dropdown:Refresh()
        Layout()
    end
    row.SetDisabled = function(self, disabled)
        disable(self, disabled)
        self:SetAlpha(disabled and 0.45 or 1)
        if self.inlineIcons then
            for _, icon in ipairs(self.inlineIcons) do
                icon:SetAlpha(disabled and 0.7 or 1)
                icon:SetDesaturated(disabled and true or false)
            end
        end
        dropdown:SetDisabled(disabled)
        -- Checkbox:SetDisabled already calls our Refresh and lays out the row.
    end
    row:SetScript("OnSizeChanged", Layout)
    row:Refresh()
    return row
end

local function ColorPickerNoop() end

local function ClearOwnedColorPicker(picker)
	picker._suiOwner, picker._suiOnHide, picker._suiFinish = nil, nil, nil
	-- Legacy OK calls func unconditionally, even after Hide released its owner.
	-- Keep a closure-free callable; no callback may retain a recycled option row.
	picker.func, picker.opacityFunc, picker.cancelFunc = ColorPickerNoop, nil, nil
	-- Finish the setter (which may open another picker) before retrying.
	if SUI.OptionsCore and SUI.OptionsCore._open and (SUI._pendingOptionsRefresh or SUI._pendingOptionsValueSync) then
		ScheduleFlushAfterEdit()
	end
end

local function InstallColorPickerActions(picker)
	if picker._suiActionsInstalled then return end
	picker._suiActionsInstalled = true
	for _, entry in ipairs({{"ColorPickerOkayButton", false}, {"ColorPickerCancelButton", true}}) do
		local button, cancel = _G[entry[1]], entry[2]
		if button then
			local original = button:GetScript("OnClick")
			button:SetScript("OnClick", function(self, ...)
				if picker._suiFinish then
					picker._suiFinish(cancel)
					if PlaySound then PlaySound("igMainMenuOptionCheckBoxOn") end
				elseif original then
					return original(self, ...)
				end
			end)
		end
	end
	local originalKey = picker:GetScript("OnKeyDown")
	picker:SetScript("OnKeyDown", function(self, key, ...)
		if self._suiFinish and GetBindingFromClick(key) == "TOGGLEGAMEMENU" then
			self._suiFinish(true)
		elseif originalKey then
			return originalKey(self, key, ...)
		end
	end)
	picker:HookScript("OnHide", function(self)
		local fn = self._suiOnHide
		if fn then fn() end
	end)
end

function W:ColorPicker(parent, text, get, set, hasAlpha, tooltipFn, previewKey, resetColor)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:16")
	local released = false
	if SUI.OptionsPool then
		SUI.OptionsPool:OnRelease(row, function()
			released = true
			if ColorPickerFrame and ColorPickerFrame._suiOwner == row then
				ClearOwnedColorPicker(ColorPickerFrame)
				HideUIPanel(ColorPickerFrame)
			end
		end)
	end
	row:SetHeight(T.sizes.rowH or 22)
	row:EnableMouse(true)
	row._hasAlpha = hasAlpha and true or false
	row._previewKey = previewKey

	local label = MakeLabel(row, text)
	label:SetPoint("LEFT", row, "LEFT", 0, 0)
	row.label = label

	local swatch = CreateFrame("Button", nil, row, nil, "widgets:17")
	swatch:SetSize(22, 16)
	swatch:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	T:ApplyFlat(swatch, T.colors.inputBg, T.colors.border)
	local fill = swatch:CreateTexture(nil, "ARTWORK")
	fill:SetPoint("TOPLEFT", 2, -2)
	fill:SetPoint("BOTTOMRIGHT", -2, 2)
	fill:SetTexture("Interface\\Buttons\\WHITE8X8")
	swatch.fill = fill
	row.swatch = swatch

	local function ApplyColor(r, g, b, a)
		if r == nil then r = 1 end
		if g == nil then g = 1 end
		if b == nil then b = 1 end
		if a == nil then a = 1 end
		row._r, row._g, row._b, row._a = r, g, b, a
		fill:SetVertexColor(row._r, row._g, row._b, row._hasAlpha and row._a or 1)
	end

	row.Refresh = function(self)
		local ok, r, g, b, a = pcall(get)
		if not ok or type(r) ~= "number" then
			r, g, b, a = 1, 1, 1, 1
		end
		ApplyColor(r, g, b, a)
	end

	local function NotifyPreview(value, live)
		if row._previewKey then
			W:NotifyOptionPreview(row._previewKey, value, live)
		end
	end

	local function ColorCallback(r, g, b, a, confirmed)
		if released then return end
		if not row._hasAlpha then
			a = 1
		end
		ApplyColor(r, g, b, a)
		if row._previewKey then
			NotifyPreview({ r, g, b, a }, true)
			if not released then SafeCall(set, r, g, b, a) end
		elseif confirmed then
			SafeCall(set, r, g, b, a)
		end
	end

	local reset
	if resetColor then
		reset = W:Button(row, TUI("ui.common.reset"), function()
			if released or row._disabled then return end
			-- Discard any unconfirmed color before committing through the normal setter.
			if ColorPickerFrame and ColorPickerFrame._suiOwner == row then
				ClearOwnedColorPicker(ColorPickerFrame)
				HideUIPanel(ColorPickerFrame)
			end
			ColorCallback(resetColor[1], resetColor[2], resetColor[3], resetColor[4], true)
		end)
		reset:SetHeight(18)
		reset.label:SetFontObject(T.fonts.nav)
		reset:SetWidth(math.ceil(reset.label:GetStringWidth()) + 18)
		reset:SetPoint("RIGHT", swatch, "LEFT", -6, 0)
		label:SetPoint("RIGHT", reset, "LEFT", -8, 0)
		row.resetButton = reset
	end

	swatch:SetScript("OnClick", function()
		if released or row._disabled then return end
		if not ColorPickerFrame then return end
		HideUIPanel(ColorPickerFrame)
		if released then return end
		InstallColorPickerActions(ColorPickerFrame)
		ColorPickerFrame._suiOwner = row
		ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")

		local cr, cg, cb, ca = row._r or 1, row._g or 1, row._b or 1, (row._a == nil) and 1 or row._a
		local initializing = true

		local function CurrentAlpha()
			if row._hasAlpha and OpacitySliderFrame then
				return 1 - (OpacitySliderFrame:GetValue() or 0)
			end
			return 1
		end

		ColorPickerFrame.func = function()
			if released or initializing or ColorPickerFrame._suiOwner ~= row then return end
			local r, g, b = ColorPickerFrame:GetColorRGB()
			ColorCallback(r, g, b, CurrentAlpha(), false)
		end

		ColorPickerFrame.hasOpacity = row._hasAlpha
		if row._hasAlpha then
			ColorPickerFrame.opacity = 1 - (ca or 0)
			ColorPickerFrame.opacityFunc = function()
				if released or initializing or ColorPickerFrame._suiOwner ~= row then return end
				local r, g, b = ColorPickerFrame:GetColorRGB()
				ColorCallback(r, g, b, CurrentAlpha(), false)
			end
		else
			ColorPickerFrame.opacityFunc = nil
		end

		local function Finish(cancel, alreadyHidden)
			if released or ColorPickerFrame._suiOwner ~= row then return end
			local r, g, b = ColorPickerFrame:GetColorRGB()
			local a = CurrentAlpha()
			if cancel then r, g, b, a = cr, cg, cb, ca end
			-- Detach before the setter: it may rebuild/recycle this row or open
			-- another picker. Never clear the new owner's callbacks afterwards.
			ClearOwnedColorPicker(ColorPickerFrame)
			ColorCallback(r, g, b, a, true)
			if not alreadyHidden and ColorPickerFrame.func == ColorPickerNoop then
				HideUIPanel(ColorPickerFrame)
			end
		end
		ColorPickerFrame._suiFinish = Finish
		ColorPickerFrame.cancelFunc = function() Finish(true) end
		ColorPickerFrame._suiOnHide = function() Finish(false, true) end
		ColorPickerFrame:SetColorRGB(cr, cg, cb)
		ShowUIPanel(ColorPickerFrame)
		initializing = false
	end)
	swatch:SetScript("OnEnter", function(self)
		NotifyPreview(nil, false)
	end)
	swatch:SetScript("OnLeave", function()
		HideCooltip()
		if row._previewKey then
			local pvpPreview = SUI.FramePvpPreview
			if pvpPreview and pvpPreview.SetActiveKey then
				pvpPreview:SetActiveKey(nil)
			end
		end
	end)

	row.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		T:SetTextColor(label, disabled and "disabled" or "text")
		if reset then reset:SetDisabled(disabled) end
		local border = disabled and T.colors.disabled or T.colors.border
		T:ApplyFlat(swatch, T.colors.inputBg, border)
	end

	row:Refresh()
	return row
end

function W:Slider(parent, text, minV, maxV, step, get, set, previewKey, tooltipFn, liveApply, getRange)
	minV = tonumber(minV) or 0
	maxV = tonumber(maxV) or 100
	step = tonumber(step) or 1
	if step <= 0 then step = 1 end

	local row = CreateFrame("Frame", nil, parent, nil, "widgets:18")
	if SUI.OptionsPool then
		SUI.OptionsPool:OnRelease(row, function()
			if SUI._optionsSliderDragRow == row then EndOptionsSliderDrag(true) end
		end)
	end
	local hasLabel = text ~= nil and text ~= ""
	row:SetHeight(hasLabel and 34 or 16)
	row._suiValueWidget = true
	row._previewKey = previewKey
	-- Default: ordinary slider - drag applies immediately. Opt out with suiLiveApply=false.
	if liveApply == false then
		row._liveApply = false
	else
		row._liveApply = true
	end

	local label = MakeLabel(row, text)
	label:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	if not hasLabel then label:Hide() end
	local titleWidth = label:GetStringWidth() or 0

	-- The visible value owns its hit rect inside the scroll child. Only
	-- show the native UIParent editor while typing (3.3.5 text clipping).
	local editW = 56
	local ac = T.colors.accent
	local box = CreateFrame("Frame", nil, row, nil, "widgets:19")
	box:SetSize(editW, 16)
	box:EnableMouse(true)
	box:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
	box:SetFrameLevel((row:GetFrameLevel() or 0) + 6)
	T:ApplyFlat(box, T.colors.inputBg, T.colors.borderSoft)
	local valueFS = box:CreateFontString(nil, "OVERLAY", T.fonts.small)
	valueFS:SetPoint("LEFT", box, "LEFT", 2, 0)
	valueFS:SetPoint("RIGHT", box, "RIGHT", -4, 0)
	valueFS:SetJustifyH("RIGHT")
	valueFS:SetWordWrap(false)
	valueFS:SetTextColor(ac[1], ac[2], ac[3], 1)
	row.valueText = valueFS

	label:SetJustifyH("LEFT")
	label:SetWordWrap(false)
	local function PlaceHelpAfterLabel()
		if not hasLabel then return end
		if titleWidth <= 0 then
			label:SetWidth(1000)
			titleWidth = label:GetStringWidth() or 0
		end
		local rowWidth = row:GetWidth() or 0
		local reserve = editW + 6
		local available = rowWidth > reserve and rowWidth - reserve or titleWidth
		label:SetWidth(math.max(1, math.min(titleWidth, available)))
	end

	local edit = CreateFrame("EditBox", nil, UIParent, nil, "widgets:20", row)
	row.edit = edit
	edit:Hide()
	edit:SetFrameStrata("FULLSCREEN_DIALOG")
	edit:SetAutoFocus(false)
	edit:SetFontObject(T.fonts.small)
	edit:SetJustifyH("RIGHT")
	edit:SetTextInsets(2, 4, 0, 0)
	edit:SetNumeric(false)
	edit:SetTextColor(ac[1], ac[2], ac[3], 1)
	-- The FontString shows the idle value; focused editing uses native text and selection.
	if edit.SetHighlightColor then
		edit:SetHighlightColor(ac[1], ac[2], ac[3], 0.25)
	end
	box:SetScript("OnMouseDown", function(_, button)
		if button ~= "LeftButton" or row._disabled or row._dragging or edit:HasFocus() then return end
		edit:ClearAllPoints()
		edit:SetAllPoints(box)
		edit:Show()
		edit:SetFocus()
		if edit:HasFocus() then edit:HighlightText() else edit:Hide() end
	end)

	-- Visual Slider only - native thumb drag on 3.3.5 snaps back when capture
	-- is lost (scroll/parent). All interaction goes through an overlay hit button.
	local slider = CreateFrame("Slider", nil, row, nil, "widgets:21")
	if hasLabel then
		slider:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
	else
		-- A label-free slider shares one compact row with its numeric field.
		slider:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -2)
	end
	slider:SetPoint("RIGHT", box, "LEFT", -6, 0)
	slider:SetHeight(12)
	slider:SetOrientation("HORIZONTAL")
	slider:SetMinMaxValues(minV, maxV)
	slider:SetValueStep(step)
	slider:EnableMouse(false)
	T:ApplyFlat(slider, T.colors.inputBg, T.colors.borderSoft)

	local thumb = slider:CreateTexture(nil, "OVERLAY")
	thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
	thumb:SetSize(8, 14)
	thumb:SetVertexColor(ac[1], ac[2], ac[3], 1)
	slider:SetThumbTexture(thumb)

	local hit = CreateFrame("Button", nil, row, nil, "widgets:22")
	hit:SetAllPoints(slider)
	hit:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
	hit:EnableMouse(true)
	hit:SetFrameLevel((slider:GetFrameLevel() or 0) + 2)

	local function Round(v)
		return floor(v / step + 0.5) * step
	end

	local function RefreshRange()
		if not getRange then return end
		local low, high = getRange()
		if low ~= minV or high ~= maxV then
			minV, maxV = low, high
			slider:SetMinMaxValues(minV, maxV)
		end
	end

	local function Clamp(v)
		RefreshRange()
		if v < minV then return minV end
		if v > maxV then return maxV end
		return v
	end

	local function FormatValue(v)
		-- Avoid long floats like 1.2000000001 for common steps.
		if step >= 1 then
			return tostring(floor(v + 0.00001))
		end
		local s = string.format("%.4f", v):gsub("0+$", ""):gsub("%.$", "")
		return s
	end

	local function NotifyPreview(value, live)
		W:NotifyOptionPreview(row._previewKey, value, live)
	end

	row._pending = nil

	local function SetVisual(v, skipEdit)
		row._suppress = true
		slider:SetValue(v)
		-- Must be AND: never clobber the edit box while the user is typing.
		if not skipEdit and not edit:HasFocus() then
			local text = FormatValue(v)
			edit:SetText(text)
			valueFS:SetText(text)
		end
		row._suppress = nil
	end

	local function ValueFromCursor()
		RefreshRange()
		local x = GetCursorPosition()
		local scale = slider:GetEffectiveScale() or 1
		if scale == 0 then scale = 1 end
		x = x / scale
		local left = slider:GetLeft()
		local width = slider:GetWidth()
		if not left or not width or width <= 0 then
			return row._pending or minV
		end
		local pct = (x - left) / width
		if pct < 0 then pct = 0 elseif pct > 1 then pct = 1 end
		return Clamp(Round(minV + (maxV - minV) * pct))
	end

	row.Refresh = function(self)
		if row._dragging or edit:HasFocus() then
			return
		end
		local v = tonumber(SafeCall(get)) or minV
		v = Clamp(Round(v))
		SetVisual(v)
	end

	local function ClearInput()
		row._externalSync = true
		if edit:HasFocus() then edit:ClearFocus() end
		row._externalSync = nil
	end

	row.RefreshExternal = function(self)
		ClearInput()
		local v = tonumber(SafeCall(get)) or minV
		v = Clamp(Round(v))
		SetVisual(v)
	end

	local function IsIncompleteNumber(raw)
		if not raw or raw == "" then
			return true
		end
		-- Allow typing "-", "-.", ".", "514." before the value is complete.
		return raw:match("^[%-]?%.?$") ~= nil or raw:match("^[%-]?%d+%.$") ~= nil
	end

	local function CommitTyped()
		if row._committing or row._dragging then return end
		row._committing = true
		local raw = edit:GetText()
		raw = raw and raw:gsub(",", ".") or ""
		raw = raw:gsub("%s+", "")
		if IsIncompleteNumber(raw) then
			-- Focus lost on incomplete input -> revert, do not fight the user mid-type.
			local v = tonumber(SafeCall(get)) or minV
			v = Clamp(Round(v))
			edit:SetText(FormatValue(v))
			row._committing = nil
			return
		end
		local n = tonumber(raw)
		if not n then
			local v = tonumber(SafeCall(get)) or minV
			v = Clamp(Round(v))
			edit:SetText(FormatValue(v))
			row._committing = nil
			return
		end
		n = Clamp(Round(n))
		edit:SetText(FormatValue(n))
		SetVisual(n, true)
		SafeCall(set, n)
		row._committing = nil
	end

	local function StopDrag(closing)
		if not row._dragging then
			EndOptionsSliderDrag()
			return
		end
		local v = row._pending
		row._pending = nil
		row._dragging = nil
		row._liveDirty = nil
		EndOptionsSliderDrag(closing)
		if v ~= nil then
			SafeCall(set, v)
		end
	end

	-- Ordinary slider: thumb -> preview every step; set() ~30/sec so heavy
	-- ApplySettings cannot stall the drag. Final set() always runs on mouse-up.
	local LIVE_APPLY_INTERVAL = 0.03
	local function LiveApplyPending()
		if not row._liveApply or row._pending == nil then return end
		local now = GetTime()
		if row._lastLiveAt and (now - row._lastLiveAt) < LIVE_APPLY_INTERVAL then
			row._liveDirty = true
			return
		end
		row._lastLiveAt = now
		row._liveDirty = nil
		SafeCall(set, row._pending)
	end

	local function ApplyDragValue(v)
		if v == nil then return end
		if row._pending == v then
			return
		end
		SetVisual(v)
		row._pending = v
		NotifyPreview(v, true)
		if row._liveApply then
			LiveApplyPending()
		end
	end

	local function DragOnUpdate()
		if not row._dragging then
			return
		end
		ApplyDragValue(ValueFromCursor())
		-- Flush throttled set() so the real frame keeps up while dragging.
		if row._liveApply and row._liveDirty then
			LiveApplyPending()
		end
	end

	-- RegisterForDrag -> OnDragStop fires on release even outside the hit rect.
	hit:RegisterForDrag("LeftButton")
	hit:SetScript("OnMouseDown", function(_, button)
		if row._disabled or button ~= "LeftButton" then return end
		if edit:HasFocus() then
			edit:ClearFocus()
		end
		row._dragging = true
		ApplyDragValue(ValueFromCursor())
		BeginOptionsSliderDrag(row, DragOnUpdate, StopDrag)
	end)
	hit:SetScript("OnMouseUp", function(_, button)
		if button and button ~= "LeftButton" then return end
		StopDrag()
	end)
	hit:SetScript("OnDragStop", function()
		StopDrag()
	end)
	-- Do NOT StopDrag on OnHide: live-apply set() can reflow/hide parents for a
	-- frame and was aborting the drag while LMB was still held.

	local function NotifyPreviewEnter()
		if row._dragging and row._pending ~= nil then
			NotifyPreview(row._pending, true)
		else
			NotifyPreview(nil, false)
		end
	end
	hit:SetScript("OnEnter", NotifyPreviewEnter)

	-- Native OnValueChanged is unused for input (mouse disabled); keep guard anyway.
	slider:SetScript("OnValueChanged", function()
		-- no-op: visuals are driven only by SetVisual / Refresh
	end)

	edit:SetScript("OnEditFocusGained", function()
		valueFS:Hide()
		BeginOptionsTextEdit()
	end)
	edit:SetScript("OnEnterPressed", function()
		CommitTyped()
		ClearInput()
	end)
	edit:SetScript("OnEditFocusLost", function()
		if not row._externalSync and not (row._disabled or row._committing or row._dragging) then
			CommitTyped()
		end
		edit:Hide()
		valueFS:SetText(edit:GetText())
		valueFS:Show()
		EndOptionsTextEdit()
	end)
	edit:SetScript("OnEscapePressed", function(self)
		if row._dragging then return end
		local v = tonumber(SafeCall(get)) or minV
		v = Clamp(Round(v))
		edit:SetText(FormatValue(v))
		ClearInput()
	end)

	row.SetDisabled = function(self, disabled)
		self._disabled = disabled
		box:EnableMouse(not disabled)
		if disabled then
			if edit:HasFocus() then self:RefreshExternal() end
			if row._dragging then
				StopDrag()
			end
			hit:Disable()
			SetEditBoxEnabled(edit, false)
			T:SetTextColor(label, "disabled")
			valueFS:SetTextColor(0.45, 0.45, 0.45, 1)
		else
			hit:Enable()
			SetEditBoxEnabled(edit, true)
			T:SetTextColor(label, "text")
			valueFS:SetTextColor(ac[1], ac[2], ac[3], 1)
		end
	end

	local function RefreshShownValue()
		if row._dragging or edit:HasFocus() or row._sizing then return end
		row._sizing = true
		row:Refresh()
		row._sizing = nil
	end
	-- Re-read the current setting after a retained page becomes visible.
	row:SetScript("OnSizeChanged", function(_, width)
		if not width or width < 20 then return end
		PlaceHelpAfterLabel()
		RefreshShownValue()
	end)
	row:SetScript("OnShow", function()
		PlaceHelpAfterLabel()
		RefreshShownValue()
	end)
	row:SetScript("OnHide", function()
		ClearInput()
		edit:Hide()
	end)
	PlaceHelpAfterLabel()
	row:Refresh()
	return row
end

-- Header filter stays mounted as the inline tab contents change underneath.
function W:TabFilter(parent, placeholder, get, change)
	local edit = CreateFrame("EditBox", nil, parent, nil, "widgets:tabFilter")
	edit:SetSize(174, 16)
	edit:SetAutoFocus(false)
	edit:SetFontObject(T.fonts.normal)
	edit:SetMaxLetters(80)
	edit:SetAltArrowKeyMode(false)
	edit:SetTextInsets(24, 21, 0, 0)
	T:ApplyFlat(edit, T.colors.inputBg, T.colors.borderSoft)
	edit:SetBackdropBorderColor(0, 0, 0, 0)
	local icon = edit:CreateTexture(nil, "ARTWORK")
	icon:SetTexture([[Interface\Common\UI-Searchbox-Icon]])
	icon:SetSize(12, 12)
	icon:SetPoint("LEFT", 6, 0)
	local line = edit:CreateTexture(nil, "OVERLAY")
	line:SetTexture(T.textures.flat)
	line:SetHeight(1)
	line:SetPoint("BOTTOMLEFT", 3, 0)
	line:SetPoint("BOTTOMRIGHT", -3, 0)
	local hint = MakeLabel(edit, placeholder)
	hint:SetPoint("LEFT", 24, 0)
	T:SetTextColor(hint, "textDim")
	local clear = CreateFrame("Button", nil, edit, nil, "widgets:tabFilterClear")
	clear:SetSize(20, 16)
	clear:SetPoint("RIGHT", -1, 0)
	local cross = MakeLabel(clear, "X")
	cross:SetPoint("CENTER")
	cross:SetAlpha(.45)
	local focused, hovered
	local function Paint()
		local active = focused or edit:GetText() ~= ""
		line:SetVertexColor(unpack(active and T.colors.accent or T.colors.textDim))
		line:SetAlpha(active and .75 or (hovered and .4 or .16))
		icon:SetVertexColor(unpack(focused and T.colors.text or T.colors.textDim))
		if not focused and edit:GetText() == "" then hint:Show() else hint:Hide() end
	end
	local function Update()
		local value = edit:GetText() or ""
		if value == "" then clear:Hide() else clear:Show() end
		Paint()
		if value ~= get() then change(value) end
	end
	edit:SetText(get() or "")
	Update()
	edit:SetScript("OnTextChanged", Update)
	edit:SetScript("OnEnter", function() hovered = true; Paint() end)
	edit:SetScript("OnLeave", function() hovered = false; Paint() end)
	edit:SetScript("OnEditFocusGained", function()
		focused = true
		SUI.WindowChrome:WatchOutsideClick(edit)
		Paint()
		BeginOptionsTextEdit()
	end)
	edit:SetScript("OnEditFocusLost", function()
		edit:SetScript("OnUpdate", nil)
		focused = false
		Paint()
		EndOptionsTextEdit()
	end)
	edit:SetScript("OnHide", function() if focused then edit:ClearFocus() end end)
	edit:SetScript("OnEnterPressed", function() edit:ClearFocus() end)
	edit:SetScript("OnEscapePressed", function() edit:SetText(""); edit:ClearFocus() end)
	clear:SetScript("OnEnter", function() cross:SetAlpha(.95) end)
	local function DimCross() cross:SetAlpha(.45) end
	clear:SetScript("OnLeave", DimCross)
	clear:SetScript("OnHide", DimCross)
	clear:SetScript("OnClick", function() edit:SetText(""); edit:SetFocus() end)
	return edit
end

function W:Input(parent, text, get, set)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:23")
	row:SetHeight(34)

	local label = MakeLabel(row, text)
	label:SetPoint("TOPLEFT", 0, 0)

	local edit = CreateFrame("EditBox", nil, row, nil, "widgets:24")
	edit:SetAutoFocus(false)
	edit:SetHeight(T.sizes.controlH or 20)
	edit:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
	edit:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	edit:SetFontObject(T.fonts.normal)
	T:ApplyFlat(edit, T.colors.inputBg, T.colors.borderSoft)
	edit:SetTextInsets(6, 6, 0, 0)

	row.Refresh = function(self)
		if edit:HasFocus() then
			return
		end
		local v = SafeCall(get)
		edit:SetText(v ~= nil and tostring(v) or "")
	end

	local function Commit()
		SafeCall(set, edit:GetText())
		edit:ClearFocus()
	end

	edit:SetScript("OnEditFocusGained", function()
		BeginOptionsTextEdit()
	end)
	edit:SetScript("OnEnterPressed", Commit)
	edit:SetScript("OnEditFocusLost", function()
		EndOptionsTextEdit()
	end)
	edit:SetScript("OnEscapePressed", function(self)
		row:Refresh()
		self:ClearFocus()
	end)

	row.SetDisabled = function(self, disabled)
		SetEditBoxEnabled(edit, not disabled)
		T:SetTextColor(label, disabled and "disabled" or "text")
	end

	row:Refresh()
	return row
end

-- Details-like create profile: edit box + Save button on the same row.
-- Empty/nil text -> single-line input + button (no label above).
-- clearOnSave (default true): wipe the box after commit (add-to-list / new name).
-- Pass false to keep/show the saved value (settings fields with OK).
function W:InputWithButton(parent, text, buttonText, get, set, clearOnSave)
	if clearOnSave == nil then clearOnSave = true end
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:25")
	local hasLabel = type(text) == "string" and text:gsub("%s+", "") ~= ""

	local label
	if hasLabel then
		row:SetHeight(34)
		label = MakeLabel(row, text)
		label:SetPoint("TOPLEFT", 0, 0)
	else
		row:SetHeight(T.sizes.controlH or 20)
	end

	local btnW = 90
	local btn = CreateFrame("Button", nil, row, nil, "widgets:26")
	btn:SetHeight(T.sizes.controlH or 20)
	btn:SetWidth(btnW)
	T:ApplyFlat(btn, T.colors.buttonBg, T.colors.borderSoft)
	local btnLabel = MakeLabel(btn, buttonText or TUI("ui.options_4864057d62"), T.fonts.normal)
	btnLabel:SetPoint("CENTER")
	btn.label = btnLabel
	function row:SetLabels(labelText, actionText)
		if label then label:SetText(labelText) end
		btnLabel:SetText(actionText)
	end

	local edit = CreateFrame("EditBox", nil, row, nil, "widgets:27")
	edit:SetAutoFocus(false)
	edit:SetHeight(T.sizes.controlH or 20)
	if hasLabel then
		edit:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
	else
		edit:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	end
	edit:SetPoint("RIGHT", row, "RIGHT", -(btnW + 4), 0)
	edit:SetFontObject(T.fonts.normal)
	T:ApplyFlat(edit, T.colors.inputBg, T.colors.borderSoft)
	edit:SetTextInsets(6, 6, 0, 0)

	btn:SetPoint("LEFT", edit, "RIGHT", 4, 0)
	btn:SetPoint("TOP", edit, "TOP", 0, 0)

	row.Refresh = function(self)
		if edit:HasFocus() then
			return
		end
		local v = SafeCall(get)
		edit:SetText(v ~= nil and tostring(v) or "")
	end

	local function Commit()
		local value = edit:GetText()
		SUI._optionsTextEditing = nil
		SafeCall(set, value)
		if clearOnSave then
			edit:SetText("")
		else
			row:Refresh()
		end
		edit:ClearFocus()
	end

	btn:SetScript("OnEnter", function(self)
		if self._disabled then return end
		T:ApplyFlat(self, T.colors.buttonHover, T.colors.accent)
	end)
	btn:SetScript("OnLeave", function(self)
		T:ApplyFlat(self, T.colors.buttonBg, T.colors.borderSoft)
	end)
	btn:SetScript("OnClick", function(self)
		if self._disabled then return end
		Commit()
	end)

	edit:SetScript("OnEditFocusGained", function()
		BeginOptionsTextEdit()
	end)
	edit:SetScript("OnEnterPressed", Commit)
	edit:SetScript("OnEditFocusLost", function()
		EndOptionsTextEdit()
	end)
	edit:SetScript("OnEscapePressed", function(self)
		row:Refresh()
		self:ClearFocus()
	end)

	row.SetDisabled = function(self, disabled)
		if disabled then
			SetEditBoxEnabled(edit, false)
			btn._disabled = true
			T:SetTextColor(btn.label, "disabled")
		else
			SetEditBoxEnabled(edit, true)
			btn._disabled = false
			T:SetTextColor(btn.label, "text")
		end
		if label then
			T:SetTextColor(label, disabled and "disabled" or "text")
		end
	end

	row:Refresh()
	return row
end

-- Two independent drafts committed together by one button (empty fields allowed).
function W:PairedInputWithButton(parent, text, secondText, get, set)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:28")
	row:SetHeight(36)
	local firstLabel, secondLabel = MakeLabel(row, text), MakeLabel(row, secondText)
	local first, second = CreateFrame("EditBox", nil, row, nil, "widgets:29"), CreateFrame("EditBox", nil, row, nil, "widgets:30")
	local button = CreateFrame("Button", nil, row, nil, "widgets:31")
	row.inputs, row.button = {first, second}, button
	firstLabel:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	first:SetPoint("TOPLEFT", firstLabel, "BOTTOMLEFT", 0, -2)
	second:SetPoint("LEFT", first, "RIGHT", 8, 0)
	secondLabel:SetPoint("BOTTOMLEFT", second, "TOPLEFT", 0, 2)
	button:SetPoint("LEFT", second, "RIGHT", 8, 0)
	button:SetHeight(T.sizes.controlH or 20)
	T:ApplyFlat(button, T.colors.buttonBg, T.colors.borderSoft)
	local savedText = TUI("ui.options.saved")
	button.label = MakeLabel(button, savedText, T.fonts.normal)
	local buttonWidth = math.max(46, button.label:GetStringWidth() + 16)
	button:SetWidth(buttonWidth)
	button.label:SetText("OK")
	button.label:SetPoint("CENTER")
	local dirty, disabled = false, false
	function row:Refresh()
		if dirty or first:HasFocus() or second:HasFocus() then return end
		local values = SafeCall(get) or {}
		first:SetText(values[1] or "")
		second:SetText(values[2] or "")
	end
	local function Commit()
		if disabled then return end
		local values = {first:GetText(), second:GetText()}
		SafeCall(set, values)
		dirty = false
		first:ClearFocus(); second:ClearFocus()
		row:Refresh()
		button.label:SetText(savedText)
		row.savedRemaining = 1
		row:SetScript("OnUpdate", function(self, elapsed)
			self.savedRemaining = self.savedRemaining - elapsed
			if self.savedRemaining <= 0 then
				button.label:SetText("OK")
				self:SetScript("OnUpdate", nil)
			end
		end)
	end
	for _, edit in ipairs(row.inputs) do
		edit:SetAutoFocus(false)
		edit:SetHeight(T.sizes.controlH or 20)
		edit:SetFontObject(T.fonts.normal)
		edit:SetTextInsets(6, 6, 0, 0)
		T:ApplyFlat(edit, T.colors.inputBg, T.colors.borderSoft)
		edit:SetScript("OnTextChanged", function(_, user) if user then dirty = true end end)
		edit:SetScript("OnEditFocusGained", BeginOptionsTextEdit)
		edit:SetScript("OnEditFocusLost", EndOptionsTextEdit)
		edit:SetScript("OnEnterPressed", Commit)
		edit:SetScript("OnTabPressed", function(self)
			self:ClearFocus()
			if self == first then second:SetFocus() else first:SetFocus() end
		end)
		edit:SetScript("OnEscapePressed", function()
			first:ClearFocus(); second:ClearFocus(); dirty = false; row:Refresh()
		end)
	end
	button:SetScript("OnClick", Commit)
	row:SetScript("OnHide", function(self)
		self:SetScript("OnUpdate", nil)
		button.label:SetText("OK")
	end)
	button:SetScript("OnEnter", function()
		if not disabled then T:ApplyFlat(button, T.colors.buttonHover, T.colors.accent) end
	end)
	button:SetScript("OnLeave", function() T:ApplyFlat(button, T.colors.buttonBg, T.colors.borderSoft) end)
	function row:SetDisabled(value)
		disabled = value and true or false
		for _, edit in ipairs(self.inputs) do SetEditBoxEnabled(edit, not disabled) end
		for _, label in ipairs({firstLabel, secondLabel, button.label}) do
			T:SetTextColor(label, disabled and "disabled" or "text")
		end
	end
	row:SetScript("OnSizeChanged", function(self)
		local available = math.max(40, self:GetWidth() - buttonWidth - 16)
		first:SetWidth(available * .65)
		second:SetWidth(available * .35)
	end)
	row:Refresh()
	return row
end

-- Simple dropdown: button + floating list (UIParent).
local openDropdown

function W:IsDropdownOpen()
	return openDropdown ~= nil and openDropdown.list and openDropdown.list:IsShown()
end

local dropdownRefreshQueue = {}
local dropdownRefreshFrame
local function RunDropdownRefresh(self)
    local pending = dropdownRefreshQueue
    dropdownRefreshQueue = {}
    self:SetScript("OnUpdate", nil)
    for _, request in ipairs(pending) do
        local core = request.core
        if core._open and not W:IsDropdownOpen() then
            SUI._pendingOptionsRefresh = nil
            -- A full refresh (e.g. locale switch) must remain full after the
            -- list closes, even if its setter already rebuilt navigation.
            local refresh = request.full and core.Refresh or core.SmartRefresh or core.Refresh
            SafeCall(refresh, core)
        end
    end
end

local function FlushDeferredOptionsRefresh()
	local OC = SUI.OptionsCore
	if not OC then
		return
	end
	-- A set() made from the open list defers its refresh; closing is the retry point.
	if not OC._refreshAfterDropdown and not SUI._pendingOptionsRefresh then
		return
	end
	local fullRefresh = OC._refreshAfterDropdown and true or false
	OC._refreshAfterDropdown = nil
	if OC._open then
		-- Next frame: avoid re-entrancy from ClearContent -> CloseOpenDropdown.
		dropdownRefreshFrame = dropdownRefreshFrame or CreateFrame("Frame", nil, nil, nil, "widgets:32")
		local queued
		for _, request in ipairs(dropdownRefreshQueue) do
			if request.core == OC then queued = request; break end
		end
		if queued then
			queued.full = queued.full or fullRefresh
		else
			dropdownRefreshQueue[#dropdownRefreshQueue + 1] = { core = OC, full = fullRefresh }
		end
		dropdownRefreshFrame:SetScript("OnUpdate", RunDropdownRefresh)
	end
end

local function OpenDropdownList(row, list, anchor)
	W:CloseOpenDropdown({ suppressRefresh = true })
	if not list or not anchor then
		return false
	end
    -- The popup lives on UIParent, so hiding its owner does not hide it.
    -- Release it before the next page measures its controls.
    if not row._suiDropdownHideHook then
        row._suiDropdownHideHook = true
        row:HookScript("OnHide", function(self)
            if openDropdown == self then W:CloseOpenDropdown() end
        end)
    end
	list:SetParent(UIParent)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetFrameLevel(500)
	list:ClearAllPoints()
	-- Open upwards when there is not enough room below the anchor.
	local bottom = anchor:GetBottom()
	local scale = anchor:GetEffectiveScale() / UIParent:GetEffectiveScale()
	if bottom and bottom * scale < list:GetHeight() + 8 then
		list:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 2)
	else
		list:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
	end
	local w = anchor:GetWidth() or 0
	if w < 40 then
		w = (T.sizes and T.sizes.controlMaxW) or 320
	end
	list:SetWidth(w)
	list:Show()
	list:Raise()
	openDropdown = row
	return true
end

function W:CloseOpenDropdown(opts)
	opts = opts or {}
	if openDropdown then
		if openDropdown.list then
			openDropdown.list:Hide()
			openDropdown.list:SetScript("OnUpdate", nil)
		end
		openDropdown = nil
	end
	-- ClearContent already rebuilds the page - don't schedule another Refresh.
	if opts.fromClearContent then
		if SUI.OptionsCore then
			SUI.OptionsCore._refreshAfterDropdown = nil
		end
		return
	end
	if opts.suppressRefresh then return end
	FlushDeferredOptionsRefresh()
end

-- One-row: select (left) + edit box + action button (right).
function W:SelectInputButton(parent, selectLabel, valuesFn, getType, setType, inputLabel, getInput, setInput, buttonText, onDraft, inputSearch)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:33")
	row:SetHeight(40)

	local typeW = 150
	local btnW = 90
	local gap = 6

	-- Keep the selector's scrolling popup independent of the spell results.
	local selector
	if valuesFn then
		selector = self:Dropdown(row, selectLabel or TUI("ui.type_d4a6795c"), valuesFn, getType, setType)
		selector:SetWidth(typeW)
		selector:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
		selector.btn:SetHeight(T.sizes.controlH or 20)
		row.selector = selector
	end

	local idLabel = MakeLabel(row, inputLabel or "ID")

	local addBtn = CreateFrame("Button", nil, row, nil, "widgets:35")
	addBtn:SetHeight(T.sizes.controlH or 20)
	addBtn:SetWidth(btnW)
	T:ApplyFlat(addBtn, T.colors.buttonBg, T.colors.borderSoft)
	local addLabel = MakeLabel(addBtn, buttonText or TUI("ui.options_559a87f7cc"), T.fonts.normal)
	addLabel:SetPoint("CENTER")
	addBtn.label = addLabel

	local edit = CreateFrame("EditBox", nil, row, nil, "widgets:36")
	edit:SetAutoFocus(false)
	edit:SetHeight(T.sizes.controlH or 20)
	if selector then
		edit:SetPoint("TOPLEFT", selector.btn, "TOPRIGHT", gap, 0)
	else
		idLabel:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
		edit:SetPoint("TOPLEFT", idLabel, "BOTTOMLEFT", 0, -2)
	end
	edit:SetPoint("RIGHT", row, "RIGHT", -(btnW + gap), 0)
	edit:SetFontObject(T.fonts.normal)
	T:ApplyFlat(edit, T.colors.inputBg, T.colors.borderSoft)
	edit:SetTextInsets(6, 6, 0, 0)

	addBtn:SetPoint("LEFT", edit, "RIGHT", gap, 0)
	addBtn:SetPoint("TOP", edit, "TOP", 0, 0)

	if selector then idLabel:SetPoint("BOTTOMLEFT", edit, "TOPLEFT", 0, 2) end

	local list = CreateFrame("Frame", nil, UIParent, nil, "widgets:37", row)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetFrameLevel(60)
	list:SetWidth(typeW)
	T:ApplyFlat(list, T.colors.dropdownBg or T.colors.navBg, T.colors.accent)
	list:Hide()
	list:EnableMouse(true)

	local function CloseList()
		W:CloseOpenDropdown()
	end

	local function ShowChoices(anchor, keys, label, choose, limit)
		local offset = 0
		limit = limit or 8
		local function Paint()
			local y = -4
			list._items = list._items or {}
			for _, item in ipairs(list._items) do
				item:Hide()
			end
			for i = 1, math.min(#keys - offset, limit) do
				local key = keys[offset + i]
				local item = list._items[i]
				if not item then
					item = CreateFrame("Button", nil, list, nil, "widgets:38")
					item:SetHeight(20)
					local fs = MakeLabel(item, "", T.fonts.small)
					fs:SetPoint("LEFT", 4, 0)
					fs:SetPoint("RIGHT", -4, 0)
					item.label = fs
					list._items[i] = item
				end
				item:ClearAllPoints()
				item:SetPoint("TOPLEFT", 4, y)
				item:SetPoint("TOPRIGHT", -4, y)
				item.label:SetText(label(key))
				item._value = key
				EnsureDropdownItemHighlight(item):Hide()
				item:SetScript("OnEnter", DropdownItem_OnEnter)
				item:SetScript("OnLeave", DropdownItem_OnLeave)
				item:SetScript("OnClick", function(self)
					local value = self._value
					CloseList()
					choose(value)
				end)
				item:Show()
				y = y - 20
			end
			list:SetHeight(math.max(28, -y + 4))
		end
		list:EnableMouseWheel(#keys > limit)
		list:SetScript("OnMouseWheel", #keys > limit and function(_, delta)
			offset = math.max(0, math.min(#keys - limit, offset - delta))
			Paint()
		end or nil)
		Paint()
		OpenDropdownList(row, list, anchor)
	end

	local lookup = inputSearch and inputSearch()
	local step, results, requested, submitted
	local function StopLookup()
		if step then addLabel:SetText(buttonText or TUI("ui.options_559a87f7cc")) end
		row:SetScript("OnUpdate", nil)
		step, results, requested, submitted = nil, nil, nil, nil
		if openDropdown == row then CloseList() end
	end

	if selector then
		local openSelector = selector.btn:GetScript("OnClick")
		selector.btn:SetScript("OnClick", function(self, ...)
			if row._disabled then return end
			StopLookup()
			openSelector(self, ...)
		end)
	end

	row.edit = edit

	row.Refresh = function(self)
		if selector then selector:Refresh() end
		if edit:HasFocus() then
			return
		end
		local v = row._draft
		if v == nil then
			v = SafeCall(getInput)
		end
		edit:SetText(v ~= nil and tostring(v) or "")
	end

	local function RememberDraft(text)
		row._draft = text or ""
		if type(onDraft) == "function" then
			SafeCall(onDraft, row._draft)
		end
	end

	local function Save(value)
		StopLookup()
		row._draft = nil
		SUI._optionsTextEditing = nil
		edit:SetText("")
		edit:ClearFocus()
		SafeCall(setInput, tostring(value))
	end

	local function Pick(found, key)
		local text = found.draft and found.draft(key) or tostring(key)
		StopLookup()
		RememberDraft(text)
		edit:SetText(text)
		edit:ClearFocus()
	end

	local function Suggestions(found)
		ShowChoices(edit, found.keys, found.label, function(key) Pick(found, key) end, 8)
	end

	local function ShowResults()
		if submitted and results.choice then
			if submitted == "add" then return Save(results.choice) end
			return Pick(results, results.choice)
		end
		submitted = nil
		if #results.keys == 0 then
			ShowChoices(edit, {false}, function() return TUI("ui.search.empty") end, function() end)
		else
			Suggestions(results)
		end
	end

	local function SearchInput(text, submit)
		if requested == text then
			submitted = submit
			if results then ShowResults() end
			return true
		end
		StopLookup()
		step = lookup(text)
		if not step then return false end
		requested, submitted = text, submit
		local delay, loading = 0.15, false
		row:SetScript("OnUpdate", function(self, elapsed)
			delay = delay - elapsed
			if delay > 0 and not submitted then return end
			if not submitted and not edit:HasFocus() then return StopLookup() end
			local quick
			results, quick = step()
			if quick then Suggestions(quick) end
			if not results then
				if not loading then
					loading = true
					addLabel:SetText(TUI("ui.search.loading"))
				end
				return
			end
			addLabel:SetText(buttonText or TUI("ui.options_559a87f7cc"))
			self:SetScript("OnUpdate", nil)
			step = nil
			ShowResults()
		end)
		return true
	end

	local function Commit()
		local value = edit:GetText()
		if lookup and SearchInput(value, "add") then return end
		Save(value)
	end

	if lookup then row:HookScript("OnHide", StopLookup) end
	edit:SetScript("OnTextChanged", function(self, userInput)
		if not userInput then
			return
		end
		RememberDraft(self:GetText())
		if lookup then SearchInput(self:GetText(), false) end
	end)
	edit:SetScript("OnEditFocusGained", function()
		BeginOptionsTextEdit()
	end)
	edit:SetScript("OnEditFocusLost", function()
		RememberDraft(edit:GetText())
		EndOptionsTextEdit()
	end)

	addBtn:SetScript("OnEnter", function(self)
		if self._disabled then return end
		T:ApplyFlat(self, T.colors.buttonHover, T.colors.accent)
	end)
	addBtn:SetScript("OnLeave", function(self)
		T:ApplyFlat(self, T.colors.buttonBg, T.colors.borderSoft)
	end)
	addBtn:SetScript("OnClick", function(self)
		if self._disabled then return end
		Commit()
	end)
	edit:SetScript("OnEnterPressed", function(self)
		if not lookup then return Commit() end
		if not SearchInput(self:GetText(), "pick") then self:ClearFocus() end
	end)
	edit:SetScript("OnEscapePressed", function(self)
		StopLookup()
		row._draft = nil
		local v = SafeCall(getInput)
		edit:SetText(v ~= nil and tostring(v) or "")
		self:ClearFocus()
	end)

	row.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		if disabled then
			StopLookup()
			SetEditBoxEnabled(edit, false)
			addBtn._disabled = true
			T:SetTextColor(addLabel, "disabled")
		else
			SetEditBoxEnabled(edit, true)
			addBtn._disabled = false
			T:SetTextColor(addLabel, "text")
		end
		if selector then selector:SetDisabled(disabled) end
	end

	row.list = list
	row:Refresh()
	return row
end

local activeKeybinding

local ignoreKeys = {
	["BUTTON1"] = true,
	["BUTTON2"] = true,
	["UNKNOWN"] = true,
	["LSHIFT"] = true,
	["LCTRL"] = true,
	["LALT"] = true,
	["RSHIFT"] = true,
	["RCTRL"] = true,
	["RALT"] = true,
}

local function CancelKeybindingCapture(row)
	if not row then return end
	row.waitingForKey = nil
	if row._watchModifier then
		row.button:UnregisterEvent("MODIFIER_STATE_CHANGED")
		row._watchModifier = nil
	end
	if row.button then
		row.button:EnableKeyboard(false)
		if row.button.UnlockHighlight then
			row.button:UnlockHighlight()
		end
	end
	if row.msgframe then
		row.msgframe:Hide()
	end
	if activeKeybinding == row then
		activeKeybinding = nil
	end
end

function W:CancelActiveKeybinding()
	if activeKeybinding then
		CancelKeybindingCapture(activeKeybinding)
	end
end

function W:Keybinding(parent, text, get, set, tooltipFn, singleKey)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:39")
	local hasLabel = type(text) == "string" and text ~= ""
	row:SetHeight(hasLabel and 44 or 24)
	row.type = "Keybinding"

	local label
	if hasLabel then
		label = MakeLabel(row, text)
		label:SetPoint("TOPLEFT", 0, 0)
		label:SetPoint("TOPRIGHT", 0, 0)
		label:SetJustifyH("LEFT")
	end
	row.label = label

	local button = CreateFrame("Button", nil, row, nil, "widgets:40")
	button:SetHeight(24)
	if label then
		button:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
	else
		button:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	end
	button:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	T:ApplyFlat(button, T.colors.buttonBg, T.colors.borderSoft)
	button:EnableMouse(true)
	button:RegisterForClicks("AnyDown")
	button:EnableKeyboard(false)

	local btnText = MakeLabel(button, "")
	btnText:SetPoint("LEFT", 8, 0)
	btnText:SetPoint("RIGHT", -8, 0)
	btnText:SetJustifyH("CENTER")
	button.label = btnText
	row.button = button

	local msgframe = CreateFrame("Frame", nil, UIParent, nil, "widgets:41", row)
	msgframe:SetHeight(30)
	msgframe:SetFrameStrata("FULLSCREEN_DIALOG")
	msgframe:SetFrameLevel(1000)
	T:ApplyFlat(msgframe, { 0, 0, 0, 0.92 }, T.colors.borderSoft)
	local msg = MakeLabel(msgframe, TUI("ui.options_c80378b10a"))
	msg:SetPoint("LEFT", 8, 0)
	msg:SetPoint("RIGHT", -8, 0)
	msgframe.msg = msg
	msgframe:Hide()
	row.msgframe = msgframe

	local function FormatKey(key)
		if not key or key == "" then
			return TUI("ui.options_bd93263625")
		end
		return tostring(key)
	end

	local function ApplyKeyVisual(key)
		local shown = FormatKey(key)
		btnText:SetText(shown)
		if not key or key == "" then
			T:SetTextColor(btnText, "textDim")
		else
			T:SetTextColor(btnText, "text")
		end
	end

	local function FinishCapture(keyPressed)
		CancelKeybindingCapture(row)
		if row._disabled then return end
		ApplyKeyVisual(keyPressed)
		if set then
			set(keyPressed ~= "" and keyPressed or nil)
		end
	end

	local function OnKeyDown(_, key)
		if not row.waitingForKey then return end
		if singleKey then
			if key == "UNKNOWN" or key:match("^BUTTON%d") then return end
			FinishCapture(key)
			ApplyKeyVisual(get())
			return
		end
		local keyPressed = key
		if keyPressed == "ESCAPE" then
			keyPressed = ""
		else
			if ignoreKeys[keyPressed] then return end
			if IsShiftKeyDown() then
				keyPressed = "SHIFT-" .. keyPressed
			end
			if IsControlKeyDown() then
				keyPressed = "CTRL-" .. keyPressed
			end
			if IsAltKeyDown() then
				keyPressed = "ALT-" .. keyPressed
			end
		end
		FinishCapture(keyPressed)
	end

	local function OnMouseDown(_, buttonName)
		if singleKey then return end
		if buttonName == "LeftButton" or buttonName == "RightButton" then
			return
		elseif buttonName == "MiddleButton" then
			buttonName = "BUTTON3"
		elseif buttonName == "Button4" then
			buttonName = "BUTTON4"
		elseif buttonName == "Button5" then
			buttonName = "BUTTON5"
		end
		OnKeyDown(nil, buttonName)
	end

	button:SetScript("OnClick", function(_, clickButton)
		if row._disabled then return end
		HideCooltip()
		if clickButton ~= "LeftButton" and clickButton ~= "RightButton" then
			return
		end
		if row.waitingForKey then
			CancelKeybindingCapture(row)
			return
		end
		W:CancelActiveKeybinding()
		W:CloseOpenDropdown()
		row.waitingForKey = true
		activeKeybinding = row
		if singleKey then
			row._watchModifier = true
			button:RegisterEvent("MODIFIER_STATE_CHANGED")
		end
		button:EnableKeyboard(true)
		msgframe:ClearAllPoints()
		msgframe:SetPoint("BOTTOM", button, "TOP", 0, 4)
		msgframe:SetWidth(math.max(280, (button:GetWidth() or 200) + 20))
		msgframe:Show()
	end)
	if singleKey then
		button:SetScript("OnEvent", function(_, event, key, down)
			if event == "MODIFIER_STATE_CHANGED" and down == 1 then OnKeyDown(nil, key) end
		end)
	end
	button:SetScript("OnKeyDown", OnKeyDown)
	button:SetScript("OnMouseDown", OnMouseDown)
	button:SetScript("OnEnter", function(self)
		if row._disabled then return end
		T:ApplyFlat(self, T.colors.buttonHover, T.colors.accent)
	end)
	button:SetScript("OnLeave", function(self)
		T:ApplyFlat(self, T.colors.buttonBg, T.colors.borderSoft)
		HideCooltip()
	end)
	row:SetScript("OnHide", function()
		CancelKeybindingCapture(row)
	end)

	row.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		if disabled then
			CancelKeybindingCapture(self)
			button:Disable()
			if label then T:SetTextColor(label, "disabled") end
			T:SetTextColor(btnText, "disabled")
		else
			button:Enable()
			if label then T:SetTextColor(label, "text") end
			ApplyKeyVisual(get and get() or nil)
		end
	end

	row.Refresh = function(self)
		if self.waitingForKey then return end
		ApplyKeyVisual(get and get() or nil)
	end

	row:Refresh()
	return row
end

function W:Dropdown(parent, text, values, get, set, placeholder, flagPathFn, inlineLabel)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:42")
	local hasLabel = type(text) == "string" and text ~= ""
	local sideLabel = hasLabel and inlineLabel and true or false
	row:SetHeight((hasLabel and not sideLabel) and 40 or 22)
	placeholder = placeholder or "-"
	if type(flagPathFn) ~= "function" then
		flagPathFn = nil
	end

	local label
	if hasLabel then
		label = MakeLabel(row, text)
		if sideLabel then
			label:SetPoint("LEFT", row, "LEFT", 0, 0)
			label:SetWidth((T.sizes and T.sizes.inlineLabelW) or 120)
			label:SetJustifyH("LEFT")
		else
			label:SetPoint("TOPLEFT", 0, 0)
		end
	end
	row.label = label

	local btn = CreateFrame("Button", nil, row, nil, "widgets:43")
	btn:SetHeight(22)
	if label and sideLabel then
		btn:SetPoint("LEFT", label, "RIGHT", 8, 0)
		btn:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	elseif label then
		btn:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
		btn:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	else
		btn:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
		btn:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	end
	T:ApplyFlat(btn, T.colors.buttonBg, T.colors.borderSoft)

	local flagIcon = btn:CreateTexture(nil, "OVERLAY")
	flagIcon:SetSize(12, 8)
	flagIcon:SetPoint("LEFT", 6, 0)
	flagIcon:Hide()
	btn.flagIcon = flagIcon

	local btnText = MakeLabel(btn, "")
	btnText:SetPoint("LEFT", 8, 0)
	btnText:SetPoint("RIGHT", -18, 0)

	local arrow = MakeLabel(btn, "v", T.fonts.small)
	arrow:SetPoint("RIGHT", -6, 0)
	T:SetTextColor(arrow, "accent")

	local function ApplyFlag(tex, key)
		if not tex then
			return false
		end
		-- Status-bar media can supply a tint. Locale flags keep their native colors.
		local path, tint
		if flagPathFn and key then path, tint = flagPathFn(key) end
		if type(tint) == "table" then
			tex:SetSize(58, 14)
			tex:SetDesaturated(false)
			tex:SetVertexColor(tint[1], tint[2], tint[3], 1)
		end
		if type(path) == "string" and path ~= "" then
			tex:SetTexture(path)
			tex:Show()
			return true
		end
		tex:SetTexture(nil)
		tex:Hide()
		return false
	end

	local list = CreateFrame("Frame", nil, UIParent, nil, "widgets:44", row)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetFrameLevel(60)
	list:SetWidth((T.sizes and T.sizes.controlMaxW) or 320)
	T:ApplyFlat(list, T.colors.dropdownBg or T.colors.navBg, T.colors.accent)
	list:Hide()
	list:EnableMouse(true)
	row.list = list
	row.btn = btn

	local listScroll = CreateFrame("ScrollFrame", nil, list, nil, "widgets:45")
	listScroll:SetPoint("TOPLEFT", 4, -4)
	listScroll:SetPoint("BOTTOMRIGHT", -20, 4)
	local listContent = CreateFrame("Frame", nil, listScroll, nil, "widgets:46")
	listContent:SetWidth(((T.sizes and T.sizes.controlMaxW) or 320) - 24)
	listContent:SetHeight(1)
	listScroll:SetScrollChild(listContent)
	local listSlider = CreateFrame("Slider", nil, list, nil, "widgets:47")
	listSlider:SetWidth(12)
	listSlider:SetPoint("TOPRIGHT", -4, -5)
	listSlider:SetPoint("BOTTOMRIGHT", -4, 5)
	listSlider:SetOrientation("VERTICAL")
	listSlider:SetMinMaxValues(0, 1)
	listSlider:SetValueStep(1)
	T:ApplyFlat(listSlider, T.colors.scrollTrack or T.colors.inputBg, T.colors.borderSoft)
	local listThumb = listSlider:CreateTexture(nil, "OVERLAY")
	listThumb:SetTexture("Interface\\Buttons\\WHITE8X8")
	listThumb:SetSize(10, 24)
	local thumbColor = T.colors.scrollThumb or T.colors.buttonBg
	listThumb:SetVertexColor(thumbColor[1], thumbColor[2], thumbColor[3], thumbColor[4] or 1)
	listSlider:SetThumbTexture(listThumb)
	listSlider:SetScript("OnEnter", function()
		local color = T.colors.scrollThumbHover or T.colors.buttonHover
		listThumb:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
	end)
	listSlider:SetScript("OnLeave", function()
		local color = T.colors.scrollThumb or T.colors.buttonBg
		listThumb:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
	end)
	listSlider:SetScript("OnValueChanged", function(_, value)
		listScroll:SetVerticalScroll(value)
	end)
	local function ScrollList(_, delta)
		local maxScroll = listScroll:GetVerticalScrollRange() or 0
		local nextValue = math.max(0, math.min(maxScroll, (listScroll:GetVerticalScroll() or 0) - delta * 44))
		listSlider:SetValue(nextValue)
	end
	list:EnableMouseWheel(true)
	list:SetScript("OnMouseWheel", ScrollList)
	listScroll:EnableMouseWheel(true)
	listScroll:SetScript("OnMouseWheel", ScrollList)

	local function SyncListWidth()
		local w = btn:GetWidth() or 0
		if w < 40 then
			w = row:GetWidth() or 0
		end
		if w < 40 then
			w = (T.sizes and T.sizes.controlMaxW) or 320
		end
		list:SetWidth(w)
		listContent:SetWidth(math.max(1, w - (listSlider:IsShown() and 24 or 8)))
		return w
	end

	-- Keep dropdown list width in sync with control width.
	row:SetScript("OnSizeChanged", function()
		SyncListWidth()
	end)

	local function ResolveValues()
		local v = values
		if type(v) == "function" then
			local ok, res = pcall(v)
			if ok and type(res) == "table" then
				v = res
			else
				v = {}
			end
		elseif type(v) ~= "table" then
			v = {}
		end
		return v
	end

	local function LabelFor(key, map)
		if key == nil then
			return placeholder
		end
		if type(map) == "table" and map[key] ~= nil then
			return tostring(map[key])
		end
		return tostring(key)
	end

	row.Refresh = function(self)
		local map = ResolveValues()
		local cur = SafeCall(get)
		local hasFlag = false
		if cur == nil or cur == false then
			btnText:SetText(placeholder)
			T:SetTextColor(btnText, "textDim")
			hasFlag = ApplyFlag(flagIcon, nil)
		else
			btnText:SetText(LabelFor(cur, map))
			T:SetTextColor(btnText, "text")
			hasFlag = ApplyFlag(flagIcon, cur)
		end
		btnText:ClearAllPoints()
		if hasFlag then
			btnText:SetPoint("LEFT", flagIcon, "RIGHT", 6, 0)
		else
			btnText:SetPoint("LEFT", 8, 0)
		end
		btnText:SetPoint("RIGHT", -18, 0)
	end

	local function RebuildList()
		if list._buttons then
			for _, b in pairs(list._buttons) do
				b:Hide()
			end
		end
		list._buttons = list._buttons or {}
		local map = ResolveValues()
		local y = -4
		local i = 0
		local keys = {}
		-- Support both hash maps {name=name} and array lists {1="Default"}.
		-- Optional map.__order = { "key1", "key2", ... } preserves dropdown order.
		if type(map) == "table" then
			if type(map.__order) == "table" then
				for _, k in ipairs(map.__order) do
					if k ~= nil and map[k] ~= nil then
						keys[#keys + 1] = k
					end
				end
			else
				local hasStringKeys
				for k, v in pairs(map) do
					if type(k) == "string" and k ~= "__order" and v ~= nil then
						hasStringKeys = true
						keys[#keys + 1] = k
					end
				end
				if not hasStringKeys then
					for _, v in ipairs(map) do
						if v ~= nil then
							keys[#keys + 1] = v
						end
					end
				else
					table.sort(keys, function(a, b)
						return tostring(LabelFor(a, map)) < tostring(LabelFor(b, map))
					end)
				end
			end
		end
		if #keys == 0 then
			local item = list._buttons[1]
			if not item then
				item = CreateFrame("Button", nil, listContent, nil, "widgets:48")
				item:SetHeight(22)
				local icon = item:CreateTexture(nil, "OVERLAY")
				icon:SetSize(12, 8)
				icon:SetPoint("LEFT", 6, 0)
				icon:Hide()
				item.flagIcon = icon
				local ifs = MakeLabel(item, "")
				ifs:SetPoint("LEFT", 8, 0)
				item.label = ifs
				list._buttons[1] = item
			end
			item:Show()
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, y + 4)
			item:SetPoint("TOPRIGHT", listContent, "TOPRIGHT", 0, y + 4)
			item.label:SetText(TUI("ui.options_7b3261fc86"))
			T:SetTextColor(item.label, "textDim")
			if item.flagIcon then
				item.flagIcon:Hide()
			end
			item._value = nil
			item:SetScript("OnClick", function()
				W:CloseOpenDropdown()
			end)
			item:SetScript("OnEnter", nil)
			item:SetScript("OnLeave", nil)
			list:SetHeight(30)
			listContent:SetHeight(22)
			listSlider:Hide()
			listScroll:ClearAllPoints()
			listScroll:SetPoint("TOPLEFT", 4, -4)
			listScroll:SetPoint("BOTTOMRIGHT", -4, 4)
			return
		end
		for _, key in ipairs(keys) do
			i = i + 1
			local item = list._buttons[i]
			if not item then
				item = CreateFrame("Button", nil, listContent, nil, "widgets:49")
				item:SetHeight(22)
				local icon = item:CreateTexture(nil, "OVERLAY")
				icon:SetSize(12, 8)
				icon:SetPoint("LEFT", 6, 0)
				icon:Hide()
				item.flagIcon = icon
				local ifs = MakeLabel(item, "")
				ifs:SetPoint("LEFT", 8, 0)
				ifs:SetPoint("RIGHT", -8, 0)
				item.label = ifs
				list._buttons[i] = item
			end
			item:Show()
			item:ClearAllPoints()
			item:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, y + 4)
			item:SetPoint("TOPRIGHT", listContent, "TOPRIGHT", 0, y + 4)
			item.label:SetText(LabelFor(key, map))
			T:SetTextColor(item.label, "text")
			local hasFlag = ApplyFlag(item.flagIcon, key)
			item.label:ClearAllPoints()
			if hasFlag then
				item.label:SetPoint("LEFT", item.flagIcon, "RIGHT", 6, 0)
			else
				item.label:SetPoint("LEFT", 8, 0)
			end
			item.label:SetPoint("RIGHT", -8, 0)
			item._value = key
			item:SetScript("OnClick", function(self)
				SafeCall(set, self._value)
				W:CloseOpenDropdown()
				row:Refresh()
			end)
			item:EnableMouseWheel(true)
			item:SetScript("OnMouseWheel", ScrollList)
			EnsureDropdownItemHighlight(item):Hide()
			item:SetScript("OnEnter", DropdownItem_OnEnter)
			item:SetScript("OnLeave", DropdownItem_OnLeave)
			y = y - 22
		end
		local contentHeight = math.max(22, i * 22)
		local maxHeight = math.min(8 + 11 * 22, (UIParent:GetHeight() or 600) * 0.45)
		local height = math.max(30, math.min(8 + contentHeight, maxHeight))
		list:SetHeight(height)
		listContent:SetHeight(contentHeight)
		listScroll:SetVerticalScroll(0)
		listSlider:SetMinMaxValues(0, math.max(0, contentHeight - (height - 8)))
		listSlider:SetValue(0)
		local scrollable = 8 + contentHeight > height
		if scrollable then listSlider:Show() else listSlider:Hide() end
		listScroll:ClearAllPoints()
		listScroll:SetPoint("TOPLEFT", 4, -4)
		listScroll:SetPoint("BOTTOMRIGHT", scrollable and -20 or -4, 4)
	end

	btn:SetScript("OnClick", function()
		if row._disabled then return end
		if openDropdown == row and list:IsShown() then
			W:CloseOpenDropdown()
			return
		end
		RebuildList()
		SyncListWidth()
		OpenDropdownList(row, list, btn)
	end)

	row.SetDisabled = function(self, disabled)
		self._disabled = disabled and true or false
		if label then
			T:SetTextColor(label, disabled and "disabled" or "text")
		end
		T:SetTextColor(btnText, disabled and "disabled" or "textDim")
		T:SetTextColor(arrow, disabled and "disabled" or "accent")
		if flagIcon then
			flagIcon:SetVertexColor(1, 1, 1, disabled and 0.45 or 1)
		end
		if disabled then
			W:CloseOpenDropdown()
			T:ApplyFlat(btn, T.colors.panelBg, T.colors.borderSoft)
		else
			T:ApplyFlat(btn, T.colors.buttonBg, T.colors.borderSoft)
			self:Refresh()
		end
	end

	row:Refresh()
	return row
end

-- Select dropdown + action button on one row (e.g. nameplate type + Settings).
-- Optional label on top; dropdown and button share the same baseline.
function W:SelectWithButton(parent, selectLabel, values, get, set, buttonText, onClick, buttonTooltipFn, buttonHiddenFn, buttonAppearance)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:50")
	row._buttonHiddenFn = buttonHiddenFn

	local hasLabel = type(selectLabel) == "string" and selectLabel:gsub("%s+", "") ~= ""
	local label
	if hasLabel then
		label = MakeLabel(row, selectLabel)
		label:SetPoint("TOPLEFT", 0, 0)
		label:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
		row:SetHeight(40)
	else
		row:SetHeight(22)
	end

	local actionBtn = self:Button(row, buttonText or TUI("ui.settings_985b5e0f"), onClick, buttonTooltipFn, nil, buttonAppearance)
	actionBtn:SetWidth(120)
	actionBtn:SetHeight(22)
	actionBtn:ClearAllPoints()
	if hasLabel then
		actionBtn:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", 0, -2)
	else
		actionBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
	end

	local drop = self:Dropdown(row, "", values, get, function(value)
		set(value)
		if row.Refresh then row:Refresh() end
	end)
	drop:ClearAllPoints()
	drop:SetHeight(22)
	if hasLabel then
		drop:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
		drop:SetPoint("TOPRIGHT", actionBtn, "TOPLEFT", -8, 0)
	else
		drop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
		drop:SetPoint("TOPRIGHT", actionBtn, "TOPLEFT", -8, 0)
	end
	if drop.btn then
		drop.btn:ClearAllPoints()
		drop.btn:SetPoint("TOPLEFT", drop, "TOPLEFT", 0, 0)
		drop.btn:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", 0, 0)
	end

	local function SyncButtonVisibility()
		local hide = false
		if type(row._buttonHiddenFn) == "function" then
			local ok, res = pcall(row._buttonHiddenFn)
			hide = ok and res and true or false
		end
		if hide then
			actionBtn:Hide()
			drop:ClearAllPoints()
			if hasLabel then
				drop:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
				drop:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", 0, -2)
			else
				drop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
				drop:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
			end
		else
			actionBtn:Show()
			drop:ClearAllPoints()
			if hasLabel then
				drop:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
				drop:SetPoint("TOPRIGHT", actionBtn, "TOPLEFT", -8, 0)
			else
				drop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
				drop:SetPoint("TOPRIGHT", actionBtn, "TOPLEFT", -8, 0)
			end
		end
	end

	row.Refresh = function(self)
		if drop.Refresh then drop:Refresh() end
		if actionBtn.Refresh then actionBtn:Refresh() end
		SyncButtonVisibility()
	end
	row.SetDisabled = function(self, disabled)
		if drop.SetDisabled then drop:SetDisabled(disabled) end
		if actionBtn.SetDisabled then actionBtn:SetDisabled(disabled) end
		if label then
			T:SetTextColor(label, disabled and "disabled" or "text")
		end
	end

	row.label = label
	row.drop = drop
	row.actionBtn = actionBtn
	row:Refresh()
	return row
end

function W:SelectWithColor(parent, selectLabel, values, get, set, getColor, setColor, hasAlpha, colorTooltipFn, colorHiddenFn, colorPreviewKey, selectPreviewKey)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:51")
	row._colorHiddenFn = colorHiddenFn
	row:SetHeight(22)

	local colorRow = self:ColorPicker(row, "", getColor, setColor, hasAlpha and true or false, colorTooltipFn, colorPreviewKey)
	colorRow:SetHeight(22)
	colorRow:SetWidth(28)
	colorRow:ClearAllPoints()
	colorRow:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
	if colorRow.label then
		colorRow.label:Hide()
	end

	local drop = self:Dropdown(row, "", values, get, function(value)
		set(value)
		if selectPreviewKey then
			W:NotifyOptionPreview(selectPreviewKey, value, true)
		end
		if row.Refresh then row:Refresh() end
	end)
	drop:ClearAllPoints()
	drop:SetHeight(22)
	drop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	drop:SetPoint("TOPRIGHT", colorRow, "TOPLEFT", -8, 0)
	if drop.btn then
		drop.btn:ClearAllPoints()
		drop.btn:SetPoint("TOPLEFT", drop, "TOPLEFT", 0, 0)
		drop.btn:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", 0, 0)
		if selectPreviewKey then
			drop.btn:SetScript("OnEnter", function()
				W:NotifyOptionPreview(selectPreviewKey, nil, false)
			end)
			drop.btn:SetScript("OnLeave", function()
				local pvpPreview = SUI.FramePvpPreview
				if pvpPreview and pvpPreview.SetActiveKey then
					pvpPreview:SetActiveKey(nil)
				end
			end)
		end
	end

	local function SyncColorVisibility()
		local hide = false
		if type(row._colorHiddenFn) == "function" then
			local ok, res = pcall(row._colorHiddenFn)
			hide = ok and res and true or false
		end
		if hide then
			colorRow:Hide()
			drop:ClearAllPoints()
			drop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
			drop:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
		else
			colorRow:Show()
			drop:ClearAllPoints()
			drop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
			drop:SetPoint("TOPRIGHT", colorRow, "TOPLEFT", -8, 0)
		end
		if drop.btn then
			drop.btn:ClearAllPoints()
			drop.btn:SetPoint("TOPLEFT", drop, "TOPLEFT", 0, 0)
			drop.btn:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", 0, 0)
		end
	end

	row.Refresh = function(self)
		if drop.Refresh then drop:Refresh() end
		if colorRow.Refresh then colorRow:Refresh() end
		SyncColorVisibility()
	end
	row.SetDisabled = function(self, disabled)
		if drop.SetDisabled then drop:SetDisabled(disabled) end
		if colorRow.SetDisabled then colorRow:SetDisabled(disabled) end
	end

	row.drop = drop
	row.colorRow = colorRow
	row:Refresh()
	return row
end

-- Compact list row: optional icon + label + optional right action button.
-- Pass buttonText = false/nil and no onClick to hide the button (fixed rows).
function W:CompactListRow(parent, labelText, buttonText, onClick, iconTexture)
	local row = CreateFrame("Frame", nil, parent, nil, "widgets:52")
	local rowH = math.max(T.sizes.controlH or 20, 22)
	row:SetHeight(rowH)

	local rightAnchor = row
	local rightPoint = "RIGHT"
	local rightOffset = 0
	if buttonText ~= false and buttonText ~= nil then
		local btnW = 80
		local btn = self:Button(row, buttonText or TUI("ui.delete_be99b136"), onClick)
		btn:SetWidth(btnW)
		btn:SetHeight(T.sizes.controlH or 20)
		btn:ClearAllPoints()
		btn:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
		row.button = btn
		rightAnchor = btn
		rightPoint = "LEFT"
		rightOffset = -8
	end

	local iconSize = 18
	local leftPad = 0
	if iconTexture and iconTexture ~= "" then
		local icon = row:CreateTexture(nil, "ARTWORK")
		icon:SetSize(iconSize, iconSize)
		icon:SetPoint("LEFT", row, "LEFT", 0, 0)
		icon:SetTexture(iconTexture)
		row.icon = icon
		leftPad = iconSize + 6
	end

	local fs = MakeLabel(row, labelText or "")
	fs:SetPoint("LEFT", row, "LEFT", leftPad, 0)
	fs:SetPoint("RIGHT", rightAnchor, rightPoint, rightOffset, 0)
	fs:SetJustifyH("LEFT")
	row.label = fs
	function row:SetDisabled(disabled)
		self._disabled = disabled and true or false
		T:SetTextColor(self.label, self._disabled and "disabled" or "text")
		if self.icon then self.icon:SetAlpha(self._disabled and 0.35 or 1) end
		if self.button then self.button:SetDisabled(self._disabled) end
	end
	return row
end

-- Editable lists refresh their own rows, like the aura exception window. They
-- do not depend on a full options rebuild, edit-focus guards or hidden() changes.
function W:EditableList(parent, options, onHeightChanged)
	local host = CreateFrame("Frame", nil, parent, nil, "widgets:editableList")
	host:SetHeight(T.sizes.controlH or 20)
	host:SetWidth(math.max(160, parent:GetWidth() or 400))
	host.rows = {}
	local draft = ""
	local input = self:InputWithButton(host, "", TUI(options.addText or "ui.options_559a87f7cc"),
		function() return draft end, function(value)
			draft = value
			if options.add(value) then draft = ""; host:RefreshList() end
		end, false)
	input:SetPoint("TOPLEFT", 0, 0); input:SetPoint("TOPRIGHT", 0, 0)
	host.input = input
	local scroll = CreateFrame("ScrollFrame", nil, host, nil, "widgets:editableListScroll")
	scroll:SetPoint("TOPLEFT", input, "BOTTOMLEFT", 0, -8)
	scroll:SetPoint("RIGHT", host, "RIGHT", -(T.sizes.scrollbarW + T.sizes.scrollbarGap), 0)
	scroll:SetHeight(1)
	local content = CreateFrame("Frame", nil, scroll, nil, "widgets:editableListContent")
	content:SetHeight(1); scroll:SetScrollChild(content)
	host.listContent = content
	host.listScroll = scroll
	local bar, updateScroll = self:Scrollbar(host, scroll, function() return scroll:GetHeight(), content:GetHeight() end)
	host.scrollbar = bar
	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", function(_, delta)
		local limit = math.max(0, content:GetHeight() - scroll:GetHeight())
		scroll:SetVerticalScroll(math.max(0, math.min(limit, scroll:GetVerticalScroll() - delta * T.sizes.scrollStep)))
		updateScroll()
	end)
	function host:SetDisabled(disabled)
		self._disabled = disabled and true or false
		input:SetDisabled(self._disabled)
		for _, row in ipairs(self.rows) do row:SetDisabled(self._disabled) end
	end
	-- Find the containing viewport, including options windows other than the main one.
	local viewport = parent
	while viewport and viewport:GetObjectType() ~= "ScrollFrame" do viewport = viewport:GetParent() end
	function host:MeasureHeight()
		if self._measureLock then return self:GetHeight() end
		self._measureLock = true
		local inputH = input:GetHeight()
		local available = 176
		local top = self:GetTop()
		local bottom = viewport and viewport:GetBottom()
		if top and bottom then
			local scale = self:GetEffectiveScale()
			local viewportScale = viewport:GetEffectiveScale()
			-- Ignore page scrolling: the cap must not grow as the outer page moves.
			available = top - bottom * viewportScale / scale
				- (viewport:GetVerticalScroll() or 0) * viewportScale / scale
				- (T.sizes.panelPad or 8) - (T.sizes.contentPad or 4) - inputH - 8
		end
		local hasRows = self.rows[1] and self.rows[1]:IsShown()
		local viewH = hasRows and math.min(content:GetHeight(), math.max(T.sizes.controlH or 22, available)) or 0
		scroll:SetHeight(math.max(1, viewH))
		if hasRows then scroll:Show() else scroll:Hide() end
		local height = inputH + (hasRows and (8 + viewH) or 0)
		if math.abs(self:GetHeight() - height) > 0.5 then self:SetHeight(height) end
		scroll:UpdateScrollChildRect(); updateScroll()
		self._measureLock = nil
		return height
	end
	function host:RefreshList()
		if self._refreshLock then return end
		self._refreshLock = true
		local values = options.values() or {}
		local width = math.max(100, self:GetWidth() - T.sizes.scrollbarW - T.sizes.scrollbarGap)
		content:SetWidth(width)
		for _, row in ipairs(self.rows) do row:Hide() end
		local y = 0
		for i, value in ipairs(values) do
			local row = self.rows[i]
			if not row then
				row = W:CompactListRow(content, "", TUI("ui.delete_be99b136"), function()
					options.remove(row.value); host:RefreshList()
				end)
				self.rows[i] = row
			end
			row.value = value
			row.label:SetText(value); row.label:SetWordWrap(false)
			row:SetWidth(width); row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, -y)
			row:SetDisabled(self._disabled); row:Show()
			y = y + row:GetHeight() + 4
		end
		content:SetHeight(math.max(1, y - 4))
		self:MeasureHeight()
		if onHeightChanged then onHeightChanged(self) end
		self._refreshLock = nil
	end
	host.Refresh = host.RefreshList
	host:SetScript("OnSizeChanged", function()
		if not host._measureLock then host:RefreshList() end
	end)
	local function ScheduleLayout()
		if SUI.OptionsPool then
			SUI.OptionsPool:After(host, "listLayout", 1, function() host:RefreshList() end)
		end
	end
	if viewport then
		-- An invisible sizing frame observes height-only window resizes without
		-- retaining hooks on the shared viewport or running a permanent OnUpdate.
		local observer = CreateFrame("Frame", nil, host, nil, "widgets:editableListViewport")
		observer._suiSkipRelayout = true
		observer:SetPoint("TOPLEFT", viewport, "TOPLEFT", 0, 0)
		observer:SetPoint("BOTTOMRIGHT", viewport, "BOTTOMRIGHT", 0, 0)
		observer:SetScript("OnSizeChanged", ScheduleLayout)
	end
	host:SetScript("OnShow", ScheduleLayout)
	host:RefreshList()
	ScheduleLayout()
	return host
end

function W:Unsupported(parent, typeName)
	return self:Description(parent, "|cffff8080Unsupported option type:|r " .. tostring(typeName))
end

-- Shared by the window and nested component panes.
function W:Scrollbar(parent, scroll, metrics, onScroll)
    local updateInput = SUI.ScrollInput and SUI.ScrollInput:Attach(scroll, SUI.OptionsPool)
    local bar = CreateFrame("Slider", nil, parent, nil, "widgets:53")
    bar:Hide()
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(T.sizes.scrollbarW)
    bar:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", T.sizes.scrollbarW + T.sizes.scrollbarGap, 0)
    -- A reused native slider must not retain its old bottom position or a
    -- zero-length range while the new page's anchors are still resolving.
    bar:SetHeight(1)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    bar:SetValueStep(1)
    T:ApplyFlat(bar, T.colors.scrollTrack, T.colors.border)
    local oldThumb = bar:GetThumbTexture()
    if oldThumb then oldThumb:Hide(); oldThumb:ClearAllPoints() end
    local thumb = bar:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(T.textures.flat)
    thumb:SetSize(T.sizes.scrollbarW, 1)
    thumb:SetVertexColor(unpack(T.colors.scrollThumb))
    bar:SetThumbTexture(thumb)
    local updating = false
    local layoutReady = false
    local lastMaximum
    local lastView, lastHeight, lastValue, lastReady
    local function Update()
        if updating then return end
        updating = true
        if updateInput then updateInput() end
        local view, height, maximum = metrics()
        view, height = math.max(0, view or 0), math.max(0, height or 0)
        maximum = math.max(0, maximum or (height - view))
        if maximum <= 1 or view <= 0 then maximum = 0 end
        local previous = scroll:GetVerticalScroll() or 0
        local visible = maximum > 0 and layoutReady
        -- Animated preview descendants can invalidate the native scroll rect
        -- without changing this page's measured size or offset. Such events
        -- must not touch the slider/texture again (nor echo back into layout).
        if lastView == view and lastHeight == height and lastMaximum == maximum
            and lastValue == previous and lastReady == layoutReady
            and bar:IsShown() == visible and thumb:IsShown() == visible then
            updating = false
            return
        end
        if maximum == 0 then
            if bar:IsShown() then bar:Hide() end
            if thumb:IsShown() then thumb:Hide() end
        end
        -- Use the same measured viewport as the scroll range, synchronously.
        -- Native thumb placement otherwise briefly uses the previous height.
        if bar:GetHeight() ~= math.max(1, view) then bar:SetHeight(math.max(1, view)) end
        if lastMaximum ~= maximum then
            lastMaximum = maximum
            bar:SetMinMaxValues(0, math.max(1, maximum))
        end
        local thumbHeight = math.min(view, math.max(20, view * view / math.max(1, height)))
        if math.abs(thumb:GetHeight() - thumbHeight) > 0.01 then thumb:SetHeight(thumbHeight) end
        local value = math.max(0, math.min(maximum, previous))
        if bar:GetValue() ~= value then bar:SetValue(value) end
        if scroll:GetVerticalScroll() ~= value then scroll:SetVerticalScroll(value) end
        if maximum > 0 and layoutReady then
            if not thumb:IsShown() then thumb:Show() end
            if not bar:IsShown() then bar:Show() end
        else
            if thumb:IsShown() then thumb:Hide() end
            if bar:IsShown() then bar:Hide() end
        end
        lastView, lastHeight, lastValue, lastReady = view, height, value, layoutReady
        updating = false
        if previous ~= value and onScroll then onScroll(value) end
    end
    bar:SetScript("OnValueChanged", function(_, value)
        if updating then return end
        scroll:SetVerticalScroll(value)
        if onScroll then onScroll(value) end
    end)
    scroll:HookScript("OnScrollRangeChanged", Update)
    scroll:HookScript("OnSizeChanged", Update)
    scroll:HookScript("OnVerticalScroll", function(_, value)
        if math.abs(bar:GetValue() - value) > 0.5 then bar:SetValue(value) end
    end)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", function(_, delta)
        local lo, hi = bar:GetMinMaxValues()
        bar:SetValue(math.max(lo, math.min(hi, bar:GetValue() - delta * T.sizes.scrollStep)))
    end)
    bar:Hide()
    -- ScrollFrame attachment and restored offsets settle after construction.
    -- Size/range callbacks may measure the old scroll-child transform until
    -- then: never expose a recycled thumb during that intermediate layout.
    local pool = SUI.OptionsPool
    if pool and pool.After then
        pool:After(bar, "scrollbar-layout", 1, function()
            layoutReady = true
            Update()
        end)
    else
        layoutReady = true
    end
    return bar, Update
end
