-- Background inventory and talent consumers share the existing native inspect
-- state. LibTalentQuery remains the only queue; manual inspection is untouched.
local Inspection = {}
SarychUI.Inspection = Inspection

local lastObservedAt
local dispatching = false
local PENDING_TIMEOUT = 5

local function Visible(frame)
    return frame and frame.IsShown and frame:IsShown()
end

local function InspectLibrary()
    return LibStub and LibStub("LibTalentQuery-1.0", true)
end

local function Pending(lib, now)
    if not lib then return false end
    if lib.HasPendingInspect then return lib:HasPendingInspect(now) end
    -- A higher external library can supersede the bundled revision. Reuse its
    -- compatible legacy fields without replacing that library or its methods.
    if not lib.lastInspectTime or now - lib.lastInspectTime > PENDING_TIMEOUT then
        lib.lastInspectPending = 0
    end
    return (lib.lastInspectPending or 0) > 0
end

local function Eligible(unit, minInterval, expectedGUID)
    if dispatching or type(unit) ~= "string" or not UnitExists(unit)
        or not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then return end
    local guid = UnitGUID(unit)
    if not guid or (expectedGUID and guid ~= expectedGUID)
        or Visible(InspectFrame) or Visible(Examiner) then return end

    local now = GetTime()
    local interval = math.max(0, tonumber(minInterval) or 1)
    if lastObservedAt and now - lastObservedAt < interval then return end
    local lib = InspectLibrary()
    if Pending(lib, now) then return end
    return guid
end

function Inspection:CanRequest(unit, minInterval, expectedGUID)
    -- Pending ownership may expire through the library's ordinary timeout reset.
    return Eligible(unit, minInterval, expectedGUID) ~= nil
end

function Inspection:Request(unit, minInterval, expectedGUID)
    local guid = Eligible(unit, minInterval, expectedGUID)
    if not guid or UnitGUID(unit) ~= guid then return false end
    -- Native callbacks/hooks may reenter a background consumer before the
    -- observation hook runs. A scalar call guard is not another pending queue.
    dispatching = true
    local ok, err = pcall(NotifyInspect, unit)
    dispatching = false
    if not ok then error(err, 0) end
    return true
end

-- One timestamp covers SUI, other addons and manual native requests. Unlike
-- pending talent-result ownership, this spacing survives LibTalentQuery:Reset.
hooksecurefunc("NotifyInspect", function() lastObservedAt = GetTime() end)
