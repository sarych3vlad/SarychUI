local SuiTimer = select(2, ...).Compat.Timer
local E, L, V, P, G = unpack(_G.SarychUI_ElvUI_NamePlates) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local NP = E:GetModule("NamePlates")
--local LSM = E.Libs.LSM
-- NOTE: aura display over nameplates has been intentionally removed from this
-- standalone addon, so LibAuraInfo (LAI) is no longer used or loaded.

--Lua functions
local _G = _G
local pcall = pcall
local type = type
local select, unpack, pairs, next, tonumber = select, unpack, pairs, next, tonumber
local floor, random, max = math.floor, math.random, math.max
local format, gsub, match, split, find = string.format, string.gsub, string.match, string.split, string.find
local twipe = table.wipe
--WoW API / Variables
local CreateFrame = CreateFrame
local GetBattlefieldScore = GetBattlefieldScore
local GetNumBattlefieldScores = GetNumBattlefieldScores
local GetNumPartyMembers, GetNumRaidMembers = GetNumPartyMembers, GetNumRaidMembers
local GetPlayerInfoByGUID = GetPlayerInfoByGUID
local InCombatLockdown = InCombatLockdown
local IsInInstance = IsInInstance
local SetCVar = SetCVar
local UnitClass = UnitClass
local UnitDetailedThreatSituation = UnitDetailedThreatSituation
local UnitExists = UnitExists
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID
local UnitHealthMax = UnitHealthMax
local UnitIsFriend = UnitIsFriend
local UnitIsPlayer = UnitIsPlayer
local UnitIsUnit = UnitIsUnit
local UnitReaction = UnitReaction
local UnitName = UnitName
local WorldFrame = WorldFrame
local WorldGetChildren = WorldFrame.GetChildren
local WorldGetNumChildren = WorldFrame.GetNumChildren

local RAID_CLASS_COLORS = RAID_CLASS_COLORS

local lastChildern, numChildren, hasTarget = 0, 0
local OVERLAY = [=[Interface\TargetingFrame\UI-TargetingFrame-Flash]=]
local FSPAT = "%s*"..(gsub(gsub(_G.FOREIGN_SERVER_LABEL, "^%s", ""), "[%*()]", "%%%1")).."$"

local function IsNamePlatesRuntimeActive()
	if not NP.Initialized then
		return false
	end
	if E.IsNamePlatesRuntimeEnabled then
		return E:IsNamePlatesRuntimeEnabled()
	end
	return E.private and E.private.nameplates and E.private.nameplates.enable == true
end

local RaidIconCoordinate = {
	[0] = {[0] = "STAR", [0.25] = "MOON"},
	[0.25] = {[0] = "CIRCLE", [0.25] = "SQUARE"},
	[0.5] = {[0] = "DIAMOND", [0.25] = "CROSS"},
	[0.75] = {[0] = "TRIANGLE", [0.25] = "SKULL"}
}

NP.CreatedPlates = {}
NP.VisiblePlates = {}
NP.Healers = {}

NP.GUIDList = {}

NP.UnitByName = {}
NP.NameByUnit = {}
NP.ENEMY_PLAYER = {}
NP.FRIENDLY_PLAYER = {}
NP.ENEMY_NPC = {}
NP.FRIENDLY_NPC = {}

NP.ResizeQueue = {}

NP.Totems = {}
NP.UniqueUnits = {}

function NP:CheckBGHealers()
	local name, _, classToken, damageDone, healingDone
	for i = 1, GetNumBattlefieldScores() do
		name, _, _, _, _, _, _, _, _, classToken, damageDone, healingDone = GetBattlefieldScore(i)
		if name and classToken and E.HealingClasses[classToken] then
			name = match(name, "([^%-]+).*")
			if name and healingDone > (damageDone * 2) then
				self.Healers[name] = true
			elseif name and self.Healers[name] then
				self.Healers[name] = nil
			end
		end
	end
end

function NP:SetFrameScale(frame, scale, noPlayAnimation)
	if frame.currentScale ~= scale then
		self:Configure_HealthBarScale(frame, scale, noPlayAnimation)
		self:Configure_CastBarScale(frame, scale, noPlayAnimation)
		self:Configure_CPointsScale(frame, scale, noPlayAnimation)
		frame.currentScale = scale
		if self:ShouldSyncNameToHealthWidth(frame) then
			self:Update_Name(frame)
		end
	end
end

function NP:GetPlateFrameLevel(frame)
	local plateLevel
	if frame.plateID then
		plateLevel = 10 + frame.plateID*NP.levelStep
	end
	return plateLevel
end

function NP:SetPlateFrameLevel(frame, level, isTarget)
	if frame and level then
		if isTarget then
			level = 890 --10 higher than the max calculated level of 880
		elseif frame.FrameLevelChanged then
			--calculate Style Filter FrameLevelChanged leveling
			--level method: (10*(40*2)) max 800 + max 80 (40*2) = max 880
			--highest possible should be level 880 and we add 1 to all so 881
			local leveledCount = NP.CollectedFrameLevelCount or 1
			level = (frame.FrameLevelChanged*(40*NP.levelStep)) + (leveledCount*NP.levelStep)
		end

		frame:SetFrameLevel(level+1)
--		frame.Glow:SetFrameLevel(frame:GetFrameLevel()-1)
		frame.Shadow:SetFrameLevel(frame:GetFrameLevel()-1)
		frame.Buffs:SetFrameLevel(level+1)
		frame.Debuffs:SetFrameLevel(level+1)
	end
end

function NP:ResetNameplateFrameLevel(frame)
	local isTarget = frame.isTarget --frame.isTarget is not the same here so keep this.
	local plateLevel = NP:GetPlateFrameLevel(frame)
	if plateLevel then
		if frame.FrameLevelChanged then --keep how many plates we change, this is reset to 1 post-ResetNameplateFrameLevel
			NP.CollectedFrameLevelCount = (NP.CollectedFrameLevelCount and NP.CollectedFrameLevelCount + 1) or 1
		end
		self:SetPlateFrameLevel(frame, plateLevel, isTarget)
	end
end

