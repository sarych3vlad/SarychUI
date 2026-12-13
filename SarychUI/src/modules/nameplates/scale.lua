-- SarychUI nameplate scale for classic WoW plates (VirtualPlates-style).

local moduleName = "health_indicators"
local module = SarychUI:GetModule(moduleName)
if not module then return end

local SCALE_MIN = 0.5
local SCALE_MAX = 3
local SCALE_DEFAULT = 1
local FLASH = [[Interface\TargetingFrame\UI-TargetingFrame-Flash]]
local BORDER = [[Interface\Tooltips\Nameplate-Border]]
local BORDER_NO_LEVEL = [[Interface\AddOns\SarychUI\media\components\modules\nameplates\Nameplate-Border-nolvl]]

local WorldFrameGetChildren = WorldFrame.GetChildren
local InCombat = false
local classicStarted = false
local restorePending = false
local driver = CreateFrame("Frame")
driver:Hide()
local events = CreateFrame("Frame")

local Plates = {}
local PlatesVisible = {}
local levelBackgroundHidden = false

local function IsTexturePath(texture, path)
    if texture == path then return true end
    if type(texture) ~= "string" then return false end
    return texture:lower():gsub("/", "\\"):gsub("%.blp$", "")
        == path:lower():gsub("%.blp$", "")
end

local function GetDB()
	if SarychUI.GetModuleProfile then
		return SarychUI:GetModuleProfile(moduleName)
	end
	local profile = SarychUI.db and SarychUI.db.profile
	return profile and profile.modules and profile.modules[moduleName]
end

local function GetMode()
	if SarychUI.GetNameplateMode then
		return SarychUI:GetNameplateMode()
	end
	return "classic"
end

function module:GetNameplateScale()
	local db = GetDB()
	if GetMode() == "legion" and db and db.enabled ~= false then
        return self:GetLegionConfig().scale
    end
	local scale = db and db.enabled ~= false and db.classicScaleEnabled ~= false
		and (tonumber(db.scale) or .85) or SCALE_DEFAULT
	if scale < SCALE_MIN then
		scale = SCALE_MIN
	elseif scale > SCALE_MAX then
		scale = SCALE_MAX
	end
	return scale
end

function module:GetClassicPlateVisual(plate)
	return plate and plate._suiClassicVisual
end

local function AttachAutolosText(plate, visual)
	local fs = plate and plate.fontStringRange
	if not fs or not visual or not fs.SetParent then
		return
	end
	-- Distance chooses the visible icon or the normal visual wrapper. Do not
	-- pull its label back into the hidden wrapper on every scale/show refresh.
	if _G.Autolos and _G.Autolos.RefreshNameplate then
		_G.Autolos.RefreshNameplate(plate, {layoutOnly=true})
		return
	end
	if fs.GetParent and fs:GetParent() == visual then
		return
	end
	fs:SetParent(visual)
end

-- The native Flash spans HP and level. Mirror its left margin around HP
-- while both regions still have their original anchors and scale.
local function CaptureLevelFlash(plate, visual, health, flash)
    if not health or not flash or not flash.GetTexture or not flash.SetWidth
        or not IsTexturePath(flash:GetTexture(), FLASH) or flash:GetNumPoints() ~= 1 then return end
    local point, _, _, x = flash:GetPoint(1)
    if point ~= "TOP" and point ~= "CENTER" then return end
    local art = SarychUI.ClassicNameplateArt
    local flashX = art:HorizontalOffset(flash, plate)
    local healthX = art:HorizontalOffset(health, plate)
    local scale = SarychUI.Frameworks.RegionEffectiveScale(flash)
    if not flashX or not healthX or not scale or scale <= 0 then return end
    local shift = (flashX - healthX) / scale
    local width = flash:GetWidth()
    local healthWidth = health:GetWidth()
    local margin = width - 2 * shift - healthWidth
    if shift > 0 and margin >= 0 then
        -- Fit each edge independently to the no-level artwork.
        local leftInset = math.min(healthWidth * .02, margin * .5)
        local rightInset = math.min(healthWidth * .03, margin * .5)
        visual.levelFlash = {
            texture=flash, width=width, x=x or 0,
            fittedWidth=width - 2 * shift - leftInset - rightInset,
            shift=shift + (rightInset - leftInset) * .5,
        }
    end
end

