local _, private = ...
local module = SarychUI.modules.cc
-- Runtime owned by cc; legacy tools profile keys are preserved.
local S = {}
local floor, max, min = math.floor, math.max, math.min

local format = string.format

local gsub, find, gmatch = string.gsub, string.find, string.gmatch

local GetTime = GetTime

local TIMERS_MODULE = "cc"

local function TimersDB()
	local modules = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
	return modules and modules[TIMERS_MODULE]
end
S.inviteCountdownFrame, S.inviteCountdownEventFrame = nil, nil

S.inviteCountdownInitialized, S.inviteTrackers, S.pvpFirstTrigger, S.popupTimer = false, nil, 0, nil

S.startInviteTracker, S.stopInviteTracker, S.startInvitePopupTimer, S.stopInvitePopupTimer = nil, nil, nil, nil

S.updateInvitePopupTimer, S.anchorInviteUnder, S.setInviteSmartText = nil, nil, nil

S.arenaCountdownFrame, S.arenaCountdownEventFrame, S.arenaCountdownInitialized, S.arenaTracker = nil, nil, false, nil

S.startArenaCountdownFunc, S.stopArenaCountdownFunc, S.setArenaSmartTextFunc = nil, nil, nil

S.INVITE_TICK, S.INVITE_FONT_SIZE = 0.02, 14

S.INVITE_DEFAULTS = {
    PVP   = 59.5,   -- БГ/Арена
    LFG   = 46.2,   -- ПП
    PARTY = 60.5,   -- Пати-инвайт
}

local function GetInviteFontSize(fs, size)
    local BASE_FONT, BASE_FLAGS = GameFontNormal:GetFont()
    fs:SetFont(BASE_FONT, size, BASE_FLAGS)
end

local function IsInviteCountdownEnabled()
    local db = TimersDB()
    if not db or not db.enabled then return false end
    return db.enableInviteCountdown == 1 or db.enableInviteCountdown == true
end

local function GetInviteDuration(kind)
    -- The Wrath proposal has no expiration field. Preserve the Circle estimate
    -- and use DBM-Warmane's 40s deadline on known Warmane connections.
    if kind == "LFG" then
        local host = GetCVar and GetCVar("realmList")
        if type(host) == "string" and host:lower():find("warmane.com", 1, true) then return 40 end
    end
    return S.INVITE_DEFAULTS[kind] or 30
end

local function GetInvitePopupButtons(frame)
    if not frame then return nil, nil end
    local b1 = frame.button1 or frame.Button1 or frame.AcceptButton
    local b2 = frame.button2 or frame.Button2 or frame.CancelButton
    b1 = b1 or frame.enterButton or frame.EnterDungeonButton
    b2 = b2 or frame.leaveButton or frame.LeaveQueueButton
    local fname = frame.GetName and frame:GetName()
    if not b1 and fname then
        b1 = _G[fname.."EnterDungeonButton"] or _G[fname.."EnterButton"] or _G[fname.."AcceptButton"]
    end
    if not b2 and fname then
        b2 = _G[fname.."LeaveQueueButton"] or _G[fname.."LeaveButton"] or _G[fname.."CancelButton"]
    end
    b1 = b1 or _G["LFDDungeonReadyDialogEnterDungeonButton"]
    b2 = b2 or _G["LFDDungeonReadyDialogLeaveQueueButton"] or _G["LFDDungeonReadyDialogCancelButton"]
    return b1, b2
end

local function InviteLFGDialog()
    return _G["LFGDungeonReadyDialog"] or _G["LFDDungeonReadyDialog"] or _G["LFDDungeonReadyPopup"]
end

local function InvitePartyPopupShown()
    for i=1,4 do
        local p = _G["StaticPopup"..i]
        if p and p:IsShown() and p.which == "PARTY_INVITE" then return p end
    end
end

local function InvitePVPConfirmPopupShown()
    for i=1,4 do
        local p = _G["StaticPopup"..i]
        if p and p:IsShown() and (p.which == "CONFIRM_BATTLEFIELD_ENTRY" or p.which == "CONFIRM_ARENA_ENTRY") then
            return p
        end
    end
end

