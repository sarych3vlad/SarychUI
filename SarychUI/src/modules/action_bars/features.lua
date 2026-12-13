local module = SarychUI.modules.mainmenubar
-- Runtime owned by mainmenubar; legacy tools profile keys are preserved.
local moduleName = "tools"
local S = {}

S.altFpsFrame, S.altFpsShown, S.altFpsAltPressed = nil, false, false

S.altFpsOriginalFonts, S.altFpsReapplyScale = {}, false

local function IsAltFpsEnabled(db)
    local ownerDB = SarychUI.db.profile.modules.mainmenubar
    if not db or not db.enabled or (ownerDB and ownerDB.enabled == false) then return false end
    local value = module:ResolveAppearanceSetting("enableAltFPS", db.enableAltFPS)
    return value == 1 or value == true
end

local function GetFpsScale(db)
    local owner = SarychUI.modules.mainmenubar
    if owner.GetBootBarStyle and owner:GetBootBarStyle() == "free" and owner.FreeStyle
        and not owner.FreeStyle:Config("fps").scaleEnabled then return 1 end
    local scale = db and db.fpsScale
    if type(scale) ~= "number" then
        scale = 1.0
    elseif scale < 0.5 then
        scale = 0.5
    elseif scale > 2.0 then
        scale = 2.0
    end
    return scale
end

local FPS_FONT_FALLBACK = {
    path = "Fonts\\FRIZQT__.TTF",
    size = 10,
    flags = "",
}

local function CacheOriginalFpsFont(fontString, cacheKey)
    if not fontString or not fontString.GetFont or not cacheKey then return end
    if S.altFpsOriginalFonts[cacheKey] then return end

    local fontPath, fontSize, fontFlags = fontString:GetFont()
    if fontPath and fontSize then
        S.altFpsOriginalFonts[cacheKey] = {
            path = fontPath,
            size = fontSize,
            flags = fontFlags or FPS_FONT_FALLBACK.flags,
        }
    end
end

local function ForEachFpsFontString(callback)
    if FramerateLabel then callback(FramerateLabel, "label") end
    if FramerateText then callback(FramerateText, "text") end
end

local function ResetFpsFonts()
    ForEachFpsFontString(function(fontString, cacheKey)
        local cached = S.altFpsOriginalFonts[cacheKey]
        if cached and fontString.SetFont then
            fontString:SetFont(cached.path, cached.size, cached.flags)
        end
    end)

    if FramerateFrame and FramerateFrame.SetScale then
        FramerateFrame:SetScale(1.0)
    end
end

local function ApplyFpsFontScale(fontString, cacheKey, scale)
    if not fontString or not fontString.SetFont then return end

    CacheOriginalFpsFont(fontString, cacheKey)
    local cached = S.altFpsOriginalFonts[cacheKey]
    local fontPath = cached and cached.path or FPS_FONT_FALLBACK.path
    local fontSize = (cached and cached.size or FPS_FONT_FALLBACK.size) * scale
    local fontFlags = cached and cached.flags or FPS_FONT_FALLBACK.flags

    fontString:SetFont(fontPath, fontSize, fontFlags)
end

local function ApplyFpsScale(db)
    db = db or (SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName])

    if not FramerateLabel and not FramerateText then return end

    local altFpsActive = IsAltFpsEnabled(db)
    if not altFpsActive then
        ResetFpsFonts()
        return
    end

    local scale = GetFpsScale(db)
    ForEachFpsFontString(function(fontString, cacheKey)
        ApplyFpsFontScale(fontString, cacheKey, scale)
    end)
end

function module:GetFpsBasePosition()
    local db = SarychUI.db.profile.modules[moduleName] or {}
    local y = db.fpsOffsetY or 130
    local _, class = UnitClass("player")
    if class == "PRIEST" or class == "WARLOCK" then y = y - 20 end
    return -10 + (db.fpsOffsetX or 664), -10 + y
end

function module:GetFpsDefaultOffsets()
    local layout = self:GetBootBarStyle()
    if layout == "free" or layout == "dragon" then return -14.53, 23.52 end
    return 0, 0
end

function module:GetFpsOffsets()
    local db = SarychUI.db.profile.modules.tools or {}
    local x, y = self:GetFpsDefaultOffsets()
    return tonumber(db.fpsExtraOffsetX) or x, tonumber(db.fpsExtraOffsetY) or y
