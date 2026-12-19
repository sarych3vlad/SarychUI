SarychUI.Frameworks = SarychUI.Frameworks or {}

local function Near(a, b)
	return a and b and math.abs(a - b) < 0.00001
end

function SarychUI.Frameworks.TextureCoordsMatch(region, left, right, top, bottom)
	local a, b, c, d, e, f, g, h = region:GetTexCoord()
	if e then
		return Near(a, left) and Near(b, top) and Near(c, left) and Near(d, bottom)
			and Near(e, right) and Near(f, top) and Near(g, right) and Near(h, bottom)
	end
	return Near(a, left) and Near(b, right) and Near(c, top) and Near(d, bottom)
end

function SarychUI.Frameworks.SetRegionInset(region, parent, inset)
	inset = inset or 0
	if region.GetNumPoints and region.GetPoint and region:GetNumPoints() == 2 then
		local a, b, c, x, y = region:GetPoint(1)
		local d, e, f, u, v = region:GetPoint(2)
		if a == "TOPLEFT" and b == parent and c == "TOPLEFT" and Near(x, inset) and Near(y, -inset)
			and d == "BOTTOMRIGHT" and e == parent and f == "BOTTOMRIGHT" and Near(u, -inset) and Near(v, inset) then return end
	end
	region:ClearAllPoints()
	region:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, -inset)
	region:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -inset, inset)
end

-- Geometry changes once, or when another owner actually resets it.
function SarychUI.Frameworks.ApplyButtonIconCrop(icon, button, inset, crop)
	if button then SarychUI.Frameworks.SetRegionInset(icon, button, inset or 2) end
	crop = crop or 0.1
	local edge = 1 - crop
	if not SarychUI.Frameworks.TextureCoordsMatch(icon, crop, edge, crop, edge) then
		icon:SetTexCoord(crop, edge, crop, edge)
	end
end

-- The owner retains the snapshot; no second cache or update driver is needed.
-- Restore only geometry, never an old spell/item texture, color or visibility.
function SarychUI.Frameworks.SetIconCrop(icon, saved, enabled, button, inset, crop)
	if not enabled then
		if saved then
			local region = saved.icon
			region:SetTexCoord(unpack(saved.coords))
			if saved.points then
				region:ClearAllPoints()
				for _, point in ipairs(saved.points) do region:SetPoint(unpack(point)) end
				region:SetSize(saved.width, saved.height)
			end
		end
		return nil
	end
	if not icon then return saved end
	if not saved then
		saved = { icon = icon, coords = { icon:GetTexCoord() } }
		if button then
			saved.width, saved.height, saved.points = icon:GetWidth(), icon:GetHeight(), {}
			for i = 1, icon:GetNumPoints() do saved.points[i] = { icon:GetPoint(i) } end
		end
	end
	SarychUI.Frameworks.ApplyButtonIconCrop(icon, button, inset, crop)
	return saved
end

-- The original nameplate layout reserves the default 28px cropped row.
-- Grow upward by the extra row height; all aura containers share display.scale.
-- Callers apply this only while the player row is below the center icons.
function SarychUI.Frameworks.AuraPlayerRowLift(size, square)
    local height = math.max(0, tonumber(size) or 28) * (square and 1 or 0.67)
    return math.max(0, height - 28 * 0.67)
end

-- Shared by live nameplate auras and their settings preview.
function SarychUI.Frameworks.ApplyAuraIconGeometry(icon, size, width, height)
    if not icon then return end
    if width and height then
        icon:SetSize(width, height)
        -- Увеличиваем изображение на 17% (показываем меньшую центральную часть)
        local imageScale = 1.17
        local cropAmount = (imageScale - 1) / (2 * imageScale)  -- (1.17-1)/(2*1.17) = 0.073

        -- Простая обрезка: от 30x30 к 30x20 = отрезаем по 5px сверху и снизу
        local cropTop = (size - height) / (2 * size)  -- 5/60 = 0.083
        local cropBottom = 1 - cropTop  -- 0.917

        icon:SetTexCoord(cropAmount, 1 - cropAmount, cropTop + cropAmount, cropBottom - cropAmount)
    else
        icon:SetSize(size, size)
        icon:SetTexCoord(0, 1, 0, 1) -- Полная иконка для квадратных
    end
end

-- FrameXML TargetFrame/BuffFrame debuff artwork; independent of proc/glow borders.
function SarychUI.Frameworks.ApplyDebuffTypeBorder(frame, icon, enabled, isDebuff, debuffType)
    local border = frame.nativeDebuffBorder
    if not enabled or not isDebuff or not icon then
        if border then border:Hide() end
        return
    end
    local colors = DebuffTypeColor
    local color = colors and (colors[debuffType or "none"] or colors.none)
    if not color then return end
    if not border then
        border = frame:CreateTexture(nil, "OVERLAY")
        border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays")
        border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
        frame.nativeDebuffBorder = border
    end
    if border._suiAuraIcon ~= icon then
        border:ClearAllPoints()
        border:SetPoint("TOPLEFT", icon, "TOPLEFT", -1, 1)
        border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
        border._suiAuraIcon = icon
    end
    border:SetVertexColor(color.r, color.g, color.b)
    border:Show()
end

-- The rim follows the caller's visible artwork, independent of glow and timer state.
function SarychUI.Frameworks.PaintAbilityRim(frame, anchor, rim, style, layer, sublevel)
	if not rim then
		rim = frame:CreateTexture(nil, layer, nil, sublevel)
		rim:SetAllPoints(anchor)
		rim:SetTexture(style.normalTexture)
	end
	rim:SetVertexColor(style:GetButtonBorderColor())
	rim:Show()
	return rim
end
