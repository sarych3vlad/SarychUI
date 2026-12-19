-- SarychUI nameplate scale for classic WoW plates (VirtualPlates-style).

local moduleName = "health_indicators"
local module = SarychUI:GetModule(moduleName)
if not module then return end

local SCALE_MIN = 0.5
local SCALE_MAX = 3
local SCALE_DEFAULT = 1
local FLASH = [[Interface\TargetingFrame\UI-TargetingFrame-Flash]]
local BORDER = [[Interface\Tooltips\Nameplate-Border]]
local PLATE_MEDIA = [[Interface\AddOns\SarychUI\media\components\modules\nameplates\]]
local LONG_GLOW = PLATE_MEDIA .. "Nameplate-Glow-long"
local SHORT_FLASH = PLATE_MEDIA .. "UI-TargetingFrame-Flash-nolvl"
local LONG_FLASH = PLATE_MEDIA .. "UI-TargetingFrame-Flash-long"
local levelBorder, extraFraction = BORDER, 0
local appearanceBackend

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

-- Capture native dimensions before reparenting or scaling. The 12340 bar
-- uses BOTTOMLEFT. Center/right anchors need compensation to keep left fixed.
local function CaptureHealth(visual, health)
    if not health or not health.SetWidth or health:GetNumPoints() ~= 1 then return end
    local point, _, _, x = health:GetPoint(1)
    local width = health:GetWidth()
    if not point or not width or width <= 0 then return end
    visual.levelHealth = {
        bar=health, width=width, x=x or 0,
        factor=point:find("LEFT",1,true) and 0 or point:find("RIGHT",1,true) and 1 or .5,
    }
end

local function ApplyHealthWidth(visual, extra)
    local state = visual.levelHealth
    if not state or (extra == 0 and not state.adjusted) then return end
    local bar = state.bar
    local width = state.width + extra
    if math.abs(bar:GetWidth()-width) > .001 then bar:SetWidth(width) end
    if state.factor ~= 0 then
        local point, relative, relativePoint, x, y = bar:GetPoint(1)
        local offset = state.x + extra * state.factor
        if point and math.abs((x or 0)-offset) > .001 then
            bar:SetPoint(point, relative, relativePoint, offset, y)
        end
    end
    state.adjusted = extra ~= 0
end

-- Only swap the artwork. Blizzard owns geometry, UVs and visibility.
local function BindEffect(slot, command, reset, wanted)
    if not slot then return end
    local region = slot.region
    if command then
        local current = region:GetTexture()
        if not slot.reset then
            slot.original = IsTexturePath(current, wanted) and slot.fallback or current or slot.fallback
        end
        if slot.command ~= command or not IsTexturePath(current, wanted) then
            region:SetTexture(command)
        end
        slot.command, slot.reset, slot.applied = command, reset, wanted
    elseif slot.reset then
        if IsTexturePath(region:GetTexture(), slot.applied) then
            region:SetTexture(slot.reset)
            if not IsTexturePath(slot.original, slot.fallback) then region:SetTexture(slot.original) end
        end
        slot.command, slot.reset, slot.original, slot.applied = nil, nil, nil, nil
    end
end

-- GetTexCoord returns four corners in 3.3.5. Keep non-degenerate native
-- crops, including mirrored ones. Never cache an empty crop during setup.
local function EmptyCrop(a, b, c, d, e, f, g, h)
    if not e then return a == b or c == d end
    return (a == c and a == e and a == g) or (b == d and b == f and b == h)
end

local function ApplyHealthBorder(visual, border)
    local state = visual.levelBorderState
    if not state then
        local coords = {border:GetTexCoord()}
        if EmptyCrop(unpack(coords)) then coords = {0, 1, 0, 1} end
        state = {coords = coords}
        visual.levelBorderState = state
    end
    -- Only this health region receives a DLL binding. A cast border can use
    -- the exact same Blizzard file. Remember the release command across mode changes.
    local command = extraFraction > 0 and appearanceBackend.plateLong or appearanceBackend.plateShort
    local changed = state.command ~= command or not IsTexturePath(border:GetTexture(), levelBorder)
    if changed then
        state.command, state.reset = command, appearanceBackend.plateReset
        border:SetTexture(command)
        if not IsTexturePath(border:GetTexture(), levelBorder) then
            -- Do not spin on a rejected file. Retry on the next show or
            -- settings change. Keep geometry consistent with the stock rim.
            visual.borderRejected = true
            return
        end
    end
    if changed then border:SetTexCoord(unpack(state.coords)) end
