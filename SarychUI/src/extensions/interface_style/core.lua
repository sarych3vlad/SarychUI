-- Buttons and auras share a rim. Cast bars retain their own artwork.
SarychUI_InterfaceStyle = {}
local Style = SarychUI_InterfaceStyle

Style.enabled = false
local media = [[Interface\AddOns\SarychUI\media\components\extensions\interface_style\media\]]
Style.textures = {
	normal = media .. "gloss",
	hover = media .. "hover",
	pushed = media .. "pushed",
	flash = media .. "flash",
	button = media .. "IconBorder",
}
Style.normalTexture = Style.textures.button

function Style:GetDB()
	local profile = SarychUI and SarychUI.db and SarychUI.db.profile
	return profile and profile.modules and profile.modules.interface_style
end

function Style.GetColor()
	local db = Style:GetDB()
	return SarychUI.Frameworks.TextureColor(db and db.styleColor, 0.37)
end

function Style.GetNameplateBorderColor()
	local db = Style:GetDB()
	return SarychUI.Frameworks.TextureColor(db and db.nameplateBorderColor, 0.4)
end

function Style:GetButtonBorderAlpha()
	local modules = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	local db = modules and modules.mainmenubar
	return SarychUI.Frameworks.ButtonBorderAlpha(db and db.buttonBorderAlphaEnabled,
		db and db.buttonBorderAlpha)
end

function Style:GetAppearance()
	local db = self:GetDB()
	return db and db.appearance == "dark" and "dark" or "blizzard"
end

-- Existing artwork consumers use enabled exclusively for the dark skin.
function Style:GetTextureMode()
	return "black"
end

-- Cast-bar artwork already contains a dark rim.
function Style:GetBorderColor()
	local r, g, b, a = self.GetColor()
	if r == 0 and g == 0 and b == 0 then return 1, 1, 1, a end
	return r, g, b, a
end

-- IconBorder is a neutral mask. Only the theme supplies its tint.
function Style:GetButtonBorderColor()
	return self.GetColor()
end

-- TPT uses five strips for each of the backing and the spell. On native
-- buttons retain the live spell texture (tint, desaturation, item updates).
-- IconMatte encodes the difference of the two rounded silhouettes in alpha.
function Style:ButtonCrop(button)
	return button:GetWidth() * 0.083, 0.08
end

-- The rim ends at 8/128 while the artwork starts at 8.3%. Share the
-- icon's actual anchors on the inside, overlap the opaque rim outside.
-- Leave the center empty, including on slots with no spell.
local function Edge(button)
	local edge = button:CreateTexture(nil, "ARTWORK")
	edge:SetTexture(0, 0, 0, 1)
	return edge
end

local function AnchorEdge(edge, icon, from, x, y, to, u, v)
	edge:ClearAllPoints()
	edge:SetPoint("TOPLEFT", icon, from, x, y)
	edge:SetPoint("BOTTOMRIGHT", icon, to, u, v)
end

function Style:FitMatte(button, icon, alpha)
	local edges = button._suiRimEdges
	if not edges then
		edges = { Edge(button), Edge(button), Edge(button), Edge(button) }
		button._suiRimEdges = edges
	end
	local d = button:GetWidth() * 0.04
	if edges.icon ~= icon or edges.width ~= d then
		AnchorEdge(edges[1], icon, "TOPLEFT", -d, d, "TOPRIGHT", d, 0)
		AnchorEdge(edges[2], icon, "BOTTOMLEFT", -d, 0, "BOTTOMRIGHT", d, -d)
		AnchorEdge(edges[3], icon, "TOPLEFT", -d, 0, "BOTTOMLEFT", 0, 0)
		AnchorEdge(edges[4], icon, "TOPRIGHT", 0, 0, "BOTTOMRIGHT", d, 0)
		edges.icon, edges.width = icon, d
	end
	for i = 1, 4 do
		local edge = edges[i]
		SarychUI.Frameworks.SetAlphaIfChanged(edge, edge.SetAlpha, alpha or 1)
		if not edge:IsShown() then edge:Show() end
	end
	local matte = button._suiIconMatte
	if not matte then
		matte = button:CreateTexture(nil, "ARTWORK", nil, 1)
		matte:SetTexture(media .. "IconMatte")
		matte:SetAllPoints(button)
		button._suiIconMatte = matte
	end
	SarychUI.Frameworks.SetAlphaIfChanged(matte, matte.SetAlpha, alpha or 1)
	if not matte:IsShown() then matte:Show() end
end

function Style:HideMatte(button)
	local edges = button._suiRimEdges
	if edges then
		for i = 1, 4 do edges[i]:Hide() end
		edges.icon = nil
	end
	if button._suiIconMatte then button._suiIconMatte:Hide() end
end

function Style:GetDebuffOriginalColor()
	local db = self:GetDB()
	return db and db.debuffOriginalColor == true or false
end

function Style.IsSettingOn()
	return Style.enabled
end

local plateAuras = setmetatable({}, { __mode = "k" })

