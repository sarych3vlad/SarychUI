local SuiTimer = select(2, ...).Compat.Timer
-- ElvUI-aware dynamic layout for SarychUI plates_auras (elvui profile only)

local Layout = {}
SarychUI = SarychUI or {}
SarychUI.PlatesAurasElvUI = Layout

local hooksInstalled = false
local pendingRefresh = {}
local npModule = nil

local ANCHOR_RESOLVERS = {
	health = function(unitFrame)
		return unitFrame and unitFrame.Health
	end,
	plate = function(unitFrame, rootPlate)
		return unitFrame
	end,
	castbar = function(unitFrame)
		if unitFrame and unitFrame.CastBar and unitFrame.CastBar:IsShown() then
			return unitFrame.CastBar
		end
		return unitFrame and unitFrame.Health
	end,
	name = function(unitFrame)
		return unitFrame and unitFrame.Name
	end,
	root = function(unitFrame, rootPlate)
		return rootPlate
	end,
}

local function GetModule()
	return SarychUI and SarychUI:GetModule("plates_auras", true)
end

local function GetNPModule()
	if npModule then
		return npModule
	end
	local engine = _G.SarychUI_ElvUI_NamePlates and _G.SarychUI_ElvUI_NamePlates[1]
	if engine and engine.GetModule then
		npModule = engine:GetModule("NamePlates", true)
	end
	return npModule
end

local CASTBAR_ICON_GAP = 4
local CASTBAR_ICON_RIGHT_EXTRA_Y = -6

-- Center only (keep in sync with options.lua / defaults). Player strip does not grow with plate.
local RESPONSIVE_SCALE_DEFAULTS = {
	center = { enabled = true, factor = 0.55, maxBonus = 0.20 },
}

function Layout.IsActive()
	if not SarychUI or not SarychUI.GetNameplateMode then
		return false
	end
	if SarychUI:GetNameplateMode() ~= "elvui" then
		return false
	end
	local owner = SarychUI.modules.health_indicators
	if owner then return owner:IsNamePlatesRunning() end
	return true
end

function Layout.GetElvUIUnitFrame(namePlate)
	if not namePlate then return nil end
	return namePlate.UnitFrame
end

-- Shared by Classic, ElvUI and the aura test renderer. Side auras follow the
-- visible summon icon directly, without health/castbar offsets or proportional
-- placement. SetPoint keeps this relationship when the icon moves during a cast.
function Layout.GetIconOnlyAnchor(namePlate)
    if not namePlate then return end
    local frame = namePlate.UnitFrame
    local icon
    if frame then
        icon = frame.IconOnlyChanged and frame.IconFrame
    else
        icon = namePlate._suiPetIconAnchor or namePlate._suiTotemIconAnchor
    end
    if icon and icon:IsShown() then return icon end
end

function Layout.AnchorRightToIcon(container, namePlate)
    local icon = Layout.GetIconOnlyAnchor(namePlate)
    if not container or not icon then return false end
    container:ClearAllPoints()
    container:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    return true
end

-- CC/cast aura centers use the same seat above summon icons in both renderers.
-- Anchoring BOTTOM here adds half the aura container height in ElvUI.
function Layout.AnchorCenterToIcon(container, namePlate, x, y)
    local icon = Layout.GetIconOnlyAnchor(namePlate)
    if not container or not icon then return false end
    container:ClearAllPoints()
    local offset = Layout.AboveComboY(container, namePlate, icon, "CENTER", "TOP", (y or 0) + 12)
    container:SetPoint("CENTER", icon, "TOP", x or 0, offset)
    return true
end

-- Friendly ElvUI plates may deliberately hide Health and leave only Name visible.
-- The right aura block must follow that visible element instead of the hidden bar.
-- Icon-only style-filter plates (totems/unique units) are handled separately and
-- must never be mistaken for a name-only friendly plate.
function Layout.IsNameOnlyPlate(namePlate)
	local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
	local health = unitFrame and unitFrame.Health
	local name = unitFrame and unitFrame.Name
	if not health or not name or unitFrame.IconOnlyChanged then
		return false
	end

	-- LibNameplates can announce a recycled plate before ElvUI has finished its
	-- first Update_HealthBar pass. At that moment IsShown() still describes the
	-- previous unit, while ElvUI's unit configuration already tells us whether
	-- this friendly plate is name-only. Awesome announces it later, which is why
	-- the two backends used to choose different anchors for the same plate.
	local NP = GetNPModule()
	local unitDB = NP and NP.db and NP.db.units and unitFrame.UnitType
		and NP.db.units[unitFrame.UnitType]
	local healthConfigured = unitDB and unitDB.health and unitDB.health.enable
	local targetHealth = unitFrame.isTarget and NP and NP.db and NP.db.alwaysShowTargetHealth
	if unitDB and not healthConfigured and not targetHealth then
		local nameEnabled = not unitDB.name or unitDB.name.enable ~= false
		if nameEnabled then
			return true
		end
	end

	if health:IsShown() then
		return false
	end
	if name.IsShown and not name:IsShown() then
		return false
	end
	local text = name.GetText and name:GetText()
	return text ~= nil and text ~= ""
