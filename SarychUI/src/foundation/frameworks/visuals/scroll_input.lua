-- Stock 3.3.5 ScrollFrames clip artwork, not every descendant's mouse rect.
-- Preserve each control's own hit insets and intersect them with all containing
-- scroll viewports. Never enable a disabled control or change its callbacks.
local SUI = SarychUI
local Input = { records = setmetatable({}, { __mode = "k" }) }
SUI.ScrollInput = Input
local function Same(a, b)
    if not a or not b then return false end
    for i = 1, 4 do if math.abs((a[i] or 0) - (b[i] or 0)) > 0.01 then return false end end
    return true
end
local function Rect(frame)
    local l, r, t, b = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    if not l or not r or not t or not b then return end
    local scale = frame:GetEffectiveScale() or 1
    return l * scale, r * scale, t * scale, b * scale, scale
end
function Input:Restore(frame, forget)
    local record = self.records[frame]
    if not record then return end
    if record.last and Same({frame:GetHitRectInsets()}, record.last) then
        frame:SetHitRectInsets(unpack(record.base))
    end
    record.last = nil
    if forget then self.records[frame] = nil end
end
function Input:Apply(frame)
    local record = self.records[frame]
    if not record then return end
    local current = {frame:GetHitRectInsets()}
    if not record.last or not Same(current, record.last) then
        record.base = {current[1] or 0, current[2] or 0, current[3] or 0, current[4] or 0}
    end
    local l, r, t, b, scale = Rect(frame)
    if not l then return end
    local left, right, top, bottom = unpack(record.base)
    local branch = frame
    local parent = branch:GetParent()
    while parent do
        -- Only the ScrollChild subtree is clipped, not decorations attached
        -- directly to a ScrollFrame (nor dropdowns parented to UIParent).
        if parent:GetObjectType() == "ScrollFrame" and parent:GetScrollChild() == branch then
            local vl, vr, vt, vb = Rect(parent)
            if vl then
                left, right = math.max(left, (vl-l)/scale), math.max(right, (r-vr)/scale)
                top, bottom = math.max(top, (t-vt)/scale), math.max(bottom, (vb-b)/scale)
            end
        end
        branch, parent = parent, parent:GetParent()
    end
    local insets = {left, right, top, bottom}
    if not Same(current, insets) then frame:SetHitRectInsets(unpack(insets)) end
    record.last = insets
end
function Input:Attach(scroll, pool)
    if scroll._suiClipScrollInput then return scroll._suiClipScrollInput end
    local last, dirty, pending = nil, true, false
    local Update
    local function Schedule()
        dirty = true
        if pool and pool.After and not pending then
            pending = true
            pool:After(scroll, "scroll-input", 1, function()
                pending = false
                Update(true)
            end)
        end
    end
    local function Visit(frame)
        if frame.SetHitRectInsets and frame.GetHitRectInsets
            and ((frame.IsMouseEnabled and frame:IsMouseEnabled())
                or (frame.IsMouseWheelEnabled and frame:IsMouseWheelEnabled()) or Input.records[frame]) then
            if not Input.records[frame] then
                Input.records[frame] = {base = {frame:GetHitRectInsets()}}
                frame:HookScript("OnSizeChanged", function(self) Input:Apply(self); Schedule() end)
                frame:HookScript("OnShow", function(self) Input:Apply(self); Schedule() end)
                frame:HookScript("OnHide", function(self) Input:Restore(self) end)
                if pool and pool.records[frame] then
                    pool:OnRelease(frame, function(self) Input:Restore(self, true) end)
                end
            end
            Input:Apply(frame)
        end
        for _, child in ipairs({frame:GetChildren()}) do Visit(child) end
    end
    Update = function(force)
        local child = scroll:GetScrollChild()
        local l, r, t, b = Rect(scroll)
        local offset = scroll:GetVerticalScroll() or 0
        if not force and not dirty and last and last.child == child and last.offset == offset
            and Same(last, {l, r, t, b}) then return end
        dirty = false
        last = {l, r, t, b, child = child, offset = offset}
        if child then Visit(child) end
    end
    local function Changed() Update(true); Schedule() end
    scroll:HookScript("OnVerticalScroll", Changed)
    scroll:HookScript("OnScrollRangeChanged", Changed)
    scroll:HookScript("OnSizeChanged", Changed)
    scroll._suiClipScrollInput = Update
    Schedule()
    return Update
end
