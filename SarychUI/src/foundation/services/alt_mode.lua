-- SarychUI Alt Mode Utility
-- The visibility key defaults to Alt. Keep the existing consumer API for overlays.

local pairs = pairs

local AltMode = {}

local isAltPressed = false
local activeKey = "ALT"
local enabled = true
local modifiers = { ALT = "Alt", CTRL = "Ctrl", SHIFT = "Shift" }
local bindingID = "visibility.altMod"

function AltMode:NormalizeKey(key)
	if type(key) ~= "string" or key == "" then return "ALT" end
	key = key:upper()
	local base = key:match("^[LR](%u+)$")
	if modifiers[base] then return base end
	if key == "NONE" or key == "ESCAPE" or key == "UNKNOWN" or key:find("[|{}%s]")
		or key:find("^BUTTON%d") or key:find("^ALT%-") or key:find("^CTRL%-") or key:find("^SHIFT%-") then
		return "ALT"
	end
	return key
end

function AltMode:KeyLabel(key)
	key = self:NormalizeKey(key)
	return modifiers[key] or key
end
local altCallbacks = {}
local notifyingCallbacks = false
local tooltipRefreshRequested = false
-- Ignore raw modifier reads briefly after load (Windows /reload Alt stick).
local ignoreUntil = 0
local lastModifierEvent = 0
local function CallSubscriber(callback, pressed)
	local ok, err = pcall(callback, pressed)
	if not ok and type(geterrorhandler) == "function" then
		local handler = geterrorhandler()
		if type(handler) == "function" then pcall(handler, err) end
	end
end

local function TryRefreshContext(ctx)
	if not ctx or not ctx.tooltip or not ctx.tooltip:IsShown() or type(ctx.refresh) ~= "function" then
		return false
	end
	return pcall(ctx.refresh)
end

local function RefreshActiveTooltip()
	-- Both tooltip modules capture the original setter. One call is enough:
	-- rebuilding the tooltip runs both OnTooltip hooks with their new Alt state.
	if TryRefreshContext(_G.SarychUI_IDTip_LastTooltip) then return end
	if TryRefreshContext(_G.SarychUI_BagnonFT_LastTooltip) then return end

	local tooltip = GameTooltip
	if not tooltip or not tooltip:IsShown() then return end
	local focus = GetMouseFocus and GetMouseFocus()
	local onEnter = focus and focus.GetScript and focus:GetScript("OnEnter")
	if onEnter then
		pcall(onEnter, focus)
	end
end

local function FlushTooltipRefresh()
	if notifyingCallbacks or not tooltipRefreshRequested then return end
	tooltipRefreshRequested = false
	RefreshActiveTooltip()
end

local function NotifyCallbacks(pressed)
	notifyingCallbacks = true
	for _, callback in pairs(altCallbacks) do
		if type(callback) == "function" then
			CallSubscriber(callback, pressed)
		end
	end
	notifyingCallbacks = false
	FlushTooltipRefresh()
end

local function SetAltPressed(pressed, forceNotify)
	pressed = not not pressed
	if (not forceNotify) and pressed == isAltPressed then
		return
	end
	isAltPressed = pressed
	NotifyCallbacks(isAltPressed)
end

local function SyncFromApi(forceNotify)
	if not enabled or not modifiers[activeKey] then return end
	if GetTime and GetTime() < ignoreUntil then
		SetAltPressed(false, forceNotify)
		return
	end
	local down
	if activeKey == "SHIFT" then down = IsShiftKeyDown()
	elseif activeKey == "CTRL" then down = IsControlKeyDown()
	elseif IsAltKeyDown then down = IsAltKeyDown() end
	SetAltPressed(down, forceNotify)
end

local function HandleModifierStateChanged(key)
	if not enabled or not modifiers[activeKey] or not key or key:sub(2) ~= activeKey then return end
	lastModifierEvent = GetTime and GetTime() or 0
	ignoreUntil = 0
	SyncFromApi(false)
end

