local mod = LibStub("AceAddon-3.0"):GetAddon("InternalCooldowns"):NewModule("ProcOverlay", "AceEvent-3.0");
local lib = LibStub("LibInternalCooldowns-1.1");

-- Function to check if addon is enabled
local function IsEnabled()
	if InternalCooldownsEnabled == false then return false end
	if SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons and SarychUI.db.profile.addons.InternalCooldowns then
		return SarychUI.db.profile.addons.InternalCooldowns.enabled ~= false;
	end
	return InternalCooldownsEnabled ~= false;
end

local freeProcFrames = {};
local procOverlays = {}; -- Храним информацию о проках
local updateFrame = nil;
local updateInterval = 0.1; -- Обновляем каждые 100мс
local lastUpdate = 0;
local auraCheckPending = false;
local activeAuraSpells = {};

function mod:OnEnable()
    if not IsEnabled() then
        return
    end
    
    -- Создаем фрейм для обновления прока
    if not updateFrame then
        updateFrame = CreateFrame("Frame");
    end
    lastUpdate = 0;
    updateFrame:Hide();
    updateFrame:SetScript("OnUpdate", function(self, elapsed)
        lastUpdate = lastUpdate + elapsed;
        if lastUpdate >= updateInterval then
            mod:UpdateProcOverlays();
            lastUpdate = 0;
        end
    end);
    
    -- Регистрируем callback для отслеживания прока
    lib.RegisterCallback(self, "InternalCooldowns_Proc");

	-- Восстанавливаем активные проки после /reload
	self:RestoreProcs();

	-- Сохраняем на выход
	self:RegisterEvent("PLAYER_LOGOUT");
	self:RegisterEvent("UNIT_AURA");
end;

function mod:OnDisable()
    if updateFrame then
        updateFrame:SetScript("OnUpdate", nil);
    end
    
    lib.UnregisterCallback(self, "InternalCooldowns_Proc");
	self:UnregisterEvent("PLAYER_LOGOUT");
	self:UnregisterEvent("UNIT_AURA");
    auraCheckPending = false;
    
    -- Очищаем все проки
    for itemID, overlay in pairs(procOverlays) do
        self:RemoveProcOverlay(itemID);
    end
end;

function mod:InternalCooldowns_Proc(callback, itemID, spellID, start, duration, procSource)
    -- Timer synchronization is not an active proc. EQUIP_GCD/EXPLICIT/SLOT
    -- notifications have no spell; they must only refresh the normal cooldown.
    if not spellID or procSource == "TRINKET_GCD" or procSource == "EQUIP_GCD" or procSource == "RESTORED" then
        return;
    end
    
    -- Получаем правильную длительность прока из баффа
    local procDuration = self:GetProcDurationFromBuff(spellID);
    if procDuration and procDuration > 0 then
		self:CreateProcOverlay(itemID, spellID, start, procDuration);
    else
		self:CreateProcOverlay(itemID, spellID, start, duration);
    end
end;

