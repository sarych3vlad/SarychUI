-- Independent visibility and position controls for the stock button chains.
local module = SarychUI.modules.mainmenubar

-- Initial geometry for the freely movable side panels only.
function module:GetSidePanelLayoutPoint(x)
    return "RIGHT", MultiBarRight, "BOTTOMRIGHT", x, UIParent:GetHeight()/2 - 70 - 98
end

-- Offset only the visible button chains. Native bar anchors still own X,
-- frame-manager adjustments and the horizontal vehicle animation.
function module:LayoutPresetSidePanels(style)
    local offsetY = math.max(-100, math.min(100, tonumber(self:GetAppearanceSetting("sidePanelsOffsetY", 50)) or 0))
    if not self:GetAppearanceSetting("sidePanelsOffsetEnabled", true) or offsetY == 0 then
        self:RestorePresetSidePanels(style)
        return
    end
    style.sideOriginal = style.sideOriginal or {}
    local height = 12*36 + 11*6
    for _, spec in ipairs({{"MultiBarRight", "rightHolder"}, {"MultiBarLeft", "leftHolder"}}) do
        local bar, key = _G[spec[1]], spec[2]
        local button = _G[spec[1] .. "Button1"]
        if bar and button then
            if not style.sideOriginal[bar] then
                local saved = {button=button, mouse=bar:IsMouseEnabled(), points={}}
                for i=1,button:GetNumPoints() do saved.points[i] = {button:GetPoint(i)} end
                style.sideOriginal[bar] = saved
            end
            local holder = style[key] or CreateFrame("Frame", nil, bar)
            style[key] = holder
            holder:ClearAllPoints()
            holder:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, offsetY)
            holder:SetSize(bar:GetWidth(), height)
            holder:SetFrameLevel(bar:GetFrameLevel())
            holder:EnableMouse(true); holder:Show(); bar:EnableMouse(false)
            button:ClearAllPoints(); button:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 0, 0)
        end
    end
end

function module:RestorePresetSidePanels(style)
    for bar, saved in pairs(style.sideOriginal or {}) do
        bar:EnableMouse(saved.mouse)
        saved.button:ClearAllPoints()
        for _, point in ipairs(saved.points) do saved.button:SetPoint(unpack(point)) end
    end
    style.sideOriginal = nil
    if style.rightHolder then style.rightHolder:Hide() end
    if style.leftHolder then style.leftHolder:Hide() end
end

local groups = {
    bags = {
        root = "MainMenuBarBackpackButton", shown = "bagsShown", position = "bagPosition",
        title = "ui.bags_a5b99f75", id = "ActionBarBags", scalePrefix = "bagGroup",
        buttons = { "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot",
            "CharacterBag2Slot", "CharacterBag3Slot", "KeyRingButton" },
    },
    micro = {
        root = "CharacterMicroButton", shown = "microMenuShown", position = "microMenuPosition",
        title = "ui.micro_menu_0fc8f435", id = "ActionBarMicroMenu", scalePrefix = "microMenu",
        buttons = { "CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton",
            "AchievementMicroButton", "QuestLogMicroButton", "SocialsMicroButton", "PVPMicroButton",
            "LFDMicroButton", "MainMenuMicroButton", "HelpMicroButton", "ParagonMicroButton",
            "CollectionsMicroButton", "StoreMicroButton", "SarychUIMicroMenu" },
    },
}
local active, applying, stopping, restoringDefaults
local parents, hooked = {}, {}
local hiddenParent
local backpackBaseScale, backpackClassicPoint, backpackClassicBagPoint
local groupBaseScales = {}
local watcher = CreateFrame("Frame")
watcher:Hide()

local function VehicleOwnsMicroMenu()
    if UnitHasVehicleUI and UnitHasVehicleUI("player") then return true end
    if VehicleMenuBarArtFrame then
        for _, name in ipairs(groups.micro.buttons) do
            local button = _G[name]
            if button and button:GetParent() == VehicleMenuBarArtFrame then return true end
        end
    end
    return false
end

local function LayoutAnimating()
    local bars = SarychUI.ActionBars
    return (bars and bars.PlayerSwapAnimating and bars:PlayerSwapAnimating()) or (MainMenuBar and MainMenuBar.animating) or (VehicleMenuBar and VehicleMenuBar.animating)
