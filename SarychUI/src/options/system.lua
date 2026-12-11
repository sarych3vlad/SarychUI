-- System settings use the shared section headers, notes and footer. Diagnostics
-- are evaluated only when their tab is rendered, never while building this tree.
local SUI = SarychUI
-- Same atlas crop and20px size as aura/cooldown tracking headings.
local MODE_ICON = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
local QUESTION = [[ |TInterface\TutorialFrame\UI-TutorialFrame-QuestCursor:36:36:0:0|t]]

local function Text(key, fallback)
    return function() return SUI.L[key] or SUI:T(fallback) end
end

local function Settings()
    local profile = SUI.db.profile
    profile.system = profile.system or {}
    return profile.system
end

local function AwesomeDetected()
    local provider = SUI.NameplateProvider
    return provider and provider:IsAvailable() or false
end

local function ExtendedModeState() return SUI.ClientMode:GetState() end
local function ModeStatus() return SUI.ClientMode:GetStatusText() end
local function ModeDescription()
    local keys = {"ui.system.extended.active_help", "ui.system.extended.available_help", "ui.system.extended.unavailable_help"}
    return SUI:T(keys[ExtendedModeState()]) .. QUESTION
end

local function Note(name, order, question)
    return {
        type = "description", order = order, width = "full",
        name = function()
            local text = type(name) == "function" and name() or SUI:T(name)
            return text .. (question and QUESTION or "")
        end,
        suiInformationNote = true, suiInformationNoteIcon = not question,
        -- Localized prefixes carry their own gold markup; the remaining text
        -- uses the same dim color and opacity as Blizzard quick-settings notes.
        suiNoteColor = "textDim", suiNoteTextAlpha = 0.7,
    }
end

local function Block(name, order, toggle, args, borderless)
    toggle.type, toggle.name, toggle.order = "toggle", "ui.enable_a54eaf37", 0
    args = args or {}
    args.enabled = toggle
    for _, child in pairs(args) do
        if child.type == "description" and child.suiInformationNote then
            child.disabled = function()
                local value = toggle.get()
                return value == false or value == 0 or (toggle.disabled and toggle.disabled()) or false
            end
        end
    end
    return {
        type = "group", name = name, order = order, inline = true,
        suiTitleAccent = true, suiHeaderToggleKey = "enabled",
        suiBorderless = borderless, args = args,
    }
end

-- One untitled border encloses the existing heading, toggle and its notes.
local function Framed(block)
    return {
        type = "group", name = "", order = block.order, inline = true,
        args = { content = block },
    }
end

function SUI:BuildSystemOptions()
    local keybind = Block(Text("Options_Keybind_Group"), 1, {
        get = function()
            local db = Settings()
            return db.optionsKeybindEnabled == true or db.optionsKeybindEnabled == 1
        end,
        set = function(_, value)
            Settings().optionsKeybindEnabled = value and true or false
            SUI:ApplyOptionsKeybinding()
        end,
    }, {
        key = {
            type = "keybinding", name = Text("Options_Keybind_Key"),
            desc = Text("Options_Keybind_Desc"), order = 1, width = "full",
            suiFadeDisabledRow = true,
            disabled = function()
                local db = Settings()
                return db.optionsKeybindEnabled ~= true and db.optionsKeybindEnabled ~= 1
            end,
            get = function() return Settings().optionsKeybind end,
            set = function(_, value)
                Settings().optionsKeybind = value or ""
                SUI:ApplyOptionsKeybinding()
            end,
        },
    })

    local combat = Block(Text("Options_InCombat_Group", "ui.options_e079664747"), 2, {
        desc = Text("Options_InCombat_Desc", "ui.options_817e2d8feb"),
        get = function()
            if SUI.AllowOptionsInCombat then return SUI:AllowOptionsInCombat() end
            local value = Settings().allowOptionsInCombat
            return value == true or value == 1
        end,
        set = function(_, value) Settings().allowOptionsInCombat = value and true or false end,
    }, { note = Note(Text("Options_InCombat_Note", "ui.options_c1016ef34b"), 1) }, true)

    local awesome = Block(function() return MODE_ICON .. SUI:T("ui.system.extended.title") end, 3, {
        desc = "ui.system.extended.description",
        disabled = function() return not AwesomeDetected() end,
        get = function() return ExtendedModeState() == 1 end,
        set = function(_, value)
            if not AwesomeDetected() then return end
            local db = SUI.db.profile.modules.plates_auras
            local previous = db.useAwesomeWotlk and true or false
            value = value and true or false
            if previous == value then return end
            db.useAwesomeWotlk = value
            local interfaceStyle = SUI.extensions and SUI.extensions.interface_style
            if interfaceStyle and interfaceStyle.ApplySystemMedia then interfaceStyle:ApplySystemMedia() end
            SUI:ShowReloadPopup(SUI:T("ui.options_63eefdecf4"), function()
                db.useAwesomeWotlk = previous
                if interfaceStyle and interfaceStyle.ApplySystemMedia then interfaceStyle:ApplySystemMedia() end
                local owner = SUI:GetModule("plates_auras")
                if owner and owner.ApplySettings then owner:ApplySettings() end
                local core = SUI._activeOptionsCore or SUI.OptionsCore
                if core and core.Refresh then core:Refresh() end
            end)
        end,
    }, {
        apiStatus = { type = "description", order = 1, width = "full", name = ModeStatus },
        modeDescription = { type = "description", order = 2, width = "full", name = ModeDescription },

    }, true)

    awesome.desc = "ui.system.extended.description"
    awesome.suiHeaderNote = "ui.system.extended.performance"

    local awesomeBox = Framed(awesome)
    awesomeBox.suiPanelTexture = [[Interface\GLUES\CharacterSelect\Glues-CharacterSelect-Highlight]]
    -- Sample only the gradient interior, excluding painted black padding and edge lines.
    awesomeBox.suiPanelDesaturated = function() return not AwesomeDetected() end
    awesomeBox.suiPanelTexCoord = {2.5 / 256, 248.5 / 256, 10.5 / 64, 54.5 / 64}

    local debug = Block(Text("Lockdown_Debug_Group", "ui.options_1440a9e1cf"), 1, {
        desc = Text("Lockdown_Debug_Desc", "ui.options_11f75c40e1"),
        get = function()
            if SUI.IsLockdownErrorSearchEnabled then return SUI:IsLockdownErrorSearchEnabled() end
            local value = Settings().lockdownErrorSearch
            return value == true or value == 1
        end,
        set = function(_, value)
            if SUI.SetLockdownErrorSearchEnabled then SUI:SetLockdownErrorSearchEnabled(value)
            else Settings().lockdownErrorSearch = value and true or false end
        end,
    }, { note = Note(Text("Lockdown_Debug_Note", "ui.options_4e476f60d3"), 1) }, true)

    return {
        type = "group", name = Text("System", "ui.options_3ac98f278c"), order = 4,
        childGroups = "tab", args = {
            general = {
                type = "group", name = "ui.main_11355a29", order = 1,
                args = { optionsKeybindBox = keybind, combatOpenBox = Framed(combat), useAwesomeWotlk = awesomeBox },
            },
            debug = {
                type = "group", name = "ui.system.debug", order = 2,
                args = {
                    lockdownDebugBox = Framed(debug),
                    dllStatus = {
                        type = "description", order = 100, width = "full",
                        suiStickyBottom = true, suiBorderless = true,
                        name = function()
                            local compat = SUI.Compatibility
                            return compat and compat:GetDllStatusBlock() or SUI:T("ui.options_49222e8642")
                        end,
                    },
                },
            },
        },
    }
end
