-- Embedded BASpammer (Bigalex, irlyhatemyselfandyou). Two independent schedules.
if SarychUI_IsStandaloneBASpammerEnabled() then return end
local BA = CreateFrame("Frame", "BASpammer", UIParent)
BA:Hide()
local jobs, previousFPS = {}, nil
local EMPTY = "Пусто"
BA.limit = 15

function BA:NormalizeInterval(value, previous)
    return math.max(1, math.floor(tonumber(value) or previous or 10))
end

local function NextDelay(interval)
    -- Short intervals stay exact. Longer schedules retain their ten-second floor.
    if interval < 10 then return interval end
    local jitter = math.random(2, 5) * (math.random(2) == 1 and -1 or 1)
    return math.max(10, interval + jitter)
end

local function Normalize(db, channel)
    db.Pattern = type(db.Pattern) == "table" and db.Pattern or {}
    for i = 1, BA.limit do
        if type(db.Pattern[i]) ~= "string" then db.Pattern[i] = EMPTY end
    end
    db.CheckedPattern = math.max(1, math.min(BA.limit, math.floor(tonumber(db.CheckedPattern) or 1)))
    db.Interval = BA:NormalizeInterval(db.Interval)
    if db.Channel ~= "GUILD" and db.Channel ~= "YELL" then
        db.Channel = tonumber(db.Channel) or channel
    end
    db.Flag, db.Tumbler, db.LastTimeSpam = true, false, 0
end

function BA:SetupFrames()
    if type(BASpammerDB) ~= "table" then BASpammerDB = {} end
    local db = BASpammerDB
    if self.db ~= db then
        self:Stop()
        self.db = db
        db.second = type(db.second) == "table" and db.second or {}
        Normalize(db, 1)
        Normalize(db.second, 2)
        self.slots = {db, db.second}
    end
    if BASpammerEnabled then
        if not self.launcher then SarychUI.BuildBASpammerLauncher(self) end
        self:RestorePosition()
        self:Refresh()
    end
end

function BA:Source(i)
    return self.slots[i == 2 and self.db.sharedText and 1 or i]
end

function BA:Message(i)
    local src = self:Source(i)
    local text = src.Pattern[src.CheckedPattern]
    return text ~= EMPTY and text or ""
end

