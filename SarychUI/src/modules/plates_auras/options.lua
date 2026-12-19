-- SarychUI Plates Auras Module Options

local format = string.format

local moduleName = "plates_auras"
local L = SarychUI.L

-- Get module
local module = SarychUI:GetModule(moduleName)
if not module then return end

-- Check if Ace3 is available
if not LibStub or not LibStub("AceConfig-3.0", true) then
	return
end

-- Full refresh (enable/init/system toggles only)
local function RefreshModule()
	if module and module.ApplySettings then
		module:ApplySettings()
	end
end

local function OnDisplaySetting(key, value)
	if module.OnAuraDisplaySettingChanged then
		module:OnAuraDisplaySettingChanged(key, value)
	end
end


local function OnLayoutSetting(section, key, value)
	local dragging = SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging()
	if module.OnAuraLayoutSettingChanged then
		module:OnAuraLayoutSettingChanged(section, key, value)
	end
	-- Preview already follows via SetLiveValue/LayoutLive while dragging.
	if dragging then
		return
	end
	local preview = SarychUI.PlatesAurasLayoutPreview
	if preview then
		if preview.ClearLiveValue then
			preview:ClearLiveValue(key)
		end
		if preview.SetActiveKey then
			preview:SetActiveKey(key)
		end
		if preview.RefreshAll then
			preview:RefreshAll()
		end
	end
end

local function OnDisplaySettingPreview(key, value)
	local dragging = SarychUI and SarychUI.IsOptionsSliderDragging and SarychUI.IsOptionsSliderDragging()
	OnDisplaySetting(key, value)
	if dragging then
		return
	end
	local preview = SarychUI.PlatesAurasLayoutPreview
	if preview then
		if preview.ClearLiveValue then
			preview:ClearLiveValue(key)
		end
		if preview.SetActiveKey then
			preview:SetActiveKey(key)
		end
		if preview.RefreshAll then
			preview:RefreshAll()
		end
	end
end

local function GetProfileModeLabel()
	local mode = module.GetActiveProfileMode and module:GetActiveProfileMode() or "classic"
	if mode == "legion" then return SarychUI:T("ui.action_bars.blizzard_interface") .. " (Legion)" end
	if mode == "elvui" then
		return L and (L["ElvUI Nameplates"] or SarychUI:T("ui.options_e75dd9a064")) or SarychUI:T("ui.options_e75dd9a064")
	end
	return L and (L["Classic WoW Nameplates"] or "Classic WoW") or "Classic WoW"
end

local function ProfileModeInfoText()
	local mode = module.GetActiveProfileMode and module:GetActiveProfileMode() or "classic"
	local modeLabel = GetProfileModeLabel()
	-- ElvUI mode: same green as «Обнаружен»; classic stays gold.
	local modeColor = (mode == "elvui") and "|cff00ff00" or "|cFFFFD700"
	local coloredMode = modeColor .. tostring(modeLabel) .. "|r"
	return SarychUI:T("ui.options_a5fe99b009") .. coloredMode
end

local function LayoutPreviewOpt(tab)
	return {
		type = "description",
		name = " ",
		order = 0,
		width = "full",
		suiLayoutPreview = tab or "sizes",
		suiLayoutPreviewNotice = ProfileModeInfoText,
	}
end

local function OnDataSetting(spellID, field, value)
	if module.OnAuraDataSettingChanged then
		module:OnAuraDataSettingChanged(spellID, field, value)
	end
	local preview = SarychUI.PlatesAurasLayoutPreview
	if preview and preview.RefreshSelectedSpell then preview:RefreshSelectedSpell() end
end

local function DisplayProfile()
	if module.EnsureProfiles then
		module:EnsureProfiles()
	end
	if module.GetActiveDisplayProfile then
		return module:GetActiveDisplayProfile()
	end
	return nil
end

local function ProfileSizes()
	local profile = DisplayProfile()
	if not profile then return {} end
	profile.sizes = profile.sizes or {}
	return profile.sizes
end

local function ProfilePositions()
	local profile = DisplayProfile()
	if not profile then return {} end
	profile.positions = profile.positions or {}
	return profile.positions
end

local function ProfileDisplay()
	local profile = DisplayProfile()
	if not profile then return {} end
	profile.display = profile.display or {}
	return profile.display
end

local function ProfileLayoutPlayer()
	local profile = DisplayProfile()
	if not profile then return {} end
	profile.layout = profile.layout or {}
	profile.layout.player = profile.layout.player or {}
	return profile.layout.player
end

local function IsElvUIProfileMode()
	return (module.GetActiveProfileMode and module:GetActiveProfileMode()) == "elvui"
end

local function ProfileLayoutSlot(slotName)
	local profile = DisplayProfile()
	if not profile then return {} end
	profile.layout = profile.layout or {}
	profile.layout[slotName] = profile.layout[slotName] or {}
	return profile.layout[slotName]
end

local function RefreshOptionsDisabledState()
	-- Options window re-evaluates dependents after every set on its own; this is
	-- only kept for paths that write the profile outside a set handler.
	if SarychUI and SarychUI.NotifySarychUIOptionsChange then
		SarychUI:NotifySarychUIOptionsChange()
	elseif SarychUI and SarychUI.RefreshConfig then
		SarychUI:RefreshConfig()
	end
end

function module:ConfirmResetDisplayProfile()
	if not SarychUI.ShowReloadPopup then return end
	local db = SarychUI.db.profile.modules[moduleName]
	local mode = self:GetActiveProfileMode()
	local message = format(SarychUI:T("ui.plates_auras.reset_all_confirm"), GetProfileModeLabel())
	SarychUI:ShowReloadPopup(message, nil, function()
		-- The dialog belongs to the profile that was open when it was requested.
		if SarychUI.db.profile.modules[moduleName] ~= db then return end
		if not self:ResetDisplayProfile(mode) then return end
		local preview = SarychUI.PlatesAurasLayoutPreview
		if preview then preview:ClearLiveValue() end
		RefreshOptionsDisabledState()
	end)
end

local GLOW_DEFAULTS = (SarychUI.PlatesAurasGlow and SarychUI.PlatesAurasGlow.defaults) or {
	glowType = "border",
	useGlowColor = false,
	glowLines = 8,
	glowFrequency = 0.25,
	glowLength = 10,
	glowThickness = 1,
	glowScale = 1,
	glowBorder = false,
	glowXOffset = 0,
	glowYOffset = 0,
}

local GLOW_TYPE_VALUES = {
	border = "ui.options_bc95a266c9",
	ACShine = "ui.options_a7997a24f2",
	Pixel = "ui.options_9037862e2c",
	buttonOverlay = "ui.options_322e460afc",
	proc = "ui.cooldowns.proc_glow",
	__order = { "border", "ACShine", "Pixel", "buttonOverlay", "proc" },
}

local function SpellOverride(spellID)
	local db = SarychUI.db.profile.modules[moduleName]
	db.spells = db.spells or {}
	if not db.spells[spellID] then
		db.spells[spellID] = {}
	end
	return db.spells[spellID]
end

local function IsSpellHighlightOn(spellID, spell)
	local db = SarychUI.db.profile.modules[moduleName]
	local spellDb = db.spells and db.spells[spellID]
	if spellDb and spellDb.highlight ~= nil then
		return spellDb.highlight ~= false and spellDb.highlight ~= 0
	end
	return spell.highlight ~= nil and spell.highlight ~= false and spell.highlight ~= 0
end

local function GetSpellGlowField(spellID, spell, field)
	local db = SarychUI.db.profile.modules[moduleName]
	local spellDb = db.spells and db.spells[spellID]
	if spellDb and spellDb[field] ~= nil then
		return spellDb[field]
	end
	if spell and spell[field] ~= nil then
		return spell[field]
	end
	return GLOW_DEFAULTS[field]
end

local function SetSpellGlowField(spellID, field, value, refresh)
	local spellDb = SpellOverride(spellID)
	spellDb[field] = value
	OnDataSetting(spellID, field, value)
	if refresh then
		RefreshOptionsDisabledState()
	end
end

local function GetSpellGlowType(spellID, spell)
	return GetSpellGlowField(spellID, spell, "glowType") or "border"
end

local function OnLayoutSlotSetting(slotName, key, value)
	local slot = ProfileLayoutSlot(slotName)
	slot[key] = value
	OnLayoutSetting("layout", slotName .. "." .. key, value)
	-- offsetMode toggles lock/unlock sibling factor sliders.
	if key == "offsetMode" then
		RefreshOptionsDisabledState()
	end
end

-- Center-only: grow CC/cast icons when ElvUI plate scale changes.
local RESPONSIVE_SCALE_DEFAULTS = {
	center = { enabled = true, factor = 0.55, maxBonus = 0.20 },
}

