-- Shared nameplate consumer of Unit Frame Layers. Native bars remain untouched.
local SUI=SarychUI
local module=SUI.modules.health_indicators
local states,serial={},0
local driver=CreateFrame("Frame")
driver:Hide()
local elapsed=0
local BLANK=[[Interface\Buttons\WHITE8X8]]

function module:GetNameplateLayersConfig()
    local db=SUI:GetModuleProfile("health_indicators")
    if not db.unitFrameLayers then
        db.unitFrameLayers={enabled=not db.legion or db.legion.layers~=false}
    end
    if db.unitFrameLayers.enabled==nil then db.unitFrameLayers.enabled=true end
    return db.unitFrameLayers
end

local function Enabled()
    return SUI:GetModuleProfile("health_indicators").enabled~=false
        and module:GetNameplateLayersConfig().enabled
        and SUI.UnitFrameLayers and SUI.UnitFrameLayers:IsEnabled()
end

local function Release(s)
    if s.unit then SUI.UnitFrameLayers:Unregister(s.owner) end
    s.unit,s.guid,s.owner.unit=nil,nil,nil
    if s.owner.PlayerFrameHealthBarAnimatedLoss then s.owner.PlayerFrameHealthBarAnimatedLoss:CancelAnimation() end
    s.owner:Hide()
    if s.lossTexture then s.lossTexture:Hide() end
end

local function Create(source,preview)
    serial=serial+1
    local owner=CreateFrame("Frame","SarychUINameplateLayers"..serial,source)
    owner._suiPlateAura=true;owner:EnableMouse(false);owner:SetAllPoints(source)
    owner.uflSkipColor=true;owner.uflNoAnimatedLoss=preview or nil
    owner.uflNameplateLayers=true
    local health=CreateFrame("StatusBar",nil,owner)
    health:SetAllPoints(source);health:SetStatusBarTexture(BLANK)
    health:GetStatusBarTexture():SetAlpha(0)
    owner.healthbar=health
    local s={owner=owner,health=health,source=source}
    if not preview then
        s.lossTexture=health:CreateTexture(nil,"OVERLAY")
        s.lossTexture:SetTexture(BLANK);s.lossTexture:SetVertexColor(1,0,0,.8);s.lossTexture:Hide()
    end
    return s
end

local function Geometry(s,source)
    if s.owner:GetParent()~=source then s.owner:SetParent(source) end
    s.source=source
    s.owner:ClearAllPoints();s.owner:SetAllPoints(source)
    s.health:ClearAllPoints();s.health:SetAllPoints(source)
    s.owner:SetFrameLevel(source:GetFrameLevel()+1)
    s.health:SetFrameLevel(source:GetFrameLevel()+2)
    if SUI.UnitFrameLayers.UpdatePredictionLevel then SUI.UnitFrameLayers.UpdatePredictionLevel(s.owner) end
end

local function ResolveUnit(root,hint)
    local provider=SUI.NameplateProvider
    local function Valid(unit)
        return unit and UnitExists(unit) and provider:GetNamePlateForUnit(unit)==root and UnitGUID(unit)
    end
    if Valid(hint) then return hint end
    for _,unit in ipairs({"target","mouseover","focus"}) do if Valid(unit) then return unit end end
end

local function Source(root,mode)
    if (root._suiPetIconAnchor and root._suiPetIconAnchor:IsShown())
        or (root._suiTotemIconAnchor and root._suiTotemIconAnchor:IsShown()) then return end
    local frame=root.UnitFrame
    if mode=="elvui" then
        if not frame or frame.IconOnlyChanged or frame.NameOnlyChanged or frame.VisibilityChanged then return end
        return frame.Health
    end
    local art=SUI.ClassicNameplateArt:Capture(root)
    return art and art.children[1]
end

function module:UpdateNameplateLayerBindings()
    -- Legion keeps its existing renderer/loss bar and uses the same switch.
    local mode=SUI:GetNameplateMode()
    if not Enabled() or mode=="legion" then
        for _,s in pairs(states) do Release(s) end
        return
    end
    for _,s in pairs(states) do s.seen=nil end
    for root,record in SUI.NameplateVisibility:IterateVisible() do
        local source=Source(root,mode)
        local unit=source and ResolveUnit(root,record.unit)
        if unit and source:IsVisible() and source:GetAlpha()>0 and source:GetWidth()>0 then
            local s=states[root]
            local guid=UnitGUID(unit)
            if s and (s.unit~=unit or s.guid~=guid or s.source~=source) then Release(s) end
            if not s and SUI.UnitFrameLayers:CanCreateNameplateLayers(source) then
                s=Create(source);s.root=root;states[root]=s
                root:HookScript("OnHide",function() Release(s) end)
            end
            if s then
                s.seen=true
                if not s.unit and SUI.UnitFrameLayers:CanAttachLayers(s.owner)
                    and SUI.UnitFrameLayers:CanCreateNameplateLayers(source) then
                    Geometry(s,source)
                    s.owner.unit=unit;s.owner:Show()
                    s.health:SetMinMaxValues(0,UnitHealthMax(unit));s.health:SetValue(UnitHealth(unit))
                    SUI.UnitFrameLayers:Register(s.owner,unit)
                    s.unit,s.guid=unit,guid
                    s.value,s.maximum=UnitHealth(unit),UnitHealthMax(unit)
                    local loss=s.owner.PlayerFrameHealthBarAnimatedLoss
                    if loss then
                        loss:SetUnitHealthBar(unit,s.health);loss:UpdateHealthMinMax();loss:CancelAnimation()
                        -- Draw only the lost segment above the native bar, never
                        -- a second full fill that could obscure its current HP.
                        local texture=loss:GetStatusBarTexture()
                        if texture then texture:SetAlpha(0) end
                    end
                elseif s.unit then
                    s.owner:Show()
                    if s.sourceLevel~=source:GetFrameLevel() then Geometry(s,source) end
                end
                s.sourceLevel=source:GetFrameLevel()
            end
        end
    end
    for _,s in pairs(states) do if not s.seen then Release(s) end end
