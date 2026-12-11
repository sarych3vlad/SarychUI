-- The 3.3.5 BG filter accepts an empty capture, then writes ADDED_PLAYERS[nil]
-- (or SUBTRACTED_PLAYERS[nil]) after stripping the realm. Keep malformed
-- messages visible instead of passing them to that unsafe native branch.
local original = WorldStateAlwaysUpFrame_FilterChatMsgSystem
if type(original) ~= "function" then return end

local function FirstPlayerCapture(patterns, message)
    for _, pattern in next, patterns do
        local name = string.match(message, pattern)
        if name then return name end
    end
end

local function GuardedFilter(self, event, message, ...)
    if type(message) ~= "string" then return false end
    if not GetBattlefieldWinner()
        and WORLDSTATEALWAYSUPFRAME_TIMESINCESTART < WORLDSTATEALWAYSUPFRAME_TIMETORUN then
        local name = FirstPlayerCapture(FILTERED_BG_CHAT_ADD, message)
        if not name then name = FirstPlayerCapture(FILTERED_BG_CHAT_SUBTRACT, message) end
        if name and not string.match(name, "([^%-]+)%-?.*") then return false end
    end
    return original(self, event, message, ...)
end

WorldStateAlwaysUpFrame_FilterChatMsgSystem = GuardedFilter
-- A reload inside a BG may have registered the original callback already.
-- Replace just that reference in place, preserving other filters and their order.
local filters = ChatFrame_GetMessageEventFilters("CHAT_MSG_SYSTEM")
if filters then
    for index, filter in pairs(filters) do
        if filter == original then filters[index] = GuardedFilter end
    end
end