end

local function QueueRefresh()
    if active and not stopping then watcher:Show() end
end

local function DB()
    return SarychUI.db.profile.modules.mainmenubar
end

local function Setting(key)
    local db = DB()
    if module.ResolveAppearanceSetting then return module:ResolveAppearanceSetting(key, db[key], db) end
    return db[key]
end

function module:GetAuxiliaryPosition(group)
    local key = groups[group].position
    local db = DB()
    if type(db[key]) ~= "table" then db[key] = { enabled = false } end
    return db[key]
end

local function CloseEditor(def)
    local drag, panel = SarychUI.DragMode, SarychUI.PositionDragPanel
    if drag and panel and drag:IsPositionEditorOpen(def.id) then panel:Close(true) end
end

function module:GetAuxiliaryScale(group)
    if restoringDefaults or stopping or self:GetBootBarStyle() == "classic" then return 1 end
    local prefix = groups[group].scalePrefix
    if not Setting(prefix .. "ScaleEnabled") then return 1 end
    return math.max(0.5, math.min(2, tonumber(DB()[prefix .. "Scale"]) or 1))
end

function module:RestoreAuxiliaryGroupScales(group)
    if InCombatLockdown() then return end
    if group then
        for _, name in ipairs(groups[group].buttons) do
            local button = _G[name]
            local scale = button and groupBaseScales[button]
            if scale then
                button:SetScale(scale)
                groupBaseScales[button] = nil
            end
        end
        return
    end
    for button, scale in pairs(groupBaseScales) do button:SetScale(scale) end
    groupBaseScales = {}
end

-- Layout owners pass their native anchor here before setting the button position.
-- DragMode writes the same saved coordinates; there is no second positioning pass.
local anchorOffset = {
    CENTER = {0, 0}, TOP = {0, .5}, BOTTOM = {0, -.5},
    LEFT = {-.5, 0}, RIGHT = {.5, 0}, TOPLEFT = {-.5, .5},
    TOPRIGHT = {.5, .5}, BOTTOMLEFT = {-.5, -.5}, BOTTOMRIGHT = {.5, -.5},
}

local function BackpackScaleFactor()
    local db = DB()
    if Setting("backpackScaleEnabled") ~= true then return 1 end
    return math.max(0.5, math.min(2, tonumber(db.backpackScale) or 1))
end

-- Measure the row in the original backpack's units. Classic bags are centred
-- on its left edge; the other layouts align the bottom edges.
local function BackpackRowGeometry()
    local root, bag = MainMenuBarBackpackButton, CharacterBag0Slot
    if not root or not bag then return 0, 1 end
    local base = backpackBaseScale or root:GetScale()
    local point, relative, relativePoint, x, y
    local bagScale = bag:GetScale()
    if module:GetBootBarStyle() == "classic" then
        if backpackClassicBagPoint then
            point, relative, relativePoint, x, y = unpack(backpackClassicBagPoint)
        else
            point, relative, relativePoint, x, y = bag:GetPoint()
        end
        if relative ~= root then return 0, 1 end
    else
        local framework = SarychUI.ActionBars
        local style = framework:GetStyle(module)
        local preset = style and style.auxiliaryLayout or framework.AuxiliaryLayouts.bottomRight
        point, relativePoint, y, bagScale = preset.firstBag.point,
            preset.firstBag.relativePoint, preset.firstBag.y, preset.bagScale
    end
    local ratio = bagScale / base
    local rowY = anchorOffset[relativePoint][2] * root:GetHeight()
        + (y - anchorOffset[point][2] * bag:GetHeight()) * ratio
    return rowY, bag:GetHeight() * ratio / root:GetHeight()
end

local function BackpackScaleShift(factor)
    local root = MainMenuBarBackpackButton
    local rowY, equalHeight = BackpackRowGeometry()
    -- Interpolate through the untouched 100% layout and the exact point at
    -- which backpack and bag heights match. Do not measure live screen Y:
    -- it changes during dragging and Vehicle animation.
    local y = math.abs(equalHeight - 1) > 0.0001
        and rowY * (factor - 1) / (equalHeight - 1) or 0
    -- Keep the left edge fixed while retaining the row's vertical alignment.
    return root:GetWidth() * (factor - 1) / 2, y
