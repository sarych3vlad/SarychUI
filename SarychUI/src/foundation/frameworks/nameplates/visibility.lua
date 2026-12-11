-- Overlay visibility follows display policy, never the alpha of a hidden
-- health bar: icon-only and name-only plates still have visible overlays.
local Visibility = {}
SarychUI.NameplateVisibility = Visibility
local roots, byGUID, byName, playerFramesByName = {}, {}, {}, {}
local observed = setmetatable({}, {__mode="k"})
local records = setmetatable({}, {__mode="k"})
local hooked = setmetatable({}, {__mode="k"})
local suppressed = setmetatable({}, {__mode="k"})
local indexTime, library, callbacksInstalled
local function ShortName(name) return name and name:match("^[^-]+") end

function Visibility:Invalidate() indexTime = nil end
function Visibility:NameMatches(name, other)
    if not name or not other then return false end
    if name == other then return true end
    if name:find("-", 1, true) and other:find("-", 1, true) then return false end
    return ShortName(name) == ShortName(other)
end

function Visibility:Observe(root, unit, guid)
    if not root then return end
    suppressed[root] = nil
    local entry = observed[root]
    if entry and entry.unit == unit and entry.guid == guid then return end
    if entry and entry.guid == guid and entry.unit and UnitGUID(entry.unit) == guid
        and (unit == nil or UnitGUID(unit) == guid) then return end
    entry = entry or {}; observed[root] = entry
    entry.unit, entry.guid = unit, guid
    self:Invalidate()
end

function Visibility:Forget(root)
    observed[root] = nil
    suppressed[root] = true
    roots[root] = nil
    self:Invalidate()
end

function Visibility:IsHidden(root)
    if not root then return true end
    if root.IsShown and not root:IsShown() then return true end
    if root._suiPetHidden or root._suiTotemHidden then return true end
    local frame = root.UnitFrame
    return frame and (frame.VisibilityChanged or frame._suiPetAction == "hide"
        or frame._suiTotemAction == "hide" or (frame.IsShown and not frame:IsShown())) or false
end

function Visibility:SetHidden(root, kind, hidden)
    local key = kind == "totem" and "_suiTotemHidden" or "_suiPetHidden"
    hidden = hidden and true or nil
    if root[key] == hidden then return end
    root[key] = hidden
    self:Invalidate()
    if hidden and _G.sarPlatesAuras_HidePlateAuras then
        _G.sarPlatesAuras_HidePlateAuras(root)
    end
    if _G.Autolos and _G.Autolos.RefreshNameplate then
        _G.Autolos.RefreshNameplate(root, {layoutOnly=true})
    end
end

local function Consider(root)
    if not root or roots[root] or suppressed[root] or Visibility:IsHidden(root) then return end
    if not hooked[root] and root.HookScript then
        hooked[root] = true
        root:HookScript("OnHide", function() Visibility:Forget(root) end)
        root:HookScript("OnShow", function() suppressed[root] = nil; Visibility:Invalidate() end)
    end
    local hint = observed[root]
    local frame = root.UnitFrame
    local token = (hint and hint.unit) or root.namePlateUnitToken or (frame and frame.unit)
    if not (token and UnitExists(token) and SarychUI.NameplateProvider:GetNamePlateForUnit(token) == root) then token = nil end
    local hintGUID = hint and hint.guid
    if hint and hint.unit and UnitGUID(hint.unit) ~= hintGUID then hintGUID = nil end
    local guid = token and UnitGUID(token) or hintGUID or root.guid or (library and library:GetGUID(root))
    local region = library and library:GetNameRegion(root)
    local name = region and region:GetText() or (frame and frame.UnitName)
    if name then name = name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
    local record = records[root]
    if not record then record = {}; records[root] = record end
    record.guid, record.unit, record.name, record.nextName = guid, token, name, nil
    roots[root] = record
    if guid then
        if byGUID[guid] == nil then byGUID[guid] = root else byGUID[guid] = false end
    end
    local short = ShortName(name)
    if short then record.nextName = byName[short]; byName[short] = root end
