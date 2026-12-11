-- Bridge between character saves and the existing Talented codec/learner.
local SUI = SarychUI
local Profiles = {}
SUI.TalentProfiles = Profiles
local pending, frame
local UPDATE_KEY = "TransferTalentProfile"
local function T(key) return SUI:T("ui.transfer_profiles." .. key) end

local function Engine()
    local engine = _G.Talented
    if engine and engine.db and engine.db.global then return engine end
end

local function Decode(code, class)
    local engine = Engine()
    if not engine then return nil, T("talents_unavailable") end
    if type(code) ~= "string" then return nil, T("talents_missing") end
    local ok, template = pcall(function()
        local value = engine:StringToTemplate(code)
        if value and value.class == class and engine:ValidateTemplate(value) then return value end
    end)
    if not ok or not template then return nil, T("invalid") end
    return template
end

function Profiles.Capture(group)
    if pending then return nil, T("talents_busy") end
    local engine = Engine()
    if not engine then return nil, T("talents_unavailable") end
    if engine.mode == "apply" then return nil, T("talents_busy") end
    if GetNumTalentTabs() == 0 then return end
    -- Read learned ranks directly: the editor may contain uncommitted previews.
    local template = {class = select(2, UnitClass("player"))}
    for tab, tree in ipairs(engine:UncompressSpellData(template.class)) do
        template[tab] = {}
        for index = 1, #tree do
            local rank = select(5, GetTalentInfo(tab, index, false, false, group))
            if type(rank) ~= "number" then return nil, T("invalid") end
            template[tab][index] = rank
        end
    end
    if not engine:ValidateTemplate(template) then return nil, T("invalid") end
    return engine:TemplateToString(template)
end

function Profiles.SaveTemplate(code, character, group, class)
    local template, err = Decode(code, class)
    if not template then return nil, err end
    local engine = Engine()
    local global = engine.db.global
    global.transferTemplates = global.transferTemplates or {}
    local key = character .. "\031" .. group
    local name = global.transferTemplates[key]
    if not name then
        local base = character .. " (" .. group .. ")"
        name = base
        local suffix = 1
        while global.templates[name] do
            suffix = suffix + 1
            name = base .. " (" .. suffix .. ")"
        end
        global.transferTemplates[key] = name
    end
    local previous = global.templates[name]
    template.name = name
    global.templates[name] = template
    if engine.template and engine.template == previous then engine:SetTemplate(template) end
    return name
end

-- One-time repair for auto-created templates lost by the old packed-table
-- loader. Recover only missing linked entries; keep edits and later deletions.
function Profiles.RestoreMissingTemplates()
    local engine, transfer = Engine(), SUI.Transfer
    if not engine or not transfer or not SUI.db then return end
    local global = engine.db.global
    if global.transferTemplateRepairVersion == 1 then return end
    local names = global.transferTemplates or {}
    for _, id in ipairs(transfer.GetActionProfileOrder()) do
        for group = 1, 2 do
            local name = names[id .. "\031" .. group]
            if name and not global.templates[name] then
                local data = transfer.ReadActionProfile(id, group)
                if data and data.talents then
                    Profiles.SaveTemplate(data.talents, id, group, data.class)
                end
            end
        end
    end
    global.transferTemplateRepairVersion = 1
end

local function State(template, group)
    local needed = 0
    for tab, tree in ipairs(template) do
        for index, want in ipairs(tree) do
            local learned = select(5, GetTalentInfo(tab, index, false, false, group))
            if type(learned) ~= "number" then return nil, T("invalid") end
            if learned > want then return nil, T("talents_reset") end
            needed = needed + want - learned
        end
    end
    return needed
end

local function Finish(ok, err)
    local task = pending
    if not task then return end
    pending = nil
    frame:UnregisterAllEvents()
    SUI.UpdateScheduler:UnregisterUpdate(UPDATE_KEY)
    task.done(ok, err)
end

local function Tick()
    local task = pending
    if not task then return end
    if not task.current() then Finish(false); return end
    if InCombatLockdown() then Finish(false, T("combat")); return end
    if GetActiveTalentGroup() ~= task.group then Finish(false, T("spec_changed")); return end
    local now = GetTime()
    if now >= task.deadline then Finish(false, T("talents_failed")); return end
    if task.dirty then
        task.dirty = false
        local needed, err = State(task.template, task.group)
        if not needed then Finish(false, err); return end
        task.readyAt = needed == 0 and (now + .2) or nil
    end
    -- Let spellbook/action events settle before importing the saved buttons.
    if task.readyAt and now >= task.readyAt then Finish(true) end
end

function Profiles.Apply(code, class, group, done, current)
    if pending or (Engine() and Engine().mode == "apply") then return false, T("talents_busy") end
    if InCombatLockdown() then return false, T("combat") end
    if GetActiveTalentGroup() ~= group then return false, T("spec_changed") end
    if select(2, UnitClass("player")) ~= class then return false, T("other_class") end
    local template, err = Decode(code, class)
    if not template then return false, err end
    local needed
    needed, err = State(template, group)
    if not needed then return false, err end
    if needed == 0 then return true end
    local available = GetUnspentTalentPoints(false, false, group) or 0
    if needed > available then return false, T("talents_points") end
    if type(done) ~= "function" then return false, T("talents_unavailable") end
    if not frame then frame = CreateFrame("Frame") end
    pending = {template = template, group = group, done = done,
        current = current or function() return true end, deadline = GetTime() + 10, dirty = true}
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_LOGOUT" then Finish(false); return end
        if pending then pending.dirty = true end
    end)
    for _, event in ipairs({"PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "SPELLS_CHANGED",
        "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_LOGOUT"}) do frame:RegisterEvent(event) end
    SUI.UpdateScheduler:RegisterUpdate(UPDATE_KEY, .1, Tick)
    local preview = GetCVar("previewTalents")
    local ok, learned = pcall(Engine().ApplyTalentPoints, Engine(), template)
    if not ok or not learned then
        SetCVar("previewTalents", preview)
        ResetGroupPreviewTalentPoints(false, group)
        Finish(false, T("talents_failed"))
    end
    return nil, nil, true
end
