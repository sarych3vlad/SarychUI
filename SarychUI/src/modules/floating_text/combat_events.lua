-- Local dispel/steal feedback, owned by the floating-text module.
local SUI = SarychUI
local module = SUI.modules.floating_text
local Text = SUI.FloatingText
local band = bit.band
local MINE = COMBATLOG_OBJECT_AFFILIATION_MINE or 0x1
local HOSTILE = COMBATLOG_OBJECT_REACTION_HOSTILE or 0x40
local FRIENDLY = COMBATLOG_OBJECT_REACTION_FRIENDLY or 0x10
local EVENTS = { SPELL_DISPEL = true, SPELL_STOLEN = true, SPELL_DISPEL_FAILED = true, SPELL_MISSED = true }
-- Base ranks; the shared spell index resolves all ranks by the client's name.
-- SPELL_MISSED must not turn unrelated damage misses into dispel feedback.
local DISPELS = {
    [370] = true, [527] = true, [32375] = true, [30449] = true, -- Purge, Dispel, Mass Dispel, Spellsteal
    [19505] = true, [19801] = true, -- Devour Magic, Tranquilizing Shot
    [4987] = true, [1152] = true, [475] = true, [2782] = true, -- Cleanse, Purify, Remove Curse
    [528] = true, [552] = true, [526] = true, [8946] = true, [2893] = true, -- Disease/poison cleanses
}
local MISS_KINDS = { MISS = "miss", RESIST = "resist", ABSORB = "absorb", IMMUNE = "immune", REFLECT = "reflect" }
local FAILURE_KINDS = { failed = true, miss = true, resist = true, absorb = true, immune = true, reflect = true }
local dispelIndex
local lanes = {}
module.combatEventScaleKeys = {
    plus = "eventOffensiveScale", dispel = "eventOffensiveScale",
    defensive = "eventDefensiveScale", minus = "eventIncomingScale",
}
local function DB() return SUI.db and SUI.db.profile.modules.floating_text end
local function Has(flags, mask) return band(tonumber(flags) or 0, mask) ~= 0 end
local function On(db, key) return db[key] ~= false end

function module:InterruptMessagesEnabled(db)
    return db and db.enabled and db.notificationsEnabled ~= false and db.systemMessagesEnabled ~= false
        and db.combatEventsEnabled and db.combatEventsStyle ~= "purgeatory" and db.combatEventsInterrupts == true
end

function module:IsDispelSpell(spell)
    if type(spell) ~= "number" then return false end
    if not dispelIndex then dispelIndex = SUI.AuraTracking:BuildSpellIndex(DISPELS) end
    return SUI.AuraTracking:ResolveSpell(DISPELS, spell, dispelIndex) ~= nil
end

function module:MigrateCombatEvents()
    local db = DB()
    if not db or db.combatEventsMigrated then return end
    local old = SUI.db.profile.addons and SUI.db.profile.addons.Purgeatory
    if old and old.enabled then
        db.combatEventsEnabled = true
        local profile = PurgeatoryDB and PurgeatoryDB.profiles
        local key = UnitName("player") .. " - " .. GetRealmName()
        local selected = PurgeatoryDB and PurgeatoryDB.profileKeys and PurgeatoryDB.profileKeys[key]
        profile = profile and (profile[selected or "Default"] or profile.Default)
        do
            local offensive, defensive = false, false
            for _, zoneName in ipairs({ "none", "party", "raid", "arena", "pvp" }) do
                local zone = profile and profile.zones and profile.zones[zoneName] or {}
                local defaultOn = zoneName == "arena" or zoneName == "pvp"
                if zone.enabled == true or (zone.enabled == nil and defaultOn) then
                    offensive = offensive or zone.dispelOffensive == true or (zone.dispelOffensive == nil and defaultOn)
                    defensive = defensive or zone.dispelDefensive == true
                end
            end
            db.combatEventsOffensive, db.combatEventsDefensive = offensive, defensive
        end
    end
    if old then old.enabled = false end
    db.combatEventsMigrated = true
end

