-- Retail RuneFrame art/timings on WotLK's six individually typed runes.
-- See notes/personal-resource-runes.md for atlas, XML and intentional differences.
local module = SarychUI.modules.player_resources
local Icons, atlas = SarychUI.ResourceIcons, module.NativeRuneAtlas
local Alpha = Icons.Alpha
local TEXTURE = [[Interface\AddOns\SarychUI\media\unitframelayers\uideathknightrunes2x.blp]]
local types = {"blood","unholy","frost","default"}
local order = {1,2,5,6,3,4} -- WotLK blood/frost/unholy pairs, stable through death conversions.
local bar

function module:NativeRunesSupported() return self.PLAYER_CLASS == "DEATHKNIGHT" end
function module:NativeRunesEnabled()
    return self:ClassResourcesEnabled() and self:NativeRunesSupported() and self:Flag("plate","showNativeRunes",false)
end
function module:NativeRunesMaxScale()
    return Icons.MaxScale(_G.SarychUIPlayerPlate or UIParent,2)
end
local function Eligible()
    return module:NativeRunesEnabled() and not UnitIsDeadOrGhost("player")
        and not (UnitInVehicle and UnitInVehicle("player"))
        and not (UnitHasVehicleUI and UnitHasVehicleUI("player"))
end

local colored = {active="skullactive",grad="skullgrad",lines="skulllines",mid="skullmid",
    eyes="eyes",glow="filledglwa",glow2="filledglwb",smoke="smoke",ring="levelbar",
    spendLines="skulllines",spendGlow="filledglwb"}
local function SetArt(point)
    local kind = types[GetRuneType(point.id)] or "default"
    if point.kind == kind then return end
    point.kind = kind
    for key,suffix in pairs(colored) do Icons.SetSprite(point[key],atlas[kind.."-"..suffix],1024,512) end
    point.flipbook = atlas[kind.."deplete"]
end

local function Rest(point)
    point.bgActive:SetAlpha(point.ready and 1 or 0)
    point.bgInactive:SetAlpha(point.ready and 0 or 1)
    point.active:SetAlpha(point.ready and 1 or 0)
    point.inactive:SetAlpha(point.ready and 0 or .4)
    for _,key in ipairs({"grad","lines","mid","eyes","glow","glow2","smoke",
        "spendInactive","spendLines","spendGlow","deplete"}) do point[key]:SetAlpha(0) end
    point.smoke:SetPoint("CENTER",point.art,"CENTER",0,-4)
    point.ring:SetAlpha(point.ready and 0 or 1)
end

local function Paint(point,now)
    Rest(point)
    local cc = SarychUI.modules.cc
    if cc and cc.UpdateTimerText and not point.ready and point.finish then
        cc:UpdateTimerText(point.timer,point.finish-now,point.duration,point.cooldown,false)
    else point.timer:Hide() end
    local running = false
    if not point.ready and point.finish and now < point.finish then
        running = true
        local t = math.max(0,(now-point.start)/point.duration)*8
        point.grad:SetAlpha(Alpha(t,.86,3.18,0,.3))
        point.lines:SetAlpha(t<4 and Alpha(t,.86,3.18,0,.16) or Alpha(t,4,2.83,.16,.3))
        if now>=point.finish-.67 then point.ending=point.finish-.67 end
    end
    if point.ending then
        local t=now-point.ending
        if t>=1.64 then point.ending=nil else
            running=true
            point.mid:SetAlpha(t<.77 and Alpha(t,0,.47,0,1) or Alpha(t,.77,.4,1,0))
            point.eyes:SetAlpha(t<1.14 and Alpha(t,.24,.43,0,1) or Alpha(t,1.14,.5,1,0))
            point.smoke:SetAlpha(t<.83 and Alpha(t,.34,.5,0,1) or Alpha(t,.83,.2,1,0))
            point.smoke:SetPoint("CENTER",point.art,"CENTER",0,-4+Alpha(t,.34,.7,0,12))
            if t>=.67 then
                point.lines:SetAlpha(Alpha(t,.67,.17,1,0))
                point.grad:SetAlpha(0); point.inactive:SetAlpha(0)
                point.bgActive:SetAlpha(1); point.bgInactive:SetAlpha(0)
                point.glow:SetAlpha(Alpha(t,.84,.23,1,0))
                point.glow2:SetAlpha(Alpha(t,1,.17,1,0))
                point.active:SetAlpha(t>=.77 and 1 or 0)
            end
        end
    end
    if point.spent then
        local t=now-point.spent
        if t>=1.1 then point.spent=nil else
            running=true
            local box=point.flipbook
            Icons.Flipbook(point.deplete,box[1],box[2],40,72,6,23,t,1024,512)
            point.deplete:SetAlpha(t<1 and Alpha(t,0,.1,0,1) or Alpha(t,1,.1,1,0))
            point.spendInactive:SetAlpha(t<1 and Alpha(t,0,.67,1,.4) or Alpha(t,1,.1,.4,0))
            point.spendLines:SetAlpha(Alpha(t,.4,.43,1,0))
            point.spendGlow:SetAlpha(Alpha(t,0,.4,1,0))
        end
    end
    return running
end