function mod:CreateProcOverlay(itemID, spellID, start, duration)
    if not spellID then return end
    -- Удаляем старый оверлей если есть
    self:RemoveProcOverlay(itemID);
    
    -- Получаем информацию о предмете
    local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture = GetItemInfo(itemID);
    if not itemTexture then
        return;
    end
    
    -- Получаем информацию о заклинании
    local spellName, spellTexture;
    if spellID then
        spellName, _, spellTexture = GetSpellInfo(spellID);
    end
    
    -- Runtime frames cannot be destroyed by Lua GC. Reuse the complete widget
    -- bundle across procs instead of creating three new frames on every trigger.
    local record = table.remove(freeProcFrames);
    if not record then
        local overlay = CreateFrame("Frame", nil, UIParent);
        overlay:SetSize(36, 36);
        overlay:SetFrameStrata("TOOLTIP");
        overlay:SetFrameLevel(1000);
        local itemArt = overlay:CreateTexture(nil, "BACKGROUND"); itemArt:SetAllPoints();
        local procArt = overlay:CreateTexture(nil, "ARTWORK"); procArt:SetAllPoints();
        local cooldown = CreateFrame("Cooldown", nil, overlay, "CooldownFrameTemplate");
        cooldown:SetAllPoints(); cooldown:SetReverse(false);
        cooldown:SetFrameLevel(overlay:GetFrameLevel() + 1); cooldown:SetDrawEdge(true);
        local border = overlay:CreateTexture(nil, "OVERLAY");
        border:SetSize(60, 60); border:SetPoint("CENTER", overlay, "CENTER", 0, 0);
        border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border");
        border:SetBlendMode("ADD"); border:SetDrawLayer("OVERLAY", 1); border:SetVertexColor(1, .8, 0);
        local pulse = CreateFrame("Frame", nil, overlay);
        pulse:SetAllPoints(overlay); pulse:SetFrameLevel(overlay:GetFrameLevel() + 3);
        record = {frame=overlay, cooldown=cooldown, border=border, itemArt=itemArt, procArt=procArt, pulse=pulse};
        pulse:SetScript("OnUpdate", function(_, elapsed)
            local alpha = record.pulseAlpha + record.pulseDirection * 1.3 * elapsed;
            if alpha >= 1 then alpha, record.pulseDirection = 1, -1;
            elseif alpha <= .3 then alpha, record.pulseDirection = .3, 1; end
            record.pulseAlpha = alpha;
            border:SetAlpha(alpha);
        end);
    end
    local overlay, cooldownFrame = record.frame, record.cooldown;
    overlay:SetParent(UIParent);
    record.itemArt:SetTexture(itemTexture);
    record.procArt:SetTexture(spellTexture or "Interface\\Icons\\Spell_Shadow_ShadowBolt");
    record.pulseAlpha, record.pulseDirection = .5, 1;
    record.border:SetAlpha(.8);
    local currentTime = GetTime();
    record.startTime, record.duration, record.itemID, record.spellID = currentTime, duration, itemID, spellID;
    procOverlays[itemID] = record;
    -- Combat-log delivery can precede UnitAura. Validate on the next update,
    -- including overlays restored from SavedVariables.
    auraCheckPending = true;
    if updateFrame then updateFrame:Show(); end

    -- Устанавливаем кулдаун в стиле edge как у бафов
    CooldownFrame_SetTimer(cooldownFrame, currentTime, duration, 1);
    if SarychUI_NotifyCooldown then
        SarychUI_NotifyCooldown(cooldownFrame, currentTime, duration, 1, "internalCooldowns");
    end
    
    -- Позиционируем оверлей
    self:PositionProcOverlay(itemID);
    
	-- Сохраняем активный прок в SavedVariables с абсолютным временем окончания
	self:SaveActiveProc(itemID, spellID, currentTime, duration);
end;

function mod:PositionProcOverlay(itemID)
    local overlay = procOverlays[itemID];
    if not overlay or not overlay.frame then return; end
    
    -- Ищем кнопку действия с этим предметом
    local actionButton = self:FindActionButtonWithItem(itemID);
    if actionButton then
        local size = actionButton.GetWidth and actionButton:GetWidth() or 36;
        if not size or size <= 0 then size = 36; end
        if overlay.anchor ~= actionButton or overlay.size ~= size then
            overlay.frame:ClearAllPoints();
            overlay.frame:SetPoint("CENTER", actionButton, "CENTER", 0, 0);
            overlay.frame:SetSize(size, size);
            overlay.anchor, overlay.size = actionButton, size;
        end
        overlay.frame:Show();
        return
    end

    -- Если кнопка не найдена, пробуем привязаться к слоту экипировки на портрете
    local slot = self:FindEquippedItemSlot(itemID);
    if slot then
        local slotFrame = _G["Character" .. slot];
        if slotFrame and slotFrame:IsVisible() then
            if overlay.anchor ~= slotFrame or overlay.size ~= 36 then
                overlay.frame:ClearAllPoints();
                overlay.frame:SetPoint("CENTER", slotFrame, "CENTER", 0, 0);
                overlay.frame:SetSize(36, 36);
                overlay.anchor, overlay.size = slotFrame, 36;
            end
            overlay.frame:Show();
            return
        end
    end
    
    -- Ни кнопки, ни видимого слота — не показываем оверлей, чтобы не рисовать по центру
    overlay.anchor, overlay.size = nil, nil;
    overlay.frame:Hide();
