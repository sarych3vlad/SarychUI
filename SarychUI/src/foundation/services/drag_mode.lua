-- SarychUI Drag Mode Utility
-- Универсальная утилита для режима редактирования расположения фреймов
-- Предоставляет функциональность drag frame, сетку выравнивания и управление позицией

local DragMode = {}
local floor = math.floor

-- Хранилище зарегистрированных фреймов
local registeredFrames = {} -- [frameId] = {frame, settings, callbacks, ...}
local activeMovement
local StopSnapPreview

-- Includes the settle phase: optional UI work must wait until coordinates commit.
function DragMode:IsMoving()
    return activeMovement ~= nil
end

local function ReleaseMovement(data)
    data.previewAttachment = nil
    if StopSnapPreview then StopSnapPreview(data) end
    if activeMovement ~= data then return end
    activeMovement = nil
    local sui = SarychUI
    if sui and (sui._pendingOptionsRefresh or sui._pendingOptionsValueSync) then
        local core = sui.OptionsCore
        if core and core.ScheduleSmartRefresh then core:ScheduleSmartRefresh() end
    end
end

-- Screen-space offsets as if SetPoint(point, UIParent, point, x, y).
-- Used ONLY to measure drag delta (start vs end). After StartMoving WoW often
-- re-anchors to BOTTOMLEFT, so raw GetPoint must not be used for non-CENTER.
local function FramePointOffsets(frame, point)
	if not frame then
		return 0, 0
	end
	point = point or "CENTER"
	local left, right = frame:GetLeft(), frame:GetRight()
	local top, bottom = frame:GetTop(), frame:GetBottom()
	local pl, pr = UIParent:GetLeft(), UIParent:GetRight()
	local pt, pb = UIParent:GetTop(), UIParent:GetBottom()
	if left and right and top and bottom and pl and pr and pt and pb then
		-- GetLeft/Top use the region's scale; normalize to UIParent units.
		local parentScale = UIParent:GetEffectiveScale()
		local frameScale = frame:GetEffectiveScale()
		if parentScale and parentScale > 0 and frameScale then
			local ratio = frameScale / parentScale
			left, right, top, bottom = left * ratio, right * ratio, top * ratio, bottom * ratio
		end
		if point == "TOPRIGHT" then
			return right - pr, top - pt
		elseif point == "TOPLEFT" then
			return left - pl, top - pt
		elseif point == "BOTTOMRIGHT" then
			return right - pr, bottom - pb
		elseif point == "BOTTOMLEFT" then
			return left - pl, bottom - pb
		elseif point == "TOP" then
			return ((left + right) / 2) - ((pl + pr) / 2), top - pt
		elseif point == "BOTTOM" then
			return ((left + right) / 2) - ((pl + pr) / 2), bottom - pb
		elseif point == "LEFT" then
			return left - pl, ((top + bottom) / 2) - ((pt + pb) / 2)
		elseif point == "RIGHT" then
			return right - pr, ((top + bottom) / 2) - ((pt + pb) / 2)
		end
		-- CENTER (default)
		return ((left + right) / 2) - ((pl + pr) / 2), ((top + bottom) / 2) - ((pt + pb) / 2)
	end
	local _, _, _, xOfs, yOfs = frame:GetPoint(1)
	return xOfs or 0, yOfs or 0
end

-- Back-compat alias used by older call sites / comments.

-- Screen measurements above use UIParent units, while SetPoint offsets are
-- expressed in the moved frame's own effective scale.
local function ToFrameOffsets(frame, x, y)
    local parentScale = UIParent:GetEffectiveScale()
    local frameScale = frame and frame:GetEffectiveScale()
    if parentScale and frameScale and frameScale > 0 then
        local ratio = parentScale / frameScale
        return x * ratio, y * ratio
    end
    return x, y
end

--------------------------------------------------------------------
-- Сетка выравнивания (портирована из FrostAtomUI Core/Movers.lua):
-- линии шагом gridSize от центра экрана, 1 физический пиксель толщиной,
-- центральные линии рисуются всегда, остальные - по настройке.
--------------------------------------------------------------------
local GRID_COLOR = { 1, 1, 1, 0.12 }
local GRID_CENTER_COLOR = { 1, 0.4, 0.4, 0.4 }
local DRAG_BORDER_COLOR = { 0.2, 1.0, 0.35, 0.95 }
local CENTER_MARK_HIGHLIGHT = { 1, 0.85, 0.2, 1 }
local GRID_MARK_IDLE = { 0.45, 0.55, 0.6, 0.65 }
local snapPreview
local DRAG_LABEL_FONT = [[Interface\AddOns\SarychUI\media\fonts\Homespun.ttf]]
local GRID_SIZE_MIN, GRID_SIZE_MAX, GRID_SIZE_STEP, GRID_SIZE_DEFAULT = 8, 128, 4, 32

local alignmentGrid = nil
local gridVisible = false
local UpdateCenterMarker

local function GridDB()
    local p = SarychUI and SarychUI.db and SarychUI.db.profile
    return p and p.general
end

-- Толщина одного физического пикселя в координатах UIParent.
local function PixelSize()
    local _, physH = (GetCVar("gxResolution") or ""):match("^(%d+)x(%d+)")
    physH = tonumber(physH)
    local scale = UIParent:GetEffectiveScale()
    if not physH or physH <= 0 or not scale or scale <= 0 then
        return 1
    end
    return 768 / physH / scale
end

local function CreateAlignmentGrid()
    if alignmentGrid then return alignmentGrid end
    local grid = CreateFrame("Frame", nil, UIParent)
    alignmentGrid = grid
    grid:Hide()
    grid:SetAllPoints(UIParent)
    grid:SetFrameStrata("BACKGROUND")
    grid:SetFrameLevel(0)
    grid:SetToplevel(false)
    grid:EnableMouse(false)
    grid.lines = {}
    -- Перерисовать при смене масштаба / разрешения.
    grid:RegisterEvent("UI_SCALE_CHANGED")
    grid:RegisterEvent("DISPLAY_SIZE_CHANGED")
    grid:SetScript("OnEvent", function()
        if gridVisible then
            DragMode:UpdateGrid()
        end
    end)
    return grid
end

local function GridLine(index)
    local line = alignmentGrid.lines[index]
    if not line then
        line = alignmentGrid:CreateTexture(nil, "BACKGROUND")
        alignmentGrid.lines[index] = line
    end
    line:Show()
    return line
end

local function DrawGridLine(index, color, vertical, offset, px)
    local line = GridLine(index)
    line:SetTexture(unpack(color))
    line:ClearAllPoints()
    if vertical then
        line:SetWidth(px)
        line:SetPoint("TOP", alignmentGrid, "TOP", offset, 0)
        line:SetPoint("BOTTOM", alignmentGrid, "BOTTOM", offset, 0)
    else
        line:SetHeight(px)
        line:SetPoint("LEFT", alignmentGrid, "LEFT", 0, offset)
        line:SetPoint("RIGHT", alignmentGrid, "RIGHT", 0, offset)
    end
end

-- Шаг сетки (общий для всех drag-режимов), хранится в profile.general.gridSize.
function DragMode:GetGridSize()
    local db = GridDB()
    local size = tonumber(db and db.gridSize) or GRID_SIZE_DEFAULT
    if size < GRID_SIZE_MIN then size = GRID_SIZE_MIN end
    if size > GRID_SIZE_MAX then size = GRID_SIZE_MAX end
    return size
end

function DragMode:GetGridSizeRange()
    return GRID_SIZE_MIN, GRID_SIZE_MAX, GRID_SIZE_STEP
end

function DragMode:SetGridSize(size)
    local previous = self:GetGridSize()
    size = tonumber(size) or GRID_SIZE_DEFAULT
    size = floor(size / GRID_SIZE_STEP + 0.5) * GRID_SIZE_STEP
    if size < GRID_SIZE_MIN then size = GRID_SIZE_MIN end
    if size > GRID_SIZE_MAX then size = GRID_SIZE_MAX end
    local db = GridDB()
    if db then
        db.gridSize = size
    end
    if gridVisible then
        self:UpdateGrid()
        if size ~= previous then self:SnapVisibleFramesToGrid() end
    end
    return size
end

-- Готовый Ace-контрол "Шаг сетки" для вкладок настроек, где есть переключатель сетки.
function DragMode:GridStepOption(order, hiddenFn)
    return {
        type = "range",
        name = "Шаг сетки",
        desc = "Расстояние между линиями сетки выравнивания (общее для всех режимов перемещения).",
        order = order or 99,
        width = "full",
        min = GRID_SIZE_MIN, max = GRID_SIZE_MAX, step = GRID_SIZE_STEP,
        hidden = hiddenFn,
        get = function() return DragMode:GetGridSize() end,
        set = function(_, v) DragMode:SetGridSize(v) end,
    }
