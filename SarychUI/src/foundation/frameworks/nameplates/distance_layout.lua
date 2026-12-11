-- Shared base position before inserting neighbouring icons such as GCD.
SarychUI.NameplateDistanceLayout = {}

function SarychUI.NameplateDistanceLayout.ElvUIAnchor(health, name, profile)
    profile = profile or {}
    if profile.anchorToName then return name, 0, 0, "name" end
    return health, tonumber(profile.offsetX) or -95, tonumber(profile.offsetY) or -9, "health"
end
