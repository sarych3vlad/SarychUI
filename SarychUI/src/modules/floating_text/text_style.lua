-- Optional native combat-number presentation. CVars belong to Sarych only;
-- the existing incoming-text and dispel renderers keep their own settings.
local SUI = SarychUI
local module = SUI and SUI.modules and SUI.modules.floating_text
if not module then return end

local prefix = "ui.floating_text.style."
local ACTIVE = "sarychImpactActive"
local DRAGON = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
local function Heading() return DRAGON .. SUI:T(prefix .. "title") end
local function API() return SUI.NativeAPI and SUI.NativeAPI.CombatText end
local function ModuleEnabled()
    local profile = SUI.db and SUI.db.profile
    local settings = profile and profile.modules and profile.modules.floating_text
    return settings and settings.enabled ~= false or false
end
local function ModeAvailable()
    local api, compat = API(), SUI.Compatibility
    return ModuleEnabled() and api and api:HasExtensions() and compat
        and compat.IsAwesomeWotlkEnabled and compat:IsAwesomeWotlkEnabled() or false
end
local function Available(name)
    local api = API()
    return api and api:HasExtensions() and api:IsCVarAvailable(name) or false
end
local function Enabled()
    return ModeAvailable() and Available(ACTIVE) and API():ReadCVarNumber(ACTIVE, 0) ~= 0 or false
end
local function Sync()
    if SUI.SyncOpenOptionsValues then SUI:SyncOpenOptionsValues() end
end

-- A session-only permit preserves the chosen native preference while the
-- addon module/extended mode is disabled. Reuse the existing readiness signal.
function module:ApplyNativeTextStyle()
    local api = API()
    if api then return api:SetAllowed(ModeAvailable()) end
end
function module:DisableNativeTextStyle()
    local api = API()
    if api then return api:SetAllowed(false) end
end
if SUI.NameplateProvider and SUI.NameplateProvider.Subscribe then
    SUI.NameplateProvider:Subscribe("floating_text.native_style", function()
        module:ApplyNativeTextStyle()
    end)
end

local styleValues = {__order = {0, 1, 2},
    [0] = prefix .. "classic", [1] = prefix .. "midnight", [2] = prefix .. "legion"}
local outlineValues = {__order = {0, 1, 4},
    [0] = prefix .. "classic", [1] = prefix .. "midnight", [4] = prefix .. "legion"}
local planeValues = {__order = {0, 1}, [0] = prefix .. "under", [1] = prefix .. "above"}
local definitions = {
    {name = "sarychImpactDesign", label = "design", values = styleValues, fallback = 0, refresh = true},
    {name = "sarychImpactPlane", label = "plane", values = planeValues, fallback = 0},
    {name = "sarychImpactStroke", label = "stroke", values = outlineValues, fallback = 0},
    {name = "sarychImpactScale", label = "size", min = 50, max = 200, step = 1, scale = 100, fallback = 1},
    {name = "sarychImpactTempo", label = "speed", min = 50, max = 200, step = 1, scale = 100, fallback = 1},
    {name = "sarychImpactFan", label = "spread", min = 0, max = 200, step = 1, scale = 100, fallback = 1, motionOnly = true},
    {name = "sarychImpactFall", label = "gravity", min = 0, max = 200, step = 1, scale = 100, fallback = 1, motionOnly = true},
    {name = "sarychImpactBurst", label = "crit", min = 0, max = 200, step = 1, scale = 100, fallback = 1, motionOnly = true},
    {name = "sarychImpactPrism", label = "prism", toggle = true, color = true, fallback = 0},
    {name = "sarychImpactHueRate", label = "rainbow", min = 0.05, max = 3, step = 0.01, color = true,
        requires = "sarychImpactPrism", fallback = 0.35},
    {name = "sarychImpactGrouping", label = "grouping", toggle = true, grouping = true, fallback = 0},
    {name = "sarychImpactSeparator", label = "grouping", grouping = true, fallback = 0,
        requires = "sarychImpactGrouping", values = {__order = {0, 1}, [0] = prefix .. "comma", [1] = prefix .. "dot"}},
}

local function Control(definition, order)
    local name, scale = definition.name, definition.scale or 1
    local function CanEdit()
        if not Enabled() or not Available(name) then return false end
        if definition.requires and not (Available(definition.requires)
            and API():ReadCVarNumber(definition.requires, 0) ~= 0) then return false end
        if definition.motionOnly then
            if not Available("sarychImpactDesign") then return false end
            local style = API():ReadCVarNumber("sarychImpactDesign", 0)
            return style == 1 or style == 2
        end
        return true
    end
    return {
        type = definition.toggle and "toggle" or definition.values and "select" or "range", name = prefix .. definition.label,
        order = order, width = "full", values = definition.values,
        min = definition.min, max = definition.max, step = definition.step,
        suiFadeDisabledRow = true,
        disabled = function() return not CanEdit() end,
        get = function()
            local value = Available(name) and API():ReadCVarNumber(name, definition.fallback) or definition.fallback
            if definition.toggle then return value ~= 0 end
            return value * scale
        end,
        set = function(_, value)
            if not CanEdit() then return end
            if definition.toggle then
                API():WriteCVar(name, value and 1 or 0)
                Sync()
                return
            end
            value = tonumber(value)
            if not value or value ~= value or value == math.huge or value == -math.huge then return end
            if definition.values then
                if not definition.values[value] then return end
            else
                value = math.max(definition.min, math.min(definition.max, value))
            end
            API():WriteCVar(name, value / scale)
            if definition.refresh then Sync() end
        end,
    }
