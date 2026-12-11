-- Legion 24920 NameplateBuffButtonTemplate: 20x14 cell, 18x12 crop,
-- four-unit spacing and the health bar's left edge. Wrath uses an explicit
-- own-source/duration rule instead of Legion-only nameplate aura flags.
local module = SarychUI.modules.player_resources
local Tracking, Cooldown = SarychUI.AuraTracking, SarychUI.TextureCooldown
local row
local Refresh
local function Enabled()
    local db = module:DB()
    return db and db.enabled and module:Flag("plate", "showPersonalAuras", true)
end
local function Clear(cell)
    Cooldown.Clear(cell)
    Cooldown.Clear(cell.artwork)
    cell.finish, cell.duration = nil, nil
    cell:SetAlpha(1)
    cell._personalFlashAlpha = 1
    cell.timer:Hide(); cell:Hide()
end
local function ClearRow(view)
    view:SetScript("OnUpdate", nil)
    view.flashClock, view.flashAlpha = nil, nil
    for _, cell in ipairs(view.cells) do Clear(cell) end
end
local TIMER_STYLE = {fontSizeMultiplier=1}
local function Timer(cell, now)
    local cc = SarychUI.modules.cc
    if module:Flag("plate", "personalAuraText", true) and cc and cc.UpdateTimerText then
        TIMER_STYLE.fontSizeMultiplier=math.max(.5,math.min(3,module:Num("plate","personalAuraTextScale",1.6)))
        cc:UpdateTimerText(cell.timer, cell.finish-now, cell.duration, cell, false,TIMER_STYLE)
    else cell.timer:Hide() end
end
local function UpdateFlashClock(view,elapsed)
    if BuffFrame and BuffFrame:IsVisible() then
        view.flashAlpha=BuffFrame.BuffAlphaValue
    elseif BuffFrame_OnUpdate then
        -- The stock buff frame can be hidden by other UI settings. Reuse its
        -- original clock function without showing or modifying that frame.
        view.flashClock=view.flashClock or {BuffFrameUpdateTime=0,
            BuffFrameFlashTime=0,BuffFrameFlashState=1,BuffAlphaValue=1}
        BuffFrame_OnUpdate(view.flashClock,elapsed)
        view.flashAlpha=view.flashClock.BuffAlphaValue
    end
end
local function Flash(cell, remaining)
    local alpha = 1
    if module:Flag("plate","personalAuraFlash",true) and remaining < (BUFF_WARNING_TIME or 31) then
        -- Share Blizzard's phase, including its .75/.75 cycle and .3 minimum.
        alpha = cell:GetParent().flashAlpha or (BuffFrame and BuffFrame.BuffAlphaValue) or 1
    end
    if cell._personalFlashAlpha ~= alpha then
        cell:SetAlpha(alpha)
        cell._personalFlashAlpha = alpha
    end
end
function module:IsPersonalAuraBlacklisted(id)
    local db = self:DB()
    local entries = db and db.personalAuraBlacklist
    if not entries then return false end
    if self._personalAuraBlacklistEntries ~= entries or not self._personalAuraBlacklistIndex then
        self._personalAuraBlacklistEntries = entries
        self._personalAuraBlacklistIndex = Tracking:BuildSpellIndex(entries)
    end
    return Tracking:ResolveSpell(entries,id,self._personalAuraBlacklistIndex) == true
end
function module:OnPersonalAuraBlacklistChanged()
    self._personalAuraBlacklistIndex = nil
    self:RefreshPersonalAuras()