function NP:StyleFrame(parent, noBackdrop, point)
	point = point or parent
	local noscalemult = E.mult * UIParent:GetScale()

	if point.bordertop then return end

	if not noBackdrop then
		point.backdrop = parent:CreateTexture(nil, "BACKGROUND")
		point.backdrop:SetAllPoints(point)
		point.backdrop:SetTexture(unpack(E.media.backdropfadecolor))
	end

	if E.PixelMode then
		point.bordertop = parent:CreateTexture()
		point.bordertop:SetPoint("TOPLEFT", point, "TOPLEFT", -noscalemult, noscalemult)
		point.bordertop:SetPoint("TOPRIGHT", point, "TOPRIGHT", noscalemult, noscalemult)
		point.bordertop:SetHeight(noscalemult)
		point.bordertop:SetTexture(unpack(E.media.bordercolor))

		point.borderbottom = parent:CreateTexture()
		point.borderbottom:SetPoint("BOTTOMLEFT", point, "BOTTOMLEFT", -noscalemult, -noscalemult)
		point.borderbottom:SetPoint("BOTTOMRIGHT", point, "BOTTOMRIGHT", noscalemult, -noscalemult)
		point.borderbottom:SetHeight(noscalemult)
		point.borderbottom:SetTexture(unpack(E.media.bordercolor))

		point.borderleft = parent:CreateTexture()
		point.borderleft:SetPoint("TOPLEFT", point, "TOPLEFT", -noscalemult, noscalemult)
		point.borderleft:SetPoint("BOTTOMLEFT", point, "BOTTOMLEFT", noscalemult, -noscalemult)
		point.borderleft:SetWidth(noscalemult)
		point.borderleft:SetTexture(unpack(E.media.bordercolor))

		point.borderright = parent:CreateTexture()
		point.borderright:SetPoint("TOPRIGHT", point, "TOPRIGHT", noscalemult, noscalemult)
		point.borderright:SetPoint("BOTTOMRIGHT", point, "BOTTOMRIGHT", -noscalemult, -noscalemult)
		point.borderright:SetWidth(noscalemult)
		point.borderright:SetTexture(unpack(E.media.bordercolor))
	else
		point.bordertop = parent:CreateTexture(nil, "OVERLAY")
		point.bordertop:SetPoint("TOPLEFT", point, "TOPLEFT", -noscalemult, noscalemult*2)
		point.bordertop:SetPoint("TOPRIGHT", point, "TOPRIGHT", noscalemult, noscalemult*2)
		point.bordertop:SetHeight(noscalemult)
		point.bordertop:SetTexture(unpack(E.media.bordercolor))

		point.bordertop.backdrop = parent:CreateTexture()
		point.bordertop.backdrop:SetPoint("TOPLEFT", point.bordertop, "TOPLEFT", noscalemult, noscalemult)
		point.bordertop.backdrop:SetPoint("TOPRIGHT", point.bordertop, "TOPRIGHT", -noscalemult, noscalemult)
		point.bordertop.backdrop:SetHeight(noscalemult * 3)
		point.bordertop.backdrop:SetTexture(0, 0, 0)

		point.borderbottom = parent:CreateTexture(nil, "OVERLAY")
		point.borderbottom:SetPoint("BOTTOMLEFT", point, "BOTTOMLEFT", -noscalemult, -noscalemult*2)
		point.borderbottom:SetPoint("BOTTOMRIGHT", point, "BOTTOMRIGHT", noscalemult, -noscalemult*2)
		point.borderbottom:SetHeight(noscalemult)
		point.borderbottom:SetTexture(unpack(E.media.bordercolor))

		point.borderbottom.backdrop = parent:CreateTexture()
		point.borderbottom.backdrop:SetPoint("BOTTOMLEFT", point.borderbottom, "BOTTOMLEFT", noscalemult, -noscalemult)
		point.borderbottom.backdrop:SetPoint("BOTTOMRIGHT", point.borderbottom, "BOTTOMRIGHT", -noscalemult, -noscalemult)
		point.borderbottom.backdrop:SetHeight(noscalemult * 3)
		point.borderbottom.backdrop:SetTexture(0, 0, 0)

		point.borderleft = parent:CreateTexture(nil, "OVERLAY")
		point.borderleft:SetPoint("TOPLEFT", point, "TOPLEFT", -noscalemult*2, noscalemult*2)
		point.borderleft:SetPoint("BOTTOMLEFT", point, "BOTTOMLEFT", noscalemult*2, -noscalemult*2)
		point.borderleft:SetWidth(noscalemult)
		point.borderleft:SetTexture(unpack(E.media.bordercolor))

		point.borderleft.backdrop = parent:CreateTexture()
		point.borderleft.backdrop:SetPoint("TOPLEFT", point.borderleft, "TOPLEFT", -noscalemult, noscalemult)
		point.borderleft.backdrop:SetPoint("BOTTOMLEFT", point.borderleft, "BOTTOMLEFT", -noscalemult, -noscalemult)
		point.borderleft.backdrop:SetWidth(noscalemult * 3)
		point.borderleft.backdrop:SetTexture(0, 0, 0)

		point.borderright = parent:CreateTexture(nil, "OVERLAY")
		point.borderright:SetPoint("TOPRIGHT", point, "TOPRIGHT", noscalemult*2, noscalemult*2)
		point.borderright:SetPoint("BOTTOMRIGHT", point, "BOTTOMRIGHT", -noscalemult*2, -noscalemult*2)
		point.borderright:SetWidth(noscalemult)
		point.borderright:SetTexture(unpack(E.media.bordercolor))

		point.borderright.backdrop = parent:CreateTexture()
		point.borderright.backdrop:SetPoint("TOPRIGHT", point.borderright, "TOPRIGHT", noscalemult, noscalemult)
		point.borderright.backdrop:SetPoint("BOTTOMRIGHT", point.borderright, "BOTTOMRIGHT", noscalemult, -noscalemult)
		point.borderright.backdrop:SetWidth(noscalemult * 3)
		point.borderright.backdrop:SetTexture(0, 0, 0)
	end
end

function NP:StyleFrameColor(frame, r, g, b)
	frame.bordertop:SetTexture(r, g, b)
	frame.borderbottom:SetTexture(r, g, b)
	frame.borderleft:SetTexture(r, g, b)
	frame.borderright:SetTexture(r, g, b)
end

-- Unit tokens such as focus are aliases: their owner can change while a plate is hidden.
function NP:MatchesPlateUnit(frame, unit, nameOnly)
    if not frame or not frame.UnitName or not unit or not UnitExists(unit) then return false end
    local name, realm = UnitName(unit)
    if not name then return false end
    local fullName = realm and realm ~= "" and (name .. "-" .. realm) or name
    if frame.UnitName ~= name and frame.UnitName ~= fullName then return false end
    local kind = not nameOnly and frame.UnitType
    if (kind == "ENEMY_PLAYER" or kind == "FRIENDLY_PLAYER") and not UnitIsPlayer(unit) then return false end
    if (kind == "ENEMY_NPC" or kind == "FRIENDLY_NPC") and UnitIsPlayer(unit) then return false end
    return UnitGUID(unit) ~= nil
end

function NP:GetArenaUnitForPlate(frame)
    if select(2, IsInInstance()) ~= "arena" then return end
    local found
    for i = 1, 5 do
        local unit = "arena" .. i
        if self:MatchesPlateUnit(frame, unit) then
            if found then return nil, true end
            found = unit
        end
    end
    return found
end

function NP:IsPlateGUIDValid(frame, guid)
    if not guid then return false end
    if select(2, IsInInstance()) == "arena" then
        for i = 1, 5 do
            local unit = "arena" .. i
            if UnitGUID(unit) == guid and not self:MatchesPlateUnit(frame, unit) then return false end
        end
    end
    return true
end

function NP:GetUnitByName(frame, unitType)
    local arena, ambiguous = self:GetArenaUnitForPlate(frame)
    if ambiguous then return end
    if arena then return arena end
    local unit = self.UnitByName[frame.UnitName]
    if self:MatchesPlateUnit(frame, unit) then return unit end
    unit = self[unitType] and self[unitType][frame.UnitName]
    if self:MatchesPlateUnit(frame, unit) then return unit end
end

function NP:GetUnitClassByGUID(frame, guid)
    local arena, ambiguous = self:GetArenaUnitForPlate(frame)
    if ambiguous then return end
    if arena then guid = UnitGUID(arena) end
    if not self:IsPlateGUIDValid(frame, guid) then guid = nil end
	if not guid then
		guid = self:GetGUIDByName(frame.UnitName, frame.UnitType)
	end

	if guid then
		local _, _, class = pcall(GetPlayerInfoByGUID, guid)
		return class
	end
end

local grenColorToClass = {}
for class, color in pairs(RAID_CLASS_COLORS) do
	grenColorToClass[floor(color.g * 100 + 0.5) / 100] = class
end

function NP:UnitClass(frame, unitType)
	if unitType ~= "FRIENDLY_PLAYER" and unitType ~= "ENEMY_PLAYER" then
		return
	end
	if frame.unit and not self:MatchesPlateUnit(frame, frame.unit) then
        frame.unit, frame.isGroupUnit, frame.guid = nil, nil, nil
    end
	if unitType == "FRIENDLY_PLAYER" then
		local classes = SarychUI.FriendlyNameplateClasses
		return classes and classes:ResolvePlate(frame:GetParent(), frame.UnitName, frame.unit)
	end
    local arena = self:GetArenaUnitForPlate(frame)
    if arena then self:BindNameplateUnit(frame, arena) end
    if frame.unit and self:MatchesPlateUnit(frame, frame.unit) then
		local _, class = UnitClass(frame.unit)
		if class then
			return class
		end
	end
	local guidClass = NP:GetUnitClassByGUID(frame, frame.guid)
	if guidClass then
		return guidClass
	end
	if unitType == "ENEMY_PLAYER" and frame.oldHealthBar then
		local _, g = frame.oldHealthBar:GetStatusBarColor()
		return grenColorToClass[floor(g * 100 + 0.5) / 100]
	end
end

local function RefreshFriendlyClass(self, frame, removed)
    if frame.UnitType == "FRIENDLY_PLAYER" then
        local class
        if not removed then class = self:UnitClass(frame, frame.UnitType) end
        if class ~= frame.UnitClass then
            frame.UnitClass = class
            self:Update_Name(frame, true)
            self:Update_HealthColor(frame)
        end
    end
end

function NP:RefreshFriendlyClasses(root, removed)
    if root then
        if root.UnitFrame then RefreshFriendlyClass(self, root.UnitFrame, removed) end
    else
        for frame in pairs(self.VisiblePlates) do RefreshFriendlyClass(self, frame, removed) end
    end
end

function NP:UnitDetailedThreatSituation(frame)
	-- Prefer the real threat API when this plate has a unit token (Awesome,
	-- target, mouseover). The default threat glow often hides again when you
	-- take aggro back, so a glow-only read stays stuck on the "safe" color.
	local unit = frame.unit
	if not (unit and UnitExists(unit)) then
		if frame.isTarget and UnitExists("target") then
			unit = "target"
		elseif frame.isMouseover and UnitExists("mouseover") then
			unit = "mouseover"
		end
	end
	if unit and UnitExists(unit) and UnitDetailedThreatSituation then
		local _, status = UnitDetailedThreatSituation("player", unit)
		return status
	end

	if not frame.Threat:IsShown() then
		if frame.UnitType == "ENEMY_NPC" then
			local r, g = frame.oldName:GetTextColor()
			-- WotLK: red name + no glow = the mob is attacking you (aggro).
			-- The previous "return 0" treated that as safe, so pulling aggro
			-- back from a pet never restored the bad/threat color.
			if r and g and r > 0.5 and g < 0.5 then
				return 3
			end
		end
		return nil
	end

	local r, g, b = frame.Threat:GetVertexColor()
	if r > 0 then
		if g > 0 then
			if b > 0 then return 1 end
			return 2
		end
		return 3
	end
