local Style = SarychUI_InterfaceStyle
local auras = setmetatable({}, { __mode = "k" })

local function SaveRegion(region)
	if not region then return end
	local saved = { texture = region.GetTexture and region:GetTexture(),
		coords = region.GetTexCoord and { region:GetTexCoord() },
		color = region.GetVertexColor and { region:GetVertexColor() },
		alpha = region.GetAlpha and region:GetAlpha(),
		shown = region.IsShown and region:IsShown(), points = {} }
	if region.GetNumPoints then
		for i = 1, region:GetNumPoints() do saved.points[i] = { region:GetPoint(i) } end
	end
	return saved
end

local function RestoreRegion(region, saved)
	if not region or not saved then return end
	if saved.texture and region.SetTexture then region:SetTexture(saved.texture) end
	if saved.coords and region.SetTexCoord then region:SetTexCoord(unpack(saved.coords)) end
	if saved.color and region.SetVertexColor then region:SetVertexColor(unpack(saved.color)) end
	if saved.alpha and region.SetAlpha then region:SetAlpha(saved.alpha) end
	if saved.shown ~= nil then
		if saved.shown then region:Show() else region:Hide() end
	end
	if region.ClearAllPoints then
		region:ClearAllPoints()
		for _, point in ipairs(saved.points) do region:SetPoint(unpack(point)) end
	end
end

-- FrameXML assigns slot 17 to the first icon when the off hand is enchanted.
-- With just the main hand enchanted, that same icon instead represents slot 16.
local function UpdateEnchantQuality(button, state)
	local slot = button:GetID()
	local link = (slot == 16 or slot == 17) and GetInventoryItemLink("player", slot) or nil
	if link == state.itemLink and (not link or state.quality) then return false end
	state.itemLink = link
	state.quality = link and select(3, GetItemInfo(link)) or nil
	return true
end

local function PaintAuraBorder(region, state)
	if state.quality then
		local r, g, b = GetItemQualityColor(state.quality)
		local _, _, _, a = Style.GetColor()
		SarychUI.Frameworks.SetVertexColorIfChanged(region, state.vertexSetter, r, g, b, a)
	elseif state.isDebuff and Style:GetDebuffOriginalColor() then
		local color = state.originalColor
		local _, _, _, a = Style.GetColor()
		SarychUI.Frameworks.SetVertexColorIfChanged(region, state.vertexSetter, color[1] or 1, color[2] or 1, color[3] or 1,
			(color[4] or 1) * a)
	else
		SarychUI.Frameworks.SetVertexColorIfChanged(region, state.vertexSetter, Style:GetButtonBorderColor())
	end
end

local function OnEnchantUpdate(button, elapsed)
	local state = auras[button]
	if not state or not Style.enabled then return end
	local remaining = (state.nextCheck or 0) - elapsed
	if remaining > 0 then state.nextCheck = remaining; return end
	state.nextCheck = 0.2
	if UpdateEnchantQuality(button, state) then PaintAuraBorder(state.border, state) end
end

function Style:StyleAuraButton(button)
	if not self.enabled or not button then return end
	local name = button.GetName and button:GetName()
	if not name or name:match("^Boss%d+TargetFrame") then return end
	local black = self:GetTextureMode() == "black"
	local icon = _G[name .. "Icon"]
	local isDebuff = name:find("Debuff", 1, true) ~= nil
	local enchant = name:match("^TempEnchant%d+$") ~= nil
	local border = _G[name .. "Border"]
	if not black and not border then return end
	local state = auras[button]
	if not state then
		state = { icon = icon,
			border = border, borderSaved = SaveRegion(border),
			isDebuff = isDebuff, black = black }
		auras[button] = state
	end
	if black and icon then
		self:FitMatte(button, icon)
		if icon.GetDrawLayer and icon:GetDrawLayer() ~= "BACKGROUND" then
			if not state.iconLayer then state.iconLayer, state.iconSub = icon:GetDrawLayer() end
			icon:SetDrawLayer("BACKGROUND")
		end
		if border and border.GetDrawLayer and border:GetDrawLayer() ~= "OVERLAY" then
			if not state.rimLayer then state.rimLayer, state.rimSub = border:GetDrawLayer() end
			border:SetDrawLayer("OVERLAY")
		end
		local inset, crop = self:ButtonCrop(button)
		state.iconCrop = SarychUI.Frameworks.SetIconCrop(icon, state.iconCrop, true, button, inset, crop)
		if button._suiEnchantIcon then
			SarychUI.Frameworks.ApplyButtonIconCrop(button._suiEnchantIcon, nil, nil, crop)
		end
	end
	if not border then
		if not icon then return end
		-- Native buffs lack a border. Reuse one private overlay across style changes.
		local rim = button._suiDarkBuffBorder
		if not rim then
			rim = button:CreateTexture(nil, "OVERLAY")
			rim:SetAllPoints(button)
			button._suiDarkBuffBorder = rim
		end
		if rim:GetTexture() ~= self.normalTexture then rim:SetTexture(self.normalTexture) end
		SarychUI.Frameworks.SetVertexColorIfChanged(rim, rim.SetVertexColor, self:GetButtonBorderColor())
		if not rim:IsShown() then rim:Show() end
		return
	end
	if enchant then
		UpdateEnchantQuality(button, state)
		if not button._suiEnchantQualityHook then
			button:HookScript("OnUpdate", OnEnchantUpdate)
			button._suiEnchantQualityHook = true
		end
	end
	if not state.vertexSetter then
		state.vertexSetter = border.SetVertexColor
		state.originalColor = { border:GetVertexColor() }
		if black then
			state.textureSetter = border.SetTexture
			border.SetTexture = function(region, path, ...)
				if path ~= Style.normalTexture then
					state.originalTexture = path
				end
				if Style.enabled and Style:GetTextureMode() == "black" then
					return state.textureSetter(region, Style.normalTexture, ...)
				end
				return state.textureSetter(region, path, ...)
			end
		end
		border.SetVertexColor = function(region, r, g, b, a)
			if Style.enabled then
				local color = state.originalColor
				color[1], color[2], color[3], color[4] = r, g, b, a or 1
				return PaintAuraBorder(region, state)
			end
			return state.vertexSetter(region, r, g, b, a)
		end
	end
	if black then
		local texture = Style.normalTexture
		if border:GetTexture() ~= texture then state.textureSetter(border, texture) end
		if not SarychUI.Frameworks.TextureCoordsMatch(border, 0, 1, 0, 1) then border:SetTexCoord(0, 1, 0, 1) end
		SarychUI.Frameworks.SetRegionInset(border, button, 0)
	end
	PaintAuraBorder(border, state)
	if black and not border:IsShown() then border:Show() end
