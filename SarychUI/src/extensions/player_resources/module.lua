-- SarychUI Player Resources
-- Compact player plate, DK runes, shaman totems, warrior shield icon.
-- Adapted from FrostAtomUI (Player resources tab).

local moduleName = "player_resources"
local module = {}
SarychUI:RegisterExtension(moduleName, module)

local _, PLAYER_CLASS = UnitClass("player")
module.PLAYER_CLASS = PLAYER_CLASS

-- Shared Blizzard fill follows both file overrides and native interface styling.
local BAR_TEX = [[Interface\TargetingFrame\UI-TargetingFrame-BarFill]]
local LEGION_BAR_TEX = [[Interface\AddOns\SarychUI\media\components\extensions\interface_style\bars\legion\UI-TargetingFrame-BarFill.tga]]
local BLANK = [[Interface\Buttons\WHITE8X8]]

function module:DB()
	return SarychUI.GetModuleProfile and SarychUI:GetModuleProfile(moduleName)
		or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])
end

function module:Sub(key)
	local db = self:DB()
	return db and db[key]
end

function module:Flag(sub, key, default)
	local t = self:Sub(sub)
	if not t or t[key] == nil then
		return default == true or default == 1
	end
	return t[key] == 1 or t[key] == true
end

function module:Num(sub, key, default)
	local t = self:Sub(sub)
	local v = t and t[key]
	if v == nil then
		return default
	end
	return tonumber(v) or default
end

function module:Color(sub, key, default)
	local t = self:Sub(sub)
	local c = t and t[key]
	if type(c) == "table" then
		return c[1] or 1, c[2] or 1, c[3] or 1, c[4]
	end
	if default then
		return default[1], default[2], default[3], default[4]
	end
	return 1, 1, 1
end

function module:ApplyPoint(frame, sub)
	local t = self:Sub(sub)
	if not frame or not t then
		return
	end
	if self.AnchorResourceCompanion and self:AnchorResourceCompanion(frame, sub) then return end
	frame:ClearAllPoints()
	frame:SetPoint(t.point or "CENTER", UIParent, t.relativePoint or "CENTER", t.x or 0, t.y or 0)
end

function module:RegisterDrag(frameId, frame, sub, label)
	self._resourceFrames = self._resourceFrames or {}
	if frame then self._resourceFrames[frame] = {id=frameId, sub=sub} end
	if not SarychUI.DragMode or not frame then
		return
	end
	if SarychUI.DragMode.GetFrameData and SarychUI.DragMode:GetFrameData(frameId) then
		return
	end
	SarychUI.DragMode:RegisterFrame(frameId, frame, {
		dragText = label,
		interceptSetPoint = true,
		getPoint = function()
			local t = module:Sub(sub) or {}
			return { t.point or "CENTER", UIParent, t.relativePoint or "CENTER", t.x or 0, t.y or 0 }
		end,
		onPositionChanged = function(point, relativePoint, xOfs, yOfs)
			local panel = SarychUI and (SarychUI.PositionDragPanel or SarychUI.CombatTextDragPanel)
			if panel and panel.IsOpen and panel:IsOpen() and panel.OnDragPosition then
				if panel:OnDragPosition(frameId, xOfs, yOfs, point, relativePoint) then
					return
				end
			end
			local t = module:Sub(sub)
			if not t then
				return
			end
			t.point = point
			t.relativePoint = relativePoint
			t.x = xOfs
			t.y = yOfs
			module:ApplyPoint(frame, sub)
		end,
	})
end

function module:UpdateDrag(frameId, sub)
	if self.NativeResourcesEnabled and self:NativeResourcesEnabled() then self:StopDrag(frameId); return end
	if not SarychUI.DragMode then
		return
	end
	local t = self:Sub(sub)
	if not t then
		return
	end
	-- Панель игрока всегда активна вместе с модулем; остальные — по своему enabled.
	local featureOn = (sub == "plate") or (t.enabled == 1)
	-- The player plate is always editable; companions use their position switch.
	local posOn = featureOn and (sub == "plate" or t.positioningEnabled == 1)
	local showDrag = posOn and t.showDragFrame == 1
	local showGrid = posOn and t.showGrid == 1
	SarychUI.DragMode:EnableEditMode(frameId, posOn or showDrag, showDrag, showGrid)
	if posOn or showDrag then
		SarychUI.DragMode:SetFramePosition(
			frameId,
			t.point or "CENTER",
			t.relativePoint or "CENTER",
			t.x or 0,
			t.y or 0
		)
	end
	SarychUI.DragMode:ShowGrid(showGrid and (posOn or showDrag))
end

function module:StopDrag(frameId)
	if SarychUI.DragMode then
		SarychUI.DragMode:EnableEditMode(frameId, false, false, false)
	end
end

