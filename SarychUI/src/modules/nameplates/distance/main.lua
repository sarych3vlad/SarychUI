local SuiTimer = select(2, ...).Compat.Timer
local PATTERN = " %0.1f "
local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"
local DEFAULT_FONT_OUTLINE = "OUTLINE"
local DEFAULT_SHADOW_X = 2
local DEFAULT_SHADOW_Y = -1
local ALPHA_DECREASE_BEGIN_AT = 40
local ALPHA_DECREASE_PERC_PER_YARD = 80
local ALPHA_DECREASE_LIMIT = 0
local ALPHA_DECREASE_NON_TARGET_LIMIT = 50

autolosEnabled = autolosEnabled or true

local Autolos = {}
_G.Autolos = Autolos

local math_max, math_min = math.max, math.min
local format = string.format
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
local driverFrame = CreateFrame("Frame")
local targetGuid
local lastChildrensCount = 0
local FULL_RESCAN_INTERVAL = 0.25
local fullRescanElapsed = 0
local requestedScanDelay
local nativeMode = SarychUI.NameplateProvider:IsAvailable()
local nativeUnits = {}
local ownedPlates = setmetatable({}, {__mode = "k"})
local runtimeEnabled = true
local vehicleRangeSuspended = (UnitInVehicle and UnitInVehicle("player"))
    or (UnitHasVehicleUI and UnitHasVehicleUI("player")) or false
local vehicleRangeResumeDelay

local pendingLayoutRetry = {}
local layoutRetryScheduled = false

local function ScheduleLayoutRetry(nameplate)
	if not nameplate then return end
	pendingLayoutRetry[nameplate] = true
	if layoutRetryScheduled then return end
	layoutRetryScheduled = true
	local function flushRetries()
		layoutRetryScheduled = false
		if not Autolos.IsEnabled() then
			wipe(pendingLayoutRetry)
			return
		end
		local profile = Autolos.GetActiveProfile()
		for plate in pairs(pendingLayoutRetry) do
			pendingLayoutRetry[plate] = nil
			if plate.fontStringRange then
				Autolos.ApplyLayout(plate, plate.fontStringRange, profile)
			end
		end
	end
	if SuiTimer and SuiTimer.After then
		SuiTimer.After(0.1, flushRetries)
	else
		flushRetries()
	end
end

local function CopyTable(src, dest)
	if type(src) ~= "table" then return src end
	if type(dest) ~= "table" then dest = {} end
	for k, v in pairs(src) do
		if type(v) == "table" then
			dest[k] = CopyTable(v, dest[k])
		else
			dest[k] = v
		end
	end
	return dest
end

local function GetAddonDB()
	if SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons then
		return SarychUI.db.profile.addons.autolos
	end
	return nil
end


function Autolos.IsEnabled()
    if autolosEnabled == false then return false end
	local db = GetAddonDB()
	if db then
		return db.enabled ~= false
	end
	return autolosEnabled ~= false
end

function Autolos.GetNameplateMode()
	if SarychUI and SarychUI.GetNameplateMode then
		return SarychUI:GetNameplateMode()
	end
	return "classic"
end

local function IsElvUIMode()
	return Autolos.GetNameplateMode() == "elvui"
end

function Autolos.ResolveTextMetrics(label,size,preview)
    if Autolos.GetNameplateMode()=="legion" then
        local hi=SarychUI:GetModule("health_indicators",true)
        if hi and hi.GetLegionDistanceMetrics then return hi:GetLegionDistanceMetrics(label,size,preview) end
    end
    return tonumber(size) or 12,1
end

local function GetClassicPlateVisual(nameplate)
	if not nameplate or not SarychUI or not SarychUI.GetModule then
		return nil
	end
	local hi = SarychUI:GetModule("health_indicators", true)
	if hi and hi.GetClassicPlateVisual then
		return hi:GetClassicPlateVisual(nameplate)
	end
	return nil
end

local function ResolveClassicAnchor(nameplate)
	return GetClassicPlateVisual(nameplate) or nameplate
end

function Autolos.GetClassicNameAnchor(nameplate)
	local lib = LibStub and LibStub("LibNameplates-1.0", true)
    local name=lib and lib:GetNameRegion(nameplate) or nil
    if Autolos.GetNameplateMode()=="legion" then
        local hi=SarychUI:GetModule("health_indicators",true)
        if hi and hi.GetLegionNameAnchor then return hi:GetLegionNameAnchor(name) end
    end
    return name
end

function Autolos.GetClassicIconAnchor(nameplate)
	local icon = nameplate and (nameplate._suiTotemIconAnchor or nameplate._suiPetIconAnchor)
	return icon and icon:IsShown() and icon or nil
end

function Autolos.ClearHiddenPlateDistance(nameplate)
    if not nameplate or not SarychUI.NameplateVisibility:IsHidden(nameplate) then return false end
    local label = nameplate.fontStringRange
    if label and label.autolosLastText ~= "" then
        label:SetText("")
        label.autolosLastText = ""
    end
    return true
