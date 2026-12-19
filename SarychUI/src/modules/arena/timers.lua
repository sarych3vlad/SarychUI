local module = SarychUI.modules.arena
local timers = { frames = {}, totems = SarychUI.TremorTicks.totems, eyes = {}, pickups = {} }
module.ArenaTimers = timers
local NATIVE_BAR_HEIGHT, NATIVE_ICON_SIZE, NATIVE_BAR_GAP = 14, 16, 4
local NATIVE_ICON_GAP = 5 -- ArenaCastingBarFrameTemplate
local timerTextOptions = { context = "arena" }
local definitions = {
    tremor = { title = "ui.arena.timer_tremor", x = 95, y = -62, scale = 1.1, icon = "Spell_Nature_TremorTotem" },
    mechanics = { title = "ui.arena.timer_mechanics", x = 95, y = -122, scale = 1.1, icon = "Ability_Smash" },
    eyes = { title = "ui.arena.timer_eyes", x = 712, y = 226, scale = 1, icon = "Spell_Shadow_EvilEye" },
}
local function DB()
    local db = SarychUI.db.profile.modules.arena
    db.timers = db.timers or {}
    for key, def in pairs(definitions) do
        local cfg = db.timers[key] or {}
        db.timers[key] = cfg
        if cfg.enabled == nil then cfg.enabled = false end
        if cfg.flashOnPulse == nil then cfg.flashOnPulse = false end
        cfg.scale = cfg.scale or def.scale
        if key == "eyes" then
            if cfg.display ~= "bars" and cfg.display ~= "icons" then cfg.display = "bars" end
            cfg.barHeight = math.max(12, math.min(64, tonumber(cfg.barHeight) or 24))
            cfg.barWidth = math.max(80, math.min(400, tonumber(cfg.barWidth) or 139))
            cfg.barSpacing = math.max(0, math.min(20, tonumber(cfg.barSpacing) or 4))
        end
        cfg.point = cfg.point or "LEFT"
        cfg.relativePoint = cfg.relativePoint or "CENTER"
        cfg.x = cfg.x or def.x
        cfg.y = cfg.y or def.y
    end
    return db.timers, db
end
local function InArena()
    local _, kind = IsInInstance()
    return kind == "arena"
end
local function AnyEnabled(cfg)
    return cfg.tremor.enabled or cfg.eyes.enabled or cfg.mechanics.enabled
end

-- Map names vary by client locale and server. Never change the player's map.
local function ArenaMechanic()
    local name = GetRealZoneText and GetRealZoneText()
    if not name or name == "" then name = GetInstanceInfo and GetInstanceInfo() end
    if not name or name == "" then return end
    local zones = LibStub and LibStub("LibBabble-Zone-3.0", true)
    local names = zones and zones:GetUnstrictLookupTable()
    if name == "The Ring of Valor" or name == "Ring of Valor" or name == "Арена Доблести"
        or name == "Круг Доблести" or (names and name == names["The Ring of Valor"]) then
        return "pillars"
    elseif name == "Dalaran Arena" or name == "Dalaran Sewers" or name == "Арена Даларана"
        or (names and (name == names["Dalaran Sewers"] or name == names["Dalaran Arena"])) then
        return "water"
    end
end

local FLASH_DURATION = 0.25
local waterIcon = "Spell_Frost_ArcticWinds"
local function MechanicPhase(self, now, preview, testStart, flash)
    if preview then
        local elapsed = (now - (testStart or 0)) % 10
        local start = now - elapsed % 5
        return start, 5, elapsed < 5 and definitions.mechanics.icon or waterIcon, start > (testStart or 0) and start
    end
    if not self.mechanic or (GetBattlefieldWinner and GetBattlefieldWinner()) then return end
    if self.mechanic == "pillars" then
        local first = self.matchStart + 45
        if now < first then return self.matchStart, 45, definitions.mechanics.icon end
        -- Derive the cycle from the match clock even after skipped frames.
        local start = first + math.floor((now-first)/25)*25
        return start, 25, definitions.mechanics.icon, start
    end
    local start, duration = self.waterStart or self.matchStart, self.waterStart and 30 or 10
    if start then
        local finish = start + duration
        if now < finish + (flash and FLASH_DURATION or 0) then
            return start, duration, waterIcon, finish
        end
    end
