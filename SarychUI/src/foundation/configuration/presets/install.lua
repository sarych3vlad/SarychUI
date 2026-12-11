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
		if type(profile) == "table" and not profile._suiBaselineVersion then
			Data.Fill(profile, old)
			profile._suiBaselineVersion = self.ProfileBaselineVersion
		end
	end
	preserve(SarychUIDB.profile)
	for _, profile in pairs(SarychUIDB.profiles) do preserve(profile) end
	self.defaults.profile = Data.Project(old, self.ProfileBaseline)
	-- Current distance policy is separate from baseline 1 used by old exports.
	self.defaults.profile.addons.autolos.profiles.classic.anchorToName = old.addons.autolos.profiles.classic.anchorToName


	local recommended = Data.Copy(self.ProfileBaseline)
	-- Seed settings added after the immutable export baseline was recorded.
	Data.Fill(recommended, self.defaults.profile)
	recommended.addons.autolos.profiles.classic.anchorToName = self.defaults.profile.addons.autolos.profiles.classic.anchorToName
	-- Update preset policy without changing baseline 1 used by saved exports.
	local icons = recommended.modules.minimap.addonButtons.icons
	for buttonID, angle in pairs(self.MinimapButtonDefaultAngles) do
		local settings = icons[buttonID] or { managed = true, shown = true, radius = 82, scale = 1 }
		settings.angle = angle
		icons[buttonID] = settings
	end
	local plateUnits = recommended._linkedAddonProfiles.ElvUI_NamePlates.nameplates.units
	plateUnits.FRIENDLY_PLAYER.castbar.iconPosition = "LEFT"
	plateUnits.FRIENDLY_NPC.castbar.iconPosition = "LEFT"
    for key, value in pairs(self.NameplateComboArtDefaults) do
        plateUnits.TARGET.comboPoints[key] = value
    end
	-- Current policy for both plate styles; baseline 1 remains immutable for exports.
	for _, profile in ipairs({ self.defaults.profile, recommended }) do
        -- Current Classic policy must override the immutable export baseline,
        -- and is inherited by CleanSlate / first-run seeding below.
        local indicators = profile.modules.health_indicators
        local current = old.modules.health_indicators
        indicators.scale = current.scale
        indicators.classicScaleEnabled = current.classicScaleEnabled
        indicators.comboPoints = Data.Copy(current.comboPoints)

		-- PRD geometry is current product policy, not the historical export
		-- baseline. Otherwise module resets read the old 180 / 7 / 6 / 2 values.
		profile.modules.player_resources.totems = nil -- Retired standalone panel.
		local resourcePlate = profile.modules.player_resources.plate
		for _, key in ipairs({ "width", "healthHeight", "powerHeight", "gap",
			"nativeX", "nativeY", "nativeTopInset", "nativeBottomInset",
			"nativeRuneAnchor", "nativeRuneY", "nativeRuneSpacing", "nativeRuneScale",
			"comboAnchor", "comboY", "comboSpacing", "comboScale" }) do
			resourcePlate[key] = old.modules.player_resources.plate[key]
		end
		for _, style in ipairs({ "classic", "elvui" }) do
			profile.modules.plates_auras.profiles[style].display.cooldownEnabled = true
		end
	end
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
	-- Preset content can evolve without altering the versioned wire baseline or
	-- injecting server-specific phrases into every character's chat settings.
	recommended.modules.chat.spamCustomList = Data.Copy(self.RecommendedChatFilters)
	recommended.modules.chat.spamEnabledList = Data.Copy(self.RecommendedChatFilters)
	recommended.modules.chat.spamFilterEnabled = 1
	for _, profile in pairs({ recommended, blank }) do
		profile._suiBaselineVersion = self.ProfileBaselineVersion
	end
	self.BuiltinProfiles = { Recommended = recommended, CleanSlate = blank }
	self.BuiltinProfileMeta = {
		Recommended = { revision = 9, displayName = "ui.profiles.recommended", golden = true },
		CleanSlate = { revision = 8, displayName = "ui.profiles.clean_slate", golden = true },
	}
	local key = SarychUI_ResolveSavedProfileKey()
	if type(SarychUIDB.profiles[key]) ~= "table" then
		local profile = {}
		self:SeedStandardProfile(profile)
		SarychUIDB.profiles[key] = profile
	end
end
