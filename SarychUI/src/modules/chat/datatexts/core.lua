-- Standalone host for the Wrath ElvUI datatexts adapted in this directory.
-- One provider per kind: choosing the same kind twice must not count events twice.
local DT = {registered = {}, providers = {}, slots = {}}
_G.SarychUI_ChatDataTexts = DT
local E = {valueColorUpdateFuncs = {}, UIParent = UIParent, noop = function() end}
DT.Engine = E
DT.L = setmetatable({}, {__index = function(_, key)
    local value = SarychUI.L and SarychUI.L["ChatData_" .. key]
    return value or key
end})
E.db = {datatexts = {timeFormat = "%H:%M", dateFormat = "", realmTime = true,
    goldCoins = true, friends = {hideAFK = false, hideDND = false}}}

function E:RefreshPlayer()
    self.myname, self.myrealm = UnitName("player"), GetRealmName()
    self.myclass = select(2, UnitClass("player"))
    self.myrace = select(2, UnitRace("player"))
    self.mylevel = UnitLevel("player")
    self.myfaction = UnitFactionGroup("player")
    local spec, most = 0, 0
    for i = 1, 3 do
        local _, _, points = GetTalentTabInfo(i)
        if (points or 0) > most then spec, most = i, points end
    end
    local class = self.myclass
    self.Role = (class == "MAGE" or class == "PRIEST" or class == "WARLOCK"
        or class == "PALADIN" and spec == 1
        or class == "SHAMAN" and (spec == 1 or spec == 3)
        or class == "DRUID" and (spec == 1 or spec == 3)) and "Caster" or "Melee"
end

function E:ColorGradient(value)
    value = math.max(0, math.min(1, value))
    return math.min(1, 2 - value * 2), math.min(1, value * 2), 0
end

function E:FormatMoney(amount)
    return (amount < 0 and "-" or "") .. GetMoneyString(math.abs(amount))
end

function E:UnlocalizedClassName(name)
    for token, localized in pairs(LOCALIZED_CLASS_NAMES_MALE) do
        if localized == name then return token end
    end
    for token, localized in pairs(LOCALIZED_CLASS_NAMES_FEMALE) do
        if localized == name then return token end
    end
end

function DT:RegisterDatatext(name, events, event, update, click, enter, leave, label)
    self.registered[name] = {name = name, events = events, event = event,
        update = update, click = click, enter = enter, leave = leave, label = label or name}
end

function DT:GetValues()
    local values = {NONE = DT.L["None"], FPS = "FPS", MS = "MS", Memory = DT.L["Memory"]}
    for name, data in pairs(self.registered) do
        values[name] = SarychUI.L and SarychUI.L["ChatData_" .. name] or data.label
    end
    return values
end

-- Wrath's embedded |T textures do not fade reliably with a FontString.
-- Render panel icons as normal child regions, sharing the slot's opacity.

function DT:LayoutInline(slot)
    local runs = slot.inlineRuns
    if not runs then return end
    local available = math.max(0, slot:GetWidth() - 4)
    local width = math.min(slot.inlineWidth, available)
    local x = 2
    if slot.justify == "RIGHT" then x = x + available - width
    elseif slot.justify == "CENTER" then x = x + (available - width) / 2 end
    local remaining = width
    for _, run in ipairs(runs) do
        local shownWidth = math.min(run.inlineWidth, remaining)
        run:ClearAllPoints()
        run:SetPoint("LEFT", slot, "LEFT", x + run.offsetX, run.offsetY)
        if shownWidth > 0 and (not run.isIcon or shownWidth == run.inlineWidth) then
            run:SetWidth(shownWidth)
            run:Show()
        else
            run:Hide()
        end
        x = x + shownWidth
        remaining = remaining - shownWidth
    end
end

