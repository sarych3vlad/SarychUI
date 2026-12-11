-- Section switches suppress effective settings without rewriting saved choices.
local module = SarychUI.modules.mainmenubar

-- Layouts supply controls; this is the only place that assembles their pages.
-- Keep profile keys and native callbacks independent of the presentation.
local settingsCapabilities = {
    classic = { auxiliary = false, textures = true },
    bfa = { auxiliary = true, textures = true },
    dragon = { auxiliary = true, spacing = true },
    free = { auxiliary = true, textures = true, freePanels = true },
}

function module:GetPanelSettingsCapabilities(layout)
    return settingsCapabilities[layout] or settingsCapabilities.classic
end

function module:ComposePanelSettingsPage(page, spec)
    local enabled = page.args and page.args.enabled
    local settings, visibility = spec.settings or {}, spec.visibility or {}
    local titles = {
        panelBox = "ui.action_bars.rows", growthBox = "ui.text_d6f132e5",
        spacingBox = "ui.action_bars.button_spacing", bagOptions = "ui.action_bars.bag_contents",
        scaleBox = "ui.scale_e037e967", visibilityBox = spec.flat and "Видимость" or "Управление видимостью",
        experienceBox = "Видимость", reputationBox = "Видимость",
        sidePanelsBox = "Видимость",
    }
    for _, blocks in ipairs({settings, visibility}) do
        for key, block in pairs(blocks) do
            if titles[key] then block.name = titles[key] end
        end
    end
    page.args = { enabled = enabled }
    page.childGroups = "tab"
    if spec.flat then
        page.childGroups = nil
        for key, block in pairs(settings) do page.args[key] = block end
        for key, block in pairs(visibility) do page.args[key] = block end
    else
        if next(settings) then
            page.args.settings = {type="group", name="ui.settings_985b5e0f", order=2, args=settings}
        end
        if next(visibility) then
            page.args.visibility = {type="group", name="ui.action_bars.scale_visibility", order=3, args=visibility}
        end
    end
    if spec.appearance then
        local box = spec.appearance
        box.name = "ui.action_bars.appearance_type"
        if spec.micro then
            box.suiHeaderTextColor = spec.flat and "title" or "text"
            local control = box.args.microMenuStyle
            control.name = ""
            control.values = {__order={"classic", "dragonflight"},
                classic="|cffffd700" .. SarychUI:T("ui.action_bars.blizzard_interface") .. "|r",
                dragonflight="Dragonflight"}
        end
        if spec.flat then
            page.args.appearanceBox = box
        else
            page.args.appearance = {type="group", name="Внешний вид", order=1, args={appearanceBox=box}}
        end
    end
    return page
end

function module:ComposeFpsSettingsPage(page, extras)
    extras = extras or {}
    local controls = page.args.fpsBox.args
    controls.fpsScale.name = "ui.scale_e037e967"
    local blocks = {
        visibilityBox = {type="group", inline=true, order=10, args={enableAltFPS=controls.enableAltFPS}},
        scaleBox = {type="group", inline=true, order=20,
            args={scaleEnabled=extras.scaleEnabled, fpsScale=controls.fpsScale}},
        positionBox = {type="group", name="ui.position_a70a9ff4", inline=true, order=30,
            args={fpsExtraOffsetX=controls.fpsExtraOffsetX, fpsExtraOffsetY=controls.fpsExtraOffsetY}},
        move = extras.move,
    }
    if not extras.move then
        blocks.move = {type="execute", name="Свободное перемещение", order=40, width="full",
            disabled=function() return InCombatLockdown() or not controls.enableAltFPS.get() end,
            func=function() self:ToggleFpsMover() end,
            suiResetDefaults=function() self:ResetFpsPosition() end}
    end
    return self:ComposePanelSettingsPage(page, {settings=blocks, flat=true})
end