end

local function SizeIconDistanceText(host, label, profile)
	local size = Autolos.ResolveTextMetrics(label,profile.fontSize)
	local width, height = size * 8, size * 2
	if host.textWidth ~= width or host.textHeight ~= height then
		host:SetSize(width, height)
		label:SetWidth(width)
		label:SetHeight(height)
		host.textWidth, host.textHeight = width, height
	end
end

local function GetIconDistanceHost(nameplate, icon, label, profile)
	local host = nameplate.autolosIconTextHost
	if not host then
		-- A sibling of the icon, not an icon child. Both the container and its
		-- FontString keep fixed bounds as digits change (e.g. 9.9 -> 10.0).
		host = CreateFrame("Frame", nil, nameplate)
		host._suiPlateAura = true -- Exclude from the classic art wrapper.
		host:EnableMouse(false)
		nameplate.autolosIconTextHost = host
	end
	if not label.autolosIconHost then
		label.autolosNormalJustifyH = label:GetJustifyH()
		label.autolosNormalJustifyV = label:GetJustifyV()
		label:SetJustifyH("RIGHT")
		label:SetJustifyV("MIDDLE")
		host.textWidth, host.textHeight = nil, nil
	end
	label.autolosIconHost = host
	SizeIconDistanceText(host, label, profile)
	local gcd = nameplate._suiPetGCDAnchor
	local anchor = gcd and gcd:IsShown() and gcd:GetParent() == icon and gcd or icon
	if host.iconAnchor ~= anchor then
		host:ClearAllPoints()
		host:SetPoint("RIGHT", anchor, "LEFT", -2, 0)
		host.iconAnchor = anchor
	end
	local scale, level = icon:GetScale(), icon:GetFrameLevel()
	if host:GetScale() ~= scale then host:SetScale(scale) end
	if host:GetFrameLevel() ~= level then host:SetFrameLevel(level) end
	if not host:IsShown() then host:Show() end
	return host
end

local function ReleaseIconDistanceHost(nameplate, label)
	local host = label.autolosIconHost
	if not host then return end
	-- Move the text before hiding its former parent, including renderer changes.
	if label:GetParent() == host then label:SetParent(nameplate) end
	label:SetWidth(0)
	label:SetHeight(0)
	label:SetJustifyH(label.autolosNormalJustifyH or "CENTER")
	label:SetJustifyV(label.autolosNormalJustifyV or "MIDDLE")
	label.autolosIconHost = nil
	host:Hide()
end

function Autolos.GetDefaultProfile(mode)
	local defaults = SarychUI and SarychUI.defaults and SarychUI.defaults.profile and SarychUI.defaults.profile.addons and SarychUI.defaults.profile.addons.autolos
	if defaults and defaults.profiles and defaults.profiles[mode] then
		return CopyTable(defaults.profiles[mode], {})
	end
	if defaults and defaults.profiles and defaults.profiles.classic then
		return CopyTable(defaults.profiles.classic, {})
	end
	return {
		font = "Friz Quadrata TT",
		fontSize = 12,
		fontOutline = "NONE",
		shadowX = 0.5,
		shadowY = -0.5,
		offsetX = -95,
		offsetY = -9,
		anchorToName = true,
	}
end

function Autolos.ResolveFontOutline(profile)
	local outline = profile and (profile.fontOutline or profile.fontFlags) or DEFAULT_FONT_OUTLINE
	if outline == "NONE" or outline == "" or outline == nil then
		return ""
	end
	return outline
end

function Autolos.EnsureProfiles()
	local db = GetAddonDB()
	if not db then return end

	db.profiles = db.profiles or {}
	for _, mode in ipairs({ "classic", "elvui", "legion" }) do
		if not db.profiles[mode] then
			db.profiles[mode] = Autolos.GetDefaultProfile(mode)
		end
		local profile = db.profiles[mode]
		local profileDefaults = Autolos.GetDefaultProfile(mode)
		for key, value in pairs(profileDefaults) do
			if profile[key] == nil then
				profile[key] = value
			end
		end
		if profile.fontOutline == nil and profile.fontFlags then
			profile.fontOutline = profile.fontFlags
		end
	end

	if not db.profileVersion or db.profileVersion < 2 then
		db.profileVersion = 2
	end

	-- ElvUI totemSupport defaults to on (migrate profiles that still have the old off default).
	if db.profileVersion < 3 then
		local elvui = db.profiles and db.profiles.elvui
		if elvui then
			elvui.totemSupport = true
		end
		db.profileVersion = 3
	end

	-- Classic distance: no outline, softer shadow (old stock was OUTLINE / 2 / -1).
	if db.profileVersion < 4 then
		local classic = db.profiles and db.profiles.classic
		if classic then
			if classic.fontOutline == nil or classic.fontOutline == "OUTLINE" then
				classic.fontOutline = "NONE"
			end
			if classic.shadowX == nil or classic.shadowX == 2 then
				classic.shadowX = 0.5
			end
			if classic.shadowY == nil or classic.shadowY == -1 then
				classic.shadowY = -0.5
			end
		end
		db.profileVersion = 4
	end
