-- Shared indexed aura reads and UNIT_AURA dispatch for SUI aura consumers.
local A = { listeners = {}, combatListeners = {}, scans = 0 }
SarychUI.AuraTracking = A
local NativeAura, NativeBuff, NativeDebuff = UnitAura, UnitBuff, UnitDebuff
local unpack, select = unpack, select
local cache, cacheTime = {}, nil
local frame = CreateFrame("Frame")
-- Retain the concurrent working set, not GUID history. Both filters for an
-- 80-player battle already exceed 128 snapshots before pets are considered.
-- Dropping the excess on every invalidation recreated all their rows each tick.
local freeSnapshots = {}

local function Store(entry, ...)
    local n = select("#", ...)
    for i = 1, n do entry[i] = select(i, ...) end
    for i = n + 1, entry.n or 0 do entry[i] = nil end
    entry.n = n
end

local function Release(key)
    local snapshot = cache[key]
    if not snapshot then return end
    cache[key] = nil
    freeSnapshots[#freeSnapshots + 1] = snapshot
end

function A:Invalidate(guid)
    local now = GetTime()
    if guid and cacheTime == now then
        Release(guid .. ":HELPFUL")
        Release(guid .. ":HARMFUL")
    else
        for key in pairs(cache) do Release(key) end
        cacheTime = now
    end
end

local function Read(unit, index, filter, native, ...)
    -- Named lookups and special Blizzard filters keep their native semantics.
    if type(index) ~= "number" or index < 1 or index > 40 or index % 1 ~= 0
        or (filter ~= "HELPFUL" and filter ~= "HARMFUL") or select("#", ...) > 0 then
        return native(unit, index, filter, ...)
    end
    local now = GetTime()
    if cacheTime ~= now then A:Invalidate() end
    local guid = UnitGUID(unit)
    if not guid then return native(unit, index, filter) end
    local key = guid .. ":" .. filter
    local snapshot = cache[key]
    if not snapshot then
        local count = #freeSnapshots
        snapshot = freeSnapshots[count]
        if snapshot then freeSnapshots[count] = nil else snapshot = { generation = 0 } end
        snapshot.generation = snapshot.generation + 1
        cache[key] = snapshot
        A.scans = A.scans + 1
    end
    local entry = snapshot[index]
    -- Consumers often stop at the first match. Read only requested slots;
    -- later consumers share them, including empty slots and nil return holes.
    if entry == nil then
        entry = {}
        snapshot[index] = entry
    end
    if entry.generation ~= snapshot.generation then
        Store(entry, NativeAura(unit, index, filter))
        entry.generation = snapshot.generation
    end
    return unpack(entry, 1, entry.n)
end

function A.UnitAura(unit, index, filter, ...)
    return Read(unit, index, filter or "HELPFUL", NativeAura, ...)
end
function A.UnitBuff(unit, index, filter, ...)
    if filter then return NativeBuff(unit, index, filter, ...) end
    return Read(unit, index, "HELPFUL", NativeAura, ...)
end
function A.UnitDebuff(unit, index, filter, ...)
    if filter then return NativeDebuff(unit, index, filter, ...) end
    return Read(unit, index, "HARMFUL", NativeAura, ...)
end

-- Strict player identity by default. Consolidation may also treat companions
-- and the currently displayed player/vehicle unit as owned sources.
function A:IsPlayerSource(caster, companions, displayedUnit)
    if not caster then return false end
    if caster == "player" or (UnitIsUnit and UnitIsUnit(caster,"player")) then return true end
    return companions == true and (caster == "pet" or caster == "vehicle"
        or (UnitIsUnit and (UnitIsUnit(caster,"pet")
            or (displayedUnit and UnitIsUnit(caster,displayedUnit))))) and true or false
end

function A:Subscribe(key, callback)
    self.listeners[key] = callback
    frame:RegisterEvent("UNIT_AURA")
end
function A:Unsubscribe(key)
    self.listeners[key] = nil
    if not next(self.listeners) then frame:UnregisterEvent("UNIT_AURA") end
end
function A:SubscribeCombat(key, callback)
    self.combatListeners[key] = callback
    frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
end
function A:UnsubscribeCombat(key)
    self.combatListeners[key] = nil
    if not next(self.combatListeners) then frame:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED") end
end
frame:SetScript("OnEvent", function(_, event, unit, ...)
    if event == "COMBAT_LOG_EVENT_UNFILTERED" then
        local subEvent = select(1, ...)
        if subEvent and subEvent:find("^SPELL_AURA_") then
            local _, _, _, _, dest = SarychUI.CombatLog.Parse(unit, ...)
            A:Invalidate(dest)
        elseif unit == nil and select("#", ...) == 0 then
            local kind, _, _, _, dest = SarychUI.CombatLog.Parse()
            subEvent = kind
            if kind and kind:find("^SPELL_AURA_") then A:Invalidate(dest) end
        end
        for key, callback in pairs(A.combatListeners) do
            local ok, err
            if unit == nil and select("#", ...) == 0 then ok, err = pcall(callback)
            else ok, err = pcall(callback, unit, ...) end
            if not ok then geterrorhandler()(err) end
        end
        return
    end
    A:Invalidate(unit and UnitGUID(unit))
    for key, callback in pairs(A.listeners) do
        local ok, err = pcall(callback, unit)
        if not ok then geterrorhandler()(err) end
    end
end)

-- Shared rank/name matching; consumer-specific priorities and overrides stay local.
local spellNames = {}
local function SpellName(id)
    if not spellNames[id] then spellNames[id] = GetSpellInfo(id) end
    return spellNames[id]
end
function A:GetSpellName(id)
    if id == nil then return end
    return SpellName(id)
end
function A:BuildSpellIndex(data)
    local result = {}
    for id, entry in pairs(data) do
        if type(id) == "number" and (type(entry) ~= "table" or entry.enabled ~= false) then
            local name = SpellName(id)
            if name and (not result[name] or id > result[name]) then result[name] = id end
        end
    end
    return result
end
function A:ResolveSpell(data, id, names)
    if data[id] ~= nil then return data[id], id end
    local name = id and SpellName(id)
    local match = name and names and names[name]
    if match and data[match] ~= nil then return data[match], match end
    local record = SarychUI.Data.AuraTracking.records[id]
    local parent = record and record.bigDebuffs and record.bigDebuffs.parent
    if parent and data[parent] ~= nil then return data[parent], parent end
end