-- Backstop poll interval. MODIFIER_STATE_CHANGED handles normal presses instantly;
-- this only catches a desync after Alt+Tab, where the key-up event is never delivered.
local POLL_INTERVAL = 0.1

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(_, event, ...)
	if event == "MODIFIER_STATE_CHANGED" then
		HandleModifierStateChanged(...)
	elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_LOGIN" then
		-- Force non-Alt UI after reload/login; IsAltKeyDown can be stuck true.
		ignoreUntil = (GetTime and GetTime() or 0) + 1.25
		SetAltPressed(false, true)
		if not enabled or not modifiers[activeKey] then return end
		-- After grace, sync real keyboard state (user may still hold Alt).
		local delayFrame = AltMode._syncDelayFrame
		if not delayFrame then
			delayFrame = CreateFrame("Frame")
			AltMode._syncDelayFrame = delayFrame
			delayFrame:SetScript("OnUpdate", function(self, elapsed)
				self.t = (self.t or 0) + elapsed
				if self.t < (self.wait or 1.3) then
					return
				end
				self:Hide()
				self.t = 0
				ignoreUntil = 0
				SyncFromApi(true)
				-- If still "down" with no recent MODIFIER event, treat as stuck.
				local now = GetTime and GetTime() or 0
				if isAltPressed and (now - lastModifierEvent) > 2 then
					SetAltPressed(false, true)
				end
			end)
		end
		delayFrame.t = 0
		delayFrame.wait = 1.3
		delayFrame:Show()
	end
end)

local updateFrame = CreateFrame("Frame")
updateFrame:SetScript("OnUpdate", function(self, elapsed)
	local acc = (self.acc or 0) + elapsed
	if acc < POLL_INTERVAL then
		self.acc = acc
		return
	end
	self.acc = 0
	SyncFromApi(false)
end)

-- Ordinary keys use the same secure override as the other visibility commands.
-- Dispatch only press/release edges. Never capture the keyboard during play.
function AltMode:ApplySettings(force)
	local profile = SarychUI.db and SarychUI.db.profile
	local db = profile and profile.modules and profile.modules.visibility_control
	local key = self:NormalizeKey(db and db.altModKey)
	local on = not db or (db.enabled ~= false and db.enabled ~= 0 and db.altModEnabled ~= false and db.altModEnabled ~= 0)
	if not force and activeKey == key and enabled == on then return end
	SetAltPressed(false)
	activeKey, enabled = key, on
	local bindings = SarychUI.ToggleBindings
	if on and not modifiers[key] then
		bindings:SetAction(bindingID, key, function(down)
			if enabled and activeKey == key then SetAltPressed(down) end
		end, "both")
	elseif bindings then
		bindings:RemoveAction(bindingID)
	end
	if on and modifiers[key] then
		updateFrame:Show()
		SyncFromApi(false)
	else
		updateFrame:Hide()
		if self._syncDelayFrame then self._syncDelayFrame:Hide() end
	end
	if SarychUI.SetModifierHintLabel then SarychUI:SetModifierHintLabel(self:KeyLabel(key)) end
end

function AltMode:Initialize()
	eventFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
	eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	eventFrame:RegisterEvent("PLAYER_LOGIN")
	ignoreUntil = (GetTime and GetTime() or 0) + 1.25
	self:ApplySettings(true)
	SetAltPressed(false, true)
end

function AltMode:Shutdown()
	enabled = false
	if SarychUI.ToggleBindings then SarychUI.ToggleBindings:RemoveAction(bindingID) end
	SetAltPressed(false)
	updateFrame:Hide()
	eventFrame:UnregisterAllEvents()
	if self._syncDelayFrame then self._syncDelayFrame:Hide() end
	notifyingCallbacks, tooltipRefreshRequested = false, false
	isAltPressed = false
	wipe(altCallbacks)
end

function AltMode:RegisterCallback(moduleName, callback)
	if type(callback) == "function" then
		altCallbacks[moduleName] = callback
		-- Sync new subscriber to current state immediately.
		CallSubscriber(callback, isAltPressed)
	end
end

function AltMode:UnregisterCallback(moduleName)
	altCallbacks[moduleName] = nil
end

function AltMode:IsAltPressed()
	return isAltPressed
end

function AltMode:RequestTooltipRefresh()
	tooltipRefreshRequested = true
	FlushTooltipRefresh()
end

function AltMode:ResetAltState()
	SetAltPressed(false, true)
end

SarychUI.AltMode = AltMode