end

-- Перерисовать линии под текущий шаг и размер экрана.
function DragMode:UpdateGrid()
    if not alignmentGrid then
        CreateAlignmentGrid()
    end
    local size = self:GetGridSize()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    local px = PixelSize()
    local previous = alignmentGrid.layout
    if previous and previous.size == size and previous.width == width
        and previous.height == height and previous.px == px then return end
    alignmentGrid.layout = { size = size, width = width, height = height, px = px }
    local centerX, centerY = width / 2, height / 2
    local index = 0

    for offset = -floor(centerX / size) * size, centerX, size do
        index = index + 1
        DrawGridLine(index, GRID_COLOR, true, offset, px)
    end
    for offset = -floor(centerY / size) * size, centerY, size do
        index = index + 1
        DrawGridLine(index, GRID_COLOR, false, offset, px)
    end

    DrawGridLine(index + 1, GRID_CENTER_COLOR, true, 0, px)
    DrawGridLine(index + 2, GRID_CENTER_COLOR, false, 0, px)
    index = index + 2

    for i = index + 1, #alignmentGrid.lines do
        alignmentGrid.lines[i]:Hide()
    end
    for _, data in pairs(registeredFrames) do
        UpdateCenterMarker(data)
    end
end

-- Сохранение дефолтной позиции фрейма
local function SaveDefaultPosition(frameId, frame)
    local data = registeredFrames[frameId]
    if not data or data.defaultPosition then return end
    
    if frame then
        local point, relativeTo, relativePoint, xOfs, yOfs = frame:GetPoint()
        if point then
            data.defaultPosition = {
                point = point,
                relativeTo = relativeTo and relativeTo:GetName() or "UIParent",
                relativePoint = relativePoint,
                xOfs = xOfs,
                yOfs = yOfs
            }
        end
    end
end

-- Overlay can cover a different widget than the moved frame (minimap tiles
-- punch through UIParent overlays; the highlight must be a Minimap child).
local function OverlayCoverFrame(settings, frame)
    if settings and settings.overlayFrame then
        return settings.overlayFrame
    end
    return frame
end

local function OverlayParentFrame(settings, frame)
    if settings and settings.overlayParent then
        return settings.overlayParent
    end
    if settings and settings.overlayFrame then
        return settings.overlayFrame
    end
    return nil
end

local function SizeDragOverlay(data)
    local df = data and data.dragFrame
    local settings = data and data.settings
    if not df or not settings or settings.overlayFrame then return end
    -- Keep the measured group offset while StartMoving owns its anchor.
    if data.isMoving then return end
    if settings.getDragBounds and not data.isMoving then
        local left, bottom, right, top, anchor, anchorLeft, anchorBottom = settings.getDragBounds()
        local frame = data.frame
        local parentScale = UIParent:GetEffectiveScale()
        local frameScale = frame:GetEffectiveScale()
        if not anchor or anchorLeft == nil or anchorBottom == nil then
            anchor = frame
            local ratio = frameScale and parentScale and parentScale > 0 and frameScale / parentScale
            local x, y = frame:GetLeft(), frame:GetBottom()
            anchorLeft, anchorBottom = x and ratio and x * ratio, y and ratio and y * ratio
        end
        if left and bottom and right and top and right > left and top > bottom
            and anchorLeft and anchorBottom and parentScale and parentScale > 0
            and frameScale and frameScale > 0 then
            data.dragBoundsAnchor = anchor
            data.dragBoundsOffsetX = left - anchorLeft + (settings.dragOffsetX or 0)
            data.dragBoundsOffsetY = bottom - anchorBottom + (settings.dragBoundsOffsetY or 0)
            if df:GetScale() ~= 1 then df:SetScale(1) end
            if math.abs(df:GetWidth() - (right-left)) > .0001 then df:SetWidth(right - left) end
            if math.abs(df:GetHeight() - (top-bottom)) > .0001 then df:SetHeight(top - bottom) end
            return
        end
    end
    data.dragBoundsAnchor, data.dragBoundsOffsetX, data.dragBoundsOffsetY = nil, nil, nil
    if not (settings.dragWidth or settings.dragHeight) then return end
    -- Explicit dimensions describe proxy groups (auras/arena/tracker) in UI
    -- units. UI scale is already applied by WoW; multiplying it here shrinks
    -- or enlarges the selection independently of the object.
    df:SetWidth(settings.dragWidth or data.frame:GetWidth())
    df:SetHeight(settings.dragHeight or data.frame:GetHeight())
end

local function AnchorDragOverlay(data)
    local df = data and data.dragFrame
    local settings = data and data.settings
    local frame = data and data.frame
    if not df or not frame then
        return
    end
    df:ClearAllPoints()
    local cover = OverlayCoverFrame(settings, frame)
    if settings and settings.overlayFrame and cover then
        df:SetAllPoints(cover)
    elseif data.dragBoundsOffsetX and data.dragBoundsOffsetY then
        df:SetPoint("BOTTOMLEFT", data.dragBoundsAnchor or frame, "BOTTOMLEFT",
            data.dragBoundsOffsetX, data.dragBoundsOffsetY)
    elseif settings and (settings.dragInsetLeft or settings.dragInsetRight) then
        -- Insets describe the artwork in frame units, not overlay units.
        local ratio = frame:GetEffectiveScale() / df:GetEffectiveScale()
        df:SetPoint("TOPLEFT", frame, "TOPLEFT", (settings.dragInsetLeft or 0) * ratio, 0)
        df:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(settings.dragInsetRight or 0) * ratio, 0)
    elseif not (settings and (settings.dragWidth or settings.dragHeight or settings.dragOffsetX or settings.dragOffsetY)) then
        df:SetAllPoints(frame)
    else
        local dragPoint = (settings and settings.dragPoint) or "CENTER"
        df:SetPoint(dragPoint, frame, dragPoint, (settings and settings.dragOffsetX) or 0, (settings and settings.dragOffsetY) or 0)
    end
    UpdateCenterMarker(data)
end

function DragMode:RefreshDragOverlay(frameId)
    local data = registeredFrames[frameId]
    if not data or not data.dragFrame or data.isMoving
        or (data._settleUpdater and data._settleUpdater:GetScript("OnUpdate")) then return end
    SizeDragOverlay(data)
    AnchorDragOverlay(data)
end

-- Measure the painted border, independently of the moved frame's own anchor.
local function BorderCorner(data)
    local overlay = data and data.dragFrame
    if not overlay then return end
    local x, y = overlay:GetLeft(), overlay:GetBottom()
    local parentScale = UIParent:GetEffectiveScale()
    if not (x and y) then return end
    local ratio = parentScale and parentScale > 0
        and overlay:GetEffectiveScale() / parentScale or 1
    return x * ratio, y * ratio
end

local function GridAxisOffset(coordinate, extent)
    local size, center = DragMode:GetGridSize(), extent / 2
    local count = floor(center / size)
    local index = math.max(-count, math.min(count, floor((coordinate - center) / size + 0.5)))
    return center + index * size - coordinate
end

-- The closest centre/edge wins independently on each axis. Ties prefer the
-- centre, then the lower/left corner. Preview and commit use the same result.
local function GridSnapOffsets(data, force)
    if not gridVisible or not alignmentGrid or not alignmentGrid:IsShown() then return end
    local x, y = BorderCorner(data)
    if not x then return end
    local overlay = data.dragFrame
    local ratio = overlay:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local limit = force and math.huge or (data.settings.snapDistance or 8)
    local function nearest(origin, length, extent)
        local best, anchor
        for _, factor in ipairs({0.5, 0, 1}) do
            local delta = GridAxisOffset(origin + length * factor, extent)
            if math.abs(delta) <= limit and (best == nil or math.abs(delta) < math.abs(best) - .000001) then
                best, anchor = delta, factor
            end
        end
        return best, anchor
    end
    local dx, ax = nearest(x, overlay:GetWidth() * ratio, UIParent:GetWidth())
    local dy, ay = nearest(y, overlay:GetHeight() * ratio, UIParent:GetHeight())
    if data.settings.axis == "y" then dx, ax = nil, nil end
    return dx, dy, ax, ay
end

