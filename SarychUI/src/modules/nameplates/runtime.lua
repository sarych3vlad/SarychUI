local module = SarychUI.modules.health_indicators
local function RefreshModeOverlays(self)
    if self.RefreshTotems then self:RefreshTotems() end
    if self.RefreshNameplateCombo then self:RefreshNameplateCombo() end
    if self.RefreshFriendlyClassNames then self:RefreshFriendlyClassNames() end
end
function module:IsNamePlatesRunning()
    local E = _G.SarychUI_ElvUI_NamePlates and _G.SarychUI_ElvUI_NamePlates[1]
    local NP = E and E:GetModule("NamePlates", true)
    return E and E.initialized and NP and NP.Initialized and E:IsNamePlatesRuntimeEnabled() or false
end
function module:ApplyNamePlates(enable)
    if self.DisablePetIcons then self:DisablePetIcons() end
    if self.DisableTotems then self:DisableTotems() end
    if self.RestoreLegionPlates then self:RestoreLegionPlates() end
    if SarychUI:GetNameplateMode() == "elvui" and self.StopNameplateScale then self:StopNameplateScale() end
    local E = _G.SarychUI_ElvUI_NamePlates and _G.SarychUI_ElvUI_NamePlates[1]
    if not E then
        if self.ApplyNameplateScale then self:ApplyNameplateScale() end
        RefreshModeOverlays(self)
        if self.RefreshPetIcons then self:RefreshPetIcons() end
        return false
    end
    if E.CheckStandaloneConflict and E:CheckStandaloneConflict() then enable = false end
    enable = enable and SarychUI:GetNameplateMode() == "elvui" or false
    E.loginReady = true
    E.myLocalizedClass, E.myclass = UnitClass("player")
    E.mylevel, E.myguid = UnitLevel("player"), UnitGUID("player")
    if enable and not E.initialized then E:TryInitialize() end
    local private = E.private or (E.privateVars and E.privateVars.profile)
    if private then private.nameplates = private.nameplates or {}; private.nameplates.enable = enable end
    if enable then E:StartNamePlatesRuntime() else E:ShutdownRuntime() end
    -- Refresh once, after the destination engine has created/restored its plates.
    if self.ApplyNameplateScale then self:ApplyNameplateScale() end
    RefreshModeOverlays(self)
    if self.RefreshPetIcons then self:RefreshPetIcons() end
    return self:IsNamePlatesRunning()
end
