-- Shared geometry for arbitrary button groups. Coordinates describe the whole
-- group, so changing row count or growth keeps its centre at the same anchor.
local Framework = SarychUI.ActionBars

-- Resolve the entire undirected component, including links between free and
-- created panels. Preview callers use frame IDs rather than layout-specific keys.
function Framework:GetStackFrameIds(frameId)
    local owner = SarychUI.modules and SarychUI.modules.mainmenubar
    local edges = {}
    local function Link(a, b)
        if not a or not b then return end
        edges[a], edges[b] = edges[a] or {}, edges[b] or {}
        edges[a][b], edges[b][a] = true, true
    end
    local free = owner and owner.FreeStyle
    if free and free.active then
        for key, entry in pairs(free.panels) do
            local link = free:GetStackLink(key)
            local parent = link and free.panels[link.parent]
            if parent then Link(entry.id, parent.id) end
        end
    end
    local created = owner and owner.CreatedPanels
    if created then
        local targets = created:GetDockTargets()
        for _, id in ipairs(created:IDs()) do
            local cfg, entry = created:Config(id), created.panels[id]
            local parent = cfg and cfg.dock and targets[cfg.dock.parent]
            if entry and parent then Link(entry.id, parent.id) end
        end
    end
    local ids, seen = {frameId}, {[frameId]=true}
    local i = 1
    while ids[i] do
        for other in pairs(edges[ids[i]] or {}) do
            if not seen[other] then seen[other] = true; ids[#ids+1] = other end
        end
        i = i + 1
    end
    return ids
end

function Framework:GridGeometry(count, rows, width, height, spacing)
    count = math.max(1, math.floor(tonumber(count) or 1))
    rows = math.max(1, math.min(count, math.floor(tonumber(rows) or 1)))
    local columns = math.ceil(count / rows)
    spacing = math.max(1 - math.min(width, height), math.min(20, tonumber(spacing) or 6))
    return columns * width + (columns - 1) * spacing,
        rows * height + (rows - 1) * spacing, columns, rows, spacing
end

function Framework:LayoutButtonGrid(holder, buttons, config, width, height)
    local w, h, columns, rows, gap = self:GridGeometry(#buttons, config.rows, width, height, config.spacing)
    holder:SetSize(w, h)
    local left, down = config.growX == "LEFT", config.growY ~= "UP"
    local perRow, extra = math.floor(#buttons / rows), #buttons % rows
    local row, column = 0, 0
    for i, button in ipairs(buttons) do
        local x = left and columns - 1 - column or column
        local y = down and rows - 1 - row or row
        button:ClearAllPoints()
        button:SetPoint("CENTER", holder, "BOTTOMLEFT",
            x * (width + gap) + width / 2, y * (height + gap) + height / 2)
        column = column + 1
        if column >= perRow + (row < extra and 1 or 0) then row, column = row + 1, 0 end
    end
    return w, h
end

-- One fade implementation for free and independently created panels.
function Framework:UpdatePanelAlpha(entry, cfg, editing, elapsed, immediate, groupHovered)
    local holder = entry.holder
    local alt = SarychUI.AltMode and SarychUI.AltMode:IsAltPressed()
    local enabled = cfg.alphaEnabled
    local target = enabled and (cfg.alpha or 1) or 1
    local hovered = groupHovered
    if hovered == nil and enabled and cfg.mouseover then
        hovered = holder:IsVisible() and MouseIsOver(holder)
    end
    hovered = cfg.mouseover and hovered
    local altVisible = not not (enabled and cfg.showOnAlt and alt)
    local instant = immediate or altVisible or entry.altVisible
    entry.altVisible = altVisible
    if editing or altVisible or (enabled and hovered) then target = 1 end
    local duration = enabled and cfg.mouseover and (cfg.fadeTime or .2) or 0
    if target ~= entry.target or instant then
        entry.target, entry.fromAlpha, entry.elapsed = target, instant and target or holder:GetAlpha(), 0
    end
    entry.elapsed = (entry.elapsed or 0) + elapsed
    local progress = (instant or duration <= 0) and 1 or math.min(1, entry.elapsed / duration)
    local alpha = (entry.fromAlpha or 1) + (target - (entry.fromAlpha or 1)) * progress
    -- Compare actual native state, allowing for float alpha rounding. Completed
    -- fades stop writing, while external changes and settings/Alt still apply.
    if math.abs(holder:GetAlpha() - alpha) > .000001 then holder:SetAlpha(alpha) end
end
