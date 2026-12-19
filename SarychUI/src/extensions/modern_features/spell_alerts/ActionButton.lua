-- Global enabled state
CheeseEnabled = CheeseEnabled ~= false;

-- Function to check if addon is enabled
local function IsEnabled()
	if CheeseEnabled == false then return false end
	if SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons and SarychUI.db.profile.addons.Cheese then
		return SarychUI.db.profile.addons.Cheese.enabled ~= false;
	end
	return CheeseEnabled;
end

local trackedActionButtons = setmetatable({}, { __mode = "k" });
-- Do not store fields on the action button. That taints it, and a macro
-- /castsequence then fails CastSpellByName as SarychUI even out of combat.
local glowByButton = setmetatable({}, { __mode = "k" });
local eventsByButton = {};

local function ButtonSpellID(button)
    local framework = SarychUI and SarychUI.ActionBars;
    local state = framework and framework.storedButtons and framework.storedButtons[button];
    if state then return state.enabled and framework:GetButtonSpellID(button) or nil; end
    return button.action and Cheese_GetActionSpellID(button.action);
end
local function ButtonHasAction(button)
    local framework = SarychUI and SarychUI.ActionBars;
    local state = framework and framework.storedButtons and framework.storedButtons[button];
    if state then return state.enabled and state.get() ~= nil; end
    return button.action and HasAction(button.action);
end

function CheeseActionButton_Update(self)
	trackedActionButtons[self] = true;
	local framework = SarychUI and SarychUI.ActionBars;
	if Cheese_SetExternalAction and framework and framework.storedButtons and framework.storedButtons[self] then
		Cheese_SetExternalAction(self, IsEnabled() and self:IsVisible() and ButtonSpellID(self) or nil);
	end
	if not IsEnabled() then
		if ( eventsByButton[self] ) then
			Cheese_UnregisterEvent("CHEESE_SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", self);
			Cheese_UnregisterEvent("CHEESE_SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", self);
			eventsByButton[self] = nil;
		end
		CheeseActionButton_HideOverlayGlow(self);
		return;
	end
	if ( ButtonHasAction(self) ) then
		if ( not eventsByButton[self] ) then
			Cheese_RegisterEvent("CHEESE_SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", self, CheeseActionButton_OnEventOverlayGlowShow);
			Cheese_RegisterEvent("CHEESE_SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", self, CheeseActionButton_OnEventOverlayGlowHide);
			eventsByButton[self] = true;
		end
	else
		if ( eventsByButton[self] ) then
			Cheese_UnregisterEvent("CHEESE_SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", self);
			Cheese_UnregisterEvent("CHEESE_SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", self);
			eventsByButton[self] = nil;
		end
	end

	CheeseActionButton_UpdateOverlayGlow(self);
end

function CheeseActionButton_RefreshAll()
	for button in pairs(trackedActionButtons) do
		CheeseActionButton_Update(button);
	end
end

hooksecurefunc("ActionButton_Update", CheeseActionButton_Update);

--Overlay stuff
local unusedOverlayGlows = {};
local numOverlays = 0;
local glowWatch = CreateFrame("Frame");
glowWatch:Hide();

local glowSettings = { highlight = true, useGlowColor = false, highlightColor = { 1, 0.82, 0, 1 } };

local function FitActionBorder(overlay)
	if not overlay.border then
		local border = overlay:CreateTexture(nil, "OVERLAY")
		border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
		border:SetBlendMode("ADD")
		border:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		border:SetPoint("CENTER", overlay, "CENTER", 0.4, 0.5)
		overlay.border = border
	end
	local width, height = overlay:GetSize()
	overlay.border:SetSize(width * 1.67, height * 1.67)
end

function CheeseActionButton_GetOverlayGlow()
	local overlay = tremove(unusedOverlayGlows);
	if not overlay then
		numOverlays = numOverlays + 1;
		overlay = CreateFrame("Frame", "CheeseActionButtonOverlay"..numOverlays, UIParent);
	end
	return overlay;
end