end

function Layout.GetRootPlate(namePlate, unitFrame)
	if namePlate then return namePlate end
	if unitFrame then
		return unitFrame:GetParent()
	end
	return nil
end

function Layout.GetActiveLayoutProfile()
	local db = SarychUI and SarychUI.db and SarychUI.db.profile
		and SarychUI.db.profile.modules and SarychUI.db.profile.modules.plates_auras

	-- This module only lays out ElvUI plates. Never let the fallback bridge's
	-- early/classic mode leak the classic 5,-10 offsets into these anchors.
	if db and db.profiles and db.profiles.elvui then
		return db.profiles.elvui
	end

	local mod = GetModule()
	if mod and mod.EnsureProfiles then
		mod:EnsureProfiles()
		db = SarychUI and SarychUI.db and SarychUI.db.profile
			and SarychUI.db.profile.modules and SarychUI.db.profile.modules.plates_auras
		if db and db.profiles and db.profiles.elvui then
			return db.profiles.elvui
		end
	end

	local defaults = SarychUI and SarychUI.defaults and SarychUI.defaults.profile
		and SarychUI.defaults.profile.modules and SarychUI.defaults.profile.modules.plates_auras
	if defaults and defaults.profiles then
		return defaults.profiles.elvui
	end
	return nil
end

function Layout.ResolveAnchorFrame(namePlate, anchorKey)
	local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
	if not unitFrame then
		return namePlate, nil
	end

    -- Icon-only pets have no visible health bar. Follow the actual icon,
    -- including its size and vertical position.
    if unitFrame._suiPetIconTexture and unitFrame.IconOnlyChanged and unitFrame.IconFrame
        and anchorKey ~= "centerContainer" then
        return namePlate, unitFrame.IconFrame
    end

	local resolver = ANCHOR_RESOLVERS[anchorKey or "health"] or ANCHOR_RESOLVERS.health
	local anchor = resolver(unitFrame, namePlate)
	if not anchor then
		anchor = unitFrame.Health or unitFrame
	end

	-- Keep the scale chain backend-independent. The aura container belongs to the
	-- real plate root and is only anchored to an ElvUI region.
	local parent = namePlate
	return parent, anchor
end

function Layout.GetPlateScale(unitFrame)
	if not unitFrame then
		return 1
	end

	-- Prefer live health width: tracks ElvUI's tween and avoids stale currentScale
	-- mid-SetFrameScale (currentScale is assigned after Configure_HealthBarScale).
	if unitFrame.Health and npModule and npModule.db and unitFrame.UnitType then
		local db = npModule.db.units[unitFrame.UnitType]
		local baseWidth = db and db.health and db.health.width
		if baseWidth and baseWidth > 0 then
			local width = unitFrame.Health:GetWidth() or 0
			if width > 0 then
				return width / baseWidth
			end
		end
	end

	if unitFrame.currentScale and unitFrame.currentScale > 0 then
		return unitFrame.currentScale
	end

	if unitFrame.GetScale then
		local frameScale = unitFrame:GetScale()
		if frameScale and frameScale > 0 then
			return frameScale
		end
	end

	return 1
end

function Layout.GetResponsiveScaleConfig(slotName)
	-- Only center supports plate-growth; ignore leftover player DB keys.
	local defaults = RESPONSIVE_SCALE_DEFAULTS[slotName]
	if not defaults then
		return nil
	end
	local profile = Layout.GetActiveLayoutProfile()
	local cfg = profile and profile.plateResponsiveScale and profile.plateResponsiveScale[slotName]
	if not cfg then
		return defaults
	end
	local enabled = cfg.enabled
	if enabled == nil then enabled = defaults.enabled end
	local factor = cfg.factor
	if factor == nil then factor = defaults.factor end
	local maxBonus = cfg.maxBonus
	if maxBonus == nil then maxBonus = defaults.maxBonus end
	return {
		enabled = enabled,
		factor = factor,
		maxBonus = maxBonus,
	}
end

