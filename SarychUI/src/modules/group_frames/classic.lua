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
        and not CUF_CVar:GetCVarBool("useCompactPartyFrames")
        and (not SUI.Compat.IsInRaid() or SUI.Compat.GetDisplayedAllyFrames() == "party")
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

-- Blizzard owns hover, visibility, zeroText and the centered font strings.
-- Override only the displayed numbers on the eight native party bars.
local partyBars = {}
local function FormatValue(mode, value, maximum)
    if mode == "percent" then return " " .. math.ceil(value / maximum * 100) .. "% " end
    return " " .. math.floor(value + 0.5) .. " "
end

function module:GetClassicTextMode()
    if GetCVar("partyStatusText") ~= "1" then return "off" end
    local mode = DB() and DB().classicTextMode
    if mode == "percent" or mode == "value" then return mode end
    return "blizzard"
end

local function UpdatePartyNumber(bar)
    if not partyBars[bar] or not bar.TextString or bar.pauseUpdates then return end
    local db = DB()
    local mode = db and db.classicTextMode
    if not db or db.enabled == false then return end
    local value = bar:GetValue()
    local _, maximum = bar:GetMinMaxValues()
    if not value or not maximum or maximum <= 0 or (value == 0 and bar.zeroText) then return end
    local text = bar.TextString
    if mode == "percent" or mode == "value" then
        text:SetText(FormatValue(mode, value, maximum))
    elseif text:IsShown() then
        -- Keep Blizzard's native prefixes and numeric abbreviations.
        local native = text:GetText()
        if native and native ~= "" then text:SetText(" " .. native .. " ") end
    end
end
hooksecurefunc("TextStatusBar_UpdateTextString", UpdatePartyNumber)

function module:UpdateClassicSampleText(bar)
    local mode = self:GetClassicTextMode()
    local text = bar.TextString
    if mode == "off" and not bar.sampleHover then text:Hide(); return end
    local value = math.floor(bar:GetValue() + 0.5)
    local _, maximum = bar:GetMinMaxValues()
    if mode == "off" or mode == "blizzard" then
        if GetCVar("statusTextPercentage") == "1" and not bar.showNumeric then
            mode = "percent"
        else
            text:SetText(" " .. value .. " / " .. maximum .. " ")
            text:Show()
            return
        end
    end
    text:SetText(FormatValue(mode, value, maximum))
    text:Show()
end

local function RefreshClassicText()
    if not InCombatLockdown() then
        for bar in pairs(partyBars) do
            if bar.TextString then TextStatusBar_UpdateTextString(bar) end
        end
    end
    if module.defaultPartyPreview and module.defaultPartyPreview:IsShown() then
        for _, frame in ipairs(module.defaultPartySamples) do
            module:UpdateClassicSampleText(frame.healthBar)
            module:UpdateClassicSampleText(frame.powerBar)
        end
    end
end

function module:OnClassicTextCVar(partyChanged)
    local db = DB()
    if not db or db.enabled == false then return end
    if partyChanged and db.classicTextMode then
        db.classicTextMode = self:GetClassicTextMode()
        self:AutoSaveActivePreset()
    end
    RefreshClassicText()
end

function module:SetClassicTextMode(mode)
    local db = DB()
    if not db or not mode then return end
    db.classicTextMode = mode
    local show = mode == "off" and "0" or "1"
    if GetCVar("partyStatusText") ~= show then
        SetCVar("partyStatusText", show, "STATUS_TEXT_PARTY")
    else
        RefreshClassicText()
    end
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
        if data and data.frame == anchor and data.ApplyAnchor then
            data:ApplyAnchor("CENTER", "CENTER", pos and pos.x or 0, pos and pos.y or 0, ref)
        else
            anchor:ClearAllPoints()
            local setPoint=data and data.originalSetPoint or anchor.SetPoint
            setPoint(anchor,"CENTER",ref,"CENTER",pos and pos.x or 0,pos and pos.y or 0)
        end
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

-- Keep the actual client font for each region, including its outline.
local originalFonts = setmetatable({}, { __mode = "k" })

local function NativeText(index, suffix)
    local prefix = "PartyMemberFrame" .. index
    local text = _G[prefix .. suffix]
    if text then return text end
    local frame = _G[prefix]
    if suffix == "Name" then return frame and frame.name end
    local bar = suffix == "HealthBarText" and "HealthBar" or "ManaBar"
    local region = _G[prefix .. bar] or (frame and frame[bar == "HealthBar" and "healthbar" or "manabar"])
    return region and region.TextString
end

function module:GetClassicFontSize(key)
    local db = DB()
    local size = db and tonumber(db[key])
    if not size then
        local name = key == "classicNameSize"
        local text = NativeText(1, name and "Name" or "HealthBarText")
        if not text or not text.GetFont then text = name and GameFontNormalSmall or TextStatusBarText end
        local saved = originalFonts[text]
        if saved then size = saved[2]
        elseif text and text.GetFont then size = select(2, text:GetFont()) end
    end
    return math.max(6, math.min(24, size or 10))