end
local function Cell(view, index)
    local cell = view.cells[index]
    if cell then return cell end
    local create = view.preview and SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
    cell = create("Frame", nil, view, nil, "player_resources.aura")
    cell:SetSize(20,14)
    -- This display has no hitbox, including when projected onto the character.
    cell:EnableMouse(false)
    cell.__sary_personalResource = true
    local border = cell:CreateTexture(nil,"BACKGROUND")
    border:SetAllPoints(); border:SetTexture(0,0,0,1)
    -- Cooldown artwork lives on an inset child: its BACKGROUND layer cannot
    -- cover the black cell surround, and text stays above the radial overlay.
    local artwork = create("Frame",nil,cell,nil,"player_resources.aura.art")
    cell.artwork = artwork
    -- Two atlas layers give the elapsed sector about 70% darkness, while
    -- leaving the uncovered icon and the bright sweep edge intact.
    artwork.__suiTextureCooldownDarkenAlpha = .8
    artwork:SetSize(18,12); artwork:SetPoint("CENTER",cell,"CENTER",0,0)
    cell.icon = artwork:CreateTexture(nil,"ARTWORK")
    cell.icon:SetAllPoints(); cell.icon:SetTexCoord(.05,.95,.1,.6)
    local textHost = create("Frame",nil,artwork,nil,"player_resources.aura.text")
    textHost:SetAllPoints(); textHost:SetFrameLevel(artwork:GetFrameLevel()+2)
    cell.timer = textHost:CreateFontString(nil,"OVERLAY")
    cell.timer:SetPoint("CENTER",cell,"CENTER",0,0)
    cell.count = textHost:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
    cell.count:SetPoint("BOTTOMRIGHT",cell,"BOTTOMRIGHT",3,-2)
    cell:SetPoint("LEFT",view,"LEFT",(index-1)*24,0)
    view.cells[index] = cell
    return cell
end
local function Draw(view,index,texture,count,duration,finish)
    local cell = Cell(view,index)
    cell.icon:SetTexture(texture)
    cell.count:SetText(count and count>1 and count or "")
    cell.duration,cell.finish=duration,finish
    cell:Show()
    local radial=module:Flag("plate","personalAuraCooldown",true)
    if view.preview then
        if radial then Cooldown.SetProgress(cell.artwork,cell.icon,.5) else Cooldown.Clear(cell.artwork) end
    else
        Cooldown.Set(cell.artwork,cell.icon,finish,duration,radial)
        -- Expiry still works with both countdown layers disabled.
        Cooldown.WatchExpiration(cell,finish,Refresh)
    end
    Timer(cell,GetTime())
    if module:Flag("plate","personalAuraFlash",true) then UpdateFlashClock(view,0) end
    Flash(cell,finish-GetTime())
end
local function Alignment()
    local cfg=module:Sub("plate")
    local value=cfg and cfg.personalAuraAlignment
    return (value=="CENTER" or value=="RIGHT") and value or "LEFT"
end
local function Layout(view,health,count)
    local scale=math.max(.5,math.min(3,module:Num("plate","personalAuraScale",1.3)))
    view:SetScale(scale)
    -- Health and the aura view share the plate parent, so its scale cancels.
    -- Fit complete 20-unit cells plus four-unit gaps; never truncate auras.
    local available=math.max(0,health:GetWidth()*health:GetScale()/scale)
    local columns=math.max(1,math.floor((available+4+.00001)/24))
    local width=math.max(20,math.min(count,columns)*24-4)
    local rows=math.max(1,math.ceil(count/columns))
    view:SetSize(width,rows*18-4)
    view:ClearAllPoints()
    local alignment=Alignment()
    if alignment=="CENTER" then view:SetPoint("BOTTOM",health,"TOP",0,5)
    elseif alignment=="RIGHT" then view:SetPoint("BOTTOMRIGHT",health,"TOPRIGHT",1,5)
    else view:SetPoint("BOTTOMLEFT",health,"TOPLEFT",-1,5) end
    -- Each partial row keeps the selected alignment; overflow grows upward.
    for index=1,count do
        local cell=view.cells[index]
        local rowIndex=math.floor((index-1)/columns)
        local column=(index-1)%columns
        local rowCount=math.min(columns,count-rowIndex*columns)
        local x=column*24
        if alignment=="CENTER" then x=x+(width-(rowCount*24-4))/2
        elseif alignment=="RIGHT" then x=-x end
        local y=rowIndex*18
        local point=alignment=="RIGHT" and "BOTTOMRIGHT" or "BOTTOMLEFT"
        if cell._personalAuraPoint~=point or cell._personalAuraX~=x or cell._personalAuraY~=y then
            cell:ClearAllPoints()
            cell:SetPoint(point,view,point,x,y)
            cell._personalAuraPoint,cell._personalAuraX,cell._personalAuraY=point,x,y
        end
    end
