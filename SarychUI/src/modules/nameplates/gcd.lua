local SUI = SarychUI
local module = SUI.modules.health_indicators
local GCD = SUI.NameplateGCD
local lib = LibStub("LibNameplates-1.0", true)
local driver = CreateFrame("Frame")
driver:Hide()
GCD.driver, GCD.frames = driver, {}
local freeFrames = {}
local boundUnits = setmetatable({}, {__mode="k"})
local candidates, counts, rootMatches = {}, {}, {}
local Visibility = SUI.NameplateVisibility
local statesByName = {}
local readableUnits = {"target", "focus", "mouseover", "targettarget", "focustarget"}

function module:GetGCDDefaults(mode)
    local defaults = SUI.defaults.profile.modules.health_indicators.gcd.profiles[mode == "legion" and "classic" or mode]
    local copy = {}
    for key, value in pairs(defaults) do copy[key] = value end
    if mode == "legion" then copy.iconSize=12;copy.anchorToName=true;copy.nameSide="RIGHT";copy.enabled=true;copy.offsetX=0;copy.offsetY=0 end
    return copy
end

function module:GetGCDConfig()
    local db = SUI:GetModuleProfile("health_indicators")
    db.gcd = db.gcd or {enabled=false, profiles={}}
    db.gcd.profiles = db.gcd.profiles or {}
    for _, mode in ipairs({"classic", "elvui", "legion"}) do
        local profile = db.gcd.profiles[mode] or {}
        db.gcd.profiles[mode] = profile
        for key, value in pairs(self:GetGCDDefaults(mode)) do
            if profile[key] == nil then profile[key] = value end
        end
    end
    local legion=db.gcd.profiles.legion
    if not legion.nameAnchorDefaultsVersion then
        if tonumber(legion.iconSize)==22 then legion.iconSize=12 end
        legion.nameAnchorDefaultsVersion=1
    end
    if legion.nameAnchorDefaultsVersion < 2 then
        -- Apply the requested starting placement once, including existing
        -- Legion profiles. Later user changes remain editable and persistent.
        legion.anchorToName=true
        legion.offsetX,legion.offsetY=0,0
        legion.nameAnchorDefaultsVersion=2
    end
    local mode=SUI:GetNameplateMode()
    -- Legion starts enabled and keeps its toggle independent of other styles.
    return mode=="legion" and legion or db.gcd, db.gcd.profiles[mode]
end

local function SetDistanceAnchor(frame, root)
    local previous = frame.distanceRoot
    if previous == root then return end
    frame.distanceRoot = root
    if previous and previous._suiPetGCDAnchor == frame then
        previous._suiPetGCDAnchor = nil
        if _G.Autolos and _G.Autolos.RefreshNameplate then _G.Autolos.RefreshNameplate(previous, {layoutOnly=true}) end
    end
    if root then
        root._suiPetGCDAnchor = frame
        if _G.Autolos and _G.Autolos.RefreshNameplate then _G.Autolos.RefreshNameplate(root, {layoutOnly=true}) end
    end
end