local function StopInviteTick()
    if S.inviteTick then S.inviteTick:Cancel(); S.inviteTick = nil end
end

local function SyncInviteTick()
    if S.popupTimer.active or S.inviteTrackers.PARTY.active then
        if not S.inviteTick then
            S.inviteTick = private.Compat.Timer.NewTicker(.1, S.tickInvites)
        end
    else
        StopInviteTick()
    end
end

function module:ApplyInviteCountdown()
    if not IsInviteCountdownEnabled() then self:DisableInviteCountdown(); return end
    if not S.inviteCountdownInitialized then self:EnableInviteCountdown() end
    local dlg = InviteLFGDialog()
    if dlg and dlg:IsVisible() and not S.popupTimer.active then
        S.startInvitePopupTimer(dlg, GetInviteDuration("LFG"))
    end
    local party = InvitePartyPopupShown()
    if party then S.startInviteTracker(S.inviteTrackers.PARTY, party) end
    local pvp = InvitePVPConfirmPopupShown()
    if pvp and not S.popupTimer.active then S.startInvitePopupTimer(pvp, 59.5) end
end

function module:EnableInviteCountdown()
    if S.inviteCountdownInitialized or not IsInviteCountdownEnabled() then return end

    if not S.inviteCountdownFrame then
        local frame = CreateFrame("Frame", nil, UIParent)
        frame:SetSize(110, 24)
        frame:SetFrameStrata("DIALOG")
        frame:SetFrameLevel(1000)
        frame.text = frame:CreateFontString(nil, "OVERLAY")
        frame.text:SetAllPoints()
        frame.text:SetShadowColor(0, 0, 0, 1)
        frame.text:SetShadowOffset(1, -1)
        frame.text:SetTextColor(1, 1, 1)
        frame:Hide()
        S.inviteCountdownFrame = frame
    end
    GetInviteFontSize(S.inviteCountdownFrame.text, S.INVITE_FONT_SIZE)

    -- Trackers for different invite types
    S.inviteTrackers = {}
    local function NewTracker(kind)
        return {
            kind = kind,
            active = false,
            showAt = 0,
            deadline = 0,
            anchor = nil,
        }
    end
    S.inviteTrackers.PARTY = NewTracker("PARTY")

    S.pvpFirstTrigger = 0

    -- Popup timer
    S.popupTimer = {
        active = false,
        popup = nil,
        deadline = 0,
        originalText1 = "",
        originalText2 = ""
    }

    -- Anchor function
    S.anchorInviteUnder = function(frame)
        local a = frame or UIParent
        S.inviteCountdownFrame:ClearAllPoints()
        S.inviteCountdownFrame:SetPoint("TOP", a, "BOTTOM", 0, -6)
    end

    S.setInviteSmartText = function(sec)
        local compact = SarychUI.CooldownText and SarychUI.CooldownText.CompactMinutes(sec)
        local text = compact and (" "..compact.." ") or format(" %d ", math.ceil(sec))
        if text ~= S.lastPartyText then
            S.inviteCountdownFrame.text:SetText(text)
            S.lastPartyText = text
        end
    end

    -- Start tracker
    S.startInviteTracker = function(tr, anchorFrame)
        if not IsInviteCountdownEnabled() then return end
        if tr.active and tr.anchor == anchorFrame then return end
        tr.active = true
        tr.showAt = GetTime()
        tr.deadline = tr.showAt + (GetInviteDuration(tr.kind) or 30)
        tr.anchor = anchorFrame
        S.anchorInviteUnder(tr.anchor)
        S.setInviteSmartText(tr.deadline - tr.showAt)
        S.inviteCountdownFrame:Show()
        SyncInviteTick()
    end

    -- Stop tracker
    S.stopInviteTracker = function(tr)
        tr.active = false
        tr.showAt, tr.deadline, tr.anchor = 0, 0, nil
        S.inviteCountdownFrame:Hide()
        SyncInviteTick()
    end

    -- Start popup timer
    S.startInvitePopupTimer = function(popup, duration)
        if not IsInviteCountdownEnabled() then return end
        if not popup then return end

        if S.popupTimer.active then
            if S.popupTimer.popup == popup then return end
            S.stopInvitePopupTimer()
        end

        local button1, button2 = GetInvitePopupButtons(popup)
        if button1 then
            -- Получаем текущий текст кнопки
            local currentText = button1:GetText() or ""

            -- Очищаем текст от предыдущего таймера (формат: "текст (число)")
            -- Удаляем паттерн " (число)" в конце строки
            local cleanText = currentText:gsub("%s*%(%d+%)%s*$", "")

            -- Сохраняем очищенный оригинальный текст
            S.popupTimer.active = true
            S.popupTimer.popup = popup
            S.popupTimer.isLFG = popup == InviteLFGDialog()
            S.popupTimer.portScale = nil
            S.popupTimer.deadline = GetTime() + duration
            S.popupTimer.originalText1 = cleanText
            S.popupTimer.originalText2 = button2 and (button2:GetText() or ""):gsub("%s*%(%d+%)%s*$", "") or ""

            S.popupTimer.lastSeconds = nil
            SyncInviteTick()
        end
    end

    -- Stop popup timer
    S.stopInvitePopupTimer = function()
        if S.popupTimer.active and S.popupTimer.popup then
            local button1 = GetInvitePopupButtons(S.popupTimer.popup)
            if button1 and S.popupTimer.originalText1 then
                button1:SetText(S.popupTimer.originalText1)
            end
        end
        S.popupTimer.active = false
        S.popupTimer.popup = nil
        S.popupTimer.deadline = 0
        S.popupTimer.originalText1 = ""
        S.popupTimer.originalText2 = ""
        SyncInviteTick()
    end

    -- Update popup timer
    S.updateInvitePopupTimer = function()
        if not S.popupTimer.active or not S.popupTimer.popup then return end
        local timer, now = S.popupTimer, GetTime()
        local popup = timer.popup
        if not popup:IsVisible() then S.stopInvitePopupTimer(); return end
        local left = timer.deadline - now
        if not timer.isLFG and GetBattlefieldPortExpiration and type(popup.data) == "number" then
            local remaining = GetBattlefieldPortExpiration(popup.data)
            if remaining and remaining > 0 then
                -- Retain units through the last second on millisecond-based cores.
                timer.portScale = timer.portScale or (remaining > 1000 and 1000 or 1)
                left = remaining / timer.portScale
                timer.deadline = now + left
            elseif timer.portScale then
                left = 0
            end
        end
        if left <= 0 then
            S.stopInvitePopupTimer()
            return
        end
        local seconds = (SarychUI.CooldownText and SarychUI.CooldownText.CompactMinutes(left)) or math.ceil(left)
        if seconds == timer.lastSeconds then return end
        local button1 = GetInvitePopupButtons(S.popupTimer.popup)
        if button1 and S.popupTimer.originalText1 then
            timer.lastSeconds = seconds
            button1:SetText(S.popupTimer.originalText1 .. " (" .. seconds .. ")")
        end
    end

    -- One cancellable job while either invite is active. The popup and
    -- party label can overlap, but never schedule the same update twice.
    S.tickInvites = function()
        if not IsInviteCountdownEnabled() then module:DisableInviteCountdown(); return end
        S.updateInvitePopupTimer()
        local tr = S.inviteTrackers.PARTY
        if not tr.active then return end
        local left = tr.deadline - GetTime()
        if tr.anchor and tr.anchor.timeleft and tr.anchor.timeleft > 0 then left = tr.anchor.timeleft end
        if left <= 0 or (tr.anchor and tr.anchor.IsShown and not tr.anchor:IsShown()) then
            S.stopInviteTracker(tr)
        elseif left < 1 then
            S.inviteCountdownFrame:Hide()
        else
            S.setInviteSmartText(left)
        end
    end

    -- Hook StaticPopups function
    local function HookStaticPopups()
        -- Start the visible timer on either popup show or proposal event.
        local ready = _G.LFDDungeonReadyPopup or InviteLFGDialog()
        if ready and ready.HookScript and not ready.__suiCountdownHooked then
            ready.__suiCountdownHooked = true
            ready:HookScript("OnShow", function()
                if not S.inviteCountdownInitialized or not IsInviteCountdownEnabled() then return end
                S.startInvitePopupTimer(InviteLFGDialog(), GetInviteDuration("LFG"))
            end)
            local function StopProposal()
                local timer = S.popupTimer
                if timer and timer.active and timer.isLFG then S.stopInvitePopupTimer() end
            end
            ready:HookScript("OnHide", StopProposal)
            -- After accepting, the status panel can replace the dialog
            -- without hiding the parent popup.
            local dialog = InviteLFGDialog()
            if dialog and dialog ~= ready and dialog.HookScript then
                dialog:HookScript("OnHide", StopProposal)
            end
        end
        for i=1,4 do
            local p = _G["StaticPopup"..i]
            if p and not p.__ic_hooked then
                p.__ic_hooked = true
                p:HookScript("OnShow", function(self)
                    -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
                    if not S.inviteCountdownInitialized or not IsInviteCountdownEnabled() then return end

                    if self.which == "PARTY_INVITE" then
                        S.startInviteTracker(S.inviteTrackers.PARTY, self)
                    elseif self.which == "CONFIRM_BATTLEFIELD_ENTRY" or self.which == "CONFIRM_ARENA_ENTRY" then
                        local currentTime = GetTime()
                        if S.pvpFirstTrigger == 0 then
                            S.pvpFirstTrigger = currentTime
                            S.startInvitePopupTimer(self, 59.5)
                        elseif currentTime - S.pvpFirstTrigger < 30 then
                            S.startInvitePopupTimer(self, 39.5)
                        else
                            S.pvpFirstTrigger = currentTime
                            S.startInvitePopupTimer(self, 59.5)
                        end
                    end
                end)
                p:HookScript("OnHide", function(self)
                    if not S.inviteCountdownInitialized or not IsInviteCountdownEnabled() then return end

                    if S.inviteTrackers.PARTY.anchor == self then
                        S.stopInviteTracker(S.inviteTrackers.PARTY)
                    end
                    if S.popupTimer.popup == self then S.stopInvitePopupTimer() end
                end)
            end
        end
    end

    -- Hook popups immediately if already logged in
    HookStaticPopups()

    -- Event frame
    S.inviteCountdownEventFrame = S.inviteCountdownEventFrame or CreateFrame("Frame")
    S.inviteCountdownEventFrame:RegisterEvent("PLAYER_LOGIN")
    S.inviteCountdownEventFrame:RegisterEvent("LFG_PROPOSAL_SHOW")
    S.inviteCountdownEventFrame:RegisterEvent("LFG_PROPOSAL_SUCCEEDED")
    S.inviteCountdownEventFrame:RegisterEvent("LFG_PROPOSAL_FAILED")
    S.inviteCountdownEventFrame:RegisterEvent("LFG_PROPOSAL_UPDATE")
    S.inviteCountdownEventFrame:RegisterEvent("PLAYER_LEAVING_WORLD")
    S.inviteCountdownEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    S.inviteCountdownEventFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
    S.inviteCountdownEventFrame:RegisterEvent("PARTY_INVITE_REQUEST")


    S.inviteCountdownEventFrame:SetScript("OnEvent", function(self, event)
        -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
        if not IsInviteCountdownEnabled() then return end

        if event == "PLAYER_LOGIN" then
            -- Hook popups when player logs in
            HookStaticPopups()
        elseif event == "LFG_PROPOSAL_SHOW" then
            local dlg = InviteLFGDialog()
            if dlg then
                S.startInvitePopupTimer(dlg, GetInviteDuration("LFG") or 30)
            end
        elseif event == "LFG_PROPOSAL_UPDATE" then
            if S.popupTimer.isLFG and S.popupTimer.active and GetLFGProposal then
                local exists, _, _, _, _, _, responded = GetLFGProposal()
                if not exists or responded then S.stopInvitePopupTimer() end
            end
        elseif event == "LFG_PROPOSAL_SUCCEEDED" or event == "LFG_PROPOSAL_FAILED" then
            if S.popupTimer.isLFG then S.stopInvitePopupTimer() end
        elseif event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_ENTERING_WORLD" then
            S.stopInvitePopupTimer()
            S.stopInviteTracker(S.inviteTrackers.PARTY)
        elseif event == "PARTY_INVITE_REQUEST" or event == "PARTY_MEMBERS_CHANGED" then
            local p = InvitePartyPopupShown()
            if p then
                S.startInviteTracker(S.inviteTrackers.PARTY, p)
            end
        end
    end)

    S.inviteCountdownInitialized = true
