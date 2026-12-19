-- Shared original C60 art and gain/spend transitions for PRD and nameplates.
local Icons = SarychUI.ResourceIcons
local Alpha = Icons.Alpha
local atlas = Icons.RoguePointArt
local TEXTURE, sprites = atlas.texture, atlas.sprites
local MAX_POINTS, POINT_SIZE = 5, 20
local AURA_ROW_GAP = 2 -- in combo-row units; scales with the row
local layerOrder={"shadow","active","inactive","glow","icon","fx","frameGlow","slash"}
local Combo = {}
SarychUI.ComboPointRow = Combo

-- Invalidate aura anchors when a nameplate row changes visibility/geometry.
-- Only vertical changes affect auras. Horizontal layout belongs to each plate style.
local function RefreshAuraLift(bar, hiding)
    local root = bar._auraRoot
    if not root or root._suiComboOwner ~= bar then return end
    local lift = not hiding and bar._auraAbove and bar:IsVisible() and
        math.max(0, bar:GetHeight() + AURA_ROW_GAP) * bar:GetEffectiveScale() or 0
    local y = lift > 0 and bar._auraY * bar:GetEffectiveScale() or 0
    if math.abs((root._suiComboLift or 0) - lift) < .001 and root._suiComboY == y
        and root._suiComboAnchor == bar._auraAnchor then return end
    root._suiComboY, root._suiComboAnchor = y, bar._auraAnchor
    root._suiComboLift = lift
    if _G.sarPlatesAuras_UpdatePlateLayout then _G.sarPlatesAuras_UpdatePlateLayout(root) end
end
function Combo.BindNameplate(bar, root)
    if bar._auraRoot ~= root then
        local old = bar._auraRoot
        if old and old._suiComboOwner == bar then
            old._suiComboOwner, old._suiComboLift = nil, nil
            old._suiComboY, old._suiComboAnchor = nil, nil
            if _G.sarPlatesAuras_UpdatePlateLayout then _G.sarPlatesAuras_UpdatePlateLayout(old) end
        end
        bar._auraRoot = root
        if root then root._suiComboOwner = bar end
    end
    RefreshAuraLift(bar)
end
function Combo.GetAuraAnchor(root)
    local bar = root and root._suiComboOwner
    if not bar or not bar._auraAbove or not bar:IsVisible()
        or (root._suiComboLift or 0) <= 0 then return end
    return bar, AURA_ROW_GAP * bar:GetEffectiveScale()
end

function Combo.Supported(class)
    if not class then local _;_,class=UnitClass("player") end
    return class=="ROGUE" or class=="DRUID"
end
function Combo.Eligible(class)
    if not class then local _;_,class=UnitClass("player") end
    return Combo.Supported(class) and (class~="DRUID" or UnitPowerType("player")==3)
        and not UnitIsDeadOrGhost("player")
        and not (UnitInVehicle and UnitInVehicle("player"))
        and not (UnitHasVehicleUI and UnitHasVehicleUI("player"))
end
function Combo.Count()
    if not UnitExists("target") then return 0 end
    return Icons.Bounded(GetComboPoints("player","target"),0,0,MAX_POINTS)
end

-- Separate frame levels are authoritative even on clients which ignore the
-- optional CreateTexture sublevel. Nest the planes so parent-level changes
-- cannot reorder them; all five icons share the same plane for each part.
local function SyncLayers(bar)
    local parent=bar
    for _,key in ipairs(layerOrder) do
        local layer=bar.layers[key]
        local level=parent:GetFrameLevel()+1
        if layer:GetFrameLevel()~=level then layer:SetFrameLevel(level) end
        parent=layer
    end
end

local function Rest(point)
    point.active:SetAlpha(point.full and 1 or 0)
    point.inactive:SetAlpha(point.full and 0 or 1)
    point.icon:SetAlpha(point.full and 1 or 0)
    point.glow:SetAlpha(0)
    point.fx:SetAlpha(0)
    point.frameGlow:SetAlpha(0)
    point.slash:SetAlpha(0)
    point.elapsed = nil
