-- Compact health / power bars under the character (FrostAtomUI PlayerPlate).

local moduleName = "player_resources"
local module = SarychUI and SarychUI.modules and SarychUI.modules[moduleName]
if not module then return end

local MANA = 0
local IS_DRUID = module.PLAYER_CLASS == "DRUID"
local plate, health, power, mana

local idleUntil = 0
local lastH, lastMaxH, lastP, lastMaxP, lastType, lastM, lastMaxM
local lastCombat, lastDead
local function MovedAwayFromRest(value, previous, restsAtZero)
 if previous == nil then return true end
 if restsAtZero then return value > previous end
 return value < previous
end
local function ObserveValues()
 local h, mh = UnitHealth("player"), UnitHealthMax("player")
 local pt = UnitPowerType("player")
 local p, mp = UnitPower("player"), UnitPowerMax("player")
 local m, mm = UnitPower("player", MANA), UnitPowerMax("player", MANA)
 local combat = UnitAffectingCombat("player") and true or false
 local dead = UnitIsDeadOrGhost("player") and true or false
 -- Recovery must not continually extend the out-of-combat visibility window.
 -- This is a value-direction rule, not a claim about the source of a heal.
 local changed = MovedAwayFromRest(h, lastH) or mh ~= lastMaxH
 if module:Flag("plate", "showPower", true) then
  changed = changed or MovedAwayFromRest(p, lastP, pt == 1 or pt == 6)
   or mp ~= lastMaxP or pt ~= lastType
 end
 if IS_DRUID and module:Flag("plate", "druidMana", true) and pt ~= MANA then
  changed = changed or MovedAwayFromRest(m, lastM) or mm ~= lastMaxM
 end
 if changed or (lastCombat and not combat) or (lastDead and not dead) then idleUntil = GetTime() + 3 end
 lastH, lastMaxH, lastP, lastMaxP, lastType = h, mh, p, mp, pt
 lastM, lastMaxM, lastCombat = m, mm, combat
 lastDead = dead
end

local function IsInVehicle()
 return (UnitInVehicle and UnitInVehicle("player"))
  or (UnitHasVehicleUI and UnitHasVehicleUI("player")) or false
end

local function IsWanted()
 if IsInVehicle() then return false end
 if UnitIsDeadOrGhost("player") then return false end
 if module:Flag("plate", "alwaysShow", false) then return true end
 local maxH = UnitHealthMax("player")
 if not maxH or maxH <= 0 then return false end
 if UnitAffectingCombat("player") then return true end
 local changed = UnitHealth("player") < maxH
 if module:Flag("plate", "showPower", true) then
  local pt = UnitPowerType("player")
  local p, mp = UnitPower("player"), UnitPowerMax("player")
  -- Rage/runic power are idle at zero; mana/energy/focus at full.
  changed = changed or (mp > 0 and ((pt == 1 or pt == 6) and p > 0
   or (pt ~= 1 and pt ~= 6 and p < mp)))
 end
 if IS_DRUID and module:Flag("plate", "druidMana", true) and UnitPowerType("player") ~= MANA then
  changed = changed or UnitPower("player", MANA) < UnitPowerMax("player", MANA)
 end
 return changed and GetTime() < idleUntil
end

-- Shared with runes / other companions that follow plate visibility.
function module:IsPlayerPanelWanted()
	return IsWanted()
end

local function UpdateVisibility()
 if not plate then return end
 -- Policy and projection changes share one reversible alpha transition.
 -- Keep the last anchor while fading if the projection becomes unavailable.
 local wanted = not plate._nativeProjectionHidden and IsWanted() and true or false
 if plate._wanted == wanted then return end
 plate._wanted = wanted
 UIFrameFadeRemoveFrame(plate)
 if wanted and not plate:IsShown() then plate:SetAlpha(0); plate:Show() end
 local target = wanted and 1 or 0
 local duration = module:Num("plate", "fadeTime", 0.5)
 local function Finish()
  if not plate._wanted then plate:Hide() end
 end
 if duration <= 0 or plate:GetAlpha() == target or not plate:IsShown() then
  plate:SetAlpha(target); Finish()
 else
  UIFrameFade(plate, {mode = wanted and "IN" or "OUT", timeToFade = duration,
   startAlpha = plate:GetAlpha(), endAlpha = target, finishedFunc = Finish})
 end
end

local function HealthColor()
	local t = module:Sub("plate")
	local mode = (t and t.healthColorMode) or "class"
	if mode == "class" then
		return module:ClassRGB()
	elseif mode == "health" then
		local maxH = UnitHealthMax("player")
		local pct = maxH > 0 and UnitHealth("player") / maxH or 0
		if pct > 0.5 then
			return (1 - pct) * 2, 1, 0
		end
		return 1, pct * 2, 0
	end
	return module:Color("plate", "healthColor", { 0, 0.8, 0 })
