-- Texture-only cooldowns and circular edges (WoW 3.3.5).
-- PlateBuffs' padded 30x30 atlas avoids the native Cooldown model's depth flicker.
SarychUI.TextureCooldown = {}
local Cooldown = SarychUI.TextureCooldown
local floor, min, max = math.floor, math.min, math.max
local ATLAS = "Interface\\AddOns\\SarychUI\\media\\cooldown\\square-swirl-edge"
local CIRCLE_EDGE = "Interface\\AddOns\\SarychUI\\media\\cooldown\\circle-edge"
local cos, sin = math.cos, math.sin
local active = {}
local expirations = {}
local driver = CreateFrame("Frame")
driver:Hide()

local function Idle()
    if not next(active) and not next(expirations) then driver:Hide() end
end

-- Externally driven circular edge. A square rotation region and an orthonormal
-- UV transform preserve the ray's length at every angle, including on a
-- rectangular host. The padded artwork prevents clamped opaque edge pixels
-- from extending the ray outside its radius. No native SetRotation rescaling.
function Cooldown.SetCircularEdge(texture, host, radians)
    local diameter = min(host:GetWidth(), host:GetHeight())
    if diameter <= 0 then return end
    if texture._suiEdgeHost ~= host or texture._suiEdgeDiameter ~= diameter then
        texture:ClearAllPoints()
        texture:SetPoint("CENTER", host, "CENTER", 0, 0)
        -- The packed ray runs from v=.25 to .5. A 1.8D region gives it a
        -- fixed .45D radius, inside the portrait's decorative rim.
        texture:SetSize(diameter * 1.8, diameter * 1.8)
        texture:SetTexture(CIRCLE_EDGE)
        texture._suiEdgeHost, texture._suiEdgeDiameter = host, diameter
    end
    local c, s = cos(radians) * .5, sin(radians) * .5
    texture:SetTexCoord(.5-c+s, .5-s-c, .5-c-s, .5-s+c,
                        .5+c+s, .5+s-c, .5+c-s, .5+s+c)
end

local function EnsureLayer(region, layer)
    if region:GetDrawLayer() ~= layer then region:SetDrawLayer(layer) end
end

local function Suspend(frame)
    local state = frame.__suiTextureCooldown
    if state then
        state.darken:Hide()
        state.shade:Hide()
    end
    active[frame] = nil
    Idle()
end

function Cooldown.Clear(frame)
    if not frame then return end
    expirations[frame] = nil
    frame.__suiExpiryTime, frame.__suiOnExpire = nil, nil
    Suspend(frame)
    local state = frame.__suiTextureCooldown
    if state then
        state.expirationTime = nil
        state.duration = nil
    end
end

-- Owners that disappear at expiry must finish in the animation frame, even
-- when the radial overlay is disabled and numeric text updates more slowly.
function Cooldown.WatchExpiration(frame, expirationTime, callback)
    if not expirationTime or expirationTime <= 0 or not callback then
        expirations[frame] = nil
        frame.__suiExpiryTime, frame.__suiOnExpire = nil, nil
        Idle()
        return
    end
    frame.__suiExpiryTime, frame.__suiOnExpire = expirationTime, callback
    frame.__suiExpiryVersion = (frame.__suiExpiryVersion or 0) + 1
    expirations[frame] = true
    driver:Show()
end

local function FinishExpiration(frame, now)
    local callback = frame.__suiOnExpire
    expirations[frame] = nil
    frame.__suiExpiryTime, frame.__suiOnExpire = nil, nil
    callback(frame, now)
end

local function PaintProgress(state, progress)
    progress = min(1, max(0, progress))
    -- Use distinct native layers, not texture sublevels within ARTWORK. The
    -- order must also hold on the base 3.3.5 client without AwesomeWotlk.
    -- Reconcile reused/reskinned icons even when their texture object is unchanged.
    EnsureLayer(state.icon, "BACKGROUND")
    EnsureLayer(state.darken, "BORDER")
    EnsureLayer(state.shade, "ARTWORK")
    local index = floor(progress * 899)
    if index ~= state.index then
        local left = ((index % 30) * 34 + 1) / 1024
        local top = (floor(index / 30) * 34 + 1) / 1024
        state.shade:SetTexCoord(left, left + 32 / 1024, top, top + 32 / 1024)
        state.darken:SetTexCoord(left, left + 32 / 1024, top, top + 32 / 1024)
        state.index = index
    end
    if state.noDarken then
        if state.darken:IsShown() then state.darken:Hide() end
    elseif not state.darken:IsShown() then
        state.darken:Show()
    end
    if not state.shade:IsShown() then state.shade:Show() end
end

