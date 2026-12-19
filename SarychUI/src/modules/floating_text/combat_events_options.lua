local SUI = SarychUI
local module = SUI.modules.floating_text
local function DB() return SUI.db.profile.modules.floating_text end
local function Refresh()
    module:ApplyCombatEvents()
    if SUI.CombatTextPreview then SUI.CombatTextPreview:RefreshAll() end
    if SUI.OptionsCore then SUI.OptionsCore:ScheduleSmartRefresh(true) end
end

function module:GetCombatEventOptions()
    local function Toggle(key, label, order, default)
        return {
            type = "toggle", name = label, order = order,
            get = function() local value = DB()[key]; if value == nil then return default end; return value == true end,
            set = function(_, value) DB()[key] = value == true; Refresh() end,
        }
    end
    local purg = module:GetPurgeatoryOptions()
    purg.order = 4
    purg.hidden = function() return DB().combatEventsStyle ~= "purgeatory" end
    local function ClassicHidden() return DB().combatEventsStyle == "purgeatory" end
    local result = {
        childGroups="tab", suiWrapTabs=true,
        type = "group", name = "ui.floating_text.combat_events", order = 5,
        suiBodyDisabled = function() return not DB().combatEventsEnabled end,
        args = {
            enabled = Toggle("combatEventsEnabled", "ui.enable_a54eaf37", 0, false),
            appearance = {
                type="group", name="ui.castbar.management", inline=true, order=0.5,
                args={style={type="select", name="", order=1, width="full",
                    values=function()return {__order={"classic","purgeatory"},
                        classic="|cffffd700"..SUI:T("ui.action_bars.blizzard_interface").."|r",
                        purgeatory="Purgeatory"}end,
                    get=function()return DB().combatEventsStyle or "classic" end,
                    set=function(_,value)DB().combatEventsStyle=value;Refresh()end}},
            },

            preview = { hidden = ClassicHidden, type = "description", name = "", order = 1,
                suiPreview = "CombatTextPreview", suiPreviewVariant = "events" },
            settings = {
                type = "group", name = "", inline = true, suiTwoCol = true, order = 2, hidden = ClassicHidden,
                args = {
                    offensive = Toggle("combatEventsOffensive", "ui.floating_text.offensive", 1, true),
                    defensive = Toggle("combatEventsDefensive", "ui.floating_text.defensive", 2, true),
                    interrupts = Toggle("combatEventsInterrupts", "ui.floating_text.interrupts", 4, false),
                    incoming = Toggle("combatEventsIncoming", "ui.floating_text.on_player", 3, true),
                },
            },
        },
    }
    local function PurgeatoryHidden() return not ClassicHidden() end
    local general = purg.args.general.args
    result.args.purgeatory_general = {
        type="group", name=purg.args.general.name, order=10, hidden=PurgeatoryHidden,
        args={general=general.general},
    }
    result.args.purgeatory_messages = {
        type="group", name=general.dispel.name.." / "..general.interrupt.name,
        order=11, hidden=PurgeatoryHidden,
        args={dispel=general.dispel,interrupt=general.interrupt},
    }
    local zones = purg.args.zones
    zones.order, zones.hidden = 12, PurgeatoryHidden
    zones.childGroups, zones.suiTwoPane = "tree", true
    zones.suiTitleAccent, zones.suiShowEnabledState = true, true
    zones.suiListWidth, zones.suiListSort = 150, "order"
    result.args.purgeatory_zones = zones
    for order, entry in ipairs({
        {"offensive", "combatEventsOffensive", "ui.floating_text.offensive", "dispel"},
        {"defensive", "combatEventsDefensive", "ui.floating_text.defensive", "defensive"},
        {"incoming", "combatEventsIncoming", "ui.floating_text.on_player", "minus"},
        {"interrupts", "combatEventsInterrupts", "ui.floating_text.interrupts", "interrupts"},
        {"purgeatory", "combatEventsEnabled", "Purgeatory", "purgeatory"},
    }) do
        local key, flag, label, lane = unpack(entry)
        local prefix = "eventPosition_"..key
        local function Enabled() return DB()[prefix.."Enabled"] == true end
        local function Position() return module:CombatEventPosition(DB(), lane) end
        local controls = {}
        controls.enabled = {
            type="toggle", name="ui.enable_a54eaf37", order=0, get=Enabled,
            set=function(_,value)
                local x,y=Position()
                if DB()[prefix.."X"]==nil then DB()[prefix.."X"]=x end
                if DB()[prefix.."Y"]==nil then DB()[prefix.."Y"]=y end
                DB()[prefix.."Enabled"]=value
                module:CloseCombatEventDrag()
                module:RefreshCombatEventPositions()
            end,
        }
        for index, axis in ipairs({"X","Y"}) do
            controls[axis]={type="range",name=axis=="X" and "ui.x_offset_0b923c73" or "ui.y_offset_f7f3fdd7",order=index,min=-1000,max=1000,step=1,
                hidden=function()return not Enabled()end,
                get=function()local x,y=Position();return axis=="X" and x or y end,
                set=function(_,value)
                    DB()[prefix..axis]=value
                    if SUI.PositionDragPanel then
                        local x,y=Position()
                        SUI.PositionDragPanel:SyncDraftIfOpen(prefix,x,y)
                    end
                    module:RefreshCombatEventPositions()
                end}
        end
        controls.move={type="execute",name="ui.options_0510004a87",order=3,width="full",suiFullRow=true,
            hidden=function()return not Enabled()end,disabled=InCombatLockdown,
            func=function()module:OpenCombatEventDrag(key,lane,label)end}
        if key=="purgeatory" then
            controls.move.suiResetDefaults=function()
                DB()[prefix.."X"],DB()[prefix.."Y"]=0,60
                if SUI.PositionDragPanel then SUI.PositionDragPanel:SyncDraftIfOpen(prefix,0,60) end
                module:RefreshCombatEventPositions()
                if SUI.SyncOpenOptionsValues then SUI:SyncOpenOptionsValues() end
            end
            result.args.purgeatory_general.args.position={type="group",
                name="ui.change_frame_layout_15df02f4",inline=true,order=3,args=controls}
        else
            local args = {
                position = {
                    type="group", name="ui.change_frame_layout_15df02f4", order=1, inline=true,
                    suiHeaderToggleKey="enabled", suiTwoCol=true, args=controls,
                },
            }
            local scaleKey = module.combatEventScaleKeys[lane]
            if scaleKey then
                args.textSize = self:TextScaleOptions(scaleKey, nil, nil, self.RefreshCombatEventPositions)
            end
            result.args[key] = {
                type="group", name=label, order=10+order,
                hidden=function()return ClassicHidden() or not (DB()[flag]==true or (DB()[flag]==nil and key~="interrupts"))end,
                args=args,
            }
        end
    end
    return result
end