end

-- Both layout modes move an empty selection frame; native FPS regions stay untouched.
function module:GetFpsCoordinateScale()
    local parent = FramerateLabel and FramerateLabel:GetParent()
    return parent and parent:GetEffectiveScale() / UIParent:GetEffectiveScale() or 1
end

function module:SyncFpsMover(holder, id)
    if not holder or not FramerateLabel or not FramerateText then return end
    local data = SarychUI.DragMode and SarychUI.DragMode:GetFrameData(id)
    if data and (data.isMoving or (data._settleUpdater and data._settleUpdater:GetScript("OnUpdate"))) then return end
    local x, y = FramerateLabel:GetLeft(), FramerateLabel:GetBottom()
    if not x or not y then return end
    local ratio = self:GetFpsCoordinateScale()
    if data and data.frame == holder and data.ApplyAnchor then
        data:ApplyAnchor("BOTTOMLEFT", "BOTTOMLEFT", x * ratio, y * ratio, UIParent)
    else
        holder:ClearAllPoints()
        local setPoint = data and data.originalSetPoint or holder.SetPoint
        setPoint(holder, "BOTTOMLEFT", UIParent, "BOTTOMLEFT", x * ratio, y * ratio)
    end
    holder:SetSize(math.max(1, FramerateLabel:GetWidth() + FramerateText:GetWidth()) * ratio,
        math.max(1, FramerateLabel:GetHeight(), FramerateText:GetHeight()) * ratio)
    local panel = SarychUI.PositionDragPanel
    if panel and panel:GetFrameId() == id then
        local draftX, draftY = panel:GetDraft()
        local dx, dy = self:GetFpsOffsets()
        if draftX and (draftX ~= dx or draftY ~= dy) then panel:SyncDraftIfOpen(id, dx, dy) end
    end
    if data then SarychUI.DragMode:RefreshDragOverlay(id) end
end

function module:RegisterFpsMover(holder, id, title)
    local drag = SarychUI.DragMode
    if not drag or not SarychUI.PositionDragPanel then return end
    local function Config() return SarychUI.db.profile.modules.tools end
    local defaultX, defaultY = self:GetFpsDefaultOffsets()
    local function Resolve(x, y)
        local bx, by = module:GetFpsBasePosition()
        local ratio = module:GetFpsCoordinateScale()
        return (bx + x) * ratio, (by + y) * ratio
    end
    drag:RegisterPositionEditor(id, holder, {
        title=title, getConfig=Config, xKey="fpsExtraOffsetX", yKey="fpsExtraOffsetY",
        getEnabled=id == "FreePanel_fps" and function() return module.FreeStyle:IsPanelEnabled("fps") end or nil,
        setEnabled=id == "FreePanel_fps" and function(value) module.FreeStyle:SetPanelEnabled("fps", value) end or nil,
        enabledLocked=function() return SarychUI.ActionBars:VehicleLayoutBlocked() end,
        defaultX=defaultX, defaultY=defaultY, persistDefaults=false,
        aKey="fpsDragPoint", rKey="fpsDragRelativePoint", dragFlag="fpsMoving",
        defaultA="BOTTOMLEFT", defaultR="BOTTOMLEFT", min=-4000, max=4000, preciseOffsets=true,
        resolveFramePosition=Resolve,
        fromFramePosition=function(x, y)
            local bx, by = module:GetFpsBasePosition()
            local ratio = module:GetFpsCoordinateScale()
            return x / ratio - bx, y / ratio - by
        end,
        onApply=function() module:SetFpsPosition() end,
        notifyPreview=function() module:SetFpsPosition() end,
    }, {snapGroup="freePanels", snapPriority="centerEdges", clampToScreen=false, getPoint=function()
        local x, y = Resolve(module:GetFpsOffsets())
        return {"BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y}
    end})
    drag:RefreshDragOverlay(id)
end

local function SetFpsPosition(previewX, previewY)
    -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
    local db = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not IsAltFpsEnabled(db) then return end

    if not FramerateLabel then return end

    local x, y = module:GetFpsBasePosition()
    local extraX, extraY = module:GetFpsOffsets()
    extraX, extraY = previewX or extraX, previewY or extraY
    ApplyFpsScale(db)
    FramerateLabel:ClearAllPoints()
    FramerateLabel:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x + extraX, y + extraY)
    -- A mover may follow the native regions, but never takes ownership of them.
    local adapter = SarychUI.ActionBars and SarychUI.ActionBars:GetActiveStyle(module)
    if adapter and adapter.SyncFpsMover then adapter:SyncFpsMover() end
    if S.fpsMover then module:SyncFpsMover(S.fpsMover, "ActionBarFPS") end
