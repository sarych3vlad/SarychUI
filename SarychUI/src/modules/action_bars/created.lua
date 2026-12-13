-- User-created panels are independent of the selected native bar adapter.
local SUI, F = SarychUI, SarychUI.ActionBars
local module = SUI.modules.mainmenubar
local Panels = {panels={}, active=false, MAX_BUTTONS=120}
local DEFAULT_X, DEFAULT_Y = 0, 80
module.CreatedPanels = Panels

function Panels:Database()
    local db = SUI.db.profile.modules.mainmenubar
    db.createdPanels = db.createdPanels or {bars={}}
    db.createdPanels.bars = db.createdPanels.bars or {}
    db.createdPanels.nextID = nil -- Retire the old cumulative numbering counter.
    return db.createdPanels
end

function Panels:IDs()
    local ids = {}
    for key, cfg in pairs(self:Database().bars) do
        local id = tonumber(key)
        if id and id >= 11 and id == math.floor(id) and type(cfg)=="table" then ids[#ids+1]=id end
    end
    table.sort(ids)
    return ids
end

function Panels:Config(id)
    return self:Database().bars[tostring(id)]
end

local function CopySlots(slots)
    local copy = {}
    for slot, action in pairs(slots) do
        copy[slot] = {}
        for key, value in pairs(action) do copy[slot][key] = value end
    end
    return copy
end

local function LegacyActionOwner(character)
    local profile = SUI.db.GetCurrentProfile and SUI.db:GetCurrentProfile()
    local saved = SUI.db.sv or _G.SarychUIDB
    local keys = saved and saved.profileKeys
    -- A personal profile can be shared while an alt is the first to log in.
    if profile == character or (keys and keys[profile]) then return profile end
    local owner
    for key, name in pairs(keys or {}) do
        if key ~= "*" and name == profile then
            if owner and owner ~= key then return end
            owner = key
        end
    end
    return owner
end

function Panels:PrepareTalentSlots(cfg, group, count)
    local character = self.activeCharacterKey
    if not character then return end
    cfg.slotsByCharacter = cfg.slotsByCharacter or {}
    -- Old shared profiles contain no reliable action owner. Retain that data
    -- as a backup instead of assigning another character's spells/equipment.
    -- Personal profiles (including a uniquely owned custom name) can migrate.
    if cfg.slots or cfg.slotsByTalentGroup then
        cfg.legacyActions = cfg.legacyActions or {slots=cfg.slots, groups=cfg.slotsByTalentGroup,
            owner=LegacyActionOwner(character)}
        cfg.slots, cfg.slotsByTalentGroup = nil, nil
    end
    local groups = cfg.slotsByCharacter[character]
    if not groups then
        groups = {}
        cfg.slotsByCharacter[character] = groups
        local legacy = cfg.legacyActions
        if legacy and legacy.owner == character then
            for index, slots in pairs(legacy.groups or {}) do groups[index] = CopySlots(slots) end
            if legacy.slots then groups[group] = CopySlots(legacy.slots) end
        end
    end
    -- A newly unlocked spec copies only THIS character's existing actions.
    local seed = groups[group] or groups[1] or groups[2] or {}
    for index=1,math.max(group, count) do
        if not groups[index] then groups[index] = CopySlots(seed) end
    end
end

function Panels:GetSlots(id)
    local cfg = self:Config(id)
    -- Keep display and secure actions on the same group until Refresh can
    -- apply the switch outside combat. Reading a button never migrates data.
    local groups = cfg and cfg.slotsByCharacter and cfg.slotsByCharacter[self.activeCharacterKey]
    return groups and groups[self.activeTalentGroup]
end

function Panels:Title(id)
    return string.format(SUI:T("ui.created_bars.panel"), id)
end

function Panels:DockTitle(key)
    local id = type(key)=="string" and (key:match("^created(%d+)$") or key:match("^bar(%d+)$"))
    return id and self:Title(tonumber(id)) or nil
end

function Panels:GetAttachedIDs(target)
    local children = {}
    for _, id in ipairs(self:IDs()) do
        local cfg = self:Config(id)
        if cfg.dock and cfg.dock.parent == target then children[#children+1] = id end
    end
    return children
end

function Panels:GetConnectionNote(id)
    local cfg, notes, children = self:Config(id), {}, {}
    local parent = cfg and cfg.dock and self:DockTitle(cfg.dock.parent)
    if parent then notes[#notes+1] = string.format(SUI:T("ui.action_bars.attached_to"), parent) end
    for _, child in ipairs(self:GetAttachedIDs("created"..id)) do children[#children+1] = self:Title(child) end
    if #children > 0 then
        local key = #children==1 and "ui.action_bars.attached_here_one" or "ui.action_bars.attached_here_many"
        notes[#notes+1] = string.format(SUI:T(key), table.concat(children, ", "))
    end
    if #notes > 0 then return table.concat(notes, " · ") end
end

function Panels:GetDockAppearanceNote(id)
    local cfg, seen = self:Config(id), {}
    local source = cfg and cfg.dock and cfg.dock.parent
    if not source then return end
    while source and not seen[source] do
        seen[source] = true
        local parentID = tonumber(source:match("^created(%d+)$"))
        local parent = parentID and self:Config(parentID)
        if not parent or not parent.dock then break end
        source = parent.dock.parent
    end
    local title = self:DockTitle(source)
    if title then return string.format(SUI:T("ui.created_bars.appearance_source"), title) end
end

function Panels:CanUndock(id)
    local cfg = self:Config(id)
    return cfg and (cfg.dock~=nil or #self:GetAttachedIDs("created"..id)>0) or false
end

function Panels:NotifyDockChanged()
    if SUI.PositionDragPanel and SUI.PositionDragPanel.RefreshActions then SUI.PositionDragPanel:RefreshActions() end
    if SUI.OptionsCore and SUI.OptionsCore.ScheduleSmartRefresh then SUI.OptionsCore:ScheduleSmartRefresh(true) end
end

-- Freeze the live position before removing an anchor to another panel's button.
function Panels:DetachOne(id)
    local cfg, entry = self:Config(id), self.panels[id]
    if not cfg or not cfg.dock then return end
    if entry then
        local x,y = entry.holder:GetCenter()
        if x and y then cfg.point,cfg.relativePoint,cfg.x,cfg.y="CENTER","BOTTOMLEFT",x,y end
        cfg.scale = entry.holder:GetScale()
        entry.dockedScale, entry.oldDock = nil, nil
    end
    cfg.dock = nil
    if entry then
        self:ApplyPosition(entry)
        entry.dockPosition={point=cfg.point,relativePoint=cfg.relativePoint,x=cfg.x,y=cfg.y}
        if SUI.PositionDragPanel then
            self.resolving=true
            SUI.PositionDragPanel:OnDragPosition(entry.id,cfg.x,cfg.y,cfg.point,cfg.relativePoint)
            self.resolving=nil
        end
    end
end

function Panels:DetachFromTarget(target)
    if InCombatLockdown() then return end
    for _, id in ipairs(self:GetAttachedIDs(target)) do self:DetachOne(id) end
end

function Panels:Undock(id)
    if InCombatLockdown() or not self:CanUndock(id) then return end
    -- Children must be frozen first, while the parent's live anchor is intact.
    self:DetachFromTarget("created"..id)
    self:DetachOne(id)
    self:Refresh()
    self:NotifyDockChanged()
end

function Panels:Create()
    if InCombatLockdown() then return end
    local db = self:Database()
    local id = 11
    while self:Config(id) do id=id+1 end
    -- Also discard bindings left by panels deleted before numbers were reusable.
    if SUI.BindingMode and SUI.BindingMode.ClearCreatedPanelBindings then SUI.BindingMode:ClearCreatedPanelBindings(id) end
    db.bars[tostring(id)] = {enabled=true, count=4, rows=1, spacing=6,
        growX="RIGHT", growY="DOWN", scale=1, point="CENTER", relativePoint="CENTER",
        x=DEFAULT_X, y=DEFAULT_Y, alpha=1, alphaEnabled=false, fadeTime=.2, slotsByCharacter={}}
    self:Refresh()
    return id
end

function Panels:Delete(id)
    if InCombatLockdown() then return false end
    if SUI.DragMode then SUI.DragMode:EndGroupEdit() end
    if SUI.BindingMode and SUI.BindingMode:IsActive() then SUI.BindingMode:Stop() end
    if SUI.BindingMode and SUI.BindingMode.ClearCreatedPanelBindings then SUI.BindingMode:ClearCreatedPanelBindings(id) end
    self:Database().bars[tostring(id)] = nil
    local entry = self.panels[id]
    if entry then entry.dockPosition, entry.dockedScale, entry.oldDock = nil, nil, nil end
    for _, cfg in pairs(self:Database().bars) do
        if cfg.dock and cfg.dock.parent == "created" .. id then cfg.dock=nil end
    end
    self:Refresh()
    return true
end

function Panels:RequestLayout()
    self.pending = true
end

function Panels:GetDockTargets()
    local targets = {}
    local free = module.FreeStyle
    if module:GetBootBarStyle()=="free" and free and free.active then
        for i=1,10 do
            local entry=free.panels["bar"..i]
            if entry and free:Config("bar"..i).enabled ~= false then
                targets["bar"..i]={buttons=entry.buttons, cfg=free:Config("bar"..i), id=entry.id}
            end
        end
    else
        for _, def in ipairs({{1,"ActionButton"},{3,"MultiBarRightButton"},{4,"MultiBarLeftButton"},
            {5,"MultiBarBottomRightButton"},{6,"MultiBarBottomLeftButton"}}) do
            local buttons={}
            for i=1,12 do buttons[i]=_G[def[2]..i] end
            if buttons[1] then targets["bar"..def[1]]={buttons=buttons} end
        end
    end
    for _, id in ipairs(self:IDs()) do
        local entry=self.panels[id]
        if entry and self:Config(id).enabled ~= false then
            targets["created"..id]={buttons=entry.buttons, cfg=self:Config(id), id=entry.id}
        end
    end
    return targets
end

local function Rect(frame)
    local l,b,w,h=frame:GetRect()
    if not l or not b then return end
    local scale=frame:GetEffectiveScale()/UIParent:GetEffectiveScale()
    return l*scale,b*scale,(l+w)*scale,(b+h)*scale
end

function Panels:WouldCycle(id, parent)
    local seen={}
    while parent and not seen[parent] do
        if parent == "created"..id then return true end
        seen[parent]=true
        local other=tonumber(parent:match("^created(%d+)$"))
        local cfg=other and self:Config(other)
        parent=cfg and cfg.dock and cfg.dock.parent
    end
    return parent ~= nil
end

local function TargetSpacing(target, button)
    if target.cfg then
        -- Created configs use the values directly; free panels have opt-ins.
        return target.cfg.spacingEnabled == false and 6 or (target.cfg.spacing or 6)
    end
    local l,b,r,t=Rect(button)
    local best
    for _, other in ipairs(target.buttons) do
        if other ~= button then
            local ol,ob,orr,ot=Rect(other)
            if ol and math.abs(ob-b)<1 and math.abs(ot-t)<1 then
                local gap=ol>=r and ol-r or (l>=orr and l-orr)
                if gap and (not best or gap<best) then best=gap end
            end
        end
    end
    return best and best/(button:GetEffectiveScale()/UIParent:GetEffectiveScale()) or 6
end

function Panels:FindSnap(id, data)
    local entry, best = self.panels[id]
    local limit=data.settings.snapDistance or 8
    local left, bottom, right, top=Rect(entry.holder)
    if not bottom then return end
    -- Each moving button's geometry is invariant throughout this search.
    -- Read it once, rather than once per target button, and skip distant targets.
    local ownRects={}
    for index, own in ipairs(entry.buttons) do
        local l,b,r,t=Rect(own)
        if l then ownRects[index]={l,b,r,t} end
    end
    local function Consider(key,targetIndex,ownIndex,side,dx,dy,edge)
        if not edge or math.abs(dx)>limit or math.abs(dy)>limit then return end
        local score=dx*dx+dy*dy
        if not best or score<best.score then
            best={parent=key,button=targetIndex,own=ownIndex,side=side,dx=dx,dy=dy,score=score}
        end
    end
    local targets = self:GetDockTargets()
    for key,target in pairs(targets) do
        if not self:WouldCycle(id,key) then
            for targetIndex,button in ipairs(target.buttons) do
                local l,b,r,t=Rect(button)
                if l and button:IsVisible() then
                    local gap=TargetSpacing(target,button)*button:GetEffectiveScale()/UIParent:GetEffectiveScale()
                    local reach=gap+limit
                    if r+reach>=left and l-reach<=right and t+reach>=bottom and b-reach<=top then
                        for ownIndex=1,#entry.buttons do
                            local rect=ownRects[ownIndex]
                            if rect then
                                local ol,ob,orr,ot=unpack(rect)
                                local centerX,centerY=(l+r-ol-orr)/2,(b+t-ob-ot)/2
                                Consider(key,targetIndex,ownIndex,"above",centerX,t+gap-ob,math.abs(ob-bottom)<1)
                                Consider(key,targetIndex,ownIndex,"below",centerX,b-gap-ot,math.abs(ot-top)<1)
                                Consider(key,targetIndex,ownIndex,"left",l-gap-orr,centerY,math.abs(orr-right)<1)
                                Consider(key,targetIndex,ownIndex,"right",r+gap-ol,centerY,math.abs(ol-left)<1)
                            end
                        end
                    end
                end
            end
        end
    end
    if best then
        local target = targets[best.parent]
        best.targetId = target and target.id
        return best.dx,best.dy,best
    end
end

function Panels:UpdateDockHighlights(previewID, preview, fromFree)
    local drag, free = SUI.DragMode, module.FreeStyle
    if not drag or not drag.SetStackHighlight then return end
    if not fromFree and free and free.active then free:UpdateStackHighlights() end
    local marked, targets = {}, self:GetDockTargets()
    for _, id in ipairs(self:IDs()) do
        local cfg, entry = self:Config(id), self.panels[id]
        if entry and cfg.enabled ~= false and cfg.dock then
            marked[entry.id] = true
            local target = targets[cfg.dock.parent]
            if target and target.id then marked[target.id] = true end
        end
    end
    for _, entry in pairs(self.panels) do drag:SetStackHighlight(entry.id, marked[entry.id]) end
    for id in pairs(marked) do drag:SetStackHighlight(id, true) end
end

function Panels:ApplyPosition(entry)
    local cfg=self:Config(entry.number)
    local drag=SUI.DragMode and SUI.DragMode:GetFrameData(entry.id)
    if drag and drag.isMoving then return end
    if drag and drag.frame == entry.holder and drag.ApplyAnchor then
        drag:ApplyAnchor(cfg.point or "CENTER", cfg.relativePoint or "CENTER", cfg.x or 0, cfg.y or 0, UIParent)
    else
        local setPoint=drag and drag.originalSetPoint or entry.holder.SetPoint
        entry.holder:ClearAllPoints()
        setPoint(entry.holder,cfg.point or "CENTER",UIParent,cfg.relativePoint or "CENTER",cfg.x or 0,cfg.y or 0)
    end
end

function Panels:ResolveDocks()
    if InCombatLockdown() or self.resolving then return end
    self.resolving=true
    local targets=self:GetDockTargets()
    local done,visiting={},{}
    local function Place(id)
        if done[id] then return end
        local cfg,entry=self:Config(id),self.panels[id]
        if not cfg or not entry then return end
        if visiting[id] then cfg.dock=nil;return end
        visiting[id]=true
        local link=cfg.dock
        if type(link)=="table" and type(link.parent)=="string" then
            local parentID=tonumber(link.parent:match("^created(%d+)$"))
            if parentID then Place(parentID) end
            local target=targets[link.parent]
            local button=target and target.buttons[tonumber(link.button)]
            link.own=math.min(#entry.buttons,tonumber(link.own) or 1)
            local own=entry.buttons[link.own]
            local drag=SUI.DragMode:GetFrameData(entry.id)
            if button and own and not (drag and drag.isMoving) and not self:WouldCycle(id,link.parent)
                and (link.side=="above" or link.side=="below" or link.side=="left" or link.side=="right") then
                local scale=button:GetEffectiveScale()/UIParent:GetEffectiveScale()
                entry.holder:SetScale(scale)
                F:LayoutButtonGrid(entry.holder,entry.buttons,{rows=cfg.rows,spacing=TargetSpacing(target,button),
                    growX=cfg.growX,growY=cfg.growY},36,36)
                local l,b=entry.holder:GetLeft(),entry.holder:GetBottom()
                local cx,cy=own:GetCenter()
                local x,y,anchor=cx-l,cy-b
                local gap=TargetSpacing(target,button)
                if link.side=="above" then y,anchor=own:GetBottom()-b-gap,"TOP"
                elseif link.side=="below" then y,anchor=own:GetTop()-b+gap,"BOTTOM"
                elseif link.side=="left" then x,anchor=own:GetRight()-l+gap,"LEFT"
                else x,anchor=own:GetLeft()-l-gap,"RIGHT" end
                if drag and drag.frame == entry.holder and drag.ApplyAnchor then
                    drag:ApplyAnchor("BOTTOMLEFT", anchor, -x, -y, button)
                else
                    local setPoint=drag and drag.originalSetPoint or entry.holder.SetPoint
                    entry.holder:ClearAllPoints()
                    setPoint(entry.holder,"BOTTOMLEFT",button,anchor,-x,-y)
                end
                -- Save an absolute fallback for another bar type or a removed target.
                local cx,cy=entry.holder:GetCenter()
                cfg.point,cfg.relativePoint,cfg.x,cfg.y="CENTER","BOTTOMLEFT",cx,cy
                entry.dockPosition={point=cfg.point,relativePoint=cfg.relativePoint,x=cx,y=cy}
                cfg.scale,cfg.spacing=scale,TargetSpacing(target,button)
                entry.dockedScale=scale
                if SUI.PositionDragPanel then
                    SUI.PositionDragPanel:OnDragPosition(entry.id,cfg.x,cfg.y,cfg.point,cfg.relativePoint)
                end
            end
        end
        visiting[id],done[id]=nil,true
        if SUI.DragMode then SUI.DragMode:RefreshDragOverlay(entry.id) end
    end
    for _,id in ipairs(self:IDs()) do Place(id) end
    self.resolving=nil
end

function Panels:RegisterMover(entry)
    local id=entry.number
    local function Edited()
        if self.resolving or not self:Config(id) then return end
        local data=SUI.DragMode:GetFrameData(entry.id)
        if not (data and data.justDragged) then
            local cfg,last=self:Config(id),entry.dockPosition
            if not last or cfg.point~=last.point or cfg.relativePoint~=last.relativePoint
                or math.abs((cfg.x or 0)-last.x)>.001 or math.abs((cfg.y or 0)-last.y)>.001 then
                local attached=cfg.dock~=nil
                cfg.dock=nil
                if attached then self:NotifyDockChanged() end
            end
        end
        self:ApplyPosition(entry);self:RequestLayout()
    end
    SUI.DragMode:RegisterPositionEditor(entry.id,entry.holder,{
        title=self:Title(id),getConfig=function()return self:Config(id)end,
        getEnabled=function()local cfg=self:Config(id);return cfg and cfg.enabled~=false end,
        setEnabled=function(value)
            if InCombatLockdown() or F:VehicleLayoutBlocked() then return end
            local cfg=self:Config(id)
            if cfg then cfg.enabled=value==true;self:Refresh() end
        end,
        enabledLocked=function()return F:VehicleLayoutBlocked()end,
        defaultX=DEFAULT_X,defaultY=DEFAULT_Y,
        min=-4000,max=4000,preciseOffsets=true,onApply=Edited,notifyPreview=Edited,
        canDetach=function()return self:CanUndock(id)end,
        onDetach=function()self:Undock(id)end,
    },{snapGroup="freePanels",clampToScreen=false,
        getStackMembers=function()return F:GetStackFrameIds(entry.id)end,
        relativeTo=UIParent,getSnapOffsets=function(data)return self:FindSnap(id,data)end,
        skipGridSnap=function()return self:Config(id).dock~=nil end,
        onDragStart=function()
            entry.dragging=true
            entry.oldDock=self:Config(id).dock;self:Config(id).dock=nil
            if entry.dockedScale then self:Config(id).scale=entry.dockedScale;entry.dockedScale=nil end
        end,
        onDragUpdate=function(data)
            self:ResolveDocks()
            local _,_,target=self:FindSnap(id,data)
            data.previewAttachment=target
            self:UpdateDockHighlights(id,target)
        end,
        onDragStop=function(target)
            if target then self:Config(id).dock={parent=target.parent,button=target.button,own=target.own,side=target.side} end
            entry.dragging=nil;entry.oldDock=nil;self:Refresh();self:NotifyDockChanged()
        end,
        onDragCancel=function()
            if entry.dragging then
                local cfg=self:Config(id)
                if cfg then cfg.dock=entry.oldDock end
                entry.dragging=nil;entry.oldDock=nil;self:RequestLayout()
            end
        end,
        getPoint=function()
            local cfg=self:Config(id)
            return {cfg.point or "CENTER",UIParent,cfg.relativePoint or "CENTER",cfg.x or 0,cfg.y or 0}
        end})
end

function Panels:Ensure(id)
    local entry=self.panels[id]
    if entry then return entry end
    local holder=CreateFrame("Frame","SarychUI_CreatedPanel"..id,UIParent,"SecureHandlerStateTemplate")
    holder:SetFrameStrata("MEDIUM");holder:SetFrameLevel(50)
    entry={number=id,id="CreatedPanel_"..id,holder=holder,buttons={},allButtons={}}
    self.panels[id]=entry
    return entry
end

function Panels:Retire(entry)
    if entry.visibilityRule~="hide" then RegisterStateDriver(entry.holder,"visibility","hide");entry.visibilityRule="hide" end
    for _,button in ipairs(entry.allButtons) do
        F.storedButtons[button].enabled=false;F:ApplyStoredAction(button)
        button:Hide()
        if SarychUI_ReleaseCooldown then SarychUI_ReleaseCooldown(button.cooldown) end
    end
    if SUI.DragMode then SUI.DragMode:UnregisterFrame(entry.id) end
    if SUI.PositionDragPanel then SUI.PositionDragPanel:UnregisterFrame(entry.id) end
end

function Panels:Refresh()
    if InCombatLockdown() then self:RequestLayout();return end
    self.pending=nil
    self.spellActionsPending=nil
    self.activeIDs=self:IDs()
    local db=SUI.db.profile.modules.mainmenubar
    self.active=not self.stopped and db.enabled~=false
    for id,entry in pairs(self.panels) do if not self.active or not self:Config(id) then self:Retire(entry) end end
    if not self.active then
        if SUI.BindingMode and SUI.BindingMode.RefreshCreatedBindingRows then SUI.BindingMode:RefreshCreatedBindingRows() end
        return
    end
    F:RefreshStoredActionCatalog()
    self.activeTalentGroup = (GetActiveTalentGroup and GetActiveTalentGroup()) or 1
    self.activeCharacterKey = SUI:GetCharacterProfileName()
    if not self.activeCharacterKey then self:RequestLayout(); return end
    local talentGroups = (GetNumTalentGroups and GetNumTalentGroups()) or 1
    for _,id in ipairs(self:IDs()) do
        local cfg,entry=self:Config(id),self:Ensure(id)
        cfg.count=math.max(1,math.min(self.MAX_BUTTONS,math.floor(tonumber(cfg.count) or 4)))
        cfg.rows=math.max(1,math.min(cfg.count,math.floor(tonumber(cfg.rows) or 1)))
        cfg.scale=math.max(.5,math.min(2,tonumber(cfg.scale) or 1))
        self:PrepareTalentSlots(cfg, self.activeTalentGroup, talentGroups)
        entry.buttons={}
        for i=1,cfg.count do
            local button=entry.allButtons[i]
            if not button then
                local slot=i
                button=F:CreateStoredButton("SarychUI_CreatedBar"..id.."Button"..i,entry.holder,
                    function()local slots=self:GetSlots(id);return slots and slots[slot]end,
                    function(action)local slots=self:GetSlots(id);if slots then slots[slot]=action end end)
                entry.allButtons[i]=button
            end
            F.storedButtons[button].enabled=cfg.enabled~=false
            F:ApplyStoredAction(button);F:UpdateStoredButton(button)
            F:UpdateStoredButtonVisibility(button);entry.buttons[i]=button
        end
        for i=cfg.count+1,#entry.allButtons do
            local button=entry.allButtons[i]
            F.storedButtons[button].enabled=false;F:ApplyStoredAction(button);button:Hide()
            if SarychUI_ReleaseCooldown then SarychUI_ReleaseCooldown(button.cooldown) end
        end
        entry.holder:SetScale(cfg.scale)
        F:LayoutButtonGrid(entry.holder,entry.buttons,cfg,36,36)
        self:ApplyPosition(entry)
        local rule=cfg.enabled==false and "hide" or "[vehicleui] hide; show"
        if rule~=entry.visibilityRule then RegisterStateDriver(entry.holder,"visibility",rule);entry.visibilityRule=rule end
        self:RegisterMover(entry)
        F:UpdatePanelAlpha(entry,cfg,self.editing,0,true)
    end
    self:ResolveDocks()
    self:UpdateDockHighlights()
    if SUI.BindingMode and SUI.BindingMode.RefreshCreatedBindingRows then SUI.BindingMode:RefreshCreatedBindingRows() end
    if module.ApplyButtonBorderAlpha then module.ApplyButtonBorderAlpha() end
end

function Panels:AppendMovers(ids)
    for _,id in ipairs(self:IDs()) do
        local entry=self.panels[id]
        if entry and self:Config(id).enabled~=false then ids[#ids+1]=entry.id end
    end
end

function Panels:ToggleMovers(id)
    if InCombatLockdown() then return end
    if self.editing then SUI.DragMode:EndGroupEdit();return end
    self:Refresh()
    local ids={}
    if id and self.panels[id] then ids[1]=self.panels[id].id else self:AppendMovers(ids) end
    self.editing=true
    if not SUI.DragMode:BeginGroupEdit(ids,function()self.editing=false;self:RequestLayout()end) then self.editing=false end
end

function Panels:Stop()
    self.stopped=true
    self.active=false
    if InCombatLockdown() then self:RequestLayout();return end
    if self.editing and SUI.DragMode then SUI.DragMode:EndGroupEdit() end
    for _,entry in pairs(self.panels) do self:Retire(entry) end
end

function Panels:UpdateSlotVisibility()
    if not self.active then return end
    for _,id in ipairs(self.activeIDs or {}) do
        local entry = self.panels[id]
        if entry then
            for _,button in ipairs(entry.buttons) do F:UpdateStoredButtonVisibility(button) end
        end
    end
end

local driver=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","SPELLS_CHANGED","UPDATE_MACROS",
    "ACTIVE_TALENT_GROUP_CHANGED","PLAYER_TALENT_UPDATE",
    "UPDATE_BINDINGS","BAG_UPDATE","SPELL_UPDATE_COOLDOWN","ACTIONBAR_UPDATE_COOLDOWN",
    "PLAYER_EQUIPMENT_CHANGED","PLAYER_TARGET_CHANGED","UPDATE_SHAPESHIFT_FORM",
    "CVAR_UPDATE","ACTIONBAR_SHOWGRID","ACTIONBAR_HIDEGRID","COMPANION_UPDATE","EQUIPMENT_SETS_CHANGED"}) do driver:RegisterEvent(event) end
driver:SetScript("OnEvent",function(_,event)
    if event=="ACTIONBAR_SHOWGRID" then F.storedGridRequests=F.storedGridRequests+1
    elseif event=="ACTIONBAR_HIDEGRID" then F.storedGridRequests=math.max(0,F.storedGridRequests-1) end
    if event=="CVAR_UPDATE" or event=="ACTIONBAR_SHOWGRID" or event=="ACTIONBAR_HIDEGRID"
        or event=="PLAYER_REGEN_ENABLED" then Panels:UpdateSlotVisibility() end
    if event=="SPELLS_CHANGED" or event=="COMPANION_UPDATE" or event=="EQUIPMENT_SETS_CHANGED" then Panels.spellActionsPending=true end
    if event=="PLAYER_REGEN_ENABLED" or event=="PLAYER_ENTERING_WORLD" or event=="UPDATE_MACROS"
        or event=="ACTIVE_TALENT_GROUP_CHANGED"
        or event=="PLAYER_TALENT_UPDATE" then Panels:RequestLayout() end
    Panels.updateElapsed=.2
end)
driver:SetScript("OnUpdate",function(_,elapsed)
    if Panels.pending and not InCombatLockdown() then Panels:Refresh() end
    if not Panels.active then return end
    -- New ranks affect action payloads, not panel geometry, movers or bindings.
    local refreshActions=Panels.spellActionsPending and not InCombatLockdown()
    if refreshActions then Panels.spellActionsPending=nil; F:RefreshStoredActionCatalog() end
    local free=module.FreeStyle
    local editing=Panels.editing or (free and free.active and free.editing)
    Panels.updateElapsed=(Panels.updateElapsed or 0)+elapsed
    local update=Panels.updateElapsed>=.1
    if update then Panels.updateElapsed=0 end
    for _,id in ipairs(Panels.activeIDs or {}) do
        local entry,cfg=Panels.panels[id],Panels:Config(id)
        if entry and cfg then
            if refreshActions then
                for _,button in ipairs(entry.buttons) do
                    F:ApplyStoredAction(button)
                    F:UpdateStoredButtonVisibility(button)
                end
            end
            F:UpdatePanelAlpha(entry,cfg,editing,elapsed)
            if update and entry.holder:IsVisible() then
                for _,button in ipairs(entry.buttons) do F:UpdateStoredButton(button) end
            end
        end
    end
end)