end

function NP:UnitLevel(frame)
	local level, boss = frame.oldLevel:GetObjectType() == "FontString" and tonumber(frame.oldLevel:GetText()) or false, frame.BossIcon:IsShown()
	if boss or not level then
		return "??", 0.9, 0, 0
	else
		return level, frame.oldLevel:GetTextColor()
	end
end

function NP:GetUnitInfo(frame)
	-- Show and update must use the same source. API hostility (e.g. 2) is
	-- not equivalent to the legacy class-colour sentinel (3).
	local root = frame:GetParent()
	local classes = SarychUI.FriendlyNameplateClasses
	local unit = (classes and classes:GetPlateUnit(root)) or root.namePlateUnitToken
	-- The previous type may belong to the recycled plate; resolve this token
	-- by name before reading its current reaction/type, without a proxy table.
	-- Stock clients can expose a newly hostile raid member only by roster name.
	-- Never let a roster guess replace a valid native nameplate identity.
	local matched = self:MatchesPlateUnit(frame, unit, true)
	if not matched and frame.UnitName then
		local roster = rawget(self, "groupPlateUnits")
		local member = roster and roster[frame.UnitName]
		if member and self:MatchesPlateUnit(frame, member, true) and UnitIsPlayer(member)
			and (not frame.guid or frame.guid == UnitGUID(member))
			and (not rawget(self, "ambiguousRosterNames") or not self.ambiguousRosterNames[frame.UnitName]) then
			unit, matched = member, true
		end
	end
	if matched then
		-- Reaction is directional: colour the unit's attitude toward the player,
		-- as Blizzard's GameTooltip does, not the player's attitude toward it.
		local reaction = UnitReaction(unit, "player")
		if reaction or (UnitCanAttack and UnitIsPlayer(unit) and UnitCanAttack("player", unit)) then
			local kind = self:GetUnitTypeFromUnit(unit, reaction)
			if kind == "ENEMY_PLAYER" and (not reaction or reaction >= 5) then reaction = 2 end
			return reaction, kind, unit
		end
	end

	local r, g, b = frame.oldHealthBar:GetStatusBarColor()
	if r < 0.01 then
		if b < 0.01 and g > 0.99 then
			return 5, "FRIENDLY_NPC"
		elseif b > 0.99 and g < 0.01 then
			return 5, "FRIENDLY_PLAYER"
		end
	elseif r > 0.99 then
		if b < 0.01 and g > 0.99 then
			return 4, "ENEMY_NPC"
		elseif b < 0.01 and g < 0.01 then
			return 2, "ENEMY_NPC"
		end
	elseif r > 0.5 and r < 0.6 then
		if g > 0.5 and g < 0.6 and b > 0.5 and b < 0.6 then
			return 1, "ENEMY_NPC"
		end
	end
	return 3, "ENEMY_PLAYER"
end

function NP:GetUnitTypeFromUnit(unit, reaction)
	reaction = reaction or UnitReaction(unit, "player")
	local isPlayer = UnitIsPlayer(unit)

	if isPlayer then
		-- A mind-controlled group member can still report friendly faction data.
		if UnitCanAttack and UnitCanAttack("player", unit) then return "ENEMY_PLAYER" end
		if UnitIsFriend("player", unit) or (reaction and reaction >= 5) then
			return "FRIENDLY_PLAYER"
		end
		return "ENEMY_PLAYER"
	end

	if reaction and reaction >= 5 then
		return "FRIENDLY_NPC"
	end
	return "ENEMY_NPC"
end

function NP:GetGUIDByName(name, unitType)
    local identity = {UnitName = name, UnitType = unitType}
    local arena, ambiguous = self:GetArenaUnitForPlate(identity)
    if ambiguous then return end
    if arena then return UnitGUID(arena) end
	local now = GetTime()
	local found
	for guid, info in pairs(self.GUIDList) do
		if info.seenAt and now - info.seenAt > 600
			and not (info.active and info.active.guid == guid and info.active:IsShown()) then
			self.GUIDList[guid] = nil
		elseif not found and info.name == name and info.unitType == unitType and self:IsPlateGUIDValid(identity, guid) then
			found = guid
		end
	end
	return found
end

function NP:GetKnownPlayerGUID(name)
	if not name or not LibStub then return nil end
	local lib = LibStub("LibAuraInfo-1.0", true)
	if not lib or not lib.GUIDData_name then return nil end
	local shortName = match(name, "^(.-)-") or name
	local found
	for guid, knownName in pairs(lib.GUIDData_name) do
		local flags = lib.GUIDData_flags and lib.GUIDData_flags[guid]
		local knownShort = knownName and (match(knownName, "^(.-)-") or knownName)
		if flags and bit and bit.band and bit.band(flags, 0x00000400) ~= 0 and knownShort == shortName then
			if found and found ~= guid then return nil end
			found = guid
		end
	end
	return found
end

function NP:BindNameplateUnit(frame, unit)
	if not frame then return false end
    if not self:MatchesPlateUnit(frame, unit) then unit = self:GetUnitByName(frame, frame.UnitType) end
    if not self:MatchesPlateUnit(frame, unit) then
        frame.unit, frame.isGroupUnit, frame.guid = nil, nil, nil
        return false
    end
	local guid = UnitGUID(unit)
	if not guid then return false end

	frame.unit = unit
	-- A nameplate token remains valid for the lifetime of the shown plate, just
	-- like a group unit. Target/mouseover cleanup must not discard it.
	frame.isGroupUnit = true
	frame.guid = guid
	if frame.UnitName and frame.UnitType then
		self.GUIDList[guid] = {name = frame.UnitName, unitType = frame.UnitType, seenAt = GetTime(), active = frame}
	end
	return true
end

-- Combat log identity is available before LibNameplates learns a plate GUID via
-- mouseover. Bind it only when the visible player name is unique, so equal names
-- from different realms can never color or populate the wrong plate.
function NP:LearnPlayerIdentity(guid, name, flags)
	if not guid or not name or not flags or not bit or not bit.band
		or bit.band(flags, 0x00000400) == 0 then
		return
	end
	local shortName = match(name, "^(.-)-") or name
	local known = self.GUIDList[guid]
	if known and known.name == shortName then
		known.seenAt = GetTime()
		return
	end
	local visibility = SarychUI and SarychUI.NameplateVisibility
	local matched
	if visibility and visibility.FindUniquePlayerFrame then
		matched = visibility:FindUniquePlayerFrame(shortName)
	else
		for frame in pairs(self.VisiblePlates) do
			if frame.UnitName == shortName
				and (frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "ENEMY_PLAYER") then
				if matched and matched ~= frame then return end
				matched = frame
			end
		end
	end
	if not matched or (matched.guid and matched.guid ~= guid) then return end

	matched.guid = guid
	self.GUIDList[guid] = {name = matched.UnitName, unitType = matched.UnitType, seenAt = GetTime(), active = matched}
	if matched.UnitType == "FRIENDLY_PLAYER" then
		matched.UnitClass = self:UnitClass(matched, matched.UnitType)
	else
		matched.UnitClass = self:GetUnitClassByGUID(matched, guid) or matched.UnitClass
	end
	self:Update_Name(matched, true)
	self:Update_HealthColor(matched)

	local root = matched:GetParent()
	if root and visibility then visibility:Observe(root, nil, guid) end
	if root and _G.sarPlatesAuras_OnNonAwesomePlate then
		_G.sarPlatesAuras_OnNonAwesomePlate(root)
	end
end

