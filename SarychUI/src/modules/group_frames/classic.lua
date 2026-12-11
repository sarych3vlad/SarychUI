-- Native party frames keep their secure unit bindings; auxiliary artwork is detached.
local SUI = SarychUI
local module = SUI.modules.group_frames
local casts, anchors, references = {}, {}, {}
local originalPoints = {}
local originalScales = {}
local applying
local function DB() return SUI.db and SUI.db.profile.modules.group_frames end
local function Option(key)
    local profile = GetActiveRaidProfile and GetActiveRaidProfile()
    return profile and GetRaidProfileOption(profile, key)
end
function module:IsClassicParty()
    return DB() and DB().enabled ~= false and CUF_CVar
        and not CUF_CVar:GetCVarBool("useCompactPartyFrames") and not SUI.Compat.IsInRaid()
end

function module:ApplyClassicHealthColor(frame)
    if not self:IsClassicParty() or not frame or not frame.unit then return false end
    if not frame.unit:match("^party%d$") then return false end
    local bar = frame.healthbar or frame.healthBar
    if not bar then return false end
    local r,g,b = 0,1,0
    if not UnitIsConnected(frame.unit) then r,g,b=.5,.5,.5
    elseif DB().muteFullHealth and UnitHealthMax(frame.unit)>0
        and UnitHealth(frame.unit)>=UnitHealthMax(frame.unit)*.99 then
        local gray = .5 * SUI.UnitFrameLayers:GetFullHealthDimmingFactor(DB().fullHealthDimming)
        r,g,b=gray,gray,gray
    elseif Option("useClassColors") then
        local _,class=UnitClass(frame.unit)
        local color=RAID_CLASS_COLORS[class]
        if color then r,g,b=color.r,color.g,color.b end
    end
    SUI.UnitFrameLayers:SetBarColor(frame,bar,r,g,b)
    return true
end

local function CastOwner(index)
    local sample=module.testCount and module.defaultPartyPreview and module.defaultPartyPreview:IsShown()
        and module.defaultPartySamples and module.defaultPartySamples[index]
    if sample then return sample,true end
    return _G["PartyMemberFrame"..index],false
end
local function CastEnabled(index)
    local db=DB()
    local owner,sample=CastOwner(index)
    return module:IsClassicParty() and db.castbarEnabled and owner and owner:IsVisible()
        and (not sample or index<=3)
end
local function CreateCast(index)
    local unit="party"..index
    local anchor=CreateFrame("Frame",nil,UIParent);anchor:SetSize(101,16);anchors[index]=anchor
    local name="SarychUIClassicPartyCast"..index
    local bar=CreateFrame("StatusBar",name,anchor,"CastingBarFrameTemplate")
    bar:UnregisterAllEvents();bar:Hide();bar:SetSize(80,14);bar:SetPoint("LEFT")
    local barPath = "Interface\\TargetingFrame\\UI-StatusBar"
    bar:SetStatusBarTexture(barPath)
    -- ArenaCastingBarFrameTemplate, mirrored horizontally: the icon/shield is on the right.
    _G[name.."Border"]:SetTexture(nil);_G[name.."Flash"]:SetTexture(nil)
    local icon,shield,text=_G[name.."Icon"],_G[name.."BorderShield"],_G[name.."Text"]
    icon:ClearAllPoints();icon:SetPoint("LEFT",bar,"RIGHT",5,0);icon:SetSize(16,16);icon:Show()
    shield:SetTexture("Interface\\CastingBar\\UI-CastingBar-Arena-Shield")
    shield:SetTexCoord(1,0,0,1);shield:ClearAllPoints();shield:SetPoint("RIGHT",bar,"RIGHT",25,0);shield:SetSize(42,42)
    text:SetFontObject(GameFontHighlightSmall);text:ClearAllPoints();text:SetPoint("TOP",bar,"TOP",0,2);text:SetSize(80,16)
    bar:SetScript("OnEvent",function(self,event,...)
        if not self.classicSample and CastEnabled(index) then CastingBarFrame_OnEvent(self,event,...) else self:Hide() end
    end)
    bar:SetScript("OnUpdate",function(self,elapsed)
        if not CastEnabled(index) then self:Hide();return end
        if self.classicSample then
            local progress=(GetTime()+index*.6)%3
            self:SetMinMaxValues(0,3);self:SetValue(progress);self:SetAlpha(1)
            local spark=_G[self:GetName().."Spark"]
            spark:ClearAllPoints();spark:SetPoint("CENTER",self,"LEFT",self:GetWidth()*progress/3,0);spark:Show()
            return
        end
        CastingBarFrame_OnUpdate(self,elapsed)
    end)
    CastingBarFrame_OnLoad(bar,unit,false,true)
    icon:Show();casts[index]=bar
    return bar
