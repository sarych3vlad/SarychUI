local SuiTimer = select(2, ...).Compat.Timer
local AuraTracking = SarychUI.AuraTracking
local UnitBuff, UnitDebuff = AuraTracking.UnitBuff, AuraTracking.UnitDebuff
local function GetActiveProfileMode()
	local mode = SarychUI and SarychUI.GetNameplateMode and SarychUI:GetNameplateMode() or "classic"
	return (mode == "elvui" or mode == "legion") and mode or "classic"
end

local function GetActiveDisplayProfile()
	local mode = GetActiveProfileMode()
	local db = SarychUI and SarychUI.db and SarychUI.db.profile
		and SarychUI.db.profile.modules and SarychUI.db.profile.modules.plates_auras

	-- Fallback nameplates can be painted before plates_auras:Initialize runs. Read
	-- the AceDB profile directly first so this early paint gets the same display
	-- scale as the normal Awesome path.
	if db and db.profiles and db.profiles[mode] then
		return db.profiles[mode], "db"
	end

	local mod = SarychUI and SarychUI:GetModule("plates_auras", true)
	if mod and mod.GetActiveDisplayProfile then
		local profile = mod:GetActiveDisplayProfile()
		if profile then return profile, "module" end
	end

	local defaults = SarychUI and SarychUI.defaults and SarychUI.defaults.profile
		and SarychUI.defaults.profile.modules and SarychUI.defaults.profile.modules.plates_auras
	if defaults and defaults.profiles then
		return defaults.profiles[mode] or defaults.profiles.classic, "defaults"
	end
	return nil
end

local function GetPlayerIconSpacing()
	local spacing = _G.PLAYER_ICON_SPACING
	if spacing == nil then
		local profile = GetActiveDisplayProfile()
		if profile and profile.layout and profile.layout.player then
			spacing = profile.layout.player.spacing
		end
	end
	return tonumber(spacing) or 2
end

local function UsesElvUILayout()
	local layout = SarychUI and SarychUI.PlatesAurasElvUI
	return layout and layout.IsActive and layout.IsActive()
end

local function GetAuraDisplayScale()
	local mode = GetActiveProfileMode()
	local profile, profileSource = GetActiveDisplayProfile()
	local scale = profile and profile.display and tonumber(profile.display.scale)
	local db = SarychUI and SarychUI.db and SarychUI.db.profile
		and SarychUI.db.profile.modules and SarychUI.db.profile.modules.plates_auras
	-- Cover an aura paint that happens just before module:EnsureProfiles can run
	-- the v7 migration. ApplySettings will persist the same 0.8 moments later.
	if mode == "elvui" and profileSource == "db" and scale == 1
		and (tonumber(db and db.profileVersion) or 0) < 7 then
		return 0.8, "legacy-v7"
	end
	if scale and profileSource ~= "defaults" then
		return scale, profileSource
	end

	if _G.SAR_PLATES_AURAS_DISPLAY_MODE == mode then
		scale = tonumber(_G.SAR_PLATES_AURAS_DISPLAY_SCALE)
		if scale then
			return scale, "cache"
		end
	end

	if scale then
		return scale, profileSource or "profile"
	end

	-- This mirrors src/foundation/configuration/defaults.lua. It is intentionally the final ElvUI
	-- fallback for the tiny window before AceDB and the module are available.
	if mode == "elvui" or UsesElvUILayout() then
		return 0.8, "elvui-default"
	end
	return 1, "classic-default"
end

_G.sarPlatesAuras_GetDisplayScale = GetAuraDisplayScale

local function LegionAuraModule()
    if SarychUI.GetNameplateMode and SarychUI:GetNameplateMode()=="legion" then
        return SarychUI:GetModule("health_indicators",true)
    end
end

local function AuraContainerScale(baseScale)
    local hi=LegionAuraModule()
    return (baseScale or 1)*(hi and hi.GetLegionAuraScale and hi:GetLegionAuraScale() or 1)
end

local function GetAuraContainerParent(namePlate)
    if namePlate and namePlate._suiPetIconAnchor then
        return namePlate._suiPetIconAnchor
    end
	-- Classic scale moves Blizzard art onto plate._suiClassicVisual. Keep SUI
	-- aura containers on that wrapper so they follow the same scale. ElvUI
	-- plates stay on the WorldFrame root (not UnitFrame) for a stable scale chain.
	if namePlate and namePlate._suiClassicVisual then
		return namePlate._suiClassicVisual
	end
	local hi = SarychUI and SarychUI.GetModule and SarychUI:GetModule("health_indicators", true)
	local visual = hi and hi.GetClassicPlateVisual and hi:GetClassicPlateVisual(namePlate)
	if visual then
		return visual
	end
	return namePlate
end

local function GetPetAuraLift(namePlate)
    return namePlate._suiPetIconAnchor and 12 or 0
end

local function AnchorCenterAuras(namePlate, y)
    local container = namePlate.centerContainer
    local hi=LegionAuraModule()
    if hi and hi.AnchorLegionAuras and hi:AnchorLegionAuras(namePlate,container,"center",0,y) then return end
    local layout = SarychUI.PlatesAurasElvUI
    if layout and layout.AnchorCenterToIcon and layout.AnchorCenterToIcon(container, namePlate, 0, y) then return end
    container:ClearAllPoints()
    local anchor = GetAuraContainerParent(namePlate)
    y = y + GetPetAuraLift(namePlate)
    if layout and layout.AboveComboY then y = layout.AboveComboY(container, namePlate, anchor, "CENTER", "TOP", y) end
    container:SetPoint("CENTER", anchor, "TOP", 0, y)
end

local function AnchorRightAuras(namePlate, x, y)
    local container = namePlate.mobilityContainer
    local hi=LegionAuraModule()
    if hi and hi.AnchorLegionAuras and hi:AnchorLegionAuras(namePlate,container,"right",x,y) then return end
    local layout = SarychUI.PlatesAurasElvUI
    if layout and layout.AnchorRightToIcon and layout.AnchorRightToIcon(container, namePlate) then return end
    container:ClearAllPoints()
    container:SetPoint("LEFT", GetAuraContainerParent(namePlate), "RIGHT", x or 0, y or 0)
end

-- Move existing auras immediately when a classic plate enters/leaves pet-icon
-- mode. New containers use the same parent resolver during their creation.
_G.sarPlatesAuras_RefreshContainerParent = function(namePlate)
    local parent = GetAuraContainerParent(namePlate)
    local lift = GetPetAuraLift(namePlate)
    local previousLift = namePlate._suiPetAuraLift or 0
    namePlate._suiPetAuraLift = lift
    for _, key in ipairs({"centerContainer", "mobilityContainer", "playerFrame"}) do
        local container = namePlate[key]
        if container and container:GetParent() ~= parent then
            local oldParent = container:GetParent()
            local points = {}
            for i = 1, container:GetNumPoints() do
                local point, relative, relativePoint, x, y = container:GetPoint(i)
                if key == "centerContainer" and relative == oldParent then
                    y = y + lift - previousLift
                end
                points[i] = {point, relative == oldParent and parent or relative, relativePoint, x, y}
            end
            container:SetParent(parent)
            container:ClearAllPoints()
            for _, point in ipairs(points) do container:SetPoint(unpack(point)) end
        end
    end
    if namePlate.mobilityContainer and not namePlate.UnitFrame then
        AnchorRightAuras(namePlate, RightX, RightY)
    end
end

local function ApplyAuraContainerScale(namePlate, container, slotName, baseScale)
	if UsesElvUILayout() and slotName then
		local layout = SarychUI.PlatesAurasElvUI
		if layout and layout.ApplyContainerResponsiveScale then
			layout.ApplyContainerResponsiveScale(namePlate, container, slotName, baseScale)
			return
		end
	end
	if container then
		container:SetScale(AuraContainerScale(baseScale))
	end
end

local legionAuraSlots={"centerContainer","mobilityContainer","playerFrame"}
_G.sarPlatesAuras_RefreshLegionScale=function(plate)
    if not LegionAuraModule() then return end
    local scale=AuraContainerScale(GetAuraDisplayScale())
    local changed=false
    for _,key in ipairs(legionAuraSlots) do
        local frame=plate[key]
        if frame and math.abs(frame:GetScale()-scale)>.00001 then frame:SetScale(scale);changed=true end
    end
    if changed then
        local center,right=plate.centerContainer,plate.mobilityContainer
        if center and center._suiLegionAuraY then AnchorCenterAuras(plate,center._suiLegionAuraY) end
        if right then AnchorRightAuras(plate,right._suiLegionAuraX or RightX,right._suiLegionAuraY or RightY) end
    end
end

local function HasVisiblePlayerIcons(namePlate)
	if not namePlate or not namePlate.playerFrame or not namePlate.playerFrame.auraIcons then
		return false
	end

	for _, auraFrame in ipairs(namePlate.playerFrame.auraIcons) do
		if auraFrame and auraFrame.icon and auraFrame.icon:IsShown() then
			return true
		end
	end

	return false
end

function _G.sarPlatesAuras_HasVisiblePlayerIcons(namePlate)
	return HasVisiblePlayerIcons(namePlate)
end

-- Compatibility helper for explicit callers. The client owns this setting;
-- loading or applying the aura module must not replace the user's distance.
function _G.sarPlatesAuras_SetNameplateDistance(value)
	if value ~= nil and SarychUI.Compatibility:IsAwesomeWotlkEnabled() then
		return SarychUI.NativeAPI:WriteCVar("nameplateDistance", value)
	end
	return false
end

-- Distance remains unchanged on startup, reload and profile application.

local removedPlates = {}
local tinsert = table.insert
local tsort = table.sort
local floor, ceil = math.floor, math.ceil
local COOLDOWN_TEXT_UPDATE_INTERVAL = 0.10

-- Get LibNameplates-1.0 for fallback when AwesomeWotlk is disabled
local LibNameplates = LibStub("LibNameplates-1.0", true)
-- LibAuraInfo: combat-log aura feed for non-Awesome (same SPELL_DATA / UpdateAuras path)
local LibAuraInfo = LibStub("LibAuraInfo-1.0", true)

-- Keep the observed ID in the aura cache. Only the display rule is shared.
local function GetSpellData(spellId)
    if not spellId then return end
    local aliases = _G.sarPlatesAuras_SpellAliases
    local ranks = SarychUI.PlatePlayerRankAliases
    local id = (aliases and aliases[spellId]) or (ranks and ranks[spellId]) or spellId
    return SPELL_DATA and SPELL_DATA[id], id
end

_G.sarPlatesAuras_GetSpellData = GetSpellData
_G.sarPlatesAuras_IsRegisteredSpell = function(spellId)
    local entry, id = GetSpellData(spellId)
    if not id then return false end
    if entry then return true end
    -- Discovery must also respect removed built-ins and saved exclusions.
    local catalog = SarychUI.Data and SarychUI.Data.AuraTracking
    local record = catalog and catalog.records and catalog.records[id]
    if record and record.nameplates then return true end
    local profile = SarychUI.db and SarychUI.db.profile
    local db = profile and profile.modules and profile.modules.plates_auras
    return db and db.spells and db.spells[id] ~= nil or false
end

local function UseAwesomeWotlk()
	return SarychUI.Compatibility:IsAwesomeWotlkEnabled()
end
_G.sarPlatesAuras_UseAwesomeWotlk = UseAwesomeWotlk

local function IsTestModeEnabled()
	local db = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules.plates_auras
	if db and db.testModeEnabled then
		return true
	end
	return _G.SarPlatesAurasTest and _G.SarPlatesAurasTest.testTimer ~= nil
end

-- LibNameplates may fire UnitFrame (ENP fakePlate); UpdateAuras needs the WorldFrame root.
local function NormalizeRootPlate(plate)
	if not plate then
		return nil
	end
	if plate.UnitFrame then
		return plate
	end
	if LibNameplates and LibNameplates.realPlate and LibNameplates.realPlate[plate] then
		return LibNameplates.realPlate[plate]
	end
	local parent = plate.GetParent and plate:GetParent()
	if parent and parent.UnitFrame == plate then
		return parent
	end
	return plate
end

-- Helper function to get nameplate for unit (works with C_NamePlate or LibNameplates)
local function GetNamePlateForUnit(unitId)
	if not unitId then return nil end

	if UseAwesomeWotlk() then
		if SarychUI.NameplateProvider:IsAvailable() then
			return SarychUI.NameplateProvider:GetNamePlateForUnit(unitId)
		end
		return nil
	end

	-- Non-Awesome: PlateBuffs bridge owns plate lookup. Prefer exact GUID, never name for NPCs.
	local guid = UnitGUID(unitId)
	if not guid or not LibNameplates then
		return nil
	end
	local plate = LibNameplates:GetNameplateByGUID(guid)
	if plate then
		return NormalizeRootPlate(plate)
	end
	if UnitIsUnit and UnitIsUnit(unitId, "target") and LibNameplates.GetTargetNameplate then
		return NormalizeRootPlate(LibNameplates:GetTargetNameplate())
	end
	return nil
end

-- Defined after the glow/text helpers. Nameplates can be recycled through the
-- fallback bridge, so every hide path must clear the whole aura state rather
-- than only hiding its texture.
local ResetAuraFrame

local function HidePlateAuras(plate)
	if plate then
		plate._suiAuraPaintRequest = nil
		local scheduler = SarychUI and SarychUI.UpdateScheduler
		if scheduler and scheduler.CancelQueued then scheduler:CancelQueued(plate) end
	end
	if not plate then return end
	plate = NormalizeRootPlate(plate) or plate
	if plate.controlFrame then
		ResetAuraFrame(plate.controlFrame, false)
	end
	if plate.secondControlFrame then ResetAuraFrame(plate.secondControlFrame, false) end
	if plate.castFrame then
		ResetAuraFrame(plate.castFrame, false)
	end
	if plate.mobilityFrame then
		ResetAuraFrame(plate.mobilityFrame, false)
	end
	if plate.otherFrame then
		ResetAuraFrame(plate.otherFrame, false)
	end
	if plate.playerFrame and plate.playerFrame.auraIcons then
		for i = 1, #plate.playerFrame.auraIcons do
			local auraFrame = plate.playerFrame.auraIcons[i]
			if auraFrame then
				ResetAuraFrame(auraFrame, true)
			end
		end
	end
	if plate._sarAuraGUID then removedPlates[plate._sarAuraGUID] = GetTime() end
	plate._sarLastAuraGUID = plate._sarAuraGUID or plate._sarLastAuraGUID
	plate._sarAuraGUID = nil