end

local function FrameID(key) return "arenaTimer_" .. key end
local function CloseMover(key)
    local drag = SarychUI.DragMode
    if drag and drag:IsPositionEditorOpen(FrameID(key)) then
        SarychUI.PositionDragPanel:Close(false)
    end
end
function timers:ClearMatch()
    self.eyes, self.pickups = {}, {}
    self.eyeDurations = {}
    self.started, self.initialEyes = nil, nil
    self.mechanic, self.matchStart, self.waterStart = nil, nil, nil
end
function timers:StartMatch()
    if not InArena() or self.started then return end
    self.started, self.initialEyes = true, true
    self.matchStart, self.mechanic = GetTime(), ArenaMechanic()
    self.eyes = { self.matchStart + 91, self.matchStart + 91 }
    self.eyeDurations = {91, 91}
end
function timers:CombatEvent(event, source, sourceName, flags, dest, spell, destName, destFlags, timestamp)
    if not InArena() then return end
    local now = GetTime()
    -- Dalaran's central waterfall is randomized. The first knockback pulse
    -- follows activation by 1.5 s. Later pulses must not restart this timer.
    if spell == 58873 and event == "SPELL_CAST_SUCCESS" then
        if not self.mechanic then self.mechanic = ArenaMechanic() end
        if self.mechanic == "water" and (not self.waterStart or now >= self.waterStart + 30) then
            self.waterStart = now - 1.5
        end
        return
    end
    timestamp = timestamp or now
    if (event == "SPELL_AURA_APPLIED" or event == "SPELL_AURA_REFRESH") and spell == 34709 and dest then
        -- Refresh is a second pickup by the same player while the first buff is
        -- still active. Only discard identical combat-log deliveries.
        local previous = self.pickups[dest]
        if previous and previous.event == event and previous.timestamp == timestamp then return end
        self.pickups[dest] = { event = event, timestamp = timestamp }
        if self.initialEyes then
            self.eyes, self.eyeDurations, self.initialEyes = {}, {}, nil
        end
        local index = (self.eyes[1] or 0) <= (self.eyes[2] or 0) and 1 or 2
        -- A real pickup overrides our prediction, even if it happened earlier
        -- than the displayed deadline. The other crystal keeps its own clock.
        local duration = SarychUI.ArenaTiming:EyeRespawn()
        self.eyes[index] = now + duration
        self.eyeDurations = self.eyeDurations or {}
        self.eyeDurations[index] = duration
    end
