-- Legion 7.3.0 / 24920 presentation on the existing native plate lifecycle.
-- Native bars remain data sources; no replacement unit-token or WorldFrame scan.
local SUI = SarychUI
local module = SUI:GetModule("health_indicators")
local MEDIA = [[Interface\AddOns\SarychUI\media\components\modules\nameplates\legion\]]
local BLANK = [[Interface\Buttons\WHITE8X8]]
local states, serial = {}, 0
local fallbackUnits = {"target","mouseover","focus"}
-- Normal plate at horizontal/vertical scale 1; font family is resolution-dependent.
local defaults = {width=86, healthHeight=4, castHeight=8, scale=1,
    classHealth=true, limitNameWidth=true, expandTargetName=true, nameAlignment="CENTER"}

local function PhysicalHeight()
    if GetPhysicalScreenSize then
        local _,height=GetPhysicalScreenSize()
        if height and height>0 then return height end
    end
    -- GetScreenHeight is in logical UI coordinates on 3.3.5, not physical pixels.
    return tonumber(((GetCVar and GetCVar("gxResolution")) or ""):match("[xX](%d+)")) or 1440
end

function module:GetLegionConfig()
    local db = SUI:GetModuleProfile("health_indicators")
    db.legion = db.legion or {}
    -- Name sizing is always automatic; obsolete manual fields are ignored.
    for key, value in pairs(defaults) do if db.legion[key] == nil then db.legion[key] = value end end
    local cfg=db.legion
    if not cfg.nameLayoutDefaultsVersion then
        -- Apply the requested starting layout once to existing Legion profiles.
        -- Subsequent edits remain intact when changing modes or reloading.
        cfg.limitNameWidth=true;cfg.nameAlignment="CENTER";cfg.expandTargetName=true
        cfg.nameLayoutDefaultsVersion=1
    end
    return cfg
end

function module:GetLegionNameSize(cfg)
    local fixed=PhysicalHeight()<=1200
    return fixed and 14 or 9,fixed
end

function module:GetLegionTextMetrics(name,cfg,preview)
    local size,fixed=self:GetLegionNameSize(cfg)
    -- Keep resolution-dependent base metrics; inherit the visual wrapper scale
    -- exactly once, like health, cast bars and auras. This is intentional even
    -- for the original non-fixed Legion font that ignored parent scale.
    if fixed then
        local pixel=768/PhysicalHeight()
        return size*pixel,pixel
    end
    return size,.64
end

-- ElvUI Include Name uses font size + upward offset + 2. Also contain
-- Legion's explicit 1.2-line-height name box at larger fixed font sizes.
function module:GetLegionNamePadding(cfg)
    local size=self:GetLegionTextMetrics(nil,cfg)
    return math.max(size+4+2,size*1.2+4)
end

-- Distance's existing size control remains a relative adjustment: 12 matches
-- the Legion name. Resolve against the label's own parent (including icons).
function module:GetLegionDistanceMetrics(label,size,preview)
    local nameSize=self:GetLegionTextMetrics(label,nil,preview)
    local factor=nameSize/12
    return (tonumber(size) or 12)*factor,factor
end

function module:GetLegionAuraScale()
    -- Original Legion aura artwork is 18x12; the shared player icon is 28x18.76.
    -- The plate wrapper already contributes cfg.scale: do not multiply it twice.
    return (18/28)*(self:GetLegionConfig().width/86)
end

function module:AnchorLegionAuras(plate,container,slot,x,y,previewStack)
    if SUI:GetNameplateMode()~="legion" or plate._suiPetIconAnchor then return false end
    local s=plate._suiLegion
    local health=s and s.health or plate.health
    local name=s and s.art.regions[7] or plate.nameFs
    local anchor=slot=="center" and name or health
    if not container or not anchor then return false end
    container._suiLegionAuraX,container._suiLegionAuraY=x,y
    local layout=SUI.PlatesAurasElvUI
    container:ClearAllPoints()
    if slot=="center" then
        -- Solve the stack from the player's bottom, rather than adding the old
        -- Classic empty-row lift. This leaves a small clear gap above the name.
        local parent=name:GetParent()
        local nameScale=parent and parent:GetEffectiveScale() or 1
        local centerScale=container:GetEffectiveScale()
        local player=previewStack and previewStack.player or plate.playerFrame
        local occupied=previewStack and previewStack.visible
        if not previewStack then
            occupied=layout and layout.HasVisiblePlayerIcons and layout.HasVisiblePlayerIcons(plate)
                and not (_G.sarPlatesAuras_IsPlayerAltRight and _G.sarPlatesAuras_IsPlayerAltRight())
        end
        local offset=previewStack and previewStack.offsetY or _G.PlayerOffsetY or -7
        local clearance=3*nameScale
        if player and occupied then clearance=clearance+(player:GetHeight()-offset)*player:GetEffectiveScale() end
        local baseY=previewStack and previewStack.centerY or _G.CentrY or 47
        local offset = clearance/centerScale+baseY-47
        if layout and layout.AboveComboY then offset=layout.AboveComboY(container,plate,anchor,"BOTTOM","TOP",offset) end
        container:SetPoint("BOTTOM",anchor,"TOP",x or 0,offset)
    else
        container:SetPoint("LEFT",anchor,"RIGHT",x or 0,(y or -10)+10)
    end
    return true
