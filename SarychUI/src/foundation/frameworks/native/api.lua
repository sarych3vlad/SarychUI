-- Resolve optional client extensions per capability. A namespace or wrapper
-- alone is not evidence that its native target exists in this launch profile.
local API = {}
SarychUI.NativeAPI = API
local CVAR_GLOBALS = {Get = "GetCVar", Set = "SetCVar", GetDefault = "GetCVarDefault"}
local EXTENSION_PATHS = {"UnitOwner", "UnitTokenFromGUID", "GetSpellBaseCooldown",
    "GetInventoryItemTransmog", "C_VoiceChat.SpeakText", "FlashWindow"}

local function SarychAPI()
    local api = _G.Sarych
    if type(api) == "table" and api.apiVersion == 1 and api.provider == "warcraft-lab"
        and type(api.IsAvailable) == "function" then return api end
end

local function Lookup(root, path)
    if type(path) ~= "string" then return end
    local value = root
    for field in path:gmatch("[^.]+") do
        if type(value) ~= "table" then return end
        value = value[field]
    end
    return value
end

local function Available(api, path)
    local ok, ready = pcall(api.IsAvailable, path)
    return ok and ready == true
end

function API:GetFunction(path)
    local custom = SarychAPI()
    if custom and Available(custom, path) then
        local fn
        if type(custom.Resolve) == "function" then
            local ok, resolved = pcall(custom.Resolve, path)
            if ok then fn = resolved end
        else
            fn = Lookup(custom, path)
        end
        if type(fn) == "function" then return fn, "Sarych API" end
    end
    local fn = Lookup(_G, path)
    if type(fn) == "function" then return fn, "AwesomeWotlk" end
end

function API:IsAvailable(path)
    return self:GetFunction(path) ~= nil
end

function API:Call(path, ...)
    local fn = self:GetFunction(path)
    if not fn then return nil, "API unavailable: " .. tostring(path) end
    return fn(...)
end

function API:GetCVarFunction(method, name)
    local custom = SarychAPI()
    if custom and Available(custom, "CVars." .. name) then
        local vars = custom.CVars
        local fn = type(vars) == "table" and vars[method]
        if type(fn) == "function" then return fn, "Sarych API" end
    end
    local fn = _G[CVAR_GLOBALS[method] or ""]
    if type(fn) == "function" then return fn, "AwesomeWotlk" end
end

function API:GetCVar(name)
    local fn = self:GetCVarFunction("Get", name)
    if fn then return fn(name) end
end

function API:SetCVar(name, ...)
    local fn = self:GetCVarFunction("Set", name)
    if not fn then return nil, "CVar API unavailable" end
    return fn(name, ...)
end

function API:GetCVarDefault(name)
    local fn = self:GetCVarFunction("GetDefault", name)
    if fn then return fn(name) end
end

-- Events keep their canonical wire names in both APIs. No second event stream
-- or bridge frame is created by the addon.
function API:GetEvent(name)
    local custom = SarychAPI()
    if custom and Available(custom, "Events." .. name) and type(custom.Events) == "table"
        and type(custom.Events[name]) == "string" then return custom.Events[name] end
    return name
end

function API:GetExtensionProvider()
    local fallback
    for _, path in ipairs(EXTENSION_PATHS) do
        local fn, provider = self:GetFunction(path)
        if fn then
            if provider == "Sarych API" then return provider end
            fallback = provider
        end
    end
    return fallback
end

-- Match the System page's detection, independent of a module's saved opt-in.
function API:HasExtensions()
    if self:GetExtensionProvider() then return true end
    local plates = SarychUI.NameplateProvider
    if plates and type(plates.IsAvailable) == "function" then
        local ok, available = pcall(plates.IsAvailable, plates)
        return ok and available == true
    end
    return false
end

-- Presence of GetCVar itself does not establish an optional CVar capability.
-- A recognized Sarych profile is authoritative, including disabled features.
function API:IsCVarAvailable(name)
    if type(name) ~= "string" or name == "" then return false end
    local custom = SarychAPI()
    local get, set
    if custom then
        if not Available(custom, "CVars." .. name) then return false end
        local vars = custom.CVars
        if type(vars) ~= "table" then return false end
        get, set = vars.Get, vars.Set
    else
        if not self:HasExtensions() then return false end
        get, set = _G.GetCVar, _G.SetCVar
    end
    if type(get) ~= "function" or type(set) ~= "function" then return false end
    local ok, value = pcall(get, name)
    return ok and value ~= nil
end

local function FiniteNumber(value, fallback)
    local number = tonumber(value)
    if number and number == number and number ~= math.huge and number ~= -math.huge then return number end
    return fallback
end

function API:ReadCVarNumber(name, fallback)
    if not self:IsCVarAvailable(name) then return fallback end
    local ok, value = pcall(self.GetCVar, self, name)
    return ok and FiniteNumber(value, fallback) or fallback
end