local function TintGridMarker(marker, sx, sy, gridActive, attached)
    if not marker then return end
    if marker.snapStrengthX == sx and marker.snapStrengthY == sy
        and marker.gridActive == gridActive and marker.attached == attached then return end
    marker.snapStrengthX, marker.snapStrengthY = sx, sy
    marker.gridActive, marker.attached = gridActive, attached
    marker.highlightStrength = math.max(sx, sy)
    for i = 1, 2 do
        -- Horizontal stroke indicates the horizontal guide (Y), vertical X.
        local strength = i == 1 and sy or sx
        local color = {}
        for c = 1, 4 do
            color[c] = attached and CENTER_MARK_HIGHLIGHT[c]
                or not gridActive and DRAG_BORDER_COLOR[c]
                or GRID_MARK_IDLE[c] + (DRAG_BORDER_COLOR[c] - GRID_MARK_IDLE[c]) * strength
        end
        marker[i]:SetVertexColor(unpack(color))
    end
end

local function UpdateGridMarkers(data)
    local overlay = data.dragFrame
    local active = gridVisible and alignmentGrid and alignmentGrid:IsShown() or false
    local dx, dy, ax, ay = GridSnapOffsets(data)
    local attached = data.stackHighlighted or data.stackPreview or false
    if attached or data.previewAttachment then dx, dy, ax, ay = nil, nil, nil, nil end
    local radius = math.max(.001, data.settings.snapDistance or 8)
    local function strength(delta)
        return delta ~= nil and (.4 + .6 * math.max(0, 1 - math.abs(delta) / radius)) or 0
    end
    local sx, sy = strength(dx), strength(dy)
    TintGridMarker(overlay.centerMark, ax == .5 and sx or 0, ay == .5 and sy or 0, active, attached)
end

local function OverlayColor(data)
    return (data.stackHighlighted or data.stackPreview) and CENTER_MARK_HIGHLIGHT or DRAG_BORDER_COLOR
end

local function RestorePulseBorders(data)
    if not data or not data.pulsingBorders then return end
    data.pulsingBorders = nil
    if data.stackPreview then
        data.stackPreview = nil
        local overlay = data.dragFrame
        if overlay.t then
            overlay.t:SetVertexColor(0, 1, 0, 1)
            overlay.t:SetAlpha(data.fillAlpha or .16)
        end
        if overlay.f then overlay.f:SetAlpha(1) end
        if overlay.centerMark then overlay.centerMark:SetAlpha(1) end
        DragMode:RefreshOverlayHighlight(data.frameId)
    end
    for _, line in ipairs(data.borderLines or {}) do
        line:SetAlpha(1)
        line:SetVertexColor(unpack(OverlayColor(data)))
    end
end

StopSnapPreview = function(data)
    RestorePulseBorders(data)
    if snapPreview and (not data or snapPreview.owner == data or (snapPreview.peers and snapPreview.peers[data])) then
        RestorePulseBorders(snapPreview.owner)
        for peer in pairs(snapPreview.peers or {}) do RestorePulseBorders(peer) end
        snapPreview.owner = nil
        snapPreview.peers = nil
        snapPreview:Hide()
    end
end

-- One reusable, mouse-transparent layer in screen coordinates. Its crosses
-- mark the final grid positions, not the current corners of the moving frame.
local function UpdateSnapPreview(data, elapsed)
    if not data.isMoving then
        StopSnapPreview(data)
        return
    end
    local dx, dy, ax, ay = GridSnapOffsets(data)
    local attachment = data.previewAttachment
    if attachment then dx, dy, ax, ay = nil, nil, nil, nil end
    if dx == nil and dy == nil and not attachment then StopSnapPreview(data); return end
    if not snapPreview then
        snapPreview = CreateFrame("Frame", nil, UIParent)
        snapPreview:SetAllPoints(UIParent)
        snapPreview:SetFrameStrata("TOOLTIP")
        snapPreview:SetFrameLevel(200)
        snapPreview:EnableMouse(false)
        snapPreview.marks = {}
        for i = 1, 2 do
            snapPreview.marks[i] = DragMode:CreateCenterMarker(snapPreview, 10, "target" .. i)
        end
    end
    if snapPreview.owner ~= data then StopSnapPreview(); snapPreview.owner = data end
    data.snapPreview = snapPreview
    snapPreview.elapsed = (snapPreview.elapsed or 0) + (elapsed or 0)
    local alpha = .55 + .35 * math.sin(snapPreview.elapsed * math.pi * 2 / .9)
    snapPreview:SetAlpha(alpha)
    RestorePulseBorders(data)
    for peer in pairs(snapPreview.peers or {}) do RestorePulseBorders(peer) end
    snapPreview.peers = nil
    if attachment then
        local peer = attachment.targetId and registeredFrames[attachment.targetId]
        local function PulsePanel(entry)
            if not entry or not entry.dragFrame or not entry.dragFrame:IsShown() then return end
            entry.stackPreview, entry.pulsingBorders = true, true
            DragMode:RefreshOverlayHighlight(entry.frameId)
            for _, line in ipairs(entry.borderLines or {}) do line:SetAlpha(alpha) end
            if entry.dragFrame.t then
                entry.dragFrame.t:SetVertexColor(unpack(CENTER_MARK_HIGHLIGHT))
                entry.dragFrame.t:SetAlpha(.10 + .18 * alpha)
            end
            if entry.dragFrame.f then entry.dragFrame.f:SetAlpha(alpha) end
            if entry.dragFrame.centerMark then entry.dragFrame.centerMark:SetAlpha(alpha) end
        end
        local members = {}
        local function AddGroup(entry)
            if not entry then return end
            members[entry] = true
            if entry.settings.getStackMembers then
                for _, id in ipairs(entry.settings.getStackMembers()) do
                    local member = registeredFrames[id]
                    if member then members[member] = true end
                end
            end
        end
        AddGroup(data)
        AddGroup(peer)
        snapPreview.peers = members
        for member in pairs(members) do PulsePanel(member) end
        snapPreview:Hide()
        return
    end
    local x, y = BorderCorner(data)
    local overlay = data.dragFrame
    local ratio = overlay:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local width, height = overlay:GetWidth() * ratio, overlay:GetHeight() * ratio
    -- Include any peer correction on the other axis in the projected position.
    -- Adapter previews already resolved docking; do not run that search twice.
    local finalX, finalY = DragMode:GetGroupSnapOffsets(data, true)
    local used = 0
    local function Target(fx, fy)
        used = used + 1
        local mark = snapPreview.marks[used]
        local tx, ty = x + width * fx + finalX, y + height * fy + finalY
        if mark.targetX ~= tx or mark.targetY ~= ty then
            mark.targetX, mark.targetY = tx, ty
            mark:ClearAllPoints()
            mark:SetPoint("CENTER", snapPreview, "BOTTOMLEFT", tx, ty)
        end
        mark:Show()
    end
    if ax == .5 or ay == .5 then Target(.5, .5) end
    if (ax ~= nil and ax ~= .5) or (ay ~= nil and ay ~= .5) then
        Target(ax == 1 and 1 or 0, ay == 1 and 1 or 0)
    end
    for i = used + 1, 2 do snapPreview.marks[i]:Hide() end
    if used > 0 then snapPreview:Show() else snapPreview:Hide() end

    -- Ordinary grid snapping pulses only the edges meeting the chosen corner.
    local edgeX = ax == 0 and 3 or ax == 1 and 4 or nil
    local edgeY = ay == 0 and 2 or ay == 1 and 1 or nil
    local color = DRAG_BORDER_COLOR
    for i, line in ipairs(data.borderLines or {}) do
        local pulse = i == edgeX or i == edgeY
        line:SetVertexColor(unpack(pulse and color or OverlayColor(data)))
        line:SetAlpha(pulse and alpha or 1)
    end
    data.pulsingBorders = edgeX ~= nil or edgeY ~= nil
end

-- Follow the painted cross itself, using the grid's origin and snap radius.
-- No separate update loop: anchoring during a drag refreshes the tint as well.
UpdateCenterMarker = function(data)
    local overlay = data and data.dragFrame
    local marker = overlay and overlay.centerMark
    if not marker then return end
    if not data.settings.centerGuidesOnly then
        UpdateGridMarkers(data)
        return
    end
    local strength = 0
    if gridVisible and alignmentGrid and alignmentGrid:IsShown() then
        local x, y = marker:GetCenter()
        if x and y then
            local ratio = marker:GetEffectiveScale() / UIParent:GetEffectiveScale()
            x, y = x * ratio, y * ratio
            local width, height = UIParent:GetWidth(), UIParent:GetHeight()
            local radius = math.max(0.001, data.settings.snapDistance or 8)
            local function proximity(distance)
                return math.max(0, 1 - math.abs(distance) / radius)
            end
            local cx = proximity(x - width / 2)
            local cy = proximity(y - height / 2)
            strength = math.max(0.9 * math.max(cx, cy), math.min(cx, cy))
        end
    end
    if data.stackHighlighted then strength = 1 end
    if marker.highlightStrength == strength then return end
    marker.highlightStrength = strength
    local color = {}
    for i = 1, 4 do
        color[i] = DRAG_BORDER_COLOR[i] + (CENTER_MARK_HIGHLIGHT[i] - DRAG_BORDER_COLOR[i]) * strength
    end
    for i = 1, 2 do marker[i]:SetVertexColor(unpack(color)) end
