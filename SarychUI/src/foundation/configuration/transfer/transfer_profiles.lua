-- Account-wide action profiles. No events, background capture or spec switching.
local SUI = SarychUI
local Transfer = SUI.Transfer
local PROFILE_VERSION = 1
local EMPTY = {}

local function T(key, ...)
    return SUI:T(key, ...)
end

local function Store(create)
    local global = SUI.db and SUI.db.global
    if not global then return end
    if not global.actionProfiles and create then
        global.actionProfiles = { version = PROFILE_VERSION, order = {}, entries = {} }
    end
    local store = global.actionProfiles
    if type(store) ~= "table" or store.version ~= PROFILE_VERSION
        or type(store.order) ~= "table" or type(store.entries) ~= "table" then return end
    return store
end

function Transfer.GetActionProfileOrder()
    local store = Store()
    return store and store.order or EMPTY
end

function Transfer.GetActionProfile(id)
    local store = Store()
    return store and store.entries[id]
end

function Transfer.GetActionProfileTalentGroup()
    return GetActiveTalentGroup and GetActiveTalentGroup() == 2 and 2 or 1
end

local function TalentInfo(group)
    local points, name, icon, highest = {}, nil, nil, -1
    for tab = 1, (GetNumTalentTabs and GetNumTalentTabs() or 0) do
        local tabName, tabIcon, spent = GetTalentTabInfo(tab, false, false, group)
        spent = tonumber(spent) or 0
        points[#points + 1] = spent
        if spent > highest then
            highest, name, icon = spent, tabName, tabIcon
        end
    end
    return name, icon, table.concat(points, "/")
end

function Transfer.SaveActionProfile()
    if InCombatLockdown() then return nil, T("ui.transfer_profiles.combat") end
    if (UnitHasVehicleUI and UnitHasVehicleUI("player"))
        or (IsPossessBarVisible and IsPossessBarVisible()) then
        return nil, T("ui.transfer_profiles.vehicle")
    end
    local store = Store(true)
    if not store then return nil, T("ui.transfer_profiles.unavailable") end
    local group = Transfer.GetActionProfileTalentGroup()
    local data, err = Transfer.Capture()
    if not data then return nil, err end
    local talents = SUI.TalentProfiles
    if talents then
        data.talents, err = talents.Capture(group)
        if err then return nil, err end
    end
    local name, icon, points = TalentInfo(group)
    local now = time()
    -- Finish collection/encoding before touching an existing saved spec.
    local Encode = SUI.TransferEncode
    local spec = {
        name = name, icon = icon, points = points, savedAt = now,
        payload = Encode.Encode(Encode.Serialize(data)),
    }
    local id = data.character
    if data.talents then
        local templateName
        templateName, err = talents.SaveTemplate(data.talents, id, group, data.class)
        if not templateName then return nil, err end
    end
    local entry = store.entries[id]
    if not entry then
        entry = { character = id, specs = {} }
        store.entries[id] = entry
        table.insert(store.order, 1, id)
    end
    entry.name, entry.realm = UnitName("player"), GetRealmName()
    entry.class = data.class
    entry.race = select(2, UnitRace("player"))
    entry.sex = UnitSex("player")
    entry.savedAt = now
    entry.specs[group] = spec
    return entry, group
end

function Transfer.MoveActionProfile(id, direction)
    if direction ~= -1 and direction ~= 1 then return false end
    local store = Store()
    if not store then return false end
    for index, key in ipairs(store.order) do
        if key == id then
            local other = index + direction
            if other < 1 or other > #store.order then return false end
            store.order[index], store.order[other] = store.order[other], key
            return true
        end
    end
    return false
end

function Transfer.DeleteActionProfile(id)
    local store = Store()
    if not store or not store.entries[id] then return false end
    store.entries[id] = nil
    for index, key in ipairs(store.order) do
        if key == id then table.remove(store.order, index); break end
    end
    return true
end

function Transfer.ReadActionProfile(id, group)
    local entry = Transfer.GetActionProfile(id)
    local spec = entry and entry.specs and entry.specs[group]
    if not spec or type(spec.payload) ~= "string" then
        return nil, T("ui.transfer_profiles.missing_spec")
    end
    local Encode = SUI.TransferEncode
    local ok, data = pcall(function()
        local body = Encode.Decode(spec.payload)
        return body and Encode.Deserialize(body)
    end)
    if not ok or type(data) ~= "table" or data.version ~= PROFILE_VERSION
        or data.character ~= entry.character or data.class ~= entry.class then
        return nil, T("ui.transfer_profiles.invalid")
    end
    -- Older saves contain only bars, keys and macros. A missing category is
    -- different from an empty table (e.g. all camera settings at defaults).
    local copy = { version = data.version, character = data.character, class = data.class }
    local found = false
    for _, category in ipairs(Transfer.CATEGORIES) do
        local key = category.key
        if data[key] ~= nil then
            if type(data[key]) ~= "table" then return nil, T("ui.transfer_profiles.invalid") end
            copy[key], found = data[key], true
        end
    end
    if not found then return nil, T("ui.transfer_profiles.invalid") end
    if copy.actions or copy.macros then copy.macroDefs = data.macroDefs end
    if copy.actions or copy.interface then copy.actionBarVisibility = data.actionBarVisibility end
    if type(data.talents) == "string" then copy.talents = data.talents end
    return copy
end

function Transfer.ApplyActionProfile(data, selected, targetGroup, remap, onDone, isCurrent)
    if InCombatLockdown() then return false, T("ui.transfer_profiles.combat") end
    if targetGroup ~= Transfer.GetActionProfileTalentGroup() then
        return false, T("ui.transfer_profiles.spec_changed")
    end
    local selection, hasSettings = {}, false
    for _, category in ipairs(Transfer.CATEGORIES) do
        local key = category.key
        if selected[key] and type(data[key]) == "table" then
            selection[key], hasSettings = true, true
        end
    end
    if selected.talents and data.talents then selection.talents = true end
    if not hasSettings and not selection.talents then return false, T("ui.transfer_profiles.select_category") end
    if (selection.actions or selection.talents) and data.class ~= select(2, UnitClass("player")) then
        return false, T("ui.transfer_profiles.other_class")
    end
    local function applyRest()
        if InCombatLockdown() then return false, T("ui.transfer_profiles.combat") end
        if targetGroup ~= Transfer.GetActionProfileTalentGroup() then
            return false, T("ui.transfer_profiles.spec_changed")
        end
        if isCurrent and not isCurrent() then return false end
        if hasSettings then
            return Transfer.Import(data, selection, remap)
        end
        return true
    end
    if selection.talents then
        local talents = SUI.TalentProfiles
        if not talents then return false, T("ui.transfer_profiles.talents_unavailable") end
        local ok, err, waiting = talents.Apply(data.talents, data.class, targetGroup, function(applied, reason)
            if isCurrent and not isCurrent() then return end
            if applied then applied, reason = applyRest() end
            if onDone then onDone(applied, reason) end
        end, isCurrent)
        if waiting then return nil, nil, true end
        if not ok then return false, err end
    end
    return applyRest()
end
