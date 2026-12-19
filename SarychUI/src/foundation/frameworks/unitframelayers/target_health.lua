-- Health of a party/arena member's target. Keep the owner visible to notice
-- acquisition of a new target even while its actual health bar is hidden.
local SUI = SarychUI
local UFL = SUI.UnitFrameLayers
local scheduler = SUI.UpdateScheduler
local active = {}
local events
local samples = { "WARRIOR", "PRIEST", "ROGUE", "MAGE", "WARLOCK" }
local function Color(view, class, unit)
    local color = class and RAID_CLASS_COLORS[class]
    if not color and unit then color = FACTION_BAR_COLORS[UnitReaction(unit, "player") or 4] end
    view.healthbar:SetStatusBarColor(color and color.r or 0, color and color.g or .8, color and color.b or 0)
end

local function Clear(view)
    view:Hide()
    if view.effects then UnitFrameLayers_SetHealPredictionEnabled(view, false) end
    view.guid, view.maximum, view.current, view.effects = nil, nil, nil, nil
    view.healthbar._uflPrevHealth = nil
end

local function Refresh(host)
    local view = host.view
    local unit = view.unit
    local guid = UnitGUID(unit)
    local maximum = guid and UnitHealthMax(unit)
    if not maximum or maximum <= 0 or UnitIsDeadOrGhost(host.source) or not UnitIsConnected(host.source) then
        if view.guid then Clear(view) end
        return
    end
    local current = UnitHealth(unit)
    local effects = host.layers and UFL:IsEnabled()
    if view.guid == guid and view.maximum == maximum and view.current == current and view.effects == effects then return end
    local bar, loss = view.healthbar, view.PlayerFrameHealthBarAnimatedLoss
    local reset = view.guid ~= guid or view.maximum ~= maximum or view.effects ~= effects
    if reset then
        Clear(view)
        bar:SetMinMaxValues(0, maximum)
        Color(view, UnitIsPlayer(unit) and select(2, UnitClass(unit)), unit)
        if loss then
            loss:CancelAnimation()
            loss.unit = unit
            loss:SetMinMaxValues(0, maximum)
        end
    elseif effects and loss then
        loss:UpdateHealth(current, view.current)
        UFL:TrackHealthLoss(view, loss)
    end
    view.guid, view.maximum, view.current, view.effects = guid, maximum, current, effects
    bar._uflPrevHealth = current
    bar:SetValue(current)
    view:Show()
    if effects then
        if reset then
            UFL.RegisterLibraryCallbacks(view)
            UnitFrameLayers_SetHealPredictionEnabled(view, true)
        else UFL:Update(view) end
    end
end

-- Indirect target tokens may have no corresponding UNIT_HEALTH alias.
-- One bounded reconciliation for all visible live slots, none for samples.
local function Reconcile()
    for host in pairs(active) do Refresh(host) end
end
local function Start(host)
    if host.sample then return end
    if not next(active) then
        if not events then
            events = CreateFrame("Frame")
            events:SetScript("OnEvent", function(_, event, unit)
                for slot in pairs(active) do
                    if event ~= "UNIT_TARGET" or unit == slot.source or UnitIsUnit(unit, slot.source) then
                        Refresh(slot)
                    end
                end
            end)
        end
        events:RegisterEvent("UNIT_TARGET")
        events:RegisterEvent("PLAYER_ENTERING_WORLD")
        scheduler:RegisterUpdate(active, .2, Reconcile)
    end
    active[host] = true
    Refresh(host)
end
local function Stop(host)
    if not active[host] then return end
    active[host] = nil
    Clear(host.view)
    if not next(active) then
        events:UnregisterAllEvents()
        scheduler:UnregisterUpdate(active)
    end
end

local function Create(owner, factory)
    local host = factory and factory("Frame", nil, owner, nil, "targetHealth:holder") or CreateFrame("Frame", nil, owner)
    host:Hide()
    local view = factory and factory("Frame", nil, host, nil, "targetHealth:view")
        or CreateFrame("Frame", owner:GetName().."SuiTargetHealth", host)
    view:SetAllPoints(host)
    view:Hide()
    local bg = view:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(view)
    bg:SetTexture(0, 0, 0, .6)
    local bar = factory and factory("StatusBar", nil, view, nil, "targetHealth:health")
        or CreateFrame("StatusBar", nil, view)
    bar:SetOrientation("VERTICAL")
    bar:SetFrameLevel(view:GetFrameLevel()+2)
    view.healthbar, host.view = bar, view
    host:SetScript("OnShow", Start)
    host:SetScript("OnHide", Stop)
    owner._suiTargetHealth = host
    return host
end

local function Attach(view)
    view.uflDisabled = true
    UnitFrameLayers_AttachHealPrediction(view, true, true)
    local loss = view.PlayerFrameHealthBarAnimatedLoss
    if loss then loss:SetOrientation("VERTICAL") end
    -- The stock overshield highlight is drawn along a horizontal bar's right edge.
    local glow = view.overAbsorbGlow
    glow:ClearAllPoints()
    glow:SetPoint("BOTTOMLEFT", view.healthbar, "TOPLEFT", 0, -7)
    glow:SetPoint("BOTTOMRIGHT", view.healthbar, "TOPRIGHT", 0, -7)
    glow:SetHeight(16)
    glow:SetTexCoord(0,1, 1,1, 0,0, 1,0)
end

function UFL:HideTargetHealth(owner)
    local host = owner and owner._suiTargetHealth
    if host then
        host:Hide()
        host.space = nil
    end
end

-- Anchoring is fixed by the consumer. Layout changes never follow target swaps.
function UFL:SetTargetHealth(owner, source, anchor, height, texture, layout, sample, layers, factory)
    local host = owner._suiTargetHealth or Create(owner, factory)
    local view = host.view
    local unit = source and source.."target"
    if host.source ~= source or host.sample ~= sample then
        host:Hide()
        Clear(view)
    end
    host.source, host.sample, host.layers = source, sample, layers
    local inset = layout.inset or 0
    host.space = layout.width + layout.gap
    host:ClearAllPoints()
    host:SetSize(layout.width, math.max(1, height - 2 * inset))
    if anchor then host:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -layout.gap, -inset)
    else host:SetPoint("TOPLEFT", owner, "TOPRIGHT", layout.gap, -inset) end
    local bar = view.healthbar
    bar:SetStatusBarTexture(texture)
    bar:ClearAllPoints()
    bar:SetAllPoints(view)
    view.unit = unit
    if sample then
        Color(view, samples[(sample-1) % #samples + 1])
        bar:SetMinMaxValues(0, 100)
        bar:SetValue(46 + sample * 17 % 49)
        view:Show()
    else
        if not view.myHealPredictionBar then Attach(view) end
        if view.PlayerFrameHealthBarAnimatedLoss then
            view.PlayerFrameHealthBarAnimatedLoss:SetStatusBarTexture(texture)
        end
    end
    host:Show()
    if active[host] then
        Refresh(host)
        if view.effects then self:Update(view) end
    end
    return view
end
