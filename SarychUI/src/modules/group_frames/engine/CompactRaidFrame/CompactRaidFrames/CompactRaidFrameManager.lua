NUM_WORLD_RAID_MARKERS = 8;
NUM_RAID_ICONS = 8;

WORLD_RAID_MARKER_ORDER = {};
WORLD_RAID_MARKER_ORDER[1] = 8;
WORLD_RAID_MARKER_ORDER[2] = 4;
WORLD_RAID_MARKER_ORDER[3] = 1;
WORLD_RAID_MARKER_ORDER[4] = 7;
WORLD_RAID_MARKER_ORDER[5] = 2;
WORLD_RAID_MARKER_ORDER[6] = 3;
WORLD_RAID_MARKER_ORDER[7] = 6;
WORLD_RAID_MARKER_ORDER[8] = 5;

MINIMUM_RAID_CONTAINER_HEIGHT = 72;
local RESIZE_HORIZONTAL_OUTSETS = 4;
local RESIZE_VERTICAL_OUTSETS = 7;

function CompactRaidFrameManager_OnLoad(self)
    self.container = CompactRaidFrameContainer;
    self.container:SetParent(self);
    -- Keep the control panel independent of the protected raid-frame manager.
    -- Its buttons can then be shown in combat without moving unit frames.
    self.displayFrame:SetParent(UIParent);
    -- Reparenting must not lift the panel above the LOW-strata manager tab.
    self.displayFrame:SetFrameStrata(self:GetFrameStrata());
    self.toggleButton:SetFrameLevel(self.displayFrame:GetFrameLevel() + 10);
    self.displayFrame:ClearAllPoints();
    self.displayFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -7, -140);
    self.displayFrame:SetSize(self:GetSize());
    self.displayFrame.combatBackground = self.displayFrame:CreateTexture(nil, "BACKGROUND");
    self.displayFrame.combatBackground:SetAllPoints();
    self.displayFrame.combatBackground:SetTexture("Interface\\Tooltips\\UI-Tooltip-Background");
    self.displayFrame.combatBackground:SetVertexColor(0.08, 0.08, 0.08, 0.96);
    self.displayFrame.combatBackground:Hide();
    self:HookScript("OnHide", function(manager) manager.displayFrame:Hide() end);
    self:HookScript("OnShow", function(manager)
        local db = SarychUI.db and SarychUI.db.profile.modules.group_frames;
        if not manager.collapsed and (not db or db.showQuickControls ~= false) then
            manager.displayFrame:Show();
        end
    end);

    self:RegisterEvent("DISPLAY_SIZE_CHANGED");
    self:RegisterEvent("UI_SCALE_CHANGED");
    self:RegisterEvent("PARTY_MEMBERS_CHANGED");
    self:RegisterEvent("UNIT_FLAGS");
    self:RegisterEvent("PLAYER_FLAGS_CHANGED");
    self:RegisterEvent("PLAYER_ENTERING_WORLD");
    self:RegisterEvent("PLAYER_LEAVING_WORLD");
    self:RegisterEvent("PLAYER_REGEN_DISABLED");
    self:RegisterEvent("UPDATE_ACTIVE_BATTLEFIELD");
    self:RegisterEvent("PARTY_LEADER_CHANGED");
    self:RegisterEvent("RAID_TARGET_UPDATE");
    self:RegisterEvent("PLAYER_TARGET_CHANGED");

    RegisterStateDriver(self, "visibility", "[group:party] show; [group:raid] show; [nogroup:party] hide");

    self.containerResizeFrame:SetMinResize(self.container:GetWidth(), MINIMUM_RAID_CONTAINER_HEIGHT + RESIZE_VERTICAL_OUTSETS * 2 + 1);
    self.dynamicContainerPosition = true;

    CompactRaidFrameContainer_SetFlowFilterFunction(self.container, CRFFlowFilterFunc);
    CompactRaidFrameContainer_SetGroupFilterFunction(self.container, CRFGroupFilterFunc);
    CompactRaidFrameManager_UpdateContainerBounds(self);
    CompactRaidFrameManager_ResizeFrame_Reanchor(self);
    CompactRaidFrameManager_AttachPartyFrames(self);

    CompactRaidFrameManager_RegisterCallback(self);
    CompactRaidFrameManager_Collapse(self);

    --Set up the options flow container
    FlowContainer_Initialize(self.displayFrame.optionsFlowContainer);
end

