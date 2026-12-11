local module = SarychUI:GetModule("frame")
local positions = SarychUI.RelativePosition

module.secondaryPositionFrames = {
    { id = "targetTargetFrame", frame = "TargetFrameToT", parent = "TargetFrame",
      title = "ui.unit_frames.target_target", dragFlag = "showTargetTargetDragFrame" },
    { id = "focusTargetFrame", frame = "FocusFrameToT", parent = "FocusFrame",
      title = "ui.unit_frames.focus_target", dragFlag = "showFocusTargetDragFrame" },
}

local function DB()
    return SarychUI:GetModuleProfile("frame")
end

local function NativeAnchor(def)
    -- TargetofTargetFrameTemplate and FocusFrame_SetSmallSize in FrameXML.
    local small = def.parent == "FocusFrame" and FocusFrame and FocusFrame.smallSize
    return { "BOTTOMRIGHT", _G[def.parent], "BOTTOMRIGHT", small and -13 or -35, small and -17 or -10 }
end

function module:ApplySecondaryFrameScale(reset)
    if InCombatLockdown() then
        self._pendingFrameScale = true
        return
    end
    self._secondaryScaleOriginal = self._secondaryScaleOriginal or {}
    for _, def in ipairs(self.secondaryPositionFrames) do
        local frame, parent = _G[def.frame], _G[def.parent]
        if frame and parent then
            local original = self._secondaryScaleOriginal[frame]
            local small = def.parent == "FocusFrame" and parent.smallSize and true or false
            if original and original.small ~= small then
                -- FrameXML changes the target-of-focus scale with focus size.
                original.scale, original.small = small and 1.333 or 1, small
            end
            if not reset and self._secondaryPositionsActive and DB().enabled and self:IsFrameScaleEnabled(def.id) then
                if not original then
                    original = { scale = frame:GetScale(), small = small }
                    self._secondaryScaleOriginal[frame] = original
                end
                -- Like the pet frame, an independently scaled child compensates
                -- for its parent's scale instead of multiplying it a second time.
                local scale = self:GetFrameScaleValue(def.id)
                if frame:GetParent() == parent then scale = scale / parent:GetScale() end
                if frame:GetScale() ~= scale then frame:SetScale(scale) end
            elseif original then
                frame:SetScale(original.scale)
                self._secondaryScaleOriginal[frame] = nil
            end
        end
    end
end

function module:ApplySecondaryFramePositions(reset)
    if InCombatLockdown() then
        self._pendingSecondaryPositions = true
        return
    end
    self._pendingSecondaryPositions = nil
    local db = DB()
    local active = not reset and self._secondaryPositionsActive and db.enabled
    for _, def in ipairs(self.secondaryPositionFrames) do
        local enabled = active and self:IsFramePositionEnabled(def.id)
        positions:Apply(def.id, _G[def.frame], NativeAnchor(def),
            enabled and (db[def.id .. "X"] or 0) or 0,
            enabled and (db[def.id .. "Y"] or 0) or 0)
    end
end

function module:SetSecondaryFramePosition(frameId, x, y)
    for _, def in ipairs(self.secondaryPositionFrames) do
        if def.id == frameId then
            positions:Apply(def.id, _G[def.frame], NativeAnchor(def), x, y)
            return true
        end
    end
    return false
end

function module:RegisterSecondaryPositionFrames()
    self._secondaryPositionsActive = true
    for _, def in ipairs(self.secondaryPositionFrames) do
        local frame = _G[def.frame]
        if frame then
            positions:Register(def.id, frame, {
                title = def.title, moduleKey = "frame", getConfig = DB,
                xKey = def.id .. "X", yKey = def.id .. "Y",
                aKey = def.id .. "Point", rKey = def.id .. "RelativePoint",
                dragFlag = def.dragFlag, min = -2000, max = 2000,
                onApply = function() module:ApplySecondaryFramePositions() end,
            }, function() return NativeAnchor(def) end)
        end
    end
    if not self._secondaryPositionHooked then
        self._secondaryPositionHooked = true
        hooksecurefunc("FocusFrame_SetSmallSize", function()
            if module._secondaryPositionsActive and DB().enabled then
                if module.ApplyFrameScale then module:ApplyFrameScale() end
                module:ApplySecondaryFramePositions()
            end
        end)
    end
end

function module:ApplySecondaryPositionDragMode(disable)
    local db = DB()
    if disable then self._secondaryPositionsActive = false end
    if InCombatLockdown() then
        self._pendingSecondaryDrag = true
        return false
    end
    self._pendingSecondaryDrag = nil
    local active = not disable and self._secondaryPositionsActive and db.enabled
    local showGrid = false
    for _, def in ipairs(self.secondaryPositionFrames) do
        local enabled = active and self:IsFramePositionEnabled(def.id)
        local show = enabled and (db[def.dragFlag] == 1 or db.showPositionDragFrame == 1)
        SarychUI.DragMode:EnableEditMode(def.id, enabled, show, show)
        showGrid = showGrid or show
    end
    self:ApplySecondaryFramePositions(disable)
    return showGrid
end