end

local function Animate(point, t)
    if point.full then
        -- RogueComboPointTemplate: unchargedEmptyToUnchargedFull (0.57 s).
        point.icon:SetAlpha(t < .27 and Alpha(t,0,.1,0,.5) or Alpha(t,.27,.27,.5,1))
        point.active:SetAlpha(Alpha(t,.2,.17,0,1))
        point.inactive:SetAlpha(Alpha(t,.37,.1,1,0))
        point.glow:SetAlpha(t < .17 and Alpha(t,0,.17,0,1) or Alpha(t,.17,.4,1,0))
        Icons.UpdateRogueSlash(point.slash,t)
    else
        -- RogueComboPointTemplate: unchargedFullToUnchargedEmpty (0.5 s).
        point.frameGlow:SetAlpha(Alpha(t,0,.5,1,0))
        point.icon:SetAlpha(Alpha(t,0,.17,1,0))
        point.fx:SetAlpha(Alpha(t,0,.4,1,0))
        point.active:SetAlpha(Alpha(t,.2,.17,1,0))
        point.inactive:SetAlpha(Alpha(t,.37,.1,0,1))
    end
end

-- Fade the entire nameplate row (including empty rims/shadows) on the same
-- update clock as its 0.5s spend effect. Reversals start from current alpha.
local function ClearRowFade(bar)
    bar._rowFadeElapsed, bar._rowFadeFrom, bar._rowFadeTo = nil, nil, nil
end
local function FadeRow(bar, alpha)
    bar._rowFadeElapsed, bar._rowFadeFrom, bar._rowFadeTo = 0, bar:GetAlpha(), alpha
end

function Combo.Finish(bar, hiding)
    ClearRowFade(bar)
    bar:SetScript("OnUpdate",nil)
    for _,point in ipairs(bar.points) do Rest(point) end
    if not hiding and bar.hideWhenEmpty and bar.count==0 then bar:Hide() end
end
function Combo.Reset(bar)
    ClearRowFade(bar)
    if bar._nameplateAnimation then bar:SetAlpha(1) end
    bar._dismissing=nil
    bar.count=nil
    bar:SetScript("OnUpdate",nil)
    for _,point in ipairs(bar.points) do point.full=nil;Rest(point) end
end

local function OnUpdate(self, elapsed)
    local running = false
    if self._rowFadeElapsed then
        self._rowFadeElapsed = self._rowFadeElapsed + elapsed
        self:SetAlpha(Alpha(self._rowFadeElapsed, 0, .5, self._rowFadeFrom, self._rowFadeTo))
        if self._rowFadeElapsed >= .5 then ClearRowFade(self) else running = true end
    end
    for _, point in ipairs(self.points) do
        if point.elapsed then
            point.elapsed = point.elapsed + elapsed
            if point.elapsed >= (point.full and .57 or .5) then
                Rest(point)
            else
                Animate(point, point.elapsed)
                running = true
            end
        end
    end
    if not running then Combo.Finish(self) end
end

function Combo.Update(bar, count, animate)
    SyncLayers(bar)
    count = Icons.Bounded(count,0,0,MAX_POINTS)
    local visible = bar:IsVisible()
    if bar._nameplateAnimation and visible and animate then
        if count==0 and bar.hideWhenEmpty and (bar.count or 0)>0 and bar._rowFadeTo~=0 then
            FadeRow(bar, 0)
        elseif count>0 and bar._rowFadeTo==0 then
            FadeRow(bar, 1)
        end
    end
    bar.count = count
    local running = bar._rowFadeElapsed ~= nil
    for i, point in ipairs(bar.points) do
        local full = i <= count
        if point.full ~= full then
            local previous = point.full
            point.full = full
            Rest(point)
            if animate and visible and previous ~= nil then
                point.elapsed = 0
                Animate(point, 0)
            end
        end
        running = running or point.elapsed ~= nil
    end
    bar:SetScript("OnUpdate", running and OnUpdate or nil)
    if not running and bar.hideWhenEmpty and count==0 then bar:Hide() end
