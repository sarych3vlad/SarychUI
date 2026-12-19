-- Local section search, including individual Alt controls and their help text.
-- No index, timers or option callbacks run until the search is opened.
local SUI = SarychUI
local Search = {}
SUI.OptionsSearch = Search
local LIMIT, BATCH = 8, 80
local ROW_HEIGHT = 32
local concat, lower = table.concat, string.lower

local caseMap = {}
local upper = {"А","Б","В","Г","Д","Е","Ё","Ж","З","И","Й","К","Л","М","Н","О","П","Р","С","Т","У","Ф","Х","Ц","Ч","Ш","Щ","Ъ","Ы","Ь","Э","Ю","Я","І","Ї","Є","Ґ","Á","É","Í","Ó","Ú","Ü","Ñ"}
local small = {"а","б","в","г","д","е","е","ж","з","и","й","к","л","м","н","о","п","р","с","т","у","ф","х","ц","ч","ш","щ","ъ","ы","ь","э","ю","я","і","ї","є","ґ","á","é","í","ó","ú","ü","ñ"}
for i, char in ipairs(upper) do caseMap[char] = small[i] end
caseMap["ё"] = "е"
for capital, smallLetter in pairs({
    ["À"]="à", ["Â"]="â", ["Ä"]="ä", ["Ã"]="ã", ["Ç"]="ç", ["È"]="è", ["Ê"]="ê",
    ["Ë"]="ë", ["Î"]="î", ["Ï"]="ï", ["Ô"]="ô", ["Ö"]="ö", ["Õ"]="õ", ["Œ"]="œ",
    ["Ù"]="ù", ["Û"]="û", ["Ÿ"]="ÿ", ["ẞ"]="ß",
}) do caseMap[capital] = smallLetter end
local altAliases = { ["фде"]="alt", ["альт"]="alt", ["алт"]="alt" }
-- Explicit bytes: Windows Lua character classes can classify UTF-8 bytes as punctuation.
local WORD_PATTERN = "[a-z0-9\128-\255]+"
local controlTypes = {toggle=true, select=true, multiselect=true, range=true,
    input=true, execute=true, color=true, keybinding=true}

