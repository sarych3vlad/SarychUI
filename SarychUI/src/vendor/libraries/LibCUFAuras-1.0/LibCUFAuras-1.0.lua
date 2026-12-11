local lib, version = LibStub("LibCUFAuras-1.0");
if ( not lib ) then error("not found LibCUFAuras-1.0") end
if ( version > 1 ) then return end

local pairs   = pairs;
local tinsert = table.insert;
local tremove = table.remove;

-- SarychUI owns this data; never merge with an external ClassicAPI registry.
local LOSS_OF_CONTROL_STORAGE = SarychUI.Data.GroupAuras.lossOfControl;
local CLASS_AURAS          = lib.CLASS_AURAS;
local CanApplyAuras        = lib.UNIT_CAN_APPLY_AURAS[select(2, UnitClass("player"))];
local AuraTracking = SarychUI.AuraTracking;
local ReadAura = AuraTracking and AuraTracking.UnitAura or UnitAura;
local sharedAuraEvents = AuraTracking and AuraTracking.Subscribe and AuraTracking.Unsubscribe;

lib.CASHE = {};
lib.callbacksUsed = {};
local freeAuras, MAX_FREE_AURAS = {}, 256;
local queuedUnits, readyUnits, wantedUnits = {}, {}, {};
local wantedTargets, genericTargets, freeTargets = {}, {}, {};
local deliveryTargets, deliveryDepth = {}, 0;
local CollectWantedUnits, consumerRevision;
local queueKey = {};
local SOURCE = "src/vendor/libraries/LibCUFAuras-1.0/LibCUFAuras-1.0.lua";