local function ApplyLevelFlash(visual, hide)
    local state = visual.levelFlash
    if not state or (not hide and not state.adjusted) then return end
    local flash = state.texture
    local point, relative, relativePoint, x, y = flash:GetPoint(1)
    local shift = hide and state.shift or 0
    local width = hide and state.fittedWidth or state.width
    if math.abs(flash:GetWidth() - width) > .001 then flash:SetWidth(width) end
    if math.abs((x or 0) - (state.x - shift)) > .001 then
        flash:SetPoint(point, relative, relativePoint, state.x - shift, y)
    end
    state.adjusted = hide
end

local function ApplyLevelBackground(visual)
    local border = visual and visual.levelBorder
    if not border or visual.applyingLevelBorder then return end
    visual.applyingLevelBorder = true
    local hide = classicStarted and levelBackgroundHidden and GetMode() ~= "elvui"
    ApplyLevelFlash(visual, hide)
    if hide then
        visual.levelBorderState = visual.levelBorderState or {coords = {border:GetTexCoord()}}
        if not IsTexturePath(border:GetTexture(), BORDER_NO_LEVEL) then
            -- Same approach as unit_frames:SetBorderTexture: update the actual
            -- health-border texture and preserve its native UV coordinates.
            border:SetTexture(BORDER_NO_LEVEL)
            border:SetTexCoord(unpack(visual.levelBorderState.coords))
        end
    elseif visual.levelBorderState then
        border:SetTexture(BORDER)
        border:SetTexCoord(unpack(visual.levelBorderState.coords))
        visual.levelBorderState = nil
    end
    visual.applyingLevelBorder = nil
end

local function StyleHealthBorder(visual)
    local style = SarychUI_InterfaceStyle
    if style and style.SetClassicBorder then
        style:SetClassicBorder(visual.levelBorder, classicStarted and GetMode() == "classic")
    end
end

-- Keep IsShown and GetText intact for LibNameplates. An alpha-zero parent
-- also survives native Show/SetAlpha writes when the client reuses a plate.
local function DetailParent(visual, region, hidden)
    if not region then return end
    local parent = region:GetParent()
    if parent ~= visual and parent ~= visual.detailMask then return end
    if hidden and not visual.detailMask then
        local mask = CreateFrame("Frame", nil, visual)
        mask._suiClassicRoot = visual._suiClassicRoot
        mask:SetAllPoints(visual)
        mask:SetAlpha(0)
        visual.detailMask = mask
    end
    local target = hidden and visual.detailMask or visual
    if parent ~= target then region:SetParent(target) end
end

function module:ApplyClassicDetails(plate)
    local visual = Plates[plate]
    if not visual or not classicStarted then return end
    local db = GetMode() == "classic" and GetDB()
    local hideLevel = db and db.classicHideLevel
    local hideElite = db and db.classicHideElite
    if not hideLevel and not hideElite and not visual.detailMask then return end
    local regions = plate._suiClassicArt.regions
    -- Stable native order: level, skull, raid marker (untouched), elite.
    DetailParent(visual, regions[8], hideLevel)
    DetailParent(visual, regions[9], hideLevel)
    DetailParent(visual, regions[11], hideElite)
end

local function ApplyClassicPlateScale(plate)
	local scale = module:GetNameplateScale()
	local visual = plate and Plates[plate]
	if not visual then
		return
	end
	visual:SetScale(scale)
	-- Auras may predate this wrapper. Reuse the same parent resolver as pet
	-- icon transitions; their own scale stays relative to the plate's scale.
	if _G.sarPlatesAuras_RefreshContainerParent then
		_G.sarPlatesAuras_RefreshContainerParent(plate)
	end
	ApplyLevelBackground(visual)
	StyleHealthBorder(visual)
	module:ApplyClassicDetails(plate)
	if module.UpdateLegionPlate then module:UpdateLegionPlate(plate, visual) end
	AttachAutolosText(plate, visual)
	if not InCombat then
		plate:SetSize(visual.BaseWidth * scale, visual.BaseHeight * scale)
	end
end

local function ApplyClassicScaleAll()
	for plate in pairs(Plates) do
		ApplyClassicPlateScale(plate)
	end
end

local function ResetPoint(plate, region, point, relFrame, ...)
	if relFrame == plate then
		region:SetPoint(point, Plates[plate], ...)
	end
end