function Layout.CalculateResponsiveScaleBonus(plateScale, config)
	if not config or config.enabled == false then
		return 0
	end

	local factor = config.factor
	if factor == nil then factor = 0 end
	local maxBonus = config.maxBonus
	if maxBonus == nil then maxBonus = 0 end
	-- Grow with the plate: factor 1.0 ~= same relative growth as the indicator.
	local delta = math.max(0, (plateScale or 1) - 1)
	return math.min(maxBonus, delta * factor)
end

function Layout.SetContainerScale(container, targetScale)
	if not container then
		return
	end

	targetScale = targetScale or 1
	container:SetScale(targetScale)
	container.sarVisualScale = targetScale
end

function Layout.GetSlotEffectiveScale(slotName, baseScale, unitFrame)
	baseScale = baseScale or 1
	local config = Layout.GetResponsiveScaleConfig(slotName)
	if not config or config.enabled == false then
		return baseScale, 0
	end
	local bonus = Layout.CalculateResponsiveScaleBonus(Layout.GetPlateScale(unitFrame), config)
	return baseScale * (1 + bonus), bonus
end

function Layout.GetSlotSizeMultiplier(slotName, unitFrame)
	-- Only center grows with the plate; other slots always stay at base size.
	if slotName ~= "center" then
		return 1, 0
	end
	local config = Layout.GetResponsiveScaleConfig(slotName)
	if not config or config.enabled == false then
		return 1, 0
	end
	local bonus = Layout.CalculateResponsiveScaleBonus(Layout.GetPlateScale(unitFrame), config)
	return 1 + bonus, bonus
end

-- Center growth via SetSize (plate scale bonus). display.scale stays on SetScale.
local function ApplyCenterIconSizes(namePlate, mult)
	mult = mult or 1
	local szControl = (_G.ICON_SIZE_CONTROL or 46) * mult
	local szCast = (_G.ICON_SIZE_CAST or 46) * mult

	if namePlate.centerContainer then
		SarychUI.PlateAuraCenter.Resize(namePlate, szControl, szCast)
		namePlate.centerContainer.sarSizeMult = mult
	end
	if namePlate.controlFrame then
		namePlate.controlFrame:SetSize(szControl, szControl)
		if namePlate.controlFrame.auraIcon then
			namePlate.controlFrame.auraIcon:SetSize(szControl, szControl)
		end
		if namePlate.controlFrame.UpdateBorderSize then
			namePlate.controlFrame.UpdateBorderSize()
		end
	end
	if namePlate.castFrame then
		namePlate.castFrame:SetSize(szCast, szCast)
		if namePlate.castFrame.auraIcon then
			namePlate.castFrame.auraIcon:SetSize(szCast, szCast)
		end
		if namePlate.castFrame.UpdateBorderSize then
			namePlate.castFrame.UpdateBorderSize()
		end
	end
end

function Layout.ApplyContainerResponsiveScale(namePlate, container, slotName, baseScale, unitFrame)
	if not Layout.IsActive() or not container or not namePlate then
		if container and baseScale then
			container:SetScale(baseScale)
		end
		return
	end

	if slotName == "center" or slotName == "player" then
		Layout.UpdatePlateResponsiveScale(namePlate, {
			unitFrame = unitFrame,
			baseScale = baseScale,
			source = "apply-" .. tostring(slotName),
		})
		return
	end

	baseScale = baseScale or container.sarBaseScale or 1
	container.sarBaseScale = baseScale
	Layout.SetContainerScale(container, baseScale)
end

function Layout.UpdatePlateResponsiveScale(namePlate, options)
	if not Layout.IsActive() or not namePlate then
		return
	end

	options = options or {}
	local unitFrame = options.unitFrame or Layout.GetElvUIUnitFrame(namePlate)

	local profile = Layout.GetActiveLayoutProfile()
	local profileBaseScale
	if _G.sarPlatesAuras_GetDisplayScale then
		profileBaseScale = _G.sarPlatesAuras_GetDisplayScale()
	end
	profileBaseScale = profileBaseScale or (profile and profile.display and profile.display.scale) or 0.8
	if options.baseScale then
		profileBaseScale = options.baseScale
	end

	local centerMult = Layout.GetSlotSizeMultiplier("center", unitFrame)

	if namePlate.centerContainer then
		namePlate.centerContainer.sarBaseScale = profileBaseScale
		Layout.SetContainerScale(namePlate.centerContainer, profileBaseScale)
		ApplyCenterIconSizes(namePlate, centerMult)
	end

	-- Mobility + Other share this container. Normalize it in the same final
	-- layout pass as CC/Cast and Player so neither backend can retain an older
	-- scale after recycling a plate or changing profiles.
	if namePlate.mobilityContainer then
		namePlate.mobilityContainer.sarBaseScale = profileBaseScale
		Layout.SetContainerScale(namePlate.mobilityContainer, profileBaseScale)
	end

	-- Player strip: fixed icon sizes + display.scale only (no plate-growth).
	if namePlate.playerFrame then
		namePlate.playerFrame.sarBaseScale = profileBaseScale
		Layout.SetContainerScale(namePlate.playerFrame, profileBaseScale)
	end
