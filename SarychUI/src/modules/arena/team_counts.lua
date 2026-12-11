local module = SarychUI.modules.arena
local function ShouldHide(text)
    local db = SarychUI:GetModuleProfile("arena")
    if not db or not db.enabled or not db.hideArenaTeamCountText then return false end
    local _, kind = IsInInstance()
    return kind == "arena" and SarychUI.ArenaAnnouncements:IsTeamCount(text)
end
function module:ApplyTeamCountFilter(disabled)
    local db = SarychUI:GetModuleProfile("arena")
    local enabled = not disabled and db and db.enabled and db.hideArenaTeamCountText
    SarychUI.WorldStateFilters:SetFilter("arenaTeamCounts", enabled and ShouldHide or nil)
end