end

local function ScaledBackpackPoint(point, x, y)
    local root = MainMenuBarBackpackButton
    local ratio = ((backpackBaseScale or root:GetScale()) * module:GetAuxiliaryScale("bags")) / root:GetScale()
    local dx, dy = BackpackScaleShift(1 / ratio)
    local offset = anchorOffset[point]
    return x * ratio + offset[1] * root:GetWidth() * (1 - ratio) + dx * ratio,
        y * ratio + offset[2] * root:GetHeight() * (1 - ratio) + dy * ratio
end

-- Retain the stock button chain, but anchor its first slot to the backpack's
-- original geometry. Scaling the backpack must not drag the whole row along.
function module:GetBackpackSlotPoint(frame, point, relativePoint, x, y)
    local root = MainMenuBarBackpackButton
    local factor = root:GetScale() / ((backpackBaseScale or root:GetScale()) * module:GetAuxiliaryScale("bags"))
    local dx, dy = BackpackScaleShift(factor)
    local offset = anchorOffset[relativePoint]
    local ratio = root:GetEffectiveScale() / factor / frame:GetEffectiveScale()
    return point, root, relativePoint,
        x + (offset[1] * root:GetWidth() * (1 - factor) - dx) * ratio,
        y + (offset[2] * root:GetHeight() * (1 - factor) - dy) * ratio
end

function module:GetBackpackBaseScale()
    backpackBaseScale = backpackBaseScale or (MainMenuBarBackpackButton and MainMenuBarBackpackButton:GetScale()) or 1
    return backpackBaseScale
end

local function ApplyBackpackScale(restore)
    local root = MainMenuBarBackpackButton
    if not root then return end
    module:GetBackpackBaseScale()
    local scale = backpackBaseScale * (restore and 1 or (BackpackScaleFactor() * module:GetAuxiliaryScale("bags")))
    if root:GetScale() == scale then return end
    CloseEditor(groups.bags)
    if module:GetBootBarStyle() == "classic" and not backpackClassicPoint then
        backpackClassicPoint = { root:GetPoint() }
        if CharacterBag0Slot then backpackClassicBagPoint = { CharacterBag0Slot:GetPoint() } end
    end
    root:SetScale(scale)
    if backpackClassicPoint and module:GetBootBarStyle() == "classic" then
        local point, relative, relativePoint, x, y = unpack(backpackClassicPoint)
        x, y = ScaledBackpackPoint(point, x, y)
        root:ClearAllPoints()
        root:SetPoint(point, relative, relativePoint, x, y)
        if backpackClassicBagPoint then
            point, relative, relativePoint, x, y = unpack(backpackClassicBagPoint)
            if relative == root then
                CharacterBag0Slot:ClearAllPoints()
                CharacterBag0Slot:SetPoint(module:GetBackpackSlotPoint(CharacterBag0Slot, point, relativePoint, x, y))
            end
        end
        if scale == backpackBaseScale then backpackClassicPoint, backpackClassicBagPoint = nil, nil end
    end
end

-- Layouts call this after their native slot scales are set and before anchoring.
function module:ApplyAuxiliaryGroupScales()
    if InCombatLockdown() or VehicleOwnsMicroMenu() then return end
    ApplyBackpackScale(restoringDefaults or stopping)
    for key, def in pairs(groups) do
        local factor = self:GetAuxiliaryScale(key)
        local members = {}
        for _, name in ipairs(def.buttons) do
            if name ~= "SarychUIMicroMenu" and _G[name] then members[_G[name]] = true end
        end
        for button in pairs(members) do
            if button ~= MainMenuBarBackpackButton then
                local base = groupBaseScales[button] or button:GetScale()
                groupBaseScales[button] = base
                local parent, inherited = button:GetParent(), false
                while parent do
                    if members[parent] then inherited = true; break end
                    parent = parent:GetParent()
                end
                button:SetScale(base * (inherited and 1 or factor))
            end
        end
    end
end

