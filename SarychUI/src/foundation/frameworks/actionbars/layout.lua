local Framework = SarychUI.ActionBars

local PAGE_ARROW_MEDIA = "Interface\\AddOns\\SarychUI\\media\\mainmenubar\\central_multilevel\\uiactionbar2x_"
local PAGE_ARROW_COORDS = {
    up = { Normal = {359, 393, 833, 861}, Pushed = {453, 487, 679, 707}, Highlight = {453, 487, 709, 737} },
    down = { Normal = {463, 497, 605, 633}, Pushed = {463, 497, 545, 573}, Highlight = {463, 497, 575, 603} },
}

-- Shared by live central/free panels and their settings previews, even before
-- a style adapter is constructed. DragonUI's 512x1024 atlas, shown at 14x12.
function Framework:PaintPageArrow(texture, direction, state)
    local coords = PAGE_ARROW_COORDS[direction][state or "Normal"]
    texture:SetTexture(PAGE_ARROW_MEDIA)
    texture:SetTexCoord(coords[1] / 512, coords[2] / 512, coords[3] / 1024, coords[4] / 1024)
    texture:SetSize(14, 12)
end

local function PlacePageControl(region, point, relative, relativePoint, x, y)
    region:ClearAllPoints()
    region:SetPoint(point, relative, relativePoint, x, y)
end

-- Central multilevel page controls: 32x32 buttons, 22px between arrows,
-- and the native page number anchored to the lower button. Callers may
-- supply their placement wrapper to preserve native-frame restore state.
function Framework:LayoutPageControls(up, down, number, holder, x, y, relativePoint, place)
    place = place or PlacePageControl
    relativePoint = relativePoint or "TOPLEFT"
    if up then place(up, "TOPLEFT", holder, relativePoint, x, y) end
    if down then place(down, "TOPLEFT", holder, relativePoint, x, y - 22) end
    if number and down then place(number, "CENTER", down, "CENTER", -1, 12) end
end

-- Screen coordinates at rest, carried by FrameXML's player/vehicle slide.
-- Custom positions must never cancel the transient animation offset.
function Framework:GetPlayerBarAnchor()
    if not MainMenuBar then return UIParent end
    local anchor = self.playerBarAnchor
    if not anchor then
        if InCombatLockdown() then return end
        anchor = CreateFrame("Frame", "SarychUI_PlayerBarAnchor", MainMenuBar)
        anchor:SetPoint("BOTTOM", MainMenuBar, "BOTTOM", 0, 0)
        anchor:EnableMouse(false)
        self.playerBarAnchor = anchor
    end
    if not InCombatLockdown() then
        local scale = UIParent:GetEffectiveScale() / MainMenuBar:GetEffectiveScale()
        if anchor:GetScale() ~= scale then anchor:SetScale(scale) end
        local width, height = UIParent:GetWidth(), UIParent:GetHeight()
        if anchor:GetWidth() ~= width or anchor:GetHeight() ~= height then anchor:SetSize(width, height) end
    end
    return anchor
end

-- Side bars use FrameXML's horizontal ActionBar_Slide, not MenuBar_Slide.
-- MainMenuBar supplies visibility only; the explicit anchor follows the right
-- bar even when panel 3 itself is disabled in the free layout.
function Framework:GetSideBarAnchor()
    if not MultiBarRight or not MainMenuBar then return UIParent end
    local anchor = self.sideBarAnchor
    if not anchor then
        if InCombatLockdown() then return end
        anchor = CreateFrame("Frame", "SarychUI_SideBarAnchor", MainMenuBar)
        anchor:SetPoint("BOTTOMRIGHT", MultiBarRight, "BOTTOMRIGHT", 0, -98)
        anchor:EnableMouse(false)
        self.sideBarAnchor = anchor
    end
    if not InCombatLockdown() then
        anchor:SetScale(UIParent:GetEffectiveScale() / MainMenuBar:GetEffectiveScale())
        anchor:SetSize(UIParent:GetWidth(), UIParent:GetHeight())
    end
    return anchor
end

-- BFA and central layouts share this tray geometry, independently of artwork.
-- New styles can reuse it or supply another preset to the same helpers.
Framework.AuxiliaryLayouts = {
    bottomRight = {
        rightInset = 6, bottom = 46, bagScale = 0.95,
        firstBag = { point = "BOTTOMLEFT", relativePoint = "BOTTOM", x = -55.7, y = 0 },
        bagOffsets = { -33.5, -67, -101 },
        microX = -233, microY = -62.9,
        microSpacing = -3,
    },
}

local function ScreenWidth()
    return (GetScreenWidth and GetScreenWidth()) or (UIParent and UIParent:GetWidth()) or 1024
end

function Framework:GetAuxiliaryDefaultPoint(group, preset)
    local x, y = ScreenWidth()/2 - preset.rightInset, preset.bottom
    if group == "micro" then
        local backpack = MainMenuBarBackpackButton
        return "BOTTOMLEFT", MainMenuBar or UIParent, "BOTTOM",
            x - backpack:GetWidth()/2 + preset.microX, y + backpack:GetHeight()/2 + preset.microY
    end
    return "BOTTOMRIGHT", MainMenuBar or UIParent, "BOTTOM", x, y
