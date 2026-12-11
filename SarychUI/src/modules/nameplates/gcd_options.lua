local SUI = SarychUI
local module = SUI.modules.health_indicators

function module:GetGCDOptions()
    local function Disabled()
        return SUI:GetModuleProfile("health_indicators").enabled == false
    end
    local function BodyDisabled()
        local db = self:GetGCDConfig()
        return Disabled() or not db.enabled
    end
    local function CastbarAppearance()
        return SUI:GetNameplateMode() == "elvui"
    end
    local function Field(key, name, order, min, max, step)
        return {
            type=min and "range" or "toggle", name=name, order=order, min=min, max=max, step=step,
            disabled=BodyDisabled, suiFadeDisabledRow=true,
            get=function() local _, profile = self:GetGCDConfig(); return profile[key] end,
            set=function(_, value)
                local _, profile = self:GetGCDConfig()
                profile[key] = value
                self:RefreshGCD()
                if SUI.NameplateDistancePreview then SUI.NameplateDistancePreview:RefreshAll() end
            end,
        }
    end
    local side = Field("side", "ui.nameplates.gcd_anchor", 1)
    side.type = "select"
    side.width, side.suiFullRow, side.suiInlineLabel = "full", true, true
    side.values = {LEFT="ui.nameplates.gcd_left", RIGHT="ui.nameplates.gcd_right", __order={"LEFT", "RIGHT"}}
    local nameAnchor=Field("anchorToName","ui.nameplates.gcd_anchor_name",.5)
    nameAnchor.width="full"
    nameAnchor.hidden=function() return SUI:GetNameplateMode()~="legion" end
    local nameSide=Field("nameSide","ui.nameplates.gcd_name_side",1)
    nameSide.type="select"
    nameSide.width,nameSide.suiFullRow,nameSide.suiInlineLabel="full",true,true
    nameSide.values={LEFT="ui.nameplates.gcd_name_left",RIGHT="ui.nameplates.gcd_name_right",__order={"LEFT","RIGHT"}}
    nameSide.hidden=function()
        local _,profile=module:GetGCDConfig()
        return SUI:GetNameplateMode()~="legion" or not profile.anchorToName
    end
    side.hidden=function() return not nameSide.hidden() end
    side.disabled=function()
        local _,profile=module:GetGCDConfig()
        return BodyDisabled() or (SUI:GetNameplateMode()=="legion" and profile.anchorToName)
    end
    return {
        type="group", name="GCD", order=7, suiTitleAccent=true,
        suiBodyDisabled=BodyDisabled, suiLiveBodyDisabled=true,
        args={
            enabled={type="toggle", name="ui.enable_a54eaf37", order=0, disabled=Disabled,
                get=function() local db=self:GetGCDConfig(); return db.enabled == true end,
                set=function(_, value)
                    local db=self:GetGCDConfig(); db.enabled=value and true or false
                    self:RefreshGCD()
                    if SUI.NameplateDistancePreview then SUI.NameplateDistancePreview:RefreshAll() end
                    if SUI.SyncOpenOptionsValues then SUI:SyncOpenOptionsValues() end
                end},
            visibility={type="group", name="ui.nameplates.flexible.visibility", inline=true, order=1,
                args={showPets=Field("showPets", "ui.nameplates.gcd_show_pets", 1)}},
            appearance={type="group", name="ui.display_settings_91ae2667", inline=true, suiTwoCol=true, order=2,
                hidden=CastbarAppearance,
                args={
                    iconSize=Field("iconSize", "ui.nameplates.gcd_size", 1, 12, 64, 1),
                    iconZoom=Field("iconZoom", "ui.nameplates.gcd_zoom", 2, 0, 45, 1),
                }},
            position={type="group", name="ui.position_e0984603", inline=true, suiTwoCol=true, order=3,
                hidden=CastbarAppearance,
                args={side=side,anchorToName=nameAnchor,nameSide=nameSide,
                    offsetX=Field("offsetX", "ui.position_x_b3623749", 2, -200, 200, 1),
                    offsetY=Field("offsetY", "ui.position_y_444abafa", 3, -100, 100, 1),
                }},
        },
    }
end
