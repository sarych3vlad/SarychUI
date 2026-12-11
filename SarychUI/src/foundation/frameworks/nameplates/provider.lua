-- One capability boundary for native nameplate backends. Keep saved profiles
-- and consumers independent of the global table exported by a particular DLL.
local Provider = { listeners = {} }
SarychUI.NameplateProvider = Provider
local empty = {}
local WATCH_KEY = "NameplateProvider"

local function HasMethods(api)
    return type(api) == "table" and type(api.GetNamePlates) == "function"
        and type(api.GetNamePlateForUnit) == "function"
end

local function IsSarychReady(api)
    if type(api) ~= "table" or api.apiVersion ~= 1 or api.provider ~= "warcraft-lab"
        or type(api.capabilities) ~= "table" or api.capabilities.nameplates ~= true
        or api.capabilities.unitTokens ~= true or type(api.IsReady) ~= "function" then
        return false
    end
    local ok, ready = pcall(api.IsReady)
    return ok and ready == true and HasMethods(api)
end

function Provider:GetAPI()
    local root = type(_G.Sarych) == "table" and _G.Sarych
    local custom = root and root.C_NamePlate
    if IsSarychReady(custom) then return custom, "Sarych API" end
    custom = root and root.Nameplates
    if IsSarychReady(custom) then return custom, "Sarych API" end
    local legacy = _G.C_NamePlate
    -- Our DLL may publish a compatibility alias before its native data exists.
    -- Never interpret that alias as an independent, ready Awesome installation.
    if type(legacy) == "table" and (legacy.provider == "warcraft-lab" or legacy == custom) then
        if IsSarychReady(legacy) then return legacy, "Sarych API" end
    elseif HasMethods(legacy) then
        return legacy, "AwesomeWotlk"
    end
end

function Provider:IsAvailable()
    return self:GetAPI() ~= nil
end

function Provider:GetLabel()
    local _, label = self:GetAPI()
    return label or "Nameplate API"
end

function Provider:GetNamePlates()
    local api = self:GetAPI()
    if not api then return empty end
    local ok, plates = pcall(api.GetNamePlates)
    return ok and type(plates) == "table" and plates or empty
end

function Provider:GetNamePlateForUnit(unit)
    if not unit then return nil end
    local api = self:GetAPI()
    if not api then return nil end
    local ok, plate = pcall(api.GetNamePlateForUnit, unit)
    if ok and (type(plate) == "table" or type(plate) == "userdata") then return plate end
end

-- Optional native fields can arrive on a different update than the unit token.
-- Reuse the backend's GUID lookup (and its canonicalization) when available.
-- Range-only clients have no native binding to cross-check.
function Provider:MatchesPlateGUID(plate, guid)
    local unit = plate.namePlateUnitToken or plate.unit
    if not unit then return true end
    local api = self:GetAPI()
    if not api then return true end
    local ok, current = pcall(api.GetNamePlateForUnit, unit)
    if not ok or current ~= plate then return false end
    if type(api.GetNamePlateByGUID) == "function" then
        ok, current = pcall(api.GetNamePlateByGUID, guid)
        return ok and current == plate
    end
    return UnitGUID(unit) == guid
end

function Provider:Refresh()
    local api, label = self:GetAPI()
    local profile = SarychUI.db and SarychUI.db.profile
    local settings = profile and profile.modules and profile.modules.plates_auras
    local enabled = settings and settings.useAwesomeWotlk == true and api ~= nil or false
    if api == self.api and label == self.label and enabled == self.enabled then return end
    self.api, self.label, self.enabled = api, label, enabled
    local visibility = SarychUI.NameplateVisibility
    if visibility then visibility:Invalidate() end
    local compat = SarychUI.Compatibility
    if compat and compat.InvalidateDllStatusCache then compat:InvalidateDllStatusCache() end
    if compat and compat.NotifyDllStatusUi then compat:NotifyDllStatusUi() end
    for _, listener in pairs(self.listeners) do
        local ok, err = pcall(listener, enabled, label)
        if not ok and geterrorhandler then geterrorhandler()(err) end
    end
end

function Provider:Subscribe(key, listener)
    self.listeners[key] = listener
end

function Provider:StartWatching()
    local scheduler = SarychUI.UpdateScheduler
    if not scheduler or self.watching then return end
    self.watching = true
    -- A single cheap readiness check; no plate scan, secondary index or frame
    -- driver. It also catches a backend that appears after PLAYER_LOGIN.
    scheduler:RegisterUpdate(WATCH_KEY, 1, function() Provider:Refresh() end)
end

local events = CreateFrame and CreateFrame("Frame")
if events then
    events:RegisterEvent("PLAYER_LOGIN")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:SetScript("OnEvent", function()
        Provider:Refresh()
        Provider:StartWatching()
    end)
end