end

local function AsElvUIUnitFrame(frame)
	if frame and type(frame.GetParent) == "function" and frame.Health then
		return frame
	end
	return nil
end

local function InstallHealthSizeSync(unitFrame)
	unitFrame = AsElvUIUnitFrame(unitFrame)
	if not unitFrame then return end

	local health = unitFrame.Health
	if not health or health.sarAuraScaleSyncInstalled then
		return
	end
	health.sarAuraScaleSyncInstalled = true

	local rootPlate = unitFrame:GetParent()
	local originalOnSizeChanged = health:GetScript("OnSizeChanged")

	health:SetScript("OnSizeChanged", function(self, width, height)
		if originalOnSizeChanged then
			originalOnSizeChanged(self, width, height)
		end
		if Layout.IsActive() and rootPlate then
			-- Keep anchors (proportional) and icon scale in sync while ElvUI tweens health size.
			Layout.UpdateElvUIAuraAnchor(rootPlate, {
				unitFrame = unitFrame,
				source = "elvui-health-size-changed",
			})
		end
	end)
end

local function InstallPlateLifecycleSync(namePlate, unitFrame)
	if not namePlate or not unitFrame or namePlate.sarAuraLayoutLifecycleInstalled then
		return
	end
	namePlate.sarAuraLayoutLifecycleInstalled = true

	local function refresh()
		if Layout.IsActive() and namePlate:IsShown() then
			Layout.ScheduleRefresh(namePlate)
		end
	end

	-- Fallback can paint during plate recycling/configuration. Re-anchor once the
	-- root or ElvUI unit frame becomes visible, and whenever target health toggles.
	if namePlate.HookScript then
		namePlate:HookScript("OnShow", refresh)
	end
	if unitFrame.HookScript then
		unitFrame:HookScript("OnShow", refresh)
	end
	local health = unitFrame.Health
	if health and health.HookScript then
		health:HookScript("OnShow", refresh)
		health:HookScript("OnHide", refresh)
	end
end

-- Full layout refresh on plate visual scale/size: responsive icon scale AND proportional offsets.
local function SyncAuraLayoutFromUnitFrame(unitFrame)
	unitFrame = AsElvUIUnitFrame(unitFrame)
	if not unitFrame then return end
	local rootPlate = unitFrame:GetParent()
	if not rootPlate then return end
	InstallHealthSizeSync(unitFrame)
	Layout.UpdateElvUIAuraAnchor(rootPlate, {
		unitFrame = unitFrame,
		source = "elvui-frame-scale-hook",
	})
end

function Layout.OnElvUIPlateVisualScaleChanged(rootPlate, unitFrame)
	if not Layout.IsActive() or not rootPlate then
		return
	end

	Layout.UpdateElvUIAuraAnchor(rootPlate, {
		unitFrame = unitFrame,
		source = "elvui-frame-scale-update",
	})
end

function Layout.GetSlotConfig(profile, slotName)
	profile = profile or Layout.GetActiveLayoutProfile()
	if not profile then return {} end

	local layout = profile.layout or {}
	local slotTemplate = layout[slotName] or {}
	local positions = profile.positions or {}

	-- Build fresh config: anchor/point settings from layout, offsets always from positions tab
	local slot = {}
	for key, value in pairs(slotTemplate) do
		if key ~= "offsetX" and key ~= "offsetY" then
			slot[key] = value
		end
	end

	if slotName == "center" then
		slot.offsetX = slotTemplate.offsetX or 0
		slot.offsetY = positions.CentrY or 0
		slot.noPlayerLift = slotTemplate.noPlayerLift ~= nil and slotTemplate.noPlayerLift or 30
	elseif slotName == "right" then
		local rightX = positions.RightX or 0
		local rightY = positions.RightY or 0
		local db = SarychUI and SarychUI.db and SarychUI.db.profile
			and SarychUI.db.profile.modules and SarychUI.db.profile.modules.plates_auras
		-- Apply the v8 legacy correction even during the tiny pre-migration paint.
		if rightX == 5 and rightY == -10 and (tonumber(db and db.profileVersion) or 0) < 8 then
			rightX, rightY = 10, 0
		end
		slot.offsetX = rightX
		slot.offsetY = rightY
	elseif slotName == "player" then
		slot.offsetX = slotTemplate.offsetX or 0
		slot.offsetY = positions.PlayerOffsetY or 0
	end

	return slot
