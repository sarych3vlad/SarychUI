local SUI = SarychUI
local module, Mode = SUI.modules.mainmenubar, SUI.BindingMode

local function Available()
    local db = SUI.db and SUI.db.profile and SUI.db.profile.modules.mainmenubar
    return db and db.enabled and not InCombatLockdown()
end

local function Collect()
    local entries, seen = {}, {}
    local function Add(button, command, label, allowEmpty, mainRow)
        if not button or seen[button] or not button:GetName() then return end
        seen[button] = true
        local click = "CLICK " .. button:GetName() .. ":LeftButton"
        command = command or click
        entries[#entries + 1] = {
            button=button, command=command, aliases=command ~= click and {click} or nil,
            hotkey=_G[button:GetName() .. "HotKey"],
            title=function()
                local title = label or _G["BINDING_NAME_" .. command] or command
                local action = button.action or (button.GetAttribute and button:GetAttribute("action"))
                if action and GetActionInfo then
                    local kind, id = GetActionInfo(action)
                    local name
                    if kind == "spell" and GetSpellInfo then name = GetSpellInfo(id)
                    elseif kind == "item" and GetItemInfo then name = GetItemInfo(id)
                    elseif kind == "macro" and GetMacroInfo then name = GetMacroInfo(id) end
                    if name then title = title .. ": " .. name end
                end
                return title
            end,
            texture=function()
                local action = button.action or (button.GetAttribute and button:GetAttribute("action"))
                if action and GetActionTexture then return GetActionTexture(action) end
                local icon = _G[button:GetName() .. "Icon"] or _G[button:GetName() .. "IconTexture"]
                return icon and icon:GetTexture()
            end,
            visible=function()
                if mainRow and BonusActionBarFrame and BonusActionBarFrame:IsShown() then return false end
                if button:GetAttribute("statehidden") then return false end
                local parent = button:GetParent()
                return parent and parent:IsVisible() and (allowEmpty or button:IsShown())
            end,
        }
    end
    for _, spec in ipairs({
        {"ActionButton", "ACTIONBUTTON", 12, true, true},
        {"BonusActionButton", "ACTIONBUTTON", 12, true},
        {"MultiBarBottomLeftButton", "MULTIACTIONBAR1BUTTON", 12, true},
        {"MultiBarBottomRightButton", "MULTIACTIONBAR2BUTTON", 12, true},
        {"MultiBarRightButton", "MULTIACTIONBAR3BUTTON", 12, true},
        {"MultiBarLeftButton", "MULTIACTIONBAR4BUTTON", 12, true},
        {"PetActionButton", "BONUSACTIONBUTTON", 10},
        {"ShapeshiftButton", "SHAPESHIFTBUTTON", 10},
        {"MultiCastActionButton", "MULTICASTACTIONBUTTON", 12},
        {"VehicleMenuBarActionButton", "ACTIONBUTTON", 6},
    }) do
        for i = 1, spec[3] do Add(_G[spec[1] .. i], spec[2] .. i, nil, spec[4], spec[5]) end
    end
    local free = module.FreeStyle
    if module:GetBootBarStyle() == "free" and free and free.active then
        for _, def in ipairs(free.definitions) do
            local panel = free.panels[def.key]
            if def.page and panel then
                for i, button in ipairs(panel.buttons) do
                    Add(button, nil, string.format(SUI:T("ui.bindings.action_button"), def.page, i), true)
                end
            end
        end
    end
    local panels = module.CreatedPanels
    if panels and panels.active then
        for _, id in ipairs(panels:IDs()) do
            local entry = panels.panels[id]
            if entry and panels:Config(id).enabled ~= false then
                for i, button in ipairs(entry.buttons) do
                    Add(button, nil, string.format(SUI:T("ui.bindings.action_button"), id, i), true)
                end
            end
        end
    end
    return entries
end

Mode:RegisterProvider("mainmenubar", {
    available=Available,
    collect=Collect,
    finished=function()
        if not InCombatLockdown() then
            for _, entry in ipairs(Mode.entries or {}) do
                local button = entry.button
                if SUI.ActionBars and SUI.ActionBars.storedButtons and SUI.ActionBars.storedButtons[button] then
                    SUI.ActionBars:UpdateStoredButton(button)
                elseif ActionButton_UpdateHotkeys and _G[button:GetName() .. "HotKey"] then
                    local name = button:GetName()
                    if name:match("^PetActionButton") or name:match("^ShapeshiftButton") then
                        -- These buttons have their own FrameXML binding event handlers.
                    else ActionButton_UpdateHotkeys(button, button.buttonType) end
                end
            end
        end
        if module.UpdateAllHotkeys then module:UpdateAllHotkeys() end
    end,
})

function module:ToggleBindingMode()
    if Mode:IsActive("mainmenubar") then Mode:Stop(); return end
    if not Available() then return end
    if SUI.DragMode then SUI.DragMode:EndGroupEdit() end
    if SUI.PositionDragPanel and SUI.PositionDragPanel:IsOpen() then SUI.PositionDragPanel:Close(true) end
    if SUI.CloseSarychUIConfig then SUI:CloseSarychUIConfig() end
    return Mode:Start("mainmenubar")