local function CustomPosition(group)
    if restoringDefaults or module:GetBootBarStyle() == "classic" then return end
    if not module:IsAppearanceSectionEnabled(group == "micro" and "microMenu" or "bags") then return end
    local cfg = module:GetAuxiliaryPosition(group)
    if cfg.enabled and type(cfg.x) == "number" and type(cfg.y) == "number" then return cfg end
end

function module:GetAuxiliaryLayoutPoint(group, point, relative, relativePoint, x, y, defaultsOnly)
    groups[group].defaultPoint = {point, relative, relativePoint, x, y}
    local cfg = not defaultsOnly and CustomPosition(group)
    if cfg then
        local anchor = SarychUI.ActionBars:GetPlayerBarAnchor()
        if anchor then return cfg.point or "CENTER", anchor, cfg.relativePoint or "CENTER", cfg.x, cfg.y end
        -- Saved/editor coordinates use UIParent, but the live buttons must ride
        -- MainMenuBar's native Vehicle slide. Both layouts rest at BOTTOM (0, 0).
        -- Convert against that resting position, never against an animation's
        -- current position (which would cancel the slide on every layout pass).
        local root = _G[groups[group].root]
        local ratio = UIParent:GetEffectiveScale() / root:GetEffectiveScale()
        local offset = anchorOffset[cfg.relativePoint or "CENTER"]
        return cfg.point or "CENTER", MainMenuBar, "BOTTOM",
            cfg.x + offset[1] * UIParent:GetWidth() * ratio,
            cfg.y + (offset[2] + .5) * UIParent:GetHeight() * ratio
    end
    -- Keep the default micro menu independent when only the bags have moved.
    -- Both layouts anchor the backpack to the main bar's bottom edge.
    local bagDefault = groups.bags.defaultPoint
    if group == "micro" and relative == MainMenuBarBackpackButton
        and (CustomPosition("bags") or (backpackBaseScale
            and MainMenuBarBackpackButton:GetScale() ~= backpackBaseScale)) and bagDefault then
        local from, to = anchorOffset[bagDefault[1]], anchorOffset[relativePoint]
        local root = MainMenuBarBackpackButton
        return point, bagDefault[2], bagDefault[3],
            bagDefault[4] + (to[1] - from[1]) * root:GetWidth() + x,
            bagDefault[5] + (to[2] - from[2]) * root:GetHeight() + y
    end
    local groupScale = self:GetAuxiliaryScale(group)
    x, y = x / groupScale, y / groupScale
    if group == "bags" then x, y = ScaledBackpackPoint(point, x, y) end
    return point, relative, relativePoint, x, y
end

function module:SetAuxiliaryLayoutPoint(group, frame, ...)
    if not frame then return end
    local point, relative, relativePoint, x, y = self:GetAuxiliaryLayoutPoint(group, ...)
    local drag = SarychUI.DragMode
    local data = drag and drag:GetFrameData(groups[group].id)
    -- The native layout must not interrupt StartMoving or its two-frame settle.
    if data and (data.isMoving or (data._settleUpdater
        and data._settleUpdater:GetScript("OnUpdate"))) then return end
    frame:ClearAllPoints()
    frame:SetPoint(point, relative, relativePoint, x, y)
end

local function ApplyPlayerLayout()
    local style = SarychUI.ActionBars:GetActiveStyle(module)
    if style and style.LayoutBagsAndMicroMenu then style:LayoutBagsAndMicroMenu() end
end

local function Refresh()
    if not applying and not stopping then module:ApplyAuxiliaryControls() end
end

local function EnsureGroup(def)
    local root = _G[def.root]
    if not root then return end
    for _, name in ipairs(def.buttons) do
        local button = _G[name]
        if button then
            if not parents[button] then parents[button] = button:GetParent() end
            if not hooked[button] then
                hooked[button] = true
                hooksecurefunc(button, "SetParent", function(frame, parent)
                    if not active or applying then return end
                    parents[frame] = parent
                    -- Visibility waits for FrameXML to finish reparenting the chain.
                    QueueRefresh()
                end)
            end
        end
    end
    return root
end

local function CurrentCoordinates(root)
    local x, y = root:GetCenter()
    local cx, cy = UIParent:GetCenter()
    local scale = root:GetEffectiveScale() / UIParent:GetEffectiveScale()
    -- Saved offsets and DragMode's SetPoint use the moved frame's units.
    return (x or 0) - cx / scale, (y or 0) - cy / scale
