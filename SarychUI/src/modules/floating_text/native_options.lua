-- Mirror FrameXML's combat-text controls, keeping its CVars and side effects authoritative.
local SUI = SarychUI
local module = SUI.modules.floating_text
local prefix = "ui.floating_text.native."
local panelName = "InterfaceOptionsCombatTextPanel"
-- cvar, native control, label, order, parent cvar, full row
local definitions = {
    {"CombatDamage", "TargetDamage", "target_damage", 1},
    {"fctSpellMechanics", "TargetEffects", "target_effects", 2},
    {"CombatLogPeriodicSpells", "PeriodicDamage", "periodic_damage", 3, "CombatDamage"},
    {"fctSpellMechanicsOther", "OtherTargetEffects", "other_effects", 4, "fctSpellMechanics"},
    {"PetMeleeDamage", "PetDamage", "pet_damage", 5, "CombatDamage", true},
    {"CombatHealing", "Healing", "healing", 6, nil, true},
    {"enableCombatText", "EnableFCT", "enabled", 7, nil, true},
    {"fctDodgeParryMiss", "DodgeParryMiss", "misses", 8, "enableCombatText"},
    {"fctLowManaHealth", "LowManaHealth", "low_resources", 9, "enableCombatText"},
    {"fctDamageReduction", "DamageReduction", "reduction", 10, "enableCombatText"},
    {"fctEnergyGains", "EnergyGains", "energy", 11, "enableCombatText"},
    {"fctRepChanges", "RepChanges", "reputation", 12, "enableCombatText"},
    {"fctPeriodicEnergyGains", "PeriodicEnergyGains", "periodic_energy", 13, "enableCombatText"},
    {"fctReactives", "ReactiveAbilities", "reactives", 14, "enableCombatText"},
    {"fctHonorGains", "HonorGains", "honor", 15, "enableCombatText"},
    {"fctFriendlyHealers", "FriendlyHealerNames", "healers", 16, "enableCombatText"},
    {"fctAuras", "Auras", "auras", 17, "enableCombatText"},
    {"fctCombatState", "CombatState", "combat_state", 18, "enableCombatText"},
    {"fctComboPoints", "ComboPoints", "combo", 20, "enableCombatText"},
}
local function IsOn(name) return type(GetCVar) == "function" and GetCVar(name) == "1" end
local function ComboClass()
    local _, class = UnitClass("player")
    return class == "ROGUE" or class == "DRUID"
end
local function Toggle(data)
    local cvar, suffix, key, order, parent, fullRow = unpack(data, 1, 6)
    local function Disabled()
        local control = _G[panelName .. suffix]
        return not control or type(control.SetValue) ~= "function"
            or (parent and not IsOn(parent)) or (cvar == "fctComboPoints" and not ComboClass())
    end
    return {
        type="toggle", name=prefix .. key, order=order,
        suiFullRow=fullRow, width=fullRow and "full" or nil,
        suiIndent=parent and 16 or nil, suiNativeCheckbox=panelName .. suffix,
        disabled=Disabled,
        get=function() return (cvar ~= "fctComboPoints" or ComboClass()) and IsOn(cvar) end,
        set=function(_, enabled)
            if Disabled() then return end
            local control = _G[panelName .. suffix]
            local value = enabled and "1" or "0"
            -- Use FrameXML's setter and callback, never imitate a hardware OnClick.
            control:SetValue(value)
            if control.setFunc then control.setFunc(value) end
        end,
    }
end
-- These controls belong to the incoming lines. The native text-style
-- CVars handle outgoing numbers and must stay independent.
local function DB() return SUI:GetModuleProfile("floating_text") end
local function GroupingDisabled()
    local db = DB()
    return not db or not db.enabled or db.enableHealCombatTextAdjust ~= 1
end
local function GroupingHidden()
    local db = DB()
    return not db or db.incomingGrouping ~= true
end
local function RefreshGrouping(layout)
    if SUI.CombatTextPreview then SUI.CombatTextPreview:RefreshAll() end
    if layout and SUI.OptionsCore then SUI.OptionsCore:ScheduleSmartRefresh(true) end
end

function module:GetNativeCombatTextOptions()
    local args, watched = {}, {"PetSpellDamage", "combatTextFloatMode"}
    for _, data in ipairs(definitions) do
        args[data[1]] = Toggle(data)
        watched[#watched + 1] = data[1]
        local option = FCTPanelOptions and FCTPanelOptions[data[1]]
        if option and option.text then watched[#watched + 1] = option.text end
    end
    if SUI.NativeAPI then SUI.NativeAPI:WatchCVars(watched) end
    args.mode = {
        type="select", name=prefix .. "mode", order=19,
        values={__order={"1", "2", "3"}, ["1"]=prefix .. "up", ["2"]=prefix .. "down", ["3"]=prefix .. "arc"},
        disabled=function()
            local control = _G[panelName .. "FCTDropDown"]
            return not IsOn("enableCombatText") or not control or type(control.SetValue) ~= "function"
        end,
        get=function() return GetCVar("combatTextFloatMode") or "1" end,
        set=function(_, value)
            local control = _G[panelName .. "FCTDropDown"]
            if not IsOn("enableCombatText") or not control or type(control.SetValue) ~= "function"
                or (value ~= "1" and value ~= "2" and value ~= "3") then return end
            control:SetValue(value)
        end,
    }
    return {
        type="group", name=prefix .. "general", order=0,
        args={
            native={type="group", name=prefix .. "title", inline=true, suiTwoCol=true, order=1,
                suiTitleAccent=true, suiHeaderNote="ui.unit_frames.blizzard_settings_note",
                suiHeaderNoteClick=function() SUI.WindowChrome:OpenBlizzardOptions(_G[panelName]) end,
                args=args},
            groupingHeading={
                type="header", name="ui.floating_text.style.grouping", order=2, suiTitleAccent=true,
                suiHeaderAction={
                    type="toggle", name="ui.enable_a54eaf37", disabled=GroupingDisabled,
                    get=function() return not GroupingHidden() end,
                    set=function(_, enabled)
                        if GroupingDisabled() then return end
                        DB().incomingGrouping = enabled == true
                        RefreshGrouping(true)
                    end,
                },
            },
            grouping={
                type="group", name="", inline=true, order=3, hidden=GroupingHidden,
                args={separator={
                    type="select", name="", width="full", order=1, disabled=GroupingDisabled,
                    values={__order={0,1}, [0]="ui.floating_text.style.comma", [1]="ui.floating_text.style.dot"},
                    get=function() local db = DB(); return db and db.incomingSeparator == 1 and 1 or 0 end,
                    set=function(_, value)
                        if GroupingDisabled() or GroupingHidden() or (value ~= 0 and value ~= 1) then return end
                        DB().incomingSeparator = value
                        RefreshGrouping(false)
                    end,
                }},
            },
        },
    }
end
