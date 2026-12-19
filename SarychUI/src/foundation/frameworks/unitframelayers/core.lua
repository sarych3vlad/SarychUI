-- Shared health-layer framework. Load before templates, layers and events.
SarychUI.UnitFrameLayers = SarychUI.UnitFrameLayers or {}
local UFL = SarychUI.UnitFrameLayers
UFL.frames = UFL.frames or setmetatable({}, { __mode = "k" })
UFL.healComm = LibStub:GetLibrary("LibHealComm-4.0", true)
UFL.absorbMonitor = LibStub:GetLibrary("AbsorbsMonitor-1.0", true)

-- Stock Player/Pet art changes share AnimationSystem with the vehicle bars.
-- Keep addon value caches out of fields read by their native refresh functions.
local vehicleBarValues = setmetatable({}, { __mode = "k" })
function UFL:IsNativeVehicleBar(bar)
    if not bar or not (bar == PlayerFrameHealthBar or bar == PlayerFrameManaBar
        or bar == PetFrameHealthBar or bar == PetFrameManaBar) then return false end
    local module = SarychUI.modules and SarychUI.modules.frame
    -- UFL can initialize before the frame module. Avoid one early addon write
    -- poisoning a stock field before the native mode is latched at UI load.
    if not module then return true end
    if module._nativeVehicleModeLatched ~= nil then return module:IsNativePlayerVehicleMode() end
    local db = SarychUI.GetModuleProfile and SarychUI:GetModuleProfile("frame")
        or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
            and SarychUI.db.profile.modules.frame)
    if not db then return true end
    if module.IsNativeVehicleStatusBar then return module:IsNativeVehicleStatusBar(bar) end
    if not module.IsNativePlayerVehicleAllowed then return true end
    return module:IsNativePlayerVehicleAllowed()
end

function UFL:BarValues(bar)
    if not self:IsNativeVehicleBar(bar) then return bar end
    local values = vehicleBarValues[bar]
    if not values or values.unit ~= bar.unit then
        values = { unit = bar.unit, currValue = bar.currValue, powerType = bar.powerType,
            powerToken = bar.powerToken, disconnected = bar.disconnected }
        vehicleBarValues[bar] = values
    end
    return values
end

function UFL:RefreshBarText(bar)
    local module = SarychUI.modules and SarychUI.modules.frame
    if self:IsNativeVehicleBar(bar) then
        -- Unknown startup mode is protected by IsNativeVehicleBar above. The
        -- dispatcher must also agree before calling it: otherwise its own
        -- pending-mode fallback could invoke the stock formatter too early.
        if module and module.IsNativeVehicleStatusBar and module:IsNativeVehicleStatusBar(bar)
            and module.RefreshStatusBarText then module:RefreshStatusBarText(bar) end
    elseif TextStatusBar_UpdateTextString then
        TextStatusBar_UpdateTextString(bar)
    end
end

function UFL:ResetBarValues(bar)
    if bar then self:BarValues(bar).currValue = nil end
end

function UFL:RefreshPowerBar(bar, unit)
    if self:IsNativeVehicleBar(bar) then
        if not self:IsEnabled() then
            local powerType, token = UnitPowerType(bar.unit)
            local color = PowerBarColor[token] or PowerBarColor[powerType] or PowerBarColor.MANA
            if not UnitIsConnected(bar.unit) then bar:SetStatusBarColor(0.5, 0.5, 0.5)
            elseif color then bar:SetStatusBarColor(color.r, color.g, color.b) end
            self:RefreshBarText(bar)
        elseif self.UpdatePowerBarVisual then
            self.UpdatePowerBarVisual(bar, unit)
        end
    elseif UnitFrameManaBar_Update then
        UnitFrameManaBar_Update(bar, unit)
    end
end