end

function module:ApplyLegionNameFont(name,cfg,preview)
    local size,shadow=self:GetLegionTextMetrics(name,cfg,preview)
    local path,current,flags=name:GetFont()
    path=path or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    local wantedFlags=""
    if not current or math.abs(current-size)>.001 or flags~=wantedFlags then name:SetFont(path,size,wantedFlags) end
    if name.SetShadowOffset and name._suiLegionShadow~=shadow then
        name:SetShadowOffset(shadow,-shadow)
        if name.SetShadowColor then name:SetShadowColor(0,0,0,1) end
        name._suiLegionShadow=shadow
    end
end

local function Background(parent, bar)
    local bg = parent:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture(BLANK); bg:SetVertexColor(.2,.2,.2,.85); bg:SetAllPoints(bar)
    return bg
end

local function Outline(bar)
    if bar.legionEdges then return end
    bar.legionEdges = {}
    for _, size in ipairs({2,1.5,1}) do
        for _, side in ipairs({"LEFT","RIGHT","TOP","BOTTOM"}) do
            local edge=bar:CreateTexture(nil,"BACKGROUND",nil,-8)
            edge:SetTexture(BLANK);edge:SetVertexColor(0,0,0,.8/3)
            if side=="LEFT" then
                edge:SetWidth(size);edge:SetPoint("TOPRIGHT",bar,"TOPLEFT",0,size);edge:SetPoint("BOTTOMRIGHT",bar,"BOTTOMLEFT",0,-size)
            elseif side=="RIGHT" then
                edge:SetWidth(size);edge:SetPoint("TOPLEFT",bar,"TOPRIGHT",0,size);edge:SetPoint("BOTTOMLEFT",bar,"BOTTOMRIGHT",0,-size)
            elseif side=="TOP" then
                edge:SetHeight(size);edge:SetPoint("BOTTOMLEFT",bar,"TOPLEFT",0,0);edge:SetPoint("BOTTOMRIGHT",bar,"TOPRIGHT",0,0)
            else
                edge:SetHeight(size);edge:SetPoint("TOPLEFT",bar,"BOTTOMLEFT",0,0);edge:SetPoint("TOPRIGHT",bar,"BOTTOMRIGHT",0,0)
            end
            bar.legionEdges[#bar.legionEdges+1]=edge
        end
    end
end

local function SetOutline(bar, selected, friendly, tankWarning)
    if bar.legionSelected==selected and bar.legionFriendly==friendly and bar.legionTankWarning==tankWarning then return end
    bar.legionSelected,bar.legionFriendly,bar.legionTankWarning=selected,friendly,tankWarning
    local c=selected and 1 or 0
    local a=selected and (friendly and .35 or .55) or .8
    for _, edge in ipairs(bar.legionEdges) do
        if not selected and tankWarning then edge:SetVertexColor(1,1,0,.6/3)
        else edge:SetVertexColor(c,c,c,a/3) end
    end
end

local function Size(bar,w,h)
    if bar:GetWidth()~=w or bar:GetHeight()~=h then bar:SetSize(w,h);return true end
end

-- Keep the pet's top inside the native hit rectangle. Its size/scale and
-- the reserved gap determine the cast position, not the hidden health bar.
function module:LayoutLegionPetCast(cast,health,visual,icon)
    local relative,relativePoint,y=health,"BOTTOM",-2
    if icon then
        local ratio=icon:GetEffectiveScale()/cast:GetEffectiveScale()
        relative,relativePoint,y=visual,"TOP",-2-(icon:GetHeight()+8)*ratio
    end
    local p,r,rp,x,oldY=cast:GetPoint()
    if p~="TOP" or r~=relative or rp~=relativePoint or x~=0 or oldY~=y then
        cast:ClearAllPoints();cast:SetPoint("TOP",relative,relativePoint,0,y)
    end
end

local function CreateCast(visual,health,s)
    local castOwner=CreateFrame("Frame",nil,visual)
    castOwner:SetAllPoints(visual);castOwner:EnableMouse(false)
    local cast=CreateFrame("StatusBar",nil,castOwner)
    cast:SetPoint("TOP",health,"BOTTOM",0,-2)
    cast:SetStatusBarTexture(MEDIA.."BarFill.tga")
    s.castOwner,s.cast=castOwner,cast
    s.castBackground=Background(cast,cast)
    s.castText=cast:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    s.castText:SetAllPoints(cast)
    s.castText:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",8,"OUTLINE")
    s.castIcon=cast:CreateTexture(nil,"OVERLAY")
    s.castIcon:SetSize(10,10);s.castIcon:SetPoint("CENTER",cast,"LEFT",0,0)
    s.spark=cast:CreateTexture(nil,"OVERLAY")
    s.spark:SetTexture(MEDIA.."CastSpark.tga");s.spark:SetBlendMode("ADD");s.spark:SetSize(16,16)
    s.shield=cast:CreateTexture(nil,"OVERLAY",nil,1)
    s.shield:SetTexture(MEDIA.."Nameplates.tga")
    s.shield:SetTexCoord(96/256,108/256,46/128,60/128)
    s.shield:SetSize(10,12);s.shield:SetPoint("CENTER",cast,"LEFT",0,0)
end

local function LayoutCast(s,cfg)
    Size(s.cast,cfg.width,cfg.castHeight)
    local vertical=math.max(0,math.min(1,cfg.healthHeight/4-1))
    local castFont=8+4*vertical
    if s.castFont~=castFont then
        local fontPath,_,fontFlags=s.castText:GetFont()
        s.castText:SetFont(fontPath,castFont,fontFlags);s.castFont=castFont
        s.castIcon:SetSize(10+5*vertical,10+5*vertical)
        s.shield:SetSize(10+5*vertical,12+6*vertical)
    end
end

-- A text region's LEFT is its layout-box edge, not the glyph edge when a
-- short name is centered/right-aligned inside a limited width. Keep a small
-- shared anchor at the visible text edge for distance and GCD attachments.
local function NameTextEdge(name,offset,create,width)
    local edge=name._suiLegionTextEdge
    if not edge and not create then return end
    local parent=name:GetParent()
    if not edge then
        edge=CreateFrame("Frame",nil,parent)
        edge._suiPlateAura=true;edge:EnableMouse(false);edge:SetSize(1,1)
        name._suiLegionTextEdge=edge
    elseif edge:GetParent()~=parent then edge:SetParent(parent) end
    -- The shared bounds expose both visible text edges, including animation.
    width=math.max(1,width or 1)
    if edge.textWidth~=width then edge:SetWidth(width);edge.textWidth=width end
    if edge.nameOffset~=offset then
        edge:ClearAllPoints();edge:SetPoint("LEFT",name,"LEFT",offset,0)
        edge.nameOffset=offset
    end
end

function module:GetLegionNameAnchor(name)
    return name and (name._suiLegionTextEdge or name)
end

-- Width animation uses the existing visible-plate update loop, with no timer
-- or native text replacement (identity readers continue to see the full name).
function module:LayoutLegionName(state,name,health,cfg,selected,instant)
    self:ApplyLegionNameFont(name,cfg,instant)
    local limited=cfg.limitNameWidth
    if not limited then
        if state.nameLimited~=false then
            name:ClearAllPoints();name:SetPoint("BOTTOM",health,"TOP",0,4)
            name:SetWidth(0);name:SetHeight(0)
            if name.SetJustifyH then name:SetJustifyH("CENTER") end
        end
        state.nameLimited=false;state.nameGoal=nil;state.nameWidth=nil
        NameTextEdge(name,0,false,name:GetStringWidth())
        return
    end
    local text=name:GetText() or ""
    local path,size,flags=name:GetFont()
    if not state.nameMeasure then
        state.nameMeasure=health:CreateFontString(nil,"OVERLAY")
        state.nameMeasure:Hide();state.nameMeasure:SetWidth(0)
    end
    if state.nameText~=text or state.nameFont~=path or state.nameFontSize~=size or state.nameFontFlags~=flags then
        state.nameMeasure:SetFont(path,size,flags);state.nameMeasure:SetText(text)
        state.nameTextWidth=state.nameMeasure:GetStringWidth()
        state.nameFullWidth=state.nameTextWidth+1
        state.nameText,state.nameFont,state.nameFontSize,state.nameFontFlags=text,path,size,flags
    end
    local base=health:GetWidth()
    local goal=selected and cfg.expandTargetName and math.max(base,state.nameFullWidth) or base
    local now=GetTime()
    if not state.nameLimited or instant then state.nameWidth=base;state.nameGoal=nil end
    if state.nameGoal~=goal then
        state.nameFrom=state.nameWidth or base;state.nameStart=now;state.nameGoal=goal
    end
    local t=instant and 1 or math.min(1,math.max(0,(now-state.nameStart)/.18))
    local eased=t*t*(3-2*t)
    local width=state.nameFrom+(goal-state.nameFrom)*eased
    local alignment=cfg.nameAlignment
    if alignment~="CENTER" and alignment~="RIGHT" then alignment="LEFT" end
    -- Center/right justification repositions a truncated prefix whenever the
    -- next glyph fits. Keep the glyph origin left-aligned and move the region
    -- itself; the chosen alignment only positions text shorter than the box.
    local visibleWidth=math.min(width,state.nameTextWidth)
    local empty=math.max(0,width-state.nameTextWidth)
    local offset=alignment=="RIGHT" and empty or alignment=="CENTER" and empty/2 or 0
    local x=(base-width)/2+offset
    local renderWidth=math.min(width,state.nameFullWidth)
    if not state.nameLimited then
        name:ClearAllPoints()
        if name.SetJustifyH then name:SetJustifyH("LEFT") end
    end
    if not state.nameLimited or state.nameX~=x then name:SetPoint("BOTTOMLEFT",health,"TOPLEFT",x,4) end
    if not state.nameLimited or state.nameRenderedWidth~=renderWidth then name:SetWidth(renderWidth) end
    if not state.nameLimited or state.nameHeight~=size*1.2 then name:SetHeight(size*1.2) end
    state.nameRenderedWidth,state.nameHeight=renderWidth,size*1.2
    state.nameWidth,state.nameX,state.nameLimited,state.nameAlignment=width,x,true,alignment
    NameTextEdge(name,0,true,visibleWidth)
end

function module:ClearLegionPreview(root,name)
    local s=root._suiLegionPreviewCast
    if s then s.castOwner:Hide() end
    if root._suiLegionPreviewName then
        name:SetWidth(0);name:SetHeight(0)
        if name.SetJustifyH then name:SetJustifyH("CENTER") end
        root._suiLegionPreviewName.nameLimited=nil
    end
end

-- Shared with options previews. Classic and ElvUI can turn off only this art.
function module:StyleLegionPreview(root, bar, name, level, border, background)
    local cfg=self:GetLegionConfig()
    root:SetScale(cfg.scale)
    bar:SetStatusBarTexture(MEDIA.."BarFill.tga")
    bar:ClearAllPoints();bar:SetPoint("TOP",root,"TOP",0,-self:GetLegionNamePadding(cfg))
    bar:SetSize(cfg.width,cfg.healthHeight)
    Outline(bar)
    for _,edge in ipairs(bar.legionEdges) do edge:Show() end
    background:SetVertexColor(.2,.2,.2,.85);background:Show()
    root._suiLegionPreviewName=root._suiLegionPreviewName or {}
    self:LayoutLegionName(root._suiLegionPreviewName,name,bar,cfg,false,true)
    local s=root._suiLegionPreviewCast
    -- Icon-only samples hide the health artwork, but can keep their castbar.
    if not s then s={};CreateCast(root,bar,s);root._suiLegionPreviewCast=s end
    self:LayoutLegionPetCast(s.cast,bar,root)
    LayoutCast(s,cfg);s.castOwner:Show();s.cast:SetMinMaxValues(0,1);s.cast:SetValue(.6)
    s.cast:SetStatusBarColor(1,.7,0)
    local spell,rank,icon
    if GetSpellInfo then spell,rank,icon=GetSpellInfo(133) end
    s.castText:SetText(spell or SUI:T("ui.nameplates.legion_preview_cast"))
    s.castIcon:SetTexture(icon or "Interface\\Icons\\Spell_Fire_FlameBolt");s.castIcon:Show();s.shield:Hide()
    s.spark:ClearAllPoints();s.spark:SetPoint("CENTER",s.cast,"LEFT",cfg.width*.6,0)
    name:Show();level:Hide();border:Hide()
end

local function Capture(region)
    local saved={alpha=region:GetAlpha(),points={}}
    for i=1,region:GetNumPoints() do saved.points[i]={region:GetPoint(i)} end
    if region.GetJustifyH then saved.justifyH=region:GetJustifyH() end
    if region.GetFont then
        saved.font={region:GetFont()}
        if region.GetShadowOffset then saved.shadow={region:GetShadowOffset()} end
        if region.GetShadowColor then saved.shadowColor={region:GetShadowColor()} end
    end
    if region.GetWidth then saved.width,saved.height=region:GetWidth(),region:GetHeight() end
    return saved
end

local function Create(root,visual)
    serial=serial+1
    local art=SUI.ClassicNameplateArt:Capture(root)
    local s={root=root,visual=visual,nativeHealth=art.children[1],nativeCast=art.children[2],art=art,saved={}}
    -- Separate cast owner preserves the existing pet icon + castbar mode.
    local owner=CreateFrame("Frame","SarychUILegionNameplate"..serial,visual)
    owner:SetAllPoints(visual);owner:EnableMouse(false);owner.uflSkipColor=true
    owner.uflNameplateLayers=true
    local health=CreateFrame("StatusBar",nil,owner)
    health:SetFrameLevel(owner:GetFrameLevel()+2)
    health:SetStatusBarTexture(MEDIA.."BarFill.tga")
    -- The visual's TOP follows the native root with and without the DLL.
    -- UpdateLegionPlate reserves the name's height before showing this owner.
    health:SetPoint("TOP",visual,"TOP",0,0)
    owner.healthbar,owner.healthBar=health,health
    s.owner,s.health=owner,health
    s.background=Background(owner,health);Outline(health)
    CreateCast(visual,health,s)
    local castOwner=s.castOwner
    s.elite=owner:CreateTexture(nil,"OVERLAY")
    s.elite:SetTexture(MEDIA.."Nameplates.tga");s.elite:SetSize(14,13)
    s.elite:SetPoint("RIGHT",health,"LEFT",0,0)
    s.highlight=health:CreateTexture(nil,"OVERLAY")
    s.highlight:SetTexture(MEDIA.."BarFill.tga");s.highlight:SetAllPoints(health:GetStatusBarTexture())
    s.highlight:SetBlendMode("ADD");s.highlight:SetAlpha(.25)
    s.aggro=health:CreateTexture(nil,"OVERLAY",nil,2)
    s.aggro:SetTexture(MEDIA.."BarFill.tga");s.aggro:SetAllPoints(health)
    s.aggro:SetBlendMode("ADD");s.aggro:SetVertexColor(1,1,0);s.aggro:Hide()
    -- The category mask knows every health/name layer, and keeps casts separate.
    visual.regions[#visual.regions+1]=owner
    visual.regions[#visual.regions+1]=castOwner
    visual.castParts[castOwner]=true
    states[root]=s;root._suiLegion=s
    owner:Hide();castOwner:Hide()
    return s
end

local function Unit(root)
    local classes=SUI.FriendlyNameplateClasses
    local unit=classes and classes:GetPlateUnit(root)
    local provider=SUI.NameplateProvider
    if not unit then unit=root.namePlateUnitToken end
    if unit and provider and provider:GetNamePlateForUnit(unit)==root and UnitExists(unit) then return unit end
    -- Token reuse is validated by the provider, never by equal display names.
    for _,candidate in ipairs(fallbackUnits) do
        if provider and provider:GetNamePlateForUnit(candidate)==root and UnitExists(candidate) then return candidate end
    end
end

local function Unbind(s)
    if s.bound then
        SUI.UnitFrameLayers:Unregister(s.owner)
        s.bound,s.guid,s.owner.unit=nil,nil,nil
        if s.owner.PlayerFrameHealthBarAnimatedLoss then s.owner.PlayerFrameHealthBarAnimatedLoss:CancelAnimation() end
    end
end

function module:HideLegionPlate(root)
    local s=states[root];if not s then return end
    Unbind(s);s.owner:Hide();s.castOwner:Hide()
    s.isTanking,s.aggroStart,s.observedGuid=nil,nil,nil
    s.nameLimited,s.nameGoal,s.nameWidth=nil,nil,nil
end

function module:RestoreLegionPlates()
    for root,s in pairs(states) do
        self:HideLegionPlate(root)
        if s.active then
            s.active=false
            for region,saved in pairs(s.saved) do
                region:SetAlpha(saved.alpha)
                -- Native health/cast geometry was never changed.
                if region==s.art.regions[7] or region==s.art.regions[10] then
                    region:ClearAllPoints()
                    for _,point in ipairs(saved.points) do region:SetPoint(unpack(point)) end
                    if saved.font and saved.font[1] then region:SetFont(unpack(saved.font)) end
                    if saved.shadow and saved.shadow[1] then region:SetShadowOffset(unpack(saved.shadow)) end
                    if saved.shadowColor and saved.shadowColor[1] then region:SetShadowColor(unpack(saved.shadowColor)) end
                    if saved.justifyH then region:SetJustifyH(saved.justifyH) end
                    region._suiLegionShadow=nil
                    if saved.width then region:SetSize(saved.width,saved.height) end
                end
            end
            s.saved={}
        end
    end
end

function module:UpdateLegionPlate(root,visual)
    if SUI:GetNameplateMode()~="legion" then return end
    local s=states[root] or Create(root,visual)
    if not s.nativeHealth then return end
    local cfg=self:GetLegionConfig()
    local activated=not s.active
    if not s.active then
        s.active=true
        s.nameSize=nil
        s.owner:SetParent(visual);s.castOwner:SetParent(visual)
        for _,region in ipairs(s.art.regions) do s.saved[region]=Capture(region) end
        s.saved[s.nativeHealth]=Capture(s.nativeHealth)
        if s.nativeCast then s.saved[s.nativeCast]=Capture(s.nativeCast) end
    end
    if not root:IsShown() then self:HideLegionPlate(root);return end
    local name,raid=s.art.regions[7],s.art.regions[10]
    for region in pairs(s.saved) do
        if region~=name and region~=raid and region:GetAlpha()~=0 then region:SetAlpha(0) end
    end
    local geometryChanged=Size(s.health,cfg.width,cfg.healthHeight)
    Size(s.cast,cfg.width,cfg.castHeight)
    local namePadding=self:GetLegionNamePadding(cfg)
    if s.healthNamePadding~=namePadding then
        s.health:ClearAllPoints();s.health:SetPoint("TOP",visual,"TOP",0,-namePadding)
        s.healthNamePadding=namePadding
    end
    LayoutCast(s,cfg)
    if _G.sarPlatesAuras_RefreshLegionScale then _G.sarPlatesAuras_RefreshLegionScale(root) end
    if raid then
        local _,relative=raid:GetPoint(1)
        if relative~=s.health then raid:ClearAllPoints();raid:SetPoint("RIGHT",s.health,"LEFT",-15,0) end
        Size(raid,22,22)
    end
    if not s.owner:IsShown() then s.owner:Show() end
    local unit=Unit(root)
    local guid=unit and UnitGUID(unit)
    if s.observedGuid~=guid then s.isTanking,s.aggroStart=nil,nil;s.observedGuid=guid end
    local ufl=SUI.UnitFrameLayers
    local wantLayers=self:GetNameplateLayersConfig().enabled and unit and ufl and ufl:IsEnabled()
    if s.bound and (not wantLayers or s.bound~=unit or s.guid~=guid) then Unbind(s) end
    local minimum,maximum=s.nativeHealth:GetMinMaxValues()
    local value=s.nativeHealth:GetValue()
    if unit then minimum,maximum,value=0,UnitHealthMax(unit),UnitHealth(unit) end
    local rangeChanged=s.minimum~=minimum or s.maximum~=maximum
    local previous=s.value
    local healthChanged=rangeChanged or previous~=value
    if s.minimum~=minimum or s.maximum~=maximum then
        s.health:SetMinMaxValues(minimum,maximum);s.minimum,s.maximum=minimum,maximum
    end
    if s.value~=value then s.health:SetValue(value);s.value=value end
    local r,g,b=s.nativeHealth:GetStatusBarColor()
    if cfg.classHealth and unit and UnitIsPlayer(unit) then
        local _,class=UnitClass(unit);local color=RAID_CLASS_COLORS[class]
        if color then r,g,b=color.r,color.g,color.b end
    end
    local cr,cg,cb=s.health:GetStatusBarColor()
    if cr~=r or cg~=g or cb~=b then s.health:SetStatusBarColor(r,g,b) end
    if wantLayers and not s.bound and ufl:CanAttachLayers(s.owner) then
        s.owner.unit=unit;ufl:Register(s.owner,unit);s.bound,s.guid=unit,guid
        local loss=s.owner.PlayerFrameHealthBarAnimatedLoss
        if loss then
            loss:SetUnitHealthBar(unit,s.health);loss:UpdateHealthMinMax();loss:CancelAnimation()
            loss:SetStatusBarTexture(MEDIA.."BarFill.tga")
        end
    elseif s.bound and (healthChanged or geometryChanged) then ufl:RequestUpdate(s.owner) end
    local loss=s.bound and s.owner.PlayerFrameHealthBarAnimatedLoss
    if loss then
        if rangeChanged then loss:UpdateHealthMinMax();loss:CancelAnimation()
        elseif healthChanged and previous then loss:UpdateHealth(value,previous) end
        if loss.animationStartTime then loss:UpdateLossAnimation(value) end
    end
    local lib=LibStub("LibNameplates-1.0",true)
    local target=unit and UnitIsUnit(unit,"target") or lib and lib:IsTarget(root)
    if name then self:LayoutLegionName(s,name,s.health,cfg,target,false) end
    local tankWarning
    if unit and UnitGroupRolesAssigned and UnitGroupRolesAssigned("player")=="TANK" and UnitDetailedThreatSituation then
        local tanking,status=UnitDetailedThreatSituation("player",unit)
        tankWarning=not tanking and status and status>0 and ((GetNumPartyMembers() or 0)>0 or (GetNumRaidMembers() or 0)>0)
        if s.isTanking and not tanking then s.aggroStart=GetTime() end
        s.isTanking=tanking
    else s.isTanking,s.aggroStart=nil,nil end
    if s.aggroStart and GetTime()-s.aggroStart<.5 then
        s.aggro:SetAlpha(1-((GetTime()-s.aggroStart)%.25)/.25);s.aggro:Show()
    else s.aggro:Hide();s.aggroStart=nil end
    SetOutline(s.health,target and true or false,unit and UnitIsFriend("player",unit),tankWarning)
    local hovered=unit and UnitIsUnit(unit,"mouseover")
    if target or hovered then s.highlight:Show() else s.highlight:Hide() end
    local classification=unit and UnitClassification(unit)
    local elite=s.art.regions[11]
    if classification=="elite" or classification=="worldboss" or classification=="rareelite" or classification=="rare"
        or (not unit and elite and elite:IsShown()) then
        local silver=classification=="rare" or classification=="rareelite"
        s.elite:SetTexCoord(0,38/256,(silver and 81 or 45)/128,(silver and 117 or 81)/128);s.elite:Show()
    else s.elite:Hide() end
    local native=s.nativeCast
    if native and native:IsShown() then
        s.castOwner:Show()
        s.cast:SetMinMaxValues(native:GetMinMaxValues());s.cast:SetValue(native:GetValue())
        s.cast:SetStatusBarColor(native:GetStatusBarColor())
        local first,last=native:GetMinMaxValues()
        local fraction=last>first and math.max(0,math.min(1,(native:GetValue()-first)/(last-first))) or 0
        s.spark:ClearAllPoints();s.spark:SetPoint("CENTER",s.cast,"LEFT",cfg.width*fraction,0)
        local icon=s.art.regions[5]
        if icon and icon:GetTexture() then s.castIcon:SetTexture(icon:GetTexture());s.castIcon:Show() else s.castIcon:Hide() end
        local shield=s.art.regions[4]
        if shield and shield:IsShown() then s.shield:Show() else s.shield:Hide() end
        local text=unit and (UnitCastingInfo(unit) or UnitChannelInfo(unit))
        s.castText:SetText(text or "")
    else s.castOwner:Hide() end
    -- Pet preparation can run before the first Legion layout. Reapply the
    -- existing mask/anchor and geometry watchers once the rendered cast exists.
    if activated and self.PreparePetNameplate then self:PreparePetNameplate(root) end
end