local settings = { --[["Managed",]] "Locked", "SortMode", "KeepGroupsTogether", "DisplayPets", "DisplayMainTankAndAssist", "IsShown", "ShowBorders" };
function CompactRaidFrameManager_OnEvent(self, event, ...)
    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_ENTERING_WORLD" then
        CompactRaidFrameManager_EndEdit()
        if event ~= "PLAYER_ENTERING_WORLD" then return end
    end
    if CompactRaidFrameEnabled == false then return end
    if event == "PLAYER_ENTERING_WORLD" then self.restoreGroupPosition = true end
    if event == "PLAYER_ENTERING_WORLD" or event == "PARTY_MEMBERS_CHANGED" or event == "UPDATE_ACTIVE_BATTLEFIELD" then
        self.pendingPartyRoster = true
    end
    if ( event ~= "RAID_TARGET_UPDATE" and InCombatLockdown() ) then
        self:RegisterEvent("PLAYER_REGEN_ENABLED");
        return;
    end

    if self.pendingPartyRoster and not InCombatLockdown() then
        self.pendingPartyRoster = nil
        SarychUI.Compat.RaidOptionsFrame_UpdatePartyFrames()
    end
    -- Re-read the current profile after zoning, even if the roster is still empty.
    if self.restoreGroupPosition and (event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED") then
        self.restoreGroupPosition = nil
        local profile = GetActiveRaidProfile()
        if profile and GetRaidProfileSavedPosition(profile) == false then
            CompactRaidFrameManager_ResizeFrame_LoadPosition(self)
        end
    end
    if ( event == "PLAYER_REGEN_ENABLED" ) then
        if self.pendingPositionRefresh then
            self.pendingPositionRefresh = nil
            local module = SarychUI.modules.group_frames
            if module and module.RefreshPresetButtons then module:RefreshPresetButtons() end
        end
        if self.collapsed then CompactRaidFrameManager_Collapse(self)
        else CompactRaidFrameManager_Expand(self) end
        CompactRaidFrameManager_UpdateShown(self);
        CompactRaidFrameManager_UpdateDisplayCounts(self);
        CompactRaidFrameManager_UpdateOptionsFlowContainer(self);
        CompactRaidFrameManager_UpdateRaidIcons();
        self:UnregisterEvent("PLAYER_REGEN_ENABLED");
    elseif ( event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" ) then
        CompactRaidFrameManager_UpdateContainerBounds(self);
    elseif ( event == "PARTY_MEMBERS_CHANGED" or event == "UPDATE_ACTIVE_BATTLEFIELD" ) then
        CompactRaidFrameManager_UpdateShown(self);
        CompactRaidFrameManager_UpdateDisplayCounts(self);
        CompactRaidFrameManager_UpdateLabel(self);
        CompactRaidFrameManager_UpdateContainerLockVisibility(self);
    elseif ( event == "UNIT_FLAGS" or event == "PLAYER_FLAGS_CHANGED" ) then
        CompactRaidFrameManager_UpdateDisplayCounts(self);
    elseif ( event == "PLAYER_ENTERING_WORLD" ) then
        CompactRaidFrameManager_UpdateShown(self);
        CompactRaidFrameManager_UpdateDisplayCounts(self);
        CompactRaidFrameManager_UpdateOptionsFlowContainer(self);
        CompactRaidFrameManager_UpdateRaidIcons();
    elseif ( event == "PARTY_LEADER_CHANGED" ) then
        CompactRaidFrameManager_UpdateOptionsFlowContainer(self);
    elseif ( event == "RAID_TARGET_UPDATE" ) then
        CompactRaidFrameManager_UpdateRaidIcons();
    elseif ( event == "PLAYER_TARGET_CHANGED" ) then
        CompactRaidFrameManager_UpdateRaidIcons();
    end
end

function CompactRaidFrameManagerDisplayFrameProfileSelector_SetUp(self)
    UIDropDownMenu_SetWidth(self, 165);
    UIDropDownMenu_Initialize(self, CompactRaidFrameManagerDisplayFrameProfileSelector_Initialize);
end

function CompactRaidFrameManagerDisplayFrameProfileSelector_Initialize()
    local info = UIDropDownMenu_CreateInfo();
    local db = SarychUI and SarychUI.db and SarychUI.db.profile.modules.group_frames;
    local names = {};
    for name in pairs(db and db.presets or {}) do tinsert(names, name); end
    table.sort(names);
    for _, name in ipairs(names) do
        info.text = name;
        info.value = name;
        info.func = CompactRaidFrameManagerDisplayFrameProfileSelector_OnClick;
        info.disabled  = UnitAffectingCombat("player");
        info.checked = db and db.activePreset == info.value;
        info.isRadio = true;
        UIDropDownMenu_AddButton(info);
    end
end

function CompactRaidFrameManagerDisplayFrameProfileSelector_OnClick(self)
    local module = SarychUI and SarychUI.modules and SarychUI.modules.group_frames;
    if module and module:ApplyPreset(self.value) then
        UIDropDownMenu_SetText(CompactRaidFrameManagerDisplayFrameProfileSelector, self.value);
        UIDropDownMenu_SetText(CompactUnitFrameProfilesProfileSelector, self.value);
        if module.RefreshTest then module:RefreshTest() end
    end
end

function CompactRaidFrameManager_UpdateShown(self)
    if CompactRaidFrameEnabled == false then
        self:Hide();
        self.displayFrame:Hide();
        return;
    end
    local testModule = SarychUI and SarychUI.modules and SarychUI.modules.group_frames;
    if ( SarychUI.Compat.GetDisplayedAllyFrames() or (testModule and testModule.testCount) ) then
        self:Show();
    else
        self:Hide();
        self.displayFrame:Hide();
    end
    CompactRaidFrameManager_UpdateOptionsFlowContainer(self);
    CompactRaidFrameManager_UpdateContainerVisibility();
end

function CompactRaidFrameManager_UpdateLabel(self)
    if ( SarychUI.Compat.IsInRaid() ) then
        self.displayFrame.label:SetText(RAID_MEMBERS);
    else
        self.displayFrame.label:SetText(PARTY_MEMBERS);
    end
end

function CompactRaidFrameManager_Toggle(self)
    if ( self.collapsed ) then
        CompactRaidFrameManager_Expand(self);
    else
        CompactRaidFrameManager_Collapse(self);
    end
end

function CompactRaidFrameManager_Expand(self)
    self.collapsed = false;
    if not InCombatLockdown() then
        self:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -7, -140);
    else
        self:RegisterEvent("PLAYER_REGEN_ENABLED");
    end
    self.displayFrame:Show();
    if InCombatLockdown() and self:GetLeft() and self:GetLeft() < -100 then
        self.displayFrame.combatBackground:Show();
    else
        self.displayFrame.combatBackground:Hide();
    end
    self.toggleButton:GetNormalTexture():SetTexCoord(0.5, 1, 0, 1);
end

function CompactRaidFrameManager_Collapse(self)
    self.collapsed = true;
    if not InCombatLockdown() then
        self:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -182, -140);
    else
        self:RegisterEvent("PLAYER_REGEN_ENABLED");
    end
    self.displayFrame:Hide();
    self.displayFrame.combatBackground:Hide();
    self.toggleButton:GetNormalTexture():SetTexCoord(0, 0.5, 0, 1);
end

