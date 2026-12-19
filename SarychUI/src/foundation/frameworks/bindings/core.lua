-- Hover binding sessions. Providers supply buttons; only OK writes bindings.
local SUI = SarychUI
local Mode = {providers={}, overlays={}}
SUI.BindingMode = Mode

local function Copy(source)
    local result = {}
    for key, value in pairs(source) do result[key] = value end
    return result
end

function Mode:RegisterProvider(id, provider)
    self.providers[id] = provider
end

function Mode:IsActive(id)
    return self.session ~= nil and (not id or self.session.id == id)
end

-- GetBindingKey avoids depending on the version-specific GetBinding tuple.
function Mode:ReadBindings()
    local result = {}
    local function Read(command)
        if not command then return end
        for _, key in ipairs({GetBindingKey(command)}) do result[key] = command end
    end
    for i = 1, GetNumBindings() do Read(GetBinding(i)) end
    for _, entry in ipairs(self.entries or {}) do
        Read(entry.command)
        for _, alias in ipairs(entry.aliases or {}) do Read(alias) end
    end
    return result
end

local function Same(a, b)
    for key, value in pairs(a) do if b[key] ~= value then return false end end
    for key, value in pairs(b) do if a[key] ~= value then return false end end
    return true
end

function Mode:ApplyBindings(desired)
    local current = self:ReadBindings()
    for key, command in pairs(current) do
        if desired[key] ~= command and not SetBinding(key) then return false end
    end
    for key, command in pairs(desired) do
        if current[key] ~= command and not SetBinding(key, command) then return false end
    end
    return true
end

-- Edit a single native binding outside the hover editor. Only an explicit
-- key edit persists the active account/character set. Override keys are
-- deliberately excluded from conflict detection.
function Mode:SetCommandKey(command, index, key)
    if self.session or InCombatLockdown() then return end
    local set = GetCurrentBindingSet()
    if set ~= 1 and set ~= 2 then return end
    local old = select(index, GetBindingKey(command))
    local bound = key and GetBindingAction(key) or ""
    if old == key or bound == command then return end
    local function Commit()
        if self.session or InCombatLockdown() or GetCurrentBindingSet() ~= set
            or select(index, GetBindingKey(command)) ~= old
            or (key and (GetBindingAction(key) or "") ~= bound) then return end
        if old and not SetBinding(old) then return SUI:Print(SUI:T("ui.bindings.failed")) end
        if key and not SetBinding(key, command) then
            if old then SetBinding(old, command) end
            return SUI:Print(SUI:T("ui.bindings.failed"))
        end
        SaveBindings(set)
    end
    if bound ~= "" then
        SUI:ShowReloadPopup(SUI:T("ui.bindings.replace_key", key, _G["BINDING_NAME_" .. bound] or bound), nil, Commit)
    else
        Commit()
    end
end

function Mode:GetKeys(entry)
    local session, keys = self.session, {}
    if not session then return keys end
    for key, command in pairs(session.drafts[session.set]) do
        local matches = command == entry.command
        for _, alias in ipairs(entry.aliases or {}) do if command == alias then matches = true end end
        if matches then keys[#keys + 1] = key end
    end
    table.sort(keys)
    return keys
end

function Mode:Clear(entry)
    if not self.session or InCombatLockdown() then return false end
    local draft = self.session.drafts[self.session.set]
    for _, key in ipairs(self:GetKeys(entry)) do draft[key] = nil end
    self:RefreshLabels()
    return true
end

function Mode:Assign(entry, key)
    if not self.session or InCombatLockdown() or not key then return false end
    local draft = self.session.drafts[self.session.set]
    local previous = draft[key]
    draft[key] = entry.command
    self:RefreshLabels()
    if previous and previous ~= entry.command then
        self:SetStatus(string.format(SUI:T("ui.bindings.reassigned"), GetBindingText(key, "KEY_"),
            _G["BINDING_NAME_" .. previous] or previous))
    else self:SetStatus("") end
    return true
end

local modifiers = {LSHIFT=true, RSHIFT=true, LCTRL=true, RCTRL=true, LALT=true, RALT=true, UNKNOWN=true}
function Mode:CaptureKey(entry, key)
    if not self.session or self.hovered ~= entry or InCombatLockdown() then return end
    if modifiers[key] then return end
    if key == "ESCAPE" then self:Clear(entry); return end
    local shift, ctrl, alt = IsShiftKeyDown(), IsControlKeyDown(), IsAltKeyDown()
    if (key == "LeftButton" or key == "RightButton") and not (shift or ctrl or alt) then return end
    key = ({LeftButton="BUTTON1", RightButton="BUTTON2", MiddleButton="BUTTON3"})[key] or key:upper()
    if shift then key = "SHIFT-" .. key end
    if ctrl then key = "CTRL-" .. key end
    if alt then key = "ALT-" .. key end
    self:Assign(entry, key)
end

function Mode:SelectSet(characterOnly)
    local session = self.session
    if not session or InCombatLockdown() then return end
    local set = characterOnly and 2 or 1
    if not session.drafts[set] then
        -- Read the other saved set, then restore the exact pre-session runtime
        -- bindings, including any unsaved keys. Nothing is persisted here.
        self.changing = true
        LoadBindings(set)
        session.drafts[set] = self:ReadBindings()
        LoadBindings(session.originalSet)
        local restored = self:ApplyBindings(session.original)
        self.changing = false
        if not restored then self:Stop(); return end
    end
    session.set = set
    self:RefreshLabels()
    self:SetStatus("")
end

function Mode:Save()
    local session = self.session
    if not session or InCombatLockdown() then return false end
    if not Same(self:ReadBindings(), session.original) then
        self:Stop()
        return false
    end
    self.changing = true
    local ok = self:ApplyBindings(session.drafts[session.set])
    if ok then SaveBindings(session.set) else self:ApplyBindings(session.original) end
    self.changing = false
    if ok then self:Stop()
    else self:SetStatus(SUI:T("ui.bindings.failed")) end
    return ok
end

function Mode:Start(id)
    if self.session or InCombatLockdown() then return false end
    local provider = self.providers[id]
    if not provider or not provider.available() then return false end
    self.entries = provider.collect()
    if #self.entries == 0 then return false end
    local original = self:ReadBindings()
    local set = GetCurrentBindingSet() == 2 and 2 or 1
    self.session = {id=id, provider=provider, original=original, originalSet=set,
        set=set, drafts={[set]=Copy(original)}}
    self:ShowUI()
    return true
end

function Mode:Stop()
    local session = self.session
    if not session then return end
    self.session, self.hovered = nil, nil
    self:HideUI()
    if session.provider.finished then session.provider.finished() end
    self.entries = nil
end

function Mode:OnEvent(event)
    if not self.session or self.changing then return end
    if event ~= "UPDATE_BINDINGS" or not Same(self:ReadBindings(), self.session.original) then self:Stop() end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_LOGOUT")
events:RegisterEvent("UPDATE_BINDINGS")
events:SetScript("OnEvent", function(_, event) Mode:OnEvent(event) end)