end

function DragMode:RefreshCenterMarker(data)
    UpdateCenterMarker(data)
end

function DragMode:CreateCenterMarker(overlay, size, key)
    local marker = CreateFrame("Frame", nil, overlay)
    overlay[key or "centerMark"] = marker
    marker:SetWidth(size)
    marker:SetHeight(size)
    marker:SetPoint("CENTER", overlay, "CENTER", 0, 0)
    marker:EnableMouse(false)
    marker:SetFrameLevel(overlay:GetFrameLevel() + 1)
    for i=1,2 do
        local stroke = marker:CreateTexture(nil, "OVERLAY")
        stroke:SetTexture("Interface\\Buttons\\WHITE8X8")
        stroke:SetVertexColor(unpack(DRAG_BORDER_COLOR))
        stroke:SetWidth(i == 1 and size or size/10)
        stroke:SetHeight(i == 1 and size/10 or size)
        stroke:SetPoint("CENTER", marker, "CENTER", 0, 0)
        marker[i] = stroke
    end
    return marker
end

-- Shared by individual movers and a connected group's geometric centre.
-- Inputs and corrections are in UIParent coordinates, independent of scale.
function DragMode:GetCenterGuideOffsets(x, y, radius)
    if not gridVisible or not alignmentGrid or not alignmentGrid:IsShown() then return end
    radius = radius or 8
    local dx, dy = UIParent:GetWidth()/2-x, UIParent:GetHeight()/2-y
    return math.abs(dx) <= radius and dx or nil, math.abs(dy) <= radius and dy or nil
end

-- Selection stays green; only committed attachments are yellow.
-- Keep the base texture white: tinting
-- an already coloured texture multiplies the colours and darkens the border.
function DragMode:RefreshOverlayHighlight(frameId)
    local data = registeredFrames[frameId]
    if not data or not data.dragFrame then return end
    local color = OverlayColor(data)
    for _, line in ipairs(data.borderLines or {}) do
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetVertexColor(unpack(color))
    end
    local overlay = data.dragFrame
    if overlay.f then overlay.f:SetTextColor(unpack(color)) end
    UpdateCenterMarker(data)
end

-- Integrations can indicate a persistent attachment without owning overlays.
function DragMode:SetStackHighlight(frameId, enabled)
    local data = registeredFrames[frameId]
    if not data then return end
    enabled = enabled and true or false
    if data.stackHighlighted == enabled then return end
    data.stackHighlighted = enabled
    self:RefreshOverlayHighlight(frameId)
end

-- Optional group alignment uses the visible bounds in UIParent units. Match
-- centres, equal edges and adjacent edges; save absolute anchors (no cycles).
function DragMode:GetGroupSnapOffsets(data, skipCustom)
    if not skipCustom then data.customSnap = nil end
    if not skipCustom and data.settings.getSnapOffsets then
        local x, y, target = data.settings.getSnapOffsets(data)
        if x ~= nil and y ~= nil then
            data.customSnap = target
            return x, y, true, true
        end
    end
    if not self:IsGridVisible() then return 0, 0, false, false end
    local group = data.settings.snapGroup
    local gx, gy = GridSnapOffsets(data)
    if not group then return gx or 0, gy or 0, gx ~= nil, gy ~= nil end
    local function bounds(entry)
        local frame = entry.dragFrame
        if not frame or not frame:IsShown() then return end
        local ratio = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local l, b = frame:GetLeft(), frame:GetBottom()
        if not l or not b then return end
        return l * ratio, b * ratio, (l + frame:GetWidth()) * ratio, (b + frame:GetHeight()) * ratio
    end
    local l, b, r, t = bounds(data)
    if not l then return 0, 0 end
    local dx, dy, limit = nil, nil, data.settings.snapDistance or 8
    local function pick(old, value)
        if math.abs(value) <= limit and (old == nil or math.abs(value) < math.abs(old)) then return value end
        return old
    end
    for _, other in pairs(registeredFrames) do
        if other ~= data and other.settings.snapGroup == group and other.showDragFrame then
            local ol, ob, oright, ot = bounds(other)
            if ol then
                for _, value in ipairs({ol-l, oright-r, (ol+oright-l-r)/2, ol-r, oright-l}) do dx=pick(dx,value) end
                for _, value in ipairs({ob-b, ot-t, (ob+ot-b-t)/2, ob-t, ot-b}) do dy=pick(dy,value) end
            end
        end
    end
    return gx or dx or 0, gy or dy or 0, gx ~= nil or dx ~= nil, gy ~= nil or dy ~= nil
end

local function PositionRelativeTo(data)
    local relativeTo = data.settings.relativeTo
    if type(relativeTo) == "function" then relativeTo = relativeTo() end
    return relativeTo or UIParent
end

-- The DLL provides Sarych.EditMode. SarychUI owns the live movers and
-- their profile callbacks. Do not copy drafts into a second layout store.
local editMode
local anchors = {TOPLEFT=true, TOP=true, TOPRIGHT=true, LEFT=true, CENTER=true,
    RIGHT=true, BOTTOMLEFT=true, BOTTOM=true, BOTTOMRIGHT=true}

local function Place(data, point, relativeTo, relativePoint, x, y)
    local frame = data.frame
    local setter = data.originalSetPoint or frame.SetPoint
    frame:ClearAllPoints()
    setter(frame, point, relativeTo, relativePoint, x, y)
    return true
end

local function GetMoverPosition(id)
    local data = registeredFrames[id]
    if not data then return end
    local point, parent, relativePoint, x, y = data.frame:GetPoint(1)
    if not point then return end
    return { point=point, relativePoint=relativePoint or point, offsetX=x, offsetY=y,
        relativeTo=parent and parent.GetName and parent:GetName() or nil }
end

