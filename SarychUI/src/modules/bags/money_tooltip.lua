local MoneyTooltip = {}
SarychUI.BagMoneyTooltip = MoneyTooltip
local tooltip, owner

function MoneyTooltip:Hide(frame)
    if frame and frame ~= owner then return end
    owner = nil
    if tooltip then tooltip:Hide() end
end

function MoneyTooltip:Show(frame)
    if not frame or not frame:IsShown() then return end
    if not tooltip then
        tooltip = CreateFrame("GameTooltip", "SarychUIBagMoneyTooltip", UIParent, "GameTooltipTemplate")
        tooltip:SetFrameStrata("TOOLTIP")
        tooltip:SetClampedToScreen(true)
    end
    owner = frame
    tooltip:Hide()
    tooltip:SetOwner(frame, "ANCHOR_TOPLEFT")
    tooltip:ClearLines()
    if not SarychUI.Gold:PopulateTooltip(tooltip) then self:Hide(); return end
    local theme = SarychUI.OptionsTheme
    theme:ApplyFlat(tooltip, theme.colors.tooltipBg, theme.colors.border)
    for line = 1, tooltip:NumLines() do
        for _, side in ipairs({"Left", "Right"}) do
            local text = _G[tooltip:GetName() .. "Text" .. side .. line]
            if text then
                local font = text:GetFont()
                text:SetFont(font, line == 1 and 13 or 12, "")
            end
        end
    end
    tooltip:Show()
end

function MoneyTooltip:Refresh()
    if owner then
        if owner:IsShown() then self:Show(owner) else self:Hide() end
    end
end

function MoneyTooltip:Attach(frame)
    if frame._suiMoneyTooltip then return end
    frame._suiMoneyTooltip = true
    frame:SetScript("OnEnter", function(self) MoneyTooltip:Show(self) end)
    frame:SetScript("OnLeave", function(self) MoneyTooltip:Hide(self) end)
    frame:SetScript("OnHide", function(self) MoneyTooltip:Hide(self) end)
end
