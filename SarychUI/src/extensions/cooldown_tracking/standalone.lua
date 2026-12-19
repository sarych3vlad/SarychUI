-- Cooldown views adapted from OmniBar (Jordon), Aesa (Kydori), and Afflicted (Shadow).
-- All views read the same GUID/spell timers; dragging belongs exclusively to SUI DragMode.
local SUI = SarychUI
local tracker = SUI.extensions.party_abilities
local V = { hosts = {}, widgets = {}, pool = {}, editing = false, testing = false }
tracker.Standalone = V
local names = { Aesa = "Aesa/Afflicted", OmniBar = "OmniBar" }
local trackedUnits = { "target", "focus", "arena1", "arena2", "arena3" }
local unitKeys = { target = "ui.target_1d6ae787", focus = "ui.focus_1913a1d2" }
local function UnitLabel(unit)
    local number = tonumber(string.match(unit, "^arena(%d+)$"))
    if number then return SUI:T("ui.arena.unit_number", number) end
    return unitKeys[unit] and SUI:T(unitKeys[unit]) or nil
end
local function DefaultY(group)
    local offsets = { target = 0, focus = -180, arena1 = 240, arena2 = 80, arena3 = -80, separateInterrupts = -100 }
    return offsets[group] or 0
end
-- Display grouping only; cooldown durations and rank resolution come from the original database.
local defaultInterrupts = { [16979]=true, [49376]=true, [72]=true, [1766]=true, [2139]=true, [6552]=true, [15487]=true, [19647]=true, [34490]=true, [47476]=true, [47528]=true, [57994]=true }
local media = [[Interface\AddOns\SarychUI\media\cooldowns\]]
local textures = {
    Aesa = {Steel="Steel", Ruben2="Ruben2", Ruben="Ruben", LiteStepLite2="LiteStepLite2", LiteStepLite="LiteStepLite", Frost="Frost", Button="Button"},
}
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
local function TextureName(style, name)
    if textures[style][name] then return "SarychUI " .. style .. " - " .. name end
    return name
end
local function TexturePath(style, name)
    local bundled = textures[style][name] and name or "Steel"
    local fallback = media .. [[aesa\]] .. bundled
    local key = TextureName(style, name or "Steel")
    return LSM and LSM:Fetch("statusbar", key, true) or fallback
end
local function TextureChoices()
    local values = {}
    if LSM then
        for _, name in ipairs(LSM:List("statusbar") or {}) do values[name] = name end
    end
    return values
end
local Visible = SUI.WidgetAPI.SetShown
local function InitView(v, style)
    if not v.size then v.size = style == "Interrupts" and 30 or style == "OmniBar" and 36 or style == "Aesa" and 16 or 20 end
    v.width, v.rows, v.spacing = v.width or (style == "Aesa" and 160 or 180), v.rows or (style == "OmniBar" and 32 or 12), v.spacing or (style == "Interrupts" and 0 or style == "OmniBar" and 2 or 3)
    v.perRow = v.perRow or (style == "Interrupts" and 6 or 8)
    v.positions = v.positions or {}
    if v.growUp == nil then v.growUp = style == "OmniBar" end
    v.alpha = v.alpha or 1
    v.color = v.color or {0.42, 0.69, 1}
end

local function DB()
    local db = tracker:GetDB()
    db.enemyMode = db.enemyMode or "arena"
    db.enemyViews = db.enemyViews or {}
    -- Retire the separate style while preserving the active user's visual settings.
    if db.enemyStyle == "Afflicted" then
        db.enemyViews.Aesa = db.enemyViews.Afflicted or db.enemyViews.Aesa
        db.enemyStyle = "Aesa"
    end
    db.enemyViews.Afflicted = nil
    db.enemyStyle = names[db.enemyStyle] and db.enemyStyle or "OmniBar"
    for _, style in ipairs({"Aesa", "OmniBar", "Interrupts"}) do
        db.enemyViews[style] = db.enemyViews[style] or {}
        local v = db.enemyViews[style]
        InitView(v, style)
        if style == "Aesa" then
            v.display = v.display == "icons" and "icons" or "bars"
            v.perColumn = math.max(1, math.min(40, math.floor(tonumber(v.perColumn) or 6)))
            v.columnSpacing = v.columnSpacing or v.spacing
            v.columnDirection = v.columnDirection == "left" and "left" or "right"
            if v.texture and v.texture:find("SarychUI Afflicted", 1, true) then v.texture = nil end
            v.positions.interrupts, v.positions.cooldowns, v.interruptsEnabled = nil, nil, nil
        end

    end
    return db
end
function tracker:IsArenaDisplayEnabled() return DB().enemyMode == "arena" end
local function SeparateInterrupts(db)
    return db.enemyMode == "standalone" and db.separateInterrupts == true
end
function tracker:DefaultInterruptSpells(source)
    local result = {}
    for id in pairs(defaultInterrupts) do
        if source[id] then result[id] = SUI.ProfileData.Copy(source[id]) end
    end
    return result
end

function tracker:GetSeparateInterrupts(db)
    if not SeparateInterrupts(db) then return end
    -- Seed once from the former shared settings. An empty list is intentional.
    if not db.interruptSpells then
        db.interruptSpells = self:DefaultInterruptSpells(db.enemySpells or db.spells or {})
    end
    return db.interruptSpells
end

-- One timer per enemy and ID. Overlay the active panel's records without
-- mutating the normal enemy list or rebuilding a table on every combat event.
function V:InvalidateSpells()
    self._layoutValid = false
    self.enemySource, self.interruptSource, self.mergedSpells = nil, nil, nil
end

function tracker:GetStandaloneSpells(db)
    local enemies = db.enemySpells or db.spells
    local separate = self:GetSeparateInterrupts(db)
    if not separate then return enemies end
    if V.enemySource ~= enemies or V.interruptSource ~= separate then
        local merged = {}
        for id, data in pairs(enemies or {}) do merged[id] = data end
        for id, data in pairs(separate) do merged[id] = data end
        V.enemySource, V.interruptSource, V.mergedSpells = enemies, separate, merged
    end
    return V.mergedSpells
end

local function SplitOmniBar(db)
    return SeparateInterrupts(db) and db.enemyStyle == "OmniBar" and db.interruptAppearance ~= "original"
end

local function CopyOmniAppearance(target, source)
    for _, key in ipairs({"size","rows","perRow","spacing","alpha","growUp","centerRows","names","align"}) do
        target[key] = source[key]
    end
end

