-- FrameXML applies the persistent grid and spellbook only to MultiBars.
-- Share one request for the main and bonus rows across page/form changes.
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
    if (references[button] or false) == show then
        -- FrameXML can hide the empty button during a page/form transition.
        if show and not button:GetAttribute("statehidden") and not button:IsShown() then button:Show() end
        return
    end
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

function F:UpdateMainActionGrid()
    if InCombatLockdown() then return end
    local free = SarychUI.modules.mainmenubar.FreeStyle
    -- FreeStyle already owns the persistent request together with its movers
    -- and binding mode. It must not get a second always-show reference.
    local always = enabled and GetCVar("alwaysShowActionBars") == "1"
    local show = self:IsSpellBookGridShown() or (always and not (free and free.active)) or false
    for i = 1, 12 do
        UpdateButton(_G["ActionButton" .. i], show)
        UpdateButton(_G["BonusActionButton" .. i], show)
    end
end

function F:UpdateSpellBookGrid()
    if InCombatLockdown() then return end
    self:UpdateMainActionGrid()
    local show = self:IsSpellBookGridShown()
    for _, button in ipairs(self.extraButtons) do UpdateButton(button, show) end
end

function F:EnableSpellBookGrid()
    enabled = true
    if not driver then
        driver = CreateFrame("Frame")
        driver:RegisterEvent("PLAYER_REGEN_ENABLED")
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
        driver:RegisterEvent("CVAR_UPDATE")
        driver:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
        driver:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
        driver:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
        driver:SetScript("OnEvent", function(_, event, name)
            if event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD" then
                F:UpdateSpellBookGrid()
            elseif enabled then
                if event == "CVAR_UPDATE" and name then
                    local key = name:lower()
                    if key ~= "alwaysshowactionbars" and key ~= "always_show_multibars_text" then return end
                end
                local free = SarychUI.modules.mainmenubar.FreeStyle
                if event ~= "CVAR_UPDATE" and free and free.active then
                    free:UpdateExtraActionGrid(true)
                else
                    F:UpdateMainActionGrid()
                end
            end
        end)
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