-- Preserve the original template, size and outline for every panel/tooltip run.
DT.fontDefaults = setmetatable({}, {__mode="k"})
function DT:ApplyRegionFont(region, sizeOverride, flagsOverride, pathOverride)
    local original = self.fontDefaults[region]
    if not original then
        original = {region:GetFont()}
        original.object = region.GetFontObject and region:GetFontObject()
        if type(original.object)=="string" then original.object=_G[original.object] end
        self.fontDefaults[region] = original
    end
    local previous = SarychUI.Frameworks.GetFontOverride(region)
    SarychUI.Frameworks.SetFontOverride(region, self.font)
    if previous and not self.font and original.object and region.SetFontObject then
        region:SetFontObject(original.object)
    end
    local defaultPath = original.object and original.object:GetFont() or original[1]
    local path, size, flags = region:GetFont()
    local wanted, height = self.font or pathOverride or defaultPath, sizeOverride or original[2]
    local outline = flagsOverride or original[3]
    if wanted and height and (path~=wanted or size~=height or flags~=outline) then
        region:SetFont(wanted, height, outline)
    end
    return original
end

function DT:ApplyFontSettings(db)
    db = db or SarychUI.db.profile.modules.chat
    local enabled = db.dataBarFontEnabled==true or db.dataBarFontEnabled==1
    self.font = enabled and SarychUI.Media and SarychUI.Media.GetFont(db.dataBarFont or "Expressway") or nil
    for region in pairs(self.fontDefaults) do self:ApplyRegionFont(region) end
    for _, slot in ipairs(self.slots) do
        self:ApplyRegionFont(slot.text)
        self:RenderSlotText(slot, slot.text:GetText() or "")
    end
    self:ApplyTooltipStyle()
end

