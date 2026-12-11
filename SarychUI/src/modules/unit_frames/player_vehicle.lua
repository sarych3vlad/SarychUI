-- Optional native anchor adapter. Stock FrameXML owns every vehicle event,
-- animation callback, unit field and secure unit attribute in this mode.
local SUI = SarychUI
local module = SUI:GetModule("frame")
if not module then return end

local function Backend()
    local value = _G.SarychPlayerVehiclePosition
    if type(value) == "table" and value.apiVersion == 1 and value.available == true then return value end
end

function module:IsNativePlayerVehicleAvailable()
    return Backend() ~= nil
end

function module:IsNativePlayerVehicleAllowed()
    local compat = SUI.Compatibility
    return self:IsNativePlayerVehicleAvailable() and compat and compat.IsAwesomeWotlkEnabled
        and compat:IsAwesomeWotlkEnabled() or false
end

function module:InitializePlayerVehicleMode()
    if self._nativeVehicleModeLatched ~= nil then return end
    self._nativeVehicleModeLatched = self.db and self.db.playerVehicleBlizzard == true
        and self:IsNativePlayerVehicleAllowed() or false
end

function module:IsNativePlayerVehicleMode()
    return self._nativeVehicleModeLatched == true
end

local function Submit(enabled, x, y)
    local value = Backend()
    if not value then return false end
    x, y = tonumber(x) or 0, tonumber(y) or 0
    if x ~= x or y ~= y or math.abs(x) > 20000 or math.abs(y) > 20000 then return false end
    if value.desiredEnabled == enabled and value.offsetX == x and value.offsetY == y then return true end
    value.offsetX, value.offsetY = x, y
    value.desiredEnabled = enabled == true
    value.revision = (tonumber(value.revision) or 0) + 1
    value.pending = true
    return true
end

function module:GetPlayerPositionFrame()
    if not self:IsNativePlayerVehicleMode() then return PlayerFrame end
    if not self._nativePlayerGuide then
        local guide = CreateFrame("Frame", nil, UIParent)
        guide:SetSize(PlayerFrame:GetWidth(), PlayerFrame:GetHeight())
        guide:EnableMouse(false)
        self._nativePlayerGuide = guide
        -- Only this unprotected, empty editor guide is hooked. The native
        -- button's SetPoint method and OnUpdate script remain unmodified.
        hooksecurefunc(guide, "SetPoint", function(_, point, relative, relativePoint, x, y)
            if point == "CENTER" and relative == UIParent and relativePoint == "CENTER" then
                self:RequestNativePlayerVehiclePosition(x, y)
            else
                self:SubmitPlayerVehicleGuide()
            end
        end)
    end
    return self._nativePlayerGuide
end

function module:RequestNativePlayerVehiclePosition(x, y)
    if not self:IsNativePlayerVehicleMode() then return end
    Submit(not self._nativeVehiclePositionSuspended and self.db and self.db.enabled
        and self:IsFramePositionEnabled("playerFrame"), x, y)
end

function module:SubmitPlayerVehicleGuide()
    if not self:IsNativePlayerVehicleMode() then return end
    local guide = self._nativePlayerGuide
    if not guide then return end
    local x, y = guide:GetCenter()
    local px, py = UIParent:GetCenter()
    local scale, parentScale = guide:GetEffectiveScale(), UIParent:GetEffectiveScale()
    if x and y and px and py and scale and scale > 0 and parentScale then
        self:RequestNativePlayerVehiclePosition(x - px * parentScale / scale, y - py * parentScale / scale)
    end
end

function module:ApplyNativePlayerVehiclePosition(x, y)
    if not self:IsNativePlayerVehicleMode() then return false end
    local enabled = self.db and self.db.enabled and self:IsFramePositionEnabled("playerFrame")
    self._nativeVehiclePositionSuspended = not enabled
    if not enabled then Submit(false, 0, 0); return true end
    local guide = self:GetPlayerPositionFrame()
    guide:SetSize(PlayerFrame:GetWidth(), PlayerFrame:GetHeight())
    guide:SetScale(PlayerFrame:GetScale())
    local panel = SUI.PositionDragPanel
    if panel and panel.IsOpen and panel:IsOpen() and panel:GetFrameId() == "playerFrame" and panel.GetDraft then
        local dx, dy = panel:GetDraft()
        if dx ~= nil and dy ~= nil then x, y = dx, dy end
    end
    guide:ClearAllPoints()
    guide:SetPoint("CENTER", UIParent, "CENTER", x, y)
    Submit(true, x, y)
    return true
end

function module:DisableNativePlayerVehiclePosition()
    if self:IsNativePlayerVehicleMode() then
        self._nativeVehiclePositionSuspended = true
        Submit(false, 0, 0)
    end
end
