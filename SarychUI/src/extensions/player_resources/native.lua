-- The existing PRD art follows a native projected player anchor. No unit frame
-- button or nameplate token is created, so it cannot acquire a native hitbox.
local module = SarychUI.modules.player_resources
local function API()
    local root = _G.Sarych
    local api = type(root) == "table" and root.PersonalResource
    if type(api) == "table" and type(api.IsReady) == "function" and api.IsReady()
        and type(api.SetEnabled) == "function" and type(api.GetPosition) == "function" then return api end
end
function module:NativeResourcesAvailable()
    local compat = SarychUI.Compatibility
    return compat and compat.IsAwesomeWotlkEnabled and compat:IsAwesomeWotlkEnabled() and API() ~= nil
end
-- Class resources use the ordinary player panel, with or without projection.
function module:ClassResourcesEnabled()
    local db = self:DB()
    return db and db.enabled and true or false
end
function module:NativeResourcesEnabled()
    return self:ClassResourcesEnabled() and self:Flag("plate", "nativeAnchor", false) and self:NativeResourcesAvailable() or false
end
local function Mouse(frame, disabled, saved)
    if frame.EnableMouse and frame.IsMouseEnabled then
        if disabled then
            if saved[frame] == nil then saved[frame] = frame:IsMouseEnabled() and true or false end
            frame:EnableMouse(false)
        elseif saved[frame] ~= nil then frame:EnableMouse(saved[frame]); saved[frame] = nil end
    end
    if frame.GetChildren then
        for _, child in ipairs({frame:GetChildren()}) do Mouse(child, disabled, saved) end
    end
end
function module:AnchorResourceCompanion(frame, sub)
    local plate = _G.SarychUIPlayerPlate
    if sub == "plate" or not plate or not self:NativeResourcesEnabled() then return false end
    local t, p = self:Sub(sub) or {}, self:Sub("plate") or {}
    local function axis(point, low, high)
        if point:find(low) then return 0 elseif point:find(high) then return 1 else return 0.5 end
    end
    local from, to = p.relativePoint or "CENTER", t.relativePoint or "CENTER"
    local ratio = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
    local plateRatio = plate:GetEffectiveScale() / frame:GetEffectiveScale()
    local dx = (axis(to,"LEFT","RIGHT") - axis(from,"LEFT","RIGHT")) * UIParent:GetWidth() * ratio
    local dy = (axis(to,"BOTTOM","TOP") - axis(from,"BOTTOM","TOP")) * UIParent:GetHeight() * ratio
    frame:ClearAllPoints()
    frame:SetPoint(t.point or "CENTER", plate, p.point or "CENTER",
        dx + (t.x or 0) - (p.x or 0) * plateRatio, dy + (t.y or 0) - (p.y or 0) * plateRatio)
    return true
end
function module:ConfigureNativeResources()
    local active = self:NativeResourcesEnabled()
    local panel = SarychUI.PositionDragPanel
    if active and panel and panel.IsOpen and panel:IsOpen() and panel.GetFrameId then
        local id = panel:GetFrameId()
        for _, info in pairs(self._resourceFrames or {}) do
            if info.id == id then panel:Close(false); break end
        end
    end
    self._nativeMouse = self._nativeMouse or {}
    self._nativeActive = active
    for frame, info in pairs(self._resourceFrames or {}) do
        if active then
            self:StopDrag(info.id)
            if info.sub ~= "plate" then self:AnchorResourceCompanion(frame, info.sub) end
            Mouse(frame, true, self._nativeMouse)
        else
            Mouse(frame, false, self._nativeMouse)
            self:ApplyPoint(frame, info.sub)
            self:UpdateDrag(info.id, info.sub)
        end
    end
    self._nativeX, self._nativeY, self._nativeSerial, self._nativeTime = nil, nil, nil, nil
    local plate = _G.SarychUIPlayerPlate
    if plate then plate._nativeProjectionHidden = active; plate._wanted = nil end
    if self.RefreshComboPoints then self:RefreshComboPoints() end
    if self.RefreshNativeRunes then self:RefreshNativeRunes() end
    if self.RefreshNativeTotems then self:RefreshNativeTotems() end