end

-- Nameplate target transitions reuse the same PRD gain/spend timeline.
-- Seed an empty row before first Show so nil state does not skip gain effects.
function Combo.ShowNameplate(bar, count, fresh, animate)
    bar._nameplateAnimation=true
    fresh = fresh or bar._dismissing
    if fresh then
        local alpha = count>0 and bar:IsVisible() and bar._rowFadeTo==0 and bar:GetAlpha()
        Combo.Reset(bar)
        for _, point in ipairs(bar.points) do point.full=false;Rest(point) end
        if alpha then bar:SetAlpha(alpha);FadeRow(bar, 1) end
    end
    bar:Show()
    Combo.Update(bar, count, fresh or animate)
end
function Combo.DismissNameplate(bar)
    if not bar:IsVisible() then bar:Hide();return end
    if bar._dismissing then return end
    bar._dismissing=true
    Combo.Update(bar, 0, true)
end

function Combo.Create(parent,name)
    local bar=CreateFrame("Frame",name,parent)
    bar:Hide();bar:EnableMouse(false);bar.points={}
    bar.layers={}
    local parent=bar
    for _,key in ipairs(layerOrder) do
        local layer=CreateFrame("Frame",nil,parent)
        layer:EnableMouse(false)
        layer:SetAllPoints(bar)
        layer:SetFrameLevel(parent:GetFrameLevel()+1)
        bar.layers[key]=layer
        parent=layer
    end
    for i = 1, MAX_POINTS do
        local point = CreateFrame("Frame", nil, bar)
        point:EnableMouse(false)
        point:SetSize(POINT_SIZE, POINT_SIZE)
        local function Sprite(key)
            local box = sprites[key]
            local texture = bar.layers[key]:CreateTexture(nil, "ARTWORK")
            texture:SetTexture(TEXTURE)
            Icons.SetSprite(texture,box,1024,512)
            texture:SetPoint("CENTER", point, "CENTER", 0, key == "shadow" and -4 or 0)
            point[key] = texture
        end
        Sprite("shadow")
        Sprite("active"); Sprite("inactive")
        Sprite("glow"); Sprite("icon")
        Sprite("fx"); Sprite("frameGlow")
        point.slash = bar.layers.slash:CreateTexture(nil, "ARTWORK")
        point.slash:SetTexture(TEXTURE)
        point.slash:SetSize(43,43)
        point.slash:SetPoint("CENTER", point, "CENTER", 0, 0)
        Rest(point)
        bar.points[i] = point
    end
    bar:SetScript("OnShow",function(self) SyncLayers(self);RefreshAuraLift(self) end)
    bar:SetScript("OnHide",function(self)
        Combo.Finish(self,true)
        self._dismissing=nil
        if self._auraRoot then Combo.BindNameplate(self,nil) end
    end)
    return bar
end

function Combo.Layout(bar,anchor,settings,inheritScale)
    SyncLayers(bar)
    Icons.Layout(bar,settings,"combo",POINT_SIZE,.8,"BOTTOM",0,4)
    -- Legion rows follow the plate even above the atlas pixel-density cap.
    -- Other hosts retain the shared resource icon limit.
    if inheritScale then bar:SetScale(Icons.Bounded(settings.comboScale,.8,.1,2)) end
    local bottom=(settings.comboAnchor or "BOTTOM")=="BOTTOM"
    bar:ClearAllPoints()
    bar._auraAnchor = anchor
    bar._auraY = (bottom and -3 or 3)+Icons.Bounded(settings.comboY,0,-200,200)
    bar:SetPoint(bottom and "TOP" or "BOTTOM",anchor,bottom and "BOTTOM" or "TOP",
        Icons.Bounded(settings.comboX,0,-200,200), bar._auraY)
    bar._auraAbove = not bottom
    RefreshAuraLift(bar)
end
