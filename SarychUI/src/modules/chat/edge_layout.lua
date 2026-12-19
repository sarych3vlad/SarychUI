-- Edge layout uses the native background as its screen boundary. No idle driver.
local Layout = {}
SarychUI.ChatEdgeLayout = Layout
local saved, hiddenTabs, hiddenInputs = {}, {}, {}
local updating, suspended = false, false

function Layout:IsEnabled()
    local db = SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules
        and SarychUI.db.profile.modules.chat
    return not suspended and db and db.enabled and db.edgeLayoutEnabled == true
end

local function Host(editBox)
    local frame = editBox and (editBox.chatFrame or editBox:GetParent())
    if frame and frame.isDocked then
        return SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME or frame
    end
    return frame
end

function Layout:MenuOnRight(editBox)
    local frame = Host(editBox)
    local x = frame and frame:GetCenter()
    local center = UIParent:GetCenter()
    return x and center and x * frame:GetEffectiveScale() <= center * UIParent:GetEffectiveScale()
end

local function SavePoints(frame)
    local points = {}
    for i = 1, frame:GetNumPoints() do points[i] = { frame:GetPoint(i) } end
    return points
end

local function RestoreTabs()
    for frame, shown in pairs(hiddenTabs) do
        hiddenTabs[frame] = nil
        if shown then frame:Show() end
    end
end

local function HideTab(frame)
    if not frame or hiddenTabs[frame] ~= nil then return end
    hiddenTabs[frame] = frame:IsShown()
    if not frame.sarychEdgeHideHook then
        frame.sarychEdgeHideHook = true
        frame:HookScript("OnShow", function(self)
            if hiddenTabs[self] ~= nil then self:Hide() end
        end)
    end
    frame:Hide()
end

local function Restore()
    RestoreTabs()
    for frame, state in pairs(saved) do
        frame:SetClampRectInsets(unpack(state.insets))
        frame:SetClampedToScreen(state.clamped)
        local eb = state.editBox
        if eb then
            eb:ClearAllPoints()
            for _, point in ipairs(state.points) do eb:SetPoint(unpack(point)) end
        end
        saved[frame] = nil
    end
    local lastActive = ChatEdit_GetLastActiveWindow and ChatEdit_GetLastActiveWindow()
    for eb in pairs(hiddenInputs) do
        hiddenInputs[eb] = nil
        if not lastActive or eb == lastActive then eb:Show() end
    end
end

local function EachChat(callback)
    -- CHAT_FRAMES also includes temporary whisper/conversation windows in 3.3.5.
    local primary = DEFAULT_CHAT_FRAME or _G.ChatFrame1
    local foundPrimary = false
    if CHAT_FRAMES then
        for _, name in ipairs(CHAT_FRAMES) do
            local frame = _G[name]
            if frame == primary then foundPrimary = true end
            callback(frame)
        end
    else
        for i = 1, NUM_CHAT_WINDOWS or 10 do
            local frame = _G["ChatFrame" .. i]
            if frame == primary then foundPrimary = true end
            callback(frame)
        end
    end
    if not foundPrimary then callback(primary) end
end

local function Prepare(frame)
    if not frame then return end
    local eb = frame.editBox or _G[frame:GetName() .. "EditBox"]
    if not saved[frame] then
        saved[frame] = { insets = { frame:GetClampRectInsets() },
            clamped = frame:IsClampedToScreen(), editBox = eb,
            points = eb and SavePoints(eb) }
    end
    -- FloatingBorderedFrame background extends -2/+3 horizontally and -6 below.
    -- Retain enough room above for the input and native tabs.
    frame:SetClampRectInsets(-2, 3, math.max(38, saved[frame].insets[3] or 0), -6)
    frame:SetClampedToScreen(true)
    if eb then
        local host = Host(eb) or frame
        eb:ClearAllPoints()
        eb:SetPoint("BOTTOMLEFT", host, "TOPLEFT", -2, 3)
        eb:SetPoint("BOTTOMRIGHT", host, "TOPRIGHT", 3, 3)
        -- IM chat style otherwise leaves an inactive input over the restored tabs.
        local active = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
        if eb == active then
            hiddenInputs[eb] = nil
        elseif eb:IsShown() then
            hiddenInputs[eb] = true
            eb:Hide()
        end
    end
