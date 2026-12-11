-- Native contour rendering belongs to the client. This adapter grants the
-- session permission only while this module and extended mode are enabled.
local SUI = SarychUI
-- Extensions retain the existing modules.unit_outlines profile/lifecycle.
-- Keeping the key preserves preferences from the former Modules entry.
local module = SUI:RegisterExtension("unit_outlines", {})

function module:NativeAPI()
    return SUI.NativeAPI and SUI.NativeAPI.UnitOutlines
end

function module:ModeAvailable()
    -- Provider events can still arrive after SUI is globally disabled.
    -- Saved profile preferences must not grant a fresh native session permit.
    if SUI.enabled == false then return false end
    local api, compat = self:NativeAPI(), SUI.Compatibility
    return api and api:HasExtensions() and compat and compat.IsAwesomeWotlkEnabled
        and compat:IsAwesomeWotlkEnabled() or false
end

function module:ProfileEnabled()
    local profile = SUI.db and SUI.db.profile
    local settings = profile and profile.modules and profile.modules.unit_outlines
    return settings and settings.enabled == true or false
end

function module:Enable()
    local api = self:NativeAPI()
    if api then api:SetAllowed(self:ProfileEnabled() and self:ModeAvailable()) end
end

function module:Disable()
    local api = self:NativeAPI()
    if api then api:SetAllowed(false) end
end

function module:RefreshConfig()
    if self:ProfileEnabled() then self:Enable() else self:Disable() end
end

if SUI.NameplateProvider and SUI.NameplateProvider.Subscribe then
    SUI.NameplateProvider:Subscribe("unit_outlines", function() module:RefreshConfig() end)
end