end

function Autolos.GetActiveProfile()
	Autolos.EnsureProfiles()
	local db = GetAddonDB()
	if not db or not db.profiles then
		return Autolos.GetDefaultProfile("classic")
	end

	local mode = Autolos.GetNameplateMode()
	return db.profiles[mode] or Autolos.GetDefaultProfile(mode)
end

function Autolos.ResolveFontPath(profile)
	local font = profile and profile.font or "Friz Quadrata TT"
	if type(font) ~= "string" or font == "" then
		font = "Friz Quadrata TT"
	end

	if LSM then
		if LSM:IsValid("font", font) then
			return LSM:Fetch("font", font)
		end
	end

	if SarychUI and SarychUI.Media and SarychUI.Media.GetFont then
		local path = SarychUI.Media:GetFont(font)
		if path and path ~= "" then
			return path
		end
	end

	if font:find("\\") or font:find("/") then
		return font
	end

	return FALLBACK_FONT
end

function Autolos.GetElvUIHealthAnchor(nameplate)
	if not nameplate or not nameplate.UnitFrame then
		return nil
	end
	return nameplate.UnitFrame.Health or nil
end

local function GetElvUINamePlatesModule()
	local engine = _G.SarychUI_ElvUI_NamePlates and _G.SarychUI_ElvUI_NamePlates[1]
	if engine and engine.GetModule then
		return engine:GetModule("NamePlates", true)
	end
	return nil
end

-- ElvUI "Icon Only" totem (or unique unit): Health/Name hidden, IconFrame shown.
function Autolos.IsElvUITotemIconPlate(nameplate)
	local unitFrame = nameplate and nameplate.UnitFrame
	if not unitFrame or not unitFrame.IconOnlyChanged then
		return false
	end
	local iconFrame = unitFrame.IconFrame
	if not iconFrame or (iconFrame.IsShown and not iconFrame:IsShown()) then
		return false
	end
	-- Prefer real totems; UniqueUnits with icon-only get the same layout (Health is hidden).
	local NP = GetElvUINamePlatesModule()
	if NP and NP.Totems and unitFrame.UnitName then
		if NP.Totems[unitFrame.UnitName] then
			return true
		end
		-- Icon-only unique units still need a left-of-icon anchor.
		if NP.UniqueUnits and NP.UniqueUnits[unitFrame.UnitName] then
			return true
		end
	end
	-- IconOnlyChanged is only set for totem/unique filters — treat as icon plate.
	return true
end

function Autolos.GetElvUITotemIconAnchor(nameplate)
	if not Autolos.IsElvUITotemIconPlate(nameplate) then
		return nil
	end
	local icon = nameplate.UnitFrame.IconFrame
	local gcd = nameplate._suiPetGCDAnchor
	return gcd and gcd:IsShown() and gcd:GetParent() == icon and gcd or icon
end

function Autolos.GetElvUIDistanceAlpha(nameplate)
	local unitFrame = nameplate and nameplate.UnitFrame
	if not unitFrame then
		return 1
	end

	local alpha = unitFrame:GetAlpha() or 1
	if unitFrame.Name and unitFrame.Name:IsShown() then
		local nameAlpha = unitFrame.Name:GetAlpha()
		if nameAlpha and nameAlpha > 0 and nameAlpha < 1 then
			alpha = alpha * nameAlpha
		end
	end

	if alpha < 0 then
		alpha = 0
	elseif alpha > 1 then
		alpha = 1
	end

	return alpha
end

function Autolos.UpdateElvUIAlpha(nameplate)
	if not IsElvUIMode() or not nameplate or not nameplate.fontStringRange then
		return
	end
    if Autolos.ClearHiddenPlateDistance(nameplate) then return end

	local fontString = nameplate.fontStringRange
	local alpha = Autolos.GetElvUIDistanceAlpha(nameplate)
	if fontString.autolosSyncedAlpha ~= alpha then
		fontString:SetAlpha(alpha)
		fontString.autolosSyncedAlpha = alpha
	end
end