local function ProfileResponsiveScale(slotName)
	local profile = DisplayProfile()
	if not profile then return {} end
	profile.plateResponsiveScale = profile.plateResponsiveScale or {}
	local defaults = RESPONSIVE_SCALE_DEFAULTS[slotName]
	local cfg = profile.plateResponsiveScale[slotName]
	if type(cfg) ~= "table" then
		cfg = {}
		profile.plateResponsiveScale[slotName] = cfg
	end
	if defaults then
		if cfg.enabled == nil then cfg.enabled = defaults.enabled end
		if cfg.factor == nil then cfg.factor = defaults.factor end
		if cfg.maxBonus == nil then cfg.maxBonus = defaults.maxBonus end
	end
	return cfg
end

local function ResponsiveScaleValue(slotName, key)
	local cfg = ProfileResponsiveScale(slotName)
	local value = cfg[key]
	if value ~= nil then
		return value
	end
	local defaults = RESPONSIVE_SCALE_DEFAULTS[slotName]
	return defaults and defaults[key]
end

local function OnResponsiveScaleSetting(slotName, key, value)
	local cfg = ProfileResponsiveScale(slotName)
	cfg[key] = value
	OnLayoutSetting("plateResponsiveScale", slotName .. "." .. key, value)
end

local function IsSlotProportional(slotName)
	return ProfileLayoutSlot(slotName).offsetMode == "proportional"
end

-- Hook AceConfigDialog to remove character limit from EditBox inputs
local AceConfigDialog = LibStub and LibStub("AceConfigDialog-3.0", true)
if AceConfigDialog then
	-- Hook the creation of input controls
	local originalBuildGroup = AceConfigDialog.BuildGroup
	if originalBuildGroup then
		local function BuildGroupHook(self, group, parent, options, path, appName)
			local result = originalBuildGroup(self, group, parent, options, path, appName)
			-- After building, find all EditBox controls and remove character limit
			if result and result.children then
				for i = 1, #result.children do
					local child = result.children[i]
					if child and child.type == "EditBox" and child.editbox then
						-- Remove character limit (0 means unlimited)
						child.editbox:SetMaxBytes(0)
						child.editbox:SetMaxLetters(0)
					end
				end
			end
			return result
		end
		AceConfigDialog.BuildGroup = BuildGroupHook
	end
end

-- Spell type order (matching BigDebuffs structure)
local order = {
	immunities = 1,
	cc = 2,
	silence = 3,
	interrupts = 4,
	roots = 5,
	disarm = 6,
	buffs_defensive = 7,
	buffs_offensive = 8,
	buffs_other = 9,
	snare = 10,
	other = 11,
}

-- Resolve categories when building options, after the current UI locale is applied.
local function GetTypeNames()
	local names = {}
	for key in pairs(order) do names[key] = (L and L[key]) or key end
	return names
end

local function AvailableSpellTypes()
	local names = GetTypeNames()
	for group, types in pairs(SarychUI.PlatesAuraCategories) do
		if not SarychUI.IsPlateAuraGroupEnabled(group) then
			for _, kind in ipairs(types) do names[kind] = nil end
		end
	end
	return names
end