-- Seed the old shared appearance once. The existing Interrupts host owns its position.
local function OmniInterrupts(db)
    local views = db.enemyViews
    if not views.OmniBarInterrupts then
        views.OmniBarInterrupts = {}
        CopyOmniAppearance(views.OmniBarInterrupts, views.OmniBar)
    end
    return views.OmniBarInterrupts
end

local function SetBarLabel(bar, label, width)
    width = math.max(1, width)
    if bar.labelSource == label and bar.labelWidth == width then return end
    bar.labelSource, bar.labelWidth = label, width
    local measure = bar.labelMeasure
    measure:SetText(label)
    if (measure:GetStringWidth() or 0) <= width then
        bar.text:SetText(label)
        return
    end
    local characters = {}
    for character in label:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        characters[#characters + 1] = character
    end
    local low, high, fitted = 0, #characters, "…"
    while low <= high do
        local middle = math.floor((low + high) / 2)
        local candidate = table.concat(characters, "", 1, middle) .. "…"
        measure:SetText(candidate)
        if (measure:GetStringWidth() or 0) <= width then
            fitted, low = candidate, middle + 1
        else
            high = middle - 1
        end
    end
    bar.text:SetText(fitted)
end
-- Shared by arena timers so texture selection and UTF-8 ellipsis stay identical.
function V:GetBarTexture(cfg)
    return TexturePath("Aesa", (cfg or DB().enemyViews.Aesa).texture)
end
function V:FitBarLabel(bar, label, width)
    SetBarLabel(bar, label, width)
end
local function UpdateWidget(w, now)
    local e = w.entry
    if not e or not w.time then return end
    local left = e.pending and e.duration or e.start + e.duration - now
    if left <= 0 then
        w:Hide()
        return
    end
    local cc = SUI.modules.cc
    if cc:UpdateTimerText(w.time, left, e.duration, w, true, nil, w:GetHeight()) and e.pending then
        w.time:SetText(w.skin == "AesaIcons" and " … " or "…")
    end
    if not w.spark then return end
    local fraction = math.max(0, math.min(1, left / e.duration))
    w:SetMinMaxValues(0, e.duration)
    w:SetValue(left)
    if w.colorMode == "remaining" then w:SetStatusBarColor(1-fraction, 0.5*fraction, 0.5*fraction) end
    w.spark:ClearAllPoints()
    w.spark:SetPoint("CENTER", w, "LEFT", w:GetWidth() * fraction, 0)
end
local function Host(style, group)
    local key = style .. group
    if V.hosts[key] then return V.hosts[key] end
    local host = CreateFrame("Frame", "SarychUICooldowns" .. key, UIParent)
    host:SetFrameStrata("MEDIUM")
    host:SetSize(180, 40)
    host:SetClampedToScreen(true)
    local unitLabel = UnitLabel(group)
    local label = (style == "Interrupts" and SUI:T("interrupts") or names[style]) .. (unitLabel and " — " .. unitLabel or "")
    host.dragID = "cooldownTracking" .. key
    host.style, host.group = style, group
    local cfg = DB().enemyViews[style]
    local pos = cfg.positions[group] or {point="CENTER", relativePoint="CENTER", x=200, y=DefaultY(group)}
    cfg.positions[group] = pos
    host:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
    SUI.DragMode:RegisterFrame(host.dragID, host, {
        dragText = label,
        preservePositionOnDisable = true,
        onPositionChanged = function(point, relativePoint, x, y)
            local position = DB().enemyViews[style].positions[group]
            position.point, position.relativePoint, position.x, position.y = point, relativePoint, x, y
            SUI.PositionDragPanel:OnDragPosition(host.dragID, x, y, point, relativePoint)
        end,
    })
    SUI.PositionDragPanel:RegisterFrame(host.dragID, {
        moduleKey = "party_abilities", subKey = "enemyViews." .. style .. ".positions." .. group,
        title = label, xKey = "x", yKey = "y", aKey = "point", rKey = "relativePoint",
        defaultX = 200, defaultY = DefaultY(group), defaultA = "CENTER", defaultR = "CENTER",
        dragFlag = "moving",
        onClosed = function() V.editing = false; V.editHost = nil; V._layoutValid = false end,
    })
    V.hosts[key] = host
    return host
end
local function Bar(host)
    local bar = CreateFrame("StatusBar", nil, host)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(); bg:SetTexture(0, 0, 0, 0.8)
    bar.texture = bar:CreateTexture(nil, "ARTWORK")
    bar.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.text:SetPoint("LEFT", bar, "LEFT", 3, 0)
    bar.text:SetJustifyH("LEFT")
    bar.labelMeasure = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.labelMeasure:Hide()
    bar.time = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.time:SetPoint("RIGHT", bar, "RIGHT", -2, 0)
    bar.spark = bar:CreateTexture(nil, "OVERLAY")
    bar.spark:SetTexture([[Interface\CastingBar\UI-CastingBar-Spark]])
    bar.spark:SetBlendMode("ADD"); bar.spark:SetWidth(24)
    return bar
end
-- The shared timer format pads both ends. Only the space next to the icon
-- belongs to this column, including when the icon is on the right.
local timerMeasures = {}
local function TimerWidth(size, display)
    local measure = timerMeasures[display]
    if not measure then
        local template = display == "icons" and "GameFontHighlight" or "GameFontHighlightSmall"
        measure = UIParent:CreateFontString(nil, "OVERLAY", template)
        measure:Hide()
        timerMeasures[display] = measure
    end
    local timer = SUI.CooldownText
    local small, medium, large = timer.FontSizes()
    if measure.iconSize == size and measure.small == small and measure.medium == medium and measure.large == large then
        return measure.timerWidth
    end
    measure.iconSize, measure.small, measure.medium, measure.large = size, small, medium, large
    local function Width(label, base)
        measure:SetTextHeight(timer.IconFontSize(base, size))
        measure:SetText(label)
        return measure:GetStringWidth()
    end
    measure.timerWidth = math.ceil(math.max(Width(" 2:59", medium), Width(" 8.8", small), Width(" 59m", large)))
    return measure.timerWidth
end

local function Widget(style, entry, host)
    local iconList = style == "Aesa" and DB().enemyViews.Aesa.display == "icons"
    local skin = style .. (iconList and "Icons" or "Bars")
    local key = skin .. host.group .. entry.key
    local w = V.widgets[key]
    if not w then
        V.pool[skin] = V.pool[skin] or {}
        w = table.remove(V.pool[skin])
        if w then w:SetParent(host) end
    end
    if not w then
        if style == "OmniBar" or style == "InterruptBar" then
            w = tracker:CreateStandaloneIcon()
            w:SetParent(host)
            w.name = w:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmallOutline")
            w.name:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
            w.name:SetPoint("BOTTOM", w, "BOTTOM", 0, 2)
            w.focusBorder = w:CreateTexture(nil, "BACKGROUND")
            w.focusBorder:SetTexture(media .. [[omnibar\Bags]])
            w.focusBorder:SetBlendMode("ADD");w.focusBorder:SetPoint("CENTER")
        elseif iconList then
            w = CreateFrame("Frame", nil, host)
            w.texture = w:CreateTexture(nil, "ARTWORK")
            w.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            w.time = w:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        else w = Bar(host) end
    end
    w.__sary_partyAbility = true
    V.widgets[key] = w
    w.skin = skin
    w.entry, w.seen = entry, true
    return w
end
local function Samples(spells, separate)
    local result = {}
    local samples = {
        {45438, "test-target", "target"}, {48792, "test-focus", "focus"},
        {12043, "test-target", "target"}, {48707, "test-focus", "focus"},
        {12472, "test-target", "target"}, {49028, "test-focus", "focus"},
        {2139, "test-target", "target"}, {6552, "test-focus", "focus"},
        {1766, "test-target", "target"},
        {45438, "test-arena1", "arena1"}, {2139, "test-arena1", "arena1"},
        {48792, "test-arena2", "arena2"}, {47528, "test-arena2", "arena2"},
        {31224, "test-arena3", "arena3"}, {1766, "test-arena3", "arena3"},
    }
    for i, sample in ipairs(samples) do
        local id = sample[1]
        local saved = spells[id]
        if saved and saved.enabled ~= false then
            local record = SUI.Data.EnemyAbilities.Catalog[id]
            result[#result+1] = {key="test"..i,guid=sample[2],id=id,
                name=UnitLabel(sample[3]),class=record.class,duration=record.base,
                texture=select(3,GetSpellInfo(id)),data=saved}
        end
    end
    -- Include custom interrupt entries even when the main bar already has samples.
    if separate then
        local seen = {}
        for _, entry in ipairs(result) do seen[entry.id] = true end
        for id, saved in pairs(separate) do
            if not seen[id] and saved.enabled ~= false then
                result[#result+1] = {key="interrupt"..id,guid="test-target",id=id,
                    name=UnitLabel("target"),class=saved.class,duration=math.max(1,tonumber(saved.cooldown) or 0),
                    texture=tracker:EntryIcon(id,saved),data=saved}
            end
        end
    end
    -- A custom-only list may have no overlap with the usual preview examples.
    if #result == 0 then
        local first
        for id, data in pairs(spells) do
            if data.enabled ~= false and (not first or id < first) then first = id end
        end
        if first then
            local saved = spells[first]
            result[1] = {key="test"..first,guid="test-target",id=first,
                name=UnitLabel("target"),class=saved.class,duration=math.max(1,tonumber(saved.cooldown) or 0),
                texture=tracker:EntryIcon(first,saved),data=saved}
        end
    end
    return result
end
-- The combat log and timers belong to the tracker. Only the visible rows live here.
local plateRows, freeRows, byPlate = {}, {}, {}
local function PlateConfig(db)
    db = db or DB()
    if not db.plateLayout then
        db.plateLayout = {size=22, spacing=2, perRow=5, x=0, y=0, gap=3, align="center", cooldownEdge=true}
    end
    return db.plateLayout
end

local function Reserve(root, height)
    if root._suiCooldownHeight == height then return end
    root._suiCooldownHeight = height
    if root.centerContainer and _G.sarPlatesAuras_UpdatePlateLayout then
        _G.sarPlatesAuras_UpdatePlateLayout(root)
    end
end

local function ClearIcon(icon)
    if icon.glowing then SUI.PlatesAurasGlow.Stop(icon) end
    icon.glowing, icon.spellID, icon.spellData, icon.guid = nil,nil,nil,nil
    tracker:SetIconTimer(icon,nil)
    icon:Hide()
end

local function FreeRow(root,row)
    Reserve(root,nil)
    for i=1,row.count do ClearIcon(row.icons[i]) end
    row.count,row.pf,row.list = 0,nil,nil
    row.host:Hide()
    row.host:ClearAllPoints()
    row.host:SetParent(UIParent)
    plateRows[root] = nil
    freeRows[#freeRows+1] = row
end

function V:ClearPlates()
    for root in pairs(byPlate) do byPlate[root] = nil end
    for root,row in pairs(plateRows) do FreeRow(root,row) end
end

local function PaintRow(root,list,cfg,force)
    local row = plateRows[root]
    if not row then
        row = table.remove(freeRows) or {host=CreateFrame("Frame",nil,UIParent),icons={},count=0}
        plateRows[root] = row
        row.host._suiPlateAura = true
        row.host:EnableMouse(false)
        force = true
    end
    local host, pf = row.host, root.playerFrame
    local alt = _G.sarPlatesAuras_IsPlayerAltRight and _G.sarPlatesAuras_IsPlayerAltRight()
    local mod = SUI.modules and SUI.modules.plates_auras
    if alt or (mod and mod.IsModuleEnabled and not mod.IsModuleEnabled()) or not root.centerContainer or not pf or not pf:GetPoint(1) then pf = nil end
    local parent = pf and pf:GetParent() or root
    local width = root:GetWidth()/(pf and pf:GetScale() or 1)
    tracker:SortAbilities(list)
    -- Measure each row independently. An override changes both the occupied
    -- width and the distance to the next row.
    local height = 0
    for first=1,#list,cfg.perRow do
        local last = math.min(first+cfg.perRow-1,#list)
        local span, tallest = (last-first)*cfg.spacing,0
        for i=first,last do
            local e = list[i]
            e.plateSize = tonumber(e.data.size) or cfg.size
            span,tallest = span+e.plateSize,math.max(tallest,e.plateSize)
        end
        local right = cfg.align=="right"
        local cursor = right and width/2 or (cfg.align=="left" and -width/2 or -span/2)
        for i=first,last do
            local e = list[i]
            local sign = right and -1 or 1
            e.plateX,e.plateY = cursor + sign*e.plateSize/2,height
            cursor = cursor + sign*(e.plateSize+cfg.spacing)
        end
        height = height + tallest + (last<#list and cfg.spacing or 0)
    end
    Reserve(root,pf and (height + cfg.gap + math.max(0,cfg.y)) or nil)
    local lift = pf and (root._suiCooldownLift or 0) or 0
    local scale = pf and pf:GetScale() or 1
    if host:GetParent() ~= parent or row.pf ~= pf or row.lift ~= lift or row.width ~= width
        or row.scale ~= scale or row.count ~= #list then force = true end
    if force then
        row.pf,row.lift,row.width,row.scale = pf,lift,width,scale
        host:SetParent(parent)
        host:SetScale(scale)
        host:SetSize(width,height)
        host:ClearAllPoints()
        host:SetPoint("BOTTOM",pf or root,pf and "BOTTOM" or "TOP",cfg.x,cfg.y + (pf and -lift or 4))
        host:SetFrameLevel((pf or root):GetFrameLevel()+2)
        host:Show()
    end
    for i=#list+1,row.count do ClearIcon(row.icons[i]) end
    row.count = #list
    for i,e in ipairs(list) do
        local icon = row.icons[i]
        if not icon then
            icon = tracker:CreateStandaloneIcon()
            row.icons[i] = icon
            icon:SetParent(host)
            icon:EnableMouse(false)
        end
        local start = not e.pending and e.start or nil
        local changed = icon.guid ~= e.guid or icon.spellID ~= e.id or icon.spellData ~= e.data
        if changed then ClearIcon(icon) end
        if force or changed or icon.plateX ~= e.plateX or icon.plateY ~= e.plateY or icon.timerStart ~= start or (start and icon.timerDuration ~= e.duration) or icon.pending ~= e.pending then
            icon:ClearAllPoints()
            icon.plateX,icon.plateY = e.plateX,e.plateY
            icon:SetSize(e.plateSize,e.plateSize)
            icon:SetPoint("BOTTOM",host,"BOTTOM",e.plateX,e.plateY)
            icon:SetFrameLevel(host:GetFrameLevel()+1)
            icon.cooldown:SetFrameLevel(icon:GetFrameLevel()+1)
            icon.guid,icon.spellID,icon.spellData,icon.pending = e.guid,e.id,e.data,e.pending
            icon.texture:SetTexture(e.texture)
            Visible(icon.pendingText,e.pending)
            tracker:ApplyIconAppearance(icon,cfg,false)
            tracker:SetIconTimer(icon,start,e.duration,true)
            local when = e.data.glowWhen or "cooldown"
            local glow = e.data.highlight and e.data.highlight ~= 0 and
                (when=="always" or (when=="active" and e.pending) or (when=="cooldown" and not e.pending))
            if glow and (not icon.glowing or force) then
                SUI.PlatesAurasGlow.Start(icon,e.data,icon.glowing or (start and GetTime()-start>0.5))
            elseif not glow and icon.glowing then SUI.PlatesAurasGlow.Stop(icon) end
            icon.glowing = glow
            icon:Show()
        end
    end
end

function V:PaintPlates(force, db)
    local vis = SUI.NameplateVisibility
    if not vis then self:ClearPlates(); return end
    local cfg = PlateConfig(db)
    local spells = db.enemySpells or db.spells
    local entries
    if self.testing then
        entries = self.plateSamples
        if force or not entries or GetTime() >= self.sampleEnd then
            entries = {}
            local used = {}
            for _,e in ipairs(Samples(spells)) do
                if not used[e.id] then
                    entries[#entries+1],used[e.id] = e,true
                    if #entries == 6 then break end
                end
            end
            self.plateSamples,self.sampleEnd = entries,GetTime()+10
            for _,e in ipairs(entries) do e.start,e.duration = GetTime(),30 end
        end
    else
        local changed
        entries,changed = tracker:GetEnemyCooldownSnapshot(self.plateEntries)
        self.plateEntries = entries
        force = force or changed
    end
    for root in pairs(byPlate) do byPlate[root] = nil end
    local function Add(root,e)
        if not root or not root:IsShown() or vis:IsHidden(root) then return end
        local list = byPlate[root]
        if not list then
            list = plateRows[root] and plateRows[root].list or {}
            for i=#list,1,-1 do list[i]=nil end
            byPlate[root] = list
        end
        list[#list+1] = e
    end
    if self.testing then
        for root in vis:IterateVisible() do
            for _,e in ipairs(entries) do Add(root,e) end
        end
    else
        for _,e in ipairs(entries) do
            if spells[e.id] and spells[e.id].enabled ~= false then Add(vis:FindVisible(e.guid,e.name),e) end
        end
    end
    for root,row in pairs(plateRows) do if not byPlate[root] then FreeRow(root,row) end end
    for root,list in pairs(byPlate) do
        PaintRow(root,list,cfg,force)
        plateRows[root].list = list
    end
end

function V:Refresh(entries, fromRender)
    self._layoutValid = false
    local db = DB()
    if db.enemyMode == "plates" and db.masterEnabled ~= false then
        self:PaintPlates(not fromRender, db)
    else
        self:ClearPlates()
    end
    if db.masterEnabled == false or db.enemyMode ~= "standalone" then
        self:SetEditing(false)
        for _, h in pairs(self.hosts) do h:Hide() end
        for _, w in pairs(self.widgets) do w:Hide() end
        self._inactive = true
        return
    end
    self._inactive = false
    if self.profile ~= db then
        self:SetEditing(false)
        for _,host in pairs(self.hosts) do
            local pos=db.enemyViews[host.style].positions[host.group] or {point="CENTER",relativePoint="CENTER",x=200,y=DefaultY(host.group)}
            db.enemyViews[host.style].positions[host.group] = pos
            host:ClearAllPoints();host:SetPoint(pos.point,UIParent,pos.relativePoint,pos.x,pos.y)
        end
        self.omniInterruptsSelected = nil
        self.testStart = nil
        self.profile=db
    end
    local style, cfg = db.enemyStyle, db.enemyViews[db.enemyStyle]
    for _, w in pairs(self.widgets) do w.seen = false end
    for _, h in pairs(self.hosts) do h.activeView = false end
    local spells = tracker:GetStandaloneSpells(db) or {}
    local separate = tracker:GetSeparateInterrupts(db)
    local now = GetTime()
    if self.testing then
        -- Each example loops on its own cooldown, even across layout changes.
        self.testStart = self.testStart or now
        local elapsed = now - self.testStart
        self.nextSampleEnd = math.huge
        entries = Samples(spells, separate)
        for _, e in ipairs(entries) do
            e.start = self.testStart + math.floor(elapsed / e.duration) * e.duration
            self.nextSampleEnd = math.min(self.nextSampleEnd, e.start + e.duration)
        end
    else
        entries = entries or tracker:GetEnemyCooldownSnapshot(self._entries)
        self._entries = entries
    end
    local groups = {}
    local unitGUIDs = {}
    for _, unit in ipairs(trackedUnits) do
        unitGUIDs[unit] = self.testing and "test-" .. unit or UnitGUID(unit)
        if style == "Aesa" and cfg[unit .. "Enabled"] ~= false then groups[#groups+1] = unit end
    end
    if style ~= "Aesa" then groups[1] = "all" end
    self._unitGUIDs = unitGUIDs
    local targetGUID, focusGUID = unitGUIDs.target, unitGUIDs.focus
    if separate then groups[#groups+1] = "separateInterrupts" end
    local mainStyle = style
    local timerWidth = style == "Aesa" and TimerWidth(cfg.size, cfg.display)
    for _, group in ipairs(groups) do
        local extra = group == "separateInterrupts"
        local style = extra and (db.interruptAppearance == "original" and "InterruptBar" or mainStyle) or mainStyle
        local cfg = db.enemyViews[mainStyle]
        if extra then
            if style == "InterruptBar" then cfg = db.enemyViews.Interrupts
            elseif style == "OmniBar" then cfg = OmniInterrupts(db) end
        end
        local iconsView = style == "OmniBar" or style == "InterruptBar"
        -- Keep expiry order consistent with the chosen growth direction.
        local growUp = cfg.growUp == true
        local iconList = style == "Aesa" and cfg.display == "icons"
        local host, list = Host(extra and "Interrupts" or mainStyle, group), {}
        host.activeView = true
        for _, e in ipairs(entries) do
            local matches = group == "all" or (unitGUIDs[group] and e.guid == unitGUIDs[group])
            if extra then matches = separate[e.id]
            elseif separate and separate[e.id] then matches = false end
            local saved = spells[e.id]
            if matches and saved and saved.enabled ~= false then list[#list+1] = e end
        end
        table.sort(list, function(a,b)
            local av = iconsView and a.start or a.start+a.duration
            local bv = iconsView and b.start or b.start+b.duration
            if av == bv then return a.key < b.key end
            local descending = not iconsView and ((cfg.sort == "last") ~= growUp)
            if descending then return av > bv end
            return av < bv
        end)
        local newestStart=0
        for _,entry in ipairs(list) do newestStart=math.max(newestStart,entry.start or 0) end
        local count = math.min(#list, cfg.rows)
        local size, spacing = cfg.size, cfg.spacing
        local cellWidth
        if iconList then
            cellWidth = size + timerWidth
            local columns = math.max(1, math.ceil(count / cfg.perColumn))
            local rows = math.max(1, math.min(count, cfg.perColumn))
            host:SetSize(columns * cellWidth + (columns - 1) * cfg.columnSpacing,
                rows * size + (rows - 1) * spacing)
        else
            local rows = iconsView and math.ceil(count / cfg.perRow) or count
            -- A one-row drag anchor keeps the first row fixed. Further rows
            -- extend from it in the chosen direction without moving the host.
            if style == "OmniBar" and cfg.centerRows == false then rows = 1 end
            host:SetSize(iconsView and math.max(80,math.min(count,cfg.perRow)*(size+spacing)) or cfg.width+size,
                math.max(size, rows * (size + spacing)))
        end
        Visible(host, count>0 or self.editHost==host)
        for index=1,count do
            local e=list[index];local w=Widget(style,e,host)
            local appearing=not w:IsShown()
            w.baseAlpha=cfg.alpha
            w:SetAlpha(cfg.alpha)
            w:ClearAllPoints()
            w.texture:SetTexture(e.texture)
            w.spellID,w.spellData=e.id,e.data
            if iconsView then
                w:SetSize(size,size)
                local column, row = (index-1)%cfg.perRow, math.floor((index-1)/cfg.perRow)
                local rowCount = math.min(cfg.perRow, count-row*cfg.perRow)
                local anchor = growUp and "BOTTOM" or "TOP"
                local x = column*(size+spacing)
                if cfg.align == "center" then
                    x = x - (rowCount*(size+spacing)-spacing)/2
                elseif cfg.align == "right" then
                    anchor = anchor .. "RIGHT"
                    x = -column*(size+spacing)-size
                else anchor = anchor .. "LEFT" end
                w:SetPoint(growUp and "BOTTOMLEFT" or "TOPLEFT",host,anchor,x,(growUp and 1 or -1)*row*(size+spacing))
                w.name:SetWidth(size);w.name:SetText(cfg.names and e.name or "")
                Visible(w.pendingText, e.pending)
                w.cooldown:SetDrawEdge(false)
                tracker:SetIconTimer(w, not e.pending and e.start or nil, e.duration, style ~= "InterruptBar")
                Visible(w.cooldown, not e.pending)
                w.focusBorder:SetSize(size*39/36,size*39/36)
                local targeted,focused=e.guid==targetGUID,e.guid==focusGUID
                w.focusBorder:SetTexCoord(0.00390625,0.15625,targeted and 0.539062 or 0.699219,targeted and 0.691406 or 0.851562)
                Visible(w.focusBorder, style == "OmniBar" and (targeted or focused))
                if style == "InterruptBar" then w.texture:SetTexCoord(0.07,0.9,0.07,0.9) end
                if appearing and style == "OmniBar" then tracker:AnimateStandaloneIcon(w) end
            elseif iconList then
                w:SetSize(cellWidth,size)
                local column, row = math.floor((index-1)/cfg.perColumn), (index-1)%cfg.perColumn
                local left = cfg.columnDirection == "left"
                local anchor = (growUp and "BOTTOM" or "TOP") .. (left and "RIGHT" or "LEFT")
                w:SetPoint(anchor,host,anchor,(left and -1 or 1)*column*(cellWidth+cfg.columnSpacing),
                    (growUp and 1 or -1)*row*(size+spacing))
                local right=cfg.iconSide=="right"
                w.texture:SetSize(size,size);w.texture:ClearAllPoints();w.texture:SetPoint(right and "RIGHT" or "LEFT",w,right and "RIGHT" or "LEFT",0,0)
                w.time:ClearAllPoints()
                local edge = right and "RIGHT" or "LEFT"
                w.time:SetJustifyH(edge)
                w.time:SetPoint(edge,w.texture,right and "LEFT" or "RIGHT",0,0)
            else
                w:SetSize(cfg.width,size)
                local right=cfg.iconSide=="right"
                local anchor=growUp and "BOTTOMLEFT" or "TOPLEFT"
                w:SetPoint(anchor,host,anchor,right and 0 or size,(growUp and 1 or -1)*(index-1)*(size+spacing))
                w.texture:SetSize(size,size);w.texture:ClearAllPoints();w.texture:SetPoint(right and "LEFT" or "RIGHT",w,right and "RIGHT" or "LEFT",0,0)
                w:SetStatusBarTexture(self:GetBarTexture(cfg))
                local labelWidth = math.max(1, cfg.width - timerWidth - 8)
                w.text:SetWidth(labelWidth)
                w.text:SetHeight(size)
                SetBarLabel(w, (GetSpellInfo(e.id) or tostring(e.id)), labelWidth)
                local c=RAID_CLASS_COLORS[e.class] or {r=0.42,g=0.69,b=1}
                w:SetStatusBarColor(0.42, 0.69, 1)
                w.spark:SetHeight(size+22);Visible(w.spark, style=="Aesa")
                w.viewStyle=style
                w.colorMode=cfg.colorMode or "original"
                if w.colorMode=="custom" then w:SetStatusBarColor(unpack(cfg.color))
                elseif w.colorMode=="class" then w:SetStatusBarColor(c.r,c.g,c.b) end
                if style=="Aesa" and w.colorMode=="original" and cfg.highlightNew~=false and e.start==newestStart then
                    if group=="focus" then w:SetStatusBarColor(1,0.8,0) else w:SetStatusBarColor(0,0.98,0.36) end
                end
            end
            w:Show()
            UpdateWidget(w, now)
        end
    end
    if self.editHost and not self.editHost.activeView then self:SetEditing(false) end
    for _, host in pairs(self.hosts) do if not host.activeView then host:Hide() end end
    for key, w in pairs(self.widgets) do
        if not w.seen then
            w:Hide(); w.entry=nil
            self.widgets[key]=nil
            self.pool[w.skin]=self.pool[w.skin] or {}
            table.insert(self.pool[w.skin],w)
        end
    end
    self._layoutValid = true
    self._layoutStyle = db.enemyStyle
    self._layoutConfig = db.enemyViews[db.enemyStyle]
end

function V:Tick(now)
    local db = DB()
    if db.enemyMode == "plates" and db.masterEnabled ~= false then
        self:PaintPlates(false, db)
        return
    elseif next(plateRows) then self:ClearPlates() end
    if db.masterEnabled == false or db.enemyMode ~= "standalone" then
        if not self._inactive then self:Refresh() end
        return
    end
    local entries, changed
    local rebuild = not self._layoutValid or self.profile ~= db
        or self._layoutStyle ~= db.enemyStyle or self._layoutConfig ~= db.enemyViews[db.enemyStyle]
    if self.testing then
        rebuild = rebuild or not self.nextSampleEnd or now >= self.nextSampleEnd
    else
        entries, changed = tracker:GetEnemyCooldownSnapshot(self._entries)
        self._entries = entries
        rebuild = rebuild or changed ~= false
        for _, unit in ipairs(trackedUnits) do
            if not self._unitGUIDs or self._unitGUIDs[unit] ~= UnitGUID(unit) then rebuild = true end
        end
    end
    if rebuild then self:Refresh(entries)
    else
        for _, widget in pairs(self.widgets) do UpdateWidget(widget, now) end
    end
end

function V:SetEditing(on, group)
    self._layoutValid = false
    local panel = SUI.PositionDragPanel
    if self.editHost then
        panel:Toggle(self.editHost.dragID, false)
        self.editHost = nil
    end
    self.editing = on and true or false
    if not self.editing then return end
    local db = DB()
    self.editHost = Host(group == "separateInterrupts" and "Interrupts" or db.enemyStyle, group or (db.enemyStyle == "Aesa" and "target" or "all"))
    self.editHost:Show()
    db.enemyViews[self.editHost.style].positions[self.editHost.group].moving = 1
    panel:Toggle(self.editHost.dragID, true)
end
function V:Apply()
    self:SetEditing(false)
    self:Refresh()
end
SUI.UpdateScheduler:RegisterUpdate("cooldownTrackingViews", 0.1, function(now)
    if not (SUI.db and SUI.db.profile.modules.party_abilities) then return end
    V:Tick(now)
end)
local function ArenaPreview()
    local profile = SUI.db and SUI.db.profile
    return SUI.modules and SUI.modules.arena, profile and profile.modules and profile.modules.arena
end

function V:StopPreview(restoreLive)
    local wasTesting = self.testing
    self.testStart, self.nextSampleEnd = nil, nil
    self.testing, self.plateSamples, self.sampleEnd = false, nil, nil
    local arena, settings = ArenaPreview()
    if arena and arena.testOwner == self and settings and (settings.testMode or 0) > 0 then
        arena:StopTestMode()
    end
    if wasTesting and restoreLive then self:Refresh() end
end

local function TestActive()
    if DB().enemyMode ~= "arena" then return V.testing end
    local _, settings = ArenaPreview()
    return settings and (settings.testMode or 0) > 0 or false
end

local function TestDisabled()
    local db = DB()
    if db.masterEnabled == false then return true end
    if db.enemyMode ~= "arena" then return false end
    local arena, settings = ArenaPreview()
    return not arena or not settings or not settings.enabled
        or (InCombatLockdown and InCombatLockdown())
        or (IsInInstance and select(2, IsInInstance()) == "arena") or false
end

local function ToggleTest()
    if TestDisabled() then return end
    if DB().enemyMode ~= "arena" then
        if V.testing then V:StopPreview(true)
        else V.testing = true; V:Refresh() end
    else
        local arena = ArenaPreview()
        if TestActive() then arena:StopTestMode()
        else arena:StartTestMode(3, V) end
    end
    SUI:NotifySarychUIOptionsChange()
end

function tracker:AddEnemyDisplayOptions(group)
    local function Refresh()
        V.omniInterruptsSelected = nil
        V:Apply()
        tracker:RefreshGroupFrames()
        if SUI.RefreshExtensionOptions then SUI:RefreshExtensionOptions() end
        SUI:NotifySarychUIOptionsChange()
        if SUI.OptionsCore and SUI.OptionsCore.ScheduleSmartRefresh then SUI.OptionsCore:ScheduleSmartRefresh(true) end
        local arena=SUI.modules.arena
        if arena and arena.ApplyFrameSpacing then arena:ApplyFrameSpacing() end
    end
    local function Section(name, order, args)
        return { type="group", name=name, inline=true, order=order, args=args or {} }
    end
    group.args.general.args = {
        display = Section("ui.tooltip.mode", 1, {
            mode={type="select",name="ui.cooldown_tracking.placement",order=1,
                values={arena="ui.cooldown_tracking.on_arena_frames",standalone="ui.cooldown_tracking.standalone",plates="ui.cooldown_tracking.plates",__order={"arena","standalone","plates"}},
                get=function()return DB().enemyMode end,set=function(_,v)
                    local db = DB()
                    if db.enemyMode ~= v then V:StopPreview() end
                    db.enemyMode = v
                    Refresh()
                end},
            style={type="select",name="ui.appearance_c407960b",order=2,
                hidden=function()return DB().enemyMode~="standalone" end,
                values={Aesa="Aesa/Afflicted",OmniBar="OmniBar",__order={"Aesa","OmniBar"}},
                get=function()return DB().enemyStyle end,set=function(_,v)DB().enemyStyle=v;Refresh()end},
        }),
        interrupts = Section("ui.cooldown_tracking.separate_interrupts", 2, {
            enabled={type="toggle",name="ui.enable_a54eaf37",order=1,
                get=function()return DB().separateInterrupts==true end,
                set=function(_,v)DB().separateInterrupts=v;Refresh()end},
            appearance={type="select",name="ui.appearance_c407960b",order=2,
                hidden=function()return not DB().separateInterrupts end,
                values={current="ui.cooldown_tracking.current_style",original="ui.cooldown_tracking.original_interruptbar",__order={"current","original"}},
                get=function()return DB().interruptAppearance or "current" end,
                set=function(_,v)DB().interruptAppearance=v;Refresh()end},
        }),
    }
    local function PlateSlider(key,label,lo,hi,order)
        return {type="range",name=label,min=lo,max=hi,step=1,order=order,width="full",suiFullRow=true,
            get=function() return PlateConfig()[key] end,
            set=function(_,v) PlateConfig()[key]=v; V:Refresh() end}
    end
    local function Label(key) return function() return SUI.L[key] end end
    group.args.plates={type="group",name="ui.cooldown_tracking.plate_settings",order=20,
        hidden=function() return DB().enemyMode~="plates" end,
        args={appearance=Section("ui.appearance_c407960b",1,{
            align={type="select",name="ui.cooldown_tracking.icon_growth",order=1,
                values={left="ui.options_f80a0cc7d0",center="ui.cooldown_tracking.from_center",right="ui.options_79b471d2d2",__order={"left","center","right"}},
                get=function() return PlateConfig().align end,
                set=function(_,v) PlateConfig().align=v; V:Refresh() end},
            size=PlateSlider("size",Label("PA_Size"),10,64,2),
            perRow=PlateSlider("perRow",Label("PA_PerRow"),1,20,3),
            spacing=PlateSlider("spacing",Label("PA_Spacing"),0,20,4),
            gap=PlateSlider("gap","ui.cooldown_tracking.aura_gap",0,40,5),
            x=PlateSlider("x",Label("PA_OffsetX"),-150,150,6),
            y=PlateSlider("y",Label("PA_OffsetY"),-100,150,7),
            edge={type="toggle",name=Label("PA_CooldownEdge"),order=8,
                get=function() return PlateConfig().cooldownEdge end,
                set=function(_,v) PlateConfig().cooldownEdge=v; V:Refresh() end},
        })}}
    group.args.general.args.interrupts.hidden=function() return DB().enemyMode~="standalone" end
    for _,style in ipairs({"Aesa","OmniBar","Interrupts"}) do
        local current=style
        local extra=current=="Interrupts"
        local function EditingInterrupts(db)
            return current == "OmniBar" and V.omniInterruptsSelected and SplitOmniBar(db)
        end
        local function C()
            local db = DB()
            return EditingInterrupts(db) and OmniInterrupts(db) or db.enemyViews[current]
        end
        local function Changed() V:Apply(); SUI:NotifySarychUIOptionsChange() end
        local function Slider(key,label,min,max,order)
            return {type="range",name=label,min=min,max=max,step=1,order=order,width="full",suiFullRow=true,
                get=function()return C()[key]end,set=function(_,v)C()[key]=v;V:Refresh()end}
        end
        local function Select(key,label,values,default,order)
            return {type="select",name=label,values=values,order=order,width="full",suiFullRow=true,
                get=function()local v=C()[key];if v==nil then return default end;return v end,
                set=function(_,v)C()[key]=v;Changed()end}
        end
        local function Toggle(key,label,default,order)
            return {type="toggle",name=label,order=order,
                get=function()local v=C()[key];if v==nil then return default end;return v end,
                set=function(_,v)C()[key]=v;Changed()end}
        end
        local function Move(positionGroup, label, order)
            local function Target()
                if current=="OmniBar" and EditingInterrupts(DB()) then return "Interrupts","separateInterrupts" end
                return current,positionGroup
            end
            local function IsMoving()
                local style, target = Target()
                return V.editHost and V.editHost.style==style and V.editHost.group==target
            end
            return {type="execute",name=function()
                return SUI:T(label) .. (IsMoving() and SUI:T("ui.options_86bab9d866") or "")
            end,order=order,width="full",
                disabled=function()return current=="Aesa" and C()[positionGroup.."Enabled"]==false end,
                func=function()
                    local _,target=Target()
                    V:Refresh();V:SetEditing(not IsMoving(),target);V:Refresh();SUI:NotifySarychUIOptionsChange()
                end,
                suiResetDefaults=function()
                    local style,target=Target()
                    local host=Host(style,target)
                    local pos=DB().enemyViews[style].positions[target]
                    pos.point,pos.relativePoint,pos.x,pos.y="CENTER","CENTER",200,DefaultY(target)
                    host:ClearAllPoints();host:SetPoint(pos.point,UIParent,pos.relativePoint,pos.x,pos.y)
                    SUI.PositionDragPanel:SyncDraftIfOpen(host.dragID,pos.x,pos.y,pos.point,pos.relativePoint)
                    V:Refresh()
                end}
        end
        local args={}
        group.args[current]={type="group",name=extra and "ui.cooldown_tracking.interrupt_settings" or SUI:T("ui.cooldown_tracking.style_settings", names[current]),order=extra and 21 or 20,
            hidden=function()
                if extra then return not SeparateInterrupts(DB()) end
                return DB().enemyMode~="standalone" or DB().enemyStyle~=current
            end,args=args}
        if current=="Aesa" then
            args.units=Section("ui.cooldown_tracking.show_for",1)
            args.units.suiThreeCol=true
            for index,unit in ipairs(trackedUnits) do
                args.units.args[unit]=Toggle(unit.."Enabled",UnitLabel(unit),true,index)
            end
        end
        if current=="OmniBar" then
            local function RefreshPanel()
                SUI:NotifySarychUIOptionsChange()
                if SUI.OptionsCore and SUI.OptionsCore.ScheduleSmartRefresh then SUI.OptionsCore:ScheduleSmartRefresh(true) end
            end
            args.panel=Section("",0,{
                select={
                    type="select",name="ui.cooldown_tracking.panel",order=1,
                    values={OmniBar="OmniBar",Interrupts=SUI:T("interrupts"),__order={"OmniBar","Interrupts"}},
                    get=function() return EditingInterrupts(DB()) and "Interrupts" or "OmniBar" end,
                    set=function(_,value)
                        V:SetEditing(false)
                        V.omniInterruptsSelected = value=="Interrupts"
                        RefreshPanel()
                    end,
                },
                button={
                    type="execute",name="ui.common.reset",order=2,
                    func=function()
                        local db=DB()
                        if not SplitOmniBar(db) then return end
                        V:SetEditing(false)
                        -- Preserve the other panel's previous look even before its first draw.
                        local interruptsView=OmniInterrupts(db)
                        local defaults={}
                        InitView(defaults,"OmniBar")
                        CopyOmniAppearance(EditingInterrupts(db) and interruptsView or db.enemyViews.OmniBar,defaults)
                        args.position.args.move.suiResetDefaults()
                        RefreshPanel()
                    end,
                },
            })
            args.panel.suiSelectWithButton=true
            args.panel.suiBorderless=true
            args.panel.hidden=function() return not SplitOmniBar(DB()) end
        end
        args.appearance=Section("ui.appearance_c407960b",current=="Aesa" and 3 or current=="OmniBar" and 2 or 1)
        local appearance=args.appearance.args
        if current=="Aesa" then
            appearance.display=Select("display","ui.tooltip.mode",{bars="ui.arena.timer_bars",icons="ui.arena.timer_icons",__order={"bars","icons"}},"bars",1)
        end
        appearance.size=Slider("size",function()
            return current=="Aesa" and C().display~="icons" and "ui.arena.timer_bar_height" or "ui.attack.icon_size"
        end,12,64,2)
        appearance.rows=Slider("rows","ui.cooldown_tracking.max_timers",1,40,4)
        appearance.spacing=Slider("spacing","ui.options_7a88372d69",0,20,5)
        if current=="Aesa" then
            local function Icons()return C().display=="icons" end
            appearance.width=Slider("width","ui.arena.timer_bar_width",80,400,3)
            appearance.width.hidden=Icons
            appearance.perColumn=Slider("perColumn","ui.cooldown_tracking.icons_per_column",1,40,3.1)
            appearance.perColumn.hidden=function()return not Icons()end
            appearance.columnDirection=Select("columnDirection","ui.cooldown_tracking.column_direction",
                {right="ui.options_85d9486df1",left="ui.options_b52750122c",__order={"right","left"}},"right",3.2)
            appearance.columnDirection.hidden=function()return not Icons()end
            appearance.spacing.name=function()return Icons() and "ui.cooldown_tracking.row_spacing" or "ui.options_7a88372d69" end
            appearance.columnSpacing=Slider("columnSpacing","ui.cooldown_tracking.column_spacing",0,60,5.1)
            appearance.columnSpacing.hidden=appearance.columnDirection.hidden
            appearance.iconSide=Select("iconSide","ui.cooldown_tracking.icon_position",{left="ui.attack.position.left",right="ui.attack.position.right",__order={"left","right"}},"left",6)
            appearance.sort=Select("sort","ui.cooldown_tracking.cooldown_order",{first="ui.cooldown_tracking.expiring_top",last="ui.cooldown_tracking.expiring_bottom",__order={"first","last"}},"first",7)
            args.bars=Section("ui.cooldown_tracking.bar_appearance",4,{
                texture=Select("texture","ui.texture",TextureChoices,"SarychUI Aesa - Steel",1),
                colorMode=Select("colorMode","ui.cooldown_tracking.bar_color",{original="ui.cooldown_tracking.addon_style",class="ui.by_class",custom="ui.options_e51629dea7",remaining="ui.cooldown_tracking.by_time",__order={"original","class","custom","remaining"}},"original",2),
                color={type="color",name="ui.options_e51629dea7",order=3,
                    hidden=function()return C().colorMode~="custom" end,
                    get=function()return unpack(C().color)end,
                    set=function(_,r,g,b)C().color={r,g,b};V:Refresh()end},
                highlightNew=Toggle("highlightNew","ui.cooldown_tracking.highlight_new",true,4),
            })
            args.bars.hidden=Icons
            args.bars.args.highlightNew.hidden=function() return (C().colorMode or "original")~="original" end
        else
            appearance.perRow=Slider("perRow","ui.cooldown_tracking.icons_per_row",1,20,3)
        end
        if not extra then
            appearance.alpha=Slider("alpha","ui.transparency_94a43d8b",0.1,1,8);appearance.alpha.step=0.05
            appearance.growUp=Toggle("growUp","ui.cooldown_tracking.grow_up",current=="OmniBar",9)
            if current=="OmniBar" then
                appearance.growUp.width, appearance.growUp.suiFullRow = "full", true
                appearance.centerRows=Toggle("centerRows","ui.cooldown_tracking.center_rows",true,10)
                appearance.centerRows.width, appearance.centerRows.suiFullRow = "full", true
                appearance.names=Toggle("names","ui.cooldown_tracking.enemy_names",false,6)
                appearance.align=Select("align","ui.cooldown_tracking.icon_growth",{left="ui.options_f80a0cc7d0",center="ui.cooldown_tracking.from_center",right="ui.options_79b471d2d2",__order={"left","center","right"}},"left",7)
            end
        else
            args.appearance.hidden=function()return DB().interruptAppearance~="original" end
        end
        args.position=Section("ui.position_a70a9ff4",current=="OmniBar" and 1 or 2)
        if current=="Aesa" then
            for index,unit in ipairs(trackedUnits) do
                args.position.args[unit]=Move(unit,SUI:T("ui.move_named", UnitLabel(unit)),index)
            end
        else
            args.position.args.move=Move(extra and "separateInterrupts" or "all",extra and SUI:T("ui.move_named", SUI:T("interrupts")) or "ui.arena.timer_move",extra and 6 or 1)
        end
    end
    group.suiTabBarExtra = {
        type = "execute", name = "ui.options_ec1868c5a7",
        suiTestActive = TestActive, disabled = TestDisabled, func = ToggleTest,
    }
    local interruptOptions=group.args.Interrupts
    group.args.Interrupts=nil
    local interruptMove=interruptOptions.args.position.args.move
    interruptMove.hidden=function() local db=DB();return not SeparateInterrupts(db) or SplitOmniBar(db) end
    interruptOptions.args.position=nil
    interruptOptions.inline=true
    interruptOptions.hidden=function()
        return not SeparateInterrupts(DB()) or DB().interruptAppearance~="original"
    end
    for _,skin in ipairs({"Aesa","OmniBar"}) do
        group.args[skin].args.position.args.interrupts=interruptMove
        group.args[skin].args.interrupts=interruptOptions
    end
end
