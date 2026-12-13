local Style = SarychUI_InterfaceStyle
local states = setmetatable({}, { __mode = "k" })
local backgrounds = setmetatable({}, { __mode = "k" })

local original = {
	normal = {
		[[interface\buttons\ui-quickslot]],
		[[interface\buttons\ui-quickslot2]],
	},
	actionBorder = { [[interface\buttons\ui-actionbutton-border]] },
	hover = { [[interface\buttons\buttonhilight-square]] },
	pushed = { [[interface\buttons\ui-quickslot-depress]] },
	flash = { [[interface\buttons\ui-quickslotred]] },
}

local function TextureKey(path)
	if type(path) ~= "string" then return end
	return path:gsub("/", "\\"):lower():gsub("%.blp$", ""):gsub("%.tga$", "")
end

local glossKey = TextureKey(Style.textures.normal)
local function IsGloss(path)
	return path == Style.textures.normal or TextureKey(path) == glossKey
end

local function IsOriginal(path, kind)
	path = TextureKey(path)
	if not path then return false end
	for _, expected in ipairs(original[kind]) do
		if path == expected then return true end
	end
	return false
end

local function SaveRegion(state, region)
	if not region or state.regions[region] then return end
	local points = {}
	for i = 1, region:GetNumPoints() do
		points[i] = { region:GetPoint(i) }
	end
	state.regions[region] = {
		texture = region:GetTexture(),
		alpha = region:GetAlpha(),
		color = { region:GetVertexColor() },
		coords = { region:GetTexCoord() },
		width = region:GetWidth(),
		height = region:GetHeight(),
		points = points,
	}
end

-- Keep the action icon below the rim and leave text/flash above both.
-- Item slots have their own quality and equipment layers.
local function ActionLayer(state, region, layer)
	if state.preserveColor or not region.GetDrawLayer or not region.SetDrawLayer then return end
	local current, sub = region:GetDrawLayer()
	if not current then return end
	local saved = state.regions[region]
	if not saved.layer then saved.layer, saved.sub = current, sub end
	if current ~= layer then region:SetDrawLayer(layer) end
end

local function NormalColor(state, region, preserveOriginal)
	local color = state.lastNormalColors[region]
	local preserve = preserveOriginal or state.preserveColor
	local r, g, b, a = Style:GetBorderColor(preserve and color or nil)
	if not preserve and Style:GetTextureMode() == "classic" then
		a = a * (color[4] or 1)
	end
	return r, g, b, a
end

local function NormalAlpha(state)
	return state.manageBorderAlpha and Style:GetButtonBorderAlpha() or 1
end

-- ShowGrid and UpdateUsable write vertex alpha without replacing the
-- texture. Keep the same final opacity as a full slot update, even on
-- clients where SetVertexColor and SetAlpha share the alpha channel.
local function PaintNormal(state, region, preserveOriginal)
	local setter = state.alphaSetters[region]
	local alpha = setter and NormalAlpha(state)
	local r, g, b, a = NormalColor(state, region, preserveOriginal)
	-- Never submit the skin's opacity for a rim controlled by the slider.
	-- A deferred vertex write can otherwise undo SetAlpha after this call.
	if setter and state.manageBorderAlpha then
		local modules = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
		if modules and modules.mainmenubar and modules.mainmenubar.buttonBorderAlphaEnabled then a = alpha end
	end
	SarychUI.Frameworks.SetVertexColorIfChanged(region, state.colorSetters[region], r, g, b, a)
	if setter then SarychUI.Frameworks.SetAlphaIfChanged(region, setter, alpha) end
end

local function HoldNormalColor(state, region, preserveOriginal)
	if state.colorSetters[region] then return end
	local setter = region.SetVertexColor
	state.colorSetters[region] = setter
	state.lastNormalColors[region] = { region:GetVertexColor() }
	region.SetVertexColor = function(self, r, g, b, a)
		if Style.enabled then
			local color = state.lastNormalColors[self]
			color[1], color[2], color[3], color[4] = r, g, b, a or 1
			return PaintNormal(state, self, preserveOriginal)
		end
		return setter(self, r, g, b, a)
	end
end

