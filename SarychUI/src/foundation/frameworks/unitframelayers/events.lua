-- Вспомогательная функция для правильного поиска фреймов по unit
local function GetUnitFrameByUnit(unit)
    if unit == "player" then
        return _G["PlayerFrame"]
    elseif unit == "target" then
        return _G["TargetFrame"]
    elseif unit == "focus" then
        return _G["FocusFrame"]
    elseif unit == "pet" then
        return _G["PetFrame"]
    end
    local arenaIndex = unit:match("^arena(%d+)$")
    if arenaIndex then
        return _G["ArenaEnemyFrame" .. arenaIndex]
    end
    local n = unit:match("^party(%d+)$")
    if n then
        return _G["PartyMemberFrame"..n]
    end
    return _G[unit.."Frame"] -- запасной вариант, вдруг где-то совпадёт
end

local UFL = SarychUI.UnitFrameLayers
local IsEnabled = function() return UFL:IsEnabled() end
local RefreshUnitFrameLayers = function(...) return UFL.RefreshFrame(...) end
local UnitFrameLayers_HealthBar_OnUpdate = function(...) return UFL.UpdateHealthBar(...) end
local UnitFrameLayers_ManaBar_OnUpdate = function(...) return UFL.UpdateManaBar(...) end
local UnitFrameLayers_UpdatePredictionLevel = function(...) return UFL.UpdatePredictionLevel(...) end
local UnitFrameHealPredictionBars_Update = function(...) return UFL.UpdatePredictionBars(...) end
local UnitFrameLayers_UpdatePlayerPowerFXLevel = function(...) return UFL.UpdatePowerFXLevel(...) end
local ArenaTestIndex = UFL.ArenaTestIndex
local LibAbsorb = UFL.absorbMonitor
local HealComm = UFL.healComm

-- Remember a measured proc only for its recipient and caster. No aura
-- polling, spell-power guesses or synthetic entries in AbsorbsMonitor.
local sacred = setmetatable({}, {__mode="k"})
local function CheckSacred(f, sample)
    sample.pending = nil
    if UnitGUID(f.unit) ~= sample.target then sacred[f] = nil; return end
    for i=1,40 do
        local name,_,_,_,_,_,expires,caster,_,_,id = UnitBuff(f.unit, i)
        if not name then break end
        if id == 53601 and caster and UnitGUID(caster) == sample.source then
            sample.pending, sample.expires = sample.amount, expires
            return
        end
    end
    sacred[f] = nil
end

function UFL:GetPendingShield(f)
    local sample = sacred[f]
    if not sample or not sample.pending then return 0 end
    if not f.unit or UnitGUID(f.unit) ~= sample.target or (sample.expires and sample.expires > 0 and sample.expires <= GetTime()) then
        sacred[f] = nil
        return 0
    end
    return sample.pending
end