end
function timers:Event(event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        self:ClearMatch()
        if InArena() then
            self.testing = nil
            -- Closing a position editor may invoke onApply/Refresh. Do the
            -- transition once, then refresh after both editors are closed.
            self.stopping = true
            for key in pairs(definitions) do CloseMover(key) end
            self.stopping = nil
        end
        self:Refresh()
    elseif event == "CHAT_MSG_BG_SYSTEM_NEUTRAL" or event == "CHAT_MSG_RAID_BOSS_EMOTE" then
        local text = ...
        if InArena() and SarychUI.ArenaAnnouncements:IsStart(text) then
            self:StartMatch()
        end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        self:CombatEvent(SarychUI.CombatLog.Parse(...))
    end
    self:Update()
end
local function EnsureIcon(frame, key, index)
    local row = frame.icons[index]
    if row then return row end
    local square = key ~= "eyes"
    local size = square and 36 or 24
    row = CreateFrame("Frame", nil, frame)
    row:SetSize(square and 36 or 80, square and 36 or 24)
    row:SetPoint("TOPLEFT", frame, "TOPLEFT", square and (index - 1) * 40 or 0,
        square and 0 or -(index - 1) * 28)
    row.icon = row:CreateTexture(nil, "BACKGROUND")
    row.icon:SetSize(size, size)
    row.icon:SetPoint("TOPLEFT")
    row.icon:SetTexture("Interface\\Icons\\" .. definitions[key].icon)
    row.icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    row.__sary_partyAbility = true -- same tracked-ability text policy as Aesa/OmniBar
    if square then
        row.tremorView = SarychUI.TremorIcon:Create(row, row.icon)
        row.shade, row.edge = row.tremorView.shade, row.tremorView.edge
        row.procBorder, row.text = row.tremorView.procBorder, row.tremorView.text
        frame.icons[index] = row
        return row
    else
        row.cooldown = CreateFrame("Cooldown", nil, row, "CooldownFrameTemplate")
        row.cooldown:SetAllPoints(row.icon)
        row.cooldown:SetReverse(false)
        row.cooldown:SetDrawEdge(true)
        row.cooldown.noCooldownCount = true
        row.cooldown.noOCC = true
    end
    row.overlay = CreateFrame("Frame", nil, row)
    row.overlay:SetAllPoints(row)
    row.overlay:SetFrameLevel((row.cooldown or row):GetFrameLevel() + 2)
    -- Native arena castbar text style, shared with the Shadow Sight bars.
    row.text = row.overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.text:SetJustifyH("RIGHT")
    row.bar = CreateFrame("StatusBar", nil, row)
    row.bar:SetSize(200, 24)
    row.bar:SetPoint("LEFT", row.icon, "RIGHT", 0, 0)
    local barPath = [[Interface\TargetingFrame\UI-StatusBar]]
    row.bar:SetStatusBarTexture(barPath)
    -- CastingBarFrameTemplate / CastingBarFrame.lua defaults.
    row.bar:SetStatusBarColor(1, 0.7, 0)
    row.barBackground = row.bar:CreateTexture(nil, "BACKGROUND")
    row.barBackground:SetAllPoints(row.bar)
    row.barBackground:SetTexture(0, 0, 0, 0.5)
    row.bar:SetFrameLevel(row:GetFrameLevel() + 1)
    row.overlay:SetFrameLevel(row.bar:GetFrameLevel() + 2)
    row.bar:Hide()
    row.label = row.overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.label:SetPoint("LEFT", row.bar, "LEFT", 3, 0)
    row.label:SetWidth(138)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row.label:SetText(GetSpellInfo(34709) or SarychUI:T("ui.arena.timer_eyes"))
    row.label:SetHeight(24)
    row.labelMeasure = row.overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.labelMeasure:Hide()
    row.labelFit = { text = row.label, labelMeasure = row.labelMeasure }
    row.label:Hide()
    row.spark = row.bar:CreateTexture(nil, "OVERLAY")
    row.spark:SetTexture([[Interface\CastingBar\UI-CastingBar-Spark]])
    row.spark:SetBlendMode("ADD")
    row.spark:SetSize(24, 46)
    frame.icons[index] = row
    return row
end
local function FadePulse(flash)
    local remaining = flash.endsAt - GetTime()
    if remaining <= 0 then flash:Hide()
    else flash:SetAlpha(0.8 * remaining / FLASH_DURATION) end
end

local function DrawPulse(row, pulse, now)
    local flash = row.pulseFlash
    if not pulse or now < pulse or now >= pulse + FLASH_DURATION then
        if flash then flash:Hide() end
        return
    end
    if not flash then
        flash = CreateFrame("Frame", nil, row)
        flash:SetFrameLevel((row.cooldown or row):GetFrameLevel() + 3)
        flash:SetAllPoints(row.icon)
        flash:EnableMouse(false)
        local white = flash:CreateTexture(nil, "OVERLAY")
        white:SetAllPoints(flash)
        white:SetTexture(1, 1, 1)
        flash:SetScript("OnUpdate", FadePulse)
        row.pulseFlash = flash
    end
    flash.endsAt = pulse + FLASH_DURATION
    flash:Show()
    FadePulse(flash)
end

local function DrawIcon(frame, key, index, start, duration, now, texture, flashOnPulse, pulseTime)
    local row = EnsureIcon(frame, key, index)
    if key ~= "eyes" then
        if texture and row.mapTexture ~= texture then
            row.icon:SetTexture("Interface\\Icons\\" .. texture)
            row.mapTexture = texture
        end
        if key == "mechanics" and now >= start + duration then
            -- A one-shot countdown ends here. Keep only the icon for the fade.
            SarychUI.TremorIcon:Hide(row.tremorView)
        else
            local phase = SarychUI.TremorIcon:Draw(row.tremorView, start, now, "arena", duration)
            if key == "tremor" then pulseTime = phase end
        end
        DrawPulse(row, flashOnPulse and pulseTime, now)
        row:Show()
        return
    end
    local left = math.max(0, start + duration - now)
    local cfg = DB().eyes
    local bars = key == "eyes" and cfg.display == "bars"
    local size = bars and NATIVE_BAR_HEIGHT or 24
    local iconSize = bars and NATIVE_ICON_SIZE or size
    row.icon:SetSize(iconSize, iconSize)
    row:SetHeight(iconSize)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -(index - 1) * (iconSize + (bars and NATIVE_BAR_GAP or 4)))
    row.text:ClearAllPoints()
    if bars then
        row:SetWidth(cfg.barWidth + iconSize + NATIVE_ICON_GAP)
        row.bar:ClearAllPoints()
        row.bar:SetPoint("LEFT", row.icon, "RIGHT", NATIVE_ICON_GAP, 0)
        row.icon:SetTexCoord(0, 1, 0, 1)
        row.label:ClearAllPoints()
        row.label:SetPoint("TOPLEFT", row.bar, "TOPLEFT", 3, 2)
        row.label:SetJustifyH("LEFT")
        row.bar:SetSize(cfg.barWidth, size)
        row.spark:SetSize(32, 32)
        row.text:SetPoint("TOPRIGHT", row.bar, "TOPRIGHT", -2, 2)
        row.text:SetHeight(0)
        row.bar:SetMinMaxValues(0, duration)
        row.bar:SetValue(left)
        row.spark:ClearAllPoints()
        row.spark:SetPoint("CENTER", row.bar, "LEFT", cfg.barWidth * math.min(1, left / duration), 0)
        if left > 0 then row.spark:Show() else row.spark:Hide() end
        row.bar:Show()
        row.label:Show()
    else
        row:SetWidth(80)
        row.text:SetPoint("LEFT", row.icon, "RIGHT", 0, 0)
        row.icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
        row.text:SetHeight(0)
        if row.bar then row.bar:Hide(); row.label:Hide() end
    end
    DrawPulse(row, not bars and cfg.flashOnPulse and (pulseTime or start + duration), now)
    if row.start ~= start or row.duration ~= duration then
        CooldownFrame_SetTimer(row.cooldown, start, duration, 1)
        row.start, row.duration = start, duration
    end
    if row.cooldown and left <= 0 then row.cooldown:Hide() end
    local cc = SarychUI.modules.cc
    if row.timerBars ~= bars then
        row.text:SetFontObject(bars and GameFontHighlightSmall or GameFontHighlight)
        row.text._ccSize = nil
        row.timerBars = bars
    end
    if left > 0 and cc and cc.UpdateTimerText then
        cc:UpdateTimerText(row.text, left, duration, row, true, timerTextOptions, iconSize)
    else row.text:Hide() end
    if bars then
        -- Measure after CC has formatted/hidden this frame's current value.
        -- Reserve only the actual timer width plus a small gap and edge insets.
        local timerWidth = row.text:IsShown() and row.text:GetStringWidth() or 0
        local labelWidth = math.max(1, cfg.barWidth - 3 - 2 - timerWidth - (timerWidth > 0 and 4 or 0))
        row.label:SetWidth(labelWidth)
        row.label:SetHeight(16)
        local tracker = SarychUI.extensions and SarychUI.extensions.party_abilities
        local views = tracker and tracker.Standalone
        if views then
            views:FitBarLabel(row.labelFit, GetSpellInfo(34709) or SarychUI:T("ui.arena.timer_eyes"), labelWidth)
        end
    end
    row:Show()