function Autolos.ApplyTextStyle(fontString, profile)
	if not fontString then return end
	profile = profile or Autolos.GetActiveProfile()

	local fontPath = Autolos.ResolveFontPath(profile)
	local fontSize, textScale = Autolos.ResolveTextMetrics(fontString,profile.fontSize)
	local outline = Autolos.ResolveFontOutline(profile)
	local shadowX = tonumber(profile.shadowX) or DEFAULT_SHADOW_X
	local shadowY = tonumber(profile.shadowY) or DEFAULT_SHADOW_Y
	shadowX,shadowY=shadowX*textScale,shadowY*textScale

	if fontString.autolosFontPath == fontPath
		and fontString.autolosFontSize == fontSize
		and fontString.autolosFontOutline == outline
		and fontString.autolosShadowX == shadowX
		and fontString.autolosShadowY == shadowY then
		return
	end

	fontString:SetFont(fontPath, fontSize, outline)
	local _, height = fontString:GetFont()
	if not height or height <= 0 then
		fontPath = FALLBACK_FONT
		fontString:SetFont(fontPath, fontSize, outline)
	end

	fontString:SetShadowOffset(shadowX, shadowY)
	fontString:SetShadowColor(0, 0, 0, 1)

	local text = fontString:GetText()
	if text and text ~= "" then
		fontString:SetText(text)
	end

	fontString.autolosFontPath = fontPath
	fontString.autolosFontSize = fontSize
	fontString.autolosFontOutline = outline
	fontString.autolosShadowX = shadowX
	fontString.autolosShadowY = shadowY
	if fontString.autolosIconHost then
		SizeIconDistanceText(fontString.autolosIconHost, fontString, profile)
	end
end

function Autolos.ApplyLayout(nameplate, fontString, profile)
	if not nameplate or not fontString then return false end
    if Autolos.ClearHiddenPlateDistance(nameplate) then return true end
	profile = profile or Autolos.GetActiveProfile()

	local offsetX = tonumber(profile.offsetX) or -95
	local offsetY = tonumber(profile.offsetY) or -9
	local mode = IsElvUIMode() and "elvui" or "classic"
	local point = "CENTER"
	local relativePoint = "CENTER"
	local anchor = nameplate
	if mode == "elvui" then ReleaseIconDistanceHost(nameplate, fontString) end
	if mode ~= "elvui" then
		local icon = Autolos.GetClassicIconAnchor(nameplate)
		local parent
		if icon then
			anchor = GetIconDistanceHost(nameplate, icon, fontString, profile)
			parent = anchor
			point, relativePoint = "RIGHT", "RIGHT"
			offsetX, offsetY = 0, 0
		else
			ReleaseIconDistanceHost(nameplate, fontString)
			anchor = ResolveClassicAnchor(nameplate)
			parent = anchor
			if profile.anchorToName then
				local name = Autolos.GetClassicNameAnchor(nameplate)
				if name then
					anchor = name
					point, relativePoint = "RIGHT", "LEFT"
					offsetX, offsetY = 0, 0
				end
			end
		end
		if fontString.GetParent and fontString.SetParent and fontString:GetParent() ~= parent then
			fontString:SetParent(parent)
		end
		-- Layout can move the label between differently scaled normal/icon hosts.
		if Autolos.GetNameplateMode()=="legion" then Autolos.ApplyTextStyle(fontString,profile) end
	end

	if mode == "elvui" then
		point = "RIGHT"
		relativePoint = "LEFT"
		local anchorKind = "health"
		local gcd = nameplate._suiPetGCDAnchor

		-- Totem (icon-only) plates: Health/Name are hidden — sit immediately left of IconFrame.
		if gcd and gcd:IsShown() and gcd:GetParent() == nameplate.UnitFrame then
			anchor, offsetX, offsetY, anchorKind = gcd, -2, 0, "gcd"
		elseif Autolos.IsElvUITotemIconPlate(nameplate) then
			anchor = Autolos.GetElvUITotemIconAnchor(nameplate)
			offsetX = -2
			offsetY = 0
			anchorKind = "totemIcon"
		else
			anchor, offsetX, offsetY, anchorKind = SarychUI.NameplateDistanceLayout.ElvUIAnchor(
				Autolos.GetElvUIHealthAnchor(nameplate), nameplate.UnitFrame and nameplate.UnitFrame.Name, profile)
		end

		if not anchor then
			ScheduleLayoutRetry(nameplate)


			return false
		end

		if nameplate.autolosAnchorMode == "elvui"
			and nameplate.autolosAnchorKind == anchorKind
			and fontString.autolosAnchor == anchor
			and fontString.autolosPoint == point
			and fontString.autolosRelativePoint == relativePoint
			and fontString.autolosOffsetX == offsetX
			and fontString.autolosOffsetY == offsetY then

			return true
		end

		fontString:ClearAllPoints()
		fontString:SetPoint(point, anchor, relativePoint, offsetX, offsetY)
		fontString.autolosAnchor = anchor
		fontString.autolosPoint = point
		fontString.autolosRelativePoint = relativePoint
		fontString.autolosOffsetX = offsetX
		fontString.autolosOffsetY = offsetY
		nameplate.autolosAnchorMode = "elvui"
		nameplate.autolosAnchorKind = anchorKind


		return true
	end

	if nameplate.autolosAnchorMode == "classic"
		and fontString.autolosAnchor == anchor
		and fontString.autolosPoint == point
		and fontString.autolosRelativePoint == relativePoint
		and fontString.autolosOffsetX == offsetX
		and fontString.autolosOffsetY == offsetY then
		return true
	end

	fontString:ClearAllPoints()
	fontString:SetPoint(point, anchor, relativePoint, offsetX, offsetY)
	fontString.autolosAnchor = anchor
	fontString.autolosPoint = point
	fontString.autolosRelativePoint = relativePoint
	fontString.autolosOffsetX = offsetX
	fontString.autolosOffsetY = offsetY
	nameplate.autolosAnchorMode = "classic"

	return true
