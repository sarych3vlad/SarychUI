local SUI=SarychUI
local module=SUI.modules.castbar
local CastOptions=module.GetOptions
local function Config(kind) return module.AttackTimers:Config(kind) end
local function SelectedHand()
    local cfg=Config("swing")
    local hand=module.AttackTimers.moveHand
    if hand and cfg[hand]~=false then return hand end
    for _,key in ipairs({"mainhand","offhand","ranged"})do
        if cfg[key]~=false then module.AttackTimers.moveHand=key;return key end
    end
    module.AttackTimers.moveHand=nil
end
local function BarStyle()return SUI.TimingBars:Style(Config("swing"))=="dragonflight"end
local function Refresh()
    module:ApplyAttackTimers()
    if SUI.CastbarTimerPreview then SUI.CastbarTimerPreview:RefreshAll() end
    if module.RefreshAttackPreviews then module:RefreshAttackPreviews() end
    if SUI.NotifySarychUIOptionsChange then SUI:NotifySarychUIOptionsChange() end
    if SUI.OptionsCore then SUI.OptionsCore:ScheduleSmartRefresh(true) end
end
local function Field(kind,key,name,order,min,max,step,default)
    return {type=min and "range" or "toggle",name=name,order=order,width="full",
        min=min,max=max,step=step,
        get=function()local v=Config(kind)[key];if v==nil then return default end;return v end,
        set=function(_,value)Config(kind)[key]=value;Refresh()end}
end
local function Preview(kind,order)
    return {type="description",name="",order=order or 0,width="full",suiPreview="AttackTimingPreview",suiTimingKind=kind}
end
local function Page(name,order,kind,args,enabled)
    args.enabled=enabled
    return {type="group",name=name,order=order,args=args,
        suiBodyDisabled=function()return not Config(kind).enabled or (enabled and not enabled.get())end}