function module:GetPanelSettingsOptions(existing, layout)
    local capabilities = self:GetPanelSettingsCapabilities(layout)
    local pages = existing
    if capabilities.freePanels then
        pages = self:GetFreePanelOptions(existing)
    else
        for key, page in pairs(pages) do
            if key == "fps" then
                self:ComposeFpsSettingsPage(page)
            else
                local args = page.args
                local settings, visibility, appearance = {}, {}, nil
                local flat = key == "pages" or key == "textures" or key == "layout" or layout == "classic"
                    or key == "sidePanels" or key == "experience" or key == "reputation"
                if key == "bags" or key == "microMenu" then
                    local source = args.settings and args.settings.args or args
                    local positioning = args.layout and args.layout.args
                    local box = source[key == "bags" and "bagBox" or "microBox"]
                    if key == "bags" then
                        settings.bagOptions = {type="group", inline=true, order=5, args={
                            hide_keyring_button=source.keyringBox.args.hide_keyring_button,
                            backpackOnly=box and box.args.backpackOnly,
                        }}
                        if box then box.args.backpackOnly = nil end
                    else
                        appearance = source.microMenuStyleBox
                    end
                    if box then visibility.visibilityBox = box; box.order = 50 end
                    if positioning then
                        settings.positionBox = positioning.positionBox
                        visibility.scaleBox = positioning.scaleBox
                        if positioning.backpackScaleBox then
                            for name, control in pairs(positioning.backpackScaleBox.args) do
                                control.order = name == "backpackScaleEnabled" and 30 or 31
                                visibility.scaleBox.args[name] = control
                            end
                        end
                    end
                else
                    for name, control in pairs(args) do
                        if name ~= "enabled" then settings[name] = control end
                    end
                end
                self:ComposePanelSettingsPage(page, {settings=settings, visibility=visibility,
                    appearance=appearance, micro=key == "microMenu", flat=flat})
            end
        end
    end
    -- The same order and labels apply to every layout; unsupported sections are absent.
    local order = {textures=1, layout=2, sidePanels=6, stance=13, pet=14, pages=15,
        bags=16, microMenu=17, experience=18, reputation=19, fps=20}
    for number=1,10 do order["bar" .. number] = number + 2 end
    for key, page in pairs(pages) do
        if order[key] then page.order = order[key] end
    end
    if pages.sidePanels then
        pages.sidePanels.name = "ui.action_bars.side_panels"
        pages.sidePanels.args.position = {type="group", name="Расположение", inline=true, suiTwoCol=true, order=1, args={
            enabled = {type="toggle", name="ui.action_bars.change_y", width="full", suiFullRow=true, order=1,
                disabled=function() return InCombatLockdown() or SarychUI.ActionBars:VehicleLayoutBlocked() end,
                get=function() return self:GetAppearanceSetting("sidePanelsOffsetEnabled", true) end,
                set=function(_, value)
                    SarychUI.db.profile.modules.mainmenubar.sidePanelsOffsetEnabled = value
                    local style = SarychUI.ActionBars:GetActiveStyle(self)
                    if style and style.runtime then style.runtime:ApplyLayout() end
                    if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange()
                    elseif SarychUI.RefreshConfig then SarychUI:RefreshConfig() end
                end},
            offsetY = {type="range", name="Смещение по Y", order=2,
                hidden=function() return not self:GetAppearanceSetting("sidePanelsOffsetEnabled", true) end,
                min=-100, max=100, step=1,
                desc="ui.action_bars.offset_note",
                disabled=function() return InCombatLockdown() or SarychUI.ActionBars:VehicleLayoutBlocked() end,
                get=function() return math.max(-100, math.min(100, tonumber(self:GetAppearanceSetting("sidePanelsOffsetY", 50)) or 0)) end,
                set=function(_, value)
                    SarychUI.db.profile.modules.mainmenubar.sidePanelsOffsetY = value
                    local style = SarychUI.ActionBars:GetActiveStyle(self)
                    if style and style.runtime then style.runtime:ApplyLayout() end
                end},
            reset = {type="execute", name="По умолчанию", suiTrailingFit=true, order=3,
                hidden=function() return not self:GetAppearanceSetting("sidePanelsOffsetEnabled", true) end,
                disabled=function() return InCombatLockdown() or SarychUI.ActionBars:VehicleLayoutBlocked() end,
                func=function()
                    SarychUI.db.profile.modules.mainmenubar.sidePanelsOffsetY = 0
                    local style = SarychUI.ActionBars:GetActiveStyle(self)
                    if style and style.runtime then style.runtime:ApplyLayout() end
                    if SarychUI.NotifySarychUIOptionsChange then SarychUI:NotifySarychUIOptionsChange()
                    elseif SarychUI.RefreshConfig then SarychUI:RefreshConfig() end
                end},
        }}
    end
    return pages
end

local sections = {
    layout = { dragonSpacing = 6 },
    textures = {
        hideGryphons = false, hideActionBarBackgrounds = false,
        hideSecondaryPanelsBackgrounds = false, hideMaxLevelBar = false,
        hideExperienceOverlayTextures = false, hideReputationOverlayTextures = false,
        hideExhaustionTick = false,
        hideBagMicroMenuBackground = false,
    },
    microMenu = {
        microMenuStyle = "classic", microMenuHideGreenLatency = false,
        microMenuShown = true, microMenuAlphaEnabled = false, microMenuShowOnMouseover = false, microMenuShowOnAlt = false,
        microMenuScaleEnabled = false,
    },
    bags = {
        hideKeyringButton = false, bagsShown = true, bagAlphaEnabled = false,
        bagShowOnMouseover = false, bagShowOnAlt = false, backpackOnly = false, backpackScaleEnabled = false,
        bagGroupScaleEnabled = false,
    },
    pages = {
        hidePageButtons = false, hidePageNumbers = false, showPageNumbersInCombat = false,
        showPageNumbersOnAlt = false, pageNumbersFadeAfterCombat = false,
    },
    reputation = {
        hideReputationBar = false, showReputationBarOnAlt = false, showReputationBarOnGain = false,
    },
    experience = {
        hideExperienceBar = false, showExperienceBarOnAlt = false, showExperienceBarOnGain = false,
    },
    sidePanels = { sidePanelsOffsetEnabled = false, sidePanelsOffsetY = 0, hideSidePanels = false, showSidePanelsOnAlt = false, sidePanelsShowOnMouseover = false },
    fps = { enableAltFPS = 0 }, -- The saved value remains in the legacy tools profile.
}
-- Classic keeps the native button chains. These controls belong only to the
-- other bar types; retain their saved values for switching back to those types.
local classicAuxiliaryDefaults = {
    microMenuShown = true, microMenuAlphaEnabled = false, microMenuShowOnMouseover = false, microMenuShowOnAlt = false,
    bagsShown = true, bagAlphaEnabled = false, bagShowOnMouseover = false, bagShowOnAlt = false,
    backpackOnly = false, backpackScaleEnabled = false,
}
local settingSections = {}
for section, settings in pairs(sections) do
    for key in pairs(settings) do settingSections[key] = section end