end
function module:ClassicCastbarConfig(index)
    local db=DB()
    db.classicCastbarPositions=db.classicCastbarPositions or {}
    if not db.classicCastbarPositions[index] then
        db.classicCastbarPositions[index]={x=0,y=0,side="RIGHT",relative=true}
    end
    return db.classicCastbarPositions[index]
end
local function LayoutCast(index,bar,owner)
    local db=DB()
    local anchor=anchors[index]
    local castScale=db.classicCastbarScaleEnabled==false and 1 or db.classicCastbarScale or 1
    local frameScale=db.classicFrameScaleEnabled==false and 1 or db.classicFrameScale or 1
    local scale=castScale*frameScale
    local ref=references[index]
    if not ref then ref=CreateFrame("Frame",nil,UIParent);ref:SetSize(101,16);references[index]=ref end
    ref:SetScale(scale);anchor:SetScale(scale)
    local pos=db.classicCastbarFree and db.classicCastbarPositions and db.classicCastbarPositions[index]
    local side=pos and pos.side or "RIGHT"
    ref:ClearAllPoints()
    if side=="LEFT" then ref:SetPoint("RIGHT",owner,"LEFT",-15,-3)
    elseif side=="TOP" then ref:SetPoint("BOTTOM",owner,"TOP",0,10)
    elseif side=="BOTTOM" then ref:SetPoint("TOP",owner,"BOTTOM",0,-10)
    else ref:SetPoint("LEFT",owner,"RIGHT",15,7) end
    -- Earlier profiles stored screen-centred coordinates. Convert them once.
    if pos and not pos.relative then
        local x,y=ref:GetCenter();local cx,cy=UIParent:GetCenter()
        if x and cx then
            local ratio=UIParent:GetEffectiveScale()/ref:GetEffectiveScale()
            pos.x=(pos.x or 0)-(x-cx*ratio);pos.y=(pos.y or 0)-(y-cy*ratio)
            pos.relative=true
        end
    end
    local data=SUI.DragMode and SUI.DragMode:GetFrameData("classicPartyCast"..index)
    if not (data and data.isMoving) then
        anchor:ClearAllPoints()
        local setPoint=data and data.originalSetPoint or anchor.SetPoint
        setPoint(anchor,"CENTER",ref,"CENTER",pos and pos.x or 0,pos and pos.y or 0)
    end
    local name=bar:GetName()
    local icon,shield=_G[name.."Icon"],_G[name.."BorderShield"]
    bar:ClearAllPoints();icon:ClearAllPoints();shield:ClearAllPoints()
    if side=="LEFT" then
        bar:SetPoint("RIGHT",anchor,"RIGHT",0,0)
        icon:SetPoint("RIGHT",bar,"LEFT",-5,0)
        shield:SetTexCoord(0,1,0,1);shield:SetPoint("LEFT",bar,"LEFT",-25,0)
    else
        bar:SetPoint("LEFT",anchor,"LEFT",0,0)
        icon:SetPoint("LEFT",bar,"RIGHT",5,0)
        shield:SetTexCoord(1,0,0,1);shield:SetPoint("RIGHT",bar,"RIGHT",25,0)
    end
