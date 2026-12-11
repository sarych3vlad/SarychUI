-- Shared pulse clocks; Tremor/Cleansing retain separate data and consumers.
local Pulses = {}
SarychUI.TotemPulses = Pulses
local active = {}
local driver = CreateFrame("Frame")
driver:Hide() -- Event delivery does not need a visible frame or an OnUpdate.
local function Dispatch(event, ...)
    if event ~= "SPELL_CAST_SUCCESS" and event ~= "SPELL_SUMMON" and event ~= "SPELL_DISPEL"
        and event ~= "UNIT_DIED" and event ~= "UNIT_DESTROYED" then return end
    for tracker in pairs(active) do tracker:CombatEvent(event, ...) end
end
driver:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        for tracker in pairs(active) do tracker:Clear() end
    else
        Dispatch(SarychUI.CombatLog.Parse(...))
    end
end)
function Pulses:Create(config)
    local Ticks = { totems = {}, consumers = {}, byOwner = {} }
function Ticks:Remove(guid)
    local record = self.totems[guid]
    if record and record.owner and self.byOwner[record.owner] == record then
        self.byOwner[record.owner] = nil
    end
    self.totems[guid] = nil
end
function Ticks:ClearOwnerTotems(owner)
    if not owner then return end
    for guid, totem in pairs(self.totems) do
        if totem.owner == owner then self:Remove(guid) end
    end
end
local function IsHostile(flags)
    return type(flags) == "number" and bit.band(flags, COMBATLOG_OBJECT_REACTION_HOSTILE or 64) ~= 0
end
function Ticks:CombatEvent(event, source, sourceName, flags, dest, spell, destName, destFlags, timestamp)
    local now = GetTime()
    if not self.pruneAt or now >= self.pruneAt then
        for guid, record in pairs(self.totems) do
            if now >= record.expires then self:Remove(guid) end
        end
        self.pruneAt = now + 30
    end
    timestamp = timestamp or now
    local catalog = SarychUI.NameplateTotems
    local slotType = catalog and catalog.Types[config.slot][spell]
    local summoned = event == "SPELL_SUMMON"
    local cast = event == "SPELL_CAST_SUCCESS"
    local tremor = spell == config.spell or (summoned and catalog and catalog:Resolve(destName, dest) == config.kind)
    if ((summoned or cast) and slotType and slotType ~= config.kind)
        or (cast and spell == 36936) then
        self:ClearOwnerTotems(source)
    end
    if (summoned or cast) and tremor then
        local key = summoned and dest or source
        if not key then return end
        -- Cast-success supplies a fallback on servers without SPELL_SUMMON.
        -- When the summon arrives, bind the same clock to the creature GUID.
        local previous = self.totems[key]
        if previous and (previous.eventTime == timestamp or (summoned and not previous.pending)) then return end
        local pending = source and self.totems[source]
        if cast then
            for _, record in pairs(self.totems) do
                if record.owner == source and record.eventTime == timestamp then return end
            end
        end
        local start = summoned and pending and pending.pending and now - pending.start <= 2 and pending.start or now
        self:ClearOwnerTotems(source)
        self.totems[key] = { owner = source, name = sourceName, start = start, summonedAt = start,
            expires = start + 300, eventTime = timestamp, pending = not summoned,
            hostile = IsHostile(flags) or IsHostile(destFlags) }
        if source then self.byOwner[source] = self.totems[key] end
    elseif event == "UNIT_DIED" or event == "UNIT_DESTROYED" then
        if dest then self:Remove(dest) end
        self:ClearOwnerTotems(dest)
    elseif spell == config.pulse and (event == "SPELL_CAST_SUCCESS" or event == "SPELL_DISPEL") then
        local record = source and self.totems[source]
        if record then record.start = now end
    end
end

function Ticks:Clear()
    for guid in pairs(self.totems) do self.totems[guid] = nil end
    for owner in pairs(self.byOwner) do self.byOwner[owner] = nil end
    self.pruneAt = nil
end

function Ticks:Get(guid, now)
    local record = guid and self.totems[guid]
    if record and (now or GetTime()) >= record.expires then
        self:Remove(guid)
        return
    end
    return record
end

-- The PRD knows the owner and native summon time, not the creature GUID.
-- This is an index of the existing record, not a second pulse clock.
function Ticks:GetOwner(owner, now)
    local record = owner and self.byOwner[owner]
    if record and (now or GetTime()) >= record.expires then
        self:ClearOwnerTotems(owner)
        return
    end
    return record
end

function Ticks:SetConsumer(key, enabled)
    self.consumers[key] = enabled and true or nil
    if next(self.consumers) then active[self] = true else active[self] = nil; self:Clear() end
    self.watcher = driver
    if next(active) then
        driver:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
    else driver:UnregisterAllEvents() end
end
return Ticks
end

-- Shared three-second phase for Tremor/Cleansing displays. Native summon
-- time supplies an estimate when no combat-log pulse has been observed.
function Pulses:GetPhase(origin, now, duration)
    duration = duration or 3
    local elapsed = math.max(0, now-origin)
    local start = origin + math.floor(elapsed/duration)*duration
    local left = math.max(0,start+duration-now)
    local progress = math.max(0,math.min(1,(now-start)/duration))
    return start, left, progress
end
