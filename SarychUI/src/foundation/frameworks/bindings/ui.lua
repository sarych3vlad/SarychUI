local SUI, Mode = SarychUI, SarychUI.BindingMode

local function Label(parent, text, color, font)
    local label = parent:CreateFontString(nil, "OVERLAY")
    label:SetFontObject(font or SUI.OptionsTheme.fonts.normal)
    SUI.OptionsTheme:SetTextColor(label, color or "text")
    label:SetText(text)
    return label
end

function Mode:SetStatus(text)
    if self.dialog then
        self.dialog.status:SetText(text)
        self.dialog:LayoutContent()
    end
end

function Mode:UpdateDialogPosition()
    local dialog = self.dialog
    local drag = dialog and dialog.cursorDrag
    if not drag then return end
    local x, y = GetCursorPosition()
    local scale = dialog:GetEffectiveScale()
    dialog:ClearAllPoints()
    dialog:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT",
        drag.left + (x - drag.x) / scale, drag.top + (y - drag.y) / scale)
end

-- Hide native hotkey labels without changing their text or configured alpha.
-- Native button refreshes can Show/SetText again while bindings are edited.
local hotkeyHooks = setmetatable({}, {__mode="k"})
function Mode:HideButtonHotkey(entry)
    local region = entry.hotkey
    if not region then return end
    self.hiddenHotkeys = self.hiddenHotkeys or {}
    if self.hiddenHotkeys[region] == nil then
        self.hiddenHotkeys[region] = region:IsShown() and true or false
    end
    if not hotkeyHooks[region] and hooksecurefunc then
        hotkeyHooks[region] = true
        local function KeepHidden()
            if Mode.hiddenHotkeys and Mode.hiddenHotkeys[region] ~= nil then region:Hide() end
        end
        hooksecurefunc(region, "Show", KeepHidden)
        hooksecurefunc(region, "SetText", KeepHidden)
    end
    region:Hide()
end

