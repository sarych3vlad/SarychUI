-- DragonUI mainbars layout adapted for SarychUI.  Geometry and status-bar
-- construction come from DragonUI 2.5 (src/modules/mainbars.lua, database.lua).
-- Page-arrow artwork uses DragonUI 3.0's retail HUD atlas.
local module = SarychUI.modules and SarychUI.modules.mainmenubar
if not module then return end

local MEDIA = "Interface\\AddOns\\SarychUI\\media\\mainmenubar\\central_multilevel\\"
local SIZE = 36
local BAR_WIDTH, BAR_HEIGHT, DUAL_OFFSET = 466, 14, 16
local Framework = SarychUI.ActionBars
-- Each adapter gets its own snapshots, closures and controller. Free panels
-- reuse the native paging/pet/vehicle lifecycle without sharing mutable state.
function Framework:CreateCentralStyle(key, prefix)
prefix = prefix or "SarychUI_Dragon"
local STOCK_ART = { "MainMenuBarTexture0", "MainMenuBarTexture1", "MainMenuBarTexture2",
    "MainMenuBarTexture3",
    "MainMenuBarArtFrameTexture0", "MainMenuBarArtFrameTexture1",
    "MainMenuBarArtFrameTexture2", "MainMenuBarArtFrameTexture3",
    "MainMenuBarMaxLevelBar",
    "ReputationXPBarTexture0", "ReputationXPBarTexture1", "ReputationXPBarTexture2", "ReputationXPBarTexture3",
    "ReputationWatchBarTexture0", "ReputationWatchBarTexture1", "ReputationWatchBarTexture2", "ReputationWatchBarTexture3",
    "MainMenuXPBarTexture0", "MainMenuXPBarTexture1", "MainMenuXPBarTexture2", "MainMenuXPBarTexture3",
    "SlidingActionBarTexture0", "SlidingActionBarTexture1",
    "BonusActionBarTexture0", "BonusActionBarTexture1",
    "ShapeshiftBarLeft", "ShapeshiftBarMiddle", "ShapeshiftBarRight",
    "PossessBackground1", "PossessBackground2" }
local style = { active = false, original = {}, methods = {},
    auxiliaryLayout = Framework.AuxiliaryLayouts.bottomRight }