function GCD:HideUnit(guid)
    local frame = self.frames[guid]
    if not frame then return end
    SetDistanceAnchor(frame, nil)
    frame:Hide()
    SUI.TextureCooldown.Clear(frame.cooldown)
    if SarychUI_NotifyCooldown then SarychUI_NotifyCooldown(frame.cooldown, 0, 0, 0, "nameplateGCD") end
    frame:SetParent(UIParent)
    frame.serial, frame.root = nil, nil
    self.frames[guid] = nil
    freeFrames[#freeFrames+1] = frame
end

local function MatchRoot(root, guid)
    counts[guid] = (counts[guid] or 0) + 1
    rootMatches[root] = (rootMatches[root] or 0) + 1
    candidates[guid] = root
end

function GCD:FindVisible(guid, name, unit)
    return Visibility:FindVisible(guid, name, unit)
end

function GCD:FindUnit(guid, name)
    local root, unit = self:FindVisible(guid, name)
    if not root then return end
    if unit then return unit end
    -- Only readable aliases of an already visible actor can refine haste.
    -- Party/raid membership alone never creates a nameplate workload.
    for _, token in ipairs(readableUnits) do
        if UnitGUID(token) == guid then return token end
    end
end

function GCD:FindPlates()
    wipe(candidates); wipe(counts); wipe(rootMatches); wipe(statesByName)
    for _, state in pairs(self.states) do
        local short = state.sourceName and state.sourceName:match("^[^-]+")
        state.matchNext = nil
        if short then state.matchNext = statesByName[short]; statesByName[short] = state end
    end
    for root, record in Visibility:IterateVisible() do
        local guid, name, unit = record.guid, record.name, record.unit
        if guid then
            local state = self.states[guid]
            if state and (unit or not name or name == "" or Visibility:NameMatches(name, state.sourceName)) then MatchRoot(root, guid) end
        else
            local state = name and statesByName[name:match("^[^-]+")]
            while state do
                if Visibility:NameMatches(name, state.sourceName) then MatchRoot(root, state.guid) end
                state = state.matchNext
            end
        end
    end
end

function GCD:CreateIcon(unit, parent, factory)
    local pooled = unit and table.remove(freeFrames)
    if pooled then self.frames[unit] = pooled; return pooled end
    local Create = factory or CreateFrame
    local frame = Create("Frame", nil, parent or UIParent)
    frame._suiPlateAura = true
    frame:EnableMouse(false)
    frame.cooldown = Create("Frame", nil, frame)
    frame.cooldown:SetAllPoints()
    frame.cooldown:EnableMouse(false)
    frame.cooldown.__suiTextureCooldownNoDarken = true
    -- Keep the art and radial swipe together above the original castbar icon.
    frame.icon = frame.cooldown:CreateTexture(nil, "BACKGROUND")
    frame.icon:SetAllPoints()
    frame.cooldown.noCooldownCount = true
    frame.cooldown.__sary_nameplateGCD = true
    -- Live frames are pooled exclusively for GCD. Previews use the options pool.
    local style = SarychUI_InterfaceStyle
    if style and style.SetPlateAuraActive then
        style:SetPlateAuraActive(frame.cooldown, true, frame.icon)
    end
    if unit then self.frames[unit] = frame end
    return frame
end

-- Use only a displayed distance. Empty/out-of-range text must not reserve a
-- gap; preview passes its known visibility before the sample is painted.
function GCD:LegionNameAnchor(profile,name,distance,previewDistance)
    if SUI:GetNameplateMode()~="legion" or not profile.anchorToName or not name then return end
    if name.IsShown and not name:IsShown() then return end
    local nameEdge=module.GetLegionNameAnchor and module:GetLegionNameAnchor(name) or name
    if profile.nameSide=="RIGHT" then return nameEdge end
    local visible=previewDistance
    if visible==nil then
        visible=module.IsAutolosEnabled and module:IsAutolosEnabled()
            and distance and distance:IsShown() and distance:GetText() and distance:GetText():find("%S")
    end
    return visible and distance or nameEdge
end

-- One placement path for live icons and the options preview.
function GCD:LayoutIcon(frame, host, anchor, profile, castIcon, np, petIcon, distanceProfile, nameAnchor, nameAttachment)
    if frame:GetParent() ~= host then frame:SetParent(host) end
    local atCastIcon = castIcon and anchor:IsShown() and not host.NameOnlyChanged or false
    if castIcon then
        -- Insert at the distance label's base position, without anchoring to
        -- the label itself (the label follows this icon while GCD is visible).
        local x, y
        if atCastIcon then
            anchor = castIcon
        else
            anchor, x, y = SUI.NameplateDistanceLayout.ElvUIAnchor(anchor, nameAnchor, distanceProfile)
        end
        if not anchor then frame:Hide(); return end
        if frame.anchor ~= anchor or not frame.castIcon or frame.atCastIcon ~= atCastIcon or frame.x ~= x or frame.y ~= y then
            frame:ClearAllPoints()
            if atCastIcon then frame:SetAllPoints(castIcon)
            else frame:SetPoint("RIGHT", anchor, "LEFT", x, y) end
        end
        if frame:GetWidth() ~= castIcon:GetWidth() or frame:GetHeight() ~= castIcon:GetHeight() then
            frame:SetSize(castIcon:GetWidth(), castIcon:GetHeight())
        end
        frame.icon:SetTexCoord(castIcon.texture:GetTexCoord())
        frame.icon:SetDesaturated(host.CastBar:IsShown() and host.CastBar.notInterruptible
            and np.db.colors.castbarDesaturate or false)
        frame.anchor, frame.crop, frame.x, frame.y = anchor, nil, x, y
    else
        local size = math.max(12, math.min(64, tonumber(profile.iconSize) or 22))
        local right = not petIcon and ((nameAttachment and profile.nameSide == "RIGHT") or (not nameAttachment and profile.side == "RIGHT"))
        local gap = nameAttachment and 2 or 4
        local x = (right and gap or -gap) + (not petIcon and tonumber(profile.offsetX) or 0)
        local y = not petIcon and tonumber(profile.offsetY) or 0
        if frame.anchor ~= anchor or frame.castIcon or frame.right ~= right or frame.x ~= x or frame.y ~= y then
            frame:ClearAllPoints()
            frame:SetPoint(right and "LEFT" or "RIGHT", anchor, right and "RIGHT" or "LEFT", x, y)
            frame.anchor, frame.right, frame.x, frame.y = anchor, right, x, y
        end
        if frame:GetWidth() ~= size or frame:GetHeight() ~= size then frame:SetSize(size, size) end
        frame.icon:SetDesaturated(false)
        local crop = math.max(0, math.min(.45, (tonumber(profile.iconZoom) or 0) / 100))
        if frame.crop ~= crop then frame.icon:SetTexCoord(crop, 1-crop, crop, 1-crop); frame.crop = crop end
    end
    frame.nameAttachment = nameAttachment
    frame.castIcon = castIcon
    frame.atCastIcon = atCastIcon
    local level = math.max(host:GetFrameLevel() + 10, castIcon and castIcon:GetFrameLevel() + 1 or 0)
    if frame:GetFrameLevel() ~= level then frame:SetFrameLevel(level); frame.cooldown:SetFrameLevel(level+1) end
    return true
end

-- Preview frames never enter the live GUID pool or register cast events.
function GCD:PreviewIcon(root, health, petIcon, unitType, factory, distanceProfile, nameAnchor, distanceLabel, showDistance)
    local config, profile = module:GetGCDConfig()
    local frame = root._suiGCDPreview
    if SUI:GetModuleProfile("health_indicators").enabled == false or not config.enabled
        or (petIcon and profile.showPets == false) then
        if frame then frame:Hide(); SUI.TextureCooldown.Clear(frame.cooldown) end
        return
    end
    if not frame then
        frame = self:CreateIcon(nil, root, factory)
        root._suiGCDPreview = frame
    end
    local host, anchor, castIcon, np = petIcon or root, petIcon or health
    if not petIcon and SUI:GetNameplateMode() == "elvui" then
        local pack = _G.SarychUI_ElvUI_NamePlates
        local engine = pack and pack[1]
        np = engine and engine:GetModule("NamePlates", true)
        local db = np and np.db.units and np.db.units[unitType]
        db = db and db.castbar
        if not db then frame:Hide(); return end
        local cast = root._suiGCDPreviewCast
        if not cast then
            local Create = factory or CreateFrame
            cast = Create("Frame", nil, root)
            cast.Icon = Create("Frame", nil, cast)
            cast.Icon.texture = cast.Icon:CreateTexture(nil, "BACKGROUND")
            root._suiGCDPreviewCast = cast
        end
        cast:SetSize(db.width or 150, db.height or 10)
        cast:ClearAllPoints()
        cast:SetPoint("TOP", health, "BOTTOM", db.xOffset or 0, db.yOffset or 0)
        castIcon = cast.Icon
        castIcon:SetSize(db.iconSize or 22, db.iconSize or 22)
        castIcon:ClearAllPoints()
        castIcon:SetPoint(db.iconPosition == "RIGHT" and "BOTTOMLEFT" or "BOTTOMRIGHT", cast,
            db.iconPosition == "RIGHT" and "BOTTOMRIGHT" or "BOTTOMLEFT", db.iconOffsetX or 0, db.iconOffsetY or 0)
        castIcon.texture:SetTexCoord(unpack(engine.TexCoords or {0, 1, 0, 1}))
        -- The live layout reads interruption state from its host's CastBar.
        root.CastBar = cast
        anchor = health
    end
    local nameAttachment=not petIcon and self:LegionNameAnchor(profile,nameAnchor,distanceLabel,showDistance==true)
    if nameAttachment then anchor=nameAttachment end
    if not self:LayoutIcon(frame, host, anchor, profile, castIcon, np, petIcon, distanceProfile, nameAnchor, nameAttachment) then return end
    frame.icon:SetTexture("Interface\\Icons\\Spell_Shadow_ShadowBolt")
    SUI.TextureCooldown.SetProgress(frame.cooldown, frame.icon, .55)
    frame:Show()
    return frame
end

function GCD:IsPetPlate(guid, root)
    local identity, pets = SUI.NameplateIdentity, SUI.NameplatePets
    if identity and identity:IsPetGUID(guid) then return true end
    -- Includes guardians/summons, even when they use ordinary health bars.
    if pets and pets:Resolve(root) then return true end
    return false
end

function GCD:Draw(unit, root, profile)
    local state = self.states[unit]
    if not state or not root or counts[unit] ~= 1 or rootMatches[root] ~= 1 then self:HideUnit(unit); return end
    if profile.showPets == false and self:IsPetPlate(unit, root) then self:HideUnit(unit); return end
    local elvui = SUI:GetNameplateMode() == "elvui"
    local host, anchor, castIcon, np
    local icon = root._suiTotemIconAnchor or root._suiPetIconAnchor
    local petIcon = root._suiPetIconAnchor
    local unitFrame = root.UnitFrame
    if elvui and unitFrame and unitFrame.IconOnlyChanged then
        petIcon = unitFrame.IconFrame
    end
    petIcon = petIcon and petIcon:IsShown() and petIcon or nil
    if petIcon then
        host, anchor = petIcon, petIcon
    elseif elvui then
        host = root.UnitFrame
        if not host then self:HideUnit(unit); return end
        castIcon = host.CastBar and host.CastBar.Icon
        local pack = _G.SarychUI_ElvUI_NamePlates
        np = pack and pack[1] and pack[1]:GetModule("NamePlates", true)
        if not castIcon or not np or castIcon:GetWidth() <= 0 then self:HideUnit(unit); return end
        anchor = host.Health or host
    elseif icon and icon:IsShown() then
        host, anchor = icon, icon
    else
        host = module:GetClassicPlateVisual(root) or root
        anchor = (root._suiLegion and root._suiLegion.active and root._suiLegion.health) or (lib and lib:GetHealthBar(root)) or host
    end
    if not anchor then self:HideUnit(unit); return end
    local frame = self.frames[unit] or self:CreateIcon(unit)
    frame.root = root
    local nameAttachment
    if not petIcon and not (icon and icon:IsShown()) then
        local legion=root._suiLegion
        local name=legion and legion.art and legion.art.regions[7]
        if SUI:GetNameplateMode()=="legion" and profile.anchorToName then
            -- Release the old icon-mode distance dependency before attaching
            -- GCD to that text, avoiding a distance <-> GCD anchor cycle.
            SetDistanceAnchor(frame,nil)
            nameAttachment=self:LegionNameAnchor(profile,name,root.fontStringRange)
            if nameAttachment then anchor=nameAttachment end
        end
    end
    local distanceProfile = castIcon and module:GetAutolosProfile()
    if not self:LayoutIcon(frame, host, anchor, profile, castIcon, np, petIcon, distanceProfile, host.Name, nameAttachment) then
        self:HideUnit(unit); return
    end
    frame.cooldown.__sary_cc_noCount = nil
    frame:Show()
    SetDistanceAnchor(frame, (petIcon or (elvui and not frame.atCastIcon)) and root or nil)
    if frame.serial ~= state then
        frame.icon:SetTexture(state.icon)
        SUI.TextureCooldown.Set(frame.cooldown, frame.icon, state.expires, state.duration, true)
        if SarychUI_NotifyCooldown then
            SarychUI_NotifyCooldown(frame.cooldown, state.start, state.duration, 1, "nameplateGCD")
        end
        frame.serial = state
    end
end

function GCD:Refresh()
    self.dirty = false
    self:Expire(GetTime())
    if next(self.states) then
        self:FindPlates()
        for guid in pairs(self.states) do self:Draw(guid, candidates[guid], self.profile) end
    end
    if not next(self.states) and not next(self.casts) then driver:Hide() end
end

function GCD:Wake()
    self.dirty = true
    driver:Show()
end

local function WorldChanged(resetVehicle)
    GCD:ClearAll(); wipe(boundUnits)
    if resetVehicle then GCD.localVehicleGUID = nil end
    GCD:RefreshLocalVehicle()
    wipe(statesByName)
    Visibility:Invalidate()
    driver:Hide()
end

local function HandleEvent(event, ...)
    if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_LEAVING_WORLD" then
        WorldChanged(true)
        GCD.suspended = event == "PLAYER_LEAVING_WORLD"
    elseif event == "UNIT_ENTERING_VEHICLE" or event == "UNIT_ENTERED_VEHICLE"
        or event == "UNIT_EXITING_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        local unit = ...
        if unit == "player" then GCD:RefreshLocalVehicle(); Visibility:Invalidate() end
    elseif event == "ARENA_OPPONENT_UPDATE" then
        Visibility:Invalidate()
        GCD:Expire(GetTime())
    elseif event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED"
        or event == "UPDATE_MOUSEOVER_UNIT" or event == "RAID_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
        Visibility:Invalidate()
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        Visibility:Invalidate()
        local unit = ...
        local root = SarychUI.NameplateProvider:GetNamePlateForUnit(unit)
        if root then boundUnits[root] = unit; Visibility:Observe(root, unit, UnitGUID(unit)) end
        if next(GCD.states) then GCD:Wake() end
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        Visibility:Invalidate()
        local unit = ...
        for root, token in pairs(boundUnits) do
            if token == unit then
                boundUnits[root] = nil
                Visibility:Forget(root)
                for guid, state in pairs(GCD.states) do
                    if state.root == root then GCD:Clear(guid) end
                end
            end
        end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        GCD:CombatEvent(...)
    else
        GCD:Observe(event, ...)
    end
end
driver:SetScript("OnEvent", function(_, event, ...)
    HandleEvent(event, ...)
end)
local elapsed = 0
driver:SetScript("OnUpdate", function(_, delta)
    -- The swipe expires every render frame. Hide its owner on the same frame
    -- so a fully bright icon cannot linger until the next plate lookup.
    GCD:Expire(GetTime())
    if not next(GCD.states) and not next(GCD.casts) then
        driver:Hide(); elapsed = 0; return
    end
    elapsed = elapsed + delta
    if elapsed < .05 and not GCD.dirty then return end
    elapsed = 0
    GCD:Refresh(true)
end)

function module:DisableGCD()
    GCD.active, GCD.suspended = false, true
    GCD:ClearAll(); wipe(boundUnits)
    wipe(statesByName)
    Visibility:Invalidate()
    driver:UnregisterAllEvents(); driver:Hide()
end

function module:RefreshGCD()
    local db = SUI:GetModuleProfile("health_indicators")
    local config, profile = self:GetGCDConfig()
    GCD.profile = profile
    if db.enabled == false or not config.enabled then self:DisableGCD(); return end
    if not GCD.active then
        GCD.active, GCD.suspended = true, false
        WorldChanged()
        for _, event in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "ARENA_OPPONENT_UPDATE",
            "UNIT_ENTERING_VEHICLE", "UNIT_ENTERED_VEHICLE", "UNIT_EXITING_VEHICLE", "UNIT_EXITED_VEHICLE",
            "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "UPDATE_MOUSEOVER_UNIT", "RAID_ROSTER_UPDATE", "PARTY_MEMBERS_CHANGED",
            "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_SUCCEEDED",
            "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_FAILED",
            "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED", "COMBAT_LOG_EVENT_UNFILTERED"}) do
            driver:RegisterEvent(event)
        end
        if SUI.Compatibility:IsAwesomeWotlkEnabled() then
            driver:RegisterEvent("NAME_PLATE_UNIT_ADDED"); driver:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        end
    end
    GCD:Refresh()
end

SarychUI.NameplateProvider:Subscribe("nameplate_gcd", function(enabled)
    if not GCD.active then return end
    wipe(boundUnits)
    if enabled then
        driver:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        driver:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        for _, root in pairs(SarychUI.NameplateProvider:GetNamePlates()) do
            local unit = root.namePlateUnitToken or root.unit
            if unit then HandleEvent("NAME_PLATE_UNIT_ADDED", unit) end
        end
    else
        driver:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
        driver:UnregisterEvent("NAME_PLATE_UNIT_REMOVED")
    end
    GCD:Refresh()
end)