end

local function DefaultCoordinates(key, root)
    local saved = groups[key].defaultPoint
    if not saved then return CurrentCoordinates(root) end
    local point, relative, relativePoint, x, y = module:GetAuxiliaryLayoutPoint(
        key, saved[1], saved[2], saved[3], saved[4], saved[5], true)
    local rootScale = root:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local relativeScale = relative:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local cx, cy = relative:GetCenter()
    local ux, uy = UIParent:GetCenter()
    local p, r = anchorOffset[point], anchorOffset[relativePoint]
    return ((cx + r[1]*relative:GetWidth())*relativeScale - ux)/rootScale + x - p[1]*root:GetWidth(),
        ((cy + r[2]*relative:GetHeight())*relativeScale - uy)/rootScale + y - p[2]*root:GetHeight(), "CENTER", "CENTER"
end

local function GroupBounds(def)
    local left, bottom, right, top
    local anchor, anchorLeft, anchorBottom
    for _, name in ipairs(def.buttons) do
        local button = _G[name]
        -- The compatibility holder is not artwork; its rectangle may cover
        -- unrelated bars. Measure the concrete buttons inside the group.
        if button and name ~= "SarychUIMicroMenu" and button:IsVisible() then
            -- Micro art is smaller than its mouse area. Bags use the button
            -- rectangles themselves: icon/rim textures can report oversized
            -- dimensions even with anchors. In the default bag row the union
            -- ends exactly at the backpack's top/right edges.
            local art
            if def == groups.micro then
                art = button.GetNormalTexture and button:GetNormalTexture()
                    or _G[name .. "IconTexture"]
            end
            local x, y, w, h
            local region = button
            -- A pressed/disabled button temporarily hides its normal texture;
            -- the artwork's geometry still describes the same button.
            if art and (def == groups.micro or art:IsShown()) then
                x, y, w, h = art:GetLeft(), art:GetBottom(), art:GetWidth(), art:GetHeight()
                region = art
            end
            if not (x and y and w and h and w > 0 and h > 0) then
                x, y, w, h = button:GetRect()
                region = button
            end
            if x and y and w and h and w > 0 and h > 0 then
                local ratio = button:GetEffectiveScale() / UIParent:GetEffectiveScale()
                x, y, w, h = x * ratio, y * ratio, w * ratio, h * ratio
                if not anchor then anchor, anchorLeft, anchorBottom = region, x, y end
                left = left and math.min(left, x) or x
                bottom = bottom and math.min(bottom, y) or y
                right = right and math.max(right, x + w) or x + w
                top = top and math.max(top, y + h) or y + h
            end
        end
    end
    -- Keep an actual artwork anchor and its coordinates from this same sample.
    -- The moved holder may already report its next position while child texture
    -- coordinates still describe the previous layout pass.
    return left, bottom, right, top, anchor, anchorLeft, anchorBottom
end

function module:GetAuxiliaryGroupBounds(key)
    local def = groups[key]
    if def then return GroupBounds(def) end
end