function CompactRaidFrameManager_UpdateOptionsFlowContainer(self)
    local container = self.displayFrame.optionsFlowContainer;
    local groupModule = SarychUI.modules and SarychUI.modules.group_frames;

    FlowContainer_RemoveAllObjects(container);
    FlowContainer_PauseUpdates(container);

    if ( SarychUI.Compat.GetDisplayedAllyFrames() == "raid" ) then
        FlowContainer_AddObject(container, self.displayFrame.profileSelector);
        self.displayFrame.profileSelector:Show();
    else
        self.displayFrame.profileSelector:Hide();
    end

    if ( SarychUI.Compat.IsInRaid() or (groupModule and groupModule.testCount
        and CUF_CVar and CUF_CVar:GetCVarBool("useCompactPartyFrames")) ) then
        FlowContainer_AddObject(container, self.displayFrame.filterOptions);
        self.displayFrame.filterOptions:Show();
    else
        self.displayFrame.filterOptions:Hide();
    end

    if ( not SarychUI.Compat.IsInRaid() or SarychUI.Compat.UnitIsGroupLeader("player") or SarychUI.Compat.UnitIsGroupAssistant("player") ) then
        FlowContainer_AddObject(container, self.displayFrame.raidMarkers);
        self.displayFrame.raidMarkers:Show();
    else
        self.displayFrame.raidMarkers:Hide();
    end

    if ( SarychUI.Compat.GetDisplayedAllyFrames() or (groupModule and groupModule.testCount) ) then
        FlowContainer_AddObject(container, self.displayFrame.magnetismOptions);
        self.displayFrame.magnetismOptions:Show();
        CompactRaidFrameManager_UpdateMagnetismToggle(self.displayFrame.magnetismOptions.toggle);
    else
        self.displayFrame.magnetismOptions:Hide();
    end

    if ( not SarychUI.Compat.IsInRaid() or SarychUI.Compat.UnitIsGroupLeader("player") or SarychUI.Compat.UnitIsGroupAssistant("player") ) then
        FlowContainer_AddObject(container, self.displayFrame.leaderOptions);
        self.displayFrame.leaderOptions:Show();
    else
        self.displayFrame.leaderOptions:Hide();
    end

    if ( not SarychUI.Compat.IsInRaid() and SarychUI.Compat.UnitIsGroupLeader("player") and not HasLFGRestrictions() ) then
        FlowContainer_AddLineBreak(container);
        FlowContainer_AddSpacer(container, 20);
        FlowContainer_AddObject(container, self.displayFrame.convertToRaid);
        self.displayFrame.convertToRaid:Show();
    else
        self.displayFrame.convertToRaid:Hide();
    end

    if ( SarychUI.Compat.GetDisplayedAllyFrames() or (groupModule and groupModule.testCount) ) then
        FlowContainer_AddLineBreak(container);
        FlowContainer_AddSpacer(container, 20);
        FlowContainer_AddObject(container, self.displayFrame.lockedModeToggle);
        FlowContainer_AddObject(container, self.displayFrame.hiddenModeToggle);
        self.displayFrame.lockedModeToggle:Show();
        self.displayFrame.hiddenModeToggle:Show();
    else
        self.displayFrame.lockedModeToggle:Hide();
        self.displayFrame.hiddenModeToggle:Hide();
    end
    if ( SarychUI.Compat.IsInRaid() and SarychUI.Compat.UnitIsGroupLeader("player") ) then
        FlowContainer_AddLineBreak(container);
        FlowContainer_AddSpacer(container, 20);
        FlowContainer_AddObject(container, self.displayFrame.everyoneIsAssistButton);
        self.displayFrame.everyoneIsAssistButton:Show();
    else
        self.displayFrame.everyoneIsAssistButton:Hide();
    end

    FlowContainer_ResumeUpdates(container);

    local usedX, usedY = FlowContainer_GetUsedBounds(container);
    self:SetHeight(usedY + 40);
    self.displayFrame:SetHeight(usedY + 40);

    --Then, we update which specific buttons are enabled.

    --Raid leaders and assistants and leaders of non-dungeon finder parties may initiate a role poll. and
    if ( SarychUI.Compat.IsInGroup() and not HasLFGRestrictions() and (SarychUI.Compat.UnitIsGroupLeader("player") or SarychUI.Compat.UnitIsGroupAssistant("player")) ) then
        self.displayFrame.leaderOptions.rolePollButton:Enable();
        self.displayFrame.leaderOptions.rolePollButton:SetAlpha(1);
    else
        self.displayFrame.leaderOptions.rolePollButton:Disable();
        self.displayFrame.leaderOptions.rolePollButton:SetAlpha(0.5);
    end

    --Any sort of leader may initiate a ready check.
    if ( SarychUI.Compat.IsInGroup() and (SarychUI.Compat.UnitIsGroupLeader("player") or SarychUI.Compat.UnitIsGroupAssistant("player")) ) then
        self.displayFrame.leaderOptions.readyCheckButton:Enable();
        self.displayFrame.leaderOptions.readyCheckButton:SetAlpha(1);
        self.displayFrame.leaderOptions.countdownButton:Enable(); 
        self.displayFrame.leaderOptions.countdownButton:SetAlpha(1);
    else
        self.displayFrame.leaderOptions.readyCheckButton:Disable();
        self.displayFrame.leaderOptions.readyCheckButton:SetAlpha(0.5);
        self.displayFrame.leaderOptions.countdownButton:Disable(); 
        self.displayFrame.leaderOptions.countdownButton:SetAlpha(0.5);
    end
end

local function RaidWorldMarker_OnClick(self, arg1, arg2, checked)
    if ( checked ) then
        -- ClearRaidMarker(arg1);
    else
        -- PlaceRaidMarker(arg1);
    end
end

local function ClearRaidWorldMarker_OnClick(self, arg1, arg2, checked)
    -- ClearRaidMarker();
end

function CRFManager_RaidWorldMarkerDropDown_Update()
    local info = UIDropDownMenu_CreateInfo();

    info.isRadio = true;

    for i=1, NUM_WORLD_RAID_MARKERS do
        local index = WORLD_RAID_MARKER_ORDER[i];
        info.text = _G["WORLD_MARKER"..index];
        info.func = RaidWorldMarker_OnClick;
        info.checked = SarychUI.Compat.IsRaidMarkerActive(index);
        info.arg1 = index;
        UIDropDownMenu_AddButton(info);
    end

    info.notCheckable = 1;
    info.text = REMOVE_WORLD_MARKERS;
    info.func = ClearRaidWorldMarker_OnClick;
    info.arg1 = nil;	--Remove everything
    UIDropDownMenu_AddButton(info);
end

function CompactRaidFrameManager_UpdateDisplayCounts(self)
    CRF_CountStuff();
    CompactRaidFrameManager_UpdateHeaderInfo(self);
    CompactRaidFrameManager_UpdateFilterInfo(self)