local MANAGED_BARS = { "MultiBarBottomLeft", "MultiBarBottomRight", "ShapeshiftBarFrame" }
-- Preset side columns retain Blizzard's anchors and position-manager ownership.
if key == "free" then
    MANAGED_BARS[#MANAGED_BARS + 1] = "MultiBarLeft"
    MANAGED_BARS[#MANAGED_BARS + 1] = "MultiBarRight"
end
style.managedBars = MANAGED_BARS
local STANCE_ART = { "ShapeshiftBarLeft", "ShapeshiftBarMiddle", "ShapeshiftBarRight" }


local function GetSpacing()
    local value = tonumber(module:GetAppearanceSetting("dragonSpacing", 6)) or 6
    return math.max(0, math.min(20, math.floor(value + 0.5)))
end

local function Save(frame)
    if frame == style.holder or frame == style.xp or frame == style.rep
        or frame == style.petHolder or frame == style.stanceHolder
        or frame == style.vehicleExit or frame == style.rightHolder then return end
    if not frame or style.original[frame] then return end
    -- Texture and FontString regions in WoW 3.3.5 do not expose every Frame
    -- method (notably GetScale/SetScale).  Save only supported properties.
    local state = {
        parent = frame.GetParent and frame:GetParent(),
        scale = frame.GetScale and frame:GetScale(),
        width = frame.GetWidth and frame:GetWidth(),
        height = frame.GetHeight and frame:GetHeight(),
        alpha = frame.GetAlpha and frame:GetAlpha(),
        shown = frame.IsShown and frame:IsShown(),
        points = {},
    }
    if frame.IsMouseEnabled then state.mouseEnabled = frame:IsMouseEnabled() end
    if frame.GetNumPoints and frame.GetPoint then
        for i = 1, frame:GetNumPoints() do
            state.points[i] = { frame:GetPoint(i) }
        end
    end
    style.original[frame] = state
end

local function Place(frame, point, relative, relativePoint, x, y)
    if not frame then return end
    Save(frame)
    frame:ClearAllPoints()
    frame:SetPoint(point, relative, relativePoint, x, y)
end
style.SaveFrame = Save

function style:ApplyPageArrowArt()
    self.pageArrowArt = self.pageArrowArt or {}
    for _, entry in ipairs({{"ActionBarUpButton", "up"}, {"ActionBarDownButton", "down"}}) do
        local button = _G[entry[1]]
        if button then
            for _, state in ipairs({"Normal", "Pushed", "Highlight"}) do
                local getter = button["Get" .. state .. "Texture"]
                local texture = getter and getter(button)
                if texture then
                    if not self.pageArrowArt[texture] then
                        Save(texture)
                        self.pageArrowArt[texture] = {
                            path = texture:GetTexture(),
                            coords = texture.GetTexCoord and {texture:GetTexCoord()} or {0, 1, 0, 1},
                        }
                    end
                    texture:ClearAllPoints()
                    texture:SetPoint("CENTER", button, "CENTER", 0, 0)
                    Framework:PaintPageArrow(texture, entry[2], state)
                end
            end
        end
    end
end

function style:RestorePageArrowArt()
    for texture, original in pairs(self.pageArrowArt or {}) do
        texture:SetTexture(original.path)
        texture:SetTexCoord(unpack(original.coords))
    end
    self.pageArrowArt = nil
end

local function Restore()
    if InCombatLockdown() then return end
    for frame, state in pairs(style.original) do
        if state.parent and frame.SetParent then frame:SetParent(state.parent) end
        if state.scale and frame.SetScale then frame:SetScale(state.scale) end
        if state.width and state.height and frame.SetSize then
            frame:SetSize(state.width, state.height)
        end
        if state.alpha and frame.SetAlpha then frame:SetAlpha(state.alpha) end
        if state.mouseEnabled ~= nil and frame.EnableMouse then
            frame:EnableMouse(state.mouseEnabled)
        end
        if frame.ClearAllPoints and frame.SetPoint then
            frame:ClearAllPoints()
            for _, point in ipairs(state.points) do
                frame:SetPoint(point[1], point[2], point[3], point[4], point[5])
            end
        end
        if state.shown ~= nil then
            if state.shown then frame:Show() else frame:Hide() end
        end
    end
    wipe(style.original)
end

local function XpAvailable()
    local maximum = UnitXPMax("player") or 0
    return maximum > 0 and (UnitXP("player") or 0) < maximum
        and (not IsXPUserDisabled or not IsXPUserDisabled())
end


local function DualOffset()
    local xpSpace = module.IsExperienceBarOccupyingSpace and module:IsExperienceBarOccupyingSpace()
    local repSpace = module.IsReputationBarOccupyingSpace and module:IsReputationBarOccupyingSpace()
    return xpSpace and repSpace and DUAL_OFFSET or 0
end

function style:RequestLayout(delay)
    self.runtime:RequestLayout(delay)
end

function style:RefreshVehicleHotkeys()
    if not self.active or InCombatLockdown() or not ActionButton_UpdateHotkeys then return end
    local nativeSetPoint = MainMenuBarPageNumber and MainMenuBarPageNumber.SetPoint
    for index = 1, 6 do
        local button = _G["VehicleMenuBarActionButton" .. index]
        if button then
            ActionButton_UpdateHotkeys(button, button.buttonType)
            local hotkey = _G["VehicleMenuBarActionButton" .. index .. "HotKey"]
            if hotkey and nativeSetPoint then
                hotkey:ClearAllPoints()
                nativeSetPoint(hotkey, "TOPRIGHT", button, "TOPRIGHT", -4, -4)
                hotkey:SetDrawLayer("OVERLAY")
                hotkey:SetTextColor(1, 1, 1)
            end
        end
    end
end

function style:UpdatePetAndStance()
    if InCombatLockdown() then return end
    Framework:RefreshPet(self)
    if self.stanceHolder then
        if (GetNumShapeshiftForms and GetNumShapeshiftForms() or 0) > 0 then
            self.stanceHolder:Show()
        else self.stanceHolder:Hide() end
    end
end

local function SetBarMouseEnabled(bar, enabled)
    bar:EnableMouse(enabled)
    if not enabled and GameTooltip and GameTooltip.GetOwner and GameTooltip:GetOwner() == bar then
        GameTooltip:Hide()
    end
end

local function UpdateBarMouse(frame)
    SetBarMouseEnabled(frame.Bar, frame:IsVisible() and frame:GetAlpha() > 0)
end

local function SetBarAlpha(frame, alpha)
    frame:SetAlpha(alpha)
    -- Alpha zero leaves the frame shown and otherwise able to intercept input.
    UpdateBarMouse(frame)
end

local function MakeBar(name, fill, rested)
    local frame = CreateFrame("Frame", name, MainMenuBar or UIParent)
    frame:SetSize(BAR_WIDTH, BAR_HEIGHT)
    frame:SetFrameStrata("MEDIUM")
    frame.Background = frame:CreateTexture(nil, "BACKGROUND")
    frame.Background:SetAllPoints()
    frame.Background:SetTexture(MEDIA .. "xp\\Background")
    frame.Background:SetTexCoord(0, BAR_WIDTH / 842, 0, 1)
    if rested then
        frame.Rested = CreateFrame("StatusBar", nil, frame)
        frame.Rested:SetAllPoints()
        frame.Rested:SetStatusBarTexture(MEDIA .. "xp\\RestedBackground")
        frame.Rested:SetAlpha(0.69)
        frame.Rested:SetFrameLevel(frame:GetFrameLevel() + 1)
        frame.Mark = frame:CreateTexture(nil, "OVERLAY")
        frame.Mark:SetSize(14, BAR_HEIGHT + 6)
        frame.Mark:SetTexture(MEDIA .. "uiexperiencebar")
        frame.Mark:SetTexCoord(587/2048, 599/2048, 44/64, 60/64)
    end
    frame.Bar = CreateFrame("StatusBar", nil, frame)
    frame.Bar:SetAllPoints()
    frame.Bar:SetStatusBarTexture(MEDIA .. fill)
    frame.Bar:SetFrameLevel(frame:GetFrameLevel() + 2)
    frame:SetScript("OnShow", UpdateBarMouse)
    frame:SetScript("OnHide", function() SetBarMouseEnabled(frame.Bar, false) end)
    UpdateBarMouse(frame)
    frame.Border = frame.Bar:CreateTexture(nil, "OVERLAY")
    frame.Border:SetTexture(MEDIA .. "xp\\Overlay")
    frame.Border:SetTexCoord(0, BAR_WIDTH / 842, 0, 1)
    frame.Border:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 1)
    frame.Border:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, -1)
    frame.Text = frame.Bar:CreateFontString(nil, "HIGHLIGHT", "SystemFont_Outline_Small")
    frame.Text:SetPoint("CENTER", frame, "CENTER", 0, 1)
    return frame