end

local function GetCastBarRightIconContext(unitFrame)
	if not unitFrame then
		return
	end

	local castBar = unitFrame.CastBar
	local castIcon = castBar and castBar.Icon
	if not (castBar and castBar:IsShown() and castIcon and castIcon:IsShown()) then
		return
	end

	local NP = GetNPModule()
	local castDb = NP and NP.db and unitFrame.UnitType
		and NP.db.units[unitFrame.UnitType]
		and NP.db.units[unitFrame.UnitType].castbar

	if castDb and castDb.showIcon == false then
		return
	end

	if castDb and castDb.iconPosition == "LEFT" then
		return
	end

	return castBar, castIcon, castDb
end

function Layout.GetCastBarIconOffsetX(unitFrame)
	local castBar, castIcon, castDb = GetCastBarRightIconContext(unitFrame)
	if not castBar then
		return 0
	end

	local iconWidth = castIcon:GetWidth() or 0
	if iconWidth <= 0 and castDb and castDb.iconSize then
		iconWidth = castDb.iconSize * (unitFrame.currentScale or 1)
	end

	local iconOffsetX = (castDb and castDb.iconOffsetX) or 0
	return iconWidth + CASTBAR_ICON_GAP + iconOffsetX
end

function Layout.GetCastBarIconOffsetY(unitFrame)
	if not GetCastBarRightIconContext(unitFrame) then
		return 0
	end
	return CASTBAR_ICON_RIGHT_EXTRA_Y
end

function Layout.CalculateOffset(anchor, slot, namePlate, slotName, anchorKey)
	local x = slot.offsetX or 0
	local y = slot.offsetY or 0

	if slot.offsetMode == "proportional" and anchor then
		local width = anchor:GetWidth() or 0
		local height = anchor:GetHeight() or 0
		-- Player strip anchors to centerContainer (icon row), which does not track plate
		-- scale - use the health bar size so proportional factors follow the indicator.
		if slotName == "player" and namePlate then
			local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
			local health = unitFrame and unitFrame.Health
			if health then
				local hw = health:GetWidth() or 0
				local hh = health:GetHeight() or 0
				if hw > 0 then width = hw end
				if hh > 0 then height = hh end
			end
		end
		if width > 0 then
			x = x + width * (slot.widthFactor or 0)
		end
		if height > 0 then
			y = y + height * (slot.heightFactor or 0)
		end
	end

	-- Castbar clearance belongs to ordinary bars, never to an icon-only plate.
	if slotName == "right" and anchorKey ~= "name" and namePlate and not Layout.GetIconOnlyAnchor(namePlate) then
		local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
		x = x + Layout.GetCastBarIconOffsetX(unitFrame)
		y = y + Layout.GetCastBarIconOffsetY(unitFrame)
	end

	return x, y
end

function Layout.EnsureContainerParent(container, parent)
	if not container or not parent then return end
	if container:GetParent() ~= parent then
		container:SetParent(parent)
	end
end

function Layout.EnsureContainerLayer(container, namePlate)
	local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
	if not container or not unitFrame or not container.SetFrameLevel or not unitFrame.GetFrameLevel then return end
	container:SetFrameLevel((unitFrame:GetFrameLevel() or 0) + 10)
end

-- Keep the original anchor and point pair. The combo row can be centered
-- on a different region (health, name or icon), so only compare vertical edges.
function Layout.AboveComboY(container, namePlate, anchor, point, relativePoint, y)
    local combo = SarychUI.ComboPointRow
    if not combo or not combo.GetAuraAnchor then return y end
    local bar, gap = combo.GetAuraAnchor(namePlate)
    if not bar then return y end
    local scale = container:GetEffectiveScale()
    local delta
    if anchor == bar._auraAnchor and relativePoint:find("TOP",1,true) then
        delta = (bar._auraY + bar:GetHeight()) * bar:GetEffectiveScale()
    else
        local top, base = bar:GetTop(), anchor:GetTop()
        if not top or not base then return y end
        local factor = relativePoint:find("TOP",1,true) and 0 or relativePoint:find("BOTTOM",1,true) and 1 or .5
        local anchorScale = anchor.GetEffectiveScale and anchor:GetEffectiveScale() or anchor:GetParent():GetEffectiveScale()
        delta = top * bar:GetEffectiveScale() - (base - factor * anchor:GetHeight()) * anchorScale
    end
    local clearance = gap
    local player = namePlate.playerFrame
    if player and (namePlate._suiCooldownHeight or Layout.HasVisiblePlayerIcons(namePlate)) then
        local offsetY = _G.PlayerOffsetY or 0
        if Layout.IsActive() then
            local slot = Layout.GetSlotConfig(Layout.GetActiveLayoutProfile(), "player")
            local _, y = Layout.CalculateOffset(container, slot, namePlate, "player", "centerContainer")
            offsetY = y
        end
        -- Slightly tighter than the player-to-control gap, in the player's scale.
        local playerScale = player:GetEffectiveScale()
        clearance = (math.max(0, -offsetY) * .85 + player:GetHeight() - offsetY) * playerScale
    end
    local factor = point:find("BOTTOM",1,true) and 0 or point:find("TOP",1,true) and 1 or .5
    local minimum = (delta + clearance) / scale + factor * container:GetHeight()
    return math.max(y, minimum + (namePlate._suiCooldownLift or 0))