end

function SarychUI.modules.cc:DisableInviteCountdown()
    if not S.inviteCountdownInitialized then return end

    StopInviteTick()
    S.tickInvites = nil
    S.inviteCountdownFrame:Hide()

    -- Restore popup button texts
    if S.popupTimer and S.popupTimer.popup then
        local button1 = GetInvitePopupButtons(S.popupTimer.popup)
        if button1 and S.popupTimer.originalText1 then
            button1:SetText(S.popupTimer.originalText1)
        end
    end

    -- Unregister events
    if S.inviteCountdownEventFrame then
        S.inviteCountdownEventFrame:UnregisterAllEvents()
        S.inviteCountdownEventFrame:SetScript("OnEvent", nil)
    end

    -- Reset trackers and functions
    S.inviteTrackers = nil
    S.pvpFirstTrigger = 0
    S.popupTimer = nil
    S.startInviteTracker = nil
    S.stopInviteTracker = nil
    S.startInvitePopupTimer = nil
    S.stopInvitePopupTimer = nil
    S.updateInvitePopupTimer = nil
    S.anchorInviteUnder = nil
    S.setInviteSmartText = nil

    S.inviteCountdownInitialized = false
end

local function IsArenaCountdownEnabled()
    local db = TimersDB()
    if not db or not db.enabled then return false end
    local arena = SarychUI.db.profile.modules.arena
    if arena and arena.arenaStartEnabled == false then return false end
    return db.enableArenaCountdown == 1 or db.enableArenaCountdown == true