end

local function UpdateHealth()
	if not health then return end
	local cur, maxH = UnitHealth("player"), UnitHealthMax("player")
	health:SetMinMaxValues(0, maxH > 0 and maxH or 1)
	health:SetValue(cur)
	if module.OnPlateHealthUpdate then
		module:OnPlateHealthUpdate(cur)
	end
	local t = module:Sub("plate")
	if t and t.healthText == "value" then
		health.text:SetText(module:FormatValue(cur))
	else
		health.text:SetFormattedText("%d%%", maxH > 0 and (cur / maxH * 100) or 0)
	end
	if t and t.healthColorMode == "health" then
		module:SetBarColor(health, HealthColor())
	end
end

local function UpdatePower()
	if not power then return end
	local cur, maxP = UnitPower("player"), UnitPowerMax("player")
	power:SetMinMaxValues(0, maxP > 0 and maxP or 1)
	local ptype, ptoken = UnitPowerType("player")
	if ptype ~= power._ptype or ptoken ~= power._ptoken then
		power._ptype = ptype
		power._ptoken = ptoken
		module:SetBarColor(power, module:PowerRGB(ptype, ptoken))
	end
	power.text:SetText(module:FormatValue(cur))
	-- UFL owns the visual value while enabled; text always shows actual power.
	if not (module.OnPlatePowerUpdate and module:OnPlatePowerUpdate(power, cur, maxP, ptype)) then
		power:SetValue(cur)
	end
end

-- Forces UpdatePower on the next OnUpdate tick (used by cast cost prediction).
function module:PlateRequestPowerUpdate()
	if plate then
		plate._p = nil
	end
end

local function UpdateMana()
	if not mana then return end
	local maxM = UnitPowerMax("player", MANA)
	mana:SetMinMaxValues(0, maxM > 0 and maxM or 1)
	mana:SetValue(UnitPower("player", MANA))
end

local function ManaWanted()
	return IS_DRUID and module:Flag("plate", "druidMana", true) and UnitPowerType("player") ~= MANA
end

local function Layout()
	if not plate then return end
	local w = module:Num("plate", "width", 130)
	local hh = module:Num("plate", "healthHeight", 4.8)
	local ph = module:Num("plate", "powerHeight", 4.8)
	local gap = module:Num("plate", "gap", 1)
	local showPower = module:Flag("plate", "showPower", true)
	local showMana = ManaWanted()
	local manaH = math.max(math.floor(ph * 0.5), 2)
	local powerSpace = showPower and (gap + ph) or 0
	local manaSpace = showMana and (gap + manaH) or 0
	plate:SetSize(w + 4, hh + powerSpace + manaSpace + 4)
	health:SetSize(w, hh)
	health:ClearAllPoints()
	health:SetPoint("TOP", 0, -2)
	power:SetSize(w, ph)
	power:ClearAllPoints()
	power:SetPoint("TOP", health, "BOTTOM", 0, -gap)
	if showPower then power:Show() else power:Hide() end
	mana:SetSize(w, manaH)
	mana:ClearAllPoints()
	mana:SetPoint("TOP", showPower and power or health, "BOTTOM", 0, -gap)
	if showMana then mana:Show() else mana:Hide() end
end

local function Ensure()
	if plate then return end
	plate = CreateFrame("Frame", "SarychUIPlayerPlate", UIParent)
	plate:SetFrameStrata("MEDIUM")
	health = module:MakeBar(plate)
	power = module:MakeBar(plate, true)
	mana = module:MakeBar(plate, true)
	mana.text:Hide()
	module:SetBarColor(mana, module:PowerRGB(MANA))

	-- UnitFrameLayers: animated loss bar sits between plate background and the
	-- health fill (health level-1), so the health background must live on the
	-- plate instead of the StatusBar.
	health:SetFrameLevel(plate:GetFrameLevel() + 2)
	local healthBg = plate:CreateTexture(nil, "BACKGROUND")
	healthBg:SetTexture([[Interface\Buttons\WHITE8X8]])
	healthBg:SetAllPoints(health)
	healthBg:SetVertexColor(0.2, 0.2, 0.2, 0.85)
	health.bg:Hide()
	health.bg = healthBg
	plate.unit = "player"
	plate.healthbar = health
	-- Prediction layers must preserve the extension's health color mode.
	plate.uflSkipColor = true

	module:RegisterDrag("playerPlate", plate, "plate", "Панель игрока")
	plate:Hide()
	plate:SetScript("OnUpdate", function(self, elapsed)
        ObserveValues()
		local curH, curP = UnitHealth("player"), UnitPower("player")
		if curH ~= self._h then
			self._h = curH
			UpdateHealth()
		elseif health and health.AnimatedLossBar and health.AnimatedLossBar.animationStartTime then
			health.AnimatedLossBar:UpdateLossAnimation(curH)
		end
		local ptype = power and power._ptype
		local liveType = UnitPowerType("player")
		if curP ~= self._p or liveType ~= ptype then
			self._p = curP
			UpdatePower()
		end
		if mana:IsShown() then
			local curM = UnitPower("player", MANA)
			if curM ~= self._m then
				self._m = curM
				UpdateMana()
			end
		end
        UpdateVisibility()
	end)