function BA:Channels()
    local map = {__order = {}, GUILD = GUILD or "Гильдия", YELL = YELL or "Крик"}
    local list = {GetChannelList()}
    for j = 1, #list, 2 do
        local id = tonumber(list[j])
        if id and list[j+1] then
            map.__order[#map.__order+1] = id
            map[id] = id .. ". " .. list[j+1]
        end
    end
    table.insert(map.__order, "GUILD")
    table.insert(map.__order, "YELL")
    return map
end

function BA:Running(i) return jobs[i] ~= nil end

local function Available(channel, channels)
    return channels[channel] and (channel ~= "GUILD" or IsInGuild())
end

local function Update(self)
    if not BASpammerEnabled then self:Stop(); return end
    local now = GetTime()
    local firstDue
    for i = 1, 2 do
        local job = jobs[i]
        if job and now >= job.due then
            if not Available(job.channel, self:Channels()) then
                self:Stop(i)
                SarychUI:Print("BASpammer - Канал " .. i .. " недоступен. Рассылка остановлена.")
            else
                local db = self.slots[i]
                db.LastTimeSpam = now
                -- A pair started together with the same interval keeps one rhythm.
                if firstDue and job.due == firstDue and db.Interval == self.slots[1].Interval then
                    job.due = jobs[1].due
                else
                    if i == 1 then firstDue = job.due end
                    job.due = now + NextDelay(db.Interval)
                end
                if type(job.channel) == "number" then
                    SendChatMessage(job.text, "CHANNEL", nil, job.channel)
                else
                    SendChatMessage(job.text, job.channel)
                end
            end
        end
    end
    if self.window and self.window:IsShown() then self:Countdown(jobs, now) end
end

function BA:Stop(index)
    for i = 1, 2 do
        if not index or i == index then
            jobs[i] = nil
            if self.slots then self.slots[i].Tumbler = false end
        end
    end
    if not next(jobs) then
        self:SetScript("OnUpdate", nil)
        if previousFPS then
            if tonumber(GetCVar("maxFPSBk")) == 30 then SetCVar("maxFPSBk", previousFPS) end
            previousFPS = nil
        end
    end
    if self.launcher then self:Refresh() end
end

function BA:Start(index)
    if not BASpammerEnabled then return end
    local channels, pending, now = self:Channels(), {}, GetTime()
    for i = 1, 2 do
        if not index or i == index then
            if jobs[i] then return end
            local db, text = self.slots[i], self:Message(i)
            if not Available(db.Channel, channels) then
                return SarychUI:Print("BASpammer - Выберите доступный канал для рассылки " .. i .. ".")
            end
            if not text:find("%S") or #text > 255 or text:find("[%c]") then
                return SarychUI:Print("BASpammer - Проверьте текст рассылки " .. i .. " (до 255 байт).")
            end
            pending[i] = {channel = db.Channel, text = text, due = now}
        end
    end
    local first, second = pending[1] or jobs[1], pending[2] or jobs[2]
    if first and second and first.channel == second.channel then
        return SarychUI:Print("BASpammer - Выберите разные каналы.")
    end
    if not next(jobs) and (tonumber(GetCVar("maxFPSBk")) or 0) < 30 then
        previousFPS = GetCVar("maxFPSBk")
        SetCVar("maxFPSBk", "30")
    end
    for i, job in pairs(pending) do
        jobs[i], self.slots[i].Tumbler = job, true
    end
    self:SetScript("OnUpdate", Update)
    self:Refresh()
end

-- Length-prefixed patterns in BASpammer 1.061 format.
function BA:Export(i)
    local out = {}
    for n = 1, self.limit do
        local value = self.slots[i].Pattern[n]
        out[n] = (value == EMPTY or value == "") and "-1:" or (#value .. ":" .. value)
    end
    local deflate = SarychUI.GetBASpammerCodec()
    local raw = table.concat(out)
    return "!BA1!" .. deflate:EncodeForPrint(deflate:CompressDeflate(raw))
end

function BA:Import(i, code)
    if self:Running(i) or (self.db.sharedText and self:Running(2)) then return end
    code = code:gsub("%s+", "")
    if #code > 12000 then return end
    local deflate = SarychUI.GetBASpammerCodec()
    local compressed = deflate:DecodeForPrint((code:gsub("^!BA1!", "")))
    local raw = compressed and deflate:DecompressDeflate(compressed)
    if not raw or #raw > 3900 then return end
    local patterns, pos = {}, 1
    for n = 1, self.limit do
        local a, b, len = raw:find("^(-?%d+):", pos)
        len = tonumber(len)
        if not a or len < -1 or len > 255 or b + len > #raw then return end
        local text = len > 0 and raw:sub(b+1,b+len) or self.slots[i].Pattern[n]
        if text:find("[%c]") then return end
        patterns[n], pos = text, b + math.max(0,len) + 1
    end
    if pos ~= #raw + 1 then return end
    self.slots[i].Pattern = patterns
    self:Refresh()
    return true
end

function BASpammer_OnEvent(self, event)
    if event == "VARIABLES_LOADED" then
        self:SetupFrames()
    elseif event == "PLAYER_LOGOUT" then
        self:Stop()
    elseif self.window and self.window:IsShown() then
        for _, panel in ipairs(self.panels) do panel.channel:Refresh() end
    end
end
BA:SetScript("OnEvent", BASpammer_OnEvent)
BA:RegisterEvent("VARIABLES_LOADED")
BA:RegisterEvent("PLAYER_LOGOUT")
BA:RegisterEvent("CHANNEL_UI_UPDATE")

