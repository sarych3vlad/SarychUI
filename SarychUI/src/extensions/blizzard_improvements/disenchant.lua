-- Secure item targeting for 3.3.5. Only arm the exact slot for the user's
-- modified left click. Never run /use if the spell failed to start.
local SUI = SarychUI
local module = SUI.modules.blizzard_improvements
local SPELL = 13262
local driver, button, scan, key, active, armed, retryAt
local owner, bag, slot, link, lastFocus, anchor, clicked
local scannerName = "SarychUIDisenchantScan"

local bookKnown
local function Flag(v) return v == true or v == 1 end

local function KnowsSpell()
    if IsSpellKnown and Flag(IsSpellKnown(SPELL)) then return true end
    if bookKnown ~= nil then return bookKnown end
    if not GetNumSpellTabs or not GetSpellLink then return false end
    bookKnown = false
    for tab = 1, GetNumSpellTabs() do
        local _, _, offset, count = GetSpellTabInfo(tab)
        for i = offset + 1, offset + count do
            local spellLink = GetSpellLink(i, BOOKTYPE_SPELL)
            if spellLink and tonumber(spellLink:match("spell:(%d+)")) == SPELL then
                bookKnown = true
                return true
            end
        end
    end
    return false
end

local function Held()
    return Flag(IsAltKeyDown()) == (key == "ALT")
       and Flag(IsControlKeyDown()) == (key == "CTRL")
       and Flag(IsShiftKeyDown()) == (key == "SHIFT")
end

local function SlotOf(frame)
    if not frame or not frame.GetID or not frame:IsVisible() or frame._suiFreeSpaceStack
        or frame._suiFreeSpaceHidden then return end
    local parent = frame:GetParent()
    if not parent or not parent.GetID then return end
    local b, s = parent:GetID(), frame:GetID()
    if not b or b < 0 or b > (NUM_BAG_SLOTS or 4) or not s or s < 1 then return end
    local name = frame:GetName() or ""
    if not name:match("^ContainerFrame%d+Item%d+$")
        and not (frame.bagID == b and frame.slotID == s) then return end
    if s <= GetContainerNumSlots(b) then return b, s end
end

local function FindSlot(focus)
    -- Cooldown and hover layers may receive mouse focus instead of the slot.
    for depth = 1, 4 do
        if not focus or focus == UIParent or focus == WorldFrame then break end
        local b,s = SlotOf(focus)
        if b then return focus,b,s end
        focus = focus.GetParent and focus:GetParent()
    end
end

local function Skill()
    local profession = GetSpellInfo(7411)
    if not profession then return end
    for n = 1, GetNumSkillLines() do
        local name, header, _, rank = GetSkillLineInfo(n)
        if name == profession and not header then return rank end
    end
end

-- Some realms omit all disenchant lines. Limit the fallback to equippable
-- uncommon/rare/epic armor and weapons. The server still validates the cast.
local function Equipment(item)
    local _,_,quality,level,_,kind,_,_,equip = GetItemInfo(item)
    if not quality or not level then return false, "нет данных о предмете", true end
    if quality < 2 or quality > 4 or not equip or equip == "" or equip == "INVTYPE_BODY"
        or equip == "INVTYPE_TABARD" or equip == "INVTYPE_BAG" then
        return false, "неподходящий тип или качество"
    end
    local weapon, armor = GetAuctionItemClasses()
    if not kind or (kind ~= weapon and kind ~= armor) then return false, "не оружие и не броня" end
    -- Approximate profession thresholds for gear with no client requirement.
    local rank = Skill()
    local needed
    if level <= 60 then needed = math.max(1, math.ceil((level - 20) / 5) * 25)
    elseif level <= 99 then needed = 225
    elseif quality == 4 then needed = level < 200 and 300 or 375
    elseif level <= (quality == 2 and 120 or 115) then needed = 275
    elseif quality == 2 and level > 153 then needed = 350
    else needed = 325 end
    if rank and rank < needed then return false, "навык " .. rank .. " / ~" .. needed end
    return true, "по экипировке"
end

local function Plain(text)
    if text then return (text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("%s+"," "):match("^%s*(.-)%s*$")) end
end