end
function module:CreatePersonalAuraView(parent,preview)
    local create = preview and SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame
    local view=create("Frame",nil,parent,nil,"player_resources.auras")
    view.preview,view.cells=preview,{}
    view:EnableMouse(false)
    view:SetScript("OnHide",ClearRow)
    return view
end
local function Tick(view,elapsed)
    if module:Flag("plate","personalAuraFlash",true) then UpdateFlashClock(view,elapsed) end
    view.elapsed=(view.elapsed or 0)+elapsed
    local textDue=view.elapsed>=.1
    if textDue then view.elapsed=0 end
    local now=GetTime()
    for _,cell in ipairs(view.cells) do
        if cell.finish then
            Flash(cell,view.preview and cell.duration*.5 or cell.finish-now)
            if textDue and not view.preview then Timer(cell,now) end
        end
    end
end
Refresh=function()
    if not row or not Enabled() or not row:IsVisible() then return end
    local maxDuration=math.max(1,math.min(300,module:Num("plate","personalAuraDuration",60)))
    local now,count=GetTime(),0
    for index=1,40 do
        local name,_,texture,stacks,_,duration,finish,caster,_,_,id=Tracking.UnitBuff("player",index)
        if not name then break end
        if texture and Tracking:IsPlayerSource(caster) and duration and duration>0
            and duration<maxDuration and finish and finish>now and not module:IsPersonalAuraBlacklisted(id) then
            count=count+1
            Draw(row,count,texture,stacks,duration,finish)
        end
    end
    for index=count+1,#row.cells do Clear(row.cells[index]) end
    Layout(row,_G.SarychUIPlayerPlate.healthbar,count)
    row.elapsed=0
    row:SetScript("OnUpdate",count>0 and (module:Flag("plate","personalAuraText",true)
        or module:Flag("plate","personalAuraFlash",true)) and Tick or nil)
end
function module:DisablePersonalAuras()
    Tracking:Unsubscribe("personalResourceAuras")
    if row then ClearRow(row);row:Hide() end
    local auras=SarychUI.modules.auras
    local window=auras and auras.consolidationExceptionsWindow
    if window and window.listKey=="personalAuraBlacklist" then window:Hide() end
end
function module:RefreshPersonalAuras()
    local plate=_G.SarychUIPlayerPlate
    if not Enabled() or not plate or not plate.healthbar then self:DisablePersonalAuras();return end
    if not row then
        row=self:CreatePersonalAuraView(plate,false)
        self.personalAuraRow=row
        row:SetScript("OnShow",function() Tracking:Invalidate(UnitGUID("player"));Refresh() end)
    end
    Tracking:Subscribe("personalResourceAuras",function(unit)
        if unit=="player" or (unit and UnitIsUnit(unit,"player")) then Refresh() end
    end)
    row:Show();Refresh()
end
function module:PreviewPersonalAuras(parent,health)
    if not parent.personalAuraRow then parent.personalAuraRow=self:CreatePersonalAuraView(parent,true) end
    local view=parent.personalAuraRow
    if not Enabled() then ClearRow(view);view:Hide();return end
    view:Show()
    local limit=math.max(1,math.min(300,self:Num("plate","personalAuraDuration",60)))
    local duration=math.min(20,limit*.5)
    for i,id in ipairs({5384,1953,16870,1719,12042,10060}) do
        local _,_,texture=GetSpellInfo(id)
        Draw(view,i,texture or "Interface\\Icons\\INV_Misc_QuestionMark",i==2 and 2 or 1,duration,GetTime()+duration*.5)
    end
    Layout(view,health,6)
    view:SetScript("OnUpdate",module:Flag("plate","personalAuraFlash",true) and Tick or nil)