end

function module:UpdateNameplateLayerAnimations()
    local enabled=Enabled()
    for _,s in pairs(states) do
        if s.unit then
            if not enabled or not s.source:IsVisible() or UnitGUID(s.unit)~=s.guid
                or SUI.NameplateProvider:GetNamePlateForUnit(s.unit)~=s.root then
                Release(s)
            else
                local value,maximum=UnitHealth(s.unit),UnitHealthMax(s.unit)
                local loss=s.owner.PlayerFrameHealthBarAnimatedLoss
                if maximum~=s.maximum then
                    s.health:SetMinMaxValues(0,maximum)
                    if loss then loss:UpdateHealthMinMax();loss:CancelAnimation() end
                elseif value~=s.value and loss then loss:UpdateHealth(value,s.value) end
                if value~=s.value then s.health:SetValue(value) end
                if value~=s.value or maximum~=s.maximum or s.width~=s.source:GetWidth() or s.height~=s.source:GetHeight() then
                    SUI.UnitFrameLayers:RequestUpdate(s.owner)
                end
                s.value,s.maximum,s.width,s.height=value,maximum,s.source:GetWidth(),s.source:GetHeight()
                if loss then loss:UpdateLossAnimation(value) end
                local delta=loss and loss.animationStartTime and math.max(0,loss:GetValue()-value) or 0
                if delta>0 and maximum>0 then
                    s.lossTexture:ClearAllPoints()
                    s.lossTexture:SetPoint("TOPLEFT",s.source,"TOPLEFT",s.width*value/maximum,0)
                    s.lossTexture:SetSize(s.width*math.min(delta,maximum-value)/maximum,s.source:GetHeight())
                    s.lossTexture:Show()
                else s.lossTexture:Hide() end
            end
        end
    end
end

function module:StyleNameplateLayersPreview(root,health)
    local s=root._suiNameplateLayersPreview
    if not Enabled() or not health:IsShown() or not UnitFrameLayers_AttachHealPrediction then if s then s.owner:Hide() end;return end
    if not s then
        if InCombatLockdown() then return end
        s=Create(health,true);root._suiNameplateLayersPreview=s
        s.owner.unit="target"
        s.owner._suiTestData={myHeal=.08,allHeal=.15,absorb=.2,healAbsorb=0}
    end
    Geometry(s,health)
    local lo,hi=health:GetMinMaxValues()
    s.health:SetMinMaxValues(0,100)
    s.health:SetValue(hi>lo and 100*(health:GetValue()-lo)/(hi-lo) or 65)
    s.owner:Show()
    if not s.owner.myHealPredictionBar and not InCombatLockdown() then UnitFrameLayers_AttachHealPrediction(s.owner,true,true) end
    UnitFrameLayers_UpdateHealPrediction(s.owner)
end

function module:DisableNameplateLayers()
    driver:Hide();driver:SetScript("OnUpdate",nil)
    for _,s in pairs(states) do Release(s) end
end

function module:RefreshNameplateLayers()
    self:DisableNameplateLayers()
    if SUI:GetModuleProfile("health_indicators").enabled==false or not self:GetNameplateLayersConfig().enabled then return end
    self:UpdateNameplateLayerBindings();elapsed=0
    driver:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=.05 then elapsed=0;module:UpdateNameplateLayerBindings() end
        module:UpdateNameplateLayerAnimations()
    end)
    driver:Show()
end

function module:GetNameplateLayersOptions()
    return {type="group",name="ui.ufl.name",order=9,suiTitleAccent=true,args={
        enabled={type="toggle",name="ui.enable_a54eaf37",suiTooltip=function() return "ui.ufl.desc" end,order=0,
            disabled=function() return SUI:GetModuleProfile("health_indicators").enabled==false end,
            get=function() return module:GetNameplateLayersConfig().enabled end,
            set=function(_,value)
                module:GetNameplateLayersConfig().enabled=value and true or false
                module:RefreshNameplateLayers()
                if module.ApplyNameplateScale then module:ApplyNameplateScale() end
                if SUI.NameplateDistancePreview then SUI.NameplateDistancePreview:RefreshAll() end
            end},
    }}
end
