-- Shared faction art for arena and allied cooldown icons; no cache or inspection.
local Art = {}
SarychUI.TrinketArt = Art
function Art:GetTexture(race, faction)
    local data = SarychUI.Data.ArenaTrinkets
    if not data then return end
    if faction ~= "Alliance" and faction ~= "Horde" then
        local key = data.raceFileToKey[race] or data.raceTranslation[race] or race
        faction = data.alliance[key] and "Alliance" or data.horde[key] and "Horde"
    end
    if faction == "Alliance" then return data.allianceTexture end
    if faction == "Horde" then return data.hordeTexture end
end