end

function Layout.ApplySlotAnchor(container, namePlate, slotName, slotOverride)
	if not container or not namePlate then return false end

    if slotName == "right" and Layout.AnchorRightToIcon(container, namePlate) then
        Layout.EnsureContainerParent(container, namePlate)
        Layout.EnsureContainerLayer(container, namePlate)
        return true
    end

	local profile = Layout.GetActiveLayoutProfile()
	local slot = slotOverride or Layout.GetSlotConfig(profile, slotName)
	local anchorKey = slot.anchorFrame or "health"
	if slotName == "right" and Layout.IsNameOnlyPlate(namePlate) then
		anchorKey = "name"
	end

	if slotName == "player" and slot.anchorFrame == "centerContainer" then
		local anchor = namePlate.centerContainer
		if not anchor then return false end
		-- Sibling of center under the real plate root. Still SetPoint-anchored to
		-- center's BOTTOM for position, with the same scale chain in both backends.
		Layout.EnsureContainerParent(container, namePlate)
		Layout.EnsureContainerLayer(container, namePlate)
		local x, y = Layout.CalculateOffset(anchor, slot, namePlate, slotName, anchorKey)
		container:ClearAllPoints()
		container:SetPoint(slot.point or "TOP", anchor, slot.relativePoint or "BOTTOM", x, y)
		return true
	end

	local parent, anchor = Layout.ResolveAnchorFrame(namePlate, anchorKey)
	if not anchor then return false end

	local width = anchor:GetWidth() or 0
	local height = anchor:GetHeight() or 0
	if width <= 0 or height <= 0 then
		return false
	end

	Layout.EnsureContainerParent(container, parent)
	Layout.EnsureContainerLayer(container, namePlate)
	local x, y = Layout.CalculateOffset(anchor, slot, namePlate, slotName, anchorKey)
	if slotName == "center" and Layout.AnchorCenterToIcon(container, namePlate, x, y) then
		return true
	end
	container:ClearAllPoints()
    local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
    if slotName ~= "right" and unitFrame and unitFrame._suiPetIconTexture
        and unitFrame.IconOnlyChanged and anchor == unitFrame.IconFrame then
        y = y + 12
    end
    if slotName == "center" then
        y = Layout.AboveComboY(container, namePlate, anchor, slot.point or "BOTTOM", slot.relativePoint or "TOP", y)
    end
	container:SetPoint(slot.point or "BOTTOM", anchor, slot.relativePoint or "TOP", x, y)
	return true
end

function Layout.UpdateRightIconsAnchor(namePlate)
	if not Layout.IsActive() or not namePlate or not namePlate.mobilityContainer then
		return
	end
	Layout.ApplySlotAnchor(namePlate.mobilityContainer, namePlate, "right")
end

function Layout.HasVisiblePlayerIcons(namePlate)
	-- Alt-right sits on the right block, so ElvUI must not lift CC/cast for it.
	if _G.sarPlatesAuras_IsPlayerAltRight and _G.sarPlatesAuras_IsPlayerAltRight() then
		return false
	end
	if _G.sarPlatesAuras_HasVisiblePlayerIcons then
		return _G.sarPlatesAuras_HasVisiblePlayerIcons(namePlate)
	end

	if not namePlate or not namePlate.playerFrame or not namePlate.playerFrame.auraIcons then
		return false
	end

	for _, auraFrame in ipairs(namePlate.playerFrame.auraIcons) do
		if auraFrame and auraFrame.icon and auraFrame.icon:IsShown() then
			return true
		end
	end

	return false
end