end

local function DB()
    local profile = SarychUI.db and SarychUI.db.profile
    return profile and profile.modules and profile.modules.mainmenubar
end

function module:IsAppearanceSectionEnabled(section, db)
    if section == "sidePanels" then return self:IsNativeActionBarEnabled(3) end
    db = db or DB()
    local flags = db and db.appearanceSections
    -- Preserve previously disabled page controls until the combined switch is used.
    if section == "pages" and flags and flags.pages == nil then
        return flags.pageButtons ~= false and flags.pageNumbers ~= false
    end
    return not (flags and flags[section] == false)
end

function module:ResolveAppearanceSetting(key, value, db, preview)
    -- Retired show/hide selectors must not leave native groups invisibly disabled.
    -- Opacity and the separate bar-visibility service now own their visibility.
    if key == "bagsShown" or key == "microMenuShown" then return true end
    db = db or DB()
    local style = (not preview and self._bootBarStyle) or (db and db.barStyle) or "classic"
    local adapter = self.barStyles and self.barStyles[style]
    if adapter and adapter.appearanceDefaults and adapter.appearanceDefaults[key] ~= nil then
        return adapter.appearanceDefaults[key]
    end
    if style == "classic" and classicAuxiliaryDefaults[key] ~= nil then
        return classicAuxiliaryDefaults[key]
    end
    local section = settingSections[key]
    if section and not self:IsAppearanceSectionEnabled(section, db) then
        return sections[section][key]
    end
    return value
end

function module:GetAppearanceSetting(key, default)
    local db = DB()
    local value = db and db[key]
    if value == nil then value = default end
    return self:ResolveAppearanceSetting(key, value, db)
end

function module:SetAppearanceSectionEnabled(section, enabled, keepPositionEditor)
    if not sections[section] or InCombatLockdown() then return false end
    local db = DB()
    if not db then return false end
    if section == "sidePanels" then
        self:SetNativeActionBarEnabled(3, enabled)
    else
        db.appearanceSections = db.appearanceSections or {}
        db.appearanceSections[section] = enabled == true
    end

    if self.StopAppearanceSectionAnimation then self:StopAppearanceSectionAnimation(section) end
    if section == "layout" then
        local style = SarychUI.ActionBars and SarychUI.ActionBars:GetActiveStyle(self)
        if style and style.runtime then style.runtime:ApplyLayout() end
    elseif section == "pages" then
        if MainMenuBarPageNumber and UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(MainMenuBarPageNumber) end
        if SarychUI.CombatAnimations then SarychUI.CombatAnimations:ResetAnimationFlag("pageNumbers") end
        self:UpdatePageNumbers()
        self:ApplyPageButtonsSettings()
    elseif section == "textures" then
        self:RefreshVisualImprovements()
    elseif section == "fps" then
        self:ApplyAltFPS()
    elseif section == "sidePanels" then
        if self.ResetSidePanelAnimation then self:ResetSidePanelAnimation() end
        self:UpdateSidePanels()
        local style = SarychUI.ActionBars and SarychUI.ActionBars:GetActiveStyle(self)
        if style and style.runtime then style.runtime:ApplyLayout() end
    elseif section == "experience" then
        self:ApplyExperienceBarSettings()
        self:UpdateBarsLayout("experience section")
    elseif section == "reputation" then
        self:ApplyReputationBarSettings()
        self:UpdateBarsLayout("reputation section")
    else
        self:ApplyAppearanceSettings()
        self:ApplyBarVisibilitySettings()
    end
    -- In the free layout these sections are complete, independently movable
    -- panels. Their master hides the holder, keeping its saved settings intact.
    local free = self.FreeStyle
    if free and free.active and (section == "pages" or section == "experience"
        or section == "reputation" or section == "fps") then
        if free.editing and not keepPositionEditor then SarychUI.DragMode:EndGroupEdit() end
        free:Layout()
    end
    return true
end