local function GetMoverIDs()
    local ids = {}
    for id in pairs(registeredFrames) do ids[#ids+1] = id end
    table.sort(ids, function(a,b) return tostring(a)<tostring(b) end)
    return ids
end

local function ValidOffset(v)
    return type(v) == "number" and v >= -1000000 and v <= 1000000
end

local function ApplyMoverPosition(id, point, relativePoint, x, y, owner, parent)
    local data = registeredFrames[id]
    if not data then return false, "unknown-mover" end
    -- Only a registered owner can supply a dynamic parent (stacked bars,
    -- relative movers) or preview its own drag while the mouse is held.
    if owner ~= data then
        if owner ~= nil or parent ~= nil then return false, "invalid-parent" end
        if activeMovement or data.justDragged then return false, "busy" end
        if InCombatLockdown and InCombatLockdown() then return false, "combat" end
    end
    if not anchors[point] or not anchors[relativePoint] or not ValidOffset(x) or not ValidOffset(y) then
        return false, "invalid-anchor"
    end
    local frame = data.frame
    if InCombatLockdown and InCombatLockdown() and frame.IsProtected and frame:IsProtected() then
        return false, "combat"
    end
    parent = parent or PositionRelativeTo(data)
    if parent == frame or (type(parent) ~= "table" and type(parent) ~= "userdata" and type(parent) ~= "string") then
        return false, "invalid-parent"
    end
    return Place(data, point, parent, relativePoint, x, y)
end

local function SetMoverPosition(id, point, relativePoint, x, y)
    local data = registeredFrames[id]
    if not data then return false, "unknown-mover" end
    if data.settings.axis == "y" then
        local saved = data.settings.getPoint and data.settings.getPoint()
        x = saved and saved[4] or select(4, data.frame:GetPoint(1))
    end
    local ok, reason = ApplyMoverPosition(id, point, relativePoint, x, y)
    if not ok then return false, reason end
    if data.onPositionChanged then data.onPositionChanged(point, relativePoint, x, y) end
    return true
end

function DragMode:BindEditMode()
    if editMode then return true end
    local compat = SarychUI.Compatibility
    local api = type(_G.Sarych) == "table" and _G.Sarych.EditMode
    if not (compat and compat.IsAwesomeWotlkEnabled and compat:IsAwesomeWotlkEnabled()
        and type(api) == "table" and api.provider == "warcraft-lab" and api.apiVersion == 1
        and type(api.GetLayouts) == "function") then return false end
    if api.GetMoverIDs or api.GetMoverPosition or api.ApplyMoverPosition or api.SetMoverPosition then return false end
    api.GetMoverIDs, api.GetMoverPosition = GetMoverIDs, GetMoverPosition
    api.ApplyMoverPosition, api.SetMoverPosition = ApplyMoverPosition, SetMoverPosition
    editMode = api
    return true
end

-- Grid, drag and slider previews keep their own commit/cancel semantics.
local function Position(data, point, relativePoint, x, y, parent)
    if editMode then
        return editMode.ApplyMoverPosition(data.id, point, relativePoint, x, y, data, parent)
    end
    return Place(data, point, parent or PositionRelativeTo(data), relativePoint, x, y)
end

-- Keep currently selected frames on a grid node when its step changes.
function DragMode:SnapVisibleFramesToGrid()
    if not gridVisible or (InCombatLockdown and InCombatLockdown()) then return end
    for _, data in pairs(registeredFrames) do
        local overlay = data.dragFrame
        local frame = data.frame
        if data.showDragFrame and overlay and overlay:IsShown() and frame
            and not data.isMoving
            and not (data.settings.skipGridSnap and data.settings.skipGridSnap())
            and not (data._settleUpdater and data._settleUpdater:GetScript("OnUpdate")) then
            local dx, dy = GridSnapOffsets(data, true)
            dx, dy = dx or 0, dy or 0
            if data.settings.axis == "y" then dx = 0 end
            if math.abs(dx) > 0.0001 or math.abs(dy) > 0.0001 then
                local saved = data.settings.getPoint and data.settings.getPoint()
                local point, relativePoint, x, y
                if saved then
                    point, relativePoint, x, y = saved[1], saved[3], saved[4], saved[5]
                else
                    local relativeTo
                    point, relativeTo, relativePoint, x, y = frame:GetPoint()
                end
                if point and x and y then
                    relativePoint = relativePoint or point
                    local offsetX, offsetY = ToFrameOffsets(frame, dx, dy)
                    x, y = x + offsetX, y + offsetY
                    data.justDragged = true
                    if Position(data, point, relativePoint, x, y) and data.onPositionChanged then
                        data.onPositionChanged(point, relativePoint, x, y)
                    end
                    data.justDragged = false
                    SizeDragOverlay(data)
                    AnchorDragOverlay(data)
                end
            end
        end
    end
end

-- Создание drag frame для фрейма
local function CreateDragFrame(frameId, frame, settings)
    local data = registeredFrames[frameId]
    if not data or data.dragFrame then return end
    
    -- Инициализируем флаг для предотвращения перезаписи позиции после drag
    data.justDragged = false
    
    local parent = OverlayParentFrame(settings, frame)
    -- Measured bounds and offsets are in UIParent units. An unparented frame
    -- has screen scale 1, which enlarges those bounds and offsets at smaller
    -- UI scales. Keep explicit overlay parents (e.g. minimap) unchanged.
    local dragframe = CreateFrame("FRAME", nil, parent or UIParent)
    local cover = OverlayCoverFrame(settings, frame)
    -- Keep Minimap children on the map's draw pass: do not raise strata/toplevel.
    if parent then
        local coverLevel = (cover and cover.GetFrameLevel and cover:GetFrameLevel()) or 0
        dragframe:SetFrameLevel(coverLevel + 50)
    else
        dragframe:SetFrameStrata("TOOLTIP")
        dragframe:SetFrameLevel(150)
        dragframe:SetToplevel(true)
    end
    dragframe:Hide()
    dragframe:EnableMouse(true)
    data.dragFrame = dragframe
    data.frameId = frameId
    SizeDragOverlay(data)
    AnchorDragOverlay(data)
    
    local texLayer = parent and "OVERLAY" or "ARTWORK"
    dragframe.t = dragframe:CreateTexture(nil, texLayer)
    dragframe.t:SetAllPoints()
    dragframe.t:SetTexture("Interface\\Buttons\\WHITE8X8")
    dragframe.t:SetVertexColor(0.0, 1.0, 0.0, 1)
	data.fillAlpha = 0.16
	dragframe.t:SetAlpha(data.fillAlpha)

    -- Border textures stay inside the measured selection edges.
    local function BorderLine()
        local line = dragframe:CreateTexture(nil, "OVERLAY")
        line:SetDrawLayer("OVERLAY", 4)
        line:SetTexture("Interface\\Buttons\\WHITE8X8")
        line:SetVertexColor(unpack(DRAG_BORDER_COLOR))
        return line
    end
    data.borderLines = {
        BorderLine(), BorderLine(), BorderLine(), BorderLine(),
    }
    
    dragframe.f = dragframe:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    dragframe.f:SetFont(DRAG_LABEL_FONT, 12, "")
    dragframe.f:SetTextColor(unpack(DRAG_BORDER_COLOR))
    dragframe.f:SetJustifyH("LEFT")
    dragframe.f:SetPoint("BOTTOMLEFT", dragframe, "TOPLEFT", 0, 5)
    local label = settings.dragText or "Frame"
    dragframe.f:SetText(SarychUI.T and SarychUI:T(label) or label)

    -- Two small hairlines, without font bearings or inherited shadow.
    -- Both strokes and the snap calculation share the exact geometric centre.
    DragMode:CreateCenterMarker(dragframe, 8)

    data.isMoving = false
    data.startSliderPosition = nil  -- Позиция из слайдеров при начале перетаскивания
    data.startFramePosition = nil   -- Реальная позиция фрейма при начале перетаскивания
    -- Construct both workers when opening the editor, never at mouse capture.
    data._followUpdater = CreateFrame("Frame")
    data._settleUpdater = CreateFrame("Frame")

    local function CancelPendingUpdates()
        data.FinishPendingMove = nil
        if data._followUpdater then
            data._followUpdater:SetScript("OnUpdate", nil)
        end
        if data._settleUpdater then
            data._settleUpdater:SetScript("OnUpdate", nil)
        end
    end
    data.CancelPendingUpdates = CancelPendingUpdates

    local function ForceStopMoving()
        CancelPendingUpdates()
        if data.isMoving or (frame.IsMoving and frame:IsMoving()) then
            pcall(function() frame:StopMovingOrSizing() end)
        end
        data.isMoving = false
        data.startFramePosition = nil
        data.startSliderPosition = nil
        if settings.onDragCancel then settings.onDragCancel() end
        ReleaseMovement(data)
    end
    data.ForceStopMoving = ForceStopMoving
    
    dragframe:SetScript("OnMouseDown", function(self, btn)
        if btn == "LeftButton" then
            if InCombatLockdown and InCombatLockdown() then return end
            if data.FinishPendingMove then data.FinishPendingMove() end
            DragMode:SelectGroupFrame(frameId)
            CancelPendingUpdates()
            activeMovement = data
            data.previewAttachment = nil
            if settings.onDragStart then settings.onDragStart() end
            data.isMoving = true
            
            -- Сохраняем текущее значение из БД (для вычисления нового значения слайдера)
            -- ЭТО БАЗОВЫЕ ЗНАЧЕНИЯ СЛАЙДЕРОВ - именно относительно них мы будем вычислять изменение
            local attachmentPoint = "CENTER"
            local attachmentRelativePoint = "CENTER"
            if settings.getPoint then
                local startPoint = settings.getPoint()
                attachmentPoint = startPoint[1]
                attachmentRelativePoint = startPoint[3]
                data.startSliderPosition = {
                    x = startPoint[4],
                    y = startPoint[5]
                }
            else
                -- Если getPoint недоступен, получаем текущую позицию фрейма
                local point, _, relativePoint, xOfs, yOfs = frame:GetPoint()
                attachmentPoint = point
                attachmentRelativePoint = relativePoint
                data.startSliderPosition = {
                    x = xOfs,
                    y = yOfs
                }
            end
            
            -- Сохраняем информацию о типе крепления
            data.attachmentPoint = attachmentPoint
            data.attachmentRelativePoint = attachmentRelativePoint
            
            -- Сохраняем РЕАЛЬНУЮ позицию фрейма в пространстве крепления (TOPRIGHT/CENTER/...).
            -- Нельзя брать raw GetPoint после StartMoving - WoW часто переякорит в BOTTOMLEFT.
            local startX, startY = FramePointOffsets(frame, attachmentPoint)
            
            -- ВАЖНО: Сохраняем позицию ПОСЛЕ всех вычислений
            -- Убеждаемся, что startX и startY не nil
            if startX and startY then
                data.startFramePosition = {
                    point = attachmentPoint,
                    relativePoint = attachmentRelativePoint,
                    x = startX,
                    y = startY
                }
            else
                -- Fallback: если не удалось вычислить, используем текущую позицию из GetPoint
                local point, _, relativePoint, xOfs, yOfs = frame:GetPoint()
                data.startFramePosition = {
                    point = point or attachmentPoint,
                    relativePoint = relativePoint or attachmentRelativePoint,
                    x = xOfs or 0,
                    y = yOfs or 0
                }
            end
            
            if settings.axis == "y" then
                local _, cursorY = GetCursorPosition()
                data.axisCursorY = cursorY
            else
                frame:StartMoving()
            end
            
            -- Обновляем позицию drag frame во время перемещения
            -- Это гарантирует, что drag frame следует за фреймом
            local updateDragFrame = data._followUpdater
            updateDragFrame:SetScript("OnUpdate", function(self, elapsed)
                if not data.isMoving then
                    self:SetScript("OnUpdate", nil)
                    return
                end
                
                if settings.axis == "y" and data.axisCursorY and data.startSliderPosition then
                    local _, cursorY = GetCursorPosition()
                    local y = data.startSliderPosition.y + (cursorY-data.axisCursorY)/frame:GetEffectiveScale()
                    Position(data, data.attachmentPoint, data.attachmentRelativePoint, data.startSliderPosition.x, y)
                end
                if settings.onDragUpdate then settings.onDragUpdate(data) end
                if data.dragFrame and frame then
                    -- The overlay is already anchored to the moved frame.
                    -- Rebuilding its anchors each render invalidates geometry
                    -- for the whole overlay tree; only its tint needs polling.
                    UpdateCenterMarker(data)
                    UpdateSnapPreview(data, elapsed)
                end
            end)
        end
    end)
    
    dragframe:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        data.isMoving = false
        StopSnapPreview(data)
        CancelPendingUpdates()
        
        -- Сразу обновляем позицию drag frame после остановки перемещения
        -- Это предотвращает "залипание" drag frame на старом месте
        if data.dragFrame then
            AnchorDragOverlay(data)
            -- Скрываем drag frame, если он не должен быть видимым
            if not data.showDragFrame then
                data.dragFrame:Hide()
            end
        end
        
        -- Получаем новую реальную позицию фрейма сразу после StopMovingOrSizing
        -- Используем OnUpdate для получения актуальной позиции
        local updateFrame = data._settleUpdater
        data.FinishPendingMove = function()
                data.FinishPendingMove = nil
                updateFrame:SetScript("OnUpdate", nil)
                
                -- Крепление и экранная метрика - как у фреймов (CENTER): delta в
                -- пространстве якоря, без raw GetPoint после StartMoving.
                local attachmentPoint = data.attachmentPoint or "CENTER"
                local attachmentRelativePoint = data.attachmentRelativePoint or attachmentPoint
                local currentX, currentY = FramePointOffsets(frame, attachmentPoint)
                if settings.relativeTo and (not currentX or not currentY or not data.startSliderPosition) then
                    local saved = settings.getPoint and settings.getPoint()
                    if saved then
                        Position(data, saved[1], saved[3], saved[4], saved[5], saved[2])
                    end
                    data.startFramePosition, data.startSliderPosition = nil, nil
                    ReleaseMovement(data)
                    return
                end
                
                -- newSlider = oldSlider + visual delta (keeps drop position, no jump).
                if data.startFramePosition and data.startSliderPosition then
                    local startX = data.startFramePosition.x
                    local startY = data.startFramePosition.y
                    local sliderX = data.startSliderPosition.x
                    local sliderY = data.startSliderPosition.y
                    
                    if startX and startY and sliderX and sliderY and currentX and currentY then
                        local snapX, snapY, snappedX, snappedY = DragMode:GetGroupSnapOffsets(data)
                        local offsetX, offsetY = ToFrameOffsets(
                            frame, (currentX - startX) + snapX, (currentY - startY) + snapY)
                        local rawX = sliderX + offsetX
                        local rawY = sliderY + offsetY
						-- Even a zero snap delta may require a fractional saved offset.
						-- Rounding it would move an aligned corner off the grid line.
                        local precise = not gridVisible or settings.snapGroup or settings.preciseOffsets or snappedX or snappedY
                        local newSliderX = precise and rawX or floor(rawX + 0.5)
                        local newSliderY = precise and rawY or floor(rawY + 0.5)
                        if settings.axis == "y" then newSliderX = sliderX end
                        
                        data.justDragged = true
                        
                        if Position(data, attachmentPoint, attachmentRelativePoint, newSliderX, newSliderY)
                            and data.onPositionChanged then
                            data.onPositionChanged(attachmentPoint, attachmentRelativePoint, newSliderX, newSliderY)
                        end
                        
                        data.justDragged = false
                        if settings.onDragStop then settings.onDragStop(data.customSnap) end
                        -- One confirmation at commit, never from follow/update
                        -- or preview queries. A click without movement is silent.
                        local moved = math.abs(currentY - startY) > 0.001
                            or (settings.axis ~= "y" and math.abs(currentX - startX) > 0.001)
                        if moved and (snappedY or (settings.axis ~= "y" and snappedX)) and PlaySound then
                            PlaySound("igMiniMapZoomIn")
                        end
                        data.customSnap = nil
                        
                        if data.dragFrame then
                            SizeDragOverlay(data)
                            AnchorDragOverlay(data)
                            if not data.showDragFrame then
                                data.dragFrame:Hide()
                            end
                        end
                        
                        data.startFramePosition = nil
                        data.startSliderPosition = nil
                    else
                        if Position(data, attachmentPoint, attachmentRelativePoint, currentX or 0, currentY or 0)
                            and data.onPositionChanged then
                            data.onPositionChanged(attachmentPoint, attachmentRelativePoint, currentX or 0, currentY or 0)
                        end
                        
                        data.startFramePosition = nil
                        data.startSliderPosition = nil
                    end
                else
                    if Position(data, attachmentPoint, attachmentRelativePoint, currentX or 0, currentY or 0)
                        and data.onPositionChanged then
                        data.onPositionChanged(attachmentPoint, attachmentRelativePoint, currentX or 0, currentY or 0)
                    end
                end
                ReleaseMovement(data)
        end
        local checkCount = 0
        updateFrame:SetScript("OnUpdate", function()
            checkCount = checkCount + 1
            if checkCount >= 2 and data.FinishPendingMove then data.FinishPendingMove() end
        end)
    end)
    
    -- If mouse leaves while button is held / frame is hidden mid-drag, still stop move.
    dragframe:SetScript("OnHide", function()
        if data.isMoving then
            ForceStopMoving()
        end
    end)

    -- Child texture coordinates can settle a frame after their holder's layout
    -- or scale. Reconcile only live artwork movers while the editor is visible;
    -- stable bounds do not rewrite anchors or invalidate the overlay tree.
    if settings.liveDragBounds then
        dragframe:SetScript("OnUpdate", function()
            if data.isMoving or not data.showDragFrame
                or (data._settleUpdater and data._settleUpdater:GetScript("OnUpdate")) then return end
            local anchor, x, y = data.dragBoundsAnchor, data.dragBoundsOffsetX, data.dragBoundsOffsetY
            local width, height = dragframe:GetWidth(), dragframe:GetHeight()
            SizeDragOverlay(data)
            if anchor ~= data.dragBoundsAnchor or x ~= data.dragBoundsOffsetX or y ~= data.dragBoundsOffsetY
                or math.abs(width-dragframe:GetWidth()) > .0001 or math.abs(height-dragframe:GetHeight()) > .0001 then
                AnchorDragOverlay(data)
            end
        end)
    end

    data.dragFrame = dragframe
