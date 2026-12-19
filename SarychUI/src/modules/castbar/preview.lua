-- One texture-based player sample, shared by settings and the module test.
-- No StatusBar/Cooldown templates, events, OnUpdate or size-change callbacks.
local SUI=SarychUI
local P={_instances={}}
SUI.CastbarTimerPreview=P
local ART="Interface\\AddOns\\SarychUI\\media\\castbar\\"
local SPELL=(GetSpellInfo and GetSpellInfo(5143)) or "Arcane Missiles"
local ICON="Interface\\Icons\\Spell_Nature_StarFall"
local function Config()
    return SUI.db and SUI.db.profile.modules.castbar or {}
end
local function On(cfg,key,default)
    local value=cfg[key]
    if value==nil then return default~=false end
    return value==true or value==1
end
local function Show(region,shown)
    if shown then region:Show() else region:Hide() end
end
local function Texture(parent,layer)
    return parent:CreateTexture(nil,layer)
end
local function Rect(region,anchor,point,relativePoint,x,y,w,h)
    region:ClearAllPoints();region:SetPoint(point,anchor,relativePoint,x,y);region:SetSize(w,h)
end
local function CreateVisual(parent,create,withGCD)
    local f=create("Frame",nil,parent,nil,"castbar.sample")
    f:EnableMouse(false)
    f.background=Texture(f,"BACKGROUND")
    f.nameBackground=Texture(f,"BACKGROUND")
    f.fill=Texture(f,"ARTWORK")
    f.artLayer=create("Frame",nil,f,nil,"castbar.sample.art")
    f.artLayer:SetAllPoints(f);f.artLayer:SetFrameLevel(f:GetFrameLevel()+1);f.artLayer:EnableMouse(false)
    f.zone=Texture(f.artLayer,"BACKGROUND")
    f.border=Texture(f.artLayer,"ARTWORK")
    f.spark=Texture(f.artLayer,"OVERLAY");f.spark:SetBlendMode("ADD")
    f.textLayer=create("Frame",nil,f,nil,"castbar.sample.text")
    f.textLayer:SetAllPoints(f);f.textLayer:SetFrameLevel(f:GetFrameLevel()+4);f.textLayer:EnableMouse(false)
    f.name=f.textLayer:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f.name:SetText(SPELL);f.name:SetJustifyH("CENTER")
    f.timer=f.textLayer:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f.timer:SetJustifyH("CENTER")
    f.latency=f.textLayer:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f.latency:SetText("200 ms")
    f.ticks={}
    for i=1,5 do f.ticks[i]=Texture(f.textLayer,"OVERLAY");f.ticks[i]:SetBlendMode("ADD") end
    f.iconHost=create("Frame",nil,f,nil,"castbar.sample.icon")
    f.iconHost:SetFrameLevel(f:GetFrameLevel()+4);f.iconHost:EnableMouse(false)
    f.icon=Texture(f.iconHost,"ARTWORK");f.icon:SetAllPoints(f.iconHost)
    f.icon:SetTexture(ICON);f.icon:SetTexCoord(.07,.93,.07,.93)
    f.iconTimer=f.iconHost:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f.iconTimer:SetPoint("CENTER",f.iconHost,"CENTER",0,1)
    f.iconBorder=Texture(f.iconHost,"OVERLAY")
    f.iconBorder:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    Rect(f.iconBorder,f.iconHost,"CENTER","CENTER",0,-27/36,27*66/36,27*66/36)
    f.withGCD=withGCD;f.create=create
    return f
end
local iconTimerOptions={context="castbar"}
local function Paint(f,progress,remaining,duration)
    progress=math.max(.001,math.min(1,progress))
    local width=f:GetWidth()
    f.fill:SetWidth(width*progress)
    f.fill:SetTexCoord(0,progress,0,1)
    f.spark:ClearAllPoints();f.spark:SetPoint("CENTER",f,"LEFT",width*progress,f.dragonflight and 0 or 2)
    local tenths=math.floor(remaining*10+.5)
    if tenths~=f.tenths then
        f.tenths=tenths;f.timer:SetFormattedText(" %.1f / %.1f ",tenths/10,duration)
        if f.showIconTimer then
            SUI.modules.cc:UpdateTimerText(f.iconTimer,remaining,duration,f.iconHost,false,iconTimerOptions)
        end
    end
    if f.iconProgress then SUI.TextureCooldown.SetProgress(f.iconHost,f.icon,1-progress) end
