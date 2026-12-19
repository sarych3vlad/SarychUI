local module = SarychUI.modules.arena
local Alpha = SarychUI.ResourceIcons.Alpha
-- Match the default experience/reputation bar timing.
local FADE, HOLD = 0.4, 1.1
local teams = {gold = {}, green = {}}
local ticker

local function ReleaseRow(state)
    if state.frame then
        state.frame:SetAlpha(state.base)
        state.frame, state.base = nil, nil
    end
end

local function PrepareRows(worldChanged)
    local reset = worldChanged or select(2, IsInInstance()) ~= "arena"
    for _, state in pairs(teams) do
        ReleaseRow(state)
        if reset then state.count, state.start = nil, nil end
    end
    if ticker then ticker:SetScript("OnUpdate", nil) end
end

local function Opacity(state, now)
    if not state.start then return 0 end
    local elapsed = now - state.start
    if elapsed < FADE then return Alpha(elapsed, 0, FADE, 0, 1) end
    return Alpha(elapsed, FADE + HOLD, FADE, 1, 0)
end

local function Animate(self)
    local now, active = GetTime(), false
    for _, state in pairs(teams) do
        local frame = state.frame
        if frame then
            if now - state.start >= FADE * 2 + HOLD then
                frame:Hide()
                ReleaseRow(state)
                state.start = nil
            else
                frame:SetAlpha(state.base * Opacity(state, now))
                active = true
            end
        end
    end
    if not active then self:SetScript("OnUpdate", nil) end
end

local function ShouldHide(text, frame)
    local db = SarychUI:GetModuleProfile("arena")
    if not db or not db.enabled or not db.hideArenaTeamCountText then return false end
    if select(2, IsInInstance()) ~= "arena" then return false end
    local team, count = SarychUI.ArenaAnnouncements:TeamCount(text)
    if not team then return false end
    if not db.showArenaTeamCountOnChange then return true end

    local state, now = teams[team], GetTime()
    -- The first sample is the baseline. Duplicate native updates do not extend it.
    if state.count and state.count ~= count then
        state.start = now - FADE * Opacity(state, now)
    end
    state.count = count
    if not state.start or now - state.start >= FADE * 2 + HOLD then return true end
    state.frame, state.base = frame, frame:GetAlpha()
    frame:SetAlpha(state.base * Opacity(state, now))
    if not ticker then ticker = CreateFrame("Frame") end
    ticker:SetScript("OnUpdate", Animate)
    return false
end

function module:ApplyTeamCountFilter(disabled)
    PrepareRows(true)
    local db = SarychUI:GetModuleProfile("arena")
    local enabled = not disabled and db and db.enabled and db.hideArenaTeamCountText
    SarychUI.WorldStateFilters:SetFilter("arenaTeamCounts", enabled and ShouldHide or nil,
        enabled and db.showArenaTeamCountOnChange and PrepareRows or nil)
end