end

-- Wrath anchors the toast to the outside of the chat button strip.
-- Native margin: 35 chat inset - 4 gap - 29 strip width + 1 toast offset.
-- Clamp the shared toast only during our friend notifications. This keeps
-- Blizzard's anchor (including top/bottom flips) live throughout a drag.
local toastBounds
local function RestoreToast()
    if not toastBounds then return end
    BNToastFrame:SetClampRectInsets(unpack(toastBounds.insets))
    BNToastFrame:SetClampedToScreen(toastBounds.clamped)
    toastBounds = nil
end

local function UpdateToast()
    local toast = BNToastFrame
    if not toast or not toast:IsShown() or not Layout:IsEnabled()
        or (toast.toastType ~= "SarychUI_FriendOnline" and toast.toastType ~= "SarychUI_FriendOffline") then
        RestoreToast()
        return
    end
    if not toastBounds then
        toastBounds = { insets = { toast:GetClampRectInsets() }, clamped = toast:IsClampedToScreen() }
    end
    local old = toastBounds.insets
    local margin = 3 * UIParent:GetEffectiveScale() / toast:GetEffectiveScale()
    toast:SetClampRectInsets(math.min(old[1], -margin), math.max(old[2], margin), old[3], old[4])
    toast:SetClampedToScreen(true)
end

if BNToastFrame and type(BNToastFrame_Show) == "function" then
    -- The native Show function assigns toastType after the frame's OnShow.
    hooksecurefunc("BNToastFrame_Show", UpdateToast)
    BNToastFrame:HookScript("OnHide", RestoreToast)
end

function Layout:Update()
    if updating then return end
    if not self:IsEnabled() and not next(saved) then return end
    updating = true
    if self:IsEnabled() then
        RestoreTabs()
        EachChat(Prepare)
        local active = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
        local host = active and Host(active)
        if host then
            if host.isDocked or host == DEFAULT_CHAT_FRAME then
                HideTab(GENERAL_CHAT_DOCK)
                EachChat(function(frame)
                    if frame and (frame.isDocked or frame == DEFAULT_CHAT_FRAME) then
                        HideTab(_G[frame:GetName() .. "Tab"])
                    end
                end)
            else
                HideTab(_G[host:GetName() .. "Tab"])
            end
        end
    else
        Restore()
    end
    UpdateToast()
    if _G.FB_ApplyChatFrameButtonSetting then _G.FB_ApplyChatFrameButtonSetting() end
    updating = false
end

function Layout:Apply()
    suspended = false
    self:Update()
end

function Layout:Disable()
    suspended = true
    self:Update()
end

local function Update() Layout:Update() end
for _, name in ipairs({ "ChatEdit_ActivateChat", "ChatEdit_DeactivateChat",
    "FCFDock_SelectWindow", "FCFDock_UpdateTabs", "FCF_OpenTemporaryWindow",
    "FCF_Close", "FCF_StopDragging", "FCF_RestorePositionAndDimensions" }) do
    if type(_G[name]) == "function" then hooksecurefunc(name, Update) end
end
-- Blizzard already calls this while dragging; reuse it to switch sides at center.
if type(FCF_UpdateButtonSide) == "function" then
    hooksecurefunc("FCF_UpdateButtonSide", function()
        if not Layout:IsEnabled() then return end
        local active = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
        local button = _G.ChatFrameMenuButton
        local wanted = active and (Layout:MenuOnRight(active) and "LEFT" or "RIGHT")
        if wanted and button and button:GetPoint(1) ~= wanted
            and _G.FB_ApplyChatFrameButtonSetting then
            _G.FB_ApplyChatFrameButtonSetting()
        end
    end)
end
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("UPDATE_CHAT_WINDOWS")
events:RegisterEvent("UPDATE_FLOATING_CHAT_WINDOWS")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:SetScript("OnEvent", Update)
