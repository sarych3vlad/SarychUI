local Style = SarychUI_InterfaceStyle
local tinted = setmetatable({}, { __mode = "k" })
local castIcons = setmetatable({}, { __mode = "k" })

-- The original dark skin tinted Blizzard artwork in these groups.
local unitFrames = {
	"PlayerFrameTexture", "TargetFrameTextureFrameTexture", "PetFrameTexture",
	"FocusFrameTextureFrameTexture", "TargetFrameToTTextureFrameTexture",
	"FocusFrameToTTextureFrameTexture", "CastingBarFrameBorder",
	"TargetFrameSpellBarBorder", "FocusFrameSpellBarBorder",
	"TargetFrameSpellBarBorderShield", "FocusFrameSpellBarBorderShield",
	"RuneButtonIndividual1BorderTexture", "RuneButtonIndividual2BorderTexture",
	"RuneButtonIndividual3BorderTexture", "RuneButtonIndividual4BorderTexture",
	"RuneButtonIndividual5BorderTexture", "RuneButtonIndividual6BorderTexture",
	"MinimapBorder", "MinimapBorderTop", "MiniMapMailBorder",
	"MiniMapBattlefieldBorder", "MiniMapLFGFrameBorder",
	"MiniMapTrackingButtonBorder", "MiniMapWorldBorder",
	"MiniMapMeetingStoneBorder", "MiniMapRecordingBorder",
}
local partyFrames = {}
for i = 1, 4 do
	partyFrames[#partyFrames + 1] = "PartyMemberFrame" .. i .. "Texture"
	partyFrames[#partyFrames + 1] = "PartyMemberFrame" .. i .. "VehicleTexture"
	partyFrames[#partyFrames + 1] = "PartyMemberFrame" .. i .. "PetFrameTexture"
end

local bars = {
	"BonusActionBarTexture0", "BonusActionBarTexture1", "BonusActionBarTexture",
	"MainMenuXPBarTextureLeftCap", "MainMenuXPBarTextureRightCap", "MainMenuXPBarTextureMid",
	"SlidingActionBarTexture0", "SlidingActionBarTexture1",
	"StanceBarLeft", "StanceBarMiddle", "StanceBarRight",
	"ShapeshiftBarLeft", "ShapeshiftBarMiddle", "ShapeshiftBarRight",
}
for _, prefix in ipairs({ "MainMenuBarTexture", "MainMenuMaxLevelBar", "MainMenuXPBarTexture",
	"ReputationWatchBarTexture", "ReputationXPBarTexture" }) do
	for i = 0, 3 do bars[#bars + 1] = prefix .. i end
end

local arena = {}
for i = 1, 5 do
	for _, suffix in ipairs({ "Texture", "SpecBorder", "PetFrameTexture" }) do
		arena[#arena + 1] = "ArenaEnemyFrame" .. i .. suffix
	end
	for _, suffix in ipairs({ "Texture", "SpecBorder" }) do
		arena[#arena + 1] = "ArenaPrepFrame" .. i .. suffix
	end
end

local pathTargets = {
	["interface\\characterframe\\totemborder"] = true,
	["interface\\minimap\\minimap-trackingborder"] = true,
}

local function TintList(list)
	for _, name in ipairs(list) do Style:TintTexture(_G[name]) end
end

local function TintFirstRegion(frame)
	if frame and frame.GetRegions then Style:TintTexture(frame:GetRegions()) end
end

local function TintPathRegions(frame, depth)
	if not frame or not frame.GetRegions then return end
	for _, region in ipairs({ frame:GetRegions() }) do
		if region and region.GetTexture and region.GetObjectType
			and region:GetObjectType() == "Texture" then
			local path = region:GetTexture()
			if type(path) == "string" then
				path = path:lower():gsub("/", "\\"):gsub("%.blp$", ""):gsub("%.tga$", "")
				if pathTargets[path] then Style:TintTexture(region) end
			end
		end
	end
	if depth < 2 and frame.GetChildren then
		for _, child in ipairs({ frame:GetChildren() }) do TintPathRegions(child, depth + 1) end
	end
end

local classicBorders = setmetatable({}, { __mode = "k" })
local function TintColor(region)
	if classicBorders[region] == "nameplate" then return Style.GetNameplateBorderColor() end
	return Style.GetColor()
end

-- The client can revive a recycled rim without calling the Lua setter.
-- Only a live, positive alpha supersedes a cached zero. Keep the picker separate.
local function SyncNameplateAlpha(region, state)
	if state.color[4] ~= 0 or classicBorders[region] ~= "nameplate" then return end
	local _, _, _, alpha = region:GetVertexColor()
	if alpha and alpha > 0 then state.color[4] = alpha end
end

function Style:TintTexture(region)
	if not self.enabled
		or not region or not region.SetVertexColor or not region.GetVertexColor then return end
	local state = tinted[region]
	if state then
		SyncNameplateAlpha(region, state)
	else
		-- Exclude the toggle even when reached through a generic region scan.
		local path = region.GetTexture and region:GetTexture()
		if type(path) == "string" then
			local file = path:lower():match("[^/\\]+$")
			if file == "raidpanel-toggle" or file == "raidpanel-toggle.blp" then return end
		end
		local r, g, b, a = region:GetVertexColor()
		state = { setter = region.SetVertexColor, color = { r or 1, g or 1, b or 1, a or 1 } }
		tinted[region] = state
		region.SetVertexColor = function(tex, r2, g2, b2, a2)
			state.color[1], state.color[2], state.color[3], state.color[4] = r2 or 1, g2 or 1, b2 or 1, a2 or 1
			if Style.enabled then
				local r, g, b, a = TintColor(tex)
				return SarychUI.Frameworks.SetVertexColorIfChanged(tex, state.setter, r, g, b, (a2 or 1) * a)
			end
			return state.setter(tex, r2, g2, b2, a2)
		end
	end
	local r, g, b, a = TintColor(region)
	SarychUI.Frameworks.SetVertexColorIfChanged(region, state.setter, r, g, b, state.color[4] * a)
end

local function RestoreTint(region)
	local state = tinted[region]
	if not state then return end
	SyncNameplateAlpha(region, state)
	region.SetVertexColor = state.setter
	state.setter(region, unpack(state.color))
	tinted[region] = nil
end

-- Keep dynamically created borders available across style switches.
function Style:SetClassicBorder(region, classic, role)
	if not region then return end
	if classic then
		classicBorders[region] = role or true
		self:TintTexture(region)
	elseif classicBorders[region] then
		RestoreTint(region)
		classicBorders[region] = nil
	end
end

function Style:ApplyPartyArtwork()
	if self.enabled then TintList(partyFrames) end
end

function Style:ApplyFrames()
	if not self.enabled then return end
	TintList(unitFrames)
	self:ApplyPartyArtwork()
	for region in pairs(classicBorders) do self:TintTexture(region) end
	TintList(bars)
	TintList(arena)
	TintList({ "MainMenuBarLeftEndCap", "MainMenuBarRightEndCap" })
	TintFirstRegion(_G.TimeManagerClockButton)
	TintFirstRegion(_G.GameTimeFrame)
	for i = 1, 4 do TintPathRegions(_G["TotemFrameTotem" .. i], 0) end
	if _G.Minimap and Minimap.GetChildren then
		for _, child in ipairs({ Minimap:GetChildren() }) do TintPathRegions(child, 0) end
	end
	local lib = LibStub and LibStub("LibDBIcon-1.0", true)
	if lib and lib.objects then
		for _, button in pairs(lib.objects) do TintPathRegions(button, 0) end
		if not self.minimapHookInstalled and hooksecurefunc and lib.Register then
			self.minimapHookInstalled = true
			hooksecurefunc(lib, "Register", function()
				if Style.enabled then Style:ApplyFrames() end
			end)
		end
	end
	local menu = SarychUI.modules and SarychUI.modules.mainmenubar
	local artwork = menu and menu.BFAStyle and menu.BFAStyle.artwork
	if artwork then for _, region in pairs(artwork) do self:TintTexture(region) end end
	for _, name in ipairs({ "CastingBarFrameIcon", "TargetFrameSpellBarIcon",
		"FocusFrameSpellBarIcon", "PetCastingBarFrameIcon" }) do
		self:StyleCastBarIcon(_G[name])
	end
	if not self.frameEvents then
		self.frameEvents = CreateFrame("Frame")
		self.frameEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
		self.frameEvents:RegisterEvent("ADDON_LOADED")
		self.frameEvents:SetScript("OnEvent", function()
			Style:QueueLoadedArtwork()
		end)
		if hooksecurefunc then
			for _, name in ipairs({ "CastingBarFrame_OnEvent", "CastingBarFrame_OnShow" }) do
				if _G[name] then
					hooksecurefunc(name, function(bar)
						if not Style.enabled or not bar then return end
						local name2 = bar.GetName and bar:GetName()
						Style:StyleCastBarIcon(bar.Icon or (name2 and _G[name2 .. "Icon"]))
					end)
				end
			end
		end
	end
end

function Style:StyleCastBarIcon(icon)
	if not self.enabled or self:GetTextureMode() ~= "black" or not icon then return end
	local name = icon.GetName and icon:GetName()
	if name and name:match("^Boss%d+TargetFrame") then return end
	local parent = icon.GetParent and icon:GetParent()
	if not parent or not parent.CreateTexture then return end
	local state = castIcons[icon]
	if not state then
		state = {}
		state.border = parent:CreateTexture(nil, "OVERLAY")
		state.border:SetTexCoord(0, 1, 0, 1)
		state.border:SetPoint("TOPLEFT", icon, "TOPLEFT", -2, 2)
		state.border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)
		castIcons[icon] = state
	end
	state.iconCrop = SarychUI.Frameworks.SetIconCrop(icon, state.iconCrop, true, nil, nil, 0.08)
	local border = state.border
	-- Cast events only refresh changed artwork. Anchors follow the icon already.
	if border:GetTexture() ~= self.textures.normal then border:SetTexture(self.textures.normal) end
	SarychUI.Frameworks.SetVertexColorIfChanged(border, border.SetVertexColor, self:GetBorderColor())
	if icon.IsShown and not icon:IsShown() then
		if border:IsShown() then border:Hide() end
	elseif not border:IsShown() then
		border:Show()
	end
end

local function TintFrameRegions(frame)
	if not frame or not frame.GetRegions then return end
	for _, region in ipairs({ frame:GetRegions() }) do
		if region and region.GetObjectType and region:GetObjectType() == "Texture" then
			Style:TintTexture(region)
		end
	end
end

local function CompactStyleEnabled()
	if not Style.enabled or CompactRaidFrameEnabled == false then return false end
	local addon = SarychUI.addons and SarychUI.addons.CompactRaidFrame
	return not (addon and addon.IsRuntimeEnabled and not addon:IsRuntimeEnabled())
end

local compactBorders = { "horizTopBorder", "horizBottomBorder", "vertLeftBorder",
	"vertRightBorder", "horizDivider", "background" }
local compactAuras = { "buffFrames", "debuffFrames" }
local function TintCompactUnit(frame)
	if not frame then return end
	for _, field in ipairs(compactBorders) do Style:TintTexture(frame[field]) end
	for _, field in ipairs(compactAuras) do
		if frame[field] then
			for _, button in ipairs(frame[field]) do Style:StyleAuraButton(button) end
		end
	end
end

function Style:ApplyCompactUnit(frame)
	if CompactStyleEnabled() then TintCompactUnit(frame) end
end

function Style:ApplyCompactRaid()
	if not CompactStyleEnabled() then return end
	TintFrameRegions(_G.CompactRaidFrameManager)
	TintFrameRegions(_G.CompactRaidFrameManagerDisplayFrame)
	TintFrameRegions(_G.CompactRaidFrameContainerBorderFrame)
	for _, name in ipairs({ "CompactRaidFrameManagerDisplayFrameHeaderDelineator",
		"CompactRaidFrameManagerDisplayFrameFooterDelineator" }) do
		self:TintTexture(_G[name])
	end
	local toggle = _G.CompactRaidFrameManagerToggleButton
	if toggle then
		-- RaidPanel-Toggle uses both halves of the normal texture. Leave its color native.
		for _, method in ipairs({ "GetPushedTexture", "GetHighlightTexture" }) do
			if toggle[method] then self:TintTexture(toggle[method](toggle)) end
		end
	end
	for i = 1, 8 do
		local group = _G["CompactRaidGroup" .. i]
		if group then TintFrameRegions(group.borderFrame) end
		for member = 1, 5 do TintCompactUnit(_G["CompactRaidGroup" .. i .. "Member" .. member]) end
	end
	for i = 1, 80 do TintCompactUnit(_G["CompactRaidFrame" .. i]) end
	for i = 1, 5 do TintCompactUnit(_G["CompactPartyFrameMember" .. i]) end
	if not self.compactHooksInstalled and hooksecurefunc then
		self.compactHooksInstalled = true
		for _, name in ipairs({ "DefaultCompactUnitFrameSetup", "DefaultCompactMiniFrameSetup" }) do
			if _G[name] then hooksecurefunc(name, function(frame) Style:ApplyCompactUnit(frame) end) end
		end
		if _G.CompactRaidFrameContainer_OnLoad then
			hooksecurefunc("CompactRaidFrameContainer_OnLoad", function() Style:ApplyCompactRaid() end)
		end
	end
end

function Style:RestoreFrames()
	for icon, state in pairs(castIcons) do
		state.iconCrop = SarychUI.Frameworks.SetIconCrop(nil, state.iconCrop, false)
		state.border:Hide()
	end
	for region in pairs(tinted) do RestoreTint(region) end
end

function Style:RefreshCastIcons()
	if not self.enabled then return end
	for icon in pairs(castIcons) do self:StyleCastBarIcon(icon) end
end

function Style:RefreshNameplateBorders()
	if not self.enabled then return end
	for region, role in pairs(classicBorders) do
		if role == "nameplate" then self:TintTexture(region) end
	end
end

function Style:RefreshFrames()
	if not self.enabled then return end
	local r, g, b, a = self.GetColor()
	for region, state in pairs(tinted) do
		if classicBorders[region] ~= "nameplate" then
			SarychUI.Frameworks.SetVertexColorIfChanged(region, state.setter, r, g, b, state.color[4] * a)
		end
	end
end