end
local function Finite(v) return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge end
function module:TickNativeResources()
    local active = self:NativeResourcesEnabled()
    if active ~= self._nativeActive then self:ConfigureNativeResources() end
    local api, plate = API(), _G.SarychUIPlayerPlate
    -- Keep publishing positions through fade-out; visibility policy is not the
    -- same as whether the panel is still being drawn this frame.
    local projecting = active and (self:IsPlayerPanelWanted()
        or (plate and plate:IsShown() and plate:GetAlpha() > 0))
    if api then api.SetEnabled(projecting and true or false) end
    if not active or not plate then return end
    local x, y, serial = api.GetPosition()
    local now = GetTime()
    if serial ~= self._nativeSerial then self._nativeSerial, self._nativeTime = serial, now end
    local valid = projecting and Finite(x) and Finite(y) and self._nativeTime and now - self._nativeTime < 0.5
    plate._nativeProjectionHidden = not valid
    if not valid then return end
    local scale = WorldFrame:GetEffectiveScale() / plate:GetEffectiveScale()
    local width, height = WorldFrame:GetWidth() * scale, WorldFrame:GetHeight() * scale
    local bottom = math.max(0, math.min(0.45, self:Num("plate", "nativeBottomInset", 0.2)))
    local top = math.max(0, math.min(0.5, self:Num("plate", "nativeTopInset", 0.5)))
    -- Keep horizontal placement stable while strafing/turning. The projected
    -- position still supplies height and validity; nativeX remains editable.
    x = math.max(plate:GetWidth() / 2, math.min(width - plate:GetWidth() / 2,
        width * 0.5 + self:Num("plate", "nativeX", 0)))
    y = math.max(math.max(height * bottom, plate:GetHeight()), math.min(height * (1 - top),
        y * height + self:Num("plate", "nativeY", -40)))
    if not self._nativeX or math.abs(x - self._nativeX) > 0.05 or math.abs(y - self._nativeY) > 0.05 then
        plate:ClearAllPoints()
        plate:SetPoint("TOP", WorldFrame, "BOTTOMLEFT", x, y)
        self._nativeX, self._nativeY = x, y
    end
end
function module:StopNativeResources()
    local api = API()
    if api then api.SetEnabled(false) end
    for frame in pairs(self._resourceFrames or {}) do Mouse(frame, false, self._nativeMouse or {}) end
    self._nativeActive = nil
end

local function Text(ru, en)
    local locale = SarychUI.GetUILocale and SarychUI:GetUILocale() or GetLocale()
    return locale == "ruRU" and ru or en
