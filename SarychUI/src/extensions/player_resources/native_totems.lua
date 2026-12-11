-- Native totem lifetime, supplied tracking border and cyan rogue summon slash.
-- Shared tick phase for Tremor/Cleansing; native lifetime and no separate hitboxes.
local module = SarychUI.modules.player_resources
local Icons = SarychUI.ResourceIcons
local art = Icons.RoguePointArt
local SIZE, SURROUND_SIZE = 37, 32
-- Give the external lifetime caption a little more weight than in-icon text.
local LIFETIME_TEXT = { fontSizeMultiplier = 1.6 }
local BORDER = [[Interface\AddOns\SarychUI\media\unitframelayers\minimap-trackingborder.blp]]
-- The ring occupies the top-left 40x40 of a 64x64 file. Unused canvas does
-- not count towards its pixel cap; the 86px slash is drawn at 62 UI units.
local PIXELS_PER_UNIT = math.min(40/SURROUND_SIZE,86/62)
local order = SHAMAN_TOTEM_PRIORITIES or {2,1,3,4}
local bar

local function PulseConsumers(enabled)
    if SarychUI.TremorTicks then SarychUI.TremorTicks:SetConsumer("personalResources",enabled) end
    if SarychUI.CleansingTicks then SarychUI.CleansingTicks:SetConsumer("personalResources",enabled) end
end
local function PulseTracker(name)
    local catalog = SarychUI.NameplateTotems
    local kind = catalog and catalog:Resolve(name)
    if kind=="e6" then return SarychUI.TremorTicks end
    if kind=="w1" then return SarychUI.CleansingTicks end
end

function module:NativeTotemsSupported() return self.PLAYER_CLASS == "SHAMAN" end
function module:NativeTotemsEnabled()
    return self:ClassResourcesEnabled() and self:NativeTotemsSupported()
        and self:Flag("plate","showNativeTotems",false)
end
function module:NativeTotemsMaxScale()
    return Icons.MaxScale(_G.SarychUIPlayerPlate or UIParent,PIXELS_PER_UNIT)
end
local function Eligible()
    return module:NativeTotemsEnabled() and not UnitIsDeadOrGhost("player")
        and not (UnitInVehicle and UnitInVehicle("player"))
        and not (UnitHasVehicleUI and UnitHasVehicleUI("player"))
end
local function Layout()
    Icons.Layout(bar,module:Sub("plate") or {},"nativeTotem",SIZE,.8,"BOTTOM",0,0,PIXELS_PER_UNIT)
    -- Reserve space for the lower lifetime label, including when anchored above PRD.
    for _,point in ipairs(bar.points) do
        if point.pulseTracker then bar:SetHeight(SIZE+12*math.max(1,LIFETIME_TEXT.fontSizeMultiplier/1.25)); break end
    end
end
local function PulseMode(point, periodic)
    if point.timerBelow~=periodic then
        point.timer:ClearAllPoints()
        if periodic then point.timer:SetPoint("TOP",point.border,"BOTTOM",0,-1)
        else point.timer:SetPoint("CENTER",point.textHost,"CENTER",0,0) end
        point.timerBelow=periodic
    end
    if periodic then
        if not point.pulseView then
            point.pulseView=SarychUI.TremorIcon:Create(point,point.icon,"personalResources")
        end
        point.cooldown:Clear()
    elseif point.pulseView then SarychUI.TremorIcon:Hide(point.pulseView) end
end
local function Clear(point)
    point.start,point.duration,point.finish=nil,nil,nil
    point.name,point.iconKey,point.summoned=nil,nil,nil
    point.pulseTracker=nil
    point.flash:SetAlpha(0)
    if point.pulseView then SarychUI.TremorIcon:Hide(point.pulseView) end
    point.cooldown:Clear(); point.timer:Hide(); point:Hide()
end
local function Suspend()
    bar:SetScript("OnUpdate",nil)
    for _,point in ipairs(bar.pool) do Clear(point) end
end
local Update
local function Tick(self)
    local now = GetTime()
    for _,point in ipairs(self.points) do
        -- One native refresh at expiry, not four GetTotemInfo calls per frame.
        if now >= point.finish then Update(); return end
        if point.pulseTracker then
            local record = point.pulseTracker:GetOwner(UnitGUID("player"),now)
            local origin = point.start
            -- Reject a clock belonging to an older rapid replacement. Small
            -- event-order skew is allowed; absent/stale evidence uses native time.
            if record and record.summonedAt >= point.start-.25 and record.summonedAt <= point.start+1 then
                origin=record.start
            end
            SarychUI.TremorIcon:Draw(point.pulseView,origin,now,"personalResources")
        end
        if point.summoned and not Icons.UpdateRogueSlash(point.flash,now-point.summoned,.8) then
            point.summoned=nil
        end
        local cc = SarychUI.modules.cc
        if cc and cc.UpdateTimerText then
            -- Font sizing follows the 22-unit visible circle, not the 37-unit
            -- layout cell. Keep CC's personal-resource filters and settings.
            cc:UpdateTimerText(point.timer,point.finish-now,point.duration,point.cooldown,false,
                point.timerBelow and LIFETIME_TEXT or nil)
        else point.timer:Hide() end
    end