local function Read(point,animate)
    local start,duration,ready=GetRuneCooldown(point.id)
    local valid=type(start)=="number" and type(duration)=="number" and start==start and duration==duration
        and start<math.huge and duration<math.huge and duration>=0
    ready=ready==true or ready==1
    local finish=valid and duration>0 and start+duration or nil
    local changed=point.start~=start or point.duration~=duration or point.ready~=ready
    if animate and point.ready==true and not ready then point.spent=GetTime() end
    if changed then
        if not ready then point.ending=nil end
        point.start,point.duration,point.finish,point.ready=start,duration,finish,ready
        point.expired=nil
        if finish and not ready then
            point.cooldown:SetCooldown(start,duration); point.cooldown:Show()
        else point.cooldown:Clear() end
    end
    SetArt(point)
end

local function Tick(self)
    local now,running=GetTime(),false
    for _,point in ipairs(self.points) do
        -- Re-read once at expiry; normal changes arrive through RUNE_POWER_UPDATE.
        if not point.ready and point.finish and now>=point.finish and not point.expired then
            Read(point,false); point.expired=true
            if not point.ready then point.ending=nil; point.cooldown:Hide() end
        end
        running=Paint(point,now) or running
    end
    if not running then self:SetScript("OnUpdate",nil) end
end
local function Update(animate)
    if not bar then return end
    for _,point in ipairs(bar.points) do Read(point,animate and bar:IsVisible()) end
    bar:SetScript("OnUpdate",Tick)
    Tick(bar)
    if not bar:IsVisible() then bar:SetScript("OnUpdate",nil) end
end
local function Suspend()
    bar:SetScript("OnUpdate",nil)
    for _,point in ipairs(bar.points) do
        point.spent,point.ending=nil,nil
        point.cooldown:Clear(); point.timer:Hide(); Rest(point)
    end
end
local function Ensure()
    if bar or not _G.SarychUIPlayerPlate then return end
    bar=CreateFrame("Frame","SarychUIPlayerNativeRunes",SarychUIPlayerPlate)
    module._nativeRuneBar=bar
    bar:Hide(); bar:EnableMouse(false); bar.points={}
    for _,id in ipairs(order) do
        local p=CreateFrame("Frame",nil,bar)
        p.id=id; p:SetSize(24,24); p:EnableMouse(false)
        p.art=CreateFrame("Frame",nil,p); p.art:SetAllPoints(); p.art:EnableMouse(false)
        p.art:SetFrameLevel(p:GetFrameLevel()+2)
        p.spend=CreateFrame("Frame",nil,p); p.spend:SetAllPoints(); p.spend:EnableMouse(false)
        p.spend:SetFrameLevel(p:GetFrameLevel()+3)
        local function Sprite(key,host,layer,box,y)
            local t=host:CreateTexture(nil,layer); p[key]=t
            t:SetTexture(TEXTURE); t:SetPoint("CENTER",host,"CENTER",0,y or 0)
            if box then Icons.SetSprite(t,atlas[box],1024,512) end
        end
        Sprite("shadow",p,"BACKGROUND","bgshadow",-3)
        Sprite("bgInactive",p,"BORDER","bgdis"); Sprite("bgActive",p,"BORDER","bgactive")
        Sprite("ring",p,"ARTWORK")
        -- Same circular atlas and continuous yellow ray as tracked portrait auras.
        Icons.CreateCooldown(p,20,false)
        Sprite("inactive",p.art,"BACKGROUND","skulldis")
        for _,key in ipairs({"grad","lines","active","mid","eyes","glow","glow2","smoke"}) do
            Sprite(key,p.art,(key=="glow" or key=="glow2" or key=="smoke") and "OVERLAY" or "ARTWORK",nil,
                key=="eyes" and 1 or key=="smoke" and -4 or 0)
        end
        Sprite("spendInactive",p.spend,"ARTWORK","skulldis")
        Sprite("spendLines",p.spend,"ARTWORK"); Sprite("spendGlow",p.spend,"OVERLAY")
        Sprite("deplete",p.spend,"OVERLAY",nil,10); p.deplete:SetSize(20,36)
        bar.points[#bar.points+1]=p
    end
    bar:SetScript("OnHide",Suspend)
    bar:SetScript("OnShow",function()
        for _,p in ipairs(bar.points) do p.ready=nil end
        Update(false)
    end)
end
local function OnEvent(_,event)
    if not module:NativeRunesEnabled() then module:RefreshNativeRunes(); return end
    if event=="RUNE_POWER_UPDATE" or event=="RUNE_TYPE_UPDATE" then Update(true)
    else module:RefreshNativeRunes() end
end
function module:DisableNativeRunes()
    if not bar then return end
    Suspend(); bar:UnregisterAllEvents(); bar:SetScript("OnEvent",nil); bar:Hide()
    for _,p in ipairs(bar.points) do p.ready=nil end
end
function module:RefreshNativeRunes()
    if not self:NativeRunesEnabled() then self:DisableNativeRunes(); return end
    Ensure(); if not bar then return end
    Icons.Layout(bar,self:Sub("plate") or {},"nativeRune",24,.85,"BOTTOM",1,0)
    if not bar:GetScript("OnEvent") then
        for _,event in ipairs({"RUNE_POWER_UPDATE","RUNE_TYPE_UPDATE","PLAYER_ENTERING_WORLD",
            "PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST","UNIT_ENTERED_VEHICLE","UNIT_EXITED_VEHICLE",
            "UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do bar:RegisterEvent(event) end
        bar:SetScript("OnEvent",OnEvent)
    end
    if Eligible() then bar:Show(); Update(false) else bar:Hide() end
end
