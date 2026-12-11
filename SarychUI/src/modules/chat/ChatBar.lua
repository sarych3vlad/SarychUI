-- Channel letters owned by the chat module. No standalone ChatBar settings.
local Timer = select(2, ...).Compat.Timer
local module = SarychUI:GetModule("chat")
local Bar = { buttons = {}, enabled = false }
module.ChatBar = Bar

local types = { "SAY", "YELL", "PARTY", "RAID", "RAID_WARNING",
    "BATTLEGROUND", "GUILD", "OFFICER", "WHISPER", "EMOTE" }
local events = { "UPDATE_CHAT_COLOR", "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE",
    "PLAYER_GUILD_UPDATE", "UPDATE_CHAT_WINDOWS", "ZONE_CHANGED_NEW_AREA" }

local function Enabled(value)
    return value == true or value == 1
end

local function Settings()
    local profile = SarychUI.db and SarychUI.db.profile
    return profile and profile.modules and profile.modules.chat
end

local function Available(chatType)
    if chatType == "PARTY" then return UnitExists("party1") end
    if chatType == "RAID" then return GetNumRaidMembers() > 0 end
    if chatType == "RAID_WARNING" then
        return GetNumRaidMembers() > 0 and (IsRaidLeader() or IsRaidOfficer())
    end
    if chatType == "BATTLEGROUND" then return select(2, IsInInstance()) == "pvp" end
    if chatType == "GUILD" then return IsInGuild() end
    if chatType == "OFFICER" then return CanEditOfficerNote() end
    return true
end

local function OpenChannel(button)
    if not Bar.enabled then return end
    local command
    if button.channel then
        local id = GetChannelName(button.channel)
        if not id or id == 0 then return end
        command = "/" .. id
    else
        command = _G["SLASH_" .. button.chatType .. "1"]
        if not command then return end
    end
    ChatFrame_OpenChat(command .. " ", SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME)
end

-- Original ChatBar reveal: expand a logical width, opening opaque letters in
-- order. Keep the old 16px thresholds and spring speed, independent of hit boxes.
local function PaintLetters(finished)
    for i, button in ipairs(Bar.buttons) do
        button:SetAlpha(1)
        if i <= (Bar.count or 0) and (finished or Bar.revealWidth >= i * 16 + 18) then
            button:Show()
        else button:Hide() end
    end
end

local function FinishLetters()
    Bar.frame:SetScript("OnUpdate", nil)
    Bar.revealWidth = (Bar.count or 0) * 16 + 20
    Bar.velocity = 0
    PaintLetters(true)
end

local function UpdateLetters(_, elapsed)
    local target = Bar.count * 16 + 20
    -- Substeps preserve the original 60 FPS motion through a slow frame.
    local remaining = math.min(elapsed, 0.25)
    while remaining > 0 do
        if math.abs(target - Bar.revealWidth) < 2 then FinishLetters(); return end
        local step = math.min(remaining, 1 / 60)
        local desiredVelocity = 1.25 * (target - Bar.revealWidth)
        Bar.velocity = Bar.velocity + 3.75 * (desiredVelocity - Bar.velocity) * step
        Bar.revealWidth = Bar.revealWidth + Bar.velocity * step
        remaining = remaining - step
    end
    PaintLetters(false)
end

local function RevealLetters()
    if not Bar.count then return end
    Bar.revealWidth = Bar.revealWidth or 16
    Bar.velocity = Bar.velocity or 0
    if math.abs(Bar.count * 16 + 20 - Bar.revealWidth) < 2 then
        FinishLetters()
    else
        PaintLetters(false)
        Bar.frame:SetScript("OnUpdate", UpdateLetters)
    end
end

local function CreateBar()
    local frame = CreateFrame("Frame", "ChatBarFrame", UIParent)
    Bar.frame = frame
    frame:SetSize(20, 16)
    frame:Hide()
    frame:SetScript("OnShow", RevealLetters)
    frame:SetScript("OnHide", function()
        UIFrameFadeRemoveFrame(frame)
        FinishLetters()
        frame:SetAlpha(1)
        Bar.fading = false
    end)
    frame:SetScript("OnEvent", function() Bar:Refresh() end)
    -- Selecting a docked tab need not produce UPDATE_CHAT_WINDOWS.
    hooksecurefunc("FCF_SelectDockFrame", function()
        if Bar.enabled then Bar:Refresh() end
    end)