end

-- API для других модулей

-- Flush a move before the editor closes, including the two-frame settle window.
function DragMode:FinishFrameMovement(frameId)
    if InCombatLockdown and InCombatLockdown() then return end
    local data = registeredFrames[frameId]
    if not data then return end
    if data.isMoving and data.dragFrame then
        data.dragFrame:GetScript("OnMouseUp")(data.dragFrame)
    end
    if data.FinishPendingMove then data.FinishPendingMove() end
end

-- Регистрация фрейма для редактирования
-- frameId: уникальный идентификатор фрейма (string)
-- frame: фрейм для редактирования
-- settings: {dragPoint, dragOffsetX, dragOffsetY, dragWidth, dragHeight, dragText, overlayFrame, overlayParent, scaleFrame, onPositionChanged}
function DragMode:RegisterFrame(frameId, frame, settings)
    if not frameId or not frame then return end
    
    settings = settings or {}
    local existing = registeredFrames[frameId]
    if existing and existing.frame == frame then
        -- Refresh callbacks without orphaning the active overlay or movement state.
        -- Drag handlers retain this settings table, so update it in place.
        if settings ~= existing.settings then
            for key in pairs(existing.settings) do existing.settings[key] = nil end
            for key, value in pairs(settings) do existing.settings[key] = value end
        end
        existing.onPositionChanged = settings.onPositionChanged
        existing.scaleFrame = settings.scaleFrame
        return
    end
    if existing then self:UnregisterFrame(frameId) end
    registeredFrames[frameId] = {
        id = frameId,
        ApplyAnchor = Position,
        frame = frame,
        settings = settings,
        onPositionChanged = settings.onPositionChanged,
        scaleFrame = settings.scaleFrame,
        defaultPosition = nil,
        originalSetPoint = nil,
        dragFrame = nil,
        isMoving = false,
        showDragFrame = false  -- Флаг видимости drag frame
    }
    
    -- Сохраняем дефолтную позицию
    SaveDefaultPosition(frameId, frame)