function module:ClassifyCombatEvent(db, event, source, sourceFlags, dest, destFlags, auraType, spell, missType)
    if not EVENTS[event] or not source or not dest then return end
    local own = source == UnitGUID("player") or source == UnitGUID("pet") or Has(sourceFlags, MINE)
    local enemy = Has(destFlags, HOSTILE)
    if own then
        if not On(db, enemy and "combatEventsOffensive" or "combatEventsDefensive") then return end
        if event == "SPELL_DISPEL_FAILED" or event == "SPELL_MISSED" then
            if db.combatEventsStyle ~= "purgeatory" or not On(db, "combatEventsFailed") then return end
            if event == "SPELL_MISSED" then
                if not self:IsDispelSpell(spell) then return end
                return "minus", MISS_KINDS[missType] or "failed"
            end
            return "minus", "failed"
        end
        return event == "SPELL_DISPEL" and (enemy and "dispel" or "defensive") or "plus", event == "SPELL_STOLEN" and "stolen" or "dispelled"
    end
    if event == "SPELL_DISPEL_FAILED" or event == "SPELL_MISSED" then return end
    local hostileSource = Has(sourceFlags, HOSTILE)
    local harmful = hostileSource and (event == "SPELL_STOLEN" or auraType == "BUFF")
    if dest == UnitGUID("player") and On(db, "combatEventsIncoming") then
        if harmful then return "minus", "removed" end
        if event == "SPELL_DISPEL" and auraType == "DEBUFF" and Has(sourceFlags, FRIENDLY) then
            -- A friendly cleanse on the player uses the positive position
            -- but belongs to the incoming filter and size control.
            return "defensive", "dispelled", true
        end
    end
end

function module:CombatEventContent(kind, spell, spellID)
    local _, _, icon = GetSpellInfo(spellID or spell)
    icon = icon or "Interface\\Icons\\INV_Misc_QuestionMark"
    local label = FAILURE_KINDS[kind] and (spell .. " — " .. SUI:T("ui.floating_text.result_" .. kind)) or spell
    return label, icon, ""
end

-- Inline textures are only used on stationary previews and system notices.
function module:FormatCombatEvent(kind, spell, spellID)
    local label, icon, prefix = self:CombatEventContent(kind, spell, spellID)
    return (prefix ~= "" and prefix .. " " or "") .. "|T" .. icon .. ":0:0|t " .. label
end

function module:CombatEventColor(kind)
    if kind == "stolen" then return 0.1, 1, 0.1 end
    if kind == "dispelled" then return 1, 1, 0 end
    return 1, 0.1, 0.1
end

function module:CombatEventPosition(db, lane)
    if lane=="purgeatory" then
        if db.eventPosition_purgeatoryEnabled then return db.eventPosition_purgeatoryX or 0,db.eventPosition_purgeatoryY or 60 end
        return 0,60
    end
    local category = lane=="minus" and "incoming" or lane=="defensive" and "defensive" or lane=="interrupts" and "interrupts" or "offensive"
    local prefix="eventPosition_"..category
    if db[prefix.."Enabled"] then return db[prefix.."X"] or 0,db[prefix.."Y"] or 0 end
    if lane=="interrupts" then return 0,db.errorSysMsgOffsetY or 0 end
    local x,y = Text:Position(db, (lane == "dispel" or lane=="defensive") and "plus" or lane)
    if lane == "dispel" then x = -x end
    return x,y
end

local function ConfigureLane(db, lane, frame)
    local x, y = module:CombatEventPosition(db, lane)
    local keys = module.combatEventScaleKeys
    local incoming = lane == "defensive" and Text:Scale(db, keys.minus) or nil
    Text:Configure(frame, x, y, Text:Scale(db, keys[lane]), incoming)
end

function module:ShowCombatEvent(lane, kind, spell, spellID, friendlyCleanse)
    local db = DB()
    if not db or not db.enabled or not db.combatEventsEnabled then return end
    local frame = lanes[lane]
    if not frame then frame = Text:CreateLane(UIParent); lanes[lane] = frame end
    ConfigureLane(db, lane, frame)
    local message, icon, prefix = self:CombatEventContent(kind, spell, spellID)
    local r, g, b = self:CombatEventColor(kind)
    Text:Add(frame, message, icon, prefix, r, g, b, friendlyCleanse)
end