local function ApplyActionBorder(button, state)
	if Style:GetTextureMode() ~= "classic" then return end
	local name = button.GetName and button:GetName()
	local border = name and _G[name .. "Border"]
	if not border or not IsOriginal(border:GetTexture(), "actionBorder") then return end
	SaveRegion(state, border)
	HoldNormalColor(state, border, true)
	border:SetVertexColor(unpack(state.lastNormalColors[border]))
end

local function HoldNormalAlpha(state, region)
	if state.alphaSetters[region] then return end
	local setter = region.SetAlpha
	state.alphaSetters[region] = setter
	state.lastNormalAlphas[region] = region:GetAlpha()
	region.SetAlpha = function(self, alpha)
		if Style.enabled then
			state.lastNormalAlphas[self] = alpha
			return SarychUI.Frameworks.SetAlphaIfChanged(self, setter, NormalAlpha(state))
		end
		return setter(self, alpha)
	end
end

local function ApplyNormal(button, state)
	local name = button.GetName and button:GetName()
	local normal = button:GetNormalTexture()
	local named = name and _G[name .. "NormalTexture"]
	local second = name and _G[name .. "NormalTexture2"]
	local black = Style:GetTextureMode() == "black"
	local styled = false
	local function Paint(region, namedRegion)
		if region and ((not black and namedRegion) or IsOriginal(region:GetTexture(), "normal")
			or IsGloss(region:GetTexture())
			or (not state.preserveColor and namedRegion and not region:GetTexture())) then
			if (not state.originalNormal or (state.nativePet and region == normal)) and IsOriginal(region:GetTexture(), "normal") then
				state.originalNormal = region:GetTexture()
			end
			SaveRegion(state, region)
			state.normalRegions[region] = true
			HoldNormalColor(state, region)
			if black or state.manageBorderAlpha then HoldNormalAlpha(state, region) end
			if black then
				if not IsGloss(region:GetTexture()) then region:SetTexture(Style.textures.normal) end
				ActionLayer(state, region, "BORDER")
				if not SarychUI.Frameworks.TextureCoordsMatch(region, 0, 1, 0, 1) then
					region:SetTexCoord(0, 1, 0, 1)
				end
				SarychUI.Frameworks.SetRegionInset(region, button, 0)
			end
			-- Keep Blizzard's item-state hue on equipment slots.
			PaintNormal(state, region)
			styled = true
		end
	end
	Paint(normal, normal == named or normal == second)
	if named ~= normal then Paint(named, true) end
	if second ~= normal and second ~= named then Paint(second, true) end
	return styled
end

local parts = {
	{ "hover", "GetHighlightTexture", "SetHighlightTexture" },
	{ "pushed", "GetPushedTexture", "SetPushedTexture" },
}

local function ApplyParts(button, state)
	for _, part in ipairs(parts) do
		local kind, getter = part[1], part[2]
		local region = button[getter] and button[getter](button)
		if region and (IsOriginal(region:GetTexture(), kind) or region:GetTexture() == Style.textures[kind]) then
			SaveRegion(state, region)
			if region:GetTexture() ~= Style.textures[kind] then region:SetTexture(Style.textures[kind]) end
		end
	end
	local name = button.GetName and button:GetName()
	local flash = name and _G[name .. "Flash"]
	if flash and (IsOriginal(flash:GetTexture(), "flash") or flash:GetTexture() == Style.textures.flash) then
		SaveRegion(state, flash)
		if flash:GetTexture() ~= Style.textures.flash then flash:SetTexture(Style.textures.flash) end
	end
end

local function ApplyIcon(button, state)
	local name = button.GetName and button:GetName()
	local icon = name and (_G[name .. "Icon"] or _G[name .. "IconTexture"])
	if not icon then return end
	SaveRegion(state, icon)
	state.iconRegions[icon] = true
	ActionLayer(state, icon, "BACKGROUND")
	state.iconCrop = SarychUI.Frameworks.SetIconCrop(icon, state.iconCrop, Style:GetCropIcons(), button)
end

