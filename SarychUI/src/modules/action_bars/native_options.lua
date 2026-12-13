-- Native account/character settings, shared by every action-bar style.
-- The renderer borrows Blizzard's actual checkbuttons: only their original
-- hardware-click handlers may update secure FrameXML globals and bar state.
local module = SarychUI.modules.mainmenubar
local watcher
local hooked, clicked = {}, {}
local bars = {"BottomLeft", "BottomRight", "Right", "RightTwo"}
local cvars = {
    lockActionBars = {control="LockActionBars", event="LOCK_ACTIONBAR_TEXT"},
    alwaysShowActionBars = {control="AlwaysShowActionBars", event="ALWAYS_SHOW_MULTIBARS_TEXT"},
    secureAbilityToggle = {control="SecureAbilityToggle", event="SECURE_ABILITY_TOGGLE"},
}
local cvarEvents = {}
for name, data in pairs(cvars) do
    cvarEvents[name:lower()] = true
    cvarEvents[data.event:lower()] = true
end

local function BarEnabled(index)
    local free, visibility = module.FreeStyle, SarychUI.NativeActionBarVisibility
    -- A drag-editor save can precede the next native layout. Free holders
    -- can apply the saved flags immediately without writing FrameXML globals.
    if free and free.active and visibility and visibility:NeedsReload() then
        return (select(index, visibility:Get()))
    end
    local value = _G["SHOW_MULTI_ACTIONBAR_" .. index]
    return value == true or value == 1 or value == "1"
end

local function Locked()
    return InCombatLockdown and InCombatLockdown()
end

local function Notify()
    if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange() end
end

local function QueueNotify()
    -- Finish the native click before rebuilding/releasing its borrowed control.
    watcher:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        -- SetCVar without its optional event also reaches this deferred observer.
        local bars = SarychUI.ActionBars
        if bars and bars.UpdateMainActionGrid then bars:UpdateMainActionGrid() end
        local free = module.FreeStyle
        if free and free.active and next(clicked) and not Locked() then
            -- A physical click can restore a flag already live in FrameXML.
            -- Only that flag supersedes a pending drag-editor save.
            local visibility = SarychUI.NativeActionBarVisibility
            local current, flags = {visibility:GetCurrent()}, {visibility:Get()}
            local changed = false
            for index in pairs(clicked) do
                clicked[index] = nil
                if current[index] ~= flags[index] then
                    flags[index], changed = current[index], true
                end
            end
            if changed then visibility:Save(unpack(flags, 1, 4)) end
        end
        if free and free.active and free:SyncNativePanels() then
            free.runtime:RequestLayout()
            if SarychUI.OptionsCore then SarychUI.OptionsCore:ScheduleSmartRefresh(true) end
        end
        Notify()
    end)
end

local function EnsureWatcher()
    if not watcher then
        watcher = CreateFrame("Frame")
        watcher:RegisterEvent("CVAR_UPDATE")
        watcher:RegisterEvent("PLAYER_REGEN_DISABLED")
        watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
        watcher:SetScript("OnEvent", function(_, event, name)
            if event ~= "CVAR_UPDATE" or cvarEvents[tostring(name):lower()] then QueueNotify() end
        end)
    end
    if not hooked.toggles and SetActionBarToggles and hooksecurefunc then
        hooksecurefunc("SetActionBarToggles", QueueNotify)
        hooked.toggles = true
    end
    if not hooked.cvar and SetCVar and hooksecurefunc then
        hooksecurefunc("SetCVar", function(name)
            if cvarEvents[tostring(name):lower()] then QueueNotify() end
        end)
        hooked.cvar = true
    end
end

function module:WatchNativeActionBars()
    EnsureWatcher()
    for index, suffix in ipairs(bars) do
        local button = _G["InterfaceOptionsActionBarsPanel" .. suffix]
        if button and button.HookScript and not hooked[index] then
            hooked[index] = true
            button:HookScript("OnClick", function()
                local free, visibility = module.FreeStyle, SarychUI.NativeActionBarVisibility
                if free and free.active and visibility and visibility:NeedsReload() then
                    clicked[index] = true
                    QueueNotify()
                end
            end)
        end
    end
end

local function OfferReload()
    if SarychUI.ShowReloadPopup then SarychUI:ShowReloadPopup("ui.system.reload_note") end
    Notify()
end

function module:IsNativeActionBarEnabled(index)
    return BarEnabled(index)
end

-- Programmatic callers have no hardware-click security context. Save only;
-- never call native OnClick/Update functions to imitate a physical click.
function module:SetNativeActionBarEnabled(index, value)
    if Locked() or type(index) ~= "number" or index < 1 or index > 4 or index % 1 ~= 0
        or (index == 4 and not BarEnabled(3)) then return false end
    local visibility = SarychUI.NativeActionBarVisibility
    local flags = {visibility:Get()}
    flags[index] = value and true or false
    if not visibility:Save(unpack(flags, 1, 4)) then return false end
    if module.FreeStyle and module.FreeStyle.active then
        QueueNotify()
    elseif visibility:NeedsReload() then OfferReload() end
    return true
end

local function BarOption(index, key, order)
    return {
        type="toggle", name=key, order=order,
        suiNativeCheckbox="InterfaceOptionsActionBarsPanel" .. bars[index],
        suiIndent=index == 4 and 16 or nil,
        disabled=function() return Locked() or (index == 4 and not BarEnabled(3)) end,
        get=function() return BarEnabled(index) end,
        set=function(_, value) module:SetNativeActionBarEnabled(index, value) end,
    }
end

local function CVarOption(cvar, key, order)
    return {
        type="toggle", name=key, order=order, disabled=Locked,
        suiNativeCheckbox="InterfaceOptionsActionBarsPanel" .. cvars[cvar].control,
        get=function() return GetCVar(cvar) == "1" end,
        set=function(_, value)
            if Locked() then return end
            SetCVar(cvar, value and "1" or "0", cvars[cvar].event)
            if cvar ~= "secureAbilityToggle" then OfferReload() else Notify() end
        end,
    }
end

function module:GetNativeActionBarOptions()
    EnsureWatcher()
    return {
        type="group", name="ui.action_bars.native_settings", order=20,
        inline=true, suiTwoCol=true,
        suiTitleAccent=true,
        suiHeaderNote="ui.unit_frames.blizzard_settings_note",
        suiHeaderNoteClick=function()
            SarychUI.WindowChrome:OpenBlizzardOptions(InterfaceOptionsActionBarsPanel)
        end,
        args={
            bottomLeft=BarOption(1, "ui.action_bars.bottom_left", 1),
            lockBars=CVarOption("lockActionBars", "ui.action_bars.lock", 2),
            bottomRight=BarOption(2, "ui.action_bars.bottom_right", 3),
            alwaysShow=CVarOption("alwaysShowActionBars", "ui.action_bars.always_show", 4),
            right=BarOption(3, "ui.action_bars.right", 5),
            secureToggle=CVarOption("secureAbilityToggle", "ui.action_bars.secure_toggle", 6),
            rightTwo=BarOption(4, "ui.action_bars.right_two", 7),
        },
    }
end
