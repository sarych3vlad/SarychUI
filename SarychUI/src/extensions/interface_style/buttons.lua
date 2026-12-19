local Style = SarychUI_InterfaceStyle
local states = setmetatable({}, { __mode = "k" })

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

local buttonBorderKey = TextureKey(Style.normalTexture)
local function IsButtonBorder(path)
	return path == Style.normalTexture or TextureKey(path) == buttonBorderKey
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
-- Leave separate item quality and status overlays alone.
local function ActionLayer(state, region, layer)
	if not region.GetDrawLayer or not region.SetDrawLayer then return end
	local current, sub = region:GetDrawLayer()
	if not current then return end
	local saved = state.regions[region]
	if not saved.layer then saved.layer, saved.sub = current, sub end
	if current ~= layer then region:SetDrawLayer(layer) end
end

local function NormalColor(state, region, preserveOriginal)
	local r, g, b, a = Style:GetButtonBorderColor()
	if state.mode == "classic" then
		local color = state.lastNormalColors[region]
		if preserveOriginal or state.isBagButton then
			return SarychUI.Frameworks.ModulateTextureColor(r, g, b, a, 1, color)
		end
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
			or IsButtonBorder(region:GetTexture())
			or (not state.isBagButton and namedRegion and not region:GetTexture())) then
			if (not state.originalNormal or (state.nativePet and region == normal)) and IsOriginal(region:GetTexture(), "normal") then
				state.originalNormal = region:GetTexture()
			end
			SaveRegion(state, region)
			state.normalRegions[region] = true
			HoldNormalColor(state, region)
			if black or state.manageBorderAlpha then HoldNormalAlpha(state, region) end
			if black then
				if not IsButtonBorder(region:GetTexture()) then region:SetTexture(Style.normalTexture) end
				ActionLayer(state, region, "OVERLAY")
				if not SarychUI.Frameworks.TextureCoordsMatch(region, 0, 1, 0, 1) then
					region:SetTexCoord(0, 1, 0, 1)
				end
				SarychUI.Frameworks.SetRegionInset(region, button, 0)
			end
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
			-- Keep native hover and press feedback inside the dark rim.
			local inset = Style:ButtonCrop(button)
			SarychUI.Frameworks.SetRegionInset(region, button, inset)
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
	Style:FitMatte(button, icon, NormalAlpha(state))
	-- A child cooldown draws above all its parent's textures. Confine the
	-- sweep to the artwork so it cannot cover the rim or the slot text.
	local swipe = name and _G[name .. "Cooldown"]
	if swipe and swipe.GetNumPoints and not (swipe.IsProtected and swipe:IsProtected()) then
		if not state.swipe then
			state.swipe = swipe
			state.swipePoints = {}
			for i = 1, swipe:GetNumPoints() do state.swipePoints[i] = { swipe:GetPoint(i) } end
		end
		SarychUI.Frameworks.SetRegionInset(swipe, button, Style:ButtonCrop(button))
	end
	state.iconCrop = SarychUI.Frameworks.SetIconCrop(icon, state.iconCrop, true, button, Style:ButtonCrop(button))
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
				Style:GetTextureMode() == "black" and Style.normalTexture or path, ...)
			-- Stored actions can change slots without an ActionButton_Update.
			if state.styled and state.mode == "black" then
				ApplyNormal(self, state)
				ApplyIcon(self, state)
			else
				StyleButton(self, state.isBagButton)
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

StyleButton = function(button, isBagButton)
	if not Style.enabled or not button or not button.GetNormalTexture then return end
	-- Explicit callers must also leave talent artwork alone.
	local owner = button
	while owner do
		if owner == _G.PlayerTalentFrame or owner == _G.InspectTalentFrame then return end
		owner = owner.GetParent and owner:GetParent()
	end
	local state = states[button]
	if not state then
		local name = button.GetName and button:GetName() or ""
		state = {
			regions = {}, normalRegions = {}, iconRegions = {},
			colorSetters = {}, lastNormalColors = {},
			alphaSetters = {}, lastNormalAlphas = {}, isBagButton = isBagButton,
			mode = Style:GetTextureMode(),
			nativePet = name:match("^PetActionButton%d+$") ~= nil,
			manageBorderAlpha = not isBagButton or name ~= "KeyRingButton",
		}
		states[button] = state
	end
	-- Empty action slots may get their first native texture only after creation.
	if not isBagButton and not state.setters then
		local normal = button:GetNormalTexture()
		if not normal or not normal:GetTexture() or normal:GetTexture() == "" then InstallSetters(button, state) end
	end
	local styled = ApplyNormal(button, state)
	state.styled = styled
	ApplyActionBorder(button, state)
	if styled then
		InstallSetters(button, state)
		ApplyIcon(button, state)
		if state.mode == "black" then ApplyParts(button, state) end
	end
end

function Style.StyleActionButton(button)
	StyleButton(button, false)
end

local function RefreshBackpack(button)
	local state = Style.enabled and states[button]
	if not state or not state.styled then return end
	local normal = button:GetNormalTexture()
	if normal and state.normalRegions[normal] and IsButtonBorder(normal:GetTexture()) then
		PaintNormal(state, normal)
	else
		StyleButton(button, true)
	end