local function PlateOnShow(plate)
	if not classicStarted then return end
	local visual = Plates[plate]
	if not visual then
		return
	end
	PlatesVisible[plate] = visual
	if module.PreparePetNameplate then module:PreparePetNameplate(plate) end
	visual:Show()
	AttachAutolosText(plate, visual)
	ApplyClassicPlateScale(plate)
	for index = 1, #visual.regions do
		local region = visual.regions[index]
		if region and region.GetNumPoints then
			for point = 1, region:GetNumPoints() do
				ResetPoint(plate, region, region:GetPoint(point))
			end
		end
	end
end

local function PlateOnHide(plate)
	PlatesVisible[plate] = nil
    if module.HideLegionPlate then module:HideLegionPlate(plate) end
	local visual = Plates[plate]
	if visual then
		visual:Hide()
	end
end

local function ShouldKeepOnPlate(child, visual)
	if not child or child == visual then
		return true
	end
	if child._suiPlateAura then
		return true
	end
	return false
end

local function ReparentChildren(plate, ...)
	local visual = Plates[plate]
	for index = 1, select("#", ...) do
		local child = select(index, ...)
		if not ShouldKeepOnPlate(child, visual) then
			visual.originalLevels[child] = child:GetFrameLevel()
			local levelOffset = child:GetFrameLevel() - plate:GetFrameLevel()
			child:SetParent(visual)
			child:SetFrameLevel(visual:GetFrameLevel() + levelOffset)
			visual.regions[#visual.regions + 1] = child
			if index == 2 then visual.castBar = child; visual.castParts[child] = true end
		end
	end
end

local function ReparentRegions(plate, ...)
	local visual = Plates[plate]
	for index = 1, select("#", ...) do
		local region = select(index, ...)
		-- Select by role, not file path: the cast border can use the same texture.
        -- Region 2 is healthBorder; region 3 is castBorder (FrameXML/LibNameplates).
		if index == 2 and region.GetTexture and region.GetObjectType
            and region:GetObjectType() == "Texture" then
			visual.levelBorder = region
			if hooksecurefunc then
                hooksecurefunc(region, "SetTexture", function()
                    if classicStarted and levelBackgroundHidden and GetMode() ~= "elvui" then
                        ApplyLevelBackground(visual)
                    end
                end)
			end
		end
		region:SetParent(visual)
		visual.regions[#visual.regions + 1] = region
		if index >= 3 and index <= 5 then visual.castParts[region] = true end
	end
end

local function PlateAdd(plate)
	if Plates[plate] or plate.UnitFrame then
		return
	end

	local art = SarychUI.ClassicNameplateArt:Capture(plate)
	local visual = CreateFrame("Frame", nil, plate)
	visual._suiClassicRoot = plate
	Plates[plate] = visual
	visual.originalLevels = {}
	visual.regions = {}
	visual.castParts = {}
	plate._suiClassicVisual = visual
	visual:Hide()
	visual:SetPoint("TOP")
	visual.BaseWidth, visual.BaseHeight = plate:GetWidth(), plate:GetHeight()
	if not visual.BaseWidth or visual.BaseWidth == 0 then
		visual.BaseWidth = 128
	end
	if not visual.BaseHeight or visual.BaseHeight == 0 then
		visual.BaseHeight = 32
	end
	visual:SetSize(visual.BaseWidth, visual.BaseHeight)

	CaptureLevelFlash(plate, visual, art:GetChildren(), art:GetRegions())
	ReparentChildren(plate, art:GetChildren())
	ReparentRegions(plate, art:GetRegions())
	visual:EnableDrawLayer("HIGHLIGHT")
	if module.PrepareFriendlyNameplate then module:PrepareFriendlyNameplate(plate) end
	if module.PrepareTotemNameplate then module:PrepareTotemNameplate(plate) end
	if module.PreparePetNameplate then module:PreparePetNameplate(plate) end

	if plate:GetScript("OnShow") then
		plate:HookScript("OnShow", PlateOnShow)
	else
		plate:SetScript("OnShow", PlateOnShow)
	end
	if plate:GetScript("OnHide") then
		plate:HookScript("OnHide", PlateOnHide)
	else
		plate:SetScript("OnHide", PlateOnHide)
	end
	if plate:IsVisible() then
		PlateOnShow(plate)
	end
end

-- Native init has finished, but Show has not run yet. Reuse the same setup.
function module:PrepareNativeNameplate(plate)
    if classicStarted and GetMode() ~= "elvui" then PlateAdd(plate) end
end

local function PlatesScan(...)
	for index = 1, select("#", ...) do
		local frame = select(index, ...)
		if not Plates[frame] and not frame.UnitFrame then
			local region, border = frame:GetRegions()
			if region and region.GetObjectType and region:GetObjectType() == "Texture" and region.GetTexture
                and (IsTexturePath(region:GetTexture(), FLASH)
                    or (border and border.GetTexture and IsTexturePath(border:GetTexture(), BORDER))) then
				PlateAdd(frame)
			end
		end
	end
end

local childCount = 0
local function WorldFrameOnUpdate()
	local self = WorldFrame
	if GetMode() == "elvui" then
		return
	end
	local newChildCount = self:GetNumChildren()
	if childCount ~= newChildCount then
		childCount = newChildCount
		PlatesScan(WorldFrameGetChildren(self))
	end
    if GetMode() == "legion" and module.UpdateLegionPlate then
        for plate, visual in pairs(PlatesVisible) do module:UpdateLegionPlate(plate, visual) end
    end
    -- C++ updates bypass Lua hooks. Keep the selected texture on visible plates.
    if levelBackgroundHidden then
        for _, visual in pairs(PlatesVisible) do ApplyLevelBackground(visual) end
    end
end

local function StartClassicScale()
	if classicStarted then
		return
	end
	classicStarted = true
    restorePending = true
	driver:SetScript("OnUpdate", WorldFrameOnUpdate)
    driver:Show()
    for plate, visual in pairs(Plates) do
        plate._suiClassicVisual = visual
        for _, region in ipairs(visual.regions) do
            region:SetParent(visual)
            if visual.originalLevels[region] then
                region:SetFrameLevel(visual:GetFrameLevel() + visual.originalLevels[region] - plate:GetFrameLevel())
            end
        end
        if plate:IsVisible() then PlateOnShow(plate) end
    end
	PlatesScan(WorldFrameGetChildren(WorldFrame))
	childCount = WorldFrame:GetNumChildren()
end

local function RestoreClassicPlates()
    if not restorePending then return end
    restorePending = false
    for plate, visual in pairs(Plates) do
        ApplyLevelBackground(visual)
        StyleHealthBorder(visual)
        for _, region in ipairs(visual.regions) do
            region:SetParent(plate)
            if visual.originalLevels[region] then region:SetFrameLevel(visual.originalLevels[region]) end
            for i = 1, region:GetNumPoints() do
                local point, relative, relativePoint, x, y = region:GetPoint(i)
                if relative == visual then region:SetPoint(point, plate, relativePoint, x, y) end
            end
        end
        plate:SetSize(visual.BaseWidth, visual.BaseHeight)
        plate._suiClassicVisual = nil
        -- Move aura containers off the wrapper before hiding it. Their local
        -- scale and icon sizes remain owned by the aura settings.
        if _G.sarPlatesAuras_RefreshContainerParent then
            _G.sarPlatesAuras_RefreshContainerParent(plate)
        end
        visual:SetScale(1)
        visual:Hide()
        PlatesVisible[plate] = nil
    end
end

function module:StopNameplateScale()
    classicStarted = false
    levelBackgroundHidden = false
    driver:SetScript("OnUpdate", nil)
    driver:Hide()
    events:UnregisterAllEvents()
    if restorePending and InCombatLockdown() and next(Plates) then
        -- Only restoration waits for combat; scanning stops immediately.
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        RestoreClassicPlates()
    end
end

function module:ApplyNameplateScale()
    local db = GetDB()
    if not db or db.enabled == false or GetMode() == "elvui" then
        self:StopNameplateScale()
        return
    end
    levelBackgroundHidden = GetMode() == "classic" and db.classicLevelBackground == "hide"
    InCombat = InCombatLockdown()
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    if InCombat and not classicStarted then return end
    StartClassicScale()
    ApplyClassicScaleAll()
    if SarychUI.NameplateDistancePreview and SarychUI.NameplateDistancePreview.RefreshAll then
        SarychUI.NameplateDistancePreview:RefreshAll()
    end
end

events:SetScript("OnEvent", function(_, event)
    InCombat = event == "PLAYER_REGEN_DISABLED"
    if not InCombat then module:ApplyNameplateScale() end
end)

function module:InitializeNameplateScale()
    self:ApplyNameplateScale()
end
