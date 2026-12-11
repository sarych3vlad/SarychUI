-- Chat adapter for the shared bag/datatext gold ledger.
local DT = _G.SarychUI_ChatDataTexts
local E, L = DT.Engine, DT.L
local Gold = SarychUI.Gold

local function OnEvent(self)
    local current = Gold:Update()
    if current then self.text:SetText(E:FormatMoney(current)) end
end

local function OnEnter(self)
    if not DT:SetupTooltip(self) then return end
    if not Gold:PopulateTooltip(DT.tooltip) then return end
    DT.tooltip:AddLine(" ")
    DT.tooltip:AddLine("|cffaaaaaa" .. L["Reset Counters: Hold Shift + Left Click"] .. "|r")
    DT.tooltip:AddLine("|cffaaaaaa" .. L["Reset Data: Hold Shift + Right Click"] .. "|r")
    DT.tooltip:Show()
end

local function OnClick(self, button)
    if button == "RightButton" and IsShiftKeyDown() then
        Gold:ResetData()
        OnEvent(self)
        OnEnter(self)
    elseif button == "LeftButton" then
        if IsShiftKeyDown() then
            Gold:ResetSession()
            OnEvent(self)
            OnEnter(self)
        else
            OpenAllBags()
        end
    end
end

DT:RegisterDatatext("Gold", {"PLAYER_ENTERING_WORLD", "PLAYER_MONEY", "SEND_MAIL_MONEY_CHANGED",
    "SEND_MAIL_COD_CHANGED", "PLAYER_TRADE_MONEY", "TRADE_MONEY_CHANGED"},
    OnEvent, nil, OnClick, OnEnter, nil, L["Gold"])