end

function Framework:LayoutBagSlots(owner, preset, extraGap)
    local delta = (extraGap or 0) / preset.bagScale
    local firstBag = CharacterBag0Slot
    if MainMenuBarBackpackButton and firstBag then
        local anchor = preset.firstBag
        firstBag:ClearAllPoints()
        firstBag:SetPoint(owner:GetBackpackSlotPoint(firstBag, anchor.point, anchor.relativePoint, anchor.x - delta, anchor.y))
    end
    if firstBag then
        for index, x in ipairs(preset.bagOffsets) do
            local bag = _G["CharacterBag" .. index .. "Slot"]
            if bag then
                bag:ClearAllPoints()
                bag:SetPoint("CENTER", firstBag, "CENTER", x - index * delta, 0)
            end
        end
    end
end

-- FrameXML also needs this small restore after vehicle art closes, when a full
-- bar layout may still be blocked. Only touch the micro root if it is safe.
function Framework:PositionAuxiliaryMicroMenu(owner, preset)
    local micro, backpack = CharacterMicroButton, MainMenuBarBackpackButton
    if not micro or not backpack then return false end
    if InCombatLockdown() and micro.IsProtected and micro:IsProtected() then return false end
    owner:SetAuxiliaryLayoutPoint("micro", micro, self:GetAuxiliaryDefaultPoint("micro", preset))
    return true
end

function Framework:LayoutAuxiliary(owner, style, save)
    if not style.active or InCombatLockdown() or self:VehicleLayoutBlocked() then return end
    local preset = style.auxiliaryLayout
    -- Capture original scales before either the preset or user scaling changes
    -- them. Styles that restore native frames can provide their snapshot hook.
    for index = 0, 3 do
        local bag = _G["CharacterBag" .. index .. "Slot"]
        if bag then
            if save then save(bag) end
            bag:SetScale(preset.bagScale)
        end
    end
    local backpack, firstBag = MainMenuBarBackpackButton, CharacterBag0Slot
    if save then
        if backpack then save(backpack) end
        if CharacterMicroButton then save(CharacterMicroButton) end
    end
    if owner.ApplyAuxiliaryGroupScales then owner:ApplyAuxiliaryGroupScales() end
    if backpack then
        owner:SetAuxiliaryLayoutPoint("bags", backpack, self:GetAuxiliaryDefaultPoint("bags", preset))
    end
    self:LayoutBagSlots(owner, preset)
    self:PositionAuxiliaryMicroMenu(owner, preset)
end

function Framework:HasTotemBar()
    return HasMultiCastActionBar and HasMultiCastActionBar()
end

function Framework:HasClassBar()
    return (GetNumShapeshiftForms and GetNumShapeshiftForms() or 0) > 0
        or self:HasTotemBar()
end

-- Keep FrameXML's totem buttons, pages, flyouts and slide animation intact.
-- The caller supplies the same row origin it uses for stance buttons.
function Framework:LayoutTotemBar(style, parent, left, bottom)
    local frame = MultiCastActionBarFrame
    if not frame or not parent or InCombatLockdown() then return end
    if not style._totemLayout then
        local state = {frame=frame, parent=frame:GetParent(), points={},
            x=MULTICASTACTIONBAR_XPOS, y=MULTICASTACTIONBAR_YPOS, managed={}}
        for i = 1, frame:GetNumPoints() do state.points[i] = {frame:GetPoint(i)} end
        if UIPARENT_MANAGED_FRAME_POSITIONS then
            for _, name in ipairs({"MultiCastActionBarFrame", "MULTICASTACTIONBAR_YPOS"}) do
                state.managed[name] = UIPARENT_MANAGED_FRAME_POSITIONS[name]
                UIPARENT_MANAGED_FRAME_POSITIONS[name] = nil
            end
        end
        style._totemLayout = state
    end
    if frame:GetParent() ~= parent then frame:SetParent(parent) end
    -- The first visible native button has a (+3,+3) inset. Native slides use
    -- BOTTOMLEFT -> parent's TOPLEFT, so convert the row's bottom-centre origin.
    MULTICASTACTIONBAR_XPOS = parent:GetWidth() / 2 + left - 3
    MULTICASTACTIONBAR_YPOS = bottom - parent:GetHeight() - 3
    frame:ClearAllPoints()
    frame:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", MULTICASTACTIONBAR_XPOS, MULTICASTACTIONBAR_YPOS)
end

function Framework:RestoreTotemBar(style)
    local state = style._totemLayout
    if not state or InCombatLockdown() then return end
    local frame = state.frame
    frame:SetParent(state.parent)
    frame:ClearAllPoints()
    for _, point in ipairs(state.points) do frame:SetPoint(unpack(point)) end
    MULTICASTACTIONBAR_XPOS, MULTICASTACTIONBAR_YPOS = state.x, state.y
    if UIPARENT_MANAGED_FRAME_POSITIONS then
        for _, name in ipairs({"MultiCastActionBarFrame", "MULTICASTACTIONBAR_YPOS"}) do
            UIPARENT_MANAGED_FRAME_POSITIONS[name] = state.managed[name]
        end
    end
    style._totemLayout = nil