end
function timers:Update()
    local cfg, db = DB()
    local now = GetTime()
    local inArena = InArena()
    for key, frame in pairs(self.frames) do
        local count = 0
        local moving = SarychUI.DragMode and SarychUI.DragMode:IsPositionEditorOpen(FrameID(key))
        if db.enabled and cfg[key].enabled then
            local testStart = self.testing and self.testing[key]
            local preview = (testStart or moving) and not inArena
            if key == "mechanics" then
                if preview or inArena then
                    local flash = cfg.mechanics.flashOnPulse
                    local start, duration, texture, pulse = MechanicPhase(self, now, preview, testStart, flash)
                    if start then
                        DrawIcon(frame, key, 1, start, duration, now, texture, flash, pulse)
                        count = 1
                    end
                end
            elseif preview then
                if key == "tremor" then
                    DrawIcon(frame, key, 1, now - now % 3, 3, now, nil, cfg.tremor.flashOnPulse)
                    count = 1
                else
                    local start1 = now - now % 30
                    DrawIcon(frame, key, 1, start1, 30, now, nil, nil, start1 > (testStart or 0) and start1)
                    count = 1
                    if (now - (testStart or now)) % 45 >= 5 then
                        local start2 = now - now % 45
                        DrawIcon(frame, key, 2, start2, 45, now, nil, nil, start2 > (testStart or 0) and start2)
                        count = 2
                    end
                end
            elseif inArena then
                if key == "tremor" then
                    local guids = {}
                    for guid, totem in pairs(self.totems) do
                        if now >= totem.expires then self.totems[guid] = nil
                        elseif totem.hostile then guids[#guids + 1] = guid end
                    end
                    table.sort(guids)
                    for _, guid in ipairs(guids) do
                        local totem = self.totems[guid]
                        count = count + 1
                        DrawIcon(frame, key, count, totem.start, 3, now, nil, cfg.tremor.flashOnPulse)
                    end
                elseif self.eyes[1] or self.eyes[2] then
                    local fade = cfg.eyes.display == "icons" and cfg.eyes.flashOnPulse and FLASH_DURATION or 0
                    for i = 1, 2 do
                        local finish = self.eyes[i]
                        if finish and finish + fade > now and (not self.initialEyes or i == 1) then
                            local duration = self.eyeDurations and self.eyeDurations[i] or 91
                            count = count + 1
                            DrawIcon(frame, key, count, finish - duration, duration, now)
                        end
                    end
                end
            end
        end
        for i, row in ipairs(frame.icons) do if i > count then row:Hide() end end
        if count > 0 then
            frame:SetSize(key ~= "eyes" and count * 40 - 4 or (cfg.eyes.display == "bars" and cfg.eyes.barWidth + NATIVE_ICON_SIZE + NATIVE_ICON_GAP or 80),
                key ~= "eyes" and 36 or (cfg.eyes.display == "bars" and 2 * NATIVE_ICON_SIZE + NATIVE_BAR_GAP or 52))
            if key == "eyes" and count == 1 then
                local row = frame.icons[1]
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -(frame:GetHeight() - row:GetHeight()) / 2)
            end
            frame:Show()
        else frame:Hide() end
    end