function module:CombatEvent(...)
    local db = DB()
    if not db or not db.enabled then return end
    local event, source, sourceName, sourceFlags, dest, spell, destName, destFlags, timestamp,
        spellName, school, extraSpell, extraName, extraSchool, auraType = SUI.CombatLog.Parse(...)
    if db.combatEventsEnabled and db.combatEventsStyle == "purgeatory" then
        self.PurgeatoryStyle:Handle(event, source, sourceFlags, destFlags, extraSpell,
            extraName or (extraSpell and GetSpellInfo(extraSpell)), spellName, destName)
        return
    end
    if event == "SPELL_INTERRUPT" then
        if self:InterruptMessagesEnabled(db) and source and
            (source == UnitGUID("player") or source == UnitGUID("pet") or Has(sourceFlags, MINE)) then
            local affected = extraName or (extraSpell and GetSpellInfo(extraSpell))
            if affected and affected ~= "" then
                self:ShowCombatInterrupt(self:FormatInterruptMessage(affected, extraSpell, destName))
            end
        end
        return
    end
    if not db.combatEventsEnabled then return end
    local lane, kind, friendlyCleanse = self:ClassifyCombatEvent(db, event, source, sourceFlags, dest, destFlags, auraType, spell, extraSpell)
    if not lane then return end
    if event == "SPELL_MISSED" then
        local ability = spellName or (spell and GetSpellInfo(spell))
        if ability then self:ShowCombatEvent(lane, kind, ability, spell) end
        return
    end
    local affected = extraName or (extraSpell and GetSpellInfo(extraSpell)) or spellName
    if not affected or affected == "" then return end
    self:ShowCombatEvent(lane, kind, affected, extraSpell, friendlyCleanse)
end

function module:FormatInterruptMessage(spell, spellID, target)
    local label = SUI:T("ui.floating_text.interrupted") .. ": " .. self:FormatCombatEvent("dispelled", spell, spellID)
    if target and target ~= "" then label = label .. " (" .. target:gsub("%-.*", "") .. ")" end
    return label
end

local function HandleCombat(...) module:CombatEvent(...) end

function module:RefreshCombatEventPositions()
    if self.PurgeatoryStyle then self.PurgeatoryStyle:RefreshPosition() end
    local db = DB(); if not db then return end
    for lane, frame in pairs(lanes) do ConfigureLane(db, lane, frame) end
    if self.eventInterruptFrame and db.eventPosition_interruptsEnabled then
        local x,y=self:CombatEventPosition(db,"interrupts")
        self.eventInterruptFrame:ClearAllPoints()
        self.eventInterruptFrame:SetPoint("CENTER",UIParent,"CENTER",x,y)
    end
end

function module:DisableCombatEvents()
    self:CloseCombatEventDrag()
    for key in pairs(self.eventDragAnchors or {}) do
        if SUI.DragMode then SUI.DragMode:UnregisterFrame("eventPosition_"..key) end
    end
    if self.eventInterruptFrame then self.eventInterruptFrame:Clear();self.eventInterruptFrame:Hide() end
    if self.PurgeatoryStyle then self.PurgeatoryStyle:Clear() end
    SUI.AuraTracking:UnsubscribeCombat("floatingTextEvents")
    for _, frame in pairs(lanes) do Text:Clear(frame) end
end

function module:ApplyCombatEvents()
    self:MigrateCombatEvents()
    self:ClearCombatEventSamples()
    local db = DB()
    if not db or not db.enabled or (not db.combatEventsEnabled and not self:InterruptMessagesEnabled(db)) then
        self:DisableCombatEvents(); return
    end
    local panel=SUI.PositionDragPanel
    local key=panel and panel:IsOpen() and (panel:GetFrameId() or ""):match("^eventPosition_(.+)$")
    if key then
        local flags={offensive="combatEventsOffensive",defensive="combatEventsDefensive",incoming="combatEventsIncoming",interrupts="combatEventsInterrupts"}
        local wrongStyle=(key=="purgeatory") ~= (db.combatEventsStyle=="purgeatory")
        if wrongStyle or not db["eventPosition_"..key.."Enabled"] or (flags[key] and db[flags[key]]==false) then
            self:CloseCombatEventDrag()
        end
    end
    SUI.AuraTracking:SubscribeCombat("floatingTextEvents", HandleCombat)
    if not db.combatEventsEnabled then
        for _, frame in pairs(lanes) do Text:Clear(frame) end
    end
    self:RefreshCombatEventPositions()
