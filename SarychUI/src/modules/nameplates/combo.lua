-- At most two reusable rows: current target and its departing animation.
local SUI = SarychUI
local module = SUI.modules.health_indicators
local Combo, Icons = SUI.ComboPointRow, SUI.ResourceIcons
local Visibility = SUI.NameplateVisibility
local lib = LibStub("LibNameplates-1.0",true)
local driver = CreateFrame("Frame")
driver:Hide()
local rows = {}
local row, retiring, active, suspended, elapsed
local defaults={enabled=true,comboAnchor="TOP",comboY=31,comboSpacing=15,comboScale=.6}
function module:GetNameplateComboConfig()
    local db=SUI:GetModuleProfile("health_indicators")
    local legion=SUI:GetNameplateMode()=="legion"
    local key=legion and "legionComboPoints" or "comboPoints"
    db[key]=db[key] or {}
    local cfg=db[key]
    for field,value in pairs(defaults) do
        if cfg[field]==nil then cfg[field]=legion and field=="comboScale" and .4 or value end
    end
    return cfg
end
local function Stop(which)
    if not which then return end
    which:Hide();Combo.BindNameplate(which,nil);Combo.Reset(which)
    which.guid=nil;which.root=nil
end
local function Valid(which)
    if not which or not which.root or not which:IsVisible() or Visibility:IsHidden(which.root) then return false end
    local guid=which.root.guid or (lib and lib.GetGUID and lib:GetGUID(which.root))
    return not guid or guid==which.guid
end
local function CleanupRetiring()
    if retiring and not Valid(retiring) then
        Stop(retiring);retiring=nil
    end
end
local function Hide()
    Stop(row)
    if retiring then Stop(retiring);retiring=nil end
end
local function Retire()
    if not row then return end
    if retiring then Stop(retiring) end
    retiring=row;row=nil
    if Valid(retiring) then Combo.DismissNameplate(retiring) else Stop(retiring) end
    CleanupRetiring()
end
local function ElvUIRefresh()
    local pack=_G.SarychUI_ElvUI_NamePlates
    local np=pack and pack[1] and pack[1]:GetModule("NamePlates",true)
    if np and np.Initialized then np:ForEachVisiblePlate("Update_CPoints") end
end
local function Refresh(animate)
    CleanupRetiring()
    if not active or suspended or SUI:GetNameplateMode() == "elvui" then Hide();driver:Hide();return end
    local cfg=module:GetNameplateComboConfig()
    if not cfg.enabled or not Combo.Eligible() then Hide();driver:Hide();return end
    if not UnitExists("target") then
        Retire()
        if retiring then driver:Show() else driver:Hide() end
        return
    end
    driver:Show()
    local guid=UnitGUID("target")
    local root=Visibility:FindVisible(guid,UnitName("target"),"target")
    if not root or Visibility:IsHidden(root) then Retire();return end
    local icon=root._suiTotemIconAnchor or root._suiPetIconAnchor
    local host=icon and icon:IsShown() and icon or module:GetClassicPlateVisual(root) or root
    local anchor=host==icon and icon or (root._suiLegion and root._suiLegion.active and root._suiLegion.health) or (lib and lib:GetHealthBar(root))
    if not anchor then Retire();return end
    if row and row.root and (row.root~=root or row.guid~=guid) then
        if row.root==root then Stop(row) else Retire() end
    end
    -- Reacquiring a departing plate must never put two rows on the same host.
    if retiring and retiring.root==root then
        Stop(retiring);retiring=nil
    end
    if not row then
        for _, candidate in ipairs(rows) do
            if candidate~=retiring then row=candidate;break end
        end
        if not row then row=Combo.Create(host);rows[#rows+1]=row;row.hideWhenEmpty=true end
    end
    module._nameplateComboRow=row
    local fresh=row.root~=root or row.guid~=guid or not row:IsVisible()
    if row.root~=root then Combo.BindNameplate(row,nil) end
    if row:GetParent()~=host then row:SetParent(host) end
    row:SetFrameLevel(host:GetFrameLevel()+10)
    Combo.Layout(row,anchor,cfg,SUI:GetNameplateMode()=="legion")
    row.root,row.guid=root,guid
    local count=Combo.Count()
    if count>0 or (row.count and row.count>0) or row:GetScript("OnUpdate") then
        Combo.ShowNameplate(row,count,fresh,animate)
    else row:Hide() end
    Combo.BindNameplate(row,root)
end
local function Event(_,event,unit)
    if event:match("^UNIT_") and unit~="player" and unit~="vehicle" then return end
    if event=="PLAYER_LEAVING_WORLD" then suspended=true;Hide();driver:Hide();return end
    if event=="PLAYER_ENTERING_WORLD" then suspended=false end
    Visibility:Invalidate()
    if SUI:GetNameplateMode()=="elvui" then ElvUIRefresh() else Refresh(true) end
end
driver:SetScript("OnEvent",Event)
driver:SetScript("OnUpdate",function(_,delta)
    elapsed=(elapsed or 0)+delta
    if elapsed<.05 then return end
    elapsed=0;Refresh(false)
end)
function module:DisableNameplateCombo()
    active=false;Hide();driver:UnregisterAllEvents();driver:Hide()
end
function module:RefreshNameplateCombo()
    local db=SUI:GetModuleProfile("health_indicators")
    local cfg=self:GetNameplateComboConfig()
    if db.enabled==false or not Combo.Supported() or (SUI:GetNameplateMode() ~= "elvui" and not cfg.enabled) then
        self:DisableNameplateCombo();return
    end
    active=true;suspended=false
    for _,event in ipairs({"UNIT_COMBO_POINTS","PLAYER_TARGET_CHANGED","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD",
        "UPDATE_SHAPESHIFT_FORM","UNIT_DISPLAYPOWER","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST",
        "UNIT_ENTERED_VEHICLE","UNIT_EXITED_VEHICLE","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do driver:RegisterEvent(event) end
    if SUI:GetNameplateMode()=="elvui" then Hide();driver:Hide();ElvUIRefresh() else Refresh(false) end
end
if lib and lib.RegisterCallback then
    local callbacks={}
    local function Changed(event, plate)
        if event=="LibNameplates_RecycleNameplate" then
            local root=lib.realPlate and lib.realPlate[plate] or plate
            if row and row.root==root then Stop(row) end
            if retiring and retiring.root==root then Stop(retiring) end
        end
        if not active or SUI:GetNameplateMode() == "elvui" then return end
        Visibility:Invalidate();Refresh(false)
    end
    for _,event in ipairs({"LibNameplates_NewNameplate","LibNameplates_RecycleNameplate","LibNameplates_FoundGUID"}) do
        lib.RegisterCallback(callbacks,event,Changed)
    end
end
SUI.NameplateProvider:Subscribe("nameplate_combo",function()
    if active then Visibility:Invalidate();Refresh(false) end
end)
module._nameplateComboDriver=driver