function lib.callbacks:OnUsed(target, eventname)
    lib.callbacksUsed[eventname] = lib.callbacksUsed[eventname] or {};
    tinsert(lib.callbacksUsed[eventname], #lib.callbacksUsed[eventname] + 1, target);

    if sharedAuraEvents then
        -- Invalidate once in the shared dispatcher, before any consumer reads.
        AuraTracking:Subscribe("LibCUFAuras", function(unit)
            lib.events:UNIT_AURA(nil, unit, true);
        end);
    else
        lib.events:RegisterEvent("UNIT_AURA");
    end
    lib.events:RegisterEvent("UNIT_TARGET");
    lib.events:RegisterEvent("PLAYER_ENTERING_WORLD");
    lib.events:RegisterEvent("UPDATE_MOUSEOVER_UNIT");
    lib.events:RegisterEvent("PLAYER_TARGET_CHANGED");
    lib.events:RegisterEvent("PLAYER_REGEN_DISABLED");
    lib.events:RegisterEvent("PLAYER_REGEN_ENABLED");
end

function lib.callbacks:OnUnused(target, eventname)
    if ( lib.callbacksUsed[eventname] ) then
        for i = #lib.callbacksUsed[eventname], 1, -1 do
            if ( lib.callbacksUsed[eventname][i] == target ) then
                tremove(lib.callbacksUsed[eventname], i);
            end
        end
    end

    for event, value in pairs(lib.callbacksUsed) do
        if ( #value == 0 ) then
            lib.callbacksUsed[event] = nil;
        end
    end

    if next(lib.callbacksUsed) then return; end
    local scheduler = SarychUI.UpdateScheduler;
    if scheduler then scheduler:CancelQueued(queueKey); end
    for guid in pairs(queuedUnits) do queuedUnits[guid] = nil; end
    for guid in pairs(readyUnits) do readyUnits[guid] = nil; end
    for target in pairs(genericTargets) do genericTargets[target] = nil; end
    for guid, targets in pairs(wantedTargets) do
        for target in pairs(targets) do targets[target] = nil; end
        wantedTargets[guid] = nil;
        freeTargets[#freeTargets + 1] = targets;
    end
    consumerRevision = nil;
    for guid in pairs(lib.CASHE) do
        lib:RemoveAllAurasFromGUID(guid);
        lib.CASHE[guid] = nil;
    end

    lib.events:UnregisterEvent("UNIT_AURA");
    if sharedAuraEvents then AuraTracking:Unsubscribe("LibCUFAuras"); end
    lib.events:UnregisterEvent("UNIT_TARGET");
    lib.events:UnregisterEvent("PLAYER_ENTERING_WORLD");
    lib.events:UnregisterEvent("UPDATE_MOUSEOVER_UNIT");
    lib.events:UnregisterEvent("PLAYER_TARGET_CHANGED");
    lib.events:UnregisterEvent("PLAYER_REGEN_DISABLED");
    lib.events:UnregisterEvent("PLAYER_REGEN_ENABLED");
end

local function ResetUnitAuras(unitID)
    lib:RemoveAllAurasFromGUID(UnitGUID(unitID));
end

local function GetAuraPriority(name, spellId)

    if CanApplyAuras[name] then
        if CanApplyAuras[name].appliesOnlyYourself then
            return 1;
        end
        return UnitAffectingCombat("player") and 1 or 2;
    end

    if ( LOSS_OF_CONTROL_STORAGE[spellId] ) then
        return LOSS_OF_CONTROL_STORAGE[spellId][2];
    end

    if lib.HealingTakenEffect[spellId] then
        return 1;
    end

    return 0;
end

local sortPriorFunc = function (a,b)
    if a.priorityIndex == b.priorityIndex then
        return a.expirationTime > b.expirationTime;
    end

    return a.priorityIndex > b.priorityIndex;
end

function lib:AddAuraFromUnitID(index, filterType, dstGUID, ...)
    local spellName, texture, stackCount, dispelType, duration, expirationTime, unitCaster, canStealOrPurge, shouldConsolidate, spellID, canApplyAura, deferSort = ...;

    local tracker = self.CASHE[dstGUID] or {};
    local count = #freeAuras;
    local aura = freeAuras[count];
    if aura then freeAuras[count] = nil; else aura = {}; end
    aura.index = index;
    aura.filterType = filterType;
    aura.priorityIndex = GetAuraPriority(spellName, spellID);
    aura.name, aura.texture, aura.stackCount = spellName, texture, stackCount;
    aura.debuffType, aura.duration, aura.expirationTime = dispelType, duration, expirationTime;
    aura.unitCaster, aura.canStealOrPurge = unitCaster, canStealOrPurge;
    aura.shouldConsolidate, aura.spellID = shouldConsolidate, spellID;
    aura.canApplyAura, aura.isBossDebuff = canApplyAura, LOSS_OF_CONTROL_STORAGE[spellID];
    tracker[#tracker + 1] = aura;

    if not deferSort then table.sort(tracker, sortPriorFunc); end
    self.CASHE[dstGUID] = tracker;
end

 local function CheckUnitAuras(unitID, filterType)
    local index = 1;
    local dstGUID = UnitGUID(unitID);
    local _, name, texture, stackCount, dispelType, duration, expirationTime, unitCaster, shouldConsolidate, spellID, canStealOrPurge;
    while ( true ) do
        name, _, texture, stackCount, dispelType, duration, expirationTime, unitCaster, canStealOrPurge, shouldConsolidate, spellID = ReadAura(unitID, index, filterType);
        if ( not name ) then break end
        lib:AddAuraFromUnitID(
                                index,
                                filterType,
                                dstGUID,
                                name,
                                texture,
                                stackCount,
                                dispelType,
                                duration,
                                expirationTime,
                                unitCaster,
                                canStealOrPurge,
                                shouldConsolidate,
                                spellID,
                                ( CanApplyAuras[name] and CanApplyAuras[name].canApplyAura ),
                                true
                            );
        index = index + 1;
    end

end

local function UnitAurasUpdate(unitID)
    local guid = UnitGUID(unitID);
    if not guid then return; end
    ResetUnitAuras(unitID);

    CheckUnitAuras(unitID, "HELPFUL");
    CheckUnitAuras(unitID, "HARMFUL");
    CheckUnitAuras(unitID, "HARMFUL|RAID");
    local tracker = lib.CASHE[guid];
    if tracker and #tracker > 1 then table.sort(tracker, sortPriorFunc); end
    -- Consumers must see all three filters together, never partial snapshots.
    if not lib.callbacks.FireForTargets then
        lib.callbacks:Fire("COMPACT_UNIT_FRAME_UNIT_AURA", guid);
        return;
    end
    if consumerRevision ~= lib.callbacks.revision then CollectWantedUnits(); end
    -- Keep each nested delivery's selection stable even if a callback changes
    -- subscriptions and requests another snapshot synchronously.
    deliveryDepth = deliveryDepth + 1;
    local targets = deliveryTargets[deliveryDepth];
    if not targets then targets = {}; deliveryTargets[deliveryDepth] = targets; end
    for target in pairs(genericTargets) do targets[target] = true; end
    local consumers = wantedTargets[guid];
    if consumers then for target in pairs(consumers) do targets[target] = true; end end
    lib.callbacks:FireForTargets("COMPACT_UNIT_FRAME_UNIT_AURA", targets, guid);
    for target in pairs(targets) do targets[target] = nil; end
    deliveryDepth = deliveryDepth - 1;
end

CollectWantedUnits = function()
    for guid in pairs(wantedUnits) do wantedUnits[guid] = nil; end
    for target in pairs(genericTargets) do genericTargets[target] = nil; end
    for guid, targets in pairs(wantedTargets) do
        for target in pairs(targets) do targets[target] = nil; end
        wantedTargets[guid] = nil;
        freeTargets[#freeTargets + 1] = targets;
    end
    consumerRevision = lib.callbacks.revision;
    -- CallbackHandler stores the actual subscriber frames in its registry.
    -- OnUsed's target is the library itself, not the subscribing frame.
    local registry = lib.callbacks.events;
    if not registry then return false; end
    local listeners = rawget(registry, "COMPACT_UNIT_FRAME_UNIT_AURA");
    if not listeners then return true; end
    local unknown = false;
    for target in pairs(listeners) do
        local unit = type(target) == "table" and (target.displayedUnit or target.unit);
        local targeted = type(target) == "table" and target._suiCUFAuraTargeted;
        -- Existing third-party subscribers retain the broadcast contract.
        if not targeted then genericTargets[target] = true; end
        if unit then
            if not target.IsVisible or target:IsVisible() then
                local guid = UnitGUID(unit);
                if guid then
                    wantedUnits[guid] = unit;
                    if targeted then
                        local targets = wantedTargets[guid];
                        if not targets then
                            local count = #freeTargets;
                            targets = freeTargets[count] or {};
                            freeTargets[count] = nil;
                            wantedTargets[guid] = targets;
                        end
                        targets[target] = true;
                    end
                end
            end
        elseif type(target) ~= "table" or not target.IsVisible then
            -- Keep compatibility with listeners that don't expose a frame/unit.
            unknown = true;
        end
    end
    return not unknown;
end

local function FlushQueuedUnits()
    queuedUnits, readyUnits = readyUnits, queuedUnits;
    local filterConsumers = CollectWantedUnits();
    for guid, unit in pairs(readyUnits) do
        readyUnits[guid] = nil;
        if filterConsumers then unit = wantedUnits[guid]; end
        -- Tokens can change ownership between the event and next render frame.
        if unit and UnitGUID(unit) == guid then UnitAurasUpdate(unit); end
    end
    if filterConsumers then
        for guid in pairs(lib.CASHE) do
            if not wantedUnits[guid] then
                lib:RemoveAllAurasFromGUID(guid);
                lib.CASHE[guid] = nil;
            end
        end
    end
end

local function QueueUnitAuras(unitID)
    local guid = unitID and UnitGUID(unitID);
    if not guid then return; end
    local scheduler = SarychUI.UpdateScheduler;
    if not scheduler then CollectWantedUnits(); UnitAurasUpdate(unitID); return; end
    queuedUnits[guid] = unitID;
    scheduler:Queue(queueKey, FlushQueuedUnits, nil, SOURCE);
end

function lib.events:UNIT_AURA(_, unitID, sharedDispatch)
    -- Direct callers/legacy event owners still require a fresh observation.
    if AuraTracking and not sharedDispatch then AuraTracking:Invalidate(unitID and UnitGUID(unitID)); end
    QueueUnitAuras(unitID);
end

function lib:RequestUnitAuras(unitID)
    QueueUnitAuras(unitID);
end

local function UnitsAurasUpdate()
    -- Combat changes priority, not the roster. Queue only actual consumers and
    -- collapse these requests with any UNIT_AURA events already pending.
    if CollectWantedUnits() then
        for _, unit in pairs(wantedUnits) do QueueUnitAuras(unit); end
        return;
    end
    QueueUnitAuras("player");
    local raid = GetNumRaidMembers() > 0;
    local prefix, count = raid and "raid" or "party", raid and 40 or 4;
    for i = 1, count do
        local unit = prefix..i;
        if UnitExists(unit) then QueueUnitAuras(unit); end
    end
end

function lib.events:PLAYER_ENTERING_WORLD()
    UnitsAurasUpdate();
end

function lib.events:PLAYER_REGEN_ENABLED()
    UnitsAurasUpdate();
end

function lib.events:PLAYER_REGEN_DISABLED()
    UnitsAurasUpdate();
end

-- Remove all auras on a GUID. They must have died
function lib:RemoveAllAurasFromGUID(dstGUID)
    local tracker = self.CASHE[dstGUID];
    if ( tracker ) then
        for i = #tracker, 1, -1 do
            local aura = tracker[i];
            tracker[i] = nil;
            if #freeAuras < MAX_FREE_AURAS then freeAuras[#freeAuras + 1] = aura; end
        end
    end
end

local function GetAurasValue(sizeTable, value)
    return sizeTable >= value and value or nil;
end

local function IsNull(object)
    return #object == 0;
end

do

    local auraSlots = {};
    function lib:UnitAuraSlots(unit, filter, maxCount, continuationToken)
        if ( continuationToken or not self.CASHE[UnitGUID(unit)] ) then
            return;
        end

        table.wipe(auraSlots);
        for key, value in ipairs(self.CASHE[UnitGUID(unit)]) do
            if ( value.filterType == filter ) then
                auraSlots[#auraSlots + 1] = key;
            end
        end

        local countValue = GetAurasValue(#auraSlots, maxCount);

        if ( IsNull(auraSlots) ) then
            return nil;
        end

        return countValue, unpack(auraSlots, 1, countValue or #auraSlots);
    end

end

function lib:UnitAuraBySlot(unit, slot)
    assert(unit, "UnitAuraBySlot: not found unit");
    assert(slot, "UnitAuraBySlot: not found slot");
    assert(type(unit)=="string", "UnitAuraBySlot: unit is not string value.");
    assert(type(slot)=="number", "UnitAuraBySlot: slot is not number value.");

    local tracker = self.CASHE[UnitGUID(unit)];
    local info = tracker and tracker[slot];
    if ( info ) then
        return info.name,              -- 1
               info.texture,           -- 2
               info.stackCount,        -- 3
               info.debuffType,        -- 4
               info.duration,          -- 5
               info.expirationTime,    -- 6
               info.unitCaster,        -- 7
               info.shouldConsolidate, -- 8
               info.spellID,           -- 9
               info.spellID,           -- 10
               info.canApplyAura,      -- 11
               info.isBossDebuff,      -- 12
               info.index;             -- 13
    end
end

function lib:SpellGetVisibilityInfo(spellID, visType)
    spellID = tonumber(spellID);
    assert(type(spellID)=="number", "spellID is not number value");
    local info = CLASS_AURAS[GetSpellInfo(spellID)];
    if ( not info ) then
        return false;
    end
    return info[visType].hasCustom, info[visType].alwaysShowMine, info[visType].showForMySpec;
end

function lib:SpellIsSelfBuff(spellID)
    spellID = tonumber(spellID);
    assert(type(spellID)=="number", "spellID is not number value");

    return CanApplyAuras[GetSpellInfo(spellID)];
end