end

function CompactRaidFrameManager_UpdateHeaderInfo(self)
    local testModule = SarychUI and SarychUI.modules and SarychUI.modules.group_frames;
    if testModule and testModule.testCount then
        self.displayFrame.memberCountLabel:SetFormattedText("%d/%d", testModule.testCount, testModule.testCount);
        return;
    end
    self.displayFrame.memberCountLabel:SetFormattedText("%d/%d", RaidInfoCounts.totalAlive, RaidInfoCounts.totalCount);
end

local usedGroups = {};
function CompactRaidFrameManager_UpdateFilterInfo(self)
    CompactRaidFrameManager_UpdateRoleFilterButton(self.displayFrame.filterOptions.filterRoleTank);
    CompactRaidFrameManager_UpdateRoleFilterButton(self.displayFrame.filterOptions.filterRoleHealer);
    CompactRaidFrameManager_UpdateRoleFilterButton(self.displayFrame.filterOptions.filterRoleDamager);

    RaidUtil_GetUsedGroups(usedGroups);
    for i=1, MAX_RAID_GROUPS do
        CompactRaidFrameManager_UpdateGroupFilterButton(self.displayFrame.filterOptions["filterGroup"..i], usedGroups);
    end
end

function CompactRaidFrameManager_UpdateRoleFilterButton(button)
    local totalAlive, totalCount = RaidInfoCounts["aliveRole"..button.role], RaidInfoCounts["totalRole"..button.role]
    button:SetFormattedText("%s %d/%d", button.roleTexture, totalAlive, totalCount);
    local keepGroupsTogether = CompactRaidFrameManager_GetSetting("KeepGroupsTogether");
    keepGroupsTogether = keepGroupsTogether and keepGroupsTogether ~= "0";
    if ( totalCount == 0 or keepGroupsTogether ) then
        button.selectedHighlight:Hide();
        button:Disable();
        button:SetAlpha(0.5);
    else
        button:Enable();
        button:SetAlpha(1);
        local isFiltered = CRF_GetFilterRole(button.role)
        if ( isFiltered ) then
            button.selectedHighlight:Show();
        else
            button.selectedHighlight:Hide();
        end
    end
end

function CompactRaidFrameManager_ToggleRoleFilter(role)
    CRF_SetFilterRole(role, not CRF_GetFilterRole(role));
    CompactRaidFrameManager_UpdateFilterInfo(CompactRaidFrameManager);
    CompactRaidFrameContainer_TryUpdate(CompactRaidFrameContainer);
end

function CompactRaidFrameManager_UpdateGroupFilterButton(button, usedGroups)
    local group = button:GetID();
    if ( SarychUI.Compat.IsInRaid() or (SarychUI.modules.group_frames
        and SarychUI.modules.group_frames.testCount and CUF_CVar
        and CUF_CVar:GetCVarBool("useCompactPartyFrames")) ) then
        button:Enable();
        button:SetAlpha(1);
        local isFiltered = CRF_GetFilterGroup(group);
        if ( isFiltered ) then
            button.selectedHighlight:Show();
        else
            button.selectedHighlight:Hide();
        end
    else
        button.selectedHighlight:Hide();
        button:Disable();
        button:SetAlpha(0.5);
    end
end

function CompactRaidFrameManager_ToggleGroupFilter(group)
    CRF_SetFilterGroup(group, not CRF_GetFilterGroup(group));
    CompactRaidFrameManager_UpdateFilterInfo(CompactRaidFrameManager);
    CompactRaidFrameContainer_TryUpdate(CompactRaidFrameContainer);
    local module = SarychUI.modules and SarychUI.modules.group_frames;
    if module and module.RefreshPresetButtons then module:RefreshPresetButtons() end
end

function CompactRaidFrameManager_UpdateRaidIcons()
    local unit = "target";
    local disableAll = not SarychUI.Compat.CanBeRaidTarget(unit);
    for i=1, NUM_RAID_ICONS do
        local button = _G["CompactRaidFrameManagerDisplayFrameRaidMarkersRaidMarker"..i];	--.... /cry
        if ( disableAll or button:GetID() == GetRaidTargetIndex(unit) ) then
            button:GetNormalTexture():SetDesaturated(true);
            button:SetAlpha(0.7);
            button:Disable();
        else
            button:GetNormalTexture():SetDesaturated(false);
            button:SetAlpha(1);
            button:Enable();
        end
    end

    local removeButton = CompactRaidFrameManagerDisplayFrameRaidMarkersRaidMarkerRemove;
    if ( not GetRaidTargetIndex(unit) ) then
        removeButton:GetNormalTexture():SetDesaturated(true);
        removeButton:Disable();
    else
        removeButton:GetNormalTexture():SetDesaturated(false);
        removeButton:Enable();
    end
end

--Settings stuff
local cachedSettings = {};
local isSettingCached = {};
function CompactRaidFrameManager_GetSetting(settingName)
    if ( not isSettingCached[settingName] ) then
        cachedSettings[settingName] = CompactRaidFrameManager_GetSettingBeforeLoad(settingName);
        isSettingCached[settingName] = true;
    end
    return cachedSettings[settingName];
end

function CompactRaidFrameManager_GetSettingBeforeLoad(settingName)
    if ( settingName == "Managed" ) then
        return true;
    elseif ( settingName == "Locked" ) then
        return true;
    elseif ( settingName == "SortMode" ) then
        return "role";
    elseif ( settingName == "KeepGroupsTogether" ) then
        return false;
    elseif ( settingName == "DisplayPets" ) then
        return false;
    elseif ( settingName == "DisplayMainTankAndAssist" ) then
        return true;
    elseif ( settingName == "IsShown" ) then
        return true;
    elseif ( settingName == "ShowBorders" ) then
        return true;
    elseif ( settingName == "HorizontalGroups" ) then
        return false;
    else
        GMError("Unknown setting "..tostring(settingName));
    end
end