local function Eligible(b, s, item)
    local texture, _, locked = GetContainerItemInfo(b, s)
    if not texture or Flag(locked) then return false, "ячейка пуста или заблокирована" end
    if not KnowsSpell() then return false, "заклинание 13262 не найдено" end
    scan:SetOwner(UIParent, "ANCHOR_NONE")
    scan:ClearLines()
    scan:SetBagItem(b, s)
    local allowed, reason
    for i = 2, scan:NumLines() do
        local line = _G[scannerName .. "TextLeft" .. i]
        local text = Plain(line and line:GetText())
        if text and text == Plain(ITEM_DISENCHANT_NOT_DISENCHANTABLE) then
            allowed, reason = false, "распыление запрещено"
            break
        elseif text and text == Plain(ITEM_DISENCHANT_ANY_SKILL) then
            allowed, reason = true, "по подсказке"
        elseif text and ITEM_DISENCHANT_MIN_SKILL then
            local required = tonumber(text:match("(%d+)"))
            local profession = GetSpellInfo(7411)
            if required and profession and text == Plain(string.format(ITEM_DISENCHANT_MIN_SKILL, profession, required)) then
                local r,g = line:GetTextColor()
                local rank = Skill()
                allowed = (rank or required) >= required and not (r > .8 and g < .35)
                reason = "навык " .. tostring(rank or "?") .. " / " .. required
                if not allowed then break end
            end
        end
    end
    scan:Hide()
    if allowed ~= nil then return allowed, reason end
    return Equipment(item)
end

local function Disarm()
    if not armed then return end
    button:SetAttribute(armed .. "type1", nil)
    button:SetAttribute(armed .. "spell1", nil)
    button:SetAttribute(armed .. "target-bag1", nil)
    button:SetAttribute(armed .. "target-slot1", nil)
    armed = nil
end

local function Clear()
    if not button or InCombatLockdown() then return end
    Disarm()
    if button:IsShown() then button:Hide() end
    owner, bag, slot, link, anchor, clicked = nil, nil, nil, nil, nil, nil
end

local function Ready()
    return active and not InCombatLockdown() and Held() and not GetCursorInfo()
        and not SpellIsTargeting() and not UnitCastingInfo("player") and not UnitChannelInfo("player")
end

local function BeforeClick(self, mouse)
    if InCombatLockdown() then return end
    Disarm()
    if mouse ~= "LeftButton" or not owner or not Ready() or not owner:IsMouseOver() then return end
    local b, s = SlotOf(owner)
    if b ~= bag or s ~= slot or GetContainerItemLink(b,s) ~= link or not Eligible(b,s,link) then return end
    armed = key:lower() .. "-"
    self:SetAttribute(armed .. "spell1", SPELL)
    self:SetAttribute(armed .. "target-bag1", b)
    self:SetAttribute(armed .. "target-slot1", s)
    self:SetAttribute(armed .. "type1", "spell")
end

local function SameSlot()
    if not owner or not owner:IsVisible() or not owner:IsMouseOver() then return false end
    local b,s = SlotOf(owner)
    return b == bag and s == slot and GetContainerItemLink(b,s) == link
end

local function AfterClick()
    if InCombatLockdown() then return end
    -- Drop the secure action immediately. Keep mouse and tooltip ownership
    -- through the cast instead of bouncing back to the bag on every update.
    local sent = armed ~= nil
    Disarm()
    if (sent or clicked) and Held() and SameSlot() then
        clicked = true
    else
        Clear()
    end
end

local function Update()
    if clicked and active and not InCombatLockdown() and Held() and GetMouseFocus() == button then
        -- Inventory events and PreClick validate the link. Avoid polling it every frame.
        if owner and owner:IsVisible() and owner:IsMouseOver() then return end
        Clear()
        lastFocus = nil
        return
    end
    if not Ready() then
        Clear()
        lastFocus = nil
        if not active or InCombatLockdown() or not Held() then driver:Hide() end
        return
    end
    local focus = GetMouseFocus()
    if focus == button then
        if owner and owner:IsVisible() and owner:IsMouseOver() then return end
        Clear()
        lastFocus = nil
        return
    end
    if focus == lastFocus and (not retryAt or GetTime() < retryAt) then return end
    retryAt = nil
    lastFocus = focus
    Clear()
    local target, b, s = FindSlot(focus)
    if not b then return end
    local item = GetContainerItemLink(b,s)
    if not item then return end
    local ok, _, retry = Eligible(b,s,item)
    if not ok then
        if retry then retryAt = GetTime() + .3 end
        return
    end
    focus = target
    local x,y = focus:GetCenter()
    if not x or not y then return end
    owner, bag, slot, link = focus,b,s,item
    -- Capture the bag's side before its OnLeave hides GameTooltip.
    anchor = GameTooltip:IsOwned(focus) and GameTooltip:GetAnchorType()
    if not anchor or anchor == "ANCHOR_NONE" or anchor == "ANCHOR_PRESERVE" then
        anchor = focus:GetRight() >= GetScreenWidth() / 2 and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
    end
    -- Do not anchor a protected button to the bag layout.
    local scale = focus:GetEffectiveScale() / button:GetEffectiveScale()
    button:ClearAllPoints()
    button:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x*scale, y*scale)
    button:SetSize(focus:GetWidth()*scale, focus:GetHeight()*scale)
    button:Show()
    AutoCastShine_AutoCastStart(button, .5, .5, 1)
