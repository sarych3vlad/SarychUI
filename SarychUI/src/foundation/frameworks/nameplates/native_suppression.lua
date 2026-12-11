-- One owner for the native exclusion channels; catalogues contribute policies.
local Filter = { collectors = {}, suspended = {}, dirty = true }
SarychUI.NameplateNativeSuppression = Filter
local ID_CVAR, GUID_CVAR = "sarychCreatureOmissions", "sarychEntityOmissions"
function Filter:Register(owner, collect)
    self.collectors[owner] = collect
    self.dirty = true
end
function Filter:Invalidate()
    self.dirty = true
    if SarychUI.NameplateNativePresentation then SarychUI.NameplateNativePresentation:Invalidate() end
end
function Filter:SetSuspended(owner, suspended)
    self.suspended[owner] = suspended or nil
    if SarychUI.NameplateNativePresentation then SarychUI.NameplateNativePresentation:SetSuspended(owner, suspended) end
    self.dirty = true
end
local function Serialize(set, numeric)
    local values = {}
    for value in pairs(set) do values[#values + 1] = value end
    table.sort(values)
    if numeric then for index, value in ipairs(values) do values[index] = tostring(value) end end
    return table.concat(values, ";")
end
local function Apply(api, name, desired)
    if api:ReadCVarString(name) == desired then return true end
    return api:WriteCVar(name, desired) and api:ReadCVarString(name) == desired
end
function Filter:Sync()
    self.dirty = false
    if SarychUI.NameplateNativePresentation then SarychUI.NameplateNativePresentation:Sync() end
    self.ids, self.guids, self.active, self.guidActive = {}, {}, false, false
    local api = SarychUI.NativeAPI and SarychUI.NativeAPI.Visuals
    if not api or not api:IsCVarAvailable(ID_CVAR) then return false end
    if not self.logout then
        self.logout = CreateFrame("Frame")
        self.logout:RegisterEvent("PLAYER_LOGOUT")
        self.logout:SetScript("OnEvent", function()
            self.shuttingDown = true
            self:Sync()
        end)
    end
    local compat = SarychUI.Compatibility
    local enabled = not self.shuttingDown and compat and compat:IsAwesomeWotlkEnabled()
    local ids, guids = {}, {}
    if enabled then
        for owner, collect in pairs(self.collectors) do
            if not self.suspended[owner] then collect(ids, guids) end
        end
    end
    if Apply(api, ID_CVAR, Serialize(ids, true)) then
        self.active = enabled and true or false
        self.ids = ids
    else
        Apply(api, ID_CVAR, "")
    end
    if api:IsCVarAvailable(GUID_CVAR) then
        local value = Serialize(guids)
        if #value <= 4096 and Apply(api, GUID_CVAR, value) then
            self.guidActive = enabled and true or false
            self.guids = guids
        else
            -- Overflow/failed replacement must not leave an older profile's
            -- hidden pets behind. Release the channel and keep Lua fallback.
            Apply(api, GUID_CVAR, "")
        end
    end
    return self.active
end
function Filter:SyncIfDirty() if self.dirty then self:Sync() end end
function Filter:IsCovered(id, guid)
    return (self.active and self.ids[id]) or (self.guidActive and self.guids[guid]) or false
end
function Filter:NormalizeGUID(guid)
    -- Never convert a 64-bit GUID to a Lua number (double precision loses bits).
    if type(guid) == "string" and #guid == 18 and guid:match("^0[xX]%x+$")
        and SarychUI.NameplateIdentity:GetCreatureID(guid) then
        return "0x" .. guid:sub(3):upper()
    end
end