do	--Enclosure to make sure people go through SetSetting
    local function CompactRaidFrameManager_SetManaged(value)
        local container = CompactRaidFrameManager.container;
    end

    local function CompactRaidFrameManager_SetLocked(value)
        local manager = CompactRaidFrameManager;
        if ( value and value ~= "0" ) then
            CompactRaidFrameManagerDisplayFrameLockedModeToggle:SetText(UNLOCK);
            CompactRaidFrameManagerDisplayFrameLockedModeToggle.lockMode = false;
            CompactRaidFrameManager_UpdateContainerLockVisibility(manager);
        else
            CompactRaidFrameManagerDisplayFrameLockedModeToggle:SetText(LOCK);
            CompactRaidFrameManagerDisplayFrameLockedModeToggle.lockMode = true;
            CompactRaidFrameManager_UpdateContainerLockVisibility(manager);
        end
    end

    local function CompactRaidFrameManager_SetSortMode(value)
        local manager = CompactRaidFrameManager;
        if ( value == "group" ) then
            CompactRaidFrameContainer_SetFlowSortFunction(manager.container, CRFSort_Group);
        elseif ( value == "role" ) then
            CompactRaidFrameContainer_SetFlowSortFunction(manager.container, CRFSort_Role);
        elseif ( value == "alphabetical" ) then
            CompactRaidFrameContainer_SetFlowSortFunction(manager.container, CRFSort_Alphabetical);
        else
            CompactRaidFrameManager_SetSetting("SortMode", "role");
            GMError("Unknown sort mode: "..tostring(value));
        end
    end

    local function CompactRaidFrameManager_SetKeepGroupsTogether(value)
        local manager = CompactRaidFrameManager;
        local groupMode;
        if ( not value or value == "0" ) then
            groupMode = "flush";
        else
            groupMode = "discrete";
        end

        CompactRaidFrameContainer_SetGroupMode(manager.container, groupMode);
        CompactRaidFrameManager_UpdateFilterInfo(manager);
    end

    local function CompactRaidFrameManager_SetDisplayPets(value)
        local container = CompactRaidFrameManager.container;
        local displayPets;
        if ( value and value ~= "0" ) then
            displayPets = true;
        end

        CompactRaidFrameContainer_SetDisplayPets(container, displayPets);
    end

    local function CompactRaidFrameManager_SetDisplayMainTankAndAssist(value)
        local container = CompactRaidFrameManager.container;
        local displayFlaggedMembers;
        if ( value and value ~= "0" ) then
            displayFlaggedMembers = true;
        end

        CompactRaidFrameContainer_SetDisplayMainTankAndAssist(container, displayFlaggedMembers);
    end

    local function CompactRaidFrameManager_SetIsShown(value)
        local manager = CompactRaidFrameManager;
        if ( value and value ~= "0" ) then
            manager.container.enabled = true;
            CompactRaidFrameManagerDisplayFrameHiddenModeToggle:SetText(HIDE);
            CompactRaidFrameManagerDisplayFrameHiddenModeToggle.shownMode = false;
        else
            manager.container.enabled = false;
            CompactRaidFrameManagerDisplayFrameHiddenModeToggle:SetText(SHOW);
            CompactRaidFrameManagerDisplayFrameHiddenModeToggle.shownMode = true;
        end
        local testModule = SarychUI and SarychUI.modules and SarychUI.modules.group_frames;
        if testModule and testModule.testCount then
            testModule.testContainerShown = manager.container.enabled;
        end
        CompactRaidFrameManager_UpdateContainerVisibility();
    end

    local function CompactRaidFrameManager_SetBorderShown(value)
        local manager = CompactRaidFrameManager;
        local showBorder;
        if ( value and value ~= "0" ) then
            showBorder = true;
        end
        CUF_SHOW_BORDER = showBorder;
        CompactRaidFrameContainer_SetBorderShown(manager.container, showBorder);
    end

    local function CompactRaidFrameManager_SetHorizontalGroups(value)
        local horizontalGroups;
        if ( value and value ~= "0" ) then
            horizontalGroups = true;
        end
        CUF_HORIZONTAL_GROUPS = horizontalGroups;
    end

    function CompactRaidFrameManager_SetSetting(settingName, value)
        cachedSettings[settingName] = value;
        isSettingCached[settingName] = true;
        --Perform the actual functions
        if ( settingName == "Managed" ) then
            CompactRaidFrameManager_SetManaged(value);
        elseif ( settingName == "Locked" ) then
            CompactRaidFrameManager_SetLocked(value);
        elseif ( settingName == "SortMode" ) then
            CompactRaidFrameManager_SetSortMode(value);
        elseif ( settingName == "KeepGroupsTogether" ) then
            CompactRaidFrameManager_SetKeepGroupsTogether(value);
        elseif ( settingName == "DisplayPets" ) then
            CompactRaidFrameManager_SetDisplayPets(value);
        elseif ( settingName == "DisplayMainTankAndAssist" ) then
            CompactRaidFrameManager_SetDisplayMainTankAndAssist(value);
        elseif ( settingName == "IsShown" ) then
            CompactRaidFrameManager_SetIsShown(value);
        elseif ( settingName == "ShowBorders" ) then
            CompactRaidFrameManager_SetBorderShown(value);
        elseif ( settingName == "HorizontalGroups" ) then
            CompactRaidFrameManager_SetHorizontalGroups(value);
        else
            error("Unknown setting "..tostring(settingName));
        end
    end
end

function CompactRaidFrameManager_UpdateContainerVisibility()
    local manager = CompactRaidFrameManager;
    local _, instanceType = IsInInstance();
    local soloArena = instanceType == "arena" and not SarychUI.Compat.IsInRaid() and GetNumPartyMembers() == 0;
    local testModule = SarychUI and SarychUI.modules and SarychUI.modules.group_frames;
    local testRaid = testModule and testModule.testCount
        and (SarychUI.Compat.IsInRaid() or (CUF_CVar and CUF_CVar:GetCVarBool("useCompactPartyFrames")));
    if ( (testRaid and testModule.testContainerShown ~= false)
        or (not (testModule and testModule.testCount) and not soloArena
            and SarychUI.Compat.GetDisplayedAllyFrames() == "raid" and manager.container.enabled) ) then
        manager.container:Show();
    else
        manager.container:Hide();
    end
end

function CompactRaidFrameManager_AttachPartyFrames(manager)
    PartyMemberFrame1:ClearAllPoints();
    PartyMemberFrame1:SetPoint("TOPLEFT", manager, "TOPRIGHT", 0, -20);
