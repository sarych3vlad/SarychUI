-- SarychUI Chat Module
local moduleName = "chat"
local module = {}

local spamFilterRegistered = false
local foreignFactionFilterRegistered = false
local foreignLanguages, foreignTags
local foreignChatEvents = {
    "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_CHANNEL", "CHAT_MSG_WHISPER",
    "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_YELL",
}

local function UpdateForeignFactionLanguage()
    local faction = UnitFactionGroup("player")
    foreignLanguages, foreignTags = nil, nil
    if faction == "Alliance" then
        foreignLanguages = { orcish = true, ["Орочий"] = true, ["орочий"] = true }
        foreignTags = { "[Орочий]", "[орочий]", "[Orcish]", "[orcish]" }
    elseif faction == "Horde" then
        foreignLanguages = {
            common = true, ["Общий"] = true, ["общий"] = true,
            ["Всеобщий"] = true, ["всеобщий"] = true,
        }
        foreignTags = {
            "[Общий]", "[общий]", "[Всеобщий]", "[всеобщий]", "[Common]", "[common]",
        }
    end
end

local function ForeignFactionMessageFilter(_, _, message, _, language)
    if not foreignLanguages then UpdateForeignFactionLanguage() end
    if not foreignLanguages then return false end
    if type(language) == "string" and (foreignLanguages[language] or foreignLanguages[language:lower()]) then
        return true
    end
    if type(message) == "string" then
        -- Some custom-server messages arrive with the rendered sender/yell
        -- prefix already inside the text. Accept a language tag directly
        -- after that prefix too, without matching tags quoted in normal text.
        local afterPrefix
        local colon = message:find(": ", 1, true)
        if colon and colon <= 60 then afterPrefix = colon + 2 end
        for i = 1, #foreignTags do
            local tag = foreignTags[i]
            if message:sub(1, #tag) == tag
                or (afterPrefix and message:sub(afterPrefix, afterPrefix + #tag - 1) == tag) then
                return true
            end
        end
    end
    return false
end

-- Register module first
SarychUI:RegisterModule(moduleName, module)

-- Localization
local L = SarychUI.L

-- Helper function to get settings
local function GetSetting(key, default)
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if db and db[key] ~= nil then
        return db[key]
    end
    return default
end

-- Internal: force-disable chat animations even if module is globally disabled
local function ForceDisableChatAnimations()
    if not _G.ApplyChatAnimations then return end
    local dbRoot = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
    local db = dbRoot and dbRoot[moduleName]
    if not db then return end

    -- Temporarily mark module enabled so ApplyChatAnimations executes its OFF branch
    local prevEnabled = db.enabled
    local prevAnim = db.chatAnimationsEnabled
    db.enabled = 1
    db.chatAnimationsEnabled = 0
    _G.ApplyChatAnimations()
    -- Restore flags
    db.chatAnimationsEnabled = prevAnim
    db.enabled = prevEnabled
end

-- Initialize module
function module:Initialize()
    -- Blizzard format(getglobal("CHAT_"..arg1.."_NOTICE")) can error on custom
    -- server notices (e.g. AzerothCore NOT_IN_LFG). Install early, always.
    if _G.SarychUI_InstallChannelNoticeGlobalStringGuard then
        _G.SarychUI_InstallChannelNoticeGlobalStringGuard()
    end
end

-- Blizzard stores these checkboxes by message type, shared by all windows.
local function SyncClassColors(enabled)
    local function apply(key)
        local info = ChatTypeInfo[key]
        if info and (not enabled or not info.colorNameByClass or info.colorNameByClass == 0) then
            SetChatColorNameByClass(key, enabled)
        end
    end
    for _, row in ipairs(CHAT_CONFIG_CHAT_LEFT) do
        if not row.noClassColor then
            local events = ChatTypeGroup[row.type]
            if events then
                for _, event in ipairs(events) do
                    local key = event:match("^CHAT_MSG_(.+)$")
                    if key then apply(key) end
                end
            else
                apply(row.type)
            end
        end
    end
    -- Include unused slots so joining or renumbering channels inherits the setting.
    for key in pairs(ChatTypeInfo) do
        if key:match("^CHANNEL%d+$") then apply(key) end
    end
    if ChatConfigFrame and ChatConfigFrame:IsShown() and ChatConfig_UpdateChatSettings then
        ChatConfig_UpdateChatSettings()
    end
end

local function RecheckClassColors(frame)
    frame:SetScript("OnUpdate", nil)
    SyncClassColors(true)
end

function module:ApplyAlwaysClassColor(enabled)
    local frame = self.classColorEvents
    if not enabled then
        -- Clear once on transition only. Later profile refreshes preserve manual edits.
        if frame and frame.active then
            frame.active = nil
            frame:UnregisterAllEvents()
            frame:SetScript("OnUpdate", nil)
            SyncClassColors(false)
        end
        return
    end
    if not (SetChatColorNameByClass and ChatTypeInfo and ChatTypeGroup and CHAT_CONFIG_CHAT_LEFT) then return end
    if not frame then
        frame = CreateFrame("Frame")
        self.classColorEvents = frame
        frame:SetScript("OnEvent", function(owner, event, _, checked)
            if event == "UPDATE_CHAT_COLOR_NAME_BY_CLASS" and checked and checked ~= 0 then return end
            -- Let Blizzard finish updating ChatTypeInfo before restoring unchecked boxes.
            owner:SetScript("OnUpdate", RecheckClassColors)
        end)
    end
    if not frame.active then
        frame.active = true
        frame:RegisterEvent("UPDATE_CHAT_COLOR_NAME_BY_CLASS")
        frame:RegisterEvent("UPDATE_CHAT_WINDOWS")
        frame:RegisterEvent("CHANNEL_UI_UPDATE")
        frame:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")
        frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    end
    SyncClassColors(true)
end

-- Channel notices can arrive before the joined-channel list is updated.
-- Coalesce notifications, read on the next frame, then retry once after 0.5s.
function module:EnableChannelOptionsUpdates()
    if not self.channelOptionsEvents then
        local frame = CreateFrame("Frame")
        self.channelOptionsEvents = frame
        frame:SetScript("OnEvent", function()
            if frame.pending then return end
            frame.pending, frame.elapsed, frame.firstPass = true, 0, false
            frame:SetScript("OnUpdate", function(_, elapsed)
                frame.elapsed = frame.elapsed + elapsed
                if frame.firstPass and frame.elapsed < 0.5 then return end
                frame.firstPass = true
                if self.ChatBar then self.ChatBar:Refresh() end
                local signature = table.concat(self:GetJoinedChannels(), "\001")
                if signature ~= self.channelOptionsSignature then
                    if self.channelOptionsBuilt and SarychUI.RebuildModuleOptions then
                        if SarychUI:RebuildModuleOptions(moduleName) then
                            self.channelOptionsSignature = signature
                        end
                    else
                        self.channelOptionsSignature = signature
                    end
                end
                if frame.elapsed >= 0.5 then
                    frame.pending = false
                    frame:SetScript("OnUpdate", nil)
                end
            end)
        end)
    end
    for _, event in ipairs({"CHANNEL_UI_UPDATE", "CHAT_MSG_CHANNEL_NOTICE",
        "CHAT_MSG_CHANNEL", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA"}) do
        self.channelOptionsEvents:RegisterEvent(event)
    end
    self.channelOptionsEvents:GetScript("OnEvent")()
end

-- Enable module
function module:Enable()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db or not db.enabled then return end

    self:EnableChannelOptionsUpdates()

    -- Native blocked-action notices belong to UIParent; do not suppress them.

    -- Register Alt mode callback for ChatBar visibility
    if SarychUI.AltMode then
        SarychUI.AltMode:RegisterCallback("chat", function(isAltPressed)
            self:UpdateChatBarVisibility()
            local emotions = _G.SarychUI_ChatEmotions
            if emotions and emotions.SyncButtonVisibility then emotions.SyncButtonVisibility() end
        end)
    end

    -- Apply all settings
    self:ApplyAllSettings()
end

-- Disable module
function module:Disable()
    self:DisableChatHistoryLimit()
    if SarychUI.ChatEdgeLayout then SarychUI.ChatEdgeLayout:Disable() end
    self:DisableChatFont()
    if self.channelOptionsEvents then
        self.channelOptionsEvents:UnregisterAllEvents()
        self.channelOptionsEvents:SetScript("OnUpdate", nil)
        self.channelOptionsEvents.pending = false
    end

    -- Unregister Alt mode callback
    if SarychUI.AltMode then
        SarychUI.AltMode:UnregisterCallback("chat")
    end

    -- Ensure chat animations are switched off immediately when module is disabled
    ForceDisableChatAnimations()

    -- Restore chat and remove its visibility binding before other chat elements are disabled
    self:DisableChatVisibility()

    -- Disable ChatBar completely
    self:DisableChatBar()

    -- Disable Hotkeys completely
    self:DisableHotkeys()

    -- Disable chat font size menu + character counter
    self:DisableChatTabFontSizeMenu()
    self:DisableChatCharCount()

    -- Disable Channel Shortening completely
    self:DisableChannelShortening()

    -- Disable Chat Copying completely
    self:DisableChatCopying()

    -- Disable URL Copying completely
    self:DisableUrlCopying()

    -- Disable emotion icons and picker
    self:DisableEmotionSettings()
    self:DisableClassMentions()

    -- Disable Fast Scroll completely
    self:DisableFastScroll()

    -- Disable DataBar completely
    self:DisableDataBar()

    -- Disable Spam Filter completely
    self:DisableSpamFilter()
    self:DisableForeignFactionFilter()
    self:DisableShiftHistory()

    -- Disable Chat Wheel completely
    self:DisableChatWheel()
    
    -- Disable Chat Fading completely
    self:DisableChatFading()
    
    -- Disable Friends Button Hiding completely
    self:DisableFriendsButtonHiding()
    
    -- ПРИНУДИТЕЛЬНОЕ ОТКЛЮЧЕНИЕ FRIENDS BUTTON ПРЯМО ЗДЕСЬ
    if _G.ForceDisableFriendsButtonHiding then
        _G.ForceDisableFriendsButtonHiding()
    end
    
    -- Disable Bottom Button Hiding completely
    self:DisableBottomButtonHiding()
    
    -- ПРИНУДИТЕЛЬНОЕ ОТКЛЮЧЕНИЕ BOTTOM BUTTON ПРЯМО ЗДЕСЬ (как у кнопки друзей)
    if _G.ForceDisableBottomButtonHiding then
        _G.ForceDisableBottomButtonHiding()
    end
    
    -- Disable Scroll Buttons Hiding completely
    self:DisableScrollButtonsHiding()
    
    -- ПРИНУДИТЕЛЬНОЕ ОТКЛЮЧЕНИЕ SCROLL BUTTONS ПРЯМО ЗДЕСЬ (как у кнопки друзей)
    if _G.ForceDisableScrollButtonsHiding then
        _G.ForceDisableScrollButtonsHiding()
    end
    
    -- Disable Chat Frame Button Hiding completely
    self:DisableChatFrameButtonHiding()
    
    -- ПРИНУДИТЕЛЬНОЕ ОТКЛЮЧЕНИЕ CHAT FRAME BUTTON ПРЯМО ЗДЕСЬ
    if _G.ForceDisableChatFrameButtonHiding then
        _G.ForceDisableChatFrameButtonHiding()
    end
    
    -- Disable Tabs Style completely
    if _G.ForceDisableTabsStyle then
        _G.ForceDisableTabsStyle()
    end
    
    -- ПРИНУДИТЕЛЬНОЕ ПОКАЗАНИЕ ПОДЛОЖКИ ПРИ ОТКЛЮЧЕНИИ МОДУЛЯ
    if _G.BFT_ApplyButtonFrameTextures then
        _G.BFT_ApplyButtonFrameTextures()
    end
    
    -- Восстанавливаем оригинальное поведение кнопки меню чата при отключении модуля
    local menuButton = _G["ChatFrameMenuButton"]
    if menuButton then
        -- Восстанавливаем оригинальные обработчики
        if menuButton._sarychUIOriginalRegisterForClicks then
            menuButton:_sarychUIOriginalRegisterForClicks("AnyUp")
        else
            menuButton:RegisterForClicks("AnyUp")
        end
        
        if menuButton._sarychUIOriginalOnClick then
            menuButton:SetScript("OnClick", menuButton._sarychUIOriginalOnClick)
        else
            -- Если не было оригинального, устанавливаем стандартный обработчик Blizzard
            menuButton:SetScript("OnClick", function(self, button)
                if button == "LeftButton" then
                    local chatMenu = _G["ChatMenu"]
                    if chatMenu then
                        if chatMenu:IsShown() then
                            chatMenu:Hide()
                        else
                            chatMenu:Show()
                            -- Воспроизводим звук как в оригинальном Blizzard
                            PlaySound("igChatEmoteButton")
                        end
                    end
                elseif button == "RightButton" then
                    -- ПКМ ничего не делает при отключенном модуле
                    return
                end
            end)
        end
    end

    -- Reset all functionality
    self:ResetAllFunctionality()
end

-- Apply all module settings
function module:ApplyAllSettings()
    if SarychUI.ChatEdgeLayout then SarychUI.ChatEdgeLayout:Apply() end
    self:ApplyChatFontSettings()
    self:ApplyChatHistoryLimit()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db or not db.enabled then 
        -- Если модуль отключен, принудительно отключаем все функции
        self:DisableChatVisibility()
        self:DisableChatBar()
        self:DisableHotkeys()
        self:DisableChatTabFontSizeMenu()
        self:DisableChatCharCount()
        self:DisableChannelShortening()
        self:DisableChatCopying()
        self:DisableUrlCopying()
        self:DisableEmotionSettings()
        self:DisableClassMentions()
        self:DisableFastScroll()
        self:DisableDataBar()
        self:DisableSpamFilter()
        self:DisableForeignFactionFilter()
        self:DisableShiftHistory()
        self:DisableChatWheel()
        self:DisableChatFading()
        self:DisableFriendsButtonHiding()
        self:DisableBottomButtonHiding()
        self:DisableScrollButtonsHiding()
        self:DisableChatFrameButtonHiding()
        -- Disable Tabs Style when module is disabled
        if _G.ForceDisableTabsStyle then
            _G.ForceDisableTabsStyle()
        end
        -- Принудительно показываем подложку при отключении модуля
        if _G.BFT_ApplyButtonFrameTextures then
            _G.BFT_ApplyButtonFrameTextures()
        end
        -- Принудительно отключаем анимации чата в реальном времени
        ForceDisableChatAnimations()
        return
    end
    
    -- Apply ChatBar settings
    self:ApplyChatBarSettings()

    -- Apply Hotkeys settings
    self:ApplyHotkeysSettings()

    -- Apply chat tab font size menu + character counter
    self:ApplyChatTabFontSizeMenuSettings()
    self:ApplyChatCharCountSettings()
    
    -- Apply Channel Shortening settings
    self:ApplyChannelShorteningSettings()
    
    -- Apply Chat Copying settings
    self:ApplyChatCopyingSettings()
    
    -- Apply URL Copying settings
    self:ApplyUrlCopyingSettings()

    -- Apply emotion icons + picker settings
    self:ApplyEmotionSettings()
    self:ApplyAlwaysClassColor(db.alwaysClassColor == true)
    self:ApplyClassMentions()
    
    -- Apply Fast Scroll settings
    self:ApplyFastScrollSettings()

    -- Apply DataBar settings
    self:ApplyDataBarSettings()
    
    -- Apply Spam Filter settings
    self:ApplySpamFilterSettings()
    self:ApplyForeignFactionFilterSettings()
    self:ApplyShiftHistorySettings()

    -- Apply Chat Wheel settings
    self:ApplyChatWheelSettings()

    -- Apply chat visibility toggle settings
    self:ApplyChatVisibilitySettings()
    

    

    
    -- Apply Chat Fading settings
    self:ApplyChatFadingSettings()
    
    -- Apply Friends Button settings
    self:ApplyFriendsButtonSettings()
    
    -- Apply Bottom Button settings
    self:ApplyBottomButtonSettings()
    
    -- Apply Scroll Buttons settings
    self:ApplyScrollButtonsSettings()
    
    -- Apply Chat Frame Button settings
    self:ApplyChatFrameButtonSettings()
    
    -- Apply Button Frame Textures settings (подложка)
    if _G.BFT_ApplyButtonFrameTextures then
        _G.BFT_ApplyButtonFrameTextures()
    end
    
    -- Apply Tabs Style settings
    if _G.ApplyTabsStyle then
        _G.ApplyTabsStyle()
    end
    
    -- Apply Chat Animations settings
    if _G.ApplyChatAnimations then
        _G.ApplyChatAnimations()
    end
    
    -- Apply other settings will be added here
end

-- Only the message font face changes; each window keeps its size and flags.
local originalChatFonts = {}
local chatFontActive = false
local historyLimitActive = false
local windowEvents, windowHooksInstalled
local originalLimits = {}

local function ForChatWindows(apply)
    for i = 1, (NUM_CHAT_WINDOWS or 10) do apply(_G["ChatFrame" .. i]) end
    for _, name in pairs(CHAT_FRAMES or {}) do
        local index = name:match("^ChatFrame(%d+)$")
        if not index or tonumber(index) > (NUM_CHAT_WINDOWS or 10) then apply(_G[name]) end
    end
end

local function RefreshChatWindows()
    if chatFontActive then module:ApplyChatFontSettings() end
    if historyLimitActive then module:ApplyChatHistoryLimit() end
end

local function WatchChatWindows()
    if not chatFontActive and not historyLimitActive then
        if windowEvents then windowEvents:UnregisterAllEvents() end
        return
    end
    if not windowEvents then
        windowEvents = CreateFrame("Frame")
        windowEvents:SetScript("OnEvent", RefreshChatWindows)
    end
    windowEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
    windowEvents:RegisterEvent("UPDATE_CHAT_WINDOWS")
    windowEvents:RegisterEvent("UPDATE_FLOATING_CHAT_WINDOWS")
    if not windowHooksInstalled then
        windowHooksInstalled = true
        for _, name in ipairs({ "FCF_OpenNewWindow", "FCF_OpenTemporaryWindow" }) do
            if type(_G[name]) == "function" then hooksecurefunc(name, RefreshChatWindows) end
        end
    end
end

-- Some clients empty the message buffer on SetMaxLines. Keep only the newest
-- entries that fit and replay them only if the client discarded the buffer.
local function ResizeHistory(frame, limit)
    local count = frame:GetNumMessages()
    local saved = {}
    for i = math.max(1, count - limit + 1), count do
        saved[#saved + 1] = {frame:GetMessageInfo(i)}
    end
    frame:SetMaxLines(limit)
    if #saved == 0 or frame:GetNumMessages() > 0 then return end
    -- Bypass per-window formatting hooks for messages already formatted.
    local meta = getmetatable(frame)
    local methods = type(meta) == "table" and meta.__index
    local add = type(methods) == "table" and methods.AddMessage or frame.AddMessage
    for _, message in ipairs(saved) do
        local text, access, line, extra = unpack(message, 1, 4)
        if text then
            local kind = extra and ChatHistory_GetChatType and ChatHistory_GetChatType(extra)
            local color = kind and ChatTypeInfo and ChatTypeInfo[kind]
            add(frame, text, color and color.r or 1, color and color.g or 1, color and color.b or 1,
                line, false, access, extra)
        end
    end
end

function module:DisableChatHistoryLimit()
    if not historyLimitActive then return end
    historyLimitActive = false
    WatchChatWindows()
    for frame, state in pairs(originalLimits) do
        if frame:GetMaxLines() == state.applied and state.original ~= state.applied then
            ResizeHistory(frame, state.original)
        end
        originalLimits[frame] = nil
    end
end

function module:ApplyChatHistoryLimit()
    local profile = SarychUI.db and SarychUI.db.profile
    local db = profile and profile.modules and profile.modules.chat
    if not db or not db.enabled
        or db.historyLimitEnabled ~= true then
        self:DisableChatHistoryLimit()
        return
    end
    local limit = math.max(128, math.min(2500, math.floor(tonumber(db.historyLimit) or 128)))
    historyLimitActive = true
    ForChatWindows(function(frame)
        if not frame or not frame.GetMaxLines or not frame.SetMaxLines then return end
        local current = frame:GetMaxLines()
        if not current or current == limit then return end
        local state = originalLimits[frame] or { original = current }
        originalLimits[frame] = state
        ResizeHistory(frame, limit)
        state.applied = frame:GetMaxLines()
    end)
    WatchChatWindows()
end

function module:DisableChatFont()
    chatFontActive = false
    WatchChatWindows()
    for frame, original in pairs(originalChatFonts) do
        local _, size, flags = frame:GetFont()
        frame:SetFont(original, size, flags)
        originalChatFonts[frame] = nil
    end
end

function module:ApplyChatFontSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
        and SarychUI.db.profile.modules.chat
    if db and db.chatFont == "SarychUI Homespun" then db.chatFont = "Homespun" end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    local font = db and db.enabled and db.chatFontEnabled ~= 0 and db.chatFontEnabled ~= false
        and db.chatFont and db.chatFont ~= "default"
        and LSM and LSM:Fetch("font", db.chatFont, true)
    if not font then
        self:DisableChatFont()
        return
    end

    chatFontActive = true
    local function Apply(frame)
        if not frame or not frame.GetFont or not frame.SetFont then return end
        local current, size, flags = frame:GetFont()
        if not current or not size then return end
        if not originalChatFonts[frame] then originalChatFonts[frame] = current end
        if current ~= font then frame:SetFont(font, size, flags) end
    end
    ForChatWindows(Apply)
    WatchChatWindows()
end

-- Reset all module functionality
function module:ResetAllFunctionality()
    -- Reset all functionality to default state
end

-- Force complete restoration to default state
function module:ForceResetAllElements()
    -- Force complete restoration to default state
end

-- The bar owns its lifecycle and visibility; settings and Alt callbacks share it.
function module:ApplyChatBarSettings()
    if self.ChatBar then self.ChatBar:ApplySettings() end
end

function module:DisableChatBar()
    if self.ChatBar then self.ChatBar:Disable() end
end

-- Apply Hotkeys settings
function module:ApplyHotkeysSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    -- Используем GetSetting для получения значения с дефолтом, если настройка не установлена
    local chatHotkeysEnabled = GetSetting("chatHotkeysEnabled", 1)
    if chatHotkeysEnabled == 1 then
        self:EnableHotkeys()
    else
        self:DisableHotkeys()
    end
end

-- Enable Hotkeys functionality
function module:EnableHotkeys()
    -- Hook hotkeys to all chat edit boxes
    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame"..i.."EditBox"]
        if editBox and _G.HookHotkeys then
            _G.HookHotkeys(editBox)
        end
    end
    
    -- Also hook to any new edit boxes that might be created
    if not self.hotkeysHooked then
        self.hotkeysHooked = true
        -- Hook to PLAYER_ENTERING_WORLD event to catch new edit boxes
        local eventFrame = CreateFrame("Frame")
        eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
        eventFrame:SetScript("OnEvent", function(self, event)
            if event == "PLAYER_ENTERING_WORLD" then
                -- Re-hook hotkeys to all chat edit boxes
                for i = 1, NUM_CHAT_WINDOWS do
                    local editBox = _G["ChatFrame"..i.."EditBox"]
                    if editBox and _G.HookHotkeys then
                        _G.HookHotkeys(editBox)
                    end
                end
            end
        end)
    end
end

-- Disable Hotkeys functionality
function module:DisableHotkeys()
    -- Unhook hotkeys from all chat edit boxes
    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame"..i.."EditBox"]
        if editBox and _G.UnhookHotkeys then
            _G.UnhookHotkeys(editBox)
        end
    end
end

-- Apply Channel Shortening settings
function module:ApplyChannelShorteningSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end

    if _G.RefreshChannelShorteningCache then
        _G.RefreshChannelShorteningCache()
    end
    
    -- Проверяем значение настройки (по умолчанию 1, если не установлено)
    local channelShorteningEnabled = db.channelShorteningEnabled
    if channelShorteningEnabled == nil then
        channelShorteningEnabled = 1 -- Значение по умолчанию
    end
    
    if channelShorteningEnabled == 1 then
        self:EnableChannelShortening()
    else
        self:DisableChannelShortening()
    end
end

-- Enable Channel Shortening functionality
function module:EnableChannelShortening()
    -- Settings can be changed after a new chat window has been created.
    self.originalAddMessage = self.originalAddMessage or {}
    for i = 1, NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame" .. i]
        if chatFrame and chatFrame.AddMessage and not self.originalAddMessage[chatFrame] then
            local original = chatFrame.AddMessage
            self.originalAddMessage[chatFrame] = original
            chatFrame.AddMessage = function(frame, text, ...)
                if text and _G.ApplyChannelShortening then
                    text = _G.ApplyChannelShortening(text)
                end
                return original(frame, text, ...)
            end
        end
    end
    self.channelShorteningHooked = true
end

-- Disable Channel Shortening functionality
function module:DisableChannelShortening()
    if _G.RestoreChannelShorteningFormats then _G.RestoreChannelShorteningFormats() end
    if self.channelShorteningHooked then
        -- Restore original AddMessage functions
        if self.originalAddMessage then
            for i = 1, NUM_CHAT_WINDOWS do
                local chatFrame = _G["ChatFrame" .. i]
                if chatFrame and self.originalAddMessage[chatFrame] then
                    chatFrame.AddMessage = self.originalAddMessage[chatFrame]
                end
            end
            self.originalAddMessage = nil
        end
        self.channelShorteningHooked = false
    end
end

-- Apply Chat Copying settings
function module:ApplyChatCopyingSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    if db.copyOnCtrlClickEnabled == 1 then
        self:EnableChatCopying()
    else
        self:DisableChatCopying()
    end
end

-- Enable Chat Copying functionality
function module:EnableChatCopying()
    -- Устанавливаем глобальный флаг
    _G.SarychUI_ChatCopyingEnabled = true
    
    -- Вызываем функцию из functionality.lua если она доступна
    if _G.EnableChatCopying then
        _G.EnableChatCopying(true)
    end
end

-- Disable Chat Copying functionality
function module:DisableChatCopying()
    -- Отключаем глобальный флаг
    _G.SarychUI_ChatCopyingEnabled = false
    
    -- Вызываем функцию из functionality.lua если она доступна
    if _G.DisableChatCopying then
        _G.DisableChatCopying()
    end
end

-- Apply URL Copying settings
function module:ApplyUrlCopyingSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    if db.copyOnCtrlClickEnabled == 1 and db.urlCopyingEnabled == 1 then
        self:EnableUrlCopying()
    else
        self:DisableUrlCopying()
    end
end

-- Enable URL Copying functionality
function module:EnableUrlCopying()
    if _G.EnableUrlCopying then
        _G.EnableUrlCopying(true)
    end
end

-- Disable URL Copying functionality
function module:DisableUrlCopying()
    if _G.DisableUrlCopying then
        _G.DisableUrlCopying()
    end
end

-- Apply DataBar settings
function module:ApplyDataBarSettings()
    if _G.ApplyDataBarSettings then
        _G.ApplyDataBarSettings()
    end
end

function module:DisableDataBar()
    if _G.DisableDataBar then
        _G.DisableDataBar()
    end
end

-- Apply Fast Scroll settings
function module:ApplyFastScrollSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    if db.fastScrollEnabled == 1 then
        self:EnableFastScroll()
    else
        self:DisableFastScroll()
    end
end

-- Enable Fast Scroll functionality
function module:EnableFastScroll()
    if _G.EnableFastScroll then
        _G.EnableFastScroll(true)
    end
end

-- Disable Fast Scroll functionality
function module:DisableFastScroll()
    if _G.DisableFastScroll then
        _G.DisableFastScroll()
    end
end

-- Apply Spam Filter settings
function module:ApplySpamFilterSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    -- Используем правильное имя настройки из options.lua
    if db.spamFilterEnabled == 1 then
        self:EnableSpamFilter()
        -- Обновляем список паттернов при каждом применении настроек
        self:UpdateSpamFilterPatterns()

    else
        self:DisableSpamFilter()
    end
end

function module:ApplyForeignFactionFilterSettings()
    local db = SarychUI:GetModuleProfile(moduleName)
    if db and db.enabled
        and db.messageToolsEnabled ~= 0 and db.messageToolsEnabled ~= false
        and db.foreignFactionFilterEnabled == 1 then
        self:EnableForeignFactionFilter()
    else
        self:DisableForeignFactionFilter()
    end
end

function module:EnableForeignFactionFilter()
    if foreignFactionFilterRegistered or not ChatFrame_AddMessageEventFilter then return end
    UpdateForeignFactionLanguage()
    for i = 1, #foreignChatEvents do
        ChatFrame_AddMessageEventFilter(foreignChatEvents[i], ForeignFactionMessageFilter)
    end
    foreignFactionFilterRegistered = true
end

function module:DisableForeignFactionFilter()
    if not foreignFactionFilterRegistered then return end
    if ChatFrame_RemoveMessageEventFilter then
        for i = 1, #foreignChatEvents do
            ChatFrame_RemoveMessageEventFilter(foreignChatEvents[i], ForeignFactionMessageFilter)
        end
    end
    foreignFactionFilterRegistered = false
end

-- Update Spam Filter patterns
function module:UpdateSpamFilterPatterns()
    if _G.SarychUI_RefreshCachedSpamPatterns then
        _G.SarychUI_RefreshCachedSpamPatterns()
    end
end

-- Enable Spam Filter functionality
function module:EnableSpamFilter()
    if _G.EnableSpamFilter then
        _G.EnableSpamFilter(true)
    end
    
    if spamFilterRegistered then
        return
    end

    -- Регистрируем фильтр системных сообщений
    if _G.CHAT_MSG_SYSTEM_filter then
        ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", _G.CHAT_MSG_SYSTEM_filter)
        spamFilterRegistered = true
    end
end

-- Disable Spam Filter functionality
function module:DisableSpamFilter()
    if _G.DisableSpamFilter then
        _G.DisableSpamFilter()
    end
    
    if not spamFilterRegistered then
        return
    end

    -- Удаляем фильтр системных сообщений
    if _G.CHAT_MSG_SYSTEM_filter then
        ChatFrame_RemoveMessageEventFilter("CHAT_MSG_SYSTEM", _G.CHAT_MSG_SYSTEM_filter)
    end
    spamFilterRegistered = false
end

-- Apply Chat Wheel settings
function module:ApplyChatWheelSettings()
    if _G.SarychUI_ChatWheel and _G.SarychUI_ChatWheel.ApplySettings then
        _G.SarychUI_ChatWheel.ApplySettings()
    end
end

function module:DisableChatWheel()
    if _G.SarychUI_ChatWheel then
        if _G.SarychUI_ChatWheel.Close then
            _G.SarychUI_ChatWheel.Close()
        end
        if _G.SarychUI_ChatWheel.ApplySettings then
            _G.SarychUI_ChatWheel.ApplySettings()
        end
    end
end

-- Apply the key that toggles the complete chat window visibility
function module:ApplyChatVisibilitySettings()
    if _G.SarychUI_ChatVisibility and _G.SarychUI_ChatVisibility.ApplySettings then
        _G.SarychUI_ChatVisibility.ApplySettings()
    end
end

function module:DisableChatVisibility()
    if _G.SarychUI_ChatVisibility and _G.SarychUI_ChatVisibility.Disable then
        _G.SarychUI_ChatVisibility.Disable()
    end
end

-- Update ChatBar visibility based on Alt mode
function module:UpdateChatBarVisibility()
    if self.ChatBar then self.ChatBar:UpdateVisibility() end
end

-- Apply Chat Fading settings
function module:ApplyChatFadingSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    if db.visibleSecondsEnabled == 1 then
        self:EnableChatFading()
    else
        self:DisableChatFading()
    end
end

-- Enable Chat Fading functionality
function module:EnableChatFading()
    if _G.EnableChatFading then
        _G.EnableChatFading()
    end
end

-- Disable Chat Fading functionality
function module:DisableChatFading()
    if _G.DisableChatFading then
        _G.DisableChatFading()
    end
end

-- Apply Friends Button settings
function module:ApplyFriendsButtonSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then return end
    
    if db.chatButtonsAppearanceEnabled ~= 0 and db.chatButtonsAppearanceEnabled ~= false
        and db.friendsButtonModEnabled == 1 then
        self:EnableFriendsButtonHiding()
    else
        self:DisableFriendsButtonHiding()
    end
end

-- Enable Friends Button Hiding functionality
function module:EnableFriendsButtonHiding()
    if _G.EnableFriendsButtonHiding then
        _G.EnableFriendsButtonHiding()
    end
end

-- Disable Friends Button Hiding functionality
function module:DisableFriendsButtonHiding()
    if _G.DisableFriendsButtonHiding then
        _G.DisableFriendsButtonHiding()
    end
end

-- Apply Bottom Button settings
function module:ApplyBottomButtonSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then 
        return 
    end
    
    if db.chatButtonsAppearanceEnabled ~= 0 and db.chatButtonsAppearanceEnabled ~= false
        and db.hideChatBottomButtonEnabled == 1 then
        self:EnableBottomButtonHiding()
    else
        self:DisableBottomButtonHiding()
    end
end

-- Enable Bottom Button Hiding functionality
function module:EnableBottomButtonHiding()
    if _G.EnableBottomButtonHiding then
        _G.EnableBottomButtonHiding()
    end
end

-- Disable Bottom Button Hiding functionality
function module:DisableBottomButtonHiding()
    if _G.DisableBottomButtonHiding then
        _G.DisableBottomButtonHiding()
    end
end

-- Apply Scroll Buttons settings
function module:ApplyScrollButtonsSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then 
        return 
    end
    
    if db.chatButtonsAppearanceEnabled ~= 0 and db.chatButtonsAppearanceEnabled ~= false
        and db.hideChatScrollButtonsEnabled == 1 then
        self:EnableScrollButtonsHiding()
    else
        self:DisableScrollButtonsHiding()
    end
end

-- Enable Scroll Buttons Hiding functionality
function module:EnableScrollButtonsHiding()
    if _G.EnableScrollButtonsHiding then
        _G.EnableScrollButtonsHiding()
    end
end

-- Disable Scroll Buttons Hiding functionality
function module:DisableScrollButtonsHiding()
    if _G.DisableScrollButtonsHiding then
        _G.DisableScrollButtonsHiding()
    end
end

--- Apply Chat Frame Button settings
function module:ApplyChatFrameButtonSettings()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db then 
        return 
    end
    
    if (SarychUI.ChatEdgeLayout and SarychUI.ChatEdgeLayout:IsEnabled())
        or (db.chatButtonsAppearanceEnabled ~= 0 and db.chatButtonsAppearanceEnabled ~= false
        and db.hideChatFrameButtonEnabled == 1) then
        self:EnableChatFrameButtonHiding()
    else
        self:DisableChatFrameButtonHiding()
    end
end

--- Enable Chat Frame Button Hiding functionality
function module:EnableChatFrameButtonHiding()
    if _G.EnableChatFrameButtonHiding then
        _G.EnableChatFrameButtonHiding()
    end
end

--- Disable Chat Frame Button Hiding functionality
function module:DisableChatFrameButtonHiding()
    if _G.DisableChatFrameButtonHiding then
        _G.DisableChatFrameButtonHiding()
    end
end

function module:ApplyChatTabFontSizeMenuSettings()
    if _G.ApplyChatTabFontSizeMenuSettings then
        _G.ApplyChatTabFontSizeMenuSettings()
    end
end

function module:DisableChatTabFontSizeMenu()
    if _G.DisableChatTabFontSizeMenu then
        _G.DisableChatTabFontSizeMenu()
    end
end

function module:ApplyChatCharCountSettings()
    if _G.ApplyChatCharCountSettings then
        _G.ApplyChatCharCountSettings()
    end
end

function module:DisableChatCharCount()
    if _G.DisableChatCharCount then
        _G.DisableChatCharCount()
    end
end

function module:ApplyEmotionSettings()
    if _G.ApplyEmotionSettings then
        _G.ApplyEmotionSettings()
    end
end

function module:DisableEmotionSettings()
    if _G.DisableEmotionIcons then
        _G.DisableEmotionIcons()
    end
    if _G.DisableEmotionPicker then
        _G.DisableEmotionPicker()
    end
end

function module:ApplyClassMentions()
    if _G.ApplyClassMentions then
        _G.ApplyClassMentions()
    end
end

function module:DisableClassMentions()
    self:ApplyAlwaysClassColor(false)
    if _G.ApplyClassMentions then
        _G.ApplyClassMentions()
    end
end