end

local function SetClassicFont(text, size)
    if not text or not text.GetFont or not text.SetFont then return end
    local saved = originalFonts[text]
    if not size then
        if saved then
            text:SetFont(saved[1], saved[2], saved[3])
            originalFonts[text] = nil
        end
        return
    end
    local path, height, flags = text:GetFont()
    if not path or not height or height == size then return end
    if not saved then originalFonts[text] = { path, height, flags } end
    text:SetFont(path, size, flags)
end

function module:RefreshClassicFonts()
    local db = self:IsClassicParty() and DB()
    local names = db and db.classicNameSizeEnabled and self:GetClassicFontSize("classicNameSize")
    local numbers = db and db.classicIndicatorSizeEnabled and self:GetClassicFontSize("classicIndicatorSize")
    if not names and not numbers and not next(originalFonts) then return end
    for i = 1, 4 do
        SetClassicFont(NativeText(i, "Name"), names)
        SetClassicFont(NativeText(i, "HealthBarText"), numbers)
        SetClassicFont(NativeText(i, "ManaBarText"), numbers)
        local sample = self.defaultPartySamples and self.defaultPartySamples[i]
        if sample then
            SetClassicFont(sample.name, names)
            SetClassicFont(sample.healthBar and sample.healthBar.TextString, numbers)
            SetClassicFont(sample.powerBar and sample.powerBar.TextString, numbers)
        end
    end
end

-- Blizzard keeps ownership of Show/Hide and the faction/FFA texture.
local hiddenPVP = {}
function module:RefreshClassicPVP()
    local hide = self:IsClassicParty() and DB().classicHidePVP == true
    if hide then
        for i = 1, 4 do
            local icon = _G["PartyMemberFrame" .. i .. "PVPIcon"]
            if icon and hiddenPVP[icon] == nil then
                hiddenPVP[icon] = icon:GetAlpha()
                icon:SetAlpha(0)
            end
        end
    else
        for icon, alpha in pairs(hiddenPVP) do
            icon:SetAlpha(alpha)
            hiddenPVP[icon] = nil
        end
    end
    if self.defaultPartySamples then
        for _, sample in ipairs(self.defaultPartySamples) do
            if sample.pvpIcon then SUI.Compat.Widgets.SetShown(sample.pvpIcon, not hide) end
        end
    end
end

-- A late name can arrive after the initial native member update. Refresh
-- only artwork here, never unit attributes or protected slot visibility.
local function RefreshIdentity(index)
    local prefix = "PartyMemberFrame"..index
    local frame = _G[prefix]
    local unit = "party"..index
    if not frame or not UnitExists(unit) then return end
    local text = frame.name or NativeText(index, "Name")
    local source = frame.overrideName or frame.unit or unit
    if text and text.SetText and UnitName(source) then
        local name = GetUnitName and GetUnitName(source) or UnitName(source)
        if name and name ~= "" then
            if not text.GetText or text:GetText() ~= name then text:SetText(name) end
            if text.IsShown and not text:IsShown() then text:Show() end
        end
    end
    local disconnected = _G[prefix.."Disconnect"]
    if disconnected and UnitIsConnected(unit) and disconnected:IsShown() then disconnected:Hide() end
    if IsVoiceChatEnabled and not IsVoiceChatEnabled() then
        local speaker, muted, talking = _G[prefix.."Speaker"], _G[prefix.."SpeakerMuted"], _G[prefix.."SpeakerFrame"]
        if speaker and speaker:IsShown() then speaker:Hide() end
        if muted and muted:IsShown() then muted:Hide() end
        if talking and not InCombatLockdown() and talking:IsShown() then talking:Hide() end
    end
end

local DEFAULT_SPACING = 12

function module:IsClassicSpacingEnabled()
    local db = DB()
    if not db then return false end
    -- Older profiles only stored the slider. Preserve their custom spacing.
    if db.classicFrameSpacingEnabled == nil then
        return (db.classicFrameSpacing or DEFAULT_SPACING) ~= DEFAULT_SPACING
    end
    return db.classicFrameSpacingEnabled
end

function module:GetClassicSpacing()
    return self:IsClassicSpacingEnabled() and DB().classicFrameSpacing or DEFAULT_SPACING
end

-- SetPoint offsets are in the moving frame's local units. Live frames
-- scale themselves, while samples inherit the same scale from their host.
function module:GetClassicRowStep()
    return 53 + self:GetClassicSpacing()
end

