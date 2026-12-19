-- Shared SarychUI window chrome: native buttons and the bundled gold strip.
local Chrome = { titleHeight = 20, closeSize = 20 }
Chrome.blizzardButtonGlow = { .25, .65, 1, .4 }
SarychUI.WindowChrome = Chrome

-- Compact dark title band; the caller owns its frame, anchors and mouse behavior.
function Chrome:ApplyDarkHeader(frame)
    frame:SetHeight(self.titleHeight)
    if frame._suiDarkHeader then return end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        tile = false, edgeSize = 1,
        insets = {left = 1, right = 1, top = 1, bottom = 1},
    })
    frame:SetBackdropColor(0.035, 0.035, 0.035, 0.98)
    frame:SetBackdropBorderColor(0.12, 0.12, 0.12, 1)
    frame._suiDarkHeader = true
end

-- Border-only glow; callers own frame allocation (including options pooling).
function Chrome:ApplyButtonBorderGlow(button, glow)
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", button, "TOPLEFT", -5, 5)
    glow:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 5, -5)
    glow:EnableMouse(false)
    glow:SetBackdrop({
        edgeFile = "Interface\\AddOns\\SarychUI\\media\\components\\extensions\\interface_style\\media\\outer_shadow",
        tile = false, tileSize = 32, edgeSize = 6,
        insets = {left = 6, right = 6, top = 6, bottom = 6},
    })
    button.borderGlow = glow
end

function Chrome:OpenBlizzardOptions(panel)
    if not panel or not InterfaceOptionsFrame or not InterfaceOptionsFrame_OpenToCategory then return end
    SarychUI:CloseOptions()
    -- Build native category buttons before selecting the destination panel.
    InterfaceOptionsFrame:Show()
    InterfaceOptionsFrame_OpenToCategory(panel)
end

function Chrome:ApplyGoldStrip(texture, bottomTrim)
    texture:SetTexture([[Interface\AddOns\SarychUI\media\textures\questtracker\QuestTracker]])
    texture:SetTexCoord(19/1024, 581/1024, 326/512, (382 - (bottomTrim or 0))/512)
    texture:SetAlpha(0.9)
end

-- OptionsBaseCheckButtonTemplate artwork, without its Blizzard CVar callbacks.
-- Native 26px textures include transparent margins around the 16px hit box.
function Chrome:ApplyCheckbox(button, hoverOwner)
    button:SetBackdrop(nil)
    button._suiCheckboxRowHovered = false
    button._suiCheckboxDisabled = false
    button:UnlockHighlight()
    button:SetButtonState("NORMAL")
    -- Bind paths to native CheckButton slots, not independently shown regions.
    -- The client owns normal/pushed/hover/checked visibility just as in XML.
    button:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
    button:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
    button:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
    button:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    button:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
    for _, getter in ipairs({"GetNormalTexture", "GetPushedTexture", "GetHighlightTexture",
        "GetCheckedTexture", "GetDisabledCheckedTexture"}) do
        local texture = button[getter](button)
        texture:ClearAllPoints()
        texture:SetSize(26, 26)
        texture:SetPoint("CENTER", button, "CENTER", 0, 0)
        texture:SetTexCoord(0, 1, 0, 1)
        texture:SetVertexColor(1, 1, 1, 1)
        texture:SetDesaturated(false)
        texture:SetBlendMode(getter == "GetHighlightTexture" and "ADD" or "BLEND")
    end
    button.check = button:GetCheckedTexture()
    button:SetChecked(false)
    -- Clicking can rebuild the page while hovered; OnLeave is not guaranteed.
    button:HookScript("OnHide", function()
        button._suiCheckboxRowHovered = false
        button:UnlockHighlight()
        button:SetButtonState("NORMAL")
    end)
    if hoverOwner then
        hoverOwner:HookScript("OnEnter", function()
            button._suiCheckboxRowHovered = true
            if not button._suiCheckboxDisabled then button:LockHighlight() end
        end)
        hoverOwner:HookScript("OnLeave", function()
            button._suiCheckboxRowHovered = false
            button:UnlockHighlight()
        end)
    end
    return button.check
end

function Chrome:SetCheckboxState(button, checked, disabled)
    button._suiCheckboxDisabled = disabled and true or false
    button:SetChecked(checked and true or false)
    if disabled then
        button:UnlockHighlight()
        button:Disable()
    else
        button:Enable()
        if button._suiCheckboxRowHovered then button:LockHighlight() end
    end
end

function Chrome:ApplyCloseButton(button)
    button:SetSize(self.closeSize, self.closeSize)
    button:SetHitRectInsets(0, 0, 0, 0)
    button:SetBackdrop(nil)
    button:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    button:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    button:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
    button:SetDisabledTexture("")
    -- Skinners may have cleared the alpha/UVs of the original button regions.
    for _, getter in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture" }) do
        local texture = button[getter] and button[getter](button)
        if texture then
            texture:ClearAllPoints()
            texture:SetAllPoints(button)
            texture:SetAlpha(1)
            texture:SetTexCoord(0, 1, 0, 1)
            texture:SetVertexColor(1, 1, 1, 1)
            texture:SetDesaturated(getter == "GetNormalTexture")
        end
    end
end

-- For focused edit boxes without a permanent OnUpdate. Leave the click with its target.
function Chrome:WatchOutsideClick(edit, surface, keepFocus)
    if not IsMouseButtonDown or not MouseIsOver then return end
    local held = IsMouseButtonDown()
    edit:SetScript("OnUpdate", function(self)
        local down = IsMouseButtonDown()
        local pressed = down and not held
        held = down
        if pressed and not MouseIsOver(surface or self) and not (keepFocus and keepFocus()) then
            self:ClearFocus()
        end
    end)
end
