-- Independent secure actions. These never borrow/overwrite Blizzard's 120 slots.
local F = SarychUI.ActionBars
F.storedButtons = setmetatable({}, {__mode="k"})
F.storedGridRequests = 0

function F:UpdateStoredButtonVisibility(button)
    -- Like native action buttons, reveal empty destinations while dragging.
    -- Protected visibility changes requested during combat wait until it ends.
    if InCombatLockdown() then return end
    local state = self.storedButtons[button]
    if not state then return end
    local module = SarychUI.modules and SarychUI.modules.mainmenubar
    local editing = module and ((module.CreatedPanels and module.CreatedPanels.editing)
        or (module.FreeStyle and module.FreeStyle.active and module.FreeStyle.editing))
    local binding = SarychUI.BindingMode and SarychUI.BindingMode:IsActive("mainmenubar")
    local cursor = GetCursorInfo()
    local dragging = cursor == "spell" or cursor == "item" or cursor == "macro"
        or cursor == "action" or cursor == "companion" or cursor == "equipmentset"
    local show = state.enabled and (state.get() ~= nil or GetCVar("alwaysShowActionBars") == "1"
        or self.storedGridRequests > 0 or dragging or editing or binding
        or (self.IsSpellBookGridShown and self:IsSpellBookGridShown()))
    if show then
        if not button:IsShown() then button:Show() end
    elseif button:IsShown() then button:Hide() end
end

local function MacroIndex(action)
    if not action then return end
    local name = action.id and GetMacroInfo(action.id)
    if name == action.name then return action.id end
    local index = action.name and GetMacroIndexByName(action.name)
    if index and index > 0 then return index end
end

function F:GetButtonActionInfo(button)
    local state = self.storedButtons[button]
    if state then
        local action = state.get()
        if action then
            local id = action.id
            if action.kind == "macro" then id = MacroIndex(action) end
            return action.kind, id, action
        end
        return
    end
    if button and button.action then return GetActionInfo(button.action) end
end

-- Resolve macros through the client on every update (conditionals can change).
function F:GetButtonPayload(button)
    local kind, id, action = self:GetButtonActionInfo(button)
    if kind == "macro" and id then
        local library = LibStub and LibStub("LibInternalCooldowns-1.1", true)
        if library and library.GetMacroItemID then
            local item = library:GetMacroItemID(id)
            if item then return "item", item end
        end
        local name, link = GetMacroItem(id)
        if link then return "item", tonumber(link:match("item:(%d+)")) or link end
        if name then return "item", name end
        local name, rank, spell = GetMacroSpell(id)
        if name then return "spell", spell or (name .. (rank and rank ~= "" and "(" .. rank .. ")" or "")) end
    elseif kind == "spell" then
        return kind, self.storedButtons[button] and (action.id or action.spell) or id
    elseif kind == "item" then return kind, id end
end

local function SpellQuery(value)
    if type(value) ~= "number" then return value end
    -- Wrath's spellbook APIs interpret numeric arguments as book indices.
    -- Spell IDs remain the saved identity; query usability/current/CD by name.
    local name, rank = GetSpellInfo(value)
    if name then return name .. (rank and rank ~= "" and "(" .. rank .. ")" or "") end
end

function F:GetButtonCooldown(button)
    if not self.storedButtons[button] then
        if button and button.action then return GetActionCooldown(button.action) end
        return 0, 0, 0
    end
    local kind, id = self:GetButtonPayload(button)
    -- GetItemCooldown is intentionally read dynamically: InternalCooldowns owns
    -- this API while enabled, including item procs and trinket swap cooldowns.
    if kind == "item" and id then return GetItemCooldown(id) end
    if kind == "spell" and id then
        local spell = SpellQuery(id)
        if spell then return GetSpellCooldown(spell) end
    end
    return 0, 0, 0
end

function F:GetButtonUsable(button)
    if not self.storedButtons[button] then return IsUsableAction(button.action) end
    local kind, id = self:GetButtonPayload(button)
    if kind == "spell" and id then
        local spell = SpellQuery(id)
        if spell then return IsUsableSpell(spell) end
        return false, false
    end
    if kind == "item" and id then return IsUsableItem(id) end
    return true, false
end

function F:GetButtonRange(button)
    if not self.storedButtons[button] then return IsActionInRange(button.action) end
    local kind, id = self:GetButtonPayload(button)
    if kind == "spell" and id then return IsSpellInRange(GetSpellInfo(id) or id, "target") end
    if kind == "item" and id then return IsItemInRange(id, "target") end
end

function F:GetButtonItemID(button)
    local kind, id = self:GetButtonPayload(button)
    if kind == "item" then
        local number = tonumber(id) or tonumber(tostring(id):match("item:(%d+)"))
        if number then return number end
        local _, link = GetItemInfo(id)
        return link and tonumber(link:match("item:(%d+)"))
    end