local function LibEventCallback(self, event, ... )
	if not IsEnabled() then
		return;
	end
	-- RequestUpdate already ignores hidden consumers. Reject them before GUID
	-- reads and multi-target HealComm payload scans as well.
	if self.IsVisible and not self:IsVisible() then return end
	if ( not self.unit ) then
		return;
	end

	local guid = UnitGUID(self.unit);
	if ( not guid ) then
		return;
	end

	local arg1, arg2, arg3, arg4, arg5, amount = ...;
    if self.myHealPredictionBar and not self._suiLayerUpdater then
        if event == "EffectApplied" and arg3 == guid and arg5 == 58597 and arg1 and amount and amount > 0 then
            sacred[self] = {target=guid,source=arg1,amount=amount}
        elseif event == "EffectRemoved" and arg1 == guid and arg2 == 58597 and sacred[self] then
            CheckSacred(self, sacred[self])
        end
    end

	-- AbsorbsMonitor-1.0: same events and GUID slots as CompactRaidFrame_HealEx.
	if ( event == "EffectApplied" or event == "EffectUpdated" or event == "EffectRemoved" or
	   event == "UnitUpdated" or event == "UnitCleared" or event == "AreaCreated" or
	   event == "AreaUpdated" or event == "AreaCleared" ) then
		if ( arg1 == guid or arg3 == guid ) then
			UFL:RequestUpdate(self);
		end
		return;
	end

	if ( event == "COMPACT_UNIT_FRAME_UNIT_AURA" and arg1 == guid ) then
		UFL:RequestUpdate(self);
		return;
	end

	if ( arg5 == guid ) then
		if ( event == "HealComm_HealUpdated" or event == "HealComm_HealStarted" or
		   event == "HealComm_HealDelayed" or event == "HealComm_HealStopped" or
		   event == "HealComm_ModifierChanged" or event == "HealComm_GUIDDisappeared" ) then
			UFL:RequestUpdate(self);
		end
		return;
	end

	if ( ... ) then
		for i = 1, select("#", ...) do
			if ( select(i, ...) == guid ) then
				if ( event == "HealComm_HealUpdated" or event == "HealComm_HealStarted" or
				   event == "HealComm_HealDelayed" or event == "HealComm_HealStopped" or
				   event == "HealComm_ModifierChanged" or event == "HealComm_GUIDDisappeared" ) then
					UFL:RequestUpdate(self);
				end
				break;
			end
		end
	end
end

function UFL.RegisterLibraryCallbacks(self)
	if self._suiLayerCallbacks then return end
	local owner = self._suiLayerCallbackOwner or {}
	self._suiLayerCallbackOwner, self._suiLayerCallbacks = owner, true
	if ( LibAbsorb ) then
		LibAbsorb.RegisterCallback(owner, "EffectApplied", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "EffectUpdated", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "EffectRemoved", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "UnitUpdated", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "UnitCleared", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "AreaCreated", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "AreaUpdated", LibEventCallback, self);
		LibAbsorb.RegisterCallback(owner, "AreaCleared", LibEventCallback, self);
	end

	HealComm.RegisterCallback(owner, "HealComm_HealStarted", LibEventCallback, self);
	HealComm.RegisterCallback(owner, "HealComm_HealUpdated", LibEventCallback, self);
	HealComm.RegisterCallback(owner, "HealComm_HealDelayed", LibEventCallback, self);
	HealComm.RegisterCallback(owner, "HealComm_HealStopped", LibEventCallback, self);
	HealComm.RegisterCallback(owner, "HealComm_ModifierChanged", LibEventCallback, self);
	HealComm.RegisterCallback(owner, "HealComm_GUIDDisappeared", LibEventCallback, self);
end

function UFL.UnregisterLibraryCallbacks(self)
    sacred[self] = nil
    local owner = self._suiLayerCallbackOwner
    if not owner then return end
    if LibAbsorb and LibAbsorb.UnregisterAllCallbacks then LibAbsorb.UnregisterAllCallbacks(owner) end
    if HealComm and HealComm.UnregisterAllCallbacks then HealComm.UnregisterAllCallbacks(owner) end
    self._suiLayerCallbacks = nil
end


local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PARTY_MEMBERS_CHANGED")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("PLAYER_FOCUS_CHANGED")
frame:RegisterEvent("ARENA_OPPONENT_UPDATE")
frame:RegisterEvent("UNIT_NAME_UPDATE")
frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("UNIT_PET")
frame:RegisterEvent("UNIT_ENTERED_VEHICLE")
frame:RegisterEvent("UNIT_EXITED_VEHICLE")
frame:RegisterEvent("UNIT_FOCUS")
frame:RegisterEvent("UNIT_HAPPINESS")
for _,power in ipairs({"MANA","RAGE","ENERGY","RUNIC_POWER","FOCUS","HAPPINESS"}) do
    frame:RegisterEvent("UNIT_MAX"..power)
