-- Thin module adapter: swing timing is owned by LibSwingTimer, rendering by TimingBars.
local SUI = SarychUI
local module = SUI.modules.castbar
local A = {bars={}, active=false}
module.AttackTimers = A
local HANDS={"mainhand","offhand","ranged"}
local SLOTS={mainhand=16,offhand=17,ranged=18}
local ICON_SAMPLES={mainhand="Interface\\Icons\\INV_Sword_04",
    offhand="Interface\\Icons\\INV_Weapon_ShortBlade_05",ranged="Interface\\Icons\\INV_Weapon_Bow_07"}
local EVENTS={"SWING_START","SWING_UPDATE","SWING_STOP","SWING_WEAPONS","SWING_STATE"}
local TEST_SPEED={mainhand=2.6,offhand=1.8,ranged=2.9}
local TASK="castbar.attackTimers"
local function Lib() return LibStub("LibSwingTimer-1.0") end
local function Config(key)
    local db=module:DB()
    db[key]=db[key] or {}
    return db[key]
end
function A:Config(key) return Config(key) end
function A:HandLabel(hand)
    if hand=="mainhand" then
        local link=GetInventoryItemLink("player",16)
        if link and select(9,GetItemInfo(link))=="INVTYPE_2HWEAPON" then return SUI:T("ui.attack.twohand") end
    end
    return SUI:T("ui.attack."..hand)
end
function A:WeaponIcon(hand, preview)
    local texture=GetInventoryItemTexture("player",SLOTS[hand])
    if texture or not preview then return texture end
    return ICON_SAMPLES[hand]
end
function A:Ensure()
    if self.holder then return end
    self.holder=CreateFrame("Frame","SarychUI_SwingTimers",UIParent)
    self.holder:SetFrameStrata("MEDIUM")
    for _,hand in ipairs(HANDS) do self.bars[hand]=SUI.TimingBars:Create(self.holder,hand) end
    self.gcd=SUI.TimingBars:Create(UIParent,"gcd")
    self.gcd:SetFrameStrata("MEDIUM")
    self.gcd:Hide()
    self.events=CreateFrame("Frame")
    self.events:SetScript("OnEvent",function(_,event,unit)
        if event=="PLAYER_REGEN_DISABLED" then
            self:SetTest(false)
        elseif event=="UNIT_INVENTORY_CHANGED" and unit=="player" then
            self:Layout()
            if module.RefreshAttackPreviews then module:RefreshAttackPreviews() end
        elseif event=="PLAYER_ENTERING_WORLD" or event=="SPELL_UPDATE_COOLDOWN" or unit=="player" then self:ReadGCD() end
    end)