local function PaintPlateAura(frame)
	local db = Style:GetDB()
	local rim = frame._plateAuraRim
	if not (Style.enabled and db and db.nameplateAuraBorders) then
		if rim then rim:Hide() end
		return
	end
	-- Keep live pixels on the artwork host. Preview artwork changes layers
	-- during the sweep, so its rim stays above both possible layers.
	local artwork = frame._plateBorderArt or frame.auraIcon
	local layer, sub = artwork:GetDrawLayer()
	if frame._plateBorderArt then
		-- Pet lifetime is on a child frame. The GCD swipe uses ARTWORK
		-- over a BACKGROUND icon on the same host.
		layer, sub = layer == "BACKGROUND" and "BORDER" or "OVERLAY", 0
	elseif frame._plateAuraPreview then
		layer, sub = "ARTWORK", 1
	elseif sub == nil then
		layer, sub = "BORDER", 0
	else
		sub = sub + 1
	end
	frame._plateAuraRim = SarychUI.Frameworks.PaintAbilityRim(frame, artwork, rim, Style, layer, sub)
end

function Style:SetPlateAuraActive(frame, active, artwork)
	if active then
		if plateAuras[frame] then return end
		plateAuras[frame] = true
		frame._plateBorderArt = artwork
		local pool = artwork and SarychUI.OptionsPool
		if pool and pool.records[frame] then
			pool:OnRelease(frame, function(owner) Style:SetPlateAuraActive(owner, false) end)
		end
		PaintPlateAura(frame)
	elseif plateAuras[frame] then
		plateAuras[frame], frame._plateBorderArt = nil, nil
		if frame._plateAuraRim then frame._plateAuraRim:Hide() end
	end
end

function Style:RefreshPlateAuraBorders()
	for frame in pairs(plateAuras) do PaintPlateAura(frame) end
end

function Style:RefreshAbilityBorders()
	self:RefreshPlateAuraBorders()
	local tracker = SarychUI.extensions and SarychUI.extensions.party_abilities
	if tracker and tracker.RefreshAllyBorders then tracker:RefreshAllyBorders() end
end

function Style:RefreshOtherArtwork()
	local frame = SarychUI.modules and SarychUI.modules.frame
	if frame and frame.ApplyClassIcons then frame:ApplyClassIcons() end
	local arena = SarychUI.modules and SarychUI.modules.arena
	if arena and arena.RefreshTrinketBorders then arena:RefreshTrinketBorders() end
end

function Style.UseStyleTextures()
	return Style.enabled
end

function Style:RefreshColor()
	if not self.enabled then return end
	self:RefreshIconStyle()
	if self.RefreshFrames then self:RefreshFrames() end
	self:RefreshOtherArtwork()
end

function Style:Apply()
	local db = self:GetDB()
	if not (db and db.enabled) then
		self:Disable()
		return
	end
	if self.ApplySystemMedia then self:ApplySystemMedia() end
	if self:GetAppearance() ~= "dark" then
		self:DisableDarkStyle()
		return
	end
	self.enabled = true
	self:RefreshAbilityBorders()
	self:InstallButtonHooks()
	self:ApplyButtons()
	if self.ApplyFrames then self:ApplyFrames() end
	if self.ApplyAuras then self:ApplyAuras() end
	if self.ApplyCompactRaid then self:ApplyCompactRaid() end
	self:RefreshOtherArtwork()
end

function Style:Enable()
	self:Apply()
end

local function RefreshLoadedArtwork()
	if not Style.enabled then return end
	Style:ApplyButtons()
	if Style.ApplyFrames then Style:ApplyFrames() end
	if Style.ApplyAuras then Style:ApplyAuras() end
	if Style.ApplyCompactRaid then Style:ApplyCompactRaid() end
end

function Style:QueueLoadedArtwork()
	if not self.enabled then return end
	local scheduler = SarychUI.UpdateScheduler
	if scheduler and scheduler.Queue then
		scheduler:Queue(self, RefreshLoadedArtwork, nil, "src/extensions/interface_style/core.lua")
	else RefreshLoadedArtwork() end
end

function Style:DisableDarkStyle()
	if not self.enabled then return end
	self.enabled = false
	self:RefreshAbilityBorders()
	local scheduler = SarychUI.UpdateScheduler
	if scheduler and scheduler.CancelQueued then scheduler:CancelQueued(self) end
	self:RestoreButtons()
	if self.RestoreAuras then self:RestoreAuras() end
	if self.RestoreCompactRaid then self:RestoreCompactRaid() end
	if self.RestoreFrames then self:RestoreFrames() end
	local menu = SarychUI.modules and SarychUI.modules.mainmenubar
	local modules = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	if menu and menu.ApplyButtonBorderAlpha and modules and modules.mainmenubar
		and modules.mainmenubar.enabled then menu:ApplyButtonBorderAlpha() end
	self:RefreshOtherArtwork()
end

function Style:Disable()
	self:DisableDarkStyle()
	if self.RestoreSystemMedia then self:RestoreSystemMedia() end
end

Style.RefreshConfig = Style.Apply

SarychUI:RegisterExtension("interface_style", Style)