end

function SarychUI.modules.mainmenubar:SetFpsPosition(previewX, previewY)
    SetFpsPosition(previewX, previewY)
end

local function ShowAltFps(db)
    ToggleFramerate()
    SetFpsPosition()
    ApplyFpsScale(db)
    S.altFpsReapplyScale = true
    S.EnsureAltFpsDriver()
end

local function HideAltFps()
    if S.altFpsShown then
        ToggleFramerate()
        S.altFpsShown = false
    end
    -- Ничего не переприменяем на скрытом счётчике: иначе флаг остался бы висеть
    -- и держал драйвер запущенным.
    S.altFpsReapplyScale = false
end

function S.AltFpsNeedsDriver()
    return S.altFpsReapplyScale == true or SarychUI.AltMode == nil
end

function S.AltFpsOnUpdate(self)
    -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
    local checkDb = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not IsAltFpsEnabled(checkDb) then
        if S.altFpsShown then
            HideAltFps()
        end
        self:SetScript("OnUpdate", nil)
        return
    end

    -- Re-apply position and font scale next frame after ToggleFramerate (Blizzard may reset on show)
    if S.altFpsReapplyScale and S.altFpsShown then
        SetFpsPosition()
        ApplyFpsScale(checkDb)
        S.altFpsReapplyScale = false
    end

    -- Fallback to direct check if Alt Mode System not available
    if not SarychUI.AltMode then
        if IsAltKeyDown() and not S.altFpsShown then
            ShowAltFps(checkDb)
            S.altFpsShown = true
        elseif not IsAltKeyDown() and S.altFpsShown then
            HideAltFps()
        end
    end

    if not S.AltFpsNeedsDriver() then
        self:SetScript("OnUpdate", nil)
    end
end

function S.EnsureAltFpsDriver()
    if not S.altFpsFrame then return end
    if not S.AltFpsNeedsDriver() then return end
    if S.altFpsFrame:GetScript("OnUpdate") then return end
    S.altFpsFrame:SetScript("OnUpdate", S.AltFpsOnUpdate)
end

function SarychUI.modules.mainmenubar:ApplyAltFPS()
    local ownerDB = SarychUI.db.profile.modules.mainmenubar
    if ownerDB and ownerDB.enabled == false then self:DisableAltFPS(); return end
    -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
    local db = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db or not db.enabled then
        -- Disable if module is disabled
        if S.altFpsFrame then
            SarychUI.modules.mainmenubar:DisableAltFPS()
        end
        ApplyFpsScale(nil)
        return
    end

    if IsAltFpsEnabled(db) then
        -- Enable if not already enabled
        if not S.altFpsFrame then
            SarychUI.modules.mainmenubar:EnableAltFPS()
        else
            -- Just update position if already enabled
            if FramerateLabel and FramerateLabel:IsShown() then
                SetFpsPosition()
            else
                ApplyFpsScale(db)
            end
        end
    else
        -- Disable if enabled
        if S.altFpsFrame then
            SarychUI.modules.mainmenubar:DisableAltFPS()
        end
        ApplyFpsScale(nil)
    end
end

function SarychUI.modules.mainmenubar:ApplyFpsScale()
    local db = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    ApplyFpsScale(db)
    SetFpsPosition()
end

local function AltFPSAltCallback(isAltPressed)
    if S.fpsEditing then isAltPressed = true end
    -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
    local db = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not db or not db.enabled then return end
    if not IsAltFpsEnabled(db) then
        if S.altFpsShown then
            HideAltFps()
        end
        return
    end

    S.altFpsAltPressed = isAltPressed

    if isAltPressed and not S.altFpsShown then
        ShowAltFps(db)
        S.altFpsShown = true
    elseif not isAltPressed and S.altFpsShown then
        HideAltFps()
    end
end

