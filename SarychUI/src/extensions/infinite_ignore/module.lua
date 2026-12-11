-- Optional client-side ignore list. No hooks, filters or saved list while unused.
-- Server ignores remain server-owned; new extended entries are local only.
local SUI = SarychUI
local module = {}
SUI:RegisterExtension("infinite_ignore", module)

local events = {
    "CHAT_MSG_ACHIEVEMENT", "CHAT_MSG_BATTLEGROUND", "CHAT_MSG_BATTLEGROUND_LEADER",
    "CHAT_MSG_CHANNEL", "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE",
    "CHAT_MSG_EMOTE", "CHAT_MSG_GUILD", "CHAT_MSG_GUILD_ACHIEVEMENT", "CHAT_MSG_OFFICER",
    "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
    "CHAT_MSG_RAID_WARNING", "CHAT_MSG_SAY", "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_WHISPER", "CHAT_MSG_YELL",
}
local apiNames = {"AddIgnore", "DelIgnore", "AddOrDelIgnore", "GetIgnoreName",
    "GetNumIgnores", "GetSelectedIgnore", "SetSelectedIgnore"}
local lowerChars, upperChars = {}, {}
-- UTF-8 names must not rely on ASCII string.lower alone.
local upperAlphabet, lowerAlphabet = {}, {}
for ch in ("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"):gmatch("..") do upperAlphabet[#upperAlphabet+1] = ch end
for ch in ("абвгдеёжзийклмнопрстуфхцчшщъыьэюя"):gmatch("..") do lowerAlphabet[#lowerAlphabet+1] = ch end
for i, ch in ipairs(upperAlphabet) do lowerChars[ch] = lowerAlphabet[i]; upperChars[lowerAlphabet[i]] = ch end
local function Lower(value)
    -- C locale case/space classes can corrupt UTF-8 bytes on Windows.
    value = value:gsub("[A-Z]", function(ch) return string.char(ch:byte()+32) end)
    return (value:gsub("[\194-\244][\128-\191]+", lowerChars))
end
local function RealmKey(value) return Lower(value or ""):gsub("[ \t\r\n]+", "") end

function module:Name(value, targetFallback)
    if value == nil and targetFallback then value = UnitName("target") end
    if type(value) ~= "string" then return end
    value = value:match("^[ \t\r\n]*(.-)[ \t\r\n]*$")
    if #value < 2 or #value > 128 or value:find("%z") or value:find("[|:\001-\031\127]") then return end
    local name, realm = value:match("^([^%-]+)%-(.+)$")
    name = name or value
    if name:find("[ \t\r\n%-]") then return end
    local key = Lower(name)
    local first = key:match("^[\194-\244][\128-\191]+") or key:sub(1,1)
    local initial = upperChars[first] or first:gsub("[a-z]", function(ch) return string.char(ch:byte()-32) end)
    local display = initial .. key:sub(#first+1)
    if realm and RealmKey(realm) ~= RealmKey(GetRealmName()) then
        realm = realm:gsub("[ \t\r\n]+", "")
        key = key .. "-" .. RealmKey(realm)
        display = display .. "-" .. realm
    end
    return key, display
end

function module:Configured()
    local cfg = SUI.db and SUI.db.profile.modules.infinite_ignore
    return cfg and cfg.enabled == true or false
end
function module:HasConflict() return type(_G.IgM_AddIgnore) == "function" end
function module:Store(create)
    local global = SUI.db and SUI.db.global
    if not global then return end
    local realm, faction = GetRealmName(), UnitFactionGroup("player")
    if not realm or realm == "" or not faction then return end
    local key = realm .. "-" .. faction
    local all = global.infiniteIgnore
    if not all and create then all = {}; global.infiniteIgnore = all end
    if not all then return end
    if not all[key] and create then all[key] = {} end
    return all[key]
end
function module:ServerList()
    local api = self.base or _G
    local result = {}
    for i = 1, api.GetNumIgnores() do
        local name = api.GetIgnoreName(i)
        if name ~= _G.UNKNOWN then
            local key, display = self:Name(name)
            if key then result[key] = {name = name, display = display} end
        end
    end
    return result
end
function module:Notify()
    if _G.FriendsFrame and type(_G.IgnoreList_Update) == "function" then _G.IgnoreList_Update() end
    if SUI.NotifySarychUIOptionsChange then SUI:NotifySarychUIOptionsChange() end
end
function module:Rebuild()
    local selected = self.order and self.order[self.selected or 0]
    self.order = {}
    for key, name in pairs(self:Store(false) or {}) do
        if type(name) == "string" then self.order[#self.order+1] = key end
    end
    table.sort(self.order)
    self.selected = 0
    for i, key in ipairs(self.order) do if key == selected then self.selected = i; break end end
end
function module:SyncServer()
    if not self.active or self.mutating then return end
    local list = self:Store(true)
    if not list then return end
    local server, changed = self:ServerList(), false
    for key, entry in pairs(server) do
        if not self.pending[key] and not list[key] then list[key] = entry.display; changed = true end
    end
    for key in pairs(self.pending) do if not server[key] then self.pending[key] = nil end end
    if changed then self:Rebuild(); self:Notify() end
end
function module:IsIgnored(name)
    if not self.active then return false end
    local key = self:Name(name)
    local list = self:Store(false)
    return key and list and list[key] ~= nil or false
end
function module:Message(key, name)
    local text = SUI:T("ui.infinite_ignore." .. key)
    if name then text = string.format(text, name) end
    if _G.DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(text) end
end
function module:Add(name)
    local key, display = self:Name(name, true)
    if not key then self:Message("invalid"); return false end
    if key == self:Name(UnitName("player")) then self:Message("self"); return false end
    local list = self:Store(true)
    if not list then return false end
    if list[key] then self:Message("already", display); return false end
    self.pending[key] = nil
    list[key] = display
    self:Rebuild(); self:Notify(); self:Message("added", display)
    return true
end
function module:Remove(name)
    local key, display = self:Name(name, true)
    local list = self:Store(false)
    if not key or not list or not list[key] then self:Message("missing"); return false end
    local server = self:ServerList()
    list[key] = nil
    if server[key] then
        self.pending[key] = true
        self.base.DelIgnore(server[key].name)
    end
    self:Rebuild(); self:Notify(); self:Message("removed", display)
    return true
end
function module:GetStatistics()
    if self:HasConflict() then return 0, 0, 0 end
    local server = self:ServerList()
    local serverCount, localCount = 0, 0
    for _ in pairs(server) do serverCount = serverCount + 1 end
    for key in pairs(self:Store(false) or {}) do if not server[key] then localCount = localCount + 1 end end
    return serverCount + localCount, serverCount, localCount
end
function module:ClearAll()
    if self:HasConflict() then return end
    local server, list = self:ServerList(), self:Store(false)
    self.pending = self.pending or {}
    self.mutating = true
    if list then for key in pairs(list) do list[key] = nil end end
    -- Snapshot and mark every name before the first potentially synchronous event.
    for key in pairs(server) do self.pending[key] = true end
    local api = self.base or _G
    for _, entry in pairs(server) do api.DelIgnore(entry.name) end
    self.mutating = false
    self:Rebuild(); self:SyncServer(); self:Notify()
end

function module:InstallAPI()
    self.base = self.base or {}
    self.wrappers = self.wrappers or {}
    local actions = {
        AddIgnore = function(name) return self:Add(name) end,
        DelIgnore = function(name) return self:Remove(name) end,
        AddOrDelIgnore = function(name)
            local _, display = self:Name(name, true)
            if not display then return self:Add(name) end
            if self:IsIgnored(display) then return self:Remove(display) end
            return self:Add(display)
        end,
        GetNumIgnores = function() return #self.order end,
        GetIgnoreName = function(i)
            local key = self.order[i]
            return key and (self:Store(false) or {})[key] or nil
        end,
        GetSelectedIgnore = function() return self.selected or 0 end,
        SetSelectedIgnore = function(i)
            self.selected = type(i) == "number" and i >= 1 and i <= #self.order and math.floor(i) or 0
        end,
    }
    for _, name in ipairs(apiNames) do
        local previous, action = _G[name], actions[name]
        if not self.base[name] then self.base[name] = previous end
        -- Capture each predecessor, so later addon wrappers cannot make a cycle.
        local wrapper = function(...)
            if self.active then return action(...) end
            return previous(...)
        end
        self.wrappers[name] = {fn = wrapper, previous = previous}
        _G[name] = wrapper
    end
end
function module:OnEvent(event, name)
    if event == "ADDON_LOADED" then
        if name == "IgnoreMore" and self:HasConflict() then self:Disable(); self:Message("conflict") end
    elseif event == "IGNORELIST_UPDATE" or event == "PLAYER_ENTERING_WORLD" then self:SyncServer()
    elseif event == "PARTY_INVITE_REQUEST" and self:IsIgnored(name) then
        DeclineGroup(); StaticPopup_Hide("PARTY_INVITE")
    elseif event == "DUEL_REQUESTED" and self:IsIgnored(name) then
        CancelDuel(); StaticPopup_Hide("DUEL_REQUESTED")
    elseif event == "TRADE_SHOW" and self:IsIgnored(UnitName("NPC")) then CloseTrade() end
end
function module:Enable()
    if not self:Configured() or self.active then return end
    if self:HasConflict() then self:Message("conflict"); return end
    if not self:Store(true) then return end
    self.pending = {}; self.order = {}; self.selected = 0
    self:InstallAPI()
    self.active = true
    self:Rebuild(); self:SyncServer()
    self.chatFilter = self.chatFilter or function(_, _, _, sender) return self:IsIgnored(sender) end
    for _, event in ipairs(events) do ChatFrame_AddMessageEventFilter(event, self.chatFilter) end
    if not self.frame then
        self.frame = CreateFrame("Frame")
        self.frame:SetScript("OnEvent", function(_, event, ...) self:OnEvent(event, ...) end)
    end
    for _, event in ipairs({"IGNORELIST_UPDATE", "PLAYER_ENTERING_WORLD", "PARTY_INVITE_REQUEST", "DUEL_REQUESTED", "TRADE_SHOW", "ADDON_LOADED"}) do self.frame:RegisterEvent(event) end
    self:Notify()
end
function module:Disable()
    if not self.active then return end
    self.active = false
    for _, event in ipairs(events) do ChatFrame_RemoveMessageEventFilter(event, self.chatFilter) end
    self.frame:UnregisterAllEvents()
    for name, binding in pairs(self.wrappers) do
        if _G[name] == binding.fn then _G[name] = binding.previous end
    end
    self.order = {}; self.selected = 0
    self:Notify()
end
function module:RefreshConfig()
    if self:Configured() then self:Enable() else self:Disable() end
end
function module:Initialize() self:RefreshConfig() end
