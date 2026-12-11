-- Shared geometry and atlas animation math for attached class resource rows.
SarychUI.ResourceIcons = {}
local Icons = SarychUI.ResourceIcons

-- Supplied C60 atlas, shared by combo points and the Shaman totem surround.
-- Rectangles exclude the duplicated one-pixel gutters.
Icons.RoguePointArt = {
    texture = [[Interface\AddOns\SarychUI\media\unitframelayers\uiroguecombopoints2xc60.blp]],
    width = 1024, height = 512,
    sprites = {
        shadow = {1,335,51,385}, active = {1,387,45,431}, inactive = {1,433,45,477},
        glow = {1,387,45,431}, icon = {1,479,29,507}, fx = {31,479,59,507},
        frameGlow = {75,261,119,305},
    },
}

function Icons.Bounded(value, fallback, low, high)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then value = fallback end
    return math.min(high, math.max(low, value))
end

function Icons.MaxScale(parent, pixelsPerUnit)
    local factor = SarychUI.Compat.PixelUtil.GetPixelToUIUnitFactor()
    return math.min(pixelsPerUnit, pixelsPerUnit * factor / parent:GetEffectiveScale())
end

function Icons.Layout(bar, settings, prefix, size, defaultScale, defaultAnchor, defaultY, defaultSpacing, pixelsPerUnit)
    local spacing = Icons.Bounded(settings[prefix.."Spacing"],defaultSpacing or 4,0,20)
    local y = Icons.Bounded(settings[prefix.."Y"],defaultY or 0,-200,200)
    local bottom = (settings[prefix.."Anchor"] or defaultAnchor) == "BOTTOM"
    bar:SetScale(math.min(Icons.Bounded(settings[prefix.."Scale"],defaultScale,.1,2),Icons.MaxScale(bar:GetParent(),pixelsPerUnit or 2)))
    bar:ClearAllPoints()
    bar:SetPoint(bottom and "TOP" or "BOTTOM",bar:GetParent(),bottom and "BOTTOM" or "TOP",0,(bottom and -3 or 3)+y)
    bar:SetSize(math.max(1,#bar.points * size + (#bar.points-1)*spacing),size)
    for i,point in ipairs(bar.points) do
        point:ClearAllPoints()
        point:SetPoint("LEFT",bar,"LEFT",(i-1)*(size+spacing),0)
    end
end

-- Shared circular lifetime/cooldown presentation for attached class icons.
function Icons.CreateCooldown(point, diameter, reverse)
    local cd = CreateFrame("Frame",nil,point,"CircleCooldownFrameTemplate")
    point.cooldown = cd
    cd:SetSize(diameter,diameter); cd:SetPoint("CENTER",point,"CENTER",0,0)
    cd:SetFrameLevel(point:GetFrameLevel()+4); cd:EnableMouse(false)
    cd.noCooldownCount=true; cd.noOCC=true
    cd.__sary_personalResource=true
    cd:SetReverse(reverse); cd:SetDrawBling(false)
    cd:SetShownText(false); cd:SetDrawSwipe(true); cd:SetDrawEdge(true)
    for _,key in ipairs({"Cooldown","Edge","Bling","TimerText"}) do cd[key]:EnableMouse(false) end
    point.textHost=CreateFrame("Frame",nil,point)
    point.textHost:SetAllPoints(); point.textHost:EnableMouse(false)
    point.textHost:SetFrameLevel(point:GetFrameLevel()+8)
    point.timer=point.textHost:CreateFontString(nil,"OVERLAY")
    point.timer:SetPoint("CENTER",point.textHost,"CENTER",0,0); point.timer:Hide()
    point.__sary_personalResource=true
end

function Icons.Alpha(t,start,duration,from,to)
    return from+(to-from)*math.max(0,math.min(1,(t-start)/duration))
end

function Icons.SetSprite(texture, box, width, height)
    texture:SetTexCoord(box[1]/width,box[3]/width,box[2]/height,box[4]/height)
    texture:SetSize((box[3]-box[1])/2,(box[4]-box[2])/2)
end

function Icons.Flipbook(texture, x, y, w, h, columns, frames, progress, atlasWidth, atlasHeight)
    local frame = math.min(frames-1, math.max(0, math.floor(progress*frames)))
    x, y = x+(frame%columns)*w, y+math.floor(frame/columns)*h
    texture:SetTexCoord(x/atlasWidth,(x+w)/atlasWidth,y/atlasHeight,(y+h)/atlasHeight)
end

-- The same 17-frame summon/gain slash, with per-consumer colour and opacity.
function Icons.UpdateRogueSlash(texture, elapsed, alpha)
    if elapsed and elapsed >= 0 and elapsed < .57 then
        Icons.Flipbook(texture,1,1,86,86,6,17,elapsed/.57,1024,512)
        texture:SetAlpha(alpha or 1)
        return true
    end
    texture:SetAlpha(0)
    return false
end
