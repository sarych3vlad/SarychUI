-- FrameXML shows only MultiBar grids with the spellbook. Extend that behaviour
-- to the main/bonus rows and registered addon buttons, independently of layout.
local F = SarychUI.ActionBars
local enabled, driver, hooked
local references = setmetatable({}, {__mode="k"})

function F:IsSpellBookGridShown()
    return enabled and SpellBookFrame and SpellBookFrame:IsShown() or false
end

local function UpdateButton(button, show)
    if not button or InCombatLockdown() then return end
    if F.storedButtons and F.storedButtons[button] then
        F:UpdateStoredButtonVisibility(button)
        return
    end
    -- Own exactly one reference, separate from free-panel editing/always-show
    -- and FrameXML's drag references. Never store bookkeeping on native frames.
    if (references[button] or false) == show then return end
    local count = math.max(0, (button:GetAttribute("showgrid") or 0) + (show and 1 or -1))
    button:SetAttribute("showgrid", count)
    references[button] = show or nil
    local action = button.action or button:GetAttribute("action")
    if not button:GetAttribute("statehidden") and (count > 0 or (action and HasAction(action))) then
        button:Show()
    else
        button:Hide()
    end
end

function F:UpdateSpellBookGrid()
    if InCombatLockdown() then return end
    local show = self:IsSpellBookGridShown()
    -- MultiBar buttons already have a balanced reference owned by FrameXML.
    -- Parent visibility and secure statehidden continue to control whole bars.
    for _, prefix in ipairs({"ActionButton", "BonusActionButton"}) do
        for i = 1, 12 do UpdateButton(_G[prefix .. i], show) end
    end
    for _, button in ipairs(self.extraButtons) do UpdateButton(button, show) end
end

function F:EnableSpellBookGrid()
    enabled = true
    if not driver then
        driver = CreateFrame("Frame")
        driver:RegisterEvent("PLAYER_REGEN_ENABLED")
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
        driver:SetScript("OnEvent", function() F:UpdateSpellBookGrid() end)
        self:ObserveActionButtons("spellbookGrid", function(button)
            UpdateButton(button, F:IsSpellBookGridShown())
        end)
    end
    if not hooked and SpellBookFrame then
        hooked = true
        SpellBookFrame:HookScript("OnShow", function() F:UpdateSpellBookGrid() end)
        SpellBookFrame:HookScript("OnHide", function() F:UpdateSpellBookGrid() end)
    end
    self:UpdateSpellBookGrid()
end

function F:DisableSpellBookGrid()
    enabled = false
    -- If disabled in combat, the event driver releases our references afterwards.
    self:UpdateSpellBookGrid()
end