end;

function mod:UpdateProcOverlays()
    if auraCheckPending then self:UNIT_AURA(nil, "player"); end
    local currentTime = GetTime();
    
    for itemID, overlay in pairs(procOverlays) do
        if overlay and overlay.frame and overlay.startTime and overlay.duration then
            local remainingTime = overlay.startTime + overlay.duration - currentTime;
            
            if remainingTime > 0 then
                -- Кнопка или окно экипировки могут скрыться или смениться.
                self:PositionProcOverlay(itemID);
            else
                -- Отсчёт закончился; не запускаем истёкший круг повторно.
                self:RemoveProcOverlay(itemID);
            end
        end
    end
end;

function mod:UNIT_AURA(event, unit)
    if unit ~= "player" then return end
    auraCheckPending = false;
    if not next(procOverlays) then return end

    -- One aura scan for all overlays, only when buffs change or a proc starts.
    for spellID in pairs(activeAuraSpells) do activeAuraSpells[spellID] = nil; end
    local now = GetTime();
    for i = 1, 40 do
        local name, _, _, _, _, _, expirationTime, _, _, _, spellID = UnitAura("player", i, "HELPFUL");
        if not name then break end
        spellID = tonumber(spellID);
        expirationTime = tonumber(expirationTime);
        if spellID and (not expirationTime or expirationTime == 0 or expirationTime > now) then
            activeAuraSpells[spellID] = true;
        end
    end
    for itemID, overlay in pairs(procOverlays) do
        if not activeAuraSpells[overlay.spellID] then
            self:RemoveProcOverlay(itemID);
        end
    end
end;

function mod:FindActionButtonWithItem(itemID)
    local found;
    local addon = LibStub("AceAddon-3.0"):GetAddon("InternalCooldowns", true);
    if not addon or not addon.ForEachVisibleActionButton then
        return nil;
    end
    addon:ForEachVisibleActionButton(function(button)
        if found then return end
        local slot = button.action;
        local framework = SarychUI and SarychUI.ActionBars;
        local id;
        if framework and framework.storedButtons and framework.storedButtons[button] then
            id = framework:GetButtonItemID(button);
        else id = lib:GetActionItemID(slot); end
        if id == itemID then
            found = button;
        end
    end);
    return found;
end;

function mod:FindEquippedItemSlot(itemID)
    -- Список слотов экипировки
    local slots = {
        [0] = "AmmoSlot",
        [1] = "HeadSlot",
        [2] = "NeckSlot",
        [3] = "ShoulderSlot",
        [4] = "ShirtSlot",
        [5] = "ChestSlot",
        [6] = "WaistSlot",
        [7] = "LegsSlot",
        [8] = "FeetSlot",
        [9] = "WristSlot",
        [10] = "HandsSlot",
        [11] = "Finger0Slot",
        [12] = "Finger1Slot",
        [13] = "Trinket0Slot",
        [14] = "Trinket1Slot",
        [15] = "BackSlot",
        [16] = "MainHandSlot",
        [17] = "SecondaryHandSlot",
        [18] = "RangedSlot",
        [19] = "TabardSlot"
    };
    
    -- Ищем слот с этим предметом
    for i = 1, 19 do
        local link = GetInventoryItemLink("player", i);
        if link then
            local id = tonumber(link:match("item:(%d+)") or 0);
            if id == itemID then
                return slots[i];
            end
        end
    end
    
    return nil;
end;

function mod:GetProcDurationFromBuff(spellID)
    if not spellID then return nil; end
    
    -- Ищем активный бафф на игроке по ID (как делает WeakAuras)
    for i = 1, 40 do
        local name, rank, icon, stacks, debuffClass, duration, expirationTime, unitCaster, isStealable, _, spellId = UnitAura("player", i, "HELPFUL");
        if not name then break; end
        
        -- Проверяем по spellId (приводим к числу)
        if tonumber(spellId) == spellID then
            -- Если есть время истечения, рассчитываем оставшееся время
            if expirationTime and tonumber(expirationTime) and tonumber(expirationTime) > 0 then
                local currentTime = GetTime();
                local remainingTime = tonumber(expirationTime) - currentTime;
                return remainingTime;
            elseif duration and tonumber(duration) and tonumber(duration) > 0 then
                return tonumber(duration);
            end
        end
    end
    
    -- No aura duration is available. The caller already falls back to the
    -- cooldown supplied by LibInternalCooldowns; a spell cooldown is not an aura duration.
    return nil;