function NP:OnShow(isConfig, dontHideHighlight)
	if not IsNamePlatesRuntimeActive() then
		return
	end

	local frame = self.UnitFrame
	NP:CheckRaidIcon(frame)

	if self:IsShown() then
		NP.VisiblePlates[frame] = 1
	end

	frame.UnitName = gsub(frame.oldName:GetText() or "", FSPAT, "")
    frame.unit, frame.isGroupUnit, frame.guid = nil, nil, nil

	local reaction, unitType, unit = NP:GetUnitInfo(frame)

	local oldUnitType = frame.UnitType
	frame.UnitType = unitType
	frame.UnitReaction = reaction
	if SarychUI and SarychUI.NameplateVisibility then SarychUI.NameplateVisibility:Invalidate() end

	if not unit then
		unit = NP:GetUnitByName(frame, unitType)
	end
	if unit then
		NP:BindNameplateUnit(frame, unit)
	else
		frame.guid = NP:GetGUIDByName(frame.UnitName, unitType)
		if not frame.guid and (unitType == "FRIENDLY_PLAYER" or unitType == "ENEMY_PLAYER") then
			frame.guid = NP:GetKnownPlayerGUID(frame.UnitName)
			if frame.guid then
				NP.GUIDList[frame.guid] = {name = frame.UnitName, unitType = unitType, seenAt = GetTime(), active = frame}
			end
		end
	end

	frame.UnitClass = NP:UnitClass(frame, unitType)
	NP:RefreshNativeNameplateAPI()

	if unitType ~= oldUnitType or isConfig then
		NP:Update_HealthBar(frame)

		NP:Configure_CPoints(frame, true)

		NP:Configure_Level(frame)
		NP:Configure_Name(frame)

		NP:Configure_Auras(frame, "Buffs")
		NP:Configure_Auras(frame, "Debuffs")

		if NP.db.units[unitType].health.enable or NP.db.alwaysShowTargetHealth then
			NP:Configure_HealthBar(frame, true)
			NP:Configure_CastBar(frame, true)
		end

		NP:Configure_Glow(frame)
		NP:Configure_Elite(frame)
		NP:Configure_Highlight(frame)
		NP:Configure_IconFrame(frame)
	end

	frame.CutawayHealth:Hide()

	NP:RegisterEvents(frame)
	NP:UpdateElement_All(frame, nil, true)

	NP:SetSize(self)

	if not frame.isAlphaChanged then
		if not dontHideHighlight then
			NP:BasePlateFade(frame, NP.db.fadeIn and 1 or 0, 0, 1)
		end
	end

	frame:Show()

	NP:StyleFilterUpdate(frame, "NAME_PLATE_UNIT_ADDED")
	-- Repaint the fallback aura layer after ElvUI has resolved its persistent
	-- group/nameplate token. This removes the old dependency on mouseover order.
	if _G.sarPlatesAuras_OnNonAwesomePlate then
		_G.sarPlatesAuras_OnNonAwesomePlate(self)
	end
	-- Awesome may create aura frames before ElvUI finishes this OnShow, while the
	-- fallback paints afterwards. Run one common final layout pass at the same
	-- lifecycle point so responsive size and parentage settle identically.
	if _G.sarPlatesAuras_UpdatePlateLayout then
		_G.sarPlatesAuras_UpdatePlateLayout(self)
	end
	NP:ForEachVisiblePlate("ResetNameplateFrameLevel") --keep this after `StyleFilterUpdate`
end

function NP:OnHide(isConfig, dontHideHighlight)
	local frame = self.UnitFrame
	frame._suiPetIconTexture = nil
	NP.VisiblePlates[frame] = nil
	if SarychUI and SarychUI.NameplateVisibility then SarychUI.NameplateVisibility:Invalidate() end
	local guidInfo = frame.guid and NP.GUIDList[frame.guid]
	if guidInfo and guidInfo.active == frame then
		guidInfo.active = nil
		guidInfo.seenAt = GetTime()
	end

	frame.unit = nil
	frame.isGroupUnit = nil

	for i = 1, #frame.Buffs do
		frame.Buffs[i]:SetScript("OnUpdate", nil)
		frame.Buffs[i].timeLeft = nil
		frame.Buffs[i]:Hide()
	end

	for i = 1, #frame.Debuffs do
		frame.Debuffs[i]:SetScript("OnUpdate", nil)
		frame.Debuffs[i].timeLeft = nil
		frame.Debuffs[i]:Hide()
	end

	if isConfig then
		frame.Buffs.anchoredIcons = 0
		frame.Debuffs.anchoredIcons = 0
	end

	NP:StyleFilterClear(frame)

	if frame.currentScale and frame.currentScale ~= 1 then
		NP:SetFrameScale(frame, 1, true)
	end

	if frame.isEventsRegistered then
		NP:UnregisterCastEvents(frame)
	end

	frame.TopIndicator:Hide()
	frame.LeftIndicator:Hide()
	frame.RightIndicator:Hide()
	frame.Shadow:Hide()
	frame.Spark:Hide()
	if frame._suiGlowState then frame._suiGlowState.updated = nil end
	frame.Health.r, frame.Health.g, frame.Health.b = nil, nil, nil
	frame.Health:Hide()
	frame.CastBar:Hide()
	frame.CastBar.casting = nil
	frame.CastBar.channeling = nil
	frame.CastBar.notInterruptible = nil
	frame.CastBar.spellName = nil
	frame.CastBar.lastValue = nil
	frame.castSpellName = nil
	frame.castSpellIcon = nil
	frame.castSpellAt = nil
	frame.Level:SetText()
	frame.Name.r, frame.Name.g, frame.Name.b = nil, nil, nil
	frame.Name:SetText()
	frame.Name.NameOnlyGlow:Hide()
	frame.Elite:Hide()
	frame.CPoints:Hide()
	frame.IconFrame:Hide()
	frame:Hide()
	frame.isTarget = nil
	frame.isTargetChanged = false
	frame.isMouseover = nil
	frame.currentScale = nil
	frame.UnitName = nil
	frame.UnitClass = nil
	frame.UnitReaction = nil
	frame.TopLevelFrame = nil
	frame.TopOffset = nil
	frame.ThreatReaction = nil
	frame.guid = nil
	frame.alpha = nil
	frame.isAlphaChanged = nil
	frame.RaidIconType = nil
	frame.ThreatScale = nil
	frame.ThreatStatus = nil

	if not dontHideHighlight then
		frame.oldHighlight:Hide()
	end

	NP:StyleFilterClearVariables(self)
end

function NP:UpdateAllFrame(frame, isConfig, dontHideHighlight)
	-- A visual rebuild may precede the target-state pass after a reaction change.
	if not isConfig and frame.isTarget and frame.guid ~= UnitGUID("target") then
		self:Detach_CPoints(frame)
	end
	frame = frame:GetParent()

	self.OnHide(frame, isConfig, dontHideHighlight)
	self.OnShow(frame, isConfig, dontHideHighlight)
end

function NP:ConfigureAll()
	if not E.private.nameplates.enable then return end

	self:EnsureNameAbbreviationDefaults()
	NP:StyleFilterConfigure()
	NP:ForEachPlate("UpdateAllFrame", true, true)
	NP:UpdateCVars()
	local preview = _G.SarychUI and _G.SarychUI.NameplateDistancePreview
	if preview then preview:RefreshAll() end
end

function NP:ForEachPlate(functionToRun, ...)
	for frame in pairs(self.CreatedPlates) do
		if frame and frame.UnitFrame then
			self[functionToRun](self, frame.UnitFrame, ...)
		end
	end

	if functionToRun == "ResetNameplateFrameLevel" then
		NP.CollectedFrameLevelCount = 1
	end
end

function NP:ForEachVisiblePlate(functionToRun, ...)
	for frame in pairs(self.VisiblePlates) do
		self[functionToRun](self, frame, ...)
	end
end

function NP:UpdateElement_All(frame, noTargetFrame, filterIgnore)
	local healthShown = self.db.units[frame.UnitType].health.enable or (frame.isTarget and self.db.alwaysShowTargetHealth)

	self:Update_HealthBar(frame)

	if healthShown then
		self:Update_Health(frame)
		self:Update_HealthColor(frame)
		self:Update_CastBar(frame, nil, frame.unit)
		NP:UpdateElement_Auras(frame)
	end

	self:Update_RaidIcon(frame)
	self:Update_HealerIcon(frame)

	frame.Level:ClearAllPoints()
	frame.Name:ClearAllPoints()
	self:Update_Name(frame)
	self:Update_Level(frame)

	if not noTargetFrame then
		self:Update_Elite(frame)
		self:Update_Highlight(frame)
		self:Update_Glow(frame)

		self:SetTargetFrame(frame)
	end

	self:Update_IconFrame(frame)

	if not filterIgnore then
		self:StyleFilterUpdate(frame, "UpdateElement_All")
	end
end

-- Extra clickable height so the name above the health bar stays inside the hit rect.
function NP:GetClickableNamePad(unitFrame)
	if not unitFrame or not unitFrame.UnitType or not self.db then
		return 0
	end

	local faction = (unitFrame.UnitType == "FRIENDLY_PLAYER" or unitFrame.UnitType == "FRIENDLY_NPC") and "friendly" or "enemy"
	local plateSize = self.db.plateSize
	local includeName = faction == "friendly" and plateSize.friendlyIncludeName or plateSize.enemyIncludeName
	if not includeName then
		return 0
	end

	local unitDB = self.db.units[unitFrame.UnitType]
	if not unitDB then
		return 0
	end

	local nameDB = unitDB.name
	if not nameDB or not nameDB.enable then
		return 0
	end

	local fontSize = nameDB.fontSize or self.db.fontSize or 11
	local yOffset = nameDB.yOffset or 0
	-- Only the unit-type health toggle counts. alwaysShowTargetHealth must not
	-- change the pad on click: that resized/shifted the bar away from the
	-- name-only nickname (original ElvUI keeps the bar where the name was).
	local healthEnabled = unitDB.health and unitDB.health.enable

	if healthEnabled then
		local position = nameDB.position or ""
		-- Only pad upward when the name is anchored above the health bar.
		if not find(position, "TOP", 1, true) then
			return 0
		end
		return fontSize + max(0, yOffset) + 2
	end

	-- Name-only plates: keep glyph tops inside the clickable frame.
	return fontSize + 2
end