end

function Autolos.ApplyFont(fontString, profile)
	Autolos.ApplyTextStyle(fontString, profile)
end

function Autolos.ApplyPosition(nameplate, fontString, profile)
	return Autolos.ApplyLayout(nameplate, fontString, profile)
end

-- Reused buffer so WorldFrame walks call GetChildren() once per scan instead of
-- once per index.
local worldChildren = {}

local function FillWorldChildren(...)
	local n = select("#", ...)
	for i = 1, n do
		worldChildren[i] = select(i, ...)
	end
	for i = n + 1, #worldChildren do
		worldChildren[i] = nil
	end
	return n
end

local function ForEachDistanceText(callback)
	if nativeMode then
		for plate in pairs(ownedPlates) do
			if plate.fontStringRange then callback(plate, plate.fontStringRange) end
		end
		return
	end
	local numChildren = FillWorldChildren(WorldFrame:GetChildren())
	for i = 1, numChildren do
		local child = worldChildren[i]
		if child and child.fontStringRange then
			callback(child, child.fontStringRange)
		end
	end
end

function Autolos.ApplyTextStylesAll()
	if not Autolos.IsEnabled() then return end
	local profile = Autolos.GetActiveProfile()
	ForEachDistanceText(function(_, fontString)
		Autolos.ApplyTextStyle(fontString, profile)
	end)
end

function Autolos.ApplyLayoutsAll()
	if not Autolos.IsEnabled() then return end
	local profile = Autolos.GetActiveProfile()
	ForEachDistanceText(function(nameplate, fontString)
		Autolos.ApplyLayout(nameplate, fontString, profile)
	end)
end

function Autolos.ApplyAlphasAll()
	if not Autolos.IsEnabled() or not IsElvUIMode() then return end
	ForEachDistanceText(function(nameplate)
		Autolos.UpdateElvUIAlpha(nameplate)
	end)
end

function Autolos.RefreshExistingPlate(nameplate, profile)
	if not nameplate or not nameplate.fontStringRange then return end
	profile = profile or Autolos.GetActiveProfile()

	-- Either renderer can switch between a normal plate and an icon on reuse.
	Autolos.ApplyLayout(nameplate, nameplate.fontStringRange, profile)
	if IsElvUIMode() then
		Autolos.UpdateElvUIAlpha(nameplate)
	end
end

function Autolos.RefreshNameplate(nameplate, options)
	if not nameplate then return end
	if not nameplate.fontStringRange then
		-- A plate first announced while hidden by display policy can become
		-- visible without another native ADDED. Policy/layout callbacks own it.
		if nativeMode and Autolos.IsEnabled() and not SarychUI.NameplateVisibility:IsHidden(nameplate) then
			Autolos.EnsurePlate(nameplate)
		end
		return
	end
    if Autolos.ClearHiddenPlateDistance(nameplate) then return end
	options = options or {}
	local profile = Autolos.GetActiveProfile()

	if options.alphaOnly then
		Autolos.UpdateElvUIAlpha(nameplate)
	elseif options.layoutOnly then
		Autolos.ApplyLayout(nameplate, nameplate.fontStringRange, profile)
	elseif options.styleOnly then
		Autolos.ApplyTextStyle(nameplate.fontStringRange, profile)
	else
		Autolos.ApplyTextStyle(nameplate.fontStringRange, profile)
		Autolos.ApplyLayout(nameplate, nameplate.fontStringRange, profile)
		if IsElvUIMode() then
			Autolos.UpdateElvUIAlpha(nameplate)
		end
	end
end

local function IdentifyFrame(self)
	if self.guid and self.range and not self:GetName() then
		local compat = SarychUI.Compatibility
		if compat and not compat:IsNameplateRangeConfirmed() then
			compat:ConfirmNameplateRangeSession()
		end
		return "NamePlate"
	end
end

