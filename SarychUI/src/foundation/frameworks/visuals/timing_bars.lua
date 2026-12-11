-- Shared attack/GCD visuals for live timers and pooled settings previews.
-- Swing atlas geometry follows DragonUI (MIT, NeticSoul); see media/swingtimer/LICENSE.txt.
local V = {}
SarychUI.TimingBars = V
local ART = "Interface\\AddOns\\SarychUI\\media\\swingtimer\\"
local CAST = "Interface\\AddOns\\SarychUI\\media\\castbar\\"
local rows = {mainhand=1, offhand=33, ranged=65}

function V:GetChannelTickTexture(dragonflight)
    return dragonflight and CAST .. "CastingBarSpark" or "Interface\\MainMenuBar\\UI-ExhaustionTickNormal.blp"
end

function V:GetChannelTickGeometry(dragonflight, barHeight, thickness)
    thickness = thickness or 2
    if dragonflight then return 6 + thickness * 2, math.max(barHeight * 2, 16), 0 end
    -- The Blizzard exhaustion tick is 32x32; keep the thickness setting
    -- relative to its native width at the default of 2.
    return 32 * thickness / 2, 32, 2
end

-- The caller owns an overlay above the fill and below the border/spark.
function V:LayoutLatencyZone(zone, bar, fillTexture, channel, dragonflight, fraction)
    fraction = math.min(1, math.max(0, fraction))
    local side = channel and "LEFT" or "RIGHT"
    zone:SetDrawLayer(dragonflight and "BORDER" or "BACKGROUND", dragonflight and 1 or 0)
    zone:SetTexture(channel and dragonflight and CAST .. "CastingBarInterrupted2" or fillTexture)
    zone:SetDesaturated(false)
    zone:SetVertexColor(1, 0, 0, channel and 0.85 or 0.6)
    -- Crop the full fill image, without applying its progress clipping twice.
    zone:SetTexCoord(channel and 0 or (1 - fraction), channel and fraction or 1, 0, 1)
    zone:ClearAllPoints()
    zone:SetPoint("TOP" .. side, bar, "TOP" .. side, 0, 0)
    zone:SetSize(bar:GetWidth() * fraction, bar:GetHeight())
    return side
end