function SarychUI.modules.mainmenubar:EnableAltFPS()
    -- ПРОВЕРЯЕМ, ВКЛЮЧЕН ЛИ МОДУЛЬ
    local db = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.modules and SarychUI.db.profile.modules[moduleName]
    if not IsAltFpsEnabled(db) then return end

    if S.altFpsFrame then return end -- Already enabled

    -- Cache Blizzard default fonts before any scaling
    ForEachFpsFontString(function(fontString, cacheKey)
        CacheOriginalFpsFont(fontString, cacheKey)
    end)

    -- Register Alt mode callback
    if SarychUI.AltMode then
        SarychUI.AltMode:RegisterCallback("altFPS", AltFPSAltCallback)
        S.altFpsAltPressed = SarychUI.AltMode:IsAltPressed() or false
    end

    -- Create frame and register PLAYER_LOGIN event
    S.altFpsFrame = CreateFrame("Frame")
    S.altFpsShown = false

    S.altFpsFrame:RegisterEvent("PLAYER_LOGIN")
    S.altFpsFrame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_LOGIN" then
            -- Set initial position
            SetFpsPosition()
        end
    end)

    -- Set initial position and scale if FramerateLabel exists
    if FramerateLabel then
        SetFpsPosition()
    end

    S.EnsureAltFpsDriver()
end

function SarychUI.modules.mainmenubar:DisableAltFPS()
    if S.fpsEditing then SarychUI.DragMode:EndGroupEdit() end
    if S.fpsMover then
        S.fpsMover:Hide()
        S.fpsMover:SetScript("OnUpdate", nil)
        SarychUI.DragMode:UnregisterFrame("ActionBarFPS")
        SarychUI.PositionDragPanel:UnregisterFrame("ActionBarFPS")
    end
    if not S.altFpsFrame then return end

    -- Unregister Alt mode callback
    if SarychUI.AltMode then
        SarychUI.AltMode:UnregisterCallback("altFPS")
    end

    -- Hide FPS if shown
    HideAltFps()

    -- Restore original Blizzard FPS fonts so /fps is unaffected
    ResetFpsFonts()

    -- Unregister events and clear scripts
    S.altFpsFrame:UnregisterAllEvents()
    S.altFpsFrame:SetScript("OnEvent", nil)
    S.altFpsFrame:SetScript("OnUpdate", nil)
    S.altFpsFrame = nil
    S.altFpsShown = false
    S.altFpsAltPressed = false
    S.altFpsReapplyScale = false
end


function module:ToggleFpsMover()
    if InCombatLockdown() or not IsAltFpsEnabled(SarychUI.db.profile.modules.tools) then return end
    local drag = SarychUI.DragMode
    if not drag or not SarychUI.PositionDragPanel then return end
    if S.fpsEditing then drag:EndGroupEdit(); return end
    S.fpsMover = S.fpsMover or CreateFrame("Frame", "SarychUI_FpsMover", UIParent)
    local holder = S.fpsMover
    holder:Show()
    self:ApplyAltFPS()
    self:SetFpsPosition()
    self:RegisterFpsMover(holder, "ActionBarFPS", SarychUI:T("ui.action_bars.frame_counter"))
    self:SyncFpsMover(holder, "ActionBarFPS")
    S.fpsEditing = true
    AltFPSAltCallback(true)
    local function Closed()
        S.fpsEditing = false
        holder:SetScript("OnUpdate", nil)
        holder:Hide()
        module:SetFpsPosition()
        AltFPSAltCallback(SarychUI.AltMode and SarychUI.AltMode:IsAltPressed())
    end
    if not drag:BeginGroupEdit({"ActionBarFPS"}, Closed) then Closed(); return end
    holder:SetScript("OnUpdate", function()
        local data = drag:GetFrameData("ActionBarFPS")
        if data and data.isMoving then
            local bx, by = module:GetFpsBasePosition()
            local ratio = module:GetFpsCoordinateScale()
            module:SetFpsPosition(holder:GetLeft() / ratio - bx, holder:GetBottom() / ratio - by)
        else
            module:SyncFpsMover(holder, "ActionBarFPS")
        end
    end)
end

function module:ResetFpsPosition()
    if InCombatLockdown() then return end
    if S.fpsEditing then SarychUI.DragMode:EndGroupEdit() end
    local db = SarychUI.db.profile.modules.tools
    db.fpsExtraOffsetX, db.fpsExtraOffsetY = nil, nil
    db.fpsDragPoint, db.fpsDragRelativePoint, db.fpsMoving = nil, nil, nil
    self:SetFpsPosition()
    if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange() end
end
