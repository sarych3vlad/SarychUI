-- WCollections injects CollectionsMicroButton into the micromenu and then
-- re-anchors every stock micro button — even when its option is "None".
-- That breaks SarychUI Classic BFA and the regular action bars. SarychUI
-- owns the micromenu layout; keep WCollections off it regardless of its UI.

local CORE_MICRO_BUTTONS = {
	"CharacterMicroButton",
	"SpellbookMicroButton",
	"TalentMicroButton",
	"AchievementMicroButton",
	"QuestLogMicroButton",
	"SocialsMicroButton",
	"PVPMicroButton",
	"LFDMicroButton",
	"MainMenuMicroButton",
	"HelpMicroButton",
}

local installed
local neutralizing
local QueueRepair
local pointObservers = setmetatable({}, { __mode = "k" })

local function IsWCollectionsBarAnchor(point, relativeTo, relativePoint, x, y)
	if point ~= "BOTTOMLEFT" then
		return false
	end
	local rel = type(relativeTo) == "string" and _G[relativeTo] or relativeTo
	if rel ~= MainMenuBarArtFrame then
		return false
	end
	if relativePoint ~= "BOTTOMLEFT" and relativePoint ~= point then
		return false
	end
	return (x == 545 or x == 552) and y == 2
end

local function HideCollectionsMicroButton()
	local button = _G.CollectionsMicroButton
	if button then
		if button.Hide then
			button:Hide()
		end
		if button.SetScript then
			button:SetScript("OnShow", button.Hide)
		end
	end
	local alert = _G.CollectionsMicroButtonAlert
	if alert then
		if alert.Hide then
			alert:Hide()
		end
		if alert.SetScript then
			alert:SetScript("OnShow", alert.Hide)
		end
	end
end

local function ForceWCollectionsNoMicroOption()
	local wardrobe = _G.WCollections and _G.WCollections.Config and _G.WCollections.Config.Wardrobe
	if wardrobe then
		wardrobe.MicroButtonsOption = 1
	end
end

local function RestoreSarychUIMicroLayout()
	local mmb = SarychUI and SarychUI.modules and SarychUI.modules.mainmenubar
	local style = mmb and SarychUI.ActionBars and SarychUI.ActionBars:GetActiveStyle(mmb)
	if style and style.runtime then
        style.runtime:ApplyLayout()
    elseif CharacterMicroButton and CharacterMicroButton.GetPoint then
        local point, relative, relativePoint, x, y = CharacterMicroButton:GetPoint(1)
        if relative == _G.CollectionsMicroButton and relative ~= nil
            or IsWCollectionsBarAnchor(point, relative, relativePoint, x, y) then
            CharacterMicroButton:ClearAllPoints()
            CharacterMicroButton:SetPoint("BOTTOMLEFT", 552, 2)
        end
    end
end

local function ShowCoreMicroButtons()
	if UnitHasVehicleUI and UnitHasVehicleUI("player") then
		return
	end
	for i = 1, #CORE_MICRO_BUTTONS do
		local button = _G[CORE_MICRO_BUTTONS[i]]
		if button and button.Show and not button:IsShown() then
			button:Show()
		end
	end
end

local function RelinkIfAnchoredToCollections()
	local collections = _G.CollectionsMicroButton
	if not collections then
		return
	end
	local previous
	for i = 1, #CORE_MICRO_BUTTONS do
		local button = _G[CORE_MICRO_BUTTONS[i]]
		if button and button.GetPoint then
			local _, relativeTo = button:GetPoint(1)
			if relativeTo == collections and previous and button.ClearAllPoints then
				button:ClearAllPoints()
				button:SetPoint("BOTTOMLEFT", previous, "BOTTOMRIGHT", -3, 0)
			end
			previous = button
		end
	end
end

local function RepairBlocked()
    if InCombatLockdown and InCombatLockdown() then return true end
    if UnitHasVehicleUI and UnitHasVehicleUI("player") then return true end
    return (MainMenuBar and (MainMenuBar.busy or MainMenuBar.animating))
        or (VehicleMenuBar and VehicleMenuBar.animating)
        or (MultiBarRight and MultiBarRight.animating)
end

local function NeutralizeWCollectionsMicro()
	if neutralizing then
		return
	end
	if RepairBlocked() then QueueRepair(); return end
	neutralizing = true
	ForceWCollectionsNoMicroOption()
	HideCollectionsMicroButton()
	ShowCoreMicroButtons()
	RelinkIfAnchoredToCollections()
	RestoreSarychUIMicroLayout()
	HideCollectionsMicroButton()
	neutralizing = false
end