end

local function ApplyBagBar()
	local backpack = _G.MainMenuBarBackpackButton
	StyleButton(backpack, true)
	if backpack and backpack.HookScript and not backpack._suiRimHooked then
		backpack:HookScript("OnEvent", RefreshBackpack)
		backpack:HookScript("OnShow", RefreshBackpack)
		backpack._suiRimHooked = true
	end
	StyleButton(_G.KeyRingButton, true)
	for i = 0, 3 do StyleButton(_G["CharacterBag" .. i .. "Slot"], true) end
end

local function ApplySeries(prefix, count)
	for i = 1, count do Style.StyleActionButton(_G[prefix .. i]) end
end

local function ApplyPet() ApplySeries("PetActionButton", NUM_PET_ACTION_SLOTS or 10) end
local function ApplyStance() ApplySeries("ShapeshiftButton", NUM_SHAPESHIFT_SLOTS or 10) end
local function ApplyPossess() ApplySeries("PossessButton", POSSESS_SLOTS or 2) end
local function ApplyTotems()
	ApplySeries("MultiCastActionButton", 12)
	Style.StyleActionButton(_G.MultiCastSummonSpellButton)
	Style.StyleActionButton(_G.MultiCastRecallSpellButton)
end

function Style:ApplyButtons()
	if not self.enabled then return end
	local prefixes = {
		"ActionButton", "BonusActionButton", "MultiBarBottomLeftButton",
		"MultiBarBottomRightButton", "MultiBarRightButton", "MultiBarLeftButton",
	}
	for _, prefix in ipairs(prefixes) do ApplySeries(prefix, 12) end
	ApplyPet()
	ApplyStance()
	ApplyPossess()
	ApplyTotems()
	ApplyBagBar()
	local bars = SarychUI and SarychUI.FrostAtomBars
	if bars and bars.IsActive and bars.IsActive() and bars.ForEachStyledButton then
		bars.ForEachStyledButton(self.StyleActionButton)
	end
	ApplySeries("SarychUIActionButton", 120)
	for _, button in ipairs(SarychUI.ActionBars and SarychUI.ActionBars.extraButtons or {}) do self.StyleActionButton(button) end
end

function Style:RefreshButtonAppearance()
	self:ApplyButtons()
end

function Style:RefreshIconStyle()
	if not self.enabled then return end
	for button, state in pairs(states) do
		-- Use the same eligibility checks as the initial application. Merely
		-- seeing an item button does not mean its artwork belongs to this skin.
		StyleButton(button, state.isBagButton)
	end
	if self.RefreshAuras then self:RefreshAuras() end
	if self.RefreshCastIcons then self:RefreshCastIcons() end
	self:RefreshAbilityBorders()
end

function Style:RestoreButtons()
	for button, state in pairs(states) do
		Style:HideMatte(button)
		if state.swipe then
			state.swipe:ClearAllPoints()
			for _, point in ipairs(state.swipePoints) do state.swipe:SetPoint(unpack(point)) end
		end
		state.iconCrop = SarychUI.Frameworks.SetIconCrop(nil, state.iconCrop, false)
		if state.setters then
			for method, setter in pairs(state.setters) do button[method] = setter end
		end
		for region, setter in pairs(state.colorSetters) do region.SetVertexColor = setter end
		for region, setter in pairs(state.alphaSetters) do region.SetAlpha = setter end
		local normal = button:GetNormalTexture()
		if normal and IsButtonBorder(normal:GetTexture()) and state.originalNormal then
			button:SetNormalTexture(state.originalNormal)
		end
		for region, saved in pairs(state.regions) do
			if saved.layer and region:GetDrawLayer() ~= saved.layer then
				if saved.sub then region:SetDrawLayer(saved.layer, saved.sub)
				else region:SetDrawLayer(saved.layer) end
			end
			if state.normalRegions[region] then
				if IsButtonBorder(region:GetTexture()) then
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
		states[button] = nil
	end
end

function Style:InstallButtonHooks()
	if self.buttonHooksInstalled or not hooksecurefunc then return end
	self.buttonHooksInstalled = true
	-- Only refresh known bar buttons. Item and equipment windows stay native.
	if ActionButton_Update then
		hooksecurefunc("ActionButton_Update", function(button)
			if Style.enabled and states[button] then Style.StyleActionButton(button) end
		end)
	end
	local function HookBar(name, refresh)
		if _G[name] then
			hooksecurefunc(name, function()
				if Style.enabled then refresh() end
			end)
		end
	end
	HookBar("PetActionBar_Update", ApplyPet)
	HookBar("ShapeshiftBar_Update", ApplyStance)
	HookBar("PossessBar_Update", ApplyPossess)
	HookBar("MultiCastActionBarFrame_Update", ApplyTotems)
	HookBar("MultiCastSummonSpellButton_Update", ApplyTotems)
	HookBar("MultiCastRecallSpellButton_Update", ApplyTotems)
end