function DT:RenderSlotText(slot, text)
    for _, region in ipairs(slot.inlineTextPool or {}) do region:Hide() end
    for _, region in ipairs(slot.inlineIconPool or {}) do region:Hide() end
    slot.inlineRuns = nil
    slot.text:SetText(text)
    if type(text) ~= "string" or not text:find("|T[^|]+|t") then
        slot.text:Show()
        return
    end

    slot.text:Hide()
    slot.inlineTextPool = slot.inlineTextPool or {}
    slot.inlineIconPool = slot.inlineIconPool or {}
    slot.inlineRuns, slot.inlineWidth = {}, 0
    local textCount, iconCount = 0, 0
    local font, size, flags = slot.text:GetFont()
    local color = ""
    local function Append(region, width, offsetX, offsetY)
        region.inlineWidth, region.offsetX, region.offsetY = width, offsetX or 0, offsetY or 0
        slot.inlineRuns[#slot.inlineRuns + 1] = region
        slot.inlineWidth = slot.inlineWidth + width
    end
    local function AppendText(value)
        if value == "" then return end
        textCount = textCount + 1
        local region = slot.inlineTextPool[textCount]
        if not region then
            region = slot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            region:SetJustifyH("LEFT")
            region:SetWordWrap(false)
            slot.inlineTextPool[textCount] = region
        end
        self:ApplyRegionFont(region, size, flags, font)
        region:SetTextColor(1, 1, 1, 1)
        region:SetWidth(0)
        region:SetText(color .. value)
        Append(region, region:GetStringWidth())
        -- Carry a color span across an icon; |r ends that span.
        for code in value:gmatch("|[cr][^|]*") do
            if code:sub(1, 2) == "|r" then color = ""
            else color = code:match("^|c%x%x%x%x%x%x%x%x") or color end
        end
    end
    local position = 1
    while true do
        local first, last, markup = text:find("|T([^|]+)|t", position)
        if not first then AppendText(text:sub(position)); break end
        AppendText(text:sub(position, first - 1))
        local fields = {}
        for field in (markup .. ":"):gmatch("(.-):") do fields[#fields + 1] = field end
        local height = tonumber(fields[2]) or 0
        if height <= 0 then height = size end
        local width = tonumber(fields[3]) or 0
        if width <= 0 then width = height end
        iconCount = iconCount + 1
        local icon = slot.inlineIconPool[iconCount]
        if not icon then
            icon = slot:CreateTexture(nil, "OVERLAY")
            icon.isIcon = true
            slot.inlineIconPool[iconCount] = icon
        end
        icon:SetTexture(fields[1])
        icon:SetHeight(height)
        local sourceWidth, sourceHeight = tonumber(fields[6]), tonumber(fields[7])
        local left, right, top, bottom = tonumber(fields[8]), tonumber(fields[9]), tonumber(fields[10]), tonumber(fields[11])
        if sourceWidth and sourceWidth > 0 and sourceHeight and sourceHeight > 0 and left and right and top and bottom then
            icon:SetTexCoord(left / sourceWidth, right / sourceWidth, top / sourceHeight, bottom / sourceHeight)
        else
            icon:SetTexCoord(0, 1, 0, 1)
        end
        Append(icon, width, tonumber(fields[4]), tonumber(fields[5]))
        position = last + 1
    end
    self:LayoutInline(slot)
end

function DT:SetSlotText(slot, text)
    if slot.textEnabled == false and type(text) == "string" then
        -- Imported values use "label: |cAARRGGBBvalue". Strip only that label;
        -- clock separators, coordinates, coin textures and status text stay intact.
        text = text:match("^.-:%s+(|c%x%x%x%x%x%x%x%x.*)$") or text
    end
    self:RenderSlotText(slot, text)
end

function DT:IsHovered(provider)
    return self.hoveredSlot and self.hoveredSlot.provider == provider
        and self.hoveredSlot.tooltipEnabled and self.hoveredSlot:IsShown()
end

function DT:ApplyTooltipLineFont(line, tooltip, compact)
    tooltip = tooltip or self.tooltip
    if compact == nil then compact = SarychUI.db.profile.modules.chat.dataBarTooltipStyle == "sarychui" end
    for _, side in ipairs({"Left", "Right"}) do
        local text = _G[tooltip:GetName() .. "Text" .. side .. line]
        if text then
            local original = self.fontDefaults[text]
            local height = compact and (line == 1 and 13 or 12) or (original and original[2])
            self:ApplyRegionFont(text, height)
        end
    end
end

-- Standalone launchers can share the panel's compact skin without taking
-- ownership of the chat tooltip or changing the user's chat preference.
function DT:ApplyTooltipStyle(tooltip, compact)
    tooltip = tooltip or self.tooltip
    if not tooltip then return end
    if compact == nil then compact = SarychUI.db.profile.modules.chat.dataBarTooltipStyle == "sarychui" end
    local theme = SarychUI.OptionsTheme
    if compact and theme and theme.ApplyFlat then
        theme:ApplyFlat(tooltip, theme.colors.tooltipBg, theme.colors.border)
    elseif tooltip == self.tooltip then
        local classic = self.tooltipClassic
        tooltip:SetBackdrop(classic.backdrop)
        tooltip:SetBackdropColor(unpack(classic.background))
        tooltip:SetBackdropBorderColor(unpack(classic.border))
    end
    for line = 1, tooltip:NumLines() do self:ApplyTooltipLineFont(line, tooltip, compact) end
    -- Show recalculates the native tooltip bounds after changing visible fonts.
    if tooltip:IsShown() then tooltip:Show() end
end

function DT:SetupTooltip(provider)
    if not self:IsHovered(provider) then return false end
    if not self.tooltip then
        self.tooltip = CreateFrame("GameTooltip", "SarychUIChatDataTooltip", UIParent, "GameTooltipTemplate")
        self.tooltip:SetFrameStrata("TOOLTIP")
        self.tooltipClassic = {
            backdrop = self.tooltip:GetBackdrop(),
            background = {self.tooltip:GetBackdropColor()},
            border = {self.tooltip:GetBackdropBorderColor()},
        }
        -- Providers add rows after SetupTooltip; style each row before Show
        -- calculates its bounds. This also covers dynamically allocated rows.
        local function StyleAddedLine(tooltip)
            DT:ApplyTooltipLineFont(tooltip:NumLines())
        end
        hooksecurefunc(self.tooltip, "AddLine", StyleAddedLine)
        hooksecurefunc(self.tooltip, "AddDoubleLine", StyleAddedLine)
    end
    self.tooltip:Hide()
    -- Match the text and inline icon alignment. Relative points follow a
    -- live chat resize even when the tooltip is wider than its slot.
    local slot = self.hoveredSlot
    self.tooltip:SetOwner(slot, "ANCHOR_NONE")
    self.tooltip:ClearAllPoints()
    self.tooltip:SetClampedToScreen(true)
    if slot.justify == "RIGHT" then
        self.tooltip:SetPoint("BOTTOMRIGHT", slot, "TOPRIGHT", -2, 4)
    elseif slot.justify == "CENTER" then
        self.tooltip:SetPoint("BOTTOM", slot, "TOP", 0, 4)
    else
        self.tooltip:SetPoint("BOTTOMLEFT", slot, "TOPLEFT", 2, 4)
    end
    self.tooltip:ClearLines()
    self:ApplyTooltipStyle()
    return true
end

function DT:Leave(slot)
    if slot and self.hoveredSlot ~= slot then return end
    local hovered = self.hoveredSlot
    self.hoveredSlot = nil
    if hovered and hovered.provider and hovered.provider.data.leave then
        hovered.provider.data.leave(hovered.provider)
    end
    if self.tooltip then self.tooltip:Hide() end
end

function DT:Enter(slot)
    self:Leave()
    if not slot.tooltipEnabled or slot.kind == "NONE" then return end
    self.hoveredSlot = slot
    local provider = slot.provider
    if provider and provider.data.enter then
        provider.data.enter(provider)
    elseif self:SetupTooltip(provider) then
        self.tooltip:AddLine(self:GetValues()[slot.kind] or slot.kind)
        self.tooltip:AddLine(provider and provider.value or slot.text:GetText() or "", 1, 1, 1)
        self.tooltip:Show()
    end
end

function DT:Stop()
    self:Leave()
    for _, provider in pairs(self.providers) do
        provider:UnregisterAllEvents()
        provider:SetScript("OnUpdate", nil)
        provider:Hide()
        provider.slots = {}
        provider.active = false
    end
end

-- Switching Alt only rebinds the visible regions. Both configured providers
-- keep their state (for example combat time and session gold) until deselected.
function DT:SetAltState(pressed)
    local changed = false
    for _, slot in ipairs(self.slots) do
        local name = pressed and slot.altEnabled and slot.altKind or slot.baseKind
        if slot.kind ~= name then changed = true; break end
    end
    if not changed then return false end
    self:Leave()
    for _, provider in pairs(self.providers) do wipe(provider.slots) end
    for _, slot in ipairs(self.slots) do
        slot.kind = pressed and slot.altEnabled and slot.altKind or slot.baseKind
        slot.provider = self.providers[slot.kind]
        slot.text:SetTextColor(1, 1, 1, 1)
        slot:EnableMouse(slot.kind ~= "NONE")
        if slot.provider then
            table.insert(slot.provider.slots, slot)
            self:SetSlotText(slot, slot.provider.value or "")
        else
            self:SetSlotText(slot, "")
        end
    end
    return true
end

function DT:Apply(frame, db)
    local previous = {}
    for name, provider in pairs(self.providers) do
        if provider.active then previous[name] = {update = provider:GetScript("OnUpdate")} end
    end
    self:Stop()
    self.slots = frame.slots
    self:ApplyFontSettings(db)
    self.altConfigured = false
    E:RefreshPlayer()
    local global = SarychUI.db.global
    global.chatDataTexts = global.chatDataTexts or {}
    self.goldDB = global.chatDataTexts
    if not self.colorsReady then
        for callback in pairs(E.valueColorUpdateFuncs) do callback("|cffffffff") end
        self.colorsReady = true
    end
    local defaults = {left = "Memory", middle = "MS", right = "FPS"}
    local wanted = {}
    for _, slot in ipairs(self.slots) do
        local key = "dataBar" .. slot.position:gsub("^%l", string.upper)
        local slotEnabled = db[key .. "Enabled"] ~= false and db[key .. "Enabled"] ~= 0
        local name = slotEnabled and (db[key] or defaults[slot.position]) or "NONE"
        if name ~= "NONE" and not self.registered[name] then name = defaults[slot.position] end
        slot.baseKind = name
        slot.altEnabled = slotEnabled and (db[key .. "AltEnabled"] == true or db[key .. "AltEnabled"] == 1)
        local altName = db[key .. "Alt"]
        if altName ~= "NONE" and not self.registered[altName] then altName = name end
        slot.altKind = altName
        if slot.altEnabled then self.altConfigured = true; wanted[altName] = true end
        wanted[name] = true
        slot.tooltipEnabled = db[key .. "Tooltip"] ~= false
            and db[key .. "Tooltip"] ~= 0
        slot.textEnabled = db[key .. "Text"] ~= false
            and db[key .. "Text"] ~= 0
        slot.kind, slot.provider = nil, nil
        slot:SetScript("OnEnter", function(s) DT:Enter(s) end)
        slot:SetScript("OnLeave", function(s) DT:Leave(s) end)
        slot:SetScript("OnHide", function(s) DT:Leave(s) end)
        slot:SetScript("OnClick", function(s, button)
            local p = s.provider
            if p and p.data.click and not InCombatLockdown() then p.data.click(p, button) end
        end)
    end
    for name in pairs(wanted) do
        local data = self.registered[name]
        if data and not self.providers[name] then
            local provider = CreateFrame("Frame", nil, frame)
            provider.data, provider.slots = data, {}
            -- A text sink broadcasts each computed value to all visible regions.
            provider.text = {SetText = function(_, text)
                provider.value = text
                for _, target in ipairs(provider.slots) do DT:SetSlotText(target, text) end
            end}
            provider.text.SetFormattedText = function(text, fmt, ...)
                text:SetText(string.format(fmt, ...))
            end
            provider:SetScript("OnEnter", function(p, ...)
                if DT:IsHovered(p) and p.data.enter then p.data.enter(p, ...) end
            end)
            self.providers[name] = provider
        end
    end
    local alt = SarychUI.AltMode
    self:SetAltState(alt and alt:IsAltPressed())
    for name, provider in pairs(self.providers) do
        if wanted[name] then
            local data = provider.data
            for _, event in ipairs(data.events or {}) do provider:RegisterEvent(event) end
            provider:RegisterEvent("PLAYER_LEVEL_UP")
            provider:RegisterEvent("PLAYER_TALENT_UPDATE")
            provider:SetScript("OnEvent", function(p, event, ...)
                if event == "PLAYER_LEVEL_UP" or event == "PLAYER_TALENT_UPDATE"
                    or event == "ACTIVE_TALENT_GROUP_CHANGED" then E:RefreshPlayer() end
                if data.event then
                    if event == "PLAYER_LEVEL_UP" or event == "PLAYER_TALENT_UPDATE" then
                        data.event(p, "ELVUI_FORCE_RUN")
                    else data.event(p, event, ...) end
                end
            end)
            provider:Show()
            provider.active = true
            if previous[data.name] then
                provider:SetScript("OnUpdate", previous[data.name].update)
                provider.text:SetText(provider.value)
            else
                provider:SetScript("OnUpdate", data.update)
                if data.event then data.event(provider, "ELVUI_FORCE_RUN") end
                if data.update then data.update(provider, 20000) end
            end
        end
    end
end
