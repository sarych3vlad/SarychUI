local E, L, V, P, G = unpack(_G.SarychUI_ElvUI_NamePlates)
local NP = E:GetModule("NamePlates")
local LSM = E.Libs.LSM
local Combo = SarychUI.ComboPointRow
local Icons = SarychUI.ResourceIcons
local WHITE = [[Interface\Buttons\WHITE8x8]]
local artFields={spacing="artSpacing",xOffset="artXOffset",yOffset="artYOffset"}
local function SettingKey(db,key)
    return db.style=="sarych" and artFields[key] or key
end
function NP:GetCPointOption(key)
    local db=self.db.units.TARGET.comboPoints
    key=SettingKey(db,key)
    local value=db[key]
    if value==nil then value=P.nameplates.units.TARGET.comboPoints[key] end
    return value
end
function NP:SetCPointOption(key,value)
    local db=self.db.units.TARGET.comboPoints
    db[SettingKey(db,key)]=value
end
function NP:ResetCPointOptions()
    local db=self.db.units.TARGET.comboPoints
    local defaults=P.nameplates.units.TARGET.comboPoints
    -- Restore both geometries, retaining the selected style and master switch.
    for _,key in ipairs({"width","height","spacing","xOffset","yOffset",
        "artAnchor","artScale","artSpacing","artXOffset","artYOffset"}) do db[key]=defaults[key] end
end


local function Allowed(self,frame)
    return self.db.units.TARGET.comboPoints.enable and Combo.Eligible()
        and frame.UnitType~="FRIENDLY_PLAYER" and frame.UnitType~="FRIENDLY_NPC"
end
local ClearBar
local function Clear(frame)
    if frame.CPoints then ClearBar(frame.CPoints) end
end
local function FinishDetached(bar)
    local detached=bar.detached
    if not detached then return end
    bar.detached=nil
    local owner=bar.owner
    if owner._departingCPoints==bar then owner._departingCPoints=nil end
    owner._spareCPoints=bar
    -- Inherited native-root hiding must not resurrect a pooled row on reuse.
    bar:Hide()
end
local function ScreenCenter(frame)
    local x,y=frame:GetCenter()
    if x and y then local scale=frame:GetEffectiveScale();return x*scale,y*scale end
end
local function Anchor(self,frame)
    local unit=self.db.units[frame.UnitType]
    local shown=(unit and unit.health.enable) or (frame.isTarget and self.db.alwaysShowTargetHealth)
    return shown and frame.Health or frame
end
local function LayoutArt(self,frame)
    local bar=frame.CPoints
    if not bar.art then return end
    bar.artSettings=bar.artSettings or {}
    local cfg=bar.artSettings
    cfg.comboAnchor=self:GetCPointOption("artAnchor");cfg.comboY=self:GetCPointOption("artYOffset")
    cfg.comboX=self:GetCPointOption("artXOffset");cfg.comboSpacing=self:GetCPointOption("artSpacing");cfg.comboScale=self:GetCPointOption("artScale")
    Combo.Layout(bar.art,Anchor(self,frame),cfg)
end
-- Size and opacity have independent clocks: ending/reversing either transition
-- must not cancel the other. The art row keeps its own gain/spend OnUpdate.
local TransitionUpdate
local function UpdateDriver(bar)
    bar:SetScript("OnUpdate",(bar.detached or bar.fadeTo or bar.scaleTo) and TransitionUpdate or nil)
end
local function ResetFade(bar)
    bar.fadeTo,bar.fadeFrom,bar.fadeElapsed=nil,nil,nil
    bar:SetAlpha(1)
    UpdateDriver(bar)
end
local function ResetScale(bar)
    bar.scaleTo,bar.scaleFrom,bar.scaleElapsed=nil,nil,nil
end
ClearBar=function(bar)
    bar:Hide();bar.guid=nil
    FinishDetached(bar);ResetScale(bar);ResetFade(bar)
    for i=1,5 do bar[i]:Hide() end
    if bar.art then bar.art:Hide();Combo.BindNameplate(bar.art,nil);Combo.Reset(bar.art) end
end
TransitionUpdate=function(bar,elapsed)
    local frame=bar.owner
    if not Allowed(NP,frame) or (frame.guid and frame.guid~=bar.guid) then ClearBar(bar);return end
    local detached=bar.detached
    if detached then
        if not detached.root:IsVisible() or SarychUI:GetNameplateMode()~="elvui"
            or bar.modern~=(NP.db.units.TARGET.comboPoints.style=="sarych")
            or (bar.modern and not bar.art:IsShown()) then ClearBar(bar);return end
        -- Like Classic, the native host moves the row. ElvUI's visual frame
        -- is neither its parent nor its exit anchor.
    end
    if bar.scaleTo then
        bar.scaleElapsed=bar.scaleElapsed+elapsed
        -- Match ElvUI HealthBar's .2s size animation, including threat changes.
        bar:SetScale(Icons.Alpha(bar.scaleElapsed,0,.2,bar.scaleFrom,bar.scaleTo))
        LayoutArt(NP,frame)
        if bar.scaleElapsed>=.2 then ResetScale(bar) end
    end
    if bar.fadeTo then
        bar.fadeElapsed=bar.fadeElapsed+elapsed
        local duration=bar.fadeTo==0 and .5 or .57
        bar:SetAlpha(Icons.Alpha(bar.fadeElapsed,0,duration,bar.fadeFrom,bar.fadeTo))
        if bar.fadeElapsed>=duration then
            local hiding=bar.fadeTo==0
            bar.fadeTo,bar.fadeFrom,bar.fadeElapsed=nil,nil,nil
            if hiding then ClearBar(bar);return end
        end
    end
    UpdateDriver(bar)