local function ApplyClassicPlateAlpha(nameplate, range, guid)
	local label = nameplate.fontStringRange
	if not label then return end
	local alpha = 1
	if targetGuid == guid then
		alpha = 1
	elseif range > ALPHA_DECREASE_BEGIN_AT then
		alpha = math_max(ALPHA_DECREASE_LIMIT, 100 - (range - ALPHA_DECREASE_BEGIN_AT) * ALPHA_DECREASE_PERC_PER_YARD)
		if targetGuid then alpha = math_min(alpha, ALPHA_DECREASE_NON_TARGET_LIMIT) end
		alpha = alpha / 100
	elseif targetGuid then
		alpha = ALPHA_DECREASE_NON_TARGET_LIMIT / 100
	else
		alpha = 1
	end
	-- Distance owns only its label. Writing native root alpha competes with the
	-- client (and target detection) and makes icon-only plates flicker in motion.
	if label.autolosSyncedAlpha ~= alpha then
		label:SetAlpha(alpha)
		label.autolosSyncedAlpha = alpha
	end
end

local function nameplate_OnUpdate(self, elapsed)

    if Autolos.ClearHiddenPlateDistance(self) then return end
	if not Autolos.IsEnabled() then
		if self.fontStringRange and self.fontStringRange.autolosLastText ~= "" then
			self.fontStringRange:SetText("")
			self.fontStringRange.autolosLastText = ""
		end
		return
	end

	local range, guid = self.range, self.guid
	if not self.fontStringRange then return end
	local provider = SarychUI.NameplateProvider
	if provider and not provider:MatchesPlateGUID(self, guid) then
		-- A recycled native root may receive its new token before Range's next
		-- sample. Do not display the previous unit's distance in that interval.
		range = nil
	end

	local label = self.fontStringRange
	-- Native scale may change without a Lua layout event. Reuse the existing
	-- owned-plate update and cached style writes; no additional timer or scan.
	if Autolos.GetNameplateMode()=="legion" then Autolos.ApplyTextStyle(label) end
	-- DLL fields can disappear while a native host is recycled. Its OnUpdate
	-- hook survives; clear stale text until range data is attached again.
	-- nameplate_range.dll exposes only its computed player-origin distance.
	-- That origin is unreliable while the player rides a vehicle; Lua has no
	-- transport/world coordinates here to repair it. Unknown is never zero.
	if vehicleRangeSuspended or type(range) ~= "number" or range ~= range
        or range < 0 or range == math.huge or not guid then
		if label.autolosLastText ~= "" then label:SetText(""); label.autolosLastText = "" end
		return
	end
	if label.autolosRawRange ~= range or label.autolosPattern ~= PATTERN then
		label.autolosRangeText = range == 0 and "" or format(PATTERN, range)
		label.autolosRawRange = range
		label.autolosPattern = PATTERN
	end
	local text = label.autolosRangeText
	if self.fontStringRange.autolosLastText ~= text then
		self.fontStringRange:SetText(text)
		self.fontStringRange.autolosLastText = text
	end

	if IsElvUIMode() then
		Autolos.UpdateElvUIAlpha(self)
	else
		ApplyClassicPlateAlpha(self, range, guid)
	end

end

-- Single robust entry point for a detected nameplate.
-- Base logic (find plate, create text, show, keep updating) must never be broken
-- by the visual layer (font / layout / alpha). Each visual step is isolated so a
-- failure falls back to safe defaults instead of leaving the plate without text.
function Autolos.EnsurePlate(nameplate, profile)
	if not nameplate then return false end
	ownedPlates[nameplate] = true


	if not Autolos.IsEnabled() then
		if nameplate.fontStringRange then
			nameplate.fontStringRange:SetText("")
		end

		return false
	end

	profile = profile or Autolos.GetActiveProfile()

	local fontString = nameplate.fontStringRange
	local justCreated = false
	if not fontString then
		local parent = nameplate
		if not IsElvUIMode() then
			parent = ResolveClassicAnchor(nameplate)
		end
		fontString = parent:CreateFontString(nil, "OVERLAY")
		nameplate.fontStringRange = fontString
		justCreated = true

	end
	-- This label is an owned overlay just like its icon-text host. When it
	-- predates the classic wrapper it can be present in visual.regions; the
	-- pet cast mask must not treat it as native health/name artwork and zero
	-- its alpha after it has moved beside the icon.
	fontString._suiPlateAura = true

	-- Visual: font/shadow/outline. Failure must not stop the text from rendering.
	local okStyle = pcall(Autolos.ApplyTextStyle, fontString, profile)
	if not okStyle then
		pcall(fontString.SetFont, fontString, FALLBACK_FONT, tonumber(profile.fontSize) or 12, Autolos.ResolveFontOutline(profile))

	end

	-- Visual: layout. New plates only — existing plates use RefreshExistingPlate.
	local okLayout = pcall(Autolos.ApplyLayout, nameplate, fontString, profile)
	if not okLayout and not IsElvUIMode() then
		local offsetX = tonumber(profile.offsetX) or -95
		local offsetY = tonumber(profile.offsetY) or -9
		pcall(function()
			local anchor = ResolveClassicAnchor(nameplate)
			if fontString.SetParent then
				fontString:SetParent(anchor)
			end
			fontString:ClearAllPoints()
			fontString:SetPoint("CENTER", anchor, "CENTER", offsetX, offsetY)
			nameplate.autolosAnchorMode = "classic"
		end)

	elseif not okLayout and IsElvUIMode() then
		ScheduleLayoutRetry(nameplate)
	end

	-- Visual: ElvUI alpha sync (classic alpha is handled in OnUpdate).
	if IsElvUIMode() then
		pcall(Autolos.UpdateElvUIAlpha, nameplate)
	end

	-- Base: update distance value and keep it updating.
	if justCreated then

		nameplate_OnUpdate(nameplate)
		nameplate:HookScript("OnUpdate", nameplate_OnUpdate)
	end

	fontString:Show()

	return true