function Mode:ShowTooltip(entry)
    if not self.session then return end
    local keys = self:GetKeys(entry)
    for i, key in ipairs(keys) do keys[i] = GetBindingText(key, "KEY_") end
    SUI.OptionsWidgets.ShowCooltip(entry.overlay, {
        entry.title(),
        {#keys > 0 and table.concat(keys, ", ") or SUI:T("ui.bindings.unbound"), 1, 1, 1},
        {SUI:T("ui.bindings.hover_help"), noWrap=true},
    })
end

function Mode:RefreshLabels()
    if not self.session then return end
    for _, entry in ipairs(self.entries) do
        if entry.overlay then
            local keys = self:GetKeys(entry)
            self:StyleHotkey(entry)
            entry.overlay.label:SetText(keys[1] and GetBindingText(keys[1], "KEY_", 1) or "")
            for _, line in ipairs(entry.overlay.borderLines) do
                if #keys > 0 then line:SetVertexColor(1, .85, .2, 1)
                else line:SetVertexColor(.2, 1, .35, .95) end
            end
        end
    end
    if self.hovered then self:ShowTooltip(self.hovered) end
    if self.dialog then self.dialog.character:Refresh() end
end

-- Copy the live button's HotKey geometry/font, not the options-dialog font.
-- The native region stays hidden while the editor displays its binding draft.
function Mode:StyleHotkey(entry)
    local label, source = entry.overlay.label, entry.hotkey
    label:ClearAllPoints()
    label:SetFontObject("NumberFontNormalSmallGray")
    label:SetJustifyH("RIGHT")
    label:SetJustifyV("MIDDLE")
    -- FrameXML abbreviates modifiers, then the single-line HotKey region
    -- truncates long localized key names. Bound it to the button, not to the
    -- rendered width of a shorter old binding. Keep height automatic.
    label:SetSize(entry.button:GetWidth(), 0)
    if source then
        local font, size, flags = source:GetFont()
        if font then label:SetFont(font, size, flags or "") end
        label:SetPoint("TOPRIGHT", source, "TOPRIGHT", 0, 0)
        if source.GetJustifyH then label:SetJustifyH(source:GetJustifyH()) end
        if source.GetJustifyV then label:SetJustifyV(source:GetJustifyV()) end
        if source.GetTextColor then
            local r, g, b = source:GetTextColor()
            -- GetTextColor also returns alpha. Native hotkey visibility/fades
            -- can set it to zero; only copy RGB into the binding editor.
            label:SetTextColor(r, g, b, 1)
        end
        if source.GetShadowColor then label:SetShadowColor(source:GetShadowColor()) end
        if source.GetShadowOffset then label:SetShadowOffset(source:GetShadowOffset()) end
    else
        -- ActionButtonTemplate: right-aligned, two units from the corner.
        label:SetPoint("TOPRIGHT", entry.overlay, "TOPRIGHT", -2, -2)
    end
    label:SetAlpha(1)
    label:SetWordWrap(false)
    label:SetNonSpaceWrap(false)
    label:Show()
end

local function PixelSize()
    local height = tonumber(((GetCVar and GetCVar("gxResolution")) or ""):match("x(%d+)$"))
    local scale = UIParent:GetEffectiveScale()
    return height and height > 0 and scale > 0 and 768 / height / scale or 1
end

local function FitOverlay(entry, pixel)
    local overlay = entry.overlay
    -- Matching the button's scale also preserves the native font's pixel size.
    local scale = entry.button:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if overlay:GetScale() ~= scale then overlay:SetScale(scale) end
    local width = pixel / scale
    if overlay.borderPixel ~= width then
        overlay.borderLines[1]:SetHeight(width)
        overlay.borderLines[2]:SetHeight(width)
        overlay.borderLines[3]:SetWidth(width)
        overlay.borderLines[4]:SetWidth(width)
        overlay.borderPixel = width
    end
end

function Mode:EnsureDialog()
    if self.dialog then return end
    local T, W = SUI.OptionsTheme, SUI.OptionsWidgets
    local dialog = CreateFrame("Frame", "SarychUI_BindingModeDialog", UIParent)
    self.dialog = dialog
    dialog:Hide()
    dialog:SetScale(.9)
    dialog:SetWidth(420)
    dialog:SetPoint("TOP", UIParent, "TOP", 0, -100)
    dialog:SetFrameStrata("DIALOG")
    dialog:SetFrameLevel(100)
    dialog:SetClampedToScreen(true)
    dialog:EnableMouse(true)
    dialog:SetMovable(true)
    dialog:RegisterForDrag("LeftButton")
    dialog:SetScript("OnDragStart", function(f)
        local x, y = GetCursorPosition()
        f.cursorDrag = {x=x, y=y, left=f:GetLeft(), top=f:GetTop()}
    end)
    dialog:SetScript("OnDragStop", function(f)
        Mode:UpdateDialogPosition()
        f.cursorDrag = nil
    end)
    dialog:SetScript("OnHide", function(f) f.cursorDrag = nil; Mode:Stop() end)
    T:ApplyFlat(dialog, T.colors.dialogBg, T.colors.borderSoft)
    -- One native font family and a fixed local hierarchy. Do not derive sizes
    -- from separately styled global font objects or alter other options pages.
    local title = Label(dialog, SUI:T("ui.bindings.title"), "title", "GameFontNormal")
    local dialogFont = title:GetFont()
    local function DialogText(region, size)
        region:SetFont(dialogFont, size, "")
        region:SetShadowColor(0, 0, 0, .6)
        region:SetShadowOffset(1, -1)
    end
    DialogText(title, 14)
    title:SetJustifyH("LEFT")
    local gold = T.colors.title
    local goldCode = string.format("|cff%02x%02x%02x",
        math.floor(gold[1] * 255 + .5), math.floor(gold[2] * 255 + .5), math.floor(gold[3] * 255 + .5))
    local help = Label(dialog, string.format(SUI:T("ui.bindings.dialog_help"), goldCode, goldCode))
    DialogText(help, 12)
    help:SetJustifyH("LEFT"); help:SetWordWrap(true)
    local clearHelp = Label(dialog, string.format(SUI:T("ui.bindings.clear_help"), "Escape"), "textDim")
    DialogText(clearHelp, 11)
    clearHelp:SetAlpha(.9)
    clearHelp:SetJustifyH("LEFT"); clearHelp:SetWordWrap(true)
    dialog.character = W:Checkbox(dialog, SUI:T("ui.bindings.character"), function()
        return Mode.session and Mode.session.set == 2
    end, function(value) Mode:SelectSet(value) end)
    DialogText(dialog.character.label, 12)
    dialog.status = Label(dialog, "", "title")
    DialogText(dialog.status, 12)
    dialog.status:SetJustifyH("LEFT")
    dialog.status:SetWordWrap(true)
    dialog.cancel = W:Button(dialog, CANCEL or "Cancel", function() Mode:Stop() end)
    DialogText(dialog.cancel.label, 12)
    dialog.cancel:SetSize(math.max(72, dialog.cancel.label:GetStringWidth() + 20), 24)
    dialog.cancel:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", -16, 12)
    dialog.ok = W:Button(dialog, OKAY or "OK", function() Mode:Save() end)
    DialogText(dialog.ok.label, 12)
    dialog.ok:SetSize(math.max(72, dialog.ok.label:GetStringWidth() + 20), 24)
    dialog.ok:SetPoint("RIGHT", dialog.cancel, "LEFT", -8, 0)
    local characterWidth = dialog.character.box:GetWidth() + 6 + dialog.character.label:GetStringWidth()
    local buttonsWidth = dialog.ok:GetWidth() + 8 + dialog.cancel:GetWidth()
    dialog:SetWidth(math.max(420, 32 + characterWidth + 16 + buttonsWidth))
    local divider = dialog:CreateTexture(nil, "ARTWORK")
    divider:SetTexture(T.textures.flat)
    divider:SetVertexColor(unpack(T.colors.borderSoft))
    divider:SetHeight(1)
    function dialog:LayoutContent()
        local width, y = self:GetWidth() - 32, 14
        local function Place(region, height, gap)
            region:ClearAllPoints()
            region:SetPoint("TOPLEFT", self, "TOPLEFT", 16, -y)
            region:SetWidth(width)
            y = y + (height or region:GetStringHeight()) + gap
        end
        Place(title, nil, 12)
        Place(help, nil, 8)
        Place(clearHelp, nil, 0)
        if self.status:GetText() ~= "" then
            y = y + 8
            self.status:Show()
            Place(self.status, nil, 0)
        else self.status:Hide() end
        local footerHeight = math.max(self.character:GetHeight(), self.cancel:GetHeight())
        self.character:ClearAllPoints()
        self.character:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 16,
            12 + (footerHeight - self.character:GetHeight()) / 2)
        self.character:SetWidth(width - buttonsWidth - 16)
        divider:ClearAllPoints()
        divider:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 16, 12 + footerHeight + 8)
        divider:SetWidth(width)
        self:SetHeight(y + 20 + footerHeight + 12)
    end
    dialog:LayoutContent()
    UISpecialFrames[#UISpecialFrames + 1] = "SarychUI_BindingModeDialog"
end

function Mode:EnsureOverlay(index)
    local overlay = self.overlays[index]
    if overlay then return overlay end
    overlay = CreateFrame("Button", nil, UIParent)
    overlay:Hide()
    overlay:SetFrameStrata("DIALOG")
    overlay:SetFrameLevel(10)
    overlay:EnableMouse(true)
    overlay:EnableMouseWheel(true)
    overlay:EnableKeyboard(false)
    overlay:RegisterForClicks("AnyUp")
    overlay.icon = overlay:CreateTexture(nil, "BACKGROUND")
    overlay.icon:SetAllPoints(overlay); overlay.icon:SetAlpha(.65)
    -- The same crisp, inset, one-physical-pixel outline as DragMode.
    overlay.borderLines = {}
    for i, points in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"},
        {"TOPLEFT", "BOTTOMLEFT"}, {"TOPRIGHT", "BOTTOMRIGHT"}}) do
        local line = overlay:CreateTexture(nil, "OVERLAY")
        line:SetDrawLayer("OVERLAY", 4)
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetPoint(points[1], overlay, points[1], 0, 0)
        line:SetPoint(points[2], overlay, points[2], 0, 0)
        overlay.borderLines[i] = line
    end
    overlay.label = overlay:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
    overlay:SetScript("OnEnter", function(f)
        if not Mode.session or InCombatLockdown() then return end
        if Mode.hovered and Mode.hovered.overlay ~= f then Mode.hovered.overlay:EnableKeyboard(false) end
        Mode.hovered = f.entry
        f:EnableKeyboard(true)
        if GameTooltip then GameTooltip:Hide() end
        Mode:ShowTooltip(f.entry)
    end)
    local function Leave(f)
        f:EnableKeyboard(false)
        if Mode.hovered == f.entry then
            Mode.hovered = nil
            SUI.OptionsWidgets.HideCooltip()
        end
    end
    overlay:SetScript("OnLeave", Leave)
    overlay:SetScript("OnHide", Leave)
    overlay:SetScript("OnKeyDown", function(f, key) Mode:CaptureKey(f.entry, key) end)
    overlay:SetScript("OnClick", function(f, key) Mode:CaptureKey(f.entry, key) end)
    overlay:SetScript("OnMouseWheel", function(f, delta)
        Mode:CaptureKey(f.entry, delta > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN")
    end)
    self.overlays[index] = overlay
    return overlay
end

function Mode:UpdateOverlays()
    local session = self.session
    if not session then return end
    if not session.provider.available() then self:Stop(); return end
    local pixel = PixelSize()
    for _, entry in ipairs(self.entries) do
        local overlay = entry.overlay
        FitOverlay(entry, pixel)
        self:HideButtonHotkey(entry)
        if entry.visible() then
            local texture = entry.texture and entry.texture()
            if overlay.texture ~= texture then overlay.icon:SetTexture(texture); overlay.texture = texture end
            overlay:Show()
        else overlay:Hide() end
    end
end

function Mode:ShowUI()
    self:EnsureDialog()
    for index, entry in ipairs(self.entries) do
        local overlay = self:EnsureOverlay(index)
        overlay.entry, entry.overlay = entry, overlay
        overlay:ClearAllPoints(); overlay:SetAllPoints(entry.button)
    end
    self:RefreshLabels(); self:SetStatus("")
    self.dialog:Show()
    self:UpdateOverlays()
    local elapsed = 0
    self.dialog:SetScript("OnUpdate", function(_, dt)
        Mode:UpdateDialogPosition()
        elapsed = elapsed + dt
        if elapsed >= .05 then elapsed = 0; Mode:UpdateOverlays() end
    end)
end

function Mode:HideUI()
    local hidden = self.hiddenHotkeys
    self.hiddenHotkeys = nil
    for region, shown in pairs(hidden or {}) do
        if shown then region:Show() end
    end
    for _, overlay in ipairs(self.overlays) do
        overlay:EnableKeyboard(false); overlay:Hide(); overlay.entry = nil
    end
    if self.dialog then self.dialog:SetScript("OnUpdate", nil); self.dialog:Hide() end
    SUI.OptionsWidgets.HideCooltip()
end