end
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("UNIT_HEALTH")
frame:RegisterEvent("UNIT_MAXHEALTH")
frame:RegisterEvent("UNIT_MANA")
frame:RegisterEvent("UNIT_RAGE")
frame:RegisterEvent("UNIT_ENERGY")
frame:RegisterEvent("UNIT_RUNIC_POWER")
frame:RegisterEvent("UNIT_DISPLAYPOWER")
frame:RegisterEvent("UNIT_SPELLCAST_START")
frame:RegisterEvent("UNIT_SPELLCAST_STOP")
frame:RegisterEvent("UNIT_SPELLCAST_FAILED")
frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")

local healthColorPending = false
local healthColorAll = false
local healthColorUnits = {}
local layeredUnits = {"player", "target", "focus", "pet",
    "arena1", "arena2", "arena3", "arena4", "arena5"}
local colorUnits = {"player", "target", "focus", "pet", "party1", "party2", "party3", "party4",
    "arena1", "arena2", "arena3", "arena4", "arena5"}
local powerEvents = {UNIT_MANA=true, UNIT_RAGE=true, UNIT_ENERGY=true,
    UNIT_RUNIC_POWER=true, UNIT_FOCUS=true, UNIT_HAPPINESS=true}
local directUnits, eventGUIDs = {}, {}
for _, unit in ipairs(colorUnits) do directUnits[unit] = true end
directUnits.vehicle = true
for i = 1, 4 do directUnits["partypet"..i] = true end
local eventIndexTime, eventIndexRevision
local function RelevantUnit(unit)
	if not unit or directUnits[unit] then return true end
	local guid = UnitGUID(unit)
	if not guid then return false end
	local now = GetTime()
	if eventIndexTime ~= now or eventIndexRevision ~= UFL._frameRevision then
		wipe(eventGUIDs)
		for candidate in pairs(directUnits) do
			local key = UnitGUID(candidate)
			if key then eventGUIDs[key] = true end
		end
		for _, candidate in pairs(UFL.frames) do
			local key = UnitGUID(candidate)
			if key then eventGUIDs[key] = true end
		end
		eventIndexTime, eventIndexRevision = now, UFL._frameRevision
	end
	return eventGUIDs[guid] == true
end
local dirty, activeLoss = {}, {}
local arenaTestLossElapsed = 0
local arenaTestHealthSamples = { 82, 61, 44, 77, 0 }
local demo, scheduled, Flush
local function Wake()
    if not scheduled then
        scheduled = true
        frame:SetScript("OnUpdate", Flush)
    end
end

-- Indirect units have no Blizzard frame in layeredUnits. Share the loss driver.
function UFL:TrackHealthLoss(owner, loss)
    if loss.animationStartTime then
        activeLoss[owner] = loss
        Wake()
    end
end

-- Bit 1 = health, bit 2 = resource. Avoid allocating per-event records.
local function Mark(unit, mask)
    if dirty[unit] ~= mask then dirty[unit] = dirty[unit] and 3 or mask end
    Wake()
end

function UFL:RefreshArenaEffects()
    demo, arenaTestLossElapsed = nil, 0
    for i = 1, 5 do
        local unit = "arena" .. i
        local f = GetUnitFrameByUnit(unit)
        if f then
            activeLoss[f] = nil
            f._uflArenaTestIndex = nil
            self:ClearFrameEffects(f)
            if self:IsFrameEffectsEnabled(f) and f.unit and f:IsVisible() then
                RefreshUnitFrameLayers(f, "UFL_SETTINGS", unit)
                Mark(unit, 3)
            end
        end
    end
end

function UFL:QueueVehicleRefresh()
    Mark("player", 3)
    Mark("pet", 3)
end

local function VisibilityChanged(child)
    local f = child:GetParent()
    if f and f.unit then
        if not child:IsVisible() and f.healthbar then
            sacred[f] = nil
            f.healthbar._uflPrevHealth = nil
            if f.manabar then f.manabar._uflPrev = nil end
            if f.healthbar.AnimatedLossBar then f.healthbar.AnimatedLossBar:CancelAnimation() end
        end
        Mark(f.unit, 3)
    end