end
function timers:EnsureFrame(key)
    local frame = self.frames[key]
    if frame then return frame end
    frame = CreateFrame("Frame", "SarychUIArenaTimer_" .. key, UIParent)
    frame:SetSize(key ~= "eyes" and 36 or 80, key ~= "eyes" and 36 or 52)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame.icons = {}
    self.frames[key] = frame
    return frame
end
function timers:Refresh()
    if self.stopping then return end
    local cfg, db = DB()
    if not db.enabled then self:Disable(); return end
    SarychUI.TremorTicks:SetConsumer("arena", cfg.tremor.enabled)
    local active = AnyEnabled(cfg)
    if self.testing then
        for key in pairs(self.testing) do
            if not cfg[key].enabled then self.testing[key] = nil end
        end
        if not next(self.testing) then self.testing = nil end
    end
    for key, def in pairs(definitions) do
        if cfg[key].enabled then
            local frame = self:EnsureFrame(key)
            local scale = key == "eyes" and cfg[key].display == "bars" and 1 or cfg[key].scale
            frame:SetScale(scale)
            local drag = SarychUI.DragMode
            if drag and SarychUI.PositionDragPanel then
                drag:RegisterPositionEditor(FrameID(key), frame, {
                    title = def.title, getConfig = function() return DB()[key] end,
                    defaultX = def.x, defaultY = def.y, defaultA = "LEFT", defaultR = "CENTER",
                    onApply = function() timers:Refresh() end,
                }, { dragPoint = "LEFT" })
                drag:SetFrameScale(FrameID(key), scale)
            end
            if not drag or not drag:IsPositionEditorOpen(FrameID(key)) then
                frame:ClearAllPoints()
                frame:SetPoint(cfg[key].point, UIParent, cfg[key].relativePoint, cfg[key].x, cfg[key].y)
            end
        else
            CloseMover(key)
            if self.frames[key] then self.frames[key]:Hide() end
            if SarychUI.DragMode then SarychUI.DragMode:UnregisterFrame(FrameID(key)) end
        end
    end
    if not self.watcher then
        self.watcher = CreateFrame("Frame")
        self.watcher:SetScript("OnEvent", function(_, event, ...) timers:Event(event, ...) end)
        local elapsedTotal = 0
        self.watcher:SetScript("OnUpdate", function(_, elapsed)
            elapsedTotal = elapsedTotal + elapsed
            if elapsedTotal >= 0.05 then elapsedTotal = 0; timers:Update() end
        end)
    end
    self.watcher:UnregisterAllEvents()
    if active then
        for _, event in ipairs({"PLAYER_ENTERING_WORLD", "COMBAT_LOG_EVENT_UNFILTERED",
            "CHAT_MSG_BG_SYSTEM_NEUTRAL", "CHAT_MSG_RAID_BOSS_EMOTE"}) do self.watcher:RegisterEvent(event) end
        self.watcher:Show()
    else self.watcher:Hide(); self:ClearMatch() end
    self:Update()