end
function module:GetPersonalAuraOptions()
    local function off() return not Enabled() end
    local function update()
        module:RefreshPersonalAuras()
        if SarychUI.PlayerResourcesPreview then SarychUI.PlayerResourcesPreview:RefreshAll() end
        if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
    end
    local function toggle(key,name,order,default)
        return {type="toggle",name=name,order=order,disabled=off,
            desc=key=="personalAuraFlash" and "ui.personal_resources.auras_flash_desc" or nil,
            get=function() return module:Flag("plate",key,default) end,
            set=function(_,value) module:Sub("plate")[key]=value and 1 or 0;update() end}
    end
    local function range(key,name,order,min,max,step,default)
        return {type="range",name=name,order=order,min=min,max=max,step=step,disabled=off,
            get=function() return module:Num("plate",key,default) end,
            set=function(_,value)
                if type(value)~="number" or value~=value then return end
                module:Sub("plate")[key]=math.max(min,math.min(max,value));update()
            end}
    end
    local enabled=toggle("showPersonalAuras","ui.enable_a54eaf37",0,true)
    enabled.desc="ui.personal_resources.auras_desc"
    enabled.disabled=function() local db=module:DB();return not db or not db.enabled end
    return {type="group",name="ui.personal_resources.auras_title",order=6,inline=true,
        suiHeaderAction={type="execute",name="ui.common.reset",
            suiButtonStyle={fitTextWidth=true,paddingX=8,compact=true},disabled=enabled.disabled,
            func=function()
                if enabled.disabled() then return end
                local db=module:DB()
                local defaults=SarychUI.defaults.profile.modules.player_resources.plate
                local settings=module:Sub("plate")
                for _,key in ipairs({"showPersonalAuras","personalAuraDuration","personalAuraScale",
                    "personalAuraAlignment","personalAuraCooldown","personalAuraText",
                    "personalAuraTextScale","personalAuraFlash"}) do settings[key]=defaults[key] end
                db.personalAuraBlacklist={}
                module._personalAuraBlacklistIndex=nil
                local auras=SarychUI.modules.auras
                local window=auras and auras.consolidationExceptionsWindow
                if window and window.listKey=="personalAuraBlacklist" and window:IsShown() then window:RefreshList() end
                update()
                local core=SarychUI._activeOptionsCore or SarychUI.OptionsCore
                if core and core.OnSettingChanged then core:OnSettingChanged() end
            end},
        suiHeaderToggleKey="enabled",suiBodyDisabled=off,suiTwoCol=true,args={
            enabled=enabled,
            preview={type="description",name="",order=1,width="full",suiPreview="PlayerResourcesPreview"},
            duration=range("personalAuraDuration","ui.personal_resources.auras_duration",2,1,300,1,60),
            scale=range("personalAuraScale","ui.scale_e037e967",3,.5,3,.05,1.3),
            alignment={type="select",name="ui.personal_resources.auras_alignment",order=3.1,disabled=off,
                values={__order={"LEFT","CENTER","RIGHT"},LEFT="ui.nameplates.legion_name_left",
                    CENTER="ui.nameplates.legion_name_center",RIGHT="ui.nameplates.legion_name_right"},
                get=Alignment,set=function(_,value)
                    if value~="LEFT" and value~="CENTER" and value~="RIGHT" then return end
                    module:Sub("plate").personalAuraAlignment=value;update()
                end},
            cooldown=toggle("personalAuraCooldown","ui.personal_resources.auras_cooldown",4,true),
            text=toggle("personalAuraText","ui.personal_resources.auras_text",5,true),
            textScale=range("personalAuraTextScale","ui.personal_resources.auras_text_scale",5.1,.5,3,.05,1.6),
            flash=toggle("personalAuraFlash","ui.personal_resources.auras_flash",6,true),
            blacklist={type="execute",name="ui.visibility.blacklist",order=7,disabled=off,
                func=function() SarychUI.modules.auras:OpenConsolidationExceptions("personalAuraBlacklist") end},
        }}
end