end
local function Configure(f,cfg,dragonflight)
    local enabled=cfg.enabled~=false and cfg.castbarsEnabled~=false
    f.dragonflight=dragonflight
    local style = SarychUI_InterfaceStyle
    if style and style.SetClassicBorder then style:SetClassicBorder(f.border, not dragonflight) end
    f.artLayer:SetFrameLevel(f:GetFrameLevel()+1)
    local width,height=dragonflight and 256 or 195,dragonflight and 16 or 13
    f:SetSize(width,height)
    f.background:ClearAllPoints();f.background:SetAllPoints(f)
    f.background:SetTexture(dragonflight and ART.."uicastingbar2x" or "Interface\\Buttons\\WHITE8X8")
    if dragonflight then
        f.background:SetTexCoord(1/1024,423/1024,188/512,214/512);f.background:SetVertexColor(1,1,1,1)
        f.border:SetTexture(ART.."uicastingbar2x");f.border:SetTexCoord(422/1024,848/1024,1/512,31/512)
        Rect(f.border,f,"CENTER","CENTER",0,0,width+4,height+4)
        f.nameBackground:SetTexture(ART.."uicastingbar2x")
        f.nameBackground:SetTexCoord(.001953125,.410109375,.00390625,.11328125)
        Rect(f.nameBackground,f,"TOP","BOTTOM",0,6,width,22)
        Rect(f.name,f.nameBackground,"BOTTOM","BOTTOM",0,2,width-16,14)
    else
        f.background:SetTexCoord(0,1,0,1);f.background:SetVertexColor(0,0,0,.5)
        f.border:SetTexture("Interface\\CastingBar\\UI-CastingBar-Border");f.border:SetTexCoord(0,1,0,1)
        Rect(f.border,f,"TOP","TOP",0,28,256,64)
        Rect(f.name,f,"CENTER","CENTER",0,3,width-10,14)
    end
    Show(f.nameBackground,dragonflight)
    f.fill:SetTexture(dragonflight and ART.."CastingBarChannel" or "Interface\\TargetingFrame\\UI-StatusBar")
    f.fill:SetVertexColor(0,1,dragonflight and 1 or 0,1)
    Rect(f.fill,f,"LEFT","LEFT",0,0,width*.62,height)
    f.spark:SetTexture(dragonflight and ART.."CastingBarSpark" or "Interface\\CastingBar\\UI-CastingBar-Spark")
    f.spark:SetSize(dragonflight and height or 32,dragonflight and height*2 or 32)
    local timerX=dragonflight and (cfg.playerTimerOffsetX or 0) or 0
    local timerY=dragonflight and (cfg.playerTimerOffsetY or 0) or 0
    Rect(f.timer,f,"CENTER","CENTER",timerX,-20+timerY,120,18)
    Show(f.timer,enabled and On(cfg,"enableCastbarTimers") and On(cfg,"enableCastbarPlayer"))
    local ticks=enabled and On(cfg,"enableCastbarTicks") and On(cfg,"enableCastbarTicksPlayer")
    local color=cfg.castbarTickColor or {};local r,g,b,a=color.r or 1,color.g or 1,color.b or 1,color.a or .9
    local thickness=cfg.castbarTickWidth or 2
    local tickWidth,tickHeight,tickY=SUI.TimingBars:GetChannelTickGeometry(dragonflight,height,thickness)
    for i,tick in ipairs(f.ticks)do
        tick:SetTexture(SUI.TimingBars:GetChannelTickTexture(dragonflight))
        tick:SetVertexColor(r,g,b,a)
        Rect(tick,f,"CENTER","LEFT",(i-1)*width/5,tickY,tickWidth,tickHeight)
        Show(tick,ticks)
    end
    local lag=enabled and On(cfg,"enableCastbarLatency",false)
    SUI.TimingBars:LayoutLatencyZone(f.zone,f,
        dragonflight and ART.."CastingBarChannel" or "Interface\\TargetingFrame\\UI-StatusBar",true,dragonflight,.04)
    Show(f.zone,lag);Show(f.latency,lag)
    local below=cfg.castbarLatencyTextPosition=="below"
    f.latency:ClearAllPoints()
    f.latency:SetPoint(below and "TOPLEFT" or "BOTTOMLEFT",f,below and "BOTTOMLEFT" or "TOPLEFT",0,below and -4 or (dragonflight and 4 or 9))
    f.latency:SetTextColor(1,1,1,cfg.castbarLatencyTextAlpha or .7)
    Rect(f.iconHost,f,"TOPRIGHT","TOPLEFT",-6,-1,27,27)
    local icon=enabled and dragonflight and On(cfg,"showPlayerIcon",false)
    Show(f.iconHost,icon)
    local bars=SUI.db and SUI.db.profile.modules.mainmenubar
    local alpha=bars and On(bars,"buttonBorderAlphaEnabled",false) and bars.buttonBorderAlpha or 1
    local skin=_G.SarychUI_InterfaceStyle
    if skin and skin.enabled and skin.UseStyleTextures and skin.UseStyleTextures() then alpha=1 end
    f.iconBorder:SetAlpha(alpha or 1)
    f.iconProgress=icon and On(cfg,"showPlayerIconCooldown")
    if not f.iconProgress then SUI.TextureCooldown.Clear(f.iconHost) end
    local gcd=cfg.gcd or {}
    local cc=SUI.modules.cc
    f.showIconTimer=f.iconProgress and On(cfg,"showPlayerIconTimer") and cc and cc.UpdateTimerText ~= nil
    if not f.showIconTimer then f.iconTimer:Hide() end
    f.tenths=nil
    local gcdEnabled=gcd.enabled
    if cc and cc.IsGCDBarEnabled then gcdEnabled=cc:IsGCDBarEnabled() end
    local showGCD=f.withGCD and gcdEnabled
    if showGCD then
        if not f.gcd then f.gcd=SUI.TimingBars:Create(f,"gcd",f.create) end
        SUI.TimingBars:LayoutGCD(f.gcd,f,gcd,dragonflight);SUI.TimingBars:Draw(f.gcd,.6,.6);f.gcd:Show()
    elseif f.gcd then f.gcd:Hide() end
    Paint(f,.62,3.1,5)
    -- Bounds include native border artwork, icon and movable text/GCD.
    local left,right=icon and 173 or 128,128
    local top,bottom=32,36
    if f.timer:IsShown() then
        left=math.max(left,60-timerX);right=math.max(right,60+timerX)
        top=math.max(top,timerY-11);bottom=math.max(bottom,29-timerY)
    end
    if showGCD then
        local y=height/2+(dragonflight and 4 or 8)+(gcd.offsetY or 0);local h=gcd.height or 4
        top=math.max(top,y+h*2.5);bottom=math.max(bottom,-y+h*1.5)
    end
    f.bounds={left,right,top,bottom}
