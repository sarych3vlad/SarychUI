local SuiTimer = select(2, ...).Compat.Timer
-- SarychUI Minimap Module
-- Full sarMinimap integration

local max, rad, cos, sin, atan2, deg, floor = math.max, math.rad, math.cos, math.sin, math.atan2, math.deg, math.floor

local moduleName = "minimap"
local module = {}

-- Register module
SarychUI:RegisterModule(moduleName, module)

-- Embed Ace libs into this module (safer hooks/timers scoping)
LibStub("AceTimer-3.0"):Embed(module)
LibStub("AceHook-3.0"):Embed(module)

-- Local references
local L = SarychUI.L
local db
local active = false
local lifecycleGeneration = 0
local iconPositionFrame

-- Module state
local offsetX, offsetY
local areButtonsVisible = false
local isAnimatingShow = false
local mouseWatchTicker -- AceTimer handle (ticker)
local pendingHideTimer -- AceTimer handle (one-shot)
local iconTicker -- AceTimer handle для периодического позиционирования иконок

local managedButtonsList = {}
local managedButtonsListDirty = true
local addonButtonFramesByID = {}
local addonButtonIDsByFrame = setmetatable({}, { __mode = "k" })
local mouseWatchHooksInstalled = false
local layoutPending = false
local layoutForcePending = false
local addonButtonDragDriver
local activeAddonButtonDrag
local GetButtonSettings
local armHide, cancelPending

local zoneRefreshFrame

local DEFAULT_ICON_SETTINGS = {
	managed = true,
	shown = true,
	angle = 225,
	radius = 82,
	scale = 1.0,
}

local LIBDBICON_PREFIX = "LibDBIcon10_"

