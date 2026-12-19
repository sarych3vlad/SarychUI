-- Shared parser for localized loot receipts, choices and roll results.
-- Keep it private to the addon. WoW strings need not expose extra string.* methods.
local Messages = {}
SarychUI.LootMessages = Messages

local cache = {}
local function Escape(text)
    return (text:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

local function Compile(template)
    local pattern, order, firstType = "^", {}
    local cursor, count = 1, 0
    while true do
        local start, stop, index, kind = template:find("%%(%d*%$?)([sd])", cursor)
        if not start then break end
        count = count + 1
        firstType = firstType or kind
        order[tonumber(index:match("%d+")) or count] = count
        pattern = pattern .. Escape(template:sub(cursor, start - 1))
            .. (kind == "d" and "(%d+)" or "(.+)")
        cursor = stop + 1
    end
    return pattern .. Escape(template:sub(cursor)) .. "$", order, firstType
end

local function GetFormat(template)
    if type(template) ~= "string" or template == "" then return end
    if cache[template] then return cache[template] end
    local pattern, order, firstType = Compile(template)
    local fmt = {pattern = pattern, order = order, countFirst = firstType == "d"}
    -- ruRU can deliver the player name with the declension markup already resolved.
    local plain = template:gsub("|3%-%d+%((.-)%)", "%1")
    if plain ~= template then fmt.plain = Compile(plain) end
    cache[template] = fmt
    return fmt
end

-- Roll templates have at most three arguments. Return them in Blizzard argument order.
function Messages.Match(message, template)
    local fmt = GetFormat(template)
    if not fmt or type(message) ~= "string" then return end
    local a, b, c = message:match(fmt.pattern)
    if not a and fmt.plain then a, b, c = message:match(fmt.plain) end
    if not a then return end
    local order = fmt.order
    if order[1] == 1 and (not b or order[2] == 2) then return a, b, c end
    local values = {a, b, c}
    return values[order[1]], values[order[2]], values[order[3]]
end

-- Receipts always return the item first, even if the quantity precedes it.
function Messages.ItemMessagePattern(template)
    local fmt = GetFormat(template)
    if not fmt then return end
    return function(message)
        local first, second = message:match(fmt.pattern)
        if fmt.countFirst then return second, first end
        return first, second
    end
end
