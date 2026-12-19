local SUI = SarychUI
local module = SUI.modules.mainmenubar
local Panels = module.CreatedPanels

function module:GetCreatedPanelOptions()
    local function Locked() return InCombatLockdown() end
    local function Refresh(selected, structureChanged)
        if SUI.DragMode then SUI.DragMode:EndGroupEdit() end
        Panels:Refresh()
        local options = SUI.OptionsCore
        if options then
            if selected then
                options._twoPaneSelected = options._twoPaneSelected or {}
                options._twoPaneSelected["modules/mainmenubar/create"] = "bar" .. selected
            end
            if options.ScheduleSmartRefresh then options:ScheduleSmartRefresh(true) end
        end
        -- Redrawing the window alone reuses the cached Ace options tree. Rebuild
        -- its module branch when panel entries or slider bounds have changed.
        if structureChanged and SUI.RebuildModuleOptions then SUI:RebuildModuleOptions("mainmenubar") end
        if SUI.NotifySarychUIOptionsChange then SUI:NotifySarychUIOptionsChange() end
    end
    local pages = {
        create = {type="header", name="ui.created_bars.title", order=0, suiTitleAccent=true, suiHeaderActionAdjacent=true,
            desc="ui.created_bars.help",
            suiHeaderAction={type="execute", name="ui.created_bars.new", disabled=Locked, suiOffsetY=-2,
                suiButtonStyle={iconButton={size=16,
                    texture=[[Interface\GuildBankFrame\UI-GuildBankFrame-NewTab.blp]],
                    highlight=[[Interface\Buttons\ButtonHilight-Square]],
                    pushed=[[Interface\Buttons\UI-Quickslot-Depress]]}},
                func=function() if not Locked() then Refresh(Panels:Create(),true) end end}},
    }
    for _, number in ipairs(Panels:IDs()) do
        local id=number
        local function Config() return Panels:Config(id) end
        local function Field(kind, name, key, order, min, max, step, values)
            return {type=kind,name=name,order=order,width="full",min=min,max=max,step=step,values=values,
                disabled=Locked,get=function()return Config()[key]end,
                set=function(_,value)
                    if Locked() then return end
                    local cfg=Config()
                    if key=="scale" then
                        local ratio=(cfg.scale or 1)/value
                        cfg.x,cfg.y=(cfg.x or 0)*ratio,(cfg.y or 0)*ratio
                    end
                    cfg[key]=value;Refresh(nil,key=="count")
                end}
        end
        local count=Field("range","ui.created_bars.slots","count",1,1,Panels.MAX_BUTTONS,1)
        local rows=Field("range","ui.action_bars.rows","rows",2,1,Config().count,1)
        local spacing=Field("range","ui.action_bars.button_spacing","spacing",3,0,20,1)
        local scale=Field("range","ui.scale_e037e967","scale",1,.5,2,.05)
        scale.isPercent=true
        spacing.disabled=function()return Locked() or Config().dock~=nil end
        scale.disabled=spacing.disabled
        local alpha=Field("range","ui.transparency_94a43d8b","alpha",2,0,1,.05)
        local hover=Field("toggle","ui.text_f3cc55ce","mouseover",3)
        local alt=Field("toggle","ui.show_while_holding_cffffd700alt_r_59389ba9","showOnAlt",4)
        alt.suiHelpIcon=SUI.DOTA_ALT_HELP_ICON
        alt.desc="ui.action_bars.show_panel_on_modifier_desc"
        local fade=Field("range","ui.animation_time_sec_c17fb702","fadeTime",5,0,2,.05)
        for _,field in ipairs({alpha,hover,alt,fade}) do field.hidden=function()return not Config().alphaEnabled end end
        fade.hidden=function()return not Config().alphaEnabled or not Config().mouseover end
        local page={type="group",name=Panels:Title(id),order=id,args={
            enabled=Field("toggle","ui.action_bars.enable_panel","enabled",1)}}
        page.suiHeaderNote=function()return Panels:GetConnectionNote(id)end
        page.args.enabled.suiSwitch={compact=true,neutralBorder=true,color={.72,.84,.94,1}}
        self:ComposePanelSettingsPage(page,{
            settings={
                slots={type="group",name="ui.created_bars.slots",inline=true,order=1,args={count=count}},
                panelBox={type="group",inline=true,order=2,args={rows=rows}},
                growthBox={type="group",inline=true,order=3,args={
                    growX=Field("select","ui.action_bars.grow_x","growX",1,nil,nil,nil,{__order={"RIGHT","LEFT"},RIGHT=SarychUI:T("ui.options_85d9486df1"),LEFT=SarychUI:T("ui.options_b52750122c")}),
                    growY=Field("select","ui.action_bars.grow_y","growY",2,nil,nil,nil,{__order={"DOWN","UP"},DOWN=SarychUI:T("ui.options_7e3eb48e2c"),UP=SarychUI:T("ui.options_7032fca89d")})}},
                spacingBox={type="group",inline=true,order=4,args={spacing=spacing}},
                dock={type="description",name=function()return Panels:GetDockAppearanceNote(id) or "" end,
                    order=5,width="full",hidden=function()return not Config().dock end},
                undock={type="execute",name="ui.action_bars.detach",order=6,width="full",disabled=Locked,
                    hidden=function()return not Panels:CanUndock(id) end,
                    func=function()Panels:Undock(id)end},
                move={type="execute",name="ui.arena.timer_move",order=7,width="full",disabled=Locked,
                    func=function()Panels:ToggleMovers(id)end},
                delete={type="execute",name="ui.created_bars.delete",order=8,width="full",disabled=Locked,
                    confirm="ui.created_bars.delete_confirm",func=function()if Panels:Delete(id) then Refresh(nil,true) end end},
            },
            visibility={
                dock={type="description",name=function()return Panels:GetDockAppearanceNote(id) or "" end,
                    order=0,width="full",hidden=function()return not Config().dock end},
                scaleBox={type="group",inline=true,order=1,args={scale=scale}},
                visibilityBox={type="group",inline=true,order=2,args={
                    alphaEnabled=Field("toggle","ui.enable_transparency_33d8cb9a","alphaEnabled",1),
                    alpha=alpha,mouseover=hover,showOnAlt=alt,fadeTime=fade}},
            },
        })
        pages["bar"..id]=page
    end
    return {type="group",name="ui.created_bars.tab",order=5,childGroups="tree",suiTwoPane=true,
        suiListSort="order",suiShowEnabledState=true,suiHideEmptyTwoPane=true,args=pages}
end
