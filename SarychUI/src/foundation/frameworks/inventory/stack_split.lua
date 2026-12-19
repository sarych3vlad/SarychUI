-- Commit a partial bag stack before returning it to the cursor. WotLK trade
-- paths can use the source item rather than the cursor's uncommitted split.
-- Shared by Blizzard container buttons and the embedded bags using that template.
local SUI = SarychUI
local Split = {}
SUI.StackSplitTransfer = Split
local enabled, installed, pending, busy
local driver = CreateFrame("Frame")
driver:Hide()

local function Notify(key)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        UIErrorsFrame:AddMessage(SUI:T(key), 1, 0.2, 0.2)
    end
end
local function Stop()
    pending = nil
    driver:UnregisterAllEvents()
    driver:Hide()
end
local function Read(bag, slot)
    local texture, count, locked = GetContainerItemInfo(bag, slot)
    return texture, count, locked, GetContainerItemLink(bag, slot)
end
local function EmptySlot(sourceBag, link)
    local itemFamily = GetItemFamily and GetItemFamily(link)
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        local family = GetContainerNumFreeSlots and select(2, GetContainerNumFreeSlots(bag))
        local fits = bag == 0 or bag == sourceBag or family == 0
            or (family and itemFamily and bit and bit.band and bit.band(family, itemFamily) ~= 0)
        if fits then
            for slot = 1, GetContainerNumSlots(bag) do
                local texture, _, locked, item = Read(bag, slot)
                if not texture and not item and not locked
                    and not (GetContainerItemID and GetContainerItemID(bag, slot)) then return bag, slot end
            end
        end
    end
end
local function Finish()
    local state = pending
    if not state or busy then return end
    -- Never take over an item the user picked up while waiting for the server.
    if GetCursorInfo() then Stop(); return end
    local _, count, locked, link = Read(state.bag, state.slot)
    local _, sourceCount, sourceLocked, sourceLink = Read(state.sourceBag, state.sourceSlot)
    if link and link ~= state.link then Stop(); return end
    if sourceLink and sourceLink ~= state.link then Stop(); return end
    if link == state.link and count == state.amount and not locked and not sourceLocked
        and sourceLink == state.link and sourceCount == state.before - state.amount then
        Stop()
        -- This is now a whole, server-confirmed stack of exactly the chosen size.
        PickupContainerItem(state.bag, state.slot)
    end
end
local function Begin(original, owner, amount, bag, slot, expectedLink)
    if not enabled then return original(owner, amount) end
    if pending then Notify("ui.bags.split_wait"); return end
    local _, count, locked, link = Read(bag, slot)
    amount = tonumber(amount)
    if not amount or not count or amount < 1 or amount >= count or amount ~= math.floor(amount) then
        return original(owner, amount)
    end
    local parent = owner.GetParent and owner:GetParent()
    if not parent or parent:GetID() ~= bag or owner:GetID() ~= slot
        or link ~= expectedLink or locked or GetCursorInfo() or not link then return end
    local targetBag, targetSlot = EmptySlot(bag, link)
    if not targetBag then
        -- Do not leave a partial cursor that could trade the original full stack.
        Notify("ui.bags.split_space")
        return
    end
    original(owner, amount)
    local kind, itemID, cursorLink = GetCursorInfo()
    local sourceID = tonumber(link:match("item:(%d+)"))
    if kind ~= "item" or (itemID and sourceID and tonumber(itemID) ~= sourceID)
        or (cursorLink and tonumber(cursorLink:match("item:(%d+)")) ~= sourceID) then return end
    -- Revalidate the destination after the native callback before moving anything.
    local texture, _, targetLocked, targetLink = Read(targetBag, targetSlot)
    if texture or targetLink or targetLocked
        or (GetContainerItemID and GetContainerItemID(targetBag, targetSlot)) then
        ClearCursor()
        Notify("ui.bags.split_space")
        return
    end
    pending = { bag = targetBag, slot = targetSlot, sourceBag = bag, sourceSlot = slot,
        amount = amount, before = count, link = link, elapsed = 0 }
    driver:RegisterEvent("BAG_UPDATE")
    driver:RegisterEvent("ITEM_LOCK_CHANGED")
    driver:RegisterEvent("CURSOR_UPDATE")
    driver:Show()
    busy = true
    local ok, err = pcall(PickupContainerItem, targetBag, targetSlot)
    busy = nil
    if not ok then Stop(); error(err, 0) end
    if GetCursorInfo() then
        Stop()
        ClearCursor()
        Notify("ui.bags.split_incomplete")
        return
    end
    Finish()