local function Paint(frame, now)
    local state = frame.__suiTextureCooldown
    if not state.icon:IsShown() or now >= state.expirationTime then
        Cooldown.Clear(frame)
        return
    end
    if not frame:IsVisible() then
        Suspend(frame)
        return
    end
    PaintProgress(state, 1 - (state.expirationTime - now) / state.duration)
end

local function Ensure(frame, icon)
    local state = frame.__suiTextureCooldown
    if not state then
        state = {
            darken = frame:CreateTexture(nil, "BORDER"),
            shade = frame:CreateTexture(nil, "ARTWORK"),
        }
        frame.__suiTextureCooldown = state
        -- The atlas shade is 50% opaque. A black underlay raises it to 60%
        -- while the original opaque sweep edge keeps its color.
        state.darken:SetTexture(ATLAS)
        state.darken:SetVertexColor(0, 0, 0, 0.4)
        state.darken:Hide()
        state.shade:SetTexture(ATLAS)
        state.shade:SetVertexColor(1, 1, 1, 1)
        frame:HookScript("OnHide", Suspend)
        frame:HookScript("OnShow", function(self)
            local saved = self.__suiTextureCooldown
            if saved.expirationTime then
                local now = GetTime()
                if self.__suiExpiryTime and now >= self.__suiExpiryTime then
                    FinishExpiration(self, now)
                else
                    Cooldown.Set(self, saved.icon, saved.expirationTime, saved.duration, true)
                end
            end
        end)
    end
    -- Some icons only need the radial shade, without the extra black underlay.
    state.noDarken = frame.__suiTextureCooldownNoDarken == true
    -- Per-owner contrast; other consumers keep the established .4 underlay.
    local darkenAlpha = tonumber(frame.__suiTextureCooldownDarkenAlpha) or .4
    if darkenAlpha ~= darkenAlpha then darkenAlpha = .4 end
    darkenAlpha = min(1, max(0, darkenAlpha))
    if state.darkenAlpha ~= darkenAlpha then
        state.darken:SetVertexColor(0, 0, 0, darkenAlpha)
        state.darkenAlpha = darkenAlpha
    end
    if state.icon ~= icon then
        -- All three regions share the icon's host, scale and depth. Timer/stack
        -- text and glow borders remain on OVERLAY above the cooldown.
        state.darken:ClearAllPoints()
        state.darken:Hide()
        state.shade:ClearAllPoints()
        state.index = nil
        state.darken:SetAllPoints(icon)
        state.shade:SetAllPoints(icon)
        state.icon = icon
    end
    return state
end

-- Externally driven progress shares the atlas without registering a second clock.
function Cooldown.SetProgress(frame, icon, progress)
    expirations[frame] = nil
    frame.__suiExpiryTime, frame.__suiOnExpire = nil, nil
    local state = Ensure(frame, icon)
    state.expirationTime, state.duration = nil, nil
    active[frame] = nil
    Idle()
    PaintProgress(state, progress)
end

function Cooldown.Set(frame, icon, expirationTime, duration, enabled)
    if not icon or not enabled
        or not duration or duration <= 0 or not expirationTime or expirationTime <= GetTime() then
        Cooldown.Clear(frame)
        return
    end
    local state = Ensure(frame, icon)
    state.expirationTime, state.duration = expirationTime, duration
    active[frame] = true
    driver:Show()
    Paint(frame, GetTime())
end

-- One animation driver, independent of the slower numeric countdown updates.
local freeTickLists = {}
local function BorrowTickList()
    return table.remove(freeTickLists) or {}
end
local function ReleaseTickList(list)
    for i = #list, 1, -1 do list[i] = nil end
    freeTickLists[#freeTickLists + 1] = list
end
driver:SetScript("OnUpdate", function()
    local now = GetTime()
    -- Callbacks may clear/repopulate the whole registry (e.g. reflow a PRD
    -- row). Never resume Lua 5.1 next() on that mutated hash table.
    local due = BorrowTickList()
    for frame in pairs(expirations) do
        if now >= frame.__suiExpiryTime then
            due[#due+1] = frame
            due[#due+1] = frame.__suiExpiryVersion
        end
    end
    for i = 1, #due, 2 do
        local frame = due[i]
        -- A previous callback may have cancelled or renewed this same cell.
        if expirations[frame] and frame.__suiExpiryVersion == due[i+1]
            and now >= frame.__suiExpiryTime then
            FinishExpiration(frame, now)
        end
    end
    ReleaseTickList(due)
    local paints = BorrowTickList()
    for frame in pairs(active) do paints[#paints+1] = frame end
    for i = 1, #paints do
        local frame = paints[i]
        if active[frame] then Paint(frame, now) end
    end
    ReleaseTickList(paints)
    Idle()
end)