end
function module:ApplyClassicCastbars()
    local db=DB();if not db then return end
    if not db.classicCastbarFree or not db.castbarEnabled or not self:IsClassicParty() then self:StopClassicCastbarEditing() end
    for index=1,4 do
        local owner,sample=CastOwner(index)
        local enabled=owner and self:IsClassicParty() and db.castbarEnabled and (not sample or index<=3)
        local bar=casts[index]
        if enabled then
            bar=bar or CreateCast(index)
            LayoutCast(index,bar,owner)
            bar.classicSample=sample
            CastingBarFrame_OnLoad(bar,"party"..index,false,true)
            _G[bar:GetName().."Icon"]:Show()
            if sample and CastEnabled(index) then
                bar:UnregisterAllEvents();bar.casting=nil;bar.channeling=nil;bar.fadeOut=nil
                local spell,_,icon=GetSpellInfo(2061)
                _G[bar:GetName().."Text"]:SetText(spell or "Heal")
                _G[bar:GetName().."Icon"]:SetTexture(icon or "Interface\\Icons\\Spell_Holy_FlashHeal")
                _G[bar:GetName().."BorderShield"]:Hide()
                bar:SetMinMaxValues(0,3);bar:SetValue(1.5);bar:SetAlpha(1);bar:Show()
            elseif CastEnabled(index) and (UnitCastingInfo(bar.unit) or UnitChannelInfo(bar.unit)) then
                CastingBarFrame_OnEvent(bar,"PLAYER_ENTERING_WORLD")
            else bar:Hide() end
        elseif bar then bar:UnregisterAllEvents();bar:Hide() end
        if SUI.DragMode and (not enabled or not db.classicCastbarFree) then
            SUI.DragMode:EnableEditMode("classicPartyCast"..index,false)
        end
    end
end
function module:GetClassicCastbarPosition(index)
    local pos=DB().classicCastbarPositions and DB().classicCastbarPositions[index]
    return pos and pos.x or 0,pos and pos.y or 0
end
function module:StopClassicCastbarEditing()
    local drag=SUI.DragMode
    if drag then
        if drag.editGroup and drag.editGroup.members.classicPartyCast1 then drag:EndGroupEdit() end
        for index=1,4 do drag:EnableEditMode("classicPartyCast"..index,false) end
    end
    self.classicCastEditing=nil