end
local function Fade(bar,to,fresh)
    if fresh then ResetFade(bar);bar:SetAlpha(0) end
    if bar.fadeTo==to then return end
    local from=bar:GetAlpha()
    if from==to then
        if to==0 then ClearBar(bar) else ResetFade(bar) end
        return
    end
    bar.fadeFrom,bar.fadeTo,bar.fadeElapsed=from,to,0
    UpdateDriver(bar)
end
-- Release the row before ElvUI shrinks, lowers or rebuilds the old target.
-- Keep the same native parent, as Classic does; swap only the active reference
-- so engine Hide/Configure calls cannot touch the outgoing animation.
-- Each native plate owns at most two rows, reused on subsequent selections.
function NP:Detach_CPoints(frame)
    local bar=frame.CPoints
    if not bar or not bar:IsVisible() or not Allowed(self,frame) then return end
    if bar.modern and (not bar.art or not bar.art:IsVisible()) then return end
    if frame.guid and frame.guid~=bar.guid then return end
    local x,y=ScreenCenter(bar)
    local root=frame:GetParent()
    local rootX,rootY=ScreenCenter(root)
    local artX,artY
    if bar.modern then artX,artY=ScreenCenter(bar.art) end
    if frame._departingCPoints then ClearBar(frame._departingCPoints) end
    local spare=frame._spareCPoints or self:Construct_CPoints(frame,true)
    frame._spareCPoints=nil
    local scale=bar:GetEffectiveScale()
    frame.CPoints=spare;frame._departingCPoints=bar
    ResetScale(bar)
    -- Missing native coordinates must not turn a target loss into Clear/Hide.
    -- The existing anchor can continue to position this native-owned row.
    if x and rootX then
        bar:ClearAllPoints();bar:SetPoint("CENTER",root,"CENTER",(x-rootX)/scale,(y-rootY)/scale)
    end
    bar.detached={root=root}
    if bar.modern then
        if x and artX then
            local artScale=bar.art:GetEffectiveScale()
            bar.art:ClearAllPoints();bar.art:SetPoint("CENTER",bar,"CENTER",(artX-x)/artScale,(artY-y)/artScale)
        end
        Combo.DismissNameplate(bar.art)
    else
        -- A spend already in flight keeps its remaining time and opacity.
        Fade(bar,0)
    end
    UpdateDriver(bar)
end
local function Reattach(frame)
    local bar=frame._departingCPoints
    if not bar then return end
    if bar.guid~=UnitGUID("target") or bar.modern~=(NP.db.units.TARGET.comboPoints.style=="sarych") then
        ClearBar(bar);return
    end
    local spare=frame.CPoints
    ClearBar(spare);frame._spareCPoints=spare
    frame._departingCPoints=nil;bar.detached=nil;frame.CPoints=bar
    UpdateDriver(bar)
end
local function Paint(self,point,index)
    -- The fill has its own ARTWORK region, independent of StyleFrame's
    -- background and border decorations. Restore all of its render state.
    local colors=self.db.colors and self.db.colors.comboPoints
    local defaults=P.nameplates and P.nameplates.colors and P.nameplates.colors.comboPoints
    local color=(colors and colors[index]) or (defaults and defaults[index]) or {r=1,g=.8,b=0}
    local texture=LSM:Fetch("statusbar",self.db.statusbar)
    local fill=point.fill
    if not fill:SetTexture(texture or WHITE) then fill:SetTexture(WHITE) end
    fill:SetTexCoord(0,1,0,1);fill:SetVertexColor(color.r or 1,color.g or .8,color.b or 0,1)
    fill:SetAlpha(1);fill:Show()
end
function NP:Configure_CPointsScale(frame,scale,noPlayAnimation)
    local bar=frame.CPoints
    if not bar then return end
    scale=Icons.Bounded(scale,1,.1,10)*frame:GetScale()
    if noPlayAnimation or not bar:IsVisible() or (bar.modern and not bar.art:IsVisible()) then
        ResetScale(bar)
        bar:SetScale(scale)
    elseif bar.scaleTo~=scale then
        local from=bar:GetScale()
        if from==scale then ResetScale(bar)
        else bar.scaleFrom,bar.scaleTo,bar.scaleElapsed=from,scale,0 end
    end
    LayoutArt(self,frame)
    UpdateDriver(bar)