-- All prediction segments use fractions of the owning status bar, never the
-- previous texture's screen position. Clip both endpoints before drawing so
-- overhealing, oversized costs and chained absorbs cannot leave the bar.
function UFL:UpdatePredictionFill(realbar, bar, startFraction, sizeFraction)
    local width, height = realbar:GetWidth(), realbar:GetHeight()
    local first = math.max(0, math.min(1, startFraction))
    local last = math.max(0, math.min(1, startFraction + math.max(0, sizeFraction)))
    bar._uflPredictionEnd = last
    if width <= 0 or height <= 0 or last <= first then
        bar:Hide()
        if bar.overlay then bar.overlay:Hide() end
        return false
    end

    -- Native party overlays can live under UIParent while their bars are scaled.
    -- Sizes and anchor offsets must be expressed in the texture parent's units.
    local parent = bar.GetParent and bar:GetParent()
    if parent and parent.GetEffectiveScale and realbar.GetEffectiveScale then
        local scale = realbar:GetEffectiveScale() / parent:GetEffectiveScale()
        width, height = width * scale, height * scale
    end
    local vertical = realbar.GetOrientation and realbar:GetOrientation() == "VERTICAL"
    local reverse = realbar.GetReverseFill and realbar:GetReverseFill()
    bar:ClearAllPoints()
    if vertical then
        local edge = reverse and "TOPLEFT" or "BOTTOMLEFT"
        bar:SetPoint(edge, realbar, edge, 0, (reverse and -1 or 1) * height * first)
        height = height * (last - first)
    else
        local edge = reverse and "TOPRIGHT" or "TOPLEFT"
        bar:SetPoint(edge, realbar, edge, (reverse and -1 or 1) * width * first, 0)
        width = width * (last - first)
    end
    bar:SetSize(width, height)
    bar:Show()
    if bar.overlay then
        local tileSize = bar.overlay.tileSize or 32
        if tileSize > 0 then
            bar.overlay:SetTexCoord(0, width / tileSize, 0, height / tileSize)
            bar.overlay:Show()
        else
            bar.overlay:Hide()
        end
    end
    return true
end

function UFL:UpdateFillBar(realbar, previousTexture, bar, amount, offsetFraction)
    local minimum, maximum = realbar:GetMinMaxValues()
    local span = maximum - minimum
    if span <= 0 or amount <= 0 then
        self:UpdatePredictionFill(realbar, bar, 0, 0)
        return previousTexture
    end
    local first
    if previousTexture == realbar:GetStatusBarTexture() then
        first = math.max(0, math.min(1, (realbar:GetValue() - minimum) / span))
    else
        first = previousTexture._uflPredictionEnd or 0
    end
    if self:UpdatePredictionFill(realbar, bar, first + (offsetFraction or 0), amount / span) then
        return bar
    end
    return previousTexture
end

function UFL:GetRangeColorFactor(frame)
    return frame and frame._suiRangeColorFactor or 1
end

function UFL:GetFullHealthDimmingFactor(dimming)
    return 1 - math.max(0, math.min(1, tonumber(dimming) or 0))
end

-- Read native state as well as our canonical colors: Blizzard may repaint a
-- bar, its texture, or a label between range polls. Tolerate float32 rounding.
local function ColorMatches(region, getter, r, g, b, a)
    if not getter then return false end
    local cr, cg, cb, ca = getter(region)
    return cr and cg and cb and math.abs(cr - r) <= 0.0001
        and math.abs(cg - g) <= 0.0001 and math.abs(cb - b) <= 0.0001
        and math.abs((ca or 1) - (a or 1)) <= 0.0001
end

local SetVertexColorIfChanged = SarychUI.Frameworks and SarychUI.Frameworks.SetVertexColorIfChanged
local function ApplyVertexColor(region, r, g, b, a)
    if SetVertexColorIfChanged and region.GetVertexColor then
        return SetVertexColorIfChanged(region, region.SetVertexColor, r, g, b, a)
    end
    if not ColorMatches(region, region.GetVertexColor, r, g, b, a) then
        region:SetVertexColor(r, g, b, a)
    end
end

local function ApplyTextColor(region, r, g, b, a, vertex)
    if vertex then ApplyVertexColor(region, r, g, b, a)
    elseif not ColorMatches(region, region.GetTextColor, r, g, b, a) then
        region:SetTextColor(r, g, b, a)
    end
end

-- Keep the original color separate from range and full-health brightness.
local function BarColor(frame, bar, r, g, b, a)
    local factor = UFL:GetRangeColorFactor(frame)
    if frame and frame._suiFullHealthMuted and
        (bar == frame.healthBar or bar == frame.powerBar) then
        local gray = (r * 0.299 + g * 0.587 + b * 0.114) * 0.55
            * (frame._suiFullHealthDimmingFactor or 1)
        r, g, b = gray, gray, gray
    end
    return r * factor, g * factor, b * factor, a