local function ShadowMatches(back, r, g, b, a)
	if not back.GetBackdropBorderColor then
		return back.tintR == r and back.tintG == g and back.tintB == b and back.tintA == a
	end
	local x, y, z, w = back:GetBackdropBorderColor()
	-- The client can return channels rounded to 8 bits.
	local eps = 1 / 255
	return x and y and z and w and math.abs(x-r) < eps and math.abs(y-g) < eps
		and math.abs(z-b) < eps and math.abs(w-a*.9) < eps
end

local function ShowBackground(button)
	local back = backgrounds[button]
	if not back then
		back = CreateFrame("Frame", nil, button)
		back:ClearAllPoints()
		back:SetPoint("TOPLEFT", button, "TOPLEFT", -4, 4)
		back:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 4, -4)
		back.fill = back:CreateTexture(nil, "BACKGROUND")
		back.fill:SetTexture(Style.textures.background)
		back.fill:SetAllPoints(button)
		back:SetBackdrop({
			bgFile = "", edgeFile = Style.textures.shadow,
			tile = false, tileSize = 32, edgeSize = 5,
			insets = { left = 5, right = 5, top = 5, bottom = 5 },
		})
		backgrounds[button] = back
	end
	local r, g, b, a = Style:GetBackgroundColor()
	SarychUI.Frameworks.SetVertexColorIfChanged(back.fill, back.fill.SetVertexColor, r, g, b, a * 0.7)
	if not ShadowMatches(back, r, g, b, a) then
		back:SetBackdropBorderColor(r, g, b, a * 0.9)
		back.tintR, back.tintG, back.tintB, back.tintA = r, g, b, a
	end
	local level = math.max(0, button:GetFrameLevel() - 1)
	if (back.GetFrameLevel and back:GetFrameLevel() or back.styleLevel) ~= level then back:SetFrameLevel(level); back.styleLevel = level end
	if not back:IsShown() then back:Show() end
end

function Style:StylePreviewBackground(button)
	if self.enabled and self:GetTextureMode() == "black" then
		ShowBackground(button)
		backgrounds[button].isStylePreview = true
	elseif backgrounds[button] then
		backgrounds[button]:Hide()
	end
end

function Style:RefreshBackgrounds()
	if not self.enabled or self:GetTextureMode() ~= "black" then return end
	for button, back in pairs(backgrounds) do
		if back.isStylePreview or (states[button] and states[button].styled) then ShowBackground(button) end
	end
end

local StyleButton
local function InstallSetters(button, state)
	-- PetActionBar_Update alternates protected Show/Hide with texture writes.
	-- Leave the button methods native and style the slots in its secure post-hook.
	if state.nativePet or state.setters or not button.SetNormalTexture then return end
	state.setters = {}
	local normalSetter = button.SetNormalTexture
	state.setters.SetNormalTexture = normalSetter
	button.SetNormalTexture = function(self, path, ...)
		if Style.enabled and IsOriginal(path, "normal") then
			state.originalNormal = path
			local result = normalSetter(self,
				Style:GetTextureMode() == "black" and Style.textures.normal or path, ...)
			-- Stored actions can change slots without an ActionButton_Update.
			-- The parent may have moved to another frame level since styling.
			if state.styled and state.mode == "black" then
				ApplyNormal(self, state)
				ApplyIcon(self, state)
				ShowBackground(self)
			else
				StyleButton(self, state.preserveColor)
			end
			return result
		end
		return normalSetter(self, path, ...)
	end
	for _, part in ipairs(parts) do
		local kind, setterName = part[1], part[3]
		local setter = button[setterName]
		if setter then
			state.setters[setterName] = setter
			button[setterName] = function(self, path, ...)
				if Style.enabled and Style:GetTextureMode() == "black" and IsOriginal(path, kind) then
					local result = setter(self, Style.textures[kind], ...)
					ApplyParts(self, state)
					return result
				end
				return setter(self, path, ...)
			end
		end
	end
end

