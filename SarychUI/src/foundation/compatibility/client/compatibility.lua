-- SarychUI client capability detection.
-- Report DLL presence in the System overview without invoking optional DLL APIs.

local type = type
local CreateFrame, GetTime = CreateFrame, GetTime
local pcall, select = pcall, select

local Compat = {
	_nameplateRangeConfirmed = false,
	_nameplateRangeNotDetected = false,
	_rangePollActive = false,
}

SarychUI.Compatibility = Compat

-- Shared opt-in; retain the existing saved key for profiles and presets.
function Compat:IsAwesomeWotlkEnabled()
	local profile = SarychUI.db and SarychUI.db.profile
	local settings = profile and profile.modules and profile.modules.plates_auras
	return settings ~= nil and settings.useAwesomeWotlk == true
		and SarychUI.NameplateProvider:IsAvailable()
end

local DLL_REGISTRY = {
	{ id = "awesome_wotlk", label = "AwesomeWotlkLib.dll" },
	{ id = "nameplate_range", label = "nameplate_range.dll" },
}

local SARYCH_REGISTRY = { DLL_REGISTRY[1] }

local NAMEPLATE_RANGE_MARKERS = {
	"NameplateRange",
	"nameplate_range",
	"NAMEPLATE_RANGE",
	"NameplateRange_IsLoaded",
	"GetNameplateDistance",
}

local RANGE_SCAN_THROTTLE = 2
local DLL_STATUS_CACHE_TTL = 1.5
local NAMEPLATE_RANGE_VISIBLE_MISS_THRESHOLD = 2
local rangePollFrame

local STATUS_LABEL_KEYS = {
	detected = "Dll_Status_Detected",
	supported = "Dll_Status_Supported",
	incompatible = "Dll_Status_Incompatible",
	inactive = "Dll_Status_Inactive",
	not_detected = "Dll_Status_NotDetected",
	waiting_for_nameplates = "Dll_Status_WaitingNameplates",
}

local STATUS_LABEL_FALLBACK = {
	detected = "Обнаружен",
	supported = "Поддерживается",
	incompatible = "Несовместим",
	inactive = "Неактивен",
	not_detected = "Не обнаружен",
	waiting_for_nameplates = "Ожидает неймплейты",
}

local function GetStatusLabel(state)
	local L = SarychUI and SarychUI.L
	local key = STATUS_LABEL_KEYS[state]
	return (L and key and L[key]) or STATUS_LABEL_FALLBACK[state] or STATUS_LABEL_FALLBACK.not_detected
end

-- Prefer a confirmed Sarych capability over legacy aliases or a second backend.
function Compat:GetClientExtensionProvider()
    local native = SarychUI.NativeAPI
    local optional = native and native.GetExtensionProvider and native:GetExtensionProvider()
    local plates = SarychUI.NameplateProvider
    local nameplates = plates and plates:IsAvailable() and plates:GetLabel() or nil
    if optional == "Sarych API" or nameplates == "Sarych API" then return "Sarych API" end
    return nameplates or optional
end

-- Historical method name retained for integrations; this reports a usable API,
-- not a DLL filename or an unrelated CVar that happens to exist.
function Compat:DetectAwesomeWotlkDll()
	if SarychUI.NativeAPI and SarychUI.NativeAPI.HasExtensions then
		return SarychUI.NativeAPI:HasExtensions()
	end
	return SarychUI.NameplateProvider:IsAvailable()
        or (SarychUI.NativeAPI and SarychUI.NativeAPI:GetExtensionProvider() ~= nil) or false
end

function Compat.IsNameplateRangeFrame(frame)
	if not frame or type(frame.GetName) ~= "function" or frame:GetName() then return false end
	return frame.guid ~= nil and frame.range ~= nil
end

function Compat:InvalidateDllStatusCache()
	self._dllStatusBlockCache = nil
	self._dllStatusBlockCacheTime = nil
	self._dllStatusProvider = nil
end

function Compat:NotifyDllStatusUi()
	local options = SarychUI and SarychUI.OptionsCore
	if not options or not options._open or not options.Refresh then return end
	if options.ScheduleSmartRefresh then
		options:ScheduleSmartRefresh(true)
		return
	end
	if SarychUI.OptionsWidgets and SarychUI.OptionsWidgets.IsDropdownOpen
		and SarychUI.OptionsWidgets:IsDropdownOpen() then
		options._refreshAfterDropdown = true
		return
	end
	options:Refresh()
end

function Compat:ConfirmNameplateRangeSession()
	if self._nameplateRangeConfirmed then return end
	self._nameplateRangeConfirmed = true
	self._nameplateRangeNotDetected = false
	self:StopNameplateRangePoll()
	self:InvalidateDllStatusCache()
	self:NotifyDllStatusUi()
end

function Compat:MarkNameplateRangeNotDetected()
	if self._nameplateRangeConfirmed or self._nameplateRangeNotDetected then return end
	self._nameplateRangeNotDetected = true
	self:StopNameplateRangePoll()
	self:InvalidateDllStatusCache()
	self:NotifyDllStatusUi()