end

local function ArenaCountdownOffset()
    local db = TimersDB()
    local offset = tonumber(db and db.arenaCountdownOffset) or 0
    if offset ~= offset then return 0 end
    return max(-5, min(5, offset))
end

-- DBM-Warmane DBM-PvP: arena and battleground preparation announcements,
-- including Strand of the Ancients round 2. Match both languages regardless
-- of GetLocale(), since private servers can send English to a Russian client.
local doorWarnings = {
    -- en
    ["The battle begins in 2 minutes"] = 120,
    ["The Battle for Alterac Valley begins in 2 minutes"] = 120,
    ["The battle for Arathi Basin begins in 2 minutes"] = 120,
    ["The battle for Eye of the Storm begins in 2 minutes"] = 120,
    ["The battle will begin in two minutes"] = 120,
    ["The battle for Strand of the Ancients begins in 2 minutes"] = 120,
    ["The battle for Warsong Gulch begins in 2 minutes"] = 120,
    ["The battle begins in 1 minute"] = 60,
    ["The Battle for Alterac Valley begins in 1 minute"] = 60,
    ["1 minute until the battle for Alterac Valley begins"] = 60,
    ["The Battle for Arathi Basin begins in 1 minute"] = 60,
    ["The Battle for Eye of the Storm begins in 1 minute"] = 60,
    ["The battle will begin in 1 minute"] = 60,
    ["The battle for Strand of the Ancients begins in 1 minute"] = 60,
    ["Round 2 of the Battle for the Strand of the Ancients begins in 1 minute"] = 60,
    ["The battle for Warsong Gulch begins in 1 minute"] = 60,
    ["The battle begins in 30 seconds"] = 30,
    ["The Battle for Alterac Valley begins in 30 seconds. Prepare yourselves"] = 30,
    ["30 seconds until the battle for Alterac Valley begins"] = 30,
    ["The Battle for Arathi Basin begins in 30 seconds. Prepare yourselves"] = 30,
    ["The Battle for Eye of the Storm begins in 30 seconds"] = 30,
    ["The battle will begin in 30 seconds"] = 30,
    ["The battle for Strand of the Ancients begins in 30 seconds. Prepare yourselves"] = 30,
    ["Round 2 begins in 30 seconds. Prepare yourselves"] = 30,
    ["The battle for Warsong Gulch begins in 30 seconds. Prepare yourselves"] = 30,
    ["One minute until the Arena battle begins"] = 60,
    ["Thirty seconds until the Arena battle begins"] = 30,
    ["Fifteen seconds until the Arena battle begins"] = 15,
    -- ru
    ["Битва начнется через 2 минуты"] = 120,
    ["Битва начнется через минуту"] = 60,
    ["Битва начнется через 60 секунд"] = 60,
    ["До начала сражения за Альтеракскую долину остается 1 минута"] = 60,
    ["Сражение за Берег Древних начнется через 1 минуту"] = 60,
    ["Второй раунд сражения за Берег Древних начнется через 1 минуту"] = 60,
    ["Битва за Ущелье Песни Войны начнется через 1 минуту"] = 60,
    ["Битва за Низину Арати начнется через минуту"] = 60,
    ["Битва начнется через 30 секунд"] = 30,
    ["30 секунд до начала битвы в Альтеракской долине"] = 30,
    ["Сражение за Берег Древних начнется через 30 секунд. Готовьтесь"] = 30,
    ["Второй раунд начинается через 30 секунд. Приготовьтесь"] = 30,
    ["Битва за Ущелье Песни Войны начнется через 30 секунд. Приготовиться"] = 30,
    ["Битва за Низину Арати начнется через 30 секунд"] = 30,
    ["Одна минута до начала боя на арене"] = 60,
    ["Тридцать секунд до начала боя на арене"] = 30,
    ["Пятнадцать секунд до начала боя на арене"] = 15,
}

