-- Automatic reports require a native error window. Routine blocked actions and
-- intercepted Lua errors are reported only with explicit additional diagnostics.

local PREFIX = "|cffff8800[SUI Lockdown]|r"
_G.SarychUI_DebugLockdown = false

local REPEAT_SECONDS, MAX_RECENT = 10, 32
local recent, recentOrder, recentIndex = {}, {}, 0
local reportNumber, reporting = 0, false
-- Attach startup context only to reports requested through diagnostics.
local reloadTraceStarted = GetTime and GetTime() or 0
local reloadPhase, lastLoadedAddon = "loading", nil

local function GetSystemConfig(create)
	local profile = SarychUI and SarychUI.db and SarychUI.db.profile
	if type(profile) ~= "table" then
		return nil
	end
	if create and type(profile.system) ~= "table" then
		profile.system = {}
	end
	return profile.system
end

local RefreshRuntime
local function IsEnabled()
    return _G.SarychUI_DebugLockdown == true
end

local function SetEnabled(enabled)
	enabled = enabled and true or false
	_G.SarychUI_DebugLockdown = enabled
	local system = GetSystemConfig(true)
	if system then
		system.lockdownErrorSearch = enabled
	end
	if RefreshRuntime then RefreshRuntime(enabled) end
	return enabled
end

function SarychUI:IsLockdownErrorSearchEnabled()
	return IsEnabled()
end

function SarychUI:SetLockdownErrorSearchEnabled(enabled)
	return SetEnabled(enabled)
end

-- Saved opt-in is applied only after AceDB selects the active profile.
function SarychUI:ApplyLockdownErrorSearchSettings()
	local profile = self.db and self.db.profile
	if type(profile) ~= "table" then return end
	local system = GetSystemConfig(false)
	SetEnabled(system and (system.lockdownErrorSearch == true or system.lockdownErrorSearch == 1) or false)
end

-- Keep the earliest vehicle block in a burst, even if later errors
-- scroll it out of the chat history. No frame references or saved data.
local firstVehicle, lastVehicleTime, capturing
local exitTime, exitPhase, quietCapture, exitReport
local function Chat(msg)
    if capturing and #capturing < 48 then capturing[#capturing+1] = msg end
    if quietCapture then return end
	if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
		DEFAULT_CHAT_FRAME:AddMessage(msg)
	elseif print then
		print(msg)
	end
end