-- Cache spell names and icons
local SpellNames = {}
local SpellIcons = {}
-- Build spells configuration table (similar to BigDebuffs)
-- This function rebuilds the structure dynamically
local pendingSpell
local function BuildSpells(typeNames, reroute)
	local Spells = {}
	local spellData = module:GetSpellData() or {}
	
	for spellID, spell in pairs(spellData) do
		if type(spell) == "table" and spell.type and spell.type ~= "cast" then
			-- Create group for spell type if not exists
			Spells[spell.type] = Spells[spell.type] or {
				name = typeNames[spell.type] or spell.type,
				type = "group",
				order = order[spell.type] or 100,
				args = {},
			}
			
			-- Create spell entry
			local key = "spell" .. spellID
			Spells[spell.type].args[key] = {
				type = "group",
				get = function(info)
					local name = info[#info]
					local db = SarychUI.db.profile.modules[moduleName]
					return db.spells[spellID] and db.spells[spellID][name]
				end,
				set = function(info, value)
					local name = info[#info]
					local db = SarychUI.db.profile.modules[moduleName]
					if not db.spells[spellID] then
						db.spells[spellID] = {}
					end
					db.spells[spellID][name] = value
					OnDataSetting(spellID, name, value)
				end,
				name = function(info)
					local name = SpellNames[spellID]
					if not name then
						name = GetSpellInfo(spellID)
						SpellNames[spellID] = name
					end
					return name or ("ID " .. spellID)
				end,
				icon = function()
					local icon = SpellIcons[spellID]
					if not icon then
						icon = select(3, GetSpellInfo(spellID))
						SpellIcons[spellID] = icon
					end
					return icon
				end,
				desc = function()
					return "|cffFFD100Spell ID: |r" .. spellID
				end,
				args = {
					-- Top-level so two-pane detail lifts it to the title «Включить».
					-- Own get/set: custom /sui UI does not inherit parent group handlers.
					enabled = {
						type = "toggle",
						name = L and (L["Enabled"] or SarychUI:T("ui.enable_a54eaf37")) or SarychUI:T("ui.enable_a54eaf37"),
						desc = L and (L["Show this spell on nameplates"] or SarychUI:T("ui.options_66b639a969")) or SarychUI:T("ui.options_66b639a969"),
						width = "normal",
						order = 1,
						get = function()
							local db = SarychUI.db.profile.modules[moduleName]
							local spellDb = db.spells and db.spells[spellID]
							local value
							if spellDb and spellDb.enabled ~= nil then
								value = spellDb.enabled
							else
								value = spell.enabled
							end
							if value == nil then
								return true
							end
							return value ~= false and value ~= 0
						end,
						set = function(_, value)
							local db = SarychUI.db.profile.modules[moduleName]
							db.spells = db.spells or {}
							if not db.spells[spellID] then
								db.spells[spellID] = {}
							end
							local on = (value == true or value == 1)
							db.spells[spellID].enabled = on
							OnDataSetting(spellID, "enabled", on)
							if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
						end,
					},
					priority = {
						type = "group",
						inline = true,
						name = L and (L["Spell Priority"] or SarychUI:T("ui.options_f7d08f1402")) or SarychUI:T("ui.options_f7d08f1402"),
						args = {
							customPriority = {
								name = L and (L["Custom Priority"] or SarychUI:T("ui.options_11a48e654b")) or SarychUI:T("ui.options_11a48e654b"),
								suiTooltip = function()
                                    return "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\group_frames\\engine\\CompactRaidFrame\\Media\\FriendsFrame\\InformationIcon.blp:12:12|t "
                                        .. SarychUI:T("ui.plates_auras.spell_priority_note")
                                end,
								type = "toggle",
								order = 1,
								get = function()
									local db = SarychUI.db.profile.modules[moduleName]
									return db.spells[spellID] and db.spells[spellID].customPriority or false
								end,
								set = function(info, value)
									local db = SarychUI.db.profile.modules[moduleName]
									if not db.spells[spellID] then
										db.spells[spellID] = {}
									end
									db.spells[spellID].customPriority = value
									if not value then
										db.spells[spellID].priority = nil
									end
									OnDataSetting(spellID, "customPriority", value)
								end,
							},
							priority = {
								name = L and (L["Priority"] or SarychUI:T("ui.options_b5b6ddbf62")) or SarychUI:T("ui.options_b5b6ddbf62"),
								desc = "ui.plates_auras.spell_priority_note",
								type = "range",
								min = 1,
								max = 999,
								step = 1,
								order = 2,
								disabled = function()
									local db = SarychUI.db.profile.modules[moduleName]
									return not db.spells[spellID] or not db.spells[spellID].customPriority
								end,
								get = function()
									local db = SarychUI.db.profile.modules[moduleName]
									-- Use custom priority if set, otherwise use default from spell data
									return (db.spells[spellID] and db.spells[spellID].priority) or spell.priority or 1
								end,
								set = function(info, value)
									local db = SarychUI.db.profile.modules[moduleName]
									if not db.spells[spellID] then
										db.spells[spellID] = {}
									end
									db.spells[spellID].priority = value
									db.spells[spellID].customPriority = true
									OnDataSetting(spellID, "priority", value)
								end,
							},
						},
					},
					highlight = {
						type = "group",
						inline = true,
						name = "ui.glow_a4d6b553",
						suiTwoCol = true,
						args = {
							enabled = {
								name = "ui.show_glow_66edb6d2",
								desc = "ui.show_a_glow_on_this_spell_s_icon_ef0abc3a",
								type = "toggle",
								order = 1,
								get = function()
									return IsSpellHighlightOn(spellID, spell)
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "highlight", value and 1 or 0, true)
								end,
							},
							glowType = {
								name = "ui.type_d4a6795c",
								type = "select",
								order = 2,
								values = GLOW_TYPE_VALUES,
								get = function()
									return GetSpellGlowType(spellID, spell)
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowType", value, true)
								end,
							},
							useGlowColor = {
								name = "ui.use_custom_color_007e9eca",
								desc = "ui.if_unchecked_the_default_color_is_used_usually_y_063d6364",
								type = "toggle",
								order = 3,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									return GetSpellGlowType(spellID, spell) == "border"
								end,
								get = function()
									return GetSpellGlowField(spellID, spell, "useGlowColor") and true or false
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "useGlowColor", value and true or false, true)
								end,
							},
							color = {
								name = "ui.color_92ab62ad",
								desc = "ui.glow_color_and_opacity_opens_the_standard_color__7cf23acb",
								type = "color",
								hasAlpha = true,
								order = 4,
								hidden = function()
									return not IsSpellHighlightOn(spellID, spell)
								end,
								disabled = function()
									if GetSpellGlowType(spellID, spell) == "border" then
										return false
									end
									return not GetSpellGlowField(spellID, spell, "useGlowColor")
								end,
								get = function()
									local named = {
										blue = {0, 0.2, 0.5, 1},
										gold = {0.8, 0.6, 0.2, 1},
										purple = {0.6, 0, 1.0, 1},
										green = {0.1, 0.6, 0.1, 1},
									}
									local db = SarychUI.db.profile.modules[moduleName]
									local spellDb = db.spells[spellID]
									local hc = (spellDb and spellDb.highlightColor) or spell.highlightColor
									if type(hc) == "table" then
										if type(hc[1]) == "number" then
											return hc[1], hc[2] or 0.2, hc[3] or 0.5, hc[4] or 1
										end
										if type(hc.r) == "number" then
											return hc.r, hc.g or 0.2, hc.b or 0.5, hc.a or 1
										end
									elseif type(hc) == "string" and named[hc] then
										local c = named[hc]
										return c[1], c[2], c[3], c[4]
									end
									return 0, 0.2, 0.5, 1
								end,
								set = function(_, r, g, b, a)
									SetSpellGlowField(spellID, "highlightColor", { r or 0, g or 0.2, b or 0.5, a or 1 })
								end,
							},
							glowLines = {
								name = "ui.lines_or_particles_f8c2a0e0",
								type = "range",
								order = 5,
								min = 1,
								max = 30,
								step = 1,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									local glowType = GetSpellGlowType(spellID, spell)
									return glowType == "buttonOverlay" or glowType == "border" or glowType == "proc"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowLines")) or 8
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowLines", value)
								end,
							},
							glowFrequency = {
								name = "ui.frequency_913df43b",
								type = "range",
								order = 6,
								min = -2,
								max = 2,
								step = 0.05,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									local glowType = GetSpellGlowType(spellID, spell)
									return glowType == "buttonOverlay" or glowType == "border" or glowType == "proc"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowFrequency")) or 0.25
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowFrequency", value)
								end,
							},
							glowLength = {
								name = "ui.length_f3954de2",
								type = "range",
								order = 7,
								min = 1,
								max = 20,
								step = 0.05,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									return GetSpellGlowType(spellID, spell) ~= "Pixel"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowLength")) or 10
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowLength", value)
								end,
							},
							glowThickness = {
								name = "ui.thickness_3c149a80",
								type = "range",
								order = 8,
								min = 0.05,
								max = 20,
								step = 0.05,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									return GetSpellGlowType(spellID, spell) ~= "Pixel"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowThickness")) or 1
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowThickness", value)
								end,
							},
							glowXOffset = {
								name = "ui.x_offset_0b923c73",
								type = "range",
								order = 9,
								min = -100,
								max = 100,
								step = 0.5,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									local glowType = GetSpellGlowType(spellID, spell)
									return glowType == "buttonOverlay" or glowType == "border" or glowType == "proc"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowXOffset")) or 0
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowXOffset", value)
								end,
							},
							glowYOffset = {
								name = "ui.y_offset_f7f3fdd7",
								type = "range",
								order = 10,
								min = -100,
								max = 100,
								step = 0.5,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									local glowType = GetSpellGlowType(spellID, spell)
									return glowType == "buttonOverlay" or glowType == "border" or glowType == "proc"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowYOffset")) or 0
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowYOffset", value)
								end,
							},
							glowScale = {
								name = "ui.scale_e037e967",
								type = "range",
								order = 11,
								min = 0.05,
								max = 10,
								step = 0.05,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									return GetSpellGlowType(spellID, spell) ~= "ACShine"
								end,
								get = function()
									return tonumber(GetSpellGlowField(spellID, spell, "glowScale")) or 1
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowScale", value)
								end,
							},
							glowBorder = {
								name = "ui.border_6eeed8a0",
								type = "toggle",
								order = 12,
								hidden = function()
									if not IsSpellHighlightOn(spellID, spell) then
										return true
									end
									return GetSpellGlowType(spellID, spell) ~= "Pixel"
								end,
								get = function()
									return GetSpellGlowField(spellID, spell, "glowBorder") and true or false
								end,
								set = function(_, value)
									SetSpellGlowField(spellID, "glowBorder", value and true or false)
								end,
							},
						},
					},
					allowFromOthers = {
						type = "group",
						inline = true,
						name = L and (L["Allow from Other Players"] or SarychUI:T("ui.options_d784ec939b")) or SarychUI:T("ui.options_d784ec939b"),
						hidden = function()
							local db = SarychUI.db.profile.modules[moduleName]
							local currentType = (db.spells[spellID] and db.spells[spellID].type) or spell.type or "other"
							return SarychUI.PlateAuraDisplayType(currentType) ~= "other" and spell.duplicateType ~= "other"
						end,
						args = {
							enabled = {
								name = L and (L["Allow from Other Players"] or SarychUI:T("ui.options_d784ec939b")) or SarychUI:T("ui.options_d784ec939b"),
								desc = L and (L["Allow this spell to be displayed in 'other' category even if cast by other players"] or SarychUI:T("ui.options_2fbdc8d396")) or SarychUI:T("ui.options_2fbdc8d396"),
								type = "toggle",
								order = 1,
								get = function()
									local db = SarychUI.db.profile.modules[moduleName]
									return (db.spells[spellID] and db.spells[spellID].allowFromOthers) == true
								end,
								set = function(info, value)
									local db = SarychUI.db.profile.modules[moduleName]
									if not db.spells[spellID] then
										db.spells[spellID] = {}
									end
									db.spells[spellID].allowFromOthers = value
									OnDataSetting(spellID, "allowFromOthers", value)
								end,
							},
						},
					},
					remove = {
						type = "group",
						inline = true,
						name = "",
						order = 999,
						args = {
							removeButton = {
								name = L and (L["Remove Spell"] or SarychUI:T("ui.options_f45839d47b")) or SarychUI:T("ui.options_f45839d47b"),
								desc = L and (L["Remove this spell from the list"] or SarychUI:T("ui.options_caf17335ee")) or SarychUI:T("ui.options_caf17335ee"),
								type = "execute",
								order = 1,
								width = "full",
								confirm = function()
									local spellName = GetSpellInfo(spellID) or ("ID " .. spellID)
									return format(L and (L["Are you sure you want to remove %s?"] or SarychUI:T("ui.options_063f16be19")) or SarychUI:T("ui.options_063f16be19"), spellName)
								end,
								func = function()
									local spellName = GetSpellInfo(spellID) or ("ID " .. spellID)
									local success, message = module:RemoveSpell(spellID)
									if not success then
										print(SarychUI:T("ui.options_f429c3179b") .. (message or SarychUI:T("ui.options_1047bb7bef")))
										return
									end
									print(SarychUI:T("ui.options_9912d87de8") .. spellName .. " (ID: " .. spellID .. ")")
									RefreshModule()
									-- Same path as adding a spell: GetOptions() rebuilds the list.
									if SarychUI.RebuildModuleOptions then
										SarychUI:RebuildModuleOptions(moduleName)
									elseif SarychUI.NotifySarychUIOptionsChange then
										SarychUI:NotifySarychUIOptionsChange()
									end
								end,
							},
						},
					},
				},
		}  -- End of Spells[spell.type].args[key]
			local entry = Spells[spell.type].args[key]
			local controls = entry.args
			for key, toggleKey in pairs({ priority="customPriority", highlight="enabled", allowFromOthers="enabled" }) do
				local group = controls[key]
				group.suiHeaderToggleKey = toggleKey
				group.suiHideEmptyPanel = true
				if group.args[toggleKey] then group.args[toggleKey].name = "ui.enable_a54eaf37" end
			end
			local choosingDuplicate = false
			local function Destinations()
				local names = AvailableSpellTypes()
				names[spell.type] = nil
				names[SarychUI.PlateAuraDisplayType(spell.type)] = nil
				return names
			end
			controls.move = {
				type="group", inline=true, order=998, name="ui.plates_auras.move_spell",
				args={
					destination={
						type="select", name="", width="full", suiFullRow=true, order=1,
						values=Destinations, suiPlaceholder="ui.spell_type_a8e05dbc",
						get=function() return nil end,
						disabled=function() return not next(Destinations()) end,
						set=function(_, kind)
							if not Destinations()[kind] then return end
							local saved = SpellOverride(spellID)
							saved.type = kind
							if saved.duplicateType == kind then saved.duplicateType = nil end
							pendingSpell = spellID
							OnDataSetting(spellID, "type", kind)
							SarychUI:RebuildModuleOptions(moduleName)
						end,
					},
				},
			}
			local function SetDuplicate(kind)
				local previous = spell.duplicateType
				choosingDuplicate = false
				if previous ~= kind then
					SpellOverride(spellID).duplicateType = kind
					OnDataSetting(spellID, "duplicateType", kind)
					reroute()
					if previous then pendingSpell = spellID end
					-- An active search may gain or lose an entire tab without changing
					-- the visible editor's hidden flags.
					local core = SarychUI.OptionsCore
					if core and core.ScheduleSmartRefresh then core:ScheduleSmartRefresh(true) end
				end
				RefreshOptionsDisabledState()
			end
			controls.duplicate = {
				type="group", inline=true, order=901, name="ui.plates_auras.duplicate_spell_type",
				suiHeaderToggleKey="enabled", suiHideEmptyPanel=true,
				args={
					enabled={
						type="toggle", name="ui.enable_a54eaf37", order=0,
						get=function() return choosingDuplicate or spell.duplicateType ~= nil end,
						disabled=function() return not spell.duplicateType and not next(Destinations()) end,
						set=function(_, value)
							if value == true or value == 1 then
								choosingDuplicate = true
								RefreshOptionsDisabledState()
							else
								SetDuplicate(nil)
							end
						end,
					},
					destination={
						type="select", name="", width="full", suiFullRow=true, order=1,
						hidden=function() return not choosingDuplicate and not spell.duplicateType end,
						values=Destinations, suiPlaceholder="ui.spell_type_a8e05dbc",
						get=function() return spell.duplicateType end,
						set=function(_, value) if Destinations()[value] then SetDuplicate(value) end end,
					},
				},
			}
			controls.priority.name = "ui.plates_auras.custom_spell_priority"
			controls.priority.args.priority.hidden = function()
				return not controls.priority.args.customPriority.get()
			end
			controls.highlight.name = "ui.show_glow_66edb6d2"
			controls.highlight.args.glowType.name = ""
			controls.highlight.args.glowType.width = "full"
			controls.highlight.args.glowType.suiFullRow = true
			controls.highlight.args.glowType.hidden = function() return not IsSpellHighlightOn(spellID, spell) end
			entry.suiOnSelect = function()
				local preview = SarychUI.PlatesAurasLayoutPreview
				if preview then preview:SetSelectedSpell(spellID) end
			end
			entry.suiDetailTitleMeta = tostring(spellID)
			entry.suiDetailTitleDivider = true
			entry.suiTitleAccent = true
			entry.suiBodyDisabled = function() return not entry.args.enabled.get() end
			entry.suiLiveBodyDisabled = true
			local function GuardControls(args)
				for _, control in pairs(args) do
					if control.type == "group" then
						GuardControls(control.args or {})
					else
						local previous = control.disabled
						control.disabled = function(...)
							if entry.suiBodyDisabled() then return true end
							if type(previous) == "function" then return previous(...) end
							return previous or false
						end
					end
				end
			end
			for field, control in pairs(entry.args) do
				if field ~= "enabled" then GuardControls({control}) end
			end
		end
	end  -- End of for spellID, spell in pairs(spellData) do
	
	return Spells