function NP:SetSize(frame)
	if InCombatLockdown() then
		self.ResizeQueue[frame] = true
	else
		local unitFrame = frame.UnitFrame
		local unitType = unitFrame.UnitType
		unitType = (unitType == "FRIENDLY_PLAYER" or unitType == "FRIENDLY_NPC") and "friendly" or "enemy"

		if self.db.clickThrough[unitType] then
			frame:SetSize(0.001, 0.001)
		else
			local pad = self:GetClickableNamePad(unitFrame)
			if unitType == "friendly" then
				frame:SetSize(self.db.plateSize.friendlyWidth, self.db.plateSize.friendlyHeight + pad)
			else
				frame:SetSize(self.db.plateSize.enemyWidth, self.db.plateSize.enemyHeight + pad)
			end
		end

		self.ResizeQueue[frame] = nil
	end
end

local plateID = 0
function NP:OnCreated(frame)
    if self.CreatedPlates[frame] then return end
    -- Classic scaling reparents native artwork and leaves its helper frame on
    -- the root after restoration. Child order no longer identifies native bars.
    local native = frame._suiClassicArt or frame
    local Health, CastBar = native:GetChildren()
    if not Health or not Health.GetObjectType or Health:GetObjectType() ~= "StatusBar"
        or not CastBar or not CastBar.GetObjectType or CastBar:GetObjectType() ~= "StatusBar" then return end
    local art = SarychUI and SarychUI.ClassicNameplateArt
    if art then native = art:Capture(frame) end
    local Threat, Border, CastBarBorder, CastBarShield, CastBarIcon, Highlight, Name, Level, BossIcon, RaidIcon, EliteIcon = native:GetRegions()
    plateID = plateID + 1

	local unitFrame = CreateFrame("Frame", format("ENP_NamePlate%d", plateID), frame)
	frame.UnitFrame = unitFrame
	unitFrame:Hide()
	unitFrame:SetAllPoints()
	unitFrame:SetScript("OnEvent", self.OnEvent)
	unitFrame.plateID = plateID

	unitFrame.Health = self:Construct_HealthBar(unitFrame)
	self:HookHealthBarNameSync(unitFrame.Health, unitFrame)
	unitFrame.Health.Highlight = self:Construct_Highlight(unitFrame)
	unitFrame.CutawayHealth = self:ConstructElement_CutawayHealth(unitFrame)
	unitFrame.Level = self:Construct_Level(unitFrame)
	unitFrame.Name = self:Construct_Name(unitFrame)
	unitFrame.CastBar = self:Construct_CastBar(unitFrame)
	unitFrame.Elite = self:Construct_Elite(unitFrame)
	unitFrame.Buffs = self:ConstructElement_Auras(unitFrame, "Buffs")
	unitFrame.Debuffs = self:ConstructElement_Auras(unitFrame, "Debuffs")
	unitFrame.HealerIcon = self:Construct_HealerIcon(unitFrame)
	unitFrame.CPoints = self:Construct_CPoints(unitFrame)
	unitFrame.IconFrame = self:Construct_IconFrame(unitFrame)
	self:Construct_Glow(unitFrame)

	self:QueueObject(Health)
	self:QueueObject(CastBar)
	self:QueueObject(Level)
	self:QueueObject(Name)
	self:QueueObject(Threat)
	self:QueueObject(Border)
	self:QueueObject(CastBarBorder)
	self:QueueObject(CastBarShield)
	self:QueueObject(Highlight)
	BossIcon:SetAlpha(0)
	EliteIcon:SetAlpha(0)

	unitFrame.oldHealthBar = Health
	unitFrame.oldCastBar = CastBar
	if unitFrame.oldCastBar then
		unitFrame.oldCastBar.Shield = CastBarShield
		unitFrame.oldCastBar.Icon = CastBarIcon
		unitFrame.oldCastBar.Border = CastBarBorder
	end
	unitFrame.oldName = Name
	unitFrame.oldHighlight = Highlight
	unitFrame.oldLevel = Level

	unitFrame.Threat = Threat
	RaidIcon:SetParent(unitFrame)
	unitFrame.RaidIcon = RaidIcon

	unitFrame.BossIcon = BossIcon
	unitFrame.EliteIcon = EliteIcon

	-- Use the client's default nameplate castbar as the castbar trigger.
	self:HookDefaultCastBar(unitFrame)

	self.OnShow(frame, true)
	self:SetSize(frame)

	frame:HookScript("OnShow", self.OnShow)
	frame:HookScript("OnHide", self.OnHide)
	Health:HookScript("OnValueChanged", self.Update_HealthOnValueChanged)

	self.CreatedPlates[frame] = true
	self.VisiblePlates[unitFrame] = 1
	if SarychUI and SarychUI.NameplateVisibility then SarychUI.NameplateVisibility:Invalidate() end
end

function NP:OnEvent(event, unit, ...)
	if not unit and not self.unit then return end
	if self.unit ~= unit then return end

	NP:Update_CastBar(self, event, unit, ...)
end

