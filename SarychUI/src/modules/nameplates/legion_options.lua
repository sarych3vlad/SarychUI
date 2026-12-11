local SUI=SarychUI
local module=SUI:GetModule("health_indicators")
function module:GetLegionOptions()
    local function Refresh()
        module:ApplyNameplateScale()
        if module.RefreshNameplateCombo then module:RefreshNameplateCombo() end
        if SUI.PlatesAurasLayoutPreview then SUI.PlatesAurasLayoutPreview:RefreshAll() end
        if SUI.NameplateDistancePreview then SUI.NameplateDistancePreview:RefreshAll() end
    end
    local function Field(key,label,order,min,max,step)
        return {type=min and "range" or "toggle",name=label,order=order,width="full",
            min=min,max=max,step=step,
            get=function()
                return module:GetLegionConfig()[key]
            end,
            set=function(_,value)
                local cfg=module:GetLegionConfig()
                cfg[key]=value
                Refresh()
            end}
    end
    local alignment=Field("nameAlignment","ui.nameplates.legion_name_alignment",1)
    alignment.type="select"
    alignment.values={LEFT="ui.nameplates.legion_name_left",CENTER="ui.nameplates.legion_name_center",
        RIGHT="ui.nameplates.legion_name_right",__order={"LEFT","CENTER","RIGHT"}}
    alignment.set=function(_,value)
        if value~="LEFT" and value~="CENTER" and value~="RIGHT" then return end
        module:GetLegionConfig().nameAlignment=value;Refresh()
    end
    return {type="group",name=SUI:T("Settings"),order=1,suiTitleAccent=true,
        hidden=function() return SUI:GetNameplateMode()~="legion" end,
        suiTabBarExtra={type="execute",name="ui.common.reset",
            suiButtonStyle={fitTextWidth=true,paddingX=8,compact=true},
            disabled=function() return SUI:GetModuleProfile("health_indicators").enabled==false end,
            func=function()
                local db=SUI:GetModuleProfile("health_indicators")
                if db.enabled==false then return end
                db.legion=nil
                Refresh()
                if SUI.SyncOpenOptionsValues then SUI:SyncOpenOptionsValues() end
                local core=SUI._activeOptionsCore or SUI.OptionsCore
                if core and core.OnSettingChanged then core:OnSettingChanged() end
            end},
        args={
            scale=Field("scale","ui.scale_e037e967",1,.5,3,.05),
            width=Field("width","ui.nameplates.legion_width",2,40,240,1),
            healthHeight=Field("healthHeight","ui.nameplates.legion_health_height",3,2,30,.1),
            castHeight=Field("castHeight","ui.nameplates.legion_cast_height",4,4,30,.1),
            classHealth=Field("classHealth","ui.nameplates.legion_class_health",6),
            limitNameWidth=Field("limitNameWidth","ui.nameplates.legion_limit_name",4.5),
            nameDetails={type="group",name="",inline=true,order=4.6,
                hidden=function() return not module:GetLegionConfig().limitNameWidth end,
                args={
                    alignment=alignment,
                    expandTargetName=Field("expandTargetName","ui.nameplates.legion_expand_target_name",2),
                }},
        }}
end