end

local function BarColorsMatch(frame, bar, r, g, b, a)
    if not ColorMatches(bar, bar.GetStatusBarColor, r, g, b, a) then return false end
    if frame and (bar == frame.healthBar or bar == frame.powerBar) then
        local texture = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
        if texture and not ColorMatches(texture, texture.GetVertexColor, r, g, b, a) then return false end
    end
    return true
end

function UFL:IsBarColorCurrent(frame, bar, color)
    return BarColorsMatch(frame, bar, BarColor(frame, bar, unpack(color)))
end

function UFL:ApplyBarColor(frame, bar, r, g, b, a)
    r, g, b, a = BarColor(frame, bar, r, g, b, a)
    if not ColorMatches(bar, bar.GetStatusBarColor, r, g, b, a) then
        bar:SetStatusBarColor(r, g, b, a)
    end
    if frame and (bar == frame.healthBar or bar == frame.powerBar) then
        local texture = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
        if texture then ApplyVertexColor(texture, r, g, b, a) end
    end
end

function UFL:SetFullHealthMuted(frame, muted, dimming)
    muted = not not muted
    local factor = self:GetFullHealthDimmingFactor(dimming)
    if frame._suiFullHealthMuted == muted and frame._suiFullHealthDimmingFactor == factor then return end
    frame._suiFullHealthMuted = muted
    frame._suiFullHealthDimmingFactor = factor
    for bar, color in pairs(frame._suiLayerBarColors or {}) do
        self:ApplyBarColor(frame, bar, unpack(color))
    end
end

function UFL:SetBarColor(frame, bar, r, g, b, a)
    if not bar then return end
    if not frame then bar:SetStatusBarColor(r, g, b, a); return end
    local colors = frame._suiLayerBarColors
    if not colors then
        colors = setmetatable({}, { __mode = "k" })
        frame._suiLayerBarColors = colors
    end
    local color = colors[bar] or {}
    color[1], color[2], color[3], color[4] = r, g, b, a
    colors[bar] = color
    self:ApplyBarColor(frame, bar, r, g, b, a)
end

function UFL:SetTextColor(frame, text, r, g, b, a, vertex)
    if not text then return end
    if not frame then
        if vertex then text:SetVertexColor(r, g, b, a)
        else text:SetTextColor(r, g, b, a) end
        return
    end
    local colors = frame._suiLayerTextColors
    if not colors then
        colors = setmetatable({}, { __mode = "k" })
        frame._suiLayerTextColors = colors
    end
    local color = colors[text] or {}
    color[1], color[2], color[3] = r, g, b
    if color[4] ~= a then color[4] = a end
    if color[5] ~= vertex then color[5] = vertex end
    colors[text] = color
    local factor = self:GetRangeColorFactor(frame)
    ApplyTextColor(text, r * factor, g * factor, b * factor, a, vertex)
end

function UFL:TrackRangeTexture(frame, texture)
    if not frame or not texture or not texture.GetVertexColor or not texture.SetVertexColor then return end
    local colors = frame._suiLayerTextureColors
    if not colors then
        colors = setmetatable({}, { __mode = "k" })
        frame._suiLayerTextureColors = colors
    end
    local color = colors[texture]
    if not color then
        local r, g, b, a = texture:GetVertexColor()
        if not r then return end
        color = { r, g, b, a }
        colors[texture] = color
    end
    local factor = self:GetRangeColorFactor(frame)
    ApplyVertexColor(texture, color[1] * factor, color[2] * factor,
        color[3] * factor, color[4])
end

function UFL:SetRangeTextureColor(frame, texture, r, g, b, a)
    if not texture then return end
    if not frame then texture:SetVertexColor(r, g, b, a); return end
    local colors = frame._suiLayerTextureColors
    if not colors then
        colors = setmetatable({}, { __mode = "k" })
        frame._suiLayerTextureColors = colors
    end
    local color = colors[texture] or {}
    color[1], color[2], color[3], color[4] = r, g, b, a
    colors[texture] = color
    local factor = self:GetRangeColorFactor(frame)
    ApplyVertexColor(texture, r * factor, g * factor, b * factor, a)
end

local function GradientChanged(texture)
    texture._suiLayerGradientVersion = (texture._suiLayerGradientVersion or 0) + 1
end