end

-- Отмена регистрации фрейма
function DragMode:UnregisterFrame(frameId)
    local data = registeredFrames[frameId]
    if not data then return end

    if data.ForceStopMoving then
        data.ForceStopMoving()
    elseif data.frame then
        pcall(function() data.frame:StopMovingOrSizing() end)
        data.isMoving = false
    end
    
    -- Удаляем drag frame
    if data.dragFrame then
        data.dragFrame:Hide()
        data.dragFrame = nil
    end
    
    -- Восстанавливаем оригинальную функцию SetPoint
    if data.frame and data.originalSetPoint then
        data.frame.SetPoint = data.originalSetPoint
        data.originalSetPoint = nil
    end
    
    registeredFrames[frameId] = nil
end

-- Включение режима редактирования для фрейма
function DragMode:EnableEditMode(frameId, enabled, showDragFrame, showGrid)
    local data = registeredFrames[frameId]
    if not data or not data.frame then return end
    if enabled and data.isMoving then return end
    
    local frame = data.frame
    local settings = data.settings
    
    if not enabled then
        data.showDragFrame = false
        -- CRITICAL: always end an in-progress StartMoving before disabling.
        -- Leaving a frame in "moving" state breaks mouse drag for other frames
        -- (including /sui) until reload.
        if data.ForceStopMoving then
            data.ForceStopMoving()
        else
            pcall(function() frame:StopMovingOrSizing() end)
            data.isMoving = false
            if data.CancelPendingUpdates then data.CancelPendingUpdates() end
        end

        -- Отключаем режим редактирования
        if frame:IsMovable() then
            frame:SetMovable(false)
        end
        pcall(function()
            if frame:IsUserPlaced() then
                frame:SetUserPlaced(false)
            end
        end)
        pcall(function()
            frame:SetDontSavePosition(false)
        end)
        
        -- Восстанавливаем оригинальную функцию SetPoint
        if data.originalSetPoint then
            frame.SetPoint = data.originalSetPoint
            data.originalSetPoint = nil
        end
        
        -- Восстанавливаем дефолтную позицию
        if data.defaultPosition and not settings.preservePositionOnDisable then
            pcall(self.ResetFrameToDefault, self, frameId)
        end
        
        -- Сбрасываем масштаб только если drag mode сам управляет scale
        if settings.getScale then
            if settings.scaleFrame then
                settings.scaleFrame:SetScale(1.0)
            end
            frame:SetScale(1.0)
        end
        
        -- Скрываем drag frame и его текстуру
        if data.dragFrame then
            data.dragFrame:Hide()
            if data.dragFrame.t then
                data.dragFrame.t:Hide()
                data.dragFrame.t:SetAlpha(0)
            end
        end
        
        return
    end
    
    -- Включаем режим редактирования
    -- Сохраняем дефолтную позицию если еще не сохранена
    SaveDefaultPosition(frameId, frame)
    
    -- Сохраняем оригинальную функцию SetPoint
    if not data.originalSetPoint then
        data.originalSetPoint = frame.SetPoint
    end
    
    -- Настраиваем фрейм для перемещения
    if frame.SetMovable then
        frame:SetMovable(true)
        pcall(function()
            frame:SetUserPlaced(true)
        end)
        pcall(function()
            frame:SetDontSavePosition(true)
        end)
        pcall(function()
            -- Animated bar buttons must be allowed to follow their parent offscreen.
            frame:SetClampedToScreen(settings.clampToScreen ~= false)
        end)
    end
    
    -- НЕ применяем позицию автоматически при включении режима
    -- Фрейм уже может быть в правильной позиции после drag или слайдеров
    -- Позиция будет применена только при явном изменении слайдеров через ApplyFramePositions
    
    -- Перехватываем SetPoint если нужно (как в Leatrix_Plus)
    data.isMoving = false
    if settings.interceptSetPoint then
        -- Перехватываем SetPoint чтобы предотвратить автоматическое перемещение Blizzard
        frame.SetPoint = function(self, ...)
            -- StartMoving() continuously SetPoint's the frame. Blocking that
            -- freezes the minimap in place (the old "offset does nothing" bug).
            if data.isMoving then
                return data.originalSetPoint(self, ...)
            end
            
            -- Если не в процессе drag - применяем перехват
            -- Это предотвращает автоматическое перемещение от Blizzard, но разрешает обновления аур
            if not InCombatLockdown() and not data.justDragged then
                -- Получаем текущую позицию из настроек
                if settings.getPoint then
                    local currentPoint = settings.getPoint()
                    data.originalSetPoint(self, unpack(currentPoint))
                else
                    -- Если getPoint недоступен, просто игнорируем SetPoint
                    -- Это предотвращает автоматическое перемещение от Blizzard
                    return
                end
            elseif data.justDragged then
                -- Сразу после drag - разрешаем SetPoint для обновления аур
                -- Но применяем нашу позицию, чтобы предотвратить сброс позиции фрейма
                if settings.getPoint then
                    local currentPoint = settings.getPoint()
                    data.originalSetPoint(self, unpack(currentPoint))
                end
            end
        end
    end
    
    -- Создаем drag frame если нужно
    CreateDragFrame(frameId, frame, settings)
    self:RefreshOverlayHighlight(frameId)
    
    -- Применяем масштаб только если drag mode сам управляет scale (getScale задан)
    if settings.getScale then
        local scale = settings.getScale() or 1.0
        if settings.scaleFrame then
            settings.scaleFrame:SetScale(scale)
        end
        frame:SetScale(scale)
        
        if data.dragFrame and (settings.dragWidth or settings.dragHeight) and not settings.overlayFrame then
            data.dragFrame:SetScale(scale)
        end
    end
    
    SizeDragOverlay(data)
    if data.dragFrame and data.dragFrame.f then
        local label = settings.dragText or "Frame"
        data.dragFrame.f:SetText(SarychUI.T and SarychUI:T(label) or label)
    end
    if data.borderLines then
        local effective = data.dragFrame:GetEffectiveScale()
        local parentScale = UIParent:GetEffectiveScale()
        local width = PixelSize()
        if effective and effective > 0 and parentScale then
            width = width * parentScale / effective
        end
        local top, bottom, left, right = unpack(data.borderLines)
        top:ClearAllPoints()
        top:SetPoint("TOPLEFT", data.dragFrame, "TOPLEFT", 0, 0)
        top:SetPoint("TOPRIGHT", data.dragFrame, "TOPRIGHT", 0, 0)
        top:SetHeight(width)
        bottom:ClearAllPoints()
        bottom:SetPoint("BOTTOMLEFT", data.dragFrame, "BOTTOMLEFT", 0, 0)
        bottom:SetPoint("BOTTOMRIGHT", data.dragFrame, "BOTTOMRIGHT", 0, 0)
        bottom:SetHeight(width)
        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", data.dragFrame, "TOPLEFT", 0, 0)
        left:SetPoint("BOTTOMLEFT", data.dragFrame, "BOTTOMLEFT", 0, 0)
        left:SetWidth(width)
        right:ClearAllPoints()
        right:SetPoint("TOPRIGHT", data.dragFrame, "TOPRIGHT", 0, 0)
        right:SetPoint("BOTTOMRIGHT", data.dragFrame, "BOTTOMRIGHT", 0, 0)
        right:SetWidth(width)
    end
    
    -- Сохраняем флаг видимости drag frame
    if settings.isEnabled and not settings.isEnabled() then showDragFrame = false end
    data.showDragFrame = showDragFrame
    
    -- Показываем или скрываем drag frame
    if data.dragFrame then
        AnchorDragOverlay(data)
        
        if showDragFrame then
            if settings.overlayFrame then
                local cover = settings.overlayFrame
                data.dragFrame:SetParent(settings.overlayParent or cover)
                local coverLevel = (cover.GetFrameLevel and cover:GetFrameLevel()) or 0
                data.dragFrame:SetFrameLevel(coverLevel + 50)
            end
            data.dragFrame:Show()
            -- Показываем зелёную заливку и тонкую рамку
            if data.dragFrame.t then
                data.dragFrame.t:Show()
                data.dragFrame.t:SetAlpha(data.fillAlpha or 0.16)
            end
        else
            -- Скрываем drag frame и его текстуру
            data.dragFrame:Hide()
            if data.dragFrame.t then
                data.dragFrame.t:Hide()
                data.dragFrame.t:SetAlpha(0)
            end
        end
    end