end

local function Button(index)
    local button = Bar.buttons[index]
    if button then return button end
    button = CreateFrame("Button", "ChatBarFrameButton" .. index, Bar.frame)
    Bar.buttons[index] = button
    button:SetSize(24, 24)
    button:SetPoint("LEFT", Bar.frame, "LEFT", 10 + (index - 1) * 24, 0)
    button:RegisterForClicks("LeftButtonDown")
    button:SetScript("OnClick", OpenChannel)
    button.Text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.Text:SetAllPoints(button)
    button.Text:SetJustifyH("CENTER")
    return button
end

function Bar:Refresh()
    if not self.enabled then return end
    local frame, count = self.frame, 0
    frame:ClearAllPoints()
    -- Follow the dock's stable primary window, like FCFDock_SetPrimary.
    -- The combat log's content top is lower to make room for its filters.
    local anchor = (GENERAL_CHAT_DOCK and GENERAL_CHAT_DOCK.primary) or DEFAULT_CHAT_FRAME
    frame:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 30)
    local function Add(chatType, text, channel)
        count = count + 1
        local button = Button(count)
        button.chatType, button.channel = chatType, channel
        button.Text:SetText(text)
        local color = ChatTypeInfo[channel and ("CHANNEL" .. channel) or chatType] or ChatTypeInfo.SAY
        button.Text:SetTextColor(color.r, color.g, color.b)
    end
    for _, chatType in ipairs(types) do
        if Available(chatType) then Add(chatType, _G["CHATBAR_" .. chatType .. "_ABRV"]) end
    end
    local channels = module:GetJoinedChannels()
    for i = 1, #channels, 2 do
        local name = module:GetChannelDisplayName(channels[i + 1])
        -- One UTF-8 character, independent of the client's locale.
        Add("CHANNEL", name:match("^[%z\1-\127\194-\244][\128-\191]*") or "?", channels[i])
    end
    self.count = count
    frame:SetWidth(count * 24 + 20)
    if frame:IsShown() then RevealLetters() end
    self:UpdateVisibility()
end

function Bar:UpdateVisibility()
    local frame = self.frame
    if not frame then return end
    local db = Settings()
    local visibility = _G.SarychUI_ChatVisibility
    if not self.enabled or not db or not Enabled(db.enabled)
        or (visibility and visibility.IsHidden()) then
        frame:Hide()
        return
    end
    local show = not Enabled(db.chatBarOnAlt) or self.introTimer
        or (SarychUI.AltMode and SarychUI.AltMode:IsAltPressed())
    if show then
        if self.fading then
            UIFrameFadeRemoveFrame(frame)
            self.fading = false
        end
        frame:SetAlpha(1)
        frame:Show()
    elseif not self.fading then
        frame:Hide()
    end
end

function Bar:Disable()
    self.enabled = false
    if self.introTimer then self.introTimer:Cancel(); self.introTimer = nil end
    if not self.frame then return end
    self.frame:UnregisterAllEvents()
    self.frame:Hide()
end

function Bar:ApplySettings()
    local db = Settings()
    if not db or not Enabled(db.enabled) or (db.chatBarEnabled ~= nil and not Enabled(db.chatBarEnabled)) then
        self:Disable()
        return
    end
    if not self.frame then CreateBar() end
    if not self.enabled then
        self.enabled = true
        for _, event in ipairs(events) do self.frame:RegisterEvent(event) end
        -- Preserve the brief introduction when the bar is enabled in Alt mode.
        if Enabled(db.chatBarOnAlt) then
            self.introTimer = Timer.NewTimer(7, function()
                self.introTimer = nil
                local current = Settings()
                if self.enabled and current and Enabled(current.chatBarOnAlt)
                    and not (SarychUI.AltMode and SarychUI.AltMode:IsAltPressed())
                    and self.frame:IsShown() then
                    self.fading = true
                    UIFrameFade(self.frame, { mode = "OUT", timeToFade = 0.5,
                        startAlpha = self.frame:GetAlpha(), endAlpha = 0,
                        finishedFunc = function()
                            self.fading = false
                            self:UpdateVisibility()
                        end })
                else
                    self:UpdateVisibility()
                end
            end)
        end
    end
    self:Refresh()
end