end
Update = function(animate)
    if not bar then return end
    local now = GetTime()
    wipe(bar.points)
    for _,point in ipairs(bar.pool) do
        local have,name,start,duration,icon = GetTotemInfo(point.slot)
        local valid = have and have ~= 0 and type(start)=="number" and type(duration)=="number"
            and start==start and duration==duration and start>=0 and duration>0
            and start<math.huge and duration<math.huge and start+duration>now
        if valid then
            local summoned = point.start~=start or point.name~=name or point.iconKey~=icon
            if summoned then
                -- One event may expose several slots from Call of the Elements.
                -- Later duplicate events must not restart any of those bursts.
                point.summoned=animate and bar:IsVisible() and now or nil
                if not point.summoned then point.flash:SetAlpha(0) end
            end
            -- Same native circular crop as tracked portrait auras. A later
            -- SetTexture would restore square corners, so update through this
            -- API only when the underlying spell icon changes.
            if point.iconKey~=icon then SetPortraitToTexture(point.icon,icon) end
            point.name,point.iconKey=name,icon
            local wasPeriodic=point.pulseTracker~=nil
            point.pulseTracker=PulseTracker(name)
            local periodic=point.pulseTracker~=nil
            PulseMode(point,periodic)
            if point.start~=start or point.duration~=duration or wasPeriodic~=periodic then
                point.start,point.duration,point.finish=start,duration,start+duration
                if not periodic then point.cooldown:SetCooldown(start,duration) end
            end
            point:Show()
            bar.points[#bar.points+1]=point
        else Clear(point) end
    end
    Layout()
    if bar:IsVisible() and #bar.points>0 then bar:SetScript("OnUpdate",Tick); Tick(bar)
    else bar:SetScript("OnUpdate",nil) end
end
local function Ensure()
    if bar or not _G.SarychUIPlayerPlate then return end
    bar=CreateFrame("Frame","SarychUIPlayerNativeTotems",SarychUIPlayerPlate)
    module._nativeTotemBar=bar
    bar:Hide(); bar:EnableMouse(false); bar.pool={}; bar.points={}
    for i=1,4 do
        local point=CreateFrame("Frame",nil,bar)
        point.slot=order[i]; point:SetSize(SIZE,SIZE); point:EnableMouse(false)
        point.background=point:CreateTexture(nil,"BACKGROUND")
        SetPortraitToTexture(point.background,[[Interface\Buttons\WHITE8x8]])
        point.background:SetVertexColor(0,0,0,.6)
        point.background:SetSize(22,22)
        point.background:SetPoint("CENTER",point,"CENTER",0,0)
        point.icon=point:CreateTexture(nil,"ARTWORK")
        point.icon:SetSize(22,22); point.icon:SetPoint("CENTER",point,"CENTER",0,0)
        Icons.CreateCooldown(point,22,false)
        -- Like DK runes: decoration below the swipe/ray, numbers above both.
        point.borderHost=CreateFrame("Frame",nil,point)
        point.borderHost:SetAllPoints(); point.borderHost:EnableMouse(false)
        point.borderHost:SetFrameLevel(point:GetFrameLevel()+3)
        point.border=point.borderHost:CreateTexture(nil,"OVERLAY",nil,0)
        point.border:SetTexture(BORDER)
        point.border:SetTexCoord(0,40/64,0,40/64)
        point.border:SetSize(SURROUND_SIZE,SURROUND_SIZE)
        point.border:SetPoint("CENTER",point,"CENTER",0,0)
        point.flash=point.textHost:CreateTexture(nil,"ARTWORK",nil,0)
        point.flash:SetTexture(art.texture)
        point.flash:SetSize(62,62); point.flash:SetPoint("CENTER",point,"CENTER",0,0)
        -- Vertex tint alone cannot turn red pixels blue. Desaturate first;
        -- additive blending keeps the circular burst luminous and translucent.
        point.flash:SetDesaturated(true)
        point.flash:SetVertexColor(.35,.85,1)
        point.flash:SetBlendMode("ADD")
        bar.pool[i]=point
        Clear(point)
    end
    bar:SetScript("OnHide",Suspend)
    bar:SetScript("OnShow",function() Update() end)
end
local function OnEvent(_,event,unit)
    if event:match("^UNIT_") and unit~="player" then return end
    if event=="PLAYER_TOTEM_UPDATE" and Eligible() then Update(true)
    else module:RefreshNativeTotems() end
end
function module:DisableNativeTotems()
    PulseConsumers(false)
    if not bar then return end
    Suspend(); wipe(bar.points)
    bar:UnregisterAllEvents(); bar:SetScript("OnEvent",nil); bar:Hide()
end
function module:RefreshNativeTotems()
    local timerScale = self:Num("plate","nativeTotemTimerScale",1.6)
    if timerScale~=timerScale then timerScale=1.6 end
    LIFETIME_TEXT.fontSizeMultiplier=math.max(.5,math.min(2,timerScale))
    if not self:NativeTotemsEnabled() then self:DisableNativeTotems(); return end
    Ensure(); if not bar then return end
    PulseConsumers(true)
    if not bar:GetScript("OnEvent") then
        for _,event in ipairs({"PLAYER_TOTEM_UPDATE","PLAYER_ENTERING_WORLD",
            "PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST","UNIT_ENTERED_VEHICLE","UNIT_EXITED_VEHICLE",
            "UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do bar:RegisterEvent(event) end
        bar:SetScript("OnEvent",OnEvent)
    end
    if Eligible() then bar:Show(); Update() else bar:Hide() end
end
