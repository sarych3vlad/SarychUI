local Framework = SarychUI.ActionBars
local PET_VISIBILITY = "[pet,novehicleui,nobonusbar:5] show; hide"

function Framework:GetSecondaryFrames(owner)
    local frames, seen = {}, {}
    local function add(frame, group)
        if frame and not seen[frame] then
            frames[#frames + 1] = {frame=frame, group=group}
            seen[frame] = true
        end
    end
    add(ShapeshiftBarFrame, "stance")
    add(PetActionBarFrame, "pet")
    local style = self:GetActiveStyle(owner)
    if style then
        add(style.stanceHolder, "stance")
        add(style._totemLayout and style._totemLayout.frame, "stance")
        add(style._petState and style._petState.frame, "pet")
    end
    return frames
end

function Framework:EnablePet(style, frame, native)
    if not frame or InCombatLockdown() then return end
    if style._petState then return end
    -- FrameXML reads showgrid on every hole, before the next protected
    -- button:Show(). Even restoring the old value from Lua taints that read.
    if native and (self:UsesNativeVehicleSwap() or not RegisterStateDriver or not UnregisterStateDriver) then return end
    local state = {frame=frame, native=native}
    style._petState = state
    if native then
        -- Keep the BFA row stationary during Blizzard slides, just as the
        -- stacked layout does. Only change parents/anchors outside combat.
        local row = style.petHolder or CreateFrame("Frame", nil, MainMenuBar, "SecureHandlerStateTemplate")
        style.petHolder = row
        state.frame, state.buttons = row, {}
        row:SetSize(frame:GetWidth(), frame:GetHeight())
        row:SetFrameStrata("LOW")
        row:SetPoint("TOPLEFT", frame, "TOPLEFT")
        for i = 1, (NUM_PET_ACTION_SLOTS or 10) do
            local button = _G["PetActionButton" .. i]
            if button then
                local point, relative, anchor, x, y = button:GetPoint()
                state.buttons[button] = {parent=button:GetParent(), point=point, relative=relative, anchor=anchor, x=x, y=y}
                button:SetParent(row)
                -- Stock buttons 2..10 are chained to the previous slot.
                if point and (not relative or relative == frame) then
                    button:ClearAllPoints()
                    button:SetPoint(point, row, anchor, x, y)
                end
            end
        end
        if SlidingActionBarTexture0 then
            SlidingActionBarTexture0:ClearAllPoints()
            SlidingActionBarTexture0:SetPoint("TOPLEFT", row, "TOPLEFT")
        end
    end
    if not self:UsesNativeVehicleSwap() and PetActionBarFrame and PetActionBarFrame.IsMouseEnabled and PetActionBarFrame:IsMouseEnabled() then
        state.restoreMouse = true
        PetActionBarFrame:EnableMouse(false)
    end
    if RegisterStateDriver and UnregisterStateDriver then
        RegisterStateDriver(state.frame, "visibility", PET_VISIBILITY)
        style.petDriverRegistered = true
    else
        self:RefreshPet(style)
    end
end

function Framework:RefreshPet(style)
    local state = style._petState
    if not state or style.petDriverRegistered or InCombatLockdown() then return end
    local hasPet = UnitExists("pet") and UnitIsVisible("pet")
    local inVehicle = UnitInVehicle and UnitInVehicle("player")
    local hasVehicleBar = SarychUI.Compat and SarychUI.Compat.HasVehicleActionBar()
    if hasPet or (inVehicle and hasVehicleBar) then state.frame:Show()
    else state.frame:Hide() end
end

function Framework:DisablePet(style)
    local state = style._petState
    if not state or InCombatLockdown() then return end
    if style.petDriverRegistered then
        UnregisterStateDriver(state.frame, "visibility")
        style.petDriverRegistered = false
    end
    if state.restoreMouse then PetActionBarFrame:EnableMouse(true) end
    if state.native then
        for button, original in pairs(state.buttons) do
            button:SetParent(original.parent)
            if original.point and (not original.relative or original.relative == PetActionBarFrame) then
                button:ClearAllPoints()
                button:SetPoint(original.point, original.relative or original.parent, original.anchor, original.x, original.y)
            end
        end
        if SlidingActionBarTexture0 then
            SlidingActionBarTexture0:ClearAllPoints()
            SlidingActionBarTexture0:SetPoint("TOPLEFT", PetActionBarFrame, "TOPLEFT")
        end
    end
    style._petState = nil
    state.frame:Hide()
end