local function ParseDoorAnnouncement(message)
    if SarychUI.ArenaAnnouncements:IsStart(message) then return 0 end
    -- Some Russian cores put a space before '!'. Ignore terminal punctuation.
    message = message:gsub("%s+", " "):gsub("^%s+", ""):gsub("[%s!%.]+$", "")
    if doorWarnings[message] then return doorWarnings[message] end
    -- Preserve the existing generic battleground countdown announcements.
    if message:find("The battle begins", 1, true) == 1 then
        local minutes = message:match("in (%d+) minute")
        local seconds = message:match("in (%d+) second")
        if minutes then return tonumber(minutes) * 60 end
        if seconds then return tonumber(seconds) end
    elseif message:find("Битва начнется", 1, true) == 1 then
        local minutes = message:match("через (%d+) минут")
        local seconds = message:match("через (%d+) секунд")
        if minutes then return tonumber(minutes) * 60 end
        if seconds then return tonumber(seconds) end
        if message:find("через минуту", 1, true) then return 60 end
    end
end

function module:ApplyArenaCountdown()
    if not IsArenaCountdownEnabled() then
        self:DisableArenaCountdown()
        return
    end
    self:EnableArenaCountdown()
    if S.arenaTracker.active then
        -- Always apply to the original announcement, never accumulate corrections.
        S.arenaTracker.deadline = S.arenaTracker.baseDeadline + ArenaCountdownOffset()
        local left = S.arenaTracker.deadline - GetTime()
        if left <= 0 then S.stopArenaCountdownFunc()
        else S.setArenaSmartTextFunc(left) end
    end