end

function Style:ApplyAuras()
	if not self.enabled then return end
	local groups = {
		{ "BuffButton", 40 }, { "DebuffButton", 16 }, { "TempEnchant", 3 },
		{ "TargetFrameBuff", 32 }, { "TargetFrameDebuff", 16 },
		{ "FocusFrameBuff", 32 }, { "FocusFrameDebuff", 16 },
		{ "TargetFrameToTDebuff", 4 }, { "FocusFrameToTDebuff", 4 },
		{ "PetFrameDebuff", 4 },
	}
	for _, group in ipairs(groups) do
		for i = 1, group[2] do self:StyleAuraButton(_G[group[1] .. i]) end
	end
	for party = 1, 4 do
		for i = 1, 4 do self:StyleAuraButton(_G["PartyMemberFrame" .. party .. "Debuff" .. i]) end
	end
	if not self.auraHooksInstalled and hooksecurefunc then
		self.auraHooksInstalled = true
		if AuraButton_Update then
			hooksecurefunc("AuraButton_Update", function(prefix, index)
				if Style.enabled and prefix and index then
					Style:StyleAuraButton(_G[prefix .. index])
				end
			end)
		end
		if TargetFrame_UpdateAuras then
			hooksecurefunc("TargetFrame_UpdateAuras", function(frame)
				local name = frame and frame.GetName and frame:GetName()
				if Style.enabled and name and not name:match("^Boss%d+TargetFrame") then
					if name == "TargetFrame" or name == "FocusFrame" then
						for i = 1, 32 do Style:StyleAuraButton(_G[name .. "Buff" .. i]) end
						for i = 1, 16 do Style:StyleAuraButton(_G[name .. "Debuff" .. i]) end
					end
				end
			end)
		end
		if TargetofTarget_Update then
			hooksecurefunc("TargetofTarget_Update", function()
				if not Style.enabled then return end
				for _, prefix in ipairs({ "TargetFrameToTDebuff", "FocusFrameToTDebuff" }) do
					for i = 1, 4 do Style:StyleAuraButton(_G[prefix .. i]) end
				end
			end)
		end
		if RefreshDebuffs then
			hooksecurefunc("RefreshDebuffs", function(frame)
				local name = frame and frame.GetName and frame:GetName()
				if Style.enabled and name and not name:match("^Boss%d+TargetFrame") then
					for i = 1, 8 do Style:StyleAuraButton(_G[name .. "Debuff" .. i]) end
				end
			end)
		end
		if CompactUnitFrame_UpdateAuras then
			hooksecurefunc("CompactUnitFrame_UpdateAuras", function(frame)
				if not Style.enabled or not frame then return end
				for _, field in ipairs({ "buffFrames", "debuffFrames" }) do
					local buttons = frame[field]
					if buttons then
						for _, button in ipairs(buttons) do Style:StyleAuraButton(button) end
					end
				end
			end)
		end
	end
end

function Style:RefreshAuras()
	if not self.enabled then return end
	for button in pairs(auras) do self:StyleAuraButton(button) end
end

function Style:RestoreAuras()
	for button, state in pairs(auras) do
		self:HideMatte(button)
		if state.iconLayer then state.icon:SetDrawLayer(state.iconLayer, state.iconSub or 0) end
		if state.rimLayer then state.border:SetDrawLayer(state.rimLayer, state.rimSub or 0) end
		if button._suiDarkBuffBorder then button._suiDarkBuffBorder:Hide() end
		state.iconCrop = SarychUI.Frameworks.SetIconCrop(nil, state.iconCrop, false)
		if button._suiEnchantIcon and state.icon then
			button._suiEnchantIcon:SetTexCoord(state.icon:GetTexCoord())
		end
		local border = state.border
		if border and state.vertexSetter then
			if state.textureSetter then border.SetTexture = state.textureSetter end
			border.SetVertexColor = state.vertexSetter
		end
		if not state.black then
			if border and state.originalColor then
				border:SetVertexColor(unpack(state.originalColor))
			end
		elseif border then
			RestoreRegion(border, state.borderSaved)
			if state.originalTexture then border:SetTexture(state.originalTexture) end
			if state.originalColor then border:SetVertexColor(unpack(state.originalColor)) end
		end
		auras[button] = nil
	end
end