function Layout.ResolveLayoutOptions(namePlate, options)
	options = options or {}

	if options.hasVisiblePlayerIcons == nil then
		options.hasVisiblePlayerIcons = Layout.HasVisiblePlayerIcons(namePlate)
	end

	return options
end

function Layout.UpdateElvUIAuraAnchor(namePlate, options)
	if not Layout.IsActive() or not namePlate then return end

	options = Layout.ResolveLayoutOptions(namePlate, options)
	local profile = Layout.GetActiveLayoutProfile()
	if not profile then return end

	local unitFrame = Layout.GetElvUIUnitFrame(namePlate)
	-- Proportional anchors (including the player slot on centerContainer) need
	-- the final responsive dimensions in this same pass, before SetPoint. An
	-- early fallback paint still needs its size/scale before UnitFrame exists.
	Layout.UpdatePlateResponsiveScale(namePlate, options)
	if not unitFrame then return end
	InstallHealthSizeSync(unitFrame)
	InstallPlateLifecycleSync(namePlate, unitFrame)

	local centerSlot = Layout.GetSlotConfig(profile, "center")
	local occupied = namePlate._suiCooldownHeight or options.hasVisiblePlayerIcons
	local extraLift = occupied
        and SarychUI.Frameworks.AuraPlayerRowLift(_G.ICON_SIZE_PLAYER, _G.PLAYER_STANDARD_ICONS) or 0
    local adjustment = (occupied == false and -(centerSlot.noPlayerLift or 0) or extraLift) + (namePlate._suiCooldownLift or 0)
    if adjustment ~= 0 then
        local adjusted = {}
        for k, v in pairs(centerSlot) do adjusted[k] = v end
        adjusted.offsetY = (adjusted.offsetY or 0) + adjustment
        centerSlot = adjusted
    end

	if namePlate.centerContainer then
		if not Layout.ApplySlotAnchor(namePlate.centerContainer, namePlate, "center", centerSlot) then
			Layout.ScheduleRefresh(namePlate)
		end
	end

	if namePlate.mobilityContainer then
		if not Layout.ApplySlotAnchor(namePlate.mobilityContainer, namePlate, "right") then
			Layout.ScheduleRefresh(namePlate)
		end
	end

	-- Alt placement owns the player block: it hangs off the right container (anchored
	-- just above), so the center-relative slot anchor must not run.
	if namePlate.playerFrame then
		Layout.EnsureContainerParent(namePlate.playerFrame, namePlate)
		Layout.EnsureContainerLayer(namePlate.playerFrame, namePlate)
		local isAltRight = _G.sarPlatesAuras_IsPlayerAltRight
		if isAltRight and isAltRight() then
			if _G.sarPlatesAuras_AnchorPlayerFrame then
				_G.sarPlatesAuras_AnchorPlayerFrame(namePlate)
			end
		elseif namePlate.centerContainer then
			Layout.ApplySlotAnchor(namePlate.playerFrame, namePlate, "player")
		end
	end
end

function Layout.ScheduleRefresh(namePlate)
	if not namePlate or pendingRefresh[namePlate] then return end
	pendingRefresh[namePlate] = true

	local function refresh()
		pendingRefresh[namePlate] = nil
		if not Layout.IsActive() then return end
		if _G.sarPlatesAuras_UpdatePlateLayout then
			_G.sarPlatesAuras_UpdatePlateLayout(namePlate)
		else
			Layout.UpdateElvUIAuraAnchor(namePlate)
		end
	end

	local delay = 0
	if SarychUI and SarychUI.Compatibility then
		delay = SarychUI.Compatibility:GetInterval("platesAuraRefreshDelay", 0, 0.10)
	end

	if delay > 0 and SuiTimer and SuiTimer.After then
		SuiTimer.After(delay, refresh)
	elseif SuiTimer and SuiTimer.After then
		SuiTimer.After(0, refresh)
	else
		refresh()
	end
end

local function IsElvUIUnitFrame(frame)
	return frame and type(frame.GetParent) == "function" and frame.Health
end

local function IsBlizzardNameplate(frame)
	return frame and type(frame.GetParent) == "function" and frame.UnitFrame
end

local function NormalizeNameplateRoot(...)
	for i = 1, select("#", ...) do
		local arg = select(i, ...)
		if IsBlizzardNameplate(arg) then
			return arg
		end
		if IsElvUIUnitFrame(arg) then
			local rootPlate = arg:GetParent()
			if rootPlate then
				return rootPlate
			end
		end
	end
	return nil
end