end
function module:GetOptions()
    local cast=CastOptions(self)
    local master=cast.args.enabled
    master.desc="ui.attack.description"
    cast.args.enabled=nil
    cast.name="ui.cast_bar_f9f01465";cast.order=1
    local swing={type="group",name="ui.attack.swing",order=2,childGroups="tree",
        suiTwoPane=true,suiTitleAccent=true,suiShowEnabledState=true,suiListSort="order",
        suiBodyDisabled=function()return not module:IsEnabled() or not Config("swing").enabled end,
        disabled=function()return not module:IsEnabled()end,args={
            title={type="header",name="ui.attack.swing",order=-1,suiTitleAccent=true,
                suiHeaderAction=Field("swing","enabled","ui.enable_a54eaf37",1,nil,nil,nil,false)},
            preview=Preview("swing"),
            heading={type="header",name="ui.castbar.management",order=2,suiTitleAccent=true},
            style={type="select",name="",order=3,width="full",values=function()return {__order={"dragonflight","timer","icon"},
                    dragonflight=SUI:T("ui.attack.style.bars"),timer=SUI:T("ui.attack.style.timer"),icon=SUI:T("ui.attack.style.icon")}end,
                get=function()return SUI.TimingBars:Style(Config("swing"))end,
                set=function(_,value)Config("swing").style=value;Refresh()end},
        }}
    local function Enabled()return not Config("swing").enabled end
    swing.args.style.disabled=Enabled
    swing.args.conditions=Page("ui.castbar.display_conditions",10,"swing",{
        mainhand=Field("swing","mainhand","ui.attack.mainhand",1,nil,nil,nil,true),
        offhand=Field("swing","offhand","ui.attack.offhand",2,nil,nil,nil,true),
        ranged=Field("swing","ranged","ui.attack.ranged",3,nil,nil,nil,true),
    })
    swing.args.appearance=Page("ui.appearance_c407960b",20,"swing",{
        width=Field("swing","width","ui.attack.width",1,120,500,1,260),
        height=Field("swing","height","ui.attack.height",2,12,32,1,20),
        scale=Field("swing","scale","ui.scale_e037e967",3,.5,2,.05,1),
        alpha=Field("swing","alpha","ui.attack.opacity",4,.1,1,.05,1),
    })
    for _,key in ipairs({"width","height"})do
        swing.args.appearance.args[key].hidden=function()return not BarStyle()end
    end
    swing.args.iconAndText=Page("ui.attack.icon_and_text",30,"swing",{
        icon=Field("swing","icon","ui.attack.weapon_icon",1,nil,nil,nil,false),
    })
    swing.args.iconAndText.args.icon.hidden=function()return not BarStyle()end
    swing.args.iconAndText.args.iconSize=Field("swing","iconSize","ui.attack.icon_size",2,16,80,1,32)
    swing.args.iconAndText.args.iconSize.hidden=function()return SUI.TimingBars:Style(Config("swing"))~="icon"end
    swing.args.iconAndText.args.hideIconText=Field("swing","hideIconText","ui.attack.hide_icon_text",2.4,nil,nil,nil,false)
    swing.args.iconAndText.args.hideIconText.hidden=function()return SUI.TimingBars:Style(Config("swing"))~="icon"end
    local function HideIconTextSettings()
        local cfg=Config("swing")
        return SUI.TimingBars:Style(cfg)~="icon" or not SUI.TimingBars:TextEnabled(cfg,"showTime")
    end
    swing.args.iconAndText.args.iconTextSize=Field("swing","iconTextSize","ui.attack.icon_text_size",2.5,8,32,1,12)
    swing.args.iconAndText.args.iconTextSize.hidden=HideIconTextSettings
    swing.args.iconAndText.args.iconTextColor={type="color",name="ui.attack.icon_text_color",order=2.6,width="full",hasAlpha=true,
        hidden=HideIconTextSettings,
        get=function()return SUI.TimingBars:IconTextColor(Config("swing"))end,
        set=function(_,r,g,b,a)
            Config("swing").iconTextColor={r=r,g=g,b=b,a=a or 1};Refresh()
        end}
    swing.args.appearance.args.scale.get=function()return SUI.TimingBars:Scale(Config("swing"))end
    swing.args.appearance.args.scale.set=function(_,value)SUI.TimingBars:SetScale(Config("swing"),value);Refresh()end
    swing.args.appearance.args.scale.isPercent=true
    swing.args.appearance.args.alpha.isPercent=true
    local positions={__order={"inside_left","inside_center","inside_right","above_left","above_center","above_right",
        "below_left","below_center","below_right","outside_left","outside_right"}}
    for _,key in ipairs(positions.__order)do positions[key]=SUI:T("ui.attack.position."..key)end
    for index,entry in ipairs({{"showName","namePosition","ui.attack.show_name","inside_left"},
        {"showTime","timePosition","ui.attack.show_time","inside_right"}})do
        local enabled=Field("swing",entry[1],entry[3],index*2+5,nil,nil,nil,true)
        enabled.hidden=function()return not BarStyle()end
        enabled.get=function()return SUI.TimingBars:TextEnabled(Config("swing"),entry[1])end
        local position={type="select",name="ui.attack.text_position",order=index*2+6,width="full",values=positions,
            disabled=function()return not enabled.get()end,
            get=function()return Config("swing")[entry[2]] or entry[4]end,
            set=function(_,value)Config("swing")[entry[2]]=value;Refresh()end}
        position.hidden=function()return not BarStyle()end
        swing.args.iconAndText.args[entry[1]]=enabled
        swing.args.iconAndText.args[entry[2]]=position
    end
    swing.args.iconAndText.args.iconTimePosition={type="select",name="ui.attack.time_position",order=10,width="full",
        hidden=HideIconTextSettings,
        values=function()return {__order={"inside_center","above_center","below_center","outside_left","outside_right"},
            inside_center=SUI:T("ui.attack.position.inside_center"),above_center=SUI:T("ui.attack.position.top"),
            below_center=SUI:T("ui.attack.position.bottom"),outside_left=SUI:T("ui.attack.position.left"),outside_right=SUI:T("ui.attack.position.right")}end,
        get=function()return Config("swing").iconTimePosition or "inside_center"end,
        set=function(_,value)Config("swing").iconTimePosition=value;Refresh()end}
    swing.args.position=Page("ui.position_a70a9ff4",40,"swing",{
        hand={type="select",name="ui.attack.bar_to_move",order=0,width="full",
            values=function()
                local values={__order={}}
                for _,hand in ipairs({"mainhand","offhand","ranged"})do
                    if Config("swing")[hand]~=false then
                        values.__order[#values.__order+1]=hand;values[hand]=SUI:T("ui.attack."..hand)
                    end
                end
                return values
            end,
            disabled=function()return not SelectedHand()end,
            get=SelectedHand,
            set=function(_,hand)module.AttackTimers.moveHand=hand;Refresh()end},
        move={type="execute",name="ui.attack.move",order=1,width="full",
            disabled=function()return InCombatLockdown() or not SelectedHand() end,
            func=function()module.AttackTimers:Move(SelectedHand())end},
        reset={type="execute",name="ui.attack.reset_position",order=2,width="full",disabled=function()return InCombatLockdown() or not SelectedHand()end,
            func=function()
                if InCombatLockdown()then return end
                module.AttackTimers:ResetHandPosition(SelectedHand());Refresh()
            end},
    })
    local function BackgroundArt()
        return {type="description",name="",order=999,width="full",
            image=[[Interface\WORLDMAP\ArathiBasin\ArathiBasin4.blp]],
            imageWidth=234,imageHeight=234,
            suiImageCorner="BOTTOMRIGHT",suiImageCornerOffsetX=10,
            suiImageFade="TOPSTRONG_CORNER",suiImageBackground=true}
    end
    cast.args.backgroundArt=BackgroundArt()
    return {type="group",name="ui.attack.module",childGroups="tab",
        desc="ui.attack.description",
        suiTabBarExtra={type="execute",suiButtonStyle={fitTextWidth=true,paddingX=10},
            name="ui.options_ec1868c5a7",
            suiTestActive=function()return module.AttackTimers.testing end,
            disabled=function()return not module:IsEnabled() or InCombatLockdown()end,
            func=function()module.AttackTimers:SetTest(not module.AttackTimers.testing)end},
        args={enabled=master,cast=cast,swing=swing}}
end
