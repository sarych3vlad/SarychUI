-- Remaining resource recovery from active effects. Providers return
-- power type and amount; the renderer clips the result to the missing resource.
local UFL = SarychUI.UnitFrameLayers
local providers = {}
local driver = CreateFrame("Frame")
local elapsed = 0
local predictionEnabled
local auraDirty = true
local dispersionDuration, dispersionExpiration
local Tick
local ticking = false
local function SetTicking(active)
    if active == ticking then return end
    ticking, elapsed = active, 0
    driver:SetScript("OnUpdate", active and Tick or nil)
end

function UFL:RegisterResourceGainProvider(key, provider)
    providers[key] = provider
end

UFL:RegisterResourceGainProvider("dispersion", function()
    if select(2, UnitClass("player")) ~= "PRIEST" then return end
    if auraDirty then
        auraDirty = false
        dispersionDuration, dispersionExpiration = nil, nil
        local name = GetSpellInfo(47585)
        for index = 1, 40 do
            local aura, _, _, _, _, duration, expiration, _, _, _, id = UnitBuff("player", index)
            if not aura then break end
            if id == 47585 or (name and aura == name) then
                dispersionDuration, dispersionExpiration = duration, expiration
                break
            end
        end
    end
    local now = GetTime()
    if not dispersionExpiration or dispersionExpiration <= now then return end
    local remaining = math.min(6, dispersionDuration or 6, dispersionExpiration - now)
    return 0, UnitPowerMax("player", 0) * 0.06 * math.max(0, math.ceil(remaining))
end)

local function RawGain(unit, powerType)
    if unit ~= "player" or UnitIsDeadOrGhost(unit) then return 0 end
    -- Alternatives are not added together: display the largest available recovery.
    local gain = 0
    for _, provider in pairs(providers) do
        local kind, amount = provider(unit, powerType)
        if kind == powerType and type(amount) == "number" then gain = math.max(gain, amount) end
    end
    return gain
end

function UFL:GetPredictedResourceGain(unit, powerType)
    local gain = RawGain(unit, powerType)
    if gain <= 0 then return 0 end
    return math.max(0, math.min(gain, UnitPowerMax(unit, powerType) - UnitPower(unit, powerType)))
end

function UFL:DrawResourceGain(frame, gain, maximum, current)
    local bar = frame._suiResourcePredictionBar or frame.manabar or frame.powerBar
    local fill = frame._suiResourceGain
    if bar and not frame.uflDisabled and frame:IsVisible()
        and bar:IsVisible() and gain > 0 and maximum > 0 then
        if not fill then
            fill = bar:CreateTexture(nil, "ARTWORK", nil, 1)
            fill:SetTexture("Interface\\Buttons\\WHITE8X8")
            frame._suiResourceGain = fill
        end
        fill:SetParent(bar)
        self:UpdatePredictionFill(bar, fill, current / maximum, gain / maximum)
        self:SetRangeTextureColor(frame, fill, 0.48, 0.44, 0.68, 0.3)
    elseif fill then fill:Hide() end
end

function UFL:RefreshResourcePrediction(useAuraCache)
    if not useAuraCache then auraDirty = true end
    local settings = self:Settings()
    local enabled = self:AreUnitFrameEffectsEnabled()
        and (not settings or settings.resourceGainPrediction ~= false)
    predictionEnabled = enabled
    if not enabled then
        SetTicking(false)
        for frame in pairs(self.frames) do
            if frame._suiResourceGain then frame._suiResourceGain:Hide() end
        end
        if PlayerFrame and PlayerFrame._suiResourceGain then PlayerFrame._suiResourceGain:Hide() end
        if PetFrame and PetFrame._suiResourceGain then PetFrame._suiResourceGain:Hide() end
        return
    end
    local powerType = UnitPowerType("player")
    local gain = RawGain("player", powerType)
    if gain <= 0 and not ticking then return end
    SetTicking(gain > 0)
    local maximum = UnitPowerMax("player", powerType)
    local current = UnitPower("player", powerType)
    gain = math.max(0, math.min(gain, maximum - current))
    for frame, unit in pairs(self.frames) do
        if unit == "player" or frame._suiResourceGain then
            self:DrawResourceGain(frame, unit == "player" and gain or 0, maximum, current)
        end
    end
    local swapped = PetFrame and PetFrame.unit == "player"
    if PlayerFrame and not self.frames[PlayerFrame] then
        self:DrawResourceGain(PlayerFrame, swapped and 0 or gain, maximum, current)
    end
    if PetFrame and not self.frames[PetFrame] and (swapped or PetFrame._suiResourceGain) then
        self:DrawResourceGain(PetFrame, swapped and gain or 0, maximum, current)
    end
end

function UFL:SyncResourcePredictionState()
    local settings = self:Settings()
    local enabled = self:AreUnitFrameEffectsEnabled()
        and (not settings or settings.resourceGainPrediction ~= false)
    if predictionEnabled ~= enabled then self:RefreshResourcePrediction() end
end

Tick = function(_, delta)
    elapsed = elapsed + delta
    if elapsed < 0.1 then return end
    elapsed = 0
    UFL:RefreshResourcePrediction(true)
end

driver:SetScript("OnEvent", function(_, event, unit)
    if unit and unit ~= "player" then return end
    auraDirty = true
    UFL:RefreshResourcePrediction(true)
end)
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "UNIT_AURA", "UNIT_DISPLAYPOWER", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "UNIT_PET", "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE"}) do
    driver:RegisterEvent(event)
end
-- The provider is awakened by aura and lifecycle changes, even when idle.

-- Appearance samples use the same resource textures and clipping as live bars.
-- They do not enter the live unit registry or query a sample unit's auras.
function UFL:RefreshPowerPreview(frame, enabled, textures, prediction, scale)
    local bar = frame.mana
    if not bar then return end
    frame._suiResourcePredictionBar = bar
    if frame._unit == "player" then
        bar:SetValue(enabled and 1 or 0.55)
        bar:SetStatusBarColor(enabled and 1 or 0, 0, enabled and 0 or 1)
        local fx = bar.FullPowerFrame
        if enabled and textures and not fx then
            local create = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
            fx = create("Frame", nil, bar, "FullPowerFrameTemplate", "unit_frames.appearance.full_power")
            bar.FullPowerFrame = fx
            fx._suiPreview = true
            fx:Initialize(false) -- Preview never subscribes to real combat events.
            fx:HookScript("OnHide", function(self) self:RemoveAnims() end)
            fx:HookScript("OnShow", function(self)
                if self._suiPreviewActive then self:StartAnimIfFull(1, 1) end
            end)
        end
        if fx then
            fx._suiPreviewActive = enabled and textures
            fx:ClearAllPoints()
            fx:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
            fx:SetSize(119, 12)
            fx:SetScale(scale or 1)
            fx:SetFrameLevel(bar:GetFrameLevel() + 2)
            fx.SpikeFrame:SetFrameLevel(fx:GetFrameLevel() + 1)
            fx.PulseFrame:SetFrameLevel(fx:GetFrameLevel() + 1)
            fx:SetMaxValue(1)
            if fx._suiPreviewActive then
                fx:Show()
                if fx:IsVisible() then fx:StartAnimIfFull(1, 1) end
            else
                fx:RemoveAnims()
                fx:Hide()
            end
        end
    else
        self:DrawResourceGain(frame, enabled and prediction and 0.3 or 0, 1, bar:GetValue())
    end
end
