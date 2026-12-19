local Data = SarychUI.ProfileData

-- Shared product defaults for the SarychUI target-combo style and built-in profiles.
SarychUI.NameplateComboArtDefaults = {
    style = "sarych",
    artAnchor = "TOP", artScale = .4, artSpacing = 15, artXOffset = 0, artYOffset = 30,
}

-- Shared by preset installation and defaults for newly discovered minimap icons.
-- Historical layout, using the actual WCollections widget names. AwesomeCVar
-- keeps its configured baseline position. This list never creates UI rows.
SarychUI.MinimapButtonDefaultAngles = {
	AwesomeCVarMinimapButton = 1,
	LibDBIcon10_AtlasLoot = 190,
	LibDBIcon10_Details = 130,
	["LibDBIcon10_WCollections - Collections"] = 300,
	["LibDBIcon10_WCollections - Transmogrify"] = 320,
	LibDBIcon10_WeakAuras = 60,
}

-- Only adjust new copies, never the wire baseline or existing personal settings.
-- Check the incoming opt-in, not ClientMode (which describes the outgoing profile).
function SarychUI:FilterProfileCapabilities(profile)
    local modules, addons = profile.modules, profile.addons
    local provider, api = self.NameplateProvider, self.NativeAPI
    local plates = modules.plates_auras
    local extended = plates and plates.useAwesomeWotlk == true and provider
        and provider.IsAvailable and provider:IsAvailable()
    local root = type(_G.Sarych) == "table" and _G.Sarych or {}
    local function bundled(path)
        if not (api and api.GetFunction) then return false end
        local fn, source = api:GetFunction(path)
        return source == "Sarych API" and type(fn) == "function"
    end
    if not extended then
        if plates then plates.useAwesomeWotlk = false end
        if addons.autolos then addons.autolos.enabled = false end
    end
    local outlines = api and api.UnitOutlines
    if modules.unit_outlines and not (extended and outlines and outlines.HasExtensions and outlines:HasExtensions()) then
        modules.unit_outlines.enabled = false
    end
    local anchor = root.EditMode and root.EditMode.PlayerFrame
    if modules.auras and not (extended and anchor and anchor.available and bundled("Auras.SetConsolidationRules")) then
        modules.auras.consolidateForeignBuffs = false
    end
    local plate = modules.player_resources and modules.player_resources.plate
    local resources = root.PersonalResource
    if plate and plate.nativeAnchor ~= nil and not (extended and resources and resources.IsReady
        and resources.IsReady() and resources.SetEnabled and resources.GetPosition) then
        plate.nativeAnchor = 0
    end
    local media = _G.SarychNativeStyle
    if modules.interface_style and not (extended and media and media.apiVersion == 1 and media.ready) then
        modules.interface_style.barTexturesEnabled = false
        modules.interface_style.systemFontEnabled = false
    end
    local flash = api and api.IsAvailable and api:IsAvailable("FlashWindow")
    if addons.FlashWindow and not flash then addons.FlashWindow.enabled = false end
    if modules.cc and not (extended and flash and bundled("FlashWindowCS2")) then modules.cc.inviteSoundCS2 = 0 end
    return profile
end

function SarychUI:SeedStandardProfile(profile)
	for k in pairs(profile) do profile[k] = nil end
	-- Startup/reset policy is independent of the immutable export baseline.
	for k, v in pairs(self.BuiltinProfiles.CleanSlate) do profile[k] = Data.Copy(v) end
	profile._suiBaselineVersion = self.ProfileBaselineVersion
end

function SarychUI:InstallStandardDefaults()
	local old = self.defaults.profile
	SarychUIDB = SarychUIDB or {}
	SarychUIDB.profiles = SarychUIDB.profiles or {}
	local function preserve(profile)
        if type(profile) ~= "table" then return end
        if not profile._suiBaselineVersion then
            Data.Fill(profile, old)
        elseif profile._suiBaselineVersion == 1 then
            -- Restore previously inherited values before registering new AceDB defaults.
            Data.Fill(profile, self.ProfileV1Inherited)
        else
            return
        end
        profile._suiBaselineVersion = self.ProfileBaselineVersion
    end
	preserve(SarychUIDB.profile)
	for _, profile in pairs(SarychUIDB.profiles) do preserve(profile) end
	self.defaults.profile = Data.Project(old, self.ProfileBaseline)

    local recommended = Data.Copy(self.ProfileBaseline)
    Data.Fill(recommended, self.defaults.profile)
    recommended.modules.chat.spamCustomList = Data.Copy(self.RecommendedChatFilters)
    recommended.modules.chat.spamEnabledList = Data.Copy(self.RecommendedChatFilters)
	local blank = Data.Copy(recommended)
	for _, module in pairs(blank.modules) do module.enabled = false end
	blank.modules.party_abilities.masterEnabled = false
	-- The loot style selector owns pretty_lootalert's enabled flag; native mode
	-- prevents the coordinator from enabling it again during startup.
	blank.modules.loot.mode = "classic"
	for _, addon in pairs(blank.addons) do addon.enabled = false end
	if blank.frameworks and blank.frameworks.unitframelayers then
		blank.frameworks.unitframelayers.enabled = false
	end
    -- A blank UI must not change camera, bar visibility or chat filtering.
    blank._clientSettings = nil
    blank.modules.chat.spamCustomList = {}
    blank.modules.chat.spamEnabledList = {}
    blank.modules.chat.spamFilterEnabled = 0
    blank.modules.plates_auras.useAwesomeWotlk = false
    self:FilterProfileCapabilities(blank)
	for _, profile in pairs({ recommended, blank }) do
		profile._suiBaselineVersion = self.ProfileBaselineVersion
	end
	self.BuiltinProfiles = { Recommended = recommended, CleanSlate = blank }
	self.BuiltinProfileMeta = {
		Recommended = { revision = 10, displayName = "ui.profiles.recommended", golden = true },
		CleanSlate = { revision = 9, displayName = "ui.profiles.clean_slate", golden = true },
	}
	local key = SarychUI_ResolveSavedProfileKey()
	if type(SarychUIDB.profiles[key]) ~= "table" then
		local profile = {}
		self:SeedStandardProfile(profile)
		SarychUIDB.profiles[key] = profile
	end
end