StyleButton = function(button, isItem)
	if not Style.enabled or not button or not button.GetNormalTexture then return end
	-- TalentButtonTemplate inherits ItemButtonTemplate and uses the same global
	-- item-update helpers. Both native talent panels own all of their artwork.
	-- Resolve ancestry at call time: TalentUI and InspectUI load on demand.
	-- Exclude the inspect talent subtree, not its sibling equipment slots.
	local owner = button
	while owner do
		if owner == _G.PlayerTalentFrame or owner == _G.InspectTalentFrame then return end
		owner = owner.GetParent and owner:GetParent()
	end
	-- LargeItemButtonTemplate includes both an icon and a text label. Its full
	-- rectangle is not an icon slot and must not receive square-slot artwork.
	if isItem and button:GetWidth() > button:GetHeight() + 1 then return end
	local state = states[button]
	if not state then
		local name = button.GetName and button:GetName() or ""
		state = {
			regions = {}, normalRegions = {}, iconRegions = {},
			colorSetters = {}, lastNormalColors = {},
			alphaSetters = {}, lastNormalAlphas = {}, preserveColor = isItem,
			mode = Style:GetTextureMode(),
			nativePet = name:match("^PetActionButton%d+$") ~= nil,
			manageBorderAlpha = not isItem or name == "MainMenuBarBackpackButton"
				or name:match("^CharacterBag%dSlot$") ~= nil,
		}
		states[button] = state
	end
	-- Empty action slots may get their first native texture only after creation.
	if not isItem and not state.setters then
		local normal = button:GetNormalTexture()
		if not normal or not normal:GetTexture() or normal:GetTexture() == "" then InstallSetters(button, state) end
	end
	local styled = ApplyNormal(button, state)
	state.styled = styled
	ApplyActionBorder(button, state)
	if styled then
		InstallSetters(button, state)
		ApplyIcon(button, state)
		if state.mode == "black" then
			ShowBackground(button)
			ApplyParts(button, state)
		end
	elseif backgrounds[button] then
		backgrounds[button]:Hide()
	end
end

function Style.StyleActionButton(button)
	StyleButton(button, false)
end

function Style.StyleItemButton(button)
	StyleButton(button, true)
end

local itemSlots = {
	"Head", "Neck", "Shoulder", "Back", "Chest", "Shirt", "Tabard",
	"Wrist", "Hands", "Waist", "Legs", "Feet", "Finger0", "Finger1",
	"Trinket0", "Trinket1", "MainHand", "SecondaryHand", "Ranged", "Ammo",
}

function Style:ApplyItemButtons()
	self.StyleItemButton(_G.MainMenuBarBackpackButton)
	self.StyleItemButton(_G.KeyRingButton)
	for i = 0, 3 do self.StyleItemButton(_G["CharacterBag" .. i .. "Slot"]) end
	for _, slot in ipairs(itemSlots) do self.StyleItemButton(_G["Character" .. slot .. "Slot"]) end
	for frame = 1, (NUM_CONTAINER_FRAMES or 13) do
		for slot = 1, 36 do
			self.StyleItemButton(_G["ContainerFrame" .. frame .. "Item" .. slot])
		end
	end
	for i = 1, 28 do self.StyleItemButton(_G["BankFrameItem" .. i]) end
	for i = 1, 7 do self.StyleItemButton(_G["BankFrameBag" .. i]) end
	for i = 1, 12 do self.StyleItemButton(_G["MerchantItem" .. i .. "ItemButton"]) end
end

function Style:ApplyButtons()
	if not self.enabled then return end
	local prefixes = {
		"ActionButton", "BonusActionButton", "MultiBarBottomLeftButton",
		"MultiBarBottomRightButton", "MultiBarRightButton", "MultiBarLeftButton",
	}
	for i = 1, 12 do
		for _, prefix in ipairs(prefixes) do self.StyleActionButton(_G[prefix .. i]) end
	end
	for i = 1, (NUM_PET_ACTION_SLOTS or 10) do self.StyleActionButton(_G["PetActionButton" .. i]) end
	for i = 1, (NUM_SHAPESHIFT_SLOTS or 10) do self.StyleActionButton(_G["ShapeshiftButton" .. i]) end
	for i = 1, (POSSESS_SLOTS or 2) do self.StyleActionButton(_G["PossessButton" .. i]) end
	for i = 1, 12 do self.StyleActionButton(_G["MultiCastActionButton" .. i]) end
	self.StyleActionButton(_G.MultiCastSummonSpellButton)
	self.StyleActionButton(_G.MultiCastRecallSpellButton)
	local bars = SarychUI and SarychUI.FrostAtomBars
	if bars and bars.IsActive and bars.IsActive() and bars.ForEachStyledButton then
		bars.ForEachStyledButton(self.StyleActionButton)
	end
	for i = 1, 120 do self.StyleActionButton(_G["SarychUIActionButton" .. i]) end
	for _, button in ipairs(SarychUI.ActionBars and SarychUI.ActionBars.extraButtons or {}) do self.StyleActionButton(button) end