end
function A:Layout()
    if not self.holder then return end
    local cfg=Config("swing")
    local width,height=SUI.TimingBars:Size(cfg)
    local _,_,top,bottom=SUI.TimingBars:TextMargins(cfg,width)
    self.holder:SetSize(width,#HANDS*(height+top+bottom+4)-4)
    self.holder:SetScale(SUI.TimingBars:Scale(cfg))
    self.holder:SetAlpha(cfg.alpha or 1)
    self.holder:ClearAllPoints()
    self.holder:SetPoint(cfg.point or "CENTER",UIParent,cfg.relativePoint or "CENTER",cfg.x or 0,cfg.y or -180)
    for _,hand in ipairs(HANDS) do
        local bar=self.bars[hand]
        SUI.TimingBars:Layout(bar,width,height,cfg,(cfg.icon or SUI.TimingBars:Style(cfg)=="icon") and self:WeaponIcon(hand,self.testing or self.editing))
        bar.label:SetText(" "..self:HandLabel(hand).." ")
        local position=self:HandPosition(hand)
        SUI.RelativePosition:Apply("CastbarSwing_"..hand,bar,self:HandAnchor(hand),position.x or 0,position.y or 0)
        if SUI.DragMode:GetFrameData("CastbarSwing_"..hand) then SUI.DragMode:RefreshDragOverlay("CastbarSwing_"..hand) end
    end
    self:LayoutGCD()
end
function A:LayoutGCD()
    if not self.gcd then return end
    local cfg=Config("gcd")
    local host=module:GetStyleFrame("player") or CastingBarFrame
    if not host then return end
    SUI.TimingBars:LayoutGCD(self.gcd,host,cfg,module:IsDragonflight())
    if self.showTestCast and self.testCast then self.testCast:Refresh(host,module:IsDragonflight()) end
end
function A:IsHandActive(hand)
    local lib=Lib()
    return self.swingOn and Config("swing")[hand]~=false and lib:HasWeapon(hand)
        and lib:GetAttackMode()==(hand=="ranged" and "ranged" or "melee")
end
function A:Tick(now)
    local pending=false
    local cfg=Config("swing")
    for _,hand in ipairs(HANDS) do
        local bar=self.bars[hand]
        local start,duration,paused=Lib():GetSwing(hand)
        local remaining=start and duration and (start+duration-(paused or now)) or 0
        local enabled=self:IsHandActive(hand)
        if self.testing and self.swingOn and cfg[hand]~=false then
            local duration=TEST_SPEED[hand]
            local elapsed=(now-self.testStart)%duration
            SUI.TimingBars:Draw(bar,elapsed/duration,duration-elapsed);bar:Show()
            pending=true
        elseif self.editing and cfg[hand]~=false then
            SUI.TimingBars:Draw(bar,.6,1.2);bar:Show()
        elseif enabled and remaining>0 then
            SUI.TimingBars:Draw(bar,1-remaining/duration,remaining);bar:Show()
            if not paused then pending=true end
        elseif enabled and start and duration and duration>0
            and ((hand=="ranged" and Lib():IsAutoRepeating())
                or (hand~="ranged" and Lib():IsAutoAttacking())) then
            -- The next combat-log event can arrive after the estimated deadline.
            -- Keep the ready bar visible; only a real swing starts another cycle.
            SUI.TimingBars:Draw(bar,1,0);bar:Show()
        else bar:Hide() end
    end
    if self.testing then
        if self.showTestCast and self.testCast then self.testCast:Draw((now-self.testStart)%5,5);self.testCast:Show() end
        pending=true
    elseif self.testCast then self.testCast:Hide() end
    if self.testing and self.gcdOn then
        local elapsed=(now-self.testStart)%1.5
        SUI.TimingBars:Draw(self.gcd,elapsed/1.5,1.5-elapsed);self.gcd:Show()
    elseif self.gcdStart then
        local remaining=self.gcdStart+self.gcdDuration-now
        if remaining>0 and self.gcdOn then
            SUI.TimingBars:Draw(self.gcd,1-remaining/self.gcdDuration,remaining)
            self.gcd:Show();pending=true
        else self.gcdStart=nil;self.gcd:Hide() end
    end
    if not pending then SUI.UpdateScheduler:UnregisterUpdate(TASK);self.updating=false end
end
function A:Wake()
    if not self.active then return end
    self:Tick(GetTime())
    -- A paused swing does not need animation, but a subsequent callback wakes it.
    local running=self.testing or self.gcdStart~=nil
    for _,hand in ipairs(HANDS) do
        local start,duration,paused=Lib():GetSwing(hand)
        if self.testing and Config("swing")[hand]~=false then running=true end
        if self:IsHandActive(hand) and start and duration and not paused and start+duration>GetTime() then running=true end
    end
    if running and not self.updating then
        self.updating=true
        SUI.UpdateScheduler:RegisterUpdate(TASK,.02,function(now) self:Tick(now) end)
    end
end
function A:OnSwing(event)
    if not self.active then return end
    if event=="SWING_WEAPONS" then self:Layout() end
    self:Wake()
end
function A:ReadGCD()
    if not self.gcdOn then return end
    local start,duration,enabled=GetSpellCooldown(61304)
    if enabled~=0 and start and duration and duration>0 and start+duration>GetTime() then
        self.gcdStart,self.gcdDuration=start,duration
    else self.gcdStart=nil;self.gcd:Hide() end
    self:LayoutGCD();self:Wake()
end
function A:SetTest(enabled)
    if enabled and (InCombatLockdown() or not module:IsEnabled() ) then return end
    self.testing=enabled and true or false
    self.testStart=self.testing and GetTime() or nil
    self:Refresh()
    if SUI.NotifySarychUIOptionsChange then SUI:NotifySarychUIOptionsChange() end
end
function A:Refresh()
    local swing,gcd=Config("swing"),Config("gcd")
    local castEnabled=module:IsEnabled()
    local cc=SUI.modules.cc
    local gcdEnabled=gcd.enabled==true
    if cc and cc.IsGCDBarEnabled then gcdEnabled=cc:IsGCDBarEnabled() end
    if not castEnabled then self.testing=false;self.testStart=nil end
    if not (castEnabled and swing.enabled) and not gcdEnabled and not self.testing then self:Disable();return end
    self:Ensure();self.active=true
    self.showTestCast=self.testing and module:IsCastbarEnabled()
    if self.showTestCast and not self.testCast and SUI.CastbarTimerPreview then
        self.testCast=SUI.CastbarTimerPreview:CreatePlayerTest()
    end
    if not self.showTestCast and self.testCast then self.testCast:Hide() end
    self.swingOn=castEnabled and swing.enabled==true
    self.gcdOn=gcdEnabled
    if self.swingOn and not self.subscribed then
        self.subscribed=true
        for _,event in ipairs(EVENTS) do Lib().RegisterCallback(self,event,"OnSwing") end
    elseif not self.swingOn and self.subscribed then
        Lib().UnregisterAllCallbacks(self);self.subscribed=false
    end
    self.events:UnregisterAllEvents()
    if self.swingOn then self.events:RegisterEvent("UNIT_INVENTORY_CHANGED") end
    if self.testing then self.events:RegisterEvent("PLAYER_REGEN_DISABLED") end
    if self.gcdOn then
        for _,event in ipairs({"SPELL_UPDATE_COOLDOWN","UNIT_SPELLCAST_START","UNIT_SPELLCAST_SUCCEEDED","PLAYER_ENTERING_WORLD"}) do self.events:RegisterEvent(event) end
    else self.gcdStart=nil;self.gcd:Hide() end
    if self.editing and (not self.swingOn or swing[self.editing]==false) then self:CloseMover() end
    self.holder:Show();self:Layout();self:ReadGCD();self:Wake()
end
function A:HandPosition(hand)
    local cfg=Config("swing")
    cfg.positions=cfg.positions or {}
    cfg.positions[hand]=cfg.positions[hand] or {}
    return cfg.positions[hand]
end
function A:HandAnchor(hand)
    local index=hand=="mainhand" and 0 or (hand=="offhand" and 1 or 2)
    local cfg=Config("swing")
    local _,_,top,bottom=SUI.TimingBars:TextMargins(cfg,SUI.TimingBars:Size(cfg))
    return {"TOP",self.holder,"TOP",0,-top-index*(select(2,SUI.TimingBars:Size(cfg))+top+bottom+4)}
end
function A:CloseMover()
    local hand=self.editing
    if hand then SUI.DragMode:TogglePositionEditor("CastbarSwing_"..hand,false) end
    self.editing=nil
end
function A:ResetHandPosition(hand)
    if InCombatLockdown() or not SLOTS[hand] then return end
    if self.editing==hand then self:CloseMover() end
    local defaults=SUI.defaults and SUI.defaults.profile.modules.castbar.swing
    local origin=defaults and defaults.positions and defaults.positions[hand]
    local position=self:HandPosition(hand)
    position.x=origin and origin.x or 0;position.y=origin and origin.y or 0
    self:Layout()
end
function A:Move(hand)
    hand=hand or "mainhand"
    if not SLOTS[hand] or InCombatLockdown() or not module:IsEnabled() or not Config("swing").enabled or Config("swing")[hand]==false then return end
    self:Refresh()
    local id="CastbarSwing_"..hand
    local opening=not SUI.DragMode:IsPositionEditorOpen(id)
    if self.editing and self.editing~=hand then self:CloseMover() end
    SUI.RelativePosition:Register(id,self.bars[hand],{
        title=self:HandLabel(hand),getConfig=function()return self:HandPosition(hand)end,
        xKey="x",yKey="y",min=-4000,max=4000,preciseOffsets=true,
        onApply=function()self:Layout()end,
        onClosed=function()self.editing=nil;self:Wake()end,
    },function()return self:HandAnchor(hand)end)
    self.editing=opening and hand or nil
    SUI.DragMode:TogglePositionEditor(id,opening)
    self:Layout();self:Wake()
end
function A:Disable()
    self.showTestCast=false
    self.testing=false;self.testStart=nil
    if self.testCast then self.testCast:Hide() end
    self.active=false;self.swingOn=false;self.gcdOn=false;self.gcdStart=nil;self.updating=false
    if self.subscribed then Lib().UnregisterAllCallbacks(self);self.subscribed=false end
    SUI.UpdateScheduler:UnregisterUpdate(TASK)
    if self.editing then self:CloseMover();self.editing=false end
    if self.events then self.events:UnregisterAllEvents() end
    if self.holder then self.holder:Hide();self.gcd:Hide() end
end
function module:ApplyAttackTimers() self.AttackTimers:Refresh() end