local function CanonicalizeButtonID(buttonID)
	if not buttonID then return nil end
	local doublePrefix = LIBDBICON_PREFIX .. LIBDBICON_PREFIX
	while buttonID:sub(1, #doublePrefix) == doublePrefix do
		buttonID = buttonID:sub(#LIBDBICON_PREFIX + 1)
	end
	return buttonID
end

local function RememberAddonButtonFrame(buttonID, button)
	buttonID = CanonicalizeButtonID(buttonID)
	if buttonID and button then
		addonButtonFramesByID[buttonID] = button
		addonButtonIDsByFrame[button] = buttonID
	end
	return buttonID
end

local function ResolveAddonButtonFrame(buttonID)
	buttonID = CanonicalizeButtonID(buttonID)
	if not buttonID then return nil end

	local button = addonButtonFramesByID[buttonID] or _G[buttonID]
	if button then
		addonButtonFramesByID[buttonID] = button
		return button
	end

	local lib = LibStub and LibStub("LibDBIcon-1.0", true)
	if lib and lib.objects then
		for name, candidate in pairs(lib.objects) do
			if candidate and candidate.GetName then
				local candidateID = CanonicalizeButtonID(candidate:GetName() or (LIBDBICON_PREFIX .. name))
				if candidateID then
					addonButtonFramesByID[candidateID] = candidate
					if candidateID == buttonID then
						return candidate
					end
				end
			end
		end
	end
	return nil
end

local function MigrateCanonicalButtonSettings(icons)
	if not icons then return 0 end
	local moves = {}
	for buttonID, cfg in pairs(icons) do
		local canonicalID = CanonicalizeButtonID(buttonID)
		if canonicalID ~= buttonID then
			moves[#moves + 1] = { from = buttonID, to = canonicalID, cfg = cfg }
		end
	end
	for i = 1, #moves do
		local move = moves[i]
		-- A canonical entry may already contain a newer value entered in /sui.
		if not icons[move.to] then
			icons[move.to] = move.cfg
		end
		icons[move.from] = nil
	end
	return #moves
end

-- Seed only discovered buttons. Known icons use the shared preset layout;
-- other addons retain their own initial position. Saved settings take priority.
local function GetDefaultAngleForButton(buttonID)
    buttonID = CanonicalizeButtonID(buttonID)
    local defaults = SarychUI.MinimapButtonDefaultAngles
    local preferred = defaults and defaults[buttonID]
    if preferred then return preferred end
    local button = buttonID and ResolveAddonButtonFrame(buttonID)
    local angle = button and button.db and tonumber(button.db.minimapPos)
    if angle then return angle % 360 end
    if button and button.GetCenter and Minimap and Minimap.GetCenter then
        local bx, by = button:GetCenter()
        local mx, my = Minimap:GetCenter()
        if bx and by and mx and my and (bx ~= mx or by ~= my) then
            return floor(deg(atan2(by - my, bx - mx)) + 0.5) % 360
        end
    end
    return DEFAULT_ICON_SETTINGS.angle
end

local function BuildDefaultIconSettings(buttonID)
	return {
		managed = DEFAULT_ICON_SETTINGS.managed,
		shown = DEFAULT_ICON_SETTINGS.shown,
		angle = GetDefaultAngleForButton(buttonID),
		radius = DEFAULT_ICON_SETTINGS.radius,
		scale = DEFAULT_ICON_SETTINGS.scale,
	}
end

function module:GetDefaultIconSettings(buttonID)
	return BuildDefaultIconSettings(buttonID)
end

local MINIMAP_BUTTON_IGNORE_EXACT = {
	QuestieFrameGroup = true,
	MinimapBackdrop = true,
	MinimapPing = true,
}

local MINIMAP_BUTTON_IGNORE_PATTERNS = {
	"^QuestieFrame%d+$",
	"^QuestieFrame%d+Glow$",
	"^GatherNote",
	"^GatherMatePin",
	"^MobMapMinimapDot_",
	"^CartographerNotesPOI",
	"^RecipeRadarMinimapIcon",
	"^NauticusMiniIcon",
}

local lastMinimapButtonScanStats = nil

-- Стандартные кнопки Blizzard: управляются вкладкой «Внешний вид», не «Кнопки аддонов»
local BLIZZARD_MINIMAP_BUTTONS = {
	Minimap = true,
	MinimapCluster = true,
	MinimapZoneTextButton = true,
	MiniMapRecordingButton = true,
	MiniMapWorldMapButton = true,
	MiniMapTracking = true,
	MiniMapMailFrame = true,
	MiniMapBattlefieldFrame = true,
	MiniMapLFGFrame = true,
	MiniMapVoiceChatFrame = true,
	MiniMapInstanceDifficulty = true,
	MinimapZoomIn = true,
	MinimapZoomOut = true,
	GameTimeFrame = true,
	TimeManagerClockButton = true,
	QueueStatusMinimapButton = true,
}

local function IsBlizzardMinimapButton(frameName)
	if not frameName then
		return false
	end
	if BLIZZARD_MINIMAP_BUTTONS[frameName] then
		return true
	end
	return false
end

-- Store original functions
local originalGameTimeFrameShow = nil
local originalTimeManagerClockButtonShow = nil
local originalMiniMapTrackingShow = nil
local originalMiniMapWorldMapButtonShow = nil
local originalMiniMapInstanceDifficultyShow = nil
local worldMapButtonHookInstalled = false
local carboniteMBSUHookInstalled = false
local worldMapButtonReapplyTimer

-- Helper functions

local function ClearButtonLayoutCache(button, buttonID)
	if not button then
		return
	end
	button.__SarychUILastAngle = nil
	button.__SarychUILastRadius = nil
	button.__SarychUILastScale = nil
	button.__SarychUILastPosX = nil
	button.__SarychUILastPosY = nil
	button.__SarychUILastShown = nil
	if buttonID then

	end
end

local function NormalizeButtonAngle(angle)
	if not angle then
		return nil
	end
	angle = floor(angle + 0.5) % 360
	return angle
end

local function GetManagedButtonDragAngle()
	if not Minimap then return nil end
	local mx, my = Minimap:GetCenter()
	if not mx or not my then return nil end

	local px, py = GetCursorPosition()
	local scale = Minimap:GetEffectiveScale() or 1
	if scale == 0 then scale = 1 end
	px, py = px / scale, py / scale
	return NormalizeButtonAngle(deg(atan2(py - my, px - mx)))
end

local function GetManagedButtonFrameAngle(button)
	if not button or not Minimap then return nil end
	local bx, by = button:GetCenter()
	local mx, my = Minimap:GetCenter()
	if not bx or not by or not mx or not my then return nil end
	return NormalizeButtonAngle(deg(atan2(by - my, bx - mx)))
end

local function SnapManagedButtonToCfg(button, cfg)
	if not button or not cfg or not Minimap then
		return
	end
	local angle = cfg.angle or DEFAULT_ICON_SETTINGS.angle
	local radius = cfg.radius or DEFAULT_ICON_SETTINGS.radius
	local radians = rad(angle)
	local x = cos(radians) * radius
	local y = sin(radians) * radius
	button:ClearAllPoints()
	button:SetPoint("CENTER", Minimap, "CENTER", x, y)
	button.__SarychUILastAngle = angle
	button.__SarychUILastRadius = radius
	button.__SarychUILastPosX = x
	button.__SarychUILastPosY = y
end

local function WriteManagedButtonAngle(button, angle, refreshOptions)
	local buttonID = button and button._SarychUIButtonID
	local cfg = buttonID and GetButtonSettings(buttonID)
	angle = NormalizeButtonAngle(angle)
	if not cfg or not cfg.managed or not angle then return false end

	local changed = cfg.angle ~= angle
	cfg.angle = angle
	SnapManagedButtonToCfg(button, cfg)
	if refreshOptions and module.OnAddonButtonSettingChanged then
		module:OnAddonButtonSettingChanged(buttonID, "angle", cfg.angle)
	end
	if refreshOptions and SarychUI and SarychUI.SyncOpenOptionValue then
		SarychUI:SyncOpenOptionValue("minimap.angle." .. buttonID)
	end
	if refreshOptions and SarychUI and SarychUI.IsSarychUIOptionsOpen and SarychUI:IsSarychUIOptionsOpen()
		and SarychUI.NotifySarychUIOptionsChange then
		SarychUI:NotifySarychUIOptionsChange()
	end
	return changed
end

local function UpdateManagedButtonDrag(button)
	return WriteManagedButtonAngle(button, GetManagedButtonDragAngle(), false)
end

local function StopManagedButtonDrag(button, commit, releaseOwner)
	button = button or activeAddonButtonDrag
	if not button then return end
	local wasDragging = activeAddonButtonDrag == button or button._SarychUIDragging

	if activeAddonButtonDrag == button then
		activeAddonButtonDrag = nil
		if addonButtonDragDriver then
			addonButtonDragDriver:SetScript("OnUpdate", nil)
		end
	end
	button._SarychUIDragging = nil
	-- Disabling mouse input can swallow the real drag-stop event. Release the
	-- owner's drag too (e.g. LibDBIcon's OnUpdate), after clearing our state so
	-- its hooked OnDragStop cannot recurse or commit twice. Never synthesize a click.
	if releaseOwner and wasDragging then
		local stop = button.GetScript and button:GetScript("OnDragStop")
		-- HookScript may expose a native dispatcher, not the owner's Lua
		-- callback. Do not replay that dispatcher outside a real drag event.
		-- Respect scripts replaced by the owner after we installed the hook.
		if stop == button._SarychUIHookedOnDragStop then
			stop = button._SarychUIOriginalOnDragStop
		end
		if stop and not pcall(stop, button) then
			-- A foreign handler must not abort the angle commit or auto-hide.
			if button.UnlockHighlight then button:UnlockHighlight() end
		end
		if button.StopMovingOrSizing then button:StopMovingOrSizing() end
		if button.SetButtonState then button:SetButtonState("NORMAL") end
	end

	if commit then
		WriteManagedButtonAngle(button, GetManagedButtonDragAngle(), true)
	end
end

function module:StopAddonButtonDrag()
	StopManagedButtonDrag(nil, true, true)
end

local function ManagedButtonDragOnUpdate()
	local button = activeAddonButtonDrag
	if not button then return end
	if (IsMouseButtonDown and not IsMouseButtonDown("LeftButton"))
		or (button.IsVisible and not button:IsVisible()) then
		StopManagedButtonDrag(button, true, true)
		return
	end
	UpdateManagedButtonDrag(button)
end

local function ManagedButtonOnDragStart(button)
	if not db or not db.enabled then return end
	local buttonID = button and button._SarychUIButtonID
	local cfg = buttonID and GetButtonSettings(buttonID)
	if not cfg or not cfg.managed or cfg.shown == false then return end

	if activeAddonButtonDrag and activeAddonButtonDrag ~= button then
		StopManagedButtonDrag(activeAddonButtonDrag, true, true)
	end
	if not addonButtonDragDriver then
		addonButtonDragDriver = CreateFrame("Frame")
	end
	activeAddonButtonDrag = button
	button._SarychUIDragging = true
	if cancelPending then cancelPending() end
	UpdateManagedButtonDrag(button)
	addonButtonDragDriver:SetScript("OnUpdate", ManagedButtonDragOnUpdate)
end

local function ManagedButtonOnDragStop(button)
	if activeAddonButtonDrag == button then
		StopManagedButtonDrag(button, true)
	end
end

local function ManagedButtonOnHide(button)
	if activeAddonButtonDrag == button then
		StopManagedButtonDrag(button, true, true)
	end
end

local function CaptureManagedButtonPosition(button)
	if not button or button._SarychUICapturePending then return end
	button._SarychUICapturePending = true
	SuiTimer.After(0, function()
		button._SarychUICapturePending = nil
		if not db or not db.enabled then return end
		local buttonID = button._SarychUIButtonID
		local cfg = buttonID and GetButtonSettings(buttonID)
		if not cfg or not cfg.managed or cfg.shown == false then return end
		local angle = GetManagedButtonFrameAngle(button)
		if angle and cfg.angle ~= angle then
			WriteManagedButtonAngle(button, angle, true)
		end
	end)
end

local function ManagedButtonOnMouseUp(button, mouseButton)
	if mouseButton ~= "LeftButton" then return end
	if activeAddonButtonDrag == button then
		StopManagedButtonDrag(button, true)
	else
		-- Some minimap libraries implement dragging through mouse scripts instead
		-- of OnDragStart/OnDragStop. Read their final position on the next frame.
		CaptureManagedButtonPosition(button)
	end
end

local function CompatManagedButtonOnDragStart(button, ...)
	local original = button._SarychUIOriginalOnDragStart
	if original then original(button, ...) end
	ManagedButtonOnDragStart(button)
end

local function CompatManagedButtonOnDragStop(button, ...)
	local original = button._SarychUIOriginalOnDragStop
	if original then original(button, ...) end
	ManagedButtonOnDragStop(button)
end

local function UninstallSarychUIButtonDrag(button)
	if not button or not button._SarychUIDragInstalled then return end
	if activeAddonButtonDrag == button then
		StopManagedButtonDrag(button, false, true)
	end
	if button._SarychUICompatDragScripts and button.SetScript then
		if button:GetScript("OnDragStart") == CompatManagedButtonOnDragStart then
			button:SetScript("OnDragStart", button._SarychUIOriginalOnDragStart)
		end
		if button:GetScript("OnDragStop") == CompatManagedButtonOnDragStop then
			button:SetScript("OnDragStop", button._SarychUIOriginalOnDragStop)
		end
		button._SarychUIDragHooked = nil
		button._SarychUIOriginalOnDragStop = nil
		button._SarychUIHookedOnDragStop = nil
	end
	if button.SetMovable and button._SarychUIOriginalMovable ~= nil then
		pcall(button.SetMovable, button, button._SarychUIOriginalMovable)
	end
	button._SarychUIDragging = nil
	button._SarychUIDragInstalled = nil
	button._SarychUICompatDragScripts = nil
	button._SarychUIOriginalOnDragStart = nil
	-- HookScript is permanent. Keep the matching owner callback for re-enable.
	button._SarychUIOriginalMovable = nil
end

local function InstallSarychUIButtonDrag(button, buttonID)
	if not button or not buttonID then
		return
	end
	button._SarychUIButtonID = buttonID
	if button._SarychUIDragInstalled then
		return
	end
	button._SarychUIOriginalMovable = button.IsMovable and button:IsMovable() or false

	if not button._SarychUIDragHooked then
		button._SarychUIOriginalOnDragStop = button:GetScript("OnDragStop")
		if button.HookScript then
			button:HookScript("OnDragStart", ManagedButtonOnDragStart)
			button:HookScript("OnDragStop", ManagedButtonOnDragStop)
			button:HookScript("OnMouseUp", ManagedButtonOnMouseUp)
			button:HookScript("OnHide", ManagedButtonOnHide)
		else
			-- Compatibility fallback for clients without Frame:HookScript.
			button._SarychUIOriginalOnDragStart = button:GetScript("OnDragStart")
			button:SetScript("OnDragStart", CompatManagedButtonOnDragStart)
			button:SetScript("OnDragStop", CompatManagedButtonOnDragStop)
			button._SarychUICompatDragScripts = true
		end
		button._SarychUIHookedOnDragStop = button:GetScript("OnDragStop")
		button._SarychUIDragHooked = true
	end
	if button.SetMovable then
		pcall(button.SetMovable, button, true)
	end
	if button.RegisterForDrag then
		pcall(button.RegisterForDrag, button, "LeftButton")
	end
	button._SarychUIDragInstalled = true
	button._SarychUIDragDisabled = nil
end

local function EnsureAddonButtonsDB()
	if not db then return nil end
	db.addonButtons = db.addonButtons or { icons = {} }
	db.addonButtons.icons = db.addonButtons.icons or {}
	return db.addonButtons.icons
end

local function IsIgnoredMinimapButtonID(buttonID)
	if not buttonID or buttonID == "" or buttonID == "NXMiniMapBut" then
		return true
	end
	if MINIMAP_BUTTON_IGNORE_EXACT[buttonID] then
		return true
	end
	for i = 1, #MINIMAP_BUTTON_IGNORE_PATTERNS do
		if buttonID:match(MINIMAP_BUTTON_IGNORE_PATTERNS[i]) then
			return true
		end
	end
	return false
end

function module:IsIgnoredMinimapButtonID(buttonID)
	return IsIgnoredMinimapButtonID(buttonID)
end

local function IsQuestieMapPinFrame(frame, frameName)
	if not frame then
		return false
	end
	frameName = frameName or (frame.GetName and frame:GetName())
	if frameName and frameName:match("^QuestieFrame%d+") then
		return true
	end
	if frame.frameId ~= nil then
		return true
	end
	if frame.data and frame.texture and frameName and frameName:match("^Questie") then
		return true
	end
	return false
end

local function FrameHasButtonVisual(frame)
	if frame.GetNormalTexture then
		local tex = frame:GetNormalTexture()
		if tex and tex.GetTexture and tex:GetTexture() then
			return true
		end
	end
	if frame.icon and frame.icon.GetTexture and frame.icon:GetTexture() then
		return true
	end
	if frame.texture and frame.texture.GetTexture and frame.texture:GetTexture() then
		return true
	end
	if frame.CreateTexture and frame.GetNumRegions then
		for i = 1, frame:GetNumRegions() do
			local region = select(i, frame:GetRegions())
			if region and region.GetObjectType and region:GetObjectType() == "Texture" then
				if region.GetTexture and region:GetTexture() then
					return true
				end
			end
		end
	end
	return false
end

local function IsValidAddonMinimapButton(frame, registeredID)
	if not frame or not frame.GetName or not frame.GetParent then
		return false, "no_frame"
	end

	local frameName = frame:GetName() or registeredID or addonButtonIDsByFrame[frame]
	if not frameName or frameName == "" then
		return false, "unnamed"
	end
	if IsBlizzardMinimapButton(frameName) then
		return false, "blizzard"
	end
	if IsIgnoredMinimapButtonID(frameName) then
		return false, "blacklist"
	end
    local parent = frame:GetParent()
    for _ = 1, 12 do
        if not parent or parent == Minimap or parent == MinimapCluster then break end
        parent = parent.GetParent and parent:GetParent()
    end
    if not parent or (parent ~= Minimap and parent ~= MinimapCluster) then return false, "parent" end
	if IsQuestieMapPinFrame(frame, frameName) then
		return false, "questie_pin"
	end

	local isLibDBIcon = frameName:match("^LibDBIcon10_") ~= nil
	local objType = frame.GetObjectType and frame:GetObjectType() or ""
	if objType ~= "Button" and not isLibDBIcon then
		return false, "not_button"
	end

	if not isLibDBIcon then
		local w = (frame.GetWidth and frame:GetWidth()) or 0
		local h = (frame.GetHeight and frame:GetHeight()) or 0
		if w < 12 or h < 12 or w > 64 or h > 64 then
			return false, "size"
		end
		if not FrameHasButtonVisual(frame) and not (frame.GetScript and frame:GetScript("OnClick")) then
			return false, "no_visual"
		end
	end

	return true, "ok"
end

function module:GetStableMinimapButtonKey(frame)
	if not frame or not frame.GetName then
		return nil
	end
	return RememberAddonButtonFrame(frame:GetName() or addonButtonIDsByFrame[frame], frame)
end

-- Discover real widgets, not saved settings or installed addon names.
-- Hidden buttons still exist and must remain configurable (including our auto-hide).
function module:GetLiveAddonButtonIDs()
    wipe(addonButtonFramesByID)
    wipe(addonButtonIDsByFrame)
    local ids, seenFrames, seenKeys = {}, {}, {}
    local stats = { scanned = 0, candidates = 0, registered = 0, added = 0,
        skippedDuplicate = 0, skippedBlacklist = 0, skippedInvalid = 0, seenKeys = {} }
    local function Add(button, buttonID, source)
        stats.scanned = stats.scanned + 1
        if not button then return end
        buttonID = buttonID or (button.GetName and button:GetName())
        local valid, reason = IsValidAddonMinimapButton(button, buttonID)
        if not valid then
            if reason == "blacklist" or reason == "questie_pin" then
                stats.skippedBlacklist = stats.skippedBlacklist + 1
            else stats.skippedInvalid = stats.skippedInvalid + 1 end
            return
        end
        buttonID = CanonicalizeButtonID(buttonID)
        if not buttonID then return end
        stats.candidates = stats.candidates + 1
        if seenFrames[button] or seenKeys[buttonID] then
            stats.skippedDuplicate = stats.skippedDuplicate + 1
            return
        end
        seenFrames[button], seenKeys[buttonID] = true, true
        RememberAddonButtonFrame(buttonID, button)
        ids[#ids + 1] = buttonID
        stats.seenKeys[buttonID] = source
        stats.registered = stats.registered + 1
    end
    local lib = LibStub and LibStub("LibDBIcon-1.0", true)
    if lib and lib.objects then
        for name, button in pairs(lib.objects) do
            if button and button.GetName then
                Add(button, button:GetName() or (LIBDBICON_PREFIX .. name), "LibDBIcon")
            end
        end
    end
    local function Visit(parent, depth)
        if not parent or not parent.GetChildren or depth > 6 then return end
        for _, child in ipairs({parent:GetChildren()}) do
            Add(child, nil, "frame-scan")
            if not IsQuestieMapPinFrame(child) and not IsBlizzardMinimapButton(child:GetName())
                and not (child.GetObjectType and child:GetObjectType() == "Button") then
                Visit(child, depth + 1)
            end
        end
    end
    Visit(Minimap, 1)
    Visit(MinimapCluster, 1)
    table.sort(ids)
    local signature = table.concat(ids, "\n")
    if self._liveButtonSignature ~= signature then
        local hadOptions = self._cachedIconOptions ~= nil
        self._liveButtonSignature = signature
        if self.InvalidateAddonButtonIconOptionsCache then self:InvalidateAddonButtonIconOptionsCache() end
        if hadOptions and not self._buttonOptionsRefreshPending then
            self._buttonOptionsRefreshPending = true
            SuiTimer.After(0, function()
                self._buttonOptionsRefreshPending = nil
                if SarychUI.RebuildModuleOptions then SarychUI:RebuildModuleOptions("minimap") end
            end)
        end
    end
    return ids, stats
end

function module:CleanupAddonButtonIcons()
	if self.InvalidateAddonButtonIconOptionsCache then
		self:InvalidateAddonButtonIconOptionsCache()
	end

	local icons = EnsureAddonButtonsDB()
	if not icons then
		return { removed = 0 }
	end

	MigrateCanonicalButtonSettings(icons)
	local removed = 0
	for buttonID in pairs(icons) do
		local remove = false
		if IsBlizzardMinimapButton(buttonID) or IsIgnoredMinimapButtonID(buttonID) then
			remove = true
		elseif buttonID:match("^QuestieFrame") then
			remove = true
		end
		-- Missing/unloaded widgets are absent from discovery, not deleted from the
		-- profile: their position and visibility can be restored if they return.
		if remove then
			icons[buttonID] = nil
			removed = removed + 1
		end
	end

	return { removed = removed }
end

local function PurgeBlacklistedIconSettings()
	module:CleanupAddonButtonIcons()
end

function module:GetButtonDisplayName(buttonID)
    buttonID = CanonicalizeButtonID(buttonID)
    local name = buttonID:match("^LibDBIcon10_(.+)$") or buttonID
    local button = ResolveAddonButtonFrame(buttonID)
    local object = button and button.dataObject
    local label = object and object.label
    if type(label) ~= "string" or label == "" then label = name end
    local grouping = SarychUI.AddonGrouping
    local addon = grouping.FindByName(name)
    if not addon and button then
        local texture = object and object.icon
        if not texture and button.icon and button.icon.GetTexture then texture = button.icon:GetTexture() end
        if not texture and button.GetNormalTexture then
            local normal = button:GetNormalTexture()
            texture = normal and normal.GetTexture and normal:GetTexture()
        end
        addon = grouping.FindInPath(texture)
    end
    if addon then
        if label == addon.name or label == addon.family then return addon.title end
        if not grouping.FindByName(label) then return addon.family .. " - " .. label end
    end
    return label
end

function module:IsBlizzardMinimapButton(frameName)
	return IsBlizzardMinimapButton(frameName)
end

GetButtonSettings = function(buttonID)
	buttonID = CanonicalizeButtonID(buttonID)
	if IsBlizzardMinimapButton(buttonID) then
		return nil
	end
	local icons = EnsureAddonButtonsDB()
	if not icons then return nil end
	if not icons[buttonID] then
		icons[buttonID] = BuildDefaultIconSettings(buttonID)
	end
	return icons[buttonID]
end

-- Проверка, является ли фрейм управляемой кнопкой аддона на миникарте
local function IsManagedMinimapButton(frame)
	return IsValidAddonMinimapButton(frame)
end


local function IsButtonManagedBySarychUI(frame)
	if not IsManagedMinimapButton(frame) then
		return false
	end
	local buttonID = RememberAddonButtonFrame(frame:GetName() or addonButtonIDsByFrame[frame], frame)
	local cfg = buttonID and GetButtonSettings(buttonID)
	return cfg and cfg.managed == true
end

local function ShouldParticipateInAutoHide(frame)
	if not IsButtonManagedBySarychUI(frame) then
		return false
	end
	local buttonID = RememberAddonButtonFrame(frame:GetName() or addonButtonIDsByFrame[frame], frame)
	local cfg = GetButtonSettings(buttonID)
	return cfg and cfg.shown ~= false
end

local visibilitySettings = {
	hideBorder = true, hideZoomButtons = true, hideWorldMapButton = true,
	hideClock = true, hideTracking = true, hideCalendar = true, hideInstanceDifficulty = true,
}

local function GetSetting(key, default)
	if not db then return default end
	if db.elementVisibilityEnabled == false and visibilitySettings[key] then return 0 end
	return db[key] ~= nil and db[key] or default
end

function module:ApplyWorldMapButtonVisibility()
	if not MiniMapWorldMapButton then
		return
	end

	self:InstallWorldMapButtonGuard()

	if not originalMiniMapWorldMapButtonShow then
		originalMiniMapWorldMapButtonShow = MiniMapWorldMapButton.Show
	end

	local hide = GetSetting("hideWorldMapButton", 1) == 1


	if hide then
		MiniMapWorldMapButton:Hide()
		MiniMapWorldMapButton.Show = function() end
	else
		if originalMiniMapWorldMapButtonShow then
			MiniMapWorldMapButton.Show = originalMiniMapWorldMapButtonShow
		else
			MiniMapWorldMapButton.Show = nil
		end
		MiniMapWorldMapButton:Show()
	end
end

function module:InstallWorldMapButtonGuard()
	if worldMapButtonHookInstalled or not MiniMapWorldMapButton then
		return
	end
	worldMapButtonHookInstalled = true

	if not originalMiniMapWorldMapButtonShow then
		originalMiniMapWorldMapButtonShow = MiniMapWorldMapButton.Show
	end

	hooksecurefunc(MiniMapWorldMapButton, "Show", function(self)
		if self.__SarychUIHiding then
			return
		end
		if GetSetting("hideWorldMapButton", 1) == 1 then

			self.__SarychUIHiding = true
			self:Hide()
			self.__SarychUIHiding = nil
		end
	end)
end

function module:InstallCarboniteWorldMapButtonHook()
	if carboniteMBSUHookInstalled then
		return
	end
	local Nx = _G.Nx
	if not Nx or not Nx.Map or not Nx.Map.MBSU then
		return
	end
	carboniteMBSUHookInstalled = true
	hooksecurefunc(Nx.Map, "MBSU", function()
		module:ApplyWorldMapButtonVisibility()
	end)
end

function module:ScheduleWorldMapButtonReapply(reason)

	self:InstallCarboniteWorldMapButtonHook()
	self:ApplyWorldMapButtonVisibility()

	if worldMapButtonReapplyTimer then
		self:CancelTimer(worldMapButtonReapplyTimer)
		worldMapButtonReapplyTimer = nil
	end

	local delays = { 0.5, 1.0, 2.0 }
	local step = 1
	local function scheduleNext()
		if step > #delays then
			worldMapButtonReapplyTimer = nil
			return
		end
		worldMapButtonReapplyTimer = self:ScheduleTimer(function()
			module:ApplyWorldMapButtonVisibility()
			step = step + 1
			scheduleNext()
		end, delays[step])
	end
	scheduleNext()
end

-- Надёжная проверка «курсор над миникартой»
local function FrameIsMinimapRelated(f)
	local guard = 0
	while f and f ~= UIParent and guard < 12 do
		guard = guard + 1
		if f == Minimap or f == _G.MinimapBackdrop or f == _G.MinimapCluster then
			return true
		end
		if f.__SarychUIAutoHidePrepared or f.__SarychUIMouseHooked then
			return true
		end
		f = f.GetParent and f:GetParent()
	end
	return false
end

local function IsCursorOverFrame(f)
	if not f or not f.IsVisible or not f:IsVisible() then return false end
	if f.IsMouseOver then
		local ok, over = pcall(f.IsMouseOver, f, 0,0,0,0)
		if ok then return over end
	end
	-- геометрический фолбэк
	local cx, cy = GetCursorPosition()
	local scale = (f.GetEffectiveScale and f:GetEffectiveScale()) or UIParent:GetEffectiveScale()
	cx, cy = cx/scale, cy/scale
	local L, R = f:GetLeft(), f:GetRight()
	local B, T = f:GetBottom(), f:GetTop()
	if not L or not R or not B or not T then return false end
	return cx >= L and cx <= R and cy >= B and cy <= T
end

local function IsOverMinimap()
	-- A settings window sitting over the minimap still geometrically "hits"
	-- MinimapCluster. Use mouse focus so hide plays when the cursor left us.
	local focus = GetMouseFocus and GetMouseFocus()
	if focus and focus ~= WorldFrame and focus ~= UIParent then
		if not FrameIsMinimapRelated(focus) then
			return false
		end
	end
	return IsCursorOverFrame(Minimap)
		or IsCursorOverFrame(_G.MinimapBackdrop)
		or IsCursorOverFrame(_G.MinimapCluster)
end

-- Кэш детей миникарты (оптимизация производительности)
local minimapChildrenCache = nil

-- Функция для получения кэшированных детей миникарты
local function GetMinimapChildren()
	if not minimapChildrenCache then
		RefreshMinimapChildrenCache()
	end
	return minimapChildrenCache
end

-- Функция для обновления кэша детей миникарты
function RefreshMinimapChildrenCache()
	if Minimap then
		minimapChildrenCache = { Minimap:GetChildren() }
	else
		minimapChildrenCache = {}
	end
	managedButtonsListDirty = true
end

local function InvalidateManagedButtonsList()
	managedButtonsListDirty = true
end

-- Реестр управляемых кнопок (обновляется при scan/layout и при смене зоны)
local function RebuildManagedButtonsList()
	wipe(managedButtonsList)
	local seen = {}

	local icons = EnsureAddonButtonsDB()
	if icons then
		for buttonID in pairs(icons) do
			if not IsBlizzardMinimapButton(buttonID) then
				local button = ResolveAddonButtonFrame(buttonID)
				if button and ShouldParticipateInAutoHide(button) and not seen[button] then
					seen[button] = true
					managedButtonsList[#managedButtonsList + 1] = button
				end
			end
		end
	end

	for _, child in ipairs(GetMinimapChildren()) do
		if ShouldParticipateInAutoHide(child) and not seen[child] then
			seen[child] = true
			managedButtonsList[#managedButtonsList + 1] = child
		end
	end

	managedButtonsListDirty = false
end

local function GetManagedButtons()
	if managedButtonsListDirty or #managedButtonsList == 0 then
		RefreshMinimapChildrenCache()
		RebuildManagedButtonsList()
	end
	return managedButtonsList
end

-- Проверка, находится ли курсор над кнопками аддонов
local function IsOverAddonButtons()
	for _, button in ipairs(GetManagedButtons()) do
		if IsCursorOverFrame(button) then
			return true
		end
	end
	return false
end

-- Объявляем функции HideMinimapButtons и ShowMinimapButtons заранее, чтобы они были доступны в замыканиях
local HideMinimapButtons, ShowMinimapButtons

-- Безопасные функции фейда (защита от отсутствия UIFrameFade*)
local function SafeFadeOut(frame, t, from, to)
	if UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(frame) end
	if UIFrameFadeOut then
		UIFrameFadeOut(frame, t, from, to)
	else
		frame:SetAlpha(to or 0)
	end
end

local function SafeFadeIn(frame, t, from, to)
	if UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(frame) end
	if UIFrameFadeIn then
		UIFrameFadeIn(frame, t, from, to)
	else
		frame:SetAlpha(to or 1)
	end
end

-- Хелперы наблюдения за курсором (AceTimer + AceHook)

local function StopMouseWatch()
	if mouseWatchTicker then module:CancelTimer(mouseWatchTicker); mouseWatchTicker = nil end
	if pendingHideTimer then module:CancelTimer(pendingHideTimer); pendingHideTimer = nil end
	if mouseWatchHooksInstalled then
		module:UnhookAll()
		mouseWatchHooksInstalled = false
		for _, button in ipairs(GetManagedButtons()) do
			button.__SarychUIMouseHooked = nil
		end
	end
end

local function InstallButtonMouseHooks()
	for _, button in ipairs(GetManagedButtons()) do
		if button.HookScript and not button.__SarychUIMouseHooked then
			button.__SarychUIMouseHooked = true
			module:SecureHookScript(button, "OnEnter", function()
				if areButtonsVisible then cancelPending() end
			end)
			module:SecureHookScript(button, "OnLeave", function()
				if areButtonsVisible then armHide() end
			end)
			module:SecureHookScript(button, "OnMouseUp", function()
				-- Opening another addon's config from this button: start hide
				-- so leaving the cursor does not get stuck in "still over minimap".
				if areButtonsVisible then armHide() end
			end)
		end
	end
end

local function EnsureMouseWatchHooks()
	if mouseWatchHooksInstalled then
		return
	end
	mouseWatchHooksInstalled = true

	local hideDelay = GetSetting('hideDelay', 0.5)

	armHide = function()
		if pendingHideTimer then module:CancelTimer(pendingHideTimer) end
		pendingHideTimer = module:ScheduleTimer(function()
			if areButtonsVisible and not IsOverMinimap() and not IsOverAddonButtons() then
				HideMinimapButtons()
			end
		end, hideDelay)
	end

	cancelPending = function()
		if pendingHideTimer then module:CancelTimer(pendingHideTimer); pendingHideTimer = nil end
	end

	for _, fr in next, { Minimap, _G.MinimapBackdrop, _G.MinimapCluster } do
		if fr and fr.HookScript then
			module:SecureHookScript(fr, "OnEnter", function()
				if areButtonsVisible then cancelPending() end
			end)
			module:SecureHookScript(fr, "OnLeave", function()
				if areButtonsVisible then armHide() end
			end)
		end
	end

	InstallButtonMouseHooks()
end

local function StartMouseWatch()
	EnsureMouseWatchHooks()
	if mouseWatchTicker then
		return
	end
	mouseWatchTicker = module:ScheduleRepeatingTimer(function()
		if not areButtonsVisible then return end
		if IsOverMinimap() or IsOverAddonButtons() then
			cancelPending()
			return
		end
		-- Allow hide even during the show fade - otherwise opening a nested
		-- settings window while buttons are animating in leaves them stuck.
		if isAnimatingShow then
			HideMinimapButtons()
			return
		end
		if not pendingHideTimer then armHide() end
	end, 0.2)
end

local function StoreOriginalFunctions()
	-- Store original GameTimeFrame Show function
	if GameTimeFrame and not originalGameTimeFrameShow then
		originalGameTimeFrameShow = GameTimeFrame.Show
	end
	
	-- Store original TimeManagerClockButton Show function
	if TimeManagerClockButton and not originalTimeManagerClockButtonShow then
		originalTimeManagerClockButtonShow = TimeManagerClockButton.Show
	end
	
	-- Store original MiniMapTracking Show function
	if MiniMapTracking and not originalMiniMapTrackingShow then
		originalMiniMapTrackingShow = MiniMapTracking.Show
	end

	-- FrameXML updates this frame on PLAYER_DIFFICULTY_CHANGED and
	-- UPDATE_INSTANCE_INFO. Preserve Show so SUI can return ownership without
	-- forcing the flag to appear outside an instance.
	local difficulty = _G["MiniMapInstanceDifficulty"]
	if difficulty and not originalMiniMapInstanceDifficultyShow then
		originalMiniMapInstanceDifficultyShow = difficulty.Show
	end
end

local function RefreshBlizzardInstanceDifficulty(frame)
	if not frame then return end

	-- Use the FrameXML event script so the client remains responsible for the
	-- 10/25 text and normal/heroic texture coordinates.
	local onEvent = frame.GetScript and frame:GetScript("OnEvent")
	if onEvent then
		pcall(onEvent, frame, "UPDATE_INSTANCE_INFO")
	elseif type(MiniMapInstanceDifficulty_OnEvent) == "function" then
		pcall(MiniMapInstanceDifficulty_OnEvent, frame, "UPDATE_INSTANCE_INFO")
	end
end

local function RestoreInstanceDifficultyVisibility()
	local difficulty = _G["MiniMapInstanceDifficulty"]
	if not difficulty then return end

	if originalMiniMapInstanceDifficultyShow then
		difficulty.Show = originalMiniMapInstanceDifficultyShow
	else
		difficulty.Show = nil
	end
	RefreshBlizzardInstanceDifficulty(difficulty)
end

local function ApplyInstanceDifficultySettings()
	local difficulty = _G["MiniMapInstanceDifficulty"]
	if not difficulty then return end

	StoreOriginalFunctions()
	if GetSetting("hideInstanceDifficulty", 0) == 1 then
		difficulty:Hide()
		difficulty.Show = function() end
	else
		RestoreInstanceDifficultyVisibility()
	end
end

local function ApplyCalendarSettings()
	if not GameTimeFrame then 
		-- Try to find GameTimeFrame by name if it exists but not accessible
		GameTimeFrame = _G["GameTimeFrame"]
		if not GameTimeFrame then return end
	end
	
	-- Always store original function first
	StoreOriginalFunctions()
	
	if GetSetting('hideCalendar', 1) == 1 then
		-- Hide calendar
		GameTimeFrame:Hide()
		GameTimeFrame.Show = function() end
	else
		-- Show calendar - restore original function and show
		if originalGameTimeFrameShow then
			GameTimeFrame.Show = originalGameTimeFrameShow
		else
			GameTimeFrame.Show = nil
		end
		-- Force show the frame multiple times to ensure it appears
		GameTimeFrame:Show()
		GameTimeFrame:SetAlpha(1)
	end
end

-- Подготовка кнопки: один раз Show(), далее только alpha/EnableMouse (без Show/Hide при toggle)
local function PrepareManagedButtonForAutoHide(button)
	if not button then return end
	if not button:IsShown() then
		button:Show()
	end
	if button.__SarychUIAutoHidePrepared then
		return
	end
	button.__SarychUIAutoHidePrepared = true
	button.__SarychUILastShown = false
end

local function SetManagedButtonRuntimeVisible(button, visible, fadeTime)
	if not button then return end
	PrepareManagedButtonForAutoHide(button)

	-- The owner may restore alpha/mouse input after login or a button refresh.
	-- A cached state (including first-time preparation) is not actual visibility.
	local a = button:GetAlpha() or 0
	if visible then
		if button.EnableMouse then button:EnableMouse(true) end
		if button.Enable then button:Enable() end
		if fadeTime > 0 and a < 1 then
			SafeFadeIn(button, fadeTime, max(0, a), 1)
		else
			button:SetAlpha(1)
		end
	else
		if activeAddonButtonDrag == button then StopManagedButtonDrag(button, true, true) end
		if button.EnableMouse then button:EnableMouse(false) end
		if button.Disable then button:Disable() end
		if fadeTime > 0 and a > 0 then
			SafeFadeOut(button, fadeTime, a, 0)
		else
			button:SetAlpha(0)
		end
	end
	button.__SarychUILastShown = visible
end

local function DisableMinimapButton(button)
	if activeAddonButtonDrag == button then StopManagedButtonDrag(button, true, true) end
	PrepareManagedButtonForAutoHide(button)
	button:SetAlpha(0)
	button:EnableMouse(false)
	if button.Disable then button:Disable() end
	button.__SarychUILastShown = false
end

local function EnableMinimapButton(button)
	PrepareManagedButtonForAutoHide(button)
	button:SetAlpha(1)
	button:EnableMouse(true)
	if button.Enable then button:Enable() end
	button.__SarychUILastShown = true
end

HideMinimapButtons = function()

	InvalidateManagedButtonsList()
	local buttons = GetManagedButtons()

	local fadeTime = GetSetting('fadeTime', 0.1)
	isAnimatingShow = false
	areButtonsVisible = false
	if #buttons == 0 then return end

	if PlaySound then
		PlaySound("UChatScrollButton")
	end

	for _, button in ipairs(buttons) do
		SetManagedButtonRuntimeVisible(button, false, fadeTime)
	end

	if fadeTime > 0 then
		SuiTimer.After(fadeTime + 0.05, function()
			for _, button in ipairs(GetManagedButtons()) do
				if not areButtonsVisible then
					button:SetAlpha(0)
					if button.EnableMouse then button:EnableMouse(false) end
					if button.Disable then button:Disable() end
					button.__SarychUILastShown = false
				end
			end
		end)
	end

end

ShowMinimapButtons = function()

	InvalidateManagedButtonsList()
	local buttons = GetManagedButtons()
	if #buttons == 0 then
		isAnimatingShow = false
		areButtonsVisible = false
		return
	end

	local fadeTime = GetSetting('fadeTime', 0.1)
	isAnimatingShow = true
	areButtonsVisible = true

	if PlaySound then
		PlaySound("UChatScrollButton")
	end

	for _, button in ipairs(buttons) do
		SetManagedButtonRuntimeVisible(button, true, fadeTime)
	end

	StartMouseWatch()

	if fadeTime > 0 then
		SuiTimer.After(fadeTime + 0.1, function()
			for _, button in ipairs(GetManagedButtons()) do
				if areButtonsVisible then
					button:SetAlpha(1)
					button.__SarychUILastShown = true
				end
			end
			isAnimatingShow = false
		end)
	else
		isAnimatingShow = false
	end

end

local function InstallMinimapMouseHandler()
	if not Minimap then return end

	Minimap:SetScript("OnMouseUp", function(self, btn)
		if btn == "LeftButton" then
			if IsShiftKeyDown() and GetSetting('leftClickEnabled', 1) == 1 then
				Minimap_OnClick(self)
			elseif not IsShiftKeyDown() and #GetManagedButtons() == 0 then
				-- No addon buttons to reveal: retain the native minimap click.
				HideMinimapButtons()
				Minimap_OnClick(self)
			else
				if GetSetting('buttonsEnabled', 1) == 1 then
					if areButtonsVisible then
						HideMinimapButtons()
					elseif not isAnimatingShow then
						ShowMinimapButtons()
					end
				end
			end
		elseif btn == "RightButton" and GetSetting('rightClickEnabled', 1) == 1 then
			ToggleCalendar()
		elseif btn == "MiddleButton" and GetSetting('middleClickEnabled', 1) == 1 then
			ToggleDropDownMenu(1, nil, MiniMapTrackingDropDown, self)
		end
	end)
end

local function HandleMinimapWorldChanged(event)
	if not active or not db or not db.enabled then return end

	isAnimatingShow = false
	if pendingHideTimer then module:CancelTimer(pendingHideTimer); pendingHideTimer = nil end

	RefreshMinimapChildrenCache()

	if GetSetting('buttonsEnabled', 1) == 1 then
		areButtonsVisible = false
		StopMouseWatch()
		InstallMinimapMouseHandler()
	end

	-- ApplySettings already places the icon layout synchronously. Deferring this
	-- by 0.3s displayed the native layout first and scheduled a duplicate pass.
	if event == "PLAYER_ENTERING_WORLD" then
		module:ApplySettings()
	else
		module:ApplyAddonButtonLayout(true)
	end
	if GetSetting('buttonsEnabled', 1) == 1 then
		for _, button in ipairs(GetManagedButtons()) do DisableMinimapButton(button) end
	end
end

local function EnsureZoneRefreshListener()
	if zoneRefreshFrame then return end
	zoneRefreshFrame = CreateFrame("Frame")
	zoneRefreshFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	zoneRefreshFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
	zoneRefreshFrame:RegisterEvent("ZONE_CHANGED")
	zoneRefreshFrame:SetScript("OnEvent", function(_, event)
		HandleMinimapWorldChanged(event)
	end)
end

local function StopZoneRefreshListener()
	if not zoneRefreshFrame then return end
	zoneRefreshFrame:UnregisterAllEvents()
	zoneRefreshFrame:SetScript("OnEvent", nil)
	zoneRefreshFrame = nil
end


function module:ApplyMinimapScale(restore)
    if not MinimapCluster then return end
    if not restore and GetSetting('scalingEnabled', 0) == 1 then
        if self._originalMinimapScale == nil then
            self._originalMinimapScale = MinimapCluster:GetScale()
        end
        local scale = tonumber(GetSetting('minimapScale', 1.0)) or 1.0
        MinimapCluster:SetScale(math.max(0.5, math.min(2.0, scale)))
    elseif self._originalMinimapScale ~= nil then
        MinimapCluster:SetScale(self._originalMinimapScale)
        self._originalMinimapScale = nil
    end
end

local function SetupMinimap()
    module:ApplyMinimapScale()
	-- Безопасно включи мышь и хитбокс
	if Minimap.EnableMouse then Minimap:EnableMouse(true) end
	if Minimap.SetHitRectInsets then Minimap:SetHitRectInsets(0,0,0,0) end
	
	-- Hide border
	if GetSetting('hideBorder', 1) == 1 then
		MinimapBorderTop:Hide()
	else
		MinimapBorderTop:Show()
	end
	
	-- Hide zoom buttons
	if GetSetting('hideZoomButtons', 1) == 1 then
		MinimapZoomIn:Hide()
		MinimapZoomOut:Hide()
	else
		MinimapZoomIn:Show()
		MinimapZoomOut:Show()
	end
	
	-- Hide world map button (SarychUI «Внешний вид» - единственный источник управления)
	module:ApplyWorldMapButtonVisibility()
	
	-- Hide clock
	if GetSetting('hideClock', 0) == 1 then
		if TimeManagerClockButton then
			StoreOriginalFunctions()
			TimeManagerClockButton:Hide()
			TimeManagerClockButton.Show = function() end
		end
	else
		if TimeManagerClockButton then
			if originalTimeManagerClockButtonShow then
				TimeManagerClockButton.Show = originalTimeManagerClockButtonShow
			else
				TimeManagerClockButton.Show = nil
			end
			TimeManagerClockButton:Show()
		end
	end
	
	-- Move zone text
	if GetSetting('moveZoneText', 1) == 1 then
		local zoneTextOffsetX = GetSetting('zoneTextOffsetX', 0)
		local zoneTextOffsetY = GetSetting('zoneTextOffsetY', 4)
		MinimapZoneText:ClearAllPoints()
		MinimapZoneText:SetPoint("TOPLEFT", "MinimapZoneTextButton", "TOPLEFT", zoneTextOffsetX, zoneTextOffsetY)
	else
		MinimapZoneText:ClearAllPoints()
		MinimapZoneText:SetPoint("TOPLEFT", "MinimapZoneTextButton", "TOPLEFT", 0, 0)
	end
	
	-- Hide tracking
	if GetSetting('hideTracking', 1) == 1 then
		StoreOriginalFunctions()
		MiniMapTracking:Hide()
		MiniMapTracking.Show = function() end
	else
		if originalMiniMapTrackingShow then
			MiniMapTracking.Show = originalMiniMapTrackingShow
		else
			MiniMapTracking.Show = nil
		end
		MiniMapTracking:Show()
	end
	
	-- Hide calendar
	ApplyCalendarSettings()

	-- Standard FrameXML dungeon/raid difficulty flag. Its own event handler
	-- decides whether it should currently be visible and which mode to display.
	ApplyInstanceDifficultySettings()
	
	-- Mouse wheel zoom (FrostAtomUI: click the Blizzard zoom buttons so they play their sound)
	if GetSetting('wheelEnabled', 1) == 1 then
		local playSound = GetSetting('wheelZoomSound', 1) == 1
		Minimap:EnableMouseWheel(true)
		Minimap:SetScript("OnMouseWheel", function(_, z)
			if z > 0 then
				if playSound and MinimapZoomIn then
					MinimapZoomIn:Click()
				else
					local zoom = Minimap:GetZoom()
					if zoom < 5 then
						Minimap:SetZoom(zoom + 1)
					end
				end
			elseif z < 0 then
				if playSound and MinimapZoomOut then
					MinimapZoomOut:Click()
				else
					local zoom = Minimap:GetZoom()
					if zoom > 0 then
						Minimap:SetZoom(zoom - 1)
					end
				end
			end
		end)
	else
		Minimap:EnableMouseWheel(false)
		Minimap:SetScript("OnMouseWheel", nil)
	end
	
	-- Mouse clicks
	InstallMinimapMouseHandler()
	
	-- Управление кнопками аддонов (автоскрытие по клику)
	if GetSetting('buttonsEnabled', 1) == 1 then
		StopMouseWatch()
		isAnimatingShow = false
		for _, button in ipairs(GetManagedButtons()) do
			DisableMinimapButton(button)
		end
		areButtonsVisible = false
	else
		StopMouseWatch()
		isAnimatingShow = false
		areButtonsVisible = true
	end
end

local function ResetMinimapToDefaults()
    local defaults = SarychUI and SarychUI.defaults and SarychUI.defaults.profile and SarychUI.defaults.profile.modules and SarychUI.defaults.profile.modules.minimap
    local defA = (defaults and defaults.minimapA) or "TOPRIGHT"
    local defR = (defaults and defaults.minimapR) or "TOPRIGHT"
    local defX = (defaults and defaults.minimapX) or 0
    local defY = (defaults and defaults.minimapY) or 0
    -- apply immediately
    MinimapCluster.ignoreFramePositionManager = false
    if MinimapCluster.SetUserPlaced then pcall(MinimapCluster.SetUserPlaced, MinimapCluster, false) end
    MinimapCluster:ClearAllPoints()
    MinimapCluster:SetPoint(defA, UIParent, defR, defX, defY)
end

local function SaveCurrentCustomPosition()
    if not db then return end
    db.minimapSavedA = db.minimapA or "TOPRIGHT"
    db.minimapSavedR = db.minimapR or "TOPRIGHT"
    db.minimapSavedX = db.minimapX ~= nil and db.minimapX or (db.offsetX or 0)
    db.minimapSavedY = db.minimapY ~= nil and db.minimapY or (db.offsetY or 0)
end

function module:GetPositionRange(axis, point, relativePoint)
    local minX, maxX, minY, maxY = SarychUI.ScreenPosition:GetOffsetBounds(MinimapCluster,
        point or GetSetting('minimapA', "TOPRIGHT"),
        relativePoint or GetSetting('minimapR', "TOPRIGHT"))
    if axis == "y" then return minY, maxY end
    return minX, maxX
end

local function MoveMinimap()
    if GetSetting('positioningEnabled', 0) == 1 then
        local point = GetSetting('minimapA', "TOPRIGHT")
        local relPoint = GetSetting('minimapR', "TOPRIGHT")
        -- Options sliders write offsetX/Y; drag also writes minimapX/Y.
        -- Prefer the slider keys so /sui offsets actually move the cluster.
        local x = GetSetting('offsetX', GetSetting('minimapX', 0))
        local y = GetSetting('offsetY', GetSetting('minimapY', 0))
        local minX, maxX = module:GetPositionRange("x", point, relPoint)
        local minY, maxY = module:GetPositionRange("y", point, relPoint)
        x = math.max(minX, math.min(maxX, x))
        y = math.max(minY, math.min(maxY, y))
        db.offsetX, db.minimapX, db.minimapSavedX = x, x, x
        db.offsetY, db.minimapY, db.minimapSavedY = y, y, y
        MinimapCluster.ignoreFramePositionManager = true
        if MinimapCluster.SetUserPlaced then
            pcall(MinimapCluster.SetUserPlaced, MinimapCluster, true)
        end
        local data = SarychUI.DragMode and SarychUI.DragMode.GetFrameData and SarychUI.DragMode:GetFrameData("minimap")
        if data and data.frame == MinimapCluster and data.ApplyAnchor then
            data:ApplyAnchor(point, relPoint, x, y, UIParent)
        else
            MinimapCluster:ClearAllPoints()
            local setPoint = (data and data.originalSetPoint) or MinimapCluster.SetPoint
            setPoint(MinimapCluster, point, UIParent, relPoint, x, y)
        end
    else
        -- Restore Blizzard-managed position (real-time)
        MinimapCluster.ignoreFramePositionManager = false
        if MinimapCluster.SetUserPlaced then pcall(MinimapCluster.SetUserPlaced, MinimapCluster, false) end
        MinimapCluster:ClearAllPoints()
        -- Prefer our defaults explicitly to avoid layout races
        ResetMinimapToDefaults()
    end
end

local function ApplyButtonPosition(button, cfg, force, buttonID)
	if not button or not cfg or not Minimap or not cfg.managed then
		return
	end
	-- /sui is the other input path for the same cfg.angle value. A direct entry
	-- is authoritative and cancels an unfinished mouse drag before applying it.
	if force and activeAddonButtonDrag == button then
		StopManagedButtonDrag(button, false, true)
	end
	if button._SarychUIDragging and not force then
		return
	end
	if force then
		button._SarychUIDragging = nil
	end

	if button:GetParent() ~= Minimap then
		button:SetParent(Minimap)
	end
	if button.SetFrameStrata then
		button:SetFrameStrata("LOW")
	end

	local angle = cfg.angle or DEFAULT_ICON_SETTINGS.angle
	local radius = cfg.radius or DEFAULT_ICON_SETTINGS.radius
	local scale = cfg.scale or DEFAULT_ICON_SETTINGS.scale

	if button.SetIgnoreParentScale then
		pcall(button.SetIgnoreParentScale, button, true)
	end

	local radians = rad(angle)
	local x = cos(radians) * radius
	local y = sin(radians) * radius

	local needsScale = force or button.__SarychUILastScale ~= scale
	local needsPosition = force
		or button.__SarychUILastAngle ~= angle
		or button.__SarychUILastRadius ~= radius
		or button.__SarychUILastPosX ~= x
		or button.__SarychUILastPosY ~= y

	if needsScale then
		if button.SetScale then
			button:SetScale(scale)
		end
		button.__SarychUILastScale = scale
	end

	if needsPosition then
		button:ClearAllPoints()
		button:SetPoint("CENTER", Minimap, "CENTER", x, y)
		button.__SarychUILastAngle = angle
		button.__SarychUILastRadius = radius
		button.__SarychUILastPosX = x
		button.__SarychUILastPosY = y
	end

	if button.db then
		button.db.minimapPos = nil
	end

	InstallSarychUIButtonDrag(button, buttonID or button:GetName())

	if button.EnableMouse then
		button:EnableMouse(true)
	end


end

local function ApplySingleButtonLayout(buttonID, button, force)
	buttonID = CanonicalizeButtonID(buttonID)
	local cfg = GetButtonSettings(buttonID)
	if not cfg then
		return
	end

	if not button then
		button = ResolveAddonButtonFrame(buttonID)
	end
	if not button or not IsValidAddonMinimapButton(button) then
		return
	end

	if force then
		ClearButtonLayoutCache(button, buttonID)
	end

	if not cfg.managed then
		UninstallSarychUIButtonDrag(button)
		return
	end

	if cfg.shown == false then
		DisableMinimapButton(button)
		return
	end

	ApplyButtonPosition(button, cfg, force, buttonID)

	if GetSetting("buttonsEnabled", 1) == 1 then
		if areButtonsVisible then
			EnableMinimapButton(button)
		else
			DisableMinimapButton(button)
		end
	else
		EnableMinimapButton(button)
	end
end

local function ApplyAddonButtonLayoutNow(force)
	if not db or not db.enabled or not Minimap then
		return
	end

	if force then

	end


	EnsureAddonButtonsDB()
	MigrateCanonicalButtonSettings(db.addonButtons.icons)
	RefreshMinimapChildrenCache()

    for _, buttonID in ipairs(module:GetLiveAddonButtonIDs()) do
        ApplySingleButtonLayout(buttonID, ResolveAddonButtonFrame(buttonID), force)
    end

	RebuildManagedButtonsList()
	if mouseWatchHooksInstalled then
		InstallButtonMouseHooks()
	end

end

function module:ApplyAddonButtonLayout(force)
	if force then
		layoutForcePending = true
	end
	if layoutPending then
		return
	end
	layoutPending = true
	SuiTimer.After(0, function()
		layoutPending = false
		local doForce = layoutForcePending
		layoutForcePending = false
		ApplyAddonButtonLayoutNow(doForce)
	end)
end

function module:ScanAddonMinimapButtons()
	if not db or not db.enabled then
		return lastMinimapButtonScanStats
	end

	self:CleanupAddonButtonIcons()
	local icons = EnsureAddonButtonsDB()
	if not icons then
		return nil
	end

    RefreshMinimapChildrenCache()
    local ids, stats = self:GetLiveAddonButtonIDs()
    for _, buttonID in ipairs(ids) do
        if not icons[buttonID] then
            icons[buttonID] = BuildDefaultIconSettings(buttonID)
            stats.added = stats.added + 1
        end
    end

	lastMinimapButtonScanStats = stats

	layoutPending = false
	layoutForcePending = false
	ApplyAddonButtonLayoutNow(true)
	return stats
end

local minimapPingHooked = false

local function Fix_MinimapPing()
	if minimapPingHooked or not MinimapPing or not MinimapPing.HookScript then
		return
	end
	minimapPingHooked = true
	MinimapPing:HookScript("OnUpdate", function(self, elapsed)
        if not db or not db.enabled then return end
		if self.fadeOut or (self.timer or 0) > MINIMAPPING_FADE_TIMER then
			Minimap_SetPing(Minimap:GetPingPosition())
		end
	end)
end

-- Initialize module
function module:Initialize()
	db = self.addon.db.profile.modules[moduleName]
	if not db then return end

	EnsureAddonButtonsDB()

	-- migrate legacy group settings
	db.addonButtonsPosition = nil
	db.addonButtonsDirection = nil
	db.addonButtonsSpacing = nil
	db.addonButtonsScale = nil
	db.addonButtonsLayout = nil
	db.iconPositions = nil
	PurgeBlacklistedIconSettings()
end

function module:EnsureMinimapDragRegistration()
    if SarychUI.DragMode and MinimapCluster then
        -- Register only once
        local alreadyRegistered = SarychUI.DragMode.GetFrameData and SarychUI.DragMode:GetFrameData("minimap") ~= nil
        if not alreadyRegistered then
            SarychUI.DragMode:RegisterFrame("minimap", MinimapCluster, {
            dragPoint = "CENTER",
			dragOffsetX = 0,
			dragOffsetY = 0,
			overlayFrame = Minimap,
			dragText = "Миникарта",
			scaleFrame = MinimapCluster,
			interceptSetPoint = true,
			getPoint = function()
                return {
                    GetSetting('minimapA', "TOPRIGHT"),
                    UIParent,
                    GetSetting('minimapR', "TOPRIGHT"),
                    GetSetting('offsetX', GetSetting('minimapX', 0)),
                    GetSetting('offsetY', GetSetting('minimapY', 0))
                }
			end,
			-- Scale is managed by ApplyMinimapScale independently of edit mode.
			onPositionChanged = function(point, relativePoint, xOfs, yOfs)
                local panel = SarychUI and (SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel)
                if panel and panel.IsOpen and panel:IsOpen() and panel.OnDragPosition then
                    if panel:OnDragPosition("minimap", xOfs, yOfs, point, relativePoint) then
                        return
                    end
                end
                SarychUI.db.profile.modules[moduleName].minimapA = point
                SarychUI.db.profile.modules[moduleName].minimapR = relativePoint
                SarychUI.db.profile.modules[moduleName].minimapX = xOfs
                SarychUI.db.profile.modules[moduleName].minimapY = yOfs
                -- Keep legacy offsets in sync for slider UI
                SarychUI.db.profile.modules[moduleName].offsetX = xOfs
                SarychUI.db.profile.modules[moduleName].offsetY = yOfs
                -- Update saved custom position
                SarychUI.db.profile.modules[moduleName].minimapSavedA = point
                SarychUI.db.profile.modules[moduleName].minimapSavedR = relativePoint
                SarychUI.db.profile.modules[moduleName].minimapSavedX = xOfs
                SarychUI.db.profile.modules[moduleName].minimapSavedY = yOfs
				MoveMinimap()
			end
            })
        end
    end
end

-- Enable module
function module:Enable()
	-- Profile selection can change between ADDON_LOADED and PLAYER_LOGIN.
	db = self.addon.db.profile.modules[moduleName]
	-- Обновляем кэш детей миникарты при включении модуля
	RefreshMinimapChildrenCache()
	if not db or not db.enabled then return end
	active = true
	lifecycleGeneration = lifecycleGeneration + 1
	local generation = lifecycleGeneration
	
	StopMouseWatch() -- останавливаем наблюдение при включении модуля
	
	offsetX = GetSetting('offsetX', 0)
	offsetY = GetSetting('offsetY', 0)
	
	SetupMinimap()
	MoveMinimap()
	Fix_MinimapPing()

	self:ScanAddonMinimapButtons()
	self:InstallCarboniteWorldMapButtonHook()
	self:ApplyWorldMapButtonVisibility()
	EnsureZoneRefreshListener()
	
	-- Регистрируем событие для позиционирования новых иконок
	iconPositionFrame = iconPositionFrame or CreateFrame("Frame")
	iconPositionFrame:RegisterEvent("ADDON_LOADED")
	iconPositionFrame:SetScript("OnEvent", function(self, event, addonName)
		if event == "ADDON_LOADED" then
			RefreshMinimapChildrenCache()
			SuiTimer.After(0.5, function()
				if not active or generation ~= lifecycleGeneration then return end
				module:ApplyAddonButtonLayout(true)
			end)
		end
	end)
	
	-- Также позиционируем иконки периодически для новых загруженных аддонов
	if iconTicker then module:CancelTimer(iconTicker); iconTicker = nil end
	iconTicker = module:ScheduleRepeatingTimer(function()
		if not db or not db.enabled then return end
		module:ApplyAddonButtonLayout(false)

	end, 5)
	
	-- Register with Drag Mode system
	self:EnsureMinimapDragRegistration()
    if SarychUI.DragMode and MinimapCluster then
		-- Apply edit mode state from settings
		local enabled = GetSetting('positioningEnabled', 0) == 1
		local showDragFrame = GetSetting('showDragFrame', 0) == 1
		local showGrid = GetSetting('showGrid', 0) == 1
		SarychUI.DragMode:EnableEditMode("minimap", enabled, showDragFrame, showGrid)
		SarychUI.DragMode:ShowGrid(showGrid and enabled)
	end
	
	-- Delayed calendar initialization
	if not GameTimeFrame then
		-- Wait for GameTimeFrame to be created
		local frame = CreateFrame("Frame")
		frame:RegisterEvent("ADDON_LOADED")
		frame:SetScript("OnEvent", function(self, event, addonName)
			if not active or generation ~= lifecycleGeneration then
				self:UnregisterAllEvents()
				self:SetScript("OnEvent", nil)
				return
			end
			if addonName == "Blizzard_Calendar" or GameTimeFrame then
				ApplyCalendarSettings()
				self:UnregisterEvent("ADDON_LOADED")
				self:SetScript("OnEvent", nil)
			end
		end)
	else
		ApplyCalendarSettings()
	end

	self:ApplyVisibilitySettings()
end

-- Disable module
function module:Disable()
	self:ApplyMinimapScale(true)
	active = false
	lifecycleGeneration = lifecycleGeneration + 1
	local generation = lifecycleGeneration
	if iconPositionFrame then iconPositionFrame:UnregisterAllEvents() end
	self:DisableVisibility()
	StopMouseWatch()
	StopZoneRefreshListener()
	isAnimatingShow = false
	areButtonsVisible = false
	if iconTicker then module:CancelTimer(iconTicker); iconTicker = nil end
	if worldMapButtonReapplyTimer then module:CancelTimer(worldMapButtonReapplyTimer); worldMapButtonReapplyTimer = nil end
	
	-- Restore defaults
	MinimapBorderTop:Show()
	MinimapZoomIn:Show()
	MinimapZoomOut:Show()
	if MiniMapWorldMapButton then
		if originalMiniMapWorldMapButtonShow then
			MiniMapWorldMapButton.Show = originalMiniMapWorldMapButtonShow
		else
			MiniMapWorldMapButton.Show = nil
		end
		MiniMapWorldMapButton:Show()
	end
	
	if TimeManagerClockButton then
		if originalTimeManagerClockButtonShow then
			TimeManagerClockButton.Show = originalTimeManagerClockButtonShow
		else
			TimeManagerClockButton.Show = nil
		end
		TimeManagerClockButton:Show()
	end
	
	MinimapZoneText:ClearAllPoints()
	MinimapZoneText:SetPoint("TOPLEFT", "MinimapZoneTextButton", "TOPLEFT", 0, 0)
	
	if originalMiniMapTrackingShow then
		MiniMapTracking.Show = originalMiniMapTrackingShow
	else
		MiniMapTracking.Show = nil
	end
	MiniMapTracking:Show()
	
	if GameTimeFrame then
		if originalGameTimeFrameShow then
			GameTimeFrame.Show = originalGameTimeFrameShow
		else
			GameTimeFrame.Show = nil
		end
		GameTimeFrame:Show()
	end

	RestoreInstanceDifficultyVisibility()
	
	Minimap:EnableMouseWheel(false)
	Minimap:SetScript("OnMouseWheel", nil)
	Minimap:SetScript("OnMouseUp", Minimap_OnClick)
	
	for _, button in ipairs(GetManagedButtons()) do
		UninstallSarychUIButtonDrag(button)
		EnableMinimapButton(button)
	end
	
	-- Restore to our defined defaults
    ResetMinimapToDefaults()
	-- Extra safeguard: do a delayed reset to win races with Blizzard layout
	if SuiTimer and SuiTimer.After then
		local function ResetIfStillDisabled()
			if not active and generation == lifecycleGeneration then
				ResetMinimapToDefaults()
			end
		end
		SuiTimer.After(0, ResetIfStillDisabled)
		SuiTimer.After(0.1, ResetIfStillDisabled)
	end
	
	-- Unregister from Drag Mode system
    if SarychUI.DragMode then
        -- Ensure edit mode and grid are disabled before unregistering
        SarychUI.DragMode:EnableEditMode("minimap", false, false, false)
        SarychUI.DragMode:ShowGrid(false)
        SarychUI.DragMode:UnregisterFrame("minimap")
	end
end

-- Refresh configuration
function module:RefreshConfig()
	db = self.addon.db.profile.modules[moduleName]
	self:Disable()
	self:Enable()
	
	-- Force calendar update after refresh
	if db and db.enabled then
		ApplyCalendarSettings()
	end
end

-- Apply settings (for options UI)
function module:ApplySettings()
	if not db or not db.enabled then return end
	StopMouseWatch() -- останавливаем наблюдение при применении настроек
	SetupMinimap()
    MoveMinimap()
	
	-- Позиционирование иконок аддонов (настройки - немедленно, с force)
	layoutPending = false
	layoutForcePending = false
	ApplyAddonButtonLayoutNow(true)
	ApplyCalendarSettings()
    if SarychUI.DragMode then
		local enabled = GetSetting('positioningEnabled', 0) == 1
		local showDragFrame = GetSetting('showDragFrame', 0) == 1
		local showGrid = GetSetting('showGrid', 0) == 1
        if enabled then
            -- Positioning may have been disabled since the module was enabled.
            self:EnsureMinimapDragRegistration()
            -- If there is a saved custom position and current is missing, restore it
            if (db.minimapA == nil or db.minimapR == nil or db.minimapX == nil or db.minimapY == nil)
                and db.minimapSavedA and db.minimapSavedR and db.minimapSavedX ~= nil and db.minimapSavedY ~= nil then
                db.minimapA = db.minimapSavedA
                db.minimapR = db.minimapSavedR
                db.minimapX = db.minimapSavedX
                db.minimapY = db.minimapSavedY
                db.offsetX = db.minimapSavedX
                db.offsetY = db.minimapSavedY
            end
            SarychUI.DragMode:EnableEditMode("minimap", true, showDragFrame, showGrid)
            SarychUI.DragMode:SetFramePosition("minimap",
                GetSetting('minimapA', "TOPRIGHT"),
                GetSetting('minimapR', "TOPRIGHT"),
                GetSetting('offsetX', GetSetting('minimapX', 0)),
                GetSetting('offsetY', GetSetting('minimapY', 0)))
            SarychUI.DragMode:ShowGrid(showGrid)
        else
            -- Disable edit mode; keep registration to avoid lifecycle churn
            SarychUI.DragMode:EnableEditMode("minimap", false, false, false)
            SarychUI.DragMode:ShowGrid(false)
            -- Unregister so intercepts don't block Blizzard manager
            if SarychUI.DragMode.GetFrameData and SarychUI.DragMode:GetFrameData("minimap") then
                SarychUI.DragMode:UnregisterFrame("minimap")
            end
            -- Before resetting to defaults, preserve current custom position
            SaveCurrentCustomPosition()
            -- Restore to our defined defaults immediately
            ResetMinimapToDefaults()
		end
	end

	self:ApplyVisibilitySettings()
end

function module:ApplyVisibilitySettings()
	if _G.SarychUI_MinimapVisibility and _G.SarychUI_MinimapVisibility.ApplySettings then
		_G.SarychUI_MinimapVisibility.ApplySettings()
	end
end

function module:DisableVisibility()
	if _G.SarychUI_MinimapVisibility and _G.SarychUI_MinimapVisibility.Disable then
		_G.SarychUI_MinimapVisibility.Disable()
	end
end

-- Вызывается аддонами с собственной кнопкой миникарты (не LibDBIcon), после создания фрейма
function module:SyncAddonMinimapIcons()
	if not db or not db.enabled then return end
	RefreshMinimapChildrenCache()
	self:ApplyAddonButtonLayout(true)
end

-- Принудительное применение layout одной кнопки (из options UI)
function module:OnAddonButtonSettingChanged(buttonID, field, value)
	buttonID = CanonicalizeButtonID(buttonID)
	if not db or not db.enabled then
		return
	end

	layoutPending = false
	layoutForcePending = false
	ApplySingleButtonLayout(buttonID, nil, true)

	if field == "managed" or field == "shown" then
		RebuildManagedButtonsList()
		if mouseWatchHooksInstalled then
			InstallButtonMouseHooks()
		end
	end

end

-- Состояние видимости как у остальных иконок (автоскрытие по клику на миникарту)
function module:ApplyInitialStateToAddonMinimapButton(btn)
	if not db or not db.enabled or not btn then return end
	local buttonID = btn:GetName()
	if not buttonID then return end
	buttonID = RememberAddonButtonFrame(buttonID, btn)
	ApplySingleButtonLayout(buttonID, btn, true)
end