function module:ApplyAuxiliaryControls()
    if not active or applying or stopping then return end
    local adapter = SarychUI.ActionBars:GetActiveStyle(self)
    if adapter and adapter.ownsAuxiliaryControls then
        adapter:LayoutBagsAndMicroMenu()
        return
    end
    if InCombatLockdown() then
        watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    if VehicleOwnsMicroMenu() or LayoutAnimating() then
        applying = true
        for _, def in pairs(groups) do CloseEditor(def) end
        applying = false
        -- Never impose player anchors/hidden parents on the native vehicle UI.
        -- Poll only an active animation; vehicle/combat waits use events.
        if LayoutAnimating() then QueueRefresh() end
        return
    end
    applying = true
    hiddenParent = hiddenParent or CreateFrame("Frame", nil, UIParent)
    hiddenParent:Hide()
    EnsureGroup(groups.bags)
    EnsureGroup(groups.micro)
    ApplyBackpackScale()
    ApplyPlayerLayout()
    for _, key in ipairs({ "bags", "micro" }) do
        local style = self:GetBootBarStyle()
        local positioningAllowed = style ~= "classic"
            and self:IsAppearanceSectionEnabled(key == "micro" and "microMenu" or "bags")
        local def = groups[key]
        local root = _G[def.root]
        if root then
            local cfg = self:GetAuxiliaryPosition(key)
            local shown = Setting(def.shown) ~= false
            if not shown or not cfg.enabled or not positioningAllowed then CloseEditor(def) end
            for _, name in ipairs(def.buttons) do
                local button = _G[name]
                if button then
                    local buttonShown = shown and not (key == "bags"
                        and Setting("backpackOnly") == true and name ~= def.root)
                    local parent = buttonShown and parents[button] or hiddenParent
                    if button:GetParent() ~= parent then button:SetParent(parent) end
                end
            end
            if cfg.enabled and positioningAllowed then
                if cfg.x == nil or cfg.y == nil then
                    cfg.x, cfg.y = CurrentCoordinates(root)
                    cfg.point, cfg.relativePoint = "CENTER", "CENTER"
                end
                local drag = SarychUI.DragMode
                if shown and drag and SarychUI.PositionDragPanel then
                    drag:RegisterPositionEditor(def.id, root, {
                        title = def.title,
                        getConfig = function() return module:GetAuxiliaryPosition(key) end,
                        getDefaultPosition = function() return DefaultCoordinates(key, root) end,
                        onApply = Refresh, onClosed = Refresh, notifyPreview = Refresh,
                    }, {
                        clampToScreen = false,
                        getDragBounds = function() return module:GetAuxiliaryGroupBounds(key) end,
                        liveDragBounds = true,
                    })
                    if drag.RefreshDragOverlay then drag:RefreshDragOverlay(def.id) end
                elseif drag then
                    drag:UnregisterFrame(def.id)
                end
            else
                if SarychUI.DragMode then SarychUI.DragMode:UnregisterFrame(def.id) end
            end
        end
    end
    applying = false
end

function module:SetBackpackScale(enabled, value)
    if not InCombatLockdown() then CloseEditor(groups.bags) end
    local oldFactor = BackpackScaleFactor()
    if enabled ~= nil then DB().backpackScaleEnabled = enabled == true end
    if value ~= nil then
        value = math.max(0.5, math.min(2, tonumber(value) or 1))
        local _, equalHeight = BackpackRowGeometry()
        -- The 5% slider should be able to land on the exact slot height too.
        if equalHeight >= 0.5 and equalHeight <= 2 and math.abs(value - equalHeight) <= 0.025 then
            value = equalHeight
        end
        DB().backpackScale = value
    end
    local ratio = oldFactor / BackpackScaleFactor()
    local cfg = self:GetAuxiliaryPosition("bags")
    if cfg.enabled and cfg.x and cfg.y and ratio ~= 1 then
        local offset = anchorOffset[cfg.point or "CENTER"]
        local root = MainMenuBarBackpackButton
        local oldX, oldY = BackpackScaleShift(oldFactor)
        local newX, newY = BackpackScaleShift(BackpackScaleFactor())
        cfg.x = cfg.x * ratio + offset[1] * root:GetWidth() * (1 - ratio)
            + (newX - oldX) / BackpackScaleFactor()
        cfg.y = cfg.y * ratio + offset[2] * root:GetHeight() * (1 - ratio)
            + (newY - oldY) / BackpackScaleFactor()
    end
    self:ApplyAuxiliaryControls()
end

function module:SetAuxiliaryScale(group, enabled, value)
    if InCombatLockdown() then return end
    local def = groups[group]
    CloseEditor(def)
    local old = self:GetAuxiliaryScale(group)
    if enabled ~= nil then DB()[def.scalePrefix .. "ScaleEnabled"] = enabled == true end
    if value ~= nil then DB()[def.scalePrefix .. "Scale"] = math.max(0.5, math.min(2, tonumber(value) or 1)) end
    local ratio = old / self:GetAuxiliaryScale(group)
    local cfg = self:GetAuxiliaryPosition(group)
    if cfg.enabled and cfg.x and cfg.y then cfg.x, cfg.y = cfg.x * ratio, cfg.y * ratio end
    self:ApplyAuxiliaryControls()
end