end

-- Shared policy: beside stances, align right; otherwise centre the pet row.
-- Coordinates and dimensions belong to the consuming layout.
function Framework:PetLeft(left, right, width, forms, centerOffset)
    if forms > 0 then return right - width end
    return (left + right - width) / 2 + (centerOffset or 0)
end

-- Reserve the row even while the pet is absent, ready for a secure combat summon.
function Framework:PetRow(left, right, width, forms, bottom, height, gap, centerOffset)
    if self:HasTotemBar() then return left, bottom + height + gap end
    return self:PetLeft(left, right, width, forms, centerOffset), bottom
end

local function NativeRowY(position)
    if not position or type(position.baseY) ~= "number" then return end
    local y = position.baseY + (position.yOffset or 0)
    if not Framework:InVehicle() then
        if MultiBarBottomLeft and MultiBarBottomLeft:IsShown() then y = y + (position.bottomLeft or 0) end
        if ReputationWatchBar and ReputationWatchBar:IsShown() and MainMenuExpBar and MainMenuExpBar:IsShown() then
            y = y + (position.reputation or 0)
        end
        if MainMenuBarMaxLevelBar and MainMenuBarMaxLevelBar:IsShown() then y = y + (position.maxLevel or 0) end
    end
    return y
end

function Framework:ComputePetPosition(style)
    if not style.active or not MainMenuBar or not PetActionBarFrame then return end
    local x, y = PETACTIONBAR_XPOS, PETACTIONBAR_YPOS
    local position = UIPARENT_MANAGED_FRAME_POSITIONS and UIPARENT_MANAGED_FRAME_POSITIONS.PETACTIONBAR_YPOS
    if position and type(position.baseY) == "number" then
        -- Pets are beside stances, so ignore the stock extra row named
        -- justBottomRightAndShapeshift. Rebuild Y instead of subtracting twice.
        y = NativeRowY(position)
    end
    if not ActionButton1 or not ActionButton12 or not PetActionButton1 or not PetActionButton10 then return x, y end
    local left, right = ActionButton1:GetLeft(), ActionButton12:GetRight()
    local petLeft, petRight = PetActionButton1:GetLeft(), PetActionButton10:GetRight()
    local barLeft, frameLeft = MainMenuBar:GetLeft(), PetActionBarFrame:GetLeft()
    if not left or not right or not petLeft or not petRight or not barLeft or not frameLeft then return x, y end
    left = left * ActionButton1:GetEffectiveScale()
    right = right * ActionButton12:GetEffectiveScale()
    petLeft = petLeft * PetActionButton1:GetEffectiveScale()
    petRight = petRight * PetActionButton10:GetEffectiveScale()
    local petScale = PetActionBarFrame:GetEffectiveScale()
    local inset = petLeft - frameLeft * petScale
    if self:HasTotemBar() and MultiCastActionBarFrame then
        -- Use the resting native anchor, not the transient position during a slide.
        local totemScale = MultiCastActionBarFrame:GetEffectiveScale()
        local mainScale = MainMenuBar:GetEffectiveScale()
        local totemY = NativeRowY(UIPARENT_MANAGED_FRAME_POSITIONS
            and UIPARENT_MANAGED_FRAME_POSITIONS.MULTICASTACTIONBAR_YPOS) or MULTICASTACTIONBAR_YPOS or 0
        local totemLeft = barLeft * mainScale + ((MULTICASTACTIONBAR_XPOS or 30) + 3) * totemScale
        local totemBottom = MainMenuBar:GetHeight() * mainScale + (totemY + 3) * totemScale
        local targetLeft, targetBottom = self:PetRow(totemLeft, right, petRight - petLeft,
            0, totemBottom, 30 * totemScale, 6 * totemScale)
        local _, buttonY = PetActionButton1:GetCenter()
        local _, frameY = PetActionBarFrame:GetCenter()
        local bottomInset = (buttonY - PetActionButton1:GetHeight()/2) * PetActionButton1:GetEffectiveScale()
            - (frameY - PetActionBarFrame:GetHeight()/2) * petScale
        x = (targetLeft - barLeft * mainScale - inset) / petScale
        y = (targetBottom - bottomInset) / petScale + PetActionBarFrame:GetHeight()
    else
        local forms = self:HasClassBar() and 1 or 0
        local targetLeft = self:PetLeft(left, right, petRight - petLeft, forms)
        x = (targetLeft - barLeft * MainMenuBar:GetEffectiveScale() - inset) / petScale
    end
    return x, y
end

function Framework:UpdateNativePetPosition(style)
    local x, y = self:ComputePetPosition(style)
    -- Stock combat slides read these globals. Keep custom offsets local
    -- when the shared AnimationSystem is also swapping Player/Pet.
    if not self:UsesNativeVehicleSwap() then
        if x ~= nil and x ~= PETACTIONBAR_XPOS then PETACTIONBAR_XPOS = x end
        if y ~= nil and y ~= PETACTIONBAR_YPOS then PETACTIONBAR_YPOS = y end
    end
    return x, y
end