function NP:RegisterEvents(frame)
	if not frame.unit then return end

	if self.db.units[frame.UnitType].health.enable or (frame.isTarget and self.db.alwaysShowTargetHealth) then
		if self.db.units[frame.UnitType].castbar.enable then
			frame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
			frame:RegisterEvent("UNIT_SPELLCAST_DELAYED")
			frame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
			frame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")
			frame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
			frame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTIBLE")
			frame:RegisterEvent("UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
			frame:RegisterEvent("UNIT_SPELLCAST_START")
			frame:RegisterEvent("UNIT_SPELLCAST_STOP")
			frame:RegisterEvent("UNIT_SPELLCAST_FAILED")
			frame.isEventsRegistered = true
		end

		NP.OnEvent(frame, nil, frame.unit)
	end
end

function NP:UnregisterCastEvents(frame)
	if not frame then return end
	frame:UnregisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	frame:UnregisterEvent("UNIT_SPELLCAST_DELAYED")
	frame:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	frame:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")
	frame:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
	frame:UnregisterEvent("UNIT_SPELLCAST_INTERRUPTIBLE")
	frame:UnregisterEvent("UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
	frame:UnregisterEvent("UNIT_SPELLCAST_START")
	frame:UnregisterEvent("UNIT_SPELLCAST_STOP")
	frame:UnregisterEvent("UNIT_SPELLCAST_FAILED")
	frame.isEventsRegistered = nil
end

function NP:QueueObject(object)
	local objectType = object:GetObjectType()
	if objectType == "Texture" then
		object:SetTexture("")
		object:SetTexCoord(0, 0, 0, 0)
	elseif objectType == "FontString" then
		object:SetWidth(0.001)
	elseif objectType == "StatusBar" then
		object:SetStatusBarTexture("")
	end
	object:Hide()
end

function NP:PlateFade(nameplate, timeToFade, startAlpha, endAlpha)
	-- we need our own function because we want a smooth transition and dont want it to force update every pass.
	-- its controlled by fadeTimer which is reset when UIFrameFadeOut or UIFrameFadeIn code runs.

	if not nameplate.FadeObject then
		nameplate.FadeObject = {}
	end

	nameplate.FadeObject.timeToFade = (nameplate.isTarget and 0) or timeToFade
	nameplate.FadeObject.startAlpha = startAlpha
	nameplate.FadeObject.endAlpha = endAlpha
	nameplate.FadeObject.diffAlpha = endAlpha - startAlpha

	if nameplate.FadeObject.fadeTimer then
		nameplate.FadeObject.fadeTimer = 0
	else
		E:UIFrameFade(nameplate, nameplate.FadeObject)
	end
end

function NP:BasePlateFade(frame, timeToFade, startAlpha, endAlpha)
	if type(self.nativeNameplateAPI) == "table" then
		-- Native root alpha owns the base fade; intentional style-filter alpha
		-- still uses PlateFade directly and remains a separate multiplier.
		if frame.AlphaChanged then return end
		E:UIFrameFadeRemoveFrame(frame)
		if frame:GetAlpha() ~= 1 then frame:SetAlpha(1) end
	else
		self:PlateFade(frame, timeToFade, startAlpha, endAlpha)
	end
end

function NP:RefreshNativeNameplateAPI()
	-- Refresh at lifecycle/provider changes, never by scanning capabilities
	-- for every visible plate. Aura opt-in does not disable native opacity.
	local provider = SarychUI and SarychUI.NameplateProvider
	local api = provider and provider.GetAPI and provider:GetAPI() or false
	if self.nativeNameplateAPI == api then return end
	self.nativeNameplateAPI = api
	if not IsNamePlatesRuntimeActive() then return end
	for frame in pairs(self.VisiblePlates) do
		frame.isAlphaChanged = nil
		if api then self:BasePlateFade(frame, 0, frame:GetAlpha(), 1) end
	end
end

function NP:GetTargetPlate()
	if not hasTarget then return end
	local nativeAPI = type(self.nativeNameplateAPI) == "table" and self.nativeNameplateAPI
	if nativeAPI then
		local ok, root = pcall(nativeAPI.GetNamePlateForUnit, "target")
		if ok then return root end
		return
	end

	-- Stock 3.3.5 has no plate unit tokens. Sample before replacing native alpha
	-- with our own fade, and require a unique opaque plate matching the target.
	-- Alpha alone can select every plate after a transition or our SetAlpha(1).
	local target
	for frame in pairs(self.VisiblePlates) do
		local root = frame:GetParent()
		if root:IsShown() and root:GetAlpha() == 1 and self:MatchesPlateUnit(frame, "target") then
			if target then return end -- identical names with ambiguous native alpha
			target = root
		end
	end
	return target
end

function NP:SetTargetFrame(frame, targetPlate, targetSampled)
	if not targetSampled then
		hasTarget = not not UnitExists("target")
		targetPlate = self:GetTargetPlate()
	end
	local isTarget = hasTarget and targetPlate == frame:GetParent()
	local nativeAPI = type(self.nativeNameplateAPI) == "table" and self.nativeNameplateAPI
	local nonTargetAlpha = nativeAPI and 1 or self.db.nonTargetTransparency
	if isTarget then
		if not frame.isTarget then
			frame.isTarget = true
			frame.isAlphaChanged = nil

			self:SetPlateFrameLevel(frame, self:GetPlateFrameLevel(frame), true)

			if self.db.useTargetScale then
				self:SetFrameScale(frame, (frame.ThreatScale or 1) * self.db.targetScale)
			end

			if not frame.isGroupUnit then
				frame.unit = "target"
				frame.guid = UnitGUID("target")

				self:RegisterEvents(frame)
			end

			self:UpdateElement_Auras(frame)

			if not self.db.units[frame.UnitType].health.enable and self.db.alwaysShowTargetHealth then
				frame.Health.r, frame.Health.g, frame.Health.b = nil, nil, nil

				self:Configure_HealthBar(frame)
				self:Configure_CastBar(frame)
				self:Configure_Elite(frame)
				self:Configure_CPoints(frame)

				self:RegisterEvents(frame)

				self:UpdateElement_All(frame, true)
			end

			NP:BasePlateFade(frame, NP.db.fadeIn and 1 or 0, frame:GetAlpha(), 1)

			self:Update_Highlight(frame)
			self:Update_CPoints(frame)
			self:StyleFilterUpdate(frame, "PLAYER_TARGET_CHANGED")
			self:ForEachVisiblePlate("ResetNameplateFrameLevel") --keep this after `StyleFilterUpdate`
		end
	elseif frame.isTarget then
		self:Detach_CPoints(frame)
		frame.isTarget = nil
		frame.isAlphaChanged = hasTarget and true or nil

		self:SetPlateFrameLevel(frame, self:GetPlateFrameLevel(frame))

		if self.db.useTargetScale then
			self:SetFrameScale(frame, (frame.ThreatScale or 1))
		end

		if not frame.isGroupUnit then
			frame.unit = nil

			if frame.isEventsRegistered then
				self:UnregisterCastEvents(frame)
				self:Update_CastBar(frame)
			end
		end

		if not self.db.units[frame.UnitType].health.enable then
			self:UpdateAllFrame(frame, nil, true)
		end

		self:Update_CPoints(frame)

		if not frame.AlphaChanged then
			if hasTarget then
				NP:BasePlateFade(frame, NP.db.fadeIn and 1 or 0, frame:GetAlpha(), nonTargetAlpha)
			else
				NP:BasePlateFade(frame, NP.db.fadeIn and 1 or 0, frame:GetAlpha(), 1)
			end
		end

		self:StyleFilterUpdate(frame, "PLAYER_TARGET_CHANGED")
		self:ForEachVisiblePlate("ResetNameplateFrameLevel") --keep this after `StyleFilterUpdate`
	else
		if hasTarget and not frame.isAlphaChanged then
			frame.isAlphaChanged = true

			if not frame.AlphaChanged then
				NP:BasePlateFade(frame, NP.db.fadeIn and 1 or 0, frame:GetAlpha(), nonTargetAlpha)
			end

			self:StyleFilterUpdate(frame, "PLAYER_TARGET_CHANGED")
		elseif not hasTarget and frame.isAlphaChanged then
			frame.isAlphaChanged = nil

			if not frame.AlphaChanged then
				NP:BasePlateFade(frame, NP.db.fadeIn and 1 or 0, frame:GetAlpha(), 1)
			end

			self:StyleFilterUpdate(frame, "PLAYER_TARGET_CHANGED")
		end
	end

	self:Configure_Glow(frame)
	self:Update_Glow(frame)
end

function NP:SetMouseoverFrame(frame)
	if frame.oldHighlight:IsShown() then
		if not frame.isMouseover then
			frame.isMouseover = true

			self:Update_Highlight(frame)

			if not frame.isGroupUnit then
				frame.unit = "mouseover"
				frame.guid = UnitGUID("mouseover")

				self:Update_CastBar(frame, nil, frame.unit)
			end

			self:UpdateElement_Auras(frame)
		end
	elseif frame.isMouseover then
		frame.isMouseover = nil

		self:Update_Highlight(frame)

		if not frame.isGroupUnit then
			frame.unit = nil

			self:Update_CastBar(frame)
		end
	end
end

local function findNewPlate(...)
	for i = lastChildern + 1, numChildren do
		local frame = select(i, ...)
        local native = frame._suiClassicArt or frame
        local region = native:GetRegions()
		if region and region:GetObjectType() == "Texture" and region:GetTexture() == OVERLAY and not NP.CreatedPlates[frame] then
			NP:OnCreated(frame)
		end
	end
end

local function NamePlatesOnUpdate(self)
	if not IsNamePlatesRuntimeActive() then
		return
	end


	numChildren = WorldGetNumChildren(WorldFrame)
	if lastChildern ~= numChildren then

		findNewPlate(WorldGetChildren(WorldFrame))
		lastChildern = numChildren
	end

	-- Reconcile target loss even when a transition did not deliver the event.
	hasTarget = not not UnitExists("target")
	local nativeAPI = type(NP.nativeNameplateAPI) == "table" and NP.nativeNameplateAPI
	local targetPlate = NP:GetTargetPlate()
	for frame in pairs(NP.VisiblePlates) do
		local reaction, unitType = NP:GetUnitInfo(frame)
		if frame.UnitReaction ~= reaction or frame.UnitType ~= unitType then
			NP:UpdateAllFrame(frame, nil, true)
		end

		-- A real identity/reaction change may rebuild the plate and clear alpha.
		-- Sample and apply target state after that rebuild, in the same tick.
		if hasTarget or nativeAPI then
			local parent = frame:GetParent()
			local alpha = parent:GetAlpha()
			frame.alpha = alpha
			-- Stock alpha identifies the target and is replaced by ElvUI's fade.
			-- Native alpha already owns occlusion and base opacity for every plate.
			if not nativeAPI and alpha ~= 1 then
				parent:SetAlpha(1)
			end
		else
			frame.alpha = 1
		end

		NP:SetMouseoverFrame(frame)
		NP:SetTargetFrame(frame, targetPlate, true)

		local status = NP:UnitDetailedThreatSituation(frame)
		if frame.ThreatStatus ~= status then
			frame.ThreatStatus = status

			NP:Update_HealthColor(frame)
		end
	end

end

NP.OnUpdate = NamePlatesOnUpdate

function NP:CheckRaidIcon(frame)
	if frame.RaidIcon:IsShown() then
		local ux, uy = frame.RaidIcon:GetTexCoord()
		frame.RaidIconType = RaidIconCoordinate[ux][uy]
	else
		frame.RaidIconType = nil
	end
end

function NP:SearchNameplateByGUID(guid)
	for frame in pairs(self.VisiblePlates) do
		if frame.guid == guid then
			return frame
		end
	end
end

function NP:SearchNameplateByName(sourceName)
	if not sourceName then return end
	local SearchFor = split("-", sourceName)
	for frame in pairs(self.VisiblePlates) do
		if frame.UnitName == SearchFor and RAID_CLASS_COLORS[frame.UnitClass] then
			return frame
		end
	end
end

function NP:SearchNameplateByIconName(raidIcon)
	for frame in pairs(self.VisiblePlates) do
		self:CheckRaidIcon(frame)
		if frame.RaidIcon:IsShown() and (frame.RaidIconType == raidIcon) then
			return frame
		end
	end
end

function NP:SearchForFrame(guid, raidIcon, name)
	local frame
	if guid then frame = self:SearchNameplateByGUID(guid) end
	if (not frame) and name then frame = self:SearchNameplateByName(name) end
	if (not frame) and raidIcon then frame = self:SearchNameplateByIconName(raidIcon) end

	return frame
end

function NP:UpdateCVars()
	SetCVar("ShowClassColorInNameplate", "1")
	-- Keep the default nameplate castbar enabled: we use it as the trigger source
	-- for the ElvUI castbar (patched client shows it under all casting nameplates).
	SetCVar("showVKeyCastbar", "1")
	-- The native control and SUI's shared block own this CVar. A style refresh
	-- must not restore a stale profile value over the user's current selection.
	self.db.motionType = GetCVar("nameplateAllowOverlap") == "1" and "OVERLAP" or "STACKED"
end

local function CopySettings(from, to)
	for setting, value in pairs(from) do
		if type(value) == "table" and to[setting] ~= nil then
			CopySettings(from[setting], to[setting])
		else
			if to[setting] ~= nil then
				to[setting] = from[setting]
			end
		end
	end
end

function NP:ResetSettings(unit)
	CopySettings(P.nameplates.units[unit], self.db.units[unit])
end

function NP:CopySettings(from, to)
	if from == to then return end

	CopySettings(self.db.units[from], self.db.units[to])
end

function NP:PLAYER_ENTERING_WORLD()
	self:CacheGroupUnits()
	twipe(self.Healers)
	local now = GetTime()
	for guid, info in pairs(self.GUIDList) do
		if info.seenAt and now - info.seenAt > 600
			and not (info.active and info.active.guid == guid and info.active:IsShown()) then
			self.GUIDList[guid] = nil
		end
	end
	local inInstance, instanceType = IsInInstance()
	if inInstance and (instanceType == "pvp") and self.db.units.ENEMY_PLAYER.markHealers then
		self:RegisterEvent("UPDATE_BATTLEFIELD_SCORE", "CheckBGHealers")
		if not self.CheckHealerTimer then
			self.CheckHealerTimer = self:ScheduleRepeatingTimer("CheckBGHealers", 3)
		end
	else
		self:UnregisterEvent("UPDATE_BATTLEFIELD_SCORE")
		if self.CheckHealerTimer then
			self:CancelTimer(self.CheckHealerTimer)
			self.CheckHealerTimer = nil;
		end
	end
end

function NP:UNIT_FACTION(_, unit)
	if not IsNamePlatesRuntimeActive() or not unit then return end
	if match(unit, "^raid%d+$") or match(unit, "^party%d+$") then
		-- A recycled WorldFrame child need not change the child count. Rescan
		-- once next tick, without changing either visibility CVar.
		lastChildern = 0
	end
end

function NP:PLAYER_TARGET_CHANGED()
	hasTarget = not not UnitExists("target")
	if not hasTarget and IsNamePlatesRuntimeActive() then
		self:ForEachVisiblePlate("SetTargetFrame", nil, true)
	end
end

function NP:UPDATE_MOUSEOVER_UNIT()
	if not UnitIsUnit("mouseover", "player") and UnitIsPlayer("mouseover") then
		local name = UnitName("mouseover")
		local guid = UnitGUID("mouseover")
		local unitType = self:GetUnitTypeFromUnit("mouseover")
		for frame in pairs(self.VisiblePlates) do
			if frame.UnitName == name and frame.UnitType == unitType then
				if not self.GUIDList[guid] then
					self.GUIDList[guid] = {name = name, unitType = frame.UnitType, seenAt = GetTime(), active = frame}
					self.OnShow(frame:GetParent(), nil, true)
					break
				end
			end
		end
	end
end

function NP:NAME_PLATE_UNIT_ADDED(_, unit)
	if not unit or not UnitExists(unit) or not SarychUI.Compatibility:IsAwesomeWotlkEnabled() then
		return
	end

	local function BindVisiblePlate()
		if not IsNamePlatesRuntimeActive() or not SarychUI.Compatibility:IsAwesomeWotlkEnabled() then return false end
		if not UnitExists(unit) then return false end
		local root = SarychUI.NameplateProvider:GetNamePlateForUnit(unit)
		local frame = root and root.UnitFrame
		if not frame or not root:IsShown() or not frame.UnitType then return false end
		if not self:BindNameplateUnit(frame, unit) then return false end

		frame.UnitClass = self:UnitClass(frame, frame.UnitType)
		self:Update_Name(frame, true)
		self:Update_HealthColor(frame)
		self:RegisterEvents(frame)
		if _G.sarPlatesAuras_OnNonAwesomePlate then
			_G.sarPlatesAuras_OnNonAwesomePlate(root)
		end
		return true
	end

	-- Depending on event order ElvUI may construct the UnitFrame one frame later.
	if not BindVisiblePlate() and SuiTimer and SuiTimer.After then
		SuiTimer.After(0, BindVisiblePlate)
	end
end

function NP:PLAYER_FOCUS_CHANGED()
    local oldName = self.NameByUnit.focus
    if oldName and self.UnitByName[oldName] == "focus" then self.UnitByName[oldName] = nil end
    self.NameByUnit.focus = nil
	local unitName = oldName

	if UnitIsPlayer("focus") and not UnitIsUnit("focus", "player") then
		local name = UnitName("focus")
		local guid = UnitGUID("focus")

		self.UnitByName[name] = "focus"
		self.NameByUnit.focus = name

		if not self.GUIDList[guid] then
			self.GUIDList[guid] = {name = name, unitType = self:GetUnitTypeFromUnit("focus"), seenAt = GetTime()}
		end

		unitName = name
	end

	if not unitName then
		return
	end

	for frame in pairs(self.VisiblePlates) do
		if frame.UnitName == unitName or frame.UnitName == oldName then
			self:UpdateAllFrame(frame, nil, true)
		end
	end
end

function NP:UNIT_COMBO_POINTS(_, unit)
	if unit == "player" or unit == "vehicle" then
		self:ForEachVisiblePlate("Update_CPoints")
	end
end

function NP:PLAYER_REGEN_DISABLED()
	if self.db.showFriendlyCombat == "TOGGLE_ON" then
		SetCVar("nameplateShowFriends", 1)
	elseif self.db.showFriendlyCombat == "TOGGLE_OFF" then
		SetCVar("nameplateShowFriends", 0)
	end

	if self.db.showEnemyCombat == "TOGGLE_ON" then
		SetCVar("nameplateShowEnemies", 1)
	elseif self.db.showEnemyCombat == "TOGGLE_OFF" then
		SetCVar("nameplateShowEnemies", 0)
	end

	NP:ForEachVisiblePlate("StyleFilterUpdate", "PLAYER_REGEN_DISABLED")
end

function NP:PLAYER_REGEN_ENABLED()
	if next(self.ResizeQueue) then
		for frame in pairs(self.ResizeQueue) do
			self:SetSize(frame)
		end
	end

	if self.db.showFriendlyCombat == "TOGGLE_ON" then
		SetCVar("nameplateShowFriends", 0)
	elseif self.db.showFriendlyCombat == "TOGGLE_OFF" then
		SetCVar("nameplateShowFriends", 1)
	end

	if self.db.showEnemyCombat == "TOGGLE_ON" then
		SetCVar("nameplateShowEnemies", 0)
	elseif self.db.showEnemyCombat == "TOGGLE_OFF" then
		SetCVar("nameplateShowEnemies", 1)
	end

	NP:ForEachVisiblePlate("StyleFilterUpdate", "PLAYER_REGEN_ENABLED")
end

function NP:UNIT_HEALTH(_, unit)
	if unit ~= "player" then return end
	NP:ForEachVisiblePlate("StyleFilterUpdate", "UNIT_HEALTH")
end

function NP:UNIT_MANA(_, unit)
	if unit ~= "player" then return end
	NP:ForEachVisiblePlate("StyleFilterUpdate", "UNIT_MANA")
end

function NP:UNIT_ENERGY(_, unit)
	if unit ~= "player" then return end
	NP:ForEachVisiblePlate("StyleFilterUpdate", "UNIT_ENERGY")
end

function NP:UNIT_FOCUS(_, unit)
	if unit ~= "player" then return end
	NP:ForEachVisiblePlate("StyleFilterUpdate", "UNIT_FOCUS")
end

function NP:UNIT_RAGE(_, unit)
	if unit ~= "player" then return end
	NP:ForEachVisiblePlate("StyleFilterUpdate", "UNIT_RAGE")
end

function NP:SPELL_UPDATE_COOLDOWN(...)
	NP:ForEachVisiblePlate("StyleFilterUpdate", "SPELL_UPDATE_COOLDOWN")
end

function NP:PLAYER_UPDATE_RESTING()
	NP:ForEachVisiblePlate("StyleFilterUpdate", "PLAYER_UPDATE_RESTING")
end

function NP:RAID_TARGET_UPDATE()
	for frame in pairs(self.VisiblePlates) do
		NP:CheckRaidIcon(frame)
		NP:StyleFilterUpdate(frame, "RAID_TARGET_UPDATE")
	end
end

function NP:CacheArenaUnits()
	twipe(self.ENEMY_PLAYER)
	twipe(self.ENEMY_NPC)

	for i = 1, 5 do
		if UnitExists("arena"..i) then
			local unit = format("arena%d", i)
			self.ENEMY_PLAYER[UnitName(unit)] = unit
		end
		if UnitExists("arenapet"..i) then
			local unit = format("arenapet%d", i)
			self.ENEMY_NPC[UnitName(unit)] = unit
		end
	end
end

function NP:CacheGroupUnits()
	twipe(self.FRIENDLY_PLAYER)
	-- A roster name is not an identity in a battleground or arena.
	local instance = select(2, IsInInstance())
	self.groupPlateUnits = (instance == "raid" or instance == "party") and self.FRIENDLY_PLAYER or nil
	self.ambiguousRosterNames = {}
	local function AddMember(unit)
		local name, realm = UnitName(unit)
		if not name then return end
		if self.FRIENDLY_PLAYER[name] then self.ambiguousRosterNames[name] = true end
		self.FRIENDLY_PLAYER[name] = unit
		if realm and realm ~= "" then self.FRIENDLY_PLAYER[name .. "-" .. realm] = unit end
	end

	if GetNumRaidMembers() > 0 then
		for i = 1, 40 do
			if UnitExists("raid"..i) then
				local unit = format("raid%d", i)
				AddMember(unit)
			end
		end
	elseif GetNumPartyMembers() > 0 then
		for i = 1, 5 do
			if UnitExists("party"..i) then
				local unit = format("party%d", i)
				AddMember(unit)
			end
		end
	end
end

function NP:CacheGroupPetUnits()
	twipe(self.FRIENDLY_NPC)
	twipe(self.ENEMY_NPC)

	for i = 1, 5 do
		if UnitExists("arenapet"..i) then
			local unit = format("arenapet%d", i)
			self.ENEMY_NPC[UnitName(unit)] = unit
		end
	end
	if GetNumRaidMembers() > 0 then
		for i = 1, 40 do
			if UnitExists("raidpet"..i) then
				local unit = format("raidpet%d", i)
				self.FRIENDLY_NPC[UnitName(unit)] = unit
			end
		end
	elseif GetNumPartyMembers() > 0 then
		for i = 1, 5 do
			if UnitExists("partypet"..i) then
				local unit = format("partypet%d", i)
				self.FRIENDLY_NPC[UnitName(unit)] = unit
			end
		end
	end
end

function NP:TogleTestFrame(unitType)
	local unitFrame = ENP_Test.UnitFrame
	if not ENP_Test:IsShown() or unitFrame.UnitType ~= unitType then
		if unitType == "ENEMY_NPC" then
			unitFrame.oldHealthBar:SetStatusBarColor(1, 0, 0)
		elseif unitType == "FRIENDLY_NPC" then
			unitFrame.oldHealthBar:SetStatusBarColor(0, 1, 0)
		elseif unitType == "FRIENDLY_PLAYER" then
			unitFrame.oldHealthBar:SetStatusBarColor(0, 0, 1)
		else
			local color = RAID_CLASS_COLORS[E.myclass]
			unitFrame.oldHealthBar:SetStatusBarColor(color.r, color.g, color.b)
		end

		local maxHealth = UnitHealthMax("player")
		unitFrame.oldHealthBar:SetMinMaxValues(0, maxHealth)
		unitFrame.oldHealthBar:SetValue(random(1, maxHealth))

		unitFrame.oldName:SetText(L[unitType])
		unitFrame.oldLevel:SetText(E.mylevel)
		unitFrame.Buffs.forceShow = true
		unitFrame.Debuffs.forceShow = true
		unitFrame.RaidIcon:SetTexture([[Interface\TargetingFrame\UI-RaidTargetingIcons]])
		SetRaidTargetIconTexture(unitFrame.RaidIcon, random(1, 8))
		unitFrame.RaidIcon:Show()

		if not ENP_Test:IsShown() then
			ENP_Test:Show()
		end

		self:UpdateAllFrame(unitFrame, true, true)
	else
		ENP_Test:Hide()
	end
end

function NP:Initialize()
	self.db = E.db.nameplates

	if E.private.nameplates.enable ~= true then return end
	self.Initialized = true
	hasTarget = not not UnitExists("target")

	self:EnsureNameAbbreviationDefaults()

	--Add metatable to all our StyleFilters so they can grab default values if missing
	self:StyleFilterInitialize()

	--Populate `NP.StyleFilterEvents` with events Style Filters will be using and sort the filters based on priority.
	self:StyleFilterConfigure()

	self.levelStep = 2

	self:UpdateCVars()

	if not self.TestFrame then
	local ENP_Test = CreateFrame("Button", "ENP_Test")
	self.TestFrame = ENP_Test
	ENP_Test:Point("BOTTOM", UIParent, "BOTTOM", 0, 250)
	ENP_Test:SetMovable(true)
	ENP_Test:RegisterForDrag("LeftButton", "RightButton")
	ENP_Test:SetScript("OnDragStart", function() ENP_Test:StartMoving() end)
	ENP_Test:SetScript("OnDragStop", function() ENP_Test:StopMovingOrSizing() end)

	CreateFrame("StatusBar", nil, ENP_Test)
	CreateFrame("StatusBar", nil, ENP_Test)

	for i = 1, 11 do
		if i == 7 or i == 8 then
			ENP_Test:CreateFontString(nil, "OVERLAY", "GameFontNormal"):SetText("Empty")
		else
			ENP_Test:CreateTexture():Hide()
		end
	end

	self:StyleFrame(ENP_Test, true)
	self:OnCreated(ENP_Test)
	local castbar = ENP_Test.UnitFrame.CastBar
	castbar.__ENPTest = true
	castbar:SetParent(ENP_Test.UnitFrame.Health)
	castbar.Hide = castbar.Show
	castbar:Show()
	castbar.Name:SetText("Casting")
	castbar.Time:SetText("3.1")
	castbar.Icon.texture:SetTexture([[Interface\Icons\Spell_Holy_Penance]])
	castbar:SetStatusBarColor(self.db.colors.castColor.r, self.db.colors.castColor.g, self.db.colors.castColor.b)
	ENP_Test:Hide()
	else
		local castbar = self.TestFrame.UnitFrame.CastBar
		castbar:SetStatusBarColor(self.db.colors.castColor.r, self.db.colors.castColor.g, self.db.colors.castColor.b)
	end

	if not self.Frame then
		self.Frame = CreateFrame("Frame")
	end
	self.Frame:SetScript("OnUpdate", self.OnUpdate)

	self:RegisterEvent("PLAYER_ENTERING_WORLD")
	self:RegisterEvent("PLAYER_REGEN_ENABLED")
	self:RegisterEvent("PLAYER_REGEN_DISABLED")
	self:RegisterEvent("PLAYER_LOGOUT", self.StyleFilterClearDefaults)
	self:RegisterEvent("PLAYER_TARGET_CHANGED")
	self:RegisterEvent("PLAYER_FOCUS_CHANGED")
	self:RegisterEvent("PLAYER_UPDATE_RESTING")
	self:RegisterEvent("SPELL_UPDATE_COOLDOWN")
	self:RegisterEvent("RAID_TARGET_UPDATE")
	self:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
	if SarychUI.Compatibility:IsAwesomeWotlkEnabled() then
		self:RegisterEvent("NAME_PLATE_UNIT_ADDED")
	end
	SarychUI.NameplateProvider:Subscribe("elvui_nameplates", function(enabled)
		self:RefreshNativeNameplateAPI()
		if enabled and IsNamePlatesRuntimeActive() then
			self:RegisterEvent("NAME_PLATE_UNIT_ADDED")
			for _, root in pairs(SarychUI.NameplateProvider:GetNamePlates()) do
				self:NAME_PLATE_UNIT_ADDED(nil, root.namePlateUnitToken or root.unit)
			end
		else
			self:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
		end
	end)
	self:RegisterEvent("UNIT_COMBO_POINTS")
	self:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
	self:RegisterEvent("UNIT_HEALTH")
	self:RegisterEvent("UNIT_MANA")
	self:RegisterEvent("UNIT_ENERGY")
	self:RegisterEvent("UNIT_FOCUS")
	self:RegisterEvent("UNIT_RAGE")

	-- Arena & Arena Pets
	self:CacheArenaUnits()
	self:RegisterEvent("ARENA_OPPONENT_UPDATE", "CacheArenaUnits")
	-- Group
	self:CacheGroupUnits()
	self:RegisterEvent("PARTY_MEMBERS_CHANGED", "CacheGroupUnits")
	self:RegisterEvent("RAID_ROSTER_UPDATE", "CacheGroupUnits")
	self:RegisterEvent("UNIT_FACTION")
	-- Group Pets
	self:CacheGroupPetUnits()
	self:RegisterEvent("UNIT_NAME_UPDATE", "CacheGroupPetUnits")

	-- Aura tracking (LibAuraInfo callbacks) removed: this addon never shows auras.
	-- Hooks survive runtime toggles, so shown plates need their state restored.
	for plate in pairs(self.CreatedPlates) do
		if plate:IsShown() and plate.UnitFrame then
			self.OnShow(plate, true)
		end
	end
	self:PLAYER_ENTERING_WORLD()
end

local function InitializeCallback()
	NP:Initialize()
end

E:RegisterModule(NP:GetName(), InitializeCallback)