end

function F:GetButtonSpellID(button)
    local kind, id = self:GetButtonPayload(button)
    if kind ~= "spell" then return end
    if type(id) == "number" then return id end
    local link = GetSpellLink and GetSpellLink(id)
    return link and tonumber(link:match("spell:(%d+)"))
end

function F:ReadCursorAction()
    local kind, id, detail, spellID = GetCursorInfo()
    if kind == "action" then
        kind, id, detail = GetActionInfo(id)
        if kind == "spell" then spellID = id end
    end
    if kind == "spell" then
        local name, rank = GetSpellInfo(spellID or id, not spellID and detail or nil)
        if not name then return end
        local spell = name .. (rank and rank ~= "" and "(" .. rank .. ")" or "")
        local link = GetSpellLink and GetSpellLink(spell)
        return {kind="spell", id=spellID or (link and tonumber(link:match("spell:(%d+)"))), spell=spell}
    elseif kind == "item" and tonumber(id) then return {kind="item", id=tonumber(id)}
    elseif kind == "macro" then
        local name = GetMacroInfo(id)
        if name then return {kind="macro", id=id, name=name} end
    elseif kind == "companion" then
        local _, _, spell = GetCompanionInfo(detail, id)
        if spell then return {kind="spell", id=spell, spell=GetSpellInfo(spell), companion=id, companionType=detail} end
    elseif kind == "equipmentset" and type(id) == "string" and not id:find("[\r\n]") then
        return {kind="equipmentset", id=id}
    end
end

function F:PickupStoredAction(action)
    if not action then return end
    if action.companion then PickupCompanion(action.companionType, action.companion)
    elseif action.kind == "spell" then PickupSpell(action.spell or action.id)
    elseif action.kind == "item" then PickupItem(action.id)
    elseif action.kind == "macro" then local index=MacroIndex(action); if index then PickupMacro(index) end
    -- Stored equipment sets use names, like GearSetButton in FrameXML.
    elseif action.kind == "equipmentset" and GetEquipmentSetInfoByName(action.id) then PickupEquipmentSetByName(action.id) end
end

function F:ApplyStoredAction(button)
    if InCombatLockdown() then return false end
    local state = self.storedButtons[button]
    local action = state.enabled and state.get() or nil
    for _, field in ipairs({"type", "spell", "item", "macro", "macrotext"}) do button:SetAttribute(field, nil) end
    if action then
        if action.kind == "spell" then
            button:SetAttribute("spell", action.id or action.spell); button:SetAttribute("type", "spell")
        elseif action.kind == "item" then
            button:SetAttribute("item", "item:" .. action.id); button:SetAttribute("type", "item")
        elseif action.kind == "macro" then
            local index=MacroIndex(action)
            if index then button:SetAttribute("macro", index); button:SetAttribute("type", "macro") end
        elseif action.kind == "equipmentset" and type(action.id)=="string" and not action.id:find("[\r\n]") then
            button:SetAttribute("macrotext", "/equipset " .. action.id); button:SetAttribute("type", "macro")
        end
    end
    return true
end

function F:UpdateStoredButton(button)
    local state = self.storedButtons[button]
    if not state or not state.enabled then return end
    local kind, id, action = self:GetButtonActionInfo(button)
    local texture, label, count
    if kind == "spell" then texture = select(3, GetSpellInfo(id or action.spell))
    elseif kind == "item" then texture = GetItemIcon(id); count = GetItemCount(id)
    elseif kind == "macro" and id then label, texture = GetMacroInfo(id)
    elseif kind == "equipmentset" then
        local icon = GetEquipmentSetInfoByName(id)
        texture = icon and ("Interface\\Icons\\" .. icon)
        label = id
    end
    button.icon:SetTexture(texture)
    button.count:SetText(count and count > 1 and count or "")
    button.name:SetText(label or "")
    button.name:Show()
    local key = GetBindingKey("CLICK " .. button:GetName() .. ":LeftButton")
    button.hotkey:SetText(key and GetBindingText(key, "KEY_", 1) or "")
    local payload, value = self:GetButtonPayload(button)
    if payload == "item" and value then
        count = GetItemCount(value)
        button.count:SetText(count and count > 1 and count or "")
    end
    local filled = texture ~= nil
    if state.filled ~= filled then
        state.filled = filled
        button:SetNormalTexture(filled and "Interface\\Buttons\\UI-Quickslot2" or "Interface\\Buttons\\UI-Quickslot")
    end
    local border = _G[button:GetName() .. "Border"]
    if border then
        if payload == "item" and value and IsEquippedItem and IsEquippedItem(value) then
            border:SetVertexColor(0, 1, 0, .35); border:Show()
        else border:Hide() end
    end
    local spell = payload == "spell" and value and SpellQuery(value)
    local checked = spell and IsCurrentSpell(spell)
        or payload == "item" and value and IsCurrentItem(value)
    if spell and IsAutoRepeatSpell and IsAutoRepeatSpell(spell) then checked = true end
    button:SetChecked(checked and true or false)
    button:UpdateCooldown()
    local module = SarychUI.modules and SarychUI.modules.mainmenubar
    if module then
        if module.UpdateButtonColorIndication then module:UpdateButtonColorIndication(button) end
        if module.ApplyHotkeyAlpha then module:ApplyHotkeyAlpha(button, "created") end
        if module.UpdateMacroNames then module:UpdateMacroNames(button) end
    end
    self:UpdateStoredButtonVisibility(button)
    if CheeseActionButton_Update then CheeseActionButton_Update(button) end