-- NamePlateFullBorderTemplate / NamePlateSecondaryBarBorderTemplate from
-- Legion 24920. The midpoint keeps the original .8 / 3 per outline.
local function MakeBarBorder(bar, secondary)
	local textures = {}
	bar.borderTextures = textures
	bar._suiBorderIntensity = nil
	for _, thickness in ipairs({ 2, 1.5, 1 }) do
		local top = secondary and (2 - thickness) or thickness
		local function Edge()
			local texture = bar:CreateTexture(nil, "BACKGROUND", nil, -8)
			texture:SetTexture(BLANK)
			textures[#textures + 1] = texture
			return texture
		end
		local left, right, bottom = Edge(), Edge(), Edge()
		left:SetWidth(thickness)
		left:SetPoint("TOPRIGHT", bar, "TOPLEFT", 0, top)
		left:SetPoint("BOTTOMRIGHT", bar, "BOTTOMLEFT", 0, -thickness)
		right:SetWidth(thickness)
		right:SetPoint("TOPLEFT", bar, "TOPRIGHT", 0, top)
		right:SetPoint("BOTTOMLEFT", bar, "BOTTOMRIGHT", 0, -thickness)
		bottom:SetHeight(thickness)
		bottom:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, 0)
		bottom:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, 0)
		if not secondary then
			local upper = Edge()
			upper:SetHeight(thickness)
			upper:SetPoint("BOTTOMLEFT", bar, "TOPLEFT", 0, 0)
			upper:SetPoint("BOTTOMRIGHT", bar, "TOPRIGHT", 0, 0)
		end
	end
end

function module:GetBorderIntensity()
	return math.max(0, math.min(100, self:Num("plate", "borderIntensity", 50)))
end

function module:ApplyBarBorder(bar)
	local intensity = self:GetBorderIntensity()
	if bar._suiBorderIntensity == intensity then return end
	local base = 0.8 / 3
	local alpha = intensity <= 50 and base * (intensity / 50)
		or base + (1 - base) * ((intensity - 50) / 50)
	for _, edge in ipairs(bar.borderTextures) do edge:SetVertexColor(0, 0, 0, alpha) end
	bar._suiBorderIntensity = intensity
end

function module:GetBarTexture()
	local cfg = self:Sub("plate")
	return cfg and cfg.barTexture == "legion" and LEGION_BAR_TEX or BAR_TEX
end

function module:ApplyBarTexture(bar)
	-- Explicit settings refresh: never treat a requested path as proof that the
	-- client loaded it, or that another layer has not replaced the fill.
	bar:SetStatusBarTexture(self:GetBarTexture())
end

function module:MakeBar(parent, secondary)
	local pool = SarychUI.OptionsPool
	local bar
	if pool and pool.records[parent] then
		bar = pool.CreateFrame("StatusBar", nil, parent, nil, "player_resources.preview.bar")
	else
		bar = CreateFrame("StatusBar", nil, parent)
	end
	self:ApplyBarTexture(bar)
	bar:SetMinMaxValues(0, 1)
	bar:SetValue(1)
	local bg = bar:CreateTexture(nil, "BACKGROUND")
	bg:SetTexture(BLANK)
	bg:SetAllPoints()
	bg:SetVertexColor(0.2, 0.2, 0.2, 0.85)
	bar.bg = bg
	MakeBarBorder(bar, secondary)
	self:ApplyBarBorder(bar)
	local text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	text:SetPoint("RIGHT", -2, 0)
	bar.text = text
	return bar
end

function module:SetBarColor(bar, r, g, b)
	bar:SetStatusBarColor(r, g, b)
end

function module:PowerRGB(powerType, powerToken)
	-- ClassNameplateManaBar uses this explicit override in Legion.
	if powerToken == "MANA" or powerType == 0 then return 0.1, 0.25, 1 end
	local colors = PowerBarColor
	local c = colors and ((powerToken and colors[powerToken]) or colors[powerType])
	if c and c.r then
		return c.r, c.g, c.b
	end
	return 0, 0, 1
end

function module:ClassRGB()
	local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[PLAYER_CLASS]
	if c then
		return c.r, c.g, c.b
	end
	return 0, 0.8, 0
end

function module:FormatValue(v)
	v = tonumber(v) or 0
	if v >= 10000 then
		return string.format("%.1fk", v / 1000)
	end
	return tostring(math.floor(v + 0.5))
end

function module:SetFont(fs, size)
	if not fs then
		return
	end
	local path = GameFontNormal:GetFont()
	fs:SetFont(path, size or 10, "OUTLINE")
end

function module:Refresh()
	local db = self:DB()
	if not db or db.enabled == false then
		self:Disable()
		return
	end
	-- Панель игрока всегда включена вместе с модулем (отдельного флага нет).
	if db.plate then
		db.plate.enabled = 1
	end
	if self.RefreshPlate then
		self:RefreshPlate()
	end
	if self.RefreshShield then
		self:RefreshShield()
	end
	if self.ConfigureNativeResources then self:ConfigureNativeResources() end
	if self.RefreshPersonalAuras then self:RefreshPersonalAuras() end
end

function module:Enable()
	local db = self:DB()
	if not db or not db.enabled then
		return
	end
	self:Refresh()
end

function module:Disable()
	if self.DisablePersonalAuras then self:DisablePersonalAuras() end
	if self.DisableComboPoints then self:DisableComboPoints() end
	if self.DisableNativeRunes then self:DisableNativeRunes() end
	if self.DisablePlate then
		self:DisablePlate()
	end
	if self.DisableShield then
		self:DisableShield()
	end
	if self.DisableNativeTotems then self:DisableNativeTotems() end
end

function module:RefreshConfig()
	self:Refresh()
end

-- An explicit reset preset, not a migration of existing saved settings.
function module:GetBlizzardResourceDefaults()
	local defaults = CopyTable(SarychUI.defaults.profile.modules.player_resources)
	local plate = defaults.plate
	-- Geometry and native offsets come from the current user-approved defaults.
	plate.healthColorMode, plate.healthColor = "custom", { 0, 1, 0 }
	plate.showText, plate.showPower, plate.alwaysShow = 0, 1, 0
	-- Keep the independent static position from defaults when resetting native art.
	plate.nativeAnchor = 1
	return defaults
end
