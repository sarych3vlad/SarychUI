-- Retail uncharged rogue point transitions, adapted to target-bound 3.3.5 points.
-- Source timings and supplied C60 atlas mapping: notes/personal-resource-combo.md.
local module = SarychUI.modules.player_resources
local Icons = SarychUI.ResourceIcons
local POINT_SIZE = 20
local Combo = SarychUI.ComboPointRow
local bar

function module:ComboPointsSupported()
    return Combo.Supported(self.PLAYER_CLASS)
end

function module:ComboPointsMaxScale()
    -- Every atlas region (including the 86px flipbook) is drawn at half size.
    -- Convert UI units to screen pixels before enforcing the native 1:1 limit.
    local parent = _G.SarychUIPlayerPlate or UIParent
    return Icons.MaxScale(parent,2)
end

local function Enabled()
    return module:ClassResourcesEnabled() and module:Flag("plate", "showComboPoints", false)
        and module:ComboPointsSupported()
end

local function Eligible()
    return Enabled() and Combo.Eligible(module.PLAYER_CLASS)
end

local function Finish() if bar then Combo.Finish(bar) end end
local function Update(animate) if bar then Combo.Update(bar,Combo.Count(),animate) end end
local function Ensure()
    if bar or not _G.SarychUIPlayerPlate then return end
    bar=Combo.Create(SarychUIPlayerPlate,"SarychUIPlayerComboPoints")
    module._comboBar=bar
    bar:SetScript("OnShow",function() Update(false);Finish() end)
end

local function Layout()
    Icons.Layout(bar,module:Sub("plate") or {},"combo",POINT_SIZE,.75,"BOTTOM",0,15)
end

local function OnEvent(_, event, unit)
    if not Enabled() then module:DisableComboPoints(); return end
    if event:match("^UNIT_") and unit ~= "player" then return end
    if event == "UNIT_COMBO_POINTS" then
        if unit == "player" then Update(true) end
    elseif event == "PLAYER_TARGET_CHANGED" then
        Update(true)
    else
        module:RefreshComboPoints()
    end
end

function module:DisableComboPoints()
    if not bar then return end
    Finish()
    bar:UnregisterAllEvents()
    bar:SetScript("OnEvent", nil)
    bar:Hide()
    Combo.Reset(bar)
end

function module:RefreshComboPoints()
    if not Enabled() then self:DisableComboPoints(); return end
    Ensure()
    if not bar then return end
    Layout()
    if not bar:GetScript("OnEvent") then
        for _, event in ipairs({"UNIT_COMBO_POINTS", "PLAYER_TARGET_CHANGED", "PLAYER_ENTERING_WORLD",
            "UPDATE_SHAPESHIFT_FORM", "UNIT_DISPLAYPOWER", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST",
            "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED"}) do bar:RegisterEvent(event) end
        bar:SetScript("OnEvent", OnEvent)
    end
    if Eligible() then bar:Show(); Update(false) else bar:Hide() end
end
