-- One session ledger and tooltip content for chat datatexts and bag money.
local Gold = {}
SarychUI.Gold = Gold
local earned, spent, lastMoney = 0, 0, nil

local function Money(amount)
    return (amount < 0 and "-" or "") .. GetMoneyString(math.abs(amount))
end

local function Label(key)
    return SarychUI.L and SarychUI.L["ChatData_" .. key] or key
end

function Gold:Update()
    local global = SarychUI.db and SarychUI.db.global
    if not global or not IsLoggedIn() then return end
    global.chatDataTexts = global.chatDataTexts or {}
    local db = global.chatDataTexts
    local realm, name = GetRealmName(), UnitName("player")
    if not realm or not name then return end
    local current = GetMoney()
    -- Saved balances include previous logins; only observed changes count as
    -- session income. Repeated reads from either consumer are idempotent.
    if lastMoney then
        local change = current - lastMoney
        if change < 0 then spent = spent - change else earned = earned + change end
    end
    lastMoney = current
    db.gold, db.class = db.gold or {}, db.class or {}
    db.gold[realm], db.class[realm] = db.gold[realm] or {}, db.class[realm] or {}
    db.gold[realm][name] = current
    db.class[realm][name] = select(2, UnitClass("player"))
    return current, db, realm, name
end

function Gold:ResetSession()
    self:Update()
    earned, spent = 0, 0
end

function Gold:ResetData()
    local _, db = self:Update()
    if not db then return end
    db.gold = nil
    self:Update()
end

function Gold:PopulateTooltip(tooltip)
    local current, db, realm, name = self:Update()
    if not current then return false end
    tooltip:AddLine(Label("Session:"))
    tooltip:AddDoubleLine(Label("Earned:"), Money(earned), 1, 1, 1, 1, 1, 1)
    tooltip:AddDoubleLine(Label("Spent:"), Money(spent), 1, 1, 1, 1, 1, 1)
    local net = earned - spent
    if net < 0 then
        tooltip:AddDoubleLine(Label("Deficit:"), Money(net), 1, 0, 0, 1, 1, 1)
    elseif net > 0 then
        tooltip:AddDoubleLine(Label("Profit:"), Money(net), 0, 1, 0, 1, 1, 1)
    end
    tooltip:AddLine(" ")
    tooltip:AddLine(Label("Character: "))
    local names, total = {}, 0
    for character in pairs(db.gold[realm]) do names[#names + 1] = character end
    table.sort(names)
    for _, character in ipairs(names) do
        local amount = db.gold[realm][character]
        local class = db.class[realm][character] or "PRIEST"
        local color = (CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[class]) or RAID_CLASS_COLORS[class]
            or {r = 1, g = 1, b = 1}
        local title = character == name and character .. " |TInterface\\FriendsFrame\\StatusIcon-Online:14|t" or character
        tooltip:AddDoubleLine(title, Money(amount), color.r, color.g, color.b, 1, 1, 1)
        total = total + amount
    end
    tooltip:AddLine(" ")
    tooltip:AddLine(Label("Server: "))
    tooltip:AddDoubleLine(Label("Total: "), Money(total), 1, 1, 1, 1, 1, 1)
    local currencyHeader
    for i = 1, MAX_WATCHED_TOKENS do
        local currency, count, kind, icon = GetBackpackCurrencyInfo(i)
        if currency and count then
            if not currencyHeader then
                tooltip:AddLine(" ")
                tooltip:AddLine(CURRENCY .. ":")
                currencyHeader = true
            end
            if kind == 1 then icon = "Interface\\PVPFrame\\PVP-ArenaPoints-Icon"
            elseif kind == 2 then icon = "Interface\\PVPFrame\\PVP-Currency-" .. UnitFactionGroup("player") end
            tooltip:AddDoubleLine(string.format("|T%s:14:14:0:0:64:64:4:60:4:60|t %s", icon, currency), count, 1, 1, 1)
        end
    end
    return true
end

-- Accounting starts at login even when the chat panel is disabled or displays
-- another datatext. Neither hovering nor opening bags starts a new session.
local driver = CreateFrame("Frame")
driver:RegisterEvent("PLAYER_LOGIN")
driver:RegisterEvent("PLAYER_MONEY")
driver:SetScript("OnEvent", function() Gold:Update() end)