end
_G.sarPlatesAuras_HidePlateAuras = HidePlateAuras

-- Settings/layout consumers share the same active roots as live aura/GCD work.
local function GetAllNamePlates()
    local nameplates = {}
    local visibility = SarychUI and SarychUI.NameplateVisibility
    if visibility and visibility.IterateVisible then
        for root in visibility:IterateVisible() do nameplates[#nameplates + 1] = root end
    end
    return nameplates
end

-- Expose GetAllNamePlates globally for module.lua
_G.sarPlatesAuras_GetAllNamePlates = GetAllNamePlates

local frame = CreateFrame("Frame")

local namePlates = {}
local guidToUnitIdMap = {}
-- Cache auras by GUID (like PlateBuffs does)
local guidAuras = {}
local spareAuraSnapshots = {}
local snapshotFreeEntries = setmetatable({}, { __mode = "k" })
local snapshotsInUse = setmetatable({}, { __mode = "k" })

local function RecycleSnapshot(snapshot)
    local free = snapshotFreeEntries[snapshot]
    if not free then free = {}; snapshotFreeEntries[snapshot] = free end
    for spellID, entry in pairs(snapshot) do
        snapshot[spellID] = nil
        free[#free + 1] = entry
    end
    return free
end
local stanceIDs = { [71]=true, [2457]=true, [2458]=true }
local guidStances = {}
local guidCacheSeenAt = {}
local function FindVisibleAuraPlate(guid, name, unit)
	local visibility = SarychUI and SarychUI.NameplateVisibility
	if visibility and visibility.FindVisible then return visibility:FindVisible(guid, name, unit) end
	local plate = unit and GetNamePlateForUnit(unit)
	if not plate and LibNameplates and LibNameplates.GetNameplateByGUID then
		plate = NormalizeRootPlate(LibNameplates:GetNameplateByGUID(guid))
	end
	if plate and plate.IsShown and plate:IsShown() and not (visibility and visibility:IsHidden(plate)) then return plate, unit end
end
_G.sarPlatesAuras_MarkRemovedGUID = function(guid)
	if guid then removedPlates[guid] = GetTime() end
end
_G.sarPlatesAuras_ClearCache = function()
	wipe(namePlates)
	wipe(guidToUnitIdMap)
	wipe(guidAuras)
	wipe(spareAuraSnapshots)
	wipe(snapshotFreeEntries)
	wipe(snapshotsInUse)
	wipe(guidStances)
	wipe(guidCacheSeenAt)
	wipe(removedPlates)
end
-- LibAuraInfo callback owner (PlateBuffs-style CLEU path)
local libAuraOwner = {}
local libAuraInfoRegistered = false

-- Forward declare helpers used by LibNameplates / CLEU paths
local FindAllAuras
local UpdatePlateByGUID
local CollectUnitInfo

-- Repaint a known GUID through the active backend; fallback identity lives in pb_bridge.lua.
UpdatePlateByGUID = function(guid)
	if not guid then return false end
	if UseAwesomeWotlk() then
		local unit = guidToUnitIdMap[guid]
		if unit and UnitGUID(unit) == guid then
			local plate = GetNamePlateForUnit(unit)
			if plate and plate:IsShown() then
				local update = _G.sarPlatesAuras_QueueUpdate or _G.UpdateAuras
				update(plate, unit, guid)
				return true
			end
		end
		return false
	end
	if _G.sarPlatesAuras_PB_ForceNameplateUpdate then
		_G.sarPlatesAuras_PB_ForceNameplateUpdate(guid)
		return true
	end
	return false
end

CollectUnitInfo = function(unitId)
	if UseAwesomeWotlk() then
		return
	end
	if _G.sarPlatesAuras_PB_CollectUnitInfo then
		_G.sarPlatesAuras_PB_CollectUnitInfo(unitId)
	end
end

_G.sarPlatesAuras_UpdatePlateByGUID = UpdatePlateByGUID
_G.sarPlatesAuras_CollectUnitInfo = CollectUnitInfo
_G.sarPlatesAuras_HasGuidAuras = function(guid)
	return guid and guidAuras[guid] ~= nil
end

-- One mapping for the live slots, spell editor and discovery fallback.
local categories = {
    control={"cc"}, cast={"silence","interrupts"}, player={"other"},
    mobility={"snare","roots"}, other={"immunities","buffs_defensive","buffs_offensive","buffs_other","disarm"},
}
local categoryByType = {}
for group, types in pairs(categories) do
    for _, kind in ipairs(types) do categoryByType[kind] = group end
end
SarychUI.PlatesAuraCategories = categories
SarychUI.PlateAuraGroupByType = categoryByType
function SarychUI.IsPlateAuraGroupEnabled(group)
    if not group or group == "player" then return true end
    local profile = SarychUI.db and SarychUI.db.profile
    local db = profile and profile.modules and profile.modules.plates_auras
    return not (db and db.disabledGroups and db.disabledGroups[group])
end

-- Keep the registered data (including per-spell permissions and styling) intact.
function SarychUI.PlateAuraDisplayType(kind)
    if SarychUI.IsPlateAuraGroupEnabled(categoryByType[kind]) then return kind end
    return "other"
end

-- Native scans and GUID events normalize our caster to "player" at collection.
-- Filter before ranking, keeping the shared snapshot intact for switching back.
local function NextOwnAura(auras, id)
    local aura
    repeat
        id, aura = next(auras, id)
    until not id or aura.caster == "player"
    return id, aura
end

local function DisplayAuras(auras)
    local profile = SarychUI.db and SarychUI.db.profile
    local db = profile and profile.modules and profile.modules.plates_auras
    if db and db.onlyMyAuras == true then return NextOwnAura, auras, nil end
    return pairs(auras)
end

-- Discovery checks the caster here, including when painting cached entries.
-- The other-auras list must not apply a second player-only check afterwards.
local unregisteredPlayerDebuff={type="other",priority=100,enabled=true,allowFromOthers=true}
local function GetAuraSpellData(spellId,caster,isDebuff)
    local configured=GetSpellData(spellId)
    if configured then
        if configured.enabled == false then return nil end
        return configured
    end
    if isDebuff~=true then return end
    local profile=SarychUI.db and SarychUI.db.profile
    local db=profile and profile.modules and profile.modules.plates_auras
    if not db or db.showUnregisteredDebuffs~=true then return end
    if db.unregisteredDebuffsFromOthers~=true and not AuraTracking:IsPlayerSource(caster) then return end
    if _G.sarPlatesAuras_IsRegisteredSpell and _G.sarPlatesAuras_IsRegisteredSpell(spellId) then return end
    return unregisteredPlayerDebuff
end

local function MakeAuraEntry(spellId, iconTexture, stackCount, duration, expirationTime, caster, debuffType, isDebuff, entry)
	local spellInfo = GetAuraSpellData(spellId,caster,isDebuff)
	if not spellInfo or spellInfo.enabled == false then
		return nil
	end
	entry = entry or {}
	entry.iconTexture, entry.duration, entry.expirationTime = iconTexture, duration or 0, expirationTime or 0
	entry.stackCount = stackCount or 0
	-- Writing nil to absent keys can rehash a full Lua 5.1 table every scan.
	if entry.caster ~= caster then entry.caster = caster end
	if entry.debuffType ~= debuffType then entry.debuffType = debuffType end
	if entry.isDebuff ~= isDebuff then entry.isDebuff = isDebuff end
	entry.type, entry.priority = SarychUI.PlateAuraDisplayType(spellInfo.type), spellInfo.priority or 100
	return entry
end

-- Stances are combat-log-only on Wrath. Keep the observed state separate
-- from configured auras, so disabling an icon does not forget the stance.
local function MergeStanceAura(auras, guid, free)
	local state = guid and guidStances[guid]
	if not state then return end
	local entry = auras[state.spellID]
	for id in pairs(stanceIDs) do auras[id] = nil end
	local _, _, icon = GetSpellInfo(state.spellID)
	if icon then
		local count = free and #free or 0
		local spare = not entry and free and free[count]
		local result = MakeAuraEntry(state.spellID, icon, 0, 0, 0,
			guid == UnitGUID("player") and "player" or nil, nil, nil, entry or spare)
		if result and spare then free[count] = nil end
		auras[state.spellID] = result
	end
	state.seenAt = GetTime()
end

local function AddSpellToGuidCache(dstGUID, spellID, srcGUID, stackCount, duration, expirationTime, debuffType, isDebuff)
	if not dstGUID or not spellID or stanceIDs[spellID] then
		return false
	end
	local caster = (srcGUID and UnitGUID("player") == srcGUID) and "player" or nil
	local spellInfo = GetAuraSpellData(spellID,caster,isDebuff)
	if not spellInfo or spellInfo.enabled == false then
		return false
	end
	local _, _, iconTexture = GetSpellInfo(spellID)
	if not iconTexture then
		return false
	end
	local entry = MakeAuraEntry(spellID, iconTexture, stackCount, duration, expirationTime, caster, debuffType, isDebuff)
	if not entry then
		return false
	end
	guidAuras[dstGUID] = guidAuras[dstGUID] or {}
	local existing = guidAuras[dstGUID][spellID]
	-- Prefer player-cast entry when both exist
	if existing and existing.caster == "player" and caster ~= "player" then
		return false
	end
	guidAuras[dstGUID][spellID] = entry
	guidCacheSeenAt[dstGUID] = GetTime()
	return true
end

local function RemoveSpellFromGuidCache(dstGUID, spellID)
	if not dstGUID or not spellID or not guidAuras[dstGUID] then
		return false
	end
	if guidAuras[dstGUID][spellID] == nil then
		return false
	end
	guidAuras[dstGUID][spellID] = nil
	if not next(guidAuras[dstGUID]) then
		guidAuras[dstGUID] = nil
		spareAuraSnapshots[dstGUID] = nil
		guidCacheSeenAt[dstGUID] = nil
	end
	return true
end

-- Populate newly enabled discovery from already observed visible units too.
-- No writes to SPELL_DATA or saved spell lists, and no new world-frame scan.
_G.sarPlatesAuras_RefreshUnregisteredDebuffs = function(restoredGroup)
    if UseAwesomeWotlk() or not LibAuraInfo then return end
    local now=GetTime()
    for guid,auras in pairs(LibAuraInfo.GUIDAuras or {}) do
        if guid~=UnitGUID("player") and FindVisibleAuraPlate(guid) then
            for _,aura in ipairs(auras) do
                local spell = restoredGroup and GetSpellData(aura.spellID)
                local restore = spell and categoryByType[spell.type] == restoredGroup
                if aura.spellID and (restore or (not restoredGroup and aura.isDebuff==true
                    and (aura.srcGUID==UnitGUID("player") or GetAuraSpellData(aura.spellID,nil,true)==unregisteredPlayerDebuff)))
                    and not (aura.expirationTime and aura.expirationTime>0 and aura.expirationTime<=now) then
                    AddSpellToGuidCache(guid,aura.spellID,aura.srcGUID,aura.count,aura.duration,
                        aura.expirationTime,aura.debuffType,aura.isDebuff)
                end
            end
        end
    end
end

local function ClearGuidCache(dstGUID)
	if dstGUID then
		guidAuras[dstGUID] = nil
		spareAuraSnapshots[dstGUID] = nil
		guidCacheSeenAt[dstGUID] = nil
		guidStances[dstGUID] = nil
	end
end

function libAuraOwner:LibAuraInfo_AURA_APPLIED(event, dstGUID, spellID, srcGUID, spellSchool, auraType)
	if UseAwesomeWotlk() then
		return
	end
	if not LibAuraInfo or not dstGUID or dstGUID == UnitGUID("player") then
		return
	end
	local name = LibAuraInfo.GetGUIDInfo and LibAuraInfo:GetGUIDInfo(dstGUID)
	if not FindVisibleAuraPlate(dstGUID, name) then return end
	local found, stackCount, debuffType, duration, expires, isDebuff, actualSource = LibAuraInfo:GUIDAuraID(dstGUID, spellID, srcGUID)
	if not found then
		found, stackCount, debuffType, duration, expires, isDebuff, actualSource = LibAuraInfo:GUIDAuraID(dstGUID, spellID)
	end
	if not found then
		return
	end
	if AddSpellToGuidCache(dstGUID, spellID, actualSource or srcGUID, stackCount, duration, expires, debuffType, isDebuff) then
		UpdatePlateByGUID(dstGUID)
	end
end

function libAuraOwner:LibAuraInfo_AURA_REMOVED(event, dstGUID, spellID, srcGUID, spellSchool, auraType)
	if stanceIDs[spellID] then return end
	if UseAwesomeWotlk() then
		return
	end
	if not dstGUID or dstGUID == UnitGUID("player") then
		return
	end
	if not FindVisibleAuraPlate(dstGUID) then ClearGuidCache(dstGUID); return end
	local cached=guidAuras[dstGUID] and guidAuras[dstGUID][spellID]
	if cached and cached.caster=="player" and srcGUID and srcGUID~=UnitGUID("player") then return end
	if RemoveSpellFromGuidCache(dstGUID, spellID) then
		UpdatePlateByGUID(dstGUID)
	end
end

function libAuraOwner:LibAuraInfo_AURA_REFRESH(event, dstGUID, spellID, srcGUID, spellSchool, auraType, expirationTime)
	if stanceIDs[spellID] then return end
	if UseAwesomeWotlk() then
		return
	end
	if not dstGUID or dstGUID == UnitGUID("player") then
		return
	end
	if not FindVisibleAuraPlate(dstGUID) then ClearGuidCache(dstGUID); return end
	local cache = guidAuras[dstGUID]
	if cache and cache[spellID] then
		if cache[spellID].caster=="player" and srcGUID and srcGUID~=UnitGUID("player") then return end
		cache[spellID].expirationTime = expirationTime or cache[spellID].expirationTime
		cache[spellID].duration = cache[spellID].duration or 0
		guidCacheSeenAt[dstGUID] = GetTime()
		UpdatePlateByGUID(dstGUID)
		return
	end
	self:LibAuraInfo_AURA_APPLIED(event, dstGUID, spellID, srcGUID, spellSchool, auraType)
end

function libAuraOwner:LibAuraInfo_AURA_APPLIED_DOSE(event, dstGUID, spellID, srcGUID, spellSchool, auraType, stackCount, expirationTime)
	if stanceIDs[spellID] then return end
	if UseAwesomeWotlk() then
		return
	end
	if not dstGUID or dstGUID == UnitGUID("player") then
		return
	end
	if not FindVisibleAuraPlate(dstGUID) then ClearGuidCache(dstGUID); return end
	local cache = guidAuras[dstGUID]
	if cache and cache[spellID] then
		if cache[spellID].caster=="player" and srcGUID and srcGUID~=UnitGUID("player") then return end
		cache[spellID].stackCount = stackCount or cache[spellID].stackCount
		if expirationTime then
			cache[spellID].expirationTime = expirationTime
		end
		guidCacheSeenAt[dstGUID] = GetTime()
		UpdatePlateByGUID(dstGUID)
		return
	end
	self:LibAuraInfo_AURA_APPLIED(event, dstGUID, spellID, srcGUID, spellSchool, auraType)
end

function libAuraOwner:LibAuraInfo_AURA_CLEAR(event, dstGUID)
	if UseAwesomeWotlk() then
		return
	end
	if not dstGUID or dstGUID == UnitGUID("player") then
		return
	end
	if guidAuras[dstGUID] then
		ClearGuidCache(dstGUID)
		UpdatePlateByGUID(dstGUID)
	end
end

function _G.sarPlatesAuras_RegisterLibAuraInfo()
	if not LibAuraInfo or libAuraInfoRegistered or UseAwesomeWotlk() then
		return
	end
	LibAuraInfo.UnregisterAllCallbacks(libAuraOwner)
	if LibAuraInfo.SetTrackingPredicate then
		LibAuraInfo:SetTrackingPredicate(libAuraOwner, function(guid, name, unit)
			return FindVisibleAuraPlate(guid, name, unit) ~= nil
		end)
	end
	LibAuraInfo.RegisterCallback(libAuraOwner, "LibAuraInfo_AURA_APPLIED")
	LibAuraInfo.RegisterCallback(libAuraOwner, "LibAuraInfo_AURA_REMOVED")
	LibAuraInfo.RegisterCallback(libAuraOwner, "LibAuraInfo_AURA_REFRESH")
	LibAuraInfo.RegisterCallback(libAuraOwner, "LibAuraInfo_AURA_APPLIED_DOSE")
	LibAuraInfo.RegisterCallback(libAuraOwner, "LibAuraInfo_AURA_CLEAR")
	if CombatLogClearEntries then
		pcall(CombatLogClearEntries)
	end
	libAuraInfoRegistered = true
end

function _G.sarPlatesAuras_UnregisterLibAuraInfo()
	if not LibAuraInfo then
		libAuraInfoRegistered = false
		return
	end
	LibAuraInfo.UnregisterAllCallbacks(libAuraOwner)
	if LibAuraInfo.SetTrackingPredicate then LibAuraInfo:SetTrackingPredicate(libAuraOwner, nil) end
	libAuraInfoRegistered = false
end

-- Each GUID alternates two snapshots. The old snapshot stays intact until the
-- unchanged-state comparison finishes; entry tables are reused within a buffer.
-- Forward declare FindAllAuras before registering callbacks
FindAllAuras = function(unitId)
    local unitGUID = UnitGUID(unitId)
    local foundAuras = unitGUID and spareAuraSnapshots[unitGUID] or nil
    if not foundAuras or snapshotsInUse[foundAuras] then foundAuras = {} end
    local free = RecycleSnapshot(foundAuras)
    local now = GetTime()
    for filter = 1, 2 do
        local read = filter == 1 and UnitBuff or UnitDebuff
        for i = 1, 40 do
            local _, _, iconTexture, stackCount, debuffType, duration, expirationTime, caster, _, _, spellId = read(unitId, i)
            if not spellId then break end
            if AuraTracking:IsPlayerSource(caster) then caster="player" end
            local spellInfo = GetAuraSpellData(spellId,caster,filter==2)
            -- Native/cache removal can lag behind the deadline. Never show an
            -- already-expired icon just to hide it again in the countdown pass.
            if spellInfo and spellInfo.enabled ~= false
                and not (duration and duration > 0 and expirationTime and expirationTime > 0 and expirationTime <= now) then
                local existing = foundAuras[spellId]
                if not existing or (not AuraTracking:IsPlayerSource(existing.caster) and AuraTracking:IsPlayerSource(caster)) then
                    local count = #free
                    local entry = existing or free[count] or {}
                    if not existing and free[count] then free[count] = nil end
                    if entry.iconTexture ~= iconTexture then entry.iconTexture = iconTexture end
                    if entry.duration ~= duration then entry.duration = duration end
                    if entry.expirationTime ~= expirationTime then entry.expirationTime = expirationTime end
                    if entry.stackCount ~= stackCount then entry.stackCount = stackCount end
                    if entry.caster ~= caster then entry.caster = caster end
                    local kind = filter == 2 and (debuffType or "none") or debuffType
                    if entry.debuffType ~= kind then entry.debuffType = kind end
                    entry.isDebuff = filter == 2
                    entry.type, entry.priority = SarychUI.PlateAuraDisplayType(spellInfo.type), spellInfo.priority or 100
                    foundAuras[spellId] = entry
                end
            end
        end
    end
    MergeStanceAura(foundAuras, unitGUID, free)
    if unitGUID then
        spareAuraSnapshots[unitGUID] = guidAuras[unitGUID]
        guidAuras[unitGUID] = foundAuras
        guidCacheSeenAt[unitGUID] = now
    end
    return foundAuras
end
_G.sarPlatesAuras_FindAllAuras = FindAllAuras

frame:SetScript("OnEvent", function(self, event, unit)
    -- Only process events if AwesomeWotlk mode is enabled
    if not UseAwesomeWotlk() then return end
    
    if event == "NAME_PLATE_UNIT_ADDED" then

        local namePlate = GetNamePlateForUnit(unit)
        if namePlate then
            namePlates[unit] = namePlate
            local visibility = SarychUI and SarychUI.NameplateVisibility
            if visibility and visibility.Observe then visibility:Observe(namePlate, unit, UnitGUID(unit)) end
        end
    elseif event == "NAME_PLATE_UNIT_REMOVED" then

        local plate = namePlates[unit]
        local guid = UnitGUID(unit) or (plate and (plate._sarAuraGUID or plate._sarLastAuraGUID))
        if guid then removedPlates[guid] = GetTime() end
        if plate then
            local visibility = SarychUI and SarychUI.NameplateVisibility
            if visibility and visibility.Forget then visibility:Forget(plate) end
            HidePlateAuras(plate)
        end
        namePlates[unit] = nil
    end
end)

-- Non-Awesome plate matching is owned by pb_bridge.lua (PlateBuffs core).
-- Do not register LibNameplates callbacks here - that was the duplicate-paint mess.

-- Use globals directly so settings changes apply immediately

local PRIORITY_ORDER = {
    immunities = 65,
    cc = 70,
    silence = 60,
    interrupts = 55,
    roots = 50,
    disarm = 45,
    buffs_defensive = 40,
    buffs_offensive = 35,
    buffs_other = 30,
    snare = 25,
    cast = 75,
    other = 20
}

local CENTER_AURA_TYPES = categories.control
local CAST_AURA_TYPES = categories.cast
local MOBILITY_AURA_TYPES = categories.mobility
local OTHER_AURA_TYPES = categories.other

-- Прямоугольные иконки сохраняют пропорции через обрезку, квадратные показывают
-- изображение целиком. Вызывается и при создании, и при смене формы на ходу.
local function ApplyIconGeometry(icon, size, width, height)
    SarychUI.Frameworks.ApplyAuraIconGeometry(icon, size, width, height)
end

local function CreateAuraIcon(frame, size, width, height, noBorder)
    local icon = frame:CreateTexture(nil, "BACKGROUND")
    ApplyIconGeometry(icon, size, width, height)
    icon:SetPoint("CENTER", frame, "CENTER")

    if not frame.cooldownText then
        local cooldownText = frame:CreateFontString(nil, "OVERLAY")
        cooldownText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
        cooldownText:SetPoint("CENTER", frame, "CENTER")
        cooldownText:SetTextColor(1, 1, 1, 1)
        frame.cooldownText = cooldownText
    end

    if not frame.stackText then
        local stackText = frame:CreateFontString(nil, "OVERLAY")
        stackText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        stackText:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 2, -4)
        stackText:SetTextColor(1, 1, 0, 1) -- Жёлтый цвет для стаков
        frame.stackText = stackText
    end

    if not noBorder and not frame.border then
        frame.border = frame:CreateTexture(nil, "OVERLAY")
        frame.border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        frame.border:SetBlendMode("ADD")
        frame.border:SetAlpha(0)
        frame.border:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        frame.border:SetPoint("CENTER", icon, "CENTER", .4, .5)
    end

    local function UpdateBorderSize()
        if noBorder or not frame.border then return end
        
        local iconWidth, iconHeight = icon:GetSize()
        -- Shape follows the actual artwork, not equality with another group's
        -- configured size (player and control sizes can legitimately match).
        frame.border:SetSize(iconWidth * 1.67, iconHeight * 1.67)
    end

    local GlowLib = SarychUI and SarychUI.PlatesAurasGlow
    if GlowLib and GlowLib.Install then
        GlowLib.Install(frame)
    else
        frame.ShowGlowEffect = frame.ShowGlowEffect or function() end
        frame.HideGlowEffect = frame.HideGlowEffect or function() end
        frame.ShowBorderEffect = frame.ShowGlowEffect
        frame.HideBorderEffect = frame.HideGlowEffect
    end
    frame.UpdateBorderSize = UpdateBorderSize
    frame.auraIcon = icon

    UpdateBorderSize()

    return icon
end

local Center = {}
SarychUI.PlateAuraCenter = Center

function Center.EnsureSecond(plate, size)
    if not plate.secondControlFrame then
        local frame = CreateFrame("Frame", nil, plate.centerContainer)
        frame:SetSize(size, size)
        frame:SetPoint("LEFT", plate.controlFrame, "RIGHT", 4, 0)
        CreateAuraIcon(frame, size)
        plate.secondControlFrame = frame
    end
    return plate.secondControlFrame
end

local function SlotShown(frame)
    return frame and frame.auraIcon and frame.auraIcon:IsShown()
end

-- Keep the existing single-control layout. Expand the centered row only
-- while both controls are present, reserving a separate slot for silence.
function Center.Resize(plate, size, castSize)
    local extra = plate.secondControlFrame
    local width = size + castSize + 4
    if SlotShown(extra) then
        extra:SetSize(size, size)
        extra.auraIcon:SetSize(size, size)
        extra.UpdateBorderSize()
        width = size * 2 + 4
        if SlotShown(plate.castFrame) then width = width + castSize + 4 end
    end
    plate.centerContainer:SetSize(width, math.max(size, castSize))
end

function Center.Place(plate)
    local first, cast = plate.controlFrame, plate.castFrame
    local both = SlotShown(first) and SlotShown(cast)
    if first then
        local anchor = (both or SlotShown(plate.secondControlFrame)) and "LEFT" or "CENTER"
        first:ClearAllPoints()
        first:SetPoint(anchor, plate.centerContainer, anchor, 0, 0)
    end
    if cast then
        local anchor = both and "RIGHT" or "CENTER"
        cast:ClearAllPoints()
        cast:SetPoint(anchor, plate.centerContainer, anchor, 0, 0)
    end
end

local function GetAuraTexture(frame)
    return frame and (frame.auraIcon or frame.icon)
end

local function SetStackText(frame, text)
    if not frame or not frame.stackText then return end
    text = text or ""
    if frame.stackText.__SarychUILastText ~= text then
        frame.stackText:SetText(text)
        frame.stackText.__SarychUILastText = text
    end
    frame.__sarAuraLastStackText = text
end

local function ClearAuraText(frame)
    if SarychUI.TextureCooldown then SarychUI.TextureCooldown.Clear(frame) end
    if frame.cooldownText then frame.cooldownText:Hide() end
    SetStackText(frame, "")
end

local function ResolveAuraTexture(spellId, texture)
    if type(texture) == "string" and texture ~= "" then
        return texture
    end
    if spellId then
        local _, _, spellTexture = GetSpellInfo(spellId)
        if type(spellTexture) == "string" and spellTexture ~= "" then
            return spellTexture
        end
    end
    return nil
end

local function SetAuraIconTexture(region, path)
	if type(path) ~= "string" or path == "" then return false end
	if region._sarTexturePath ~= path then
		region:SetTexture(path)
		region._sarTexturePath = path
	end
	return true
end

-- Nameplate aura countdowns share update scheduler. This replaces one
-- OnUpdate script per visible aura icon with a single 10 Hz callback.
local activeCooldownFrames = setmetatable({}, { __mode = "k" })

local timerOptions = { context="nameplateAuras" }

-- The plate owns aura expiry, including when CC filters or hides the digits.
local function PaintAuraTimer(frame, remaining)
    local cc = SarychUI.modules and SarychUI.modules.cc
    if cc and cc.UpdateTimerText then
        cc:UpdateTimerText(frame.cooldownText, remaining, frame.__sarAuraDuration, frame, false, timerOptions)
    else
        frame.cooldownText:Hide()
    end
end

local function ExpireAuraFrame(frame)
    local plate = frame._sarControlPlate
    ResetAuraFrame(frame, false)
    -- Re-rank only an expiring pair. The existing queue coalesces UNIT_AURA
    -- with the timer and also handles combat-log-only plates.
    if plate and plate._sarAuraGUID and not IsTestModeEnabled() then
        local request = plate._suiAuraPaintRequest
        local unit = request and request.pending and request.guid == plate._sarAuraGUID and request.unit
            or (UseAwesomeWotlk() and plate.namePlateUnitToken or nil)
        _G.sarPlatesAuras_QueueUpdate(plate, unit, plate._sarAuraGUID, true)
    end
end

local function AuraCooldownTick(frame, now)
    local auraTexture = GetAuraTexture(frame)
    if not frame.cooldownText or not auraTexture or not auraTexture:IsShown() then
        activeCooldownFrames[frame] = nil
        ResetAuraFrame(frame, false)
        return
    end
    local timeLeft = (frame.__sarAuraExpirationTime or 0) - now
    if timeLeft > 0 then
        PaintAuraTimer(frame, timeLeft)
    else
        activeCooldownFrames[frame] = nil
        ExpireAuraFrame(frame)
    end
end

local SyncCooldownUpdates
local cooldownUpdatesRunning = false
local function UpdateActiveCooldowns(now)
    for auraFrame in pairs(activeCooldownFrames) do
        AuraCooldownTick(auraFrame, now)
    end
    SyncCooldownUpdates()
end

SyncCooldownUpdates = function()
    local scheduler = SarychUI and SarychUI.UpdateScheduler
    if not scheduler then return end
    local wanted = next(activeCooldownFrames) ~= nil
    if wanted == cooldownUpdatesRunning then return end
    cooldownUpdatesRunning = wanted
    if wanted then
        scheduler:RegisterUpdate("plates_auras.cooldowns", COOLDOWN_TEXT_UPDATE_INTERVAL, UpdateActiveCooldowns)
    else
        scheduler:UnregisterUpdate("plates_auras.cooldowns")
    end
end

local function UpdateCooldownText(frame, expirationTime, duration, stackCount)
    if SarychUI.TextureCooldown then
        local profile = GetActiveDisplayProfile()
        local display = profile and profile.display
        SarychUI.TextureCooldown.Set(frame, GetAuraTexture(frame), expirationTime, duration,
            display and display.cooldownEnabled)
    end
    if not frame.cooldownText then 
        -- Создаем cooldownText если его нет
        local cooldownText = frame:CreateFontString(nil, "OVERLAY")
        cooldownText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
        cooldownText:SetPoint("CENTER", frame, "CENTER")
        cooldownText:SetTextColor(1, 1, 1, 1)
        frame.cooldownText = cooldownText
    end

    -- Обновляем стаки
    local stackText = ""
    if stackCount and stackCount > 1 then
        stackText = tostring(stackCount)
    end
    SetStackText(frame, stackText)

    local normalizedStack = stackCount or 0
    local hasOnUpdate = activeCooldownFrames[frame] == true

    if not expirationTime or expirationTime == 0 or duration == 0 then
        ClearAuraText(frame)
        activeCooldownFrames[frame] = nil
        SyncCooldownUpdates()
        frame:SetScript("OnUpdate", nil)
        frame.__sarAuraExpirationTime = expirationTime
        frame.__sarAuraDuration = duration
        frame.__sarAuraLastStackCount = normalizedStack
        return
    end

    local now = GetTime()
    if expirationTime <= now then
        ResetAuraFrame(frame, false)
        return
    end
    local cooldown = SarychUI and SarychUI.TextureCooldown
    if cooldown and cooldown.WatchExpiration then
        cooldown.WatchExpiration(frame, expirationTime, ExpireAuraFrame)
    end

    if hasOnUpdate
        and frame.__sarAuraExpirationTime == expirationTime
        and frame.__sarAuraDuration == duration
        and frame.__sarAuraLastStackCount == normalizedStack then
        return
    end

    frame.__sarAuraExpirationTime = expirationTime
    frame.__sarAuraDuration = duration
    frame.__sarAuraLastStackCount = normalizedStack

    local initialTimeLeft = expirationTime - now
    if initialTimeLeft > 0 then
        PaintAuraTimer(frame, initialTimeLeft)
    else
        ResetAuraFrame(frame, false)
        return
    end

    if SarychUI and SarychUI.UpdateScheduler then
        frame:SetScript("OnUpdate", nil)
        activeCooldownFrames[frame] = true
        SyncCooldownUpdates()
    else
        frame:SetScript("OnUpdate", function(self)
            AuraCooldownTick(self, GetTime())
        end)
    end
end

local function CreateOtherAuraIcons(frame, size)
    frame.auraIcons = {}
    frame._sarShapeAlt = nil
    frame._sarAncAlt = nil

    for i = 1, MAX_PLAYER_AURAS do
        local auraFrame = CreateFrame("Frame", nil, frame)
        auraFrame:SetSize(size, size * 0.67) -- размер фрейма зависит от ICON_SIZE_PLAYER

        local offsetX
        if i == 1 then
            offsetX = 0
        elseif i % 2 == 0 then
            offsetX = (i / 2) * (size + GetPlayerIconSpacing())
        else
            offsetX = -ceil(i / 2) * (size + GetPlayerIconSpacing())
        end

        auraFrame:SetPoint("CENTER", frame, "CENTER", offsetX, 0)

        local icon = CreateAuraIcon(auraFrame, size, size, size * 0.67, false)
        auraFrame.icon = icon
        frame.auraIcons[i] = auraFrame
    end
end

local function GetAuraPriority(spellId, desiredTypes)
    local spellInfo = GetSpellData(spellId)
    if spellInfo and spellInfo.enabled~=false then
        -- Subtypes sharing a slot compete once, using the stronger match.
        local best
        for _, auraType in ipairs(desiredTypes) do
            if (spellInfo.type == auraType or spellInfo.duplicateType == auraType)
                and (not best or PRIORITY_ORDER[auraType] > PRIORITY_ORDER[best]) then
                best = auraType
            end
        end
        if best then return PRIORITY_ORDER[best], spellInfo.priority or 100, best end
    end
    return nil, nil, nil
end

local function IsAuraExpired(aura, now)
    return aura.duration and aura.duration > 0 and aura.expirationTime
        and aura.expirationTime > 0 and aura.expirationTime <= now
end

-- Without the extra slot retain the existing winner on ties. For two
-- controls use application time, then spell ID, independent of pairs order.
local function TakesSlot(a, id, group, priority, b, otherID, otherGroup, otherPriority, pair)
    if not b then return true end
    if group ~= otherGroup then return group > otherGroup end
    if priority ~= otherPriority then return priority < otherPriority end
    if not pair then return false end
    local start = a.duration and a.duration > 0 and a.expirationTime and a.expirationTime - a.duration or math.huge
    local previous = b.duration and b.duration > 0 and b.expirationTime and b.expirationTime - b.duration or math.huge
    return start < previous or (start == previous and id < otherID)
end

local function FindBestAuraFromCache(foundAuras, auraTypes, pair)
    if not SarychUI.IsPlateAuraGroupEnabled(categoryByType[auraTypes[1]]) then return end
    local best, bestID, bestGroup, bestPriority
    local second, secondID, secondGroup, secondPriority
    local now = GetTime()
    for id, aura in DisplayAuras(foundAuras) do
        local group, priority = GetAuraPriority(id, auraTypes)
        if group and not IsAuraExpired(aura, now) then
            if TakesSlot(aura, id, group, priority, best, bestID, bestGroup, bestPriority, pair) then
                if pair then second, secondID, secondGroup, secondPriority = best, bestID, bestGroup, bestPriority end
                best, bestID, bestGroup, bestPriority = aura, id, group, priority
            elseif pair and TakesSlot(aura, id, group, priority, second, secondID, secondGroup, secondPriority, true) then
                second, secondID, secondGroup, secondPriority = aura, id, group, priority
            end
        end
    end
    return best, bestID, second, secondID
end

local freeOtherAuraLists = {}
local function OtherAuraPriority(a, b) return a.priority < b.priority end
local function ReleaseOtherAuras(otherAuras)
    for i = #otherAuras, 1, -1 do otherAuras[i] = nil end
    freeOtherAuraLists[#freeOtherAuraLists + 1] = otherAuras
end

local function FindOtherAurasFromCache(foundAuras)
    -- Borrow a complete working list until its paint ends. Reentrant paints
    -- borrow another list, so their sorting cannot overwrite the outer rows.
    local otherAuras = table.remove(freeOtherAuraLists) or {entries={}}
    local entries, count, now = otherAuras.entries, 0, GetTime()

    for spellId, auraData in DisplayAuras(foundAuras) do
        local spellInfo = GetAuraSpellData(spellId,auraData.caster,auraData.isDebuff)
        if spellInfo and spellInfo.enabled~=false
            and (SarychUI.PlateAuraDisplayType(spellInfo.type)=="other" or spellInfo.duplicateType=="other")
            and not IsAuraExpired(auraData, now) then
            -- Проверяем, наложена ли аура игроком
            local isPlayerCaster = AuraTracking:IsPlayerSource(auraData.caster)
            -- Проверяем, разрешено ли отображение от других игроков для этого заклинания
            local allowFromOthers = spellInfo and spellInfo.allowFromOthers == true
            local iconTexture = ResolveAuraTexture(spellId, auraData.iconTexture)
            
            -- Показываем ауру, если она наложена игроком ИЛИ разрешено от других
            if iconTexture and (isPlayerCaster or allowFromOthers) then
                count = count + 1
                local entry = entries[count]
                if not entry then entry = {}; entries[count] = entry end
                entry.iconTexture = iconTexture
                if entry.duration ~= auraData.duration then entry.duration = auraData.duration end
                if entry.expirationTime ~= auraData.expirationTime then entry.expirationTime = auraData.expirationTime end
                entry.spellId = spellId
                entry.priority = spellInfo.priority or 100
                if entry.stackCount ~= auraData.stackCount then entry.stackCount = auraData.stackCount end
                if entry.debuffType ~= auraData.debuffType then entry.debuffType = auraData.debuffType end
                if entry.isDebuff ~= auraData.isDebuff then entry.isDebuff = auraData.isDebuff end
                otherAuras[count] = entry
            end
        end
    end

    tsort(otherAuras, OtherAuraPriority)

    return otherAuras
end

local function IsSpellGlowEnabled(spellId)
	local data = GetSpellData(spellId)
	if not data then
		return false
	end
	local highlight = data.highlight
	return highlight ~= nil and highlight ~= false and highlight ~= 0
end

local function HideAuraGlow(frame)
	if not frame then
		return
	end
	frame._sarGlowSpellId = nil
	frame._sarychGlowSpellApplied = nil
	if frame.HideGlowEffect then
		frame.HideGlowEffect()
	end
	if frame.HideBorderEffect then
		frame.HideBorderEffect()
	end
end

ResetAuraFrame = function(frame, hideHost)
	if not frame then
		return
	end
	local auraTexture = GetAuraTexture(frame)
	if auraTexture then
		auraTexture:Hide()
		local style = SarychUI_InterfaceStyle
		if style and style.SetPlateAuraActive then style:SetPlateAuraActive(frame, false) end
	end
	HideAuraGlow(frame)
	-- The normal glow stop owns this texture, but hide it explicitly as a final
	-- guard against a partially initialized/recycled fallback frame.
	if frame.border then
		frame.border:SetAlpha(0)
		frame.border:Hide()
	end
	if frame.nativeDebuffBorder then frame.nativeDebuffBorder:Hide() end
	frame._sarControlPlate = nil
	frame._sarIsDebuff, frame._sarDebuffType = nil, nil
	ClearAuraText(frame)
	activeCooldownFrames[frame] = nil
	SyncCooldownUpdates()
	frame:SetScript("OnUpdate", nil)
	frame.__sarAuraExpirationTime = nil
	frame.__sarAuraDuration = nil
	frame.__sarAuraLastStackCount = nil
	frame.__sarAuraCooldownElapsed = 0
	if hideHost then
		frame:Hide()
	end
end

-- Test plates use the same scheduler, sweep, stack and expiry cleanup.
local function ShowAuraIcon(frame)
	GetAuraTexture(frame):Show()
	local style = SarychUI_InterfaceStyle
	if style and style.SetPlateAuraActive then style:SetPlateAuraActive(frame, true) end
end

SarychUI.PlateAuraCooldown = { Update=UpdateCooldownText, Reset=ResetAuraFrame, ShowIcon=ShowAuraIcon }

local function ApplyStoredAuraGlow(frame, nativeColors)
	if not frame then
		return
	end
	local auraTexture = GetAuraTexture(frame)
	SarychUI.Frameworks.ApplyDebuffTypeBorder(frame, auraTexture,
		nativeColors
		and auraTexture and auraTexture:IsShown() and auraTexture:GetTexture(), frame._sarIsDebuff, frame._sarDebuffType)
	if not auraTexture or not auraTexture:IsShown() or not auraTexture:GetTexture() then
		HideAuraGlow(frame)
		return
	end
	local spellId = frame._sarGlowSpellId
	if not IsSpellGlowEnabled(spellId) then
		HideAuraGlow(frame)
		return
	end
	if frame._sarychGlowSpellApplied == spellId and frame._sarychGlowType then
		local GlowLib = SarychUI and SarychUI.PlatesAurasGlow
		if GlowLib and GlowLib.Fit then
			GlowLib.Fit(frame)
		end
		return
	end
	if frame.ShowGlowEffect then
		frame.ShowGlowEffect(spellId)
	elseif frame.ShowBorderEffect then
		frame.ShowBorderEffect(spellId)
	end
	frame._sarychGlowSpellApplied = spellId
end

local function ApplyAllPlateGlows(namePlate)
	if not namePlate then
		return
	end
	local profile = GetActiveDisplayProfile()
	local nativeColors = profile and profile.display and profile.display.nativeDebuffColors
	ApplyStoredAuraGlow(namePlate.controlFrame, nativeColors)
	if namePlate.secondControlFrame then ApplyStoredAuraGlow(namePlate.secondControlFrame, nativeColors) end
	ApplyStoredAuraGlow(namePlate.castFrame, nativeColors)
	ApplyStoredAuraGlow(namePlate.mobilityFrame, nativeColors)
	ApplyStoredAuraGlow(namePlate.otherFrame, nativeColors)
	local icons = namePlate.playerFrame and namePlate.playerFrame.auraIcons
	if not icons then
		return
	end
	for i = 1, #icons do
		ApplyStoredAuraGlow(icons[i], nativeColors)
	end
end

local function PaintAuraFrame(frame, bestAura, bestSpellId)
    if not frame or not frame.auraIcon then return end
    local iconTexture = bestAura and ResolveAuraTexture(bestSpellId, bestAura.iconTexture)
    if bestAura and iconTexture then
        frame:Show()
        SetAuraIconTexture(frame.auraIcon, iconTexture)
        ShowAuraIcon(frame)
        frame._sarIsDebuff, frame._sarDebuffType = bestAura.isDebuff, bestAura.debuffType
        frame._sarGlowSpellId = IsSpellGlowEnabled(bestSpellId) and bestSpellId or nil
        
        if frame.cooldownText then
            if bestAura.duration and bestAura.duration > 0 and bestAura.expirationTime then
                UpdateCooldownText(frame, bestAura.expirationTime, bestAura.duration, bestAura.stackCount)
            else
                ClearAuraText(frame)
                activeCooldownFrames[frame] = nil
                SyncCooldownUpdates()
                frame:SetScript("OnUpdate", nil)
            end
        end
    else
        ResetAuraFrame(frame, false)
    end
end

-- Player strip has two shapes. Default: one horizontal row under the center icons.
-- Alternative: a block on the right, two icons per row, growing upward, resting on
-- top of the mob/other icons.
local PLAYER_ALT_COLUMNS = 2

local function IsPlayerAltRight()
    -- Global first: ApplyProfileGlobals keeps it in sync, and reading the profile on
    -- every nameplate would rebuild the default tables each time.
    local altRight = _G.PLAYER_ALT_RIGHT
    if altRight == nil then
        local profile = GetActiveDisplayProfile()
        local player = profile and profile.layout and profile.layout.player
        altRight = player and player.altRight
    end
    return altRight and true or false
end

-- CC/cast only lift when the player strip sits under them. Alt-right hangs
-- those icons off the right block, so the center uses the empty-strip anchor.
local CLASSIC_NO_PLAYER_LIFT = 30

local function CenterLiftsForPlayerIcons(namePlate)
    if IsPlayerAltRight() then
        return false
    end
    return HasVisiblePlayerIcons(namePlate)
end

local function HasVisibleRightIcons(namePlate)
    if not namePlate then return false end
    if namePlate.mobilityFrame and namePlate.mobilityFrame.auraIcon and namePlate.mobilityFrame.auraIcon:IsShown() then
        return true
    end
    if namePlate.otherFrame and namePlate.otherFrame.auraIcon and namePlate.otherFrame.auraIcon:IsShown() then
        return true
    end
    return false
end

-- Alt mode shows whole square icons, exactly like the mob/other slots. Default mode
-- keeps the wide cropped strip.
local function GetPlayerIconSize()
    if IsPlayerAltRight() or _G.PLAYER_STANDARD_ICONS then
        return ICON_SIZE_PLAYER, ICON_SIZE_PLAYER
    end
    return ICON_SIZE_PLAYER, ICON_SIZE_PLAYER * 0.67
end

local function ApplyPlayerIconShape(auraFrame, altRight, width, height)
    if not auraFrame then return end
    if auraFrame._sarAlt == altRight and auraFrame._sarW == width and auraFrame._sarH == height then
        return
    end
    auraFrame:SetSize(width, height)
    if auraFrame.icon then
        if altRight then
            ApplyIconGeometry(auraFrame.icon, width)
        else
            ApplyIconGeometry(auraFrame.icon, ICON_SIZE_PLAYER, width, height)
        end
    end
    if auraFrame.UpdateBorderSize then auraFrame.UpdateBorderSize() end
    auraFrame._sarAlt = altRight
    auraFrame._sarW = width
    auraFrame._sarH = height
end

local function ApplyPlayerIconShapes(namePlate)
    if not namePlate or not namePlate.playerFrame or not namePlate.playerFrame.auraIcons then return end
    local altRight = IsPlayerAltRight() or _G.PLAYER_STANDARD_ICONS == true
    local width, height = GetPlayerIconSize()
    local playerFrame = namePlate.playerFrame
    if playerFrame._sarShapeAlt == altRight and playerFrame._sarShapeW == width and playerFrame._sarShapeH == height then
        return
    end
    for _, auraFrame in ipairs(playerFrame.auraIcons) do
        ApplyPlayerIconShape(auraFrame, altRight, width, height)
    end
    playerFrame._sarShapeAlt = altRight
    playerFrame._sarShapeW = width
    playerFrame._sarShapeH = height
end

-- Single owner of the player container's size and anchor, so every call site
-- (frame creation, size refresh, aura refresh, ElvUI re-anchor) agrees.
local function AnchorPlayerFrame(namePlate)
    if not namePlate or not namePlate.playerFrame then return end

    local spacing = GetPlayerIconSpacing()
    local iconWidth, iconHeight = GetPlayerIconSize()
    local altRight = IsPlayerAltRight() and namePlate.mobilityContainer and true or false
    local hasRight = altRight and HasVisibleRightIcons(namePlate)
    local elv = UsesElvUILayout()
    local offsetY = PlayerOffsetY or 0
    local healthW, healthH = 0, 0
    if elv and not altRight then
        local layout = SarychUI.PlatesAurasElvUI
        local unitFrame = layout and layout.GetElvUIUnitFrame and layout.GetElvUIUnitFrame(namePlate)
        local health = unitFrame and unitFrame.Health
        if health then
            healthW = health:GetWidth() or 0
            healthH = health:GetHeight() or 0
        end
    end

    local pf = namePlate.playerFrame
    if pf._sarAncAlt == altRight
        and pf._sarAncRight == hasRight
        and pf._sarAncW == iconWidth
        and pf._sarAncH == iconHeight
        and pf._sarAncSp == spacing
        and pf._sarAncElv == elv
        and pf._sarAncMax == MAX_PLAYER_AURAS
        and pf._sarAncOY == offsetY
        and pf._sarAncHW == healthW
        and pf._sarAncHH == healthH then
        return
    end

    pf:ClearAllPoints()

    if altRight then
        -- Own construction, not an offset off the center strip: the block hangs on the
        -- right container, which both backends already place (classic pins it to the
        -- plate, ElvUI to the health bar), so it follows the mob/other icons.
        pf:SetSize(PLAYER_ALT_COLUMNS * iconWidth + spacing, iconHeight)
        if elv then
            -- Keep it a sibling of the right container so SetScale stays absolute.
            local parent = namePlate.mobilityContainer:GetParent()
            if parent and pf:GetParent() ~= parent then
                pf:SetParent(parent)
            end
        end
        if hasRight then
            pf:SetPoint("BOTTOMLEFT", namePlate.mobilityContainer, "TOPLEFT", 0, spacing)
        else
            -- Nothing on the right: take that spot instead of floating above it.
            pf:SetPoint("BOTTOMLEFT", namePlate.mobilityContainer, "BOTTOMLEFT", 0, 0)
        end
    else
        pf:SetSize(ICON_SIZE_PLAYER * MAX_PLAYER_AURAS, iconHeight)

        if elv then
            local layout = SarychUI.PlatesAurasElvUI
            if layout and layout.ApplySlotAnchor then
                layout.ApplySlotAnchor(pf, namePlate, "player")
            end
        elseif namePlate.centerContainer then
            pf:SetPoint("TOP", namePlate.centerContainer, "BOTTOM", 0, offsetY)
        end
    end

    pf._sarAncAlt = altRight
    pf._sarAncRight = hasRight
    pf._sarAncW = iconWidth
    pf._sarAncH = iconHeight
    pf._sarAncSp = spacing
    pf._sarAncElv = elv
    pf._sarAncMax = MAX_PLAYER_AURAS
    pf._sarAncOY = offsetY
    pf._sarAncHW = healthW
    pf._sarAncHH = healthH
end

-- ElvUI's own anchor pass would otherwise drag the block back under the center icons.
_G.sarPlatesAuras_IsPlayerAltRight = IsPlayerAltRight
_G.sarPlatesAuras_AnchorPlayerFrame = AnchorPlayerFrame

local function UpdateCenterFramesPosition(namePlate, baseScale)
    -- Check if centerContainer exists
    if not namePlate or not namePlate.centerContainer then return end
    
    -- If the player strip sits under center, lift CC/cast; else use the empty-strip
    -- anchor. Alt-right never occupies that hole, so it always uses the lowered seat.
    local hasVisibleIcons = CenterLiftsForPlayerIcons(namePlate)
    local height = namePlate._suiCooldownHeight
    local lift = 0
    if height and not IsPlayerAltRight() then
        local _, h = GetPlayerIconSize()
        lift = hasVisibleIcons and height or math.max(0, height - h)
        hasVisibleIcons = true
    end
    namePlate._suiCooldownLift = height and lift or nil
    local extraLift = hasVisibleIcons and SarychUI.Frameworks.AuraPlayerRowLift(ICON_SIZE_PLAYER, _G.PLAYER_STANDARD_ICONS) or 0
    local yOffset = hasVisibleIcons and (CentrY + extraLift) or (CentrY - CLASSIC_NO_PLAYER_LIFT)
    
    -- Позиционируем контейнер
    if UsesElvUILayout() then
        local layout = SarychUI.PlatesAurasElvUI
        if layout and layout.UpdateElvUIAuraAnchor then
            layout.UpdateElvUIAuraAnchor(namePlate, {
                hasVisiblePlayerIcons = hasVisibleIcons,
                baseScale = baseScale,
            })
        end
    else
        Center.Resize(namePlate, ICON_SIZE_CONTROL, ICON_SIZE_CAST)
        AnchorCenterAuras(namePlate, yOffset + lift)
    end
    
    Center.Place(namePlate)
end

local function UpdateMobilityFramesPosition(namePlate)
    -- Check if mobilityContainer exists
    if not namePlate or not namePlate.mobilityContainer then return end
    
    local hasMobilityAura = namePlate.mobilityFrame and namePlate.mobilityFrame.auraIcon and namePlate.mobilityFrame.auraIcon:IsShown()
    local hasOtherAura = namePlate.otherFrame and namePlate.otherFrame.auraIcon and namePlate.otherFrame.auraIcon:IsShown()
    
    local activeMobilityFrames = 0
    if hasMobilityAura then activeMobilityFrames = activeMobilityFrames + 1 end
    if hasOtherAura then activeMobilityFrames = activeMobilityFrames + 1 end
    
    -- Позиционируем контейнер
    if not UsesElvUILayout() then
        namePlate.mobilityContainer:ClearAllPoints()
        AnchorRightAuras(namePlate, RightX, RightY)
    end
    
    -- Позиционируем фреймы внутри контейнера - сначала OTHER, потом MOBILITY
    if activeMobilityFrames == 0 then
        -- Нет активных фреймов - оба скрыты
        namePlate.otherFrame:ClearAllPoints()
        namePlate.otherFrame:SetPoint("LEFT", namePlate.mobilityContainer, "LEFT", 0, 0)
        namePlate.mobilityFrame:ClearAllPoints()
        namePlate.mobilityFrame:SetPoint("LEFT", namePlate.mobilityContainer, "LEFT", 0, 0)
    elseif activeMobilityFrames == 1 then
        -- Один активный фрейм - слева
        if hasOtherAura then
            namePlate.otherFrame:ClearAllPoints()
            namePlate.otherFrame:SetPoint("LEFT", namePlate.mobilityContainer, "LEFT", 0, 0)
        end
        if hasMobilityAura then
            namePlate.mobilityFrame:ClearAllPoints()
            namePlate.mobilityFrame:SetPoint("LEFT", namePlate.mobilityContainer, "LEFT", 0, 0)
        end
    else
        -- Два активных фрейма - сначала OTHER, потом MOBILITY
        namePlate.otherFrame:ClearAllPoints()
        namePlate.otherFrame:SetPoint("LEFT", namePlate.mobilityContainer, "LEFT", 0, 0)
        namePlate.mobilityFrame:ClearAllPoints()
        namePlate.mobilityFrame:SetPoint("LEFT", namePlate.otherFrame, "RIGHT", 4, 0)
    end

    -- In the alternative shape the player block sits on top of these icons, so it
    -- has to be re-anchored whenever their visibility changes.
    if IsPlayerAltRight() then
        AnchorPlayerFrame(namePlate)
    end
end

local function UpdateOtherAurasFromCache(namePlate, foundAuras, deferLayout)
    if not namePlate.playerFrame or not namePlate.playerFrame.auraIcons then return end
    local otherAuras = FindOtherAurasFromCache(foundAuras)
    -- The cache can contain more configured "other" auras than the fixed icon
    -- pool. Never walk past that pool: an interrupted paint used to leave the
    -- previously active border behind with its texture already hidden.
    local activeAuraCount = math.min(#otherAuras, MAX_PLAYER_AURAS)

    -- Direct callers lay out immediately. The full aura paint commits once,
    -- after center/right/player icons have all reached their final visibility.
    if not deferLayout then AnchorPlayerFrame(namePlate) end
    ApplyPlayerIconShapes(namePlate)
    if not deferLayout and UsesElvUILayout() then
        local layout = SarychUI.PlatesAurasElvUI
        if layout and layout.UpdatePlateResponsiveScale then
            layout.UpdatePlateResponsiveScale(namePlate, {
                hasVisiblePlayerIcons = activeAuraCount > 0,
            })
        end
    end

    -- Скрываем все иконки и сбрасываем их позиции
    for i = 1, MAX_PLAYER_AURAS do
        local auraFrame = namePlate.playerFrame.auraIcons[i]
        if auraFrame and i > activeAuraCount then
            auraFrame:ClearAllPoints()
            ResetAuraFrame(auraFrame, true)
        end
    end

    if activeAuraCount == 0 then
        ReleaseOtherAuras(otherAuras)
        if not deferLayout then UpdateCenterFramesPosition(namePlate) end
        return
    end

    namePlate.playerFrame:Show()

    local playerSpacing = GetPlayerIconSpacing()
    local altRight = IsPlayerAltRight()
    local iconWidth, iconHeight = GetPlayerIconSize()
    local stepX = iconWidth + playerSpacing
    local stepY = iconHeight + playerSpacing
    local startX = altRight and 0 or (-((activeAuraCount - 1) * stepX) / 2)

    -- Устанавливаем позиции и показываем только активные ауры
    for i = 1, activeAuraCount do
        local aura = otherAuras[i]
        local auraFrame = namePlate.playerFrame.auraIcons[i]

        -- Сбрасываем позицию и устанавливаем новую
        auraFrame:ClearAllPoints()
        if altRight then
            -- Fill left to right, two per row, then start a new row above.
            local column = (i - 1) % PLAYER_ALT_COLUMNS
            local row = floor((i - 1) / PLAYER_ALT_COLUMNS)
            auraFrame:SetPoint("BOTTOMLEFT", namePlate.playerFrame, "BOTTOMLEFT", column * stepX, row * stepY)
        else
            auraFrame:SetPoint("CENTER", namePlate.playerFrame, "CENTER", startX + (i - 1) * stepX, 0)
        end
        
        local iconTexture = ResolveAuraTexture(aura.spellId, aura.iconTexture)
        if iconTexture then
            auraFrame:Show()  -- Показываем весь фрейм
            SetAuraIconTexture(auraFrame.icon, iconTexture)
            ShowAuraIcon(auraFrame)
            auraFrame._sarIsDebuff, auraFrame._sarDebuffType = aura.isDebuff, aura.debuffType
            auraFrame._sarGlowSpellId = IsSpellGlowEnabled(aura.spellId) and aura.spellId or nil

            if aura.duration and aura.duration > 0 and aura.expirationTime then
                UpdateCooldownText(auraFrame, aura.expirationTime, aura.duration, aura.stackCount)
            else
                ClearAuraText(auraFrame)
                activeCooldownFrames[auraFrame] = nil
                SyncCooldownUpdates()
                auraFrame:SetScript("OnUpdate", nil)
            end
        else
            ResetAuraFrame(auraFrame, true)
        end
    end

    ReleaseOtherAuras(otherAuras)
    -- Обновляем позиции центральных фреймов
    if not deferLayout then UpdateCenterFramesPosition(namePlate) end
end



function _G.UpdateAuras(namePlate, unitId, forcedGuid, auraSnapshot)

    if IsTestModeEnabled() then
        return
    end

    namePlate = NormalizeRootPlate(namePlate) or namePlate
    if not namePlate then
        return
    end

    local visibility = SarychUI and SarychUI.NameplateVisibility
    if visibility and visibility:IsHidden(namePlate) then
        HidePlateAuras(namePlate)
        return
    end

    -- Get GUID from nameplate (primary method - most reliable)
    local plateGUID = nil
    if UseAwesomeWotlk() then
        -- For C_NamePlate, get GUID from unitId
        if unitId and namePlate.namePlateUnitToken == unitId then
            plateGUID = UnitGUID(unitId)
        elseif unitId and UnitExists(unitId) then
            plateGUID = UnitGUID(unitId)
        end
    else
        -- PlateBuffs bridge always passes forcedGuid (AddBuffsToPlate equivalent).
        -- Never invent GUID from unit token / name / alpha - that was the wrong-plate mess.
        plateGUID = forcedGuid
        if not plateGUID then
            HidePlateAuras(namePlate)
            return
        end
        if unitId and UnitExists(unitId) then
            local unitGUID = UnitGUID(unitId)
            if unitGUID and unitGUID ~= plateGUID then
                unitId = nil
            end
        end
    end
    
    -- Fallback for Awesome path only
    if UseAwesomeWotlk() and not plateGUID and unitId and UnitExists(unitId) then
        plateGUID = UnitGUID(unitId)
    end
    
    -- If we still don't have GUID, we can't reliably match this nameplate
    -- Don't show auras to avoid showing on wrong nameplates
    if not plateGUID then
        HidePlateAuras(namePlate)
        return
    end

    -- Reject icon-only totems before creating/showing aura containers or icons. This
    -- also clears auras left by a previous owner of a recycled nameplate.
    local totems = SarychUI and SarychUI.NameplateTotems
    if totems and totems:ShouldHideAuras(namePlate, unitId, plateGUID) then
        HidePlateAuras(namePlate)
        return
    end

    -- LibNameplates reuses the same WorldFrame child for different units. A
    -- stale border/timer must never cross that ownership boundary.
    if namePlate._sarAuraGUID and namePlate._sarAuraGUID ~= plateGUID then
        HidePlateAuras(namePlate)
    end
    namePlate._sarAuraGUID = plateGUID
    removedPlates[plateGUID] = nil
	if guidAuras[plateGUID] then
		guidCacheSeenAt[plateGUID] = GetTime()
	end

    if not namePlate._sarAuraCleanupHooked and namePlate.HookScript then
        namePlate._sarAuraCleanupHooked = true
        namePlate:HookScript("OnHide", function(self)
            HidePlateAuras(self)
        end)
    end
    
    -- First, hide all aura icons to ensure disabled spells disappear.
    -- Do not restart glow here; it is reconciled after the aura pass.
    if namePlate.controlFrame then
        if namePlate.controlFrame.auraIcon then
            namePlate.controlFrame.auraIcon:Hide()
        end
    end
    if namePlate.castFrame then
        if namePlate.castFrame.auraIcon then
            namePlate.castFrame.auraIcon:Hide()
        end
    end
    if namePlate.mobilityFrame then
        if namePlate.mobilityFrame.auraIcon then
            namePlate.mobilityFrame.auraIcon:Hide()
        end
    end
    if namePlate.otherFrame then
        if namePlate.otherFrame.auraIcon then
            namePlate.otherFrame.auraIcon:Hide()
        end
    end
    if namePlate.playerFrame and namePlate.playerFrame.auraIcons then
        for i = 1, #namePlate.playerFrame.auraIcons do
            if namePlate.playerFrame.auraIcons[i] then
                if namePlate.playerFrame.auraIcons[i].icon then
                    namePlate.playerFrame.auraIcons[i].icon:Hide()
                end
            end
        end
    end

    -- Get display settings
	local profile = GetActiveDisplayProfile()
	local alpha = (profile and profile.display and profile.display.alpha) or 1
	local scale = GetAuraDisplayScale()
    local usesElvUILayout = UsesElvUILayout()
    
    -- Создаем общий контейнерный фрейм для центральных фреймов
    local containerParent = GetAuraContainerParent(namePlate)
    if not namePlate.centerContainer then
        namePlate.centerContainer = CreateFrame("Frame", nil, containerParent)
        namePlate.centerContainer._suiPlateAura = true
    elseif namePlate.centerContainer:GetParent() ~= containerParent then
        namePlate.centerContainer:SetParent(containerParent)
    end
    namePlate.centerContainer._suiPlateAura = true
    namePlate.centerContainer:SetAlpha(alpha)
    namePlate.centerContainer:Show()
    if not usesElvUILayout then
        ApplyAuraContainerScale(namePlate, namePlate.centerContainer, "center", scale)
    end

    if not namePlate.controlFrame then
        namePlate.controlFrame = CreateFrame("Frame", nil, namePlate.centerContainer)
        namePlate.controlFrame:SetSize(ICON_SIZE_CONTROL, ICON_SIZE_CONTROL)
        namePlate.controlFrame:SetPoint("LEFT", namePlate.centerContainer, "LEFT", 0, 0)
    end

    if not namePlate.controlFrame.auraIcon then
        namePlate.controlFrame.auraIcon = CreateAuraIcon(namePlate.controlFrame, ICON_SIZE_CONTROL)
    end
    -- Re-apply canonical sizes after settings/recycling. ElvUI owns these same
    -- frames in the single final responsive pass below.
    if not usesElvUILayout then
        namePlate.controlFrame:SetSize(ICON_SIZE_CONTROL, ICON_SIZE_CONTROL)
        namePlate.controlFrame.auraIcon:SetSize(ICON_SIZE_CONTROL, ICON_SIZE_CONTROL)
        if namePlate.controlFrame.UpdateBorderSize then namePlate.controlFrame.UpdateBorderSize() end
    end
    
    -- Убеждаемся, что cooldownText и stackText созданы
    if not namePlate.controlFrame.cooldownText then
        local cooldownText = namePlate.controlFrame:CreateFontString(nil, "OVERLAY")
        cooldownText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
        cooldownText:SetPoint("CENTER", namePlate.controlFrame, "CENTER")
        cooldownText:SetTextColor(1, 1, 1, 1)
        namePlate.controlFrame.cooldownText = cooldownText
    end
    if not namePlate.controlFrame.stackText then
        local stackText = namePlate.controlFrame:CreateFontString(nil, "OVERLAY")
        stackText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        stackText:SetPoint("BOTTOMRIGHT", namePlate.controlFrame, "BOTTOMRIGHT", 2, -4)
        stackText:SetTextColor(1, 1, 0, 1)
        namePlate.controlFrame.stackText = stackText
    end

    if not namePlate.castFrame then
        namePlate.castFrame = CreateFrame("Frame", nil, namePlate.centerContainer)
        namePlate.castFrame:SetSize(ICON_SIZE_CAST, ICON_SIZE_CAST)
        namePlate.castFrame:SetPoint("RIGHT", namePlate.centerContainer, "RIGHT", 0, 0)
        namePlate.castFrame.auraIcon = CreateAuraIcon(namePlate.castFrame, ICON_SIZE_CAST)
    end
    if not usesElvUILayout then
        namePlate.castFrame:SetSize(ICON_SIZE_CAST, ICON_SIZE_CAST)
        namePlate.castFrame.auraIcon:SetSize(ICON_SIZE_CAST, ICON_SIZE_CAST)
        if namePlate.castFrame.UpdateBorderSize then namePlate.castFrame.UpdateBorderSize() end
    end
    
    -- Убеждаемся, что cooldownText и stackText созданы
    if not namePlate.castFrame.cooldownText then
        local cooldownText = namePlate.castFrame:CreateFontString(nil, "OVERLAY")
        cooldownText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
        cooldownText:SetPoint("CENTER", namePlate.castFrame, "CENTER")
        cooldownText:SetTextColor(1, 1, 1, 1)
        namePlate.castFrame.cooldownText = cooldownText
    end
    if not namePlate.castFrame.stackText then
        local stackText = namePlate.castFrame:CreateFontString(nil, "OVERLAY")
        stackText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        stackText:SetPoint("BOTTOMRIGHT", namePlate.castFrame, "BOTTOMRIGHT", 2, -4)
        stackText:SetTextColor(1, 1, 0, 1)
        namePlate.castFrame.stackText = stackText
    end

    -- Создаем общий контейнерный фрейм для mobility фреймов
    if not namePlate.mobilityContainer then
        namePlate.mobilityContainer = CreateFrame("Frame", nil, containerParent)
        namePlate.mobilityContainer._suiPlateAura = true
    elseif namePlate.mobilityContainer:GetParent() ~= containerParent then
        namePlate.mobilityContainer:SetParent(containerParent)
    end
    namePlate.mobilityContainer._suiPlateAura = true
    namePlate.mobilityContainer:SetSize(ICON_SIZE_MOBILITY + ICON_SIZE_OTHER + 4, ICON_SIZE_MOBILITY)
    if not usesElvUILayout then
        namePlate.mobilityContainer:ClearAllPoints()
        AnchorRightAuras(namePlate, RightX, RightY)
    end
    namePlate.mobilityContainer:SetAlpha(alpha)
    namePlate.mobilityContainer:Show()
    if not usesElvUILayout then
        ApplyAuraContainerScale(namePlate, namePlate.mobilityContainer, "right", scale)
    end

    if not namePlate.mobilityFrame then
        namePlate.mobilityFrame = CreateFrame("Frame", nil, namePlate.mobilityContainer)
        namePlate.mobilityFrame:SetSize(ICON_SIZE_MOBILITY, ICON_SIZE_MOBILITY)
        namePlate.mobilityFrame:SetPoint("LEFT", namePlate.mobilityContainer, "LEFT", 0, 0)
        namePlate.mobilityFrame.auraIcon = CreateAuraIcon(namePlate.mobilityFrame, ICON_SIZE_MOBILITY)
    end
    namePlate.mobilityFrame:SetSize(ICON_SIZE_MOBILITY, ICON_SIZE_MOBILITY)
    namePlate.mobilityFrame.auraIcon:SetSize(ICON_SIZE_MOBILITY, ICON_SIZE_MOBILITY)
    if namePlate.mobilityFrame.UpdateBorderSize then namePlate.mobilityFrame.UpdateBorderSize() end
    
    -- Убеждаемся, что cooldownText и stackText созданы
    if not namePlate.mobilityFrame.cooldownText then
        local cooldownText = namePlate.mobilityFrame:CreateFontString(nil, "OVERLAY")
        cooldownText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
        cooldownText:SetPoint("CENTER", namePlate.mobilityFrame, "CENTER")
        cooldownText:SetTextColor(1, 1, 1, 1)
        namePlate.mobilityFrame.cooldownText = cooldownText
    end
    if not namePlate.mobilityFrame.stackText then
        local stackText = namePlate.mobilityFrame:CreateFontString(nil, "OVERLAY")
        stackText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        stackText:SetPoint("BOTTOMRIGHT", namePlate.mobilityFrame, "BOTTOMRIGHT", 2, -4)
        stackText:SetTextColor(1, 1, 0, 1)
        namePlate.mobilityFrame.stackText = stackText
    end

    if not namePlate.otherFrame then
        namePlate.otherFrame = CreateFrame("Frame", nil, namePlate.mobilityContainer)
        namePlate.otherFrame:SetSize(ICON_SIZE_OTHER, ICON_SIZE_OTHER)
        namePlate.otherFrame:SetPoint("RIGHT", namePlate.mobilityContainer, "RIGHT", 0, 0)
        namePlate.otherFrame.auraIcon = CreateAuraIcon(namePlate.otherFrame, ICON_SIZE_OTHER)
    end
    namePlate.otherFrame:SetSize(ICON_SIZE_OTHER, ICON_SIZE_OTHER)
    namePlate.otherFrame.auraIcon:SetSize(ICON_SIZE_OTHER, ICON_SIZE_OTHER)
    if namePlate.otherFrame.UpdateBorderSize then namePlate.otherFrame.UpdateBorderSize() end
    
    -- Убеждаемся, что cooldownText и stackText созданы
    if not namePlate.otherFrame.cooldownText then
        local cooldownText = namePlate.otherFrame:CreateFontString(nil, "OVERLAY")
        cooldownText:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
        cooldownText:SetPoint("CENTER", namePlate.otherFrame, "CENTER")
        cooldownText:SetTextColor(1, 1, 1, 1)
        namePlate.otherFrame.cooldownText = cooldownText
    end
    if not namePlate.otherFrame.stackText then
        local stackText = namePlate.otherFrame:CreateFontString(nil, "OVERLAY")
        stackText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        stackText:SetPoint("BOTTOMRIGHT", namePlate.otherFrame, "BOTTOMRIGHT", 2, -4)
        stackText:SetTextColor(1, 1, 0, 1)
        namePlate.otherFrame.stackText = stackText
    end

    if not namePlate.playerFrame then
        -- Same normalized root parent as the other aura containers.
        namePlate.playerFrame = CreateFrame("Frame", nil, containerParent)
        namePlate.playerFrame._suiPlateAura = true
        CreateOtherAuraIcons(namePlate.playerFrame, ICON_SIZE_PLAYER)
    elseif namePlate.playerFrame:GetParent() ~= containerParent then
        namePlate.playerFrame:SetParent(containerParent)
    end
    namePlate.playerFrame._suiPlateAura = true
    if not usesElvUILayout then
        AnchorPlayerFrame(namePlate)
    elseif not IsPlayerAltRight() then
        local _, playerHeight = GetPlayerIconSize()
        namePlate.playerFrame:SetSize(ICON_SIZE_PLAYER * MAX_PLAYER_AURAS, playerHeight)
    end
    ApplyPlayerIconShapes(namePlate)
    namePlate.playerFrame:SetAlpha(alpha)
    if not usesElvUILayout then
        ApplyAuraContainerScale(namePlate, namePlate.playerFrame, "player", scale)
    end

    -- Verify GUID matches unitId before showing auras (double-check)
    if unitId and UnitExists(unitId) then
        local unitGUID = UnitGUID(unitId)
        if unitGUID and unitGUID ~= plateGUID then
            HidePlateAuras(namePlate)
            return
        end
    end
    
    -- Prefer live UnitAura only when unit token matches THIS plate GUID
    local foundAuras
    if auraSnapshot then
        foundAuras = auraSnapshot
    elseif unitId and UnitExists(unitId) and UnitGUID(unitId) == plateGUID then
        foundAuras = FindAllAuras(unitId)
    else
        foundAuras = guidAuras[plateGUID] or {}
        MergeStanceAura(foundAuras, plateGUID)
    end
    
    snapshotsInUse[foundAuras] = (snapshotsInUse[foundAuras] or 0) + 1
    -- Используем найденные ауры для всех фреймов
    local pair = profile and profile.display and profile.display.secondControl == true
    local first, firstID, second, secondID = FindBestAuraFromCache(foundAuras, CENTER_AURA_TYPES, pair)
    PaintAuraFrame(namePlate.controlFrame, first, firstID)
    if second and namePlate.controlFrame.auraIcon:IsShown() then
        local extra = Center.EnsureSecond(namePlate, ICON_SIZE_CONTROL)
        PaintAuraFrame(extra, second, secondID)
        namePlate.controlFrame._sarControlPlate, extra._sarControlPlate = namePlate, namePlate
    else
        namePlate.controlFrame._sarControlPlate = nil
        if namePlate.secondControlFrame then ResetAuraFrame(namePlate.secondControlFrame, false) end
    end
    PaintAuraFrame(namePlate.castFrame, FindBestAuraFromCache(foundAuras, CAST_AURA_TYPES))
    PaintAuraFrame(namePlate.mobilityFrame, FindBestAuraFromCache(foundAuras, MOBILITY_AURA_TYPES))
    PaintAuraFrame(namePlate.otherFrame, FindBestAuraFromCache(foundAuras, OTHER_AURA_TYPES))

    -- Commit layout after every slot has its final visibility. The standalone
    -- player helper keeps its immediate layout behavior for other callers.
    UpdateOtherAurasFromCache(namePlate, foundAuras, true)
    
    -- Обновляем позиции центральных фреймов после всех обновлений
    UpdateCenterFramesPosition(namePlate, scale)
    UpdateMobilityFramesPosition(namePlate)  
	ApplyAllPlateGlows(namePlate)
    if SuiTimer and SuiTimer.After and not namePlate._sarAuraSettlePending then
        namePlate._sarAuraSettlePending = true
        SuiTimer.After(0, function()
            namePlate._sarAuraSettlePending = nil
            if namePlate._sarAuraGUID and namePlate.IsShown and namePlate:IsShown() then
				-- Fallback can paint before ElvUI finishes configuring a recycled
				-- plate. Run the same final anchor pass Awesome receives after the
				-- UnitFrame is settled, so size and position share one code path.
				if UsesElvUILayout() then
					local layout = SarychUI and SarychUI.PlatesAurasElvUI
					if layout and layout.UpdateElvUIAuraAnchor then
						layout.UpdateElvUIAuraAnchor(namePlate, { source = "settled-paint" })
					end
				end
            end
        end)
    end

    local uses = (snapshotsInUse[foundAuras] or 1) - 1
    snapshotsInUse[foundAuras] = uses > 0 and uses or nil

end

function _G.sarPlatesAuras_UpdatePlateLayout(namePlate)
    if not namePlate then return end
    local visibility = SarychUI and SarychUI.NameplateVisibility
    if visibility and visibility:IsHidden(namePlate) then
        HidePlateAuras(namePlate)
        return
    end
    local totems = SarychUI and SarychUI.NameplateTotems
    if totems and totems:ShouldHideAuras(namePlate, namePlate.namePlateUnitToken, namePlate._sarAuraGUID) then
        HidePlateAuras(namePlate)
        return
    end
    UpdateCenterFramesPosition(namePlate)
	UpdateMobilityFramesPosition(namePlate)
	ApplyAllPlateGlows(namePlate)
end

local function OnNamePlateAdded_Auras(unitId)
	if not unitId then return end
	
	-- Verify unit exists
	if not UnitExists(unitId) then return end
	
	local unitGUID = UnitGUID(unitId)
	if not unitGUID then return end

	if removedPlates[unitGUID] then
		 removedPlates[unitGUID] = nil
	end

	-- Get nameplate by GUID (most reliable method)
	local namePlate = nil
	if UseAwesomeWotlk() then
		namePlate = GetNamePlateForUnit(unitId)
	else
		-- For LibNameplates, use GUID to get nameplate
		if LibNameplates then
			namePlate = LibNameplates:GetNameplateByGUID(unitGUID)
		end
		-- Fallback to unitId if GUID method fails
		if not namePlate then
			namePlate = GetNamePlateForUnit(unitId)
		end
	end
	
	-- Update auras using cached data by GUID
	if namePlate then
		local visibility = SarychUI and SarychUI.NameplateVisibility
		if visibility and visibility.Observe then visibility:Observe(namePlate, unitId, unitGUID) end
		guidToUnitIdMap[unitGUID] = unitId
		local update = _G.sarPlatesAuras_QueueUpdate or _G.UpdateAuras
		update(namePlate, unitId, unitGUID)
	end
end

-- Expose OnNamePlateAdded_Auras globally for module.lua
_G.OnNamePlateAdded_Auras = OnNamePlateAdded_Auras

local function IsNameplateAuraUnit(unitId)
    if not unitId then
        return false
    end
    if unitId:match("^nameplate") then
        return true
    end
    if namePlates and namePlates[unitId] then
        return true
    end
    if _G.ActiveNameplates and _G.ActiveNameplates[unitId] then
        return true
    end
    if GetNamePlateForUnit(unitId) then
        return true
    end
    local guid = UnitGUID(unitId)
    if guid and guidToUnitIdMap[guid] then
        return true
    end
    return false
end

local function IsPlatesAurasModuleEnabled()
    local mod = SarychUI and SarychUI.GetModule and SarychUI:GetModule("plates_auras", true)
    if mod and mod.IsModuleEnabled then
        return mod.IsModuleEnabled()
    end
    return true
end

local function OnStanceCombatLog(...)
    if not IsPlatesAurasModuleEnabled() then return end
    local event, source, sourceName, _, dest, spellID = SarychUI.CombatLog.Parse(...)
    local death = event == "UNIT_DIED" or event == "UNIT_DESTROYED" or event == "UNIT_DISSIPATES"
    if not death and not stanceIDs[spellID] then return end
    if event == "SPELL_CAST_SUCCESS" then dest = source end
    if not dest or dest == UnitGUID("player") then return end
    local visible = FindVisibleAuraPlate(dest, dest == source and sourceName or nil)
    local state = guidStances[dest]
    if death then
        if not state then return end
        guidStances[dest] = nil
    elseif event == "SPELL_AURA_REMOVED" then
        -- A delayed removal of the previous stance must not erase the new one.
        if not state or state.spellID ~= spellID then return end
        guidStances[dest] = nil
    elseif event == "SPELL_AURA_APPLIED" or event == "SPELL_AURA_REFRESH"
        or event == "SPELL_CAST_SUCCESS" then
        state = state or {}
        state.spellID, state.seenAt = spellID, GetTime()
        guidStances[dest] = state
    else
        return
    end
    -- Wrath stances are not returned by UnitAura. Preserve only the latest
    -- observed stance (like DR metadata) so a newly visible warrior is correct;
    -- an offscreen observation must not build aura entries or wake a renderer.
    if not visible then return end
    local auras = guidAuras[dest] or {}
    for id in pairs(stanceIDs) do auras[id] = nil end
    MergeStanceAura(auras, dest)
    guidAuras[dest] = auras
    guidCacheSeenAt[dest] = GetTime()
    UpdatePlateByGUID(dest)
end

local AURA_STATE_COMPARE_FIELDS = {
    "stackCount",
    "expirationTime",
    "duration",
    "caster",
    "type",
    "priority",
    "iconTexture",
    "debuffType",
    "isDebuff",
}

local function AreAuraEntriesEqual(oldEntry, newEntry)
    if oldEntry == newEntry then
        return true
    end
    if not oldEntry or not newEntry then
        return false
    end
    for i = 1, #AURA_STATE_COMPARE_FIELDS do
        local field = AURA_STATE_COMPARE_FIELDS[i]
        if oldEntry[field] ~= newEntry[field] then
            return false
        end
    end
    return true
end

local function AreAuraStatesEqual(oldAuras, newAuras)
    if oldAuras == newAuras then
        return true
    end
    if not oldAuras or not newAuras then
        return false
    end
    for spellId, oldEntry in pairs(oldAuras) do
        if not AreAuraEntriesEqual(oldEntry, newAuras[spellId]) then
            return false
        end
    end
    for spellId in pairs(newAuras) do
        if oldAuras[spellId] == nil then
            return false
        end
    end
    return true
end

-- Event bursts carry only a dirty visible plate into the shared next-frame
-- queue. Read the latest live snapshot once, then hand it to the renderer.
local function FlushAuraPaint(plate)
    local request = plate and plate._suiAuraPaintRequest
    if not request or not request.pending then return end
    local force = request.force
    request.pending, request.force = false, nil
    if not IsPlatesAurasModuleEnabled() then return end
    local visibility = SarychUI and SarychUI.NameplateVisibility
    if not plate.IsShown or not plate:IsShown() or (visibility and visibility:IsHidden(plate)) then return end
    local unit, guid = request.unit, request.guid
    if not guid then return end
    if unit and (not UnitExists(unit) or UnitGUID(unit) ~= guid) then return end
    if visibility and visibility.FindVisible and visibility:FindVisible(guid, nil, unit) ~= plate then return end
    local snapshot
    if unit then
        local previous = guidAuras[guid]
        snapshot = FindAllAuras(unit)
        if not force and plate._sarAuraGUID == guid and previous and AreAuraStatesEqual(previous, snapshot) then return end
    end
    _G.UpdateAuras(plate, unit, guid, snapshot)
end

function _G.sarPlatesAuras_QueueUpdate(plate, unit, guid, force)
    plate = NormalizeRootPlate(plate) or plate
    local visibility = SarychUI and SarychUI.NameplateVisibility
    if not plate or not plate.IsShown or not plate:IsShown() or (visibility and visibility:IsHidden(plate)) then return false end
    guid = guid or (unit and UnitGUID(unit))
    if not guid then return false end
    if visibility and visibility.FindVisible and visibility:FindVisible(guid, nil, unit) ~= plate then return false end
    local request = plate._suiAuraPaintRequest or {}
    -- Cache callbacks may already have changed guidAuras before this scan.
    -- Keep their repaint request when ordinary UNIT_AURA joins the same burst.
    request.force = force or (request.pending and request.guid == guid and request.force) or nil
    request.unit, request.guid, request.pending = unit, guid, true
    plate._suiAuraPaintRequest = request
    local scheduler = SarychUI and SarychUI.UpdateScheduler
    if scheduler and scheduler.Queue then
        scheduler:Queue(plate, FlushAuraPaint, plate, "src/modules/plates_auras/core.lua")
    else
        FlushAuraPaint(plate)
    end
    return true
end

local function OnUnitAura(unitId)
    if not unitId then return end
    if not IsPlatesAurasModuleEnabled() then return end
    if not IsNameplateAuraUnit(unitId) then return end

    -- Verify unit still exists
    if not UnitExists(unitId) then return end
    
    local unitGUID = UnitGUID(unitId)
    if not unitGUID then return end
    
    -- Get nameplate by GUID (most reliable method)
    local namePlate = nil
    if UseAwesomeWotlk() then
        namePlate = GetNamePlateForUnit(unitId) or FindVisibleAuraPlate(unitGUID, nil, unitId)
    else
        -- For LibNameplates, use GUID to get nameplate
        if LibNameplates then
            namePlate = LibNameplates:GetNameplateByGUID(unitGUID)
        end
        -- Fallback to unitId if GUID method fails
        if not namePlate then
            namePlate = GetNamePlateForUnit(unitId)
        end
    end
    
    -- Update auras using cached data by GUID
    if namePlate then
        if _G.sarPlatesAuras_QueueUpdate(namePlate, unitId, unitGUID) then guidToUnitIdMap[unitGUID] = unitId end
    end

end

local function OnNamePlateRemoved(unitId)
	local unitGUID = UnitGUID(unitId)
	if unitGUID then removedPlates[unitGUID] = GetTime() end

	if _G["ActiveNameplates"] then
		_G["ActiveNameplates"][unitId] = nil
	end
end

local function CleanupOldPlates()
	local currentTime = GetTime()

	for guid, disappearTime in pairs(removedPlates) do
        if (currentTime - disappearTime) > 10 then
            local unitId = guidToUnitIdMap[guid]
            local currentGUID = unitId and UnitGUID(unitId)
            local namePlate = unitId and currentGUID == guid and GetNamePlateForUnit(unitId)
            if namePlate and not namePlate:IsShown() then namePlate = nil end
            if not namePlate then
                -- A reused unit token now belongs to a different plate. Never
                -- clear that plate's unit-indexed state while evicting this GUID.
                if unitId and not currentGUID then
                    if _G.ActiveNameplates then _G.ActiveNameplates[unitId] = nil end
                    namePlates[unitId] = nil
                end
                guidToUnitIdMap[guid] = nil
                removedPlates[guid] = nil
			else
				removedPlates[guid] = nil
            end
        end
    end    
end

-- Combat log callbacks can cache auras for GUIDs that never had a visible
-- nameplate, so the removedPlates queue alone cannot reclaim those entries.
local AURA_CACHE_IDLE_TTL = 120
local AURA_CACHE_SWEEP_INTERVAL = 15
local lastAuraCacheSweep = 0
local lastLibAuraPrune = 0

local function IsGuidPlateVisible(guid)
	local unitId = guidToUnitIdMap[guid]
	if unitId and UnitGUID(unitId) == guid then
		local plate = GetNamePlateForUnit(unitId)
		if plate and plate.IsShown and plate:IsShown() then return true end
	end
	if LibNameplates and LibNameplates.GetNameplateByGUID then
		local plate = NormalizeRootPlate(LibNameplates:GetNameplateByGUID(guid))
		if plate and plate.IsShown and plate:IsShown() then return true end
	end
	return false
end

local function SweepGuidAuras(currentTime)
	for guid, state in pairs(guidStances) do
		if currentTime - state.seenAt >= AURA_CACHE_IDLE_TTL and not IsGuidPlateVisible(guid) then
			guidStances[guid] = nil
		end
	end
	for guid, unitId in pairs(guidToUnitIdMap) do
		if UnitGUID(unitId) ~= guid then
			guidToUnitIdMap[guid] = nil
		end
	end
	for unitId, plate in pairs(namePlates) do
		if not plate or not plate.IsShown or not plate:IsShown() then
			namePlates[unitId] = nil
		end
	end
	for guid, auras in pairs(guidAuras) do
		for spellID, aura in pairs(auras) do
			local expires = aura and tonumber(aura.expirationTime)
			if expires and expires > 0 and currentTime >= expires then
				auras[spellID] = nil
			end
		end
		if not next(auras) or (currentTime - (guidCacheSeenAt[guid] or 0) >= AURA_CACHE_IDLE_TTL
			and not IsGuidPlateVisible(guid)) then
			guidAuras[guid] = nil
			spareAuraSnapshots[guid] = nil
			guidCacheSeenAt[guid] = nil
		end
	end
end

local cleanupFrame = CreateFrame("Frame")
local function CleanupTick()
    if not IsPlatesAurasModuleEnabled() then
        return
    end
    CleanupOldPlates()
	local currentTime = GetTime()
	if currentTime - lastAuraCacheSweep >= AURA_CACHE_SWEEP_INTERVAL then
		lastAuraCacheSweep = currentTime
		SweepGuidAuras(currentTime)
	end
	if libAuraInfoRegistered and LibAuraInfo and LibAuraInfo.PruneStaleGUIDs
		and currentTime - lastLibAuraPrune >= 60 then
		lastLibAuraPrune = currentTime
		LibAuraInfo:PruneStaleGUIDs()
	end
end

local cleanupRunning = false
local function SetCleanupRunning(enabled)
    if cleanupRunning == enabled then return end
    cleanupRunning = enabled
    local scheduler = SarychUI and SarychUI.UpdateScheduler
    if scheduler then
        if enabled then
            scheduler:RegisterUpdate("plates_auras.cleanup", 5, CleanupTick)
        else
            scheduler:UnregisterUpdate("plates_auras.cleanup")
        end
    elseif enabled then
        cleanupFrame.elapsed = 0
        cleanupFrame:SetScript("OnUpdate", function(self, elapsed)
            self.elapsed = self.elapsed + elapsed
            if self.elapsed < 5 then return end
            self.elapsed = 0
            CleanupTick()
        end)
    else
        cleanupFrame:SetScript("OnUpdate", nil)
    end
end

local f = CreateFrame("Frame")

function _G.sarPlatesAuras_RegisterEvents()
    SetCleanupRunning(true)
    if f.__sarychEventsRegistered then
        return
    end
    if UseAwesomeWotlk() then
		frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
		frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    end
    AuraTracking:Subscribe("nameplateAuras", function(unit)
        local handler = f:GetScript("OnEvent")
        if handler then handler(f, "UNIT_AURA", unit) end
    end)
    AuraTracking:SubscribeCombat("nameplateStances", OnStanceCombatLog)
    f:RegisterEvent("PLAYER_TARGET_CHANGED")
	f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
    f:RegisterEvent("UNIT_TARGET")
    f.__sarychEventsRegistered = true
end

function _G.sarPlatesAuras_UnregisterEvents()
    SetCleanupRunning(false)
    AuraTracking:Unsubscribe("nameplateAuras")
    AuraTracking:UnsubscribeCombat("nameplateStances")
    frame:UnregisterAllEvents()
    f:UnregisterAllEvents()
    f.__sarychEventsRegistered = false
end

f:SetScript("OnEvent", function(self, event, unitId)
    if not IsPlatesAurasModuleEnabled() then
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
		if _G.sarPlatesAuras_PB_ClearCache then
			_G.sarPlatesAuras_PB_ClearCache()
		end
		_G.sarPlatesAuras_ClearCache()
    elseif event == "NAME_PLATE_UNIT_ADDED" then

        -- Awesome paints directly. Fallback still consumes this exact token when
        -- the API exists, instead of waiting for LibNameplates mouseover discovery.
        if UseAwesomeWotlk() then
            OnNamePlateAdded_Auras(unitId)
        else
            CollectUnitInfo(unitId)
        end
    elseif event == "UNIT_AURA" then
        if UseAwesomeWotlk() then
            OnUnitAura(unitId)
        elseif unitId and UnitExists(unitId) then
            -- PlateBuffs:UNIT_AURA -> CollectUnitInfo(unitID) for any existing unit
            CollectUnitInfo(unitId)
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        if not UseAwesomeWotlk() then
            CollectUnitInfo("target")
        end
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        if not UseAwesomeWotlk() then
            CollectUnitInfo("mouseover")
        end
    elseif event == "UNIT_TARGET" then
        -- PlateBuffs:UNIT_TARGET
        if not UseAwesomeWotlk() and unitId and not (UnitIsUnit and UnitIsUnit(unitId, "player")) then
            local targetId = unitId .. "target"
            if UnitExists(targetId) then
                CollectUnitInfo(targetId)
            end
        end
    elseif event == "NAME_PLATE_UNIT_REMOVED" then

        -- Only process if AwesomeWotlk mode is enabled
        if UseAwesomeWotlk() then
            OnNamePlateRemoved(unitId)
        end
    end
end)

-- Set alpha for all aura frames
function _G.sarPlatesAuras_SetAlpha(alpha)
    alpha = alpha or 1
    
    local namePlates = GetAllNamePlates()
    if not namePlates or #namePlates == 0 then return end
    for _, namePlate in ipairs(namePlates) do
        if namePlate.centerContainer then
            namePlate.centerContainer:SetAlpha(alpha)
        end
        if namePlate.mobilityContainer then
            namePlate.mobilityContainer:SetAlpha(alpha)
        end
        if namePlate.playerFrame then
            namePlate.playerFrame:SetAlpha(alpha)
        end
    end
    
    -- Also update active display profile in DB
    local profile = GetActiveDisplayProfile()
    if profile then
        if not profile.display then
            profile.display = {}
        end
        profile.display.alpha = alpha
    end
end

-- Set scale for all aura frames
function _G.sarPlatesAuras_SetScale(scale)
    scale = tonumber(scale) or 1
	_G.SAR_PLATES_AURAS_DISPLAY_MODE = GetActiveProfileMode()
	_G.SAR_PLATES_AURAS_DISPLAY_SCALE = scale

    local profile = GetActiveDisplayProfile()
    if profile then
        if not profile.display then
            profile.display = {}
        end
        profile.display.scale = scale
    end

    local namePlates = GetAllNamePlates()
    if not namePlates or #namePlates == 0 then return end

    if UsesElvUILayout() then
        local layout = SarychUI.PlatesAurasElvUI
        for _, namePlate in ipairs(namePlates) do
            if layout and layout.UpdatePlateResponsiveScale then
                layout.UpdatePlateResponsiveScale(namePlate, {
                    source = "set-scale",
                    baseScale = scale,
                })
			else
				if namePlate.centerContainer then namePlate.centerContainer:SetScale(scale) end
				if namePlate.mobilityContainer then namePlate.mobilityContainer:SetScale(scale) end
				if namePlate.playerFrame then namePlate.playerFrame:SetScale(scale) end
            end
        end
        return
    end

    for _, namePlate in ipairs(namePlates) do
        if namePlate.centerContainer then
            namePlate.centerContainer:SetScale(AuraContainerScale(scale))
        end
        if namePlate.mobilityContainer then
            namePlate.mobilityContainer:SetScale(AuraContainerScale(scale))
        end
        if namePlate.playerFrame then
            namePlate.playerFrame:SetScale(AuraContainerScale(scale))
        end
    end
end

local function ApplySizesToPlate(namePlate)
    if not namePlate then return end
    if namePlate.centerContainer then
        if not UsesElvUILayout() then
            AnchorCenterAuras(namePlate, CentrY)
        end
    end
    if namePlate.controlFrame then
        namePlate.controlFrame:SetSize(ICON_SIZE_CONTROL, ICON_SIZE_CONTROL)
        if namePlate.controlFrame.auraIcon then
            namePlate.controlFrame.auraIcon:SetSize(ICON_SIZE_CONTROL, ICON_SIZE_CONTROL)
        end
        if namePlate.controlFrame.UpdateBorderSize then namePlate.controlFrame.UpdateBorderSize() end
    end
    if namePlate.castFrame then
        namePlate.castFrame:SetSize(ICON_SIZE_CAST, ICON_SIZE_CAST)
        if namePlate.castFrame.auraIcon then
            namePlate.castFrame.auraIcon:SetSize(ICON_SIZE_CAST, ICON_SIZE_CAST)
        end
        if namePlate.castFrame.UpdateBorderSize then namePlate.castFrame.UpdateBorderSize() end
    end
    if namePlate.mobilityContainer then
        namePlate.mobilityContainer:SetSize(ICON_SIZE_MOBILITY + ICON_SIZE_OTHER + 4, ICON_SIZE_MOBILITY)
        if not UsesElvUILayout() then
            namePlate.mobilityContainer:ClearAllPoints()
            AnchorRightAuras(namePlate, RightX, RightY)
        end
    end
    if namePlate.mobilityFrame then
        namePlate.mobilityFrame:SetSize(ICON_SIZE_MOBILITY, ICON_SIZE_MOBILITY)
        if namePlate.mobilityFrame.auraIcon then
            namePlate.mobilityFrame.auraIcon:SetSize(ICON_SIZE_MOBILITY, ICON_SIZE_MOBILITY)
        end
        if namePlate.mobilityFrame.UpdateBorderSize then namePlate.mobilityFrame.UpdateBorderSize() end
    end
    if namePlate.otherFrame then
        namePlate.otherFrame:SetSize(ICON_SIZE_OTHER, ICON_SIZE_OTHER)
        if namePlate.otherFrame.auraIcon then
            namePlate.otherFrame.auraIcon:SetSize(ICON_SIZE_OTHER, ICON_SIZE_OTHER)
        end
        if namePlate.otherFrame.UpdateBorderSize then namePlate.otherFrame.UpdateBorderSize() end
    end
    if namePlate.playerFrame and namePlate.playerFrame.auraIcons then
        AnchorPlayerFrame(namePlate)
        ApplyPlayerIconShapes(namePlate)
    end
    if namePlate.centerContainer or namePlate.mobilityContainer then
        UpdateCenterFramesPosition(namePlate)
        UpdateMobilityFramesPosition(namePlate)
    end
    if UsesElvUILayout() then
        local layout = SarychUI and SarychUI.PlatesAurasElvUI
        if layout and layout.UpdateElvUIAuraAnchor then
            layout.UpdateElvUIAuraAnchor(namePlate)
        end
    end
end

local function ApplyTestVisualsToPlate(namePlate)
    if not IsTestModeEnabled() then return end
    if _G.SarPlatesAurasTest and namePlate.testAuras then
        if _G.SarPlatesAurasTest.DisplayTestAuras then
            _G.SarPlatesAurasTest.DisplayTestAuras(namePlate)
        end
        if _G.SarPlatesAurasTest.UpdateCenterFramesPosition then
            _G.SarPlatesAurasTest.UpdateCenterFramesPosition(namePlate)
        end
    end
end

-- Layout/sizes/positions only - без UpdateAuras (options sliders)
function _G.sarPlatesAuras_RerenderVisual()
    local namePlates = GetAllNamePlates()
    if not namePlates or #namePlates == 0 then return end
    for _, namePlate in ipairs(namePlates) do
        ApplySizesToPlate(namePlate)
        ApplyTestVisualsToPlate(namePlate)
    end
end

-- Safe rerender function used by options when test mode is active
function _G.sarPlatesAuras_Rerender()
    local namePlates = GetAllNamePlates()
    if not namePlates or #namePlates == 0 then return end

    for _, namePlate in ipairs(namePlates) do
        ApplySizesToPlate(namePlate)

        if IsTestModeEnabled() then
            ApplyTestVisualsToPlate(namePlate)
        elseif UseAwesomeWotlk() then
            local unitId = namePlate and namePlate.namePlateUnitToken or nil
            if unitId then
                _G.UpdateAuras(namePlate, unitId)
            end
        elseif _G.sarPlatesAuras_OnNonAwesomePlate then
            -- PlateBuffs AddOurStuffToPlate - paints only with Lib GUID
            -- Settings changed even when the current aura snapshot is identical.
            _G.sarPlatesAuras_OnNonAwesomePlate(namePlate, true)
        end
    end
end