end
function module:EditClassicCastbars()
    if InCombatLockdown() or not self:IsClassicParty() or not DB().classicCastbarFree then return end
    self:ApplyClassicCastbars()
    local drag=SUI.DragMode
    if not drag or not SUI.PositionDragPanel then return end
    local ids={}
    for index=1,4 do
        local id="classicPartyCast"..index
        local anchor=anchors[index]
        if anchor then
            local i=index
            drag:RegisterPositionEditor(id,anchor,{
                title=SUI:T("ui.group_castbar.member").." "..index,
                getConfig=function() return module:ClassicCastbarConfig(i) end,
                defaultX=0,defaultY=0,min=-2000,max=2000,
                onApply=function() module:ApplyClassicCastbars();module:RefreshPresetButtons() end,
            },{
                relativeTo=references[i],
                getScale=function()
                    local db=DB()
                    return (db.classicCastbarScaleEnabled==false and 1 or db.classicCastbarScale or 1)
                        *(db.classicFrameScaleEnabled==false and 1 or db.classicFrameScale or 1)
                end,
                getPoint=function()
                    local pos=module:ClassicCastbarConfig(i)
                    return {"CENTER",references[i],"CENTER",pos.x or 0,pos.y or 0}
                end,
            })
            ids[#ids+1]=id
        end
    end
    if drag:BeginGroupEdit(ids,function() module.classicCastEditing=nil end) then
        self.classicCastEditing=true
        drag:SelectGroupFrame("classicPartyCast"..(self.classicCastbarSelected or 1))
    end
end

function module:ApplyClassicParty()
    if applying or InCombatLockdown() then return end
    applying=true
    local active=self:IsClassicParty()
    local manager=CompactRaidFrameManager
    if active and manager and manager.containerResizeFrame then
        local units={}
        for i=1,4 do if UnitExists("party"..i) then units[#units+1]="party"..i end end
        local db=DB()
        local scale=db.classicFrameScaleEnabled==false and 1 or db.classicFrameScale or 1
        for i=1,4 do
            local frame=_G["PartyMemberFrame"..i]
            if frame then
                if originalScales[frame]==nil then originalScales[frame]=frame:GetScale() end
                frame:SetScale(scale)
            end
        end
        local mode=Option("sortBy") or CompactRaidFrameManager_GetSetting("SortMode")
        local comparator=mode=="role" and CRFSort_Role or mode=="alphabetical" and CRFSort_Alphabetical or CRFSort_Group
        table.sort(units,comparator)
        for i,unit in ipairs(units) do
            local index=tonumber(unit:match("%d"))
            local frame=_G["PartyMemberFrame"..index]
            if index and not originalPoints[frame] then
                local points={}
                for n=1,frame:GetNumPoints() do points[n]={frame:GetPoint(n)} end
                originalPoints[frame]=points
            end
            frame:ClearAllPoints();frame:SetPoint("TOPLEFT",manager.containerResizeFrame,"TOPLEFT",8,-8-(i-1)*(53+(db.classicFrameSpacing or 12))*scale)
            if manager.container.enabled==false then frame:Hide() else frame:Show() end
            if index then
                local pet=_G["PartyMemberFrame"..index.."PetFrame"]
                if pet then
                    if Option("displayPets") and UnitExists("partypet"..index) and manager.container.enabled~=false then pet:Show() else pet:Hide() end
                end
            end
            self:ApplyClassicHealthColor(frame)
        end
        if self.HideMinimalPlayerHealth then self:HideMinimalPlayerHealth() end
        if self.testCount and self.defaultPartyPreview then
            local host=self.defaultPartyPreview
            host:ClearAllPoints();host:SetPoint("TOPLEFT",manager.containerResizeFrame,"TOPLEFT",8,-8)
            if manager.container.enabled==false then host:Hide() else host:Show() end
        end
    else

        for frame,scale in pairs(originalScales) do
            frame:SetScale(scale)
            originalScales[frame]=nil
        end

        for frame,points in pairs(originalPoints) do
            frame:ClearAllPoints()
            for _,point in ipairs(points) do frame:SetPoint(unpack(point)) end
            originalPoints[frame]=nil
        end
    end
    self:ApplyClassicCastbars()
    if SUI.UnitFrameLayers.RefreshPartyOverlays then SUI.UnitFrameLayers:RefreshPartyOverlays() end
    applying=nil
end

local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PARTY_MEMBERS_CHANGED","PLAYER_REGEN_ENABLED","PLAYER_ROLES_ASSIGNED"}) do events:RegisterEvent(event) end
events:SetScript("OnEvent",function() module:ApplyClassicParty() end)
hooksecurefunc(module,"SetRaidStylePartyFrames",function() module:ApplyClassicParty() end)
hooksecurefunc(module,"ApplyHeaderCastbars",function() module:ApplyClassicCastbars() end)
hooksecurefunc(module,"DisableHeaderCastbars",function() module:ApplyClassicCastbars() end)
hooksecurefunc(SUI.Compat,"RaidOptionsFrame_UpdatePartyFrames",function() module:ApplyClassicParty() end)
hooksecurefunc("CompactRaidFrameManager_UpdateContainerVisibility",function() module:ApplyClassicParty() end)
hooksecurefunc("CompactUnitFrameProfiles_ApplyProfile",function() module:ApplyClassicParty() end)
hooksecurefunc("CompactRaidFrameManager_AttachPartyFrames",function() module:ApplyClassicParty() end)
hooksecurefunc("ShowPartyFrame",function() module:ApplyClassicParty() end)
hooksecurefunc("PartyMemberFrame_UpdatePet",function() module:ApplyClassicParty() end)
