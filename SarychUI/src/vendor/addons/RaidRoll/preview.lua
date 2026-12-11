-- Interactive demo: native windows, renderers and handlers, isolated roll data.
local preview = {}
SarychUI_RaidRollTest = preview

-- Only RaidRoll imports these functions. Never replace shared Blizzard APIs.
SarychUI_RaidRollIO = {}
for _, name in ipairs({"SendChatMessage", "SendAddonMessage", "RandomRoll", "GiveMasterLoot", "GuildRoster"}) do
    SarychUI_RaidRollIO[name] = function(...) return preview:Dispatch(name, ...) end
end

function preview:Dispatch(action, ...)
    if not self.state then return _G[action](...) end
    if self.restoring then return end
    if action == "RandomRoll" then
        local low, high = ...
        return RR_ARollHasOccured(UnitName("player"), math.random(low, high), low, high)
    end
    if action == "SendChatMessage" and DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff80c0ffRaidRoll Test:|r " .. tostring((...)))
    end
    -- Addon requests and loot awards stay local during the demo as well.
end

local extraState = {MaxPlayers=true, MaxPlayersValue=true, HasRolled=true,
    Roll_Number=true, _RR=true, l_RR_DisplayID=true, Current_Window=true, Loot_MaxNumber=true}

local function IsData(name, value)
    if type(name) ~= "string" then return false end
    if not (extraState[name] or name:match("^RR_") or name:match("^rr_")
        or name:match("^RaidRoll_") or name:match("^Raid_Roll_") or name:match("^Roller")) then return false end
    local kind = type(value)
    return kind ~= "function" and kind ~= "userdata"
        and not (kind == "table" and value.GetObjectType)
end

local function Copy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for k, v in pairs(value) do result[k] = Copy(v, seen) end
    return result
end