function V:Create(parent, kind, create)
    create = create or CreateFrame
    local f = create("Frame", nil, parent, nil, "timing_bar")
    f.kind = kind
    local bg = f:CreateTexture(nil, "BACKGROUND")
    f.background = bg
    bg:SetAllPoints(f)
    f.fill = f:CreateTexture(nil, "ARTWORK")
    f.pip = f:CreateTexture(nil, "OVERLAY")
    f.label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.textLayer = create("Frame", nil, f, nil, "timing_bar.text")
    f.textLayer:SetAllPoints(f)
    f.textLayer:SetFrameLevel(f:GetFrameLevel()+3)
    f.textLayer:EnableMouse(false)
    f.time = f.textLayer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.timeBaseFont={f.time:GetFont()}
    f.label:SetPoint("LEFT", f, "LEFT", 10, 0)
    f.time:SetPoint("RIGHT", f, "RIGHT", -10, 0)
    f.label:SetJustifyH("LEFT")
    f.label:SetPoint("RIGHT", f.time, "LEFT", -8, 0)
    f.time:SetJustifyH("RIGHT")
    f.time:SetWidth(48)
    if kind == "gcd" then
        bg:SetTexture(CAST .. "uicastingbar2x")
        bg:SetTexCoord(8/1024,416/1024,188/512,214/512)
        f.fill:SetTexture(CAST .. "CastingBarStandard2")
        f.crop = {10/512,502/512,4/32,28/32}
        f.pip:SetTexture(CAST .. "CastingBarSpark")
        f.pip:SetBlendMode("ADD")
        f.insetX, f.insetY = 0, 0
    else
        f.weapon = create("Frame", nil, f, nil, "timing_bar.weapon")
        f.weapon:EnableMouse(false)
        f.weapon.image = f.weapon:CreateTexture(nil, "ARTWORK")
        SarychUI.Frameworks.ApplyButtonIconCrop(f.weapon.image, f.weapon, 1)
        f.weapon.border = f.weapon:CreateTexture(nil, "OVERLAY")
        f.weapon.border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
        f.weapon.border:SetTexCoord(.2,.8,.2,.8)
        f.weapon.border:SetAllPoints(f.weapon)
        f.weapon:Hide()
        bg:SetTexture(ART .. "bg")
        bg:SetTexCoord(1/512,423/512,1/32,27/32)
        f.fill:SetTexture(ART .. "sheet")
        f.crop = {1/512,419/512,rows[kind]/128,(rows[kind]+22)/128}
        f.pip:SetTexture(ART .. "sheet")
        f.pip:SetTexCoord(449/512,459/512,1/128,55/128)
        f.insetX, f.insetY = 4, 3
        -- Eight border slices preserve corners at different widths.
        f.edges = {}
        local xs,ys={1,17,411,427},{1,9,23,31}
        for y=1,3 do for x=1,3 do
            if x~=2 or y~=2 then
                local t=f:CreateTexture(nil,"BORDER")
                t:SetTexture(ART .. "frame")
                t:SetTexCoord((xs[x]+(x==2 and .5 or 0))/512,
                    (xs[x+1]-(x==2 and .5 or 0))/512,
                    (ys[y]+(y==2 and .5 or 0))/32,(ys[y+1]-(y==2 and .5 or 0))/32)
                f.edges[#f.edges+1]={texture=t,x=x,y=y}
            end
        end end
    end
    f:EnableMouse(false)
    return f
end

-- Presets are shared by live timing bars and their settings samples.
local textPositions={
    inside_left={"LEFT","LEFT",10,0,"LEFT"}, inside_center={"CENTER","CENTER",0,0,"CENTER"},
    inside_right={"RIGHT","RIGHT",-10,0,"RIGHT"},
    above_left={"BOTTOMLEFT","TOPLEFT",0,3,"LEFT"}, above_center={"BOTTOM","TOP",0,3,"CENTER"},
    above_right={"BOTTOMRIGHT","TOPRIGHT",0,3,"RIGHT"},
    below_left={"TOPLEFT","BOTTOMLEFT",0,-3,"LEFT"}, below_center={"TOP","BOTTOM",0,-3,"CENTER"},
    below_right={"TOPRIGHT","BOTTOMRIGHT",0,-3,"RIGHT"},
    outside_left={"RIGHT","LEFT",-6,0,"RIGHT"}, outside_right={"LEFT","RIGHT",6,0,"LEFT"},
}
function V:Style(cfg)
    return (cfg.style=="timer" or cfg.style=="icon") and cfg.style or "dragonflight"
end
local function ScaleKey(style)
    return style=="dragonflight" and "scale" or style.."Scale"
end
function V:Scale(cfg)
    return cfg[ScaleKey(self:Style(cfg))] or 1
end
function V:SetScale(cfg,value)
    cfg[ScaleKey(self:Style(cfg))]=value
end
function V:Size(cfg)
    local style=self:Style(cfg)
    if style=="timer" then return 48,20 end
    if style=="icon" then local size=cfg.iconSize or 32;return size,size end
    return cfg.width or 260,cfg.height or 20
end
function V:TimePosition(cfg)
    if self:Style(cfg)=="timer" then return "inside_center" end
    if self:Style(cfg)=="icon" then return cfg.iconTimePosition or "inside_center" end
    return cfg.timePosition or "inside_right"
end
function V:TextEnabled(cfg,key)
    if self:Style(cfg)=="icon" then return key=="showTime" and not cfg.hideIconText end
    if self:Style(cfg)=="timer" then return key=="showTime" end
    if cfg[key]~=nil then return cfg[key] end
    return cfg.text~=false -- Preserve the old combined visibility until each choice is edited.
end
function V:TimeTextSize(cfg)
    if self:Style(cfg)=="icon" then
        local size=math.max(8,math.min(32,tonumber(cfg.iconTextSize) or 12))
        return math.max(48,size*4),size+4,size
    end
    return 48,14
end
function V:IconTextColor(cfg)
    local color=cfg.iconTextColor or {}
    return color.r or 1,color.g or .82,color.b or 0,color.a or 1
end
function V:LayoutText(f,cfg)
    local timeWidth,timeHeight,fontSize=self:TimeTextSize(cfg)
    -- SetFontObject alone does not clear a FontString's explicit font override.
    local base=f.timeBaseFont
    f.time:SetFont(base[1],fontSize or base[2],base[3])
    local centerOffset=0
    if fontSize then
        f.time:SetTextColor(self:IconTextColor(cfg))
        -- Keep the fixed-width padded format. Compensate its extra leading
        -- space once per layout, never move the anchor as the digits change.
        local previous=f.time:GetText()
        f.time:SetText("0 0");local spaced=f.time:GetStringWidth()
        f.time:SetText("00");centerOffset=-(spaced-f.time:GetStringWidth())/2
        f.time:SetText(previous or "")
    else f.time:SetTextColor(1,1,1) end
    f.time:SetJustifyV("MIDDLE")
    local showName=self:TextEnabled(cfg,"showName")
    local showTime=self:TextEnabled(cfg,"showTime")
    local namePos=cfg.namePosition or "inside_left"
    local timePos=self:TimePosition(cfg)
    local reserve=showTime and timePos:find("inside_",1,true)==1 and 56 or 0
    for _,entry in ipairs({{f.label,namePos,showName,math.max(40,f:GetWidth()-20-reserve)},
        {f.time,timePos,showTime,timeWidth}}) do
        local text,pos,shown,width=unpack(entry)
        local anchor=textPositions[pos] or textPositions[text==f.label and "inside_left" or "inside_right"]
        text:ClearAllPoints();text:SetWidth(width);text:SetHeight(text==f.time and timeHeight or 14)
        local x=anchor[3]
        if text==f.time and anchor[5]=="CENTER" then x=x+centerOffset end
        if pos=="outside_left" and f.weapon and f.weapon:IsShown() and f.style=="dragonflight" then x=x-f.weapon:GetWidth()-4 end
        text:SetJustifyH(anchor[5]);text:SetPoint(anchor[1],f,anchor[2],x,anchor[4])
        if shown then text:Show() else text:Hide() end
    end
end
function V:TextMargins(cfg,width)
    local left,right,top,bottom=0,0,0,0
    local timeWidth,timeHeight=self:TimeTextSize(cfg)
    for _,entry in ipairs({{"showName","namePosition",math.max(40,width-20)},{"showTime","timePosition",timeWidth}})do
        local pos=entry[1]=="showTime" and self:TimePosition(cfg) or (cfg[entry[2]] or "")
        if self:TextEnabled(cfg,entry[1])then
            if pos=="outside_left" then left=math.max(left,entry[3]+6)
            elseif pos=="outside_right" then right=math.max(right,entry[3]+6)
            elseif pos:find("above_",1,true)==1 then top=math.max(top,(entry[1]=="showTime" and timeHeight or 14)+3)
            elseif pos:find("below_",1,true)==1 then bottom=math.max(bottom,(entry[1]=="showTime" and timeHeight or 14)+3) end
        end
    end
    if left>0 and cfg.icon and self:Style(cfg)=="dragonflight" then left=left+(cfg.height or 20)+4 end
    return left,right,top,bottom
end

function V:Layout(f, width, height, text, weaponIcon)
    f.style=type(text)=="table" and self:Style(text) or "dragonflight"
    if type(text)=="table" then width,height=self:Size(text) end
    f:SetSize(width,height)
    if f.style=="dragonflight" then f.background:Show() else f.background:Hide() end
    if f.weapon then
        f.weapon:SetSize(height,height)
        f.weapon:ClearAllPoints()
        if f.style=="icon" then f.weapon:SetPoint("CENTER",f,"CENTER",0,0)
        else f.weapon:SetPoint("RIGHT",f,"LEFT",-4,0) end
        f.weapon.image:SetTexture(weaponIcon or nil)
        if weaponIcon and f.style~="timer" then f.weapon:Show() else f.weapon:Hide() end
    end
    if f.weapon and f.style~="icon" then SarychUI.TextureCooldown.Clear(f.weapon) end
    f.innerWidth = math.max(1,width-f.insetX*2)
    f.innerHeight = math.max(1,height-f.insetY*2)
    f.fill:ClearAllPoints()
    f.fill:SetPoint("LEFT", f, "LEFT", f.insetX, 0)
    f.fill:SetHeight(f.innerHeight)
    f.pip:SetSize(f.kind=="gcd" and 8 or 4, f.kind=="gcd" and height*3 or height*.9)
    if f.edges then
        local cw,ch=16*math.min(1,height/30),8*math.min(1,height/30)
        for _,e in ipairs(f.edges) do
            if f.style=="dragonflight" then e.texture:Show() else e.texture:Hide() end
            local x,y=e.x,e.y
            e.texture:ClearAllPoints()
            e.texture:SetPoint("TOPLEFT",f,"TOPLEFT",x==1 and 0 or (x==2 and cw or width-cw),
                -(y==1 and 0 or (y==2 and ch or height-ch)))
            e.texture:SetSize(x==2 and math.max(1,width-2*cw) or cw,y==2 and math.max(1,height-2*ch) or ch)
        end
    end
    if type(text)=="table" then self:LayoutText(f,text)
    elseif text then f.label:Show();f.time:Show() else f.label:Hide();f.time:Hide() end
end

function V:Draw(f, progress, remaining)
    progress=math.max(0,math.min(1,progress or 0))
    if f.style=="dragonflight" then
        local crop=f.crop
        f.fill:SetWidth(math.max(.01,f.innerWidth*progress))
        f.fill:SetTexCoord(crop[1],crop[1]+(crop[2]-crop[1])*math.max(.001,progress),crop[3],crop[4])
        if progress>0 then f.fill:Show();f.pip:Show() else f.fill:Hide();f.pip:Hide() end
        f.pip:ClearAllPoints()
        f.pip:SetPoint("CENTER",f,"LEFT",f.insetX+f.innerWidth*progress,0)
    else
        f.fill:Hide();f.pip:Hide()
    end
    if f.style=="icon" then
        SarychUI.TextureCooldown.SetProgress(f.weapon,f.weapon.image,progress)
    end
    local tenths=math.floor(math.max(0,remaining or 0)*10+.5)
    local format=" %4.1f "
    if f.tenths~=tenths or f.timeFormat~=format then
        f.tenths,f.timeFormat=tenths,format;f.time:SetFormattedText(format,tenths/10)
    end
end

-- DragonUI defaults: 4 px above DF, 8 px above the native Blizzard border.
-- Convert the anchor's effective scale to the visual's parent, including previews.
function V:LayoutGCD(frame,host,cfg,dragonflight)
    frame:SetFrameLevel(host:GetFrameLevel()+2)
    frame:SetScale(host:GetEffectiveScale()/frame:GetParent():GetEffectiveScale())
    self:Layout(frame,host:GetWidth()*(cfg.width or 1),cfg.height or 4,false)
    frame:SetAlpha(cfg.alpha or 1)
    frame:ClearAllPoints()
    frame:SetPoint("BOTTOM",host,"TOP",0,(dragonflight and 4 or 8)+(cfg.offsetY or 0))
end