end

function module:TestCombatEvents()
    local db = DB(); if not db or not db.enabled then return end
    if db.combatEventsEnabled and db.combatEventsStyle == "purgeatory" then self.PurgeatoryStyle:Test(); return end
    if self:InterruptMessagesEnabled(db) then
        self:ShowCombatInterrupt(self:FormatInterruptMessage(GetSpellInfo(133) or SUI:T("ui.floating_text.sample_cast"), 133))
    end
    if not db.combatEventsEnabled then return end
    local spell = GetSpellInfo(17) or SUI:T("ui.floating_text.sample_effect")
    if On(db, "combatEventsOffensive") then self:ShowCombatEvent("dispel", "dispelled", spell, 17) end
    if On(db, "combatEventsDefensive") then self:ShowCombatEvent("defensive", "dispelled", spell, 17) end
    if On(db, "combatEventsOffensive") then self:ShowCombatEvent("plus", "stolen", spell, 17) end
    if On(db, "combatEventsIncoming") then self:ShowCombatEvent("minus", "removed", spell, 17) end

end

function module:ClearCombatEventSamples()
    if self.eventInterruptFrame then self.eventInterruptFrame:Clear();self.eventInterruptFrame:Hide() end
    if self.PurgeatoryStyle then self.PurgeatoryStyle:Clear() end
    for _, frame in pairs(lanes) do Text:Clear(frame) end
end

-- Reuse the standard drag editor, including its Apply/Cancel transaction.
function module:CloseCombatEventDrag()
    local panel=SUI.PositionDragPanel
    if panel and panel:IsOpen() and (panel:GetFrameId() or ""):find("^eventPosition_") then panel:Close(false) end
end
function module:OpenCombatEventDrag(key,lane,label)
    if InCombatLockdown() then return end
    local panel,drag=SUI.PositionDragPanel,SUI.DragMode
    if not panel or not drag then return end
    local prefix="eventPosition_"..key
    self.eventDragAnchors=self.eventDragAnchors or {}
    local anchor=self.eventDragAnchors[key]
    if not anchor then anchor=CreateFrame("Frame",nil,UIParent);anchor:SetSize(300,60);self.eventDragAnchors[key]=anchor end
    local defaults=SUI.defaults and SUI.defaults.profile.modules.floating_text or {}
    local x,y=self:CombatEventPosition(defaults,lane)
    panel:RegisterFrame(prefix,{title=label,moduleKey="floating_text",xKey=prefix.."X",yKey=prefix.."Y",
        defaultX=x,defaultY=y,min=-1000,max=1000,point="CENTER",relativePoint="CENTER",
        notifyPreview=function()self:RefreshCombatEventPositions()end,
        onApply=function()self:RefreshCombatEventPositions()end})
    drag:RegisterFrame(prefix,anchor,{dragText=SUI:T(label),getScale=function()return 1 end,
        getPoint=function()local px,py=self:CombatEventPosition(DB(),lane);return {"CENTER",UIParent,"CENTER",px,py}end,
        onPositionChanged=function(_,_,px,py)panel:OnDragPosition(prefix,px,py)end})
    panel:Open(prefix)
    drag:EnableEditMode(prefix,true,true,true)
end
function module:ShowCombatInterrupt(message)
    local db=DB()
    if not db.eventPosition_interruptsEnabled then self:ShowSystemMessage(message);return end
    if not self.eventInterruptFrame then
        local f=CreateFrame("MessageFrame",nil,UIParent)
        f:SetSize(512,60);f:SetInsertMode("TOP");f:SetFrameStrata("HIGH")
        f:SetFontObject(UIErrorsFrame:GetFontObject())
        self.eventInterruptFrame=f
    end
    local f=self.eventInterruptFrame
    local x,y=self:CombatEventPosition(db,"interrupts")
    f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",x,y)
    f:SetTimeVisible(UIErrorsFrame:GetTimeVisible());f:SetFadeDuration(UIErrorsFrame:GetFadeDuration())
    f:Show();f:AddMessage(message,1,1,0,1)
end