local function WrapCollectionsShow(button)
	if not button or button._suiWColHideWrap then
		return
	end
	button._suiWColHideWrap = true
	local hide = button.Hide
	if type(hide) == "function" then
		button.Show = function(self)
			hide(self)
		end
	end
end

-- Repair foreign layout after it finishes, outside combat/vehicle animation.
-- Never replace a stock button's SetPoint: FrameXML reads it during the shared
-- vehicle transition, and a raw addon method contaminates that native caller.
local repairDriver
local combatLayoutRepaired
local function RestoreCombatMicroLayout()
    if UnitHasVehicleUI and UnitHasVehicleUI("player") then return false end
    if (MainMenuBar and (MainMenuBar.busy or MainMenuBar.animating))
        or (VehicleMenuBar and VehicleMenuBar.animating) then return false end
    local mmb = SarychUI and SarychUI.modules and SarychUI.modules.mainmenubar
    local style = mmb and SarychUI.ActionBars and SarychUI.ActionBars:GetActiveStyle(mmb)
    local position = style and style.runtime and style.runtime.options
        and style.runtime.options.positionMicroMenu
    if not position then return false end
    for _, name in ipairs(CORE_MICRO_BUTTONS) do
        local button = _G[name]
        if button and (not button.IsProtected or button:IsProtected()
            or button:GetParent() == VehicleMenuBarArtFrame) then return false end
    end
    -- Reuse the style's narrow vehicle-exit repair, never its protected full
    -- layout. Free panels also restore their individual button grid here.
    neutralizing = true
    RelinkIfAnchoredToCollections()
    position(style)
    neutralizing = false
    return true
end

QueueRepair = function()
    if neutralizing then return end
    combatLayoutRepaired = false
    if not repairDriver then repairDriver = CreateFrame("Frame") end
    repairDriver:SetScript("OnUpdate", function(self)
        if InCombatLockdown and InCombatLockdown() and not combatLayoutRepaired then
            combatLayoutRepaired = RestoreCombatMicroLayout()
        end
        if RepairBlocked() then return end
        self:SetScript("OnUpdate", nil)
        NeutralizeWCollectionsMicro()
    end)
end

local function ObserveMicroSetPoint(button)
    if not button or pointObservers[button] or type(button.SetPoint) ~= "function" then return end
    pointObservers[button] = true
    hooksecurefunc(button, "SetPoint", function(self, point, relativeTo, relativePoint, x, y)
        if neutralizing then return end
        local collections = _G.CollectionsMicroButton
        local relative = type(relativeTo) == "string" and _G[relativeTo] or relativeTo
        if (collections and relative == collections)
            or (self == CharacterMicroButton
                and IsWCollectionsBarAnchor(point, relativeTo, relativePoint, x, y)) then
            QueueRepair()
        end
    end)
end

local function InstallWCollectionsMicroBlock()
	if installed then
		NeutralizeWCollectionsMicro()
		return
	end
	if not _G.CollectionsMicroButton and not (_G.WCollections and _G.WCollections.Config) then
		return
	end
	installed = true

	WrapCollectionsShow(_G.CollectionsMicroButton)
	WrapCollectionsShow(_G.CollectionsMicroButtonAlert)
	for i = 1, #CORE_MICRO_BUTTONS do
		ObserveMicroSetPoint(_G[CORE_MICRO_BUTTONS[i]])
	end

	if hooksecurefunc and UpdateMicroButtons then
		hooksecurefunc("UpdateMicroButtons", NeutralizeWCollectionsMicro)
	end
	if hooksecurefunc and VehicleMenuBar_MoveMicroButtons then
		hooksecurefunc("VehicleMenuBar_MoveMicroButtons", NeutralizeWCollectionsMicro)
	end

	local collections = _G.CollectionsMicroButton
	if collections and collections.HookScript then
		collections:HookScript("OnEvent", NeutralizeWCollectionsMicro)
	end

	ForceWCollectionsNoMicroOption()
	if collections and collections.GetScript then
		local onEvent = collections:GetScript("OnEvent")
		if type(onEvent) == "function" then
			pcall(onEvent, collections, "UPDATE_BINDINGS")
		end
	end
	NeutralizeWCollectionsMicro()
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("ADDON_LOADED")
watcher:RegisterEvent("PLAYER_LOGIN")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:SetScript("OnEvent", function(self, event, addonName)
	if event == "ADDON_LOADED" then
		if addonName == "WCollections" or addonName == "wCollections" or addonName == "SarychUI" then
			InstallWCollectionsMicroBlock()
		end
		return
	end
	InstallWCollectionsMicroBlock()
	if event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	end
end)

InstallWCollectionsMicroBlock()