end

function CompactRaidFrameManager_ResetContainerPosition()
    local manager = CompactRaidFrameManager;
    manager.dynamicContainerPosition = true;
    CompactRaidFrameManager_UpdateContainerBounds(manager);
    CompactRaidFrameManager_ResizeFrame_SavePosition(manager);
end

-- Both party styles share one CUF position. DragMode supplies the optional
-- Sarych.EditMode bridge; only the active raid profile persists the result.
local function PlaceGroup(manager, parent, relativePoint, x, y)
    local anchor = manager.containerResizeFrame
    local drag = SarychUI.DragMode
    if drag and drag.RegisterFrame and drag.GetFrameData then
        local id = "groupFrames"
        local data = drag:GetFrameData(id)
        if not data or data.frame ~= anchor then
            drag:RegisterFrame(id, anchor, { onPositionChanged = function()
                manager.dynamicContainerPosition = false
                CompactRaidFrameManager_ResizeFrame_SavePosition(manager)
            end })
            data = drag:GetFrameData(id)
        end
        if data and data.ApplyAnchor then
            return data:ApplyAnchor("TOPLEFT", relativePoint, x, y, parent)
        end
    end
    anchor:ClearAllPoints()
    anchor:SetPoint("TOPLEFT", parent, relativePoint, x, y)
end

function CompactRaidFrameManager_UpdateContainerBounds(self) --Hah, "Bounds" instead of "SizeAndPosition". WHO NEEDS A THESAURUS NOW?!
    self.containerResizeFrame:SetMaxResize(self.containerResizeFrame:GetWidth(), GetScreenHeight() - 90);

    if ( self.dynamicContainerPosition ) then
        --Should be below the TargetFrameSpellBar at its lowest height..
        local top = GetScreenHeight() - 135;
        --Should be just above the FriendsFrameMicroButton.
        local bottom = 330;

        local managerTop = self:GetTop();

        PlaceGroup(self, self, "TOPRIGHT", 0, top - managerTop)
        self.containerResizeFrame:SetHeight(top - bottom);

        CompactRaidFrameManager_ResizeFrame_UpdateContainerSize(self);
    end
end

function CompactRaidFrameManager_UpdateContainerLockVisibility(self)
    local groupModule = SarychUI.modules and SarychUI.modules.group_frames;
    if ( (not SarychUI.Compat.GetDisplayedAllyFrames() and not (groupModule and groupModule.testCount)) or not CompactRaidFrameManagerDisplayFrameLockedModeToggle.lockMode ) then
        CompactRaidFrameManager_LockContainer(self);
    else
        CompactRaidFrameManager_UnlockContainer(self);
    end
end

function CompactRaidFrameManager_LockContainer(self)
    self.containerResizeFrame.controls:Hide()
    CompactRaidFrameManager_ResizeFrame_OnDragStop(self, true)
end

function CompactRaidFrameManager_UnlockContainer(self)
    self.containerResizeFrame.controls:Show()
end

--ResizeFrame related functions
function CompactRaidFrameManager_ResizeFrame_Reanchor(manager)
    manager.container:SetPoint("TOPLEFT", manager.containerResizeFrame, "TOPLEFT", RESIZE_HORIZONTAL_OUTSETS, -RESIZE_VERTICAL_OUTSETS);
end

function CompactRaidFrameManager_EndEdit()
    local button = CompactRaidFrameManagerDisplayFrameLockedModeToggle
    if not button or not button.lockMode then return end
    CompactRaidFrameManager_SetSetting("Locked", true)
end

-- Only track the cursor while a handle is held. Do not start a native
-- move on the protected anchor that would need stopping during lockdown.
local function UpdateDrag(controls)
    local manager = controls:GetParent():GetParent()
    local drag = manager.groupDrag
    if not drag or InCombatLockdown() then return end
    -- MouseUp can be lost when the cursor leaves the handle. Commit only
    -- the last position sampled while the left button was held.
    if not IsMouseButtonDown("LeftButton") then
        CompactRaidFrameManager_ResizeFrame_OnDragStop(manager)
        return
    end
    local x, y = GetCursorPosition()
    if drag.x == x and drag.y == y then return end
    drag.x, drag.y = x, y
    local anchor = manager.containerResizeFrame
    local scale = anchor:GetEffectiveScale()
    manager.dynamicContainerPosition = false
    drag.changed = true
    if drag.resize then
        local height = drag.height - (y - drag.startY) / scale
        anchor:SetHeight(max(MINIMUM_RAID_CONTAINER_HEIGHT + 2 * RESIZE_VERTICAL_OUTSETS + 1,
            min(height, drag.top, GetScreenHeight() - 90)))
        CompactRaidFrameManager_ResizeFrame_UpdateContainerSize(manager)
    else
        PlaceGroup(manager, UIParent, "BOTTOMLEFT", drag.left + (x - drag.startX) / scale,
            drag.top + (y - drag.startY) / scale)
    end
end

local function BeginDrag(manager, resize)
    local anchor = manager.containerResizeFrame
    if InCombatLockdown() or manager.groupDrag or not anchor.controls:IsShown() then return end
    local x, y = GetCursorPosition()
    manager.groupDrag = { resize=resize, startX=x, startY=y, x=x, y=y,
        left=anchor:GetLeft(), top=anchor:GetTop(), height=anchor:GetHeight() }
    anchor.controls:SetScript("OnUpdate", UpdateDrag)
end

function CompactRaidFrameManager_ResizeFrame_OnDragStart(manager)
    BeginDrag(manager, false)
end

function CompactRaidFrameManager_ResizeFrame_OnResizeStart(manager)
    BeginDrag(manager, true)
end

function CompactRaidFrameManager_ResizeFrame_OnDragStop(manager, interrupted)
    local drag = manager.groupDrag
    if not drag then return end
    local controls = manager.containerResizeFrame.controls
    controls:SetScript("OnUpdate", nil)
    manager.groupDrag = nil
    if not drag.changed then return end
    if not interrupted and not InCombatLockdown() then
        CompactRaidFrameManager_ResizeFrame_CheckMagnetism(manager)
    end
    CompactRaidFrameManager_ResizeFrame_SavePosition(manager)
