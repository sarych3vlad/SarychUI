-- Independent size adjustments for totem and summoned-creature icons.
local module = SarychUI.modules.health_indicators
local MIN_OFFSET, MAX_OFFSET = -0.5, 0.5

function module:GetIconScaleConfig(kind)
    local db=SarychUI:GetModuleProfile("health_indicators")
    if kind=="pet" and SarychUI:GetNameplateMode()=="legion" then
        db.legionPetIconScale=db.legionPetIconScale or {}
        local profile=db.legionPetIconScale
        if profile.petIconScaleOffset==nil then profile.petIconScaleOffset=-0.3 end
        if profile.petIconScaleEnabled==nil then profile.petIconScaleEnabled=true end
        return profile
    end
    return db
end

local function Factor(key, enabledKey, kind)
    local db = module:GetIconScaleConfig(kind)
    if db and db[enabledKey] == false then return 1 end
    local offset = tonumber(db and db[key]) or 0
    if offset < MIN_OFFSET then offset = MIN_OFFSET end
    if offset > MAX_OFFSET then offset = MAX_OFFSET end
    return 1 + offset
end

function module:GetTotemIconScale()
    return Factor("totemIconScaleOffset", "totemIconScaleEnabled", "totem")
end

function module:GetPetIconScale()
    return Factor("petIconScaleOffset", "petIconScaleEnabled", "pet")
end

-- Classic icons are repainted by RefreshTotems/RefreshPetIcons. ElvUI owns its
-- IconFrame, so ask it to reconfigure visible icon-only plates immediately.
function module:RefreshElvUIIconScales(kind)
    local pack = _G.SarychUI_ElvUI_NamePlates
    local engine = pack and pack[1]
    local np = engine and engine.GetModule and engine:GetModule("NamePlates", true)
    if not np or not np.Configure_IconFrame then return end
    for frame in pairs(np.VisiblePlates or {}) do
        if frame.IconFrame and frame.IconOnlyChanged and not frame.VisibilityChanged
            and ((kind == "totem" and frame._suiTotemTexture)
                or (kind == "pet" and frame._suiPetIconTexture)) then
            np:Configure_IconFrame(frame, true)
        end
    end
end
