-- Cast events identify actors by GUID in every zone. Remote GCD durations are
-- estimates; unit tokens (including Awesome nameplates) add class/aura details.
local GCD = {states={}, casts={}, names={}}
SarychUI.NameplateGCD = GCD
local namesByID, classesByID, classesByName = {}, {}, {}
local catalogReady = false
local hasteAuras = {2825, 32182, 10060, 12472, 26297}

function GCD:RefreshLocalVehicle()
    local guid = UnitGUID("vehicle")
    -- Keep the most recent vehicle through exit: its delayed combat-log
    -- completion must not bind to an identically named enemy machine either.
    if guid and guid ~= UnitGUID("player") then self.localVehicleGUID = guid end
    if self.localVehicleGUID then self:Clear(self.localVehicleGUID) end
end

function GCD:IsLocalSource(guid, unit)
    if unit == "player" or unit == "vehicle" then return true end
    return guid and (guid == UnitGUID("player") or guid == UnitGUID("vehicle")
        or guid == self.localVehicleGUID)
end

local function SpellName(id)
    if not namesByID[id] then namesByID[id] = GetSpellInfo(id) end
    return namesByID[id]
end
local function IsSpell(name, id) return name and name == SpellName(id) end
function GCD:BaseDuration(id, name, guid, known)
    local triggered = SarychUI.NameplateGCDTriggeredSpells
    id = tonumber(id)
    if id then
        if triggered and triggered[id] then return 0 end
    elseif name and triggered then
        local identity = SarychUI.NameplateIdentity
        local creature = identity and identity:GetCreatureID(guid)
        if creature then
            for spellID, caster in pairs(triggered) do
                if caster == creature and IsSpell(name, spellID) then return 0 end
            end
        end
    end
    id = id or known
    -- Optional client backport: the second value is base GCD in ms.
    -- A missing API/value is unknown, while an explicit zero means no GCD.
    local getBaseCooldown = SarychUI.NativeAPI:GetFunction("GetSpellBaseCooldown")
    if id and getBaseCooldown then
        local _, duration = getBaseCooldown(id)
        -- Optional providers can expose invalid NPC metadata (including uint32
        -- sentinel values). Those become multi-day timers after conversion.
        -- Accept only a plausible base GCD in milliseconds; unknown metadata
        -- falls back to Duration(), while an explicit zero still means off-GCD.
        if type(duration) == "number" and duration >= 0 and duration <= 2000 then
            return duration / 1000
        end
    end
end

local function HasAura(unit, id)
    if not unit or not UnitExists(unit) then return false end
    local name = SpellName(id)
    return name and UnitAura(unit, name) ~= nil
end

function GCD:Resolve(class, name, id)
    if not catalogReady then
        for token, ids in pairs(SarychUI.NameplateGCDSpells) do
            local known = {}; self.names[token] = known
            for _, spellID in ipairs(ids) do
                local localized = SpellName(spellID)
                classesByID[spellID] = token
                if localized then
                    known[localized] = spellID
                    local previous = classesByName[localized]
                    if previous == nil or previous == token then classesByName[localized] = token
                    else classesByName[localized] = false end
                end
            end
        end
        catalogReady = true
    end
    class = class or classesByID[id] or classesByName[name] or nil
    return class and self.names[class] and self.names[class][name], class
end

function GCD:Duration(unit, class, name)
    -- The opponent's gear haste is not available. Visible buffs refine the
    -- same conservative baseline used by the reference addon.
    if class == "ROGUE" or (class == "DRUID" and HasAura(unit, 768)) then return 1 end
    if class == "HUNTER" then return IsSpell(name, 23989) and 1 or 1.5 end
    if class == "WARRIOR" then
        return (IsSpell(name, 7384) or IsSpell(name, 57823)) and 1 or 1.5
    end
    if class == "SHAMAN" and (IsSpell(name, 60103) or IsSpell(name, 17364)) then return 1.5 end
    if class == "WARLOCK" and IsSpell(name, 47847) then return .5 end
    if class == "PALADIN" and (IsSpell(name, 57774) or IsSpell(name, 53408)
        or IsSpell(name, 53407) or IsSpell(name, 61411)) then return 1.5 end
    if class == "DEATHKNIGHT" then return HasAura(unit, 48265) and 1 or 1.5 end
    for _, aura in ipairs(hasteAuras) do
        if HasAura(unit, aura) then return 1 end
    end
    return class and 1.3 or 1.5
end

function GCD:Clear(guid)
    self.states[guid], self.casts[guid] = nil, nil
    if self.HideUnit then self:HideUnit(guid) end
end
function GCD:ClearAll()
    for guid in pairs(self.states) do self:Clear(guid) end
    wipe(self.casts)
end