end

function UFL:WatchLayerVisibility(f, child)
    if not child.SetScript or not f.unit then return end
    if f ~= PetFrame and f ~= PlayerFrame then
        if not (f.unit == "target" or f.unit == "focus" or f.unit:match("^arena%d+$")) then return end
        if GetUnitFrameByUnit(f.unit) ~= f then return end
    end
    child:SetScript("OnShow", VisibilityChanged)
    child:SetScript("OnHide", VisibilityChanged)
    Mark(f.unit, 3)
end

-- Enemy casts are not HealComm predictions. Only listen for shield changes.
function UFL:WatchArenaAbsorbs(f, child)
    if not LibAbsorb or child._suiShieldOwner then return end
    local owner = {}
    child._suiShieldOwner = owner
    local function Changed(_, guid)
        if IsEnabled() and not f.uflDisabled and f:IsVisible() and guid and UnitGUID(f.unit) == guid then
            UFL:RequestUpdate(f)
        end
    end
    LibAbsorb.RegisterCallback(owner, "EffectUpdated", Changed)
    LibAbsorb.RegisterCallback(owner, "UnitUpdated", Changed)
    LibAbsorb.RegisterCallback(owner, "UnitCleared", Changed)
end

local function RefreshVisual(unit, unitFrame, mask)
    local healthbar, manabar = unitFrame.healthbar, unitFrame.manabar
    local loss = healthbar and healthbar.AnimatedLossBar
    if unitFrame.IsVisible and not unitFrame:IsVisible() then
        if not unitFrame._uflVisualSuspended then
            unitFrame._uflVisualSuspended = true
            if healthbar then
                healthbar._uflPrevHealth = nil
                UFL:ResetBarValues(healthbar)
                if loss then loss:CancelAnimation() end
            end
            if manabar then
                manabar._uflPrev = nil
                UFL:ResetBarValues(manabar)
                if manabar.FeedbackFrame then manabar.FeedbackFrame:StopFeedbackAnim() end
            end
        end
        activeLoss[unitFrame] = nil
        return
    end
    local arena = unit:match("^arena%d+$")
    local testIndex = arena and ArenaTestIndex(unitFrame)
    if arena and not UFL:IsFrameEffectsEnabled(unitFrame) then
        if demo == unitFrame then demo, arenaTestLossElapsed = nil, 0 end
        activeLoss[unitFrame] = nil
        if unitFrame._uflArenaTestIndex or (loss and loss.animationStartTime) then
            unitFrame._uflArenaTestIndex = nil
            UFL:ClearFrameEffects(unitFrame)
        end
        -- Keep the test opponents' static health even without animated layers.
        if testIndex and testIndex > 1 and healthbar then
            healthbar:SetMinMaxValues(0,100)
            healthbar:SetValue(arenaTestHealthSamples[testIndex])
        end
        return
    end
    if unitFrame._uflVisualSuspended then
        unitFrame._uflVisualSuspended = nil
        mask = 3
        if healthbar then healthbar._uflPrevHealth = nil; UFL:ResetBarValues(healthbar) end
        if manabar then manabar._uflPrev = nil; UFL:ResetBarValues(manabar) end
        RefreshUnitFrameLayers(unitFrame, "UFL_VISUAL_RESUME", unit)
    elseif not unitFrame.myHealPredictionBar and not InCombatLockdown() then
        RefreshUnitFrameLayers(unitFrame, "UFL_VISUAL_SETUP", unit)
    end
    loss = healthbar and healthbar.AnimatedLossBar
    if healthbar and arena and unitFrame._uflArenaTestIndex ~= testIndex then
        unitFrame._uflArenaTestIndex = testIndex
        healthbar._uflHealthGUID, healthbar._uflPrevHealth = nil, nil
        if loss then
            loss:CancelAnimation()
            loss:SetUnitHealthBar(testIndex == 1 and "player" or unit, healthbar)
            loss:UpdateHealthMinMax()
            loss:SetDuration(testIndex == 2 and 1 or .25)
            loss:SetStartDelay(testIndex == 2 and 0 or .1)
        end
    end
    if testIndex and testIndex > 1 and healthbar then
        healthbar:SetMinMaxValues(0,100)
        healthbar:SetValue(arenaTestHealthSamples[testIndex])
        if loss then loss:SetMinMaxValues(0,100) end
        if testIndex == 2 and loss then demo = unitFrame end
    end
    if mask ~= 2 and healthbar and healthbar.unit then
        UnitFrameLayers_HealthBar_OnUpdate(healthbar, unitFrame)
        if loss and loss.animationStartTime then activeLoss[unitFrame] = loss end
    end
    if mask == 3 and unitFrame.myHealPredictionBar then UnitFrameLayers_UpdatePredictionLevel(unitFrame) end
    if mask ~= 1 and manabar and manabar.unit then
        if manabar.unit == "player" then UnitFrameLayers_UpdatePlayerPowerFXLevel(manabar) end
        UnitFrameLayers_ManaBar_OnUpdate(manabar, unitFrame)
    end
