-- SarychUI Castbar
-- Classic Blizzard bars or Dragonflight artwork; timers live on this module.

local moduleName = "castbar"
local module = {}
SarychUI:RegisterModule(moduleName, module)

local deferredPositionFrame

local function ManageCastbarPosition()
	if not UIParent_ManageFramePositions then return end
	if InCombatLockdown and InCombatLockdown() then
		if not deferredPositionFrame then
			deferredPositionFrame = CreateFrame("Frame")
			deferredPositionFrame:SetScript("OnEvent", function(self)
				self:UnregisterEvent("PLAYER_REGEN_ENABLED")
				ManageCastbarPosition()
			end)
		end
		deferredPositionFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
	else
		UIParent_ManageFramePositions()
	end
end

function module:GetPlayerPositionSettings(style)
	if not self:IsLayoutEnabled() then return false, 0, false end
	return SarychUI.ManagedPosition:GetSettings(self:DB(), style .. "Castbar")
end

function module:IsLayoutEnabled()
	local db = self:DB()
	return not db or (db.layoutEnabled ~= false and db.layoutEnabled ~= 0)
end

function module:ApplyClassicCastbarOffset(reset)
	local offset, ignore = 0, false
	if not reset and self:IsCastbarEnabled() then
		local style = self:GetBarStyle()
		local _, value, fixed = self:GetPlayerPositionSettings(style)
		-- DF keeps its existing offset on the artwork container. Both styles
		-- use the same native anchor and its dependency policy.
		offset = style == "classic" and value or 0
		ignore = fixed
	end
	if SarychUI.ManagedPosition:Apply("CastingBarFrame", offset, ignore) then
		ManageCastbarPosition()
	end
end

function module:DB()
	return SarychUI.GetModuleProfile and SarychUI:GetModuleProfile(moduleName)
		or (SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])
end

function module:IsEnabled()
	local db = self:DB()
	return db and db.enabled ~= false
end

-- IsEnabled is the whole module, including weapon timers.
function module:IsCastbarEnabled()
	local db = self:DB()
	return db and db.enabled ~= false and db.castbarsEnabled ~= false
end

function module:GetBarStyle()
	-- Style is locked for the session; swapping artwork safely needs /reload.
	if self._bootBarStyle then
		return self._bootBarStyle
	end
	local db = self:DB()
	return (db and db.barStyle) or "classic"
end

function module:IsDragonflight()
	return self:IsCastbarEnabled() and self:GetBarStyle() == "dragonflight"
end

function module:GetStyleFrame(unitType)
	if self:IsDragonflight() and self.DF and self.DF.GetFrame then
		return self.DF:GetFrame(unitType)
	end
	if unitType == "player" then
		return CastingBarFrame
	elseif unitType == "target" then
		return TargetFrameSpellBar
	elseif unitType == "focus" then
		return FocusFrameSpellBar
	end
	return nil
end

function module:DisableCastbars()
	if self.Latency then self.Latency:Disable() end
	if self.Ticks then self.Ticks:Disable() end
	if self.DisableCastbarTimers then self:DisableCastbarTimers() end
	if self.DF and self.DF.active then self.DF:Disable() end
	if self.castbarsActive then
		self.castbarsActive = false
		self:ApplyClassicCastbarOffset(true)
	end
end

function module:Enable()
	local db = self:DB()
	if not db or not db.enabled then return end
	if self:IsCastbarEnabled() then
		self.castbarsActive = true
		self._bootBarStyle = self._bootBarStyle or (db.barStyle or "classic")
		if self._bootBarStyle == "dragonflight" and self.DF then
			self.DF:Enable()
		end
		self:ApplyClassicCastbarOffset()
		self:ApplyChannelTicks()
		if self.ApplyLatency then self:ApplyLatency() end
		if self.ApplyCastbarTimers then self:ApplyCastbarTimers() end
	elseif self.castbarsActive then
		self:DisableCastbars()
	end
	if self.ApplyAttackTimers then self:ApplyAttackTimers() end
end

function module:Disable()
	if self.AttackTimers then self.AttackTimers:Disable() end
	self:DisableCastbars()
	-- GCD is controlled by Cooldowns and Timers, independently of castbar styling.
	if self.ApplyAttackTimers then self:ApplyAttackTimers() end
end

function module:ApplyChannelTicks()
	if not self.Ticks then
		return
	end
	local db = self:DB()
	local ticksOn = db and (db.enableCastbarTicks == nil or db.enableCastbarTicks == 1 or db.enableCastbarTicks == true)
	if self:IsCastbarEnabled() and ticksOn then
		self.Ticks:Enable()
	else
		self.Ticks:Disable()
	end
end

function module:ApplyScale()
	if self.DF and self.DF.ApplyScale then
		self.DF:ApplyScale()
	end
end

function module:ApplyDragonflightCastbarOffset()
	self:ApplyClassicCastbarOffset()
	if self.DF and self.DF.ApplyPlayerOffset then
		self.DF:ApplyPlayerOffset()
	end
end

function module:ApplyPlayerIcon()
	if self.DF and self.DF.ApplyPlayerIcon then
		self.DF:ApplyPlayerIcon()
	end
end

function module:ApplyPlayerIconBorderAlpha()
	if self.DF and self.DF.ApplyPlayerIconBorderAlpha then
		self.DF:ApplyPlayerIconBorderAlpha()
	end
end

function module:ApplyPlayerIconCooldown(timerOnly)
	if self.DF and self.DF.ApplyPlayerIconCooldown then
		self.DF:ApplyPlayerIconCooldown(timerOnly)
	end
end

function module:ApplyPlayerTimerOffset()
	local tools = SarychUI and SarychUI.modules and SarychUI.modules
	if tools and SarychUI.modules.castbar.ApplyPlayerCastbarTimerOffset then
		SarychUI.modules.castbar:ApplyPlayerCastbarTimerOffset()
	end
end

function module:RefreshConfig()
	if self:IsEnabled() then
		self:Enable()
	else
		self:Disable()
	end
end

for _,name in ipairs({"ApplyScale","ApplyClassicCastbarOffset","ApplyDragonflightCastbarOffset"}) do
    local apply=module[name]
    module[name]=function(self,...)
        apply(self,...)
        if self.AttackTimers and self.AttackTimers.active then self.AttackTimers:LayoutGCD() end
    end
end