end

function Style:RefreshButtonAppearance()
	self:ApplyButtons()
end

function Style:RefreshGloss()
	if not self.enabled then return end
	for button, state in pairs(states) do
		-- Use the same eligibility checks as the initial application. Merely
		-- seeing an item button does not mean its artwork belongs to this skin.
		StyleButton(button, state.preserveColor)
	end
	if self.RefreshAuras then self:RefreshAuras() end
	if self.RefreshFrameGloss then self:RefreshFrameGloss() end
end

function Style:RestoreButtons()
	for _, back in pairs(backgrounds) do if back.isStylePreview then back:Hide() end end
	for button, state in pairs(states) do
		state.iconCrop = SarychUI.Frameworks.SetIconCrop(nil, state.iconCrop, false)
		if state.setters then
			for method, setter in pairs(state.setters) do button[method] = setter end
		end
		for region, setter in pairs(state.colorSetters) do region.SetVertexColor = setter end
		for region, setter in pairs(state.alphaSetters) do region.SetAlpha = setter end
		local normal = button:GetNormalTexture()
		if normal and IsGloss(normal:GetTexture()) and state.originalNormal then
			button:SetNormalTexture(state.originalNormal)
		end
		for region, saved in pairs(state.regions) do
			if saved.layer and region:GetDrawLayer() ~= saved.layer then
				if saved.sub then region:SetDrawLayer(saved.layer, saved.sub)
				else region:SetDrawLayer(saved.layer) end
			end
			if state.normalRegions[region] then
				if IsGloss(region:GetTexture()) then
					region:SetTexture(state.originalNormal or saved.texture)
				end
			elseif not state.iconRegions[region] then
				region:SetTexture(saved.texture)
			end
			if not state.iconRegions[region] then
				region:SetVertexColor(unpack(state.lastNormalColors[region] or saved.color))
			end
			if state.alphaSetters[region] then
				region:SetAlpha(state.lastNormalAlphas[region] or saved.alpha)
			end
			if state.mode == "black" and not state.iconRegions[region] then
				region:SetTexCoord(unpack(saved.coords))
				region:ClearAllPoints()
				for _, point in ipairs(saved.points) do region:SetPoint(unpack(point)) end
				region:SetSize(saved.width, saved.height)
			end
		end
		if backgrounds[button] then backgrounds[button]:Hide() end
		states[button] = nil
	end
end

function Style:InstallButtonHooks()
	if self.buttonHooksInstalled or not hooksecurefunc then return end
	self.buttonHooksInstalled = true
	if ActionButton_Update then hooksecurefunc("ActionButton_Update", self.StyleActionButton) end
	for _, name in ipairs({ "PetActionBar_Update", "ShapeshiftBar_Update", "PossessBar_Update",
		"MultiCastActionBarFrame_Update", "MultiCastSummonSpellButton_Update", "MultiCastRecallSpellButton_Update" }) do
		if _G[name] then
			hooksecurefunc(name, function()
				if Style.enabled then Style:ApplyButtons() end
			end)
		end
	end
	if SetItemButtonTexture then
		hooksecurefunc("SetItemButtonTexture", function(button)
			if Style.enabled then Style.StyleItemButton(button) end
		end)
	end
	if SetItemButtonNormalTextureVertexColor then
		hooksecurefunc("SetItemButtonNormalTextureVertexColor", function(button)
			if Style.enabled then Style.StyleItemButton(button) end
		end)
	end
	local events = CreateFrame("Frame")
	events:RegisterEvent("PLAYER_ENTERING_WORLD")
	events:RegisterEvent("ADDON_LOADED")
	events:SetScript("OnEvent", function()
		Style:QueueLoadedArtwork()
	end)
end
