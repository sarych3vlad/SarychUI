local SUI=SarychUI
local module=SUI.modules.health_indicators
function module:GetNameplateComboOptions()
    local function Off() return SUI:GetModuleProfile("health_indicators").enabled==false end
    local function Disabled() return Off() or not module:GetNameplateComboConfig().enabled end
    local function Refresh()
        module:RefreshNameplateCombo()
        if SUI.SyncOpenOptionsValues then SUI:SyncOpenOptionsValues() end
    end
    local function Field(key,name,order,min,max,step)
        return {type="range",name=name,order=order,min=min,max=max,step=step,disabled=Disabled,
            get=function() return module:GetNameplateComboConfig()[key] end,
            set=function(_,value)
                if Disabled() or type(value)~="number" or value~=value then return end
                module:GetNameplateComboConfig()[key]=math.max(min,math.min(max,value));Refresh()
            end}
    end
    return {type="group",name="ui.personal_resources.combo_title",order=8,suiTitleAccent=true,
        hidden=function() return SUI:GetNameplateMode() == "elvui" end,
        suiBodyDisabled=Disabled,suiLiveBodyDisabled=true,args={
            enabled={type="toggle",name="ui.enable_a54eaf37",order=0,disabled=Off,
                get=function() return module:GetNameplateComboConfig().enabled end,
                set=function(_,value) if Off() then return end;module:GetNameplateComboConfig().enabled=value and true or false;Refresh() end},
            position={type="group",name="ui.position_e0984603",inline=true,suiTwoCol=true,order=1,args={
                anchor={type="select",name="ui.personal_resources.combo_anchor",order=1,width="full",disabled=Disabled,
                    values={TOP="ui.attack.position.top",BOTTOM="ui.attack.position.bottom",__order={"TOP","BOTTOM"}},
                    get=function() return module:GetNameplateComboConfig().comboAnchor end,
                    set=function(_,value)
                        if Disabled() or (value~="TOP" and value~="BOTTOM") then return end
                        module:GetNameplateComboConfig().comboAnchor=value;Refresh()
                    end},
                y=Field("comboY","ui.personal_resources.combo_y",2,-200,200,1),
                spacing=Field("comboSpacing","ui.personal_resources.combo_spacing",3,0,20,1),
                scale=Field("comboScale","ui.scale_e037e967",4,.1,2,.001),
            }},
        }}
end
