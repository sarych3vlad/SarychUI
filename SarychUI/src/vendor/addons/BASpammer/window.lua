-- BASpammer uses the same chrome and controls as the options window.
local SUI = SarychUI
local W, T, Chrome = SUI.OptionsWidgets, SUI.OptionsTheme, SUI.WindowChrome
local C = T.colors
local function Place(item, x, y, width, height)
    item:SetPoint("TOPLEFT", x, -y)
    if width then item:SetWidth(width) end
    if height then item:SetHeight(height) end
    return item
end

local function Label(parent, text, x, y, color, font)
    local fs = parent:CreateFontString(nil, "OVERLAY", font or T.fonts.normal)
    T:SetTextColor(fs, color)
    fs:SetText(text)
    return Place(fs, x, y)
end

local function Header(frame, name, owner)
    local band = CreateFrame("Frame", nil, frame)
    band:SetPoint("TOPLEFT")
    band:SetPoint("TOPRIGHT")
    Chrome:ApplyDarkHeader(band)
    local title = Label(band, name, 8, 3, "title", T.fonts.title)
    local close = CreateFrame("Button", nil, band)
    Chrome:ApplyCloseButton(close)
    close:SetPoint("RIGHT")
    close:SetScript("OnClick", function() (owner or frame):Hide() end)
    return band, title
end

local function Movable(frame, handle, x, y)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    handle:EnableMouse(true)
    handle:RegisterForDrag("LeftButton")
    handle:SetScript("OnDragStart", function() frame:StartMoving() end)
    handle:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        BASpammerDB[x], BASpammerDB[y] = frame:GetLeft(), frame:GetTop()
    end)
end

local function Position(frame, x, y)
    frame:ClearAllPoints()
    if x and y then frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    else frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0) end
end

local function Input(parent, x, y, width, height, limit, surface)
    local field = Place(CreateFrame("EditBox", nil, parent), x, y, width, height)
    surface = surface or field
    field:SetAutoFocus(false)
    field:SetFontObject(T.fonts.normal)
    field:SetTextInsets(6, 6, 0, 0)
    if field.SetMaxBytes then field:SetMaxBytes(limit) else field:SetMaxLetters(limit) end
    local function ClearFocus(self) self:ClearFocus() end
    field:SetScript("OnEscapePressed", ClearFocus)
    field:SetScript("OnEnterPressed", ClearFocus)
    field:SetScript("OnEditFocusGained", function() T:ApplyFlat(surface, C.inputBg, C.accent) end)
    field:SetScript("OnEditFocusLost", function() T:ApplyFlat(surface, C.inputBg, C.borderSoft) end)
    T:ApplyFlat(surface, C.inputBg, C.borderSoft)
    return field
end

