local _, private = ...
-- Built-in window alerts yield to separately loaded FlashWindow or Flash addons.
if FlashWindowEnabled == nil then FlashWindowEnabled = true end

local function ExternalFlashLoaded()
    return IsAddOnLoaded and (IsAddOnLoaded("FlashWindow") or IsAddOnLoaded("Flash"))
end

local function IsEnabled()
	if FlashWindowEnabled == false then return false end
    if ExternalFlashLoaded() then return false end
    local addons = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons
    if addons and addons.FlashWindow then return addons.FlashWindow.enabled ~= false end
    return FlashWindowEnabled ~= false
end

local frame = CreateFrame("Frame")
SarychUI_FlashWindowRuntime = frame
local alertEvents = { "PLAYER_REGEN_DISABLED", "CHAT_MSG_WHISPER", "LFG_PROPOSAL_SHOW", "READY_CHECK" }

-- Only the bundled DLL can pair this flash with its own background cue.
function frame:HasCS2()
    local api = SarychUI.NativeAPI
    if not api or not api.GetFunction then return false end
    local fn, provider = api:GetFunction("FlashWindowCS2")
    return provider == "Sarych API" and type(fn) == "function"
end

function frame:Flash()
    if not IsEnabled() then return end
    local api = SarychUI.NativeAPI
    if not api:IsAvailable("FlashWindow") then return end
    local profile = SarychUI.db and SarychUI.db.profile
    local cc = profile and profile.modules and profile.modules.cc
    if cc and cc.enabled ~= false and (cc.inviteSoundCS2 == 1 or cc.inviteSoundCS2 == true)
        and self:HasCS2() then
        api:Call("FlashWindowCS2")
    else
        api:Call("FlashWindow")
    end
end

local function CanTest()
    local profile = SarychUI.db and SarychUI.db.profile
    local cc = profile and profile.modules and profile.modules.cc
    return cc and cc.enabled ~= false and IsEnabled() and frame:HasCS2()
end

function frame:ToggleTest()
    if self.test then
        self.test:Cancel()
        self.test = nil
    elseif CanTest() then
        self.test = private.Compat.Timer.NewTimer(3, function()
            self.test = nil
            if CanTest() then self:Flash() end
            if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
        end)
    end
end

function frame:RefreshRuntime()
    local active = IsEnabled() and SarychUI.NativeAPI:IsAvailable("FlashWindow")
    if self.test and (not active or not CanTest()) then self:ToggleTest() end
    for _, eventName in ipairs(alertEvents) do
        if active then self:RegisterEvent(eventName) else self:UnregisterEvent(eventName) end
    end
end

frame:SetScript("OnEvent", function(self, eventName, addonName)
    if eventName == "PLAYER_LOGIN" then
        if not self.popupHooked then
            self.popupHooked = true
            hooksecurefunc("StaticPopup_Show", function(name)
                if name == "CONFIRM_BATTLEFIELD_ENTRY" or name == "CONFIRM_ARENA_ENTRY" or name == "PARTY_INVITE" then
                    frame:Flash()
                end
            end)
        end
        self:RefreshRuntime()
        self:UnregisterEvent("PLAYER_LOGIN")
    elseif eventName == "ADDON_LOADED" then
        if addonName == "FlashWindow" or addonName == "Flash" then
            self:RefreshRuntime()
            self:UnregisterEvent("ADDON_LOADED")
        end
    else
        self:Flash()
    end
end)

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ADDON_LOADED")