local function RefreshFromUnitFrame(...)
	local rootPlate = NormalizeNameplateRoot(...)
	if rootPlate then
		Layout.ScheduleRefresh(rootPlate)
	end
end

local function RefreshRightIconsFromUnitFrame(...)
	local rootPlate = NormalizeNameplateRoot(...)
	if rootPlate then
		Layout.UpdateRightIconsAnchor(rootPlate)
	end
end

local function RefreshAllAuraPlates()
	if not Layout.IsActive() then return end
	if _G.sarPlatesAuras_GetAllNamePlates then
		local plates = _G.sarPlatesAuras_GetAllNamePlates()
		for _, namePlate in ipairs(plates) do
			if namePlate and (namePlate.centerContainer or namePlate.mobilityContainer) then
				Layout.ScheduleRefresh(namePlate)
			end
		end
	end
end

function Layout.InstallHooks()
	if hooksInstalled then return true end

	local engine = _G.SarychUI_ElvUI_NamePlates and _G.SarychUI_ElvUI_NamePlates[1]
	if not engine or not engine.GetModule then return false end

	local NP = engine:GetModule("NamePlates", true)
	if not NP then return false end

	npModule = NP

	hooksecurefunc(NP, "SetSize", function(...)
		if not Layout.IsActive() then return end
		local rootPlate = NormalizeNameplateRoot(...)
		if rootPlate then
			Layout.ScheduleRefresh(rootPlate)
		end
	end)

	hooksecurefunc(NP, "Configure_HealthBarScale", function(_, unitFrame)
		if not Layout.IsActive() then return end
		SyncAuraLayoutFromUnitFrame(unitFrame)
	end)

	hooksecurefunc(NP, "SetFrameScale", function(_, unitFrame)
		if not Layout.IsActive() then return end
		SyncAuraLayoutFromUnitFrame(unitFrame)
	end)

	hooksecurefunc(NP, "UpdateElement_All", function(...)
		if not Layout.IsActive() then return end
		-- Layout/position only. Aura paint is PlateBuffs bridge (LibNameplates FoundGUID).
		RefreshFromUnitFrame(...)
	end)

	-- Health visibility changes when a friendly name-only plate becomes the target
	-- (and back again). Re-evaluate the right anchor on that exact transition.
	hooksecurefunc(NP, "Update_HealthBar", function(...)
		if not Layout.IsActive() then return end
		RefreshFromUnitFrame(...)
	end)

	hooksecurefunc(NP, "StyleFilterUpdate", function(...)
		if not Layout.IsActive() then return end
		RefreshFromUnitFrame(...)
	end)

	hooksecurefunc(NP, "ConfigureAll", function()
		if not Layout.IsActive() then return end
		local delay = 0
		if SarychUI and SarychUI.Compatibility then
			delay = SarychUI.Compatibility:GetInterval("platesAuraConfigureDelay", 0, 0.15)
		end
		if SuiTimer and SuiTimer.After then
			SuiTimer.After(delay, RefreshAllAuraPlates)
		else
			RefreshAllAuraPlates()
		end
	end)

	hooksecurefunc(NP, "Configure_HealthBar", function(...)
		if not Layout.IsActive() then return end
		RefreshFromUnitFrame(...)
	end)

	hooksecurefunc(NP, "Configure_CastBar", function(...)
		if not Layout.IsActive() then return end
		RefreshRightIconsFromUnitFrame(...)
	end)

	hooksecurefunc(NP, "StartCastBarFromDefault", function(_, unitFrame)
		if not Layout.IsActive() then return end
		RefreshRightIconsFromUnitFrame(unitFrame)
	end)

	hooksecurefunc(NP, "StopCastBarFromDefault", function(_, unitFrame)
		if not Layout.IsActive() then return end
		RefreshRightIconsFromUnitFrame(unitFrame)
	end)

	hooksecurefunc(NP, "Update_CastBar", function(_, frame)
		if not Layout.IsActive() then return end
		RefreshRightIconsFromUnitFrame(frame)
	end)

	hooksecurefunc(NP, "Configure_CastBarScale", function(_, unitFrame)
		if not Layout.IsActive() then return end
		RefreshRightIconsFromUnitFrame(unitFrame)
	end)

	hooksInstalled = true
	return true
end

function Layout.TryInstallHooks()
	if hooksInstalled then return true end
	if Layout.InstallHooks() then return true end

	local frame = CreateFrame("Frame")
	frame:RegisterEvent("PLAYER_LOGIN")
	frame:SetScript("OnEvent", function(self, event)
		if Layout.InstallHooks() then
			self:UnregisterAllEvents()
		end
	end)
	return false
end

Layout.TryInstallHooks()

return Layout