end

function style:CreateBars()
    if self.xp then return end
    self.xp = MakeBar(prefix .. "XPBar", "xp\\Main", true)
    self.rep = MakeBar(prefix .. "RepBar", "reputation\\Rep", false)
    self.xp:Hide()
    self.rep:Hide()
    self.xp.Bar:SetScript("OnEnter", function(bar)
        GameTooltip:SetOwner(bar, "ANCHOR_RIGHT")
        GameTooltip:AddLine(XPBAR_LABEL or "Experience", 1, 1, 1)
        GameTooltip:AddDoubleLine("XP", (UnitXP("player") or 0) .. " / " .. (UnitXPMax("player") or 0))
        GameTooltip:Show()
    end)
    self.rep.Bar:SetScript("OnEnter", function(bar)
        local name, standing, low, high, value = GetWatchedFactionInfo()
        if not name then return end
        GameTooltip:SetOwner(bar, "ANCHOR_RIGHT")
        GameTooltip:AddLine(name, 1, 1, 1)
        GameTooltip:AddDoubleLine(_G["FACTION_STANDING_LABEL" .. standing] or "", (value-low) .. " / " .. (high-low))
        GameTooltip:Show()
    end)
    self.xp.Bar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.rep.Bar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.rep.Bar:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" and not InCombatLockdown() then ToggleCharacter("ReputationFrame") end
    end)
    self.xp.Bar:SetScript("OnMouseDown", function(_, button)
        if button == "RightButton" and MainMenuExpBar then
            local handler = MainMenuExpBar:GetScript("OnMouseDown")
            if handler then handler(MainMenuExpBar, button) end
        end
    end)
end

function style:CreateVehicleExit()
    if self.vehicleExit then return end
    local button = CreateFrame("CheckButton", prefix .. "VehicleExit", UIParent,
        "SecureHandlerClickTemplate,SecureHandlerStateTemplate")
    button:SetSize(31, 31)
    button:SetNormalTexture("Interface\\Vehicles\\UI-Vehicles-Button-Exit-Up")
    button:GetNormalTexture():SetTexCoord(0.140625, 0.859375, 0.140625, 0.859375)
    button:SetPushedTexture("Interface\\Vehicles\\UI-Vehicles-Button-Exit-Down")
    button:GetPushedTexture():SetTexCoord(0.140625, 0.859375, 0.140625, 0.859375)
    button:SetHighlightTexture("Interface\\Vehicles\\UI-Vehicles-Button-Highlight")
    button:GetHighlightTexture():SetTexCoord(0.130625, 0.879375, 0.130625, 0.879375)
    button:RegisterForClicks("AnyUp")
    button:SetScript("OnClick", function() VehicleExit() end)
    button:Hide()
    self.vehicleExit = button
end

