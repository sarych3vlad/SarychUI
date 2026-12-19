local SuiTimer = select(2, ...).Compat.Timer
-- SarychUI Plates Auras Module
-- Displays auras on nameplates

local moduleName = "plates_auras"
local module = {}

local layoutRefreshPending = false
local rerenderPending = false
local SETTINGS_DEBOUNCE = 0.05

-- Register module
SarychUI:RegisterModule(moduleName, module)

-- Local references
local L = SarychUI.L


-- Helper function to get settings
local function DB()
    return SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
end

local function CanonicalSpellID(id)
    local aliases = _G.sarPlatesAuras_SpellAliases
    return aliases and aliases[id] or id
end

local function MergeSpellRankSettings(spells)
    local ids = {}
    for id in pairs(spells) do
        if CanonicalSpellID(id) ~= id then ids[#ids+1] = id end
    end
    table.sort(ids, function(a,b) return a>b end)
    for _, id in ipairs(ids) do
        local canonical = CanonicalSpellID(id)
        local saved = spells[canonical] or {}
        spells[canonical] = saved
        -- Explicit settings on the retained rank win; older overrides fill
        -- missing fields instead of being discarded during the cleanup.
        for key, value in pairs(spells[id]) do
            if saved[key] == nil then saved[key] = value end
        end
        spells[id] = nil
    end
end

local PROFILE_MODES = { classic = true, elvui = true, legion = true }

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

local EMPTY_DISPLAY_PROFILE = {}
local function DefaultDisplayProfile(mode)
	local defaults = SarychUI.defaults and SarychUI.defaults.profile and SarychUI.defaults.profile.modules and SarychUI.defaults.profile.modules.plates_auras
	local profiles = defaults and defaults.profiles
	return profiles and (profiles[mode] or profiles.classic) or EMPTY_DISPLAY_PROFILE
end

function module:GetDefaultDisplayProfile(mode)
	return CopyTable(DefaultDisplayProfile(mode), {})
end

function module:MigrateProfiles()
	local db = DB()
	if not db then return end

	if db.profileVersion and db.profileVersion >= 1 and db.profiles and db.profiles.classic and db.profiles.classic.sizes then
		return
	end

	local classic = self:GetDefaultDisplayProfile("classic")

	if db.positions then
		for key, value in pairs(db.positions) do
			classic.positions[key] = value
		end
	end
	if db.sizes then
		for key, value in pairs(db.sizes) do
			classic.sizes[key] = value
		end
	end
	if db.display then
		for key, value in pairs(db.display) do
			classic.display[key] = value
		end
	end

	db.profiles = db.profiles or {}
	db.profiles.classic = classic

	if not db.profiles.elvui then
		db.profiles.elvui = self:GetDefaultDisplayProfile("elvui")
	end

	db.positions = nil
	db.sizes = nil
	db.display = nil
	db.profileVersion = 1
end

function module:EnsureProfiles()
	self:MigrateProfiles()
	local db = DB()
	if not db then return end

	db.profiles = db.profiles or {}

	for mode in pairs(PROFILE_MODES) do
		if not db.profiles[mode] then
			db.profiles[mode] = self:GetDefaultDisplayProfile(mode)
		end
		local profile = db.profiles[mode]
		-- Read immutable defaults; copy only a missing branch. This path also
		-- runs from live aura getters, so cloning both profiles here creates
		-- garbage on every plate update even after all migrations are complete.
		local defaults = DefaultDisplayProfile(mode)
		profile.positions = profile.positions or CopyTable(defaults.positions, {})
		profile.sizes = profile.sizes or CopyTable(defaults.sizes, {})
		profile.display = profile.display or CopyTable(defaults.display, {})
		if defaults.layout then
			profile.layout = profile.layout or CopyTable(defaults.layout, {})
			if defaults.layout.player then
				profile.layout.player = profile.layout.player or CopyTable(defaults.layout.player, {})
				if profile.layout.player.spacing == nil then
					profile.layout.player.spacing = defaults.layout.player.spacing or 2
				end
				if profile.layout.player.altRight == nil then
					profile.layout.player.altRight = defaults.layout.player.altRight and true or false
				end
			end
		end
		if mode == "elvui" and defaults.plateResponsiveScale then
			profile.plateResponsiveScale = profile.plateResponsiveScale or CopyTable(defaults.plateResponsiveScale, {})
			for slotName, slotDefaults in pairs(defaults.plateResponsiveScale) do
				if not profile.plateResponsiveScale[slotName] then
					profile.plateResponsiveScale[slotName] = CopyTable(slotDefaults, {})
				else
					for key, value in pairs(slotDefaults) do
						if profile.plateResponsiveScale[slotName][key] == nil then
							profile.plateResponsiveScale[slotName][key] = value
						end
					end
				end
			end
		end
	end

	if not db.profileVersion or db.profileVersion < 2 then
		local elvuiDefaults = self:GetDefaultDisplayProfile("elvui")
		if db.profiles and db.profiles.elvui and elvuiDefaults.layout and not db.profiles.elvui.layout then
			db.profiles.elvui.layout = CopyTable(elvuiDefaults.layout, {})
		end
		db.profileVersion = 2
	end

	if db.profileVersion < 3 and db.profiles and db.profiles.elvui and db.profiles.elvui.layout then
		for _, slot in pairs(db.profiles.elvui.layout) do
			if type(slot) == "table" then
				slot.offsetX = nil
				slot.offsetY = nil
			end
		end
		db.profileVersion = 3
	end

	if db.profileVersion < 4 then
		local elvuiDefaults = self:GetDefaultDisplayProfile("elvui")
		local elvuiProfile = db.profiles and db.profiles.elvui
		if elvuiProfile and elvuiDefaults and elvuiDefaults.plateResponsiveScale then
			elvuiProfile.plateResponsiveScale = elvuiProfile.plateResponsiveScale or CopyTable(elvuiDefaults.plateResponsiveScale, {})
			for slotName, slotDefaults in pairs(elvuiDefaults.plateResponsiveScale) do
				if not elvuiProfile.plateResponsiveScale[slotName] then
					elvuiProfile.plateResponsiveScale[slotName] = CopyTable(slotDefaults, {})
				else
					for key, value in pairs(slotDefaults) do
						if elvuiProfile.plateResponsiveScale[slotName][key] == nil then
							elvuiProfile.plateResponsiveScale[slotName][key] = value
						end
					end
				end
			end
		end
		db.profileVersion = 4
	end

	-- Bump barely-visible responsive scale defaults (old: ~+1.5% on target) to noticeable values.
	if db.profileVersion < 5 then
		local elvuiProfile = db.profiles and db.profiles.elvui
		local prs = elvuiProfile and elvuiProfile.plateResponsiveScale
		if prs then
			local center = prs.center
			if center and center.factor == 0.10 and center.maxBonus == 0.08 then
				center.factor = 0.55
				center.maxBonus = 0.20
			end
		end
		db.profileVersion = 5
	end

	-- Drop unused player plate-growth settings (center-only feature).
	if db.profileVersion < 6 then
		local elvuiProfile = db.profiles and db.profiles.elvui
		local prs = elvuiProfile and elvuiProfile.plateResponsiveScale
		if prs then
			prs.player = nil
		end
		db.profileVersion = 6
	end

	-- ElvUI's aura profile used scale=1 before the ElvUI-specific 0.8 default
	-- was introduced. Existing SavedVariables kept that old value forever, so
	-- fallback rendered 30 px while the established Awesome layout rendered
	-- the intended 24 px. Migrate only once; after this the user's slider value
	-- is respected normally, including an intentional change back to 1.
	if db.profileVersion < 7 then
		local elvuiProfile = db.profiles and db.profiles.elvui
		local display = elvuiProfile and elvuiProfile.display
		if display and tonumber(display.scale) == 1 then
			display.scale = 0.8
		end
		db.profileVersion = 7
	end

	-- Old ElvUI aura profiles could retain the classic right-block position.
	-- Normalize that exact legacy pair to the established Awesome placement.
	if db.profileVersion < 8 then
		local elvuiProfile = db.profiles and db.profiles.elvui
		local positions = elvuiProfile and elvuiProfile.positions
		if positions and tonumber(positions.RightX) == 5 and tonumber(positions.RightY) == -10 then
			positions.RightX = 10
			positions.RightY = 0
		end
		db.profileVersion = 8
	end
    -- Move only the former Legion default once; retain custom placements and
    -- allow the user to deliberately return to -10 after this migration.
    local profile = db.profiles.legion
    if profile and not profile.rightYVersion then
        local positions = profile and profile.positions
        if positions and (positions.RightY == nil or tonumber(positions.RightY) == -10) then
            positions.RightY = -15
        end
        profile.rightYVersion = 1
    end
end

function module:InstallElvUIHooks()
	local layout = SarychUI and SarychUI.PlatesAurasElvUI
	if layout and layout.TryInstallHooks then
		layout.TryInstallHooks()
	end
end

function module:GetActiveDisplayProfile()
	self:EnsureProfiles()
	local db = DB()
	if not db or not db.profiles then return nil end

	local mode = SarychUI.GetNameplateMode and SarychUI:GetNameplateMode() or "classic"
	if not db.profiles[mode] then
		mode = "classic"
	end
	return db.profiles[mode]
end

function module:GetActiveProfileMode()
	return SarychUI.GetNameplateMode and SarychUI:GetNameplateMode() or "classic"
end

function module:ResetDisplayProfile(mode)
	if not PROFILE_MODES[mode] then return false end
	self:EnsureProfiles()
	local db = DB()
	if not db then return false end
	db.profiles[mode] = self:GetDefaultDisplayProfile(mode)
	self:ApplySettings()
	return true
end

-- Initialize module
function module:Initialize()
    self:EnsureProfiles()
    self:InstallElvUIHooks()
    SarychUI.NameplateProvider:Subscribe("plates_auras", function()
        if not self._nameplateProviderActive then return end
        -- Reconnect the existing renderer: discard stale bindings and switch
        -- its native events / LibAuraInfo subscriptions as a single operation.
        self:Disable()
        self:Enable()
    end)
    -- Enable applies the final login profile after nameplate ownership is known.
    -- No aura renderer is subscribed during this preparation stage.
end

-- Enable module
function module:Enable()
    local db = DB()
    if not db or not db.enabled then return end
    self._nameplateProviderActive = true

    -- Apply settings from DB to globals
    self:ApplySettings()

    if _G.sarPlatesAuras_RegisterEvents then
        _G.sarPlatesAuras_RegisterEvents()
    end

    local useAwesomeWotlk = SarychUI.Compatibility:IsAwesomeWotlkEnabled()
    if useAwesomeWotlk then
        if _G.sarPlatesAuras_PB_Disable then
            _G.sarPlatesAuras_PB_Disable()
        end
        if _G.sarPlatesAuras_UnregisterLibAuraInfo then
            _G.sarPlatesAuras_UnregisterLibAuraInfo()
        end
    else
        if _G.sarPlatesAuras_PB_Enable then
            _G.sarPlatesAuras_PB_Enable()
        end
        if _G.sarPlatesAuras_RegisterLibAuraInfo then
            _G.sarPlatesAuras_RegisterLibAuraInfo()
        end
        -- PlateBuffs OnEnable: only register callbacks/events - no WorldFrame plate spray / arena seed.
        -- Visible plates are handled by Lib NewNameplate/FoundGUID; target/mouseover by those events.
        if UnitExists("target") and _G.sarPlatesAuras_CollectUnitInfo then
            _G.sarPlatesAuras_CollectUnitInfo("target")
        end
        if UnitExists("mouseover") and _G.sarPlatesAuras_CollectUnitInfo then
            _G.sarPlatesAuras_CollectUnitInfo("mouseover")
        end
    end

    if useAwesomeWotlk then
        -- Seed plates published before the addon subscribed to native events.
        local allPlates = SarychUI.NameplateProvider:GetNamePlates()
        for _, namePlate in ipairs(allPlates) do
            if namePlate and namePlate:IsShown() then
                local unitId = namePlate.namePlateUnitToken or namePlate.unit
                if unitId and UnitGUID(unitId) and _G.OnNamePlateAdded_Auras then
                    _G.OnNamePlateAdded_Auras(unitId)
                end
            end
        end
    end
end

-- Helper function to check if module is enabled
local function IsModuleEnabled()
    local db = DB()
    return db and db.enabled == true
end

-- Expose IsModuleEnabled for core.lua
module.IsModuleEnabled = IsModuleEnabled

-- Disable module
function module:Disable()
    local db = DB()
    self._nameplateProviderActive = false

    if _G.sarPlatesAuras_UnregisterEvents then
        _G.sarPlatesAuras_UnregisterEvents()
    end
    if _G.sarPlatesAuras_PB_Disable then
        _G.sarPlatesAuras_PB_Disable()
    end
    if _G.sarPlatesAuras_UnregisterLibAuraInfo then
        _G.sarPlatesAuras_UnregisterLibAuraInfo()
    end
    
    -- Stop test mode if active
    if _G.SarPlatesAurasTest and _G.SarPlatesAurasTest.testTimer and _G.SarPlatesAurasTest.StopTest then
        _G.SarPlatesAurasTest.StopTest()
    end
    
    -- Hide all auras when disabled
    if _G.sarPlatesAuras_GetAllNamePlates then
        local namePlates = _G.sarPlatesAuras_GetAllNamePlates()
        for _, namePlate in ipairs(namePlates) do
            if _G.sarPlatesAuras_HidePlateAuras then
                _G.sarPlatesAuras_HidePlateAuras(namePlate)
            end
            if namePlate.centerContainer then 
                namePlate.centerContainer:Hide()
                if namePlate.controlFrame then namePlate.controlFrame:Hide() end
                if namePlate.secondControlFrame then namePlate.secondControlFrame:Hide() end
                if namePlate.castFrame then namePlate.castFrame:Hide() end
            end
            if namePlate.mobilityContainer then 
                namePlate.mobilityContainer:Hide()
                if namePlate.mobilityFrame then namePlate.mobilityFrame:Hide() end
                if namePlate.otherFrame then namePlate.otherFrame:Hide() end
            end
            if namePlate.playerFrame then 
                namePlate.playerFrame:Hide()
            end
        end
    end
    if _G.sarPlatesAuras_ClearCache then
        _G.sarPlatesAuras_ClearCache()
    end
end

-- One list for persisted spell overrides and future profile transfer. Defaults
-- remain in the shared catalog; no spell names, textures or runtime caches here.
local SPELL_SETTING_FIELDS = {
    "type", "priority", "enabled", "highlight", "highlightColor", "glowType",
    "useGlowColor", "glowLines", "glowFrequency", "glowLength", "glowThickness",
    "glowScale", "glowBorder", "glowXOffset", "glowYOffset", "allowFromOthers",
    "customPriority", "duplicateType",
}
local defaultSpellEntries
local function DefaultSpellEntries()
    if not defaultSpellEntries then
        defaultSpellEntries = {}
        local catalog = SarychUI.Data and SarychUI.Data.AuraTracking
        for id, record in pairs(catalog and catalog.records or {}) do
            if record.nameplates and CanonicalSpellID(id) == id then
                defaultSpellEntries[id] = record.nameplates
            end
        end
    end
    return defaultSpellEntries
end

local function SyncSpellEntry(spellID, spellSettings)
    local data = _G.SPELL_DATA
    if not data then return end
    local defaults = DefaultSpellEntries()[spellID]
    if (spellSettings and spellSettings.removed) or (not defaults and not spellSettings) then
        data[spellID] = nil
        return
    end
    -- Keep existing entry identities: open options hold references to these.
    local entry = data[spellID] or {}
    data[spellID] = entry
    for key in pairs(entry) do entry[key] = nil end
    if defaults then CopyTable(defaults, entry) end
    for _, key in ipairs(SPELL_SETTING_FIELDS) do
        local value = spellSettings and spellSettings[key]
        if value ~= nil then entry[key] = CopyTable(value) end
    end
    if entry.enabled ~= nil then entry.enabled = entry.enabled ~= false and entry.enabled ~= 0 end
end

-- Only fill missing ranks. Keep these links out of CanonicalSpellID so a
-- profile switch or edit never merges or rewrites explicit per-ID settings.
local function SyncPlayerRanks(spells)
    local families = SarychUI.Data and SarychUI.Data.PlatePlayerRanks
    if not families then return end
    local data, defaults = _G.SPELL_DATA, DefaultSpellEntries()
    local links = {}
    for _, ranks in ipairs(families) do
        -- Prefer the highest configured player rank for unlisted siblings.
        for i = #ranks, 1, -1 do
            local source = CanonicalSpellID(ranks[i])
            local entry = data[source]
            if entry and (entry.type == "other" or entry.duplicateType == "other") then
                for _, id in ipairs(ranks) do
                    if not data[id] and not defaults[id] and not spells[id] and CanonicalSpellID(id) == id then
                        links[id] = source
                    end
                end
                break
            end
        end
    end
    SarychUI.PlatePlayerRankAliases = links
end

function module:SyncSpellDataFromDB(spellID)
    local db = DB()
    if not db or not _G.SPELL_DATA then return end
    db.spells = db.spells or {}
    MergeSpellRankSettings(db.spells)
    spellID = spellID and CanonicalSpellID(spellID)
    if spellID then
        SyncSpellEntry(spellID, db.spells[spellID])
    else
        -- Reset removed overrides/custom spells from the previous profile too.
        for id in pairs(_G.SPELL_DATA) do SyncSpellEntry(id, db.spells[id]) end
        for id in pairs(DefaultSpellEntries()) do
            if not _G.SPELL_DATA[id] then SyncSpellEntry(id, db.spells[id]) end
        end
        for id, settings in pairs(db.spells) do
            if not _G.SPELL_DATA[id] then SyncSpellEntry(id, settings) end
        end
        self._spellDataProfile = db
    end
    SyncPlayerRanks(db.spells)
end

-- Detached, versioned settings only. The future exporter can serialize this
-- through TransferEncode; collecting it must never change the active profile.
function module:GetPortableSettings()
    local db = DB()
    if not db then return end
    local settings = {}
    for _, key in ipairs({"enabled", "useAwesomeWotlk", "profileVersion", "profiles", "onlyMyAuras", "showUnregisteredDebuffs", "unregisteredDebuffsFromOthers", "disabledGroups"}) do
        if db[key] ~= nil then settings[key] = CopyTable(db[key]) end
    end
    settings.spells = {}
    for id, saved in pairs(db.spells or {}) do
        local entry = {}
        if saved.removed then
            entry.removed = true
        else
            for _, key in ipairs(SPELL_SETTING_FIELDS) do
                if saved[key] ~= nil then entry[key] = CopyTable(saved[key]) end
            end
        end
        if next(entry) then settings.spells[id] = entry end
    end
    MergeSpellRankSettings(settings.spells)
    return { version=1, settings=settings }
end

function module:ApplyProfileGlobals()
    local profile = self:GetActiveDisplayProfile()
    if not profile then return end
	_G.SAR_PLATES_AURAS_DISPLAY_MODE = self:GetActiveProfileMode()
	_G.SAR_PLATES_AURAS_DISPLAY_SCALE = tonumber(profile.display and profile.display.scale)
		or (_G.SAR_PLATES_AURAS_DISPLAY_MODE == "elvui" and 0.8 or 1)
    if profile.sizes then
        for key, value in pairs(profile.sizes) do
            _G[key] = value
        end
    end
    if profile.positions then
        for key, value in pairs(profile.positions) do
            _G[key] = value
        end
    end
    if profile.layout and profile.layout.player and profile.layout.player.spacing ~= nil then
        _G.PLAYER_ICON_SPACING = profile.layout.player.spacing
    else
        _G.PLAYER_ICON_SPACING = 2
    end
    _G.PLAYER_STANDARD_ICONS = (profile.layout and profile.layout.player and profile.layout.player.standardIcons) == true
    _G.PLAYER_ALT_RIGHT = (profile.layout and profile.layout.player and profile.layout.player.altRight) and true or false
end

function module:DoAuraRerenderNow()

    self:InstallElvUIHooks()
    if _G.SarPlatesAurasTest and _G.SarPlatesAurasTest.testTimer and _G.SarPlatesAurasTest.RefreshAllPlates then
        _G.SarPlatesAurasTest:RefreshAllPlates()
    elseif _G["sarPlatesAuras_Rerender"] then
        _G["sarPlatesAuras_Rerender"]()
    end

end

function module:DoAuraLayoutRefreshNow()

    self:InstallElvUIHooks()
    if _G.SarPlatesAurasTest and _G.SarPlatesAurasTest.testTimer and _G.SarPlatesAurasTest.RefreshAllPlates then
        _G.SarPlatesAurasTest:RefreshAllPlates()
    elseif _G["sarPlatesAuras_RerenderVisual"] then
        _G["sarPlatesAuras_RerenderVisual"]()
    elseif _G["sarPlatesAuras_Rerender"] then
        _G["sarPlatesAuras_Rerender"]()
    end

end

function module:ScheduleAuraLayoutRefresh()
    if layoutRefreshPending then return end
    layoutRefreshPending = true

    SuiTimer.After(SETTINGS_DEBOUNCE, function()
        layoutRefreshPending = false
        self:ApplyProfileGlobals()
        self:DoAuraLayoutRefreshNow()
    end)
end

function module:ScheduleAuraRerender()
    if rerenderPending then return end
    rerenderPending = true

    SuiTimer.After(SETTINGS_DEBOUNCE, function()
        rerenderPending = false
        self:ApplyProfileGlobals()
        self:SyncSpellDataFromDB()
        self:DoAuraRerenderNow()
    end)
end

function module:OnAuraDisplaySettingChanged(key, value)

    if key == "alpha" and _G["sarPlatesAuras_SetAlpha"] then
        _G["sarPlatesAuras_SetAlpha"](value)
    elseif key == "scale" and _G["sarPlatesAuras_SetScale"] then
        _G["sarPlatesAuras_SetScale"](value)
    elseif key == "cooldownEnabled" or key == "nativeDebuffColors" or key == "secondControl" then
        self:DoAuraRerenderNow()
    end

end

function module:OnAuraLayoutSettingChanged(section, key, value)


    -- Individual player icons are only placed during an aura pass, so switching the
    -- strip's shape needs a full rerender, not just a container re-anchor.
    -- Apply immediately: unchecking must restore the old strip + center seat at once.
    if (section == "sizes" and key == "MAX_PLAYER_AURAS")
        or (section == "layout" and (key == "player.altRight" or key == "spacing")) then
        self:ApplyProfileGlobals()
        self:DoAuraRerenderNow()
    else
        self:ScheduleAuraLayoutRefresh()
    end

end

function module:OnAuraDataSettingChanged(spellID, field, value)

    self:SyncSpellDataFromDB(spellID)
    self:ScheduleAuraRerender()
end

-- Apply settings from DB (full path - enable/init/add spell)
function module:ApplySettings()

    local db = DB()
    if not db then return end

    self:EnsureProfiles()
    local profile = self:GetActiveDisplayProfile()
    if not profile then return end

    self:SyncSpellDataFromDB()
    self:ApplyProfileGlobals()

    if profile.display then
        if profile.display.alpha and _G["sarPlatesAuras_SetAlpha"] then
            _G["sarPlatesAuras_SetAlpha"](profile.display.alpha)
        end
        if profile.display.scale and _G["sarPlatesAuras_SetScale"] then
            _G["sarPlatesAuras_SetScale"](profile.display.scale)
        end
    end


    if SarychUI.Compatibility:IsAwesomeWotlkEnabled() then
        if _G.sarPlatesAuras_PB_Disable then
            _G.sarPlatesAuras_PB_Disable()
        end
        if _G.sarPlatesAuras_UnregisterLibAuraInfo then
            _G.sarPlatesAuras_UnregisterLibAuraInfo()
        end
    elseif db.enabled then
        if _G.sarPlatesAuras_PB_Enable then
            _G.sarPlatesAuras_PB_Enable()
        end
        if _G.sarPlatesAuras_RegisterLibAuraInfo then
            _G.sarPlatesAuras_RegisterLibAuraInfo()
        end
    end

    layoutRefreshPending = false
    rerenderPending = false
    self:DoAuraRerenderNow()

end

-- Get SPELL_DATA for options
function module:GetSpellData()
    -- Disabled modules still expose their saved/custom catalogue in options.
    -- Build it on demand instead of doing a full renderer apply at ADDON_LOADED.
    local db = DB()
    if db and self._spellDataProfile ~= db then self:SyncSpellDataFromDB() end
    return _G["SPELL_DATA"] or {}
end

-- Add spell to SPELL_DATA
function module:AddSpell(spellID, spellType, priority, enabled, highlight)
    spellID = CanonicalSpellID(spellID)
    if not _G["SPELL_DATA"] then
        _G["SPELL_DATA"] = {}
    end
    
    -- Get spell info
    local spellName, _, spellIcon = GetSpellInfo(spellID)
    if not spellName then
        return false, "Spell ID not found"
    end
    
    local db = DB()
    if db then
        db.spells = db.spells or {}
        local saved = db.spells[spellID] or {}
        db.spells[spellID] = saved
        saved.removed = nil
        saved.type = spellType or "other"
        if saved.duplicateType == saved.type then saved.duplicateType = nil end
        saved.priority = priority or 100
        saved.enabled = enabled ~= false and enabled ~= 0
        if highlight ~= nil then saved.highlight = CopyTable(highlight) end
    end

    -- Apply settings
    self:ApplySettings()
    
    return true, "Spell added successfully"
end

-- Remove spell from SPELL_DATA
function module:RemoveSpell(spellID)
    spellID = CanonicalSpellID(spellID)
    local removed = false
    
    -- Remove from global SPELL_DATA
    if _G["SPELL_DATA"] and _G["SPELL_DATA"][spellID] then
        _G["SPELL_DATA"][spellID] = nil
        removed = true
    end
    
    -- Built-in removals need a tombstone; custom spells can simply be removed.
    local db = DB()
    if db then
        db.spells = db.spells or {}
        if DefaultSpellEntries()[spellID] then
            db.spells[spellID] = { removed=true }
            removed = true
        elseif db.spells[spellID] then
            db.spells[spellID] = nil
            removed = true
        end
    end

    if removed then
        -- Apply settings
        self:ApplySettings()
        return true, "Spell removed successfully"
    end
    
    return false, "Spell not found"
end

-- Test mode functions
function module:StartTestMode()
    if _G.SarPlatesAurasTest and _G.SarPlatesAurasTest.StartTest then
        _G.SarPlatesAurasTest.StartTest()
        return true
    end
    return false
end

function module:StopTestMode()
    local db=DB()
    if db then db.testModeEnabled=false end
    if _G.SarPlatesAurasTest and _G.SarPlatesAurasTest.StopTest then
        _G.SarPlatesAurasTest.StopTest()
        return true
    end
    return false
end

-- Expose for options
module.GetActiveDisplayProfile = module.GetActiveDisplayProfile
module.GetActiveProfileMode = module.GetActiveProfileMode
module.EnsureProfiles = module.EnsureProfiles
module.MigrateProfiles = module.MigrateProfiles
module.InstallElvUIHooks = module.InstallElvUIHooks
module.GetSpellData = module.GetSpellData
module.ApplySettings = module.ApplySettings
module.ApplyProfileGlobals = module.ApplyProfileGlobals
module.SyncSpellDataFromDB = module.SyncSpellDataFromDB
module.OnAuraDisplaySettingChanged = module.OnAuraDisplaySettingChanged
module.OnAuraLayoutSettingChanged = module.OnAuraLayoutSettingChanged
module.OnAuraDataSettingChanged = module.OnAuraDataSettingChanged
module.ScheduleAuraLayoutRefresh = module.ScheduleAuraLayoutRefresh
module.ScheduleAuraRerender = module.ScheduleAuraRerender
module.AddSpell = module.AddSpell
module.RemoveSpell = module.RemoveSpell
module.StartTestMode = module.StartTestMode
module.StopTestMode = module.StopTestMode