end

function Compat:IsNameplateRangeConfirmed()
	return self._nameplateRangeConfirmed == true
end

function Compat:DetectNameplateRangeMarker()
	for i = 1, #NAMEPLATE_RANGE_MARKERS do
		local value = _G[NAMEPLATE_RANGE_MARKERS[i]]
		local valueType = type(value)
		if valueType == "function" or valueType == "table" or valueType == "boolean" or valueType == "number" then
			return true
		end
	end
	return false
end

local plateNameCache = {}
for i = 1, 40 do
	plateNameCache[i] = "NamePlate" .. i
	plateNameCache[i + 40] = "ENP_NamePlate" .. i
end

function Compat:HasVisibleNameplates()
	if SarychUI.NameplateProvider:IsAvailable() then
		local plates = SarychUI.NameplateProvider:GetNamePlates()
		if type(plates) == "table" and #plates > 0 then return true end
	end
	for i = 1, 40 do
		local plate = _G[plateNameCache[i]] or _G[plateNameCache[i + 40]]
		if plate and plate.IsShown and plate:IsShown() then return true end
	end
	return false
end

local worldChildren = {}
local function FillWorldChildren(...)
	local count = select("#", ...)
	for i = 1, count do worldChildren[i] = select(i, ...) end
	for i = count + 1, #worldChildren do worldChildren[i] = nil end
	return count
end

function Compat:ScanNameplateRangeFrames()
	if self._nameplateRangeConfirmed then return true end
	if not WorldFrame or not WorldFrame.GetNumChildren then return false end
	local count = FillWorldChildren(WorldFrame:GetChildren())
	for i = 1, count do
		if Compat.IsNameplateRangeFrame(worldChildren[i]) then return true end
	end
	return false
end

function Compat:TryScanNameplateRangeFramesThrottled()
	if self._nameplateRangeConfirmed then return true end
	local now = GetTime()
	if self._lastRangeScanTime and (now - self._lastRangeScanTime) < RANGE_SCAN_THROTTLE then
		return self._lastRangeScanResult == true
	end
	self._lastRangeScanTime = now
	self._lastRangeScanResult = self:ScanNameplateRangeFrames()
	return self._lastRangeScanResult
end

function Compat:DetectNameplateRangeDll()
	return self:GetNameplateRangeDetectionState() == "detected"
end

function Compat:GetNameplateRangeDetectionState()
	if self._nameplateRangeConfirmed then return "detected" end
	if self:DetectNameplateRangeMarker() or self:TryScanNameplateRangeFramesThrottled() then
		self:ConfirmNameplateRangeSession()
		return "detected"
	end
	-- A previous miss is provisional: late DLL data can supersede it.
	if self._nameplateRangeNotDetected then return "not_detected" end
	self:StartNameplateRangePoll()
	return "waiting_for_nameplates"
end

function Compat:PollNameplateRange()
	if self._nameplateRangeConfirmed or self._nameplateRangeNotDetected then
		self:StopNameplateRangePoll()
		return
	end
	if self:ScanNameplateRangeFrames() or self:DetectNameplateRangeMarker() then
		self:ConfirmNameplateRangeSession()
		return
	end
	if self:HasVisibleNameplates() then
		self._nameplateVisibleMisses = (self._nameplateVisibleMisses or 0) + 1
		if self._nameplateVisibleMisses >= NAMEPLATE_RANGE_VISIBLE_MISS_THRESHOLD then
			self:MarkNameplateRangeNotDetected()
			return
		end
	else
		self._nameplateVisibleMisses = 0
	end
	self:InvalidateDllStatusCache()
	self:NotifyDllStatusUi()
end

function Compat:StopNameplateRangePoll()
	if not self._rangePollActive then return end
	self._rangePollActive = false
	if SarychUI and SarychUI.UpdateScheduler then
		SarychUI.UpdateScheduler:UnregisterUpdate("compat.nameplate_range")
	end
	if rangePollFrame then
		rangePollFrame:SetScript("OnUpdate", nil)
		rangePollFrame = nil
	end
end

function Compat:StartNameplateRangePoll()
	if self._nameplateRangeConfirmed or self._nameplateRangeNotDetected or self._rangePollActive then return end
	self._rangePollActive = true
	self._nameplateVisibleMisses = 0
	if SarychUI and SarychUI.UpdateScheduler then
		SarychUI.UpdateScheduler:RegisterUpdate("compat.nameplate_range", 2, function() Compat:PollNameplateRange() end)
		return
	end
	-- Fallback for early initialization.
	rangePollFrame = CreateFrame("Frame")
	local elapsed = 0
	rangePollFrame:SetScript("OnUpdate", function(_, delta)
		elapsed = elapsed + (delta or 0)
		if elapsed >= 2 then elapsed = 0; Compat:PollNameplateRange() end
	end)