function API:ReadCVarDefaultNumber(name, fallback)
    if not self:IsCVarAvailable(name) then return fallback end
    local ok, value = pcall(self.GetCVarDefault, self, name)
    return ok and FiniteNumber(value, fallback) or fallback
end

function API:WriteCVar(name, value)
    if not self:IsCVarAvailable(name) then return false end
    local ok = pcall(self.SetCVar, self, name, value)
    return ok
end

-- Shared by optional nameplate and portrait controls. No periodic polling and
-- no profile mirror; reopening a page reads the current client value.
local watchedCVars, cvarWatcher, cvarHooked = {}, nil, false
local function NotifyCVar(name)
    if not watchedCVars[tostring(name):lower()] then return end
    if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange() end
end
function API:WatchCVars(names)
    for _, name in ipairs(names) do watchedCVars[tostring(name):lower()] = true end
    if not cvarWatcher and type(CreateFrame) == "function" then
        cvarWatcher = CreateFrame("Frame")
        cvarWatcher:RegisterEvent("CVAR_UPDATE")
        cvarWatcher:SetScript("OnEvent", function(_, _, name) NotifyCVar(name) end)
    end
    if not cvarHooked and type(hooksecurefunc) == "function" and type(SetCVar) == "function" then
        hooksecurefunc("SetCVar", NotifyCVar)
        cvarHooked = true
    end
end

-- Versioned Sarych-only settings share one adapter and the existing watcher.
-- Optional contracts never fall back to Awesome or global CVars.
local function ScopedCVarAPI(contract, defaultDomain, needsPermit)
    local scope = {}
    local function Backend()
        local root = SarychAPI()
        if not root or type(root.IsReady) ~= "function" then return end
        local ok, ready = pcall(root.IsReady)
        if not ok or ready ~= true then return end
        local value = root[contract]
        if type(value) ~= "table" or value.provider ~= "warcraft-lab" or value.revision ~= 1 then return end
        for _, method in ipairs({"IsReady", "Supports", "Read", "Apply", "Factory"}) do
            if type(value[method]) ~= "function" then return end
        end
        if needsPermit and type(value.SetAllowed) ~= "function" then return end
        return value
    end
    function scope:HasExtensions(domain)
        local value = Backend()
        if not value then return false end
        local ok, ready = pcall(value.IsReady, domain or defaultDomain)
        return ok and ready == true
    end
    function scope:IsCVarAvailable(name)
        local value = Backend()
        if not value then return false end
        local ok, supported = pcall(value.Supports, name)
        return ok and supported == true
    end
    local function Call(method, name, ...)
        local value = Backend()
        if not value then return false end
        local ok, supported = pcall(value.Supports, name)
        if not ok or supported ~= true then return false end
        return pcall(value[method], name, ...)
    end
    function scope:ReadCVarString(name, fallback)
        local ok, value = Call("Read", name)
        return ok and type(value) == "string" and value or fallback
    end
    function scope:ReadCVarNumber(name, fallback)
        local ok, value = Call("Read", name)
        return ok and FiniteNumber(value, fallback) or fallback
    end
    function scope:ReadCVarDefaultNumber(name, fallback)
        local ok, value = Call("Factory", name)
        return ok and FiniteNumber(value, fallback) or fallback
    end
    function scope:WriteCVar(name, value)
        local ok, result = Call("Apply", name, value)
        return ok and result ~= false
    end
    function scope:WatchCVars(names) API:WatchCVars(names) end
    function scope:SetAllowed(allowed)
        local value = Backend()
        if not value or type(value.SetAllowed) ~= "function" then return false end
        local ok, result = pcall(value.SetAllowed, allowed == true)
        return ok and result ~= false
    end
    return scope
end
API.Visuals = ScopedCVarAPI("Visuals", "plates")
API.CombatText = ScopedCVarAPI("CombatText", nil, true)
API.UnitOutlines = ScopedCVarAPI("UnitOutlines", nil, true)

-- Shared UI mode state for System and native-feature footers.
do
local SUI = SarychUI
local Mode = {}
SUI.ClientMode = Mode
-- Same 16px atlas cells as GlueXML AddonList_SetSecurityIcon. Here they
-- describe mode availability, not the security classification of this addon.
function Mode:GetState()
    local provider = SUI.NameplateProvider
    if not provider or not provider:IsAvailable() then return 3 end
    local profile = SUI.db and SUI.db.profile
    local settings = profile and profile.modules and profile.modules.plates_auras
    return settings and settings.useAwesomeWotlk == true and 1 or 2
end
function Mode:GetStatusText()
    local state = self:GetState()
    local icon = string.format("|TInterface\\GLUES\\CharacterSelect\\Glues-AddOn-Icons:16:16:0:0:64:16:%d:%d:0:16|t ",
        (state - 1) * 16, state * 16)
    local color = state == 1 and "|cff00ff00" or state == 2 and "|cffffcc00" or "|cffaaaaaa"
    return icon .. color .. SUI:T(state == 1 and "ui.system.extended.active" or "ui.system.extended.standard") .. "|r"
end
end
