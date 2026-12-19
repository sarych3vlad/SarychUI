-- Small account library under Profiles > Transfer. Rows use the options pool;
-- the apply dialog is created once and retains no decoded snapshots when hidden.
local SUI = SarychUI
local Transfer = SUI.Transfer
local Pool, W, Theme = SUI.OptionsPool, SUI.OptionsWidgets, SUI.OptionsTheme
local CreateFrame = Pool.CreateFrame
local KEYS, LABELS = {}, {}
for _, category in ipairs(Transfer.CATEGORIES) do
    KEYS[#KEYS + 1] = category.key
    LABELS[category.key] = category.label
end
KEYS[#KEYS + 1] = "talents"
LABELS.talents = "ui.transfer_profiles.talents"
local dialog
-- Character-creation atlas: eight columns, male Alliance/Horde in rows 0/1,
-- female variants two rows below. UnitRace uses Scourge for undead characters.
local RACE_CELLS = {
    Human = {0, 0}, Dwarf = {1, 0}, Gnome = {2, 0}, NightElf = {3, 0}, Draenei = {4, 0},
    Tauren = {0, 1}, Scourge = {1, 1}, Troll = {2, 1}, Orc = {3, 1}, BloodElf = {4, 1},
}

local function T(key, ...) return SUI:T(key, ...) end

local function Text(parent, text, color)
    local label = parent:CreateFontString(nil, "OVERLAY", Theme.fonts.normal)
    label:SetJustifyH("LEFT")
    label:SetText(text or "")
    Theme:SetTextColor(label, color or "text")
    return label
end

local function RefreshOptions()
    if SUI.NotifyProfileOptionsChanged then SUI:NotifyProfileOptionsChanged() end
end

function SUI:SaveTransferActionProfile()
    local ok, entry, group = pcall(Transfer.SaveActionProfile)
    if not ok then self:Print(entry); return end
    if not entry then self:Print(group); return end
    self:Print(T("ui.transfer_profiles.saved", entry.character, group))
    RefreshOptions()
end

local function DateText(stamp)
    return type(stamp) == "number" and date("%d.%m.%Y %H:%M", stamp) or ""
end

local function StyleSpecButton(button, active)
    Theme:StyleTabButton(button, active, true)
    if button._disabled then Theme:SetTextColor(button.label, "disabled") end
end

local function UpdateDialog(f)
    local any = false
    local otherClass = f.data and f.data.class ~= select(2, UnitClass("player"))
    for _, key in ipairs(KEYS) do
        local blocked = not f.data or not f.data[key] or ((key == "actions" or key == "talents") and otherClass)
            or (key == "talents" and (not f.data.talents or not SUI.TalentProfiles))
        if blocked then f.selected[key] = false end
        f.checks[key]:SetDisabled(blocked or f.pending)
        if f.selected[key] then any = true end
    end
    f.apply:SetDisabled(not any or f.pending or InCombatLockdown())
    for _, button in ipairs(f.specButtons) do
        button:SetDisabled(f.pending)
        StyleSpecButton(button, button.group == f.group)
    end
end

local function SelectSpec(f, group)
    if f.pending then return end
    local data, err = Transfer.ReadActionProfile(f.id, group)
    f.data, f.group = data, group
    f.targetGroup = Transfer.GetActionProfileTalentGroup()
    local otherClass = data and (data.actions or data.talents) and data.class ~= select(2, UnitClass("player"))
    local hint = err or (otherClass and T("ui.transfer_profiles.other_class")) or ""
    f.hint:SetText(hint)
    local extra = 0
    if hint ~= "" then
        f.hint:Show()
        extra = f.hint:GetStringHeight() + 8
    else
        f.hint:Hide()
    end
    f.categoryBox:ClearAllPoints()
    f.categoryBox:SetPoint("TOPLEFT", 10, -62 - extra)
    f.categoryBox:SetPoint("TOPRIGHT", -10, -62 - extra)
    -- A single short spec may make the window narrow. Wrap category labels
    -- instead of imposing another fixed minimum width on the dialog.
    local y = 6
    for _, key in ipairs(KEYS) do
        local check = f.checks[key]
        if data and data[key] then
            check:Show()
            check.label:SetWidth(math.max(1, f:GetWidth() - 58))
            check.label:SetHeight(0)
            check.label:SetWordWrap(true)
            local height = math.max(22, math.ceil(check.label:GetStringHeight()) + 4)
            check:SetHeight(height)
            check:ClearAllPoints()
            check:SetPoint("TOPLEFT", 8, -y)
            check:SetPoint("TOPRIGHT", -8, -y)
            y = y + height
        else
            check:Hide()
        end
    end
    f.categoryBox:SetHeight(y + 6)
    f:SetHeight(62 + extra + y + 6 + 42)
    for _, key in ipairs(KEYS) do f.selected[key] = data and data[key] ~= nil or false end
    UpdateDialog(f)
end

local function Apply(f)
    if f.pending or not f.data then return end
    if InCombatLockdown() then SUI:Print(T("ui.transfer_profiles.combat")); return end
    -- Start each attempt from the saved bytes: cancelling equipment remapping
    -- or macro replacement must not carry edits into the next attempt.
    local data, err = Transfer.ReadActionProfile(f.id, f.group)
    if not data then SUI:Print(err); return end
    local selected, token = {}, f.session
    for _, key in ipairs(KEYS) do selected[key] = f.selected[key] end
    f.pending = true
    UpdateDialog(f)
    SUI:ApplySavedTransferProfile(data, selected, f.targetGroup,
        function() return f:IsShown() and f.session == token end,
        function(ok)
            f.pending = nil
            if ok then f:Hide() else UpdateDialog(f) end
        end)
end

local function EnsureDialog()
    if dialog then return dialog end
    local f = CreateFrame("Frame", "SarychUITransferActionProfile", UIParent)
    f:SetSize(1, 204)
    f:SetPoint("CENTER")
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:Hide()
    Theme:ApplyFlat(f, Theme.colors.dialogBg, Theme.colors.border)
    table.insert(UISpecialFrames, "SarychUITransferActionProfile")
    f.session, f.selected, f.checks, f.specButtons = 0, {}, {}, {}
    f.header = CreateFrame("Frame", nil, f, nil, "transferProfiles:header")
    f.header:SetPoint("TOPLEFT", 1, -1)
    f.header:SetPoint("TOPRIGHT", -1, -1)
    f.header:SetHeight(Theme.sizes.headerH)
    Theme:ApplyFlat(f.header, Theme.colors.headerBg, Theme.colors.borderSoft)
    f.header:EnableMouse(true)
    f.header:RegisterForDrag("LeftButton")
    f.header:SetScript("OnDragStart", function() f:StartMoving() end)
    f.header:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    f.headerClose = CreateFrame("Button", nil, f.header, nil, "transferProfiles:headerClose")
    SUI.WindowChrome:ApplyCloseButton(f.headerClose)
    f.headerClose:SetPoint("TOPRIGHT", 0, 0)
    f.headerClose:SetScript("OnClick", function() f:Hide() end)
    f.title = Text(f.header, "", "title")
    f.title:SetPoint("LEFT", 8, 0)
    f.title:SetPoint("RIGHT", f.headerClose, "LEFT", -4, 0)
    f.title:SetWordWrap(false)
    for group = 1, 2 do
        local index = group
        local button = W:Button(f, "", function() SelectSpec(f, index) end)
        button.group = group
        button:SetHeight(26)
        button:RegisterForClicks("LeftButtonDown")
        button.icon = button:CreateTexture(nil, "OVERLAY")
        button.icon:SetSize(20, 20)
        button.icon:SetPoint("LEFT", 4, 0)
        button.label:ClearAllPoints()
        button.label:SetPoint("LEFT", 29, 0)
        button.label:SetPoint("RIGHT", -4, 0)
        button.label:SetWordWrap(false)
        button:SetScript("OnEnter", function(self)
            if self._disabled or self._active then return end
            Theme:ApplyFlat(self, Theme.colors.navHover, Theme.colors.borderSoft)
        end)
        button:SetScript("OnLeave", function(self) StyleSpecButton(self, self._active) end)
        f.specButtons[group] = button
    end
    f.hint = Text(f, "", "textDim")
    f.hint:SetPoint("TOPLEFT", 10, -62)
    f.hint:SetPoint("TOPRIGHT", -10, -62)
    f.hint:SetJustifyV("TOP")
    f.categoryBox = W:Panel(f)
    f.categoryBox:SetHeight(100)
    for index, key in ipairs(KEYS) do
        local category = key
        local check = W:Checkbox(f.categoryBox, "", function() return f.selected[category] end,
            function(value) f.selected[category] = value; UpdateDialog(f) end)
        local y = -6 - (index - 1) * 22
        check:SetPoint("TOPLEFT", 8, y)
        check:SetPoint("TOPRIGHT", -8, y)
        f.checks[key] = check
    end
    f.close = W:Button(f, "", function() f:Hide() end)
    f.close:SetPoint("BOTTOMRIGHT", -10, 10)
    f.apply = W:Button(f, "", function() Apply(f) end)
    f.apply:SetPoint("RIGHT", f.close, "LEFT", -6, 0)
    f:SetScript("OnShow", function(self)
        self:RegisterEvent("PLAYER_REGEN_DISABLED")
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
        self:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
        if SUI.RaiseStaticPopupAboveConfig then SUI:RaiseStaticPopupAboveConfig(self) end
    end)
    f:SetScript("OnEvent", function(self, event)
        if event == "ACTIVE_TALENT_GROUP_CHANGED" then
            -- An open confirmation must never apply into a different target spec.
            self:Hide()
        else
            UpdateDialog(self)
        end
    end)
    f:SetScript("OnHide", function(self)
        self:StopMovingOrSizing()
        self:UnregisterAllEvents()
        self.session = self.session + 1
        self.data, self.id, self.pending = nil, nil, nil
    end)
    dialog = f
    return f
end

function SUI:ShowTransferActionProfile(id)
    local entry = Transfer.GetActionProfile(id)
    if not entry then return end
    local f = EnsureDialog()
    f.session, f.id, f.pending = f.session + 1, id, nil
    f.title:SetText(entry.character)
    f.apply.label:SetText(T("ui.transfer_profiles.apply"))
    f.close.label:SetText(T("ui.options_4ae50d3073"))
    f.apply:SetWidth(math.ceil(f.apply.label:GetStringWidth()) + 16)
    f.close:SetWidth(math.ceil(f.close.label:GetStringWidth()) + 16)
    for _, key in ipairs(KEYS) do f.checks[key].label:SetText(T(LABELS[key])) end
    local first, count, totalWidth = nil, 0, 0
    for group = 1, 2 do
        local button, spec = f.specButtons[group], entry.specs[group]
        button:Hide()
        button:ClearAllPoints()
        if spec then
            first, count = first or group, count + 1
            button.icon:SetTexture(spec.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            -- Measure the full caption before restoring its constrained anchors.
            button.label:ClearAllPoints()
            button.label:SetWidth(0)
            button.label:SetText((spec.name or T("ui.transfer_profiles.spec", group))
                .. (spec.points and spec.points ~= "" and ("  " .. spec.points) or ""))
            button:SetWidth(math.ceil(button.label:GetStringWidth()) + 33)
            totalWidth = totalWidth + button:GetWidth()
            button.label:SetPoint("LEFT", 29, 0)
            button.label:SetPoint("RIGHT", -4, 0)
            button:Show()
        end
    end
    if not first then return end
    totalWidth = totalWidth + (count == 2 and 6 or 0)
    local footerWidth = f.apply:GetWidth() + f.close:GetWidth() + 6
    f:SetWidth(math.max(280, math.max(totalWidth, footerWidth) + 20))
    if count == 1 then
        f.specButtons[first]:SetPoint("TOP", f, "TOP", 0, -29)
    else
        -- Center the pair as a whole, allowing each caption its own width.
        f.specButtons[1]:SetPoint("TOPLEFT", f, "TOP", -totalWidth / 2, -29)
        f.specButtons[2]:SetPoint("LEFT", f.specButtons[1], "RIGHT", 6, 0)
    end
    SelectSpec(f, first)
    f:Show()
end

local function Arrow(parent, direction, click)
    local button = CreateFrame("Button", nil, parent, nil, "transferProfiles:arrow")
    button:SetSize(32, 32)
    button:SetHitRectInsets(6, 6, 7, 7)
    for _, state in ipairs({ "Normal", "Pushed", "Highlight" }) do
        local texture = button:CreateTexture(nil, state == "Highlight" and "HIGHLIGHT" or "ARTWORK")
        button["Set" .. state .. "Texture"](button, texture)
        texture:ClearAllPoints()
        texture:SetPoint("CENTER", button, "CENTER", 0, 0)
        SUI.ActionBars:PaintPageArrow(texture, direction, state)
    end
    button:SetScript("OnClick", click)
    return button
end

local function Delete(id)
    if not SUI.ShowReloadPopup then return end
    SUI:ShowReloadPopup(T("ui.transfer_profiles.delete_confirm", id), nil, function()
        if dialog and dialog.id == id then dialog:Hide() end
        Transfer.DeleteActionProfile(id)
        RefreshOptions()
    end)
    local popup = _G.SarychUIReloadPopup
    if popup and popup.accept and popup.accept.label then popup.accept.label:SetText(T("ui.transfer_profiles.delete")) end
end

SUI.OptionsPreviews:Register("TransferActionProfiles", function(parent)
    local host = W:Panel(parent)
    local order = Transfer.GetActionProfileOrder()
    local rows = {}
    host.rows = rows
    for index, id in ipairs(order) do
        local entry = Transfer.GetActionProfile(id)
        if entry then
            local key = id
            local row = CreateFrame("Frame", nil, host, nil, "transferProfiles:row")
            row:SetHeight(36)
            Theme:ApplyFlat(row, Theme.colors.inputBg, Theme.colors.borderSoft)
            local up = Arrow(row, "up", function()
                if Transfer.MoveActionProfile(key, -1) then RefreshOptions() end
            end)
            if index == 1 then up:Hide() end
            local down = Arrow(row, "down", function()
                if Transfer.MoveActionProfile(key, 1) then RefreshOptions() end
            end)
            if index == #order then down:Hide() end
            row.up, row.down = up, down
            local number = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            number:SetText(tostring(index))
            number:SetJustifyH("CENTER")
            number:SetJustifyV("MIDDLE")
            -- Translate the complete native control group so the number is
            -- at (12, 0) in the row; preserve its internal layout unchanged.
            SUI.ActionBars:LayoutPageControls(up, down, number, row, -3, 26, "LEFT")
            row.number = number
            local race = row:CreateTexture(nil, "ARTWORK")
            race:SetSize(16, 16)
            race:SetPoint("LEFT", 26, 0)
            local cell = RACE_CELLS[entry.race] or RACE_CELLS.Human
            local raceRow = cell[2] + (entry.sex == 3 and 2 or 0)
            race:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Races")
            race:SetTexCoord(cell[1] / 8, (cell[1] + 1) / 8, raceRow / 4, (raceRow + 1) / 4)
            row.race = race
            local class = row:CreateTexture(nil, "ARTWORK")
            class:SetSize(16, 16)
            class:SetPoint("LEFT", race, "RIGHT", 3, 0)
            local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[entry.class]
            class:SetTexture(coords and "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes" or "Interface\\Icons\\INV_Misc_QuestionMark")
            class:SetTexCoord(unpack(coords or { 0, 1, 0, 1 }))
            local remove = CreateFrame("Button", nil, row, nil, "transferProfiles:delete")
            SUI.WindowChrome:ApplyCloseButton(remove)
            remove:SetScript("OnEnter", function(self)
                SUI.OptionsTooltip.Show(self, {T("ui.transfer_profiles.delete")})
            end)
            remove:SetScript("OnLeave", SUI.OptionsTooltip.Hide)
            remove:SetScript("OnHide", SUI.OptionsTooltip.Hide)
            remove:SetScript("OnClick", function()
                SUI.OptionsTooltip.Hide()
                Delete(key)
            end)
            remove:SetPoint("RIGHT", -5, 0)
            local apply = W:Button(row, T("ui.transfer_profiles.apply"), function() SUI:ShowTransferActionProfile(key) end)
            apply:SetWidth(math.max(80, apply.label:GetStringWidth() + 14))
            apply:SetHeight(22)
            apply:SetPoint("RIGHT", remove, "LEFT", -5, 0)
            local name = Text(row, entry.character)
            name:SetWordWrap(false)
            local nameWidth = name:GetStringWidth()
            name:SetPoint("LEFT", 68, 0)
            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.class]
            if color then name:SetTextColor(color.r, color.g, color.b) end
            local stamp = Text(row, DateText(entry.savedAt), "disabled")
            stamp:SetWordWrap(false)
            local dateWidth = stamp:GetStringWidth()
            stamp:SetPoint("LEFT", name, "RIGHT", 10, 0)
            row.LayoutText = function(self, width)
                local available = math.max(1, width - 68 - apply:GetWidth() - 78)
                local dw = math.min(dateWidth, math.max(1, available - 50))
                name:SetWidth(math.min(nameWidth, math.max(1, available - dw - 10)))
                stamp:SetWidth(dw)
            end
            row.nameLabel, row.dateLabel = name, stamp
            local specCount = (entry.specs[1] and 1 or 0) + (entry.specs[2] and 1 or 0)
            local specIndex = 0
            for group = 1, 2 do
                local spec = entry.specs[group]
                -- A pooled row may next represent a character with both specs.
                local icon = row:CreateTexture(nil, "ARTWORK")
                if spec then
                    icon:SetSize(16, 16)
                    icon:SetPoint("RIGHT", apply, "LEFT", -6 - (specCount - specIndex - 1) * 20, 0)
                    icon:SetTexture(spec.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
                    specIndex = specIndex + 1
                else
                    icon:Hide()
                end
            end
            row.apply, row.remove = apply, remove
            rows[#rows + 1] = row
        end
    end
    host.MeasureHeight = function(self, width)
        local y = 8
        for _, row in ipairs(rows) do
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 8, -y)
            row:SetPoint("TOPRIGHT", -8, -y)
            row:LayoutText(math.max(1, (width or self:GetWidth()) - 16))
            y = y + 40
        end
        self:SetHeight(y + 6)
        return y + 6
    end
    host:MeasureHeight(parent:GetWidth())
    return host
end)