end

local function CheckBorderVisibility(visual)
    local state, border = visual.levelBorderState, visual.levelBorder
    if not state then return end
    if EmptyCrop(border:GetTexCoord()) then border:SetTexCoord(unpack(state.coords)) end

    -- The file can survive reuse while the region remains hidden. Repair
    -- only the health rim alongside its bar. Leave pet masks, host fades,
    -- cast artwork and the style's vertex colour/opacity under their owners.
    if border:IsShown() and border:GetAlpha() > 0 then return end
    local bar = visual.healthBar
    if PlatesVisible[visual._suiClassicRoot] ~= visual or border:GetParent() ~= visual
        or not bar or bar:GetParent() ~= visual or not bar:IsShown()
        or bar:GetAlpha() == 0 or visual:GetAlpha() == 0 then return end
    if not border:IsShown() then border:Show() end
    if border:GetAlpha() == 0 then border:SetAlpha(1) end
end

local function ApplyLevelBackground(visual)
    local border = visual and visual.levelBorder
    if not border then return end
    local hide = classicStarted and levelBackgroundHidden and GetMode() == "classic"
    if hide and not visual.borderRejected then ApplyHealthBorder(visual, border) end
    hide = hide and not visual.borderRejected
    if not hide and visual.levelBorderState then
        border:SetTexture(visual.levelBorderState.reset)
        if not IsTexturePath(border:GetTexture(), BORDER) then border:SetTexture(BORDER) end
        border:SetTexCoord(unpack(visual.levelBorderState.coords))
        visual.levelBorderState = nil
    end
    local extra = hide and visual.BaseWidth * extraFraction or 0
    ApplyHealthWidth(visual, extra)
    local api = hide and appearanceBackend
    BindEffect(visual.levelGlow, extra > 0 and api.glowLong, api and api.glowReset, LONG_GLOW)
    BindEffect(visual.levelFlash, api and (extra > 0 and api.flashLong or api.flashShort),
        api and api.flashReset, extra > 0 and LONG_FLASH or SHORT_FLASH)
end

local function StyleHealthBorder(visual)
    local style = SarychUI_InterfaceStyle
    if style and style.SetClassicBorder then
        style:SetClassicBorder(visual.levelBorder, classicStarted and GetMode() == "classic", "nameplate")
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
    CheckBorderVisibility(visual)
    local db = appearanceBackend and GetMode() == "classic" and GetDB()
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
	visual.borderRejected = nil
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

-- The client may finish setting visibility and UVs just after Show.
-- Check only that batch once, without touching any texture paths.
local pendingShow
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
    if visual.levelBorderState then
        pendingShow = pendingShow or {}
        pendingShow[plate] = visual
    end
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
    if pendingShow then pendingShow[plate] = nil end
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
        -- Native roles from LibNameplates: 2 is healthBorder, 3 is castBorder.
        if (index == 1 or index == 6) and region.GetTexture and region.GetObjectType
            and region:GetObjectType() == "Texture" then
            if index == 1 then
                visual.levelFlash = { region = region, fallback = FLASH }
            else
                visual.levelGlow = { region = region, fallback = [[Interface\Tooltips\Nameplate-Glow]] }
            end
        end
		if index == 2 and region.GetTexture and region.GetObjectType
            and region:GetObjectType() == "Texture" then
			visual.levelBorder = region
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

	visual.healthBar = art:GetChildren()
	CaptureHealth(visual, visual.healthBar)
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
    if pendingShow then
        local batch = pendingShow
        pendingShow = nil
        for _, visual in pairs(batch) do CheckBorderVisibility(visual) end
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
    pendingShow = nil
    appearanceBackend = nil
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
    levelBorder, extraFraction, appearanceBackend = SarychUI.ClassicNameplateArt:LevelBorder(GetMode(), db)
    levelBackgroundHidden = levelBorder ~= BORDER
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

SarychUI.NameplateProvider:Subscribe("classic_nameplate_appearance", function()
    if classicStarted and GetMode() == "classic" then module:ApplyNameplateScale() end
end)

function module:InitializeNameplateScale()
    self:ApplyNameplateScale()
end
