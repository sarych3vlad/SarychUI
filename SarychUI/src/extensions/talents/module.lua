local SUI=SarychUI
local extension=SUI:RegisterExtension("talents",{})
local function DB()
    local profile=SUI.db.profile
    profile.modules.talents=profile.modules.talents or {}
    local db=profile.modules.talents
    if not db.migrated then
        local old=profile.addons and profile.addons.Talented or {}
        local tools=profile.modules.tools or {}
        if db.enabled==nil then db.enabled=old.enabled~=false end
        if db.dragonflightHeader==nil then db.dragonflightHeader=old.dragonflightHeader end
        for _,key in ipairs({"enableEasyGlyph","easyGlyphSkipItems"}) do
            if db[key]==nil then db[key]=tools[key] or 0 end
        end
        db.migrated=true
    end
    db.skinStyle=nil -- SarychUI is the only window style.
    return db
end
function SUI:IsTalentsEnabled()
    return self.db and self.db.profile and DB().enabled~=false
end
local function Apply()
    local enabled=SUI:IsTalentsEnabled()
    TalentedEnabled=enabled
    if Talented.OnInitialize then Talented:OnInitialize() end
    if SUI.TalentProfiles then SUI.TalentProfiles.RestoreMissingTemplates() end
    if enabled then
        if not Talented:IsEnabled() then Talented:Enable() end
    else
        if Talented:IsEnabled() then Talented:Disable() end
        if Talented.base then Talented.base:Hide() end
    end
    SarychUI_EasyGlyph.Apply()
end
function extension:Initialize() DB(); Apply() end
function extension:Enable() Apply() end
function extension:Disable() Apply() end
function extension:RefreshConfig() Apply() end
function extension:GetOptions()
    DB()
    local function Hidden() return not SUI:IsTalentsEnabled() end
    local appearance={type="group",name="ui.appearance_c407960b",inline=true,order=2,hidden=Hidden,args={}}
    local glyphs={type="group",name="ui.talents.glyphs",inline=true,order=3,hidden=Hidden,args={}}
    for i,row in ipairs({{"enableEasyGlyph","ui.talents.replace_glyph_icons"},{"easyGlyphSkipItems","ui.talents.keep_item_icons"}}) do
        local key=row[1]
        glyphs.args[key]={type="toggle",name=row[2],order=i,
            get=function() local v=DB()[key]; return v==true or v==1 end,
            set=function(_,v) DB()[key]=v and 1 or 0; SarychUI_EasyGlyph.Apply() end}
    end
    appearance.args.dragonflightHeader={type="toggle",name="ui.dragonflight_style_header_40e94434",order=1,
        get=function() return DB().dragonflightHeader==true end,
        set=function(_,v) DB().dragonflightHeader=v; if Talented.ReLayout then Talented:ReLayout() end end}
    local result={type="group",name="ui.talents.title",args={
        enabled={type="toggle",name="ui.enable_a54eaf37",order=1,get=function() return SUI:IsTalentsEnabled() end,
            set=function(_,v) DB().enabled=v; Apply(); if SUI.OptionsCore then SUI.OptionsCore:ScheduleSmartRefresh(true) end end},
        appearance=appearance,glyphs=glyphs,
    }}
    return result
end
function Talented:OpenOptionsFrame()
    if not SUI:IsSarychUIOptionsOpen() then SUI:OpenOptions() end
    local core=SUI.OptionsCore
    local sectionID="sui:extensions"
    local section=core._sections[sectionID]
    if not section then return end
    local pathKey=table.concat(section.path,"/")
    core._twoPaneSelected=core._twoPaneSelected or {}
    core._twoPaneSelected[pathKey]="talents"
    -- SelectSection skips rendering when this section is already visible.
    core._renderedId=nil
    core:SelectSection(sectionID)
end