end
function NP:Configure_CPoints(frame)
    local bar=frame.CPoints
    if not bar then return end
    if not Allowed(self,frame) then Clear(frame);return end
    -- Stay above the active ElvUI artwork without inheriting its later level
    -- reduction: the retiring sibling is no longer configured through frame.
    local level=frame:GetFrameLevel()+10
    if bar:GetFrameLevel()~=level then bar:SetFrameLevel(level) end
    local db=self.db.units.TARGET.comboPoints
    local modern=db.style=="sarych"
    if bar.modern~=modern then
        Clear(frame);bar.modern=modern
    end
    bar:ClearAllPoints()
    bar:SetPoint("CENTER",Anchor(self,frame),"BOTTOM",db.xOffset or 0,db.yOffset or 0)
    local width=Icons.Bounded(db.width,8,4,30)
    local height=Icons.Bounded(db.height,4,4,30)
    local spacing=Icons.Bounded(db.spacing,5,0,20)
    bar:SetSize(width*5+spacing*4,height)
    if modern and not bar.art then
        bar.art=Combo.Create(bar)
        bar.art.hideWhenEmpty=true
    end
    for i=1,5 do
        local point=bar[i]
        point:SetSize(width,height)
        point:ClearAllPoints();point:SetPoint("LEFT",bar,"LEFT",(i-1)*(width+spacing),0)
        Paint(self,point,i)
        if modern then point:Hide() end
    end
    if not modern and bar.art then bar.art:Hide();Combo.Reset(bar.art) end
    self:Configure_CPointsScale(frame,frame.currentScale or 1)
end
function NP:Update_CPoints(frame)
    if not frame.CPoints then return end
    if not Allowed(self,frame) then Clear(frame);return end
    -- Combo events can arrive before ElvUI's per-frame target-state pass.
    -- Never paint the new target's count/GUID into the still-selected old plate.
    if frame.isTarget and frame.guid and frame.guid~=UnitGUID("target") then
        self:Detach_CPoints(frame);Clear(frame);return
    end
    if frame.isTarget then Reattach(frame) end
    local bar=frame.CPoints
    if not frame.isTarget then
        if self.db.units.TARGET.comboPoints.style=="sarych" and bar.modern
            and bar.art and bar.art:IsVisible() and (not frame.guid or frame.guid==bar.guid) then
            Combo.DismissNameplate(bar.art)
        elseif self.db.units.TARGET.comboPoints.style~="sarych" and bar.modern==false
            and bar:IsVisible() and (not frame.guid or frame.guid==bar.guid) then
            Fade(bar,0)
        else Clear(frame) end
        return
    end
    -- Configure before Show even for a recycled frame of the same UnitType.
    self:Configure_CPoints(frame)
    local guid=UnitGUID("target")
    local fresh=bar.guid~=guid or not bar:IsShown() or (bar.modern and bar.art and not bar.art:IsVisible())
    bar.guid=guid
    local count=Combo.Count()
    if bar.modern then
        if count>0 or (bar.art.count and bar.art.count>0) or bar.art:GetScript("OnUpdate") then
            bar:Show();Combo.ShowNameplate(bar.art,count,fresh,true)
        else Clear(frame) end
    elseif count>0 then
        for i=1,5 do if i<=count then bar[i]:Show() else bar[i]:Hide() end end
        bar:Show()
        Fade(bar,1,fresh)
    elseif bar:IsVisible() and not fresh then
        Fade(bar,0)
    else Clear(frame) end
    if bar.modern and bar.art then Combo.BindNameplate(bar.art,frame:GetParent()) end
end
function NP:Construct_CPoints(parent,spare)
    local root=parent:GetParent()
    local bar=CreateFrame("Frame",not spare and (parent:GetName() or "ENP").."ComboPoints" or nil,root)
    bar.owner=parent
    bar:SetFrameLevel(root:GetFrameLevel()+10)
    bar:Hide();bar:EnableMouse(false)
    for i=1,5 do
        local point=CreateFrame("Frame",not spare and "$parentComboPoint"..i or nil,bar)
        point:EnableMouse(false);point:Hide()
        self:StyleFrame(point,true)
        point.fill=point:CreateTexture(nil,"ARTWORK",nil,0)
        point.fill:SetAllPoints(point)
        bar[i]=point
    end
    bar:SetScript("OnHide",function(self)
        FinishDetached(self)
        ResetScale(self)
        ResetFade(self)
        self.guid=nil
        if self.art then Combo.Reset(self.art);self.art:Hide();Combo.BindNameplate(self.art,nil) end
    end)
    if not parent._suiComboHideHook then
        parent._suiComboHideHook=true
        parent:HookScript("OnHide",function() Clear(parent) end)
    end
    return bar
end