end

local batch = {}
Flush = function(_, elapsed)
    if not IsEnabled() then
        for _,loss in pairs(activeLoss) do loss:CancelAnimation() end
        wipe(activeLoss); wipe(dirty); wipe(healthColorUnits)
        demo, healthColorPending, healthColorAll = nil, false, false
    else
        if demo then
            if not demo:IsVisible() or ArenaTestIndex(demo) ~= 2 or not UFL:IsFrameEffectsEnabled(demo) then
                demo, arenaTestLossElapsed = nil, 0
            else
                arenaTestLossElapsed = arenaTestLossElapsed + (elapsed or 0)
                if arenaTestLossElapsed >= 3 then
                    local loss = demo.PlayerFrameHealthBarAnimatedLoss
                    loss:UpdateHealth(arenaTestHealthSamples[2], 100)
                    activeLoss[demo] = loss
                    arenaTestLossElapsed = 0
                end
            end
        end
        for f,loss in pairs(activeLoss) do
            local value = f == demo and arenaTestHealthSamples[2] or f.healthbar._uflPrevHealth
            if not value or (f.IsVisible and not f:IsVisible()) then loss:CancelAnimation()
            elseif loss.animationStartTime then loss:UpdateLossAnimation(value) end
            if not loss.animationStartTime then activeLoss[f] = nil end
        end
        if next(dirty) then
            batch,dirty = dirty,batch
            for _,unit in ipairs(layeredUnits) do
                local f = GetUnitFrameByUnit(unit)
                local mask = f and (batch[f.unit] or batch[unit])
                if f and f.unit and f.unit ~= unit and batch[unit] and batch[f.unit] and batch[unit] ~= batch[f.unit] then mask = 3 end
                if f and f._uflArenaTestIndex == 1 and batch.player then mask = 3 end
                if mask then RefreshVisual(unit, f, mask) end
            end
            wipe(batch)
        end
        if healthColorPending then
            healthColorPending = false
            for _,u in ipairs(colorUnits) do
                local f = GetUnitFrameByUnit(u)
                if f and (healthColorAll or healthColorUnits[u] or healthColorUnits[f.unit]) then
                    UpdateHealthBarColor(f)
                end
                local n = u:match("^party(%d+)$")
                if n and (healthColorAll or healthColorUnits["partypet"..n]) then
                    UpdateHealthBarColor(_G["PartyMemberFrame"..n.."PetFrame"])
                end
            end
            healthColorAll = false
            wipe(healthColorUnits)
        end
    end
    if not demo and not next(activeLoss) and not next(dirty) and not healthColorPending then
        scheduled = false
        frame:SetScript("OnUpdate", nil)
    end
end

-- One startup pass. Thereafter only pending work or a running animation ticks.
Wake()