end

local function ShowIfWanted()
 Ensure()
 ObserveValues()
 UpdateHealth()
 UpdatePower()
 UpdateMana()
 UpdateVisibility()
end

function module:RefreshPlayerPanelVisibility()
	ShowIfWanted()
end

function module:RefreshPlateBorders()
	if not plate then return end
	self:ApplyBarBorder(health)
	self:ApplyBarBorder(power)
	self:ApplyBarBorder(mana)
end

function module:RefreshPlateTextures()
	if not plate then return end
	for _, bar in ipairs({health, power, mana}) do self:ApplyBarTexture(bar) end
end

function module:RefreshPlate()
	Ensure()
	self:RefreshPlateTextures()
	self:RefreshPlateBorders()
	if self.AttachPlatePrediction then
		self:AttachPlatePrediction(plate, health, power)
	end
	Layout()
	module:ApplyPoint(plate, "plate")
	local showText = module:Flag("plate", "showText", true)
	local fontSize = module:Num("plate", "fontSize", 10)
	module:SetFont(health.text, fontSize)
	module:SetFont(power.text, fontSize)
	local t = module:Sub("plate")
	local align = t and t.textAlign or "right"
	local point, xOff = "RIGHT", -2
	if align == "left" then
		point, xOff = "LEFT", 2
	elseif align == "center" then
		point, xOff = "CENTER", 0
	end
	for _, bar in ipairs({ health, power }) do
		bar.text:ClearAllPoints()
		bar.text:SetPoint(point, bar, point, xOff, 0)
		bar.text:SetJustifyH(string.upper(align))
	end
	if showText then
		health.text:Show()
		power.text:Show()
	else
		health.text:Hide()
		power.text:Hide()
	end
	module:SetBarColor(health, HealthColor())
	power._ptype = nil
	UpdatePower()
	ShowIfWanted()
	if self.RefreshPlatePrediction then
		self:RefreshPlatePrediction()
	end
	module:UpdateDrag("playerPlate", "plate")

	if not self._plateEvents then
		self._plateEvents = CreateFrame("Frame")
        self._plateEvents:SetScript("OnUpdate", function()
            if module.TickNativeResources then module:TickNativeResources(); UpdateVisibility() end
        end)
        for _, event in ipairs({"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD",
            "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "UNIT_HEALTH", "UNIT_MAXHEALTH",
            "UNIT_DISPLAYPOWER", "UNIT_MANA", "UNIT_MAXMANA", "UNIT_RAGE", "UNIT_MAXRAGE",
            "UNIT_ENERGY", "UNIT_MAXENERGY", "UNIT_FOCUS", "UNIT_MAXFOCUS",
            "UNIT_RUNIC_POWER", "UNIT_MAXRUNIC_POWER", "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE"}) do
            self._plateEvents:RegisterEvent(event)
        end
        self._plateEvents:SetScript("OnEvent", function(_, event, unit)
            if event:match("^UNIT_") and unit ~= "player" then return end
            if event == "UNIT_DISPLAYPOWER" then Layout() end
            if event == "UNIT_MAXHEALTH" and module.OnPlateMaxHealthUpdate then module:OnPlateMaxHealthUpdate() end
            ShowIfWanted()
        end)
	end
end

function module:DisablePlate()
	if self.StopNativeResources then self:StopNativeResources() end
	module:StopDrag("playerPlate")
	if self.DisablePlatePrediction then
		self:DisablePlatePrediction()
	end
	if plate then
        UIFrameFadeRemoveFrame(plate)
        plate._wanted = nil
		plate:Hide()
	end
	if self._plateEvents then
		self._plateEvents:UnregisterAllEvents()
		self._plateEvents:SetScript("OnEvent", nil)
		self._plateEvents:SetScript("OnUpdate", nil)
		self._plateEvents = nil
	end
end