function module:SetBackpackOnly(enabled)
    DB().backpackOnly = enabled == true
    self:ApplyAuxiliaryControls()
    if self.UpdateTransparencyHover then self:UpdateTransparencyHover() end
end

function module:SetAuxiliaryShown(group, shown)
    DB()[groups[group].shown] = shown
    self:ApplyAuxiliaryControls()
    self:ApplyBarVisibilitySettings()
    self:UpdateTransparencyHover()
end

function module:SetAuxiliaryPositionEnabled(group, enabled)
    local def = groups[group]
    CloseEditor(def)
    local cfg = self:GetAuxiliaryPosition(group)
    cfg.enabled = enabled
    if not enabled then
        cfg.x, cfg.y, cfg.point, cfg.relativePoint = nil, nil, nil, nil
    end
    self:ApplyAuxiliaryControls()
end

function module:SetAuxiliaryCoordinate(group, axis, value)
    local cfg = self:GetAuxiliaryPosition(group)
    cfg[axis] = value
    local panel = SarychUI.PositionDragPanel
    if panel and panel:SyncDraftIfOpen(groups[group].id, cfg.x, cfg.y,
        cfg.point or "CENTER", cfg.relativePoint or "CENTER") then return end
    self:ApplyAuxiliaryControls()
end

function module:ToggleAuxiliaryMover(group)
    if InCombatLockdown() or VehicleOwnsMicroMenu() or LayoutAnimating() then return end
    self:ApplyAuxiliaryControls()
    local drag = SarychUI.DragMode
    if drag and drag:GetFrameData(groups[group].id) then
        drag:TogglePositionEditor(groups[group].id)
    end
end

function module:EnableAuxiliaryControls()
    active, stopping = true, false
    watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    watcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
    watcher:RegisterEvent("UI_SCALE_CHANGED")
    watcher:RegisterEvent("UNIT_ENTERING_VEHICLE")
    watcher:RegisterEvent("UNIT_ENTERED_VEHICLE")
    watcher:RegisterEvent("UNIT_EXITED_VEHICLE")
    self:ApplyAuxiliaryControls()
end

function module:DisableAuxiliaryControls()
    local adapter = SarychUI.ActionBars:GetActiveStyle(self)
    if adapter and adapter.ownsAuxiliaryControls then
        active = false
        watcher:UnregisterAllEvents()
        watcher:Hide()
        return
    end
    if InCombatLockdown() then
        stopping = true
        watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    stopping, active = true, false
    for _, def in pairs(groups) do
        CloseEditor(def)
        if SarychUI.DragMode then SarychUI.DragMode:UnregisterFrame(def.id) end
    end
    ApplyBackpackScale(true)
    self:RestoreAuxiliaryGroupScales()
    if not VehicleOwnsMicroMenu() and not LayoutAnimating() then
        restoringDefaults = true
        ApplyPlayerLayout()
        restoringDefaults = false
    end
    for button, parent in pairs(parents) do button:SetParent(parent) end
    parents = {}
    backpackBaseScale, backpackClassicPoint, backpackClassicBagPoint = nil, nil, nil
    watcher:UnregisterAllEvents()
    watcher:Hide()
    stopping = false
end

watcher:SetScript("OnEvent", function(_, event, unit)
    if event:find("^UNIT_") and unit ~= "player" then return end
    if event == "UNIT_ENTERING_VEHICLE" and not InCombatLockdown() then
        applying = true
        for _, def in pairs(groups) do CloseEditor(def) end
        -- Only micro buttons move into the native vehicle layout. Resetting
        -- bag scales here strands their geometry if combat starts before exit:
        -- protected scale/anchor restoration must then wait until combat ends.
        module:RestoreAuxiliaryGroupScales("micro")
        applying = false
    end
    if event == "PLAYER_REGEN_ENABLED" then
        watcher:UnregisterEvent(event)
        if stopping then module:DisableAuxiliaryControls(); return end
    end
    QueueRefresh()
end)

local elapsedSinceRefresh = 0
watcher:SetScript("OnUpdate", function(self, elapsed)
    elapsedSinceRefresh = elapsedSinceRefresh + elapsed
    if elapsedSinceRefresh < 0.05 then return end
    elapsedSinceRefresh = 0
    self:Hide()
    module:ApplyAuxiliaryControls()
end)