end  -- End of function BuildSpells()

local function NewSpellLookup()
	local catalog = SarychUI.Data and SarychUI.Data.AuraTracking
	return SarychUI.OptionsSearch:NewSpellLookup(function() return module:GetSpellData() end,
		_G.sarPlatesAuras_SpellAliases, catalog and catalog.records)
end

local function CopyGroup(group, args)
	local copy = {}
	for key, value in pairs(group) do copy[key] = value end
	copy.args = args
	return copy
end

-- A second view of the same settings, without actions affecting the original.
local function DuplicateView(entry, spell, kind, source)
	local args = {}
	for key, control in pairs(entry.args) do
		if key ~= "duplicate" and key ~= "move" and key ~= "remove" then args[key] = control end
	end
	args.origin = {
		type="group", inline=true, order=entry.args.duplicate.order,
		name=format(SarychUI:T("ui.plates_auras.copy_from"), source),
		args={
			removeCopy={
				type="execute", width="full", order=1, name="ui.plates_auras.remove_copy",
				func=function()
					if spell.duplicateType == kind then entry.args.duplicate.args.enabled.set(nil, false) end
				end,
			},
		},
	}
	local view = CopyGroup(entry, args)
	-- The shared fields have their own guards. Allow unlinking a disabled spell.
	view.suiBodyDisabled, view.suiLiveBodyDisabled = nil, nil
	return view
end