end
function module:GetNativeResourceOptions()
    local function moduleOff() return not module:DB().enabled end
    local function unavailable() return moduleOff() or not module:NativeResourcesAvailable() end
    -- All class rows use the same standard header, select and range contract.
    local function resourceGroup(prefix, flag, title, order, supported, refreshMethod, maxMethod, defaultScale, defaultAnchor, defaultY, defaultSpacing)
        local function unavailable()
            return not module:ClassResourcesEnabled() or not module[supported] or not module[supported](module)
        end
        local function off() return unavailable() or not module:Flag("plate",flag,false) end
        local function refreshRow()
            if module[refreshMethod] then module[refreshMethod](module) end
            if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
        end
        local function range(suffix,name,min,max,fallback,order,step)
            local key=prefix..suffix
            local function upper() return type(max)=="function" and max() or max end
            return {type="range",name=name,min=min,max=upper(),step=step or 1,order=order,disabled=off,
                get=function()
                    local value=module:Num("plate",key,fallback)
                    return math.min(upper(),math.max(min,Finite(value) and value or fallback))
                end,
                set=function(_,value)
                    if off() or not Finite(value) then return end
                    module:Sub("plate")[key]=math.min(upper(),math.max(min,value)); refreshRow()
                end}
        end
        local group = {type="group",name=title,inline=true,suiTwoCol=true,
            suiHeaderToggleKey="enabled",suiBodyDisabled=off,order=order,
            hidden=function() return not module[supported] or not module[supported](module) end,args={
            enabled={type="toggle",name="ui.enable_a54eaf37",order=0,disabled=unavailable,
                get=function() return module:Flag("plate",flag,false) end,
                set=function(_,value)
                    if unavailable() then return end
                    module:Sub("plate")[flag]=value and 1 or 0; refreshRow()
                end},
            anchor={type="select",name="ui.personal_resources.combo_anchor",order=1,width="full",
                values={__order={"TOP","BOTTOM"},TOP="ui.attack.position.top",BOTTOM="ui.attack.position.bottom"},
                disabled=off,
                get=function() return (module:Sub("plate")[prefix.."Anchor"] or defaultAnchor)=="BOTTOM" and "BOTTOM" or "TOP" end,
                set=function(_,value)
                    if off() or (value~="TOP" and value~="BOTTOM") then return end
                    module:Sub("plate")[prefix.."Anchor"]=value; refreshRow()
                end},
            y=range("Y","ui.personal_resources.combo_y",-200,200,defaultY or 0,2),
            spacing=range("Spacing","ui.personal_resources.combo_spacing",0,20,defaultSpacing or 4,3),
            scale=range("Scale","ui.scale_e037e967",.1,
                function() return math.floor((module[maxMethod] and module[maxMethod](module) or 2)*100)/100 end,
                defaultScale,4,.01),
        }}
        if prefix=="nativeTotem" then
            group.args.timerScale=range("TimerScale",Text("Масштаб нижнего таймера","Lower timer scale"),.5,2,1.6,5,.05)
        end
        return group
    end
    local function refresh()
        module:Refresh()
        if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
    end
    local function range(key, ru, en, min, max, step, fallback, order)
        return {type="range", name=Text(ru,en), min=min,max=max,step=step,order=order,
            disabled=function() return not module:NativeResourcesEnabled() end,
            get=function() return module:Num("plate",key,fallback) end,
            set=function(_,v)
                if not module:NativeResourcesEnabled() or not Finite(v) then return end
                module:Sub("plate")[key]=math.max(min,math.min(max,v)); refresh()
            end}
    end
    local dragon = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
    local page = {type="group", order=1,
        name=function() return dragon .. Text("Динамический индикатор", "Dynamic indicator") end,
        suiDetailTitleHighlight=true, suiMuted=moduleOff, suiClientModeNote=true,
        suiTitleAccent=true, suiLiveBodyDisabled=true,
        suiBodyDisabled=moduleOff,
        args={
            enabled={type="toggle",order=0,width="full",name="ui.enable_a54eaf37",disabled=unavailable,
                get=function() return module:Flag("plate","nativeAnchor",false) end,
                set=function(_,v) if unavailable() then return end; module:Sub("plate").nativeAnchor=v and 1 or 0; refresh() end},
            controls={type="group",name="",inline=true,suiTwoCol=true,order=1,
                suiBodyDisabled=function() return not module:NativeResourcesEnabled() end,args={
            x=range("nativeX","Смещение по горизонтали","Horizontal offset",-400,400,1,0,2),
            y=range("nativeY","Смещение по вертикали","Vertical offset",-400,400,1,-40,3),
            top=range("nativeTopInset","Отступ от верхнего края","Top screen inset",0,0.5,0.01,0.5,4),
            bottom=range("nativeBottomInset","Отступ от нижнего края","Bottom screen inset",0,0.45,0.01,0.2,5),
            }},
            combo=resourceGroup("combo","showComboPoints","ui.personal_resources.combo_title",2,
                "ComboPointsSupported","RefreshComboPoints","ComboPointsMaxScale",.75,"BOTTOM",0,15),
            runes=resourceGroup("nativeRune","showNativeRunes","ui.personal_resources.runes_title",3,
                "NativeRunesSupported","RefreshNativeRunes","NativeRunesMaxScale",.85,"BOTTOM",1,0),
            totems=resourceGroup("nativeTotem","showNativeTotems","ui.personal_resources.totems_title",4,
                "NativeTotemsSupported","RefreshNativeTotems","NativeTotemsMaxScale",.8,"BOTTOM",0,0),
        }}
    if module.GetPersonalAuraOptions then page.args.auras=module:GetPersonalAuraOptions() end
    page.suiTabBarExtra = {type="execute", name="ui.common.reset",
        suiButtonStyle={fitTextWidth=true,paddingX=8,compact=true},
        disabled=function() return not module:NativeResourcesEnabled() end,
        func=function()
            if not module:NativeResourcesEnabled() or not SarychUI.ShowReloadPopup then return end
            local profile, backend = module:DB(), _G.Sarych
            SarychUI:ShowReloadPopup(Text("Сбросить настройки динамического индикатора?", "Reset dynamic indicator settings?"), nil, function()
                if not module:NativeResourcesEnabled() or module:DB() ~= profile or _G.Sarych ~= backend then return end
                local settings = module:Sub("plate")
                local defaults = SarychUI.defaults and SarychUI.defaults.profile.modules.player_resources.plate or {}
                settings.nativeX, settings.nativeY = defaults.nativeX or 0, defaults.nativeY or -40
                settings.nativeTopInset, settings.nativeBottomInset = defaults.nativeTopInset or 0.5, defaults.nativeBottomInset or 0.2
                refresh()
            end)
        end}
    return {type="group",order=4,name=function() return dragon .. SarychUI:T("ui.nameplates.flexible.title") end,
        disabled=moduleOff,suiMuted=moduleOff,suiTwoPane=true,suiSingleDetail=true,args={dynamic=page}}
end