function CheeseActionButton_UpdateOverlayGlow(self)
	-- The glow is parented to UIParent so it does not taint the button.
	-- A hidden bar still has buttons, and the glow would stay in empty space.
	if not self:IsVisible() then
		CheeseActionButton_HideOverlayGlow(self);
		return;
	end
	local globalID = ButtonSpellID(self);
	if ( globalID and Cheese_IsSpellOverlayed(globalID) ) then
		CheeseActionButton_ShowOverlayGlow(self, globalID);
	else
		CheeseActionButton_HideOverlayGlow(self);
	end
end

local function PlaceOverlay(overlay, button)
	local frameWidth, frameHeight = button:GetSize();
	overlay:SetParent(UIParent);
	overlay:SetFrameStrata(button:GetFrameStrata() or "MEDIUM");
	overlay:SetFrameLevel((button:GetFrameLevel() or 0) + 5);
	if overlay.EnableMouse then
		overlay:EnableMouse(false);
	end
	overlay:ClearAllPoints();
	overlay:SetSize(frameWidth, frameHeight);
	overlay:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0);
	overlay:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0);
	overlay.actionButton = button;
end

function CheeseActionButton_ShowOverlayGlow(self, globalID)
	if not self:IsVisible() then
		CheeseActionButton_HideOverlayGlow(self);
		return;
	end
	local overlay = glowByButton[self];
	if not overlay then
		overlay = CheeseActionButton_GetOverlayGlow();
		glowByButton[self] = overlay;
	end
	PlaceOverlay(overlay, self);
	local cfg = SarychUI.db.profile.addons.Cheese
	glowSettings.glowType = cfg.glowType or "proc"
	glowSettings.glowStartAnim = cfg.glowStartAnim ~= false
	if glowSettings.glowType == "border" then FitActionBorder(overlay) end
	if overlay.spellID and overlay.spellID ~= globalID then SarychUI.PlatesAurasGlow.Stop(overlay) end
	overlay.spellID = globalID
	local skipOpening = Cheese_SeenGlowActivation(globalID, self)
	SarychUI.PlatesAurasGlow.Start(overlay, glowSettings, skipOpening)
	overlay:Show();
	glowWatch:Show();
end

function CheeseActionButton_HideOverlayGlow(self)
	local overlay = glowByButton[self];
	if not overlay then return end
	SarychUI.PlatesAurasGlow.Stop(overlay);
	overlay:Hide();
	glowByButton[self] = nil;
	overlay.actionButton, overlay.spellID = nil, nil;
	tinsert(unusedOverlayGlows, overlay);
	if not next(glowByButton) then glowWatch:Hide(); end
end

function CheeseActionButton_OnEvent(self, event)
	if ( event == "ACTIONBAR_PAGE_CHANGED" or event == "UPDATE_BONUS_ACTIONBAR" ) then
		local globalID = ButtonSpellID(self);
		if ( not globalID or globalID == 0 ) then
			CheeseActionButton_HideOverlayGlow(self);
		end
		return;
	end
end

hooksecurefunc("ActionButton_OnEvent", CheeseActionButton_OnEvent);

local glowElapsed = 0;
glowWatch:SetScript("OnUpdate", function(_, elapsed)
	if not IsEnabled() then
		return;
	end
	glowElapsed = glowElapsed + elapsed;
	if glowElapsed < 0.2 then
		return;
	end
	glowElapsed = 0;
	for button, overlay in pairs(glowByButton) do
		if overlay:IsShown() and not button:IsVisible() then
			CheeseActionButton_HideOverlayGlow(button);
		end
	end
end);

function CheeseActionButton_OnEventOverlayGlowShow(self, arg1)
	local globalID = ButtonSpellID(self);
	if ( globalID == arg1 ) then
		CheeseActionButton_ShowOverlayGlow(self, globalID);
	end
end

function CheeseActionButton_OnEventOverlayGlowHide(self, arg1)
	local globalID = ButtonSpellID(self);
	if ( globalID == arg1 ) then
		CheeseActionButton_HideOverlayGlow(self);
	end
end