end

function Visibility:RefreshVisible()
    local now = GetTime()
    if indexTime == now then return end
    for key in pairs(roots) do roots[key] = nil end
    for key in pairs(byGUID) do byGUID[key] = nil end
    for key in pairs(byName) do byName[key] = nil end
    for key in pairs(playerFramesByName) do playerFramesByName[key] = nil end
    library = library or (LibStub and LibStub("LibNameplates-1.0", true))
    if library and library.RegisterCallback and not callbacksInstalled then
        callbacksInstalled = true
        local function Changed(event, plate, guid, unit)
            local root = plate and (library.realPlate[plate] or plate)
            if root and event == "LibNameplates_RecycleNameplate" then
                Visibility:Forget(root)
            elseif root and event == "LibNameplates_FoundGUID" and guid then
                Visibility:Observe(root, unit, guid)
            elseif root and event == "LibNameplates_NewNameplate" then
                -- Another callback may already have supplied this new plate's
                -- binding; recycle/OnHide owns removal of the previous one.
                suppressed[root] = nil
            end
            Visibility:Invalidate()
        end
        library.RegisterCallback(Visibility, "LibNameplates_NewNameplate", Changed)
        library.RegisterCallback(Visibility, "LibNameplates_FoundGUID", Changed)
        library.RegisterCallback(Visibility, "LibNameplates_RecycleNameplate", Changed)
    end
    if library then
        for _, plate in library:IteratePlates() do Consider(library.realPlate[plate] or plate) end
    end
    for root in pairs(observed) do Consider(root) end
    local pack = _G.SarychUI_ElvUI_NamePlates
    local np = pack and pack[1] and pack[1]:GetModule("NamePlates", true)
    if np and np.VisiblePlates then
        for frame in pairs(np.VisiblePlates) do
            -- Identity learning also serves name-only/filtered player frames.
            -- Keep their unique-name lookup independent of overlay visibility.
            local name = frame.UnitName
            if name and (frame.UnitType == "FRIENDLY_PLAYER" or frame.UnitType == "ENEMY_PLAYER") then
                if playerFramesByName[name] == nil then playerFramesByName[name] = frame
                else playerFramesByName[name] = false end
            end
            Consider(frame:GetParent())
        end
    end
    indexTime = now
end

function Visibility:IterateVisible()
    self:RefreshVisible()
    return pairs(roots)
end

-- Missing and ambiguous player names share the same frame-scoped index as
-- GUID/aura lookups, instead of scanning every plate for every combat event.
function Visibility:FindUniquePlayerFrame(name)
    self:RefreshVisible()
    return playerFramesByName[name] or nil
end

function Visibility:FindVisible(guid, name, unit)
    if not guid then return end
    if unit and UnitGUID(unit) == guid then
        local root = SarychUI.NameplateProvider:GetNamePlateForUnit(unit)
        if root and not suppressed[root] and not self:IsHidden(root) then
            self:Observe(root, unit, guid)
            return root, unit
        end
    end
    self:RefreshVisible()
    local root = byGUID[guid]
    if root and not suppressed[root] and not self:IsHidden(root) then
        local record = roots[root]
        -- Native recycled plates can retain an old GUID until LibNameplates
        -- learns the new one. Require a compatible name unless a live token exists.
        if record.unit or not name or not record.name or record.name == "" or self:NameMatches(record.name, name) then
            return root, record.unit
        end
    end
    if not name or byGUID[guid] == false then return end
    local candidate = byName[ShortName(name)]
    local found
    while candidate do
        local record = roots[candidate]
        if not record.guid and not self:IsHidden(candidate) and self:NameMatches(record.name, name) then
            if found then return end
            found = candidate
        end
        candidate = record.nextName
    end
    if found then return found, roots[found].unit end
end