end

-- Показать/скрыть сетку выравнивания
function DragMode:ShowGrid(show)
    -- A live position editor owns the grid. Unrelated module refreshes must
    -- not hide it (or re-enable it after the user turns it off in the editor).
    local panel = SarychUI and SarychUI.PositionDragPanel
    local preference = panel and panel.GetGridPreference and panel:GetGridPreference()
    if preference ~= nil then show = preference end
    if show then
        gridVisible = true
        self:UpdateGrid()
        alignmentGrid:Show()
    else
        gridVisible = false
        StopSnapPreview()
        -- Не создаем сетку только ради скрытия.
        if alignmentGrid then
            alignmentGrid:Hide()
        end
    end
    if activeMovement and activeMovement.settings.onDragUpdate then
        activeMovement.settings.onDragUpdate(activeMovement)
    end
    for _, data in pairs(registeredFrames) do
        UpdateCenterMarker(data)
    end
end

-- Получить состояние сетки
function DragMode:IsGridVisible()
    return gridVisible and alignmentGrid and alignmentGrid:IsShown() or false
end

-- Сброс позиции фрейма на дефолт
function DragMode:ResetFrameToDefault(frameId)
    local data = registeredFrames[frameId]
    if not data or not data.frame or not data.defaultPosition then return end
    
    local pos = data.defaultPosition
    return Position(data, pos.point, pos.relativePoint, pos.xOfs, pos.yOfs, _G[pos.relativeTo] or UIParent)
end

-- Применить позицию к фрейму
function DragMode:SetFramePosition(frameId, point, relativePoint, xOfs, yOfs)
    local data = registeredFrames[frameId]
    if not data or not data.frame then return end
    
    return Position(data, point, relativePoint, xOfs, yOfs)
end

-- Применить масштаб к фрейму
function DragMode:SetFrameScale(frameId, scale)
    local data = registeredFrames[frameId]
    if not data or not data.frame then return end
    
    local frame = data.frame
    local settings = data.settings
    
    if settings.scaleFrame then
        settings.scaleFrame:SetScale(scale)
    end
    frame:SetScale(scale)
    
    -- Обновляем масштаб drag frame
    if data.dragFrame then
        data.dragFrame:SetScale((settings.dragWidth or settings.dragHeight) and not settings.overlayFrame and scale or 1)
    end
end

-- Получить информацию о зарегистрированном фрейме
function DragMode:GetFrameData(frameId)
    return registeredFrames[frameId]
end

-- Получить все зарегистрированные фреймы
function DragMode:GetAllRegisteredFrames()
    return registeredFrames
end

-- Standard entry point for new integrations: mover + grid + position editor.
-- Register after the frame and its saved configuration are ready.
function DragMode:RegisterPositionEditor(frameId, frame, editor, settings)
    local panel = SarychUI.PositionDragPanel
    assert(panel and frame and editor and type(editor.getConfig)=="function",
        "RegisterPositionEditor requires a frame, getConfig and PositionDragPanel")
    local meta = {}
    for k,v in pairs(editor) do meta[k]=v end
    meta.xKey=meta.xKey or "x"; meta.yKey=meta.yKey or "y"
    meta.aKey=meta.aKey or "point"; meta.rKey=meta.rKey or "relativePoint"
    meta.dragFlag=meta.dragFlag or "moving"
    meta.defaultX=meta.defaultX or 0; meta.defaultY=meta.defaultY or 0
    meta.defaultA=meta.defaultA or "CENTER"; meta.defaultR=meta.defaultR or meta.defaultA
    local cfg=meta.getConfig()
    -- Layout-dependent defaults stay implicit until the user moves the element.
    if meta.persistDefaults ~= false then
        if cfg[meta.aKey]==nil then cfg[meta.aKey]=meta.defaultA end
        if cfg[meta.rKey]==nil then cfg[meta.rKey]=cfg[meta.aKey] end
        if cfg[meta.xKey]==nil then cfg[meta.xKey]=meta.defaultX end
        if cfg[meta.yKey]==nil then cfg[meta.yKey]=meta.defaultY end
    end
    panel:RegisterFrame(frameId,meta)
    if not self:GetFrameData(frameId) then
        local opts={}
        for k,v in pairs(settings or {}) do opts[k]=v end
        opts.preciseOffsets = opts.preciseOffsets or meta.preciseOffsets
        opts.isEnabled = opts.isEnabled or meta.getEnabled
        opts.dragText=opts.dragText or meta.title or frameId
        opts.preservePositionOnDisable=true
        opts.getPoint=opts.getPoint or function()
            local db=meta.getConfig()
            return {db[meta.aKey] or meta.defaultA,UIParent,db[meta.rKey] or meta.defaultR,
                db[meta.xKey] or meta.defaultX,db[meta.yKey] or meta.defaultY}
        end
        local callback=opts.onPositionChanged
        opts.onPositionChanged=function(point,relativePoint,x,y)
            panel:OnDragPosition(frameId,x,y,point,relativePoint)
            if meta.onApply then meta.onApply() end
            if callback then callback(point,relativePoint,x,y) end
        end
        self:RegisterFrame(frameId,frame,opts)
    end
    return frameId
end

function DragMode:IsPositionEditorOpen(frameId)
    local panel=SarychUI.PositionDragPanel
    return panel and panel:IsOpen() and panel:GetFrameId()==frameId or false
end

function DragMode:TogglePositionEditor(frameId, enabled)
    assert(self:GetFrameData(frameId), "RegisterPositionEditor must be called first")
    if enabled==nil then enabled=not self:IsPositionEditorOpen(frameId) end
    SarychUI.PositionDragPanel:Toggle(frameId,enabled)
end

-- One existing position panel, multiple selectable movers. No second drag UI.
function DragMode:BeginGroupEdit(ids, onClosed)
    if InCombatLockdown() or #ids == 0 then return false end
    self:EndGroupEdit()
    local panel = SarychUI.PositionDragPanel
    if panel:IsOpen() then panel:Close(true) end
    self.editGroup = { ids = ids, members = {}, onClosed = onClosed }
    for _, id in ipairs(ids) do
        if registeredFrames[id] then
            self.editGroup.members[id] = true
            self:EnableEditMode(id, true, true, true)
        end
    end
    self:SelectGroupFrame(ids[1])
    if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
    return true
end

function DragMode:SelectGroupFrame(id)
    local group = self.editGroup
    if not group or not group.members[id] or InCombatLockdown() then return end
    local panel = SarychUI.PositionDragPanel
    -- Mouse-down on the selected mover must not reopen controls/redraw the grid.
    if group.selected == id and panel:IsOpen() and panel:GetFrameId() == id then return end
    local grid = panel:GetGridPreference()
    group.switching = true
    panel:Open(id)
    group.switching = false
    if grid ~= nil then panel:SetGridPreference(grid) end
    group.selected = id
    self:EnableEditMode(id, true, true, true)
    for _, frameId in ipairs(group.ids) do
        self:RefreshOverlayHighlight(frameId)
    end
end

function DragMode:OnPositionEditorClosed(id)
    local group = self.editGroup
    if not group or not group.members[id] then return end
    if group.switching then self:EnableEditMode(id, true, true, true)
    else self:EndGroupEdit() end
end

function DragMode:EndGroupEdit()
    local group = self.editGroup
    if not group then return end
    self.editGroup = nil
    local panel = SarychUI.PositionDragPanel
    if panel and group.members[panel:GetFrameId()] then panel:Close(true) end
    for _, id in ipairs(group.ids) do
        local data = registeredFrames[id]
        if InCombatLockdown() then
            if data then
                if data.ForceStopMoving then data.ForceStopMoving() end
                data.showDragFrame = false
                if data.dragFrame then data.dragFrame:Hide() end
            end
            self.pendingGroupCleanup = group.ids
        else self:EnableEditMode(id, false, false, false) end
    end
    self:ShowGrid(false)
    if group.onClosed then group.onClosed() end
    -- Panel:Close refreshes options before the owner's onClosed callback runs.
    -- Refresh again after the final state so group-toggle captions cannot stick.
    if SarychUI.SyncOpenOptionsValues then SarychUI:SyncOpenOptionsValues() end
end

local groupEvents = CreateFrame("Frame")
groupEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
groupEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
groupEvents:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then DragMode:EndGroupEdit()
    elseif DragMode.pendingGroupCleanup then
        for _, id in ipairs(DragMode.pendingGroupCleanup) do DragMode:EnableEditMode(id, false, false, false) end
        DragMode.pendingGroupCleanup = nil
    end
end)

-- Экспортируем утилиту в глобальное пространство
SarychUI.DragMode = DragMode

