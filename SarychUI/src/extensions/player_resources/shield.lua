-- Warrior equipped shield icon (FrostAtomUI ShieldIndicator).

local moduleName = "player_resources"
local module = SarychUI and SarychUI.modules and SarychUI.modules[moduleName]
if not module then return end

if module.PLAYER_CLASS ~= "WARRIOR" then
	function module:RefreshShield() end
	function module:DisableShield() end
	return
end

local OFFHAND_SLOT = 17
local icon, texture

local function Update()
	if not icon then return end
	local link = module:Flag("shield", "enabled", false) and GetInventoryItemLink("player", OFFHAND_SLOT)
	local equipLoc = link and select(9, GetItemInfo(link))
	if equipLoc == "INVTYPE_SHIELD" then
		texture:SetTexture(GetInventoryItemTexture("player", OFFHAND_SLOT))
		icon:Show()
	else
		icon:Hide()
	end
end

local function Ensure()
	if icon then return true end
	local plate = _G.SarychUIPlayerPlate
	if not plate then return false end
	-- Inherit the panel's visibility and fade, including native projection loss.
	-- Anchors may still target UIParent independently of this visibility parent.
	icon = CreateFrame("Frame", "SarychUIShieldIndicator", plate)
	texture = icon:CreateTexture(nil, "BORDER")
	texture:SetAllPoints()
	module:RegisterDrag("playerShield", icon, "shield", "Индикатор щита")
	local ev = CreateFrame("Frame")
	ev:SetScript("OnEvent", function(_, event, slot)
		if event == "PLAYER_EQUIPMENT_CHANGED" and slot ~= OFFHAND_SLOT then
			return
		end
		Update()
	end)
	module._shieldEvents = ev
	return true
end

function module:RefreshShield()
	local db = self:DB()
	if not db or not db.enabled or not module:Flag("shield", "enabled", false) then
		self:DisableShield()
		return
	end
	if not Ensure() then return end
	module._shieldEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
	module._shieldEvents:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	local size = module:Num("shield", "size", 34)
	icon:SetSize(size, size)
	module:ApplyPoint(icon, "shield")
	Update()
	module:UpdateDrag("playerShield", "shield")
end

function module:DisableShield()
	module:StopDrag("playerShield")
	if module._shieldEvents then module._shieldEvents:UnregisterAllEvents() end
	if icon then
		icon:Hide()
	end
end