local function ApplyGradient(texture, color, factor)
    -- Wrath exposes no gradient getter. Observe writes once, so native repaint
    -- repair is retained while unchanged gradients need no repeated setters.
    if texture._suiLayerGradientHooked and color.factor == factor
        and color.version == texture._suiLayerGradientVersion then return end
    texture:SetGradient(color[1], color[2] * factor, color[3] * factor,
        color[4] * factor, color[5] * factor, color[6] * factor, color[7] * factor)
    color.factor = factor
    color.version = texture._suiLayerGradientVersion
end

function UFL:SetRangeGradient(frame, texture, orientation, r1, g1, b1, r2, g2, b2)
    if not texture then return end
    if not frame then
        texture:SetGradient(orientation, r1, g1, b1, r2, g2, b2)
        return
    end
    local gradients = frame._suiLayerGradientColors
    if not gradients then
        gradients = setmetatable({}, { __mode = "k" })
        frame._suiLayerGradientColors = gradients
    end
    local color = gradients[texture] or {}
    if color[1] ~= orientation or color[2] ~= r1 or color[3] ~= g1
        or color[4] ~= b1 or color[5] ~= r2 or color[6] ~= g2 or color[7] ~= b2 then
        color.factor = nil
    end
    color[1], color[2], color[3], color[4] = orientation, r1, g1, b1
    color[5], color[6], color[7] = r2, g2, b2
    gradients[texture] = color
    if not texture._suiLayerGradientHooked and hooksecurefunc then
        hooksecurefunc(texture, "SetGradient", GradientChanged)
        if texture.SetGradientAlpha then hooksecurefunc(texture, "SetGradientAlpha", GradientChanged) end
        texture._suiLayerGradientHooked = true
    end
    ApplyGradient(texture, color, self:GetRangeColorFactor(frame))
end

local predictionTextures = {
    "myHealPredictionBar", "otherHealPredictionBar", "totalAbsorbBar",
    "totalAbsorbBarOverlay", "overAbsorbGlow", "overHealAbsorbGlow",
    "healAbsorbBar", "healAbsorbBarLeftShadow", "healAbsorbBarRightShadow",
    "myManaCostPredictionBar", "myHealAbsorb", "myHealAbsorbLeftShadow",
    "myHealAbsorbRightShadow", "totalAbsorb", "totalAbsorbOverlay",
}

function UFL:TrackPredictionTextures(frame)
    if not frame then return end
    for _, key in ipairs(predictionTextures) do
        local texture = frame[key]
        if texture and not (frame._suiLayerTextureColors and frame._suiLayerTextureColors[texture]) then
            self:TrackRangeTexture(frame, texture)
        end
    end
end

local function TrackRangeBar(frame, bar)
    if not bar then return end
    local colors = frame._suiLayerBarColors
    local color = colors and colors[bar]
    if not color and bar.GetStatusBarColor then
        local r, g, b, a = bar:GetStatusBarColor()
        if r then
            colors = colors or setmetatable({}, { __mode = "k" })
            frame._suiLayerBarColors = colors
            color = { r, g, b, a }
            colors[bar] = color
        end
    end
    if color then UFL:ApplyBarColor(frame, bar, unpack(color)) end
end

local function TrackRangeText(frame, region)
    if not region then return end
    local texts = frame._suiLayerTextColors
    if not (texts and texts[region]) and region.GetTextColor then
        local r, g, b, a = region:GetTextColor()
        if r then
            texts = texts or setmetatable({}, { __mode = "k" })
            frame._suiLayerTextColors = texts
            texts[region] = { r, g, b, a, false }
        end
    end
end