end

function Compat:GetDllDetectionState(id)
	if id == "awesome_wotlk" then
		return self:DetectAwesomeWotlkDll() and "detected" or "not_detected"
	end
	if id == "nameplate_range" then return self:GetNameplateRangeDetectionState() end
	return "not_detected"
end

function Compat:AreAllDllsDetected()
	local registry = self:GetDllRegistry()
	for i = 1, #registry do
		local state = self:GetDllDetectionState(registry[i].id)
		if state ~= "detected" and state ~= "supported" then return false end
	end
	return true
end

function Compat:AreAllDllStatusesResolved()
	local registry = self:GetDllRegistry()
	for i = 1, #registry do
		if self:GetDllDetectionState(registry[i].id) == "waiting_for_nameplates" then return false end
	end
	return true
end

function Compat:FormatDllStatusLine(entry)
	local state = self:GetDllDetectionState(entry.id)
	local color = (state == "detected" or state == "supported") and "00ff00"
		or (state == "incompatible" and "ff8800")
		or (state == "inactive" and "ffcc00")
		or (state == "waiting_for_nameplates" and "ffcc00" or "ff4444")
	local label = entry.label
    if entry.id == "awesome_wotlk" then
        label = self:GetClientExtensionProvider() or "AwesomeWotlk"
    end
	local displayState = state
	local status = GetStatusLabel(displayState)
	return string.format("|cffcccccc%s:|r |cff%s%s|r", label, color, status)
end

function Compat:GetDllDetectionDetails(id)
	if id == "awesome_wotlk" then
        if SarychUI.NameplateProvider:IsAvailable() then return SarychUI.NameplateProvider:GetLabel() .. " (ready nameplate/unit API)" end
        return "Optional client API functions; nameplate readiness is checked separately"
    end
	if id == "nameplate_range" then return "WorldFrame child .guid + .range" end
	return nil
end

function Compat:GetDllStatusBlock(forceRefresh)
	local now = GetTime()
	local provider = self:GetClientExtensionProvider()
	if self._dllStatusProvider ~= provider then self:InvalidateDllStatusCache() end
	if not forceRefresh and self._dllStatusBlockCache and self._dllStatusBlockCacheTime
		and (now - self._dllStatusBlockCacheTime) < DLL_STATUS_CACHE_TTL then
		return self._dllStatusBlockCache
	end
	local lines = {}
	local registry = self:GetDllRegistry()
	for i = 1, #registry do lines[#lines + 1] = self:FormatDllStatusLine(registry[i]) end
    local edit = type(_G.Sarych) == "table" and _G.Sarych.EditMode
    local vehicle = type(edit) == "table" and edit.provider == "warcraft-lab" and edit.apiVersion == 1 and edit.PlayerFrame
    local vehicleAvailable = type(vehicle) == "table" and vehicle.apiVersion == 1 and vehicle.available == true
    local vehicleState = vehicleAvailable and (vehicle.active == true and "supported" or "inactive") or "not_detected"
    local vehicleDetails = {
        ["anchor-conflict"] = "ui.unit_frames.vehicle.anchor_conflict",
        ["frames-pending"] = "ui.unit_frames.vehicle.frames_pending",
        ["combat-pending"] = "ui.unit_frames.vehicle.combat_pending",
        ["invalid-request"] = "ui.unit_frames.vehicle.invalid_request",
    }
    local vehicleDetail = vehicleAvailable and vehicleDetails[vehicle.status]
    if vehicleDetail then
        vehicleState = (vehicle.status == "anchor-conflict" or vehicle.status == "invalid-request") and "incompatible" or "inactive"
    end
    lines[#lines + 1] = string.format("|cffcccccc%s:|r |cff%s%s|r",
        SarychUI:T("ui.unit_frames.vehicle.status"),
        vehicleState == "supported" and "00ff00" or vehicleState == "inactive" and "ffcc00"
            or vehicleState == "incompatible" and "ff8800" or "ff4444",
        vehicleDetail and SarychUI:T(vehicleDetail) or GetStatusLabel(vehicleState))
	self._dllStatusBlockCache = table.concat(lines, "\n")
	self._dllStatusBlockCacheTime = now
	self._dllStatusProvider = provider
	return self._dllStatusBlockCache
end

function Compat:GetDllRegistry()
	if self:GetClientExtensionProvider() == "Sarych API" then return SARYCH_REGISTRY end
	return DLL_REGISTRY
end

-- Keep the standard interval for callers that request one.
function Compat:GetInterval(_, fallbackNormal)
	return fallbackNormal or 0.1
end

function Compat:GetStatusText()
	return self:GetDllStatusBlock(true)
end

function Compat:Refresh()
	self:InvalidateDllStatusCache()
	self:StartNameplateRangePoll()
end

function Compat:Initialize()
	self:Refresh()
end

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function(self)
	Compat:Initialize()
	self:UnregisterEvent("PLAYER_LOGIN")
end)