-- Keep the catalogue intact for edits, category changes and the global options search.
local function AttachSpellFilter(spells)
	local query, changed = "", false
	local names = {}
	spells.suiInlineTabFilter = {
		type="input", name="ui.plates_auras.spell_filter",
		get=function() return query end,
		set=function(_, value)
			query, changed = value or "", true
		end,
	}
	function spells._filterView(core, path)
		local added = pendingSpell
		pendingSpell = nil
		if query == "" and not added and not changed then return spells end
		local search = SarychUI.OptionsSearch
		local text = search:Fold(query)
		local words = {}
		for word in text:gmatch("[^ ]+") do words[#words+1] = word end
		local number = text:match("^%d+$") and tonumber(text)
		local aliases = _G.sarPlatesAuras_SpellAliases
		local exact = added or (number and (aliases and aliases[number] or number))
		local function Score(key, entry)
			local digits = key:match("^spell(%d+)$")
			if not digits then return end
			if exact and tonumber(digits) == exact then return 0 end
			if number then return digits:find(text, 1, true) and 2 or nil end
			if text == "" then return 3 end
			local name = names[key]
			if not name then
				name = search:Fold(entry.name())
				names[key] = name
			end
			if name == text then return 0 end
			for _, word in ipairs(words) do
				if not name:find(word, 1, true) then return end
			end
			return name:sub(1, #text) == text and 1 or 2
		end
		local view = CopyGroup(spells, {})
		local best, bestGroup, bestType, bestKey
		local matches = {}
		for groupKey, group in pairs(spells.args) do
			local branch = CopyGroup(group, {})
			view.args[groupKey] = branch
			for kind, page in pairs(group.args) do
				local result = CopyGroup(page, {addSpell=page.args.addSpell})
				branch.args[kind] = result
				for key, entry in pairs(page.args) do
					local score = Score(key, entry)
					if score then
						result.args[key] = entry
						matches[result], matches[branch] = true, true
						if not best or score < best or (score == best and (key < bestKey or (key == bestKey and kind == entry._primaryType))) then
							best, bestGroup, bestType, bestKey = score, groupKey, kind, key
						end
					end
				end
			end
		end
		local root = table.concat(path, "/")
		core._inlineTabState = core._inlineTabState or {}
		local navigate = added or (changed and text ~= "")
		for groupKey, branch in pairs(view.args) do
			if best and text ~= "" and not matches[branch] then
				view.args[groupKey] = nil
			else
				for kind, page in pairs(branch.args) do
					if best and text ~= "" and not matches[page] then
						branch.args[kind] = nil
					elseif not best and text ~= "" then
						page._emptyText = "ui.search.empty"
					else
						page._revealSelection = changed or added ~= nil
					end
				end
			end
		end
		if navigate and bestGroup then
			core._inlineTabState[root] = bestGroup
			core._inlineTabState[root .. "/" .. bestGroup] = bestType
			view.args[bestGroup].args[bestType]._preferredKey = bestKey
		end
		changed = false
		return view
	end
end

-- Module options
function module:GetOptions()
	local RouteSpellEntries
	local typeNames = GetTypeNames()
	local testModeOpt = {
		type = "execute",
		name = "ui.options_ec1868c5a7",
		suiTestActive = function()
			local db = SarychUI.db.profile.modules[moduleName]
			return db and db.testModeEnabled
		end,
		desc = "ui.show_random_icons_on_nearby_existing_nameplates__c2e599f3",
		func = function()
			local db = SarychUI.db.profile.modules[moduleName]
			if not db then return end
			local value = not db.testModeEnabled
			db.testModeEnabled = value
			if value then
				module:StartTestMode()
			else
				module:StopTestMode()
			end
			SarychUI:NotifySarychUIOptionsChange()
		end,
		disabled = function()
			return not (SarychUI.db.profile.modules[moduleName] and SarychUI.db.profile.modules[moduleName].enabled)
		end,
		hidden = function()
			return not (SarychUI.db.profile.modules[moduleName] and SarychUI.db.profile.modules[moduleName].enabled)
		end,
	}

	local spellIDToAdd = ""

	local function TryAddSpell(value, category)
		spellIDToAdd = value or ""
		local spellID = SarychUI.OptionsSearch:DraftSpellID(spellIDToAdd)
		if not spellID then
			print(SarychUI:T("ui.options_113fb3578e"))
			return
		end
		local spellName = GetSpellInfo(spellID)
		if not spellName then
			print(SarychUI:T("ui.options_38a1135102") .. spellID .. SarychUI:T("ui.options_29f17fb7d8"))
			return
		end
		if not AvailableSpellTypes()[category] then return end
		local success, message = module:AddSpell(spellID, category, 100, true, nil)
		if success then
			print(SarychUI:T("ui.options_bf7af6689a") .. spellName .. " (ID: " .. spellID .. SarychUI:T("ui.options_cccedc8768") .. (typeNames[category] or category) .. ")")
			spellIDToAdd = ""
			local aliases = _G.sarPlatesAuras_SpellAliases
			pendingSpell = aliases and aliases[spellID] or spellID
			RefreshModule()
			if SarychUI.RebuildModuleOptions then
				SarychUI:RebuildModuleOptions(moduleName)
			elseif SarychUI.NotifySarychUIOptionsChange then
				SarychUI:NotifySarychUIOptionsChange()
			end
		else
			print(SarychUI:T("ui.options_f429c3179b") .. (message or SarychUI:T("ui.options_1047bb7bef")))
		end
	end
	local function BuildAddSpell(category)
		return {
			type="group", name="ui.add_spell_7324ee9c", order=0, inline=true, suiOneRowAdd=true,
			args={
				spellID={
					type="input", name="ui.plates_auras.spell_filter", order=1,
					_inputSearch=NewSpellLookup, suiSaveButton=SarychUI:T("ui.options_559a87f7cc"),
					get=function() return spellIDToAdd end,
					suiOnDraft=function(text) spellIDToAdd = text or "" end,
					set=function(_, value) TryAddSpell(value, category) end,
				},
			},
		}
	end

	local options = {
		type = "group",
		name = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t " .. (L and (L["Plates Auras"] or SarychUI:T("ui.options_c1d832336d")) or SarychUI:T("ui.options_c1d832336d")),
		desc = L and (L["Plates Auras module displays auras on nameplates."] or SarychUI:T("ui.options_193776ba59")) or SarychUI:T("ui.options_193776ba59"),
		childGroups = "tab",
		-- Test button on the right of the module tab bar.
		suiTabBarExtra = testModeOpt,
		args = {
			enabled = {
				suiModuleEnable = true,
				type = "toggle",
				name = "ui.enable_module_b623b573",
				desc = "ui.enable_or_disable_the_module_ce99024f",
				order = 2,
				width = "full",
				get = function() return SarychUI.db.profile.modules[moduleName].enabled end,
				set = function(info, value)
					SarychUI.db.profile.modules[moduleName].enabled = value
					if value then
						SarychUI:EnableModule(moduleName)
					else
						SarychUI:DisableModule(moduleName)
					end
				end,
			},
			general = {
				type = "group",
				name = "ui.plates_auras.general",
				order = 1,
				disabled = function() return not SarychUI.db.profile.modules[moduleName].enabled end,
				args = {
					profileNotice = { type = "description", name = ProfileModeInfoText, order = 0 },
					cooldownEnabled = {
						type = "toggle",
						name = "ui.plates_auras.cooldown_enabled",
						desc = "ui.plates_auras.cooldown_desc",
						order = 1,
						width = "full",
						get = function() return ProfileDisplay().cooldownEnabled == true end,
						set = function(_, value)
							ProfileDisplay().cooldownEnabled = value
							OnDisplaySettingPreview("cooldownEnabled", value)
						end,
					},
				},
			},
			-- Sizes and Display tab
			sizes = {
				type = "group",
				name = "ui.sizes_and_display_b2c242b8",
				order = 2,
				disabled = function() return not SarychUI.db.profile.modules[moduleName].enabled end,
				args = {
					layoutPreview = LayoutPreviewOpt("sizes"),

					displayGroup = {
						type = "group",
						name = "ui.display_settings_91ae2667",
						order = 1,
						inline = true,
						suiTwoCol = true,
						args = {
							alpha = {
								type = "range",
								name = "ui.transparency_94a43d8b",
								desc = "ui.aura_icon_transparency_0_1_e6fef222",
								order = 1,
								min = 0,
								max = 1,
								step = 0.1,
								suiPreviewKey = "alpha",
								get = function()
									return ProfileDisplay().alpha or 1
								end,
								set = function(info, value)
									ProfileDisplay().alpha = value
									OnDisplaySettingPreview("alpha", value)
								end,
							},
							scale = {
								type = "range",
								name = "ui.scale_e037e967",
								desc = "ui.aura_icon_scale_0_5_2_0_5d50bf2b",
								order = 2,
								min = 0.5,
								max = 2.0,
								step = 0.1,
								suiPreviewKey = "scale",
								get = function()
									return ProfileDisplay().scale or 1
								end,
								set = function(info, value)
									ProfileDisplay().scale = value
									OnDisplaySettingPreview("scale", value)
								end,
							},
						},
					},

					centerGroup = {
						type = "group",
						name = "ui.large_icons_centered_5e26f3ff",
						order = 2,
						inline = true,
						suiTwoCol = true,
						args = {
							iconSizeControl = {
								type = "range",
								name = "",
								desc = "ui.size_of_center_control_effect_icons_cc_e8dc73f5",
								order = 1,
								min = 16,
								max = 80,
								step = 1,
								suiPreviewKey = "ICON_SIZE_CONTROL",
								get = function() return ProfileSizes().ICON_SIZE_CONTROL end,
								set = function(info, value)
									ProfileSizes().ICON_SIZE_CONTROL = value
									OnLayoutSetting("sizes", "ICON_SIZE_CONTROL", value)
								end,
							},
							iconSizeCast = {
								type = "range",
								name = "",
								desc = "ui.size_of_cast_effect_icons_silence_interrupts_rig_1e3677da",
								order = 2,
								min = 16,
								max = 80,
								step = 1,
								suiPreviewKey = "ICON_SIZE_CAST",
								get = function() return ProfileSizes().ICON_SIZE_CAST end,
								set = function(info, value)
									ProfileSizes().ICON_SIZE_CAST = value
									OnLayoutSetting("sizes", "ICON_SIZE_CAST", value)
								end,
							},
						},
					},

					playerGroup = {
						type = "group",
						name = "ui.player_abilities_8dc65c16",
						order = 3,
						inline = true,
						suiTwoCol = true,
						args = {
                            standardPlayerIcons = {
                                type = "toggle", name = "ui.plates_auras.standard_player_icons",
                                desc = "ui.plates_auras.standard_player_icons_desc",
                                order = 0, width = "full",
                                suiPreviewKey = "player.standardIcons",
                                get = function() return ProfileLayoutPlayer().standardIcons == true end,
                                set = function(_, value)
                                    OnLayoutSlotSetting("player", "standardIcons", value and true or false)
                                end,
                            },
							iconSizePlayer = {
								type = "range",
								name = "",
								desc = "ui.size_of_player_ability_icons_under_the_main_icon_a2b811be",
								order = 1,
								min = 16,
								max = 80,
								step = 1,
								suiPreviewKey = "ICON_SIZE_PLAYER",
								get = function() return ProfileSizes().ICON_SIZE_PLAYER end,
								set = function(info, value)
									ProfileSizes().ICON_SIZE_PLAYER = value
									OnLayoutSetting("sizes", "ICON_SIZE_PLAYER", value)
								end,
							},
							maxPlayerAuras = {
								type = "range",
								name = "ui.maximum_amount_c742e541",
								desc = "ui.maximum_player_abilities_shown_under_center_eb282904",
								order = 4,
								min = 0,
								max = 12,
								step = 1,
								suiPreviewKey = "MAX_PLAYER_AURAS",
								get = function() return ProfileSizes().MAX_PLAYER_AURAS end,
								set = function(info, value)
									ProfileSizes().MAX_PLAYER_AURAS = value
									OnLayoutSetting("sizes", "MAX_PLAYER_AURAS", value)
								end,
							},
							playerIconSpacing = {
								type = "range",
								name = "ui.spacing_between_icons_a9f8eb20",
								desc = "ui.spacing_between_player_ability_icons_player_abil_8180c607",
								order = 5,
								min = 0,
								max = 20,
								step = 1,
								suiPreviewKey = "spacing",
								get = function()
									return ProfileLayoutPlayer().spacing or 2
								end,
								set = function(_, value)
									ProfileLayoutPlayer().spacing = value
									OnLayoutSetting("layout", "spacing", value)
								end,
							},
						},
					},

					rightGroup = {
						type = "group",
						name = "ui.right_side_icons_1e27bd5d",
						order = 4,
						inline = true,
						suiTwoCol = true,
						args = {
							iconSizeMobility = {
								type = "range",
								name = "",
								desc = "ui.size_of_mobility_effect_icons_snare_roots_right__dc57e8f0",
								order = 1,
								min = 16,
								max = 80,
								step = 1,
								suiPreviewKey = "ICON_SIZE_MOBILITY",
								get = function() return ProfileSizes().ICON_SIZE_MOBILITY end,
								set = function(info, value)
									ProfileSizes().ICON_SIZE_MOBILITY = value
									OnLayoutSetting("sizes", "ICON_SIZE_MOBILITY", value)
								end,
							},
							iconSizeOther = {
								type = "range",
								name = "",
								desc = "ui.size_of_other_effect_icons_immunities_buffs_next_ca5f4016",
								order = 2,
								min = 16,
								max = 80,
								step = 1,
								suiPreviewKey = "ICON_SIZE_OTHER",
								get = function() return ProfileSizes().ICON_SIZE_OTHER end,
								set = function(info, value)
									ProfileSizes().ICON_SIZE_OTHER = value
									OnLayoutSetting("sizes", "ICON_SIZE_OTHER", value)
								end,
							},
						},
					},

					-- ElvUI only: center icons grow when the nameplate scales (target etc.).
					responsiveScaleGroup = {
						type = "group",
						name = "ui.size_when_the_nameplate_changes_9977f219",
						order = 5,
						inline = true,
						hidden = function()
							return not IsElvUIProfileMode()
						end,
						args = {
							enabled = {
								type = "toggle",
								name = "ui.enable_a54eaf37",
								desc = "ui.resize_center_icons_control_cast_when_the_elvui__21f50f0c",
								order = 1,
								suiPreviewKey = "center.enabled",
								get = function()
									return ResponsiveScaleValue("center", "enabled")
								end,
								set = function(_, value)
									OnResponsiveScaleSetting("center", "enabled", value and true or false)
									RefreshOptionsDisabledState()
								end,
							},
							centerFactor = {
								type = "range",
								name = "ui.center_growth_amount_871488ab",
								desc = "ui.how_much_center_icons_grow_with_the_nameplate_0__df28993b",
								order = 2,
								min = 0,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "center.factor",
								disabled = function()
									return ResponsiveScaleValue("center", "enabled") == false
								end,
								get = function()
									return ResponsiveScaleValue("center", "factor")
								end,
								set = function(_, value)
									OnResponsiveScaleSetting("center", "factor", value)
								end,
							},
							centerMaxBonus = {
								type = "range",
								name = "ui.center_growth_cap_00f9051e",
								desc = "ui.maximum_extra_size_for_center_icons_for_example__70aeff5b",
								order = 3,
								min = 0,
								max = 0.5,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "center.maxBonus",
								disabled = function()
									return ResponsiveScaleValue("center", "enabled") == false
								end,
								get = function()
									return ResponsiveScaleValue("center", "maxBonus")
								end,
								set = function(_, value)
									OnResponsiveScaleSetting("center", "maxBonus", value)
								end,
							},
						},
					},
				},
			},
			
			-- Positions tab
			positions = {
				type = "group",
				name = "ui.positions_915474ec",
				order = 3,
				disabled = function() return not SarychUI.db.profile.modules[moduleName].enabled end,
				args = {
					layoutPreview = LayoutPreviewOpt("positions"),

					centerGroup = {
						type = "group",
						name = "ui.large_icons_centered_5e26f3ff",
						order = 1,
						inline = true,
						suiTwoCol = true,
						args = {
							centrY = {
								type = "range",
								name = "ui.vertical_position_769cbe51",
								desc = "ui.vertical_position_of_center_icons_control_cast_c53c2af4",
								order = 1,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "CentrY",
								get = function() return ProfilePositions().CentrY end,
								set = function(info, value)
									ProfilePositions().CentrY = value
									OnLayoutSetting("positions", "CentrY", value)
								end,
							},
							castX = {
								type = "range",
								name = "ui.cast_horizontal_offset_12b0629b",
								desc = "ui.cast_icon_horizontal_position_right_of_control_6718062b",
								order = 2,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "CastX",
								get = function() return ProfilePositions().CastX or 50 end,
								set = function(info, value)
									ProfilePositions().CastX = value
									OnLayoutSetting("positions", "CastX", value)
								end,
							},
							castY = {
								type = "range",
								name = "ui.cast_vertical_offset_2aa792c5",
								desc = "ui.cast_icon_vertical_position_5dde7a79",
								order = 3,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "CastY",
								get = function() return ProfilePositions().CastY or 0 end,
								set = function(info, value)
									ProfilePositions().CastY = value
									OnLayoutSetting("positions", "CastY", value)
								end,
							},
						},
					},

					playerGroup = {
						type = "group",
						name = "ui.player_abilities_8dc65c16",
						order = 2,
						inline = true,
						suiTwoCol = true,
						args = {
							playerAltRight = {
								type = "toggle",
								name = "ui.alternate_layout_on_the_right_b005c4ef",
								desc = "ui.mob_cc_cast_classic_elvui_aee59767",
								order = 1,
								width = "full",
								suiPreviewKey = "player.altRight",
								get = function() return ProfileLayoutPlayer().altRight == true end,
								set = function(_, value)
									OnLayoutSlotSetting("player", "altRight", value and true or false)
									RefreshOptionsDisabledState()
									-- Remount rebuilds widgets; refresh the new preview so the
									-- toggle is visible immediately both ways.
									local preview = SarychUI.PlatesAurasLayoutPreview
									if preview then
										if preview.ClearLiveValue then
											preview:ClearLiveValue("player.altRight")
										end
										if preview.RefreshAll then
											preview:RefreshAll()
										end
									end
								end,
							},
							playerOffsetY = {
								type = "range",
								name = "ui.vertical_offset_7c6782fb",
								desc = "ui.vertical_offset_of_player_abilities_relative_to__c2b512f7",
								order = 2,
								min = -100,
								max = 100,
								step = 1,
								suiPreviewKey = "PlayerOffsetY",
								get = function() return ProfilePositions().PlayerOffsetY end,
								set = function(info, value)
									ProfilePositions().PlayerOffsetY = value
									OnLayoutSetting("positions", "PlayerOffsetY", value)
								end,
								disabled = function() return ProfileLayoutPlayer().altRight == true end,
							},
						},
					},

					rightGroup = {
						type = "group",
						name = "ui.right_side_icons_1e27bd5d",
						order = 3,
						inline = true,
						suiTwoCol = true,
						args = {
							rightX = {
								type = "range",
								name = "ui.horizontal_position_61d6f187",
								desc = "ui.mobility_other_elvui_ca36cecd",
								order = 1,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "RightX",
								get = function() return ProfilePositions().RightX end,
								set = function(info, value)
									ProfilePositions().RightX = value
									OnLayoutSetting("positions", "RightX", value)
								end,
							},
							rightY = {
								type = "range",
								name = "ui.vertical_position_769cbe51",
								desc = "ui.vertical_position_of_right_side_icons_mobility_o_bc6051af",
								order = 2,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "RightY",
								get = function() return ProfilePositions().RightY end,
								set = function(info, value)
									ProfilePositions().RightY = value
									OnLayoutSetting("positions", "RightY", value)
								end,
							},
							otherX = {
								type = "range",
								name = "ui.other_horizontal_offset_ab32f329",
								desc = "ui.other_icon_horizontal_position_right_of_mobility_d9a92a09",
								order = 3,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "OtherX",
								get = function() return ProfilePositions().OtherX or 35 end,
								set = function(info, value)
									ProfilePositions().OtherX = value
									OnLayoutSetting("positions", "OtherX", value)
								end,
							},
							otherY = {
								type = "range",
								name = "ui.other_vertical_offset_ff442f1f",
								desc = "ui.other_icon_vertical_position_ab3f910a",
								order = 4,
								min = -200,
								max = 200,
								step = 1,
								suiPreviewKey = "OtherY",
								get = function() return ProfilePositions().OtherY or 0 end,
								set = function(info, value)
									ProfilePositions().OtherY = value
									OnLayoutSetting("positions", "OtherY", value)
								end,
							},
						},
					},

					-- Hidden: proportional ElvUI offsets are unused for now.
					proportionalOffsetGroup = {
						type = "group",
						name = "ui.offset_when_the_nameplate_changes_f17b1503",
						order = 4,
						inline = true,
						suiTwoCol = true,
						hidden = true,
						args = {
							hint = {
								type = "description",
								name = "ui.cff808080elvui_nameplates_are_dynamic_they_can_g_ee549964",
								order = 0,
								width = "full",
							},
							centerProportional = {
								type = "toggle",
								name = "ui.large_icons_centered_5e26f3ff",
								desc = "ui.further_shift_center_icons_based_on_nameplate_si_82a6a3fb",
								order = 1,
								suiPreviewKey = "center.offsetMode",
								get = function()
									return IsSlotProportional("center")
								end,
								set = function(_, value)
									OnLayoutSlotSetting("center", "offsetMode", value and "proportional" or "fixed")
								end,
							},
							playerProportional = {
								type = "toggle",
								name = "ui.player_abilities_8dc65c16",
								desc = "ui.further_shift_player_ability_icons_based_on_name_cd15cf79",
								order = 2,
								suiPreviewKey = "player.offsetMode",
								get = function()
									return IsSlotProportional("player")
								end,
								set = function(_, value)
									OnLayoutSlotSetting("player", "offsetMode", value and "proportional" or "fixed")
								end,
							},
							rightProportional = {
								type = "toggle",
								name = "ui.right_side_icons_1e27bd5d",
								desc = "ui.further_shift_right_side_icons_based_on_nameplat_36c6039f",
								order = 3,
								suiPreviewKey = "right.offsetMode",
								get = function()
									return IsSlotProportional("right")
								end,
								set = function(_, value)
									OnLayoutSlotSetting("right", "offsetMode", value and "proportional" or "fixed")
								end,
							},
							centerWidthFactor = {
								type = "range",
								name = "ui.center_width_offset_3479d255",
								desc = "ui.fraction_of_nameplate_width_added_to_the_horizon_81c4438e",
								order = 4,
								min = -1,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "center.widthFactor",
								disabled = function()
									return not IsSlotProportional("center")
								end,
								get = function()
									return ProfileLayoutSlot("center").widthFactor or 0
								end,
								set = function(_, value)
									OnLayoutSlotSetting("center", "widthFactor", value)
								end,
							},
							centerHeightFactor = {
								type = "range",
								name = "ui.center_height_offset_4deb8b88",
								desc = "ui.fraction_of_nameplate_height_added_to_the_vertic_4513528e",
								order = 5,
								min = -1,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "center.heightFactor",
								disabled = function()
									return not IsSlotProportional("center")
								end,
								get = function()
									return ProfileLayoutSlot("center").heightFactor or 0
								end,
								set = function(_, value)
									OnLayoutSlotSetting("center", "heightFactor", value)
								end,
							},
							playerWidthFactor = {
								type = "range",
								name = "ui.player_width_offset_567c8644",
								desc = "ui.fraction_of_plate_width_added_to_the_horizontal__d9247376",
								order = 6,
								min = -1,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "player.widthFactor",
								disabled = function()
									return not IsSlotProportional("player")
								end,
								get = function()
									return ProfileLayoutSlot("player").widthFactor or 0
								end,
								set = function(_, value)
									OnLayoutSlotSetting("player", "widthFactor", value)
								end,
							},
							playerHeightFactor = {
								type = "range",
								name = "ui.player_height_offset_fb7fb1d6",
								desc = "ui.fraction_of_plate_height_added_to_the_vertical_o_ed36fe5d",
								order = 7,
								min = -1,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "player.heightFactor",
								disabled = function()
									return not IsSlotProportional("player")
								end,
								get = function()
									return ProfileLayoutSlot("player").heightFactor or 0
								end,
								set = function(_, value)
									OnLayoutSlotSetting("player", "heightFactor", value)
								end,
							},
							rightWidthFactor = {
								type = "range",
								name = "ui.right_width_offset_c61b4722",
								desc = "ui.fraction_of_nameplate_width_added_to_the_horizon_37b4234a",
								order = 8,
								min = -1,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "right.widthFactor",
								disabled = function()
									return not IsSlotProportional("right")
								end,
								get = function()
									return ProfileLayoutSlot("right").widthFactor or 0
								end,
								set = function(_, value)
									OnLayoutSlotSetting("right", "widthFactor", value)
								end,
							},
							rightHeightFactor = {
								type = "range",
								name = "ui.right_height_offset_f47c6caa",
								desc = "ui.fraction_of_nameplate_height_added_to_the_vertic_2b5550e2",
								order = 9,
								min = -1,
								max = 1,
								step = 0.01,
								suiLiveApply = true,
								suiPreviewKey = "right.heightFactor",
								disabled = function()
									return not IsSlotProportional("right")
								end,
								get = function()
									return ProfileLayoutSlot("right").heightFactor or 0
								end,
								set = function(_, value)
									OnLayoutSlotSetting("right", "heightFactor", value)
								end,
							},
						},
					},
				},
			},
			
			-- Spell categories supported by the aura renderer.
			spells = {
				name = L and (L["Spell Settings"] or SarychUI:T("ui.options_f56a97f56d")) or SarychUI:T("ui.options_f56a97f56d"),
				type = "group",
				childGroups = "tab",
				order = 5,
				disabled = function() return not SarychUI.db.profile.modules[moduleName].enabled end,
				args = (function()
					local Spells = BuildSpells(typeNames, function() RouteSpellEntries() end)
					for _, value in pairs(Spells) do
						if type(value) == "table" then
							value.suiTwoPane = true
							if value.order then
								value.order = value.order + 1
							end
						end
					end
					return Spells
				end)(),
			},
		},
	}
	local sizes, positions = options.args.sizes.args, options.args.positions.args
	local function Detail(name, order, args)
		return {type="group", name=name, order=order, suiTitleAccent=true, args=args}
	end
	local function Group(name, order, slot, sizeArgs, positionArgs)
		return {type="group", name=name, order=order, suiTwoPane=true, suiListSort="order",
			suiPreviewGroup=slot, args={
				size=Detail("ui.size_572095d4",1,sizeArgs),
				position=Detail("ui.position_e0984603",2,positionArgs),
			}}
	end
	local groups = {
		control=Group("ui.plates_auras.control",1,"control",
			{iconSizeControl=sizes.centerGroup.args.iconSizeControl},
			{centrY=positions.centerGroup.args.centrY}),
		cast=Group("ui.plates_auras.cast",2,"cast",
			{iconSizeCast=sizes.centerGroup.args.iconSizeCast},
			{centrY=positions.centerGroup.args.centrY}),
		player=Group("ui.player_abilities_8dc65c16",3,"player",
			sizes.playerGroup.args,positions.playerGroup.args),
		mobility=Group("ui.plates_auras.mobility",5,"mobility",
			{iconSizeMobility=sizes.rightGroup.args.iconSizeMobility},
			{rightX=positions.rightGroup.args.rightX,rightY=positions.rightGroup.args.rightY}),
		other=Group("ui.plates_auras.other",4,"other",
			{iconSizeOther=sizes.rightGroup.args.iconSizeOther},
			{rightX=positions.rightGroup.args.rightX,rightY=positions.rightGroup.args.rightY}),
	}
	local player = groups.player.args
	player.visibility = Detail("ui.text_09f49033", 0, {
		standardPlayerIcons = player.size.args.standardPlayerIcons,
		playerAltRight = player.position.args.playerAltRight,
	})
	player.size.args.standardPlayerIcons = nil
	player.position.args.playerAltRight = nil
	player.position.hidden = function() return ProfileLayoutPlayer().altRight == true end
	-- CC/Cast share one live container, as do Mobility/Other. Keep their common
	-- position controls together; legacy CastX/OtherX offsets never reach the renderer.
	groups.display={type="group",name="ui.display_settings_91ae2667",order=6,
		suiPreviewGroup="all",suiTwoPane=true,suiShowEnabledState=true,suiListSort="order",args={
			appearance=Detail("ui.display_settings_91ae2667",1,{
				onlyMyAuras={
					type="group", name="ui.plates_auras.only_my_auras", order=1, inline=true,
					args={
						enabled={
							type="toggle", name="ui.enable_a54eaf37", order=1, width="full",
							desc="ui.plates_auras.only_my_auras_desc",
							get=function() return SarychUI.db.profile.modules[moduleName].onlyMyAuras == true end,
							set=function(_, value)
								SarychUI.db.profile.modules[moduleName].onlyMyAuras = value and true or false
								module:DoAuraRerenderNow()
							end,
						},
					},
				},
				appearanceBox={type="group",name="ui.appearance_c407960b",order=2,inline=true,args=sizes.displayGroup.args},
			}),
		}}
	groups.display.args.secondControl = Detail("ui.plates_auras.second_control", 2, {
		enabled={
			type="toggle", name="ui.enable_a54eaf37", order=1,
			get=function() return ProfileDisplay().secondControl == true end,
			set=function(_, value)
				ProfileDisplay().secondControl = value
				OnDisplaySettingPreview("secondControl", value)
			end,
		},
	})
	groups.display.args.secondControl.suiDetailFooter = "ui.plates_auras.second_control_note"
	groups.display.args.elvui = Detail("ui.plates_auras.additional_elvui", 3, sizes.responsiveScaleGroup.args)
	groups.display.args.elvui.hidden = sizes.responsiveScaleGroup.hidden
	groups.display.args.elvui.suiDetailFooter = "ui.plates_auras.additional_elvui_note"
	groups.display.args.appearance.args.nativeBorders = {
		type="group", name="ui.plates_auras.native_colors", order=4, inline=true, args={
		enabled = {
			type="toggle", name="ui.enable_a54eaf37", order=1, width="full",
			desc="ui.plates_auras.native_colors_desc",
			get=function() return ProfileDisplay().nativeDebuffColors == true end,
			set=function(_, value)
				ProfileDisplay().nativeDebuffColors = value
				OnDisplaySettingPreview("nativeDebuffColors", value)
			end,
		},
		},
	}
	local cooldownEnabled = options.args.general.args.cooldownEnabled
	local cooldownTitle = cooldownEnabled.name
	cooldownEnabled.name = "ui.enable_a54eaf37"
	groups.display.args.appearance.args.cooldownBox = {
		type = "group", name = cooldownTitle, order = 3, inline = true,
		args = { enabled = cooldownEnabled },
	}
	-- Use the same trailing-button layout as castbar offsets. Resolve defaults
	-- at click time, so switching nameplate engines never resets the other profile.
	local function AddLayoutResets(args)
		for key, opt in pairs(args) do
			if opt.type == "range" then
				local original = opt
				opt = {}
				for field, value in pairs(original) do opt[field] = value end
				local previewKey = opt.suiPreviewKey
				local order = opt.order
				opt.order = 1
				args[key] = {type="group",name="",order=order,inline=true,suiTwoCol=true,args={
					value=opt,
					reset={type="execute",name="ui.options_469631cb16",order=2,
						suiTrailingFit=true,hidden=opt.hidden,disabled=opt.disabled,
						func=function()
							local defaults = module:GetDefaultDisplayProfile(module:GetActiveProfileMode())
							local value
							for _, section in ipairs({"positions", "sizes", "display"}) do
								if defaults[section] and defaults[section][previewKey] ~= nil then
									value = defaults[section][previewKey]
									break
								end
							end
							if previewKey == "spacing" then value = defaults.layout.player.spacing end
							local slot, field = previewKey:match("^(%w+)%.(%w+)$")
							if slot then
								local responsive = defaults.plateResponsiveScale or RESPONSIVE_SCALE_DEFAULTS
								value = responsive[slot] and responsive[slot][field]
							end
							if value ~= nil then opt.set(nil, value) end
							if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues()
							else RefreshOptionsDisabledState() end
						end},
				}}
			elseif opt.args then AddLayoutResets(opt.args) end
		end
	end
	AddLayoutResets(groups)
	groups.player.args.position.suiDetailTitleMeta = function()
		local altRight = ProfileLayoutPlayer().altRight == true
		local centerName = SarychUI:T(groups.control.name) .. " / " .. SarychUI:T(groups.cast.name)
		local rightName = SarychUI:T(groups.other.name) .. " / " .. SarychUI:T(groups.mobility.name)
		return format(SarychUI:T("ui.plates_auras.position_parent"), altRight and rightName or centerName)
	end
	for slot, peer in pairs({control="cast",cast="control",other="mobility",mobility="other"}) do
		groups[slot].args.position.suiDetailFooter = format(
			SarychUI:T("ui.plates_auras.position_shared_note"), SarychUI:T(groups[peer].name))
	end
	options.args.settings={type="group",name="ui.settings_985b5e0f",order=2,
		childGroups="tab",suiInlineTabs=true,disabled=options.args.sizes.disabled,args=groups}
	options.args.sizes,options.args.positions=nil,nil
	options.args.general=nil
	options.suiSharedPreview="PlatesAurasLayoutPreview"
	options.suiLayoutPreviewNotice=ProfileModeInfoText
	local spells=options.args.spells
	local original=spells.args
	local mapping = SarychUI.PlatesAuraCategories
	local pages = {}
	-- Keep the original editor even when its group is hidden.
	local entries = {}
	for _, page in pairs(original) do
		if page.suiTwoPane then
			for key, entry in pairs(page.args) do entries[key] = entry end
		end
	end
	RouteSpellEntries = function()
		for _, page in pairs(pages) do
			for key in pairs(page) do if entries[key] then page[key] = nil end end
		end
		for id, spell in pairs(module:GetSpellData() or {}) do
			local key = "spell" .. id
			local entry = entries[key]
			if entry then
				local primary = SarychUI.PlateAuraDisplayType(spell.type)
				entry._primaryType = primary
				if pages[primary] then pages[primary][key] = entry end
				local extra = spell.duplicateType
				if extra ~= primary and pages[extra] and SarychUI.PlateAuraDisplayType(extra) == extra then
					pages[extra][key] = DuplicateView(entry, spell, extra, typeNames[spell.type] or spell.type)
				end
			end
		end
	end
	local function CategoryHeader(key, group)
		local function Enabled() return SarychUI.IsPlateAuraGroupEnabled(key) end
		group.args.category = {
			type="header", name=group.name, order=0, suiTitleAccent=true,
			suiHeaderAction={
				type="toggle", name="ui.enable_a54eaf37", get=Enabled,
				disabled=function() return not SarychUI.db.profile.modules[moduleName].enabled end,
				set=function(_, value)
					local db = SarychUI.db.profile.modules[moduleName]
					db.disabledGroups = db.disabledGroups or {}
					db.disabledGroups[key] = not value or nil
					RouteSpellEntries()
					if _G.sarPlatesAuras_RefreshUnregisteredDebuffs then
						_G.sarPlatesAuras_RefreshUnregisteredDebuffs(key)
					end
					module:DoAuraRerenderNow()
					if SarychUI.PlatesAurasLayoutPreview then SarychUI.PlatesAurasLayoutPreview:RefreshAll() end
				end,
			},
		}
		local function Hidden() return not Enabled() end
		group.suiHideEmptyTwoPane = true
		group.args.size.hidden = Hidden
		group.args.position.hidden = Hidden
		return Hidden
	end
	spells.suiInlineTabs=true
	spells.args={}
	for _,key in ipairs({"control","cast","player","mobility","other"}) do
		local group=groups[key]
		local hidden = key ~= "player" and CategoryHeader(key, group) or nil
		local categories={}
		for index,category in ipairs(mapping[key]) do
			local page=original[category] or {type="group",name=typeNames[category],args={}}
			page.order=index
			page.suiTwoPane=true
			page._stableScrollGutters=true
			page.suiShowEnabledState=true
			local add = BuildAddSpell(category)
			page.args.addSpell = add
			if key=="player" then
				local function DiscoveryToggle(field, label, order)
					return {
						type="toggle", name=label, desc=label .. "_desc", order=order,
						disabled=function() return not SarychUI.db.profile.modules[moduleName].enabled end,
						get=function() return SarychUI.db.profile.modules[moduleName][field] == true end,
						set=function(_, value)
							local db=SarychUI.db.profile.modules[moduleName]
							db[field]=value and true or false
							if value and db.showUnregisteredDebuffs and _G.sarPlatesAuras_RefreshUnregisteredDebuffs then
								_G.sarPlatesAuras_RefreshUnregisteredDebuffs()
							end
							module:OnAuraDataSettingChanged()
						end,
					}
				end
				add._suiHeaderToggleKeys={"showUnregisteredDebuffs","unregisteredDebuffsFromOthers"}
				add.args.showUnregisteredDebuffs=DiscoveryToggle("showUnregisteredDebuffs","ui.plates_auras.unregistered_debuffs",0)
				local others=DiscoveryToggle("unregisteredDebuffsFromOthers","ui.plates_auras.unregistered_others",0.5)
				others.hidden=function() return not add.args.showUnregisteredDebuffs.get() end
				add.args.unregisteredDebuffsFromOthers=others
			end
			pages[category]=page.args
			categories[category]=page
		end
		spells.args[key]={type="group",name=group.name,order=group.order,hidden=hidden,
			childGroups="tab",suiInlineTabs=true,suiPreviewGroup=key,suiPreviewSelectedSpell=true,args=categories}
	end
	RouteSpellEntries()
	AttachSpellFilter(spells)
	return options

end
