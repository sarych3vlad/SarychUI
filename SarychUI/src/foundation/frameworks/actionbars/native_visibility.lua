-- Blizzard's current and persisted bar flags. The server mirror can lag behind
-- the FrameXML globals that already control the visible bars.
SarychUI.NativeActionBarVisibility = {}
local Visibility = SarychUI.NativeActionBarVisibility
local saved, liveBaseline
local persisting = false

local function IsEnabled(value)
    return value == true or value == 1 or value == "1"
end

function Visibility:GetCurrent()
    return IsEnabled(SHOW_MULTI_ACTIONBAR_1), IsEnabled(SHOW_MULTI_ACTIONBAR_2),
        IsEnabled(SHOW_MULTI_ACTIONBAR_3), IsEnabled(SHOW_MULTI_ACTIONBAR_4)
end

local function Flags(a, b, c, d)
    return {IsEnabled(a), IsEnabled(b), IsEnabled(c), IsEnabled(d)}
end

local function Same(a, b)
    return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] and a[4] == b[4]
end

local function Persist(flags)
    persisting = true
    local ok, err = pcall(SetActionBarToggles, flags[1], flags[2], flags[3], flags[4],
        GetCVar("alwaysShowActionBars") == "1")
    persisting = false
    if not ok then error(err, 0) end
end

local function Remember(a, b, c, d)
    if persisting then return end
    local incoming, live = Flags(a, b, c, d), {Visibility:GetCurrent()}
    if saved and liveBaseline and not Same(saved, liveBaseline) and Same(incoming, live) then
        -- Native Cancel and lock/grid clicks resave every live bar flag. Keep
        -- pending imports; only a flag actually changed in FrameXML supersedes
        -- that flag's saved choice. Cancel can restore those flags one by one.
        for i = 1, 4 do
            if live[i] ~= liveBaseline[i] then saved[i] = live[i] end
        end
        liveBaseline = live
        if not Same(saved, incoming) then Persist(saved) end
    else
        saved, liveBaseline = incoming, live
    end
end

-- These globals belong to secure FrameXML. Even assigning the same value from
-- a post-hook taints the vehicle slide that reads SHOW_MULTI_ACTIONBAR_3/4.
-- Bulk operations persist through the C API and take effect on the next reload;
-- interactive changes use the original Blizzard checkbuttons' hardware clicks.
function Visibility:Save(a, b, c, d)
    if (InCombatLockdown and InCombatLockdown()) or type(SetActionBarToggles) ~= "function" then
        return false
    end
    local flags = Flags(a, b, c, d)
    Persist(flags)
    saved, liveBaseline = flags, {self:GetCurrent()}
    return true
end

function Visibility:NeedsReload()
    if not saved then return false end
    local a, b, c, d = self:GetCurrent()
    return saved[1] ~= a or saved[2] ~= b or saved[3] ~= c or saved[4] ~= d
end

function Visibility:Get()
    -- The server mirror can lag behind a successful save. Keep this private;
    -- never copy it into FrameXML globals or native checkbox .value fields.
    if saved then return unpack(saved, 1, 4) end
    local a, b, c, d
    if type(GetActionBarToggles) == "function" then
        -- nil is a disabled bar, not a request to use stale FrameXML globals.
        a, b, c, d = GetActionBarToggles()
    else
        return self:GetCurrent()
    end
    return IsEnabled(a), IsEnabled(b), IsEnabled(c), IsEnabled(d)
end

if hooksecurefunc and SetActionBarToggles then
    hooksecurefunc("SetActionBarToggles", Remember)
end