end

function module:EnableArenaCountdown()
    if not IsArenaCountdownEnabled() or S.arenaCountdownInitialized then return end

    -- Reuse the frames when toggling the feature or switching profiles.
    if not S.arenaCountdownFrame then
        S.arenaCountdownFrame = CreateFrame("Frame", nil, UIParent)
        S.arenaCountdownFrame:SetSize(110, 24)
        S.arenaCountdownFrame:SetFrameStrata("DIALOG")
        S.arenaCountdownFrame:SetFrameLevel(1000)
        S.arenaCountdownFrame:SetPoint("CENTER", 0, 240)
        S.arenaCountdownFrame.text = S.arenaCountdownFrame:CreateFontString(nil, "OVERLAY")
        S.arenaCountdownFrame.text:SetAllPoints()
        S.arenaCountdownFrame.text:SetShadowColor(0, 0, 0, 1)
        S.arenaCountdownFrame.text:SetShadowOffset(1, -1)
    end
    GetInviteFontSize(S.arenaCountdownFrame.text, 18)
    S.arenaCountdownFrame:Hide()
    -- Keep tracking early announcements while the visible countdown is hidden.
    S.arenaCountdownEventFrame = S.arenaCountdownEventFrame or CreateFrame("Frame")
    S.arenaCountdownEventFrame:Hide()
    S.arenaTracker = { active = false, baseDeadline = 0, deadline = 0 }
    local arenaAcc = 0

    S.setArenaSmartTextFunc = function(sec)
        if sec > 15 then S.arenaCountdownFrame:Hide(); return end
        S.arenaCountdownFrame.text:SetTextColor(1, 1, 1)
        -- Spaces around the value keep the outline from jittering as digits change.
        if sec < 1 then
            S.arenaCountdownFrame.text:SetText(format(" %.1f ", floor(sec * 10) / 10))
        else
            S.arenaCountdownFrame.text:SetText(format(" %d ", math.ceil(sec)))
        end
        S.arenaCountdownFrame:Show()
    end

    S.stopArenaCountdownFunc = function()
        S.arenaTracker.active = false
        S.arenaTracker.baseDeadline, S.arenaTracker.deadline = 0, 0
        S.arenaCountdownFrame:Hide()
        S.arenaCountdownEventFrame:Hide()
        arenaAcc = 0
    end

    S.startArenaCountdownFunc = function(duration)
        if not IsArenaCountdownEnabled() then return end
        S.arenaTracker.baseDeadline = GetTime() + duration - SarychUI.ArenaTiming:DoorLead()
        S.arenaTracker.deadline = S.arenaTracker.baseDeadline + ArenaCountdownOffset()
        local left = S.arenaTracker.deadline - GetTime()
        if left <= 0 then S.stopArenaCountdownFunc(); return end
        S.arenaTracker.active = true
        arenaAcc = 0
        S.setArenaSmartTextFunc(left)
        S.arenaCountdownEventFrame:Show()
    end

    S.arenaCountdownEventFrame:SetScript("OnUpdate", function(self, elapsed)
        if not IsArenaCountdownEnabled() then S.stopArenaCountdownFunc(); return end
        if not S.arenaTracker.active then return end
        arenaAcc = arenaAcc + elapsed
        if arenaAcc < S.INVITE_TICK then return end
        arenaAcc = 0
        local left = S.arenaTracker.deadline - GetTime()
        if left <= 0 then S.stopArenaCountdownFunc()
        else S.setArenaSmartTextFunc(left) end
    end)

    S.arenaCountdownEventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_NEUTRAL")
    S.arenaCountdownEventFrame:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
    S.arenaCountdownEventFrame:RegisterEvent("PLAYER_LOGOUT")
    S.arenaCountdownEventFrame:RegisterEvent("PLAYER_LEAVING_WORLD")
    S.arenaCountdownEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    S.arenaCountdownEventFrame:SetScript("OnEvent", function(self, event, message)
        if event == "PLAYER_LOGOUT" or event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_ENTERING_WORLD" then S.stopArenaCountdownFunc(); return end
        if not IsArenaCountdownEnabled() or type(message) ~= "string" then return end
        if event ~= "CHAT_MSG_BG_SYSTEM_NEUTRAL" and event ~= "CHAT_MSG_RAID_BOSS_EMOTE" then return end
        local _, instanceType = IsInInstance()
        if instanceType ~= "arena" and instanceType ~= "pvp" then return end
        local duration = ParseDoorAnnouncement(message)
        if duration == 0 then S.stopArenaCountdownFunc()
        elseif duration then
            S.startArenaCountdownFunc(duration)
        end
    end)
    S.arenaCountdownInitialized = true
end

function module:DisableArenaCountdown()
    if not S.arenaCountdownInitialized then return end
    S.stopArenaCountdownFunc()
    S.arenaCountdownEventFrame:SetScript("OnUpdate", nil)
    S.arenaCountdownEventFrame:UnregisterAllEvents()
    S.arenaCountdownEventFrame:SetScript("OnEvent", nil)
    S.arenaTracker = nil
    S.startArenaCountdownFunc = nil
    S.stopArenaCountdownFunc = nil
    S.setArenaSmartTextFunc = nil
    S.arenaCountdownInitialized = false
end