function UFL:SetRangeColorFactor(frame, factor)
    if not frame then return end
    factor = math.max(0, math.min(1, tonumber(factor) or 1))
    if frame._suiRangeColorFactor == factor and factor == 1 then return end
    frame._suiRangeColorFactor = factor
    -- Explicit visits avoid two temporary arrays on every frame/range poll.
    TrackRangeBar(frame, frame.healthbar)
    TrackRangeBar(frame, frame.healthBar)
    TrackRangeBar(frame, frame.manabar)
    TrackRangeBar(frame, frame.powerBar)
    TrackRangeBar(frame, frame.PlayerFrameHealthBarAnimatedLoss)
    TrackRangeText(frame, frame.name)
    TrackRangeText(frame, frame.statusText)
    TrackRangeText(frame, frame.healthbar and frame.healthbar._suiGladiusValueText)
    TrackRangeText(frame, frame.manabar and frame.manabar._suiGladiusValueText)
    TrackRangeText(frame, frame.manabar and frame.manabar._suiGladiusSpecText)
    local texts = frame._suiLayerTextColors
    if texts then
        for region, color in pairs(texts) do
            ApplyTextColor(region, color[1] * factor, color[2] * factor,
                color[3] * factor, color[4], color[5])
        end
    end
    self:TrackPredictionTextures(frame)
    local textures = frame._suiLayerTextureColors
    if textures then
        for texture, color in pairs(textures) do
            ApplyVertexColor(texture, color[1] * factor, color[2] * factor,
                color[3] * factor, color[4])
        end
    end
    local gradients = frame._suiLayerGradientColors
    if gradients then
        for texture, color in pairs(gradients) do ApplyGradient(texture, color, factor) end
    end
end

function UFL:GetIncomingHeals(unit, healer)
    if not unit or not self.healComm then return 0 end
    local guid = UnitGUID(unit)
    if not guid then return 0 end
    local caster = healer and UnitGUID(healer)
    if healer and not caster then return 0 end
    local comm = self.healComm
    local raw = comm:GetHealAmount(guid, comm.ALL_HEALS, GetTime() + 5, caster)
    if not raw or raw <= 0 then return 0 end
    local modifier = comm.GetHealModifier and comm:GetHealModifier(guid) or 1
    return math.max(0, raw * modifier)
end

function UFL:GetAbsorbs(unit)
    if not unit or not self.absorbMonitor then return 0 end
    local guid = UnitGUID(unit)
    return guid and math.max(0, self.absorbMonitor.Unit_Total(guid) or 0) or 0
end

function UFL:Settings()
    local profile = SarychUI.db and SarychUI.db.profile
    if not profile then return nil end
    profile.frameworks = profile.frameworks or {}
    local settings = profile.frameworks.unitframelayers
    if not settings then
        settings = profile.addons and profile.addons.UnitFrameLayers
        if not settings then
            settings = { enabled = true, classColorHP = true, playerClassColorHP = false }
        end
        profile.frameworks.unitframelayers = settings
    end
    if profile.addons then profile.addons.UnitFrameLayers = nil end
    return settings
end

function UFL:IsEnabled()
    local settings = self:Settings()
    return not settings or settings.enabled ~= false
end

-- Character-frame effects have their own master; shared arena/group colors and
-- prediction consumers keep their own lifecycle.
function UFL:AreUnitFrameEffectsEnabled()
    local settings = self:Settings()
    local profile = SarychUI.db and SarychUI.db.profile
    local config = profile and profile.modules and profile.modules.frame
    return self:IsEnabled() and not self._unitFrameEffectsDisabled
        and (not config or (config.enabled ~= false and config.enabled ~= 0))
        and (not settings or settings.smoothBars ~= false)
end

function UFL:IsFrameEffectsEnabled(frame)
    if not self:IsEnabled() then return false end
    if frame and (frame == PlayerFrame or frame == TargetFrame or frame == FocusFrame or frame == PetFrame) then
        return self:AreUnitFrameEffectsEnabled()
    end
    local index = frame and frame.unit and frame.unit:match("^arena(%d+)$")
    if index and frame == _G["ArenaEnemyFrame" .. index] then
        local profile = SarychUI.db and SarychUI.db.profile
        local arena = profile and profile.modules and profile.modules.arena
        return not arena or arena.smoothBars ~= false
    end
    return true
end

function UFL:AreResourceEffectsEnabled()
    local settings = self:Settings()
    return self:AreUnitFrameEffectsEnabled() and (not settings or settings.resourceEffects ~= false)
end

function UFL:ClearFrameEffects(frame)
    if not frame then return end
    for _, key in ipairs(predictionTextures) do
        if frame[key] then frame[key]:Hide() end
    end
    if frame._suiResourceGain then frame._suiResourceGain:Hide() end
    local health, power = frame.healthbar, frame.manabar
    if health then
        health._uflPrevHealth = nil
        self:ResetBarValues(health)
        if health.AnimatedLossBar then health.AnimatedLossBar:CancelAnimation() end
    end
    if power then
        power._uflPrev = nil
        self:ResetBarValues(power)
        if power.FeedbackFrame then power.FeedbackFrame:StopFeedbackAnim() end
        if power.FullPowerFrame then power.FullPowerFrame:Initialize(false) end
    end
    frame.predictedPowerCost = nil