end

CompactRaidFrameManager_ResizeFrame_OnResizeStop = CompactRaidFrameManager_ResizeFrame_OnDragStop

function CompactRaidFrameManager_ResizeFrame_UpdateContainerSize(manager)
    --If we're flow style, we want to make sure we exactly fit N frames.
    local keepGroupsTogether = CompactRaidFrameManager_GetSetting("KeepGroupsTogether");
    if ( keepGroupsTogether ~= "1" ) then
        local unitFrameHeight = DefaultCompactUnitFrameSetupOptions.height;
        local resizerHeight = manager.containerResizeFrame:GetHeight() - RESIZE_VERTICAL_OUTSETS * 2;
        local newHeight = unitFrameHeight * floor(resizerHeight / unitFrameHeight);
        manager.container:SetHeight(newHeight);
    else
        manager.container:SetHeight(manager.containerResizeFrame:GetHeight() - RESIZE_VERTICAL_OUTSETS * 2);
    end
end

function CompactRaidFrameManager_UpdateMagnetismToggle(self)
    local db = SarychUI.db and SarychUI.db.profile.modules.group_frames;
    self:SetChecked(db and db.snapToPanel == true or false);
    self.text:SetText(SarychUI:T("ui.group_frames.snap_to_panel"));
end

function CompactRaidFrameManager_MagnetismToggle_OnClick(self)
    local db = SarychUI.db and SarychUI.db.profile.modules.group_frames;
    if not db then return end
    db.snapToPanel = self:GetChecked() and true or false;
    local module = SarychUI.modules and SarychUI.modules.group_frames;
    if module and module.RefreshPresetButtons then module:RefreshPresetButtons() end
end

local MAGNETIC_FIELD_RANGE = 30;
function CompactRaidFrameManager_ResizeFrame_CheckMagnetism(manager)
    local db = SarychUI.db and SarychUI.db.profile.modules.group_frames;
    if not db or db.snapToPanel ~= true then return end
    if ( abs(manager.containerResizeFrame:GetLeft() - manager:GetRight()) < MAGNETIC_FIELD_RANGE and
        manager.containerResizeFrame:GetTop() > manager:GetBottom() and manager.containerResizeFrame:GetBottom() < manager:GetTop() ) then
        PlaceGroup(manager, manager, "TOPRIGHT", 0, manager.containerResizeFrame:GetTop() - manager:GetTop())
    end
end

function CompactRaidFrameManager_ResizeFrame_SavePosition(manager)
    if ( manager.dynamicContainerPosition ) then
        SetRaidProfileSavedPosition(GetActiveRaidProfile(), true);
        local module = SarychUI and SarychUI.modules and SarychUI.modules.group_frames
        if module and module.RefreshPresetButtons then module:RefreshPresetButtons() end
        return;
    end

    --The stuff we're actually saving
    local topPoint, topOffset;
    local bottomPoint, bottomOffset;
    local leftPoint, leftOffset;

    local screenHeight = GetScreenHeight();
    local top = manager.containerResizeFrame:GetTop();
    if ( top > screenHeight / 2 ) then
        topPoint = "TOP";
        topOffset = screenHeight - top;
    else
        topPoint = "BOTTOM";
        topOffset = top;
    end

    local bottom = manager.containerResizeFrame:GetBottom();
    if ( bottom > screenHeight / 2 ) then
        bottomPoint = "TOP";
        bottomOffset = screenHeight - bottom;
    else
        bottomPoint = "BOTTOM";
        bottomOffset = bottom;
    end

    local isAttached = (select(2, manager.containerResizeFrame:GetPoint(1)) == manager);
    if ( isAttached ) then
        leftPoint = "ATTACHED";
        leftOffset = 0;
    else
        local screenWidth = GetScreenWidth();
        local left = manager.containerResizeFrame:GetLeft();
        if ( left > screenWidth / 2 ) then
            leftPoint = "RIGHT";
            leftOffset = screenWidth - left;
        else
            leftPoint = "LEFT";
            leftOffset = left;
        end
    end

    SetRaidProfileSavedPosition(GetActiveRaidProfile(), false, topPoint, topOffset, bottomPoint, bottomOffset, leftPoint, leftOffset);
    if InCombatLockdown() then
        manager.pendingPositionRefresh = true
        manager:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local module = SarychUI and SarychUI.modules and SarychUI.modules.group_frames
    if module and module.RefreshPresetButtons then module:RefreshPresetButtons() end
end

function CompactRaidFrameManager_ResizeFrame_LoadPosition(manager)
    if manager.groupDrag then return end
    local dynamic, topPoint, topOffset, bottomPoint, bottomOffset, leftPoint, leftOffset = GetRaidProfileSavedPosition(GetActiveRaidProfile());
    if ( dynamic ) then	--We are automatically placed.
        manager.dynamicContainerPosition = true;
        CompactRaidFrameManager_UpdateContainerBounds(manager);
        return;
    else
        manager.dynamicContainerPosition = false;
    end


    local top;
    if ( topPoint == "TOP" ) then
        top = GetScreenHeight() - topOffset;
    else
        top = topOffset;
    end

    local bottom;
    if ( bottomPoint == "TOP" ) then
        bottom = GetScreenHeight() - bottomOffset;
    else
        bottom = bottomOffset
    end

    local height = top - bottom;
    height = max(height, MINIMUM_RAID_CONTAINER_HEIGHT);
    top = max(top, height);

    manager.containerResizeFrame:SetHeight(height);

    if ( leftPoint == "ATTACHED" ) then
        PlaceGroup(manager, manager, "TOPRIGHT", 0, top - manager:GetTop())
    else
        local left;
        if ( leftPoint == "RIGHT" ) then
            left = GetScreenWidth() - leftOffset;
        else
            left = leftOffset;
        end

        PlaceGroup(manager, UIParent, "BOTTOMLEFT", left, top)
    end

    CompactRaidFrameManager_ResizeFrame_UpdateContainerSize(manager);