end

function F:CreateStoredButton(name, parent, get, set)
    local button = CreateFrame("CheckButton", name, parent, "ActionButtonTemplate,SecureActionButtonTemplate")
    button:SetSize(36, 36)
    button:RegisterForClicks("AnyUp"); button:RegisterForDrag("LeftButton")
    button:SetAttribute("checkselfcast", true); button:SetAttribute("checkfocuscast", true)
    button.icon, button.cooldown = _G[name .. "Icon"], _G[name .. "Cooldown"]
    button.hotkey, button.name, button.count = _G[name .. "HotKey"], _G[name .. "Name"], _G[name .. "Count"]
    button.icon:SetAllPoints(button)
    local state = {get=get, set=set, enabled=true}
    self.storedButtons[button] = state
    function button:UpdateCooldown()
        local start, duration, enabled = F:GetButtonCooldown(self)
        CooldownFrame_SetTimer(self.cooldown, start or 0, duration or 0, enabled or 0)
        if SarychUI_NotifyCooldown then SarychUI_NotifyCooldown(self.cooldown, start or 0, duration or 0, enabled or 0, "actionBars") end
    end
    local function Receive()
        if InCombatLockdown() or not state.enabled then return false end
        local action = F:ReadCursorAction()
        if not action then return false end
        local old = state.get()
        state.set(action); ClearCursor(); F:PickupStoredAction(old)
        F:ApplyStoredAction(button); F:UpdateStoredButton(button)
        return true
    end
    button:SetScript("OnReceiveDrag", Receive)
    button:SetScript("PreClick", function()
        if not InCombatLockdown() and GetCursorInfo() then
            Receive()
            button:SetAttribute("type", nil)
            state.restoreClick = true
        end
    end)
    button:SetScript("PostClick", function()
        if state.restoreClick then state.restoreClick=nil; F:ApplyStoredAction(button) end
    end)
    button:SetScript("OnDragStart", function()
        if InCombatLockdown() or not state.enabled or GetCursorInfo() then return end
        if GetCVar("lockActionBars") == "1" and not IsModifiedClick("PICKUPACTION") then return end
        local action = state.get()
        if not action then return end
        F:PickupStoredAction(action)
        -- Explicit drag also removes orphan shortcuts: deleted sets/macros and
        -- unlearned spells cannot be placed on the native cursor anymore.
        state.set(nil); F:ApplyStoredAction(button); F:UpdateStoredButton(button)
    end)
    button:SetScript("OnEnter", function()
        local action = state.enabled and state.get()
        if not action then GameTooltip:Hide(); return end
        -- Match ActionButton_SetTooltip in dev/FrameXML/ActionButton.lua:
        -- ordinary content tooltips, default anchoring, nothing on empty slots.
        if GetCVar("UberTooltips") == "1" then
            GameTooltip_SetDefaultAnchor(GameTooltip, button)
        else GameTooltip:SetOwner(button, "ANCHOR_RIGHT") end
        local kind, id = F:GetButtonPayload(button)
        if kind == "item" and id then
            local _, link = GetItemInfo(id)
            if not link then GameTooltip:Hide(); return end
            GameTooltip:SetHyperlink(link)
        elseif kind == "spell" and id then
            local link = GetSpellLink(id)
            if not link then GameTooltip:Hide(); return end
            GameTooltip:SetHyperlink(link)
        else
            GameTooltip:SetText(action.name or tostring(action.id or ""))
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:SetScript("OnHide", function()
        if Cheese_SetExternalAction then Cheese_SetExternalAction(button, nil) end
        if CheeseActionButton_HideOverlayGlow then CheeseActionButton_HideOverlayGlow(button) end
    end)
    button:HookScript("OnShow", function()
        if CheeseActionButton_Update then CheeseActionButton_Update(button) end
    end)
    self:RegisterActionButton(button)
    -- The first content update sets the correct occupied/empty slot texture;
    -- the style's normal-texture setter then keeps future changes consistent.
    self:UpdateStoredButton(button)
    if SarychUI_InterfaceStyle and SarychUI_InterfaceStyle.StyleActionButton then SarychUI_InterfaceStyle.StyleActionButton(button) end
    return button
end
