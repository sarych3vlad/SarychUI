-- Optional native anchor adapter. Stock FrameXML owns every vehicle event,
-- animation callback, unit field and secure unit attribute in this mode.
local SUI = SarychUI
local module = SUI:GetModule("frame")
if not module then return end

local function Backend()
    local api = type(_G.Sarych) == "table" and _G.Sarych.EditMode
    if type(api) ~= "table" or api.provider ~= "warcraft-lab" or api.apiVersion ~= 1
        or type(api.SetPlayerFrameFallback) ~= "function" then return end
    local value = api.PlayerFrame
    if type(value) == "table" and value.apiVersion == 1 and value.available == true then return api end
end

function module:IsNativePlayerVehicleAvailable()
    return Backend() ~= nil
end

function module:IsNativePlayerVehicleAllowed()
    local compat = SUI.Compatibility
    return self:IsNativePlayerVehicleAvailable() and compat and compat.IsAwesomeWotlkEnabled
        and compat:IsAwesomeWotlkEnabled() or false
end

-- ToPlayerArt assigns "pet" before the return slide. PetFrame_Update
-- defers its visibility decision until SequenceFinished calls it again.
-- Fade the entire subtree, including mana feedback attached while this
-- frame represented the player. Blizzard still owns Show/Hide and unit.
local savedPetAlpha
local function UpdateReturningPetArt(frame)
    if frame ~= PetFrame then return end
    local layers = SUI.UnitFrameLayers
    if (frame.unit == "player" or PlayerFrame.inSequence) and layers and layers.RefreshVehicleHealthColors then
        layers:RefreshVehicleHealthColors()
    end
    if PlayerFrame.inSequence and PlayerFrame.animating and PlayerFrame.animReverse
        and frame.unit == "pet" and not UnitIsVisible("pet") then
        local alpha = frame:GetAlpha()
        if alpha > 0 then
            savedPetAlpha = alpha
            frame:SetAlpha(0)
        end
    elseif savedPetAlpha then
        if frame:GetAlpha() == 0 then frame:SetAlpha(savedPetAlpha) end
        savedPetAlpha = nil
    end
end

function module:InitializePlayerVehicleMode()
    if self._nativeVehicleModeLatched ~= nil then return end
    self._nativeVehicleModeLatched = self:IsNativePlayerVehicleAllowed()
    if self._nativeVehicleModeLatched and PetFrame and type(PetFrame_Update) == "function" then
        hooksecurefunc("PetFrame_Update", UpdateReturningPetArt)
    end
end

function module:IsNativePlayerVehicleMode()
    return self._nativeVehicleModeLatched == true
end

local function Submit(enabled, x, y)
    local value = Backend()
    if not value then return false end
    x, y = tonumber(x) or 0, tonumber(y) or 0
    if x ~= x or y ~= y or math.abs(x) > 20000 or math.abs(y) > 20000 then return false end
    return value.SetPlayerFrameFallback(enabled, x, y)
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

-- EditMode accepts the request now, but consumes it before painting, once
-- UIParent and PlayerFrame have resolved rectangles. FrameXML can already
-- show the resting art during PLAYER_ENTERING_WORLD at the stock anchor.
local function BeginInitialPlacement(self, guide, state)
    if self._playerPlacementStarted then return end
    self._playerPlacementStarted = true
    if state.active or not state.pending or not state.desiredEnabled then return end

    self._playerPlacementPending = true
    local waited = 0
    guide:SetScript("OnUpdate", function(frame, elapsed)
        -- End on the acknowledgement. Bound only a stalled provider, independently
        -- of FPS, and never wait for combat to end.
        if state.pending and state.desiredEnabled and not state.active
            and state.status ~= "combat-pending" and waited < 2 then
            waited = waited + elapsed
            return
        end
        frame:SetScript("OnUpdate", nil)
        self._playerPlacementPending = nil
        self:ApplyPlayerRestState()
    end)
end

function module:ApplyNativePlayerVehiclePosition(x, y)
    if not self:IsNativePlayerVehicleMode() then return false end
    local enabled = self.db and self.db.enabled and self:IsFramePositionEnabled("playerFrame")
    self._nativeVehiclePositionSuspended = not enabled
    if not enabled then Submit(false, 0, 0); return true end
    local api = Backend()
    if not api then return false end
    local guide = self:GetPlayerPositionFrame()
    local width, height, scale = PlayerFrame:GetWidth(), PlayerFrame:GetHeight(), PlayerFrame:GetScale()
    if guide:GetWidth() ~= width or guide:GetHeight() ~= height then guide:SetSize(width, height) end
    if guide:GetScale() ~= scale then guide:SetScale(scale) end
    local panel = SUI.PositionDragPanel
    if panel and panel.IsOpen and panel:IsOpen() and panel:GetFrameId() == "playerFrame" and panel.GetDraft then
        local dx, dy = panel:GetDraft()
        if dx ~= nil and dy ~= nil then x, y = dx, dy end
    end
    local state = api.PlayerFrame
    if not self:MatchesFramePosition(guide, x, y) then
        guide:ClearAllPoints()
        -- The guide's SetPoint hook already submits this position.
        guide:SetPoint("CENTER", UIParent, "CENTER", x, y)
    elseif not state.desiredEnabled or state.status == "anchor-conflict" then
        Submit(true, x, y)
    end
    BeginInitialPlacement(self, guide, state)
    return true
end

function module:DisableNativePlayerVehiclePosition()
    if self:IsNativePlayerVehicleMode() then
        self._nativeVehiclePositionSuspended = true
        if self._playerPlacementPending then
            self._nativePlayerGuide:SetScript("OnUpdate", nil)
            self._playerPlacementPending = nil
        end
        Submit(false, 0, 0)
    end
end