end

function UFL:RefreshCharacterEffects()
    for _, name in ipairs({"PlayerFrame", "TargetFrame", "FocusFrame", "PetFrame"}) do
        local frame = _G[name]
        if frame then
            self:ClearFrameEffects(frame)
            if self:IsFrameEffectsEnabled(frame) then
                if self.RefreshFrame then self.RefreshFrame(frame, "UFL_SETTINGS") end
            elseif frame.manabar then
                self:RefreshPowerBar(frame.manabar, frame.unit)
            end
        end
    end
    if self.RefreshResourcePrediction then self:RefreshResourcePrediction() end
end

function UFL:IsUnitFrameHealthAppearanceEnabled()
    local profile = SarychUI.db and SarychUI.db.profile
    local config = profile and profile.modules and profile.modules.frame
    return not (config and config.appearanceSections and config.appearanceSections.health == false)
end

function UFL:AreUnitFrameColorsEnabled()
    local profile = SarychUI.db and SarychUI.db.profile
    local config = profile and profile.modules and profile.modules.frame
    return not self._unitFrameColorsDisabled and config and config.enabled ~= false and config.enabled ~= 0
        and self:IsUnitFrameHealthAppearanceEnabled()
end

function UFL:SetUnitFrameColorsEnabled(enabled)
    enabled = enabled and self:IsUnitFrameHealthAppearanceEnabled()
    self._unitFrameColorsDisabled = not enabled
    local frames = { "PlayerFrame", "TargetFrame", "FocusFrame", "PetFrame" }
    for i = 1, 4 do
        frames[#frames + 1] = "PartyMemberFrame" .. i
        frames[#frames + 1] = "PartyMemberFrame" .. i .. "PetFrame"
    end
    for _, name in ipairs(frames) do
        local frame = _G[name]
        local bar = frame and (frame.healthbar or _G[name .. "HealthBar"])
        if bar and not frame.uflSkipColor then
            if enabled then
                if UpdateHealthBarColor then UpdateHealthBarColor(frame) end
            elseif frame._suiLayerBarColors and frame._suiLayerBarColors[bar] then
                frame._suiLayerBarColors[bar] = nil
                if self:IsNativeVehicleBar(bar) then
                    local c = UnitIsConnected(frame.unit or bar.unit) and 1 or 0.5
                    bar:SetStatusBarColor(c == 1 and 0 or c, c, c == 1 and 0 or c)
                    self:RefreshBarText(bar)
                elseif UnitFrameHealthBar_Update then
                    UnitFrameHealthBar_Update(bar, frame.unit or bar.unit)
                end
            end
        end
    end
end

-- Nameplate visuals are ordinary frames. Combat does not prohibit creating
-- their layers, but protected/unknown parents must retain the normal deferral.
function UFL:CanCreateNameplateLayers(frame)
    if not (InCombatLockdown and InCombatLockdown()) then return true end
    return frame and frame.IsProtected and not frame:IsProtected() and true or false
end

function UFL:CanAttachLayers(frame)
    if not (InCombatLockdown and InCombatLockdown()) then return true end
    return frame and frame.uflNameplateLayers == true
        and self:CanCreateNameplateLayers(frame)
        and self:CanCreateNameplateLayers(frame.healthbar) or false
end

function UFL:Register(frame, unit)
    if not frame or type(unit) ~= "string" then return nil end
    if not frame.unit then frame.unit = unit end
    if not frame.healthbar and frame.healthBar then frame.healthbar = frame.healthBar end
    self.frames[frame] = unit
    self._frameRevision = (self._frameRevision or 0) + 1
    if self:IsEnabled() and frame.healthbar and UnitFrameLayers_AttachHealPrediction
        and self:CanAttachLayers(frame) then
        local skipCallback = unit:match("^arena%d+$") ~= nil
        UnitFrameLayers_AttachHealPrediction(frame, frame.uflSkipColor == true, skipCallback)
        if UnitFrameLayers_SetHealPredictionEnabled then
            UnitFrameLayers_SetHealPredictionEnabled(frame, true)
        end
        UnitFrameLayers_UpdateHealPrediction(frame)
    end
    return frame
end

function UFL:RegisterExternal(frame, unit, update)
    if not frame or type(unit) ~= "string" or type(update) ~= "function" then return end
    self.frames[frame] = unit
    self._frameRevision = (self._frameRevision or 0) + 1
    frame._suiLayerUpdater = update
    if self.RegisterLibraryCallbacks and not frame._suiLayerCallbacks then
        self.RegisterLibraryCallbacks(frame)
        frame._suiLayerCallbacks = true
    end
    self:Update(frame)
end

function UFL:Unregister(frame)
    if not frame then return end
    if frame._suiLayerUpdateKey and SarychUI.UpdateScheduler then
        SarychUI.UpdateScheduler:CancelQueued(frame._suiLayerUpdateKey)
    end
    if self.UnregisterLibraryCallbacks then self.UnregisterLibraryCallbacks(frame) end
    self.frames[frame] = nil
    self._frameRevision = (self._frameRevision or 0) + 1
    if frame._suiResourceGain then frame._suiResourceGain:Hide() end
    if UnitFrameLayers_SetHealPredictionEnabled then
        UnitFrameLayers_SetHealPredictionEnabled(frame, false)
    end
end

local function FlushLayerUpdate(frame)
    if frame.IsVisible and not frame:IsVisible() then return end
    UFL:Update(frame)
end

-- Event bursts may contain several heal/absorb notifications for one frame.
-- Explicit Update remains synchronous for setup and option changes.
function UFL:RequestUpdate(frame)
    if not frame or not self:IsEnabled() or (frame.IsVisible and not frame:IsVisible()) then return end
    local scheduler = SarychUI.UpdateScheduler
    if not scheduler or not scheduler.Queue then self:Update(frame); return end
    frame._suiLayerUpdateKey = frame._suiLayerUpdateKey or {}
    scheduler:Queue(frame._suiLayerUpdateKey, FlushLayerUpdate, frame,
        "src/foundation/frameworks/unitframelayers/core.lua")
end

function UFL:Update(frame)
    if frame and self:IsEnabled() then
        if frame._suiLayerUpdater then
            frame._suiLayerUpdater(frame)
        elseif UnitFrameLayers_UpdateHealPrediction then
            UnitFrameLayers_UpdateHealPrediction(frame)
        end
    end
end

-- PartyMemberFrame is protected. Keep prediction artwork on an independent
-- overlay so the native frame and its event handler remain unmodified.
function UFL:RefreshPartyOverlays()
    if InCombatLockdown and InCombatLockdown() then return end
    self.partyOverlays = self.partyOverlays or {}
    local showParty = self:IsEnabled() and SarychUI.Compat.GetDisplayedAllyFrames
        and SarychUI.Compat.GetDisplayedAllyFrames() == "party"
    for index = 1, 4 do
        local native = _G["PartyMemberFrame" .. index]
        local bar = _G["PartyMemberFrame" .. index .. "HealthBar"]
            or (native and native.healthbar)
        if native and bar and (showParty or self.partyOverlays[index]) then
            local overlay = self.partyOverlays[index]
            if not overlay then
                overlay = CreateFrame("Frame", "SarychUIPartyLayers" .. index, UIParent)
                overlay:SetAllPoints(bar)
                overlay:SetFrameStrata(native:GetFrameStrata())
                overlay:SetFrameLevel(bar:GetFrameLevel() + 1)
                overlay:EnableMouse(false)
                overlay.unit = "party" .. index
                overlay.healthbar = bar
                overlay.uflSkipColor = true
                overlay.uflNoAnimatedLoss = true
                self.partyOverlays[index] = overlay
                if UnitFrameLayers_AttachHealPrediction then
                    UnitFrameLayers_AttachHealPrediction(overlay, true, true)
                end
                self:RegisterExternal(overlay, overlay.unit, function(frame)
                    local profile = GetActiveRaidProfile and GetActiveRaidProfile()
                    local enabled = not profile or GetRaidProfileOption(profile, "displayHealPrediction")
                    UnitFrameLayers_SetHealPredictionEnabled(frame, enabled)
                    if enabled then UnitFrameLayers_UpdateHealPrediction(frame) end
                end)
            end
            local shown = showParty and native:IsVisible()
            SarychUI.WidgetAPI.SetShown(overlay, shown)
            if shown then self:Update(overlay) end
        end
    end
end
