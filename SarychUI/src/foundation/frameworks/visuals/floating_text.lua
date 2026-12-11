-- Small bounded lanes of native combat-font text. Animation runs in the client,
-- with no Lua OnUpdate, event registration, or persistent queue.
local Text = {}
SarychUI.FloatingText = Text
local FONT_SIZE = 25
local DURATION, TRAVEL, MAX_ROWS = 2.2, 45, 4

function Text:Position(db, lane)
    if db.enableHealCombatTextAdjust ~= 1 then return 0, 0 end
    if lane == "plus" and db.healShiftPlus == 1 then return db.healPlusX or -467, db.healPlusY or -45 end
    if lane == "minus" and db.healShiftMinus == 1 then return db.healMinusX or 0, db.healMinusY or -50 end
    return 0, 0
end

function Text:Font()
    if CombatTextFont and CombatTextFont.GetFont then
        local path, size, flags = CombatTextFont:GetFont()
        if path then return path, size or FONT_SIZE, flags or "" end
    end
    -- Match the native incoming damage/healing text, including its size.
    return STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", FONT_SIZE, ""
end

function Text:CreateLane(parent)
    local lane = CreateFrame("Frame", nil, parent)
    lane:SetSize(700, 1)
    lane:SetFrameStrata("HIGH")
    lane:EnableMouse(false)
    lane.rows, lane.nextRow = {}, 0
    return lane
end

-- Text, icon and optional prefix are sibling regions. They share one moving
-- frame; no inline texture depends on the client's FontString transform path.
local function LayoutRow(row, size)
    row.prefix:SetWidth(0)
    row.text:SetWidth(0)
    local prefixWidth = row.prefix:GetText() ~= "" and row.prefix:GetStringWidth() + 4 or 0
    local textWidth = math.min(660, row.text:GetStringWidth())
    row:SetSize(prefixWidth + size + 4 + textWidth, size + 4)
    row.prefix:SetWidth(math.max(1, prefixWidth))
    row.prefix:ClearAllPoints()
    row.prefix:SetPoint("LEFT", row, "LEFT", 0, 0)
    row.icon:SetSize(size, size)
    row.icon:ClearAllPoints()
    row.icon:SetPoint("LEFT", row, "LEFT", prefixWidth, 0)
    row.text:SetWidth(math.max(1, textWidth))
    row.text:ClearAllPoints()
    row.text:SetPoint("LEFT", row, "LEFT", prefixWidth + size + 4, 0)
end

function Text:Configure(lane, x, y)
    if lane.x ~= x or lane.y ~= y then
        lane:ClearAllPoints()
        lane:SetPoint("CENTER", UIParent, "CENTER", x, y)
        lane.x, lane.y = x, y
    end
    local path, size, flags = self:Font()
    if lane.fontPath ~= path or lane.fontSize ~= size or lane.fontFlags ~= flags then
        lane.fontPath, lane.fontSize, lane.fontFlags = path, size, flags
        for _, row in ipairs(lane.rows) do
            row.text:SetFont(path, size, flags)
            row.prefix:SetFont(path, size, flags)
            LayoutRow(row, size)
        end
    end
end

local function CreateRow(lane)
    local row = CreateFrame("Frame", nil, lane)
    row:EnableMouse(false)
    row.text = row:CreateFontString(nil, "OVERLAY")
    row.prefix = row:CreateFontString(nil, "OVERLAY")
    row.icon = row:CreateTexture(nil, "OVERLAY")
    for _, label in ipairs({ row.text, row.prefix }) do
        label:SetWordWrap(false)
        label:SetJustifyH("LEFT")
        label:SetFont(Text:Font())
        label:SetShadowColor(0, 0, 0, 1)
        label:SetShadowOffset(1, -1)
    end
    row.animation = row:CreateAnimationGroup()
    local move = row.animation:CreateAnimation("Translation")
    move:SetOrder(1)
    move:SetOffset(0, TRAVEL)
    move:SetDuration(DURATION)
    local fade = row.animation:CreateAnimation("Alpha")
    fade:SetOrder(1)
    fade:SetStartDelay(1.5)
    fade:SetDuration(0.7)
    fade:SetChange(-1)
    row.animation:SetScript("OnFinished", function() row:Hide() end)
    row:Hide()
    return row
end

function Text:Add(lane, message, icon, prefix, r, g, b)
    lane.nextRow = lane.nextRow % MAX_ROWS + 1
    local row = lane.rows[lane.nextRow]
    if not row then
        row = CreateRow(lane)
        lane.rows[lane.nextRow] = row
    end
    row.animation:Stop()
    row:Hide()
    local now, y, top = GetTime(), 0, nil
    local spacing = (lane.fontSize or FONT_SIZE) + 3
    for _, other in ipairs(lane.rows) do
        if other ~= row and other:IsShown() and now - other.started < DURATION then
            local currentY = other.startY + TRAVEL * math.max(0, now - other.started) / DURATION
            y = math.min(y, currentY - spacing)
            top = math.max(top or currentY, currentY)
        end
    end
    -- Place only the new row. Re-anchoring active translations made the older
    -- messages jump on each test pulse. Reuse the upper gap during large bursts
    -- instead of letting a stream of new rows drift indefinitely downwards.
    if y < -(MAX_ROWS - 1) * spacing then y = (top or 0) + spacing end
    row.started, row.startY = now, y
    row:ClearAllPoints()
    row:SetPoint("CENTER", lane, "CENTER", 0, y)
    row.text:SetText(message)
    row.text:SetTextColor(r, g, b)
    row.prefix:SetText(prefix or "")
    row.prefix:SetTextColor(r, g, b)
    if prefix and prefix ~= "" then row.prefix:Show() else row.prefix:Hide() end
    row.icon:SetTexture(icon)
    LayoutRow(row, lane.fontSize or FONT_SIZE)
    row:SetAlpha(1)
    lane:Show()
    row:Show()
    row.animation:Play()
end

function Text:Clear(lane)
    for _, row in ipairs(lane.rows) do
        row.animation:Stop()
        row:Hide()
    end
    lane:Hide()
end