local function Plain(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        :gsub("|T.-|t", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|n", " ")
        :gsub("[ \t\r\n]+", " "):gsub("^ +", ""):gsub(" +$", ""))
end

function Search:FoldPlain(text)
    -- Lua 5.1's C-locale lower() can corrupt UTF-8 bytes on Windows.
    return (text:gsub("[A-Z]", lower):gsub("[\194-\244][\128-\191]+", caseMap))
end

function Search:Fold(text)
    return self:FoldPlain(Plain(text))
end

-- Keep the draft unambiguous across type changes and options rebuilds.
local function SpellDraft(id)
    return GetSpellInfo(id).." ("..id..")"
end

function Search:DraftSpellID(text)
    local id = tonumber(text)
    if id then return id end
    local name, digits = text:match("^(.+) %((%d+)%)$")
    if digits and GetSpellInfo(tonumber(digits)) == name then return tonumber(digits) end
end

-- GetSpellLink(name) only covers spells known to the character. Search the
-- client's localized names in slices, including unlearned enemy abilities.
-- Retain only hits for the last completed query while this input is mounted.
function Search:NewSpellLookup(getSpells, aliases, records)
    local search = self
    aliases = aliases or {}
    local previous, hits
    return function(text)
        local query = search:Fold(text)
        if query == "" or search:DraftSpellID(text) then return end
        local exact, prefix, partial, seen = {}, {}, {}, {}
        local function Match(id)
            id = aliases[id] or id
            if not id or seen[id] then return end
            local name = GetSpellInfo(id)
            if not name then return end
            local folded = search:FoldPlain(name)
            local at = folded:find(query, 1, true)
            if not at then return end
            seen[id] = true
            local bucket = folded == query and exact or at == 1 and prefix or partial
            bucket[#bucket+1] = id
        end
        local function Label(id)
            local name, rank, icon = GetSpellInfo(id)
            local image = icon and ("|T"..icon..":16|t ") or ""
            local suffix = rank and rank ~= "" and (" ("..rank..")") or ""
            return image.."|cffffd700"..id.."|r  "..name..suffix
        end
        local subset = previous and query:find(previous, 1, true) and hits
        -- Seed the first suggestions from the addon and spellbook, including
        -- custom IDs outside the stock client range. Numeric entry is uncapped.
        local cursor, limit = 1, subset and #subset or 100000
        local seed = not subset and (records or {})
        local key
        local function Results()
            local ids = {}
            for _, bucket in ipairs({exact, prefix, partial}) do
                for _, id in ipairs(bucket) do ids[#ids+1] = id end
            end
            return { keys=ids, label=Label, draft=SpellDraft, choice=#exact == 1 and exact[1] or (#ids == 1 and ids[1]) }
        end
        if GetSpellLink then
            local ok, link = pcall(GetSpellLink, text)
            if ok and type(link) == "string" then Match(tonumber(link:match("spell:(%d+)"))) end
        end
        return function()
            local start = debugprofilestop and debugprofilestop()
            if seed then
                for i=1,512 do
                    key = next(seed, key)
                    if not key then
                        seed = nil
                        for id in pairs(getSpells() or {}) do Match(id) end
                        if next(seen) then return nil, Results() end
                        break
                    end
                    Match(key)
                end
                if seed then return end
            end
            local stop = math.min(cursor + 4095, limit)
            while cursor <= stop do
                Match(subset and subset[cursor] or cursor)
                cursor = cursor + 1
                if start and cursor % 128 == 0 and debugprofilestop() - start >= 2 then break end
            end
            if cursor <= limit then return end
            local result = Results()
            previous, hits = query, result.keys
            return result
        end
    end
end

function Search:Normalize(text)
    return (self:Fold(text):gsub(WORD_PATTERN, altAliases))
end

local function HasAlt(text)
    for word in text:gmatch(WORD_PATTERN) do if word == "alt" then return true end end
    return false
end

local function IsAltIcon(icon)
    local shared = SUI.DOTA_ALT_HELP_ICON
    return shared and icon and (icon == shared or
        (type(icon) == "table" and icon.path and icon.path == shared.path))
end

local function Copy(path, key)
    local copy = {}
    for i, value in ipairs(path or {}) do copy[i] = value end
    if key ~= nil then copy[#copy + 1] = key end
    return copy
end

local function Info(path, opt, handler)
    local info = Copy(path)
    info.option, info.options, info.arg, info.type = opt, opt, opt.arg, opt.type
    info.handler = opt.handler or handler
    return info
end

local function Value(opt, field, info)
    local value = opt[field]
    if type(value) == "function" then
        local ok, result = pcall(value, info)
        return ok and result or nil, ok
    end
    return value, true
end

local function Visible(opt, info)
    local hidden, ok = Value(opt, "hidden", info)
    return ok and not hidden
end

local function Name(opt, info)
    local name = Value(opt, "name", info)
    return Plain(type(name) == "string" and SUI:T(name) or "")
end

local function Locale()
    return SUI._activeUILocale or SUI:GetUILocale()
end

function Search:Invalidate()
    self.index, self.builder = nil, nil
    self:UpdatePlaceholder()
    if self.open then self:Queue() end
end

function Search:CancelReveal()
    if self.pending or self.open then return end
    if self.driver then self.driver:SetScript("OnUpdate", nil) end
    if self.highlight then self.highlight:Hide() end
end

function Search:BeginIndex()
    local core = SUI.OptionsCore
    core:EnsureStructure()
    self.root, self.locale = core:GetRootOptionsTable(), Locale()
    local entries, visiting, visited = {}, {}, 0
    self.builder = coroutine.create(function()
        local function Visit(opt, path, labels, section, handler)
            if type(opt) ~= "table" or visiting[opt] or #path > 32 then return end
            local leaf = opt.suiToggleSelect or controlTypes[opt.type]
            if not leaf and opt.type ~= "group" and opt.type ~= "header" then return end
            visited = visited + 1
            if visited % BATCH == 0 then coroutine.yield() end
            local info = Info(path, opt, handler)
            if not Visible(opt, info) then return end
            local label = Name(opt, info)
            local title = self:Normalize(label)
            local desc = Value(opt, "desc", info)
            local details = self:Normalize(type(desc) == "string" and SUI:T(desc) or "")
            local altIcon = IsAltIcon(opt.suiHelpIcon) or IsAltIcon(opt.suiHeaderTrailingIcon)
            if altIcon then details = details .. " alt" end
            local alt = HasAlt(title) or HasAlt(details)
            local nextLabels = labels
            if label ~= "" and label ~= labels[#labels] then nextLabels = Copy(labels, label) end
            if label ~= "" and not label:find("^ui%.") and (not leaf or alt) then
                entries[#entries + 1] = {path=path, section=section, label=label,
                    breadcrumb=concat(labels, " › "), title=title, details=details,
                    alt=alt, altOnly=leaf and true or false,
                    context=self:Normalize(concat(labels, " ")),
                    id=concat(path, "/")}
            end
            if not leaf and type(opt.args) == "table" then
                visiting[opt] = true
                for key, child in pairs(opt.args) do
                    if key ~= "ElvUI_NamePlates" and key ~= "SarychUI_Bags" then
                        Visit(child, Copy(path, key), nextLabels, section, info.handler)
                    end
                end
                visiting[opt] = nil
            end
        end
        for _, id in ipairs(core._sectionOrder) do
            local section = core._sections[id]
            if not section.isParent then
                Visit(section.opt, Copy(section.path), {Plain(section.label)}, id)
            end
        end
        local addons = self.root and self.root.args and self.root.args.addons
        if addons and addons.args and addons.args.ported and core._sections["sui:extensions"] then
            Visit(addons.args.ported, {"addons", "ported"}, {Name(addons, Info({"addons"}, addons))}, "sui:addons")
        end
        return entries
    end)
end

function Search:StepIndex()
    if not self.builder then self:BeginIndex() end
    local ok, entries = coroutine.resume(self.builder)
    if not ok then
        self.builder = nil
        geterrorhandler()(entries)
        return false
    end
    if coroutine.status(self.builder) == "dead" then
        self.index, self.builder = entries, nil
        return true
    end
end

function Search:Resolve(entry)
    local node = SUI.OptionsCore:GetRootOptionsTable()
    local handler, path = nil, {}
    for i, key in ipairs(entry.path) do
        path[i] = key
        handler = node and node.handler or handler
        node = node and node.args and node.args[key]
        if not node or not Visible(node, Info(path, node, handler)) then return end
    end
    return node
end

local function Score(entry, query, words, altQuery)
    if entry.altOnly and not altQuery then return end
    if altQuery and not entry.alt then return end
    if entry.title == query then return 10000 end
    if entry.title:sub(1, #query) == query then return 8000 - math.min(#entry.title, 300) end
    if entry.title:find(query, 1, true) then return 6000 - math.min(#entry.title, 300) end
    local score, titleHit = 0, false
    for _, word in ipairs(words) do
        local at = entry.title:find(word, 1, true)
        if at then score = score + (at == 1 and 200 or 100); titleHit = true
        elseif altQuery and entry.details:find(word, 1, true) then score = score + 30; titleHit = true
        elseif entry.context:find(word, 1, true) then score = score + 10
        else return end
    end
    return titleHit and score or nil
end

function Search:Find(query)
    query = self:Normalize(query)
    local _, length = query:gsub("[^\128-\191]", "")
    if length < 2 then return {} end
    local words, ranked = {}, {}
    local altQuery = HasAlt(query)
    for word in query:gmatch("[^ ]+") do words[#words + 1] = word end
    for _, entry in ipairs(self.index or {}) do
        local score = Score(entry, query, words, altQuery)
        if score then ranked[#ranked + 1] = {entry=entry, score=score} end
    end
    table.sort(ranked, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.entry.id < b.entry.id
    end)
    local found = {}
    for _, match in ipairs(ranked) do
        if self:Resolve(match.entry) then found[#found + 1] = match.entry end
        if not altQuery and #found == LIMIT then break end
    end
    return found
end

-- Renderers report only during an explicit jump; no per-widget search registry.
function Search:Track(widget, path)
    local pending = self.pending
    if not pending or not widget or not path or #path > #pending.path then return end
    for i, key in ipairs(path) do if pending.path[i] ~= key then return end end
    if not pending.depth or #path > pending.depth then
        pending.target, pending.depth = widget, #path
    end
end

-- A detail pane owns the visible border, outside its scrolling content body.
function Search:TrackPane(pane, path)
    local pending = self.pending
    if not pending or not pane or not path or #path > #pending.path then return end
    for i, key in ipairs(path) do if pending.path[i] ~= key then return end end
    if not pending.paneDepth or #path > pending.paneDepth then
        pending.pane, pending.paneDepth = pane, #path
    end
end

function Search:Navigate(entry)
    if not self:Resolve(entry) then self:Invalidate(); return false end
    local core, path = SUI.OptionsCore, entry.path
    core:EnsureStructure()
    local section = core._sections[entry.section == "sui:addons" and "sui:extensions" or entry.section]
    if not section then return false end
    self:Close()
    core._inlineTabState = core._inlineTabState or {}
    core._twoPaneDetailScroll = core._twoPaneDetailScroll or {}
    local node = core:GetRootOptionsTable()
    for i, key in ipairs(path) do
        node = node and node.args and node.args[key]
        local nextKey = path[i + 1]
        local child = node and node.args and node.args[nextKey]
        -- Inline panels remain on their original paths in the options index.
        if child and node._panelTree and node._panelTree[nextKey] then
            local prefix = concat(path, "/", 1, i)
            core._twoPaneSelected[prefix .. "/" .. nextKey] = path[i + 2]
            if core._twoPaneCollapsed then core._twoPaneCollapsed[prefix] = nil end
        end
        if child and child.type == "group" and not child.inline and not child.dialogInline and not child.guiInline then
            local prefix = concat(path, "/", 1, i)
            core._inlineTabState[prefix] = nextKey
            core._twoPaneSelected[prefix] = nextKey
            core._twoPaneScroll[prefix], core._twoPaneDetailScroll[prefix] = 0, 0
            core._addonListTabState[key] = nextKey
            if i > 1 then core._addonListTabState[path[i - 1] .. "/" .. key] = nextKey end
            if prefix == "addons/ported" then core._addonListSelected = nextKey end
        end
    end
    local sectionID = section.id
    local tab = path[#section.path + 1]
    for _, candidate in ipairs(core:GetTabGroups(section.opt)) do
        if candidate.key == tab then
            core._tabState[sectionID] = tab
            core._subTabState[sectionID .. "/" .. tab] = path[#section.path + 2]
        end
    end
    self.pending = {path=path}
    core._renderedId = nil
    core:SelectSection(entry.section)
    self:EnsureDriver()
    local ticks = 0
    self.driver:SetScript("OnUpdate", function()
        ticks = ticks + 1
        if ticks < 3 then return end
        self.driver:SetScript("OnUpdate", nil)
        local target = self.pending and self.pending.target
        local pane = self.pending and self.pending.pane
        self.pending = nil
        if target and target:IsVisible() then self:Reveal(target, pane) end
    end)
    return true
end

function Search:Reveal(target, pane)
    local parent = target:GetParent()
    while parent do
        if parent:GetObjectType() == "ScrollFrame" then
            local top, bottom = target:GetTop(), target:GetBottom()
            local viewTop, viewBottom = parent:GetTop(), parent:GetBottom()
            if top and bottom and viewTop and viewBottom then
                local delta = (top > viewTop or top - bottom >= viewTop - viewBottom) and (viewTop - top - 6)
                    or bottom < viewBottom and (viewBottom - bottom + 6) or 0
                parent:SetVerticalScroll(math.max(0, math.min(parent:GetVerticalScrollRange(), parent:GetVerticalScroll() + delta)))
            end
        end
        parent = parent:GetParent()
    end
    local border = pane or SUI.OptionsWindow.content
    local glow = self.highlight
    if not glow then
        glow = CreateFrame("Frame", nil, SUI.OptionsWindow.root)
        glow:EnableMouse(false)
        glow:SetBackdrop({edgeFile=SUI.OptionsTheme.textures.flat, edgeSize=1})
        self.highlight = glow
    end
    -- Keep it outside pooled content; anchors do not give the pool ownership.
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", border, "TOPLEFT", 0, 0)
    glow:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", 0, 0)
    glow:SetFrameLevel(border:GetFrameLevel() + 10)
    glow:SetBackdropBorderColor(unpack(SUI.OptionsTheme.colors.accent))
    glow:SetAlpha(1); glow:Show()
    local elapsed = 0
    self.driver:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed >= 1.2 or not border:IsVisible() or not target:IsVisible() then
            glow:Hide(); self.driver:SetScript("OnUpdate", nil)
        else glow:SetAlpha(1 - elapsed / 1.2) end
    end)
end

function Search:EnsureDriver()
    if not self.driver then self.driver = CreateFrame("Frame", nil, SUI.OptionsWindow.root) end
end

function Search:Close()
    self.open, self.builder, self.pending = false, nil, nil
    if self.driver then self.driver:SetScript("OnUpdate", nil) end
    if self.highlight then self.highlight:Hide() end
    if self.edit then self.edit:ClearFocus(); self.edit:SetText(""); self:UpdatePlaceholder() end
    if self.panel then self.panel:SetScript("OnUpdate", nil); self.panel:Hide() end
    self.mouseDown = nil
    self:RefreshField()
end

-- Navigation buttons in the WoW client do not always blur an EditBox.
function Search:Dismiss()
    if self.open then self:Close() end
end

-- Legacy clients have no global mouse-down event. Observe only while the popup
-- is open, without capturing clicks intended for another control or the world.
function Search:CheckOutsideClick()
    if not IsMouseButtonDown or not MouseIsOver then return end
    local down = IsMouseButtonDown()
    if down and not self.mouseDown and not MouseIsOver(self.edit) and not MouseIsOver(self.panel) then
        self:Close()
        return
    end
    self.mouseDown = down
end

function Search:RefreshField()
    if not self.fieldLine then return end
    local T = SUI.OptionsTheme
    self.fieldLine:SetVertexColor(unpack(self.open and T.colors.accent or T.colors.textDim))
    self.fieldLine:SetAlpha(self.open and .75 or (self.hovered and .4 or .16))
    self.searchIcon:SetVertexColor(unpack(self.open and T.colors.text or T.colors.textDim))
end

function Search:UpdatePlaceholder()
    if not self.placeholder then return end
    self.placeholder:SetText(SUI:T("ui.search.placeholder"))
    if not self.open and self.edit:GetText() == "" then self.placeholder:Show() else self.placeholder:Hide() end
end

function Search:SizePanel()
    if #self.results > 0 then
        self.panel:SetHeight(math.min(#self.results, LIMIT) * ROW_HEIGHT + 8 + (#self.results > LIMIT and 16 or 0))
    else
        local height = self.status:GetStringHeight() + 16
        if self.statusDetail:GetText() ~= "" then height = height + 4 + self.statusDetail:GetStringHeight() end
        self.panel:SetHeight(height)
    end
end

function Search:Paint(results, message, detail)
    self.results, self.selected, self.offset = results or {}, 1, 0
    self.status:SetText(message or "")
    self.statusDetail:SetText(detail or "")
    if #self.results > 0 then self.status:Hide(); self.statusDetail:Hide()
    else self.status:Show(); self.statusDetail:Show() end
    self:SizePanel()
    self:SelectRow(1)
    self.panel:Show()
end

function Search:SelectRow(index)
    self.selected = math.max(1, math.min(#(self.results or {}), index))
    local offset = self.offset or 0
    if self.selected <= offset then offset = self.selected - 1
    elseif self.selected > offset + LIMIT then offset = self.selected - LIMIT end
    self.offset = offset
    self:PaintRows()
end

function Search:PaintRows()
    for i, row in ipairs(self.rows) do
        local index = (self.offset or 0) + i
        local entry = self.results[index]
        row.resultIndex = index
        if entry then
            row.title:SetText(entry.label); row.path:SetText(entry.breadcrumb); row:SetAlpha(1); row:Show()
        else row:Hide() end
        row.highlight:SetAlpha(index == self.selected and 1 or 0)
    end
    if #self.results > LIMIT then
        self.counter:SetText(string.format("%d–%d / %d", self.offset + 1,
            math.min(self.offset + LIMIT, #self.results), #self.results))
        self.counter:Show()
    else self.counter:Hide() end
end

function Search:Scroll(delta)
    local count = #(self.results or {})
    self.offset = math.max(0, math.min(math.max(0, count - LIMIT), (self.offset or 0) - delta * 3))
    self.selected = math.max(self.offset + 1, math.min(self.offset + LIMIT, self.selected or 1))
    self:PaintRows()
end

function Search:Queue()
    if not self.open then return end
    -- Clear stale hits immediately, but avoid flashing a loading panel on each key.
    self.results = {}
    for _, row in ipairs(self.rows) do row:SetAlpha(.45) end
    self:EnsureDriver()
    local delay = 0
    self.driver:SetScript("OnUpdate", function(_, dt)
        delay = delay + dt
        if delay < .12 then return end
        if self.root ~= SUI.OptionsCore:GetRootOptionsTable() or self.locale ~= Locale() then
            self.index, self.builder = nil, nil
        end
        local query = self:Normalize(self.edit:GetText())
        local _, length = query:gsub("[^\128-\191]", "")
        if length < 2 then
            self:Paint({}, SUI:T("ui.search.hint"), SUI:T("ui.search.examples")); self.driver:SetScript("OnUpdate", nil); return
        end
        if not self.index then
            self:Paint({}, SUI:T("ui.search.loading"))
            local done = self:StepIndex()
            if done == false then self:Paint({}, SUI:T("ui.search.unavailable")); self.driver:SetScript("OnUpdate", nil) end
            if not done then return end
        end
        self:Paint(self:Find(query), SUI:T("ui.search.empty"), SUI:T("ui.search.retry"))
        self.driver:SetScript("OnUpdate", nil)
    end)
end

function Search:Open()
    if self.open then return end
    self:EnsureUI()
    SUI.OptionsWidgets:CloseOpenDropdown()
    if self.driver then self.driver:SetScript("OnUpdate", nil) end
    if self.highlight then self.highlight:Hide() end
    self.pending = nil
    self.open = true
    self:UpdatePlaceholder()
    self.mouseDown = IsMouseButtonDown and IsMouseButtonDown()
    self.panel:SetScript("OnUpdate", self.outsideClickHandler)
    self:RefreshField()
    -- Names and visibility callbacks can change while the window is closed.
    self.index, self.builder = nil, nil
    if self.edit:GetText() == "" then self:Paint({}, SUI:T("ui.search.hint"), SUI:T("ui.search.examples"))
    else self:Queue() end
end

function Search:Attach(window, header, close)
    if self.edit then return end
    local T = SUI.OptionsTheme
    self.window = window
    window.root:HookScript("OnHide", function() self:Close() end)
    local edit = CreateFrame("EditBox", nil, header)
    edit:SetSize(240, 16); edit:SetPoint("RIGHT", close, "LEFT", -6, 0)
    edit:SetFontObject(T.fonts.normal); edit:SetAutoFocus(false); edit:SetMaxLetters(80)
    edit:SetAltArrowKeyMode(false)
    edit:SetTextInsets(24, 8, 0, 0)
    T:ApplyFlat(edit, T.colors.inputBg, T.colors.borderSoft)
    -- A quiet inset surface, not another rectangle touching the header border.
    edit:SetBackdropBorderColor(0, 0, 0, 0)
    self.edit = edit
    local icon = edit:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    icon:SetSize(12, 12); icon:SetPoint("LEFT", edit, "LEFT", 6, 0)
    self.searchIcon = icon
    local line = edit:CreateTexture(nil, "OVERLAY")
    line:SetTexture(T.textures.flat); line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT", edit, "BOTTOMLEFT", 3, 0)
    line:SetPoint("BOTTOMRIGHT", edit, "BOTTOMRIGHT", -3, 0)
    self.fieldLine = line
    self:RefreshField()
    local placeholder = edit:CreateFontString(nil, "OVERLAY", T.fonts.normal)
    placeholder:SetPoint("LEFT", edit, "LEFT", 24, 0)
    T:SetTextColor(placeholder, "textDim")
    self.placeholder = placeholder
    self:UpdatePlaceholder()
    edit:SetScript("OnShow", function() self:UpdatePlaceholder() end)
    edit:SetScript("OnEditFocusGained", function() self:Open() end)
    edit:SetScript("OnEnter", function() self.hovered = true; self:RefreshField() end)
    edit:SetScript("OnLeave", function() self.hovered = false; self:RefreshField() end)
    edit:SetScript("OnTextChanged", function() self:UpdatePlaceholder(); self:Queue() end)
    edit:SetScript("OnEscapePressed", function() self:Close() end)
    edit:SetScript("OnEnterPressed", function()
        local entry = self.open and self.results and self.results[self.selected]
        if entry then self:Navigate(entry) end
    end)
    edit:SetScript("OnKeyDown", function(_, key)
        if not self.open then return end
        if key == "UP" then self:SelectRow(self.selected - 1)
        elseif key == "DOWN" then self:SelectRow(self.selected + 1) end
    end)
    edit:SetScript("OnEditFocusLost", function()
        if self.open and not (MouseIsOver and self.panel and MouseIsOver(self.panel)) then self:Close() end
    end)
    edit:SetScript("OnSizeChanged", function()
        if self.panel then self.panel:SetWidth(edit:GetWidth()); self:SizePanel() end
    end)
end

function Search:EnsureUI()
    if self.panel then return end
    local window, edit, T = self.window, self.edit, SUI.OptionsTheme
    local panel = CreateFrame("Frame", nil, window.root)
    -- Six clear pixels below the header, even though the input is inset within it.
    local gap = 6 + (window.header:GetHeight() - edit:GetHeight()) / 2
    panel:SetWidth(edit:GetWidth()); panel:SetPoint("TOPLEFT", edit, "BOTTOMLEFT", 0, -gap)
    panel:SetPoint("TOPRIGHT", edit, "BOTTOMRIGHT", 0, -gap)
    panel:SetFrameStrata("FULLSCREEN_DIALOG"); panel:EnableMouse(true)
    panel:EnableMouseWheel(true)
    panel:SetScript("OnMouseWheel", function(_, delta) self:Scroll(delta) end)
    T:ApplyFlat(panel, T.colors.dropdownBg, T.colors.borderSoft)
    panel:Hide(); self.panel = panel
    self.outsideClickHandler = function() self:CheckOutsideClick() end
    self.rows = {}
    for i = 1, LIMIT do
        local row = CreateFrame("Button", nil, panel)
        row:SetPoint("TOPLEFT", panel, "TOPLEFT", 4, -4 - (i - 1) * ROW_HEIGHT)
        row:SetPoint("RIGHT", panel, "RIGHT", -4, 0); row:SetHeight(ROW_HEIGHT)
        local highlight = row:CreateTexture(nil, "BACKGROUND")
        highlight:SetAllPoints(row); highlight:SetTexture(T.textures.flat)
        highlight:SetVertexColor(unpack(T.colors.navActive)); row.highlight = highlight
        local title = row:CreateFontString(nil, "OVERLAY", T.fonts.normal)
        title:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -3)
        title:SetPoint("RIGHT", row, "RIGHT", -8, 0); title:SetJustifyH("LEFT"); title:SetWordWrap(false)
        T:SetTextColor(title, "text"); row.title = title
        local path = row:CreateFontString(nil, "OVERLAY", T.fonts.small)
        path:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -17)
        path:SetPoint("RIGHT", row, "RIGHT", -8, 0); path:SetJustifyH("LEFT"); path:SetWordWrap(false)
        T:SetTextColor(path, "textDim"); row.path = path
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta) self:Scroll(delta) end)
        row:SetScript("OnEnter", function() self:SelectRow(row.resultIndex or i) end)
        row:SetScript("OnClick", function()
            local entry = self.results[row.resultIndex or i]
            if entry then self:Navigate(entry) end
        end)
        self.rows[i] = row
    end
    local status = panel:CreateFontString(nil, "OVERLAY", T.fonts.normal)
    status:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8); T:SetTextColor(status, "text")
    status:SetPoint("RIGHT", panel, "RIGHT", -8, 0); status:SetJustifyH("LEFT")
    self.status = status
    local detail = panel:CreateFontString(nil, "OVERLAY", T.fonts.small)
    detail:SetPoint("TOPLEFT", status, "BOTTOMLEFT", 0, -4)
    detail:SetPoint("RIGHT", panel, "RIGHT", -8, 0)
    detail:SetJustifyH("LEFT"); detail:SetWordWrap(true); T:SetTextColor(detail, "textDim")
    self.statusDetail = detail
    self.counter = panel:CreateFontString(nil, "OVERLAY", T.fonts.small)
    self.counter:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -8, 4)
    T:SetTextColor(self.counter, "textDim"); self.counter:Hide()
end