local function Remember(fn)
    preview.state.undo[#preview.state.undo + 1] = fn
end

local function SaveRegion(region, saveSize)
    local shown = region:IsShown()
    local width, height = region:GetWidth(), region:GetHeight()
    local text = region.GetText and region:GetText()
    Remember(function()
        if region.SetText then region:SetText(text or "") end
        -- FontStrings may be auto-sized: setting their measured width would
        -- permanently clip the next real item's name after leaving the demo.
        if saveSize then region:SetWidth(width); region:SetHeight(height) end
        if shown then region:Show() else region:Hide() end
    end)
end

local function SaveFrame(frame, seen)
    if not frame or seen[frame] then return end
    seen[frame] = true
    -- Never detach OnShow/OnEnter/OnClick: they include the real skin hooks.
    local update = frame:GetScript("OnUpdate")
    Remember(function() frame:SetScript("OnUpdate", update) end)
    SaveRegion(frame, true)
    local scale = frame:GetScale()
    Remember(function() frame:SetScale(scale) end)
    if frame.GetChecked then
        local checked = frame:GetChecked()
        Remember(function() frame:SetChecked(checked) end)
    end
    if frame.IsEnabled then
        local enabled = frame:IsEnabled()
        Remember(function() if enabled then frame:Enable() else frame:Disable() end end)
    end
    if frame.GetMinMaxValues then
        local low, high = frame:GetMinMaxValues()
        local value = frame:GetValue()
        Remember(function()
            -- Restore a slider without running its scroll handler on real data.
            local callback = frame:GetScript("OnValueChanged")
            frame:SetScript("OnValueChanged", nil)
            frame:SetMinMaxValues(low, high); frame:SetValue(value)
            frame:SetScript("OnValueChanged", callback)
        end)
    end
    for _, region in ipairs({frame:GetRegions()}) do SaveRegion(region) end
    for _, child in ipairs({frame:GetChildren()}) do SaveFrame(child, seen) end
end

local function SaveWindows()
    local seen = {}
    -- Includes the legacy options checkboxes that the native buttons synchronize.
    for name, value in pairs(_G) do
        if type(name) == "string" and (name:match("^RR_") or name:match("^RaidRoll_") or name:match("^Raid_Roll_"))
            and (type(value) == "table" or type(value) == "userdata") and value.GetObjectType
            and value:IsObjectType("Frame") then SaveFrame(value, seen) end
    end
    for _, frame in ipairs({RR_RollFrame, RR_LOOT_FRAME, RR_NAME_FRAME}) do
        local strata = frame:GetFrameStrata()
        Remember(function() frame:SetFrameStrata(strata) end)
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
    end
    for i = 1, 4 do
        local icon = _G["RR_LootIcon" .. i]
        local backdrop = icon:GetBackdrop()
        Remember(function() icon:SetBackdrop(backdrop) end)
    end
    -- These independent timers must not execute a real request on demo data.
    for _, frame in ipairs({RR_SendRequestFrame, Raid_Roll_AutoUpdate, RR_UpdateNAME_FRAME}) do
        local update = frame:GetScript("OnUpdate")
        Remember(function() frame:SetScript("OnUpdate", update) end)
        frame:SetScript("OnUpdate", nil)
    end
    if StaticPopupDialogs then
        for _, name in ipairs({"RaidRollGiveLoot", "WannaMarkThem", "Clear_Marks", "Clear_Rolls"}) do
            local original = StaticPopupDialogs[name]
            Remember(function()
                StaticPopup_Hide(name)
                StaticPopupDialogs[name] = original
            end)
        end
    end
end

local function Seed()
    local items = {
        {49623, "Shadowmourne", "INV_Axe_113"},
        {50730, "Glorenzelg", "INV_Sword_154"},
        {50734, "Royal Scepter of Terenas II", "INV_Mace_115"},
        {50362, "Deathbringer's Will", "INV_Jewelry_Trinket_04"},
    }
    for i, item in ipairs(items) do
        local _, link, _, _, _, _, _, _, _, icon = GetItemInfo(item[1])
        item.link = link or ((i == 1 and "|cffff8000" or "|cffa335ee") .. "|Hitem:" .. item[1]
            .. ":0:0:0:0:0:0:0|h[" .. item[2] .. "]|h|r")
        item.icon = icon or ("Interface\\Icons\\" .. item[3])
    end
    local names = {"Arthas", "Jaina", "Thrall", "Sylvanas", "Uther", "Varian",
        "Tyrande", "Malfurion", "Illidan", "Anduin"}
    local colors = {"C41F3B", "69CCF0", "0070DE", "ABD473", "F58CBA", "C79C6E", "FFFFFF", "FF7D0A", "FFF569", "FFFFFF"}
    for _, key in ipairs({"rr_Roll", "rr_PlayersRolled", "rr_Item", "rr_playername", "RollerRoll",
        "RollerName", "RollerGroup", "MaxPlayers", "RollerFirst", "RollerRank", "RollerRankIndex",
        "HasRolled", "Roll_Number", "RR_LegitRoll", "RaidRoll_LegitRoll", "RollerColor",
        "RR_EPGPAboveThreshold", "RR_EPGP_PRValue", "RR_RollData", "RR_IgnoredList"}) do _G[key] = {} end
    for id = 0, 2 do
        rr_Item[id] = items[id + 1].link
        MaxPlayers[id] = #names + 1 -- native slider includes a trailing empty row
        rr_PlayersRolled[id] = #names
        for _, key in ipairs({"rr_Roll", "rr_playername", "RollerName", "RollerRoll", "RollerGroup", "RollerFirst", "RollerRank",
            "RollerRankIndex", "Roll_Number", "RaidRoll_LegitRoll", "RollerColor", "RR_EPGPAboveThreshold",
            "RR_EPGP_PRValue", "RR_RollData", "HasRolled"}) do _G[key][id] = {} end
        for i = 1, #names + 1 do
            local name = names[i] or ""
            RollerName[id][i], RollerRoll[id][i] = name, name ~= "" and (101 - i * 7 - id) or 0
            if name ~= "" then
                rr_Roll[id][name], rr_playername[id][i] = RollerRoll[id][i], name
            end
            RollerFirst[id][i], RaidRoll_LegitRoll[id][i] = true, true
            RollerGroup[id][i], RollerRank[id][i], RollerRankIndex[id][i] = math.ceil(i / 5), "Test", 10
            Roll_Number[id][i], HasRolled[id][name] = 1, 1
            RollerColor[id][i] = "|cff" .. (colors[i] or "FFFFFF")
            RR_EPGPAboveThreshold[id][i], RR_EPGP_PRValue[id][i] = true, 100 - i * 5
            RR_RollData[id][i] = {LowHigh="(1-100)", EPGPValues="Test"}
        end
    end
    rr_rollID, rr_CurrentRollID, RR_ScrollOffset, MaxPlayersValue = 2, 2, 0, #names + 1
    RR_Timestamp, RR_Doing_a_New_Roll, RR_RollCountdown = time() - 15, false, false
    RR_AnnounceCountdowns, RR_HasAnnounced_10_Sec, RR_HasAnnounced_5_Sec = false, false, false
    RR_Has_Rolled, RR_Rolling_on_item, _RR = false, true, nil
    RaidRoll_DBPC[UnitName("player")].RR_Roll_Tracking_Enabled = true
    local loot = {["CURRENT WINDOW"]=1, ["TOTAL WINDOWS"]=3}
    RaidRoll_DB.Loot = loot
    for page = 1, 3 do
        loot[page] = {["MOB NAME"]="Test #" .. page, ["LOOTER NAME"]=UnitName("player"), ["TOTAL ITEMS"]=7}
        for i = 1, 7 do
            local item = items[((page + i - 2) % #items) + 1]
            loot[page]["ITEM_" .. i] = {ITEMLINK=item.link, ICON=item.icon, WINNER="-", RECEIVED="-"}
        end
    end
end

function preview:IsTestModeEnabled()
    return self.state ~= nil
end

function preview:StopTestMode()
    local state = self.state
    if not state or self.restoring then return end
    self.restoring = true
    -- Original tables retain their identities and were never mutated by the demo.
    for name, value in pairs(_G) do
        if IsData(name, value) and state.data[name] == nil then _G[name] = nil end
    end
    for name, value in pairs(state.data) do _G[name] = value end
    local firstError
    for i = #state.undo, 1, -1 do
        local ok, err = pcall(state.undo[i])
        if not ok then firstError = firstError or err end
    end
    self.state, self.restoring = nil, nil
    if self.events then self.events:UnregisterAllEvents() end
    if GameTooltip then GameTooltip:Hide() end
    local core = SarychUI and SarychUI.OptionsCore
    if core then
        core._renderedId = nil
        if not SarychUI._stoppingOptionsTests and core.ScheduleSmartRefresh then core:ScheduleSmartRefresh() end
    end
    if firstError then geterrorhandler()(firstError) end
end

function preview:StartTestMode()
    if self.state or RaidRollEnabled == false or not RR_NAME_FRAME or not RR_LootIcon4 then return end
    -- Skin hidden windows too, before taking the snapshot. No OnShow hook is removed.
    SarychUI_RefreshRaidRollSkin()
    self.state = {data={}, undo={}}
    for name, value in pairs(_G) do
        if IsData(name, value) then self.state.data[name] = value end
    end
    local copies = {}
    for name, value in pairs(self.state.data) do _G[name] = Copy(value, copies) end
    local ok, err = pcall(function()
        SaveWindows()
        Seed()
        RaidRoll_Slider:SetValue(1)
        RR_Display(rr_CurrentRollID)
        RR_Update_Name_Frame(rr_CurrentRollID)
        RaidRoll_Window_Scroll(0)
        RR_LOOT_FRAME:Show()
        RR_Loot_GotoWindow("First")
        SarychUI_RefreshRaidRollSkin()
        if not self.events then
            self.events = CreateFrame("Frame")
            self.events:SetScript("OnEvent", function() self:StopTestMode() end)
        end
        self.events:RegisterEvent("PLAYER_LOGOUT")
    end)
    if not ok then self:StopTestMode(); geterrorhandler()(err) end
end