end
function timers:StopTestMode()
    self.testing = nil
    self:Update()
end
function timers:Disable()
    SarychUI.TremorTicks:SetConsumer("arena", false)
    self.stopping = true
    self.testing = nil
    if self.watcher then self.watcher:UnregisterAllEvents(); self.watcher:Hide() end
    for key, frame in pairs(self.frames) do
        CloseMover(key)
        if SarychUI.DragMode then SarychUI.DragMode:UnregisterFrame(FrameID(key)) end
        frame:Hide()
    end
    self:ClearMatch()
    self.stopping = nil
end
function timers:SetCoordinate(key, axis, value)
    local cfg = DB()[key]
    cfg[axis] = value
    local panel = SarychUI.PositionDragPanel
    if panel and panel:SyncDraftIfOpen(FrameID(key), cfg.x, cfg.y, cfg.point, cfg.relativePoint) then return end
    self:Refresh()
end
function timers:GetOptions()
    local function Notify()
        timers:Refresh()
        SarychUI:NotifySarychUIOptionsChange()
    end
    local function TestAction(key)
        local function Disabled() return InArena() or not DB()[key].enabled end
        return { type = "execute", name = "", disabled = Disabled,
            suiTestActive = function() return timers.testing and timers.testing[key] ~= nil or false end,
            func = function()
                if Disabled() then return end
                local tests = timers.testing or {}
                if tests[key] then tests[key] = nil else tests[key] = GetTime() end
                timers.testing = next(tests) and tests or nil
                Notify()
            end }
    end
    local args = {}
    for index, key in ipairs({"tremor", "eyes", "mechanics"}) do
        local def = definitions[key]
        args[key] = { type = "group", name = def.title, inline = true, order = index, suiTabBarExtra = TestAction(key), args = {
            enabled = { type = "toggle", name = "ui.enable_a54eaf37", order = 1,
                get = function() return DB()[key].enabled end,
                set = function(_, value) DB()[key].enabled = value; Notify() end },
            flashOnPulse = { type = "toggle",
                name = key == "tremor" and "ui.arena.tremor_flash" or "ui.arena.timer_flash",
                order = 0.75, width = "full", suiFullRow = true,
                hidden = function() return key == "eyes" and DB().eyes.display ~= "icons" end,
                get = function() return DB()[key].flashOnPulse == true end,
                set = function(_, value) DB()[key].flashOnPulse = value; Notify() end },
                    display = key == "eyes" and { type = "select", name = "ui.display_205c4b9e",
                        order = 1.5, width = "full", suiFullRow = true,
                        hidden = function() return not DB().eyes.enabled end,
                        values = { icons = "ui.arena.timer_icons", bars = "ui.arena.timer_bars", __order = {"icons", "bars"} },
                        get = function() return DB().eyes.display end,
                        set = function(_, value)
                            if value ~= "icons" and value ~= "bars" then return end
                            DB().eyes.display = value
                            Notify()
                        end } or nil,
            position = { type = "group", name = "", inline = true, order = 2, suiTwoCol = true,
                hidden = function() return not DB()[key].enabled end, args = {
                    x = { type = "range", name = "ui.x_offset_0b923c73", order = 1,
                        min = -2000, max = 2000, step = 1,
                        get = function() return DB()[key].x end,
                        set = function(_, value) timers:SetCoordinate(key, "x", value) end },
                    y = { type = "range", name = "ui.y_offset_f7f3fdd7", order = 2,
                        min = -2000, max = 2000, step = 1,
                        get = function() return DB()[key].y end,
                        set = function(_, value) timers:SetCoordinate(key, "y", value) end },
                    move = { type = "execute", order = 3, width = "full", suiFullRow = true,
                        disabled = InArena,
                        name = function()
                            return SarychUI:T(SarychUI.DragMode:IsPositionEditorOpen(FrameID(key))
                                and "ui.options_76e4992833" or "ui.options_0510004a87")
                        end,
                        func = function()
                            if InArena() then return end
                            timers:Refresh()
                            SarychUI.DragMode:TogglePositionEditor(FrameID(key))
                            timers:Update()
                            SarychUI:NotifySarychUIOptionsChange()
                        end,
                        suiResetDefaults = function()
                            CloseMover(key)
                            local cfg = DB()[key]
                            cfg.point, cfg.relativePoint, cfg.x, cfg.y = "LEFT", "CENTER", def.x, def.y
                            SarychUI.DragMode:SetFramePosition(FrameID(key), cfg.point, cfg.relativePoint, cfg.x, cfg.y)
                            Notify()
                        end },
                    scale = { type = "range", name = "ui.frame_scale_6bfd4954", order = 4, width = "full", suiFullRow = true,
                        hidden = function() return key == "eyes" and DB().eyes.display == "bars" end,
                        min = 0.5, max = 3, step = 0.05,
                        get = function() return DB()[key].scale end,
                        set = function(_, value) DB()[key].scale = value; timers:Refresh() end },
                } },
        } }
        if key == "eyes" then
            local fields = {
                {"barWidth", "ui.arena.timer_bar_width", 80, 400},
            }
            for i, field in ipairs(fields) do
                local setting = field[1]
                args[key].args.position.args[setting] = {
                    type = "range", name = field[2], order = 3.5 + i / 10,
                    min = field[3], max = field[4], step = 1,
                    width = "full", suiFullRow = true,
                    hidden = function() return DB().eyes.display ~= "bars" end,
                    get = function() return DB().eyes[setting] end,
                    set = function(_, value) DB().eyes[setting] = value; timers:Refresh() end,
                }
            end
        end
    end
    return { type = "group", name = "ui.arena.timers", inline = true, order = 1.5, args = args }
end