-- Optional client APIs may be absent or replaced by another addon.
local function Call(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
end

local function Text(value)
    if value == nil then return "?" end
    return (tostring(value):sub(1, 500):gsub("[\r\n]", " "):gsub("|", "||"))
end

local function IsCombatReloadTrace()
    local elapsed = (Call(GetTime) or 0) - reloadTraceStarted
    return IsEnabled() and elapsed >= 0 and elapsed <= 30
        and (Call(InCombatLockdown) or Call(UnitAffectingCombat, "player"))
end

local function Flag(value)
    if value == nil then return "?" end
    return value and "да" or "нет"
end

local function IsSecurityError(message)
    if type(message) ~= "string" then return false end
    local lower = (strlower or string.lower)(message)
    return lower:find("protected", 1, true) or lower:find("forbidden", 1, true)
        or lower:find("заблокир", 1, true) or lower:find("защищен", 1, true)
        or (lower:find("sarychui", 1, true) and lower:find("action", 1, true))
end

local function PrintStack(stack, luaError)
    if type(stack) ~= "string" or stack == "" then
        Chat(PREFIX .. " стек недоступен")
        return
    end
    Chat(PREFIX .. (luaError and " стек в момент Lua-ошибки:" or " стек в момент блокировки:"))
    local n = 0
    for line in string.gmatch(stack, "[^\n]+") do
        n = n + 1
        if n > (luaError and 32 or 12) then break end
        Chat("|cffaaaaaa  " .. Text(line) .. "|r")
    end
end

-- Read-only, bounded snapshot. Recorded writers are clues, not proof of the
-- original taint source; an event stack cannot reconstruct prior writes.
local function IsVehicleReport(func, stack)
    if exitReport then return true end
    -- The client reports the callback name, not the animated frame/method.
    if type(stack) == "string" and stack:find("AnimationSystem.lua:", 1, true) then return true end
    if type(func) ~= "string" then return false end
    for _, name in ipairs({ "MainMenu", "Possess", "Shapeshift", "Vehicle", "MultiBar", "PetFrame", "PlayerFrame" }) do
        if func:find(name, 1, true) then return true end
    end
    return false
end

local function PrintSecuritySnapshot(func, stack)
    local focus = Call(GetMouseFocus)
    local parent = focus and Call(focus.GetParent, focus)
    Chat(PREFIX .. " под курсором=" .. Text(focus and Call(focus.GetName, focus))
        .. " | родитель=" .. Text(parent and Call(parent.GetName, parent)))
    if type(issecurevariable) ~= "function" then
        Chat(PREFIX .. " снимок taint недоступен: нет issecurevariable")
        return
    end

    local shown, failed, checked = 0, 0, {}
    local function Check(object, field, label)
        if not object or shown >= 8 then return end
        local fields = checked[object]
        if fields and fields[field] then return end
        if not fields then fields = {}; checked[object] = fields end
        fields[field] = true
        local ok, secure, writer = pcall(issecurevariable, object, field)
        if not ok then failed = failed + 1
        elseif secure == false or (secure == nil and writer ~= nil) then
            shown = shown + 1
            Chat(PREFIX .. " taint " .. Text(label) .. " <- " .. Text(writer))
        end
    end
    local function CheckFrame(frame, label)
        if not frame then return end
        for _, field in ipairs({ "Show", "Hide", "SetPoint", "SetParent", "SetAttribute",
            "action", "buttonType", "isBonus", "alwaysBonus", "eventsRegistered",
            "rangeTimer", "feedback_action", "UpdateTooltip", "SetNormalTexture" }) do
            Check(frame, field, label .. "." .. field)
        end
    end

    if type(func) == "string" and func:match("^PickupInventoryItem") then
        local slot = PaperDollFrameItemFlyout and PaperDollFrameItemFlyout.button
        Chat(PREFIX .. " экипировка | слот=" .. Text(slot and Call(slot.GetID, slot))
            .. " | предмет на курсоре=" .. Flag(Call(CursorHasItem)))
        for _, name in ipairs({ "GetInventoryItemCooldown", "GetInventoryItemID", "GetInventoryItemTexture",
                "GetContainerItemCooldown", "EquipmentManager_RunAction", "PaperDollFrameItemFlyoutButton_OnClick" }) do
            Check(_G, name, name)
        end
        Check(PaperDollFrameItemFlyout, "button", "PaperDollFrameItemFlyout.button")
        Check(slot, "hasItem", "equipmentSlot.hasItem")
        Check(slot, "ignored", "equipmentSlot.ignored")
        Check(focus, "id", "mouseFocus.id")
        Check(focus, "location", "mouseFocus.location")
    end
    local petSlot = type(func) == "string" and func:match("^PetActionButton(%d+)[:%.]")
    if petSlot or (type(stack) == "string" and stack:find("PetActionBar_Update", 1, true)) then
        -- The previous slot can taint execution before the reported Show.
        Check(PetActionBarFrame, "showgrid", "PetActionBarFrame.showgrid")
        for _, name in ipairs({"PetActionBar_Update", "GetPetActionInfo", "AutoCastShine_AutoCastStart",
                "AutoCastShine_AutoCastStop", "AUTOCAST_SHINES", "SetDesaturation"}) do
            Check(_G, name, name)
        end
        for i = 1, math.min(tonumber(petSlot) or 10, 10) do
            local name = "PetActionButton" .. i
            Check(_G, name, name)
            Check(_G[name], "SetNormalTexture", name .. ".SetNormalTexture")
            Check(_G, name .. "Shine", name .. "Shine")
        end
    end
    if IsVehicleReport(func, stack) then
        -- These inputs precede the blocked Show/SetPoint in the native vehicle
        -- transition. Inspect them before unrelated buttons exhaust the budget.
        for _, name in ipairs({ "SHOW_MULTI_ACTIONBAR_1", "SHOW_MULTI_ACTIONBAR_2",
            "SHOW_MULTI_ACTIONBAR_3", "SHOW_MULTI_ACTIONBAR_4", "ALWAYS_SHOW_MULTIBARS" }) do
            Check(_G, name, name)
        end
        for _, name in ipairs({ "MainMenuBar", "VehicleMenuBar", "MultiBarRight", "VehicleSeatIndicator", "PlayerFrame", "PetFrame" }) do
            Check(_G, name, name)
            local frame = _G[name]
            for _, field in ipairs({ "state", "busy", "animComplete", "skin", "animating",
                "animStartTime", "animReverse", "animPostFunc", "ignoreFramePositionManager",
                "inSeat", "inSequence", "animFinished", "unit" }) do
                Check(frame, field, name .. "." .. field)
            end
        end
        for _, field in ipairs({"showgrid","mode","slideTimer","completed","locked","ctrlPressed"}) do
            Check(PetActionBarFrame, field, "PetActionBarFrame." .. field)
        end
        for _, name in ipairs({ "AuraButton_Update", "RefreshDebuffs", "BuffFrame_Update",
            "BUFF_ACTUAL_DISPLAY", "DEBUFF_ACTUAL_DISPLAY", "CONSOLIDATE_BUFFS" }) do
            Check(_G, name, name)
        end
        for _, name in ipairs({ "PETACTIONBAR_XPOS", "PETACTIONBAR_YPOS", "PetFrame_Update",
            "UnitFrame_SetUnit", "UnitFrame_Update", "PlayerFrame_Update", "PetActionBar_UpdatePositionValues" }) do
            Check(_G, name, name)
        end
        for _, name in ipairs({ "PlayerFrameHealthBar", "PlayerFrameManaBar", "PetFrameHealthBar", "PetFrameManaBar" }) do
            for _, field in ipairs({ "unit", "lockValues", "lockColor", "powerType", "showNumeric",
                "forceShow", "textLockable", "TextString", "isZero", "zeroText", "value" }) do
                Check(_G[name], field, name .. "." .. field)
            end
        end
        for _, name in ipairs({ "MainMenuBar_OnEvent", "MainMenuBar_UpdateArt",
            "MainMenuBar_ToVehicleArt", "MainMenuBar_ToPlayerArt", "MainMenuBar_AnimFinished",
            "PlayerFrame_AnimateOut", "PlayerFrame_AnimFinished", "PlayerFrame_UpdateArt",
            "PlayerFrame_SequenceFinished", "PlayerFrame_ToVehicleArt", "PlayerFrame_ToPlayerArt",
            "SetUpAnimation", "PossessBar_Update", "ShowBonusActionBar", "HideBonusActionBar",
            "MultiActionBar_Update", "VehicleMenuBar_SetSkin", "UIParent_ManageFramePositions" }) do
            Check(_G, name, name)
        end
        for _, name in ipairs({ "MainMenuBar", "VehicleMenuBar", "MultiBarRight", "VehicleSeatIndicator", "PlayerFrame", "PetFrame" }) do
            CheckFrame(_G[name], name)
        end
    end

    if type(func) == "string" then
        local objectName, method = func:match("^([%a_][%w_]*)[:%.]([%a_][%w_]*)")
        if objectName then
            local object = _G[objectName]
            Check(_G, objectName, objectName)
            if type(object) == "table" then
                Check(object, method, objectName .. "." .. method)
                CheckFrame(object, objectName)
            end
        else
            local name = func:match("^([%a_][%w_]*)")
            if name then Check(_G, name, name) end
        end
    end
    CheckFrame(focus, "mouseFocus")
    if parent ~= focus then CheckFrame(parent, "mouseFocus.parent") end
    for _, name in ipairs({ "CreateFrame", "UseAction", "CastSpellByName",
        "ActionButton_CalculateAction", "ChatEdit_SendText", "ChatEdit_ParseText",
        "SecureCmdOptionParse", "GetItemInfo", "GetMacroInfo", "MacroFrame_SaveMacro",
        "GetActionInfo", "MacroEditBox", "SecureCmdList" }) do
        Check(_G, name, name)
    end
    Check(_G.SecureCmdList, "CASTSEQUENCE", "SecureCmdList.CASTSEQUENCE")
    Check(_G.SecureCmdList, "CAST", "SecureCmdList.CAST")
    for _, field in ipairs({ "SetText", "GetText", "SetAttribute", "GetAttribute" }) do
        Check(_G.MacroEditBox, field, "MacroEditBox." .. field)
    end
    -- Keyboard actions need not belong to the frame under the mouse.
    for _, prefix in ipairs({ "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
        "MultiBarLeftButton", "MultiBarRightButton", "BonusActionButton" }) do
        for i = 1, 12 do
            if shown >= 8 then break end
            CheckFrame(_G[prefix .. i], prefix .. i)
        end
    end
    if shown >= 8 then
        Chat(PREFIX .. " снимок ограничен первыми 8 заражёнными полями")
    elseif shown == 0 then
        Chat(PREFIX .. " в проверенных полях taint не обнаружен; это не исключает заражение других данных")
    end
    if failed > 0 then Chat(PREFIX .. " недоступных проверок полей: " .. failed) end
end

local function PrintLockdown(source, addon, func, stack, now, repeats)
    if IsCombatReloadTrace() then
        Chat(PREFIX .. " временная диагностика combat-reload | этап=" .. Text(reloadPhase)
            .. " | последний ADDON_LOADED=" .. Text(lastLoadedAddon)
            .. " | после загрузки=" .. Text(now - reloadTraceStarted) .. " сек.")
    end
    local luaError = source == "LuaError"
    local security = not luaError or IsSecurityError(func)
    reportNumber = reportNumber + 1
    Chat(string.format("%s #%d %s | аддон по данным клиента=%s | %s=%s",
        PREFIX, reportNumber, Text(source), Text(addon), luaError and "ошибка" or "функция", Text(func)))
    local version, build = Call(GetBuildInfo)
    local _, instanceType = Call(IsInInstance)
    Chat(string.format("%s SUI=%s diag=6 | клиент=%s/%s | locale=%s | t=%.1f | бой=%s lockdown=%s | зона=%s",
        PREFIX, Text(Call(GetAddOnMetadata, "SarychUI", "Version")), Text(version), Text(build),
        Text(Call(GetLocale)), now, Flag(Call(UnitAffectingCombat, "player")),
        Flag(Call(InCombatLockdown)), Text(instanceType)))
    if security and IsVehicleReport(func, stack) then
        Chat(PREFIX .. " транспорт: vehicleUI=" .. Flag(Call(UnitHasVehicleUI, "player"))
            .. " inVehicle=" .. Flag(Call(UnitInVehicle, "player"))
            .. " vehicleUnit=" .. Flag(Call(UnitExists, "vehicle"))
            .. " | raid=" .. Text(Call(GetNumRaidMembers))
            .. " party=" .. Text(Call(GetNumPartyMembers)))
        local modules = SarychUI.modules or {}
        local edit = type(_G.Sarych) == "table" and _G.Sarych.EditMode
        local backend = type(edit) == "table" and edit.PlayerFrame
        Chat(PREFIX .. " панели=" .. Text(modules.mainmenubar and modules.mainmenubar._bootBarStyle)
            .. " swap=" .. Flag(modules.frame and modules.frame._nativeVehicleModeLatched)
            .. " EditMode=" .. Text(type(backend) == "table" and backend.status or "нет"))
        -- Snapshot only; never hook or replay the shared native animation loop.
        for _, name in ipairs({ "MainMenuBar", "VehicleMenuBar", "MultiBarRight", "PlayerFrame", "PetFrame" }) do
            local frame = _G[name]
            if frame then
                Chat(PREFIX .. " анимация " .. name .. " shown=" .. Flag(Call(frame.IsShown, frame))
                    .. " state=" .. Text(frame.state) .. " animating=" .. Flag(frame.animating)
                    .. " busy=" .. Flag(frame.busy) .. " complete=" .. Flag(frame.animComplete)
                    .. " sequence=" .. Flag(frame.inSequence) .. " finished=" .. Flag(frame.animFinished)
                    .. " inSeat=" .. Flag(frame.inSeat) .. " unit=" .. Text(frame.unit))
            end
        end
    end
    if addon and addon ~= "SarychUI" then
        local addonVersion = Call(GetAddOnMetadata, addon, "Version")
        if addonVersion then Chat(PREFIX .. " версия " .. Text(addon) .. "=" .. Text(addonVersion)) end
    end
    if repeats > 0 then Chat(PREFIX .. " пропущено одинаковых повторов: " .. repeats) end
    PrintStack(stack, luaError)
    if security then
        PrintSecuritySnapshot(func, stack)
        Chat(PREFIX .. " конец отчёта #" .. reportNumber
            .. "; имя аддона и снимок не доказывают первоисточник taint. Пришлите отчёт целиком.")
    else
        Chat(PREFIX .. " Lua-ошибка сама по себе не означает блокировку защищённого действия или taint")
        if type(func) == "string" and func:find('[string "?"]', 1, true) then
            Chat(PREFIX .. " клиент не указал имя Lua-фрагмента; источник по этому имени определить нельзя")
        end
        Chat(PREFIX .. " конец отчёта #" .. reportNumber .. "; пришлите отчёт целиком и действия перед ошибкой")
    end
end

local function Report(source, addon, func, automatic, duringExit)
    if reporting then return end
    local quiet = not automatic and not IsEnabled()
    if quiet and (not duringExit or firstVehicle) then return end
    local now = Call(GetTime) or 0
    local key = tostring(source) .. "|" .. tostring(addon) .. "|" .. tostring(func)
    local previous = recent[key]
    if not (duringExit and not firstVehicle) and previous and now >= previous.time and now - previous.time < REPEAT_SECONDS then
        previous.repeats = previous.repeats + 1
        return
    end
    local repeats = previous and previous.repeats or 0
    if not previous then
        recentIndex = recentIndex % MAX_RECENT + 1
        local expired = recentOrder[recentIndex]
        if expired then recent[expired] = nil end
        recentOrder[recentIndex] = key
        previous = {}
        recent[key] = previous
    end
    previous.time, previous.repeats = now, 0
    reporting = true
    -- Capture synchronously, before the protected pcall used to print details.
    local luaError = source == "LuaError"
    local stack = Call(debugstack, 3, luaError and 24 or 12, luaError and 8 or 4)
    exitReport, quietCapture = duringExit, quiet
    if not luaError and IsVehicleReport(func, stack) then
        if not lastVehicleTime or now < lastVehicleTime or now - lastVehicleTime >= REPEAT_SECONDS then
            firstVehicle = {}
            capturing = firstVehicle
        end
        lastVehicleTime = now
    end
    local ok, err = pcall(PrintLockdown, source, addon, func, stack, now, repeats)
    capturing, quietCapture, exitReport = nil, nil, nil
    if not ok and not quiet then pcall(Chat, PREFIX .. " часть отчёта недоступна: " .. Text(err)) end
    reporting = false
end

local function ScriptErrorsEnabled()
    local enabled = Call(GetCVarBool, "scriptErrors")
    if enabled ~= nil then return enabled == true or enabled == 1 end
    return Call(GetCVar, "scriptErrors") == "1"
end

local function ReportVisibleLuaError(message, keepHidden)
    if keepHidden or type(message) ~= "string" or not ScriptErrorsEnabled() then return end
    if ScriptErrorsFrame and Call(ScriptErrorsFrame.IsShown, ScriptErrorsFrame) then
        Report("LuaError", nil, message, true)
    end
end

local scriptErrorsHooked, basicErrorsHooked, scriptErrorsUpdateGuarded
local function GuardNativeErrorLocals()
    if scriptErrorsUpdateGuarded or type(ScriptErrorsFrame_Update) ~= "function" then return end
    local update = ScriptErrorsFrame_Update
    -- On some 3.3.5 clients debuglocals() returns nil. Blizzard passes that
    -- value to %s, then tries to display the resulting formatting error in
    -- the same window until the C stack overflows. A post-hook is too late.
    -- Repair only the selected record; preserve native rendering and dispatch.
    ScriptErrorsFrame_Update = function(...)
        local frame = _G.ScriptErrorsFrame
        if frame and type(frame.order) == "table" and type(frame.locals) == "table" then
            local index = frame.index
            if not index or not frame.order[index] then index = #frame.order end
            if index > 0 and frame.locals[index] == nil then frame.locals[index] = "" end
        end
        return update(...)
    end
    scriptErrorsUpdateGuarded = true
end

local function InstallNativeErrorHooks()
    GuardNativeErrorLocals()
    if type(hooksecurefunc) ~= "function" then return end
    if not scriptErrorsHooked and type(ScriptErrorsFrame_OnError) == "function" then
        hooksecurefunc("ScriptErrorsFrame_OnError", ReportVisibleLuaError)
        scriptErrorsHooked = true
    end
    if not basicErrorsHooked and type(_ERRORMESSAGE) == "function" then
        -- The fallback frame is also used by message(), which is not a Lua error.
        -- Observe the native error handler rather than every OnShow of that frame.
        hooksecurefunc("_ERRORMESSAGE", function(message)
            if type(message) == "string" and ScriptErrorsEnabled()
                and BasicScriptErrors and Call(BasicScriptErrors.IsShown, BasicScriptErrors)
                and BasicScriptErrorsText and Call(BasicScriptErrorsText.GetText, BasicScriptErrorsText) == message then
                Report("LuaError", nil, message, true)
            end
        end)
        basicErrorsHooked = true
    end
end

-- Observe native dispatch without enabling scriptErrors or changing protected UI.
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("ADDON_ACTION_FORBIDDEN")
watcher:RegisterEvent("ADDON_ACTION_BLOCKED")
watcher:RegisterEvent("MACRO_ACTION_BLOCKED")
watcher:RegisterEvent("UNIT_EXITING_VEHICLE")
watcher:RegisterEvent("UNIT_EXITED_VEHICLE")
watcher:RegisterEvent("ADDON_LOADED")
watcher:RegisterEvent("PLAYER_LOGIN")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:SetScript("OnEvent", function(_, event, addon, func)
    if event == "ADDON_LOADED" then
        lastLoadedAddon = addon
        if addon == "Blizzard_DebugTools" then InstallNativeErrorHooks() end
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        reloadPhase = event
    elseif event == "UNIT_EXITING_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        if addon ~= "player" then return end
        local now = Call(GetTime) or 0
        -- An animation can finish between these events. Keep its first
        -- failure through EXITED, even if the second callback fails too.
        if event == "UNIT_EXITING_VEHICLE" or exitPhase ~= "UNIT_EXITING_VEHICLE" then
            firstVehicle, lastVehicleTime = nil, nil
        end
        exitTime, exitPhase = now, event
    elseif event == "ADDON_ACTION_FORBIDDEN" or event == "ADDON_ACTION_BLOCKED" or event == "MACRO_ACTION_BLOCKED" then
        -- UIParent handles these first: only FORBIDDEN opens the addon popup.
        local popup = event == "ADDON_ACTION_FORBIDDEN" and Call(StaticPopup_Visible, event)
        local elapsed = exitTime and (Call(GetTime) or 0) - exitTime
        local duringExit = elapsed and elapsed >= 0 and elapsed <= 5
        if event == "MACRO_ACTION_BLOCKED" and not duringExit then return end
        Report(event, addon, func, popup, duringExit)
    end
end)
InstallNativeErrorHooks()

local originalErrorHandler, diagnosticErrorHandler
RefreshRuntime = function(enabled)
    if not enabled then
        if diagnosticErrorHandler and geterrorhandler and seterrorhandler
            and geterrorhandler() == diagnosticErrorHandler then
            seterrorhandler(originalErrorHandler)
            diagnosticErrorHandler, originalErrorHandler = nil, nil
        end
        return
    end
    if not diagnosticErrorHandler and geterrorhandler and seterrorhandler then
        -- Capture the predecessor in this closure. Later toggles must not make
        -- another addon's chained handler call itself through a mutable upvalue.
        local previous = geterrorhandler()
        originalErrorHandler = previous
        diagnosticErrorHandler = function(msg)
            if IsEnabled() and not reporting and type(msg) == "string" then
                if IsSecurityError(msg) then
                    Report("LuaError", nil, msg)
                end
            end
            if previous then return previous(msg) end
        end
        seterrorhandler(diagnosticErrorHandler)
    end
end

SLASH_SARYCHUILOCKDOWN1 = "/slockdown"
SlashCmdList["SARYCHUILOCKDOWN"] = function(msg)
    msg = (strlower or string.lower)(msg or "")
    if msg == "first" then
        if not firstVehicle then Chat(PREFIX .. " нет сохранённой блокировки транспорта"); return end
        for _, line in ipairs(firstVehicle) do Chat(line) end
        return
    end
    if msg == "off" then
        SetEnabled(false)
        Chat(PREFIX .. " дополнительная диагностика выключена; автоматический отчёт только при штатном окне ошибки")
    else
        SetEnabled(true)
        Chat(PREFIX .. " дополнительная диагностика включена. Выключить: /slockdown off")
    end
end
