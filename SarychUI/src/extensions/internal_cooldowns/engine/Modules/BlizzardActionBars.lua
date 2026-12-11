local addon = LibStub("AceAddon-3.0"):GetAddon("InternalCooldowns");
local mod = addon:NewModule("BlizzardActionBars", "AceEvent-3.0");
local lib = LibStub("LibInternalCooldowns-1.1");

-- Function to check if addon is enabled
local function IsEnabled()
	if InternalCooldownsEnabled == false then return false end
	if SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons and SarychUI.db.profile.addons.InternalCooldowns then
		return SarychUI.db.profile.addons.InternalCooldowns.enabled ~= false;
	end
	return InternalCooldownsEnabled ~= false;
end

local updateFrame = nil;
local updateInterval = 0.1;
local lastUpdate = 0;
local function HasActiveInternalCooldown()
    if not lib.cooldownStartTimes or not lib.cooldownDurations then return true end
    local now = GetTime();
    for item, started in pairs(lib.cooldownStartTimes) do
        local duration = lib.cooldownDurations[item];
        if started and duration and started + duration > now then return true end
    end
    return false;
end

local function RefreshButtonCooldown(button)
	if button.UpdateCooldown then
		button:UpdateCooldown();
	elseif ActionButton_UpdateCooldown then
		ActionButton_UpdateCooldown(button);
	end
end

function mod:OnEnable()
    if not IsEnabled() then
        return
    end
    
    if not updateFrame then
        updateFrame = CreateFrame("Frame");
    end
    lastUpdate = 0;
    updateFrame:SetScript("OnUpdate", function(self, elapsed)
        lastUpdate = lastUpdate + elapsed;
        if lastUpdate >= updateInterval then
            mod:UpdateActionButtonCooldowns();
            lastUpdate = 0;
            if not HasActiveInternalCooldown() then self:Hide(); end
        end
    end);
    
    lib.RegisterCallback(self, "InternalCooldowns_Proc");
    if HasActiveInternalCooldown() then updateFrame:Show(); else updateFrame:Hide(); end
end;

function mod:OnDisable()
    if updateFrame then
        updateFrame:SetScript("OnUpdate", nil);
    end
    
    lib.UnregisterCallback(self, "InternalCooldowns_Proc");
end;

function mod:UpdateActionButtonCooldowns()
    addon:ForEachVisibleActionButton(RefreshButtonCooldown);
end;

function mod:InternalCooldowns_Proc(callback, itemID, spellID, start, duration, procSource)
    self:UpdateActionButtonCooldowns();
    if updateFrame and HasActiveInternalCooldown() then updateFrame:Show(); end
end;