end
function P:Create(parent)
    local host,stage=SUI.OptionsPreviews:CreateHost(parent,120)
    local sample=CreateVisual(stage,SUI.OptionsPool.CreateFrame,true)
    host.sample=sample
    function host:Refresh()
        if self.refreshing then return end
        local width=self:GetWidth()
        if not width or width<80 then return end
        self.refreshing=true
        local cfg=Config();local df=cfg.enabled~=false and cfg.castbarsEnabled~=false and cfg.barStyle=="dragonflight"
        Configure(sample,cfg,df)
        local b=sample.bounds
        local desired=df and On(cfg,"layoutEnabled") and (cfg.scale or 1) or 1
        local pad=self._contentPad or 8
        local scale=math.min(math.max(.5,math.min(2,desired)),math.max(80,width-2*pad-24)/(b[1]+b[2]))
        sample:SetScale(scale);sample:ClearAllPoints()
        sample:SetPoint("CENTER",stage,"TOP",(b[1]-b[2])/2,-b[3]-16/scale)
        self:SetHeight(math.max(120,(b[3]+b[4])*scale+32+2*pad))
        self.refreshing=nil
    end
    function host:MeasureHeight(width)
        self:SetWidth(width);self:Refresh();return self:GetHeight()
    end
    SUI.OptionsPool:TrackPreview(self,host)
    return host
end
function P:RefreshAll()
    for _,host in ipairs(self._instances)do if host:IsShown() then host:Refresh() end end
    local module=SUI.modules.castbar
    if module.AttackTimers and module.AttackTimers.testing then module.AttackTimers:LayoutGCD() end
end
function P:ClearStickyHosts() SUI.OptionsPool:ClearPreviews(self) end
function P:CreatePlayerTest()
    local f=CreateVisual(UIParent,CreateFrame,false)
    f:SetFrameStrata("MEDIUM")
    function f:Refresh(anchor,dragonflight)
        -- Match the live hierarchy so the separately rendered GCD has the same order.
        self:SetFrameLevel(anchor:GetFrameLevel())
        self.textLayer:SetFrameLevel(self:GetFrameLevel()+4);self.iconHost:SetFrameLevel(self:GetFrameLevel()+4)
        Configure(self,Config(),dragonflight)
        self:SetScale(anchor:GetEffectiveScale()/UIParent:GetEffectiveScale())
        self:ClearAllPoints();self:SetPoint("CENTER",anchor,"CENTER",0,0)
    end
    function f:Draw(elapsed,duration) Paint(self,1-elapsed/duration,duration-elapsed,duration) end
    f:Hide();return f
end