function style:UpdateBarTextVisibility()
    -- Both native bars use xpBarText. HIGHLIGHT retains their hover-only
    -- behaviour when unchecked; OVERLAY keeps the text visible when checked.
    local layer = GetCVar("xpBarText") == "1" and "OVERLAY" or "HIGHLIGHT"
    if self.xp then self.xp.Text:SetDrawLayer(layer) end
    if self.rep then self.rep.Text:SetDrawLayer(layer) end
end

function style:UpdateBars()
    if not self.active then return end
    self:UpdateBarTextVisibility()
    if XpAvailable() then
        local value, maximum = UnitXP("player") or 0, UnitXPMax("player") or 1
        local rested = GetXPExhaustion() or 0
        self.xp.Bar:SetStatusBarTexture(MEDIA .. ((GetRestState() == 1) and "xp\\Rested" or "xp\\Main"))
        self.xp.Bar:SetMinMaxValues(0, maximum)
        self.xp.Bar:SetValue(value)
        self.xp.Text:SetText(value .. " / " .. maximum)
        self.xp.Rested:SetMinMaxValues(0, maximum)
        self.xp.Rested:SetValue(math.min(maximum, value + rested))
        if rested > 0 then self.xp.Rested:Show() else self.xp.Rested:Hide() end
        if rested > 0 and value + rested < maximum then
            self.xp.Mark:ClearAllPoints()
            self.xp.Mark:SetPoint("CENTER", self.xp, "LEFT", (value+rested)/maximum*BAR_WIDTH, 0)
            self.xp.Mark:Show()
        else self.xp.Mark:Hide() end
        self.xp:Show()
    else self.xp:Hide() end
    local name, standing, low, high, value = GetWatchedFactionInfo()
    if name then
        local texture = (standing <= 2 and "RepRed") or (standing == 3 and "RepOrange")
            or (standing == 4 and "RepYellow") or "RepGreen"
        self.rep.Bar:SetStatusBarTexture(MEDIA .. "reputation\\" .. texture)
        self.rep.Bar:SetMinMaxValues(0, math.max(1, high-low))
        self.rep.Bar:SetValue(value-low)
        self.rep.Text:SetText(name .. " " .. (value-low) .. " / " .. (high-low))
        self.rep:Show()
    else self.rep:Hide() end
    local alt = SarychUI.AltMode and SarychUI.AltMode:IsAltPressed()
    local xpAlpha = self.xpAlpha
    if not module:IsAppearanceSectionEnabled("experience") then xpAlpha = 1 end
    if xpAlpha == nil then xpAlpha = (module:GetAppearanceSetting("hideExperienceBar", false)
        and not (alt and module:GetAppearanceSetting("showExperienceBarOnAlt", false))) and 0 or 1 end
    local repAlpha = self.repAlpha
    if not module:IsAppearanceSectionEnabled("reputation") then repAlpha = 1 end
    if repAlpha == nil then repAlpha = (module:GetAppearanceSetting("hideReputationBar", false)
        and not (alt and module:GetAppearanceSetting("showReputationBarOnAlt", false))) and 0 or 1 end
    SetBarAlpha(self.xp, xpAlpha)
    SetBarAlpha(self.rep, repAlpha)
end