end;

function mod:CheckPlayerBuffs()
    for i = 1, 40 do
        local name, rank, icon, stacks, debuffClass, duration, expirationTime, unitCaster, isStealable, _, spellId = UnitAura("player", i, "HELPFUL");
        if not name then break; end
        
        local currentTime = GetTime();
        local remainingTime = expirationTime - currentTime;
        
        print("ProcOverlay: Бафф", i, ":", name, "длительность:", duration, "оставшееся время:", remainingTime, "spellId:", spellId);
    end
end;

function mod:RemoveProcOverlay(itemID)
    local overlay = procOverlays[itemID];
    if overlay and overlay.frame then
        if overlay.cooldown and SarychUI_NotifyCooldown then
            SarychUI_NotifyCooldown(overlay.cooldown, 0, 0, 0, "internalCooldowns");
        elseif overlay.cooldown and SarychUI_ReleaseCooldown then
            SarychUI_ReleaseCooldown(overlay.cooldown);
        end
        overlay.frame:Hide();
        overlay.frame:ClearAllPoints();
        overlay.anchor, overlay.size = nil, nil;
        freeProcFrames[#freeProcFrames + 1] = overlay;
        procOverlays[itemID] = nil;
        if updateFrame and not next(procOverlays) then updateFrame:Hide(); end
    end

	-- Удаляем сохранённый прок
	if InternalCooldownsDB and InternalCooldownsDB.activeProcs then
		InternalCooldownsDB.activeProcs[itemID] = nil;
	end
end;

-- ====== Persistence for procs across reloads ======
function mod:EnsureDB()
	if not InternalCooldownsDB then
		InternalCooldownsDB = { activeCooldowns = {}, persistCooldowns = true };
	end
	if not InternalCooldownsDB.activeProcs then
		InternalCooldownsDB.activeProcs = {};
	end
end

function mod:SaveActiveProc(itemID, spellID, start, duration)
	if not spellID then return end
	self:EnsureDB();
	local now = GetTime();
	local nowEpoch = time() -- Persist Unix time, never client uptime from a global shim.;
	local remaining = (start + duration) - now;
	if remaining <= 0 then return end
	InternalCooldownsDB.activeProcs[itemID] = {
		spellID = spellID,
		expireAt = nowEpoch + remaining,
		duration = duration
	};
end

function mod:RestoreProcs()
	self:EnsureDB();
	local saved = InternalCooldownsDB.activeProcs;
	if not saved then return end
	local nowEpoch = time() -- Persist Unix time, never client uptime from a global shim.;
	local now = GetTime();
	for itemID, data in pairs(saved) do
		local expireAt = data and data.expireAt;
		local duration = data and data.duration;
		local spellID = data and data.spellID;
		if spellID and expireAt and duration then
			local remaining = expireAt - nowEpoch;
			if remaining and remaining > 0 and remaining <= (duration + 3600) then
				-- Восстанавливаем оверлей на оставшееся время
				self:CreateProcOverlay(itemID, spellID, now, remaining);
			else
				-- Удаляем мусор
				saved[itemID] = nil;
			end
		else
			-- Older versions persisted equipment-swap timers as active procs.
			saved[itemID] = nil;
		end
	end
end

function mod:PLAYER_LOGOUT()
	-- Очистка просроченных перед выходом
	self:PruneExpiredProcs();
end

function mod:PruneExpiredProcs()
	if not InternalCooldownsDB or not InternalCooldownsDB.activeProcs then return end
	local nowEpoch = time() -- Persist Unix time, never client uptime from a global shim.;
	for itemID, data in pairs(InternalCooldownsDB.activeProcs) do
		if not data.expireAt or data.expireAt <= nowEpoch then
			InternalCooldownsDB.activeProcs[itemID] = nil;
		end
	end
end