end
-------------Utility functions-------------
--Functions used for sorting and such
function CRFSort_Group(token1, token2)
    if ( SarychUI.Compat.IsInRaid() ) then
        local id1 = tonumber(string.sub(token1, 5));
        local id2 = tonumber(string.sub(token2, 5));

        if ( not id1 or not id2 ) then
            return id1;
        end
        local _, _, subgroup1 = GetRaidRosterInfo(id1);
        local _, _, subgroup2 = GetRaidRosterInfo(id2);

        if ( subgroup1 and subgroup2 and subgroup1 ~= subgroup2 ) then
            return subgroup1 < subgroup2;
        end

        --Fallthrough: Sort by order in Raid window.
        return id1 < id2;
    else
        if ( token1 == "player" ) then
            return true;
        elseif ( token2 == "player" ) then
            return false;
        else
            return token1 < token2;	--String compare is OK since we don't go above 1 digit for party.
        end
    end
end

local roleValues = { MAINTANK = 1, MAINASSIST = 2, TANK = 3, HEALER = 4, DAMAGER = 5, NONE = 6 };
function CRFSort_Role(token1, token2)
    local id1, id2 = UnitInRaid(token1), UnitInRaid(token2);
    local role1, role2;
    if ( id1 ) then
        role1 = select(10, GetRaidRosterInfo(id1));
    end
    if ( id2 ) then
        role2 = select(10, GetRaidRosterInfo(id2));
    end

    role1 = role1 or SarychUI.Compat.UnitGroupRoles(token1);
    role2 = role2 or SarychUI.Compat.UnitGroupRoles(token2);

    local value1, value2 = roleValues[role1], roleValues[role2];
    if ( value1 ~= value2 ) then
        return value1 < value2;
    end

    --Fallthrough: Sort alphabetically.
    return CRFSort_Alphabetical(token1, token2);
end

function CRFSort_Alphabetical(token1, token2)
    local name1, name2 = UnitName(token1), UnitName(token2);
    if ( name1 and name2 ) then
        return name1 < name2;
    elseif ( name1 or name2 ) then
        return name1;
    end

    --Fallthrough: Alphabetic order of tokens (just here to make comparisons well-ordered)
    return token1 < token2;
end
--Functions used for filtering
local filterOptions = {
    [1] = true,
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [6] = false,
    [7] = false,
    [8] = false,
    displayRoleNONE = true;
    displayRoleTANK = true;
    displayRoleHEALER = true;
    displayRoleDAMAGER = true;
}

function CRF_SetFilterRole(role, show)
    filterOptions["displayRole"..role] = show;
end

function CRF_GetFilterRole(role)
    return filterOptions["displayRole"..role];
end

function CRF_SetFilterGroup(group, show)
    assert(type(group) == "number");
    filterOptions[group] = show;
    local db = SarychUI.db and SarychUI.db.profile.modules.group_frames;
    if db then
        db.groupVisibility = db.groupVisibility or {};
        db.groupVisibility[group] = show;
    end
end

function CRF_GetFilterGroup(group)
    assert(type(group) == "number");
    local db = SarychUI.db and SarychUI.db.profile.modules.group_frames;
    if db and db.groupVisibility and db.groupVisibility[group] ~= nil then
        return db.groupVisibility[group];
    end
    return filterOptions[group];
end

function CRFFlowFilterFunc(token)
    if ( not UnitExists(token) ) then
        return false;
    end

    if ( not SarychUI.Compat.IsInRaid() ) then	--We don't filter unless we're in a raid.
        return true;
    end

    local role = SarychUI.Compat.UnitGroupRoles(token);
    if ( not filterOptions["displayRole"..role] ) then
        return false;
    end

    local raidID = UnitInRaid(token);

    if ( raidID ) then
        local name, rank, subgroup, level, class, fileName, zone, online, isDead, raidRole, isML = GetRaidRosterInfo(raidID + 1);
        if ( not CRF_GetFilterGroup(subgroup) ) then
            return false;
        end

        local showingMTandMA = CompactRaidFrameManager_GetSetting("DisplayMainTankAndAssist");
        if ( raidRole and (showingMTandMA and showingMTandMA ~= "0") ) then	--If this character is already displayed as a Main Tank/Main Assist, we don't want to show them a second time
            return false;
        end
    end

    return true;
end

function CRFGroupFilterFunc(groupNum)
    return CRF_GetFilterGroup(groupNum);
end
--Counting functions
RaidInfoCounts = {
    aliveRoleTANK 		= 0,
    totalRoleTANK		= 0,
    aliveRoleHEALER		= 0,
    totalRoleHEALER		= 0,
    aliveRoleDAMAGER	= 0,
    totalRoleDAMAGER	= 0,
    aliveRoleNONE		= 0,
    totalRoleNONE		= 0,
    totalCount			= 0,
    totalAlive			= 0,
}

local function CRF_ResetCountedStuff()
    for key, val in pairs(RaidInfoCounts) do
        RaidInfoCounts[key] = 0;
    end
end

function CRF_CountStuff()
    CRF_ResetCountedStuff();
    if ( SarychUI.Compat.IsInRaid() ) then
        for i=1, SarychUI.Compat.GetNumGroupMembers() do
            local name, rank, subgroup, level, class, fileName, zone, online, isDead, role, isML = GetRaidRosterInfo(i);  --Weird that we have 2 role return values, but... oh well
            local assignedRole = SarychUI.Compat.UnitGroupRoles("raid"..i)
            if ( rank ) then
                CRF_AddToCount(isDead, assignedRole);
            end
        end
    else
        CRF_AddToCount(UnitIsDeadOrGhost("player"), SarychUI.Compat.UnitGroupRoles("player"));
        for i=1, SarychUI.Compat.GetNumSubgroupMembers() do
            local unit = "party"..i;
            CRF_AddToCount(UnitIsDeadOrGhost(unit), SarychUI.Compat.UnitGroupRoles(unit));
        end
    end
end

function CRF_AddToCount(isDead, assignedRole)
    RaidInfoCounts.totalCount = RaidInfoCounts.totalCount + 1;
    RaidInfoCounts["totalRole"..assignedRole] = RaidInfoCounts["totalRole"..assignedRole] + 1;
    if ( not isDead ) then
        RaidInfoCounts.totalAlive = RaidInfoCounts.totalAlive + 1;
        RaidInfoCounts["aliveRole"..assignedRole] = RaidInfoCounts["aliveRole"..assignedRole] + 1;
    end
end