-- DragonUI default widgets: main (0,22), lower rows (0,64)/(0,102),
-- right (-5,-70), left (-45,-70), XP (1,7), reputation (1,23).
-- The two XP/rep bars raise the center stack by 14+2 pixels.
function style:Layout()
    if not self.active then return end
    if self.layoutPending and (self.layoutDelay or 0) > 0 then return end
    if not self.runtime:CanLayout() then return end
    local spacing = GetSpacing()
    local rowStep = SIZE + spacing
    local shift = DualOffset()
    local holder = self.holder
    holder:SetSize(12 * SIZE + 11 * spacing + 4, 42)
    Place(holder, "BOTTOM", MainMenuBar or UIParent, "BOTTOM", 0, 22 + shift)
    for i = 1, 12 do
        local x = 2 + (i-1)*rowStep
        local button = _G["ActionButton" .. i]
        if button then
            Save(button)
            button:SetParent(holder)
            Place(button, "BOTTOMLEFT", holder, "BOTTOMLEFT", x, 2)
        end
    end
    -- DragonUI reparents Blizzard's bonus frame, then anchors its buttons to
    -- the main holder.  The frame still controls their visibility and clicks.
    if BonusActionBarFrame then
        Save(BonusActionBarFrame)
        BonusActionBarFrame:SetParent(holder)
        Place(BonusActionBarFrame, "TOPLEFT", holder, "BOTTOMLEFT", 4, 43)
        for i = 1, 12 do
            Place(_G["BonusActionButton" .. i], "BOTTOMLEFT", holder, "BOTTOMLEFT",
                2 + (i-1)*rowStep, 2)
        end
    end
    local bottom = {
        { MultiBarBottomLeft, "MultiBarBottomLeftButton" },
        { MultiBarBottomRight, "MultiBarBottomRightButton" },
    }
    local nextRowY = 24 + rowStep
    for _, data in ipairs(bottom) do
        local bar, prefix = unpack(data)
        if bar then
            -- These rows are part of the central stack.  MainMenuBar is the
            -- frame Blizzard slides for vehicle transitions, including combat.
            if MainMenuBar and bar:GetParent() ~= MainMenuBar then
                Save(bar)
                bar:SetParent(MainMenuBar)
            end
            Place(bar, "BOTTOM", MainMenuBar or UIParent, "BOTTOM", 0, nextRowY + shift)
            bar:SetScale(1)
            bar:SetSize(12 * SIZE + 11 * spacing, SIZE)
            if bar == MultiBarBottomRight then bar:EnableMouse(false) end
            for i = 1, 12 do
                Place(_G[prefix .. i], "BOTTOMLEFT", bar, "BOTTOMLEFT", (i-1)*rowStep, 0)
            end
            -- MultiActionBar_Update owns visibility and the secure action pages.
            -- IsShown ignores a hidden parent; alpha fades must not collapse a row.
            if bar:IsShown() then nextRowY = nextRowY + rowStep end
        end
    end
    if key == "dragon" then module:LayoutPresetSidePanels(self) end
    if key == "free" then
        for _, data in ipairs({
            { MultiBarRight, "MultiBarRightButton", -5 },
            { MultiBarLeft, "MultiBarLeftButton", -5 - SIZE - spacing },
        }) do
            local bar, prefix, x = unpack(data)
            if bar then
                local holder = bar
                if bar == MultiBarRight then
                    -- FrameXML slides this frame using BOTTOMRIGHT (0,98). A RIGHT
                    -- anchor would survive SetPoint and conflict during combat.
                    -- Keep the native animation frame at its resting anchor; move
                    -- only our child holder, which inherits the native slide.
                    Place(bar, "BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 98)
                    self.rightHolder = self.rightHolder or CreateFrame("Frame",
                        prefix .. "RightBar", bar)
                    holder = self.rightHolder
                    Place(holder, module:GetSidePanelLayoutPoint(x))
                    holder:SetFrameLevel(bar:GetFrameLevel())
                    holder:EnableMouse(true)
                    holder:Show()
                    bar:EnableMouse(false)
                else
                    Place(bar, module:GetSidePanelLayoutPoint(x))
                end
                bar:SetScale(1)
                holder:SetSize(SIZE, 12 * SIZE + 11 * spacing)
                for i = 1, 12 do
                    local button = _G[prefix .. i]
                    -- Keep the native parent/actionpage used by secure clicks.
                    Place(button, "TOPLEFT", holder, "TOPLEFT", 0, -(i-1)*rowStep)
                end
            end
        end
    end
    -- The shared spacing controls both buttons and the gap above the top row.
    self.petHolder = self.petHolder or CreateFrame("Frame", prefix .. "PetBar", UIParent, "SecureHandlerStateTemplate")
    self.petHolder:SetSize(10 * 30 + 9 * spacing, 30)
    local forms = GetNumShapeshiftForms and GetNumShapeshiftForms() or 0
    local stackHalfWidth = (12 * SIZE + 11 * spacing) / 2
    local auxiliaryY = nextRowY + shift
    -- Anchor above the occupied stack, never to an optional (possibly hidden) row.
    local petX, petY = Framework:PetRow(-stackHalfWidth, stackHalfWidth, self.petHolder:GetWidth(),
        forms, auxiliaryY, 30, spacing, 1)
    Place(self.petHolder, "BOTTOMLEFT", MainMenuBar or UIParent, "BOTTOM", petX, petY)
    for i = 1, 10 do
        local button = _G["PetActionButton" .. i]
        if button then
            Save(button)
            button:SetParent(self.petHolder)
            Place(button, "BOTTOMLEFT", self.petHolder, "BOTTOMLEFT", (i-1)*(30 + spacing), 0)
            self.petHolder:SetAttribute("addchild", button)
        end
    end
    -- DragonUI's stance position with Blizzard's native 30px button size.
    self.stanceHolder = self.stanceHolder or CreateFrame("Frame", prefix .. "StanceBar",
        MainMenuBar or UIParent, "SecureHandlerStateTemplate")
    self.stanceHolder:SetSize(math.max(1, forms)*30 + math.max(0, forms-1)*spacing, 30)
    Place(self.stanceHolder, "BOTTOMLEFT", MainMenuBar or UIParent, "BOTTOM", -stackHalfWidth, auxiliaryY)
    Framework:LayoutTotemBar(self, MainMenuBar or UIParent, -stackHalfWidth, auxiliaryY)
    -- FrameXML anchors the first button back to this frame when there is one
    -- form.  Match its (+12,+3) anchor to our button's (0,0) position.
    if ShapeshiftBarFrame then
        Place(ShapeshiftBarFrame, "BOTTOMLEFT", self.stanceHolder, "BOTTOMLEFT", -12, -3)
    end
    for i = 1, (NUM_SHAPESHIFT_SLOTS or 10) do
        local button = _G["ShapeshiftButton" .. i]
        if button then
            Save(button)
            button:SetParent(self.stanceHolder)
            Place(button, "BOTTOMLEFT", self.stanceHolder, "BOTTOMLEFT", (i-1)*(30 + spacing), 0)
        end
    end
    self:LayoutBagsAndMicroMenu()
    if self.vehicleExit then
        Place(self.vehicleExit, "BOTTOM", MainMenuBar or UIParent, "BOTTOM", -stackHalfWidth + 3, auxiliaryY)
    end
    Place(self.xp, "BOTTOM", MainMenuBar or UIParent, "BOTTOM", 1, 7)
    Place(self.rep, "BOTTOM", MainMenuBar or UIParent, "BOTTOM", 1, XpAvailable() and 23 or 7)
    Framework:LayoutPageControls(ActionBarUpButton, ActionBarDownButton, MainMenuBarPageNumber,
        holder, -30, 8, "TOPLEFT", Place)
    for _, region in ipairs({ ActionBarUpButton, ActionBarDownButton, MainMenuBarPageNumber }) do
        if region then Save(region); region:SetParent(holder) end
    end
    self:ApplyArt()
    self:UpdateBars()
    self:UpdatePetAndStance()
    Framework:EnablePet(self, self.petHolder)
    self.runtime:FinishLayout()
end

function style:LayoutBagsAndMicroMenu()
    Framework:LayoutAuxiliary(module, self, Save)
end

-- FrameXML moves the micro buttons back to MainMenuBarArtFrame when vehicle
-- art closes.  Restore this anchor immediately, as the BFA layout does; a
-- full protected-bar layout may have to wait until combat ends.
function style:PositionPlayerMicroMenu()
    return Framework:PositionAuxiliaryMicroMenu(module, self.auxiliaryLayout)
end

-- Free panels position the original end caps independently. Cosmetic refreshes
-- (including Alt and experience updates) must leave their visibility intact.
local function HideFixedGryphons()
    if key == "free" then return end
    if MainMenuBarLeftEndCap then MainMenuBarLeftEndCap:SetAlpha(0) end
    if MainMenuBarRightEndCap then MainMenuBarRightEndCap:SetAlpha(0) end
end

function style:ApplyArt()
    if not self.active then return end
    -- Bag and micro buttons are children of this frame in FrameXML.  Keep it
    -- visible and suppress only the decorative textures below.
    if MainMenuBarArtFrame then
        if MainMenuBarArtFrame.SetScript then MainMenuBarArtFrame:SetScript("OnShow", nil) end
        MainMenuBarArtFrame:SetAlpha(1)
        MainMenuBarArtFrame:Show()
    end
    HideFixedGryphons()
    for _, name in ipairs(STOCK_ART) do
        local region = _G[name]
        if region then region:SetAlpha(0) end
    end
    -- ShapeshiftBar_Update() explicitly shows the middle piece again.  Clear
    -- the stock art itself so its BORDER layer cannot flash under our moved
    -- stance buttons during vehicle transitions.
    for _, name in ipairs(STANCE_ART) do
        local texture = _G[name]
        if texture then texture:SetTexture(nil) end
    end
    -- The stance buttons were moved out of this stock frame.  FrameXML may
    -- show its empty decorative frame again while switching vehicle art.
    if ShapeshiftBarFrame then ShapeshiftBarFrame:SetAlpha(0) end
    if MainMenuBarMaxLevelBar then MainMenuBarMaxLevelBar:EnableMouse(false) end
    if MainMenuExpBar then MainMenuExpBar:SetAlpha(0) end
    if ReputationWatchBar then ReputationWatchBar:SetAlpha(0) end
    -- These invisible native bars remain available to the visibility service,
    -- but only our visible replacements may receive mouse input.
    for _, name in ipairs({"MainMenuExpBar", "ReputationWatchBar", "ReputationWatchStatusBar", "ExhaustionTick"}) do
        local bar = _G[name]
        if bar then Save(bar); SetBarMouseEnabled(bar, false) end
    end
    for _, name in ipairs({ "ExhaustionTick", "ExhaustionLevelFillBar",
        "MainMenuBarExpText", "ReputationWatchBarText" }) do
        local frame = _G[name]
        if frame then frame:Hide() end
    end
end

function style:InstallMethods()
    if self.methodsInstalled then return end
    self.methodsInstalled = true
    for _, name in ipairs({"SetExpBarAlpha", "SetRepBarAlpha", "UpdateBarsLayout", "ApplyAppearanceSettings",
        "UpdateExhaustionTick",
        "ShowElementsOnAlt", "HideElementsOnAltRelease", "ShowReputationBar", "HideReputationBar"}) do
        self.methods[name] = module[name]
    end
    module.SetExpBarAlpha = function(m, alpha)
        style.methods.SetExpBarAlpha(m, alpha)
        if style.active then style.xpAlpha = alpha; SetBarAlpha(style.xp, alpha); MainMenuExpBar:SetAlpha(0) end
    end
    module.SetRepBarAlpha = function(m, alpha)
        style.methods.SetRepBarAlpha(m, alpha)
        if style.active then style.repAlpha = alpha; SetBarAlpha(style.rep, alpha); ReputationWatchBar:SetAlpha(0) end
    end
    module.UpdateBarsLayout = function(m, reason)
        if style.active then
            if reason == "UpdateExperienceBar" then style.xpAlpha = nil end
            if reason == "UpdateReputationBar" then style.repAlpha = nil end
            style:Layout()
        else style.methods.UpdateBarsLayout(m, reason) end
    end
    module.ApplyAppearanceSettings = function(m, ...)
        style.methods.ApplyAppearanceSettings(m, ...)
        if style.active then style:ApplyArt(); style:UpdateBars() end
    end
    module.UpdateExhaustionTick = function(m, ...)
        style.methods.UpdateExhaustionTick(m, ...)
        if style.active then style:ApplyArt(); style:UpdateBars() end
    end
    module.ShowElementsOnAlt = function(m, ...)
        style.methods.ShowElementsOnAlt(m, ...)
        if style.active then
            if module:GetAppearanceSetting("showExperienceBarOnAlt", false) then style.xpAlpha = 1 end
            if module:GetAppearanceSetting("showReputationBarOnAlt", false) then style.repAlpha = 1 end
            style:UpdateBars()
            style:ApplyArt()
        end
    end
    module.HideElementsOnAltRelease = function(m, ...)
        style.methods.HideElementsOnAltRelease(m, ...)
        if style.active then
            style.xpAlpha, style.repAlpha = nil, nil
            style:UpdateBars()
            style:ApplyArt()
        end
    end
    module.ShowReputationBar = function(m, ...)
        style.methods.ShowReputationBar(m, ...)
        if style.active then
            style.repAlpha = ReputationWatchBar and ReputationWatchBar:GetAlpha() or nil
            style:UpdateBars()
            style:ApplyArt()
        end
    end
    module.HideReputationBar = function(m, ...)
        style.methods.HideReputationBar(m, ...)
        if style.active then
            style.repAlpha = nil
            style:UpdateBars()
            style:ApplyArt()
        end
    end
end

function style:Enable()
    if self.active or InCombatLockdown() then return end
    -- DragonUI's noop.lua removes these bars from Blizzard's frame-position
    -- manager.  Otherwise a pet-bar visibility change moves BottomLeft.
    if UIPARENT_MANAGED_FRAME_POSITIONS then
        self.managedPositions = self.managedPositions or {}
        for _, name in ipairs(self.managedBars) do
            self.managedPositions[name] = UIPARENT_MANAGED_FRAME_POSITIONS[name]
            UIPARENT_MANAGED_FRAME_POSITIONS[name] = nil
        end
    end
    self:CreateBars()
    self:CreateVehicleExit()
    self.holder = self.holder or CreateFrame("Frame", prefix .. "MainBar",
        MainMenuBar or UIParent, "SecureHandlerStateTemplate")
    self.holder:SetSize(513, 42)
    self.holder:SetScale(1)
    self.holder:SetFrameLevel(50)
    self.holder:EnableMouse(false)
    self.holder:Show()
    if self.stanceHolder then self.stanceHolder:Show() end
    self.artFrameOnShow = MainMenuBarArtFrame and MainMenuBarArtFrame.GetScript
        and MainMenuBarArtFrame:GetScript("OnShow") or nil
    self:InstallMethods()
    self.active = true
    self:ApplyPageArrowArt()
    if RegisterStateDriver and self.vehicleExit then
        RegisterStateDriver(self.vehicleExit, "visibility",
            "[vehicleui] hide; [target=vehicle,exists] show; hide")
    end
    self.stanceArtTextures = {}
    for _, name in ipairs(STANCE_ART) do
        local texture = _G[name]
        if texture then self.stanceArtTextures[name] = texture:GetTexture() end
    end
    Save(MainMenuBarLeftEndCap)
    Save(MainMenuBarRightEndCap)
    for _, name in ipairs(STOCK_ART) do Save(_G[name]) end
    for _, name in ipairs({ "MainMenuBarArtFrame", "MainMenuExpBar", "ReputationWatchBar",
        "ShapeshiftBarFrame",
        "ExhaustionTick", "ExhaustionLevelFillBar", "MainMenuBarExpText",
        "ReputationWatchBarText" }) do Save(_G[name]) end
    -- Both stock containers span the original 1024-wide strip. Keep the
    -- native button parents visible, but let empty space pass mouse input.
    -- Only snapshot mouse input on MainMenuBar: Blizzard owns its geometry.
    self.restoreMainMouse = MainMenuBar and MainMenuBar.IsMouseEnabled and MainMenuBar:IsMouseEnabled()
    if self.restoreMainMouse then SetBarMouseEnabled(MainMenuBar, false) end
    if MainMenuBarArtFrame and MainMenuBarArtFrame.IsMouseEnabled and MainMenuBarArtFrame:IsMouseEnabled() then
        SetBarMouseEnabled(MainMenuBarArtFrame, false)
    end
    self:Layout()
    self.runtime:Start()
    self:RefreshVehicleHotkeys()
    -- Keep stock Blizzard bars available to SarychUI's visibility controller,
    -- while the visible DragonUI bars follow the same alpha transitions.
    if MainMenuExpBar then MainMenuExpBar:SetAlpha(0) end
    if ReputationWatchBar then ReputationWatchBar:SetAlpha(0) end
    if MainMenuBarMaxLevelBar then MainMenuBarMaxLevelBar:SetAlpha(0) end
    HideFixedGryphons()
end

function style:Disable()
    if not self.active then return end
    if InCombatLockdown() then return end
    if key == "dragon" then module:RestorePresetSidePanels(self) end
    self.active = false
    self.runtime:Stop()
    if self.holder then self.holder:Hide() end
    Framework:DisablePet(self)
    Framework:RestoreTotemBar(self)
    if self.stanceHolder then self.stanceHolder:Hide() end
    if self.rightHolder then self.rightHolder:Hide() end
    if self.vehicleExit then
        if UnregisterStateDriver then UnregisterStateDriver(self.vehicleExit, "visibility") end
        self.vehicleExit:Hide()
    end
    if self.xp then self.xp:Hide() end
    if self.rep then self.rep:Hide() end
    self:RestorePageArrowArt()
    Restore()
    if self.restoreMainMouse then
        SetBarMouseEnabled(MainMenuBar, true)
        self.restoreMainMouse = nil
    end
    if self.stanceArtTextures then
        for _, name in ipairs(STANCE_ART) do
            local texture = _G[name]
            if texture then texture:SetTexture(self.stanceArtTextures[name]) end
        end
        self.stanceArtTextures = nil
    end
    if UIPARENT_MANAGED_FRAME_POSITIONS and self.managedPositions then
        for _, name in ipairs(self.managedBars) do
            UIPARENT_MANAGED_FRAME_POSITIONS[name] = self.managedPositions[name]
        end
        self.managedPositions = nil
    end
    if MainMenuBarArtFrame and MainMenuBarArtFrame.SetScript then
        MainMenuBarArtFrame:SetScript("OnShow", self.artFrameOnShow)
    end
    for name, method in pairs(self.methods) do module[name] = method end
    self.methodsInstalled = false
    self.xpAlpha, self.repAlpha = nil, nil
end

Framework:RegisterStyle(module, key, style, {
    layout = "Layout",
    immediateNativeLayout = true,
    refreshVehicleHotkeys = style.RefreshVehicleHotkeys,
    positionMicroMenu = style.PositionPlayerMicroMenu,
    events = {"PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "UPDATE_FACTION", "PLAYER_LEVEL_UP", "ACTIONBAR_PAGE_CHANGED"},
    layoutEvents = {PLAYER_LEVEL_UP=true, UPDATE_FACTION=true},
    onCVarUpdate = function(self, name)
        if name == "XP_BAR_TEXT" or name == "xpBarText" then self:UpdateBarTextVisibility() end
    end,
    onEvent = function(self, event)
        if event == "ACTIONBAR_PAGE_CHANGED" and MainMenuBarPageNumber then
            MainMenuBarPageNumber:SetText(GetActionBarPage())
        end
        self:UpdateBars()
        self:UpdatePetAndStance()
    end,
})
return style
end

module.DragonStyle = Framework:CreateCentralStyle("dragon")