function GCD:Record(event, guid, sourceName, unit, class, isPlayer, name, line, id, icon, combatLog)
    if not self.active or self.suspended or not guid then return end
    if self:IsLocalSource(guid, unit) then self:Clear(guid); return end
    local root
    if self.FindVisible then
        root = self:FindVisible(guid, sourceName, unit)
        if not root then self:Clear(guid); return end
    end
    local now = GetTime()
    local cast, state = self.casts[guid], self.states[guid]
    local start = event == "START" or event == "CHANNEL_START"
    if start or event == "SUCCEEDED" then
        if not name and id then name = SpellName(id) end
        if not name then return end
        local known, inferred = self:Resolve(class, name, id)
        class = class or inferred
        local baseDuration = self:BaseDuration(id, name, guid, known)
        -- Success also reports triggered/quest effects. Do not let one replace
        -- an actor's existing real GCD or start a fabricated 1.5-second clock.
        if baseDuration == 0 then return end
        if not start then
            if cast and cast.name == name and (not line or not cast.line or line == cast.line) then
                -- Both UNIT and combat log can report completion. Keep a short
                -- tombstone so the second report cannot start a new GCD.
                if cast.completed == nil then
                    cast.completed, cast.expires, cast.clearAt = combatLog, now+.15, nil
                end
                if state then state.tentative, state.clearAt = false, nil end
                return
            end
            -- Unknown creature/pet spells are still observable casts. For
            -- players use the catalogue to avoid treating off-GCD skills as GCDs.
            if not known and isPlayer ~= false then return end
        end
        local _, _, resolvedIcon = GetSpellInfo(id or known or name)
        icon = icon or resolvedIcon
        if not icon then return end
        if start then
            if cast and cast.name == name and now-cast.started < .15 then
                cast.line = line or cast.line
            else
                self.casts[guid] = {name=name, line=line, started=now, expires=now+60, root=root}
            end
        end
        if state and state.name == name and now-state.start < .15 then
            state.tentative = state.tentative and start
            state.clearAt = nil
            state.sourceName = sourceName or state.sourceName
        else
            local durationClass = class
            if isPlayer == false and not known then durationClass = nil end
            local duration = isPlayer == false and not known and baseDuration
                or self:Duration(unit, durationClass, name)
            self.states[guid] = {guid=guid, sourceName=sourceName, isPlayer=isPlayer,
                name=name, icon=icon, start=now, duration=duration, expires=now+duration, tentative=start, root=root}
        end
        if self.Wake then self:Wake() end
    elseif cast and (not name or cast.name == name) and (not line or not cast.line or line == cast.line) then
        if event == "INTERRUPTED" then
            self:Interrupt(guid)
        elseif event == "FAILED" or event == "FAILED_QUIET" then
            self.casts[guid] = nil
            if state and state.tentative then self.states[guid] = nil; self:HideUnit(guid) end
        elseif cast.completed == nil then
            cast.clearAt = now + .05
            if state and state.tentative then state.clearAt = cast.clearAt end
        end
    end
end

function GCD:Observe(event, unit, name, rank, line, id)
    if not self.active or self.suspended or not unit or not UnitExists(unit) then return end
    local guid = UnitGUID(unit)
    if not guid then return end
    if self:IsLocalSource(guid, unit) then self:Clear(guid); return end
    local sourceName, realm = UnitName(unit)
    if sourceName and realm and realm ~= "" then sourceName = sourceName.."-"..realm end
    if self.FindVisible and not self:FindVisible(guid, sourceName, unit) then self:Clear(guid); return end
    local _, class = UnitClass(unit)
    local kind = event:match("^UNIT_SPELLCAST_(.+)$")
    if not kind then return end
    local icon
    if kind == "START" or kind == "CHANNEL_START" then
        local read = kind == "CHANNEL_START" and UnitChannelInfo or UnitCastingInfo
        local liveName, _, _, liveIcon = read(unit)
        name, icon = name or liveName, liveIcon
    end
    local isPlayer = UnitIsPlayer and UnitIsPlayer(unit) or false
    self:Record(kind, guid, sourceName, unit, class, isPlayer, name, line, id, icon, false)
end

function GCD:CombatEvent(...)
    if not self.active or self.suspended then return end
    local event, guid, sourceName, flags, dest, id, _, _, _, name = SarychUI.CombatLog.Parse(...)
    if event == "SPELL_INTERRUPT" then self:Interrupt(dest); return end
    if event == "UNIT_DIED" or event == "UNIT_DESTROYED" then if dest then self:Clear(dest) end; return end
    local kind = event == "SPELL_CAST_START" and "START" or event == "SPELL_CAST_SUCCESS" and "SUCCEEDED"
        or event == "SPELL_CAST_FAILED" and "FAILED"
    if not kind or not guid then return end
    if self:IsLocalSource(guid) then self:Clear(guid); return end
    if self.FindVisible and not self:FindVisible(guid, sourceName) then self:Clear(guid); return end
    local unit = self.FindUnit and self:FindUnit(guid, sourceName)
    local class, isPlayer
    if unit then
        local localized
        localized, class = UnitClass(unit)
        isPlayer = UnitIsPlayer(unit) and true or false
    elseif type(flags) == "number" and bit and bit.band then
        if bit.band(flags, COMBATLOG_OBJECT_TYPE_PLAYER or 0x400) ~= 0 then isPlayer = true
        elseif bit.band(flags, (COMBATLOG_OBJECT_TYPE_NPC or 0x800) + (COMBATLOG_OBJECT_TYPE_PET or 0x1000)
            + (COMBATLOG_OBJECT_TYPE_GUARDIAN or 0x2000)) ~= 0 then isPlayer = false end
    end
    self:Record(kind, guid, sourceName, unit, class, isPlayer, name, nil, id, nil, true)
end

function GCD:Interrupt(guid)
    if not guid then return end
    local state = self.states[guid]
    if state then state.tentative, state.clearAt = false, nil end
    self.casts[guid] = nil
end
function GCD:Expire(now)
    local visibility = SarychUI.NameplateVisibility
    for guid, state in pairs(self.states) do
        if (state.root and visibility:IsHidden(state.root)) then
            self:Clear(guid)
        elseif now >= state.expires or (state.clearAt and now >= state.clearAt) then
            self.states[guid] = nil; self:HideUnit(guid)
        end
    end
    for guid, cast in pairs(self.casts) do
        if (cast.root and visibility:IsHidden(cast.root)) or now >= cast.expires
            or (cast.clearAt and now >= cast.clearAt) then self.casts[guid] = nil end
    end
end