end

function module:GetNativeTextStyleOptions()
    local function DeepExpanded() return module._textStyleDeepExpanded == true end
    local function DeepHidden() return not DeepExpanded() end
    local function RefreshLayout()
        local core = SUI.OptionsCore
        if core and core.ScheduleSmartRefresh then core:ScheduleSmartRefresh(true) end
    end
    local groupingToggle = Control(definitions[#definitions - 1], 1)
    groupingToggle.name = "ui.enable_a54eaf37"
    local applyGrouping = groupingToggle.set
    groupingToggle.set = function(info, value) applyGrouping(info, value); RefreshLayout() end
    local function GroupingHidden()
        return not (Available("sarychImpactGrouping") and API():ReadCVarNumber("sarychImpactGrouping", 0) ~= 0)
    end
    local page = {
        type = "group", name = Heading, order = 6,
        suiDetailTitleHighlight = true, suiClientModeNote = true,
        suiMuted = function() return not ModeAvailable() end,
        suiTitleAccent = true, suiLiveBodyDisabled = true,
        suiBodyDisabled = function() return not Enabled() end,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 0,
                disabled = function() return not ModeAvailable() or not Available(ACTIVE) end,
                get = Enabled,
                set = function(_, value)
                    if not ModeAvailable() or not Available(ACTIVE) then return end
                    API():WriteCVar(ACTIVE, value and 1 or 0)
                    module:ApplyNativeTextStyle()
                    Sync()
                end,
            },
            groupingHeading = {type = "header", name = prefix .. "grouping", order = 7,
                suiTitleAccent = true, suiHeaderAction = groupingToggle},
            grouping = {type = "group", name = "", inline = true, order = 8, hidden = GroupingHidden, args = {}},
            deepSettingsHeading = {type = "header", name = prefix .. "deep_settings", order = 9, suiTitleAccent = true,
                suiHeaderAction = {type = "toggle", name = "ui.enable_a54eaf37", get = DeepExpanded,
                    disabled = function() return not Enabled() end,
                    set = function(_, value)
                        if not Enabled() then return end
                        module._textStyleDeepExpanded = value and true or false
                        RefreshLayout()
                    end}},
            feelHeading = {type = "header", name = prefix .. "feel", order = 10, suiTitleAccent = true, hidden = DeepHidden},
            feel = {type = "group", name = "", inline = true, order = 11, args = {}, hidden = DeepHidden},
            colorHeading = {type = "header", name = prefix .. "color", order = 12, suiTitleAccent = true, hidden = DeepHidden},
            color = {type = "group", name = "", inline = true, order = 13, args = {}, hidden = DeepHidden},
        },
    }
    local function HasAvailable()
        for _, definition in ipairs(definitions) do if Available(definition.name) then return true end end
        return false
    end
    page.suiTabBarExtra = {
        type = "execute", name = "ui.common.reset",
        suiButtonStyle = {fitTextWidth = true, paddingX = 8, compact = true},
        disabled = function() return not Enabled() or not HasAvailable() end,
        func = function()
            if not Enabled() or not HasAvailable() or not SUI.ShowReloadPopup then return end
            local api, owner, backend = API(), SUI.NativeAPI, _G.Sarych
            local contract = backend and backend.CombatText
            SUI:ShowReloadPopup(SUI:T(prefix .. "reset_confirm"), nil, function()
                if not Enabled() or API() ~= api or SUI.NativeAPI ~= owner or _G.Sarych ~= backend
                    or not backend or backend.CombatText ~= contract then return end
                for _, definition in ipairs(definitions) do
                    if Available(definition.name) then
                        local value = api:ReadCVarDefaultNumber(definition.name)
                        if value ~= nil then api:WriteCVar(definition.name, value) end
                    end
                end
                Sync()
            end)
        end,
    }
    local names = {ACTIVE}
    for index, definition in ipairs(definitions) do
        local option = Control(definition, index)
        if index <= 3 then
            page.args[definition.name .. "Heading"] = {
                type = "header", name = option.name, order = index * 2 - 1, suiTitleAccent = true,
            }
            option.name = ""
            page.args[definition.name .. "Box"] = {
                type = "group", name = "", inline = true, order = index * 2,
                args = {[definition.name] = option},
            }
        elseif definition.grouping then
            if not definition.toggle then
                option.name = ""
                page.args.grouping.args[definition.name] = option
            end
        elseif definition.color then
            page.args.color.args[definition.name] = option
        else
            page.args.feel.args[definition.name] = option
        end
        names[#names + 1] = definition.name
    end
    if API() then API():WatchCVars(names) end
    return page
end