end

local function CreateOverlay()
    scan = CreateFrame("GameTooltip", scannerName, UIParent, "GameTooltipTemplate")
    button = CreateFrame("Button", "SarychUIDisenchantButton", UIParent,
        "SecureActionButtonTemplate,AutoCastShineTemplate")
    button:Hide()
    button:SetFrameStrata("FULLSCREEN_DIALOG")
    button:RegisterForClicks("LeftButtonUp")
    for _,spark in ipairs(button.sparkles) do
        spark:SetSize(spark:GetWidth()*3, spark:GetHeight()*3)
    end
    button:SetScript("PreClick", BeforeClick)
    button:SetScript("PostClick", AfterClick)
    button:SetScript("OnHide", function(self)
        AutoCastShine_AutoCastStop(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    button:SetScript("OnEnter", function(self)
        if not owner or (GameTooltip:IsOwned(self) and GameTooltip:IsShown()) then return end
        GameTooltip:SetOwner(self, anchor)
        GameTooltip:SetBagItem(bag,slot)
    end)
    button:SetScript("OnLeave", function()
        lastFocus = nil
        Clear()
    end)
end

local function Configure(enabled)
    bookKnown, retryAt = nil, nil
    active = false
    if not driver and not enabled then return end
    if not driver then
        driver = CreateFrame("Frame")
        driver:SetScript("OnUpdate", Update)
        driver:SetScript("OnEvent", function(self,event)
            if event == "SPELLS_CHANGED" or event == "PLAYER_ENTERING_WORLD" then bookKnown = nil end
            if event == "PLAYER_REGEN_ENABLED" then
                module:ApplyEasyDisenchant()
                return
            end
            -- Locks and bag updates also fire for unrelated slots and during
            -- the secure click. A changed item must still lose its overlay.
            if owner and (event == "BAG_UPDATE" or event == "ITEM_LOCK_CHANGED"
                or event == "SPELLS_CHANGED") and Held() and SameSlot() then return end
            lastFocus = nil
            Clear()
            if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_LEAVING_WORLD" then
                self:Hide()
            elseif active and not InCombatLockdown() and (event == "MODIFIER_STATE_CHANGED" or Held()) and KnowsSpell() then
                -- Some clients report the new modifier only on the following frame.
                self:Show()
            else
                self:Hide()
            end
        end)
    end
    driver:Hide()
    driver:UnregisterAllEvents()
    lastFocus = nil
    if InCombatLockdown() then
        driver:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    Clear()
    if button then UnregisterStateDriver(button, "visibility") end
    if not enabled then return end
    if not button then CreateOverlay() end
    RegisterStateDriver(button, "visibility", "[combat] hide")
    active = true
    for _,event in ipairs({"MODIFIER_STATE_CHANGED","SPELLS_CHANGED","BAG_UPDATE","ITEM_LOCK_CHANGED",
        "PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_LEAVING_WORLD","PLAYER_ENTERING_WORLD"}) do
        driver:RegisterEvent(event)
    end
    if Held() and KnowsSpell() then driver:Show() end
end

function module:ApplyEasyDisenchant()
    local modules = SUI.db and SUI.db.profile and SUI.db.profile.modules
    local db = modules and modules.tools
    local selected = db and db.disenchantModifier
    key = (selected == "CTRL" or selected == "SHIFT") and selected or "ALT"
    Configure(db and (db.enableEasyDisenchant == 1 or db.enableEasyDisenchant == true)
        and SUI:IsBlizzardImprovementsEnabled())
end

function module:DisableEasyDisenchant()
    Configure(false)
end

-- One local snapshot for troubleshooting. Does not select, cast or use an item.
if SlashCmdList then
    SLASH_SARYCHUIDISENCHANT1 = "/suide"
    SlashCmdList.SARYCHUIDISENCHANT = function()
        local focus = GetMouseFocus()
        if focus == button then focus = owner end
        local _,b,s = FindSlot(focus)
        local item = b and GetContainerItemLink(b,s)
        local ok,reason
        if active and item and not InCombatLockdown() then ok,reason = Eligible(b,s,item) end
        print("[SUI DE] active=" .. tostring(not not active) .. " key=" .. tostring(key)
            .. " spell13262=" .. tostring(KnowsSpell()) .. " combat=" .. tostring(InCombatLockdown())
            .. " focus=" .. tostring(focus and focus:GetName()) .. " slot=" .. tostring(b) .. "/" .. tostring(s)
            .. " eligible=" .. tostring(ok) .. " " .. (reason or ""))
    end
end