end

local function ClearDistanceText(fontString)
	if fontString and fontString.autolosLastText ~= "" then
		fontString:SetText("")
		fontString.autolosLastText = ""
	end
end

function Autolos.CleanupOrphanedDistanceText()
	ForEachDistanceText(function(plate, fontString)
		if IdentifyFrame(plate) ~= "NamePlate" then ClearDistanceText(fontString) end
	end)
end

local function RefreshNativePlate(plate, profile)
	if not plate then return end
	ownedPlates[plate] = true
	if not Autolos.IsEnabled() or SarychUI.NameplateVisibility:IsHidden(plate) then
		ClearDistanceText(plate.fontStringRange)
		return
	end
	-- The binding is authoritative even if Range's numeric sample arrives later.
	-- Ensure installs the existing per-plate update once and reapplies current
	-- settings when a pooled frame returns after an explicit style change.
	Autolos.EnsurePlate(plate, profile)
end

function Autolos.RefreshAllNameplates(refreshStyle)
	if nativeMode then
		local active = {}
		local profile = Autolos.IsEnabled() and Autolos.GetActiveProfile() or nil
		wipe(nativeUnits)
		for _, plate in pairs(SarychUI.NameplateProvider:GetNamePlates()) do
			active[plate] = true
			local unit = plate.namePlateUnitToken or plate.unit
			if unit then nativeUnits[unit] = plate end
			RefreshNativePlate(plate, profile)
		end
		for plate in pairs(ownedPlates) do
			if not active[plate] then ClearDistanceText(plate.fontStringRange) end
			if refreshStyle and profile and plate.fontStringRange then
				Autolos.ApplyTextStyle(plate.fontStringRange, profile)
			end
		end
		return
	end
	-- Discovery and orphan cleanup share one native child snapshot. Keep this
	-- fallback for Range-only clients without a native nameplate lifecycle API.
	local numChildren = FillWorldChildren(WorldFrame:GetChildren())
	lastChildrensCount = numChildren
	local enabled = Autolos.IsEnabled()
	local profile = enabled and Autolos.GetActiveProfile() or nil
	for i = 1, numChildren do
		local child = worldChildren[i]
		if child then
			local label = child.fontStringRange
			if label then ownedPlates[child] = true end
			if not enabled or IdentifyFrame(child) ~= "NamePlate" then
				ClearDistanceText(label)
			elseif SarychUI.NameplateVisibility:IsHidden(child) then
				ClearDistanceText(label)
				-- Explicit typography changes remain effective when the host returns.
				if label and refreshStyle then Autolos.ApplyTextStyle(label, profile) end
			elseif label then
				if refreshStyle then Autolos.ApplyTextStyle(label, profile) end
				Autolos.RefreshExistingPlate(child, profile)
			else
				Autolos.EnsurePlate(child, profile)
			end
		end
	end
end

function Autolos.RescanNameplates(refreshStyle)
	requestedScanDelay = nil
	fullRescanElapsed = 0
	Autolos.RefreshAllNameplates(refreshStyle)
end

function Autolos.ApplySettings()
	Autolos.EnsureProfiles()
	Autolos.RescanNameplates(true)
	if not Autolos.IsEnabled() then return end
	local layout = SarychUI and SarychUI.AutolosElvUI
	if layout and layout.TryInstallHooks then layout.TryInstallHooks() end
end

local function RequestNameplateScan(delay)
	if not Autolos.IsEnabled() then return end
	if not requestedScanDelay or delay < requestedScanDelay then
		requestedScanDelay = delay
	end
end

local function SyncNativeEvents()
	local available = SarychUI.NameplateProvider:IsAvailable()
	if nativeMode ~= available then
		nativeMode = available
		wipe(nativeUnits)
		requestedScanDelay, fullRescanElapsed = nil, 0
	end
	local listen = runtimeEnabled and Autolos.IsEnabled()
		and (nativeMode or SarychUI.Compatibility:IsAwesomeWotlkEnabled())
	for _, event in ipairs({"NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED"}) do
		if listen then driverFrame:RegisterEvent(event) else driverFrame:UnregisterEvent(event) end
	end
end

driverFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
driverFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
driverFrame:RegisterEvent("UNIT_ENTERING_VEHICLE")
driverFrame:RegisterEvent("UNIT_ENTERED_VEHICLE")
driverFrame:RegisterEvent("UNIT_EXITED_VEHICLE")
SyncNativeEvents()
SarychUI.NameplateProvider:Subscribe("nameplate_distance", function()
	-- Provider's enabled argument belongs to the aura backend preference, not
	-- distance. Select this path by actual API readiness, independently of it.
	SyncNativeEvents()
	if runtimeEnabled and Autolos.IsEnabled() then Autolos.RescanNameplates(true) end
end)
driverFrame:SetScript("OnEvent", function(_, event, unit)
	if event == "PLAYER_TARGET_CHANGED" then
		targetGuid = UnitGUID("target")
		if not nativeMode then RequestNameplateScan(0.1) end
	elseif event == "NAME_PLATE_UNIT_ADDED" then
		if nativeMode then
			local plate = SarychUI.NameplateProvider:GetNamePlateForUnit(unit)
			local old = unit and nativeUnits[unit]
			if old and old ~= plate then ClearDistanceText(old.fontStringRange) end
			if unit then nativeUnits[unit] = plate end
			RefreshNativePlate(plate)
		else
			RequestNameplateScan(0.05)
		end
	elseif event == "NAME_PLATE_UNIT_REMOVED" then
		if nativeMode then
			local plate = nativeUnits[unit] or SarychUI.NameplateProvider:GetNamePlateForUnit(unit)
			if plate then
				ClearDistanceText(plate.fontStringRange)
				pendingLayoutRetry[plate] = nil
			end
			if unit then nativeUnits[unit] = nil end
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
        vehicleRangeSuspended = (UnitInVehicle and UnitInVehicle("player"))
            or (UnitHasVehicleUI and UnitHasVehicleUI("player")) or false
        vehicleRangeResumeDelay = nil
		SyncNativeEvents()
		Autolos.RescanNameplates(true)
    elseif unit == "player" then
        if event == "UNIT_ENTERING_VEHICLE" or event == "UNIT_ENTERED_VEHICLE" then
            vehicleRangeSuspended, vehicleRangeResumeDelay = true, nil
        elseif event == "UNIT_EXITED_VEHICLE" then
            -- Let the native producer publish an on-foot sample before the
            -- surviving plate hooks display it after an exit transition.
            vehicleRangeSuspended, vehicleRangeResumeDelay = true, .1
        end
	end
end)

driverFrame:SetScript("OnUpdate", function(_, elapsed)
	if not Autolos.IsEnabled() then return end
	local dt = elapsed or 0
    if vehicleRangeResumeDelay then
        vehicleRangeResumeDelay = vehicleRangeResumeDelay - dt
        if vehicleRangeResumeDelay <= 0 then
            vehicleRangeResumeDelay, vehicleRangeSuspended = nil, false
        end
    end
	-- Native lifecycle events own discovery. Do not even query the world child
	-- count here; per-plate OnUpdate still renders the DLL's changing range.
	if nativeMode then return end
	fullRescanElapsed = fullRescanElapsed + dt
	if requestedScanDelay then requestedScanDelay = requestedScanDelay - dt end
	-- All requests share this driver. A child change or safety pass also
	-- satisfies pending target/ADDED requests instead of scheduling another walk.
	if WorldFrame:GetNumChildren() ~= lastChildrensCount
		or (requestedScanDelay and requestedScanDelay <= 0)
		or fullRescanElapsed >= FULL_RESCAN_INTERVAL then
		Autolos.RescanNameplates()
	end
end)

local ownedDriverUpdate = driverFrame:GetScript("OnUpdate")
function Autolos.SetRuntimeEnabled(enable)
    runtimeEnabled = enable and true or false
    requestedScanDelay = nil
    fullRescanElapsed = 0
    driverFrame:UnregisterAllEvents()
    driverFrame:SetScript("OnUpdate", enable and ownedDriverUpdate or nil)
    if enable then
        local riding = (UnitInVehicle and UnitInVehicle("player"))
            or (UnitHasVehicleUI and UnitHasVehicleUI("player")) or false
        -- Settings may toggle between EXITED and the producer's next sample,
        -- or while disabled events miss the exit entirely. Preserve settling.
        if riding then
            vehicleRangeSuspended, vehicleRangeResumeDelay = true, nil
        elseif vehicleRangeSuspended then
            vehicleRangeResumeDelay = vehicleRangeResumeDelay or .1
        end
        driverFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
        driverFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
        driverFrame:RegisterEvent("UNIT_ENTERING_VEHICLE")
        driverFrame:RegisterEvent("UNIT_ENTERED_VEHICLE")
        driverFrame:RegisterEvent("UNIT_EXITED_VEHICLE")
    end
    SyncNativeEvents()
    Autolos.ApplySettings()
end

return Autolos