frame:SetScript("OnEvent", function(self, event, unit)
	if not IsEnabled() then
		return
	end
    if event == "PLAYER_ENTERING_WORLD" then
        wipe(sacred)
        for f,loss in pairs(activeLoss) do loss:CancelAnimation(); activeLoss[f] = nil end
    end
    if event == "UNIT_AURA" then
        if not unit or not next(sacred) then return end
        for f,sample in pairs(sacred) do
            if not f.unit or f.uflDisabled then
                sacred[f] = nil
            elseif sample.pending and (unit == f.unit or UnitIsUnit(unit, f.unit)) then
                CheckSacred(f, sample)
                if not sample.pending then UFL:RequestUpdate(f) end
            end
        end
        return
    end
	local roster = event == "PLAYER_ENTERING_WORLD" or event == "PARTY_MEMBERS_CHANGED" or event == "GROUP_ROSTER_UPDATE"
		or event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED"
		or event == "ARENA_OPPONENT_UPDATE" or event == "PLAYER_REGEN_ENABLED"
    if (event == "UNIT_PET" or event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE") then
        if unit ~= "player" then return end
        roster = true
    end
    if roster then eventIndexTime = nil
    elseif unit and not RelevantUnit(unit) then return end
    local mask = event == "UNIT_HEALTH" and 1 or powerEvents[event] and 2 or 3
    if mask ~= 2 then healthColorPending = true end
    if roster or not unit then
        healthColorAll = true
        for _,id in ipairs(layeredUnits) do Mark(id, 3) end
    else
        if mask ~= 3 and (dirty[unit] == mask or dirty[unit] == 3) then
            if mask == 1 then healthColorUnits[unit] = true end
            return
        end
        Mark(unit, mask)
        for _, candidate in ipairs(colorUnits) do
            if candidate == unit or UnitIsUnit(candidate, unit) then
                Mark(candidate, mask)
                if mask ~= 2 then healthColorUnits[candidate] = true end
            end
            local n = mask ~= 2 and candidate:match("^party(%d+)$")
            local pet = n and ("partypet" .. n)
            if pet and (pet == unit or UnitIsUnit(pet, unit)) then healthColorUnits[pet] = true end
        end
    end
	for registered, registeredUnit in pairs(UFL.frames) do
		if (roster or registeredUnit == unit or (unit and UnitIsUnit(registeredUnit, unit)))
			and (not registered.IsVisible or registered:IsVisible()) then
			if registered._suiLayerUpdater then
				UFL:RequestUpdate(registered)
			elseif not registered.myHealPredictionBar and not (InCombatLockdown and InCombatLockdown()) then
				UFL:Register(registered, registeredUnit)
			else
				UFL:RequestUpdate(registered)
			end
		end
	end
	if roster then
		if UFL.RefreshPartyOverlays then UFL:RefreshPartyOverlays() end
		for _, u in ipairs(colorUnits) do
			local f = GetUnitFrameByUnit(u)
			if f then
				RefreshUnitFrameLayers(f, event, u)
			end
		end
		local pf = PetFrame and PetFrame.unit == "player" and PetFrame or PlayerFrame
		if pf and pf.manabar then
			UFL:RefreshPowerBar(pf.manabar, "player")
		end
	elseif unit and mask == 3 then
		for _, candidate in ipairs(colorUnits) do
			if candidate == unit or UnitIsUnit(candidate, unit) then
				local f = GetUnitFrameByUnit(candidate)
                if candidate == "player" and PetFrame and PetFrame.unit == "player" then f = PetFrame end
				if f and (not f.IsVisible or f:IsVisible()) then RefreshUnitFrameLayers(f, event, candidate) end
			end
		end
		if unit == "player" or UnitIsUnit("player", unit) then
			local pf = PetFrame and PetFrame.unit == "player" and PetFrame or PlayerFrame
			if pf and pf.manabar then
				UFL:RefreshPowerBar(pf.manabar, "player")
			end
		end
	end
end)