function module:ApplyClassicParty()
    if applying or InCombatLockdown() then return end
    applying=true
    local active=self:IsClassicParty()
    local style=SarychUI_InterfaceStyle
    if active and style and style.ApplyPartyArtwork then style:ApplyPartyArtwork() end
    local manager=CompactRaidFrameManager
    if active and manager and manager.containerResizeFrame then
        if not next(partyBars) then
            for i=1,4 do
                local prefix="PartyMemberFrame"..i
                for _,suffix in ipairs({"HealthBar","ManaBar"}) do
                    local bar=_G[prefix..suffix]
                    if bar then partyBars[bar]=true end
                end
            end
            if next(partyBars) then
                if DB().classicTextMode then self:SetClassicTextMode(DB().classicTextMode)
                else RefreshClassicText() end
            end
        end
        local units={}
        for i=1,4 do if UnitExists("party"..i) then units[#units+1]="party"..i end end
        local db=DB()
        local scale=db.classicFrameScaleEnabled==false and 1 or db.classicFrameScale or 1
        local step=self:GetClassicRowStep()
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
        -- Prepare even the empty slots before combat. The arena roster can
        -- arrive after world entry, when protected points can no longer move.
        local slots={}
        for i,unit in ipairs(units) do slots[tonumber(unit:match("%d"))]=i end
        local nextSlot=#units
        for index=1,4 do
            local i=slots[index]
            if not i then nextSlot=nextSlot+1; i=nextSlot end
            local frame=_G["PartyMemberFrame"..index]
            if not originalPoints[frame] then
                local points={}
                for n=1,frame:GetNumPoints() do points[n]={frame:GetPoint(n)} end
                originalPoints[frame]=points
            end
            frame:ClearAllPoints();frame:SetPoint("TOPLEFT",manager.containerResizeFrame,"TOPLEFT",8,-8-(i-1)*step)
            if slots[index] then
                if manager.container.enabled==false then frame:Hide() else frame:Show() end
                local pet=_G["PartyMemberFrame"..index.."PetFrame"]
                if pet then
                    if Option("displayPets") and UnitExists("partypet"..index) and manager.container.enabled~=false then pet:Show() else pet:Hide() end
                end
                RefreshIdentity(index)
                self:ApplyClassicHealthColor(frame)
            end
        end
        if self.HideMinimalPlayerHealth then self:HideMinimalPlayerHealth() end
        if self.testCount and self.defaultPartyPreview then
            local host=self.defaultPartyPreview
            host:ClearAllPoints();host:SetPoint("TOPLEFT",manager.containerResizeFrame,"TOPLEFT",8,-8)
            if manager.container.enabled==false then host:Hide() else host:Show() end
        end
    else

        if next(partyBars) then
            local old = partyBars
            partyBars = {}
            for bar in pairs(old) do
                if bar.TextString then TextStatusBar_UpdateTextString(bar) end
            end
        end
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
    self:RefreshClassicFonts()
    if (DB() and DB().classicHidePVP) or next(hiddenPVP) then self:RefreshClassicPVP() end
    self:ApplyClassicCastbars()
    if SUI.UnitFrameLayers.RefreshPartyOverlays then SUI.UnitFrameLayers:RefreshPartyOverlays() end
    applying=nil
end

local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PARTY_MEMBERS_CHANGED","UPDATE_ACTIVE_BATTLEFIELD","RAID_ROSTER_UPDATE","PLAYER_REGEN_ENABLED","PLAYER_ROLES_ASSIGNED"}) do events:RegisterEvent(event) end
events:RegisterEvent("UNIT_NAME_UPDATE")
events:RegisterEvent("UNIT_FLAGS")
events:RegisterEvent("VOICE_STATUS_UPDATE")
events:SetScript("OnEvent",function(_,event,unit)
    if event=="UNIT_NAME_UPDATE" or event=="UNIT_FLAGS" then
        local index=unit and unit:match("^party([1-4])$")
        if index and module:IsClassicParty() then RefreshIdentity(tonumber(index)) end
        return
    elseif event=="VOICE_STATUS_UPDATE" or (event=="PARTY_MEMBERS_CHANGED" and InCombatLockdown()) then
        if module:IsClassicParty() then for i=1,4 do RefreshIdentity(i) end end
        return
    end
    if event=="RAID_ROSTER_UPDATE" and not next(originalPoints) and not module:IsClassicParty() then return end
    module:ApplyClassicParty()
end)
hooksecurefunc(module,"SetRaidStylePartyFrames",function() module:ApplyClassicParty() end)
hooksecurefunc(module,"ApplyHeaderCastbars",function() module:ApplyClassicCastbars() end)
hooksecurefunc(module,"DisableHeaderCastbars",function() module:ApplyClassicCastbars() end)
hooksecurefunc(SUI.Compat,"RaidOptionsFrame_UpdatePartyFrames",function() module:ApplyClassicParty() end)
hooksecurefunc("CompactRaidFrameManager_UpdateContainerVisibility",function() module:ApplyClassicParty() end)
hooksecurefunc("CompactUnitFrameProfiles_ApplyProfile",function() module:ApplyClassicParty() end)
hooksecurefunc("CompactRaidFrameManager_AttachPartyFrames",function() module:ApplyClassicParty() end)
hooksecurefunc("ShowPartyFrame",function() module:ApplyClassicParty() end)
hooksecurefunc("PartyMemberFrame_UpdatePet",function() module:ApplyClassicParty() end)
