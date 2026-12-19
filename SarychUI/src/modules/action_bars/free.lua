-- Free panels reuse the central adapter's native paging, bonus bar, pet and
-- vehicle lifecycle. Only this adapter owns the independent panel geometry.
local module, F = SarychUI.modules.mainmenubar, SarychUI.ActionBars
local style = F:CreateCentralStyle("free", "SarychUI_Free")
module.FreeStyle = style
style.ownsAuxiliaryControls = true
style.panels = {}
style.appearanceDefaults = {
    microMenuShown = true, bagsShown = true,
    microMenuAlphaEnabled = false, bagAlphaEnabled = false,
    microMenuShowOnMouseover = false, microMenuShowOnAlt = false, bagShowOnMouseover = false, bagShowOnAlt = false,
    microMenuScaleEnabled = false, bagGroupScaleEnabled = false,
    hideSidePanels = false, showSidePanelsOnAlt = false,
    dragonSpacing = 6,
}

local definitions = {}
local native = {
    [1] = { prefix = "ActionButton", root = "holder" },
    [3] = { prefix = "MultiBarRightButton", frame = "MultiBarRight" },
    [4] = { prefix = "MultiBarLeftButton", frame = "MultiBarLeft" },
    [5] = { prefix = "MultiBarBottomRightButton", frame = "MultiBarBottomRight" },
    [6] = { prefix = "MultiBarBottomLeftButton", frame = "MultiBarBottomLeft" },
}
for i = 1, 10 do
    definitions[#definitions + 1] = { key = "bar" .. i, title = "ui.created_bars.panel", page = i, count = 12 }
end
local function Add(key, title, count, names)
    definitions[#definitions + 1] = {key=key, title=title, count=count, names=names}
end
Add("stance", "ui.options_2c489e3d4f", 10)
Add("pet", "ui.cc.location.petBar", 10)
Add("pages", "ui.action_bars.page_switching", 2, {"ActionBarUpButton", "ActionBarDownButton"})
Add("bags", "ui.action_bars.bags", 6, {"MainMenuBarBackpackButton", "CharacterBag0Slot",
    "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot", "KeyRingButton"})
Add("micro", "ui.micro_menu_0fc8f435", 10, {"CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton",
    "AchievementMicroButton", "QuestLogMicroButton", "SocialsMicroButton", "PVPMicroButton",
    "LFDMicroButton", "MainMenuMicroButton", "HelpMicroButton", "ParagonMicroButton",
    "CollectionsMicroButton", "StoreMicroButton"})
Add("experience", "ui.experience_bar_166a7881", 1)
Add("reputation", "ui.reputation_bar_af35bfcb", 1)
Add("fps", "ui.action_bars.frame_counter", 1)
style.definitions = definitions
local function PanelTitle(def)
    return SarychUI:T(def.title, def.page)
end
-- Native pages run in a different order than the four Blizzard controls.
local barIndex = {bar6=1, bar5=2, bar3=3, bar4=4}
function style:SyncNativePanels()
    if not self.active or not SarychUI.NativeActionBarVisibility then return false end
    local changed = false
    for key, index in pairs(barIndex) do
        local cfg = self:Config(key)
        local enabled = module:IsNativeActionBarEnabled(index)
        if cfg.enabled ~= enabled then
            cfg.enabled = enabled
            changed = true
        end
    end
    return changed
end

local function RequiresRight(key)
    return key == "bar4" and SarychUI.NativeActionBarVisibility and not module:IsNativeActionBarEnabled(3)
end

-- MainMenuBar.xml anchors the 128x128 end caps at BOTTOM, +/-544.
-- Keep decorations out of the action-button, stacking and hover loops.
local gryphons = {
    {key="gryphonLeft", title="ui.action_bars.left_gryphon", region="MainMenuBarLeftEndCap", x=-544},
    {key="gryphonRight", title="ui.action_bars.right_gryphon", region="MainMenuBarRightEndCap", x=544},
}
local gryphonByKey = {}
for _, def in ipairs(gryphons) do gryphonByKey[def.key] = def end
local function ShowGryphons()
    return SarychUI.db.profile.modules.mainmenubar.showFreeGryphons == true
end
local function GryphonsEnabled()
    return ShowGryphons() and module:IsAppearanceSectionEnabled("textures")
end

local sharedSections = {fps=true, pages=true, experience=true, reputation=true}
function style:IsPanelEnabled(key)
    if sharedSections[key] then return module:IsAppearanceSectionEnabled(key) end
    return not RequiresRight(key) and self:Config(key).enabled ~= false
end

function style:SetPanelEnabled(key, enabled)
    if not self.active or InCombatLockdown() or F:VehicleLayoutBlocked() then return end
    if sharedSections[key] then
        module:SetAppearanceSectionEnabled(key, enabled, true)
    else
        local index = barIndex[key]
        if index and SarychUI.NativeActionBarVisibility then
            if not module:SetNativeActionBarEnabled(index, enabled) then return end
            self:SyncNativePanels()
        else
            self:Config(key).enabled = enabled == true
        end
        self:Layout()
    end
end
local extraPageNotes = {
    [2]="ui.action_bars.page_two_note",
    [7]="ui.action_bars.page_seven_note",
    [8]="ui.action_bars.page_eight_note",
    [9]="ui.action_bars.page_nine_note",
    [10]="ui.action_bars.page_ten_note",
}
local CENTRAL_MEDIA = "Interface\\AddOns\\SarychUI\\media\\mainmenubar\\central_multilevel\\"
local BFA_MEDIA = "Interface\\AddOns\\SarychUI\\media\\mainmenubar\\bfa\\"

function style:GetStatusBarAppearance(key)
    local value = self:Config(key).appearance
    return (value == "classic" or value == "bfa") and value or "dragon"
end

function style:GetStatusBarSize(key)
    local appearance = self:GetStatusBarAppearance(key)
    if appearance == "classic" then return 1024, key == "experience" and 11 or 8 end
    if appearance == "bfa" then return 804, key == "experience" and 9 or 8 end
    return 466, 14
end

local function DefaultRows(key)
    return (key == "bar3" or key == "bar4") and 12 or (key == "pages" and 2 or 1)
end

local function DefaultSpacing(key)
    if key == "micro" then return style.auxiliaryLayout.microSpacing end
    if key == "bags" then
        local bag = CharacterBag0Slot
        return (math.abs(style.auxiliaryLayout.bagOffsets[1]) - (bag and bag:GetWidth() or 30)) * style.auxiliaryLayout.bagScale
    end
    return 6
end

local function DefaultPosition(key)
    local page = tonumber(key:match("^bar(%d+)$"))
    local right = page == 3 or page == 4
    local hasXP = (UnitXPMax("player") or 0) > (UnitXP("player") or 0)
        and (not IsXPUserDisabled or not IsXPUserDisabled())
    local shift = hasXP and GetWatchedFactionInfo() and 16 or 0
    local forms = GetNumShapeshiftForms() or 0
    local x, y, relative = 0, 42 + shift, "BOTTOM"
    if page == 5 then y = 126 + shift elseif page == 6 then y = 84 + shift
    elseif right then
        -- Match the native columns with the preset's default +50 Y.
        -- Blizzard's position manager clears the XML right inset: X=0.
        -- Column width 38, gap 5, top 98+500.
        -- Our 498px button chain is positioned by its center.
        x, y, relative = page == 3 and -18 or -61, 98 + 500 + 50 - 498/2, "BOTTOMRIGHT"
    elseif page and page ~= 1 then y = 200 + (page == 2 and 0 or (page - 6) * 42)
    elseif key == "pet" then
        x, y = (forms > 0 and 72 or 1), 165 + shift
        if F:HasTotemBar() then x, y = -72, y + 36 end
    elseif key == "stance" then x, y = -249 + (math.max(1, forms) * 36 - 6) / 2, 165 + shift
    elseif key == "experience" then y = 14
    elseif key == "reputation" then y = hasXP and 30 or 14
    elseif key == "micro" or key == "bags" then x, y, relative = 0, 0, "BOTTOMRIGHT"
    elseif key == "pages" then x, y = -280, 42 + shift end
    return x, y, "CENTER", relative
end

function style:Config(key)
    local db = SarychUI.db.profile.modules.mainmenubar
    db.freePanels = db.freePanels or {}
    local def = gryphonByKey[key]
    if def then
        if not db.freePanels[key] then
            db.freePanels[key] = {point="BOTTOM", relativePoint="BOTTOM", x=def.x, y=0}
        end
        return db.freePanels[key]
    end
    if not db.freePanels[key] then
        local page = tonumber(key:match("^bar(%d+)$"))
        local right = page == 3 or page == 4
        local x, y, _, relative = DefaultPosition(key)
        local enabled = not page or native[page] ~= nil
        if right and _G[native[page].frame] then enabled = _G[native[page].frame]:IsShown() end
        db.freePanels[key] = { enabled = enabled, rows = DefaultRows(key),
            spacing = DefaultSpacing(key), growX = key == "bags" and "LEFT" or "RIGHT", growY = "DOWN", scale = 1,
            growthEnabled = false, spacingEnabled = false, rowsEnabled = false,
            point = "CENTER", relativePoint = relative, x = x, y = y,
            alphaEnabled = false, alpha = 1, mouseover = false, showOnAlt = false, fadeTime = 0.2 }
        if key == "bags" or key == "micro" then
            local prefix = key == "bags" and "bag" or "microMenu"
            local cfg = db.freePanels[key]
            cfg.alphaEnabled, cfg.alpha = db[prefix .. "AlphaEnabled"] ~= false, db[prefix .. "Alpha"] or 0.95
            cfg.mouseover, cfg.fadeTime = db[prefix .. "ShowOnMouseover"] == true, db[prefix .. "HoverFadeTime"] or 0.2
            cfg.auxiliaryPositionVersion, cfg.defaultPositionPending = 1, true
        end
    end
    local cfg = db.freePanels[key]
    if (key == "bar3" or key == "bar4") and not cfg.sidePositionVersion then
        local oldX = key == "bar3" and -25 or -68
        -- Correct only the previous default, retaining manually moved panels.
        if cfg.point == "CENTER" and cfg.relativePoint == "BOTTOMRIGHT"
            and cfg.x == oldX and cfg.y == 399 then
            cfg.x = oldX + 7
        end
        cfg.sidePositionVersion = 1
    end
    -- Preserve custom geometry from profiles saved before the opt-in controls.
    if cfg.growthEnabled == nil then
        cfg.growthEnabled = (cfg.growX ~= nil and cfg.growX ~= (key == "bags" and "LEFT" or "RIGHT"))
            or (cfg.growY ~= nil and cfg.growY ~= "DOWN")
    end
    if cfg.spacingEnabled == nil then cfg.spacingEnabled = cfg.spacing ~= nil and cfg.spacing ~= (key == "micro" and 0 or 6) end
    if not cfg.spacingDefaultsUpdated then
        if not cfg.spacingEnabled and (cfg.spacing == nil or cfg.spacing == (key == "micro" and 0 or 6)) then
            cfg.spacing = DefaultSpacing(key)
        end
        cfg.spacingDefaultsUpdated = true
    end
    if cfg.rowsEnabled == nil then cfg.rowsEnabled = cfg.rows ~= nil and cfg.rows ~= DefaultRows(key) end
    if cfg.scaleEnabled == nil then
        local tools = SarychUI.db.profile.modules.tools
        local value = key == "fps" and tools and tools.fpsScale or cfg.scale
        cfg.scaleEnabled = value ~= nil and value ~= 1
    end
    if (key == "bags" or key == "micro") and not cfg.auxiliaryPositionVersion then
        local scale = cfg.scaleEnabled and (cfg.scale or 1) or 1
        local oldX, oldY = key == "bags" and -132 or -150, key == "bags" and 65 or 31
        if cfg.point == "CENTER" and cfg.relativePoint == "BOTTOMRIGHT"
            and math.abs((cfg.x or 0) * scale - oldX) < 0.01
            and math.abs((cfg.y or 0) * scale - oldY) < 0.01 then
            cfg.defaultPositionPending = true
        end
        cfg.auxiliaryPositionVersion = 1
    end
    return cfg
end

local sharedResetKeys = {
    bags = {"backpackOnly", "backpackScaleEnabled", "backpackScale", "hideKeyringButton"},
    micro = {"microMenuStyle", "microMenuHideGreenLatency"},
    pages = {"hidePageButtons", "hidePageNumbers", "showPageNumbersInCombat", "showPageNumbersOnAlt",
        "pageNumbersFadeAfterCombat", "pageNumbersFadeTime"},
    experience = {"hideExperienceBar", "showExperienceBarOnAlt", "showExperienceBarOnGain",
        "experienceBarFadeTime", "experienceBarShowTime"},
    reputation = {"hideReputationBar", "showReputationBarOnAlt", "showReputationBarOnGain",
        "reputationBarFadeTime", "reputationBarShowTime"},
    textures = {"showFreeGryphons", "hideExperienceOverlayTextures", "hideReputationOverlayTextures", "hideExhaustionTick"},
}

function style:ResetSettings(key)
    if InCombatLockdown() then return false end
    if self.editing then SarychUI.DragMode:EndGroupEdit() end
    local modules = SarychUI.db.profile.modules
    local db = modules.mainmenubar
    local defaults = SarychUI.defaults.profile.modules
    local function ResetPanel(panelKey)
        for _, cfg in pairs(db.freePanels or {}) do
            if type(cfg.stackLink) == "table" and cfg.stackLink.parent == panelKey then cfg.stackLink = nil end
        end
        if db.freePanels then db.freePanels[panelKey] = nil end
        local section = panelKey == "micro" and "microMenu" or panelKey
        if db.appearanceSections then
            db.appearanceSections[section] = nil
            if panelKey == "pages" then
                db.appearanceSections.pageButtons, db.appearanceSections.pageNumbers = nil, nil
            end
        end
        for _, field in ipairs(sharedResetKeys[panelKey] or {}) do db[field] = defaults.mainmenubar[field] end
        if panelKey == "fps" then
            for _, field in ipairs({"enableAltFPS", "fpsScale", "fpsExtraOffsetX", "fpsExtraOffsetY",
                "fpsDragPoint", "fpsDragRelativePoint", "fpsMoving"}) do
                modules.tools[field] = defaults.tools[field]
            end
        end
    end
    if key then ResetPanel(key) else
        db.freePanels = {}
        for _, def in ipairs(definitions) do ResetPanel(def.key) end
        ResetPanel("textures")
    end
    if module.ApplyAppearanceSettings then module:ApplyAppearanceSettings() end
    if module.UpdatePageNumbers then module:UpdatePageNumbers() end
    if not key or key == "fps" then
        if module.ApplyFpsScale then module:ApplyFpsScale() end
        if module.SetFpsPosition then module:SetFpsPosition() end
        if module.ApplyAltFPS then module:ApplyAltFPS() end
    end
    return true
end

local function Sequence(prefix, count)
    local buttons = {}
    for i = 1, count do if _G[prefix .. i] then buttons[#buttons + 1] = _G[prefix .. i] end end
    return buttons
end

function style:EnsurePanel(def)
    local entry = self.panels[def.key]
    if entry then return entry end
    local holder = CreateFrame("Frame", "SarychUI_FreePanel_" .. def.key,
        self:GetPanelAnchor(def.key),
        def.key ~= "fps" and "SecureHandlerStateTemplate" or nil)
    holder:SetSize(36, 36)
    holder:SetFrameStrata("MEDIUM")
    holder:SetFrameLevel(50)
    entry = { holder=holder, def=def, id="FreePanel_" .. def.key, buttons={} }
    self.panels[def.key] = entry
    if def.page and not native[def.page] then
        for i = 1, 12 do
            local button = CreateFrame("CheckButton", "SarychUI_FreeAction" .. def.page .. "Button" .. i,
                holder, "ActionBarButtonTemplate")
            -- ID 0 selects a fixed slot in both the secure click handler and
            -- FrameXML's ActionButton_CalculateAction (no main-bar paging).
            button:SetID(0)
            button:SetAttribute("useparent-actionpage", false)
            button:SetAttribute("action", (def.page - 1) * 12 + i)
            button:SetAttribute("showgrid", 0)
            button.buttonType = "SARYCHUI_FREEACTION"
            F:RegisterActionButton(button)
            ActionButton_UpdateAction(button)
            ActionButton_UpdateHotkeys(button, button.buttonType)
            entry.buttons[i] = button
        end
    end
    return entry
end

-- Keep addon bookkeeping off native protected buttons. Own one grid reference;
-- FrameXML retains its separate ACTIONBAR_SHOWGRID/HIDEGRID drag references.
local gridReferences = setmetatable({}, {__mode="k"})
local function UpdateActionGrid(button, enabled)
    local old = gridReferences[button] and 1 or 0
    local wanted = enabled and 1 or 0
    local count = math.max(0, (button:GetAttribute("showgrid") or 0) - old + wanted)
    if old ~= wanted then button:SetAttribute("showgrid", count) end
    gridReferences[button] = enabled or nil
    if not button:GetAttribute("statehidden") and (count > 0 or HasAction(button.action)) then
        button:Show()
    else
        button:Hide()
    end
end

function style:UpdateExtraActionGrid(force)
    if not self.active or InCombatLockdown() then return end
    local binding = SarychUI.BindingMode and SarychUI.BindingMode:IsActive("mainmenubar")
    local enabled = not not (GetCVar("alwaysShowActionBars") == "1" or self.editing or binding)
    if not force and self.extraGridShown == enabled then return end
    self.extraGridShown = enabled
    for _, def in ipairs(definitions) do
        local entry = self.panels[def.key]
        -- FrameXML applies alwaysShowActionBars only to MultiBar buttons.
        -- Free panel 1 and its bonus row need the same reference as extra pages.
        if def.page and (def.page == 1 or not native[def.page]) and entry then
            for _, button in ipairs(entry.buttons) do
                UpdateActionGrid(button, enabled)
            end
        end
    end
    for _, button in ipairs(Sequence("BonusActionButton", 12)) do
        UpdateActionGrid(button, enabled)
    end
end

function style:GetPanelAnchor(key)
    if key == "fps" then return UIParent end
    if key == "bar3" or key == "bar4" then return F:GetSideBarAnchor() end
    return F:GetPlayerBarAnchor()
end

local function FpsCoordinateScale() return module:GetFpsCoordinateScale() end

function style:SyncFpsMover()
    local entry = self.panels.fps
    if self.active and entry then module:SyncFpsMover(entry.holder, entry.id) end
end

local function Mount(entry, frame)
    if not frame then return end
    style.SaveFrame(frame)
    frame:SetParent(entry.holder)
    frame:SetScale(1)
    frame:ClearAllPoints()
    frame:SetPoint("BOTTOMLEFT", entry.holder, "BOTTOMLEFT", 0, 0)
end

function style:CollectButtons(entry)
    local def, key = entry.def, entry.def.key
    if def.page and native[def.page] then
        local spec = native[def.page]
        entry.buttons = Sequence(spec.prefix, 12)
        if def.page == 1 then
            entry.content = self[spec.root]
            Mount(entry, entry.content)
        else
            -- Native frame visibility depends on Blizzard CVars and can change
            -- securely during vehicle transitions in combat. The free holder
            -- owns visibility instead, while retaining the same button names,
            -- bindings and fixed secure action page.
            entry.holder:SetAttribute("actionpage", def.page)
            for _, button in ipairs(entry.buttons) do
                self.SaveFrame(button)
                button:SetParent(entry.holder)
            end
        end
    elseif key == "pet" or key == "stance" then
        entry.content = key == "pet" and self.petHolder or self.stanceHolder
        Mount(entry, entry.content)
        entry.buttons = Sequence(key == "pet" and "PetActionButton" or "ShapeshiftButton",
            key == "pet" and 10 or math.max(1, GetNumShapeshiftForms() or 0))
    elseif def.names then
        entry.buttons = {}
        if key == "bags" and not self.hiddenBags then
            self.hiddenBags = CreateFrame("Frame", nil, UIParent)
            self.hiddenBags:Hide()
        end
        for _, name in ipairs(def.names) do
            local button = _G[name]
            if button then
                self.SaveFrame(button)
                local hidden = key == "bags" and ((module:GetAppearanceSetting("backpackOnly", false) and name ~= "MainMenuBarBackpackButton")
                    or (name == "KeyRingButton" and module:GetAppearanceSetting("hideKeyringButton", true)))
                button:SetParent(hidden and self.hiddenBags or entry.holder)
                local scale = 1
                if key == "bags" then
                    if name:match("^CharacterBag") then scale = self.auxiliaryLayout.bagScale
                    elseif name == "MainMenuBarBackpackButton" then
                        scale = module:GetBackpackBaseScale()
                        if module:GetAppearanceSetting("backpackScaleEnabled", false) then
                            scale = scale * module:GetAppearanceSetting("backpackScale", 1)
                        end
                    end
                end
                button:SetScale(scale)
                if not hidden then entry.buttons[#entry.buttons + 1] = button end
            end
        end
    elseif key == "experience" or key == "reputation" then
        entry.content = key == "experience" and self.xp or self.rep
        Mount(entry, entry.content)
    end
end

function style:LayoutDefaultBags(entry)
    local holder, root = entry.holder, MainMenuBarBackpackButton
    if not root then return end
    self:ApplyPanelPosition(entry)
    root:ClearAllPoints()
    root:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", 0, 0)
    local cfg = self:Config("bags")
    F:LayoutBagSlots(module, self.auxiliaryLayout, cfg.spacingEnabled and cfg.spacing - DefaultSpacing("bags") or 0)
    if KeyRingButton and CharacterBag3Slot then
        KeyRingButton:ClearAllPoints()
        KeyRingButton:SetPoint("RIGHT", CharacterBag3Slot, "LEFT", -6, 0)
    end
    local left, bottom, right, top
    local holderScale = holder:GetEffectiveScale()
    for _, button in ipairs(entry.buttons) do
        local ratio = button:GetEffectiveScale() / holderScale
        local x, y = button:GetLeft() * ratio, button:GetBottom() * ratio
        local r, t = x + button:GetWidth() * ratio, y + button:GetHeight() * ratio
        left, bottom = left and math.min(left, x) or x, bottom and math.min(bottom, y) or y
        right, top = right and math.max(right, r) or r, top and math.max(top, t) or t
    end
    if not left then return end
    local ratio = root:GetEffectiveScale() / holderScale
    local x, y = root:GetLeft() - left / ratio, root:GetBottom() - bottom / ratio
    holder:SetSize(right - left, top - bottom)
    root:ClearAllPoints()
    root:SetPoint("BOTTOMLEFT", holder, "BOTTOMLEFT", x, y)
end

local stackKeys, stackable = {}, {}
for _, def in ipairs(definitions) do
    if not sharedSections[def.key] then
        stackKeys[#stackKeys + 1], stackable[def.key] = def.key, true
    end
end
local function StackBar(key) return stackable[key] == true end
local oppositeSide = {above="below", below="above", left="right", right="left"}
local stackFields = {spacing=true, spacingEnabled=true, scale=true, scaleEnabled=true,
    alphaEnabled=true, alpha=true, mouseover=true, showOnAlt=true, fadeTime=true}

local function StackBounds(frame)
    local l, b, w, h = frame:GetRect()
    if not l or not b then return end
    local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return l*scale, b*scale, (l+w)*scale, (b+h)*scale
end

function style:GetStackBounds(key)
    local entry = self.panels[key]
    if not entry then return end
    if key == "micro" or key == "bags" then
        local l, b, r, t = module:GetAuxiliaryGroupBounds(key)
        if l then return l, b, r, t end
    end
    return StackBounds(entry.holder)
end

local function StackGap(key)
    local cfg = style:Config(key)
    -- Micro-button spacing may be negative to compensate for hit-box padding.
    -- That is not the distance between two separate panels.
    return cfg.spacingEnabled and math.max(0, cfg.spacing or 6) or 6
end

function style:GetStackLink(key)
    if not StackBar(key) then return end
    local link = self:Config(key).stackLink
    if type(link) == "table" and StackBar(link.parent) and link.parent ~= key
        and oppositeSide[link.side]
        and (link.align == "center"
            or ((link.side == "above" or link.side == "below") and (link.align == "left" or link.align == "right"))
            or ((link.side == "left" or link.side == "right") and (link.align == "top" or link.align == "bottom"))) then return link end
end

function style:StackContains(ancestor, key)
    local seen = {}
    while key and not seen[key] do
        if key == ancestor then return true end
        seen[key] = true
        local link = self:GetStackLink(key)
        key = link and link.parent
    end
    return false
end

function style:GetStackMembers(key)
    local members = {[key]=true}
    -- Treat parent links as an undirected component for shared settings.
    for pass=1,#stackKeys do
        local expanded = false
        for _, child in ipairs(stackKeys) do
            local link = self:GetStackLink(child)
            if link and (members[child] or members[link.parent]) then
                if not members[child] or not members[link.parent] then expanded = true end
                members[child], members[link.parent] = true, true
            end
        end
        if not expanded then break end
    end
    return members
end

function style:SetStackSetting(key, field, value)
    for member in pairs(self:GetStackMembers(key)) do
        local cfg = self:Config(member)
        local oldScale = cfg.scaleEnabled and (cfg.scale or 1) or 1
        cfg[field] = value
        local newScale = cfg.scaleEnabled and (cfg.scale or 1) or 1
        if field == "scale" or field == "scaleEnabled" then
            cfg.x, cfg.y = cfg.x * oldScale / newScale, cfg.y * oldScale / newScale
        end
    end
end

function style:DetachStackPanel(key)
    local links = {}
    for _, member in ipairs(stackKeys) do
        local link = self:GetStackLink(member)
        if link and (member == key or link.parent == key) then
            links[member] = link
            self:Config(member).stackLink = nil
        end
    end
    return links
end

function style:CanDetachStackPanel(key)
    if self:GetStackLink(key) then return true end
    local created = module.CreatedPanels
    if created and created.GetAttachedIDs and #created:GetAttachedIDs(key)>0 then return true end
    for _, member in ipairs(stackKeys) do
        local link = self:GetStackLink(member)
        if link and link.parent == key then return true end
    end
    return false
end

function style:NotifyStackChanged()
    local editor = SarychUI.PositionDragPanel
    if editor and editor.RefreshActions then editor:RefreshActions() end
    local options = SarychUI.OptionsCore
    if options and options.ScheduleSmartRefresh then options:ScheduleSmartRefresh(true) end
end

function style:UnstackPanel(key)
    if InCombatLockdown() or self.stackDrag or not self:CanDetachStackPanel(key) then return end
    self:StopStackGroupDrag()
    local created = module.CreatedPanels
    if created and created.DetachFromTarget then created:DetachFromTarget(key) end
    self:DetachStackPanel(key)
    if created and created.Refresh then created:Refresh() end
    self:UpdateStackHighlights()
    self:NotifyStackChanged()
end

function style:GetStackConnectionNote(key)
    local link = self:GetStackLink(key)
    local notes, children = {}, {}
    for _, def in ipairs(definitions) do
        if link and def.key == link.parent then
            notes[#notes + 1] = string.format(SarychUI:T("ui.action_bars.attached_to"), PanelTitle(def))
        end
        local childLink = self:GetStackLink(def.key)
        if childLink and childLink.parent == key then children[#children + 1] = PanelTitle(def) end
    end
    local created = module.CreatedPanels
    if created and created.GetAttachedIDs then
        for _, id in ipairs(created:GetAttachedIDs(key)) do children[#children+1] = created:Title(id) end
    end
    if #children > 0 then
        local textKey = #children == 1 and "ui.action_bars.attached_here_one" or "ui.action_bars.attached_here_many"
        notes[#notes + 1] = string.format(SarychUI:T(textKey), table.concat(children, ", "))
    end
    if #notes > 0 then return table.concat(notes, " · ") end
end

function style:StopStackGroupDrag()
    local moving = self.stackGroupDrag
    self.stackGroupDrag = nil
    if moving then moving.handle:SetScript("OnUpdate", nil) end
end

function style:StartStackGroupDrag(handle)
    if not self.editing or not self.active or InCombatLockdown() or self.stackDrag
        or F:VehicleLayoutBlocked() then return end
    self:StopStackGroupDrag()
    local x, y = GetCursorPosition()
    local moving = {handle=handle, x=x, y=y, positions={},
        centerX=handle.group.centerX, centerY=handle.group.centerY}
    for key in pairs(handle.group.members) do
        local cfg, entry = self:Config(key), self.panels[key]
        local data = entry and SarychUI.DragMode:GetFrameData(entry.id)
        if data and (data.isMoving or data.startFramePosition) then return end
        if entry then
            moving.positions[key] = {x=cfg.x, y=cfg.y, scale=entry.holder:GetEffectiveScale()}
        end
    end
    self.stackGroupDrag = moving
    handle:SetScript("OnUpdate", function() self:UpdateStackGroupDrag() end)
end

function style:UpdateStackGroupDrag()
    local moving = self.stackGroupDrag
    if not moving then return end
    if not self.editing or not self.active or InCombatLockdown() or F:VehicleLayoutBlocked() then
        self:StopStackGroupDrag()
        return
    end
    local x, y = GetCursorPosition()
    local uiScale = UIParent:GetEffectiveScale()
    local dx, dy = x-moving.x, y-moving.y
    local snapX, snapY = SarychUI.DragMode:GetCenterGuideOffsets(
        moving.centerX+dx/uiScale, moving.centerY+dy/uiScale)
    dx, dy = dx+(snapX or 0)*uiScale, dy+(snapY or 0)*uiScale
    self.resolvingStacks = true
    for key, start in pairs(moving.positions) do
        local cfg, entry = self:Config(key), self.panels[key]
        cfg.x, cfg.y = start.x + dx/start.scale, start.y + dy/start.scale
        self:ApplyPanelPosition(entry)
        SarychUI.PositionDragPanel:OnDragPosition(entry.id, cfg.x, cfg.y, cfg.point, cfg.relativePoint)
    end
    self.resolvingStacks = nil
    self:UpdateStackHandles()
end

function style:UpdateStackHandles()
    self.stackHandles = self.stackHandles or {}
    self.stackCenters = self.stackCenters or {}
    local used, centers = 0, 0
    if self.editing and self.active and not InCombatLockdown() and not self.stackDrag then
        for _, group in ipairs(self.stackGroups or {}) do
            local count, left, bottom, right, top, editable = 0
            for key in pairs(group.members) do
                count = count + 1
                local entry = self.panels[key]
                local data = entry and SarychUI.DragMode:GetFrameData(entry.id)
                if data and data.showDragFrame then editable = true end
                if entry and self:Config(key).enabled ~= false and entry.holder:IsVisible() then
                    local l, b, r, t = self:GetStackBounds(key)
                    if l then
                        left, bottom = left and math.min(left,l) or l, bottom and math.min(bottom,b) or b
                        right, top = right and math.max(right,r) or r, top and math.max(top,t) or t
                    end
                end
            end
            if count > 1 and left and editable then
                group.centerX, group.centerY = (left+right)/2, (bottom+top)/2
                centers = centers + 1
                local center = self.stackCenters[centers]
                if not center then
                    local overlay = CreateFrame("Frame", nil, UIParent)
                    overlay:SetSize(8, 8)
                    overlay:SetFrameStrata("DIALOG")
                    overlay:EnableMouse(false)
                    SarychUI.DragMode:CreateCenterMarker(overlay, 8)
                    center = {dragFrame=overlay, settings={centerGuidesOnly=true}}
                    self.stackCenters[centers] = center
                end
                center.dragFrame:ClearAllPoints()
                center.dragFrame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", group.centerX, group.centerY)
                center.dragFrame:Show()
                SarychUI.DragMode:RefreshCenterMarker(center)
                for side=1,2 do
                    used = used + 1
                    local handle = self.stackHandles[used]
                    if not handle then
                        handle = CreateFrame("Frame", nil, UIParent)
                        self.stackHandles[used] = handle
                        handle:SetSize(18, 18)
                        handle:SetFrameStrata("DIALOG")
                        handle:SetFrameLevel(100)
                        handle:EnableMouse(true)
                        local background = handle:CreateTexture(nil, "BACKGROUND")
                        background:SetAllPoints(handle)
                        background:SetTexture(1, 0.84, 0, 1)
                        local label = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                        label:SetPoint("CENTER", handle, "CENTER", 0, 0)
                        label:SetText("+")
                        label:SetTextColor(0.12, 0.09, 0, 1)
                        handle:SetScript("OnMouseDown", function(f, button)
                            if button == "LeftButton" then self:StartStackGroupDrag(f) end
                        end)
                        handle:SetScript("OnMouseUp", function(f, button)
                            if button == "LeftButton" and self.stackGroupDrag and self.stackGroupDrag.handle == f then
                                self:UpdateStackGroupDrag()
                                self:StopStackGroupDrag()
                            end
                        end)
                        handle:SetScript("OnHide", function(f)
                            if self.stackGroupDrag and self.stackGroupDrag.handle == f then self:StopStackGroupDrag() end
                            if GameTooltip and GameTooltip:IsOwned(f) then GameTooltip:Hide() end
                        end)
                        handle:SetScript("OnEnter", function(f)
                            if GameTooltip then
                                GameTooltip:SetOwner(f, "ANCHOR_TOP")
                                GameTooltip:SetText(SarychUI:T("ui.action_bars.move_stack"))
                                GameTooltip:Show()
                            end
                        end)
                        handle:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
                    end
                    handle.group = group
                    handle:ClearAllPoints()
                    handle:SetPoint("CENTER", UIParent, "BOTTOMLEFT", side == 1 and left-15 or right+15, (bottom+top)/2)
                    handle:Show()
                end
            end
        end
    end
    for i=used+1,#self.stackHandles do self.stackHandles[i]:Hide() end
    for i=centers+1,#self.stackCenters do self.stackCenters[i].dragFrame:Hide() end
end

function style:UpdateStackHighlights(previewKey, preview)
    -- Cache components when links/layout change, not on every fade tick.
    self.stackGroups, self.stackGroupByKey = {}, {}
    for _, key in ipairs(stackKeys) do
        if not self.stackGroupByKey[key] then
            local group = {members=self:GetStackMembers(key)}
            self.stackGroups[#self.stackGroups + 1] = group
            for member in pairs(group.members) do self.stackGroupByKey[member] = group end
        end
    end
    self:UpdateStackHandles()
    local drag = SarychUI.DragMode
    if not drag or not drag.SetStackHighlight then return end
    local marked = {}
    for _, key in ipairs(stackKeys) do
        local link = self:GetStackLink(key)
        if link then marked[key], marked[link.parent] = true, true end
    end
    for _, key in ipairs(stackKeys) do
        local entry = self.panels[key]
        if entry then drag:SetStackHighlight(entry.id, marked[key]) end
    end
    if module.CreatedPanels then module.CreatedPanels:UpdateDockHighlights(nil,nil,true) end
end

function style:ResolveStackPositions()
    if self.resolvingStacks or not self.active or InCombatLockdown() then return end
    self.resolvingStacks = true
    local done, visiting = {}, {}
    local function place(key)
        if done[key] then return end
        if visiting[key] then self:Config(key).stackLink = nil; return end
        visiting[key] = true
        local link, entry = self:GetStackLink(key), self.panels[key]
        if link and entry and self.panels[link.parent] then
            place(link.parent)
            -- A malformed saved cycle may have been broken above.
            link = self:GetStackLink(key)
            local data = SarychUI.DragMode:GetFrameData(entry.id)
            if link and not (data and data.isMoving) then
                local parent = self.panels[link.parent].holder
                local pl, pb, pr, pt = self:GetStackBounds(link.parent)
                local l, b, r, t = self:GetStackBounds(key)
                if pl and l then
                    local gap = StackGap(link.parent)
                        * parent:GetEffectiveScale()/UIParent:GetEffectiveScale()
                    local x, y
                    if link.side == "above" or link.side == "below" then
                        x = link.align == "left" and pl+(r-l)/2
                            or link.align == "right" and pr-(r-l)/2 or (pl+pr)/2
                        y = link.side == "above" and pt+gap+(t-b)/2 or pb-gap-(t-b)/2
                    else
                        x = link.side == "right" and pr+gap+(r-l)/2 or pl-gap-(r-l)/2
                        y = link.align == "top" and pt-(t-b)/2
                            or link.align == "bottom" and pb+(t-b)/2 or (pb+pt)/2
                    end
                    local anchor = self:GetPanelAnchor(key)
                    local al, ab = StackBounds(anchor)
                    local ratio = entry.holder:GetEffectiveScale()/UIParent:GetEffectiveScale()
                    local cfg = self:Config(key)
                    cfg.point, cfg.relativePoint = "CENTER", "BOTTOMLEFT"
                    -- x/y describe the artwork centre; the holder can include
                    -- asymmetric mouse padding and differently scaled buttons.
                    local hl, hb, hr, ht = StackBounds(entry.holder)
                    cfg.x = (x + (hl+hr-l-r)/2 - al)/ratio
                    cfg.y = (y + (hb+ht-b-t)/2 - ab)/ratio
                    entry.stackPosition = {point=cfg.point, relativePoint=cfg.relativePoint, x=cfg.x, y=cfg.y}
                    self:ApplyPanelPosition(entry)
                    local panel = SarychUI.PositionDragPanel
                    if panel then panel:OnDragPosition(entry.id, cfg.x, cfg.y, cfg.point, cfg.relativePoint) end
                end
            end
        end
        visiting[key], done[key] = nil, true
    end
    for _, key in ipairs(stackKeys) do place(key) end
    self.resolvingStacks = nil
end

function style:FindStackSnap(key, data)
    if not StackBar(key) or not self.editing then return end
    local entry = self.panels[key]
    local l, b, r, t = self:GetStackBounds(key)
    if not l then return end
    local moving = self.stackDrag
    if moving and moving.key == key and moving.left
        and (math.abs(l-moving.left) > 0.5 or math.abs(b-moving.bottom) > 0.5) then moving.moved = true end
    local limit, best = data.settings.snapDistance or 8
    local function occupied(parent, dx, dy)
        -- A short panel occupies only its rectangle, not the entire edge of
        -- its neighbour. Check the proposed position against the linked block
        -- so opposite ends of the same edge can accept separate panels.
        for member in pairs(self:GetStackMembers(parent)) do
            local other = self.panels[member]
            if member ~= key and member ~= parent and other
                and self:Config(member).enabled ~= false and other.holder:IsVisible() then
                local ol, ob, oright, ot = self:GetStackBounds(member)
                if ol and math.min(r+dx, oright)-math.max(l+dx, ol) > .001
                    and math.min(t+dy, ot)-math.max(b+dy, ob) > .001 then return true end
            end
        end
    end
    for _, otherKey in ipairs(stackKeys) do
        local other = self.panels[otherKey]
        local target = other and SarychUI.DragMode:GetFrameData(other.id)
        if otherKey ~= key and other and target and target.showDragFrame
            and target.dragFrame and target.dragFrame:IsShown()
            and self:Config(otherKey).enabled ~= false and other.holder:IsVisible()
            and not self:StackContains(key, otherKey) then
            local ol, ob, oright, ot = self:GetStackBounds(otherKey)
            if ol then
                local gap = StackGap(otherKey)
                    * other.holder:GetEffectiveScale()/UIParent:GetEffectiveScale()
                for _, candidate in ipairs({{"above",ot+gap-b},{"below",ob-gap-t},
                    {"left",ol-gap-r},{"right",oright+gap-l}}) do
                    local side, offset = candidate[1], candidate[2]
                    if math.abs(offset) <= limit then
                        -- Prefer centres on ties; support different row widths too.
                        local vertical = side == "above" or side == "below"
                        local alignments = vertical
                            and {{"center",(ol+oright-l-r)/2},{"left",ol-l},{"right",oright-r}}
                            or {{"center",(ob+ot-b-t)/2},{"bottom",ob-b},{"top",ot-t}}
                        for _, alignment in ipairs(alignments) do
                            local dx, dy = vertical and alignment[2] or offset, vertical and offset or alignment[2]
                            local score = dx*dx+dy*dy
                            if math.abs(alignment[2]) <= limit and (not best or score < best.score)
                                and not occupied(otherKey, dx, dy) then
                                best = {parent=otherKey, targetId=other.id, side=side, align=alignment[1], dx=dx, dy=dy, score=score}
                            end
                        end
                    end
                end
            end
        end
    end
    self:UpdateStackHighlights(key, best)
    if best then return best.dx, best.dy, best end
end

function style:FinishStackDrag(key, target)
    local moving = self.stackDrag
    self.stackDrag = nil
    if moving and moving.key == key and not moving.moved then
        for member, link in pairs(moving.oldLinks) do self:Config(member).stackLink = link end
        local cfg = self:Config(key)
        cfg.point, cfg.relativePoint, cfg.x, cfg.y = unpack(moving.position)
    elseif target and not self:StackContains(key, target.parent) then
        self:Config(key).stackLink = {parent=target.parent, side=target.side, align=target.align}
        local cfg = self:Config(target.parent)
        -- Capture the target before propagating: it is now part of the same component.
        local inherited = {}
        for field in pairs(stackFields) do inherited[field] = cfg[field] end
        for field in pairs(stackFields) do self:SetStackSetting(key, field, inherited[field]) end
    end
    self:Layout()
    self:UpdateStackHighlights()
    self:NotifyStackChanged()
end

function style:PanelPositionEdited(entry)
    if self.resolvingStacks then return end
    local data = SarychUI.DragMode:GetFrameData(entry.id)
    if StackBar(entry.def.key) and not (data and data.justDragged) then
        local cfg, last = self:Config(entry.def.key), entry.stackPosition
        -- Closing or switching the editor also reapplies its unchanged draft.
        if not last or cfg.point ~= last.point or cfg.relativePoint ~= last.relativePoint
            or math.abs((cfg.x or 0)-last.x) > 0.001 or math.abs((cfg.y or 0)-last.y) > 0.001 then
            if next(self:DetachStackPanel(entry.def.key)) then self:NotifyStackChanged() end
        end
    end
    self:ApplyPanelPosition(entry)
    self:ResolveStackPositions()
    self:UpdateStackHighlights()
end

function style:RegisterMover(entry)
    local drag = SarychUI.DragMode
    if not drag or not SarychUI.PositionDragPanel then return end
    local key = entry.def.key
    if key == "fps" then
        module:RegisterFpsMover(entry.holder, entry.id, PanelTitle(entry.def))
        return
    end
    drag:RegisterPositionEditor(entry.id, entry.holder, {
        title=PanelTitle(entry.def), getConfig=function() return self:Config(key) end,
        getEnabled=entry.def.region and GryphonsEnabled or function() return self:IsPanelEnabled(key) end,
        setEnabled=not entry.def.region and function(value) self:SetPanelEnabled(key, value) end or nil,
        enabledLocked=function() return not self.active or RequiresRight(key) or F:VehicleLayoutBlocked() end,
        getDefaultPosition=function()
            if entry.def.region then return entry.def.x, 0, "BOTTOM", "BOTTOM" end
            if key == "bags" or key == "micro" then return self:GetDefaultAuxiliaryPosition(entry) end
            return DefaultPosition(key)
        end,
        min=-4000, max=4000, preciseOffsets=true,
        onApply=function() self:PanelPositionEdited(entry) end,
        notifyPreview=function() self:PanelPositionEdited(entry) end,
        canDetach=StackBar(key) and function() return self:CanDetachStackPanel(key) end or nil,
        onDetach=StackBar(key) and function() self:UnstackPanel(key) end or nil,
    }, { snapGroup="freePanels", clampToScreen=false,
        getStackMembers=function() return F:GetStackFrameIds(entry.id) end,
        liveDragBounds=key == "micro" or key == "bags",
        getDragBounds=(key == "micro" or key == "bags") and function() return module:GetAuxiliaryGroupBounds(key) end or nil,
        getSnapOffsets=StackBar(key) and function(data) return self:FindStackSnap(key, data) end or nil,
        skipGridSnap=function() return self:GetStackLink(key) ~= nil end,
        onDragStart=StackBar(key) and function()
            self:StopStackGroupDrag()
            local cfg = self:Config(key)
            local left, bottom = self:GetStackBounds(key)
            self.stackDrag = {key=key, oldLinks=self:DetachStackPanel(key), left=left, bottom=bottom,
                position={cfg.point, cfg.relativePoint, cfg.x, cfg.y}}
            self:UpdateStackHighlights()
        end or nil,
        onDragUpdate=StackBar(key) and function(data)
            self:ResolveStackPositions()
            local _, _, target = self:FindStackSnap(key, data)
            data.previewAttachment = target
        end or nil,
        onDragStop=StackBar(key) and function(target) self:FinishStackDrag(key, target) end or nil,
        onDragCancel=StackBar(key) and function()
            if self.stackDrag and self.stackDrag.key == key then
                for member, link in pairs(self.stackDrag.oldLinks) do self:Config(member).stackLink = link end
                self.stackDrag = nil
                self.runtime:RequestLayout()
                self:UpdateStackHighlights()
            end
        end or nil,
        relativeTo=self:GetPanelAnchor(key), getPoint=function()
            local cfg = self:Config(key)
            return {cfg.point, self:GetPanelAnchor(key), cfg.relativePoint, cfg.x, cfg.y}
        end })
    drag:RefreshDragOverlay(entry.id)
end

function style:ApplyPanelPosition(entry)
    if not self.active or InCombatLockdown() then return end
    local drag = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(entry.id)
    if drag and drag.isMoving then return end
    if entry.def.key == "fps" then module:SetFpsPosition(); return end
    local cfg, holder = self:Config(entry.def.key), entry.holder
    local key = entry.def.key
    local canScale = key ~= "pages" and key ~= "experience" and key ~= "reputation"
    holder:SetScale(canScale and cfg.scaleEnabled and cfg.scale or 1)
    if drag and drag.frame == holder and drag.ApplyAnchor then
        drag:ApplyAnchor(cfg.point or "CENTER", cfg.relativePoint or "BOTTOM", cfg.x or 0, cfg.y or 0, self:GetPanelAnchor(key))
    else
        holder:ClearAllPoints()
        local setPoint = drag and drag.originalSetPoint or holder.SetPoint
        setPoint(holder, cfg.point or "CENTER", self:GetPanelAnchor(key), cfg.relativePoint or "BOTTOM", cfg.x or 0, cfg.y or 0)
    end
    if StackBar(key) then
        entry.stackPosition = {point=cfg.point, relativePoint=cfg.relativePoint, x=cfg.x, y=cfg.y}
    end
    if drag then SarychUI.DragMode:RefreshDragOverlay(entry.id) end
end

function style:GetDefaultAuxiliaryPosition(entry)
    local key, holder = entry.def.key, entry.holder
    if key ~= "bags" and key ~= "micro" then return end
    local root = key == "bags" and MainMenuBarBackpackButton or CharacterMicroButton
    if not root then return end
    local point, relative, _, x, y = F:GetAuxiliaryDefaultPoint(key, self.auxiliaryLayout)
    local uiScale = UIParent:GetEffectiveScale()
    local relativeScale = relative:GetEffectiveScale() / uiScale
    local rootScale = root:GetEffectiveScale() / uiScale
    local holderScale = holder:GetEffectiveScale() / uiScale
    local rx, ry = relative:GetCenter(), relative:GetBottom()
    local rootX, rootY = point == "BOTTOMRIGHT" and root:GetRight() or root:GetLeft(), root:GetBottom()
    local cx, cy = holder:GetCenter()
    if not rx or not ry or not rootX or not rootY or not cx or not cy then return end
    local dx = rx * relativeScale + x - rootX * rootScale
    local dy = ry * relativeScale + y - rootY * rootScale
    return (cx * holderScale + dx - UIParent:GetRight()) / holderScale,
        (cy * holderScale + dy - UIParent:GetBottom()) / holderScale, "CENTER", "BOTTOMRIGHT"
end

function style:AlignDefaultAuxiliaryPosition(entry)
    local cfg = self:Config(entry.def.key)
    if not cfg.defaultPositionPending then return end
    local x, y, point, relative = self:GetDefaultAuxiliaryPosition(entry)
    if not x then return end
    cfg.x, cfg.y, cfg.point, cfg.relativePoint = x, y, point, relative
    cfg.defaultPositionPending = nil
    self:ApplyPanelPosition(entry)
end

function style:LayoutPanel(entry)
    local key, cfg = entry.def.key, self:Config(entry.def.key)
    if key == "fps" then
        self:SyncFpsMover()
        if self:IsPanelEnabled(key) then
            entry.holder:Show()
        else
            entry.holder:Hide()
            if FramerateLabel then FramerateLabel:Hide() end
            if FramerateText then FramerateText:Hide() end
        end
        self:RegisterMover(entry)
        return
    end
    local keepBagX, keepBagY
    if key == "bags" then
        local backpackOnly = module:GetAppearanceSetting("backpackOnly", false) == true
        local keyringVisible = KeyRingButton ~= nil and not backpackOnly
            and not module:GetAppearanceSetting("hideKeyringButton", true)
        local root = MainMenuBarBackpackButton
        local visibilityChanged = (entry.keyringVisible ~= nil and entry.keyringVisible ~= keyringVisible)
            or (entry.backpackOnly ~= nil and entry.backpackOnly ~= backpackOnly)
        if root and visibilityChanged
            and not cfg.defaultPositionPending then
            local x, y = root:GetLeft(), root:GetBottom()
            if x and y then
                local ratio = root:GetEffectiveScale() / UIParent:GetEffectiveScale()
                keepBagX, keepBagY = x * ratio, y * ratio
            end
        end
        entry.keyringVisible = keyringVisible
        entry.backpackOnly = backpackOnly
    end
    self:CollectButtons(entry)
    local w, h = 36, 36
    if key == "pet" or key == "stance" then w, h = 30, 30
    elseif key == "micro" then w, h = 28, 58
    elseif key == "bags" then w, h = 37, 37
    elseif key == "pages" then w, h = 32, 32 end
    if key == "experience" or key == "reputation" then
        local width, height = self:GetStatusBarSize(key)
        entry.holder:SetSize(width, height)
        entry.content:SetSize(width, height)
    elseif key == "bags" and (not cfg.rowsEnabled or cfg.rows == 1)
        and (not cfg.growthEnabled or (cfg.growX == "LEFT" and cfg.growY == "DOWN")) then
        self:LayoutDefaultBags(entry)
    else
        local geometry = {rows=cfg.rowsEnabled and cfg.rows or DefaultRows(key),
            spacing=cfg.spacingEnabled and cfg.spacing or DefaultSpacing(key),
            growX=cfg.growthEnabled and cfg.growX or (key == "bags" and "LEFT" or "RIGHT"),
            growY=cfg.growthEnabled and cfg.growY or "DOWN"}
        if key == "pages" then geometry = {rows=2, spacing=6, growX="RIGHT", growY="DOWN"} end
        F:LayoutButtonGrid(entry.holder, entry.buttons, geometry, w, h)
        if entry.content then entry.content:SetSize(entry.holder:GetWidth(), entry.holder:GetHeight()) end
        if key == "bar1" then
            -- Bonus buttons keep their native parent/visibility; only geometry
            -- mirrors the main row. Thus druid/rogue/warrior paging is untouched.
            F:LayoutButtonGrid(entry.holder, Sequence("BonusActionButton", 12), geometry, w, h)
        elseif key == "pages" and MainMenuBarPageNumber then
            self.SaveFrame(MainMenuBarPageNumber)
            MainMenuBarPageNumber:SetParent(entry.holder)
            MainMenuBarPageNumber:ClearAllPoints()
            MainMenuBarPageNumber:SetPoint("CENTER", entry.holder, "CENTER", 0, 0)
        elseif key == "stance" and F:HasTotemBar() then
            entry.holder:SetSize(math.max(entry.holder:GetWidth(), 230), 30)
            F:LayoutTotemBar(self, entry.holder, -entry.holder:GetWidth()/2, 0)
        end
    end
    self:ApplyPanelPosition(entry)
    if keepBagX then
        -- Resizing the centred mover for hidden bags/keyring must not move the backpack.
        -- Save the new mover centre, while keeping the backpack on screen.
        local root, holder = MainMenuBarBackpackButton, entry.holder
        local rootRatio = root:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local holderRatio = holder:GetEffectiveScale() / UIParent:GetEffectiveScale()
        cfg.x = cfg.x + (keepBagX - root:GetLeft() * rootRatio) / holderRatio
        cfg.y = cfg.y + (keepBagY - root:GetBottom() * rootRatio) / holderRatio
        self:ApplyPanelPosition(entry)
    end
    self:AlignDefaultAuxiliaryPosition(entry)
    if key == "micro" then
        entry.playerLayout = {}
        for _, button in ipairs(entry.buttons) do
            entry.playerLayout[#entry.playerLayout + 1] = {button=button, point={button:GetPoint()}, scale=button:GetScale()}
        end
    end
    -- The native parent hides only after its slide finishes. A [vehicleui]
    -- visibility driver would cut that animation off at the first frame.
    local disabled = not self:IsPanelEnabled(key)
    local rule = disabled and "hide" or "show"
    if entry.visibilityRule ~= rule then
        RegisterStateDriver(entry.holder, "visibility", rule)
        entry.visibilityRule = rule
    end
    self:RegisterMover(entry)
end

function style:LayoutBagsAndMicroMenu()
    if not self.active or not self.runtime:CanLayout() then return end
    -- The ordinary auxiliary service delegates here; no second parent/position
    -- owner is allowed to rebuild these independent groups.
    for _, def in ipairs(definitions) do
        if def.key == "micro" or def.key == "bags" then self:LayoutPanel(self:EnsurePanel(def)) end
    end
end

local function MatchesPlayerLayout(button, holder, saved)
    if button:GetParent() ~= holder or button:GetScale() ~= saved.scale or button:GetNumPoints() ~= 1 then return false end
    local point, parent, relative, x, y = button:GetPoint(1)
    local p = saved.point
    return point == p[1] and parent == p[2] and relative == p[3] and x == p[4] and y == p[5]
end

function style:PositionPlayerMicroMenu()
    -- FrameXML reparents the micro buttons on vehicle exit, even in combat.
    -- Restore the saved player geometry immediately, without running a full
    -- protected-bar layout or altering the animation's current position.
    local entry = self.panels.micro
    for _, saved in ipairs(entry and entry.playerLayout or {}) do
        local button = saved.button
        if (not InCombatLockdown() or not (button.IsProtected and button:IsProtected()))
            and not MatchesPlayerLayout(button, entry.holder, saved) then
            if button:GetParent() ~= entry.holder then button:SetParent(entry.holder) end
            button:SetScale(saved.scale)
            button:ClearAllPoints()
            button:SetPoint(unpack(saved.point))
        end
    end
    self.runtime:RequestLayout()
end
-- Registration stores callbacks by value; point it at the overridden method.
style.runtime.options.positionMicroMenu = style.PositionPlayerMicroMenu

-- The full layout waits for native art. Stock/binding anchors can return
-- independently when combat ends, before that delay expires.
local centralEvent = style.runtime.options.onEvent
style.runtime.options.onEvent = function(self, event, ...)
    centralEvent(self, event, ...)
    if event == "PLAYER_REGEN_ENABLED" and not InCombatLockdown() and not F:VehicleLayoutBlocked() then
        self:PositionPlayerMicroMenu()
    end
end

function style:PositionVehicleMicroMenu()
    -- FrameXML moves only the first buttons of its two vehicle rows; the other
    -- buttons normally follow a chain. Restore that chain after our free grid.
    local previous
    for _, name in ipairs({"CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton",
        "AchievementMicroButton", "QuestLogMicroButton", "SocialsMicroButton", "PVPMicroButton",
        "LFDMicroButton", "MainMenuMicroButton", "HelpMicroButton"}) do
        local button = _G[name]
        if button then
            if previous and name ~= "SocialsMicroButton"
                and (not InCombatLockdown() or not (button.IsProtected and button:IsProtected())) then
                button:ClearAllPoints()
                button:SetPoint("BOTTOMLEFT", previous, "BOTTOMRIGHT", -3, 0)
            end
            previous = button
        end
    end
end
style.runtime.options.positionVehicleMicroMenu = style.PositionVehicleMicroMenu

local gryphonMovers = {}
local function ReleaseGryphon(entry)
    if SarychUI.PositionDragPanel then SarychUI.PositionDragPanel:UnregisterFrame(entry.id) end
    if SarychUI.DragMode then SarychUI.DragMode:UnregisterFrame(entry.id) end
    entry.holder:Hide()
end

function style:LayoutGryphons()
    if not self.runtime:CanLayout() then return end
    local visible = GryphonsEnabled()
    for _, def in ipairs(gryphons) do
        local region, entry = _G[def.region], gryphonMovers[def.key]
        if region and visible then
            -- Only move an empty frame. The native texture keeps its parent,
            -- mirrored UVs, draw layer and interface tint.
            if not entry then
                local holder = CreateFrame("Frame", nil, self:GetPanelAnchor(def.key))
                holder:EnableMouse(false)
                entry = {def=def, holder=holder, id="FreePanel_" .. def.key}
                gryphonMovers[def.key] = entry
            end
            local holder = entry.holder
            holder:SetSize(region:GetWidth(), region:GetHeight())
            self:ApplyPanelPosition(entry)
            holder:Show()
            if SarychUI.DragMode and not SarychUI.DragMode:GetFrameData(entry.id) then
                self:RegisterMover(entry)
            end
            if select(2, region:GetPoint()) ~= holder then
                region:ClearAllPoints()
                region:SetPoint("CENTER", holder, "CENTER", 0, 0)
            end
            region:SetAlpha(1)
            region:Show()
        elseif region then
            region:Hide()
            if entry and entry.holder:IsShown() then
                local group = SarychUI.DragMode and SarychUI.DragMode.editGroup
                if group and group.members[entry.id] then SarychUI.DragMode:EndGroupEdit() end
                entry.holder:Hide()
            end
        end
    end
end

local baseLayout, baseUpdate, baseEnable, baseDisable = style.Layout, style.UpdateBars, style.Enable, style.Disable
function style:Layout()
    if self.layingOut or not self.runtime:CanLayout() then return end
    if self.layoutPending and (self.layoutDelay or 0) > 0 then
        self:PositionPlayerMicroMenu()
        return
    end
    self.layingOut = true
    self:SyncNativePanels()
    baseLayout(self)
    self:LayoutGryphons()
    if self.rightHolder then self.rightHolder:EnableMouse(false); self.rightHolder:Hide() end
    for _, def in ipairs(definitions) do self:LayoutPanel(self:EnsurePanel(def)) end
    self:UpdateExtraActionGrid(true)
    self:ResolveStackPositions()
    self:UpdateStackHighlights()
    self:UpdateVisibility(0, true)
    self.layingOut = false
end

function style:UpdateBars()
    baseUpdate(self)
    if not self.active or not self.xp then return end
    self:ApplyStatusBarAppearance(self.xp, "experience")
    self:ApplyStatusBarAppearance(self.rep, "reputation")
end

-- Keep the central adapter's values, tooltips and visibility. Only its artwork
-- changes, using the same atlas slices as the existing classic/BFA bars.
function style:ApplyStatusBarAppearance(bar, key, sample)
    local appearance = self:GetStatusBarAppearance(key)
    local width, height = self:GetStatusBarSize(key)
    local xp = key == "experience"
    local hidden = module:GetAppearanceSetting(xp and "hideExperienceOverlayTextures" or "hideReputationOverlayTextures", false)
    bar:SetSize(width, height)
    bar.Bar:SetStatusBarColor(1, 1, 1)
    if appearance == "dragon" then
        bar.Background:SetTexture(CENTRAL_MEDIA .. "xp\\Background")
        bar.Background:SetTexCoord(0, width / 842, 0, 1)
        if hidden then bar.Border:Hide() else bar.Border:Show() end
    else
        bar.Background:SetTexture(0, 0, 0, 0.5)
        bar.Background:SetTexCoord(0, 1, 0, 1)
        bar.Border:Hide()
        local barPath = "Interface\\TargetingFrame\\UI-StatusBar"
        bar.Bar:SetStatusBarTexture(barPath)
        if xp then
            if GetRestState() == 1 then bar.Bar:SetStatusBarColor(0, 0.39, 0.88)
            else bar.Bar:SetStatusBarColor(0.58, 0, 0.55) end
        else
            local _, standing = GetWatchedFactionInfo()
            local color = standing and FACTION_BAR_COLORS and FACTION_BAR_COLORS[standing]
            bar.Bar:SetStatusBarColor(color and color.r or 0.2, color and color.g or 0.8, color and color.b or 0.3)
        end
    end
    if appearance ~= "dragon" and not bar.OverlaySlices then
        bar.OverlaySlices = {}
        for i = 1, 4 do bar.OverlaySlices[i] = bar.Bar:CreateTexture(nil, "OVERLAY") end
    end
    for i, texture in ipairs(bar.OverlaySlices or {}) do
        if appearance == "dragon" then texture:Hide()
        else
            local path = xp and "Interface\\MainMenuBar\\UI-MainMenuBar-Dwarf"
                or "Interface\\PaperDollInfoFrame\\UI-ReputationWatchBar"
            if appearance == "bfa" then path = BFA_MEDIA .. (xp and "experience_bar.blp" or "reputation_bar.blp") end
            texture:SetTexture(path)
            -- BFA atlases contain three full runs and a 38px end cap, not four
            -- equal quarters. Reputation stores these runs in reverse order.
            local slice = appearance == "bfa" and not xp and (5 - i) or i
            local top = xp and (0.79296875 - (slice - 1) * 0.25) or ((slice - 1) * 0.171875)
            local sliceWidth = appearance == "bfa" and i == 4 and 38 or 256
            texture:SetTexCoord(0, sliceWidth / 256, top, top + (xp and 0.0390625 or 0.171875))
            texture:SetSize(sliceWidth, xp and 10 or 11)
            texture:ClearAllPoints()
            texture:SetPoint("TOPLEFT", bar, "TOPLEFT", (i - 1) * 256 - (appearance == "bfa" and 1 or 0), xp and 0 or 2)
            if hidden then texture:Hide() else texture:Show() end
        end
    end
    if xp then
        bar.Rested:SetStatusBarColor(1, 1, 1)
        bar.Rested:SetStatusBarTexture(CENTRAL_MEDIA .. "xp\\RestedBackground")
        bar.Rested:SetAlpha(0.69)
        if appearance == "dragon" then
            bar.Mark:SetSize(14, height + 6)
            bar.Mark:SetTexture(CENTRAL_MEDIA .. "uiexperiencebar")
            bar.Mark:SetTexCoord(587/2048, 599/2048, 44/64, 60/64)
        else
            local barPath = "Interface\\TargetingFrame\\UI-StatusBar"
            bar.Rested:SetStatusBarTexture(barPath)
            bar.Rested:SetStatusBarColor(0, 0.39, 0.88)
            bar.Rested:SetAlpha(0.3)
            bar.Mark:SetSize(32, 32)
            bar.Mark:SetTexture("Interface\\MainMenuBar\\UI-ExhaustionTickNormal")
            bar.Mark:SetTexCoord(0, 1, 0, 1)
        end
        local value, maximum, rested = UnitXP("player") or 0, UnitXPMax("player") or 0, GetXPExhaustion() or 0
        if sample then value, maximum, rested = sample.value, sample.maximum, sample.rested end
        if maximum > 0 and rested > 0 and value + rested < maximum
            and not module:GetAppearanceSetting("hideExhaustionTick", false) then
            bar.Mark:ClearAllPoints()
            bar.Mark:SetPoint("CENTER", bar, "LEFT", (value + rested) / maximum * width, 0)
            bar.Mark:Show()
        else bar.Mark:Hide() end
    end
end

local EMPTY_ALPHA_CONFIG = {}
local function UpdateFpsRegionAlpha(entry, region, alpha)
    if not region then return end
    local original = entry.originalAlpha[region]
    if original == nil then original = region:GetAlpha(); entry.originalAlpha[region] = original end
    local value = original * alpha
    if math.abs(region:GetAlpha() - value) > .000001 then region:SetAlpha(value) end
end

function style:UpdateVisibility(elapsed, immediate)
    self:UpdateExtraActionGrid()
    if self.editing then
        for _, center in ipairs(self.stackCenters or EMPTY_ALPHA_CONFIG) do
            if center.dragFrame:IsShown() then SarychUI.DragMode:RefreshCenterMarker(center) end
        end
    end
    local cursorX, cursorY
    if GetCursorPosition then
        cursorX, cursorY = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        cursorX, cursorY = cursorX / scale, cursorY / scale
    end
    for _, group in ipairs(self.stackGroups or EMPTY_ALPHA_CONFIG) do
        local left, bottom, right, top
        group.hovered = false
        for key in pairs(group.members) do
            local entry, cfg = self.panels[key], self:Config(key)
            if entry and cfg.enabled ~= false and cfg.alphaEnabled and cfg.mouseover
                and entry.holder:IsVisible() and (not entry.content or entry.content:IsVisible()) then
                if MouseIsOver(entry.holder) then group.hovered = true end
                local l, b, r, t = StackBounds(entry.holder)
                if l then
                    left, bottom = left and math.min(left,l) or l, bottom and math.min(bottom,b) or b
                    right, top = right and math.max(right,r) or r, top and math.max(top,t) or t
                end
            end
        end
        -- A continuous hover area includes the gaps between connected panels.
        if cursorX and left and cursorX >= left and cursorX <= right
            and cursorY >= bottom and cursorY <= top then group.hovered = true end
    end
    for key, entry in pairs(self.panels) do
        local cfg, holder = self:Config(key), entry.holder
        local noAlpha = key == "pages" or key == "experience" or key == "reputation" or key == "fps"
        local group = self.stackGroupByKey and self.stackGroupByKey[key]
        F:UpdatePanelAlpha(entry, noAlpha and EMPTY_ALPHA_CONFIG or cfg, self.editing, elapsed, immediate,
            group and group.hovered)
        if key == "fps" then
            -- Opacity does not require reparenting or resizing native text.
            entry.originalAlpha = entry.originalAlpha or {}
            local alpha = holder:GetAlpha()
            UpdateFpsRegionAlpha(entry, FramerateLabel, alpha)
            UpdateFpsRegionAlpha(entry, FramerateText, alpha)
            local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(entry.id)
            if data and data.isMoving then
                local bx, by = module:GetFpsBasePosition()
                local ratio = FpsCoordinateScale()
                module:SetFpsPosition(holder:GetLeft() / ratio - bx, holder:GetBottom() / ratio - by)
            elseif self.editing then
                self:SyncFpsMover()
            end
        end
    end
end

function style:ToggleMovers(key)
    if not self.active or InCombatLockdown() or F:VehicleLayoutBlocked() then return end
    local drag = SarychUI.DragMode
    if self.editing then drag:EndGroupEdit(); return end
    self:Layout()
    local ids = {}
    for _, def in ipairs(definitions) do
        local entry = self.panels[def.key]
        local enabled = self:IsPanelEnabled(def.key)
        if entry and (not key or def.key == key) and enabled then
            ids[#ids + 1] = entry.id
        end
    end
    if GryphonsEnabled() then
        for _, def in ipairs(gryphons) do
            local entry = gryphonMovers[def.key]
            if entry and (not key or key == def.key) then ids[#ids + 1] = entry.id end
        end
    end
    if not key and module.CreatedPanels then
        module.CreatedPanels:Refresh()
        module.CreatedPanels:AppendMovers(ids)
    end
    self.editing = true
    if not drag:BeginGroupEdit(ids, function()
        self.editing = false
        self:StopStackGroupDrag()
        self:UpdateStackHandles()
        module:SetFpsPosition()
        self:UpdateVisibility(0, true)
        self.runtime:RequestLayout()
    end) then self.editing = false end
    self:UpdateStackHighlights()
    self:UpdateVisibility(0, true)
end

function style:Enable()
    if self.active or InCombatLockdown() then return end
    module:WatchNativeActionBars()
    baseEnable(self)
    self.fadeController = self.fadeController or CreateFrame("Frame")
    self.fadeController:SetScript("OnUpdate", function(_, elapsed) self:UpdateVisibility(elapsed) end)
    self.fadeController:RegisterEvent("UNIT_ENTERING_VEHICLE")
    self.fadeController:RegisterEvent("CVAR_UPDATE")
    self.fadeController:RegisterEvent("PLAYER_REGEN_ENABLED")
    self.fadeController:RegisterEvent("PLAYER_ENTERING_WORLD")
    self.fadeController:SetScript("OnEvent", function(_, event, unit)
        if event == "UNIT_ENTERING_VEHICLE" then
            if unit == "player" and self.editing then SarychUI.DragMode:EndGroupEdit() end
        else self:UpdateExtraActionGrid(true) end
    end)
    self.fadeController:Show()
    SarychUI.AltMode:RegisterCallback("freeActionPanels", function()
        if self.active then self:UpdateVisibility(0) end
    end)
    if module.UpdateAllHotkeys then module:UpdateAllHotkeys() end
    if module.UpdateAllMacroNames then module:UpdateAllMacroNames() end
    if module.ApplyButtonBorderAlpha then module.ApplyButtonBorderAlpha() end
end

function style:Disable()
    if not self.active or InCombatLockdown() then return end
    SarychUI.AltMode:UnregisterCallback("freeActionPanels")
    if self.editing then SarychUI.DragMode:EndGroupEdit() end
    for button in pairs(gridReferences) do UpdateActionGrid(button, false) end
    self.extraGridShown = nil
    if self.fadeController then
        self.fadeController:SetScript("OnUpdate", nil)
        self.fadeController:UnregisterAllEvents()
        self.fadeController:Hide()
    end
    for _, entry in pairs(self.panels) do
        if SarychUI.PositionDragPanel then SarychUI.PositionDragPanel:UnregisterFrame(entry.id) end
        if SarychUI.DragMode then SarychUI.DragMode:UnregisterFrame(entry.id) end
        if entry.def.key ~= "fps" then UnregisterStateDriver(entry.holder, "visibility") end
        entry.visibilityRule = nil
        entry.holder:Hide()
        if entry.originalAlpha then
            for region, alpha in pairs(entry.originalAlpha) do region:SetAlpha(alpha) end
            entry.originalAlpha = nil
        end
    end
    for _, entry in pairs(gryphonMovers) do ReleaseGryphon(entry) end
    baseDisable(self)
end

-- Layout remains authoritative after cosmetic refreshes and native micro-menu
-- updates. All protected mutations still pass through Runtime:CanLayout().
local install = style.InstallMethods
function style:InstallMethods()
    local alreadyInstalled = self.methodsInstalled
    install(self)
    if alreadyInstalled then return end
    local apply = module.ApplyAppearanceSettings
    module.ApplyAppearanceSettings = function(owner, ...)
        apply(owner, ...)
        if self.active then self.runtime:RequestLayout() end
    end
    for _, name in ipairs({"ApplyExperienceOverlayVisibility", "ApplyReputationOverlayVisibility", "ApplyExhaustionTickVisibility"}) do
        local original = module[name]
        self.methods[name] = original
        module[name] = function(owner, ...)
            if original then original(owner, ...) end
            if self.active then self:UpdateBars() end
        end
    end
end

function style:BindNativePanelOptions(pages, controls)
    local names = {"bottomLeft", "bottomRight", "right", "rightTwo"}
    for key, index in pairs(barIndex) do
        local option = pages[key].args.enabled
        local nativeOption = controls[names[index]]
        option.suiNativeCheckbox = nativeOption.suiNativeCheckbox
        option.get = nativeOption.get
        option.disabled = function()
            return module:GetBootBarStyle() ~= "free" or nativeOption.disabled()
        end
    end
end

function module:GetFreePanelOptions(existing)
    local pages = {}
    local panelListColors = {enabled={0.72, 0.84, 0.94, 1}, disabled={0.28, 0.33, 0.38, 1}}
    local blizzardName = SarychUI:T("ui.action_bars.blizzard_interface")
    local appearanceNames = {
        __order={"classic", "bfa", "dragon"},
        classic="|cffffd700" .. blizzardName .. "|r",
        bfa="|cffffd700" .. blizzardName .. " (BFA)|r",
        dragon="|cffffd700" .. SarychUI:T("ui.action_bars.central_multilevel") .. "|r",
    }
    if existing and existing.textures then
        local page = existing.textures
        local controls = page.args.backgroundsBox.args
        page.args.backgroundsBox.name = ""
        page.args.preview = {type="description", name="", order=0, width="full", suiPreview="ActionBarBarsPreview"}
        page.args.backgroundsBox.args = {
            hide_experience_overlay_textures = controls.hide_experience_overlay_textures,
            hide_reputation_overlay_textures = controls.hide_reputation_overlay_textures,
            hide_exhaustion_tick = controls.hide_exhaustion_tick,
        }
        page.order = -1
        pages.textures = page
    end
    local function Refresh(forceRebuild)
        if style.editing then SarychUI.DragMode:EndGroupEdit() end
        if style.active then style:Layout() end
        if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange() end
        if forceRebuild and SarychUI.OptionsCore and SarychUI.OptionsCore.ScheduleSmartRefresh then
            SarychUI.OptionsCore:ScheduleSmartRefresh(true)
        end
    end
    local function Locked() return InCombatLockdown() or module:GetBootBarStyle() ~= "free" end
    if pages.textures then
        local function GryphonsLocked() return Locked() or F:VehicleLayoutBlocked() end
        local controls = {
            show = {type="toggle", name="ui.enable_a54eaf37", order=1,
                disabled=GryphonsLocked, get=ShowGryphons,
                set=function(_, value)
                    if GryphonsLocked() then return end
                    SarychUI.db.profile.modules.mainmenubar.showFreeGryphons = value == true
                    if style.editing then SarychUI.DragMode:EndGroupEdit() end
                    style:LayoutGryphons()
                    if SarychUI.OptionsCore and SarychUI.OptionsCore.ScheduleSmartRefresh then
                        SarychUI.OptionsCore:ScheduleSmartRefresh(true)
                    end
                end},
        }
        for i, def in ipairs(gryphons) do
            local key = def.key
            controls[key] = {type="header", name=def.title, order=i+1,
                hidden=function() return not ShowGryphons() end,
                suiHeaderAction={type="execute", name="ui.arena.timer_move",
                    disabled=GryphonsLocked, func=function() style:ToggleMovers(key) end,
                    suiResetDefaults=function()
                        if GryphonsLocked() then return end
                        if style.editing then SarychUI.DragMode:EndGroupEdit() end
                        local db = SarychUI.db.profile.modules.mainmenubar
                        if db.freePanels then db.freePanels[key] = nil end
                        style:LayoutGryphons()
                    end},
            }
        end
        local box = pages.textures.args.gryphonsBox
        box.name, box.order = "ui.action_bars.show_gryphons", 30
        box.suiHeaderToggleKey, box.args = "show", controls
    end
    local function Reset(key)
        if Locked() then return end
        if style:ResetSettings(key) then Refresh(true) end
    end
    pages.move = {type="header", name="ui.action_bars.move_all_title", order=-2, suiTitleAccent=true,
        suiHeaderActionAdjacent=true,
        desc="ui.action_bars.move_all_desc",
        suiHeaderAction={type="execute", name=function() return SarychUI:T("ui.action_bars.move_all") .. (style.editing and SarychUI:T("ui.options_86bab9d866"):gsub("|cff00ff00", "|cff33ff59") or "") end,
            suiButtonStyle={fitTextWidth=true, paddingX=10, borderGlow=true,
                borderGlowColor={0.2, 1, 0.35, 0.4}, leadingPlus={color={0.2, 1, 0.35, 0.95}}},
            disabled=Locked, func=function() style:ToggleMovers() end,
            suiResetName="ui.plates_auras.reset_all",
            suiResetAlignRight=true,
            suiResetConfirm="ui.action_bars.reset_free_confirm",
            suiResetDefaults=function() Reset() end},
    }
    for order, def in ipairs(definitions) do
        local key = def.key
        if key == "fps" and existing and existing.fps then
            local page = existing.fps
            page.args.enabled.suiSwitch = {compact=true, neutralBorder=true, color=panelListColors.enabled}
            page.suiListTextColors = panelListColors
            local controls = page.args.fpsBox.args
            local function ControlsLocked() return Locked() or not module:IsAppearanceSectionEnabled("fps") end
            controls.fpsScale.hidden = function() return not style:Config("fps").scaleEnabled end
            controls.fpsScale.disabled = ControlsLocked
            page.order = order
            module:ComposeFpsSettingsPage(page, {
                scaleEnabled={type="toggle", name="ui.action_bars.change_scale", width="full", order=1,
                    disabled=ControlsLocked,
                    get=function() return style:Config("fps").scaleEnabled end,
                    set=function(_, value)
                        style:Config("fps").scaleEnabled=value
                        module:ApplyFpsScale()
                        Refresh()
                    end},
                move={type="execute", name="ui.arena.timer_move", order=40, width="full",
                    disabled=ControlsLocked, func=function() style:ToggleMovers("fps") end,
                    suiResetDefaults=function() Reset("fps") end},
            })
            pages.fps = page
        else
        local function Config() return style:Config(key) end
        local function BodyDisabled()
            if sharedSections[key] and existing and existing[key] then
                return not module:IsAppearanceSectionEnabled(key)
            end
            return RequiresRight(key) or Config().enabled == false
        end
        local function ControlsLocked() return Locked() or BodyDisabled() end
        local function Field(kind, name, field, index, low, high, values)
            return {type=kind, name=name, order=index, min=low, max=high, step=kind=="range" and 1 or nil,
                values=values, width="full", disabled=field == "enabled" and Locked or ControlsLocked,
                get=function() return Config()[field] end,
                set=function(_, value)
                    if StackBar(key) and stackFields[field] then
                        style:SetStackSetting(key, field, value)
                    else Config()[field]=value end
                    Refresh(field == "enabled")
                end}
        end
        local args = {
            enabled=Field("toggle", "ui.action_bars.enable_panel", "enabled", 1),
            alphaEnabled=Field("toggle", "ui.enable_transparency_33d8cb9a", "alphaEnabled", 10),
            alpha=Field("range", "ui.transparency_94a43d8b", "alpha", 11, 0, 1),
            showOnAlt=Field("toggle", "ui.show_while_holding_cffffd700alt_r_59389ba9", "showOnAlt", 12),
            mouseover=Field("toggle", "ui.text_f3cc55ce", "mouseover", 13),
            fadeTime=Field("range", "ui.animation_time_sec_c17fb702", "fadeTime", 14, 0, 2),
            scaleEnabled=Field("toggle", "ui.action_bars.change_scale", "scaleEnabled", 1),
            scale=Field("range", "ui.scale_e037e967", "scale", 20, 0.5, 2),
            move={type="execute", name="ui.arena.timer_move", order=60, width="full", disabled=ControlsLocked,
                func=function() style:ToggleMovers(key) end, suiResetDefaults=function() Reset(key) end},
            detach=StackBar(key) and {type="execute", name="ui.action_bars.detach", order=59, width="full",
                disabled=Locked, hidden=function() return not style:CanDetachStackPanel(key) end,
                func=function() style:UnstackPanel(key) end} or nil,
        }
        if barIndex[key] then
            args.enabled.set = function(_, value)
                if Locked() then return end
                style:SetPanelEnabled(key, value)
                Refresh(true)
            end
        end
        args.enabled.suiSwitch = {compact=true, neutralBorder=true, color=panelListColors.enabled}
        args.alpha.step, args.fadeTime.step, args.scale.step = 0.05, 0.05, 0.05
        args.scale.isPercent = true
        args.scale.hidden = function() return not Config().scaleEnabled end
        args.scaleEnabled.set = function(_, value)
            local cfg = Config()
            if key == "fps" then
                cfg.scaleEnabled = value
                module:ApplyFpsScale()
            else
                style:SetStackSetting(key, "scaleEnabled", value)
            end
            Refresh()
        end
        args.scale.set = function(_, value)
            style:SetStackSetting(key, "scale", value)
            Refresh()
        end
        args.showOnAlt.suiHelpIcon = SarychUI.DOTA_ALT_HELP_ICON
        args.showOnAlt.desc = "ui.action_bars.show_panel_on_modifier_desc"
        args.showOnAlt.get = function() return Config().showOnAlt == true end
        for _, name in ipairs({"alpha", "mouseover", "showOnAlt"}) do
            args[name].hidden = function() return not Config().alphaEnabled end
        end
        args.fadeTime.hidden = function() return not Config().alphaEnabled or not Config().mouseover end
        if def.count > 1 then
            args.rowsEnabled=Field("toggle", "ui.action_bars.change_rows", "rowsEnabled", 1)
            args.rows=Field("range", "ui.action_bars.rows", "rows", 21, 1, def.count)
            args.rows.hidden = function() return not Config().rowsEnabled end
            args.spacingEnabled=Field("toggle", "ui.action_bars.change_spacing", "spacingEnabled", 1)
            args.spacing=Field("range", "ui.action_bars.button_spacing", "spacing", 22, 0, 20)
            if key == "micro" then args.spacing.min = DefaultSpacing(key) end
            args.spacing.hidden = function() return not Config().spacingEnabled end
            args.growthEnabled=Field("toggle", "ui.action_bars.change_growth", "growthEnabled", 1)
            args.growX=Field("select", "ui.action_bars.grow_x", "growX", 23, nil, nil,
                {__order={"RIGHT","LEFT"}, RIGHT=SarychUI:T("ui.options_85d9486df1"), LEFT=SarychUI:T("ui.options_b52750122c")})
            args.growY=Field("select", "ui.action_bars.grow_y", "growY", 24, nil, nil,
                {__order={"DOWN","UP"}, DOWN=SarychUI:T("ui.options_7e3eb48e2c"), UP=SarychUI:T("ui.options_7032fca89d")})
            args.growX.hidden = function() return not Config().growthEnabled end
            args.growY.hidden = args.growX.hidden
        end
        pages[key]={type="group", name=PanelTitle(def), order=order, args=args}
        local sharedKey = key == "micro" and "microMenu" or key
        if existing and existing[sharedKey] then pages[key].name = existing[sharedKey].name end
        if key == "experience" or key == "reputation" then
            args.appearance = Field("select", "", "appearance", 2, nil, nil, appearanceNames)
            args.appearance.get = function() return style:GetStatusBarAppearance(key) end
        elseif key == "micro" and existing and existing.microMenu then
            local source = existing.microMenu.args.settings or existing.microMenu
            args.appearance = source.args.microMenuStyleBox
            args.appearance.order = 2
            pages.microMenu, pages.micro = pages.micro, nil
        end
        if sharedSections[key] and existing and existing[key] then
            existing[key].args.enabled.suiSwitch = args.enabled.suiSwitch
            args.enabled = nil
            local page = existing[key]
            page.order = order
            pages[key] = page
        end
        local page = pages[sharedKey] or pages[key]
        if StackBar(key) then page.suiHeaderNote = function() return style:GetStackConnectionNote(key) end end
        page.suiListTextColors = panelListColors
        if not (sharedSections[key] and existing and existing[key]) then
            page.args = {enabled=args.enabled}
        end
        page.suiBodyDisabled = BodyDisabled
        if def.page and not native[def.page] then
            page.suiDisabledFooter = extraPageNotes[def.page]
        end
        local function Group(name, index, fields)
            local controls = {}
            for _, field in ipairs(fields) do controls[field] = args[field] end
            if not next(controls) then return end
            return {type="group", name=name, inline=true, order=index, args=controls}
        end
        local settings = page.args
        local enabled = settings.enabled
        settings.enabled = nil
        settings.panelBox = Group("ui.action_bars.rows", 10, {"rowsEnabled", "rows"})
        settings.growthBox = Group("ui.text_d6f132e5", 20, {"growthEnabled", "growX", "growY"})
        settings.spacingBox = Group("ui.action_bars.button_spacing", 30, {"spacingEnabled", "spacing"})
        settings.move = args.move
        settings.detach = args.detach
        local visibility = {
            scaleBox = Group("ui.scale_e037e967", 40, {"scaleEnabled", "scale"}),
            visibilityBox = Group("ui.text_09f49033", 50, {"alphaEnabled", "alpha", "showOnAlt", "mouseover", "fadeTime"}),
        }
        if key == "bags" and existing and existing.bags then
            local source = existing.bags.args
            local controls = source.settings.args.bagBox.args
            settings.bagOptions = {type="group", name="ui.action_bars.bag_contents", inline=true, order=5,
                args={backpackOnly=controls.backpackOnly, hide_keyring_button=source.settings.args.keyringBox.args.hide_keyring_button}}
            local backpackScale = source.layout.args.backpackScaleBox.args
            backpackScale.backpackScaleEnabled.order, backpackScale.backpackScale.order = 30, 31
            visibility.scaleBox.args.backpackScaleEnabled = backpackScale.backpackScaleEnabled
            visibility.scaleBox.args.backpackScale = backpackScale.backpackScale
            for _, control in ipairs({controls.backpackOnly, settings.bagOptions.args.hide_keyring_button,
                backpackScale.backpackScaleEnabled, backpackScale.backpackScale}) do
                local originalSet = control.set
                control.set = function(info, value) originalSet(info, value); Refresh() end
            end
        end
        -- Providers select available controls; the shared builder owns all tabs and blocks.
        local flat = key == "pages"
        if flat then
            visibility = {}
            settings = {pageButtonsBox=settings.pageButtonsBox, pageNumbersBox=settings.pageNumbersBox, move=args.move}
        elseif key == "experience" or key == "reputation" then
            settings = {[key .. "Box"]=settings[key .. "Box"], move=args.move}
            visibility = {}
        end
        local appearance = args.appearance
        local appearanceBox = appearance and (appearance.type == "group" and appearance
            or {type="group", inline=true, order=1, args={appearance=appearance}})
        page.args = {enabled=enabled}
        module:ComposePanelSettingsPage(page, {settings=settings, visibility=visibility,
            appearance=appearanceBox, micro=key == "micro", flat=flat})
        end
    end
    return pages
end