end
local function Open(_, owner)
    if not enabled or not owner or type(owner.SplitStack) ~= "function" then return end
    local parent = owner.GetParent and owner:GetParent()
    local bag = parent and parent.GetID and parent:GetID()
    local slot = owner.GetID and owner:GetID()
    if type(bag) ~= "number" or bag < 0 or bag > (NUM_BAG_SLOTS or 4)
        or type(slot) ~= "number" or slot < 1 or slot > GetContainerNumSlots(bag) then return end
    -- Merchant/bank/guild split dialogs are not bag item buttons.
    local name = owner.GetName and owner:GetName()
    if not name or (not name:match("^ContainerFrame%d+Item%d+$")
        and not name:match("^ElvUI.*Slot%d+$")) then return end
    local original = owner.SplitStack == owner._suiSplitTransferWrapper
        and owner._suiSplitTransferOriginal or owner.SplitStack
    local expectedLink = GetContainerItemLink(bag, slot)
    local wrapper = function(button, amount) return Begin(original, button, amount, bag, slot, expectedLink) end
    owner._suiSplitTransferOriginal = original
    owner._suiSplitTransferWrapper = wrapper
    owner.SplitStack = wrapper
end
function Split:SetEnabled(value)
    enabled = value and true or false
    if not enabled then Stop(); return end
    if not installed and OpenStackSplitFrame then
        installed = true
        hooksecurefunc("OpenStackSplitFrame", Open)
        hooksecurefunc("ClearCursor", function() if not busy then Stop() end end)
    end
end
driver:SetScript("OnEvent", Finish)
driver:SetScript("OnUpdate", function(_, elapsed)
    if not pending then return end
    pending.elapsed = pending.elapsed + elapsed
    if pending.elapsed >= 3 then
        Stop()
        Notify("ui.bags.split_incomplete")
    end
end)

-- Keep both inventory services on the original loading path, even on a UI reload.
-- Shared by Automation and the embedded bag toolbar. Use the merchant's
-- ordinary right-click path, without picking items up or touching the cursor.
local GrayItems = {}
SUI.GrayItems = GrayItems

function GrayItems.Stack(bag, slot)
    local link = GetContainerItemLink(bag, slot)
    if not link then return end
    local _, _, quality, _, _, kind, _, _, _, _, price = GetItemInfo(link)
    if quality ~= 0 or not price or price <= 0 or not kind
        or kind == "Quest" or kind == ITEM_CLASS_QUESTITEM then return end
    local _, count, locked = GetContainerItemInfo(bag, slot)
    if locked or not count or count < 1 then return end
    local quest, questID = GetContainerItemQuestInfo(bag, slot)
    if quest or questID then return end
    return link, price * count, count
end

function GrayItems.Sell(onSold)
    local sold, total = 0, 0
    for bag = 0, NUM_BAG_SLOTS do
        for slot = 1, GetContainerNumSlots(bag) do
            local link, value, count = GrayItems.Stack(bag, slot)
            if link then
                -- Callbacks may close the merchant between stacks.
                if not MerchantFrame:IsShown() or MerchantFrame.selectedTab == 2 then
                    if total > 0 then SUI:PrintGrayItemsSold(total) end
                    return sold
                end
                UseContainerItem(bag, slot)
                sold, total = sold + 1, total + value
                if onSold then onSold(link, value, count) end
            end
        end
    end
    if total > 0 then SUI:PrintGrayItemsSold(total) end
    return sold
end