end

-- Blizzard_BindingUI is load-on-demand. Add a native launcher without changing
-- its binding handlers or saving/discarding edits already made in that window.
function module:InstallBlizzardBindingButton()
    local frame, label = KeyBindingFrame, KeyBindingFrameCommandLabel
    if not frame or not label or self.blizzardBindingButton then return end
    -- Native three-piece artwork keeps the end caps intact at any text width.
    local button = CreateFrame("Button", "SarychUI_KeyBindingModeButton", frame, "UIPanelButtonTemplate2")
    self.blizzardBindingButton = button
    button:SetNormalFontObject("GameFontNormalSmall")
    button:SetHighlightFontObject("GameFontHighlightSmall")
    button:SetDisabledFontObject("GameFontDisable")
    button:SetHeight(22)
    button:SetPoint("BOTTOMLEFT", label, "TOPLEFT", 0, 3)
    SUI.WindowChrome:ApplyButtonBorderGlow(button, CreateFrame("Frame", nil, button))
    local hovered = false
    local function RefreshGlow()
        local strength = Available() and (hovered and 1.25 or 1) or 0.3
        local color = SUI.WindowChrome.blizzardButtonGlow
        button.borderGlow:SetBackdropBorderColor(color[1], color[2], color[3], color[4] * strength)
    end
    button:HookScript("OnEnter", function() hovered = true; RefreshGlow() end)
    button:HookScript("OnLeave", function() hovered = false; RefreshGlow() end)
    button:HookScript("OnHide", function() hovered = false; RefreshGlow() end)
    local function Refresh()
        button:SetText(SUI:T("ui.bindings.native_launcher"))
        button:SetWidth(button:GetTextWidth() + 24)
        if Available() then button:Enable() else button:Disable() end
        RefreshGlow()
    end
    button:SetScript("OnClick", function()
        if not Available() then return end
        KeyBindingFrame_SetSelected(nil)
        HideUIPanel(frame)
        -- Blizzard's OnHide opens the game menu again; keep action buttons clear.
        if GameMenuFrame and GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) end
        module:ToggleBindingMode()
    end)
    frame:HookScript("OnShow", Refresh)
    button:RegisterEvent("PLAYER_REGEN_DISABLED")
    button:RegisterEvent("PLAYER_REGEN_ENABLED")
    button:SetScript("OnEvent", Refresh)
    Refresh()
end

local bindingUILoader = CreateFrame("Frame")
bindingUILoader:RegisterEvent("ADDON_LOADED")
bindingUILoader:SetScript("OnEvent", function(self, _, addon)
    if addon == "Blizzard_BindingUI" then
        module:InstallBlizzardBindingButton()
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
module:InstallBlizzardBindingButton()

-- Blizzard's 3.3.5 binding list is static. Append editable CLICK commands to its
-- enumeration; SetBinding/GetBindingKey/SaveBindings retain native semantics.
local nativeCount, nativeBinding = GetNumBindings, GetBinding
local createdBindingRows = {}
function Mode:ClearCreatedPanelBindings(id)
    if InCombatLockdown() then return end
    local changed = false
    -- Include slots hidden by an earlier count reduction, not just visible ones.
    for i=1,module.CreatedPanels.MAX_BUTTONS do
        local command = "CLICK SarychUI_CreatedBar" .. id .. "Button" .. i .. ":LeftButton"
        for _, key in ipairs({GetBindingKey(command)}) do
            if SetBinding(key) then changed = true end
        end
    end
    if changed then SaveBindings(GetCurrentBindingSet()) end
end

if nativeCount and nativeBinding then
    function GetNumBindings() return nativeCount() + #createdBindingRows end
    function GetBinding(index, mode)
        local count = nativeCount()
        if index <= count then return nativeBinding(index, mode) end
        local command = createdBindingRows[index - count]
        if not command then return end
        if command:match("^HEADER_") then return command end
        return command, GetBindingKey(command, mode)
    end
end
function Mode:RefreshCreatedBindingRows()
    wipe(createdBindingRows)
    local panels = module.CreatedPanels
    if not panels then return end
    local existing = {}
    if nativeCount and nativeBinding then
        for i=1,nativeCount() do local command=nativeBinding(i);if command then existing[command]=true end end
    end
    for _, id in ipairs(panels:IDs()) do
        local cfg = panels:Config(id)
        local header = "HEADER_SARYCHUI_CREATED" .. id
        _G["BINDING_" .. header] = "SarychUI - " .. panels:Title(id)
        createdBindingRows[#createdBindingRows+1] = header
        for i=1,cfg.count do
            local command = "CLICK SarychUI_CreatedBar" .. id .. "Button" .. i .. ":LeftButton"
            _G["BINDING_NAME_" .. command] = string.format(SUI:T("ui.bindings.action_button"),id,i)
            if not existing[command] then createdBindingRows[#createdBindingRows+1] = command end
        end
    end
    if KeyBindingFrame and KeyBindingFrame:IsShown() and KeyBindingFrame_Update then KeyBindingFrame_Update() end
end