-- Textures belong only to the editor. Profiles, exports and chat use {rt1}...{rt8}.
local markerIcons, markerTags = {}, {}
local messageLimit, editorLimit = 255, 255
for n = 1, 8 do
    local tag = "{rt"..n.."}"
    local prefix = ICON_LIST and ICON_LIST[n] or ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_"..n..":")
    local icon = prefix.."0|t"
    markerIcons[tostring(n)], markerTags[icon] = icon, tag
    editorLimit = math.max(editorLimit, math.floor(messageLimit / #tag) * #icon)
end

local function MessageText(display)
    return (display:gsub("|T.-|t", markerTags))
end

local function DisplayText(text, cursor)
    local offset = 0
    local display = text:gsub("(){[rR][tT]([1-8])}", function(pos, index)
        local icon = markerIcons[index]
        if cursor and cursor >= pos then
            -- EditBox offsets are zero-based byte positions, including texture escapes.
            offset = offset + #icon - math.min(5, cursor - pos + 1)
        end
        return icon
    end)
    return display, cursor and (cursor + offset)
end

local function MessageEditor(panel)
    local scroll = Place(CreateFrame("ScrollFrame", nil, panel), 8, 106, 268, 78)
    -- A multiline EditBox shrinks to its text. Keep the border on the full viewport.
    local field = Input(scroll, 0, 0, 268, 78, editorLimit, scroll)
    panel.editor = scroll
    field:SetMultiLine(true)
    field:SetJustifyH("LEFT")
    field:SetJustifyV("TOP")
    field:SetTextInsets(6, 6, 5, 5)
    field:SetScript("OnCursorChanged", function(_, _, y, _, height)
        local top = scroll:GetVerticalScroll()
        if -y < top then scroll:SetVerticalScroll(math.max(0,-y))
        elseif -y + height > top + 74 then scroll:SetVerticalScroll(-y + height - 74) end
    end)
    scroll:SetScrollChild(field)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScrollRange(), self:GetVerticalScroll() - delta*16)))
    end)
    scroll:EnableMouse(true)
    local function Click(area, button)
        if panel.locked then return end
        if button == "RightButton" then panel.marker.btn:Click()
        elseif button == "LeftButton" then
            field:SetFocus()
            if area == scroll then field:SetCursorPosition(#field:GetText()) end
        end
    end
    scroll:SetScript("OnMouseDown", Click)
    field:SetScript("OnMouseDown", Click)
    return field
end

local function Dialog(ba, title, initial, accept)
    local box = ba.dialog
    if not box then
        box = CreateFrame("Frame", nil, ba.window)
        ba.dialog = box
        box:SetAllPoints(ba.window)
        box:SetFrameLevel(ba.window:GetFrameLevel()+40)
        box:EnableMouse(true)
        T:ApplyFlat(box, C.dropdownBg, C.border)
        local card = CreateFrame("Frame", nil, box)
        card:SetPoint("CENTER")
        card:SetSize(284, 104)
        T:ApplyFlat(card, C.dialogBg, C.border)
        local _, titleText = Header(card, "", box)
        box.title = titleText
        box.input = Input(card, 10, 32, 264, 24, 12000)
        box.action = Place(W:Button(card, "", function() box:Confirm() end), 154, 68, 120)
        function box:Confirm()
            if not self.accept or self.accept(self.input:GetText()) then self:Hide() end
        end
        box.input:SetScript("OnEscapePressed", function() box:Hide() end)
        box.input:SetScript("OnEnterPressed", function() box:Confirm() end)
        box:SetScript("OnHide", function() box.input:ClearFocus(); box.accept = nil end)
    end
    box.title:SetText(title)
    box.accept = accept
    box.action.label:SetText(accept and "Применить" or "Закрыть")
    box:Show()
    box.input:SetText(initial or "")
    box.input:SetFocus()
    box.input:HighlightText()
end

local function Markers()
    local values = {__order={}}
    for n=1,8 do
        local key = "{rt"..n.."}"
        values.__order[n] = key
        values[key] = markerIcons[tostring(n)].." "..(_G["RAID_TARGET_"..n] or n)
    end
    return values
end

local function Insert(panel, text)
    if panel.locked or not panel:IsVisible() or not text then return end
    if #MessageText(panel.text:GetText()) + #text > messageLimit then return SUI:Print("BASpammer - Ссылка не помещается в сообщение.") end
    if not panel.text:HasFocus() then panel.text:SetFocus() end
    panel.text:Insert((DisplayText(text)))
end

-- Blizzard uses Shift-click to toggle tracking when no chat edit box is active.
-- Capture only the hovered journal row while the message editor owns keyboard focus.
local function JournalRow(frame)
    local quests = QuestLogScrollFrame and QuestLogScrollFrame.buttons
    local achievements = AchievementFrameAchievementsContainer and AchievementFrameAchievementsContainer.buttons
    local summary = AchievementFrameSummaryAchievements and AchievementFrameSummaryAchievements.buttons
    while frame and frame ~= UIParent do
        if quests then
            for _, row in ipairs(quests) do
                if row == frame and not row.isHeader then return row, true end
            end
        end
        if achievements then
            for _, row in ipairs(achievements) do
                if row == frame and row.id then return row, false end
            end
        end
        if summary then
            for _, row in ipairs(summary) do
                if row == frame then return row, false end
            end
        end
        local name = frame:GetName() or ""
        if name:match("^AchievementFrameSummaryAchievements?%w*%d+$")
            or name:match("^AchievementFrameAchievementsContainerButton%d+$") then
            return frame, false
        end
        frame = frame:GetParent()
    end
end

local function BindJournalLinks(ba)
    local hit = CreateFrame("Button", nil, UIParent)
    hit:Hide()
    hit:SetFrameStrata("FULLSCREEN_DIALOG")
    hit:RegisterForClicks("LeftButtonDown")
    local panel, target, quest
    local lastLink, lastTime
    local function Active()
        if not BASpammerEnabled or not ba.window:IsVisible() then return end
        if ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then return end
        if panel and panel:IsVisible() and not panel.locked and panel.text:HasFocus() then return panel end
    end
    local function Link(text)
        local editor = Active()
        if not editor or not text then return end
        local now = GetTime()
        if lastLink == text and lastTime == now then return end
        lastLink, lastTime = text, now
        Insert(editor, text)
    end
    hooksecurefunc("ChatEdit_InsertLink", Link)

    -- The achievement UI is load-on-demand. Handle clicks that land before
    -- the hover button is positioned, including the summary's recent rows.
    local function Achievement(row, ignoreModifiers)
        if ignoreModifiers == true or not IsShiftKeyDown() or not Active() then return end
        local id = row.id or row.achievementID or (row.GetID and row:GetID())
        if id and id > 0 then Link(GetAchievementLink(id)) end
    end
    local hooked = {}
    local function BindAchievements()
        for _, name in ipairs({"AchievementButton_OnClick", "AchievementFrameSummaryAchievement_OnClick"}) do
            if not hooked[name] and type(_G[name]) == "function" then
                hooksecurefunc(name, Achievement)
                hooked[name] = true
            end
        end
    end
    BindAchievements()
    local function Clear()
        hit:Hide()
        hit:ClearAllPoints()
        target = nil
    end
    local function Ready()
        return IsShiftKeyDown() and Active()
    end
    local function Hover()
        if not Ready() then
            if target then Clear() end
            return
        end
        local focus = GetMouseFocus()
        if focus == hit and target and target:IsVisible() then return end
        local row, isQuest = JournalRow(focus)
        if row ~= target then
            Clear()
            if row then
                target, quest = row, isQuest
                hit:SetAllPoints(row)
                hit:Show()
            end
        end
    end
    hit:SetScript("OnClick", function()
        if not Ready() or not target or not target:IsVisible() then return end
        local row = JournalRow(target)
        if row ~= target then return end
        if quest then Link(GetQuestLink(row:GetID())) else Achievement(row) end
    end)
    local function Release()
        if panel then panel.text:SetScript("OnUpdate", nil) end
        panel, lastLink, lastTime = nil, nil, nil
        ba.window:SetScript("OnUpdate", nil)
        Clear()
    end
    ba.window:HookScript("OnHide", Release)
    ba.window:SetScript("OnEvent", function(self, _, addon)
        if addon == "Blizzard_AchievementUI" then
            BindAchievements()
            self:UnregisterEvent("ADDON_LOADED")
        end
    end)
    if not hooked.AchievementButton_OnClick or not hooked.AchievementFrameSummaryAchievement_OnClick then
        ba.window:RegisterEvent("ADDON_LOADED")
    end
    -- Edit boxes may consume MODIFIER_STATE_CHANGED. Read Shift directly while editing.
    for _, p in ipairs(ba.panels) do
        local editor = p
        editor.text:HookScript("OnEditFocusGained", function(field)
            panel = editor
            Chrome:WatchOutsideClick(field, editor.editor, IsShiftKeyDown)
            ba.window:SetScript("OnUpdate", Hover)
            Hover()
        end)
        editor.text:HookScript("OnEditFocusLost", function()
            if panel == editor then Release() end
        end)
    end
    ba.window:HookScript("OnMouseDown", function()
        if panel then panel.text:ClearFocus() end
        for _, editor in ipairs(ba.panels) do
            if editor.interval:HasFocus() then editor.interval:ClearFocus() end
        end
    end)
end

local function Column(ba, i)
    local p = Place(CreateFrame("Frame", nil, ba.window), 8 + (i-1)*292, 28, 284, 254)
    T:ApplyFlat(p, C.panelBg, C.borderSoft)
    Label(p, "Канал "..i, 8, 8, "accent")
    p.state = Label(p, "", 114, 8, "textDim")
    p.state:SetWidth(162)
    p.state:SetJustifyH("RIGHT")
    p.channel = Place(W:Dropdown(p, "", function() return ba:Channels() end,
        function() return ba.slots[i].Channel end, function(value) ba.slots[i].Channel = value end), 8, 26, 268)
    p.pattern = Place(W:Dropdown(p, "", function()
        local map = {__order={}}
        for n=1,ba.limit do
            map.__order[n] = n
            local text = ba:Source(i).Pattern[n]
            local label = "Шаблон "..n
            map[n] = text ~= "Пусто" and text ~= "" and "|cffffd100"..label.."|r" or label
        end
        return map
    end, function() return ba:Source(i).CheckedPattern end,
    function(value) ba.slots[i].CheckedPattern = value; ba:Refresh() end), 8, 54, 132)
    p.export = Place(W:Button(p, "Экспорт", function()
        Dialog(ba, "Экспорт (Ctrl+C)", ba:Export(i))
    end), 144, 54, 64, 22)
    p.import = Place(W:Button(p, "Импорт", function()
        Dialog(ba, "Импорт "..i.." (Ctrl+V)", "", function(value)
            local ok, done = pcall(ba.Import, ba, i, value)
            if ok and done then return true end
            SUI:Print("BASpammer - Проверьте код шаблонов и его формат.")
        end)
    end), 212, 54, 64, 22)
    Label(p, "Сообщение", 8, 86)
    p.count = Label(p, "", 148, 86, "textDim")
    p.count:SetWidth(128)
    p.count:SetJustifyH("RIGHT")
    p.text = MessageEditor(p)
    local function ShowText(display, cursor)
        p.sync = true
        p.text:SetText(display)
        p.text:SetCursorPosition(cursor or 0)
        p.sync = false
    end
    local function Count(text)
        p.count:SetText(#text.." / "..messageLimit)
        T:SetTextColor(p.count, #text > messageLimit and "accent" or "textDim")
    end
    p.text:SetScript("OnTextChanged", function(field)
        if p.sync then return end
        local text = field:GetText()
        local display, cursor = DisplayText(text:gsub("[%c]", " "), field:GetCursorPosition() or #text)
        local clean = MessageText(display)
        if p.locked or #clean > messageLimit then
            local previous = DisplayText(ba:Message(i))
            ShowText(previous, math.min(field:GetCursorPosition() or #previous, #previous))
            return
        end
        if text ~= display then ShowText(display, cursor) end
        local db = ba.slots[i]
        db.Pattern[db.CheckedPattern] = clean
        Count(clean)
        p.pattern:Refresh()
        if i == 1 and ba.db.sharedText then ba.panels[2]:SyncMessage() end
    end)
    p.marker = Place(W:Dropdown(p, "", Markers, function() end,
        function(value) Insert(p, value) end, "Метка"), 8, 190, 268)
    Label(p, "Интервал, сек.", 8, 229)
    p.interval = Input(p, 102, 222, 52, 23, 5)
    p.interval:SetNumeric(true)
    p.interval:HookScript("OnEditFocusGained", function(field)
        Chrome:WatchOutsideClick(field)
    end)
    p.interval:SetScript("OnHide", function(field)
        if field:HasFocus() then field:ClearFocus() end
    end)
    p.interval:HookScript("OnEditFocusLost", function(field)
        field:SetScript("OnUpdate", nil)
        local db = ba.slots[i]
        db.Interval = ba:NormalizeInterval(field:GetText(), db.Interval)
        field:SetText(tostring(db.Interval))
    end)
    p.action = Place(W:Button(p, "", function()
        p.interval:ClearFocus()
        if ba:Running(i) then ba:Stop(i) else ba:Start(i) end
    end), 166, 222, 110)

    function p:SyncMessage()
        local text = ba:Message(i)
        ShowText(DisplayText(text))
        self.editor:SetVerticalScroll(0)
        Count(text)
        self.pattern:Refresh()
    end
    function p:Refresh()
        local active, linked = ba:Running(i), i==2 and ba.db.sharedText
        self.locked = active or linked or (i==1 and ba.db.sharedText and ba:Running(2))
        self.channel:SetDisabled(active)
        self.interval:EnableMouse(not active)
        self.interval:SetAlpha(active and 0.5 or 1)
        if not self.interval:HasFocus() then self.interval:SetText(tostring(ba.slots[i].Interval)) end
        self.text:ClearFocus()
        self.text:EnableMouse(not self.locked)
        self.text:SetAlpha(linked and 0.65 or 1)
        self.pattern:SetDisabled(self.locked)
        self.import:SetDisabled(self.locked)
        self.export:SetDisabled(linked)
        self.marker:SetDisabled(self.locked)
        self:SyncMessage()
        self.action.label:SetText(active and "Остановить" or "Запустить")
        T:SetTextColor(self.action.label, active and "accent" or "text")
        if not active then self.state:SetText(linked and "Текст канала 1" or "Остановлено") end
        T:SetTextColor(self.state, active and "accent" or "textDim")
    end
    return p
end

local function Window(ba)
    local f = CreateFrame("Frame", "BASpammerSetting", UIParent)
    ba.window = f
    f:Hide()
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetSize(300, 290)
    f:EnableMouse(true)
    T:ApplyFlat(f, C.dialogBg, C.border)
    local band = Header(f,"BASpammer")
    Movable(f, band, "posx1", "posy1")
    ba.expand = W:Button(band, "Добавить канал", function()
        if ba:Running(2) then return end
        ba.expanded = not ba.expanded
        ba:Refresh()
    end)
    ba.expand:SetSize(116, 18)
    ba.expand:SetPoint("RIGHT", band, "RIGHT", -24, 0)
    Position(f, ba.db.posx1, ba.db.posy1)
    ba.panels = {Column(ba,1), Column(ba,2)}
    ba.shared = Place(W:Checkbox(f, "Один текст для обоих каналов",
        function() return ba.db.sharedText end,
        function(value) ba.db.sharedText = value; ba:Refresh() end), 12, 291, 294)
    ba.both = Place(W:Button(f, "Запустить оба", function()
        for _, p in ipairs(ba.panels) do p.interval:ClearFocus() end
        ba:Start()
    end, nil, nil, {color=C.accent}), 314, 290, 132)
    ba.stop = Place(W:Button(f, "Остановить все", function() ba:Stop() end), 452, 290, 132)
    f:SetScript("OnShow", function()
        ba.expanded = ba:Running(2)
        ba:Refresh()
    end)
    f:SetScript("OnHide", function()
        ba.expanded = false
        ba:Refresh()
        if ba.dialog then ba.dialog:Hide() end
        for _, p in ipairs(ba.panels) do p.text:ClearFocus(); p.interval:ClearFocus() end
    end)
    BindJournalLinks(ba)
    table.insert(UISpecialFrames, "BASpammerSetting")
end

function SUI.BuildBASpammerLauncher(ba)
    ba:SetSize(114,20)
    Movable(ba, ba, "posx", "posy")
    ba.launcher = ba:CreateFontString(nil, "OVERLAY", T.fonts.small)
    ba.launcher:SetPoint("CENTER")
    function ba:RestorePosition()
        Position(self, self.db.posx, self.db.posy)
        if self.window then Position(self.window, self.db.posx1, self.db.posy1) end
    end
    function ba:Countdown(jobs, now)
        for i,job in pairs(jobs) do
            local seconds = math.ceil(job.due - now)
            if job.seconds ~= seconds then
                self.panels[i].state:SetText("Отправка через "..seconds.." сек.")
                job.seconds = seconds
            end
        end
    end
    function ba:Refresh()
        local running = self:Running(1) or self:Running(2)
        local color = running and "|cff54d486" or "|cffe87570"
        local status = SUI:T(running and "ui.switch_on" or "ui.switch_off")
        self.launcher:SetText("BASpammer   "..color..status.."|r")
        if self.launcherTooltip and self.launcherTooltip:IsShown() then self:ShowLauncherTooltip() end
        if not self.window or not self.window:IsShown() then return end
        local dual = self.expanded or self:Running(2)
        self.window:SetSize(dual and 592 or 300, dual and 322 or 290)
        self.expand.label:SetText(dual and "Скрыть канал 2" or "Добавить канал")
        self.expand:SetDisabled(self:Running(2))
        if dual then
            self.panels[2]:Show()
            self.shared:Show()
            self.both:Show()
            self.stop:Show()
        else
            self.panels[2]:Hide()
            self.shared:Hide()
            self.both:Hide()
            self.stop:Hide()
        end
        self.shared:SetDisabled(running)
        self.both:SetDisabled(running)
        self.stop:SetDisabled(not running)
        for _, p in ipairs(self.panels) do p:Refresh() end
    end
    function ba:ToggleWindow()
        if not BASpammerEnabled then return end
        if not self.window then Window(self) end
        if self.window:IsShown() then self.window:Hide() else self.window:Show() end
    end
    ba:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then self:ToggleWindow() end
    end)
    function ba:ShowLauncherTooltip()
        local tip = self.launcherTooltip
        if not tip then
            tip = CreateFrame("GameTooltip", "SarychUIBASpammerTooltip", UIParent, "GameTooltipTemplate")
            tip:SetFrameStrata("TOOLTIP")
            tip:SetClampedToScreen(true)
            self.launcherTooltip = tip
        end
        tip:Hide()
        tip:SetOwner(self, "ANCHOR_NONE")
        tip:ClearAllPoints()
        tip:SetPoint("BOTTOM", self, "TOP", 0, 4)
        tip:ClearLines()
        tip:AddLine("BASpammer")
        local channels = self:Channels()
        for i, db in ipairs(self.slots) do
            if i == 2 and not (self.expanded or self:Running(2)) then break end
            local active = self:Running(i)
            local channel = channels[db.Channel] or SUI:T("ui.text_a9cd3794").." "..i
            local status = active and string.format(SECONDS_ABBR, db.Interval) or SUI:T("ui.switch_off")
            tip:AddDoubleLine(channel, status, 1, 1, 1, active and .33 or .91, active and .83 or .46, active and .53 or .44)
            if active then tip:AddLine(DisplayText(self:Message(i)), 1, 1, 1, true) end
        end
        tip:AddLine(" ")
        tip:AddDoubleLine(SUI:T("ui.options_d822ebb002"), SUI:T("ui.settings_985b5e0f"), 1, 1, 1)
        tip:AddDoubleLine(SUI:T("ui.options_ec888e59e5"), SUI:T("ui.arena.move"), 1, 1, 1)
        SarychUI_ChatDataTexts:ApplyTooltipStyle(tip, true)
        tip:Show()
    end
    local function HideLauncherTooltip(self)
        if self.launcherTooltip then self.launcherTooltip:Hide() end
    end
    ba:SetScript("OnEnter", ba.ShowLauncherTooltip)
    ba:SetScript("OnLeave", HideLauncherTooltip)
    ba:HookScript("OnHide", HideLauncherTooltip)
end
