do

-- SarychUI English Localization (enUS) - default / fallback pack



local L = {
	["ui.personal_resources.auras_alignment"] = "Aura alignment",
	["ui.personal_resources.auras_flash"] = "Blizzard-style flashing",
	["ui.personal_resources.auras_flash_desc"] = "Pulse aura opacity during the last 31 seconds, like Blizzard buffs. Independent of the cooldown swipe and timer text.",
	["ui.personal_resources.auras_desc"] = "Show buffs on your character cast by your character. Uses total duration, not remaining time. Permanent and foreign effects are excluded. Timer text uses the Cooldowns and Timers extension.",
	["ui.personal_resources.auras_title"] = "Player auras",
	["ui.personal_resources.auras_duration"] = "Duration below (sec.)",
	["ui.personal_resources.auras_cooldown"] = "Cooldown swipe",
	["ui.personal_resources.auras_text"] = "Timer text",}
L["ui.plates_auras.only_my_auras"] = "Show only my auras"
L["ui.plates_auras.only_my_auras_desc"] = "Show only auras applied by your character in every category. Overrides individual permissions for other casters and the Remove restrictions setting."
L["ui.plates_auras.unregistered_debuffs"] = "Show all unregistered debuffs"
L["ui.plates_auras.unregistered_debuffs_desc"] = "Show your unregistered debuffs. Enable Remove restrictions to include other sources."
L["ui.plates_auras.unregistered_others"] = "Remove restrictions"
L["ui.plates_auras.unregistered_others_desc"] = "Show unregistered debuffs from any source, including other players. Registered spells retain their own settings."
L["ui.nameplates.legion_auto_name"] = "Use Legion name sizing"
L["ui.nameplates.gcd_show_pets"] = "Show on pets"
L["ui.nameplates.gcd_anchor_name"] = "Attach to name"
L["ui.nameplates.gcd_name_side"] = "Attachment side"
L["ui.nameplates.gcd_name_left"] = "Left (including distance)"
L["ui.nameplates.gcd_name_right"] = "Right of name"
L["ui.nameplates.legion_width"] = "Bar width"
L["ui.nameplates.legion_health_height"] = "Health height"
L["ui.nameplates.legion_cast_height"] = "Cast bar height"
L["ui.nameplates.legion_name_size"] = "Name font size"
L["ui.nameplates.legion_class_health"] = "Class-colored health"
L["ui.nameplates.legion_show_cast"] = "Cast bar"
L["ui.nameplates.legion_name_alignment"] = "Name alignment"
L["ui.nameplates.legion_name_left"] = "Left"
L["ui.nameplates.legion_name_center"] = "Center"
L["ui.nameplates.legion_name_right"] = "Right"
L["ui.nameplates.legion_limit_name"] = "Limit name width"
L["ui.nameplates.legion_expand_target_name"] = "Expand name on target"
L["ui.nameplates.legion_preview_cast"] = "Fireball"
L["ui.nameplates.legion_reset"] = "Reset Legion appearance"
L["ui.player_resources.bar_texture"] = "Texture"
L["ui.player_resources.border_intensity"] = "Border intensity"
L["ui.player_resources.texture_default"] = "Default"
L["ui.player_resources.texture_legion"] = "Legion"
L["ui.infinite_ignore.statistics_total"] = "Total entries: %d"
L["ui.infinite_ignore.statistics_server"] = "On server: %d"
L["ui.infinite_ignore.statistics_local"] = "Local only: %d"
L["ui.infinite_ignore.title"] = "Unlimited Ignore"
L["ui.infinite_ignore.purpose"] = "An additional ignore list with no entry limit."
L["ui.infinite_ignore.enable_desc"] = "Use the additional ignore list. When disabled, only server ignores apply; saved entries remain until cleared."
L["ui.infinite_ignore.clear"] = "Clear list"
L["ui.infinite_ignore.clear_desc"] = "Delete the saved list for this realm and faction, and the current character’s server ignore list."
L["ui.infinite_ignore.clear_confirm"] = "Delete the entire additional list for this realm and faction and the current character’s server ignore list? This cannot be undone."
L["ui.infinite_ignore.statistics"] = "Total entries: %d\nOn server: %d · Local only: %d"
L["ui.infinite_ignore.storage"] = "Shared by your characters on the same realm and faction. New entries are saved locally. Disabling the extension preserves them but stops applying them."
L["ui.infinite_ignore.conflict"] = "Disable the standalone IgnoreMore addon and /reload to use this extension."
L["ui.infinite_ignore.invalid"] = "Enter a player name to ignore."
L["ui.infinite_ignore.self"] = "You cannot ignore yourself."
L["ui.infinite_ignore.already"] = "%s is already ignored."
L["ui.infinite_ignore.added"] = "%s added to the additional ignore list."
L["ui.infinite_ignore.removed"] = "%s removed from the ignore list."
L["ui.infinite_ignore.missing"] = "This player is not on the ignore list."
L["ui.personal_resources.totems_title"] = "Shaman totems"
L["ui.cc.location.nameplateAuras"] = "Nameplate Auras"
L["ui.cc.last_five_red"] = "Last |cffff0000seconds in red|r"
L["ui.cc.red_threshold"] = "Turn red at (seconds)"
L["ui.cc.nameplate_auras_exempt"] = "Nameplate auras size exception"
L["ui.cc.aura_tracking_exempt"] = "Aura tracking size exception"
L["ui.cc.nameplate_auras_exempt_desc"] = "Show nameplate aura timers regardless of minimum icon size and scale."
L["ui.cc.aura_tracking_exempt_desc"] = "Show tracked aura timers regardless of minimum icon size and scale."
L["ui.cc.personal_resources_exempt"] = "Personal resource display exception"
L["ui.cc.personal_resources_exempt_desc"] = "Show personal resource timers regardless of minimum icon size and scale."
L["ui.cc.location.personalResources"] = "Personal resource display"

L["ui.personal_resources.runes_title"] = "Death knight runes"
L["ui.personal_resources.combo_title"] = "Combo points"
L["ui.personal_resources.combo_anchor"] = "Anchor"
L["ui.personal_resources.combo_y"] = "Y offset"
L["ui.personal_resources.combo_spacing"] = "Icon spacing"
L["ui.personal_resources.combo_points"] = "Show combo points"

L["ui.profiles.recommended"] = "Sarych’s recommended profile"

L["ui.profiles.clean_slate"] = "Clean slate"

L["ui.profiles.export"] = "Export profile"

L["ui.profiles.import"] = "Import profile"

L["ui.profiles.import_help"] = "Paste a string. The profile will be added to the list for you to apply."

L["ui.profiles.imported"] = "Added profile “%s”. Select it in the list and click Apply."

L["ui.profiles.invalid"] = "Could not read the profile. Check the import string."

L["ui.profiles.version"] = "Unsupported profile version. Use a compatible SarychUI version."

L["ui.profiles.working"] = "Preparing profile…"

L["ui.profiles.busy"] = "Wait for the current profile transfer to finish."

L["ui.profiles.too_large"] = "The profile exceeds the transfer size limit."

L["ui.class_color_for_health_bar_820c8c62"] = "Class color for health bar"

L["ui.ufl.name"] = "UnitFrameLayers"
L["ui.ufl.desc"] = "Shows incoming heals and how much damage shields can absorb. Animates health loss."

L["ui.unit_frames.resource_effects"] = "Player resource bar textures"

L["ui.unit_frames.player_class_color"] = "Player: class color"

L["ui.announcements.party_abilities"] = "Announce allied abilities"

L["ui.announcements.party_abilities_desc"] = "Use |cFFFFD700Alt|r + left-click on an allied ability icon to send the player name and ability status (ready or remaining cooldown) to the selected channel. Allied ability icons must be enabled."

L["ui.announcements.ability_ready"] = "%s for %s is ready"

L["ui.announcements.ability_cooldown"] = "%s for %s is on cooldown: %d sec."

L["ui.announcements.ability_pending"] = "%s for %s: cooldown pending"



L["ui.plates_auras.spell_filter"] = "Name or ID"
L["ui.search.placeholder"] = "Find a section…"

L["ui.search.hint"] = "Quick navigation"

L["ui.search.examples"] = "Try: auras, chat, timers"

L["ui.search.retry"] = "Try a different section name"

L["ui.search.loading"] = "Searching…"

L["ui.search.empty"] = "No results found"

L["ui.search.unavailable"] = "Search is unavailable. Please reopen it."

L["ui.cc.tenths_locations_help"] = "Select locations that should display only whole seconds."

L["ui.cc.location.nameplateGCD"] = "Nameplate GCDs"

L["ui.nameplates.gcd_anchor"] = "Anchor"

L["ui.nameplates.gcd_left"] = "Left of nameplate"

L["ui.nameplates.gcd_right"] = "Right of nameplate"

L["ui.nameplates.gcd_size"] = "Icon size"

L["ui.nameplates.gcd_zoom"] = "Icon crop (%)"

L["ui.system.reload_note"] = "Applying this requires a UI reload."

L["ui.system.debug"] = "Debug"

L["ui.chat.menu_on_input"] = "Show beside the input box"

L["ui.chat.edge_layout"] = "Chat at screen edges"

L["ui.chat.edge_layout_desc"] = "Allow the chat background to reach the left, right and bottom edges of the screen. The input appears above the chat in place of its tabs; tabs return when input closes. The chat menu button faces the center of the screen. The information bar is temporarily disabled."

L["ui.chat.edge_layout_databar"] = "The information bar is paused because Chat at screen edges is enabled. Disabling that mode restores the previous information bar settings."

L["ui.loot_history.disable_auto_open"] = "Do not open the window automatically"

L["ui.loot_history.disable_auto_open_desc"] = "Do not open loot history during loot rolls. History is still recorded; open the window with its button or /loot."

L["ui.plates_auras.reset_all"] = "Reset all"

L["ui.nameplates.distance_reset_confirm"] = "Reset all nameplate distance settings for %s?\n\nPosition, name anchoring, font, outline and shadow will return to defaults."

L["ui.plates_auras.second_control"] = "Additional crowd control icon"
L["ui.plates_auras.second_control_note"] = "The second-highest priority crowd control effect appears next to the main icon."
L["ui.plates_auras.native_colors"] = "Original border colors"

L["ui.plates_auras.native_colors_desc"] = "Use Blizzard debuff borders: magic is blue, curses purple, diseases brown, poisons green, and effects without a dispel type red. Colors follow the actual aura type. Helpful effects do not receive this border."

L["ui.plates_auras.reset_all_confirm"] = "Reset all aura display settings for %s?\n\nSizes, positions, visibility and appearance will return to defaults. Spell settings and the other nameplate type will be preserved."

L["ui.plates_auras.position_parent"] = "attached to: %s"

L["ui.plates_auras.position_plate"] = "attached to the nameplate"

L["ui.plates_auras.position_shared_note"] = "Position is shared with %s. Changing the offset moves both groups."

L["ui.visibility.alt_key"] = "Alt Mod key"
L["ui.visibility.alt_help"] = "Hold the key to show the selected elements. A regular key overrides its usual in-game action while enabled. Press Esc when binding to restore Alt."
L["ui.visibility.alt_text"] = "Health and mana text"
L["ui.visibility.alt_chat"] = "Chat bar"
L["ui.visibility.shared_key_note"] = "Assign the same key to all visibility types - they will toggle together."

L["ui.visibility.blacklist_required"] = "Requires an active player or group aura blacklist."
L["ui.visibility.frame_auras_desc"] = "Controls the frames selected under Auras → Unit frame auras → Hide auras. Auras start visible. Press once to hide them and again to show them. Blacklists work independently."
L["ui.visibility.frame_auras_required"] = "Enable Hide auras under Auras → Unit frame auras and select at least one frame."

L["ui.addon_purpose.internal_cooldowns"] = "Shows item procs and internal cooldowns in the character window and on action bars."

L["ui.addon_management.open"] = "Open AddOns"

L["ui.plates_auras.spell_priority_note"] = "Priority within a category: 1 - highest"

L["ui.plates_auras.duplicate_spell_type"] = "Duplicate in another category"
L["ui.plates_auras.copy_from"] = "Copy from “%s”"
L["ui.plates_auras.remove_copy"] = "Remove copy"
L["ui.plates_auras.move_spell"] = "Move to another category"

L["ui.plates_auras.custom_spell_priority"] = "Custom spell priority"

L["ui.plates_auras.additional_elvui_note"] = "ElvUI changes nameplate size, for example when selecting a target. These settings compensate for that behavior."

L["ui.plates_auras.additional_elvui"] = "Additional ElvUI settings"

L["ui.plates_auras.preview_enemy"] = "Enemy"

L["ui.plates_auras.control"] = "Control"

L["ui.plates_auras.cast"] = "Silence"

L["ui.plates_auras.mobility"] = "Movement control"

L["ui.plates_auras.other"] = "Combat effects"

L["ui.loot_preview.necklace"] = "Damaged Necklace"

L["ui.loot_preview.orb"] = "Frozen Orb"

L["ui.automation.choose_quality"] = "Choose item quality"

L["ui.bags.quick_open"] = "Quick access"
L["ui.bags.open_all"] = "Open all bags"
L["ui.bags.open_all_desc"] = "Use the backpack key to open and close all bags."
L["ui.bindings.replace_key"] = "%s is already bound to “%s”. Reassign it?"
L["ui.bags.search"] = "Search bar"

L["ui.bags.sorting"] = "Bag sorting"

L["ui.castbar.position"] = "Position adjustment"

L["ui.unit_frames.class_spec_icons"] = "Class and specialization icons"

L["ui.switch_on"] = "On"

L["ui.switch_off"] = "Off"

L["ui.plates_auras.general"] = "General"

L["ui.plates_auras.cooldown_enabled"] = "Enable radial cooldown"

L["ui.plates_auras.cooldown_desc"] = "Show a radial timer sweep over aura icons. Timer numbers remain visible."





L["ui.floating_text.arena_start"] = "Arena battle start"

L["ui.floating_text.hide_arena_start"] = "Hide the battle start announcement"

L["ui.floating_text.hide_arena_start_desc"] = "Hide the arena battle start message in game notifications, chat and world-state rows, only inside arenas. Preparation countdowns and timers keep working. This setting belongs to Floating Text."

L["ui.automation.duels"] = "Decline duels"

L["ui.automation.decline_duels"] = "Automatically decline duel requests"

L["ui.automation.decline_duels_desc"] = "Decline duel requests without the confirmation popup or its sound."

L["ui.automation.duel_target_exception"] = "Allow requests from the current target"

L["ui.automation.duel_target_exception_desc"] = "Show the normal confirmation when the challenger is your current target. The duel is not accepted automatically."



-- Chat data text labels and tooltip content.

L["ChatData_AFK"] = "AFK"

L["ChatData_Achievement"] = "Achievement"

L["ChatData_Armor"] = "Armor"

L["ChatData_Attack Power"] = "Attack Power"

L["ChatData_Avoidance"] = "Avoidance"

L["ChatData_Avoidance Breakdown"] = "Avoidance Breakdown"

L["ChatData_Bags"] = "Bags"

L["ChatData_Character: "] = "Character: "

L["ChatData_Combat Time"] = "Combat Time"

L["ChatData_Coords"] = "Coords"

L["ChatData_Crit Chance"] = "Crit Chance"

L["ChatData_DND"] = "DND"

L["ChatData_Deficit:"] = "Deficit:"

L["ChatData_Download"] = "Download"

L["ChatData_Durability"] = "Durability"

L["ChatData_Earned:"] = "Earned:"

L["ChatData_FPS"] = "FPS"

L["ChatData_Friends"] = "Friends"

L["ChatData_Friends List"] = "Friends List"

L["ChatData_Gold"] = "Gold"

L["ChatData_Guild"] = "Guild"

L["ChatData_HP"] = "HP"

L["ChatData_Haste"] = "Haste"

L["ChatData_Hit"] = "Hit"

L["ChatData_Hold Shift + Right Click:"] = "Hold Shift + Right Click:"

L["ChatData_Honorable Kills"] = "Honorable Kills"

L["ChatData_Latency"] = "Latency"

L["ChatData_Left Click:"] = "Left Click:"

L["ChatData_MS"] = "MS"

L["ChatData_Mana Regen"] = "Mana Regen"

L["ChatData_Memory"] = "Memory"

L["ChatData_Miss Chance"] = "Miss Chance"

L["ChatData_Mitigation By Level: "] = "Mitigation By Level: "

L["ChatData_More addons: %d"] = "More addons: %d"

L["ChatData_No Guild"] = "No Guild"

L["ChatData_None"] = "None"

L["ChatData_Profit:"] = "Profit:"

L["ChatData_Reload UI"] = "Reload UI"

L["ChatData_Reset Counters: Hold Shift + Left Click"] = "Reset Counters: Hold Shift + Left Click"

L["ChatData_Reset Data: Hold Shift + Right Click"] = "Reset Data: Hold Shift + Right Click"

L["ChatData_Resilience"] = "Resilience"

L["ChatData_SP"] = "SP"

L["ChatData_SarychUI Config"] = "SarychUI Config"

L["ChatData_Saved Dungeon(s)"] = "Saved Dungeon(s)"

L["ChatData_Saved Raid(s)"] = "Saved Raid(s)"

L["ChatData_Server: "] = "Server: "

L["ChatData_Session:"] = "Session:"

L["ChatData_Spell/Heal Power"] = "Spell/Heal Power"

L["ChatData_Spent:"] = "Spent:"

L["ChatData_Time"] = "Time"

L["ChatData_Toggle Configuration"] = "Toggle Configuration"

L["ChatData_Total: "] = "Total: "

L["ChatData_Unhittable:"] = "Unhittable:"

L["ChatData_Upload"] = "Upload"

L["ChatData_Wintergrasp"] = "Wintergrasp"

L["ChatData_lvl"] = "lvl"



-- Native settings labels, independent of the game client locale.

L["RaidRoll_Allow_Extra_Rolls"] = "Allow extra rolls"

L["RaidRoll_Allow_all_rolls"] = "Accept all rolls (e.g. 1–50)"

L["RaidRoll_Announce_winner_to_guild"] = "Announce winner to guild"

L["RaidRoll_Auto_Announce_Count"] = "Automatically announce countdown"

L["RaidRoll_Auto_Close_Window"] = "Automatically close window"

L["RaidRoll_Automatically_open_window_when_new_loot_is_found"] = "Open window when new loot is found"

L["RaidRoll_Catch_Unannounced_Rolls"] = "Track unannounced rolls"

L["RaidRoll_Enable_Alt_Mode"] = "Alternate character mode"

L["RaidRoll_Enable_EPGP_mode"] = "Enable EPGP mode"

L["RaidRoll_Enable_threshold_levels"] = "Enable thresholds"

L["RaidRoll_General_Settings"] = "General settings"

L["RaidRoll_Give_Higher_Ranks_Priority"] = "Give higher ranks priority"

L["RaidRoll_Guild_Rank"] = "Guild ranks"

L["RaidRoll_Multi_Rollers"] = "Track multiple rolls"

L["RaidRoll_No_countdown"] = "No countdown"

L["RaidRoll_Not_in_Guild"] = "Not in a guild"

L["RaidRoll_Number not required"] = "Do not require a bid amount"

L["RaidRoll_RR_Enable3Messages"] = "Use third message"

L["RaidRoll_RR_WotLK_Dung_Only"] = "WotLK dungeons only (English names)"

L["RaidRoll_Raid_Roll_Display_Settings"] = "Display"

L["RaidRoll_Raid_Roll_EPGP_Settings"] = "EPGP settings"

L["RaidRoll_Raid_Roll_Misc_Settings"] = "Miscellaneous"

L["RaidRoll_Receive_loot_messages_from_guild"] = "Receive guild loot messages"

L["RaidRoll_Set_Extra_Rank_Width"] = "Extra rank width"

L["RaidRoll_Set_Msg1"] = "First message"

L["RaidRoll_Set_Msg2"] = "Second message"

L["RaidRoll_Set_Msg3"] = "Third message"

L["RaidRoll_Set_Rolling_Time"] = "Roll duration"

L["RaidRoll_Set_Scale"] = "Window scale"

L["RaidRoll_Show_Class_Colors"] = "Show class colors"

L["RaidRoll_Show_Group_Beside_Name"] = "Show group number"

L["RaidRoll_Show_Rank_Beside_Name"] = "Show rank beside name"

L["RaidRoll_Track_Bids"] = "Track !bid bids"

L["RaidRoll_Track_EPGPSays"] = "Track !epgp messages"

L["RaidRoll_Use_Item_Brackets"] = "Use [item] for the item link in the message."

L["RaidRoll_Use_officer_channel"] = "Use officer channel"

L["RaidRoll_Main"] = "General"

L["RaidRoll_Messages"] = "Messages"

L["RaidRoll_Priorities"] = "Priorities"

L["RaidRoll_LootWindow"] = "Loot window"

L["Loot_Need"] = "Need"

L["Loot_Greed"] = "Greed"

L["Loot_Disenchant"] = "Disenchant"

L["Loot_Pass"] = "Pass"

L["UI_Accept"] = "Accept"





-- General

L["SarychUI"] = "SarychUI"

L["General"] = "General"

L["Enable"] = "Enable"

L["Disable"] = "Disable"

L["Enabled"] = "Enabled"

L["Disabled"] = "Disabled"

L["Yes"] = "Yes"

L["No"] = "No"

L["Settings"] = "Settings"

L["Options"] = "Options"

L["Reset"] = "Reset"

L["Default"] = "Default"



-- System

L["System"] = "System"

L["System_Overview"] = "Overview"

L["Options_Keybind_Group"] = "Open settings with a key"

L["Options_Keybind_Enable"] = "Enable settings keybind"

L["Options_Keybind_Key"] = "Settings keybind"

L["Options_Keybind_Desc"] = "Press the assigned key to open or close SarychUI settings. To clear the binding, click the binding button, then press Escape."

L["Dll_Detection_Header"] = "DLL Detection"

L["Dll_Status_Detected"] = "Detected"

L["Dll_Status_Supported"] = "Supported"

L["Dll_Status_Incompatible"] = "Incompatible"

L["Dll_Status_Inactive"] = "Inactive"

L["Dll_Status_NotDetected"] = "Not detected"

L["Dll_Status_Checking"] = "Checking..."

L["Dll_Status_NoMarker"] = "No Lua marker"

L["Dll_Status_ApiDetected"] = "API detected"

L["Dll_Status_WaitingNameplates"] = "Waiting for nameplates"

L["Lockdown_Debug_Group"] = "Additional diagnostics"

L["Lockdown_Debug_Enable"] = "Enable"

L["Lockdown_Debug_Note"] = "|cFFFFD700Note:|r enable when Sarych asks. Ordinary combat and background blocked actions do not produce reports while this setting is disabled."

L["Lockdown_Debug_Desc"] = "Diagnose blocked actions and related Lua errors. When disabled, reports appear only for the native addon-blocked popup or a native Lua error window with Display Lua Errors enabled."

L["Options_InCombat_Group"] = "Allow opening settings in combat"

L["Options_InCombat_Enable"] = "Allow"

L["Options_InCombat_Desc"] = "|cffff8800Warning:|r opening settings in combat may cause UI errors and interfere with character actions."

L["Options_InCombat_Note"] = "|cFFFFD700Note:|r the options window may touch protected UI elements. In combat this can cause action blocks, conflicts with other addons, and loss of character control focus. Leave disabled for normal play."





-- Modules

L["Modules"] = "Modules"

L["Auto Confirm"] = "Auto Confirm"

L["Crowd Control"] = "Crowd Control"

L["Cooldown Text"] = "Cooldowns and Timers"

L["Font_Path"] = "Font Path"

L["Font_Path_Desc"] = "Full path to .ttf (e.g. Fonts\\FRIZQT__.TTF)"

L["Font_Flags"] = "Font Style"

L["Font_Flags_Desc"] = "Options: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"

L["Font_Size_Small"] = "Text Size (< 60s)"

L["Font_Size_Small_Desc"] = "Under 60 seconds. The size is based on an icon width of 36. Text scales with the icon."

L["Font_Size_Medium"] = "Text Size (1:00–9:59)"

L["Font_Size_Medium_Desc"] = "From 1:00 to 9:59. The size is based on an icon width of 36. Text scales with the icon."

L["Font_Size_Large"] = "Text Size (10 min or more)"

L["Font_Size_Large_Desc"] = "10 minutes or more. The size is based on an icon width of 36. Text scales with the icon."

L["Default_Color"] = "Default Text Color"

L["Appearance"] = "Appearance"

L["Display_Conditions"] = "Display Conditions"

L["Behavior"] = "Behavior"

L["Min_Scale"] = "Minimum Scale"

L["Min_Scale_Desc"] = "Hide text when effective icon scale is lower"

L["Min_Icon_Size"] = "Minimum Icon Size"

L["Min_Icon_Size_Desc"] = "Hide text if icon width/height is smaller"

L["CC_PartyAbilitiesExempt"] = "Exception for the Cooldown Tracking extension"

L["CC_PartyAbilitiesExempt_Desc"] = "Show the timer on party ability icons without the minimum scale and icon size limits."

L["Hide_On_GCD"] = "Hide on GCD"

L["Hide_On_GCD_Desc"] = "Hide cooldown text on abilities with global cooldown (GCD ~1.5 sec)"

L["Chat"] = "Chat"

L["Error Filter"] = "Error Filter"

L["Frame"] = "Frames"

L["Frames"] = "Frames"

L["Auras"] = "Auras"

L["Frame Auras"] = "Frame Auras"

L["Character Auras"] = "Character Auras"

L["Focus Combo Points"] = "Focus Frame Combo Points"

L["Focus Combo Points Desc"] = "Show combo points accumulated on your focus on the focus frame."

L["Poison Icons"] = "Icons Instead of Weapons"

L["Poison Icons Desc"] = "Show the applied Rogue poison or Shaman weapon imbue icon instead of the weapon icon among temporary effects."

L["Added by suggestion: Hannahmckay"] = "Added at the suggestion of: Hannahmckay"

L["MainMenuBar"] = "Action Bar"

L["MainMenuBar_Description"] = "Customize the action bar with hotkey management and macro name settings."

L["Enable_Module"] = "Enable Module"

L["Enable_Module_Desc"] = "Enable or disable the Action Bar module completely."

L["Hotkeys"] = "Hotkeys"

L["Color Indication"] = "Color Indication"

L["Color_Indication_Enabled"] = "Enable Color Indication"

L["Color_Indication_Enabled_Desc"] = "Enable or disable color indication for action bar buttons"

L["Color_Indication_Color"] = "Color and Intensity"

L["Color_Indication_Color_Desc"] = "Choose the indication color. Opacity in the color picker controls the effect intensity."

L["Color_Cooldown_Enabled"] = "Grayed Out on Cooldown"

L["Color_Cooldown_Enabled_Desc"] = "Make buttons gray when on cooldown for more than 1.5 seconds"

L["Color_Cooldown_Alpha"] = "Cooldown Alpha"

L["Color_Cooldown_Alpha_Desc"] = "Alpha value for buttons on cooldown (0 - invisible, 1 - default)"

L["Color_Mana_Enabled"] = "Blue Color for Insufficient Resources"

L["Color_Mana_Enabled_Desc"] = "Make buttons blue when lacking mana, energy, or rage"

L["Color_Range_Enabled"] = "Red Color Out of Range"

L["Color_Range_Enabled_Desc"] = "Make buttons red when target is out of range"

L["Color_Unusable_Enabled"] = "Dark Gray Color When Unusable"

L["Color_Unusable_Enabled_Desc"] = "Make buttons dark gray when ability is unusable"

L["Interface"] = "Interface"

L["Visual"] = "Text"

L["Hide_Hotkeys"] = "Hide Hotkeys"

L["Hide_Hotkeys_Desc"] = "Hide hotkey text on action bar buttons"

L["Show_In_Combat"] = "Show in Combat"

L["Show_In_Combat_Desc"] = "Show hotkeys during combat, even if they are hidden"

L["Show_On_Alt"] = "Show on {SUI_MODIFIER}"

L["Show_On_Alt_Desc"] = "Show hotkeys when {SUI_MODIFIER} key is held down"

L["Show_With_Target"] = "Show when target is selected"

L["Show_With_Target_Desc"] = "While you have a target, show hotkeys (when hotkeys are set to hidden); they hide again when you clear target. Works with combat and {SUI_MODIFIER} visibility. Does not affect macro names."

L["Fade_After_Combat"] = "Fade in/out"

L["Fade_After_Combat_Desc"] = "Fade hotkeys in when entering combat and out when leaving. Does not affect {SUI_MODIFIER} or target changes."

L["Fade_Time"] = "Fade Time"

L["Fade_Time_Desc"] = "Time for smooth hotkey fade in/out (in seconds)"

L["Macros"] = "Macros"

L["Hide_Macro_Names"] = "Hide Macro Names"

L["Hide_Macro_Names_Desc"] = "Hide macro names on action bar buttons"

L["Hide Hotkeys"] = "Hide Hotkeys"

L["Show in Combat"] = "Show in Combat"

L["Show on Alt"] = "Show on {SUI_MODIFIER}"

L["Fade After Combat"] = "Fade After Combat"

L["Fade Time"] = "Fade Time"

L["Hide Macro Names"] = "Hide Macro Names"

L["Color Indication Enabled"] = "Enable Color Indication"

L["Cooldown Color"] = "Cooldown Color"

L["Cooldown Alpha"] = "Cooldown Alpha"

L["Mana Color"] = "Mana Color"

L["Range Color"] = "Range Color"

L["Unusable Color"] = "Unusable Color"

L["Show Panels on Alt"] = "Show Panels on {SUI_MODIFIER}"

L["Hide Gryphons"] = "Hide Gryphons"

L["Hide Decorative Elements"] = "Hide Decorative Elements"

L["Hide Action Bar Backgrounds"] = "Hide Action Bar Backgrounds"

L["Hide Shapeshift Backgrounds"] = "Hide Shapeshift Backgrounds"

L["Hide Pet Bar Backgrounds"] = "Hide Pet Bar Backgrounds"

L["Hide Possess Bar Backgrounds"] = "Hide Possess Bar Backgrounds"

L["Hide Bonus Bar Textures"] = "Hide Bonus Bar Textures"

L["Hide Keyring Button"] = "Hide Keyring Button"

L["Hide Page Buttons"] = "Hide Page Buttons"

L["Hide Max Level Bar"] = "Hide Max Level Bar"

L["Hide Page Numbers"] = "Hide Page Numbers"

L["Show Page Numbers in Combat"] = "Show Page Numbers in Combat"

L["Show Page Numbers on Alt"] = "Show Page Numbers on {SUI_MODIFIER}"

L["Page Numbers Fade After Combat"] = "Page Numbers Fade After Combat"

L["Page Numbers Fade Time"] = "Page Numbers Fade Time"

L["Hide Exp Bar"] = "Hide Exp Bar"

L["Show Exp Bar on Alt"] = "Show Exp Bar on {SUI_MODIFIER}"

L["Show Exp Bar on Gain"] = "Show Exp Bar on Gain"

L["Exp Bar Fade Time"] = "Exp Bar Fade Time"

L["Exp Bar Show Time"] = "Exp Bar Show Time"

L["Hide Rep Bar"] = "Hide Rep Bar"

L["Show Rep Bar on Alt"] = "Show Rep Bar on {SUI_MODIFIER}"

L["Show_Reputation_Bar_On_Gain"] = "Show on reputation change"

L["Show_Reputation_Bar_On_Gain_Desc"] = "Temporarily shows the reputation bar when reputation is gained or lost."

L["Reputation_Bar_Fade_Time"] = "Reputation bar fade duration"

L["Reputation_Bar_Fade_Time_Desc"] = "Duration of the reputation bar fade in/out animation."

L["Reputation_Bar_Show_Time"] = "Reputation bar display time"

L["Reputation_Bar_Show_Time_Desc"] = "How long the reputation bar stays visible after a reputation change."

L["Button Border Alpha"] = "Button Border Alpha"

L["Micro Menu Alpha"] = "Micro Menu Alpha"

L["Button Border Alpha Enabled"] = "Enable Button Border Alpha"

L["Micro Menu Alpha Enabled"] = "Enable Micro Menu Alpha"

L["Minimap"] = "Minimap"

L["Nameplates"] = "Nameplates"

L["Plates Auras"] = "Plates Auras"

L["Health Indicators"] = "Health Indicators"

L["Health Indicators Desc"] = "Choose the health indicator / nameplate system."

L["Health Indicator Type"] = "Health indicator type"

L["Health Indicator Type Desc"] = "ElvUI uses embedded ElvUI nameplates. Classic WoW uses default Blizzard nameplates."

L["Nameplate Scale"] = "Scale"

L["Nameplate Scale Desc"] = "Scale for classic WoW nameplates."

L["Classic WoW Nameplates"] = "Default appearance"

L["ElvUI Nameplates"] = "ElvUI"

L["Plates Auras Profile Edit"] = "Editing display settings for: %s"

L["Health Indicators Reload Notice"] = "A UI reload is required to fully apply the health indicator type change."

L["Open ElvUI NamePlates Settings"] = "Settings"

L["Open ElvUI NamePlates Settings Desc"] = "Open the ElvUI NamePlates configuration window (/enp)."

L["Map"] = "World Map"

L["World Map"] = "World Map"

L["Map Pan Button"] = "Map panning"

L["Map Pan Button Desc"] = "Mouse button used to pan the zoomed map. Mouse wheel still zooms independently."

L["Left Mouse Button"] = "Left mouse button"

L["Middle Mouse Button"] = "Middle mouse button"

L["Right Mouse Button"] = "Right mouse button"

L["Map Zone Info"] = "Zone information"

L["Map Zone Info Desc"] = "Recommended zone level, fishing, territory and instance list on the world map."

L["Map Reset Layout"] = "Do not remember position"

L["Map Reset Layout Desc"] = "Each time the map opens, position and scale reset to defaults."

L["Map Fade On Move"] = "Fade while moving"

L["Map Fade On Move Desc"] = "The map becomes more transparent while you are moving. Hovering it restores full opacity."

L["Map Pan Speed"] = "Pan sensitivity"

L["Map Pan Speed Desc"] = "How far the map moves when you drag while holding the pan button."

L["Map Fog Transparency"] = "Fog of war transparency"

L["Map Fog Transparency Desc"] = "How see-through unexplored areas are after fog of war is revealed."

L["Map Fog Style"] = "Fog style"

L["Map Fog Style Desc"] = "Colour of unexplored areas after fog of war is revealed."

L["Map Fog Style Standard"] = "Standard"

L["Map Fog Style Leatrix"] = "Leatrix fog style"

L["atlas_tracking_title_text"] = "Show:"

L["show_instance_text"] = "Dungeon Entrances"

L["show_taxinode_alliance_text"] = "Alliance Flight Points"

L["show_taxinode_horde_text"] = "Horde Flight Points"

L["show_taxinode_continent_alliance_text"] = "Alliance Ships"

L["show_taxinode_continent_horde_text"] = "Horde Zeppelins"

L["show_zonelevel_text"] = "Zone Levels"

L["Map Coordinates"] = "Coordinates"

L["Map POI Spirit"] = "Spirit healers"

L["Map POI Crossings"] = "Zone crossings"

L["Map Cursor"] = "Cursor"

L["Map Player"] = "Player"

L["Instances"] = "Instances"

L["%d-man"] = "%d-man"

L["Map Quest Objectives"] = "Quest objectives"

L["Map Objectives Hidden"] = "Hide completely"

L["Map Objectives Blobs"] = "Map areas only"

L["Maps Conflict Warning"] = "SarychUI Map is disabled: standalone addon %s is enabled. Disable it in the addon list."

L["Open Carbonite Settings"] = "Open Carbonite Settings"

L["SarychUI Thanks"] = "|cFFFFD700Credits:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_, bezdomen, textenter, Avdosy, suprematist, snippi, bonjourepta"

L["ui.info.boosty_supporters"] = "|cFFF15F2Cboosty:|r fp, Avdosy, big enough, bezdomen"

L["Nameplate Distance"] = "Enable distance display"

L["Nameplate Distance Desc"] = "Requires nameplate_range.dll. Status: System."

L["Nameplate Distance Tab"] = "Nameplate distance"

L["Nameplate Distance Font Desc"] = "Font for the distance text on nameplates."

L["Nameplate Distance Font Size Desc"] = "Font size for the distance text."

L["Nameplate Distance Offset X Desc"] = "Horizontal offset for the distance text."

L["Nameplate Distance Offset Y Desc"] = "Vertical offset for the distance text."

L["Font Size"] = "Font size"

L["Position X"] = "Position X"

L["Position Y"] = "Position Y"

L["Font Outline"] = "Font outline"

L["Nameplate Distance Font Outline Desc"] = "Text outline style for the distance label (same options as ElvUI NamePlates)."

L["Shadow X"] = "Shadow X"

L["Shadow Y"] = "Shadow Y"

L["Nameplate Distance Shadow X Desc"] = "Horizontal shadow offset for the distance text."

L["Nameplate Distance Shadow Y Desc"] = "Vertical shadow offset for the distance text."

L["None"] = "None"

L["Reload UI"] = "Reload UI"

L["Reload UI Desc"] = "Run /reload to apply changes."

L["Tools"] = "Other"

L["EasyGlyph"] = "Glyph icons"

L["EasyGlyph_Enable"] = "Replace glyph icons"

L["EasyGlyph_Desc"] = "Shows built-in spell icons for glyphs in Talented, the glyph frame and item views."

L["EasyGlyph_SkipItems"] = "Do not change item icons"

L["EasyGlyph_SkipItems_Desc"] = "Keeps default glyph item icons in bags, vendors and other item views. The glyph frame still uses the custom icons."



-- Module Descriptions

L["Auto Confirm module automatically confirms various dialogs."] = "Auto Confirm module automatically confirms various dialogs."

L["Crowd Control module displays CC effects on your screen."] = "Crowd Control module displays CC effects on your screen."

L["Chat module enhances the chat interface with additional features."] = "Chat module enhances the chat interface with additional features."

L["Error Filter module filters out annoying error messages."] = "Error Filter module filters out annoying error messages."

L["Frame module allows you to move and customize unit frames."] = "Frame module allows you to move and customize unit frames."

L["Main Menu Bar module customizes the main action bar."] = "Main Menu Bar module customizes the main action bar."

L["Minimap module enhances and customizes the minimap."] = "Minimap module enhances and customizes the minimap."

L["Plates Auras module displays auras on nameplates."] = "Plates Auras module displays auras on nameplates."

L["Tools module provides various utility functions."] = "Tools module provides various utility functions."



-- Module description keys for options

L["Frames_Description"] = "Unit frame modification settings"

L["Auras_Description"] = "Aura hiding, dispel highlight, and player buff frame management"

L["Minimap_Description"] = "Minimap settings"

L["Chat_Description"] = "Chat and message settings"

L["Tools_Description"] = "Various tools and utilities"

L["MainMenuBar_Description"] = "Main command bar and action bars settings"

L["CooldownText_Description"] = "Cooldown text and timer display settings"

L["Automation_Description"] = "Automation of various game actions"



-- Auto Confirm

L["Confirm Loot"] = "Confirm Loot"

L["Automatically confirm loot rolls."] = "Automatically confirm loot rolls."

L["Confirm Bind"] = "Confirm Bind"

L["Automatically confirm binding items."] = "Automatically confirm binding items."

L["Confirm Delete"] = "Confirm Delete"

L["Automatically confirm item deletion."] = "Automatically confirm item deletion."

L["Confirm Quest"] = "Confirm Quest"

L["Automatically confirm quest dialogs."] = "Automatically confirm quest dialogs."



-- Crowd Control

L["Show Icon"] = "Show Icon"

L["Show CC icon when you are affected by crowd control."] = "Show CC icon when you are affected by crowd control."

L["Icon Size"] = "Icon Size"

L["Size of the CC icon."] = "Size of the CC icon."

L["Icon Position"] = "Icon Position"

L["Position of the CC icon on screen."] = "Position of the CC icon on screen."

L["Show Timer"] = "Show Timer"

L["Show remaining time on CC effects."] = "Show remaining time on CC effects."



-- Chat

L["Chat Bar"] = "Chat Bar"

L["Enable chat bar with quick channel buttons."] = "Enable chat bar with quick channel buttons."

L["Position"] = "Position"

L["Chat bar position."] = "Chat bar position."

L["Timestamps"] = "Timestamps"

L["Show timestamps in chat."] = "Show timestamps in chat."

L["Class Colors"] = "Class Colors"

L["Color player names by class."] = "Color player names by class."

L["Short Channel Names"] = "Short Channel Names"

L["Use abbreviated channel names."] = "Use abbreviated channel names."



-- Error Filter

L["Filters"] = "Filters"

L["Configure which errors to filter."] = "Configure which errors to filter."



-- Frame

L["Move Frames"] = "Move Frames"

L["Allow moving unit frames."] = "Allow moving unit frames."

L["Combat Indicator"] = "Combat Indicator"

L["Show combat indicator on frames."] = "Show combat indicator on frames."

L["Size"] = "Size"

L["Frame Text"] = "Frame Text"

L["Show Name"] = "Show Name"

L["Show Level"] = "Show Level"

L["Show Class"] = "Show Class"



-- Main Menu Bar

L["Hide Art"] = "Hide Art"

L["Hide background art from the main menu bar."] = "Hide background art from the main menu bar."

L["Hide Gryphons"] = "Hide Gryphons"

L["Hide the gryphon decorations."] = "Hide the gryphon decorations."

L["Show Buttons"] = "Show Buttons"

L["Configure which buttons to show."] = "Configure which buttons to show."



-- Minimap

L["Shape"] = "Shape"

L["Minimap shape (square or round)."] = "Minimap shape (square or round)."

L["Square"] = "Square"

L["Round"] = "Round"

L["Zoom"] = "Zoom"

L["Enable zoom buttons."] = "Enable zoom buttons."



-- Plates Auras

L["Show Buffs"] = "Show Buffs"

L["Display buffs on nameplates."] = "Display buffs on nameplates."

L["Show Debuffs"] = "Show Debuffs"

L["Display debuffs on nameplates."] = "Display debuffs on nameplates."

L["Max Icons"] = "Max Icons"

L["Maximum number of icons to display."] = "Maximum number of icons to display."

L["Only Mine"] = "Only Mine"

L["Only show auras cast by you."] = "Only show auras cast by you."

L["Show Duration"] = "Show Duration"

L["Display remaining duration on auras."] = "Display remaining duration on auras."

L["Spell Settings"] = "Spell Settings"

L["Visibility"] = "Visibility"

L["Show this spell on nameplates"] = "Show this spell on nameplates. All ranks with the same name are included."

L["Spell ID All Ranks Desc"] = "Spell ID. Other ranks with the same name are picked up automatically."

L["Spell Type"] = "Spell Type"

L["Type"] = "Type"

L["Spell Priority"] = "Spell Priority"

L["Custom Priority"] = "Custom Priority"

L["Priority"] = "Priority"

L["Higher priority spells will take precedence regardless of duration"] = "Higher priority spells will take precedence regardless of duration"

L["immunities"] = "Immunities"

L["cc"] = "Crowd control"

L["silence"] = "Silences"

L["interrupts"] = "Interrupts"

L["roots"] = "Roots"

L["disarm"] = "Disarms"

L["buffs_defensive"] = "Defensive buffs"

L["buffs_offensive"] = "Offensive buffs"

L["buffs_other"] = "Other buffs"

L["snare"] = "Slows"

L["cast"] = "Spells"

L["other"] = "Player abilities"



-- Tools

L["ESC to OK"] = "ESC to OK"

L["Allow ESC key to confirm dialogs."] = "Allow ESC key to confirm dialogs."

L["No Combat Errors"] = "No Combat Errors"

L["Hide errors during combat."] = "Hide errors during combat."



-- Positions

L["Top"] = "Top"

L["Bottom"] = "Bottom"

L["Left"] = "Left"

L["Right"] = "Right"

L["Center"] = "Center"

L["Top Left"] = "Top Left"

L["Top Right"] = "Top Right"

L["Bottom Left"] = "Bottom Left"

L["Bottom Right"] = "Bottom Right"



-- Chat Copying

L["Enable_Chat_Copy_On_Ctrl_Click"] = "Ctrl+Click tab - |cFFFFD700copy window|r"

L["Enable_Chat_Copy_On_Ctrl_Click_Desc"] = "Enable chat copying on Ctrl+Click on chat tab"

L["Messages"] = "Messages: %d"

L["Drag_to_size"] = "Drag to size | Right-click to close"



-- Tooltip Settings

L["Tooltip_Settings"] = "Window Settings"

L["Enable_Tooltip_Position"] = "Change window position"

L["Enable_Tooltip_Position_Desc"] = "Enable custom tooltip window positioning"

L["Tooltip_Base_Offset"] = "Base offset"

L["Tooltip_Base_Offset_Desc"] = "Base offset for tooltip window"

L["Tooltip_Pet_Offset"] = "Pet offset"

L["Tooltip_Pet_Offset_Desc"] = "Additional offset for tooltip window when pet is active"

L["Enable_Chat_Icons"] = "Show icons in tooltip window"

L["Enable_Chat_Icons_Desc"] = "Show icons for items, spells and achievements in chat messages"



-- Chat Appearance Settings

L["Enable_Friends_Button_Mod"] = "Hide friends button"

L["Enable_Friends_Button_Mod_Desc"] = "Hide friends button in chat"

L["Enable_Hide_Chat_Frame_Button"] = "Hide communication button"

L["Enable_Hide_Chat_Frame_Button_Tittle"] = "Hide communication button"

L["Enable_Hide_Chat_Frame_Button_Desc"] = "Hide communication button in chat"

L["Enable_Hide_Chat_Scroll_Buttons"] = "Hide up and down arrows"

L["Enable_Hide_Chat_Scroll_Buttons_Desc"] = "Hide up and down scroll arrows in chat"

L["Enable_Hide_Chat_Bottom_Button"] = "Hide move to bottom arrow"

L["Enable_Hide_Chat_Bottom_Button_Desc"] = "Hide move to bottom arrow in chat"



-- Chat Animations

L["Chat_Animations"] = "Chat Animations"

L["Enable_Chat_Animations"] = "Enable Chat Animations"

L["Enable_Chat_Animations_Desc"] = "Enable custom chat animations"

L["Chat_Tab_Show_Delay"] = "Tab Show Delay (sec)"

L["Chat_Tab_Show_Delay_Desc"] = "Delay before showing chat tabs"

L["Chat_Tab_Hide_Delay"] = "Tab Hide Delay (sec)"

L["Chat_Tab_Hide_Delay_Desc"] = "Delay before hiding chat tabs"

L["Chat_Frame_Fade_Time"] = "Fade In Duration (sec)"

L["Chat_Frame_Fade_Time_Desc"] = "Duration of chat appearance animation"

L["Chat_Frame_Fade_Out_Time"] = "Fade Out Duration (sec)"

L["Chat_Frame_Fade_Out_Time_Desc"] = "Duration of chat disappearance animation"



-- Messages

L["Profile reset to defaults."] = "Profile reset to defaults."

L["Module enabled."] = "Module enabled."

L["Module disabled."] = "Module disabled."



-- Action bar appearance (underscore keys used by options)

L["Hide_Gryphons"] = "Hide Gryphons"

L["Hide_Gryphons_Desc"] = "Hide the gryphons on the sides of the action bar"

L["Hide_ActionBar_Backgrounds"] = "Hide Action Bar Backgrounds"

L["Hide_ActionBar_Backgrounds_Desc"] = "Hide background textures of the main action bars"

L["Hide_Secondary_Panels_Backgrounds"] = "Hide shapeshift, pet, and possess bar backgrounds"

L["Hide_Secondary_Panels_Backgrounds_Desc"] = "Hide background textures of shapeshift, pet, and possess bars"

L["Hide_MaxLevel_Bar"] = "Hide max-level bar"

L["Hide_MaxLevel_Bar_Desc"] = "Hide the max-level bar"

L["Hide_Keyring_Button"] = "Hide keyring button"

L["Hide_Keyring_Button_Desc"] = "Hide the keyring button"

L["Hide_Page_Buttons"] = "Hide page buttons"

L["Hide_Page_Buttons_Desc"] = "Hide action bar page buttons (up/down arrows)"

L["Hide_Page_Numbers"] = "Hide page numbers by default"

L["Hide_Page_Numbers_Desc"] = "Hide action bar page numbers by default"

L["Show_Page_Numbers_In_Combat"] = "Show in combat"

L["Show_Page_Numbers_In_Combat_Desc"] = "Show page numbers during combat"

L["Show_Page_Numbers_On_Alt"] = "Show on {SUI_MODIFIER}"

L["Show_Page_Numbers_On_Alt_Desc"] = "Show page numbers while {SUI_MODIFIER} is held"

L["Page_Numbers_Fade_After_Combat"] = "Fade in/out"

L["Page_Numbers_Fade_After_Combat_Desc"] = "Fade page numbers in when entering combat and out when leaving"

L["Page_Numbers_Fade_Time"] = "Fade time"

L["Page_Numbers_Fade_Time_Desc"] = "Page number fade in/out duration (seconds)"

L["Button_Border_Alpha"] = "Button outline transparency"

L["Button_Border_Alpha_Desc"] = "Transparency of action button outlines"

L["MicroMenu_Alpha"] = "Micro menu button transparency"

L["MicroMenu_Alpha_Desc"] = "Transparency of micro menu buttons (character, talents, etc.)"

L["Bags_Alpha"] = "Bag button transparency"

L["Bags_Alpha_Desc"] = "Transparency of the bag buttons on the action bar"

L["Hide_Reputation_Bar"] = "Hide reputation bar"

L["Hide_Reputation_Bar_Desc"] = "Hide the reputation bar by default"

L["Show_Reputation_Bar_On_Alt"] = "Show on {SUI_MODIFIER}"

L["Show_Reputation_Bar_On_Alt_Desc"] = "Show the reputation bar while {SUI_MODIFIER} is held (if a faction is watched)"

L["Hide_Experience_Bar"] = "Hide experience bar"

L["Hide_Experience_Bar_Desc"] = "Hide the experience bar by default"

L["Show_Experience_Bar_On_Alt"] = "Show on {SUI_MODIFIER}"

L["Show_Experience_Bar_On_Alt_Desc"] = "Show the experience bar while {SUI_MODIFIER} is held"

L["Show_Experience_Bar_On_Gain"] = "Show when gaining XP"

L["Show_Experience_Bar_On_Gain_Desc"] = "Show the experience bar when you gain experience"

L["Experience_Bar_Fade_Time"] = "Fade in/out"

L["Experience_Bar_Fade_Time_Desc"] = "Experience bar fade in/out duration (seconds)"

L["Experience_Bar_Show_Time"] = "Display time"

L["Experience_Bar_Show_Time_Desc"] = "How long the experience bar stays visible after gaining XP (seconds)"

L["Hide_Side_Panels"] = "Hide side panels"

L["Hide_Side_Panels_Desc"] = "Hide side panels and show them on mouseover"

L["Show_Side_Panels_On_Alt"] = "Show on {SUI_MODIFIER}"

L["Show_Side_Panels_On_Alt_Desc"] = "Show side panels while {SUI_MODIFIER} is held"



-- Chat option keys

L["Enable_Chat_Hotkeys"] = "Enable chat hotkeys"

L["Hotkey_Yell"] = "|cFFFFD700Ctrl+Shift+Enter|r: Yell"

L["Hotkey_Say"] = "|cFFFFD700Shift+Enter|r: Say"

L["Hotkey_Auto"] = "|cFFFFD700Ctrl+Enter|r: Auto"

L["Chat_Wheel"] = "Chat mouse wheel"

L["Enable_Chat_Bar"] = "Enable |cFFFFD700ChatBar|r chat bar"

L["Show_Chat_Bar_On_Alt"] = "Hide and show while holding {SUI_MODIFIER}"

L["Chat_Shortening"] = "Channels"

L["Enable_Channel_Shortening"] = "Enable channel abbreviations"

L["Chat_Appearance"] = "Appearance"



-- Native extensions

L["Extensions_Title"] = "Extensions"

L["PA_Title"] = "Cooldown Tracking"

L["PA_Description"] = "Tracks party abilities from observed casts."

L["PA_General"] = "General"

L["PA_ShowPlayer"] = "Show on player"

L["PA_Content"] = "Show"

L["PA_AllAbilities"] = "All abilities"

L["PA_CooldownAbilities"] = "Only on cooldown"

L["PA_CooldownOrActiveAbilities"] = "Only on cooldown or while active"

L["PA_Contexts"] = "Where to show"

L["PA_Position"] = "Position and display"

L["PA_CooldownEdge"] = "Show circular cooldown edge"

L["PA_Blizzard"] = "Default appearance"

L["PA_Compact"] = "Compact frames"

L["PA_Side"] = "Anchor side"

L["PA_Growth"] = "Growth direction"

L["PA_Left"] = "Left"

L["PA_Right"] = "Right"

L["PA_Up"] = "Up"

L["PA_Down"] = "Down"

L["PA_OffsetX"] = "X offset"

L["PA_OffsetY"] = "Y offset"

L["PA_AdaptiveTwoRows"] = "Adaptive two-row layout"
L["PA_AdaptiveTwoRowsDesc"] = "Fills each column from top to bottom. Odd-numbered icons go in the top row and even-numbered icons in the bottom row."
L["PA_Size"] = "Icon size"

L["PA_Spacing"] = "Spacing"

L["PA_PerRow"] = "Icons per row"

L["PA_Spells"] = "Spell settings"

L["PA_AddSpell"] = "Add spell"

L["PA_ConfigureSpells"] = "Configure spells"

L["PA_SpellID"] = "Spell ID"

L["PA_Class"] = "Class"

L["PA_Other"] = "Other"

L["PA_Default"] = "Defaults"

L["PA_ResetConfirm"] = "Restore the default spell list? Spells you added will be removed."

L["PA_Add"] = "Add"

L["PA_InvalidID"] = "Invalid spell ID."

L["PA_SelectSpell"] = "Select spell"

L["PA_Remove"] = "Remove"

L["PA_SpellEnabled"] = "Track"

L["PA_Cooldown"] = "Cooldown (sec., 0 = none)"

L["PA_Order"] = "Order"

L["PA_Show"] = "Show condition"

L["PA_IconSize"] = "This icon's size"

L["PA_Text"] = "Cooldown text"

L["PA_Glow"] = "Glow"

L["PA_GlowType"] = "Glow type"

L["PA_GlowWhen"] = "Glow when"

L["PA_GlowColor"] = "Glow color"

L["PA_GlowLines"] = "Glow lines"

L["PA_GlowSpeed"] = "Glow speed"

L["PA_GlowLength"] = "Length"

L["PA_GlowThickness"] = "Thickness"

L["PA_GlowOffsetX"] = "X offset"

L["PA_GlowOffsetY"] = "Y offset"

L["PA_GlowScale"] = "Scale"

L["PA_GlowBorder"] = "Border line"

L["PA_UseGlowColor"] = "Use custom color"

L["PA_WhileActive"] = "While active"

L["PA_Border"] = "Border"

L["PA_Pixel"] = "Pixel"

L["PA_AutoCast"] = "Autocast"

L["PA_ButtonGlow"] = "Button glow"

L["PA_Always"] = "Always"

L["PA_OnlyCooldown"] = "On cooldown"

L["PA_OnlyReady"] = "Ready"

L["PA_Arena"] = "Arena"

L["PA_Party"] = "Party"

L["PA_Raid"] = "Raid"



SarychUI.RegisterLocale("enUS", L)

end



do

-- UI string map: Russian source -> enUS

local M = {}

M["ui.unit_frames.show_blizzard_text"] = "Original Blizzard settings"

M["ui.unit_frames.hide_text"] = "SarychUI style"

M["ui.unit_frames.bfa_text"] = "Original Blizzard BFA settings"

M["ui.unit_frames.thousands_separator"] = "Thousands separator"

M["ui.unit_frames.thousands_separator_desc"] = "Show full health and resource values with commas separating thousands: 1234567 → 1,234,567. BFA style only."

M["ui.unit_frames.status_text_size"] = "Bar text size"

M["ui.unit_frames.status_text_scale"] = "Text scale"

M["ui.unit_frames.status_text_scale_desc"] = "Health and resource text size on bars. 100% is the original Blizzard size. Applies to all text indicator modes."

M["Последние 5 секунд красным"] = "Last 5 seconds in red"

M["Последние |cffff00005 секунд красными|r"] = "Last |cffff00005 seconds in red|r"

M["Показывать десятые секунды"] = "Show tenths of a second"

M["Показывать только минуты (1–10 мин)"] = "Show minutes only (1–10 min)"

M["Показывать минуты без секунд: например, 3м вместо 3:05. Округление как у таймеров от 10 минут; размер текста остаётся для 1–10 минут."] = "Show minutes without seconds, for example 3m instead of 3:05. Uses the same rounding as timers of 10 minutes or more and keeps the 1–10 minute text size."

M["ui.cc.timer_limit_enabled"] = "Limit timer display"

M["ui.cc.timer_limit"] = "Timer display limit (seconds)"

M["ui.cc.addon_management"] = "Addon management"

M["ui.cc.addon_timers"] = "Timers on other addons"

M["ui.cc.addon_timers_desc"] = "Show SarychUI cooldown numbers on this addon's widgets. This switch does not enable or disable the addon itself."

M["ui.cc.addon_timers_empty"] = "No third-party addons found."

M["Показывать десятые начиная с (сек.)"] = "Show tenths below (seconds)"

M["Исключения"] = "Exceptions"

M["ui.cc.show_tenths_exceptions"] = "Show exceptions"

M["Снимите отметку, чтобы в этом месте показывались только целые секунды."] = "Uncheck a location to show only whole seconds there."

M["Панели действий"] = "Action bars"

M["Панель питомца"] = "Pet action bar"

M["Панель стоек и форм"] = "Stance and shapeshift bar"

M["Книга заклинаний"] = "Spellbook"

M["Предметы в сумках и экипировке"] = "Bag and equipment items"

M["Ауры игрока"] = "Player auras"

M["Ауры на рамках персонажей"] = "Unit frame auras"

M["Ауры группы и рейда"] = "Party and raid auras"

M["Отслеживание аур"] = "Aura tracking"

M["Отслеживание перезарядок"] = "Cooldown tracking"

M["Таймеры и аксессуары арены"] = "Arena timers and trinkets"

M["Убывающая эффективность"] = "Diminishing returns"

M["Время существования призванных существ"] = "Summoned creature lifetime"

M["Внутренние перезарядки"] = "Internal cooldowns"

M["Иконки полос заклинаний"] = "Cast bar icons"

M["Остальные круговые таймеры"] = "Other cooldown swipes"



M["Смещение по горизонтали"] = "Horizontal offset"

M["Смещение уведомлений о добыче при показе полосы заклинания. Положительные значения сдвигают вправо, отрицательные — влево."] = "Loot notification offset while the cast bar is shown. Positive values move right; negative values move left."

M["Сверху минималистично"] = "Minimalist above"

M["Питомцы и призванные существа"] = "Pets and summoned creatures"

M["Иконки вместо индикаторов призванных существ"] = "Icons instead of summoned creature nameplates"

M["Заменяет видимые индикаторы распознанных питомцев и призванных существ иконками. Работает со стандартными и ElvUI-индикаторами. На старом клиенте случайно названные питомцы могут распознаваться после выбора цели, наведения или события боя."] = "Replaces visible nameplates of recognized pets and summons with icons. Supports classic and ElvUI plates. On legacy clients, randomly named pets may require targeting, mouseover or a combat event before identification."

M["Предикт восполнения ресурса"] = "Resource recovery prediction"

M["Показывает оставшееся восполнение маны только во время активной «Дисперсии». Прогноз уменьшается по мере действия эффекта и скрывается при его завершении. Работает на рамке персонажа и персональном индикаторе с включённым UnitFrameLayers."] = "Shows remaining mana recovery only while Dispersion is active. The prediction decreases as the effect progresses and disappears when it ends. Supports the player frame and personal plate with UnitFrameLayers enabled."

M["Стандартный вид иконок"] = "Standard icon appearance"

M["Квадратные иконки способностей игрока с полной текстурой без увеличения и обрезки. Размер задаётся полем «Размер иконки»."] = "Square player ability icons with the full texture, without zoom or cropping. Uses the Icon size setting."

M["ui.arena.bars.classic"] = "Classic"
M["ui.arena.choose_style"] = "Choose an arena frame style"
M["ui.arena.extra_title"] = "Additional arena features"
M["ui.arena.general"] = "General"
M["ui.arena.fill_settings"] = "Fill settings"
M["ui.arena.move"] = "Move"
M["ui.arena.reset_all_confirm"] = "Reset the %s style, frame positions and shared arena settings, including timers and trinkets? The other style will keep its settings."
M["ui.arena.bars.sides"] = "Side panels"
M["ui.arena.bars.trinkets"] = "Trinkets and racials"
M["ui.arena.bars.heightHint"] = "Height with both bars enabled. A single visible bar fills their combined height."
M["ui.arena.bars.fill"] = "Color and texture"
M["ui.arena.bars.protected"] = "Uninterruptible casts"
M["ui.arena.bars.spacing"] = "Scale and dimensions"
M["ui.arena.bars.title"] = "Gladius bars"
M["ui.arena.bars.section"] = "Edit bar"
M["ui.arena.bars.hp"] = "Health"
M["ui.arena.bars.mp"] = "Power"
M["ui.arena.bars.cast"] = "Casting"
M["ui.arena.bars.enabled"] = "Show bar"
M["ui.arena.bars.width"] = "Bar width"
M["ui.arena.bars.height"] = "Bar height"
M["ui.arena.bars.widthHint"] = "Width follows the frame until adjusted. Use Auto width to restore the link."
M["ui.arena.bars.format"] = "Value"
M["ui.arena.bars.size"] = "Text size"
M["ui.arena.bars.full"] = "Number"
M["ui.arena.bars.short"] = "Compact"
M["ui.arena.bars.percent"] = "Percent"
M["ui.arena.bars.pair"] = "Current / maximum"
M["ui.arena.bars.none"] = "Hidden"
M["ui.arena.bars.name"] = "Left label"
M["ui.arena.bars.inherit"] = "Use arena settings"
M["ui.arena.bars.fullName"] = "Player name"
M["ui.arena.bars.number"] = "Index · 1–5"
M["ui.arena.bars.spec"] = "Icon and specialization"
M["ui.arena.bars.specHint"] = "When used as the name, specialization only appears on the health bar."
M["ui.arena.bars.auto"] = "Auto width"
M["ui.arena.bars.spell"] = "Spell name"
M["ui.arena.bars.time"] = "Time remaining"
M["ui.arena.bars.remaining"] = "Remaining percentage"
M["ui.arena.bars.texture"] = "Texture"
M["ui.arena.bars.flat"] = "Solid"
M["ui.arena.bars.opacity"] = "Fill opacity, %"
M["ui.arena.bars.custom"] = "Custom fill color"
M["ui.arena.bars.color"] = "Fill color"
M["ui.arena.bars.trinket"] = "Trinket by color"
M["ui.arena.bars.trinketHint"] = "Green means ready. Red shows the remaining cooldown in seconds."
M["ui.arena_classic_font_size"] = "Default font size"

M["ui.loot_window"] = "Loot window"

M["ui.loot_adaptive_height"] = "Adjust height to loot count"

M["ui.loot_max_items"] = "Maximum items per page"



M["ui.options_077ad54da2"] = "Ability cooldown tracking"

M["+ Текст боя"] = "+ Combat Text"

M["- Текст боя"] = "- Combat Text"

M["/аыефсл"] = "/fstack"

M["/гильдия"] = "/guild"

M["/группа"] = "/party"

M["/крик"] = "/yell"

M["/кудщфв"] = "/reload"

M["/рейд"] = "/raid"

M["/сдуфк"] = "/clear"

M["/сказать"] = "/say"

M["/эмоция"] = "/emote"

M["ui.0_right_90_top_180_left_270_bottom_you_can_also__ca8d4c86"] = "0 = right, 90 = top, 180 = left, 270 = bottom. You can also drag the button on the minimap."

M["1-10 мин"] = "1-10 min"

M["< 60 сек"] = "< 60 sec"

M["< Текст боя"] = "< Combat Text"

M["> 10 мин"] = "> 10 min"

M["API обнаружен"] = "API detected"

M["ui.ctrl_left_click_a_tab_cffffd700copy_window_r_c5fa7205"] = "Ctrl + Left-Click a tab - |cFFFFD700copy window|r"

M["SarychUI Bags управляет банком"] = "SarychUI Bags controls the bank"

M["Baud Bag управляет банком"] = "Baud Bag controls the bank"

M["Режим сумок: классические, SarychUI сумка или Baud Bag"] = "Bag mode: classic, SarychUI bag, or Baud Bag"

M["Классические сумки WoW, SarychUI сумка или Baud Bag. Требуется /reload."] = "Classic WoW bags, SarychUI bag, or Baud Bag. Requires /reload."

M["Открыть настройки SarychUI сумки."] = "Open SarychUI bag settings."

M["ui.slots_per_row_bags_9ab1c606"] = "Slots per row (bags)"

M["ui.slots_per_row_bank_ddcd9b19"] = "Slots per row (bank)"

M["ui.layout_5d6e8294"] = "Layout"

M["ui.number_of_slots_in_one_row_of_the_bag_window_win_9bd13c84"] = "Number of slots in one row of the bag window. Window height adjusts automatically."

M["ui.number_of_slots_in_one_row_of_the_bank_window_wi_6e0811a8"] = "Number of slots in one row of the bank window. Window height adjusts automatically."

M["Открыть настройки Baud Bag."] = "Open Baud Bag settings."

M["Открыть настройки Baud Bag"] = "Open Baud Bag settings"

M["Настройки Baud Bag"] = "Baud Bag settings"

M["Поле поиска на окне основной сумки Baud Bag (слева от кнопки сортировки)"] = "Search field on the main Baud Bag window (left of the sort button)"

M["Кнопка на окне основной сумки Baud Bag"] = "Button on the main Baud Bag window"

M["Сортировать сумки"] = "Sort bags"

M["ui.sarychui_bag_6f4d87f0"] = "SarychUI bag"

M["ElvUI сумка"] = "SarychUI bag"

M["ID заклинания"] = "Spell ID"

M["ui.pvp_icons_bc0c1b5c"] = "PVP icons"

M["ui.pvp_timer_e22f7336"] = "PVP timer"

M["ui.sarychui_sets_the_angle_you_can_also_drag_the_bu_91caec5f"] = "SarychUI sets the angle; you can also drag the button on the minimap"

M["ui.shift_left_click_cffffd700set_raid_target_r_cd8707b9"] = "Shift + Left-Click |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t - |cFFFFD700Set Raid Target|r"

M["ui.shift_left_click_an_emblem_at_a_vendor_quantity__4f65d66d"] = "Shift+Left-Click an emblem at a vendor - quantity window. Purchases 1 per frame (no freeze)."

M["ui.slash_command_after_the_text_for_example_dance_o_c8e8b347"] = "Slash command after the text, e.g. /dance"

M["ui.tinterface_common_voicechat_speaker_14_14_0_0_t__b1baf0f3"] = "|TInterface\\COMMON\\VOICECHAT-SPEAKER:14:14:0:0|t Sound on exceptions"

M["|TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t Применить быстрые настройки оригинального интерфейса"] = "|TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t Apply quick settings for the default UI"

M["ui.tinterface_cursor_directions_14_14_0_0_t_achieve_e70d1ba9"] = "|TInterface\\CURSOR\\Directions:14:14:0:0|t Achievement auto-screenshots"

M["ui.tinterface_cursor_pvp_15_3_15_3_0_0_t_release_sp_59cc5fcf"] = "|TInterface\\CURSOR\\PVP:15.3:15.3:0:0|t Release spirit in PVP"

M["ui.tinterface_cursor_repairnpc_15_3_15_3_0_0_t_equi_da1fe9fe"] = "|TInterface\\CURSOR\\REPAIRNPC:15.3:15.3:0:0|t Equipment repair"

M["ui.tinterface_characterframe_ui_stateicon_22_22_0_0_39d775be"] = "|TInterface\\CharacterFrame\\UI-StateIcon:26:26:0:0:256:128:128:256:0:61|t Enable"

M["ui.tinterface_gossipframe_availablequesticon_14_14__52f6f76c"] = "|TInterface\\GossipFrame\\AvailableQuestIcon:14:14:0:0|t Quest automation"

M["ui.tinterface_gossipframe_trainergossipicon_14_14_0_4984ef1b"] = "|TInterface\\GossipFrame\\TrainerGossipIcon:14:14:0:0|t Auto-learn all abilities"

M["ui.tinterface_icons_spell_holy_summonchampion_14_14_bc0f8a6c"] = "|TInterface\\Icons\\Spell_Holy_SummonChampion:14:14:0:0|t Easy emblem buying"

M["ui.tinterface_minimap_tracking_flightmaster_17_17_0_0e210569"] = "|TInterface\\Minimap\\Tracking\\FlightMaster:17:17:0:0|t Flight times"

M["|TInterface\\PVPFrame\\PVP-ArenaPoints-Icon:15.4:15.4:0:0|t Показать ожидаемое количество очков арены"] = "|TInterface\\PVPFrame\\PVP-ArenaPoints-Icon:15.4:15.4:0:0|t Show expected arena points"

M["|cFFFFD700Пометка:|r "] = "|cFFFFD700Tip:|r "

M["ui.cffffd700tip_r_hold_the_keybind_to_open_the_whee_f059017d"] = "|cFFFFD700Tip:|r Hold the keybind to open the wheel. Release to close."

M["|cFFFFD700Пометка:|r Улучшает качество событий неймплейтов, повышает производительность и точность отображения арены."] = "|cFFFFD700Tip:|r Improves nameplate event quality, performance, and arena display accuracy."

M["|cFFFFD700Пометка:|r Улучшает качество событий неймплейтов, повышает производительность и точность отображения аур."] = "|cFFFFD700Tip:|r Improves nameplate event quality, performance, and aura display accuracy."

M["ui.cffffd700warlock_r_always_show_until_threshold_a0663dd5"] = "|cFFFFD700Warlock|r: always show until threshold (%)"

M["|cff1A9919Зеленый|r"] = "|cff1A9919Green|r"

M["|cff4A90E2Синий|r"] = "|cff4A90E2Blue|r"

M["|cff808080Когда индикатор ElvUI становится больше или меньше (например, цель ближе/дальше), иконки аур тоже чуть меняют размер.|r"] = "|cff808080When the ElvUI nameplate scales up or down (e.g. target closer/farther), aura icons scale slightly too.|r"

M["|cff9900FFФиолетовый|r"] = "|cff9900FFPurple|r"

M["|cffFFD700Золотой|r"] = "|cffFFD700Gold|r"

M["ui.cffff4444awesomewotlk_not_detected_r_cff808080st_3db2ae3e"] = "|cffff4444AwesomeWotlk not detected.|r |cff808080Status: System.|r"

M["Автор:"] = "Author:"

M["ui.automation_ef3f5a55"] = "Automation"

M["ui.quest_automation_9b8e89fc"] = "Quest automation"

M["ui.auto_learn_all_abilities_5e664afa"] = "Auto-learn all abilities"

M["ui.auto_sell_junk_at_vendors_89f0188e"] = "Auto-sell junk at vendors"

M["ui.achievement_auto_screenshots_5e9d2343"] = "Achievement auto-screenshots"

M["Адаптивно"] = "Adaptive"

M["Аддоны"] = "AddOns"

M["Активные фильтры"] = "Active filters"

M["ui.chat_animations_d31a304f"] = "Chat animations"

M["ui.anti_spam_window_1dbac502"] = "Anti-spam window"

M["ui.arena_cada76b8"] = "Arena"

M["Атиеш"] = "Atiesh"

M["Ауры"] = "Auras"

M["Ауры на индикаторах здоровья"] = "Nameplate Auras"

M["Ауры персонажа"] = "Character auras"

M["Ауры фреймов"] = "Frame Auras"

M["ui.base_tooltip_window_y_offset_e3188c0c"] = "Base tooltip window Y offset"

M["ui.base_y_offset_2476b6cb"] = "Base Y offset"

M["ui.target_and_focus_buffs_and_debuffs_grow_upward_f_060bb2a1"] = "Target and focus buffs and debuffs grow upward from the frame."

M["Без границы"] = "No border"

M["Битва начнется"] = "The battle will begin"

M["Блок валюты"] = "Currency block"

M["ui.side_panels_d0eaeda0"] = "Side panels"

M["ui.large_icons_centered_5e26f3ff"] = "Large icons centered"

M["Быстрая покупка"] = "Quick purchase"

M["ui.fast_scroll_293951b5"] = "Fast scroll"

M["ui.quick_actions_29fa2be4"] = "Quick actions"

M["Быстрые настройки Blizzard"] = "Blizzard quick settings"

M["ui.quick_status_report_to_chat_hold_cffffd700alt_r__337ba482"] = "Quick status report to chat: hold |cFFFFD700Alt|r and left-click an ability, HP/MP bar, or aura - handy for telling the group about readiness, resources, or effects."

M["Вал'анир"] = "Val'anyr"

M["Введите имя и нажмите «Сохранить»: текущие настройки скопируются в этот профиль, и он сразу станет активным."] = "Enter a name and press Save: current settings are copied into this profile and it becomes active immediately."

M["Введите текст для фильтрации"] = "Enter text to filter"

M["ui.vertical_position_769cbe51"] = "Vertical position"

M["ui.cast_icon_vertical_position_5dde7a79"] = "Cast icon vertical position"

M["ui.other_icon_vertical_position_ab3f910a"] = "Other icon vertical position"

M["ui.vertical_position_of_right_side_icons_mobility_o_bc6051af"] = "Vertical position of right-side icons (mobility/other) relative to the nameplate"

M["ui.vertical_position_of_center_icons_control_cast_c53c2af4"] = "Vertical position of center icons (control, cast)"

M["ui.vertical_offset_7c6782fb"] = "Vertical offset"

M["ui.vertical_offset_of_auras_from_the_top_of_the_fra_67c8c00e"] = "Vertical offset of auras from the top of the frame."

M["ui.vertical_offset_of_the_extra_exceptions_frame_331992de"] = "Vertical offset of the extra exceptions frame"

M["ui.player_combat_indicator_vertical_offset_f6498e5b"] = "Player combat indicator vertical offset"

M["ui.focus_combat_indicator_vertical_offset_4e683b56"] = "Focus combat indicator vertical offset"

M["ui.target_combat_indicator_vertical_offset_f3e679de"] = "Target combat indicator vertical offset"

M["ui.vertical_offset_of_player_abilities_relative_to__c2b512f7"] = "Vertical offset of player abilities relative to center icons"

M["ui.incoming_damage_text_vertical_offset_20cdd40b"] = "Incoming damage text vertical offset"

M["ui.healing_text_vertical_offset_2e15e1d8"] = "Healing text vertical offset"

M["ui.damage_text_vertical_offset_31b05d57"] = "Damage text vertical offset"

M["Вертикальное смещение фрейма баффов (относительно правого верхнего угла)"] = "Buff frame vertical offset (from top-right corner)"

M["ui.player_frame_vertical_offset_3b0c8bb6"] = "Player frame vertical offset"

M["ui.system_message_frame_vertical_offset_ef03980e"] = "System message frame vertical offset"

M["ui.boss_message_frame_vertical_offset_769b45ba"] = "Boss message frame vertical offset"

M["ui.focus_frame_vertical_offset_28c9aa48"] = "Focus frame vertical offset"

M["ui.target_frame_vertical_offset_49088333"] = "Target frame vertical offset"

M["ui.focus_an_arena_frame_with_cffffd700right_click_r_474592ee"] = "Focus an arena frame with |cFFFFD700Right-Click|r"

M["ui.focus_with_modifier_left_click_d02a9468"] = "Focus with Modifier + Left-Click"

M["ui.minimap_element_visibility_7d4ad6d8"] = "Minimap element visibility"

M["ui.visual_improvements_dbe067b7"] = "Visual improvements"

M["ui.enables_a_dota_style_chat_wheel_hold_the_bound_k_72ec1976"] = "Enables a Dota-style chat wheel: hold the bound key to open the phrase wheel."

M["ui.enables_system_error_interception_hide_exception_a533c002"] = "Enables system error interception: hide/exception lists, timings, and an extra frame. Without this, other filter settings do nothing."

M["ui.enable_a54eaf37"] = "Enable"

M["Включить VIP команды в контекстном меню чата"] = "Enable VIP commands in the chat context menu"

M["ui.enable_focuser_dec5df90"] = "Enable focuser"

M["ui.enable_quest_automation_d958c908"] = "Enable quest automation"

M["ui.enable_automatic_chat_text_fade_out_d1d0f30b"] = "Enable automatic chat text fade-out"

M["ui.enable_auto_learning_all_available_trainer_abili_c6d03eed"] = "Enable auto-learning all available trainer abilities while holding a modifier key"

M["ui.enable_hotkey_for_automatic_channel_selection_pa_040bae88"] = "Enable hotkey for automatic channel selection (party/raid/battleground/arena)"

M["ui.enable_hotkey_for_yell_chat_7cad0170"] = "Enable hotkey for yell chat"

M["ui.enable_hotkey_for_say_chat_8ec72e86"] = "Enable hotkey for say chat"

M["ui.enable_extra_frame_7d3ac481"] = "Enable extra frame"

M["Включить изменение позиции и масштаба фрейма баффов персонажа"] = "Enable character buff frame position and scale changes"

M["ui.enable_minimap_position_changes_4c605c35"] = "Enable minimap position changes"

M["ui.enable_icons_in_the_tooltip_window_93f56a27"] = "Enable icons in the tooltip window"

M["ui.enable_or_disable_all_chat_hotkeys_fef695d7"] = "Enable or disable all chat hotkeys"

M["ui.enable_or_disable_the_module_ce99024f"] = "Enable or disable the module"

M["ui.enable_or_disable_the_chat_panel_6231f59e"] = "Enable or disable the chat panel"

M["ui.enable_chat_fade_out_f1a4afbf"] = "Enable chat fade-out"

M["ui.enable_chat_wheel_2bf2f8fd"] = "Enable chat wheel"

M["ui.enable_chat_copy_via_ctrl_left_click_on_a_chat_t_be335f9e"] = "Enable chat copy via Ctrl + Left-Click on a chat tab"

M["ui.enable_module_b623b573"] = "Enable module"

M["ui.enable_combat_text_processing_healing_and_damage_68021d30"] = "Enable combat text processing (healing and damage)"

M["ui.enable_damage_text_processing_lines_starting_wit_6c02198e"] = "Enable damage text processing (lines starting with <)"

M["Включить отображение иконок расовых способностей"] = "Enable racial ability icons"

M["Включить отображение иконок тринкетов"] = "Enable trinket icons"

M["ui.enable_timers_on_cast_bars_fbf818d1"] = "Enable timers on cast bars"

M["ui.castbar_tick_marks"] = "Spell tick marks"

M["ui.show_castbar_tick_marks"] = "Show spell tick marks"

M["ui.vertical_tick_marks_on_channeled_spells_same_ide_1110cd00"] = "Vertical tick marks on channeled spells (same idea as Gnosis)."

M["ui.show_ticks_on_player_target_and_focus_channeled__134fb19e"] = "Show ticks on player, target, and focus channeled spells."

M["ui.ticks_on_the_player_cast_bar_f635e56e"] = "Ticks on the player cast bar"

M["ui.ticks_on_the_target_cast_bar_bb2f0d31"] = "Ticks on the target cast bar"

M["ui.ticks_on_the_focus_cast_bar_988f412a"] = "Ticks on the focus cast bar"

M["ui.tick_color_65da6335"] = "Tick color"

M["ui.color_of_the_vertical_tick_marks_on_the_channel__4b22d224"] = "Color of the vertical tick marks on the channel bar."

M["ui.thickness_3c149a80"] = "Thickness"

M["ui.width_of_each_vertical_tick_mark_2725e403"] = "Width of each vertical tick mark."

M["ui.enable_awesomewotlk_support_682ef994"] = "Enable AwesomeWotlk support"

M["ui.enable_transparency_33d8cb9a"] = "Enable transparency"

M["Включить прозрачность от дистанции"] = "Enable distance-based transparency"

M["Включить расовую способность"] = "Enable racial ability"

M["ui.enable_hiding_00e7e1b5"] = "Enable hiding"

M["ui.enable_incoming_damage_text_offset_lines_startin_f4c0bc6b"] = "Enable incoming damage text offset (lines starting with -)"

M["ui.enable_healing_text_offset_lines_starting_with_6ea6fad1"] = "Enable healing text offset (lines starting with +)"

M["ui.enable_bag_sorting_c5d4fbe4"] = "Enable bag sorting"

M["ui.enable_search_bar_7567b8b3"] = "Enable search bar"

M["Включить тринкеты"] = "Enable trinkets"

M["ui.enable_tooltip_at_cursor_02992a7b"] = "Enable tooltip at cursor"

M["ui.enable_class_color_mentions_8f666276"] = "Enable class color mentions"

M["Включить фильтр"] = "Enable filter"

M["Включить фильтрацию сообщений в чате"] = "Enable chat message filtering"

M["ui.enable_emoji_fc883107"] = "Enable emoji"

M["Включить/выключить "] = "Enable/Disable "

M["ui.appearance_c407960b"] = "Appearance"

M["ui.bag_layout_settings"] = "Layout settings"

M["ui.bags.position_settings"] = "Position settings"

M["ui.bags.position_hint"] = "Enable to use fixed bag and bank positions. After reloading the interface, windows will use the coordinates set here. When disabled, positions are saved after dragging the windows."

M["ui.deep_settings"] = "Advanced settings"

M["ui.map_navigation"] = "Map controls"

M["ui.map_panning"] = "Panning"

M["ui.map_behavior"] = "Map behavior"

M["ui.map_zone_tooltip"] = "Zone tooltip"

M["ui.map_zone_tooltip_enable"] = "Show zone information on mouseover"

M["ui.map_fog"] = "Fog of war"

M["ui.options_775b5d4be3"] = "SarychUI map settings"

M["Внешний курсор"] = "Outer cursor"

M["Воин"] = "Warrior"

M["ui.play_a_sound_when_exceptions_appear_f5a4550e"] = "Play a sound when exceptions appear"

M["Восстановить фильтры по умолчанию"] = "Restore default filters"

M["ui.temporary_window_to_prevent_repeated_identical_m_0b74dd94"] = "Temporary window to prevent repeated identical messages (seconds)"

M["ui.animation_time_a171576d"] = "Animation time"

M["ui.animation_time_sec_c17fb702"] = "Animation time (sec)"

M["ui.visibility_time_7728fd5f"] = "Visibility time"

M["ui.how_long_a_message_stays_visible_before_fading_s_426eb11a"] = "How long a message stays visible before fading (seconds)"

M["ui.fade_in_out_time_for_text_indicators_seconds_61038a21"] = "Fade in/out time for text indicators (seconds)"

M["ui.how_long_chat_messages_stay_visible_seconds_37bc27b4"] = "How long chat messages stay visible (seconds)"

M["ui.floating_combat_text_98aee2fe"] = "Floating combat text"

M["Вспышка света"] = "Flash of Light"

M["ui.incoming_damage_healing_proc_text_364880e4"] = "Incoming: damage, healing, proc text"

M["Вы должны подождать;Нет места."] = "You must wait;Inventory is full."

M["ui.choose_a_modifier_key_for_focuser_f227e70c"] = "Choose a modifier key for Focuser"

M["ui.choose_a_modifier_key_for_quest_automation_20d70ca5"] = "Choose a modifier key for quest automation"

M["ui.choose_a_modifier_key_for_auto_learning_held_whi_0ff5cc2d"] = "Choose a modifier key for auto-learning (held while the trainer window is open)"

M["ui.choose_a_modifier_key_for_repair_a4e4cc9e"] = "Choose a modifier key for repair"

M["ui.choose_a_mouse_button_for_moving_windows_e71188c8"] = "Choose a mouse button for moving windows"

M["Выберите профиль"] = "Select profile"

M["Выбрать профиль"] = "Choose profile"

M["ui.highlights_dispellable_buffs_on_target_and_focus_e18eea88"] = "Highlights dispellable buffs on target and focus (magic effects)"

M["ui.disabling_the_module_switches_indicators_to_clas_6bccb1d6"] = "Disabling the module switches indicators to classic WoW and requires a reload."

M["ui.icon_height_7784ef6f"] = "Icon height"

M["ui.player_ability_rectangular_icon_height_211f6c2e"] = "Player ability rectangular icon height"

M["ui.horizontal_position_61d6f187"] = "Horizontal position"

M["ui.cast_icon_horizontal_position_right_of_control_6718062b"] = "Cast icon horizontal position (right of control)"

M["ui.other_icon_horizontal_position_right_of_mobility_d9a92a09"] = "Other icon horizontal position (right of mobility)"

M["Горизонтальная позиция иконок справа (mobility/other) от неймплейта"] = "Horizontal position of right-side icons (mobility/other) relative to the nameplate"

M["ui.player_combat_indicator_horizontal_offset_b8b4902e"] = "Player combat indicator horizontal offset"

M["ui.focus_combat_indicator_horizontal_offset_725ca9be"] = "Focus combat indicator horizontal offset"

M["ui.target_combat_indicator_horizontal_offset_4f3c79b8"] = "Target combat indicator horizontal offset"

M["ui.incoming_damage_text_horizontal_offset_ab4c9d31"] = "Incoming damage text horizontal offset"

M["ui.healing_text_horizontal_offset_0a6cec43"] = "Healing text horizontal offset"

M["ui.damage_text_horizontal_offset_57302fae"] = "Damage text horizontal offset"

M["Горизонтальное смещение фрейма баффов (относительно правого верхнего угла)"] = "Buff frame horizontal offset (from top-right corner)"

M["ui.player_frame_horizontal_offset_3f787562"] = "Player frame horizontal offset"

M["ui.focus_frame_horizontal_offset_e352e819"] = "Focus frame horizontal offset"

M["ui.target_frame_horizontal_offset_b338c1be"] = "Target frame horizontal offset"

M["ui.hotkeys_13b0a5cc"] = "Hotkeys"

M["ui.border_6eeed8a0"] = "Border"

M["ui.griffons_5a1491cb"] = "Griffons"

M["Громовая ярость"] = "Thunderfury"

M["Громовой утёс"] = "Thunder Bluff"

M["Даларан"] = "Dalaran"

M["Дарнасс"] = "Darnassus"

M["Делает арена фреймы полупрозрачными (50%), когда противник дальше 40 ярдов.\\n\\nРаботает только с AwesomeWotlk."] = "Makes arena frames semi-transparent (50%) when the enemy is farther than 40 yards.\\n\\nRequires AwesomeWotlk."

M["ui.makes_blizzard_windows_movable_drag_to_move_cont_4272ff82"] = "Makes Blizzard windows movable. Drag to move, Control+Mouse Wheel to scale, Control+Click to toggle saved position."

M["Деньги"] = "Money"

M["ui.message_fade_out_animation_duration_seconds_41f1cace"] = "Message fade-out animation duration (seconds)"

M["ui.chat_fade_out_animation_duration_66f69bc3"] = "Chat fade-out animation duration"

M["ui.chat_fade_out_animation_duration_sec_f2bee419"] = "Chat fade-out animation duration (sec)"

M["ui.chat_fade_in_animation_duration_a76e4b0f"] = "Chat fade-in animation duration"

M["ui.chat_fade_in_animation_duration_sec_e068c480"] = "Chat fade-in animation duration (sec)"

M["ui.for_cffffd700warlocks_r_always_show_cffffd700tar_a08386de"] = "For |cFFFFD700Warlocks|r, always show |cFFFFD700target|r health percent while health is above the set threshold"

M["Для применения режима сумок требуется перезагрузка интерфейса."] = "Applying the bag mode requires a UI reload."

M["ui.until_doors_open_8746f383"] = "Time until doors open"

M["Добавить"] = "Add"

M["Добавить в список скрытия"] = "Add to hide list"

M["ui.add_spell_7324ee9c"] = "Add spell"

M["ui.add_exception_c41bd283"] = "Add exception"

M["ui.add_exception_item_id_3880a256"] = "Add exception (item ID)"

M["Добавить фильтр"] = "Add filter"

M["ui.adds_a_font_size_menu_6_20_to_the_chat_tab_menu_a7d6e22c"] = "Adds a font size menu (6-20) to the chat tab menu."

M["ui.loot_903cc320"] = "Loot"

M["ui.fraction_of_nameplate_height_added_to_the_vertic_2b5550e2"] = "Fraction of nameplate height added to the vertical offset of right-side icons. Only if \"Right-side icons\" is enabled."

M["ui.fraction_of_nameplate_height_added_to_the_vertic_4513528e"] = "Fraction of nameplate height added to the vertical offset of center icons. Only if \"Large icons centered\" is enabled."

M["Доля высоты якоря, добавляемая к вертикальному смещению иконок игрока. Работает только если включено «Способности игрока»."] = "Fraction of anchor height added to the vertical offset of player icons. Only if \"Player abilities\" is enabled."

M["ui.fraction_of_nameplate_width_added_to_the_horizon_37b4234a"] = "Fraction of nameplate width added to the horizontal offset of right-side icons. Only if \"Right-side icons\" is enabled."

M["ui.fraction_of_nameplate_width_added_to_the_horizon_81c4438e"] = "Fraction of nameplate width added to the horizontal offset of center icons. Only if \"Large icons centered\" is enabled."

M["Доля ширины якоря, добавляемая к горизонтальному смещению иконок игрока. Работает только если включено «Способности игрока»."] = "Fraction of anchor width added to the horizontal offset of player icons. Only if \"Player abilities\" is enabled."

M["ui.extra_d51dd676"] = "Extra"

M["ui.further_shift_player_ability_icons_based_on_name_cd15cf79"] = "Further shift player ability icons based on nameplate size."

M["ui.further_shift_right_side_icons_based_on_nameplat_36c6039f"] = "Further shift right-side icons based on nameplate size."

M["ui.further_shift_center_icons_based_on_nameplate_si_82a6a3fb"] = "Further shift center icons based on nameplate size."

M["ui.extra_fps_indicator_vertical_offset_from_the_bas_0d065096"] = "Extra FPS indicator vertical offset from the base position"

M["ui.extra_fps_indicator_horizontal_offset_from_the_b_b82e5264"] = "Extra FPS indicator horizontal offset from the base position"

M["ui.extra_indicator_offset_for_rogue_vs_normal_mobs__8f6def7f"] = "Extra indicator offset for Rogue vs normal mobs (pixels)"

M["ui.extra_indicator_offset_for_elite_rare_and_boss_u_1aa497f3"] = "Extra indicator offset for elite, rare, and boss units (pixels)"

M["ui.extra_tooltip_y_offset_when_the_pet_action_bar_i_f25b3718"] = "Extra tooltip Y offset when the pet action bar is visible"

M["Дополнительное смещение поверх базовой позиции по кругу (phraseDistance + угол)."] = "Extra offset on top of the base circular position (phraseDistance + angle)."

M["ui.extra_chat_features_86a7ccac"] = "Extra chat features"

M["Дополнительный отступ курсора от края слайсов, чтобы не терять фокус сектора."] = "Extra cursor padding from slice edges so sector focus is not lost."

M["ui.extra_error_frame_5571a4e3"] = "Extra error frame"

M["Достижение"] = "Achievement"

M["Доступно только при обнаруженном AwesomeWotlk (Система)."] = "Only available when AwesomeWotlk is detected (System)."

M["ui.other_001f75c6"] = "Other"

M["ui.echo_exception_text_to_chat_1698f29c"] = "Echo exception text to chat"

M["ui.if_you_close_the_bottom_loot_roll_window_the_oth_68ed5d00"] = "If you close the bottom loot roll window, the others shift down instead of floating in mid-air."

M["ui.if_checked_completed_quests_are_turned_in_automa_5f531398"] = "If checked, completed quests are turned in automatically|n|nQuests that require you to pay gold will not be turned in automatically!"

M["ui.if_checked_available_quests_are_accepted_automat_bcf045d7"] = "If checked, available quests are accepted automatically"

M["ui.if_checked_a_screenshot_is_taken_automatically_w_64f3431d"] = "If checked, a screenshot is taken automatically when you earn an achievement (1 second delay)"

M["ui.if_checked_you_no_longer_need_to_type_delete_whe_1fd04e3c"] = "If checked, you no longer need to type DELETE when destroying rare items.|n|nItem links also appear in all destroy confirmation windows."

M["ui.if_checked_your_gear_is_repaired_automatically_w_4401d1d4"] = "If checked, your gear is repaired automatically when you talk to a suitable vendor"

M["Если флажок установлен, то вы будете автоматически покидать тело после смерти на поле битвы.\\n\\nОднако, вы не возродитесь автоматически, если у вас есть возможность самовоскрешения (камень души, реинкарнация и т. д.)."] = "If checked, you automatically release spirit after dying in a battleground.\\n\\nYou will not auto-release if you can self-resurrect (soulstone, reincarnation, etc.)."

M["ui.if_checked_hold_a_modifier_to_automate_turning_i_9d8bd8d8"] = "If checked, hold a modifier to automate turning in and/or accepting quests.|n|nIf unchecked, holding the modifier blocks quest automation"

M["ui.if_checked_hold_a_modifier_to_repair_n_nif_unche_f1f52f7c"] = "If checked, hold a modifier to repair.|n|nIf unchecked, repair runs automatically, but holding the modifier blocks repair"

M["Жрец"] = "Priest"

M["Журнал"] = "Log"

M["ui.load_per_button_settings_da9cf32b"] = "Load per-button settings"

M["ui.hide_delay_sec_876f99f1"] = "Hide delay (sec)"

M["ui.replace_cffffd700esc_cancel_r_with_cffffd700ok_r_a26b5667"] = "Replace |cFFFFD700ESC/Cancel|r with |cFFFFD700OK|r in the default options window"

M["ui.replaces_text_emoticons_in_chat_with_icons_8c0056be"] = "Replaces text emoticons in chat with icons."

M["Запасной отступ курсора"] = "Fallback cursor padding"

M["Затемнение текстур интерфейса"] = "Interface texture darkening"

M["Затемняет текстуры интерфейса Blizzard выбранным цветом"] = "Darkens Blizzard interface textures with the selected color"

M["Защитник Ледяных Пустошей"] = "Defender of the Frozen Wastes"

M["ui.game_notifications_fe17712d"] = "Game notifications"

M["ui.player_f54f58cf"] = "Player"

M["Игрок: насколько растут"] = "Player: growth amount"

M["Игрок: предел роста"] = "Player: growth cap"

M["ui.player_height_offset_fb7fb1d6"] = "Player: height offset"

M["ui.player_width_offset_567c8644"] = "Player: width offset"

M["ui.y_axis_position_adjustment_7a98960a"] = "Y-axis position adjustment"

M["ui.boss_notification_message_frame_06f631c4"] = "Boss notification message frame"

M["ui.modify_incoming_healing_248e5eff"] = "Modify incoming healing"

M["ui.modify_incoming_damage_3280ebff"] = "Modify incoming damage"

M["ui.change_character_aura_layout_b7eccd72"] = "Change character aura layout"

M["ui.change_minimap_layout_0e98428c"] = "Change minimap layout"

M["ui.change_frame_layout_15df02f4"] = "Change frame layout"

M["ui.modify_combat_text_7190c89c"] = "Modify combat text"

M["ui.modify_proc_text_869095c0"] = "Modify proc text"

M["ui.changes_the_scale_of_enemy_arena_frames_deae5396"] = "Changes the scale of enemy arena frames"

M["ui.changes_the_scale_of_trinket_and_racial_ability__0874beee"] = "Changes the scale of trinket and racial ability icons"

M["ui.changes_the_position_and_width_of_the_raid_boss__4742cf1e"] = "Changes the position and width of the raid boss message frame"

M["ui.icons_f52d3f2f"] = "Icons"

M["ui.right_side_icons_1e27bd5d"] = "Right-side icons"

M["ui.combat_indicator_302a8b8d"] = "Combat indicator"

M["Индикаторы здоровья"] = "Health Indicators"

M["Инструменты"] = "Tools"

M["ui.interface_517c6d91"] = "Interface"

M["Информация"] = "Information"

M["ui.exceptions_always_stay_at_the_start_of_the_main__5c82d7e7"] = "Exceptions always stay at the start of the main bag. The Hearthstone always occupies the first slot."

M["ui.use_awesomewotlk_0cb182c4"] = "Use AwesomeWotlk"

M["Использовать на всех персонажах"] = "Use on all characters"

M["Исправление залипания стандартных Blizzard Boss1-Boss5 TargetFrame"] = "Fix stuck default Blizzard Boss1-Boss5 TargetFrames"

M["Исправлять залипание фреймов боссов"] = "Fix stuck boss frames"

M["Новые сообщения сразу встают в раскладку и мягко въезжают снизу (как slide-in в CleanerChat / Glass), без наложения текста. Требуется /reload."] = "New messages take their place in the layout and gently slide in from below (like CleanerChat / Glass slide-in), with no overlapping text. Requires /reload."

M["Для применения плавного появления сообщений требуется перезагрузка интерфейса."] = "A UI reload is required to apply smooth message appear."

M["Длительность анимации сдвига новых сообщений"] = "Duration of the new-message slide animation"

M["Появление текста"] = "Text appear"

M["Плавное появление сообщений"] = "Smooth message appear"

M["Новые сообщения плавно проявляются (как в CleanerChat / Glass): fade-in и мягкий сдвиг чата"] = "New messages fade in smoothly (like CleanerChat / Glass): fade-in and a soft chat slide"

M["Длительность появления (сек)"] = "Appear duration (sec)"

M["Длительность анимации появления нового сообщения"] = "Duration of the new-message appear animation"

M["ui.text_fade_out_695d55d7"] = "Text fade-out"

M["ui.send_channel_d03792b0"] = "Send channel"

M["Карта мира"] = "World Map"

M["ui.modifier_key_47d87a5e"] = "Modifier key"

M["Классическая WoW"] = "Classic WoW"

M["Классическая карта WoW"] = "Classic WoW Map"

M["Стандартный внешний вид"] = "Default appearance"

M["ui.class_rules_for_percent_display_e60e5762"] = "Class rules for percent display"

M["Кнал \\\"%s\\\" , заблокирован."] = "Channel \"%s\" is locked."

M["Кнал \\\"%s\\\" , разблокирован."] = "Channel \"%s\" is unlocked."

M["ui.chat_wheel_keybind_282669b7"] = "Chat wheel keybind"

M["ui.mouse_button_for_moving_123aad3c"] = "Mouse button for moving"

M["ui.button_on_the_main_backpack_window_d965220e"] = "Button on the main backpack window"

M["ui.addon_buttons_a8b1a2a2"] = "AddOn buttons"

M["ui.when_this_text_is_in_the_edit_box_the_emoji_pick_180e3449"] = "When this text is in the edit box, the emoji picker opens. Choosing an emoji replaces the trigger with its code."

M["ui.keep_the_wheel_on_screen_permanently_useful_for__177c09fe"] = "Keep the wheel on screen permanently. Useful for layout and setup."

M["ui.cffffd700_clear_r_command_to_clear_chat_839d8607"] = "|cFFFFD700/clear|r command to clear chat"

M["ui.copy_cde00b19"] = "Copy"

M["Красить полосу здоровья арены в цвет класса противника"] = "Color arena health bars by enemy class"

M["ui.where_to_send_the_phrase_on_keybind_release_adap_f607e4eb"] = "Where to send the phrase on keybind release. Adaptive: raid -> party -> say."

M["Левая кнопка мыши"] = "Left mouse button"

M["Луносвет"] = "Silvermoon City"

M["ui.easy_item_destruction_a21a8503"] = "Easy item destruction"

M["Маг"] = "Mage"

M["Макс. радиус курсора"] = "Max cursor radius"

M["Макс. ширина фразы"] = "Max phrase width"

M["ui.maximum_boss_message_frame_width_in_pixels_f57756aa"] = "Maximum boss message frame width in pixels"

M["ui.maximum_amount_c742e541"] = "Maximum amount"

M["ui.maximum_player_abilities_shown_under_center_eb282904"] = "Maximum player abilities shown under center"

M["Максимальное расстояние курсора от центра (0 = автоматически)."] = "Maximum cursor distance from center (0 = automatic)."

M["Максимум, на сколько могут вырасти иконки игрока. Например 0.10 = не больше +10% к обычному размеру."] = "Maximum growth for player icons. E.g. 0.10 = no more than +10% of normal size."

M["Максимум, на сколько могут вырасти центральные иконки. Например 0.08 = не больше +8% к обычному размеру."] = "Maximum growth for center icons. E.g. 0.08 = no more than +8% of normal size."

M["ui.scale_e037e967"] = "Scale"

M["ui.fps_scale_5c092526"] = "FPS scale"

M["Масштаб выбранной фразы"] = "Selected phrase scale"

M["Масштаб выбранной фразы (1.0 = без увеличения)."] = "Selected phrase scale (1.0 = no zoom)."

M["ui.icon_scale_f9e60300"] = "Icon scale"

M["ui.aura_icon_scale_0_5_2_0_5d50bf2b"] = "Aura icon scale (0.5-2.0)"

M["ui.combat_indicator_scale_0_3_30_1_0_100_2_0_200_69def275"] = "Combat indicator scale (0.3 = 30%, 1.0 = 100%, 2.0 = 200%)"

M["Масштаб фрейма баффов"] = "Buff frame scale"

M["ui.frame_scale_6bfd4954"] = "Frame scale"

M["Масштаб фреймов (0.5 = 50%, 1.0 = 100%, 2.0 = 200%)"] = "Frame scale (0.5 = 50%, 1.0 = 100%, 2.0 = 200%)"

M["Менять размер иконок способностей игрока, когда меняется размер индикатора ElvUI."] = "Resize player ability icons when the ElvUI nameplate size changes."

M["ui.resize_center_icons_control_cast_when_the_elvui__21f50f0c"] = "Resize center icons (control/cast) when the ElvUI nameplate size changes."

M["ui.minimap_0caefe45"] = "Minimap"

M["Мне это нужно"] = "Need"

M["Модули"] = "Modules"

M["ui.default_loot_roll_buttons_show_how_many_players__24676001"] = "Default loot roll buttons show how many players chose that option."

M["Набор в гильдии"] = "Guild recruitment"

M["ui.for_example_quest_completion_notifications_8918fbb8"] = "For example, quest completion notifications."

M["Насколько иконки игрока увеличиваются вместе с индикатором. 0 - размер почти не меняется, 1 - растут почти как сам индикатор."] = "How much player icons grow with the nameplate. 0 - size barely changes, 1 - grow nearly like the nameplate itself."

M["ui.how_much_center_icons_grow_with_the_nameplate_0__df28993b"] = "How much center icons grow with the nameplate. 0 - size barely changes, 1 - grow nearly like the nameplate itself."

M["ui.arena_frame_settings_aca20932"] = "Arena frame settings"

M["ui.settings_985b5e0f"] = "Settings"

M["ui.settings_for_automatic_screenshots_on_achievemen_c4fdcb84"] = "Settings for automatic screenshots on achievements"

M["ui.settings_for_auto_learning_all_available_trainer_73d06575"] = "Settings for auto-learning all available trainer abilities"

M["ui.settings_for_automatic_spirit_release_after_pvp__384ac560"] = "Settings for automatic spirit release after PVP death"

M["ui.settings_for_automatic_quest_accept_and_turn_in_fd524cf9"] = "Settings for automatic quest accept and turn-in"

M["ui.settings_for_automatic_equipment_repair_63e48fb9"] = "Settings for automatic equipment repair"

M["Настройки затемнения текстур интерфейса Blizzard"] = "Settings for darkening Blizzard interface textures"

M["ui.fps_indicator_settings_while_alt_is_held_5b753e01"] = "FPS indicator settings while {SUI_MODIFIER} is held"

M["ui.combat_indicator_settings_2df3007e"] = "Combat indicator settings"

M["ui.button_settings_3f16a9fc"] = "Button settings"

M["ui.settings_for_combat_text_starting_with_damage_on_bf4a0f1a"] = "Settings for combat text starting with '<' (damage on the player)"

M["ui.display_settings_91ae2667"] = "Display settings"

M["ui.settings_for_timers_on_spell_cast_bars_fc2652df"] = "Settings for timers on spell cast bars"

M["ui.blizzard_window_move_settings_76817d68"] = "Blizzard window move settings"

M["ui.tooltip_position_and_instant_hide_settings_f67a64db"] = "Tooltip position and instant hide settings"

M["ui.combat_text_offset_and_hide_settings_healing_dam_1b3c3367"] = "Combat text offset and hide settings (healing, damage)"

M["ui.settings_for_combat_text_starting_with_healing_43350f9f"] = "Settings for combat text starting with '+' (healing)"

M["ui.settings_for_combat_text_starting_with_damage_f1a1c38f"] = "Settings for combat text starting with '-' (damage)"

M["ui.zone_text_settings_848cc28a"] = "Zone text settings"

M["ui.raid_boss_event_notification_settings_0f4ae846"] = "Raid boss event notification settings"

M["ui.mouse_control_settings_c601f0a9"] = "Mouse control settings"

M["ui.focus_target_settings_f315d58d"] = "Focus target settings"

M["Не выбрано"] = "None selected"

M["Не обнаружен"] = "Not detected"

M["Не откажусь"] = "Greed"

M["Не отображать"] = "Do not display"

M["Необходимо перезагрузить интерфейс, чтобы применить изменения."] = "A UI reload is required to apply the changes."

M["Нет Lua-маркера"] = "No Lua marker"

M["Нету"] = "None"

M["ui.page_number_56f18b2b"] = "Page number"

M["Обзор"] = "Overview"

M["ui.chat_bubbles_d38e3070"] = "Chat bubbles"

M["Обнаружен"] = "Detected"

M["ui.refresh_button_list_e5228731"] = "Refresh button list"

M["Оборона"] = "Defense"

M["ui.countdown_1f080ebd"] = "Countdown"

M["Общая"] = "General"

M["Общий"] = "General"

M["ui.announce_with_cffffd700alt_r_left_click_a4f79170"] = "Announce with |cFFFFD700Alt|r + Left-Click"

M["ui.announce_buffs_and_debuffs_89fe5ee8"] = "Announce buffs and debuffs"

M["ui.announce_health_and_mana_a102e915"] = "Announce health and mana"

M["ui.announce_ability_status_bb5cdbb2"] = "Announce ability status"

M["Огненный шар"] = "Fireball"

M["Один и тот же профиль будет автоматически применяться ко всем персонажам (как в Details)."] = "The same profile is applied automatically to all characters (like Details)."

M["Ожидает неймплейты"] = "Waiting for nameplates"

M["ui.bank_window_100c00b8"] = "Bank window"

M["ui.chat_tooltip_window_373a9c2a"] = "Chat tooltip window"

M["ui.player_bag_window_bc5f6679"] = "Player bag window"

M["ui.chat_window_f5d1e5ea"] = "Chat window"

M["ui.color_player_names_by_class_when_they_are_mentio_325cbe24"] = "Color player names by class when they are mentioned."

M["ui.color_mentioned_player_names_by_class_in_speech__3b0345ca"] = "Color mentioned player names by class in speech bubbles above characters.\n\n|cffff8080Affects performance:|r bubbles are unnamed frames with no events, so they must be found by polling WorldFrame several times per second. If bubble emojis are already enabled, there is no extra cost."

M["ui.color_mentioned_player_names_by_class_in_the_cha_104444c3"] = "Color mentioned player names by class in the chat window."

M["Оргриммар"] = "Orgrimmar"

M["ui.original_errors_are_only_visible_while_holding_c_45628329"] = "Original errors are only visible while holding {SUI_MODIFIER}"

M["ui.general_d40de76d"] = "General"

M["ui.main_11355a29"] = "Main"

M["Ответить"] = "Reply"

M["ui.a_separate_block_for_important_errors_you_still__838c4763"] = "A separate block for important errors you still want to see with the filter on - e.g. \"Inventory is full\" or \"You must wait\" - so they are not lost among other messages."

M["ui.disable_combat_text_on_the_cffffd700player_r_fra_a0a8fca4"] = "Disable combat text on the |cFFFFD700player|r frame"

M["ui.disable_combat_text_on_the_cffffd700pet_r_frame_07302073"] = "Disable combat text on the |cFFFFD700pet|r frame"

M["ui.opens_the_emoji_picker_when_the_set_text_is_type_5c6200b1"] = "Opens the emoji picker when the set text is typed in the chat edit box."

M["ui.open_emoji_on_trigger_05a01e22"] = "Open emoji on trigger"

M["Отображать (со смещением)"] = "Display (with offset)"

M["ui.display_on_1d702810"] = "Display on"

M["ui.display_205c4b9e"] = "Display"

M["Отображение фраз"] = "Phrase display"

M["ui.send_filter_exceptions_to_chat_b4865e8b"] = "Send filter exceptions to chat"

M["Отступ курсора от края слайсов (по умолчанию - половина размера иконки)."] = "Cursor padding from slice edges (default - half the icon size)."

M["Отступ между иконкой и числом"] = "Padding between icon and number"

M["Отступ от края слайсов"] = "Padding from slice edges"

M["Падение Короля-лича"] = "Fall of the Lich King"

M["ui.chat_panel_a1c1b2a0"] = "Chat panel"

M["ui.reload_da28911d"] = "Reload"

M["Перезарядка и таймеры"] = "Cooldowns and Timers"

M["Переключить активный профиль для этого персонажа."] = "Switch the active profile for this character."

M["ui.move_zone_text_onto_the_minimap_0b2b83a1"] = "Move zone text onto the minimap"

M["ui.camera.max_zoom"] = "Maximum camera distance"
M["ui.camera.max_zoom_help"] = "Sets the zoom limit when you change the value or load the profile. Turning this off leaves the current camera settings in place."
M["ui.move_blizzard_windows_a183d3af"] = "Move Blizzard windows"

M["ui.rebind_loot_windows_fa91bfa9"] = "Rebind loot windows"

M["Пересказать"] = "Retell"

M["ui.pets_61161ec5"] = "Pets"

M["ui.smoothly_fade_text_indicators_in_when_entering_c_f5a16181"] = "Smoothly fade text indicators in when entering combat and out when leaving"

M["ui.smooth_fade_in_out_642867f1"] = "Smooth fade in/out"

M["ui.smoothness_26288c80"] = "Smoothness"

M["По центру"] = "Centered"

M["Подгород"] = "Undercity"

M["ui.highlight_dispellable_buffs_on_target_focus_54acb02a"] = "Highlight dispellable buffs on target/focus"

M["ui.dispel_highlight_8492a126"] = "Dispel highlight"

M["Подтвердить действие?"] = "Confirm action?"

M["ui.lets_you_focus_a_target_using_the_selected_modif_cb3c84b0"] = "Lets you focus a target using the selected modifier + left-click"

M["ui.positions_915474ec"] = "Positions"

M["ui.positions_and_scale_14cee8fd"] = "Positions and scale"

M["Позиции фраз"] = "Phrase positions"

M["ui.position_e0984603"] = "Position"

M["ui.window_position_8bd803cf"] = "Window position"

M["Поиск спутников"] = "Companion search"

M["Показать 2 арена фрейма"] = "Show 2 arena frames"

M["Показать 2 тестовых фрейма"] = "Show 2 test frames"

M["Показать 3 арена фрейма"] = "Show 3 arena frames"

M["Показать 3 тестовых фрейма"] = "Show 3 test frames"

M["Показать 5 арена фреймов"] = "Show 5 arena frames"

M["Показать 5 тестовых фреймов"] = "Show 5 test frames"

M["Показать вспомогательную сетку при перемещении"] = "Show helper grid while moving"

M["ui.show_a_green_frame_to_drag_the_arena_container_340acd5f"] = "Show a green frame to drag the arena container"

M["ui.show_button_3d63b405"] = "Show button"

M["ui.show_emoji_picker_button_0180a567"] = "Show emoji picker button"

M["ui.show_a_drag_frame_for_incoming_damage_text_posit_16e942b2"] = "Show a drag frame for incoming damage text (-) position"

M["ui.show_a_drag_frame_for_healing_text_position_7802f8b4"] = "Show a drag frame for healing text (+) position"

M["ui.show_a_drag_frame_for_damage_text_position_fe3b4916"] = "Show a drag frame for damage text (<) position"

M["ui.show_a_frame_and_box_to_drag_the_minimap_a2e3ff8d"] = "Show a frame and box to drag the minimap"

M["Показать рамку и окошко для перетаскивания фрейма баффов"] = "Show a frame and box to drag the buff frame"

M["ui.show_a_frame_and_box_to_drag_the_player_frame_273d79c4"] = "Show a frame and box to drag the player frame"

M["ui.show_a_frame_and_box_to_drag_the_focus_frame_85480b1a"] = "Show a frame and box to drag the focus frame"

M["ui.show_a_frame_and_box_to_drag_the_target_frame_cc579683"] = "Show a frame and box to drag the target frame"

M["Показать сетку выравнивания"] = "Show alignment grid"

M["ui.show_random_icons_on_nearby_existing_nameplates__c2e599f3"] = "Show random icons on nearby existing nameplates (e.g. a training dummy)."

M["ui.show_hide_the_global_alignment_grid_3d1eb363"] = "Show/hide the global alignment grid"

M["ui.shows_fps_in_the_top_left_corner_while_holding_c_edc99e0d"] = "Shows FPS in the top-left corner while holding {SUI_MODIFIER}"

M["ui.shows_a_button_near_chat_to_open_the_emoji_picke_286b0048"] = "Shows a button near chat to open the emoji picker."

M["ui.shows_remaining_character_count_while_typing_a_c_62028679"] = "Shows remaining character count while typing a chat message."

M["ui.shows_remaining_flight_time_while_airborne_with__a62f782b"] = "Shows remaining flight time while airborne with a flight master - how long until you arrive."

M["ui.shows_a_countdown_timer_in_the_screen_center_unt_13b97172"] = "Shows the last 15 seconds before arena or battleground start in the screen center"

M["ui.shows_a_countdown_on_party_raid_invite_and_dunge_ea691b2e"] = "Shows a countdown on party/raid invite and dungeon ready dialogs"

M["ui.show_fps_while_holding_cffffd700alt_r_ef22a0a6"] = "Show FPS while holding {SUI_MODIFIER}"

M["ui.show_pvp_timer_while_holding_cffffd700alt_r_d864049e"] = "Show PVP timer while holding {SUI_MODIFIER}"

M["ui.show_pvp_timer_only_while_alt_is_held_1762e166"] = "Show PVP timer only while {SUI_MODIFIER} is held"

M["ui.show_during_combat_7ee0fb06"] = "Show during combat"

M["ui.show_the_combat_indicator_on_player_target_and_f_efc174e8"] = "Show the combat indicator on player, target, and focus frames"

M["ui.always_show_the_wheel_e2b56611"] = "Always show the wheel"

M["Показывать курсор при выборе секторов (вне центрального круга)."] = "Show cursor when selecting sectors (outside the center circle)."

M["ui.show_original_errors_only_with_cffffd700alt_r_496ec38a"] = "Show errors only with {SUI_MODIFIER}"

M["ui.show_remaining_characters_in_the_chat_edit_box_b9c3b65e"] = "Show remaining characters in the chat edit box"

M["ui.show_the_chat_panel_only_while_holding_alt_666ebf06"] = "Show the chat panel only while holding {SUI_MODIFIER}"

M["ui.show_while_holding_cffffd700alt_r_59389ba9"] = "Show while holding {SUI_MODIFIER}"

M["ui.show_cffffd700focus_r_health_percent_b9d9d628"] = "Show |cFFFFD700focus|r health percent"

M["ui.show_cffffd700focus_r_health_percent_on_the_fram_b5847a0d"] = "Show |cFFFFD700focus|r health percent on the frame"

M["ui.show_cffffd700target_r_health_percent_98bb6aa1"] = "Show |cFFFFD700target|r health percent"

M["ui.show_cffffd700target_r_health_percent_on_the_fra_2cc2e515"] = "Show |cFFFFD700target|r health percent on the frame"

M["ui.show_health_percents_only_while_alt_is_held_720fab1a"] = "Show health percents only while {SUI_MODIFIER} is held"

M["ui.show_percents_while_holding_cffffd700alt_r_c645b06e"] = "Show percents while holding {SUI_MODIFIER}"

M["ui.show_counters_on_loot_roll_icons_ee0c0f95"] = "Show counters on loot roll icons"

M["ui.show_timer_on_the_player_cast_bar_1e84cf71"] = "Show timer on the player cast bar"

M["ui.show_timer_on_the_focus_cast_bar_937e6901"] = "Show timer on the focus cast bar"

M["ui.show_timer_on_the_target_cast_bar_d453d24f"] = "Show timer on the target cast bar"

M["ui.always_show_text_indicators_hp_mp_text_during_co_a0a7bf5c"] = "Always show text indicators (HP/MP text) during combat"

M["ui.show_text_indicators_hp_mp_text_only_while_alt_i_62a2f79f"] = "Show text indicators (HP/MP text) only while {SUI_MODIFIER} is held"

M["ui.show_tooltip_at_cursor_ac465dc3"] = "Show tooltip at cursor"

M["ui.release_spirit_in_pvp_aa101ea7"] = "Release spirit in PVP"

M["ui.search_field_on_the_main_backpack_window_left_of_658c576d"] = "Search field on the main backpack window (left of the sort button)"

M["ui.experience_bar_166a7881"] = "Experience bar"

M["ui.reputation_bar_af35bfcb"] = "Reputation bar"

M["ui.bars_7dc1159f"] = "Bars"

M["ui.cffffd700target_r_health_threshold_bb9e97c5"] = "|cFFFFD700Target|r health threshold (%)"

M["ui.cffffd700target_r_health_threshold_percent_1_100_c5c99f42"] = "|cFFFFD700Target|r health threshold percent (1-100)"

M["ui.build_controls_for_each_found_button_heavy_runs__66847608"] = "Build controls for each found button (heavy; runs on demand)"

M["Правая кнопка мыши"] = "Right mouse button"

M["ui.right_click_cffffd700open_calendar_r_a49beabb"] = "Right-Click |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:328:409|t - |cFFFFD700Open Calendar|r"

M["ui.right_clicking_enemy_arena_frames_sets_them_as_f_cde93033"] = "Right-clicking enemy arena frames sets them as focus (no modifier)"

M["ui.prevents_accidentally_closing_the_default_option_42ff541f"] = "Prevents accidentally closing the default options window: |cFFFFD700ESC|r saves changes like |cFFFFD700OK|r instead of canceling."

M["ui.with_cffffd700alt_r_left_click_on_a_player_targe_b6d4a837"] = "With |cFFFFD700Alt|r + Left-Click on a player, target, or focus buff/debuff icon, posts the spell link to chat. Mouse click only, not keybinds."

M["ui.with_cffffd700alt_r_left_click_on_an_ability_but_5a5029ba"] = "With |cFFFFD700Alt|r + Left-Click on an ability button, posts status to chat: ready / on cooldown / not enough resource. Mouse click only, not keybinds."

M["ui.with_cffffd700alt_r_left_click_on_player_target__8339c727"] = "With |cFFFFD700Alt|r + Left-Click on player, target, or focus HP/MP bars, posts current health or mana percent to chat. Mouse click only, not keybinds."

M["ui.on_invites_7cf9b0df"] = "On invites"

M["ui.automatically_sell_gray_items_when_talking_to_a__79f9d89b"] = "Automatically sell gray items when talking to a vendor"

M["ui.anchors_the_tooltip_to_the_cursor_and_hides_it_i_3e374c09"] = "Anchors the tooltip to the cursor and hides it instantly"

M["Применить"] = "Apply"

M["Применить все настройки"] = "Apply all settings"

M["ui.apply_module_status_change_reload_ui_93a23593"] = "Apply module status change (Reload UI)"

M["ui.accept_available_quests_automatically_abb42250"] = "Accept available quests automatically"

M["Проверка..."] = "Checking..."

M["ui.transparency_94a43d8b"] = "Transparency"

M["ui.aura_icon_transparency_0_1_e6fef222"] = "Aura icon transparency (0-1)"

M["ui.micro_menu_button_transparency_0_invisible_1_ful_404986db"] = "Micro menu button transparency (0 = invisible, 1 = fully visible)"

M["ui.bag_button_transparency_0_invisible_1_fully_visi_e03a0265"] = "Bag button transparency (0 = invisible, 1 = fully visible)"

M["ui.micro_menu_transparency_de97cb0a"] = "Micro menu transparency"

M["ui.outline_transparency_c422cce3"] = "Outline transparency"

M["ui.button_outline_transparency_0_invisible_1_fully__73691cd0"] = "Button outline transparency (0 = invisible, 1 = fully visible)"

M["ui.mouse_wheel_cffffd700zoom_in_and_out_r_9107be69"] = "Mouse wheel |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:122:203|t - |cFFFFD700Zoom In and Out|r"

M["ui.sound_when_zooming_in_and_out_66b50559"] = "Sound when zooming in and out"

M["ui.plays_the_standard_minimap_zoom_button_sound_whe_5bbb8616"] = "Plays the standard minimap zoom button sound when scrolling the mouse wheel."

M["Профили"] = "Profiles"

M["Профили и перенос"] = "Profiles and Transfer"

M["ui.health_percents_21a5d614"] = "Health percents"

M["Путешествия и PvP"] = "Travel and PvP"

M["Пятнадцать секунд до начала боя на арене!"] = "Fifteen seconds until the arena battle begins!"

M["ui.size_572095d4"] = "Size"

M["ui.fps_indicator_size_while_holding_cffffd700alt_r__4d314bdb"] = "FPS indicator size while holding {SUI_MODIFIER} (0.50 - 2.00)"

M["Размер внешнего курсора"] = "Outer cursor size"

M["ui.size_of_other_effect_icons_immunities_buffs_next_ca5f4016"] = "Size of other-effect icons (immunities, buffs) next to mobility"

M["ui.size_of_center_control_effect_icons_cc_e8dc73f5"] = "Size of center control-effect icons (cc)"

M["ui.size_of_cast_effect_icons_silence_interrupts_rig_1e3677da"] = "Size of cast-effect icons (silence, interrupts) right of control"

M["ui.size_of_mobility_effect_icons_snare_roots_right__dc57e8f0"] = "Size of mobility-effect icons (snare, roots) right of the nameplate"

M["ui.icon_size_040a2fda"] = "Icon size"

M["Размер иконок валюты"] = "Currency icon size"

M["Размер иконок денег"] = "Money icon size"

M["ui.size_of_player_ability_icons_under_the_main_icon_a2b811be"] = "Size of player ability icons under the main icons"

M["ui.size_when_the_nameplate_changes_9977f219"] = "Size when the nameplate changes"

M["Размер текста валюты"] = "Currency text size"

M["ui.stack_text_size_6e033e33"] = "Stack text size"

M["ui.item_level_text_size_ac5261bb"] = "Item level text size"

M["Размер текстуры внешнего курсора."] = "Outer cursor texture size."

M["ui.font_size_in_the_chat_tab_menu_63fe4c3f"] = "Font size in the chat tab menu"

M["Размер шрифта фраз"] = "Phrase font size"

M["ui.size_cast_b446bc98"] = "Size: Cast"

M["ui.size_control_9c7a5988"] = "Size: Control"

M["ui.size_mobility_470c942f"] = "Size: Mobility"

M["ui.size_other_1dfc1618"] = "Size: Other"

M["ui.sizes_and_display_b2c242b8"] = "Sizes and display"

M["Разрешить изменение масштаба фреймов игрока, цели и фокуса"] = "Allow scaling player, target, and focus frames"

M["ui.allow_repositioning_player_target_and_focus_fram_b20d754f"] = "Allow repositioning player, target, and focus frames"

M["Расположение валюты"] = "Currency layout"

M["ui.layout_and_testing_f141a003"] = "Layout and testing"

M["ui.place_auras_above_the_frame_a3459051"] = "Place auras above the frame"

M["Распылить"] = "Disenchant"

M["ui.spacing_between_icons_a9f8eb20"] = "Spacing between icons"

M["ui.spacing_between_player_ability_icons_player_abil_8180c607"] = "Spacing between player ability icons (Player abilities block only)"

M["Расстояние фраз от края центрального круга."] = "Phrase distance from the center circle edge."

M["ui.registers_slash_commands_cffffd700_clear_r_cffff_d4aaeb7c"] = "Registers slash commands |cFFFFD700/clear|r, |cFFFFD700/claer|r (typo), and |cFFFFD700/сдуфк|r (same keys on a Russian layout): clears text in all default chat windows (same as ChatFrame:Clear())."

M["ui.mode_3f53fb87"] = "Mode"

M["ui.damage_processing_mode_hide_completely_or_show_w_7b5a037a"] = "Damage processing mode: hide completely or show with an offset"

M["Режим совместимости"] = "Compatibility mode"

M["Режим сумок: стандартные Blizzard или объединённая ElvUI-сумка"] = "Bag mode: default Blizzard or combined ElvUI bag"

M["ui.equipment_repair_806245d8"] = "Equipment repair"

M["ui.next_to_your_team_rating_on_the_pvp_tab_shows_ho_5a06b2d9"] = "Next to your team rating on the PvP tab, shows how many arena points you earn at the current rating."

M["ui.reset_bank_position_3f565b73"] = "Reset bank position"

M["ui.reset_bag_position_bb9e3d7b"] = "Reset bag position"

M["Сбросить фильтры"] = "Reset filters"

M["Свободное перемещение"] = "Free Movement"

M["Свободное перемещение |cff00ff00(вкл)|r"] = "Free Movement |cff00ff00(on)|r"

M["ui.turn_in_completed_quests_automatically_47a2354a"] = "Turn in completed quests automatically"

M["ui.alignment_grid_32c21f28"] = "Alignment grid"

M["Синхронизирует BossNTargetFrame с UnitExists и надпись «Мертва» с UnitHealth (как TargetFrame_CheckDead). Нужно, когда сервер не шлёт engage/UNIT_HEALTH - в т.ч. боссы, которые воскресают."] = "Keeps BossNTargetFrame in sync with UnitExists and the \"Dead\" label with UnitHealth (like TargetFrame_CheckDead). Needed when the server does not send engage/UNIT_HEALTH - including bosses that resurrect."

M["Система"] = "System"

M["ui.system_messages_b49f1ebf"] = "System messages"

M["ui.scan_the_minimap_and_add_found_addon_buttons_37c2608d"] = "Scan the minimap and add found AddOn buttons"

M["Скопировать настройки выбранного профиля в текущий активный."] = "Copy settings from the selected profile into the current active one."

M["Скопировать профиль из"] = "Copy profile from"

M["Скорость анимации фразы"] = "Phrase animation speed"

M["Скорость плавного увеличения выбранной фразы."] = "Smooth zoom speed for the selected phrase."

M["ui.always_hide_001db559"] = "Always hide"

M["ui.hide_managed_buttons_and_show_them_when_clicking_8d5c124a"] = "Hide managed buttons and show them when clicking the minimap"

M["ui.hide_addon_buttons_cffffd700display_left_click_r_f8ce48a6"] = "Hide AddOn buttons (|cFFFFD700Display: Left-Click|r |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t)"

M["ui.hide_cffffd700player_r_pvp_icons_24e7dd7c"] = "Hide |cFFFFD700player|r PVP icons"

M["ui.hide_cffffd700focus_r_pvp_icons_b7ad6da8"] = "Hide |cFFFFD700focus|r PVP icons"

M["ui.hide_cffffd700target_r_pvp_icons_789ac413"] = "Hide |cFFFFD700target|r PVP icons"

M["ui.hide_pvp_icons_on_the_cffffd700player_r_frame_8fe0217e"] = "Hide PVP icons on the |cFFFFD700player|r frame"

M["ui.hide_pvp_icons_on_the_cffffd700focus_r_frame_5975a54b"] = "Hide PVP icons on the |cFFFFD700focus|r frame"

M["ui.hide_pvp_icons_on_the_cffffd700target_r_frame_21dbbf96"] = "Hide PVP icons on the |cFFFFD700target|r frame"

M["ui.hide_pvp_timer_47e95358"] = "Hide PVP timer"

M["ui.hide_auras_cb2fefbd"] = "Hide auras"

M["Скрыть ауры \\\"|cFFFFD700цели цели|r\\\""] = "Hide \"|cFFFFD700target of target|r\" auras"

M["ui.hide_cffffd700focus_r_auras_918bc10f"] = "Hide |cFFFFD700focus|r auras"

M["ui.hide_cffffd700target_r_auras_72df384d"] = "Hide |cFFFFD700target|r auras"

M["Скрыть ауры на фрейме \\\"|cFFFFD700цели цели|r\\\""] = "Hide auras on the \"|cFFFFD700target of target|r\" frame"

M["ui.hide_auras_on_the_cffffd700focus_r_frame_9031f385"] = "Hide auras on the |cFFFFD700focus|r frame"

M["ui.hide_auras_on_the_cffffd700target_r_frame_d941c4c1"] = "Hide auras on the |cFFFFD700target|r frame"

M["Скрыть горячие клавиши"] = "Hide Hotkeys"

M["ui.hide_calendar_e1323dc8"] = "Hide calendar"

M["ui.hide_zoom_buttons_e27a1f18"] = "Hide zoom buttons"

M["ui.hide_world_map_button_64e5bca0"] = "Hide world map button"

M["ui.hide_tracking_button_5fe9de65"] = "Hide tracking button"

M["ui.hide_the_border_around_zone_text_cf838d97"] = "Hide the border around zone text"

M["ui.hide_pvp_status_timer_838184ed"] = "Hide PVP status timer"

M["ui.hide_damage_and_healing_text_on_the_cffffd700pla_32c58c87"] = "Hide damage and healing text on the |cFFFFD700player|r frame"

M["ui.hide_damage_and_healing_text_on_the_cffffd700pet_c00908fc"] = "Hide damage and healing text on the |cFFFFD700pet|r frame"

M["ui.hide_clock_813eb2d2"] = "Hide clock"

M["Слава рейдеру Ледяной Короны"] = "Glory of the Icecrown Raider"

M["Слева"] = "Left"

M["ui.cast_vertical_offset_2aa792c5"] = "Cast vertical offset"

M["ui.cast_horizontal_offset_12b0629b"] = "Cast horizontal offset"

M["ui.other_vertical_offset_ff442f1f"] = "Other vertical offset"

M["ui.other_horizontal_offset_ab32f329"] = "Other horizontal offset"

M["ui.rogue_offset_acc825a0"] = "Rogue offset"

M["ui.elite_mob_offset_a1e8986d"] = "Elite mob offset"

M["ui.extra_exceptions_frame_y_offset_c601811d"] = "Extra exceptions frame Y offset"

M["ui.x_offset_0b923c73"] = "X offset"

M["ui.y_offset_f7f3fdd7"] = "Y offset"

M["ui.offset_when_the_nameplate_changes_f17b1503"] = "Offset when the nameplate changes"

M["ui.y_offset_with_pet_bar_772d6200"] = "Y offset with pet bar"

M["Смещение фраз"] = "Phrase offset"

M["ui.special_case_offsets_6580e057"] = "Special-case offsets"

M["ui.shortens_overly_long_pet_names_for_readability_ae487466"] = "Shortens overly long pet names for readability"

M["ui.shorten_long_pet_names_97c879d9"] = "Shorten long pet names"

M["ui.channel_abbreviations_96a4fe5f"] = "Channel abbreviations"

M["ui.messages_in_this_list_are_never_shown_even_while_36c1c24f"] = "Messages in this list are never shown, even while holding {SUI_MODIFIER}."

M["Сохранить"] = "Save"

M["Сохранить профиль как"] = "Save profile as"

M["ui.filter_list_fd691308"] = "Filter list"

M["ui.player_abilities_8dc65c16"] = "Player abilities"

M["Способность пока недоступна."] = "Ability is not available yet."

M["Справа"] = "Right"

M["ui.right_height_offset_f47c6caa"] = "Right: height offset"

M["ui.right_width_offset_c61b4722"] = "Right: width offset"

M["ui.middle_click_mouse_wheel_click_cffffd700tracking_938494e9"] = "Middle-Click (mouse wheel click) |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:122:203|t - |cFFFFD700Tracking Menu|r"

M["Средняя кнопка мыши"] = "Middle mouse button"

M["Стальгорн"] = "Ironforge"

M["ui.default_bags_ed7cb2d0"] = "Default bags"

M["Стандартные сумки WoW или объединённая ElvUI-сумка. Требуется /reload."] = "Default WoW bags or combined ElvUI bag. Requires /reload."

M["Сульфурас"] = "Sulfuras"

M["ui.bags_a5b99f75"] = "Bags"

M["ui.timers_on_cast_bars_05596314"] = "Timers on cast bars"

M["ui.timers_46d928b9"] = "Timers"

M["Таймеры обратного отсчёта:\\n* При приглашениях - на окне приглашения в группу/рейд и в диалоге готовности подземелья (LFG).\\n* До открытия дверей - в центре экрана перед стартом арены или поля боя."] = "Countdown timers:\\n* On invites - on party/raid invite and dungeon ready (LFG) dialogs.\\n* Until doors open - screen center before arena or battleground start."

M["Таласский клинок"] = "Quel'Delar"

M["Текст"] = "Text"

M["ui.combat_text_3528d535"] = "Combat Text"

M["ui.combat_text_on_frames_54ab9429"] = "Combat text on frames"

M["ui.indicator_text_771c2829"] = "Indicator text"

M["ui.message_text_or_part_of_it_to_filter_df921724"] = "Message text (or part of it) to filter"

M["Текст сообщения (или его часть), которое нужно всегда скрывать"] = "Message text (or part of it) that should always be hidden"

M["ui.message_text_or_part_of_it_to_add_to_the_list_4c5daeb5"] = "Message text (or part of it) to add to the list"

M["ui.text_indicators_612c7caf"] = "Text indicators"

M["ui.phrase_texts_9d3f3515"] = "Phrase texts"

M["Текущий профиль:"] = "Current profile:"

M["ui.test_mode_562448df"] = "Test mode"

M["ui.type_d4a6795c"] = "Type"

M["ui.spell_type_a8e05dbc"] = "Spell type"

M["ui.bag_type_9f34d553"] = "Bag type"

M["ui.only_while_holding_cffffd700alt_r_51e31293"] = "Only while holding {SUI_MODIFIER}"

M["Торговля"] = "Trade"

M["ui.anchor_point_222108b8"] = "Anchor point"

M["ui.require_modifier_key_ce65d54d"] = "Require modifier key"

M["ui.require_modifier_key_for_automation_2b876ce5"] = "Require modifier key for automation"

M["ui.emoji_open_trigger_ab229167"] = "Emoji open trigger"

M["Тринкеты и расовые способности"] = "Trinkets and racial abilities"

M["ui.tooltip_at_cursor_only_works_while_holding_cffff_d0f0df5b"] = "Tooltip at cursor only works while holding {SUI_MODIFIER}"

M["Тёмная Скорбь"] = "Shadowmourne"

M["ui.angle_a2de2790"] = "Angle"

M["ui.delete_be99b136"] = "Delete"

M["Удалить выбранный профиль?"] = "Delete the selected profile?"

M["Удалить неиспользуемый профиль."] = "Delete an unused profile."

M["ui.hold_this_keybind_to_open_the_wheel_release_to_c_f6a076a3"] = "Hold this keybind to open the wheel. Release to close."

M["Уникальный экипируемый"] = "Unique-Equipped"

M["ui.control_a4bba03c"] = "Control"

M["ui.manage_addon_buttons_8ac66e94"] = "Manage AddOn buttons"

M["ui.manage_via_sarychui_ae8c3a6e"] = "Manage via SarychUI"

M["ui.class_color_mentions_bffe31dd"] = "Class color mentions"

M["Уровень 10"] = "Level 10"

M["Уровень 80"] = "Level 80"

M["Уровень предмета 284"] = "Item Level 284"

M["Утилиты"] = "Utilities"

M["ui.error_filter_92f36794"] = "Error filter"

M["Фильтр сообщений"] = "Message filter"

M["ui.filter_system_messages_configure_combat_text_and_046c5f0c"] = "Filter system messages, configure combat text and game notifications"

M["ui.focus_1913a1d2"] = "Focus"

M["ui.background_textures_786ebba2"] = "Background textures"

M["Фраза "] = "Phrase "

M["Фраза 1"] = "Phrase 1"

M["Фраза 2"] = "Phrase 2"

M["Фраза 3"] = "Phrase 3"

M["Фраза 4"] = "Phrase 4"

M["Фраза 5"] = "Phrase 5"

M["Фраза 6"] = "Phrase 6"

M["Фраза 7"] = "Phrase 7"

M["Фраза 8"] = "Phrase 8"

M["Фрейм игрока"] = "Player frame"

M["Фрейм фокуса"] = "Focus frame"

M["Фрейм цели"] = "Target frame"

M["ui.frames_ce7f103c"] = "Frames"

M["Фреймы боссов"] = "Boss frames"

M["Цвет для затемнения текстур интерфейса"] = "Color for darkening interface textures"

M["ui.class_color_for_health_bar_820c8c62"] = "Class color for health bar"

M["ui.texture_color_26df450e"] = "Texture color"

M["ui.target_1d6ae787"] = "Target"

M["ui.center_growth_amount_871488ab"] = "Center: growth amount"

M["ui.center_growth_cap_00f9051e"] = "Center: growth cap"

M["ui.center_height_offset_4deb8b88"] = "Center: height offset"

M["ui.center_width_offset_3479d255"] = "Center: width offset"

M["ui.chat_917bb522"] = "Chat"

M["ui.numeric_item_id_from_the_link_item_12345_f7bfcea7"] = "Numeric item ID from the link (item:12345:...)"

M["Шаттрат"] = "Shattrath"

M["ui.width_px_3ae76a52"] = "Width (px)"

M["ui.icon_width_e88f3662"] = "Icon width"

M["ui.player_ability_rectangular_icon_width_ea8c7801"] = "Player ability rectangular icon width"

M["ui.font_23997845"] = "Font"

M["Шрифт сумки"] = "Bag font"

M["Штормград"] = "Stormwind"

M["Экзодар"] = "The Exodar"

M["ui.interface_elements_3a0c9ba0"] = "Interface elements"

M["ui.emoji_4cf89150"] = "Emoji"

M["конфликты"] = "conflicts"

M["концентрации"] = "concentration"

M["концентрация"] = "concentration"

M["мана"] = "mana"

M["маны"] = "mana"

M["ресурса"] = "resource"

M["рун"] = "runes"

M["руны"] = "runes"

M["сила рун"] = "runic power"

M["силы рун"] = "runic power"

M["статус"] = "status"

M["счастье"] = "happiness"

M["счастья"] = "happiness"

M["текст (число)"] = "text (number)"

M["фокуса"] = "focus"

M["фокусе"] = "focus"

M["цели"] = "target"

M["через (%d+) минут"] = "in (%d+) minutes"

M["через (%d+) секунд"] = "in (%d+) seconds"

M["через минуту"] = "in one minute"

M["энергии"] = "energy"

M["энергия"] = "energy"

M["ярости"] = "rage"

M["ярость"] = "rage"

M["|TInterface\\OPTIONSFRAME\\UI-OptionsFrame-NewFeatureIcon.blp:16:16:0:0|t Язык интерфейса"] = "|TInterface\\OPTIONSFRAME\\UI-OptionsFrame-NewFeatureIcon.blp:16:16:0:0|t Interface language"

M["Язык настроек SarychUI. Не зависит от языка клиента WoW. После смены потребуется /reload."] = "SarychUI options language. Independent of the WoW client language. Requires /reload after changing."

M["Язык интерфейса изменён.\n\nДля применения выполните перезагрузку интерфейса."] = "Interface language changed.\n\nReload the UI to apply."

M["Язык настроек SarychUI. Не зависит от языка клиента WoW. Применяется сразу."] = "SarychUI options language. Independent of the WoW client language. Applied immediately."

M["ui.cffffd700note_r_applying_this_requires_a_ui_relo_a728615e"] = "|cFFFFD700Note:|r Applying this requires a UI reload."

M["|cffff0000Внимание:|r установлен полный |cff1784d1ElvUI|r - встроенная ElvUI-сумка будет отключена."] = "|cffff0000Warning:|r Full |cff1784d1ElvUI|r is installed - the embedded ElvUI bags module will be disabled."

M["|cffff0000Внимание:|r обнаружена standalone-версия Postal. Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Warning:|r A standalone Postal was detected. Disable it in the AddOns list to use the embedded SarychUI version."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1Mapster|r - иначе встроенный модуль не запустится."] = "|cffff0000Warning:|r Disable the separate |cff1784d1Mapster|r addon - otherwise the embedded module will not start."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1WDM|r - иначе встроенный модуль не запустится."] = "|cffff0000Warning:|r Disable the separate |cff1784d1WDM|r addon - otherwise the embedded module will not start."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1!Astrolabe|r - иначе встроенная библиотека не запустится."] = "|cffff0000Warning:|r Disable the separate |cff1784d1!Astrolabe|r addon - otherwise the embedded library will not start."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1ElvUI_NamePlates_Standalone|r - иначе встроенный модуль не запустится."] = "|cffff0000Warning:|r Disable the separate |cff1784d1ElvUI_NamePlates_Standalone|r addon - otherwise the embedded module will not start."

M["|cFFFFD700Внимание:|r После применения потребуется перезагрузка интерфейса. Для настроек графики требуется полный перезапуск игры."] = "|cFFFFD700Note:|r Applying this requires a UI reload. Graphics settings require a full game restart."

M["Применить рекомендованные настройки графики"] = "Apply recommended graphics settings"

M["Рекомендуемая графика (цель 2K / 240 Hz). Если монитор слабее - возьмётся его максимум разрешения и герцовки."] = "Recommended graphics (target 2K / 240 Hz). If your monitor is lower, its maximum resolution and refresh rate will be used."

M["Применить QoL-настройки Blizzard."] = "Apply Blizzard QoL settings."

M["Применить быстрые настройки Blizzard?\n\nПосле применения потребуется перезагрузка интерфейса (/reload)."] = "Apply Blizzard quick settings?\n\nA UI reload (/reload) will be required after applying."

M["Применить рекомендованные настройки графики?\n\nТребуется полный перезапуск игры (не только /reload).\nЕсли монитор не тянет 2K/240 Hz - будет выставлено максимальное доступное разрешение и герцовка."] = "Apply recommended graphics settings?\n\nA full game restart is required (not only /reload).\nIf your monitor cannot do 2K/240 Hz, the maximum available resolution and refresh rate will be used."

M["Нужен полный перезапуск игры."] = "A full game restart is required."

M["Рекомендованная графика"] = "Recommended graphics"

M["Уже совпадает с целевыми значениями."] = "Already matches the target values."

M["Будут изменены:"] = "Will change:"

M["Рекомендованные настройки графики применены!\n\nТребуется полный перезапуск игры (закрыть клиент и запустить снова).\nВыбрано: %s @ %s Hz."] = "Recommended graphics settings applied!\n\nA full game restart is required (close the client and launch again).\nSelected: %s @ %s Hz."

M["Портреты"] = "Portraits"

M["Использовать иконки класса вместо портретов"] = "Use class icons instead of portraits"

M["Для игроков показывает круглую иконку класса вместо портрета. На мобах и NPC не действует (как цвет полосы HP по классу)."] = "For players, shows a circular class icon instead of the portrait. Does not affect mobs or NPCs (same as class-colored HP bars)."

M["ui.class_icon_on_the_cffffd700player_r_frame_0361e0b9"] = "Class icon on the |cFFFFD700player|r frame"

M["Заменять портрет на фрейме игрока иконкой класса. Доступно только при включённых иконках класса вместо портретов."] = "Replace the player frame portrait with a class icon. Only available when class icons instead of portraits are enabled."

M["Индикаторы"] = "Indicators"

M["Иконка класса / специализации"] = "Class / spec icon"

M["Круглая иконка вместо портрета на фреймах игрока, цели и фокуса. Специализация определяется по талантам (у других игроков - через осмотр, нужна дистанция осмотра)."] = "Round icon instead of the portrait on the player, target and focus frames. The spec is read from talents (for other players - by inspecting them, so they must be within inspect range)."

M["Иконка класса / специализации вместо портрета"] = "Class / spec icon instead of portrait"

M["Для игроков показывает круглую иконку вместо портрета. На мобах и NPC не действует (как цвет полосы HP по классу)."] = "For players, shows a round icon instead of the portrait. Does not affect mobs or NPCs (same as class-colored HP bars)."

M["Вид иконки (портрет и кружок уровня).\n|cFFFFD700Иконка класса|r - круглая иконка класса.\n|cFFFFD700Иконка специализации|r - иконка таланта; пока специализация неизвестна, показывается иконка класса.\n|cFFFFD700Класс со значком специализации|r - иконка класса и маленькая иконка специализации в углу (в кружке уровня - просто иконка класса)."] = "Icon look (portrait and level badge).\n|cFFFFD700Class icon|r - round class icon.\n|cFFFFD700Spec icon|r - talent tree icon; the class icon is shown while the spec is unknown.\n|cFFFFD700Class with spec badge|r - class icon with a small spec icon in the corner (on the level badge it is just the class icon)."

M["Иконка класса"] = "Class icon"

M["Иконка специализации"] = "Spec icon"

M["Класс со значком специализации"] = "Class with spec badge"

M["Заменять портрет на фрейме игрока иконкой. Доступно только при включённой замене портретов."] = "Replace the player frame portrait with the icon. Only available when portrait replacement is enabled."

M["Иконка класса у уровня"] = "Class icon at level"

M["ui.portrait_changes_6f93c307"] = "Portrait changes"

M["ui.class_spec_icon_instead_of_the_portrait_or_a_cla_b2df8ae9"] = "Class / spec icon instead of the portrait, or a class icon at the level badge. Players only, mobs and NPCs are not affected.\n\nThe level badge icon was added at the request of: Elamaunt"

M["ui.changes_the_portrait_to_a_class_spec_icon_or_sho_7cbbb711"] = "Changes the portrait to a class / spec icon (or shows a class icon at the level badge) on the player, target and focus frames. Pick the look below."

M["ui.cffffd700class_icon_r_round_class_icon_instead_o_9e362fd5"] = "|cFFFFD700Class icon|r - round class icon instead of the portrait.\n|cFFFFD700Spec icon|r - talent tree icon; the class icon is shown while the spec is unknown.\n|cFFFFD700Class with spec badge|r - class icon with a small spec badge in the corner of the portrait.\n|cFFFFD700Show class icon separately|r - the portrait stays, the class icon is placed beside the level.\n|cFFFFD700Show class icon instead of level|r - class icon instead of the level number."

M["ui.3d_portraits_d165af74"] = "3D portraits"

M["ui.animated_3d_models_instead_of_portraits_on_all_f_c872f9a5"] = "Animated 3D models instead of portraits on all frames: player, target, focus, pet and party. Works for everyone, mobs and NPCs included. Out of sight the regular portrait is shown (or the class icon, if enabled below)."

M["Показывать отдельно иконку класса"] = "Show class icon separately"

M["Показывать иконку класса вместо уровня"] = "Show class icon instead of level"

M["ui.change_the_portrait_on_the_player_frame_if_off_t_31986cd4"] = "Change the portrait on the player frame. If off, the setting only affects target and focus."

M["ui.show_the_class_icon_on_the_player_frame_if_off_t_6032551b"] = "Show the class icon on the player frame. If off, the setting only affects target and focus."

M["ui.only_at_max_level_2d422377"] = "Only at max level"

M["ui.replace_the_level_with_the_class_icon_only_for_m_c92e9e65"] = "Replace the level with the class icon only for max-level characters."

M["ui.micro_menu_button_textures_position_and_size_sta_9fb84928"] = "Micro menu button textures. Position and size stay the same."

M["Dragonflight"] = "Dragonflight"

M["Для применения внешнего вида микроменю требуется перезагрузка интерфейса."] = "Applying the micro menu appearance requires a UI reload."

M["ui.hide_latency_indicator_when_network_is_green_587322e2"] = "Hide latency indicator when network is green"

M["ui.hides_the_latency_pip_on_the_menu_button_while_p_7794ebb0"] = "Hides the latency pip on the menu button while ping is green. Shows it when yellow or red. Dragonflight appearance only."

-- Bags: layout / slot font / footer (SarychUI Bags)

M["ui.bottom_row_4e95ca0d"] = "Bottom row"

M["ui.slot_font_46a487aa"] = "Slot font"

M["ui.show_item_levels_6649107d"] = "Show item levels"

M["ui.outline_8159d13a"] = "Outline"

M["ui.shadow_x_4c4bf6e2"] = "Shadow X"

M["ui.shadow_y_f6fb3086"] = "Shadow Y"

M["ui.money_icons_d6c88c45"] = "Money icons"

M["ui.currency_icons_208a9b14"] = "Currency icons"

M["ui.font_size_9f9d637d"] = "Font size"

M["Нет"] = "None"

M["ui.money_and_tracked_currencies_at_the_bottom_of_th_63f40670"] = "Money and tracked currencies at the bottom of the bag window."

M["ui.font_outline_and_shadow_for_stack_and_item_level_6aa3f4b8"] = "Font, outline, and shadow for stack and item level text only."

M["ui.font_for_stack_and_item_level_text_on_slots_135e8952"] = "Font for stack and item level text on slots."

M["|cFFFFD700Пометка:|r Панель сканирует все вкладки Item Shop (включая вложенные) и собирает базу itemID. Возьмите All start items в цель, нажмите Старт и кликайте NPC, пока скан не завершится. Стоп — обычное поведение. Готовая база — во вкладке «База данных»."] = "|cFFFFD700Tip:|r The panel scans every Item Shop tab (including nested ones) and builds an itemID database. Target All start items, press Start, and keep clicking the NPC until the scan finishes. Stop restores default behavior. The finished database is in the Database tab."

M["Сформировать базу данных"] = "Build database"

M["Сформировать новую базу данных"] = "Build a new database"

M["Показывает панель скана: цель, Старт/Стоп, прогресс вкладок. Пока Старт включён, аддон обходит Item Shop и сохраняет itemID. Стоп ничего не меняет."] = "Shows the scan panel: target, Start/Stop, tab progress. While Start is on, the addon walks Item Shop and saves itemIDs. Stop leaves gossip unchanged."

M["База Item Shop"] = "Item Shop database"

M["Очистить базу"] = "Clear database"

M["Быстрая закупка"] = "Quick buy"

M["Чарки, глифы и сокеты"] = "Enchants, glyphs, and sockets"

M["Временный блок подготовки экипировки. Сейчас он по очереди предлагает изучить найденные в сумках символы."] = "Temporary gear preparation block. For now, it offers the glyphs found in your bags one at a time."

M["Изучить символы"] = "Learn glyphs"

M["Ищет заданные символы в сумках и запускает их последовательное изучение."] = "Finds the specified glyphs in your bags and starts learning them in sequence."

M["Заданные символы не найдены в сумках"] = "The specified glyphs were not found in your bags"

M["Найдено символов: %d. Нажимайте «Изучить» для каждого предмета."] = "%d glyphs found. Click Learn for each item."

M["Обработка символов завершена"] = "Glyph processing complete"

M["Временный блок подготовки: символы, маунт из сумки и чарка на надетый шлем."] = "Temporary setup block: glyphs, a mount from your bags, and an enchant for the equipped helmet."

M["Начать подготовку"] = "Start setup"

M["Последовательно обрабатывает символы и маунта, затем предлагает наложить чарку 44075 сразу на надетый шлем."] = "Processes glyphs and the mount in sequence, then offers to apply enchant 44075 directly to the equipped helmet."

M["Наложить чарку на шлем"] = "Enchant the helmet"

M["Чарка на голову"] = "Head enchant"

M["Нажмите, чтобы наложить чарку на показанный шлем"] = "Click to apply the enchant to the displayed helmet"

M["Не надет шлем — чарка 44075 пропущена"] = "No helmet is equipped — enchant 44075 was skipped"

M["Чарка 44075 готова: нажмите кнопку со шлемом"] = "Enchant 44075 is ready: click the helmet button"

M["Чарка на голову наложена"] = "Head enchant applied"

M["Чарка на голову не была использована"] = "The head enchant was not used"

M["Предметы подготовки не найдены в сумках"] = "Setup items were not found in your bags"

M["Подготовка: символов %d, маунт %s, чарка головы %s."] = "Setup: %d glyphs, mount %s, head enchant %s."

M["есть"] = "yes"

M["нет"] = "no"

M["Временный блок подготовки: символы, маунт и чарки на надетые предметы."] = "Temporary setup block: glyphs, a mount, and enchants for equipped items."

M["Последовательно обрабатывает символы и маунта, затем показывает каждый зачаровываемый предмет в мини-окне."] = "Processes glyphs and the mount in sequence, then displays each item to enchant in the mini window."

M["Подготовка: символов %d, маунт %s, чарок %d."] = "Setup: %d glyphs, mount %s, %d enchants."

M["плащ"] = "back"

M["пояс"] = "waist"

M["Временный блок подготовки: символы, маунт, чарки и самоцветы для шлема."] = "Temporary setup block: glyphs, a mount, enchants, and helmet gems."

M["Последовательно обрабатывает символы и маунта, чарует надетые предметы и вставляет два самоцвета в шлем."] = "Processes glyphs and the mount, enchants equipped items, and inserts two gems into the helmet."

M["Открыть гнёзда шлема"] = "Open helmet sockets"

M["Нажмите, чтобы открыть гнёзда показанного шлема"] = "Click to open the sockets of the displayed helmet"

M["Не удалось открыть гнёзда шлема"] = "Could not open the helmet sockets"

M["Не надет шлем — установка самоцветов пропущена"] = "No helmet is equipped — gem insertion was skipped"

M["Самоцветы для шлема готовы"] = "Helmet gems are ready"

M["Самоцветы вставлены в шлем"] = "Gems inserted into the helmet"

M["жёлтое гнездо"] = "yellow socket"

M["Подготовка: символов %d, маунт %s, чарок %d, самоцветов %d."] = "Setup: %d glyphs, mount %s, %d enchants, %d gems."

M["Временный блок подготовки: символы, маунт, чарки и самоцветы для экипировки."] = "Temporary setup block: glyphs, a mount, enchants, and gems for equipped items."

M["Последовательно обрабатывает символы и маунта, чарует надетые предметы и вставляет самоцветы в экипировку."] = "Processes glyphs and the mount, enchants equipped items, and inserts gems into the gear."

M["шлем"] = "helmet"

M["синее гнездо"] = "blue socket"

M["бесцветное гнездо"] = "prismatic socket"

M["Не удалось добавить гнездо — подойдите к наковальне и повторите"] = "Could not add the socket — move near an anvil and try again"

M["Каст гнезда не завершён — проверьте наковальню и реагенты"] = "Socket cast did not finish — check the anvil and reagents"

M["Заклинание гнезда не активировалось — проверьте профессию"] = "The socket spell did not activate — check the profession"

M["Каст гнезда не начался — подойдите к наковальне и повторите"] = "The socket cast did not start — move near an anvil and try again"

M["Сканирует окно персонажа и сумки. «Что надето» — только экипировка со слотами."] = "Scans the character window and bags. Worn gear lists slots separately."

M["Собирает itemID экипировки отдельно от сумок и открывает окно для копирования."] = "Collects equipped itemIDs separately from bags and opens a copy window."

M["Только надетые предметы: слот, itemID, INVTYPE. Чтобы потом надевать купленное в быстрый старт."] = "Only worn items: slot, itemID, INVTYPE. For auto-equipping purchases in Quick Start later."

M["Персонаж и сумки"] = "Character and bags"

M["Экипировка"] = "Equipment"

M["Содержимое сумок"] = "Bag contents"

M["Персонаж"] = "Character"

M["Боеприпасы"] = "Ammo"

M["Покупка %s у All start items."] = "Buy %s from All start items."

M["Покупка %dx %s у All start items."] = "Buy %dx %s from All start items."

M["Открывает панель закупки: цель, Старт, клик по NPC. Аддон дойдёт до вкладки предмета и купит его."] = "Opens the buy panel: target, Start, click the NPC. The addon opens the item tab and buys it."

M["Открывает панель закупки: цель, Старт, клик по NPC. Сначала сумки и надевание, затем остальные предметы по вкладкам."] = "Opens the buy panel: target, Start, click the NPC. Bags and equip first, then the remaining items by tab."

M["Сначала сумки и надевание, затем остальные предметы. Старт на панели."] = "Bags and equip first, then the remaining items. Press Start on the panel."

M["Сначала Плоский, Полеты, профессии и недокуп, затем сумки и остальное. Старт на панели."] = "First Flat, Flying, professions and the missing vendor items, then bags and the rest. Press Start on the panel."

M["Старт применяет таланты Bonjourepta. Затем: обучение, полёты, оружие, профессии, All start items и Рос'слай."] = "Start applies the Bonjourepta talents. Then: class training, flying, weapon skills, professions, All start items, and Ros'slay."

M["Открывает панель закупки. Кнопка Старт применяет таланты Bonjourepta и запускает маршрут NPC."] = "Opens the purchase panel. Start applies the Bonjourepta talents and begins the NPC route."

M["Первый открытый NPC — нужный. Затем ещё 3, всего 4. В чат: id, имя и какие окна."] = "The first NPC you open is the one we need. Then 3 more, 4 total. Chat prints id, name, and which windows."

M["Слушает открытие NPC. Первый — нужный, потом ещё 3."] = "Listens for NPC opens. The first is the one we need, then 3 more."

M["Тест: откройте нужного NPC, затем ещё 3. Всего 4."] = "Test: open the NPC you need, then 3 more. 4 total."

M["Уже 4 моба. Стоп."] = "Already 4 NPCs. Stopping."

M["Тест готов: 4 моба"] = "Test ready: 4 NPCs"

M["Купить предмет у All start items? Текущая база не изменится."] = "Buy the item from All start items? The current database will not change."

M["Надеваю"] = "Equipping"

M["Надето"] = "Equipped"

M["Не удалось надеть"] = "Could not equip"

M["Использую"] = "Using"

M["Выйдите из боя, чтобы использовать предмет"] = "Leave combat to use the item"

M["пропуск"] = "skip"

M["Печать базы в чат"] = "Print database to chat"

M["Печатает дерево вкладок и itemID — можно скопировать из чата."] = "Prints the tab tree and itemIDs so you can copy them from chat."

M["скан"] = "scan"

M["вкладок"] = "tabs"

M["вложенная вкладка"] = "nested tab"

M["Метка"] = "Marked"

M["Нет UnitID для метки"] = "No UnitID for the mark"

M["По умолчанию"] = "Default"

M["веду к Start Sets"] = "going to Start Sets"

M["открываю Start Sets"] = "opening Start Sets"

M["открываю Item Shop"] = "opening Item Shop"

M["Start Sets открыт"] = "Start Sets is open"

M["Start Sets: страница gossip"] = "Start Sets: gossip page"

M["Start Sets не открылся"] = "Start Sets did not open"

M["Не успел открыть Start Sets"] = "Timed out opening Start Sets"

M["Bonjourepta: Быстрый старт"] = "Bonjourepta: Quick start"

M["Продолжить"] = "Continue"

SarychUI.RegisterUIMap("enUS", M)

end



do

-- Extra UI string map: Russian source -> enUS (options pass)

local M = {}

M[" - текст"] = " - text"

M[" - эмоция"] = " - emote"

M[" Запустите: |cff00ff00/sui perfoptions|r, подождите ~0.5 с, затем |cff00ff00/sui perfoptions summary|r"] = " Run: |cff00ff00/sui perfoptions|r, wait ~0.5 s, then |cff00ff00/sui perfoptions summary|r"

M[" Сарыч / WotLK 3.3.5 / "] = " Sarych / WotLK 3.3.5 / "

M[" не найдено"] = " was not found"

M[" уже в списке."] = " is already in the list."

M[", тип: "] = ", type: "

M["...и ещё %d"] = "...and %d more"

M[": |cff00ff00Активен (авто)|r"] = ": |cff00ff00Active (auto)|r"

M[": |cff00ff00Активен|r"] = ": |cff00ff00Active|r"

M[": |cff808080не загружен|r"] = ": |cff808080not loaded|r"

M[": |cffff8800Неактивен|r"] = ": |cffff8800Inactive|r"

M["Ctrl+Enter|r: Авто"] = "Ctrl+Enter|r: Auto"

M["Ctrl+Shift+Enter|r: Крик"] = "Ctrl+Shift+Enter|r: Yell"

M["ElvUI - встроенные nameplates ElvUI. Стандартный внешний вид - стандартные индикаторы Blizzard."] = "ElvUI - built-in ElvUI nameplates. Classic WoW - standard Blizzard nameplates."

M["ElvUI индикаторы"] = "ElvUI nameplates"

M["FCT: ауры"] = "FCT: auras"

M["FCT: вход в бой"] = "FCT: combat state"

M["FCT: лечение"] = "FCT: healing"

M["FCT: лечение союзников"] = "FCT: friendly heals"

M["FCT: мало маны/здоровья"] = "FCT: low mana/health"

M["FCT: механики заклинаний"] = "FCT: spell mechanics"

M["FCT: механики на других"] = "FCT: mechanics on others"

M["FCT: периодическая энергия"] = "FCT: periodic energy"

M["FCT: периодический урон"] = "FCT: periodic damage"

M["FCT: проки"] = "FCT: procs"

M["FCT: репутация"] = "FCT: reputation"

M["FCT: серия приёмов"] = "FCT: combo points"

M["FCT: снижение урона"] = "FCT: damage reduction"

M["FCT: уклонение/парирование"] = "FCT: dodge/parry"

M["FCT: урон питомца"] = "FCT: pet damage"

M["FCT: урон цели"] = "FCT: target damage"

M["FCT: честь"] = "FCT: honor"

M["FCT: энергия"] = "FCT: energy"

M["PVP-титул у игрока"] = "Player PvP title"

M["Shift+Enter|r: Сказать"] = "Shift+Enter|r: Say"

M["[Поиск]"] = "[Search]"

M["|TInterface\\CHATFRAME\\ChatFrameTab:16:32:0:0|t Изменить внешний вид вкладок чата"] = "|TInterface\\CHATFRAME\\ChatFrameTab:16:32:0:0|t Change chat tab appearance"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-BattleBro-Up:15.3:15.3:0:0|t Скрыть кнопку друзей"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-BattleBro-Up:15.3:15.3:0:0|t Hide friends button"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-Chat-Up:15.3:15.3:0:0|t Скрыть кнопку общения"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-Chat-Up:15.3:15.3:0:0|t Hide social button"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollEnd-Up:18:18:0:0|t Скрыть стрелку перемещения в конец"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollEnd-Up:18:18:0:0|t Hide jump-to-bottom arrow"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollUp-Up:18:18:0:0|t Скрыть стрелки вверх и вниз"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollUp-Up:18:18:0:0|t Hide up/down arrows"

M["|cFFFFD700Благодарности:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_"] = "|cFFFFD700Credits:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_"

M["|cFFFFD700Пометка:|r Модуль разработан благодаря предложению |cff1784d1Hannahmckay|r обратить внимание на Leatrix Maps 3.3.5 от 5Buttons.\n\nSarychUI Maps объединяет идеи и возможности Mapster, Leatrix Maps и WDM в единой реализации для SarychUI."] = "|cFFFFD700Note:|r This module was made after |cff1784d1Hannahmckay|r suggested looking at Leatrix Maps 3.3.5 by 5Buttons.\n\nSarychUI Maps combines ideas and features from Mapster, Leatrix Maps and WDM in a single SarychUI implementation."

M["ui.cff808080elvui_nameplates_are_dynamic_they_can_g_ee549964"] = "|cff808080ElvUI nameplates are dynamic - they can grow and shrink.\nThe sliders above set the base position. Here is extra offset from plate width/height.\nEnable the needed group and set the factor != 0, otherwise there is no offset.|r"

M["ui.cff808080when_an_elvui_nameplate_grows_target_et_f32196aa"] = "|cff808080When an ElvUI nameplate grows (target, etc.), center icons (CC/cast) grow too.\n* \"How much they grow\" - growth strength (1.0 ~= same as the plate).\n* \"Growth cap\" - ceiling, e.g. 0.20 = no more than +20%.|r"

M["|cff808080Модуль совместимости не загружен|r"] = "|cff808080Compatibility module is not loaded|r"

M["|cff888888Кнопки не найдены. Нажмите «Обновить список кнопок».|r"] = "|cff888888No buttons found. Click \"Refresh button list\".|r"

M["|cffffd200SarychUI Chat:|r Фильтр добавлен: "] = "|cffffd200SarychUI Chat:|r Filter added: "

M["|cffffd200SarychUI Chat:|r Фильтр удален: "] = "|cffffd200SarychUI Chat:|r Filter removed: "

M["|cffffd200SarychUI Chat:|r Фильтр уже существует: "] = "|cffffd200SarychUI Chat:|r Filter already exists: "

M["|cffffd200SarychUI:|r OptionsCore не загружен."] = "|cffffd200SarychUI:|r OptionsCore is not loaded."

M["|cffffd200SarychUI:|r |cff00ff00 AwesomeWotlk поддержка включена. Установлено nameplateDistance = 42"] = "|cffffd200SarychUI:|r |cff00ff00 AwesomeWotlk support enabled. Set nameplateDistance = 42"

M["|cffffd200SarychUI:|r |cff00ff00 Заклинание добавлено: "] = "|cffffd200SarychUI:|r |cff00ff00 Spell added: "

M["|cffffd200SarychUI:|r |cff00ff00 Заклинание удалено: "] = "|cffffd200SarychUI:|r |cff00ff00 Spell removed: "

M["|cffffd200SarychUI:|r |cff00ff00 Тестовый режим включен"] = "|cffffd200SarychUI:|r |cff00ff00 Test mode enabled"

M["|cffffd200SarychUI:|r |cff00ff00 Тестовый режим выключен"] = "|cffffd200SarychUI:|r |cff00ff00 Test mode disabled"

M["|cffffd200SarychUI:|r |cffff0000 CVar 'nameplateDistance' не найден. Убедитесь, что используете AwesomeWotlk."] = "|cffffd200SarychUI:|r |cffff0000 CVar 'nameplateDistance' was not found. Make sure you are using AwesomeWotlk."

M["|cffffd200SarychUI:|r |cffff0000 Заклинание с ID "] = "|cffffd200SarychUI:|r |cffff0000 Spell with ID "

M["|cffffd200SarychUI:|r |cffff0000 Неверный ID заклинания"] = "|cffffd200SarychUI:|r |cffff0000 Invalid spell ID"

M["|cffffd200SarychUI:|r |cffff0000 Ошибка: "] = "|cffffd200SarychUI:|r |cffff0000 Error: "

M["|cffffd200SarychUI:|r Быстрые настройки применены."] = "|cffffd200SarychUI:|r Quick settings applied."

M["|cffffd200SarychUI:|r Графика применена (%s @ %s Hz). Нужен полный перезапуск игры."] = "|cffffd200SarychUI:|r Graphics applied (%s @ %s Hz). A full game restart is required."

M["Авто"] = "Auto"

M["Автолут"] = "Auto loot"

M["Автоматизация различных игровых действий"] = "Automation of various game actions"

M["Автообновление заданий"] = "Auto quest progress"

M["Автор: "] = "Author: "

M["Агрессивный"] = "Aggressive"

M["ui.alternate_layout_on_the_right_b005c4ef"] = "Alternate layout on the right"

M["ui.auras_per_row_dc3844a7"] = "Auras per row"

M["Безопасный"] = "Safe"

M["Блики (specular)"] = "Specular highlights"

M["Блок изменения размера окна"] = "Lock window size"

M["Большой фрейм фокуса"] = "Full-size focus frame"

M["Быстрые настройки"] = "Quick settings"

M["Быстрые настройки применены!\n\nДля полного применения изменений рекомендуется выполнить перезагрузку интерфейса."] = "Quick settings applied!\n\nReload the UI to fully apply the changes."

M["ui.colors_player_names_by_class_on_the_battleground_7bf9a828"] = "Colors player names by class on the battleground scoreboard."

M["Варианты: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"] = "Options: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"

M["Введите корректный itemID."] = "Enter a valid itemID."

M["Введите текст исключения."] = "Enter exception text."

M["Версия: "] = "Version: "

M["ui.vertical_offset_relative_to_the_dragonflight_lay_06910402"] = "Vertical offset relative to the Dragonflight layout."

M["Вертикальное смещение текста дистанции."] = "Vertical offset of the distance text."

M["Вертикальное смещение тени текста."] = "Vertical offset of the text shadow."

M["Вкл"] = "On"

M["ui.enables_buff_and_debuff_size_sliders_on_target_a_94a592d2"] = "Enables buff and debuff size sliders on target and focus frames."

M["Включено"] = "Enabled"

M["Включить алиасы команд на транслите (например: /куцдуф -> /reload)"] = "Enable translit command aliases (for example: /куцдуф -> /reload)"

M["Включить анимации чата"] = "Enable chat animations"

M["Включить быструю прокрутку при зажатом Shift"] = "Enable fast scroll while holding Shift"

M["Включить быструю прокрутку чата при зажатой клавише Shift"] = "Enable fast chat scrolling while holding Shift"

M["Включить возможность копирования URL-адресов из чата"] = "Enable copying URL addresses from chat"

M["Включить горячие клавиши чата"] = "Enable chat hotkeys"

M["Включить или выключить сокращения названий каналов в чате"] = "Enable or disable abbreviated channel names in chat"

M["Включить кастомную позицию окна подсказок"] = "Enable custom tooltip window position"

M["Включить кастомные анимации чата"] = "Enable custom chat animations"

M["Включить кастомный внешний вид вкладок чата"] = "Enable custom chat tab appearance"

M["Включить копирование ссылок URL"] = "Enable URL copy"

M["Включить отображение дистанции"] = "Enable distance display"

M["Включить панель чата |cFFFFD700ChatBar|r"] = "Enable |cFFFFD700ChatBar|r chat bar"

M["ui.enable_totem_support_c9a57b38"] = "Enable totem support"

M["Включить распознаватель транслита \"/куцдуф\" как \"/reload\""] = "Enable translit recognizer \"/куцдуф\" as \"/reload\""

M["Включить распознаватель транслита |cFFFFD700\"/куцдуф\"|r как |cFFFFD700\"/reload\"|r"] = "Enable translit recognizer |cFFFFD700\"/куцдуф\"|r as |cFFFFD700\"/reload\"|r"

M["Включить сокращения каналов"] = "Enable channel abbreviations"

M["Время видимости (сек)"] = "Visible time (sec)"

M["Все ранги заклинаний"] = "All spell ranks"

M["Вспышка края экрана"] = "Screen edge flash"

M["Всё уже применено - менять нечего."] = "Everything is already applied - nothing to change."

M["Вы уверены, что хотите удалить %s?"] = "Are you sure you want to remove %s?"

M["Выберите, какую карту использовать."] = "Choose which map to use."

M["Выбор системы индикаторов здоровья / nameplates."] = "Choose the health / nameplate indicator system."

M["Выбор типа карты"] = "Map type selection"

M["Выкл"] = "Off"

M["Выключение модуля переключает карту на стандартную WoW и требует перезагрузки."] = "Disabling the module switches to classic WoW map and requires a reload."

M["Выключено"] = "Disabled"

M["ui.split_ammunition_separately_ac442b31"] = "Split ammunition separately"

M["ui.move_food_and_recovery_to_the_bottom_row_41fa22c4"] = "Move food and recovery to the bottom row"

M["ui.split_quest_items_separately_96a69a26"] = "Split quest items separately"

M["Гильдия"] = "Guild"

M["ui.horizontal_offset_relative_to_the_dragonflight_l_c3c32fd5"] = "Horizontal offset relative to the Dragonflight layout (without side bars; bars are added automatically)."

M["Горизонтальное смещение текста дистанции."] = "Horizontal offset of the distance text."

M["Горизонтальное смещение тени текста."] = "Horizontal offset of the text shadow."

M["Готовый баланс плавности и скорости очистки памяти."] = "A ready-made balance between smoothness and memory cleanup speed."

M["Граница шрифта"] = "Font outline"

M["ui.party_907efbd4"] = "Party"

M["Дальность в рейде"] = "Raid range"

M["Дальность прорисовки"] = "View distance"

M["Дальность травы/земли"] = "Ground clutter distance"

M["ui.decorative_header_bar_from_the_quest_tracker_tex_bc9f1cf4"] = "Decorative header bar from the quest tracker texture (Dragonflight) on bag and bank windows."

M["ui.decorative_tracker_header_texture_dragonflight_o_edd5913b"] = "Decorative tracker header texture (Dragonflight only)."

M["Делает арена фреймы полупрозрачными (50%), когда противник дальше 40 ярдов.\n\nРаботает только с AwesomeWotlk."] = "Makes arena frames 50% transparent when the enemy is farther than 40 yards.\n\nRequires AwesomeWotlk."

M["Детали окружения"] = "Environment detail"

M["Динамический ракурс"] = "Dynamic camera pivot"

M["Дистанция до неймплейта"] = "Nameplate distance"

M["Дистанция камеры (factor)"] = "Camera distance (factor)"

M["ui.distance_to_the_left_of_the_name_all_elvui_plate_ecc83eb9"] = "Show distance to the left of the name on Blizzard and ElvUI nameplates. When off, use the position beside the nameplate with X/Y offsets. Name anchoring ignores offsets. Does not affect totems and pets shown as icons."

M["ui.length_f3954de2"] = "Length"

M["Для включения модуля индикаторов здоровья требуется перезагрузка интерфейса."] = "Enabling the nameplate module requires a UI reload."

M["Для включения модуля карты требуется перезагрузка интерфейса."] = "Enabling the map module requires a UI reload."

M["Для полного применения изменения типа индикаторов здоровья необходимо перезагрузить интерфейс."] = "A UI reload is required to fully apply the nameplate type change."

M["ui.for_elvui_totems_shown_as_an_icon_no_hp_bar_plac_b5af2a7f"] = "For ElvUI totems shown as an icon (no HP bar), place distance immediately to the left of the icon. Normal totem nameplates are unchanged."

M["ui.added_by_request_hannahmckay_c26de524"] = "Added by request: Hannahmckay"

M["Добавлено по просьбе: Elamaunt"] = "Added by request: Elamaunt"

M["ui.fraction_of_plate_height_added_to_the_vertical_o_ed36fe5d"] = "Fraction of plate height added to the vertical offset of player icons. Only works if \"Player abilities\" is enabled."

M["ui.fraction_of_plate_width_added_to_the_horizontal__d9247376"] = "Fraction of plate width added to the horizontal offset of player icons. Only works if \"Player abilities\" is enabled."

M["ui.extra_scale_for_category_header_text_1_the_size__221816f0"] = "Extra scale for category header text (1 = the size above)."

M["ui.food_drinks_and_health_or_mana_recovery_potions__bc686838"] = "Food/drinks and health or mana recovery potions/flasks are shown in a separate bottom row and visually removed from the main grid."

M["ui.if_unchecked_the_default_color_is_used_usually_y_063d6364"] = "If unchecked, the default color is used (usually yellow)"

M["ui.if_checked_you_automatically_release_after_dying_104af709"] = "If checked, you automatically release after dying in a battleground.\n\nYou will not auto-release if you can self-resurrect (soulstone, reincarnation, etc.)."

M["Задержка перед показом вкладок чата"] = "Delay before showing chat tabs"

M["Задержка перед скрытием вкладок чата"] = "Delay before hiding chat tabs"

M["Задержка показа вкладок (сек)"] = "Tab show delay (sec)"

M["Задержка скрытия вкладок (сек)"] = "Tab hide delay (sec)"

M["Заклинания с более высоким приоритетом будут иметь приоритет независимо от длительности"] = "Spells with a higher priority win regardless of duration"

M["ui.replaces_smileys_with_icons_in_speech_bubbles_ab_25bc65ae"] = "Replaces smileys with icons in speech bubbles above characters.\n\n|cffff8080Performance impact:|r bubbles are unnamed frames with no events, so they must be found by polling WorldFrame several times per second. In crowded areas this loads the CPU. Emoji in chat itself has no such cost."

M["ui.replaces_the_default_colored_background_behind_n_a7385018"] = "Replaces the default colored background behind names on frames."

M["Заменять имена на номер на неймплейтах"] = "Replace names with numbers on nameplates"

M["Заменять иконки символов"] = "Replace glyph icons"

M["Подменяет стандартные иконки символов в окне символов, сумках, у торговцев и в других окнах предметов на более наглядные."] = "Replaces default glyph icons in the glyph frame, bags, vendors and other item views with clearer ones."

M["Звуки угрозы"] = "Threat sounds"

M["Значение UI scale"] = "UI scale value"

M["Игровые подсказки"] = "Game tips"

M["ui.change_auras_per_row_85ba23af"] = "Change auras per row"

M["Изменить позицию окна"] = "Change window position"

M["ui.change_aura_size_cfb1ee58"] = "Change aura size"

M["Изменить фон"] = "Custom background"

M["ui.custom_background_your_color_and_opacity_class_c_5d363890"] = "Custom background - your color and opacity. Class color - background uses the unit's class color."

M["Иконки символов"] = "Glyph icons"

M["ui.class_colored_names_in_the_pvp_scoreboard_a8d2a85c"] = "Class-colored names in the PvP scoreboard"

M["ui.class_colored_names_07036e8e"] = "Class-colored names"

M["Имена стражей врага"] = "Enemy guardian names"

M["Имена стражей союзников"] = "Friendly guardian names"

M["Имена тотемов врага"] = "Enemy totem names"

M["Имена тотемов союзников"] = "Friendly totem names"

M["Инструменты и утилиты"] = "Tools and utilities"

M["Информация о зоне"] = "Zone information"

M["ui.exclude_player_frame_23a89d59"] = "Exclude player frame"

M["ui.use_custom_color_007e9eca"] = "Use custom color"

M["Каждое открытие карты сбрасывает положение и масштаб на значения по умолчанию."] = "Each time the map opens, position and scale reset to defaults."

M["Камень возвращения уже закреплён первым слотом и не добавляется в список."] = "The Hearthstone is already pinned as the first slot and is not added to the list."

M["Канал набора в гильдию"] = "Guild recruitment channel"

M["Каналы"] = "Channels"

M["Карта SarychUI"] = "SarychUI map"

M["Карта становится прозрачнее, пока персонаж идёт. Наведение мыши возвращает обычную непрозрачность."] = "The map becomes more transparent while the character is moving. Mouseover restores normal opacity."

M["Качество внешних теней"] = "Environment shadow quality"

M["Качество текстур"] = "Texture quality"

M["ui.quest_items_are_shown_as_a_separate_group_in_the_480a0939"] = "Quest items are shown as a separate group in the bottom split."

M["Классическая - три опциональных группы снизу.\nAdiBags - предметы раскладываются по секциям и сортируются как в AdiBags (квест, экипировка, расходники и т.д.)."] = "Classic - three optional groups at the bottom.\nAdiBags - items are split into sections and sorted like AdiBags (quest, gear, consumables, etc.)."

M["ui.classic_standard_wotlk_watchframe_dragonflight_h_cd268693"] = "Classic - standard WotLK WatchFrame.\nDragonflight - header and font; default WoW position, optional DragonUI-style offset."

M["Клик по всему окну чата"] = "Whole chat window clickable"

M["Кнопка мыши для перемещения увеличенной карты. Колёсико масштабирует независимо."] = "Mouse button used to pan the zoomed map. The mouse wheel zooms independently."

M["Колесо чата"] = "Chat mouse wheel"

M["Количество шагов"] = "Step count"

M["Количество шагов для быстрой прокрутки"] = "Number of steps for fast scrolling"

M["Контроллер GC"] = "GC controller"

M["Крик"] = "Yell"

M["Кэш StatusBar"] = "StatusBar cache"

M["Кэш повторных обновлений StatusBar"] = "Redundant StatusBar update cache"

M["ui.lines_or_particles_f8c2a0e0"] = "Lines or particles"

M["Личные сообщения"] = "Whispers"

M["Локальное время"] = "Local time"

M["Лёгкий"] = "Light"

M["Макс. дистанция камеры"] = "Max camera distance"

M["ui.maximum_extra_size_for_center_icons_for_example__70aeff5b"] = "Maximum extra size for center icons. For example 0.20 = no more than +20% of the normal size."

M["Масштаб UI"] = "UI scale"

M["ui.scale_and_background_467f0737"] = "Scale and background"

M["ui.window_scale_7b7928a8"] = "Window scale"

M["ui.scale_of_bag_and_bank_windows_1_0_100_independen_d85a69cc"] = "Scale of bag and bank windows (1.0 = 100%). Independent of other size settings."

M["ui.font_scale_5bee06e6"] = "Font scale"

M["Менеджер экипировки"] = "Equipment manager"

M["Минимальный масштаб"] = "Minimum scale"

M["Минимальный размер иконки"] = "Minimum icon size"

M["Модуль выключен. Включите модуль, чтобы открыть его настройки."] = "Module is disabled. Enable the module to open its settings."

M["Модуль выключен..."] = "Module disabled..."

M["Модуль выключен: будет использована стандартная карта WoW.\nДля применения требуется перезагрузка интерфейса."] = "Module disabled: the classic WoW map will be used.\nA UI reload is required to apply."

M["Модуль выключен: будут использованы стандартные индикаторы WoW.\nДля применения требуется перезагрузка интерфейса."] = "Module disabled: classic WoW nameplates will be used.\nA UI reload is required to apply."

M["Модуль не загружен"] = "Module is not loaded"

M["Модуль отображает ауры на индикаторах здоровья."] = "The module displays auras on nameplates."

M["ui.in_arena_and_battlegrounds_tab_selects_enemy_pla_7b064175"] = "In arena and battlegrounds TAB selects enemy players, not mobs."

M["На арене показывает номера arena1-5 на неймплейтах врагов вместо имени."] = "On arena, shows arena1-5 numbers on enemy nameplates instead of names."

M["ui.on_arena_hides_the_party_and_raid_labels_above_u_c1060b99"] = "On arena, hides the \"Party\" and \"Raid\" labels above unit frames. Outside arena the text is left alone."

M["Нажмите клавишу для назначения. ESC - сбросить. Повторный клик - отмена."] = "Press a key to bind. ESC - clear. Click again to cancel."

M["Найдено кнопок: |cff33ff99%d|r"] = "Buttons found: |cff33ff99%d|r"

M["Насколько прозрачны неисследованные области после раскрытия тумана войны."] = "How transparent unexplored areas are after revealing fog of war."

M["Насколько сильно сдвигается карта при перетаскивании с зажатой кнопкой перемещения."] = "How far the map moves when dragging with the pan button held."

M["Настройка главной панели команд и панелей действий"] = "Main command bar and action bar settings"

M["Настройка миникарты"] = "Minimap settings"

M["Настройка отображения текста перезарядки и таймеров"] = "Cooldown text and timer display settings"

M["Настройка чата и сообщений"] = "Chat and message settings"

M["Настройки заклинаний"] = "Spell settings"

M["Настройки модификаций фреймов"] = "Unit frame modification settings"

M["Настройки параметров для: "] = "Settings for: "

M["Настройки условий отображения"] = "Display condition settings"

M["Не запоминать положение"] = "Do not remember position"

M["ui.do_not_color_the_name_on_the_player_frame_applie_ef2a4fbc"] = "Do not color the name on the player frame. Applies to target and focus only."

M["ui.do_not_change_the_name_background_on_the_player__f708825b"] = "Do not change the name background on the player frame. Applies to target and focus only."

M["Не назначено"] = "Not bound"

M["Не отображать при ГКД"] = "Hide on GCD"

M["Не отправляет движку одинаковые значения полос здоровья, ресурсов и прогресса повторно."] = "Does not send the same health, resource, or progress bar values to the engine again."

M["Не показывать текст, если итоговый масштаб иконки меньше"] = "Do not show text if the final icon scale is smaller"

M["Не показывать текст, если ширина/высота иконки меньше"] = "Do not show text if the icon width/height is smaller"

M["Неизвестная ошибка"] = "Unknown error"

M["Неизвестный предмет (ID: %s)"] = "Unknown item (ID: %s)"

M["Неймплейты врагов"] = "Enemy nameplates"

M["Нет доступных профилей"] = "No profiles available"

M["Нет настроек в этой секции."] = "No settings in this section."

M["Нет элементов в списке."] = "No items in the list."

M["Новая Вкладка "] = "New Tab "

M["Нужен полный перезапуск игры."] = "A full game restart is required."

M["Обнаружение DLL"] = "DLL detection"

M["Обучающие подсказки"] = "Tutorials"

M["ui.bypasses_client_api_limits_more_stable_accurate__38c7c541"] = "Bypasses client API limits: more stable, accurate, and faster. Without Awesome it stays within a normal client."

M["Обычный чат"] = "Say"

M["Ограничение FPS"] = "FPS cap"

M["Оконный режим"] = "Windowed mode"

M["ui.colors_names_on_target_and_focus_frames_by_class_2ee662fd"] = "Colors names on target and focus frames by class."

M["Оптимизация Lua"] = "Lua optimization"

M["Оптимизация экрана загрузки"] = "Loading screen optimization"

M["Открыть настройки SarychUI -> Карта."] = "Open SarychUI -> Map settings."

M["Открыть настройки классических фреймов арены."] = "Open classic arena frame settings."

M["Открыть настройки стандартных сумок."] = "Open default bag settings."

M["Открыть окно настроек Carbonite (/carb options)."] = "Open the Carbonite settings window (/carb options)."

M["Открыть окно настроек ElvUI NamePlates (/enp)."] = "Open the ElvUI NamePlates settings window (/enp)."

M["Отмена"] = "Cancel"

M["Отслеживание заданий"] = "Quest tracking"

M["Офицеры"] = "Officer"

M["Оффлайн в гильдии"] = "Offline in guild"

M["Ошибки скриптов"] = "Script errors"

M["Память Lua"] = "Lua memory"

M["Панели команд 1-4: %s/%s/%s/%s -> %s/%s/%s/%s"] = "Action bars 1-4: %s/%s/%s/%s -> %s/%s/%s/%s"

M["Перемещение карты"] = "Map panning"

M["ui.tab_retargeting_0985137c"] = "TAB retargeting"

M["Пиксельное свечение"] = "Pixel glow"

M["Плотность погоды"] = "Weather density"

M["Подробные подсказки"] = "Detailed tooltips"

M["Подсказки новичкам"] = "Newbie tips"

M["Подтверждаю"] = "I confirm"

M["ui.position_x_b3623749"] = "Position X"

M["ui.position_y_444abafa"] = "Position Y"

M["Позиция окна SarychUI сумки сброшена."] = "SarychUI bag window position reset."

M["Позиция окна банка SarychUI сумки сброшена."] = "SarychUI bank window position reset."

M["Пока удерживается {SUI_MODIFIER}, кнопка общения будет в стандартном состоянии и месте. При отпускании вернётся к настройке скрытия."] = "While {SUI_MODIFIER} is held, the social button is in its default state and place. On release it returns to the hide setting."

M["ui.show_a_frame_and_drag_handle_for_the_tracker_lik_7d1458af"] = "Show a frame and drag handle for the tracker (like minimap / unit frames)."

M["ui.show_glow_66edb6d2"] = "Show glow"

M["Показывать иконки предметов, заклинаний и достижений в окне подсказок чата"] = "Show item, spell, and achievement icons in the chat tooltip window"

M["Показывать кнопку общения при зажатии {SUI_MODIFIER}"] = "Show the social button while holding {SUI_MODIFIER}"

M["ui.show_a_glow_on_this_spell_s_icon_ef0abc3a"] = "Show a glow on this spell's icon"

M["ui.show_header_background_7dd547e5"] = "Show header background"

M["Показывать это заклинание на неймплейтах"] = "Show this spell on nameplates. All ranks with the same name are included."

M["Показывать это заклинание на неймплейтах. Все ранги с тем же названием тоже учитываются."] = "Show this spell on nameplates. All ranks with the same name are included."

M["ID заклинания. Остальные ранги с тем же названием подхватываются автоматически."] = "Spell ID. Other ranks with the same name are picked up automatically."

M["Поле боя"] = "Battleground"

M["Пользовательский приоритет"] = "Custom priority"

M["Превью талантов"] = "Talent preview"

M["Предупреждение об угрозе"] = "Threat warning"

M["Предупреждения рейда"] = "Raid warnings"

M["При смене типа карты требуется перезагрузка интерфейса."] = "Changing the map type requires a UI reload."

M["ui.anchor_to_name_9cf1406b"] = "Anchor to name"

M["Приоритет"] = "Priority"

M["Приоритет заклинания"] = "Spell priority"

M["Проекционные текстуры"] = "Projected textures"

M["Прозрачность при движении"] = "Opacity while moving"

M["Прозрачность тумана войны"] = "Fog of war opacity"

M["ui.background_opacity_categories_bca21577"] = "Background opacity (categories)"

M["ui.window_background_opacity_868a5242"] = "Window background opacity"

M["Простая рамка"] = "Simple border"

M["Профиль GC"] = "GC profile"

M["Пусто = название Blizzard. Ввод применяется кнопкой OK."] = "Empty = Blizzard name. Input is applied with the OK button."

M["Работает только при наличии nameplate_range.dll. Статус: Система."] = "Requires nameplate_range.dll. Status: System."

M["Развернуть окно"] = "Maximize window"

M["ui.item_splitting_c1a8be68"] = "Item splitting"

M["Различные инструменты и утилиты"] = "Various tools and utilities"

M["ui.target_aura_size_c6238bfa"] = "Target aura size"

M["ui.size_of_buffs_and_debuffs_on_target_and_focus_fr_fa7f4ea3"] = "Size of buffs and debuffs on target and focus frames that you did not apply."

M["ui.size_of_buffs_and_debuffs_on_target_and_focus_fr_040d0993"] = "Size of buffs and debuffs on target and focus frames that you (or your pet) applied."

M["ui.own_aura_size_961747ec"] = "Own aura size"

M["Размер текста (1-10 мин)"] = "Text size (1-10 min)"

M["Размер текста (< 60 сек)"] = "Text size (< 60 sec)"

M["Размер текста (>10 мин)"] = "Text size (> 10 min)"

M["Размер текста дистанции."] = "Distance text size."

M["Размер текста для 1:00-9:59 и >=10 минут"] = "Text size for 1:00-9:59 and >= 10 minutes"

M["Размер текста для значений в минутах >= 10"] = "Text size for minute values >= 10"

M["Размер текста для оставшегося времени менее 60 секунд"] = "Text size when remaining time is under 60 seconds"

M["ui.quest_tracker_text_size_dragonflight_only_defaul_5d6251be"] = "Quest tracker text size (Dragonflight only). Default 11, same as the default UI."

M["Разрешение"] = "Resolution"

M["Разрешить от других игроков"] = "Allow from other players"

M["Разрешить отображение этого заклинания в категории 'other' даже если оно наложено другим игроком"] = "Allow this spell in the 'other' category even if another player applied it"

M["ui.dragonflight_style_placement_ec9f03e3"] = "Dragonflight-style placement"

M["Режим беседы"] = "Conversation mode"

M["Режим загрузки"] = "Loading mode"

M["Режим работы"] = "Operating mode"

M["ui.split_mode_ca055c69"] = "Split mode"

M["Рейд"] = "Raid"

M["Рейдовые фреймы"] = "Raid frames"

M["Рекомендованная графика"] = "Recommended graphics"

M["Рекомендуемый уровень, рыбалка, территория и список подземелий на карте мира."] = "Recommended level, fishing, territory, and dungeon list on the world map."

M["ui.glow_a4d6b553"] = "Glow"

M["Свечение кнопки действия"] = "Action button glow"

M["Свечение при автоприменении"] = "Glow on auto-apply"

M["Свободные слоты сумок"] = "Free bag slots"

M["Сглаживание (MSAA)"] = "Anti-aliasing (MSAA)"

M["ui.moves_the_tracker_from_the_default_wow_position__9045109d"] = "Moves the tracker from the default WoW position (accounting for side bars) toward the DragonUI layout. You can still tune X/Y and drag freely."

M["Секция не найдена."] = "Section not found."

M["Системные"] = "System"

M["ui.how_many_auras_to_show_in_one_row_on_the_player__ad6458a4"] = "How many auras to show in one row on the player buff bar."

M["ui.how_many_buffs_fit_in_one_row_on_the_target_fram_d1470f6e"] = "How many buffs fit in one row on the target frame. Higher values make a longer row."

M["Скорость авто-следования"] = "Camera follow speed"

M["Скорость наклона камеры"] = "Camera pitch speed"

M["Скорость поворота"] = "Turn speed"

M["ui.hides_the_level_number_on_player_target_and_focu_f1b80927"] = "Hides the level number on player, target, and focus frames."

M["Скрывать группу в рейде"] = "Hide party in raid"

M["Скрывать и показывать при зажатии {SUI_MODIFIER}"] = "Hide and show while holding {SUI_MODIFIER}"

M["Скрывать текст кулдауна на способностях с глобальным временем восстановления (ГКД ~1.5 сек)"] = "Hide cooldown text on abilities with a global cooldown (GCD ~1.5 sec)"

M["Скрытие аур, подсветка развеивания и управление баффами персонажа"] = "Aura hiding, dispel highlighting, and player buff bar control"

M["ui.hide_cffffd700target_of_target_r_auras_8b4d30b8"] = "Hide \"|cFFFFD700target of target|r\" auras"

M["ui.hide_auras_on_the_cffffd700target_of_target_r_fr_e69e25e8"] = "Hide auras on the \"|cFFFFD700target of target|r\" frame"

M["Скрыть и показывать при зажатии {SUI_MODIFIER}"] = "Hide and show while holding {SUI_MODIFIER}"

M["Скрыть кнопку друзей в чате"] = "Hide the friends button in chat"

M["Скрыть кнопку общения"] = "Hide social button"

M["Скрыть кнопку общения в чате"] = "Hide the social button in chat"

M["Скрыть стрелки прокрутки вверх и вниз в чате"] = "Hide chat scroll up and down arrows"

M["Скрыть стрелку перемещения в конец чата"] = "Hide the jump-to-bottom chat arrow"

M["ui.hide_party_raid_text_cfcf6ed3"] = "Hide \"Party/Raid\" text"

M["ui.hide_elite_border"] = "Disable elite borders"
M["ui.hide_elite_border_desc"] = "Hide dragons on target and focus frames for elite and rare creatures and world bosses."
M["ui.hide_level_on_frames_ed781d3a"] = "Hide level on frames"

M["Смена режима аур на неймплейтах требует перезагрузки интерфейса."] = "Changing nameplate aura mode requires a UI reload."

M["Спам лута"] = "Loot spam"

M["Список"] = "List"

M["Стандартный"] = "Standard"

M["Стиль контура текста дистанции."] = "Outline style of the distance text."

M["Стиль тумана"] = "Fog style"

M["Стиль тумана Leatrix"] = "Leatrix fog style"

M["Стиль чата"] = "Chat style"

M["Стиль шрифта"] = "Font style"

M["ui.arrows_bullets_and_similar_ammunition_are_shown__2d570e86"] = "Arrows, bullets, and similar ammunition are shown as a separate group in the bottom split."

M["ui.countdown_timers_on_invites_the_party_raid_invit_f476f420"] = "Countdown timers:\n* On invites - the party/raid invite window and dungeon ready dialog (LFG).\n* Before doors open - center of the screen before an arena or battleground starts."

M["Также применятся настройки чата."] = "Chat settings will also be applied."

M["Такое исключение уже есть в списке."] = "That exception is already in the list."

M["Текст перезарядки"] = "Cooldown text"

M["Текст статуса игрока"] = "Player status text"

M["Текст статуса питомца"] = "Pet status text"

M["Текст статуса цели"] = "Target status text"

M["Тени"] = "Shadows"

M["Тип индикаторов здоровья"] = "Nameplate type"

M["Масштаб стандартных индикаторов здоровья WoW."] = "Scale for classic WoW nameplates."

M["Тип карты"] = "Map type"

M["Тип фреймов арены"] = "Arena frame type"

M["ui.thickness_3c149a80"] = "Thickness"

M["ui.quest_tracker_caa65768"] = "Quest tracker"

M["Тяжёлый"] = "Heavy"

M["Угроза в процентах"] = "Numeric threat"

M["Удалить заклинание"] = "Remove spell"

M["Удалить это заклинание из списка"] = "Remove this spell from the list"

M["Уже совпадает с целевыми значениями."] = "Already matches the target values."

M["Умное управление Lua и защита от лишних обновлений StatusBar."] = "Smart Lua management and protection from redundant StatusBar updates."

M["Уровень предмета"] = "Item level"

M["Фильтр нецензурной лексики"] = "Profanity filter"

M["Фильтрация текстур"] = "Texture filtering"

M["ui.name_background_9b08b4c8"] = "Name background"

M["ui.bag_and_bank_window_background_without_item_cate_0e76b0e4"] = "Bag and bank window background without item categories. Default 65%. 0 - fully transparent, 1 - opaque."

M["ui.window_background_when_item_categories_adibags_a_089748db"] = "Window background when item categories (AdiBags) are enabled. Default 85%."

M["Фреймы арены"] = "Arena frames"

M["Функционал"] = "Features"

M["ui.color_92ab62ad"] = "Color"

M["ui.glow_color_and_opacity_opens_the_standard_color__7cf23acb"] = "Glow color and opacity. Opens the standard color picker."

M["ui.color_and_opacity_of_the_background_behind_the_n_8510128f"] = "Color and opacity of the background behind the name. Alpha 0 fully hides the background."

M["Цвет класса"] = "Class color"

M["Цвет класса на неймплейтах"] = "Class color on nameplates"

M["Цвет неисследованных областей после раскрытия тумана войны."] = "Color of unexplored areas after revealing fog of war."

M["Цвет сложности заданий"] = "Quest difficulty color"

M["Цвет текста по умолчанию"] = "Default text color"

M["Цель цели"] = "Target of target"

M["Цель: %s @ %s Hz (или макс. монитора)."] = "Target: %s @ %s Hz (or monitor max)."

M["ui.frequency_913df43b"] = "Frequency"

M["Частота обновления"] = "Refresh rate"

M["Чувствительность мыши"] = "Mouse sensitivity"

M["Чувствительность перемещения"] = "Pan sensitivity"

M["Шаги для боя, простоя и загрузки выбираются профилем автоматически. Аварийный порог сам повышается, если полная очистка заняла слишком много времени."] = "Combat, idle, and loading steps are selected by the profile automatically. The emergency threshold raises itself if a full collection takes too long."

M["ui.dragonflight_style_header_40e94434"] = "Dragonflight-style header"

M["ui.aura_row_width_ab46558c"] = "Aura row width"

M["ui.section_header_font_443e3a67"] = "Section header font"

M["ui.font_for_section_titles_quests_equipment_etc_in__79295d69"] = "Font for section titles (Quests, Equipment, etc.) in AdiBags mode."

M["Шрифт текста дистанции на неймплейте."] = "Font for distance text on nameplates."

M["ui.emoji_in_speech_bubbles_above_characters_4b10fbd9"] = "Emoji in speech bubbles above characters"

M["Эмоции"] = "Emotes"

M["Сохранено"] = "Saved"

M["Эффект свечения"] = "Glow effect"

M["Эффект смерти"] = "Death effect"

M["активен, пропущено %d повторов"] = "active, skipped %d redundant updates"

M["обрабатывается DLL"] = "handled by DLL"

M["ожидает активации"] = "waiting to activate"

M["отключён"] = "disabled"

M["Фраза %d - текст"] = "Phrase %d - text"

M["Фраза %d - эмоция"] = "Phrase %d - emote"

M["ui.slash_command_after_the_text_for_example_dance_o_c8e8b347"] = "Slash command after the text, for example /dance or /танец"

M["Хил"] = "Heal"

M["Огонь"] = "Fire"

M["Рывок"] = "Charge"

M["Звёзды"] = "Stars"

M["Кулдаун"] = "Cooldown"

M["Ресурс"] = "Resource"

M["Радиус"] = "Range"

M["Недоступно"] = "Unusable"

M["Все элементы скрыты."] = "All elements are hidden."

M["Кнопка"] = "Button"

M["Опыт"] = "XP"

M["Репутация"] = "Reputation"

M["Комбо"] = "Combo"

M["Воин"] = "Warrior"

M["Жрец"] = "Priest"

M["Маг"] = "Mage"

M["ui.pet_31cd9c45"] = "Pet"

M["Способность пока недоступна."] = "Ability is not ready yet."

M["Вы должны подождать."] = "You must wait."

M["Нет места."] = "Inventory is full."

M["Задание выполнено: Убить 10 волков"] = "Quest complete: Kill 10 wolves"

M["Убить волков: 1/10"] = "Kill wolves: 1/10"

M["Ануб'арак кричит: Ваша смерть неизбежна!"] = "Anub'arak yells: Your death is inevitable!"

M["Вспышка света"] = "Flash of Light"

M["Огненный шар"] = "Fireball"

M["Случайное подземелье"] = "Random Dungeon"

M["Войти в подземелье"] = "Enter Dungeon"

M["Покинуть очередь"] = "Leave Queue"

M["Уровень предмета 284"] = "Item Level 284"

M["Уникальный экипируемый"] = "Unique-Equipped"

M["Достижение"] = "Achievement"

M["Уровень 80"] = "Level 80"

M["Защитник Ледяных Пустошей"] = "Champion of the Frozen Wastes"

M["Падение Короля-лича"] = "Fall of the Lich King"

M["Слава рейдеру Ледяной Короны"] = "Glory of the Icecrown Raider"

M["Уровень 10"] = "Level 10"

M["Тёмная Скорбь"] = "Shadowmourne"

M["Вал'анир"] = "Val'anyr"

M["Громовая ярость"] = "Thunderfury"

M["Сульфурас"] = "Sulfuras"

M["Атиеш"] = "Atiesh"

M["Таласский клинок"] = "Thori'dal"

M["Неизвестен"] = "Unknown"

M["Неизвестна"] = "Unknown"

M["Включить/выключить "] = "Enable/disable "

M["Открыть настройки "] = "Open settings: "

M["Открыть окно настроек "] = "Open settings window: "

M["При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Включение - сразу; выключение из списка Модификаций - после /reload."] = "Enable applies immediately; remove it from AddOns after /reload."

M["Включение - сразу; выключение - после /reload."] = "Enable applies immediately; disable after /reload."

M["обнаружена standalone-версия"] = "a standalone version was found"

M["обнаружена standalone-версия "] = "a standalone version was found: "

M["Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "Disable it in the addon list to use the embedded SarychUI version."

M["будет убран из Интерфейс -> Модификации после перезагрузки (/reload)."] = "will be removed from Interface -> AddOns after /reload."

M["настройки недоступны. Проверьте Lua errors."] = "settings are unavailable. Check Lua errors."

M[" очков достижений"] = " achievement points"

M["Отключить"] = "Disable"

M["Опции"] = "Options"

M["Сбросить"] = "Reset"

M["По умолчанию"] = "Default"

M["Вернуть стандартную позицию"] = "Reset to the default position"

M["Отладочный лог совместимости"] = "Compatibility debug log"

M["Включить управление сборкой мусора"] = "Enable garbage collection manager"

M["Пользовательский"] = "Custom"

M["GC step (обычный), KB"] = "GC step (normal), KB"

M["GC step (бой), KB"] = "GC step (combat), KB"

M["GC step (простой), KB"] = "GC step (idle), KB"

M["GC step (загрузка), KB"] = "GC step (loading), KB"

M["Порог аварийной полной очистки, MB"] = "Emergency full GC threshold, MB"

M["Время до idle-режима, сек"] = "Idle timeout, sec"

M["Диагностический вывод"] = "Diagnostic output"

M["Полная очистка сейчас (вне боя)"] = "Full collect now (out of combat)"

M["Запускает полную сборку мусора вне боя. В бою недоступно."] = "Runs a full garbage collect outside combat. Unavailable in combat."

M["Модуль Runtime не загружен"] = "Runtime module is not loaded"

M["Готовый баланс плавности кадров и скорости очистки памяти."] = "A ready-made balance between frame smoothness and memory cleanup speed."

M["Авто подтверждение"] = "Auto Confirm"

M["Контроль"] = "Crowd Control"

M["Путь к шрифту"] = "Font Path"

M["Полный путь к .ttf (пример: Fonts\\FRIZQT__.TTF)"] = "Full path to .ttf (e.g. Fonts\\FRIZQT__.TTF)"

M["Условия отображения"] = "Display Conditions"

M["Поведение"] = "Behavior"

M["ui.action_bar_0b0a9a7e"] = "Action Bar"

M["Включить или отключить модуль панели действий полностью."] = "Enable or disable the Action Bar module completely."

M["Цветовая индикация"] = "Color Indication"

M["Включить цветовую индикацию"] = "Enable Color Indication"

M["Включить или отключить цветовую индикацию кнопок панели действий"] = "Enable or disable color indication for action bar buttons"

M["Обесцвеченный при кулдауне"] = "Grayed Out on Cooldown"

M["Делать кнопки серыми при кулдауне больше 1.5 секунд"] = "Make buttons gray when on cooldown for more than 1.5 seconds"

M["Прозрачность при кулдауне"] = "Cooldown Alpha"

M["Прозрачность кнопок при кулдауне (0 - невидимый, 1 - дефолт)"] = "Alpha value for buttons on cooldown (0 - invisible, 1 - default)"

M["Синий цвет при недостатке ресурса"] = "Blue Color for Insufficient Resources"

M["Делать кнопки синими при недостатке маны, энергии или ярости"] = "Make buttons blue when lacking mana, energy, or rage"

M["Красный цвет вне радиуса"] = "Red Color Out of Range"

M["Делать кнопки красными когда цель вне радиуса действия"] = "Make buttons red when target is out of range"

M["Темно-серый цвет при недоступности"] = "Dark Gray Color When Unusable"

M["Делать кнопки темно-серыми когда способность недоступна"] = "Make buttons dark gray when ability is unusable"

M["Скрыть горячие клавиши на кнопках панели действий"] = "Hide hotkey text on action bar buttons"

M["Показывать горячие клавиши во время боя, даже если они скрыты"] = "Show hotkeys during combat, even if they are hidden"

M["Показывать при нажатии {SUI_MODIFIER}"] = "Show on {SUI_MODIFIER}"

M["Показывать горячие клавиши при зажатой клавише {SUI_MODIFIER}"] = "Show hotkeys when {SUI_MODIFIER} key is held down"

M["Показывать при выбранной цели"] = "Show when target is selected"

M["Показывать горячие клавиши (при скрытии по настройке), пока выбрана цель; при снятии цели снова скрываются. Работает вместе с показом в бою и при {SUI_MODIFIER}. На названия макросов не влияет."] = "While you have a target, show hotkeys (when hotkeys are set to hidden); they hide again when you clear target. Works with combat and {SUI_MODIFIER} visibility. Does not affect macro names."

M["Плавное появление горячих клавиш при входе в бой и плавное скрытие при выходе"] = "Smooth fade in/out of hotkeys after combat"

M["Время появления"] = "Fade Time"

M["Время плавного появления/исчезновения горячих клавиш (в секундах)"] = "Time for smooth hotkey fade in/out (in seconds)"

M["Макросы"] = "Macros"

M["Скрыть название макросов"] = "Hide Macro Names"

M["Скрыть названия макросов на кнопках панели действий"] = "Hide macro names on action bar buttons"

M["Скрыть грифонов"] = "Hide Gryphons"

M["Скрыть грифонов по бокам панели действий"] = "Hide the gryphons on the sides of the action bar"

M["Скрыть фоновые текстуры панелей действий"] = "Hide Action Bar Backgrounds"

M["Скрыть фоновые текстуры основных панелей действий"] = "Hide background textures of the main action bars"

M["Скрыть фоновые текстуры панелей: форм, питомца, обладания"] = "Hide shapeshift, pet, and possess bar backgrounds"

M["Скрыть фоновые текстуры панелей смены форм, питомца и обладания"] = "Hide background textures of shapeshift, pet, and possess bars"

M["Скрыть полосу максимального уровня"] = "Hide max-level bar"

M["Скрыть кнопку связки ключей"] = "Hide keyring button"

M["Скрыть кнопки переключения страниц"] = "Hide page buttons"

M["Скрыть кнопки переключения страниц (стрелки вверх/вниз)"] = "Hide action bar page buttons (up/down arrows)"

M["Скрыть номера страниц по умолчанию"] = "Hide page numbers by default"

M["Показывать номера страниц во время боя"] = "Show page numbers during combat"

M["Показывать номера страниц при зажатой клавише {SUI_MODIFIER}"] = "Show page numbers while {SUI_MODIFIER} is held"

M["Плавное появление номеров страниц при входе в бой и плавное скрытие при выходе"] = "Fade page numbers in when entering combat and out when leaving"

M["Время плавного появления/исчезновения номеров страниц (в секундах)"] = "Page number fade in/out duration (seconds)"

M["Прозрачность обводки кнопок"] = "Button outline transparency"

M["Прозрачность обводки кнопок панели действий"] = "Transparency of action button outlines"

M["Прозрачность кнопок микроменю"] = "Micro menu button transparency"

M["Прозрачность кнопок микроменю (кнопки персонажа, талантов и т.д.)"] = "Transparency of micro menu buttons (character, talents, etc.)"

M["ui.bag_button_transparency_e844ea66"] = "Bag button transparency"

M["Прозрачность кнопок сумок на панели действий"] = "Transparency of the bag buttons on the action bar"

M["Скрыть полосу репутации"] = "Hide reputation bar"

M["Скрыть полосу репутации по умолчанию"] = "Hide the reputation bar by default"

M["Показывать полосу репутации при зажатой клавише {SUI_MODIFIER} (если отслеживается)"] = "Show the reputation bar while {SUI_MODIFIER} is held (if a faction is watched)"

M["Показывать при изменении репутации"] = "Show on reputation change"

M["Временно показывает полосу репутации при получении или потере репутации."] = "Temporarily shows the reputation bar when reputation is gained or lost."

M["Плавность появления/исчезновения полосы репутации"] = "Reputation bar fade duration"

M["Длительность анимации появления и исчезновения полосы репутации."] = "Duration of the reputation bar fade in/out animation."

M["Время отображения полосы репутации"] = "Reputation bar display time"

M["Сколько секунд полоса репутации остается видимой после изменения репутации."] = "How long the reputation bar stays visible after a reputation change."

M["Скрыть полосу опыта"] = "Hide experience bar"

M["Скрыть полосу опыта по умолчанию"] = "Hide the experience bar by default"

M["Показывать полосу опыта при зажатой клавише {SUI_MODIFIER}"] = "Show the experience bar while {SUI_MODIFIER} is held"

M["Показывать при получении опыта"] = "Show when gaining XP"

M["Показывать полосу опыта при получении опыта"] = "Show the experience bar when you gain experience"

M["Время плавного появления/исчезновения полосы опыта (в секундах)"] = "Experience bar fade in/out duration (seconds)"

M["Время отображения"] = "Display time"

M["Время отображения полосы опыта после получения опыта (в секундах)"] = "How long the experience bar stays visible after gaining XP (seconds)"

M["Скрывать боковые панели"] = "Hide side panels"

M["Скрывать боковые панели и отображать при наведении курсора"] = "Hide side panels and show them on mouseover"

M["Показывать боковые панели при зажатой клавише {SUI_MODIFIER}"] = "Show side panels while {SUI_MODIFIER} is held"

M["Показывать в бою"] = "Show in Combat"

M["Показывать при {SUI_MODIFIER}"] = "Show on {SUI_MODIFIER}"

M["Исчезать после боя"] = "Fade After Combat"

M["Время исчезновения"] = "Fade Time"

M["Скрыть названия макросов"] = "Hide Macro Names"

M["Цвет кулдауна"] = "Cooldown Color"

M["Прозрачность кулдауна"] = "Cooldown Alpha"

M["Цвет маны"] = "Mana Color"

M["Цвет дистанции"] = "Range Color"

M["Цвет недоступности"] = "Unusable Color"

M["Показывать панели при {SUI_MODIFIER}"] = "Show Panels on {SUI_MODIFIER}"

M["Скрыть декоративные элементы"] = "Hide Decorative Elements"

M["Скрыть фоновые текстуры панели форм"] = "Hide Shapeshift Backgrounds"

M["Скрыть фоновые текстуры панели питомца"] = "Hide Pet Bar Backgrounds"

M["Скрыть фоновые текстуры панели обладания"] = "Hide Possess Bar Backgrounds"

M["Скрыть текстуры бонусной панели действий"] = "Hide Bonus Bar Textures"

M["Скрыть номера страниц"] = "Hide Page Numbers"

M["Показывать номера страниц в бою"] = "Show Page Numbers in Combat"

M["Показывать номера страниц при {SUI_MODIFIER}"] = "Show Page Numbers on {SUI_MODIFIER}"

M["Плавное исчезновение номеров страниц после боя"] = "Page Numbers Fade After Combat"

M["Время исчезновения номеров страниц"] = "Page Numbers Fade Time"

M["Показывать полосу опыта при {SUI_MODIFIER}"] = "Show Exp Bar on {SUI_MODIFIER}"

M["Показывать полосу опыта при получении"] = "Show Exp Bar on Gain"

M["Время исчезновения полосы опыта"] = "Exp Bar Fade Time"

M["Время отображения полосы опыта"] = "Exp Bar Show Time"

M["Показывать полосу репутации при {SUI_MODIFIER}"] = "Show Rep Bar on {SUI_MODIFIER}"

M["Включить прозрачность обводки кнопок"] = "Enable Button Border Alpha"

M["Включить прозрачность кнопок микроменю"] = "Enable Micro Menu Alpha"

M["Неймплейты"] = "Nameplates"

M["Сейчас редактируются параметры для режима: %s"] = "Editing display settings for: %s"

M["Эти настройки доступны только для режима Классические WoW."] = "These settings are only available in Classic WoW mode."

M["Выбор типа карты."] = "Choose which world map to use."

M["Показать:"] = "Show:"

M["Входы в подземелья"] = "Dungeon Entrances"

M["Полеты Альянса"] = "Alliance Flight Points"

M["Полеты Орды"] = "Horde Flight Points"

M["Корабли Альянса"] = "Alliance Ships"

M["Дирижабли Орды"] = "Horde Zeppelins"

M["Уровни локаций"] = "Zone Levels"

M["Координаты"] = "Coordinates"

M["Целители душ"] = "Spirit healers"

M["Переходы зон"] = "Zone crossings"

M["Курсор"] = "Cursor"

M["Подземелья"] = "Instances"

M["%d-чел."] = "%d-man"

M["Цели задания"] = "Quest objectives"

M["Скрыть полностью"] = "Hide completely"

M["Только области на карте"] = "Map areas only"

M["Карта SarychUI отключена: включён отдельный аддон %s. Отключите его в списке аддонов."] = "SarychUI Map is disabled: standalone addon %s is enabled. Disable it in the addon list."

M["Открыть настройки Carbonite"] = "Open Carbonite Settings"

M["Стиль контура текста дистанции (как в ElvUI NamePlates)."] = "Text outline style for the distance label (same options as ElvUI NamePlates)."

M["Перезагрузить интерфейс"] = "Reload UI"

M["Выполнить /reload для применения изменений."] = "Run /reload to apply changes."

M["Модуль автоматически подтверждает различные диалоги."] = "Auto Confirm module automatically confirms various dialogs."

M["Модуль отображает эффекты контроля на экране."] = "Crowd Control module displays CC effects on your screen."

M["Модуль улучшает интерфейс чата дополнительными функциями."] = "Chat module enhances the chat interface with additional features."

M["Модуль фильтрует надоедливые сообщения об ошибках."] = "Error Filter module filters out annoying error messages."

M["Модуль позволяет перемещать и настраивать фреймы юнитов."] = "Frame module allows you to move and customize unit frames."

M["Модуль настраивает главную панель действий."] = "Main Menu Bar module customizes the main action bar."

M["Модуль улучшает и настраивает миникарту."] = "Minimap module enhances and customizes the minimap."

M["Модуль предоставляет различные полезные функции."] = "Tools module provides various utility functions."

M["Подтверждать лут"] = "Confirm Loot"

M["Автоматически подтверждать броски на предметы."] = "Automatically confirm loot rolls."

M["Подтверждать привязку"] = "Confirm Bind"

M["Автоматически подтверждать привязку предметов."] = "Automatically confirm binding items."

M["Подтверждать удаление"] = "Confirm Delete"

M["Автоматически подтверждать удаление предметов."] = "Automatically confirm item deletion."

M["Подтверждать квесты"] = "Confirm Quest"

M["Автоматически подтверждать диалоги квестов."] = "Automatically confirm quest dialogs."

M["Показывать иконку"] = "Show Icon"

M["Показывать иконку при воздействии эффектов контроля."] = "Show CC icon when you are affected by crowd control."

M["Размер иконки"] = "Icon Size"

M["Размер иконки контроля."] = "Size of the CC icon."

M["Позиция иконки"] = "Icon Position"

M["Позиция иконки контроля на экране."] = "Position of the CC icon on screen."

M["Показывать таймер"] = "Show Timer"

M["Показывать оставшееся время эффектов контроля."] = "Show remaining time on CC effects."

M["Включить панель чата с быстрыми кнопками каналов."] = "Enable chat bar with quick channel buttons."

M["Позиция панели чата."] = "Chat bar position."

M["Временные метки"] = "Timestamps"

M["Показывать временные метки в чате."] = "Show timestamps in chat."

M["Цвета классов"] = "Class Colors"

M["Окрашивать имена игроков по классу."] = "Color player names by class."

M["Короткие названия каналов"] = "Short Channel Names"

M["Использовать сокращённые названия каналов."] = "Use abbreviated channel names."

M["Фильтры"] = "Filters"

M["Настроить какие ошибки фильтровать."] = "Configure which errors to filter."

M["Перемещать фреймы"] = "Move Frames"

M["Разрешить перемещение фреймов юнитов."] = "Allow moving unit frames."

M["Показывать индикатор боя на фреймах."] = "Show combat indicator on frames."

M["Текст фрейма"] = "Frame Text"

M["Показывать имя"] = "Show Name"

M["Показывать уровень"] = "Show Level"

M["Показывать класс"] = "Show Class"

M["Скрыть оформление"] = "Hide Art"

M["Скрыть фоновое оформление главного меню."] = "Hide background art from the main menu bar."

M["Скрыть украшения с грифонами."] = "Hide the gryphon decorations."

M["Показывать кнопки"] = "Show Buttons"

M["Настроить какие кнопки показывать."] = "Configure which buttons to show."

M["Форма"] = "Shape"

M["Форма миникарты (квадрат или круг)."] = "Minimap shape (square or round)."

M["Квадрат"] = "Square"

M["Круг"] = "Round"

M["Зум"] = "Zoom"

M["Включить кнопки зума."] = "Enable zoom buttons."

M["Показывать баффы"] = "Show Buffs"

M["Отображать баффы на неймплейтах."] = "Display buffs on nameplates."

M["Показывать дебаффы"] = "Show Debuffs"

M["Отображать дебаффы на неймплейтах."] = "Display debuffs on nameplates."

M["Макс. иконок"] = "Max Icons"

M["Максимальное количество иконок для отображения."] = "Maximum number of icons to display."

M["Только мои"] = "Only Mine"

M["Показывать только ауры наложенные вами."] = "Only show auras cast by you."

M["Показывать длительность"] = "Show Duration"

M["Отображать оставшуюся длительность аур."] = "Display remaining duration on auras."

M["Видимость"] = "Visibility"

M["ESC как OK"] = "ESC to OK"

M["Разрешить клавише ESC подтверждать диалоги."] = "Allow ESC key to confirm dialogs."

M["Без ошибок в бою"] = "No Combat Errors"

M["Скрывать ошибки во время боя."] = "Hide errors during combat."

M["Верх"] = "Top"

M["Низ"] = "Bottom"

M["Лево"] = "Left"

M["Право"] = "Right"

M["Центр"] = "Center"

M["Верх слева"] = "Top Left"

M["Верх справа"] = "Top Right"

M["Низ слева"] = "Bottom Left"

M["Низ справа"] = "Bottom Right"

M["Ctrl+ЛКМ по вкладке - |cFFFFD700окно копирования|r"] = "Ctrl+Click tab - |cFFFFD700copy window|r"

M["Включить копирование чата по Ctrl+ЛКМ по вкладке чата"] = "Enable chat copying on Ctrl+Click on chat tab"

M["Сообщения: %d"] = "Messages: %d"

M["Перетащите для изменения размера | ПКМ для закрытия"] = "Drag to size | Right-click to close"

M["Настройки окна"] = "Window Settings"

M["Базовое смещение"] = "Base offset"

M["Базовое смещение окна подсказок"] = "Base offset for tooltip window"

M["Смещение для питомца"] = "Pet offset"

M["Дополнительное смещение окна подсказок для питомца"] = "Additional offset for tooltip window when pet is active"

M["Показывать иконки в окне подсказок"] = "Show icons in tooltip window"

M["Показывать иконки предметов, заклинаний и достижений в сообщениях чата"] = "Show icons for items, spells and achievements in chat messages"

M["Профиль сброшен на настройки по умолчанию."] = "Profile reset to defaults."

M["Модуль включён."] = "Module enabled."

M["Модуль отключён."] = "Module disabled."

M["|cFFFFD700Ctrl+Shift+Enter|r: Крик"] = "|cFFFFD700Ctrl+Shift+Enter|r: Yell"

M["|cFFFFD700Shift+Enter|r: Сказать"] = "|cFFFFD700Shift+Enter|r: Say"

M["|cFFFFD700Ctrl+Enter|r: Авто"] = "|cFFFFD700Ctrl+Enter|r: Auto"

M["Включить/выключить !!!ClassicAPI"] = "Enable/disable !!!ClassicAPI"

M["Библиотека для эмуляции аспектов Classic API. Переключатель runtime-флага; файлы библиотеки остаются загруженными (Library to emulate aspects of the Classic API).\n\nАвтор: "] = "Library that emulates parts of the Classic API. Runtime flag only; library files stay loaded.\n\nAuthor: "

M["\nВерсия: "] = "\nVersion: "

M["|cffff0000Обнаружена standalone-версия Auctionator.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: Auctionator.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900Auctionator:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900Auctionator:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия Auctionator.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: Auctionator.|r Disable it in the addon list."

M["|cffff8080Auctionator:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080Auctionator:|r settings are unavailable. Check Lua errors."

M["Включить/выключить Auctionator. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable Auctionator. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Открыть настройки Auctionator"] = "Open settings: Auctionator"

M["Открыть окно настроек Auctionator (Interface -> AddOns -> Auctionator)"] = "Open settings window: Auctionator (Interface -> AddOns -> Auctionator)"

M["Легковесный аддон, который делает покупку, продажу и управление аукционами легким и быстрым.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Lightweight addon that makes buying, selling, and managing auctions faster.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["Показывать дистанцию на неймплейтах. Нужен nameplate_range.dll (статус: Система). Настройки шрифта и позиции - в Модули -> Индикаторы здоровья."] = "Show distance on nameplates. Requires nameplate_range.dll (status: System). Font and position settings are in Modules -> Health indicators."

M["Показывает FPS, задержку (мс) и память аддонов (МБ) под окном чата. Видимость следует за чатом; при открытии строки ввода индикатор смещается ниже."] = "Shows FPS, latency (ms), and addon memory (MB) under the chat window. Visibility follows the chat; the indicator shifts down when the input line opens."

M["Показывает FPS и задержку (мс) под окном чата. Видимость следует за чатом; при открытии строки ввода индикатор смещается ниже."] = "Shows FPS and latency (ms) under the chat window. Visibility follows the chat; the indicator shifts down when the input line opens."

M["Показывает дистанцию до юнита на неймплейте (классические и ElvUI).\n\nТребуется nameplate_range.dll - без неё текст не появится. Статус DLL: Система.\n\nШрифт, размер, контур, тень и смещение настраиваются в Модули -> Индикаторы здоровья -> Дистанция до неймплейта.\n\nАвтор: "] = "Shows unit distance on nameplates (classic and ElvUI).\n\nRequires nameplate_range.dll — without it the text will not appear. DLL status: System.\n\nFont, size, outline, shadow, and offset are in Modules -> Health indicators -> Nameplate distance.\n\nAuthor: "

M["Показывать при зажатом {SUI_MODIFIER}"] = "Show while {SUI_MODIFIER} is held"

M["Показывать информацию о владельцах предметов только при зажатой клавише {SUI_MODIFIER}"] = "Show item owner information only while {SUI_MODIFIER} is held"

M["|cff808080Совместим с SarychUI Bags, классическими сумками и Bagnon - дополняет UI тултипами «у кого какой предмет».|r"] = "|cff808080Compatible with SarychUI Bags, classic bags, and Bagnon — adds tooltips for who has which item.|r"

M["Хранит информацию об инвентаре ваших персонажей и показывает тултипы с информацией о том, у кого какие предметы (Stores inventory information about your characters and shows tooltips for telling who has what).\n\nАвтор: "] = "Stores your characters' inventory and shows tooltips for who has which items.\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия BASpammer.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: BASpammer.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cff1784d1BASpammer|r будет загружен после перезагрузки интерфейса (/reload)."] = "|cff1784d1BASpammer|r will load after a UI reload (/reload)."

M["Включить или выключить BASpammer."] = "Enable or disable BASpammer."

M["|cff1784d1Baud Bag|r отключён. Для корректного возврата стандартных сумок нужен /reload."] = "|cff1784d1Baud Bag|r is disabled. /reload is required to restore standard bags correctly."

M["Открыть окно настроек Baud Bag"] = "Open settings window: Baud Bag"

M["Baud Bag - контейнеры сумок и банка.\nВключение - сразу; выключение режима сумок - после /reload.\n\nАвтор: "] = "Baud Bag — bag and bank containers.\nEnable applies immediately; bag mode disable after /reload.\n\nAuthor: "

M["Включить/выключить BigDebuffs"] = "Enable/disable BigDebuffs"

M["Отображает информацию о контролях на фреймах в виде иконок (Increases the debuff size of crowd control effects on the Blizzard raid frames).\n\nАвтор: "] = "Shows crowd-control info as icons on frames.\n\nAuthor: "

M["Включить/выключить BNetToast"] = "Enable/disable BNetToast"

M["Уведомления о входе/выходе друзей из Battle.net (BNet Toast).\n\nАвтор: "] = "Battle.net friend login/logout toasts.\n\nAuthor: "

M["Включить/выключить Cheese"] = "Enable/disable Cheese"

M["Покупка стака у торговца"] = "Buy a full stack from a merchant"

M["Покупать стак при клике с модификатором"] = "Buy a full stack with a modifier click"

M["При клике по товару у торговца с зажатой выбранной клавишей покупать один полный стак предмета"] = "Click a merchant item while holding the selected key to buy one full stack."

M["Визуальные алерты активации заклинаний (Cataclysm Visual Alerts).\n\nАвтор: "] = "Visual alerts when spells activate.\n\nAuthor: "

M["Включить/выключить CL_Fix"] = "Enable/disable CL_Fix"

M["Обходной путь для бага Combat Log, введенного в патче 2.4.X, счетчики урона должны работать правильно (Workaround for the Combat Log bug introduced in patch 2.4.X, damage meters should work properly now).\n\nАвтор: "] = "Workaround for the Combat Log bug introduced in patch 2.4.X; damage meters should work correctly.\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия CompactRaidFrame.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: CompactRaidFrame.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900CompactRaidFrame:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900CompactRaidFrame:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия CompactRaidFrame.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: CompactRaidFrame.|r Disable it in the addon list."

M["|cffff8080CompactRaidFrame:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080CompactRaidFrame:|r settings are unavailable. Check Lua errors."

M["Включить/выключить CompactRaidFrame. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable CompactRaidFrame. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Настройка"] = "Configure"

M["Открыть панель профилей рейдовых фреймов"] = "Open raid frame profile panel"

M["Компактные рейдовые фреймы (Classic Raid Frames).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Compact raid frames (Classic Raid Frames).\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["|cff1784d1CompactRaidFrame_HealEx|r будет полностью выключен после перезагрузки (/reload)."] = "|cff1784d1CompactRaidFrame_HealEx|r will be fully disabled after /reload."

M["|cffff0000Обнаружена standalone-версия CompactRaidFrame_HealEx.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: CompactRaidFrame_HealEx.|r Disable it in the addon list to use the embedded SarychUI version."

M["Включить/выключить CompactRaidFrame_HealEx. При выключении нужен /reload."] = "Enable/disable CompactRaidFrame_HealEx. Turning it off requires /reload."

M["Входящее лечение, HoT и поглощения на компактных рейдовых фреймах.\nВключение - сразу; полное выключение - после /reload.\n\nАвтор: "] = "Incoming heals, HoTs, and absorbs on compact raid frames.\nEnable applies immediately; full disable after /reload.\n\nAuthor: "

M["Включить/выключить ElvUI NamePlates. Включение и выключение работают сразу."] = "Enable/disable ElvUI NamePlates. Enable and disable apply immediately."

M["Открыть настройки NamePlates"] = "Open NamePlates settings"

M["Открыть окно настроек ElvUI NamePlates (/enp)"] = "Open settings window: ElvUI NamePlates (/enp)"

M["ElvUI NamePlates - стилизация и настройка nameplates в стиле ElvUI.\nВключение и выключение работают сразу.\n\nКоманды: |cff1784d1/enp|r, |cff1784d1/elvnp|r, |cff1784d1/elvnameplates|r\n\nАвтор: "] = "ElvUI NamePlates — ElvUI-style nameplate look and options.\nEnable and disable apply immediately.\n\nCommands: |cff1784d1/enp|r, |cff1784d1/elvnp|r, |cff1784d1/elvnameplates|r\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия EnhancedRaidFrames.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: EnhancedRaidFrames.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900EnhancedRaidFrames:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900EnhancedRaidFrames:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия EnhancedRaidFrames.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: EnhancedRaidFrames.|r Disable it in the addon list."

M["|cffff8080EnhancedRaidFrames:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080EnhancedRaidFrames:|r settings are unavailable. Check Lua errors."

M["Включить/выключить EnhancedRaidFrames. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable EnhancedRaidFrames. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Открыть настройки Enhanced Raid Frames"] = "Open settings: Enhanced Raid Frames"

M["Индикаторы баффов и дебаффов на компактных рейдовых фреймах.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Buff and debuff indicators on compact raid frames.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["Включить/выключить FlashWindow"] = "Enable/disable FlashWindow"

M["Мигание окна игры при важных событиях (требует патч Wow.exe или FlashWindow() API).\n\nАвтор: "] = "Flashes the game window on important events (needs a Wow.exe patch or the FlashWindow() API).\n\nAuthor: "

M["Включить/выключить GearScoreLite"] = "Enable/disable GearScoreLite"

M["Помогает быстро и легко оценить уровень экипировки игрока (GearScore).\n\nАвтор: "] = "Quickly estimates a player's gear level (GearScore).\n\nAuthor: "

M["|cFFFFD700Команды:|r\n/gs player - Переключить отображение очков на игроках\n/gs item - Переключить отображение очков для предметов\n/gs level - Переключить информацию об уровне предметов\n/gs reset - Сбросить настройки GearScore по умолчанию\n/gs compare - Переключить отображение сравнительной информации между вами и целью"] = "|cFFFFD700Commands:|r\n/gs player - Toggle score on players\n/gs item - Toggle score on items\n/gs level - Toggle item level info\n/gs reset - Reset GearScore to defaults\n/gs compare - Toggle comparison between you and your target"

M["Включить/выключить IdTip"] = "Enable/disable IdTip"

M["Показывать при зажатии {SUI_MODIFIER}"] = "Show while {SUI_MODIFIER} is held"

M["Показывать ID только при зажатой клавише {SUI_MODIFIER}"] = "Show IDs only while {SUI_MODIFIER} is held"

M["|cffff0000Обнаружена standalone-версия InspectEquip.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: InspectEquip.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900InspectEquip:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900InspectEquip:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия InspectEquip.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: InspectEquip.|r Disable it in the addon list."

M["|cffff8080InspectEquip:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080InspectEquip:|r settings are unavailable. Check Lua errors."

M["Включить/выключить InspectEquip. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable InspectEquip. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Открыть настройки InspectEquip"] = "Open settings: InspectEquip"

M["Открыть окно настроек InspectEquip (Interface -> AddOns -> InspectEquip)"] = "Open settings window: InspectEquip (Interface -> AddOns -> InspectEquip)"

M["Показывает, откуда взята экипировка осматриваемых персонажей (или вашей).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Shows where inspected (or your own) gear comes from.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["Сарыч (original - DarhangeR,Ardentvark)"] = "Sarych (original - DarhangeR, Ardentvark)"

M["Включить/выключить InternalCooldowns (таймеры перезарядки для аксессуаров/чар/особых камней)"] = "Enable/disable InternalCooldowns (cooldown timers for trinkets/enchants/special gems)"

M["Включить/выключить LevelUpDisplay"] = "Enable/disable LevelUpDisplay"

M["Отображение уведомлений о повышении уровня персонажа и питомца.\n\nАвтор: "] = "Level-up notifications for the character and pet.\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия LootClicker.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: LootClicker.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900LootClicker:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900LootClicker:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия LootClicker.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: LootClicker.|r Disable it in the addon list."

M["|cffff8080LootClicker:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080LootClicker:|r settings are unavailable. Check Lua errors."

M["Включить/выключить LootClicker. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable LootClicker. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Открыть настройки LootClicker"] = "Open settings: LootClicker"

M["Открыть окно настроек LootClicker"] = "Open settings window: LootClicker"

M["Автоматически нажимает кнопки при розыгрыше добычи.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Automatically clicks loot-roll buttons.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["\n\n|cFFFFD700Команды:|r /lootclicker или /lc"] = "\n\n|cFFFFD700Commands:|r /lootclicker or /lc"

M["Включить/выключить LootHistory"] = "Enable/disable LootHistory"

M["Включить кнопку на вкладке loot"] = "Enable the button on the loot tab"

M["Отслеживает кулдауны врагов (Tracks enemy cooldowns).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Tracks enemy cooldowns.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия Postal.|r Отключите её, чтобы использовать встроенную версию."] = "|cffff0000A standalone version was found: Postal.|r Disable it to use the embedded version."

M["|cff1784d1Postal|r будет загружен после перезагрузки интерфейса (/reload)."] = "|cff1784d1Postal|r will load after a UI reload (/reload)."

M["|cff1784d1Postal|r будет выгружен после перезагрузки интерфейса (/reload)."] = "|cff1784d1Postal|r will unload after a UI reload (/reload)."

M["|cffff9900Postal:|r аддон был выключен при загрузке интерфейса и будет включён после |cff1784d1/reload|r."] = "|cffff9900Postal:|r the addon was disabled at UI load and will enable after |cff1784d1/reload|r."

M["|cffff9900Postal:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900Postal:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия Postal.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: Postal.|r Disable it in the addon list."

M["|cffff9900Postal:|r аддон был выключен при загрузке и станет доступен после |cff1784d1/reload|r."] = "|cffff9900Postal:|r the addon was disabled at load and will become available after |cff1784d1/reload|r."

M["|cffff8080Postal:|r embedded core не инициализирован. Проверьте Lua errors и выполните |cff1784d1/reload|r."] = "|cffff8080Postal:|r embedded core is not initialized. Check Lua errors and run |cff1784d1/reload|r."

M["Postal: настройки модулей - в выпадающем меню почтового ящика (кнопка со стрелкой справа вверху)."] = "Postal: module settings are in the mailbox dropdown (arrow button at the top right)."

M["Включить/выключить Postal. Включение - сразу, если уже загружен; иначе /reload. Выключение - после /reload."] = "Enable/disable Postal. Enable applies immediately if already loaded; otherwise /reload. Disable after /reload."

M["Открыть настройки Postal"] = "Open settings: Postal"

M["Открыть почтовый ящик - настройки Postal в меню справа вверху"] = "Open the mailbox — Postal settings are in the top-right menu"

M["Расширенная поддержка почтового ящика (Open All, Express, BlackBook и др.).\nВключение - сразу (если уже загружен); выключение - после /reload.\n\nНастройки модулей - в интерфейсе почтового ящика.\nБаза настроек: |cff1784d1Postal3DB|r.\nРежим загрузки: |cff1784d1"] = "Enhanced mailbox support (Open All, Express, BlackBook, and more).\nEnable applies immediately (if already loaded); disable after /reload.\n\nModule settings are in the mailbox UI.\nSaved variables: |cff1784d1Postal3DB|r.\nLoad mode: |cff1784d1"

M["|r (strict embedded).\n\nАвтор: "] = "|r (strict embedded).\n\nAuthor: "

M["Включить/выключить pretty_lootalert"] = "Enable/disable pretty_lootalert"

M["Смещать по Y при касте"] = "Shift on Y while casting"

M["Когда отображается полоса заклинания игрока, сдвигать всплывающие уведомления о луте по вертикали, чтобы не перекрывали кастбар"] = "While the player cast bar is shown, shift loot toasts vertically so they do not cover the cast bar"

M["Смещение Y при касте"] = "Y offset while casting"

M["Дополнительный отступ по вертикали (пиксели), пока открыта полоса каста. Положительные значения сдвигают тосты выше, отрицательные - ниже."] = "Extra vertical offset (pixels) while the cast bar is open. Positive values move toasts up, negative values move them down."

M["Включить/выключить pw_lossofcontrol"] = "Enable/disable pw_lossofcontrol"

M["Отображение длительности эффектов контроля (Loss of Control) на экране.\n\nАвтор: "] = "Shows crowd-control (Loss of Control) durations on screen.\n\nAuthor: "

M["|cFFFFD700Команды:|r\n/loc - Настройка фрейма (перетаскивание, изменение размера)\n/locreset - Сброс позиции по умолчанию"] = "|cFFFFD700Commands:|r\n/loc - Adjust the frame (drag, resize)\n/locreset - Reset position to default"

M["Musou, доработка Сарыч"] = "Musou, edits by Sarych"

M["Стиль окна"] = "Window style"

M["Внешний вид RaidRoll. ElvUI - плоский скин; SarychUI - текстуры как у окна настроек SarychUI. Требуется /reload."] = "RaidRoll appearance. ElvUI — flat skin; SarychUI — textures like the SarychUI options window. Requires /reload."

M["Рейд-роллы, EPGP и окно лута (RaidRoll + RaidRoll_EPGP + RaidRoll_LootTracker).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Raid rolls, EPGP, and loot window (RaidRoll + RaidRoll_EPGP + RaidRoll_LootTracker).\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["|cff1784d1SarychUI Bags|r отключён. Для корректного возврата стандартных сумок нужен /reload."] = "|cff1784d1SarychUI Bags|r is disabled. /reload is required to restore standard bags correctly."

M["|cffff0000Внимание:|r установлен полный |cff1784d1ElvUI|r - встроенная ElvUI-сумка недоступна."] = "|cffff0000Note:|r full |cff1784d1ElvUI|r is installed — the embedded ElvUI bag is unavailable."

M["SarychUI Bags - объединённая сумка.\nВключение - сразу; выключение режима сумок - после /reload.\n\nАвтор: "] = "SarychUI Bags — combined bag.\nEnable applies immediately; bag mode disable after /reload.\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия SnowfallKeyPress.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: SnowfallKeyPress.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900SnowfallKeyPress:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900SnowfallKeyPress:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия SnowfallKeyPress.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: SnowfallKeyPress.|r Disable it in the addon list."

M["|cffff8080SnowfallKeyPress:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080SnowfallKeyPress:|r settings are unavailable. Check Lua errors."

M["Включить/выключить SnowfallKeyPress. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable SnowfallKeyPress. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Открыть настройки SnowfallKeyPress"] = "Open settings: SnowfallKeyPress"

M["Открыть окно настроек SnowfallKeyPress (Interface -> AddOns)"] = "Open settings window: SnowfallKeyPress (Interface -> AddOns)"

M["Модифицирует привязки клавиш для работы при нажатии, а не при отпускании.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Makes keybindings fire on key down instead of key up.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["Jerry (Kader Edition), доработка Сарыч"] = "Jerry (Kader Edition), edits by Sarych"

M["|cffff9900Talented:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900Talented:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["Включить/выключить Talented. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable Talented. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Внешний вид Talented. ElvUI - плоский скин; SarychUI - текстуры как у окна настроек SarychUI. Требуется /reload."] = "Talented appearance. ElvUI — flat skin; SarychUI — textures like the SarychUI options window. Requires /reload."

M["Декоративная полоса заголовка из текстуры трекера заданий (Dragonflight), как у сумок SarychUI."] = "Decorative title bar from the Dragonflight quest tracker texture, like SarychUI bags."

M["Масштаб окна Talented (1.0 = 100%)."] = "Talented window scale (1.0 = 100%)."

M["Открыть настройки Talented"] = "Open settings: Talented"

M["Открыть окно настроек Talented"] = "Open settings window: Talented"

M["Редактор шаблонов талантов (The Talent Template Editor).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Talent template editor.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["|cffff0000Обнаружена standalone-версия TrufiGCD.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000A standalone version was found: TrufiGCD.|r Disable it in the addon list to use the embedded SarychUI version."

M["|cffff9900TrufiGCD:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900TrufiGCD:|r enable the addon first in |cff1784d1Settings -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия TrufiGCD.|r Отключите её в списке аддонов."] = "|cffff0000A standalone version was found: TrufiGCD.|r Disable it in the addon list."

M["|cffff8080TrufiGCD:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080TrufiGCD:|r settings are unavailable. Check Lua errors."

M["Включить/выключить TrufiGCD. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable TrufiGCD. Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Открыть настройки TrufiGCD"] = "Open settings: TrufiGCD"

M["Открыть окно настроек TrufiGCD (/tgcd)"] = "Open settings window: TrufiGCD (/tgcd)"

M["Показывает очередь последних использованных заклинаний.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Shows a queue of recently used spells.\nEnable applies immediately; remove it from AddOns after /reload.\n\nAuthor: "

M["Включить/выключить UnitFrameLayers"] = "Enable/disable UnitFrameLayers"

M["Включить/выключить UnitFrameLayers. При выключении нужен /reload."] = "Enable/disable UnitFrameLayers. Disabling requires /reload."

M["Включить/выключить цвет полосы здоровья в цвет класса игрока"] = "Enable/disable coloring the health bar by the player's class"

M["ui.player_class_color_for_the_health_bar_d7b38a12"] = "Player: class color for the health bar"

M["Включить/выключить цвет полосы здоровья игрока в цвет класса"] = "Enable/disable coloring the player health bar by class"

M["ui.health_bar_color_0f25c3be"] = "Health bar color"

M["ui.class_color_for_health_bar_820c8c62"] = "Class color for health bar"

M["Для работы требуется включённый UnitFrameLayers во вкладке Аддоны."] = "Requires UnitFrameLayers enabled in the AddOns tab."

M["ui.colors_the_target_focus_and_other_players_health_940bdce5"] = "Colors the target/focus (and other players) health bar by class instead of green."

M["Окрашивает полосу здоровья цели/фокуса (и других игроков) в цвет класса вместо зелёной. Требует UnitFrameLayers."] = "Colors the target/focus (and other players) health bar by class instead of green. Requires UnitFrameLayers."

M["ui.colors_the_player_health_bar_by_class_if_disable_6dce8ef0"] = "Colors the player health bar by class. If disabled, it stays green."

M["|cff1784d1UnitFrameLayers|r будет полностью выключен после перезагрузки (/reload)."] = "|cff1784d1UnitFrameLayers|r will be fully disabled after a UI reload (/reload)."

M["Добавление анимации и текстур предикт лечения / абсорба и т.д. к стандартным blizz-frames.\n\nАвтор: "] = "Adds incoming-heal / absorb animations and textures to standard Blizzard frames.\n\nAuthor: "

M["Добавление анимации и текстур предикт лечения / абсорба и т.д. к стандартным blizz-frames.\nВключение - сразу; полное выключение - после /reload.\n\nНастройки цвета полосы здоровья по классу: SarychUI → Фреймы → Внешний вид → Фреймы.\n\nАвтор: "] = "Adds incoming-heal / absorb animations and textures to standard Blizzard frames.\nEnable applies immediately; full disable needs /reload.\n\nClass health-bar color settings: SarychUI → Frames → Appearance → Frames.\n\nAuthor: "

M["Добавление анимации и текстур предикт лечения / абсорба и т.д. к стандартным blizz-frames.\n\nНастройки цвета полосы здоровья по классу: SarychUI → Фреймы → Внешний вид → Фреймы.\n\nАвтор: "] = "Adds incoming-heal / absorb animations and textures to standard Blizzard frames.\n\nClass health-bar color settings: SarychUI → Frames → Appearance → Frames.\n\nAuthor: "

M["будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "will be removed from Interface -> AddOns after /reload."

M["Включить/выключить Addon List (список модификаций в игровом меню)"] = "Enable/disable Addon List (addon list in the game menu)"

M["|cff1784d1Auctionator|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1Auctionator|r will be removed from Interface -> AddOns after /reload."

M["Включить/выключить Bagnon FT (хранит информацию об инвентаре персонажей и показывает тултипы)"] = "Enable/disable Bagnon FT (stores character inventory and shows tooltips)"

M["Включить Baud Bag как режим сумок. Включение - сразу; при выключении нужен /reload для корректного возврата сумок."] = "Enable Baud Bag as the bag mode. Enable applies immediately; disabling requires /reload to restore bags correctly."

M["|cff1784d1CompactRaidFrame|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1CompactRaidFrame|r will be removed from Interface -> AddOns after /reload."

M["|cff1784d1EnhancedRaidFrames|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1EnhancedRaidFrames|r will be removed from Interface -> AddOns after /reload."

M["|cff1784d1InspectEquip|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1InspectEquip|r will be removed from Interface -> AddOns after /reload."

M["|cff1784d1LootClicker|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1LootClicker|r will be removed from Interface -> AddOns after /reload."

M["|cff1784d1RaidRoll|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1RaidRoll|r will be removed from Interface -> AddOns after /reload."

M["Включить/выключить RaidRoll (включая EPGP и Loot Tracker). При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Enable/disable RaidRoll (including EPGP and Loot Tracker). Turning it off requires /reload to remove the Interface -> AddOns entry."

M["Включить SarychUI Bags как режим сумок. Включение - сразу; при выключении нужен /reload для корректного возврата сумок."] = "Enable SarychUI Bags as the bag mode. Enable applies immediately; disabling requires /reload to restore bags correctly."

M["|cff1784d1SnowfallKeyPress|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1SnowfallKeyPress|r will be removed from Interface -> AddOns after /reload."

M["|cff1784d1Talented|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1Talented|r will be removed from Interface -> AddOns after /reload."

M["|cff1784d1TrufiGCD|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1TrufiGCD|r will be removed from Interface -> AddOns after /reload."

M["Элита"] = "Elite"

-- Castbar

M["ui.cast_bar_f9f01465"] = "Cast bar"

M["ui.settings_for_player_target_and_focus_cast_bars_761b073e"] = "Settings for player, target, and focus cast bars."

M["ui.enable_or_disable_the_cast_bar_module_427a9b60"] = "Enable or disable the Cast bar module."

M["ui.cast_bar_type_54a6b97c"] = "Cast bar type"

M["Выбор"] = "Choice"

M["ui.classic_wow_cast_bars_or_dragonflight_artwork_ch_3cbe3d83"] = "Classic WoW cast bars or Dragonflight artwork. Changing the type requires /reload."

M["Тип кастбара изменён. Для безопасного применения требуется перезагрузка интерфейса."] = "The cast bar type has changed. Reload the UI to apply it safely."

M["ui.cffffd700warning_r_changing_the_cast_bar_type_re_e4466ce0"] = "|cFFFFD700Warning:|r Changing the cast bar type requires a UI reload."

M["Открыть настройки кастбара Dragonflight."] = "Open Dragonflight cast bar settings."

M["ui.cast_bars_3981d22b"] = "Cast bars"

M["ui.dragonflight_cast_bar_scale_fe0381dc"] = "Scale of the player Dragonflight cast bar. Does not affect target or focus."

M["ui.player_timer_26e9a94a"] = "Player timer"

M["ui.horizontal_offset_of_the_player_timer_from_its_c_907abb0a"] = "Horizontal offset of the player timer from its current position."

M["ui.vertical_offset_of_the_player_timer_from_its_cur_b5978d49"] = "Vertical offset of the player timer from its current position."

M["ui.castbar_tick_marks"] = "Spell tick marks"

M["ui.show_castbar_tick_marks"] = "Show spell tick marks"

M["ui.vertical_tick_marks_on_channeled_spells_same_ide_1110cd00"] = "Vertical tick marks on channeled spells (same idea as Gnosis)."

M["ui.show_ticks_on_player_target_and_focus_channeled__134fb19e"] = "Show ticks on player, target, and focus channeled spells."

M["ui.ticks_on_the_player_cast_bar_f635e56e"] = "Ticks on the player cast bar"

M["ui.ticks_on_the_target_cast_bar_bb2f0d31"] = "Ticks on the target cast bar"

M["ui.ticks_on_the_focus_cast_bar_988f412a"] = "Ticks on the focus cast bar"

M["ui.tick_color_65da6335"] = "Tick color"

M["ui.color_of_the_vertical_tick_marks_on_the_channel__4b22d224"] = "Color of the vertical tick marks on the channel bar."

M["ui.width_of_each_vertical_tick_mark_2725e403"] = "Width of each vertical tick mark."

-- Player resources

M["ui.personal_resource_display_5b847318"] = "Personal resource display"

M["ui.enable_or_disable_the_personal_resource_display__1acaf832"] = "Enable or disable the Personal resource display extension."

M["Ресурсы игрока"] = "Player resources"

M["ui.compact_health_and_power_plate_runes_totems_and__bff83782"] = "Compact health and power plate, runes, totems and a shield indicator."

M["ui.enable_module_b623b573"] = "Enable module"

M["Включить или выключить модуль «Ресурсы игрока»."] = "Enable or disable the Player resources module."

M["Тестовый вариант. Пока работает только на WoWCircle Fun, за Альянс."] = "Test version. Currently works only on WoWCircle Fun, Alliance side."

M["Для WoWCircle Fun, Альянс."] = "For WoWCircle Fun, Alliance."

M["ui.player_panel_b1ae4ece"] = "Player panel"

M["ui.when_to_show_the_player_panel_2b5d34a4"] = "When to show the player panel."

M["Только при изменении значений"] = "Only when values change"

M["Всегда показывать"] = "Always show"

M["Время исчезновения"] = "Fade-out time"

M["Секунды до скрытия, когда здоровье снова полное и нет боя."] = "Seconds until hide when health is full again and you are out of combat."

M["ui.power_bar_9f6484fc"] = "Power bar"

M["Включить полосу ресурса"] = "Enable power bar"

M["Мана, ярость, энергия или сила рун под полосой здоровья."] = "Mana, rage, energy or runic power below the health bar."

M["Высота полосы ресурса"] = "Power bar height"

M["ui.bar_text_f44fcc14"] = "Bar text"

M["Показывать текст на индикаторах"] = "Show numbers on the bars"

M["Числа здоровья и ресурса на полосах."] = "Health and power numbers on the bars."

M["ui.value_type_b71b2a2e"] = "Value type"

M["ui.text_position_2185be4f"] = "Text position"

M["ui.where_to_place_the_numbers_on_the_bar_5ff343cb"] = "Where to place the numbers on the bar."


M["Включить анимацию"] = "Enable animation"

M["Предикт лечения, щиты, анимация потери HP и эффекты полосы ресурса (как на стандартном фрейме)."] = "Heal prediction, shields, HP-loss animation and power-bar effects (same as the default frame)."

M["ui.size_and_position_890068de"] = "Size and position"

M["ui.panel_size_e70a0732"] = "Panel size"

M["ui.width_a97d46cd"] = "Width"

M["ui.height_cc838507"] = "Height"

M["Высота полосы здоровья"] = "Health bar height"

M["ui.change_player_panel_position_821bce78"] = "Change player panel position"

M["ui.change_shield_indicator_position_eb1e7134"] = "Change shield indicator position"

M["ui.change_rune_position_edc68a8e"] = "Change rune position"

M["ui.change_totem_position_24afc17e"] = "Change totem position"

M["ui.allow_moving_the_element_on_the_x_and_y_axes_63566fea"] = "Allow moving the element on the X and Y axes."

M["ui.show_a_frame_and_window_to_drag_the_element_7ac0597e"] = "Show a frame and window to drag the element."

M["Полосы рун с таймерами. Видимость совпадает с «Отображением» панели игрока."] = "Rune bars with timers. Visibility follows the player panel Display setting."

M["ui.rune_colors_adb15a03"] = "Rune colors"

M["Иконки тотемов; ПКМ уничтожает тотем. Видимость совпадает с «Отображением» панели игрока."] = "Totem icons; right-click destroys the totem. Visibility follows the player panel Display setting."

M["Панели"] = "Bars"

M["Удалить панель"] = "Remove bar"

M["Транспорт"] = "Vehicle"

M["Показывать полосу"] = "Show bar"

M["Приглушение"] = "Fade"

M["Показывать панель"] = "Show bar"

M["ui.show_d61d6efc"] = "Show"

M["Всегда"] = "Always"

M["В бою"] = "In combat"

M["Левая кнопка"] = "Left button"

M["Правая кнопка"] = "Right button"

M["Средняя кнопка"] = "Middle button"

M["Выберите цвет; альфа регулирует интенсивность эффекта."] = "Pick a color; alpha controls effect intensity."

M["Цвет и интенсивность"] = "Color and intensity"

M["Клавиша не назначена"] = "No key bound"

M["Отменить"] = "Cancel"

M["Опыт"] = "Experience"

M["Отдых"] = "Rested"

M["Репутация"] = "Reputation"

M["Отступ"] = "Spacing"

M["ui.position_a70a9ff4"] = "Position"

M["По проценту здоровья"] = "By health percent"

M["Свой цвет"] = "Custom color"

M["Используется при режиме «Свой цвет»."] = "Used with the Custom color mode."

M["Отступ между полосами"] = "Spacing between bars"

M["ui.shield_indicator_5157898b"] = "Shield indicator"

M["Проценты"] = "Percent"

M["Текущее здоровье"] = "Current health"

M["ui.runes_9c7a204d"] = "Runes"

M["ui.totems_724bc4cf"] = "Totems"

M["Ширина руны"] = "Rune width"

M["Высота руны"] = "Rune height"

M["Иконки рун"] = "Rune icons"

M["Символ руны по центру полосы; серый, пока руна восстанавливается."] = "Rune symbol in the middle of each bar; gray while the rune recharges."

M["Вспышка готовности"] = "Ready flash"

M["Короткая вспышка, когда руна готова или становится руной смерти."] = "Short flash when a rune becomes ready or turns into a death rune."

M["Таймер"] = "Timer"

M["Секунды до готовности руны."] = "Seconds until a recharging rune is ready."

M["Размер шрифта таймера"] = "Timer font size"

M["Кровь"] = "Blood"

M["Нечестивость"] = "Unholy"

M["Лёд"] = "Frost"

M["Смерть"] = "Death"

M["Руны, превращённые в руны смерти."] = "Runes converted to death runes."

M["Пустая"] = "Empty"

M["Руны на перезарядке."] = "Runes on cooldown."

M["Полоса пульса тотема"] = "Totem pulse bar"

M["Полоса над пульсирующими тотемами (Tremor, Earthbind, Cleansing, Magma, Healing Stream, Stoneclaw, Mana Tide) до следующего пульса."] = "Bar above pulsing totems (Tremor, Earthbind, Cleansing, Magma, Healing Stream, Stoneclaw, Mana Tide) until the next pulse."

M["Высота полосы пульса"] = "Pulse bar height"

M["Цвет полосы пульса"] = "Pulse bar color"

M["Клик насквозь"] = "Click-through"

M["Иконки не перехватывают клики мыши."] = "Icons do not capture mouse clicks."

M["Мана в обликах"] = "Mana in shapeshift forms"

M["Тонкая полоса маны в облике медведя или кошки."] = "Thin mana bar while in bear or cat form."

M["Иконка экипированного щита рядом с панелью игрока."] = "Equipped shield icon next to the player panel."

M["ui.bar_type_34b0f3c3"] = "Bar type"

M["Стандартный интерфейс Blizzard (BFA)"] = "BFA Classic"

M["Классические панели WoW или классическая раскладка с оформлением BFA. Для смены типа требуется /reload."] = "Classic WoW bars or the classic layout with BFA artwork. Changing the type requires /reload."

M["Тип панелей изменён. Для безопасного применения раскладки требуется перезагрузка интерфейса."] = "The bar type has changed. Reload the UI to apply the layout safely."

M["ui.hide_bags_and_micro_menu_background_27874e6c"] = "Hide bags and micro menu background"

M["ui.hides_the_decorative_bfa_tray_behind_the_bags_an_d034b8ee"] = "Hides the decorative BFA tray behind the bags and micro menu."

M["ui.cffffd700warning_r_changing_the_bar_type_require_330931fc"] = "|cFFFFD700Warning:|r Changing the bar type requires a UI reload."

M["Расширяет кликабельную зону вверх, чтобы наведение/клик по имени над полосой здоровья тоже выбирали юнита. При включении неймплейт немного опускается вниз, так как происходит компенсация кликабельной зоны."] = "Expands the clickable area upward so hovering or clicking the name above the health bar also targets the unit. When enabled, the nameplate shifts slightly downward to compensate for the extra clickable height."

M["Убрать затенение в баффах/дебаффах персонажа"] = "Remove darkening on character buffs/debuffs"

M["Не затемнять обводку аур персонажа (SUI → Ауры → Ауры персонажа). Ауры цели, фокуса и рейда не меняются."] = "Do not darken the borders of character auras (SUI → Auras → Character auras). Target, focus, and raid auras are unchanged."



-- Transfer (Profiles tab)

M["Перенос"] = "Transfer"

M["Переносит настройки игры на другой аккаунт или персонажа текстовой строкой, как профиль: макросы, панели команд, назначение клавиш, настройки игры, окна чата, друзей."] = "Moves game settings to another account or character as a text string, like a profile: macros, action bars, key bindings, game options, chat windows, friends."

M["Что скопировать"] = "What to copy"

M["Выбрать всё"] = "Select all"

M["Отметить или снять все категории."] = "Select or clear every category."

M["Панели команд"] = "Action bars"

M["Назначение клавиш"] = "Key bindings"

M["Настройки интерфейса"] = "Interface options"

M["Камера и мышь"] = "Camera and mouse"

M["Графика"] = "Graphics"

M["Звук"] = "Sound"

M["Окна чата"] = "Chat windows"

M["Друзья"] = "Friends"

M["Список игнорирования"] = "Ignore list"

M["Игровые макросы аккаунта и персонажа. Макросы с тем же именем перезаписываются."] = "Account and character game macros. Macros with the same name are overwritten."

M["Игровые макросы аккаунта и персонажа. Если имена и текст уже совпадают, ничего не меняется. Иначе все старые макросы удаляются и записываются заново."] = "Account and character game macros. If names and text already match, nothing changes. Otherwise every old macro is deleted and the imported ones are written."

M["Все текущие макросы — общие и персонажа — будут удалены и заменены макросами из импорта."] = "All current macros, both account and character, will be deleted and replaced by the imported macros."

M["Заклинания, предметы, макросы, транспорт и комплекты экипировки во всех ячейках панелей команд. Чего у персонажа нет, остаётся пустым."] = "Spells, items, macros, mounts and equipment sets on every action bar slot. What the character does not have is left empty."

M["Все назначения клавиш, включая клавиши кнопок панелей, заклинаний и макросов. Импортируются в набор «Для этого персонажа» и заменяют его текущие назначения."] = "Every key binding, including keys bound to action buttons, spells, and macros. Imports into the character-specific binding set and replaces its current bindings."

M["Настройки игры: текст боя, имена, индикаторы здоровья, текст состояния, автодобыча и остальные параметры раздела «Интерфейс»."] = "Game options: combat text, names, nameplates, status text, auto loot and the rest of the Interface options."

M["Дальность, скорость и сглаживание камеры, скорость и инверсия мыши."] = "Camera distance, speed and smoothing, mouse speed and inversion."

M["Настройки видео, кроме разрешения, оконного режима и графического API. Некоторые вступают в силу только после перезапуска клиента."] = "Video options except resolution, window mode and graphics API. Some take effect only after a client restart."

M["Громкость и настройки звука, кроме устройства вывода."] = "Volumes and sound options except the output device."

M["Положение и размеры окон, порядок вкладок, типы сообщений, шрифты, фон, цвета и оформление чата. Подписки на каналы остаются у персонажа."] = "Window positions and sizes, tab order, message types, fonts, backgrounds, colors and chat appearance. Channel subscriptions stay with the character."

M["Друзья с заметками. Только добавляет друзей, никого не удаляет."] = "Friends with their notes. Only adds friends, nobody is removed."

M["Игнорируемые игроки. Только добавляет, никого не удаляет."] = "Ignored players. Only adds players, nobody is removed."

M["Экспорт"] = "Export"

M["Импорт"] = "Import"

M["Закрыть"] = "Close"

M["Показать выбранные настройки этого персонажа строкой для копирования."] = "Show the selected settings of this character as a string to copy."

M["Вставьте строку настроек, посмотрите, что в ней есть, и выберите, что применить. Каждая применённая категория заменяет текущие настройки этой категории."] = "Paste a settings string, see what it contains and choose what to apply. Each applied category replaces the current settings of this category."

M["Вставьте строку настроек выше."] = "Paste a settings string above."

M["Настройки %s:"] = "Settings of %s:"

M["Экспорт настроек: %s"] = "Export settings: %s"

M["Импорт настроек"] = "Import settings"

M["Применить настройки %s: %s? Текущие настройки этих категорий будут заменены."] = "Apply settings of %s: %s? Current settings in these categories are replaced."

M["перезагрузите интерфейс, чтобы всё применилось"] = "reload the UI to apply everything"

M["ничего не отмечено для копирования"] = "nothing selected to copy"

M["это не строка настроек SarychUI"] = "not a SarychUI settings string"

M["повреждённая строка"] = "malformed string"

M["повреждённые данные"] = "corrupted data"

M["несовпадение контрольной суммы"] = "checksum mismatch"

M["повреждённая строка настроек"] = "malformed settings string"

M["нельзя импортировать настройки в бою"] = "cannot import settings in combat"

M["импортированы настройки %s:"] = "settings imported from %s:"

M["%s: %d, пропущено %d"] = "%s: %d, skipped %d"

M["%s: %d"] = "%s: %d"

M["модуль Перенос не загружен"] = "Transfer module is not loaded"

M["ошибка экспорта:"] = "export error:"

M["ошибка импорта:"] = "import error:"

SarychUI.RegisterUIMap("enUS", M)

end



SarychUI.RegisterUIMap("enUS", { ["ui.preview_unavailable"] = "Preview unavailable" })



SarychUI.RegisterUIMap("enUS", {

    ["ui.arena_frame_settings_aca20932"] = "Arena frames",

    ["ui.boss_notification_message_frame_06f631c4"] = "Boss messages",

    ["ui.cast_bar_f9f01465"] = "Cast bar",

    ["ui.cast_bar_type_54a6b97c"] = "Cast bar style",

    ["ui.cast_bars_3981d22b"] = "Cast bars",

    ["ui.combat_text_on_frames_54ab9429"] = "Unit frame combat text",

    ["ui.frames_ce7f103c"] = "Unit frames",

    ["ui.options_432b603aca"] = "Chat animation",

    ["ui.options_4f987accd8"] = "5 |cff00ff00(enabled)|r",

    ["ui.options_5e97f7923b"] = "Unit frame auras",

    ["ui.options_622574d516"] = "Disabled",

    ["ui.options_733f10ff49"] = "Tooltip position",

    ["ui.options_7616685b4b"] = "Focus combo points",

    ["ui.options_957dfa1dec"] = "Below frame",

    ["ui.options_a60b4b83b2"] = "Enabled",

    ["ui.options_ae2c4d3893"] = "Loot messages",

    ["ui.options_c6ef888107"] = "3 |cff00ff00(enabled)|r",

    ["ui.options_cf5fc9adb7"] = "Player frame",

    ["ui.options_e523c10e4c"] = "Offline guild members",

    ["ui.options_e7691c3322"] = "Enemy nameplates",

    ["ui.options_f191b65fd4"] = "2 |cff00ff00(enabled)|r",

    ["ui.text_626eb562"] = "Anchoring conditions",

    ["ui.text_f19b13c1"] = "Unit frames",

    ["ui.chat.message_tools"] = "Messages",

    ["ui.chat.change_font"] = "Change font",

    ["ui.chat.change_buttons"] = "Change buttons",

    ["ui.chat.tabs_and_input"] = "Tabs and chat input",

    ["ui.chat.copy_shortcut_note"] = "Ctrl + left-click tab |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t",

    ["ui.chat.shorten_mode"] = "Shortening mode",
    ["ui.chat.shorten_auto"] = "Automatic",
    ["ui.chat.square_brackets"] = "Enable square brackets",
    ["ui.chat.shorten_auto_help"] = "Show 4. Alex or [4] [Alex]. Guild and party use [G] and [P]. Manual labels are kept.",
    ["ui.chat.history_title"] = "Message history",
    ["ui.chat.history_count"] = "Number of messages",
    ["ui.chat.history_help"] = "You can increase the default chat history limit from 128 to 2,500 messages.",
    ["ui.chat.ctrl_scroll_edge"] = "|cffffffffEnable |r|cFFFFD700Ctrl|r|cffffffff to jump to the beginning or end of chat|r",
    ["ui.chat.scroll_shortcut_note"] = "while holding Shift |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t",

    ["ui.chat.shift_history"] = "Recall message: Shift + Up",

    ["ui.chat.shift_history_desc"] = "Shift + Up opens the last sent message in the input box. Enter sends it again.",

})



SarychUI.RegisterUIMap("enUS", {

    ["Чёрный список"] = "Blacklist",

    ["При включении управления ауры из чёрных списков видны. Первое нажатие скрывает их, повторное показывает. После отключения управления чёрные списки снова скрывают ауры постоянно. Списки сохраняются."] = "Blacklisted auras start visible when visibility control is enabled. Press once to hide them, again to show them. Disabling visibility control restores normal blacklist filtering. The lists are preserved.",

    ["Клавиша показа / скрытия"] = "Show / hide key",

    ["Переключает только баффы и дебаффы из чёрных списков персонажа, обычных и групповых рамок."] = "Only toggles buffs and debuffs from the character, unit and group frame blacklists.",

})



SarychUI.RegisterUIMap("enUS", {

    ["Введите целый положительный ID ауры."] = "Enter a positive integer aura ID.",

    ["Профиль недоступен."] = "Profile unavailable.",

    ["Эта аура уже добавлена (все ранги)."] = "This aura is already listed (all ranks).",

    ["Исключения консолидации"] = "Consolidation exceptions",

    ["ID ауры"] = "Aura ID",

    ["Неизвестная аура"] = "Unknown aura",

    ["Чёрный список баффов"] = "Buff blacklist",

    ["Чёрный список дебаффов"] = "Debuff blacklist",

    ["Баффы"] = "Buffs",

    ["Дебаффы"] = "Debuffs",

    ["Консолидация аур"] = "Aura consolidation",

    ["Стандартное объединение баффов. Синхронизировано с настройкой оригинального интерфейса."] = "Standard buff consolidation. Synchronized with the original interface setting.",

    ["Свои ауры из этого списка тоже помещаются в консолидацию. Один ID включает все ранги с тем же названием."] = "Your own auras in this list are also consolidated. One ID includes all ranks with the same name.",

    ["Объединять только чужие баффы"] = "Consolidate only others' buffs",

    ["Объединяет чужие баффы и баффы с неизвестным источником. Баффы, источник которых определён как вы или ваш питомец, остаются снаружи."] = "Consolidates buffs from others or an unknown source. Buffs identified as yours or your pet's remain outside.",

    ["Не показывать у себя"] = "Hide on your own frame",

    ["Не показывать в рейдовых подземельях"] = "Hide in raid instances",

})



SarychUI.RegisterUIMap("enUS", {

    ["Параметры недоступны в бою."] = "Options are unavailable in combat.",

    ["Настройки недоступны в бою."] = "Settings are unavailable in combat.",

    ["Отслеживание аур ещё не инициализировано."] = "Aura tracking has not initialized yet.",

})



SarychUI.RegisterUIMap("enUS", {

    ["Свечение при активации"] = "Proc Glow",

    ["Длительность цикла свечения"] = "Glow cycle duration",

})



SarychUI.RegisterUIMap("enUS", { ["Скрыть"] = "Hide" })



SarychUI.RegisterUIMap("enUS", {

    ["ui.options_ea65534c79"] = "Exceptions",

    ["ui.common.hide"] = "Hide",

    ["ui.chat.prefix_help"] = "Replace the displayed text in new messages with the field value. Sender and message are preserved. Leave empty for the default text. Save with OK.",

    ["ui.chat.channel_number_hint"] = " %1 is the channel number.",

    ["ui.group_frames.name_font_enabled"] = "Change name size",

    ["ui.group_frames.name_font_enabled_desc"] = "Enables custom name sizing. Turning it off uses size 10 and preserves your selected value.",

    ["ui.group_frames.name_font_size"] = "Player name size",

    ["ui.unit_frames.threat_percent"] = "Threat percentage",

    ["ui.group_frames.snap_to_panel"] = "Snap to quick panel",

    ["ui.group_frames.only_my_timed_buffs"] = "Only my timed buffs",
    ["ui.group_frames.show_targets"] = "Show party members’ targets",
    ["ui.arena.show_target"] = "Show target",
    ["ui.group_frames.full_health_muted"] = "Desaturate at full health",

    ["ui.group_frames.full_health_dimming"] = "Additional dimming",

    ["ui.group_frames.full_health_dimming_amount"] = "Bar dimming",

    ["ui.group_frames.full_health_dimming_desc"] = "Further dims health and resource bars at 99–100% health. 0% keeps the usual desaturation; 100% makes the bars black. Range dimming combines with this effect.",

    ["ui.group_frames.full_health_muted_desc"] = "At 99–100% health, desaturates and dims the health and resource bars. Below 99%, restores both bars’ normal colors regardless of the resource amount.",

    ["ui.group_frames.dispel_exceptions_desc"] = "Show the specified debuffs even if you cannot dispel them.",

    ["ui.addon_purpose.inspectequip"] = "Shows equipment sources, item levels and missing enchants in the character and inspect windows.",

    ["ui.inspectequip.standalone"] = "InspectEquip: disable the standalone addon before enabling the embedded version.",

    ["ui.addon_purpose.clique"] = "Cast spells and macros by clicking unit frames.",

    ["ui.addon_purpose.auctionator"] = "Helps buy and sell items at the auction house.",

    ["ui.addon_purpose.baspammer"] = "Automatically sends configured messages to chat.",

    ["ui.addon_purpose.postal"] = "Simplifies sending and collecting mail.",

    ["ui.addon_purpose.purgeatory"] = "Shows dispelled and stolen magic effects.",

    ["ui.addon_purpose.raidroll"] = "Helps roll for loot and track rolls.",

    ["ui.addon_purpose.snowfall"] = "Activates abilities when a key is pressed.",

    ["ui.addon_purpose.trufigcd"] = "Shows recently used abilities.",

    ["ui.cooldowns.proc_glow"] = "Proc Glow",

    ["ui.glow.start_animation"] = "Start Animation",
    ["ui.cooldowns.glow_cycle_duration"] = "Glow cycle duration",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.combat.safe_zone"] = "Safe zone",

    ["ui.combat.respect_safe_zone"] = "Respect safe zone",

    ["ui.combat.ignore_safe_zone"] = "Ignore",

})



SarychUI.RegisterUIMap("enUS", { ["ui.minimap.change_scale"] = "Change minimap scale" })



SarychUI.RegisterUIMap("enUS", {

    ["ui.alt_0a202e3b"] = "Show only with {SUI_MODIFIER}",

    ["ui.alt_b8ac4fd2"] = "Show item owners in the tooltip only while holding {SUI_MODIFIER}.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.frame.class_icon_offsets_other"] = "All except player",

    ["ui.frame.class_icon_offsets_player"] = "Player",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.text_238254c1"] = "Horizontal class icon offset from the level badge. Positive moves right; negative moves left.",

    ["ui.text_33112b35"] = "Vertical class icon offset from the level badge. Positive moves up; negative moves down.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.arena.dark_background"] = "Enable dark background",

    ["ui.arena.protected_cast_texture"] = "Show uninterruptible cast texture",

    ["ui.arena.protected_cast_icon_shield"] = "Show shield behind the icon",

    ["ui.arena.protected_cast_silver_bar"] = "Color the cast bar silver",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.arena.timers"] = "Arena timers",

    ["ui.arena.tremor_flash"] = "Show a flash on each tick",
    ["ui.arena.timer_flash"] = "Flash when the countdown ends",
    ["ui.cc.invite_sound_cs2"] = "CS2-style sound",
    ["ui.cc.invite_sound_cs2_desc"] = "The DLL plays the CS2 sound when the game window flashes in the background. Returning to the game stops the sound. Press Test and use Alt+Tab within 3 seconds.",
    ["ui.arena.timer_tremor"] = "Tremor Totem ticks",

    ["ui.arena.timer_mechanics"] = "Arena mechanics",
    ["ui.arena.timer_eyes"] = "Shadow Sight crystals",

    ["ui.arena.timer_move"] = "Free movement",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.arena.timer_icons"] = "Icon",

    ["ui.arena.timer_bars"] = "Bar",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.arena.timer_bar_height"] = "Bar height",

    ["ui.arena.timer_bar_width"] = "Bar width",

    ["ui.arena.timer_bar_spacing"] = "Bar spacing",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.tooltip.settings"] = "Tooltip settings",

    ["ui.tooltip.settings_desc"] = "Enables the selected display mode for game tooltips.",

    ["ui.tooltip.mode"] = "Display",

    ["ui.tooltip.hidden"] = "Do not show",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.nameplates.indicator_size"] = "Indicator size",

    ["ui.nameplates.change_scale"] = "Change scale",

    ["ui.nameplates.hide_elite_dragon"] = "Hide elite dragon",
    ["ui.disenchant.easy"] = "Easy disenchanting",
    ["ui.disenchant.help"] = "Hold the modifier and left-click a glowing bag item to disenchant it. This destroys the item. Requires Enchanting. Unavailable in combat.",
    ["ui.nameplates.hide_level_skull"] = "Hide level",
    ["ui.nameplates.hide_level_background"] = "Hide level background",

    ["ui.nameplates.friendly_class_name_colors"] = "Class color for friendly names",

    ["ui.nameplates.friendly_preview"] = "Friendly player",

    ["ui.nameplates.level_background"] = "Level background",

    ["ui.nameplates.friendly_names"] = "Friendly names",

    ["ui.nameplates.friendly_class_names"] = "Class-coloured names",

    ["ui.nameplates.friendly_class_names_desc"] = "Colours friendly player names by class. With Awesome, the class is read directly from the nameplate. The standard client uses current party, raid, guild and battleground rosters, plus the current target, focus and mouseover. Classes learned through mouseover or targeting are remembered until the location changes. The cache is not saved to disk.",

    ["ui.nameplates.mode_reload_hint"] = "|cFFFFD700Note:|r Changing this setting requires a UI reload.",

    ["ui.text_b3e68b98"] = "Item counts across characters",

    ["ui.text_0781c0a5"] = "Enable item count tracking",

    ["ui.options.saved"] = "Saved",

    ["ui.options_09ba471fba"] = "Emotes",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.chat.emoji_button_alt"] = "Show the emoji button only while holding {SUI_MODIFIER}",

    ["ui.chat.emoji_button_alt_desc"] = "Shows the emoji picker button while holding {SUI_MODIFIER}, independently of the chat menu button.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.chat.data_bar"] = "Data bar",

    ["ui.chat.data_bar.enabled"] = "Enable data bar",

    ["ui.chat.data_bar.alt_enabled"] = "Alternate value with {SUI_MODIFIER}",

    ["ui.chat.data_bar.alt_desc"] = "Shows the alternate value while {SUI_MODIFIER} mode is active, then restores the main value when released. Label and tooltip settings apply to both values in this region.",

    ["ui.chat.data_bar.alt_content"] = "Value with {SUI_MODIFIER}",

    ["ui.chat.data_bar.alt_same"] = "Main value",

    ["ui.chat.data_bar.tooltip_appearance"] = "Tooltip appearance",

    ["ui.chat.data_bar.tooltip_style"] = "Tooltip style",

    ["ui.chat.data_bar.tooltip_style_classic"] = "Default appearance",

    ["ui.chat.data_bar.content"] = "Content",

    ["ui.chat.data_bar.text"] = "Show text",

    ["ui.chat.data_bar.text_desc"] = "Show the label before the value. Turning this off keeps the value visible.",

    ["ui.chat.data_bar.tooltip"] = "Show tooltip",

    ["ui.chat.data_bar.left"] = "Left",

    ["ui.chat.data_bar.middle"] = "Middle",

    ["ui.chat.data_bar.right"] = "Right",

    ["ui.chat.always_show"] = "Always show",
    ["ui.chat.always_class_color"] = "Always show class colors",
    ["ui.chat.always_class_color_note"] = "When enabled, player names use class colors in all chat tabs and channels. You can’t turn off class colors for individual tabs or channels.",
    ["ui.chat.always_class_color_desc"] = "Keeps sender class colors enabled in all channels, including new ones. Turning this off clears those checkboxes and lets you set them manually.",
    ["ui.chat.in_chat"] = "In chat",

    ["ui.chat.data_bar.desc"] = "Three configurable data texts below the chat window.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.action_bars.micro_and_bags"] = "Micro menu and bags",

    ["ui.action_bars.page_numbers"] = "Page numbers",

    ["ui.action_bars.position_scale"] = "Position and scale",

    ["ui.action_bars.keyring"] = "Keyring",

    ["ui.action_bars.change_scale"] = "Change scale",

    ["ui.action_bars.central_multilevel"] = "Central multilevel",

    ["ui.action_bars.buttons"] = "Buttons",

    ["ui.action_bars.macro_names"] = "Macro names",

    ["ui.action_bars.equipment_set_names"] = "Equipment set names",

    ["ui.action_bars.hide_equipment_set_names"] = "Hide equipment set names",

    ["ui.action_bars.equipment_set_sample"] = "Raid",

    ["ui.action_bars.move_stack"] = "Move the whole panel group",

    ["ui.action_bars.detach"] = "Detach",

    ["ui.action_bars.attached_to"] = "attached to: %s",

    ["ui.action_bars.attached_here_one"] = "attached here: %s",

    ["ui.action_bars.attached_here_many"] = "attached here: %s",

    ["ui.action_bars.blizzard_interface"] = "Default Blizzard interface",

    ["ui.action_bars.page_switching"] = "Page switching",

    ["ui.action_bars.frame_counter"] = "Frame counter",

    ["ui.action_bars.page_buttons"] = "Page switching buttons",

    ["ui.action_bars.micro_settings"] = "Micro menu button settings",

    ["ui.action_bars.bags_settings"] = "Bag settings",

    ["ui.action_bars.backpack_only"] = "Keep only the backpack",

    ["ui.action_bars.backpack_scale_enabled"] = "Change backpack scale",

    ["ui.action_bars.backpack_only_desc"] = "Hides the four bag buttons and the keyring, leaving only the backpack button. Your bags remain accessible.",

    ["ui.action_bars.change_position"] = "Change position",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.arena.reduce_spam"] = "Reduce arena spam",
    ["ui.cc.arena_countdown_offset"] = "Countdown offset (sec.)",

    ["ui.cc.arena_countdown_offset_desc"] = "Shift the countdown end by −5 to +5 seconds. Negative values finish earlier, positive values later. 0 applies no correction. Step: 0.001 seconds (1 ms); enter an exact value in the field.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.gearscore.display_mode"] = "Display",

    ["ui.gearscore.thousands_separator"] = "Thousands separator",

    ["ui.gearscore.thousands_separator_desc"] = "Separate thousands with commas in GearScore values: 6831 → 6,831. Applies to the character window, inspection and tooltips.",

    ["ui.gearscore.display_mode_desc"] = "Applies to the character window, inspection and tooltips. Item Level averages 17 equipped slots, including ranged weapons or relics, excluding shirt and tabard. Empty slots count as 0; a two-handed weapon with an empty off-hand counts for both weapon slots. Average values retain GearScore colors. Item tooltips use the native WoW Show Item Level option, enabled without an extra line; disabling the addon leaves this shared option enabled.",

    ["ui.gearscore.item_level"] = "Item Level (average equipped level)",

    ["ui.gearscore.unit_tooltip"] = "Show in character tooltips",

    ["ui.gearscore.inspect"] = "Show in the inspect window",

    ["ui.gearscore.item_tooltip"] = "Show in item tooltips",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.options_03ced8ccad"] = "Default appearance",

    ["ui.options_0c9679e136"] = "Default appearance",

    ["ui.options_197d675c99"] = "Default appearance",

    ["ui.options_97669bb5d5"] = "Default appearance",

    ["ui.options_cfdb8b654b"] = "Default appearance",

    ["ui.options_b7a531d730"] = "Default Blizzard interface (BFA)",



    ["ui.equipment.title"] = "Equipment information",

    ["ui.unit_frames.pet_names"] = "Pet names",

    ["ui.unit_frames.pet_names_desc"] = "Show full pet names, shorten long names, or hide names entirely on the pet frame.",

    ["ui.unit_frames.pet_names_full"] = "Full names",

    ["ui.unit_frames.pet_names_hide"] = "Hide names",

    ["ui.equipment.score"] = "Show GearScore / Item Level",

    ["ui.equipment.sources"] = "Show equipment sources",

    ["ui.equipment.sources_title"] = "Equipment sources",

    ["ui.equipment.very_rare"] = "Exceptionally rare item",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.tooltip.control_title"] = "Tooltip control",

    ["ui.tooltip.id_title"] = "Tooltip IDs",

    ["ui.tooltip.show_ids"] = "Show IDs",

    ["ui.tooltip.position_title"] = "Change tooltip position",

    ["ui.tooltip.position_desc"] = "Offset the default tooltip from its bottom-right position. Zero X/Y keeps the default position. Cursor and item-anchored tooltips are unaffected.",

    ["ui.tooltip.ownership_title"] = "Item quantities across characters",

    ["ui.text_b7abef91"] = "Cast progress over the icon",

    ["ui.text_00375055"] = "Show a circular cast progress indicator over the spell icon.",

    ["ui.text_ce053e70"] = "Show the current spell icon to the left of the player cast bar.",

    ["ui.castbar.player_icon_group"] = "Player spell icon",

    ["ui.castbar.latency_title"] = "Spell latency",

    ["ui.castbar.latency_enable"] = "Show latency zone",

    ["ui.castbar.latency_desc"] = "The red zone on the player cast bar shows the delay between sending a spell and receiving its cast start. For channeled spells the zone is on the left. Its size is limited to the bar.",

    ["ui.castbar.latency_text"] = "Show latency in milliseconds",

    ["ui.castbar.latency_text_position"] = "Text position",

    ["ui.castbar.latency_above"] = "Above the bar",

    ["ui.castbar.latency_below"] = "Below the bar",

    ["ui.castbar.latency_text_alpha"] = "Text opacity",

    ["ui.nameplates.totems"] = "Totems",

    ["ui.nameplates.pet.snakes"] = "Snake Trap snakes",

    ["ui.nameplates.pet.mirrorimage"] = "Mirror Images",

    ["ui.nameplates.pet.waterelemental"] = "Water Elemental",

    ["ui.nameplates.pet_display"] = "Pet and summoned creature display",

    ["ui.nameplates.pet_plates"] = "Show summoned creature nameplates",

    ["ui.nameplates.pet_fallback_plates"] = "Show nameplate",

    ["ui.nameplates.pet_fallback_hide"] = "Hide completely",

    ["ui.nameplates.pet_icon_castbars"] = "Show cast bars alongside icons",

    ["ui.nameplates.pet_plate_on_target"] = "Show nameplate for the current target",

    ["ui.nameplates.pet_icon_lifetime"] = "Show remaining lifetime on the icon",

    ["ui.nameplates.pet_icon_lifetime_desc"] = "Circular countdown for an identified creature after an observed summon with a known duration. Also uses available game data for your temporary pet. No timer without timing data or a creature binding. Digits and their appearance are controlled by Cooldowns and Timers. Database durations may differ on modified servers.",

    ["ui.nameplates.pet.shadowfiend"] = "Shadowfiend",

    ["ui.nameplates.pet.wolves"] = "Spirit Wolf",

    ["ui.nameplates.pet.gargoyle"] = "Gargoyle",

    ["ui.nameplates.pet.ghoul"] = "Ghoul",

    ["ui.nameplates.pet.hunterpet"] = "Hunter pet",

    ["ui.nameplates.pet.imp"] = "Imp",

    ["ui.nameplates.pet.voidwalker"] = "Voidwalker",

    ["ui.nameplates.pet.felguard"] = "Felguard",

    ["ui.nameplates.pet.treants"] = "Treants (Force of Nature)",

    ["ui.nameplates.pet.armyofthedead"] = "Army of the Dead",

    ["ui.nameplates.pet.succubus"] = "Succubus",

    ["ui.nameplates.pet.felhunter"] = "Felhunter",

    ["ui.nameplates.totem_display"] = "Totem display",

    ["ui.nameplates.totem_plates"] = "Show totem nameplates",

    ["ui.nameplates.totem_icons"] = "Show icons instead of nameplates",

    ["ui.nameplates.tremor_animation"] = "Enable Tremor Totem tick animation",

    ["ui.nameplates.cleansing_animation"] = "Enable Cleansing Totem tick animation",

    ["ui.nameplates.change_icon_scale"] = "Change icon scale",

    ["ui.nameplates.icon_scale_offset"] = "Icon scale",

    ["ui.nameplates.native_settings"] = "Nameplates",

    ["ui.nameplates.allow_overlap"] = "Allow overlapping nameplates",

    ["ui.nameplates.show_friends"] = "Friendly nameplates",

    ["ui.nameplates.show_enemies"] = "Enemy nameplates",

    ["ui.nameplates.guardians"] = "Guardians",

    ["ui.unit_frames.target_target"] = "Target of target",

    ["ui.unit_frames.focus_target"] = "Target of focus",

    ["ui.unit_frames.relative_offset"] = "Offset from the default position next to the parent frame. Zero restores the default layout.",

    ["ui.unit_frames.relative_drag"] = "Drag the frame relative to its default position.",

    ["ui.unit_frames.reposition_desc"] = "Allow repositioning the player, target, focus, target of target and target of focus frames.",

    ["ui.castbar.ignore_standard_offset"] = "Ignore default displacement",

    ["ui.castbar.ignore_standard_offset_desc"] = "When positioning is enabled and Y is nonzero, do not raise the bar for the pet bar, extra action bars or other Blizzard elements. The offset is measured from the default base position.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.action_bars.show_panel_on_modifier_desc"] = "Show the panel instantly while {SUI_MODIFIER} is held. On release, immediately restore its normal opacity unless the mouse is over the panel. Animation duration applies only to mouseover.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.bindings.title"] = "Key bindings",

    ["ui.bindings.native_launcher"] = "Easy key binding",

    ["ui.bindings.help"] = "Hover over a bar button and press a key or mouse button.",

    ["ui.bindings.dialog_help"] = "Hover over a bar button and %spress a key|r or %smouse button|r.",

    ["ui.bindings.clear_help"] = "%s - clear the selected button’s bindings.",

    ["ui.bindings.character"] = "Character-specific bindings",

    ["ui.bindings.unbound"] = "No keys assigned",

    ["ui.bindings.hover_help"] = "Press a key to bind it. Escape clears bindings.",

    ["ui.bindings.reassigned"] = "%s: replaced the binding for %s.",

    ["ui.bindings.failed"] = "Could not assign the key. Previous bindings have been restored.",

    ["ui.bindings.action_button"] = "Bar %d, button %d",

    ["ui.created_bars.tab"] = "Create",

    ["ui.created_bars.title"] = "Additional bars",

    ["ui.created_bars.new"] = "Create bar",

    ["ui.created_bars.panel"] = "Bar %d",

    ["ui.created_bars.help"] = "Create a bar and drag spells, items or macros onto it. These bars work with every main bar layout. Move a bar above or below any button of another bar to dock it.",

    ["ui.created_bars.slots"] = "Number of buttons",

    ["ui.created_bars.docked"] = "Docked: spacing and scale follow the adjacent bar.",

    ["ui.created_bars.appearance_source"] = "Scale and button spacing follow %s. Visibility is configured separately for this panel.",

    ["ui.created_bars.undock"] = "Undock bar",

    ["ui.created_bars.delete"] = "Delete bar",

    ["ui.created_bars.delete_confirm"] = "Delete this bar and its contents?",

})



-- Native settings/previews use T(), whose stable keys resolve through UIMaps.

SarychUI.RegisterUIMap("enUS", {

    ["ui.options_759983dd1e"] = "Some quick settings may require a UI reload. Graphics settings require a full game restart. |TInterface\\TutorialFrame\\UI-TutorialFrame-QuestCursor:36:36:0:0|t",

    ["ui.info_target.name"] = "Сарыч",

    ["ui.info_target.caption"] = "Сарыч - rare NPC, ID 462. Westfall.",

    ["ui.info_target.story"] = "Thousands of players have passed through Westfall without even knowing he existed. Some stumbled upon him; others never will. Yet none of this changes one curious fact:",

    ["ui.info_target.conclusion"] = "of all the inhabitants of Azeroth, Сарыч is closest to people.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.unit_frames.thousands_suffix"] = "Thousands suffix",
    ["ui.unit_frames.decimal_separator"] = "Decimal separator",
    ["ui.unit_frames.decimal_dot"] = "Period (36.3)",
    ["ui.unit_frames.decimal_comma"] = "Comma (36,3)",
    ["ui.unit_frames.short_values"] = "Abbreviated values",
    ["ui.unit_frames.display_conditions"] = "Display conditions",

    ["ui.unit_frames.change_text_size"] = "Change text size",

    ["ui.unit_frames.disable_rest_state"] = "Disable resting indicator",

    ["ui.unit_frames.disable_leader_icon"] = "Disable leader icon",

    ["ui.unit_frames.change_name_background"] = "Change name background",

    ["ui.unit_frames.change_pet_names"] = "Change pet names",

    ["ui.unit_frames.pvp"] = "PvP",

})



-- Shared labels for unit frames, minimap, world map and action bars.

SarychUI.RegisterUIMap("enUS", {

    ["ui.unit_frames.indicator_type"] = "Indicator type",

    ["ui.unit_frames.blizzard_settings_note"] = "Standard Blizzard interface settings",

    ["ui.text_c7e65b14"] = "Hide dungeon/raid difficulty flag",

    ["ui.10_25_33cc4988"] = "Hide the default flag showing group size (10/25) and normal or heroic difficulty.",

    ["ui.general_b250a3d6"] = "General",

    ["ui.text_0d7f9c9f"] = "Textures",

    ["ui.text_3935620d"] = "Hide textures over the experience bar",

    ["ui.text_eb95753f"] = "Hide textures over the reputation bar",

    ["ui.text_87af228b"] = "Hide rested experience marker",

    ["ui.action_bars.side_panels"] = "Bars 3 and 4 (side bars)",

    ["ui.action_bars.change_y"] = "Change Y position",

    ["ui.action_bars.bag_contents"] = "Bar contents",

    ["ui.action_bars.appearance_type"] = "Appearance type",

    ["ui.micro_menu_0fc8f435"] = "Micromenu",

    ["ui.options_8f8f9fd6cf"] = "Hide macro names",

    ["ui.action_bars.scale_visibility"] = "Scale and visibility",

    ["ui.action_bars.rows"] = "Number of rows",

    ["ui.text_d6f132e5"] = "Growth direction",

    ["ui.action_bars.grow_x"] = "Horizontal growth",

    ["ui.action_bars.grow_y"] = "Vertical growth",

    ["ui.action_bars.button_spacing"] = "Button spacing",

    ["ui.options_85d9486df1"] = "Right",

    ["ui.options_b52750122c"] = "Left",

    ["ui.options_7e3eb48e2c"] = "Down",

    ["ui.options_7032fca89d"] = "Up",

    ["ui.map.allies"] = "Party and raid",

    ["ui.map.ally_style"] = "Ally appearance",

    ["ui.map.ally_blizzard"] = "Default Blizzard interface",

    ["ui.map.ally_class"] = "Class color",

    ["ui.map.ally_combat_flash"] = "Combat indication",

    ["ui.map.ally_combat_flash_desc"] = "Flash allied markers red while they are in combat. When disabled, dots keep their class color.",

    ["ui.action_bars.native_settings"] = "Action Bars",

    ["ui.action_bars.bottom_left"] = "Bottom Left Bar",

    ["ui.action_bars.bottom_right"] = "Bottom Right Bar",

    ["ui.action_bars.right"] = "Right Bar",

    ["ui.action_bars.right_two"] = "Right Bar 2",

    ["ui.action_bars.lock"] = "Lock ActionBars",

    ["ui.action_bars.always_show"] = "Always Show ActionBars",

    ["ui.action_bars.secure_toggle"] = "Secure Ability Toggle",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.attack.module"] = "Cast and attack bars",

    ["ui.attack.description"] = "Cast bars, weapon swing timers and the global cooldown.",

    ["ui.attack.swing"] = "Swing timer",

    ["ui.cc.gcd_timer"] = "Show GCD timer",
    ["ui.cc.gcd_edge"] = "Golden GCD edge",
    ["ui.cc.gcd_edge_desc"] = "Show the golden radial GCD edge on action, pet and stance bars.",
    ["ui.cc.aura_text_hint"] = "If timers are missing from target or focus auras, lower the minimum scale and icon size under Display conditions.",
    ["ui.cc.gcd_bar_display"] = "Bar display",
    ["ui.attack.gcd"] = "GCD bar",

    ["ui.attack.gcd_style"] = "Global cooldown bar above the player cast bar. Always uses Dragonflight artwork.",

    ["ui.attack.mainhand"] = "Main hand",

    ["ui.attack.offhand"] = "Off hand",

    ["ui.attack.ranged"] = "Ranged attack",

    ["ui.attack.twohand"] = "Two-handed weapon",

    ["ui.attack.hand_note"] = "Main hand supports one- and two-handed weapons. Off-hand and ranged bars require a suitable weapon.",

    ["ui.attack.height"] = "Height",

    ["ui.attack.width"] = "Width",

    ["ui.attack.relative_width"] = "Width relative to cast bar",

    ["ui.attack.opacity"] = "Opacity",

    ["ui.attack.text"] = "Show label and remaining time",

    ["ui.attack.move"] = "Move freely",

    ["ui.attack.reset_position"] = "Reset position",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.castbar.management"] = "Appearance controls",

    ["ui.castbar.display_conditions"] = "Display conditions",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.attack.weapon_icon"] = "Show weapon icon",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.options_ec1868c5a7"] = "Test",

    ["ui.test.start"] = "Start test",

    ["ui.test.stop"] = "Stop test",

    ["ui.options_2aa205e3d3"] = "Test |cff00ff00(on)|r",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.attack.style.bars"] = "Dragonflight bars",

    ["ui.attack.style.timer"] = "Timer",

    ["ui.attack.style.icon"] = "Icon",
    ["ui.frame.combat_timer"] = "Show timer",
    ["ui.frame.combat_inside"] = "Inside the icon",
    ["ui.frame.pseudo_title"] = "Pseudo-combat",
    ["ui.frame.pseudo_HUNTER"] = "%sHunter%s pets",
    ["ui.frame.pseudo_WARLOCK"] = "%sWarlock%s demons",
    ["ui.frame.pseudo_DEATHKNIGHT"] = "%sDeath knight%s ghoul",
    ["ui.frame.pseudo_MAGE"] = "%sMage%s water elemental",
    ["ui.frame.pseudo_SHAMAN"] = "%sShaman%s wolves",
    ["ui.frame.pseudo_casting"] = "Include pet casts with no visible target",
    ["ui.frame.pseudo_hint"] = "Arena only. When a pet targets you or an ally, Sap may fail on its owner even outside combat. A translucent icon warns you of this possibility.",
    ["ui.frame.combat_icon_settings"] = "Icon settings",
    ["ui.frame.combat_timer_settings"] = "Timer settings",
    ["ui.frame.combat_timer_hint"] = "Estimated time until combat ends. The digits flash for the last 3 seconds. In Icon style, the icon flashes with them and keeps flashing after zero. Blizzard style keeps its own icon animation.",

    ["ui.attack.icon_text_color"] = "Icon text color",

    ["ui.attack.hide_icon_text"] = "Hide icon text",

    ["ui.attack.icon_and_text"] = "Icon and text",

    ["ui.attack.icon_text_size"] = "Icon text size",

    ["ui.attack.icon_size"] = "Icon size",

    ["ui.attack.time_position"] = "Time position",

    ["ui.attack.position.top"] = "Above",

    ["ui.attack.position.bottom"] = "Below",

    ["ui.attack.position.left"] = "Left",

    ["ui.attack.position.right"] = "Right",

    ["ui.attack.show_name"] = "Show name",

    ["ui.attack.show_time"] = "Show time",

    ["ui.attack.text_position"] = "Text position",

    ["ui.attack.bar_to_move"] = "Bar to move",

    ["ui.attack.position.inside_left"] = "Inside left",

    ["ui.attack.position.inside_center"] = "Inside center",

    ["ui.attack.position.inside_right"] = "Inside right",

    ["ui.attack.position.above_left"] = "Above left",

    ["ui.attack.position.above_center"] = "Above center",

    ["ui.attack.position.above_right"] = "Above right",

    ["ui.attack.position.below_left"] = "Below left",

    ["ui.attack.position.below_center"] = "Below center",

    ["ui.attack.position.below_right"] = "Below right",

    ["ui.attack.position.outside_left"] = "Outside left",

    ["ui.attack.position.outside_right"] = "Outside right",

    ["ui.floating_text.incoming"] = "Incoming damage and healing",

    ["ui.floating_text.healing"] = "Incoming healing",

    ["ui.floating_text.damage"] = "Incoming damage",

    ["ui.floating_text.procs"] = "Proc text",



    ["ui.floating_text.extra_frame"] = "Extra frame",

    ["ui.floating_text.alerts"] = "Alerts",



    ["ui.floating_text.other_messages"] = "Other messages",



})



SarychUI.RegisterUIMap("enUS", {

    ["ui.floating_text.combat_events"] = "Dispels and spellsteal",

    ["ui.floating_text.offensive"] = "Dispel and steal from enemies",

    ["ui.floating_text.defensive"] = "Dispel allies",

    ["ui.floating_text.on_player"] = "Effects removed from me",

    ["ui.floating_text.sample_effect"] = "Power Word: Shield",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.floating_text.failures"] = "Failed dispels",

    ["ui.floating_text.interrupts"] = "Spell interrupts",

    ["ui.floating_text.interrupted"] = "Interrupted",

    ["ui.floating_text.sample_cast"] = "Fireball",

    ["ui.floating_text.result_failed"] = "Failed",

    ["ui.floating_text.result_miss"] = "Miss",

    ["ui.floating_text.result_resist"] = "Resist",

    ["ui.floating_text.result_absorb"] = "Absorb",

    ["ui.floating_text.result_immune"] = "Immune",

    ["ui.floating_text.result_reflect"] = "Reflect",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.group_castbar.free"] = "Free cast bar positioning",

    ["ui.group_castbar.position"] = "Change position",

    ["ui.group_castbar.scale"] = "Cast bar scale",

    ["ui.group_castbar.member"] = "Party cast bar",

})



SarychUI.RegisterUIMap("enUS", {
    ["ui.group_frames.change_name_size"] = "Change name size",
    ["ui.group_frames.name_size"] = "Name size",
    ["ui.group_frames.change_indicator_size"] = "Change indicator text size",
    ["ui.group_frames.hide_pvp"] = "Hide PvP emblem",
    ["ui.group_frames.indicator_size"] = "Indicator text size",
})
SarychUI.RegisterUIMap("enUS", { ["ui.group_frames.current_value"] = "Current value", ["ui.group_frames.change_spacing"] = "Change spacing between frames", ["ui.group_frames.spacing"] = "Spacing between frames" })



SarychUI.RegisterUIMap("enUS", {

    ["ui.group_castbar.side"] = "Position relative to frame",

    ["ui.group_castbar.right"] = "Right",

    ["ui.group_castbar.left"] = "Left",

    ["ui.group_castbar.top"] = "Above",

    ["ui.group_castbar.bottom"] = "Below",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.action_bars.text"] = "Text",

    ["ui.action_bars.text_settings"] = "Keybind and macro text settings",

    ["ui.action_bars.hotkey_text"] = "Hotkeys (keybinds)",

    ["ui.action_bars.macro_text"] = "Macro names",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.interface_style.dark"] = "Dark style",

    ["ui.interface_style.nameplate_border_color"] = "Nameplate border color",
    ["ui.interface_style.nameplate_aura_borders"] = "Aura borders",

    ["ui.interface_style.world_font_restart"] = "Interface text updates immediately. To change or restore damage numbers and names above units, fully close and restart the game. /reload alone is not enough.",

    ["ui.chat.data_bar.font"] = "Information panel font",

    ["ui.interface_style.system_font"] = "Change system font",

    ["ui.interface_style.bar_textures"] = "Change bar textures",

    ["ui.interface_style.smooth"] = "Smooth gradient",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.quick_settings.click_deselect"] = "Deselect target by clicking empty space",

})



-- Complete settings labels; shared Russian sources also serve legacy callers.

SarychUI.RegisterUIMap("enUS", {

    ["ui.1_e57d364e"] = "Show micromenu buttons at full opacity on mouseover.",

    ["ui.1_f239bfa5"] = "Show bags at full opacity on mouseover.",

    ["ui.1_fa8032e1"] = "Show on the right 1",

    ["ui.2_bee6348d"] = "Show on the right 2",

    ["ui.action_bars.bags"] = "Bag bar",

    ["ui.action_bars.change_growth"] = "Change growth direction",

    ["ui.action_bars.change_rows"] = "Change number of rows",

    ["ui.action_bars.change_spacing"] = "Change spacing",

    ["ui.action_bars.enable_panel"] = "Enable bar",

    ["ui.action_bars.free"] = "Free bars",

    ["ui.action_bars.move_all"] = "Move all",

    ["ui.action_bars.move_all_desc"] = "Highlight all bars and select one with the left mouse button. The coordinate window follows the selection. Bar centers and edges snap to each other and to the screen center.",

    ["ui.action_bars.show_gryphons"] = "Show gryphons",
    ["ui.action_bars.left_gryphon"] = "Left gryphon",
    ["ui.action_bars.right_gryphon"] = "Right gryphon",
    ["ui.action_bars.move_all_title"] = "Move all bars",

    ["ui.action_bars.page_eight_note"] = "Class page: Defensive Stance, Tree of Life or Shadow Dance.",

    ["ui.action_bars.page_nine_note"] = "Class page: Berserker Stance or Bear Form.",

    ["ui.action_bars.page_seven_note"] = "Class page: Battle Stance, Cat Form or Stealth.",

    ["ui.action_bars.page_ten_note"] = "Class page for Moonkin Form.",

    ["ui.action_bars.page_two_note"] = "The main bar's second page, available by switching pages.",

    ["ui.action_bars.reset_free_confirm"] = "Reset all free bar settings to defaults? This resets the position, appearance and settings of every bar.",

    ["ui.addon_management.title"] = "Addon management",

    ["ui.adibags_44676b9c"] = "Default appearance: three optional groups at the bottom; new items have a green highlight animation.\nAdiBags: items are sorted into default and custom sections; new items first appear in a separate New section.",

    ["ui.arena.unit_number"] = "Arena %d",

    ["ui.arena1_5_090f985d"] = "In arenas, replace the name above an enemy nameplate with its arena1–5 number.",

    ["ui.arena1_5_7d808d75"] = "Replace enemy names with arena1–5 numbers.",

    ["ui.aura_tracking.loss_of_control"] = "Loss of control",

    ["ui.aura_tracking.not_initialized"] = "Aura tracking has not initialized yet.",

    ["ui.bfa_343bc453"] = "Hide the reputation bar overlay textures in the default Blizzard and Blizzard (BFA) styles. The reputation fill remains visible.",

    ["ui.bfa_9429f5ac"] = "Hide the four experience bar overlay textures in the default Blizzard and Blizzard (BFA) styles. The experience fill remains visible.",

    ["ui.blizzard_7ad4bb99"] = "Blizzard interface improvements",

    ["ui.blizzard_bcc570e6"] = "Player cast bar vertical offset from its Blizzard position.",

    ["ui.by_class"] = "By class",

    ["ui.configure"] = "Configure",

    ["ui.configure_mode"] = "Configuration mode",

    ["ui.cooldown_tracking.addon_style"] = "Addon style",

    ["ui.cooldown_tracking.bar_appearance"] = "Bar appearance",

    ["ui.cooldown_tracking.bar_color"] = "Bar color",

    ["ui.cooldown_tracking.by_time"] = "By remaining time",

    ["ui.cooldown_tracking.column_direction"] = "Column direction",
    ["ui.cooldown_tracking.column_spacing"] = "Column spacing",
    ["ui.cooldown_tracking.row_spacing"] = "Row spacing",

    ["ui.cooldown_tracking.cooldown_order"] = "Cooldown order",

    ["ui.cooldown_tracking.current_style"] = "Current appearance style",

    ["ui.cooldown_tracking.enemy_names"] = "Enemy names",

    ["ui.cooldown_tracking.expiring_bottom"] = "Expiring at the bottom",

    ["ui.cooldown_tracking.expiring_top"] = "Expiring at the top",

    ["ui.cooldown_tracking.from_center"] = "From center",

    ["ui.cooldown_tracking.grow_up"] = "Grow upward",
    ["ui.cooldown_tracking.panel"] = "Panel to configure",
    ["ui.cooldown_tracking.center_rows"] = "Center rows vertically",

    ["ui.cooldown_tracking.highlight_new"] = "Highlight new cooldowns",

    ["ui.cooldown_tracking.icon_growth"] = "Icon growth",

    ["ui.cooldown_tracking.icon_position"] = "Icon position",

    ["ui.cooldown_tracking.icons_per_column"] = "Icons per column",

    ["ui.cooldown_tracking.icons_per_row"] = "Icons per row",

    ["ui.cooldown_tracking.interrupt_settings"] = "Interrupt settings",

    ["ui.cooldown_tracking.max_timers"] = "Maximum timers",

    ["ui.cooldown_tracking.on_arena_frames"] = "On arena frames",

    ["ui.cooldown_tracking.original_interruptbar"] = "Original InterruptBar",

    ["ui.cooldown_tracking.plates"] = "On nameplates",
    ["ui.cooldown_tracking.plate_settings"] = "Nameplate settings",
    ["ui.cooldown_tracking.aura_gap"] = "Gap to player auras",
    ["ui.cooldown_tracking.audience"] = "Configure spells for",
    ["ui.cooldown_tracking.allies"] = "Allies",
    ["ui.cooldown_tracking.enemies"] = "Enemies",
    ["ui.cooldown_tracking.placement"] = "Placement",

    ["ui.cooldown_tracking.separate_interrupts"] = "Separate interrupt display",

    ["ui.cooldown_tracking.show_for"] = "Show for",

    ["ui.cooldown_tracking.standalone"] = "Separate on screen",

    ["ui.cooldown_tracking.style_settings"] = "%s settings",

    ["ui.dr_24b3c447"] = "Time until DR resets",

    ["ui.dr_54e62d9a"] = "DR settings",

    ["ui.dr_713b70b0"] = "Pulse before DR resets",

    ["ui.dr_7b3e1403"] = "Show the mover and position window for DR icons.",

    ["ui.dr_a32578d7"] = "DR countdown",

    ["ui.dragonflight_blizzard_335b5722"] = "Dragonflight player cast bar vertical offset from its Blizzard position.",

    ["ui.exhaustiontick_dd2312e9"] = "Hide the rested experience marker (ExhaustionTick) beside the experience bar, independently of its overlay textures.",


    ["ui.id_4a4df58f"] = "Add item (ID or link)",

    ["ui.internal_cooldowns.title"] = "Internal item cooldowns",

    ["ui.itemid_5910af5f"] = "Enter an item ID, link or name. Items can be moved from another custom category.",

    ["ui.loot_history.button"] = "Enable the button on the loot tab",

    ["ui.loot_history.button_desc"] = "Add a button to the loot tab for quick access to LootHistory",

    ["ui.manual_filtering_adibags_3216f039"] = "Assign items to custom sections manually, like Manual filtering in AdiBags.",

    ["ui.mob_cc_cast_classic_elvui_aee59767"] = "Move player abilities to the right, above the other and movement icons. Square icons grow upward in rows of two.\n\nWhen no right-side icons are active, this block takes their place; when one appears, it moves above them.\n\nThe central control/silence icons keep their normal position, as if there were no player abilities below them.\n\nApplies to the current nameplate type (Classic or ElvUI); each profile has its own setting.",

    ["ui.mobility_other_elvui_ca36cecd"] = "Horizontal position of the right-side icons (mobility/other) relative to the nameplate. For ElvUI nameplates without a health bar, the offset starts at the right edge of the name.",

    ["ui.move_named"] = "Move freely — %s",

    ["ui.options_00c4edc34f"] = "25% duration",

    ["ui.options_032f264197"] = "Counterattack",

    ["ui.options_047fc6fcde"] = "Rogue",

    ["ui.options_083baaa71e"] = "Bottom right",

    ["ui.options_08930838eb"] = "Health",

    ["ui.options_09d695be7c"] = "Vertical offset",

    ["ui.options_0c0cd4d7e2"] = "Pet ",

    ["ui.options_0caf7d4078"] = "Settings for style: |cFFFFD700",

    ["ui.options_0d59ff51bc"] = "A category with this name already exists.",

    ["ui.options_0e569f0100"] = "Channel for battleground announcements. Defaults to /say, heard only nearby.",

    ["ui.options_0f91bef92c"] = "/battleground",

    ["ui.options_11688c1649"] = "Together",

    ["ui.options_118f9a2bd1"] = "Announcement settings",

    ["ui.options_11a7e20809"] = " h",

    ["ui.options_13105eecba"] = "|cffff6666Not configured|r  Pet spell damage: %s -> On",

    ["ui.options_1371b3e2de"] = "for the second talent group",

    ["ui.options_1406ca4f01"] = "Raid frame width",

    ["ui.options_1411ab93fb"] = "Not configured",

    ["ui.options_1440a9e1cf"] = "Error diagnostics",

    ["ui.options_14ec6fbaac"] = "Bag visibility key",

    ["ui.options_1730600b76"] = "Bottom left",

    ["ui.options_1892ee22c9"] = "Frame visibility key",

    ["ui.options_1add2bf047"] = "Disorient",

    ["ui.options_1d33de17df"] = "Second",

    ["ui.options_1db4cbac2e"] = "Ally abilities",

    ["ui.options_1dc2e93777"] = "Press once to hide bag buttons; press again to show them.",

    ["ui.options_1e1b70b17c"] = "Nothing found",

    ["ui.options_2049f0b17e"] = "Top left",

    ["ui.options_2213ea6ce0"] = "Show radial countdown",

    ["ui.options_239f0da0ee"] = "Incoming healing",

    ["ui.options_282793904f"] = "Cyclone",

    ["ui.options_287d5be978"] = "Hide opposite-faction messages",

    ["ui.options_2c489e3d4f"] = "Stance bar",

    ["ui.options_2c4bb65ef2"] = "Only dispellable debuffs",

    ["ui.options_2d0d68b573"] = "in PvE",

    ["ui.options_2daa1dda18"] = "Fear",

    ["ui.options_2ecf4bfaf0"] = "Loot history",

    ["ui.options_2ef8429521"] = "Show borders",

    ["ui.options_2f3034e4e5"] = "By role",

    ["ui.options_2f5de61f6d"] = "Any",

    ["ui.options_359312f824"] = "Rare",

    ["ui.options_388892be39"] = "Column",

    ["ui.options_3aece036e2"] = "Druid",

    ["ui.options_3b8980991e"] = "Micromenu visibility key",

    ["ui.options_3bcbea5a03"] = "on arena frames",

    ["ui.options_40f84160df"] = "%dm",

    ["ui.options_41cefae364"] = "0% — immune",

    ["ui.options_41ef8737e1"] = "Death Knight",

    ["ui.options_448cd691ec"] = "Items: %d",

    ["ui.options_464421ba3a"] = "Enable offset",
    ["ui.loot.offset_desc"] = "Move loot alerts and their previews together.",
    ["ui.loot.offset_y_desc"] = "Positive values move alerts up, negative values move them down.",
    ["ui.loot.castbar_offset_x_desc"] = "Positive values move alerts right, negative values move them left.",

    ["ui.options_471f9e4430"] = "Show pets",

    ["ui.options_486b12a88c"] = "Reload the UI to apply the arena appearance.",

    ["ui.options_48b527cb15"] = "By name",

    ["ui.options_4ae4c22b51"] = "Glow color by DR level",

    ["ui.options_4e8e254ff5"] = "Reload pending:",

    ["ui.options_4ec12ac1a0"] = "Reload pending",

    ["ui.options_5193a48961"] = "Press once to hide chat; press again to show it.",

    ["ui.options_530d64934f"] = "Only in arenas",

    ["ui.options_55faef024c"] = "Outside a group",

    ["ui.options_577eff453b"] = "Toggle selected action bar elements with an assigned key.",

    ["ui.options_5a4c6186b6"] = "Change keybinds",

    ["ui.options_5b9a431345"] = "No items of this type in bags or equipment",

    ["ui.options_5db35ebed5"] = "Not enough free slots: macros absent from the import will be deleted. Identical macros stay in their slots and will not be recreated. Replacing general macros affects all characters on the account.",

    ["ui.options_5e429287e7"] = "Uncommon",

    ["ui.options_5ec7b0f52b"] = "Manually",

    ["ui.options_5ee724029c"] = "<Proc>",

    ["ui.options_6289321afb"] = "Health display",

    ["ui.options_6628847c23"] = "Replace enemy names with arena1–5 numbers on nameplates and arena frames.",

    ["ui.options_68d6d535f1"] = "Create preset...",

    ["ui.options_6bd1bdda6e"] = "Only unbound items",

    ["ui.options_6fbf89a550"] = "Show main tank and main assist",

    ["ui.options_715e8f0c32"] = "Rename",

    ["ui.options_71cf01a4a6"] = "Debuffs",

    ["ui.options_71d19ee81f"] = "Move freely: group ",

    ["ui.options_71d6dac6f6"] = "Row",

    ["ui.options_71e826e02f"] = "Hide chat messages in the opposite faction's language",

    ["ui.options_7319085668"] = "Minimap visibility key",

    ["ui.options_768d3688c7"] = "Delete the selected preset?",

    ["ui.options_77e6d89434"] = "Incapacitate",

    ["ui.options_78147b12c1"] = "Test mode",

    ["ui.options_786596c841"] = "Channel when in a party, not a raid, outside battlegrounds and arenas.",

    ["ui.options_79b2efce08"] = "Toggle the chat window with an assigned key.",

    ["ui.options_79b471d2d2"] = "Right to left",

    ["ui.options_7a30889e28"] = "|cffff6666Not configured|r  ",

    ["ui.options_7a917fc410"] = "Lost",

    ["ui.options_7a95f3e4b5"] = "Trinket icon",

    ["ui.options_7ff17c0b3a"] = "Arena frame",

    ["ui.options_81772be4d8"] = "<Block>",

    ["ui.options_821ea586ac"] = "This name is used by a default category.",

    ["ui.options_8696018d06"] = " d",

    ["ui.options_86bab9d866"] = " |cff00ff00(on)|r",

    ["ui.options_8767894725"] = "Groups together",

    ["ui.options_8811f150aa"] = "Enemy trinkets",

    ["ui.options_88c062bcae"] = "Enter a category name.",

    ["ui.options_8ba0377777"] = "Disenchant soulbound items",

    ["ui.options_8c13c02ee0"] = "Threat indicator",

    ["ui.options_8d81f9a069"] = "Default",

    ["ui.options_98d7deec1d"] = "Show test diminishing returns",

    ["ui.options_9a4b981d07"] = "Press once to hide selected elements; press again to show them.",

    ["ui.options_9b456fc919"] = "Change macros",

    ["ui.options_9edd165db2"] = "Horizontal groups",

    ["ui.options_9ef8b7f5c9"] = "Proc icon",

    ["ui.options_a0ec787cf6"] = "Warlock",

    ["ui.options_a45f302f55"] = "Chat visibility key",

    ["ui.options_a652aa1e39"] = "Create a category first",

    ["ui.options_a715e4b300"] = "in PvP",

    ["ui.options_a780bf0d28"] = "Horror",

    ["ui.options_a7c3a865fc"] = "Shaman",

    ["ui.options_a939f994e8"] = "50% duration",

    ["ui.options_aa79e26801"] = "|cffccccccnameplate_range.dll:|r |cffffcc00Checking...|r",

    ["ui.options_aaa0ad4b38"] = "Stealth stun",

    ["ui.options_ab787aae35"] = "Press once to hide the minimap; press again to show it.",

    ["ui.options_ae05bb46a5"] = "Resource indicators",

    ["ui.options_aedaf0b5c6"] = "By group",

    ["ui.options_b0b79f8658"] = "|cFFFFD700Note:|r Assign the same key to all visibility types to toggle them together.",

    ["ui.options_b37b0742c3"] = "Could not add the item to the category.",

    ["ui.options_b5a569460b"] = "Percentage",

    ["ui.options_b5ed0fd19b"] = "Random root",

    ["ui.options_befe4d1d0d"] = "Disenchant unbound items",

    ["ui.options_bf6379458c"] = "m",

    ["ui.options_c05431ad5a"] = "Show or hide all quick settings",

    ["ui.options_c06133658c"] = "Enter a valid item ID, link or name.",

    ["ui.options_c3f46b6a25"] = "Loot notifications",

    ["ui.options_c47561fc0e"] = "Separately",

    ["ui.options_c4eda24a32"] = "Toggle bag buttons with an assigned key.",

    ["ui.options_c54c1f3618"] = "Action bar visibility key",

    ["ui.options_c55f91575a"] = " players",

    ["ui.options_c5768690ce"] = "Ability settings for style: |cFFFFD700",

    ["ui.options_c690f9f1ef"] = "Hunter",

    ["ui.options_c90d5279c2"] = "Friend notifications",

    ["ui.options_c977ec91f0"] = "Press once to hide selected frames; press again to show them.",

    ["ui.options_cb7cb8d637"] = "Focus assignment",

    ["ui.options_ce7c59f91a"] = "No outline",

    ["ui.options_ce8bb52ac4"] = "Enable for this quality",

    ["ui.options_d04329afc1"] = "Attachment",

    ["ui.options_d128a802a7"] = "Epic",

    ["ui.options_d479075562"] = "Toggle selected frames with an assigned key.",

    ["ui.options_d4e6d35ce1"] = "Raid frame height",

    ["ui.options_d5b8baf712"] = "Raid frames",

    ["ui.options_d5dfa1dd70"] = "Channel for arena announcements. Adaptive by default.",

    ["ui.options_d7159dfedc"] = "Imported item on the left; replacement from equipment or bags of the same type on the right.",

    ["ui.options_d90ac7733f"] = "Replace items in /equip macros",

    ["ui.options_d93e04f383"] = "Mind control",

    ["ui.options_d94b5bdb98"] = "Top right",

    ["ui.options_db7a3d3a19"] = "Do not apply automatically",

    ["ui.options_dc3a407310"] = "Unattached",

    ["ui.options_dd71c42ff5"] = "Channel when outside a group, raid, arena or battleground.",

    ["ui.options_ddbc81acaf"] = "Paladin",

    ["ui.options_e3cfa5d003"] = "Show test diminishing returns |cff00ff00(on)|r",

    ["ui.options_e4e2658c7c"] = "No spells",

    ["ui.options_e5d1d25361"] = "Toggle the micromenu with an assigned key.",

    ["ui.options_e62f0aa5ce"] = "First",

    ["ui.options_e683954705"] = "<Retribution>",

    ["ui.options_e896dc91b2"] = "Toggle the minimap with an assigned key.",

    ["ui.options_eb3a227136"] = "Everywhere",

    ["ui.options_eb72c9bc90"] = "Level-up notification",

    ["ui.options_ec80e21f79"] = "Random stun",

    ["ui.options_f0b3349772"] = "on nameplates",

    ["ui.options_f0b5055d1a"] = "Visual proc tracking (Cheese)",

    ["ui.options_f35b81bdbf"] = "No changes.",

    ["ui.options_f613a40d8a"] = "Stun",

    ["ui.options_f6eaa84da9"] = "This item is already in the selected category.",

    ["ui.options_f80a0cc7d0"] = "Left to right",

    ["ui.options_f8c5b8ce30"] = "in a group of ",

    ["ui.options_f8eb0fd5b3"] = "Sort by:",

    ["ui.options_fa9cbea0d9"] = "Press once to hide the micromenu; press again to show it.",

    ["ui.options_fb33e71885"] = "Channel when in a raid outside battlegrounds and arenas.",

    ["ui.options_fd56cc99ca"] = "Do not change",

    ["ui.options_fdd56e3842"] = "The bag module will be disabled. Default WoW bags will return after reloading.",

    ["ui.options_fdf0d000b0"] = "Enable pulsing",

    ["ui.options_ffed32b809"] = "Selected style: |cFFFFD700",

    ["ui.options_ffff1c1b58"] = "for the first talent group",

    ["ui.reload_aeb62c69"] = "Choose the bar layout. Changing the type requires /reload.",

    ["ui.sarychui_e897e7a7"] = "Bag mode: default or SarychUI bags",

    ["ui.settings_unavailable_combat"] = "Settings are unavailable in combat.",

    ["ui.spell_alerts.alpha"] = "Alert opacity",

    ["ui.spell_alerts.show"] = "Show spell alerts",

    ["ui.talents.glyphs"] = "Glyphs",

    ["ui.talents.keep_item_icons"] = "Keep item icons unchanged",

    ["ui.talents.replace_glyph_icons"] = "Replace glyph icons",

    ["ui.talents.title"] = "Talents",

    ["ui.text_00cfa448"] = "Direction in which new debuffs are added.",

    ["ui.text_00fc77cd"] = "Icon during a proc",

    ["ui.text_063ea4a3"] = "Scale of the combined buff and debuff block.",

    ["ui.text_07cb6508"] = "Remove",

    ["ui.text_08460f9f"] = "Reset position",

    ["ui.text_0918b4ba"] = "Name",

    ["ui.text_09f49033"] = "Visibility control",

    ["ui.text_11383b2e"] = "Player frame scale. The pet follows this scale unless independent pet scaling is enabled.",

    ["ui.text_117a6f88"] = "Crowd control categories",

    ["ui.text_121c72af"] = "Delete category",

    ["ui.text_124a0743"] = "Save current settings as a preset",

    ["ui.text_14132bdc"] = "Auto: maximum group size",

    ["ui.text_156d0d90"] = "Show enemy trinkets",

    ["ui.text_16bc7fbe"] = "Features from newer versions",

    ["ui.text_17440b8e"] = "Enable keybind configuration",

    ["ui.text_175f108b"] = "Glow colors",

    ["ui.text_185072e4"] = "Debuff block vertical offset.",

    ["ui.text_1adeab51"] = "Quick bar",

    ["ui.text_1bd5830a"] = "Fade the entire arena frame and its indicators outside class ability range. Opacity is shared with group frames. If range cannot be checked, the frame stays unchanged.",

    ["ui.text_1d8bb213"] = "Enable visibility control",

    ["ui.text_1e01ce34"] = "New category",

    ["ui.text_1e18147a"] = "Loot rolls",

    ["ui.text_2245ae1f"] = "Hide rest border and icon",

    ["ui.text_227a2839"] = "Frame spacing",

    ["ui.text_24a8a936"] = "Buffs",

    ["ui.text_2597b987"] = "Cast bar position",

    ["ui.text_265c5bf7"] = "Composition",

    ["ui.text_2d6755b7"] = "Replace names with numbers",

    ["ui.text_2d9e9482"] = "Distance from the bottom screen edge to the chat window.",

    ["ui.text_2efabbc4"] = "Pet frame horizontal offset",

    ["ui.text_2f1167b2"] = "Leader icon",

    ["ui.text_339d1836"] = "Replace on arena frames",

    ["ui.text_357ccc3e"] = "Above",

    ["ui.text_362b0189"] = "Item category",

    ["ui.text_36552cd7"] = "Enable repositioning and scaling of character buffs and debuffs.",

    ["ui.text_369f5bdc"] = "Travel",

    ["ui.text_39fe3855"] = "Buff block horizontal offset.",

    ["ui.text_3b94034a"] = "One spacing value for buttons and gaps between bar rows.",

    ["ui.text_3c93accc"] = "Player position",

    ["ui.text_3d3de752"] = "Save bag and bank contents and show which character owns an item. Works with both bag styles.",

    ["ui.text_3fda5970"] = "Desaturate on cooldown",

    ["ui.text_41b082f8"] = "Macro mode",

    ["ui.text_43288cb5"] = "Debuff block horizontal offset.",

    ["ui.text_43d43b39"] = "Color settings for the internal frame layering system.",

    ["ui.text_443c49da"] = "Below",

    ["ui.text_46295980"] = "Show separate racial ability icons. Every Man for Himself follows the trinket setting.",

    ["ui.text_463fa48e"] = "Start pulsing, seconds",

    ["ui.text_46871c6e"] = "Place buffs and debuffs in one block or configure them separately.",

    ["ui.text_46d6ed48"] = "Hide leader icon",

    ["ui.text_47703f98"] = "Item",

    ["ui.text_480389bb"] = "Custom categories",

    ["ui.text_4891095d"] = "Delete the category and all its item assignments?",

    ["ui.text_4942ad78"] = "Debuffs",

    ["ui.text_4a86d52f"] = "Trinket",

    ["ui.text_4b15f9ab"] = "Raid-style party frames",

    ["ui.text_51274595"] = "Bar width",

    ["ui.text_539e8252"] = "Frames",

    ["ui.text_5490b592"] = "Group size",

    ["ui.text_58faff2e"] = "Quality rules",

    ["ui.text_59ed60d3"] = "Enabling the edge also shows the radial countdown.",

    ["ui.text_5c197234"] = "Distance from the left screen edge to the chat window.",

    ["ui.text_5ce3cbc6"] = "Original debuff colors",

    ["ui.text_5d38ac98"] = "Auto: talent tree",

    ["ui.text_64c22039"] = "Replace on nameplates",

    ["ui.text_68ffc289"] = "Direction in which new buffs are added.",

    ["ui.text_6b248c95"] = "Detect specialization",

    ["ui.text_6b3ef2cc"] = "Send a chat message only after your character successfully interrupts a cast.",

    ["ui.text_6b53aafe"] = "Action",

    ["ui.text_6bb9579d"] = "Cast interrupt announcement",

    ["ui.text_6ec5daf7"] = "Focus frame scale.",

    ["ui.text_71cc30ee"] = "Show on the left",

    ["ui.text_728bf07d"] = "Icon spacing",

    ["ui.text_72c0780f"] = "Appearance selection",

    ["ui.text_73237e89"] = "Cast bar text size",

    ["ui.text_7634f307"] = "Delete selected preset",

    ["ui.text_76f80fdd"] = "Hide the status border and rest icon on the player frame. Combat icons on the right remain unchanged.",

    ["ui.text_792dc3ff"] = "Update selected preset",

    ["ui.text_7991228e"] = "Smart disenchanting",

    ["ui.text_79fa573d"] = "Enabling takes effect immediately. Reload the UI to disable the module safely.",

    ["ui.text_7bd23f05"] = "Countdown display",

    ["ui.text_7d7cdfe6"] = "Scale of buffs and temporary weapon effects.",

    ["ui.text_7f680edb"] = "Buff block vertical offset.",

    ["ui.text_82a8a795"] = "Allow independent pet frame scaling",

    ["ui.text_854b2110"] = "Outline style",

    ["ui.text_8c4299ef"] = "Keybind mode",

    ["ui.text_8cb12044"] = "Diminishing returns",

    ["ui.text_8d859025"] = "Opacity outside ability range",

    ["ui.text_8f1fd093"] = "When abilities fit in one row, their icons match the trinket or racial icon size. Multiple rows use the normal sizes.",

    ["ui.text_8fa321b6"] = "Channel for interrupt messages. Adaptive: raid, party or /say according to group composition.",

    ["ui.text_93adcfb1"] = "Item quality",

    ["ui.text_971aaa97"] = "Allow scaling player, target and focus frames. The pet follows the player's scale unless independent pet scaling is enabled.",

    ["ui.text_977d7582"] = "Open cast bar settings.",

    ["ui.text_97cd3359"] = "Channel by location:",

    ["ui.text_9970f435"] = "Show the mover and position window for the pet frame.",

    ["ui.text_9a67d135"] = "Target frame scale.",

    ["ui.text_a1b68a8d"] = "Enter a unique name for the custom section.",

    ["ui.text_a45747bf"] = "Group frames",

    ["ui.text_a56dd277"] = "Show the mover for the combined aura block.",

    ["ui.text_a5c82c15"] = "Pass if the selected action is unavailable.",

    ["ui.text_a7a1a357"] = "Cast bar placement",

    ["ui.text_a7f24ee5"] = "Vertical offset of the combined aura block from the top right corner.",

    ["ui.text_a93804a3"] = "Distance between adjacent arena frames (saved separately for each style).",

    ["ui.text_a997b839"] = "Horizontal offset of the combined aura block from the top right corner.",

    ["ui.text_a9cd3794"] = "Channel",

    ["ui.text_afb43adf"] = "Interface style",

    ["ui.text_afcbea71"] = "Show the mover for the buff block.",

    ["ui.text_b03d525a"] = "Chat window size",

    ["ui.text_b0df4811"] = "Enemy abilities",

    ["ui.text_b101eb63"] = "Bar spacing",

    ["ui.text_b2f73031"] = "Automatic loot rolls",

    ["ui.text_b5c7e6df"] = "Radial countdown edge",

    ["ui.text_b6c9ee32"] = "Items in this list always go to the selected custom section. The New section has higher priority.",

    ["ui.text_b6ce1877"] = "Hide leader crowns and guide icons on player, target, focus and party frames.",

    ["ui.text_bc003cf9"] = "Chat window position",

    ["ui.text_be9ed157"] = "Show specialization",

    ["ui.text_c08220b0"] = "Racial ability",

    ["ui.text_c2a42dfa"] = "New preset name",

    ["ui.text_ca53b40d"] = "Rest mode",

    ["ui.text_cb5f2672"] = "Large icons in a single row",

    ["ui.text_d299e722"] = "Allow pet frame repositioning",

    ["ui.text_d6887791"] = "Spacing between buttons and bars",

    ["ui.text_d76a10ce"] = "Text color",

    ["ui.text_d9c756b1"] = "Presets",

    ["ui.text_db155dc0"] = "Cast bar height",

    ["ui.text_de7831eb"] = "Pet frame scale",

    ["ui.text_e159ce7c"] = "Activate automatically",

    ["ui.text_e1bbd340"] = "Direction in which new buffs and debuffs are added.",

    ["ui.text_e22a12d7"] = "Pet frame vertical offset",

    ["ui.text_e314385b"] = "Enable macro configuration",

    ["ui.text_e8e60d86"] = "Talent group",

    ["ui.text_ed7b24eb"] = "Loot management",

    ["ui.text_f3cc55ce"] = "Show on mouseover",

    ["ui.text_f5b5f122"] = "Show the mover for the debuff block.",

    ["ui.text_f7255d5f"] = "Character debuff scale.",

    ["ui.text_f7556aae"] = "Loot roll actions",

    ["ui.text_f8a147f1"] = "Icon placement",

    ["ui.text_f9374155"] = "Trinket placement",

    ["ui.text_faaa59ea"] = "Preset",

    ["ui.text_fbbfdb37"] = "Text size",

    ["ui.text_fc7f8c42"] = "Replace names with numbers in the default arena frames while in an arena.",

    ["ui.text_ffeaf14e"] = "Show trinket icons. For humans, this slot shows Every Man for Himself.",

    ["ui.texture"] = "Texture",

    ["ui.tinterface_pvpframe_pvp_arenapoints_icon_15_4_15_0a51d461"] = "|TInterface\\PVPFrame\\PVP-ArenaPoints-Icon:15.4:15.4:0:0|t Show estimated arena points",

    ["ui.tooltip.id_modifier_desc"] = "Show IDs only while {SUI_MODIFIER} is held",

    ["ui.wow_sarychui_reload_6d3b77c3"] = "Default WoW bags or SarychUI bags. Requires /reload.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.action_bars.offset_note"] = "0 is the default Blizzard position. Positive values raise the bars; negative values lower them.",

    ["ui.bags.category_number"] = "Category %d",

    ["ui.unit_frames.pet_frame"] = "Pet frame",

    ["ui.nameplates.distance_purpose"] = "Shows unit distance on default and ElvUI nameplates.\n\nRequires nameplate_range.dll; no distance text appears without it. DLL status is in System.\n\nConfigure the font, size, outline, shadow and offset in Modules -> Health Indicators -> Nameplate Distance.",

})

SarychUI.RegisterUIMap("enUS", {

    ["ui.transfer_profiles.save"] = "Save character",

    ["ui.transfer_profiles.title"] = "Saved action profiles",

    ["ui.transfer_profiles.help"] = "Saving updates this character's active spec. Switch specs and save again to add the other one. Profiles are shared by all characters on this account.",

    ["ui.transfer_profiles.empty"] = "No profiles yet. Click Save profile above.",

    ["ui.transfer_profiles.saved"] = "Saved profile %s: spec %d.",

    ["ui.transfer_profiles.spec"] = "Spec %d",

    ["ui.transfer_profiles.what"] = "What to apply",

    ["ui.transfer_profiles.macros"] = "Macros",

    ["ui.transfer_profiles.bindings"] = "Key bindings",

    ["ui.transfer_profiles.actions"] = "Action bar contents",

    ["ui.transfer_profiles.apply"] = "Apply",

    ["ui.transfer_profiles.delete"] = "Delete",

    ["ui.transfer_profiles.delete_confirm"] = "Delete saved profile %s and both of its specs?",

    ["ui.transfer_profiles.target"] = "Apply to current spec %d. Talents stay unchanged.",

    ["ui.transfer_profiles.other_class"] = "Action bars and talents from another class cannot be applied.",

    ["ui.transfer_profiles.combat"] = "Action profiles cannot be saved or applied in combat.",

    ["ui.transfer_profiles.vehicle"] = "Leave the vehicle or possession mode before saving a profile.",

    ["ui.transfer_profiles.unavailable"] = "Action profile storage is unavailable.",

    ["ui.transfer_profiles.missing_spec"] = "This spec has not been saved yet.",

    ["ui.transfer_profiles.invalid"] = "Cannot read this profile: its data is damaged or its version is unsupported.",

    ["ui.transfer_profiles.spec_changed"] = "Your active spec changed. Open the saved profile again.",

    ["ui.transfer_profiles.select_category"] = "Select what to apply.",

    ["ui.transfer_profiles.macros_help"] = "Restore account and character macros. If space is insufficient, replacement requires confirmation.",

    ["ui.transfer_profiles.bindings_help"] = "Replace this character's key bindings with the saved bindings.",

    ["ui.transfer_profiles.actions_help"] = "Restore spells, items and macros in the current spec's 120 native slots. Unknown spells are skipped and their slots cleared. Macros required by the bars are created or updated even with Macros unchecked. Bar appearance and position stay unchanged.",

})

SarychUI.RegisterUIMap("enUS", {

    ["ui.transfer_profiles.talents"] = "Talents",

    ["ui.transfer_profiles.talents_unavailable"] = "The talent module is not ready yet.",

    ["ui.transfer_profiles.talents_missing"] = "This save has no talents. Save the character again.",

    ["ui.transfer_profiles.talents_busy"] = "Wait for the talents to finish applying.",

    ["ui.transfer_profiles.talents_reset"] = "Reset your current talents at a trainer before applying this build. Other settings have not been applied.",

    ["ui.transfer_profiles.talents_points"] = "Not enough unspent talent points. Other settings have not been applied.",

    ["ui.transfer_profiles.talents_failed"] = "Could not confirm that the talents were applied. Check your build and try again.",

})





SarychUI.RegisterUIMap("enUS", {

    ["ui.options_11f75c40e1"] = "|cffff8800Warning:|r may add diagnostic messages to chat.",

    ["ui.options_4e476f60d3"] = "|cFFFFD700Note:|r enable at Sarych’s request to investigate errors and improve the addon.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.options_947c0bc344"] = "Fade-in and fade-out duration. Out of combat, the panel starts fading 3 seconds after health loss, resource use or leaving combat. Recovery does not extend visibility. Hidden on death in both modes.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.nameplate_api.integration"] = "Nameplate API",

    ["ui.nameplate_api.description"] = "Uses a ready Sarych API or AwesomeWotlk backend for unit identity and auras. Without one, standard client support remains available.",

    ["ui.nameplate_api.range_set"] = "Nameplate API enabled; nameplateDistance set to 42.",

    ["ui.nameplate_api.range_unavailable"] = "Nameplate API enabled. Its optional nameplateDistance CVar is unavailable.",

    ["ui.nameplate_api.not_detected"] = "|cffff4444No ready Sarych API or AwesomeWotlk backend detected.|r",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.nameplate_api.connected"] = "|cff00ff00Connected: %s|r",

    ["ui.nameplate_api.available_disabled"] = "|cffffcc00Available: %s. Integration is disabled.|r",

    ["ui.nameplate_api.control_hint"] = "For Warcraft Lab Control: enable Awesome. Other modules can be selected independently; then restart the game.",

})



-- Flexible nameplate settings and portrait resolution (2026-11-28).

SarychUI.RegisterUIMap("enUS", {

    ["ui.nameplates.flexible.title"] = "Advanced settings",

    ["ui.nameplates.flexible.placement"] = "Placement",

    ["ui.nameplates.flexible.stacking"] = "Stacking",

    ["ui.nameplates.flexible.movement"] = "Movement",

    ["ui.nameplates.flexible.visibility"] = "Visibility",

    ["ui.nameplates.flexible.clamping"] = "Screen edges",

    ["ui.nameplates.flexible.mouse"] = "Hover and clicks",

    ["ui.nameplates.flexible.reset_section"] = "Reset section",

    ["ui.nameplates.flexible.unavailable"] = "Some settings are unavailable in the installed client extension.",

    ["ui.nameplates.flexible.distance"] = "Display distance",

    ["ui.nameplates.flexible.placement_offset"] = "Vertical offset",

    ["ui.nameplates.flexible.stacking_mode"] = "Stacking mode",

    ["ui.nameplates.flexible.spacing_x"] = "Horizontal spacing",

    ["ui.nameplates.flexible.spacing_y"] = "Vertical spacing",

    ["ui.nameplates.flexible.raise_distance"] = "Maximum raise distance",

    ["ui.nameplates.flexible.pull_distance"] = "Maximum pull distance",

    ["ui.nameplates.flexible.hysteresis"] = "Pair separation speed",

    ["ui.nameplates.flexible.raise_speed"] = "Raise speed",

    ["ui.nameplates.flexible.lower_speed"] = "Lower speed",

    ["ui.nameplates.flexible.pull_speed"] = "Pull speed",

    ["ui.nameplates.flexible.inertia"] = "Motion responsiveness",

    ["ui.nameplates.flexible.occlusion_mode"] = "Apply obstacle visibility",

    ["ui.nameplates.flexible.occlusion_alpha"] = "Opacity behind obstacles",

    ["ui.nameplates.flexible.non_target_alpha"] = "Non-target opacity",

    ["ui.nameplates.flexible.alpha_speed"] = "Opacity transition speed",

    ["ui.nameplates.flexible.clamp_mode"] = "Keep within screen",

    ["ui.nameplates.flexible.clamp_vertical"] = "Top and bottom margin",

    ["ui.nameplates.flexible.clamp_horizontal"] = "Side margin",

    ["ui.nameplates.flexible.mouse_mode"] = "Hover mode",

    ["ui.nameplates.flexible.hitbox_anchor"] = "Click area anchor",

    ["ui.nameplates.flexible.enemy_height"] = "Enemy click area height",

    ["ui.nameplates.flexible.enemy_width"] = "Enemy click area width",

    ["ui.nameplates.flexible.friendly_height"] = "Friendly click area height",

    ["ui.nameplates.flexible.friendly_width"] = "Friendly click area width",

    ["ui.nameplates.flexible.overlap"] = "Overlap",

    ["ui.nameplates.flexible.stack_all"] = "Stack: all",

    ["ui.nameplates.flexible.stack_enemies"] = "Stack: enemies",

    ["ui.nameplates.flexible.stack_friends"] = "Stack: friendlies",

    ["ui.nameplates.flexible.smart_all"] = "Smart stack: all",

    ["ui.nameplates.flexible.smart_enemies"] = "Smart stack: enemies",

    ["ui.nameplates.flexible.smart_friends"] = "Smart stack: friendlies",

    ["ui.nameplates.flexible.mouse_default"] = "Default behavior",

    ["ui.nameplates.flexible.mouse_enemy_through"] = "Click through enemies",

    ["ui.nameplates.flexible.mouse_enemy_through_raise"] = "Through enemies, raise friendlies",

    ["ui.nameplates.flexible.mouse_enemy_through_combat"] = "Through enemies, raise friendlies in combat",

    ["ui.nameplates.flexible.mouse_friendly_through"] = "Click through friendlies",

    ["ui.nameplates.flexible.mouse_friendly_through_raise"] = "Through friendlies, raise enemies",

    ["ui.nameplates.flexible.mouse_friendly_through_combat"] = "Through friendlies, raise enemies in combat",

    ["ui.nameplates.flexible.mouse_raise"] = "Raise hovered nameplate",

    ["ui.nameplates.flexible.mouse_raise_combat"] = "Raise hovered nameplate in combat",

    ["ui.nameplates.flexible.disabled"] = "Disabled",

    ["ui.nameplates.flexible.clamp_all"] = "All nameplates, top only",

    ["ui.nameplates.flexible.clamp_bosses"] = "Bosses, top only",

    ["ui.nameplates.flexible.clamp_all_edges"] = "All nameplates, every edge",

    ["ui.nameplates.flexible.clamp_bosses_edges"] = "Bosses, every edge",

    ["ui.nameplates.flexible.top"] = "Top",

    ["ui.nameplates.flexible.center"] = "Center",

    ["ui.nameplates.flexible.bottom"] = "Bottom",

    ["ui.nameplates.flexible.always"] = "Always",

    ["ui.nameplates.flexible.out_of_combat"] = "Out of combat only",

    ["ui.nameplates.flexible.placement_help"] = "Vertical offset moves the nameplate relative to its normal anchor point.",

    ["ui.nameplates.flexible.stacking_help"] = "Stacking separates overlapping nameplates. Smart stacking allows a tighter layout when there is room below, so nameplates may rearrange more often.",

    ["ui.nameplates.flexible.hysteresis_help"] = "Pair separation speed: higher values release nameplates sooner after they move apart; lower values hold their relative positions longer.",

    ["ui.nameplates.flexible.inertia_help"] = "Higher responsiveness makes nameplates react sooner. Lower values make movement smoother and heavier.",

    ["ui.nameplates.flexible.occlusion_help"] = "Obstacles include walls and terrain. Positive opacity multiplies non-target opacity; a negative value caps opacity at its absolute value.",

    ["ui.nameplates.flexible.alpha_help"] = "Opacity transition speed: 1 changes opacity instantly.",

    ["ui.nameplates.flexible.mouse_help"] = "Raising brings the hovered nameplate above others. The current target keeps priority. Click-through lets you select objects behind a nameplate.",

    ["ui.nameplates.flexible.anchor_help"] = "The anchor determines where the click area height starts. Match it to the position of the health bar.",

    ["ui.unit_frames.portrait_resolution"] = "Change portrait resolution",

    ["ui.unit_frames.portrait_resolution_size"] = "Texture size",

    ["ui.unit_frames.portrait_resolution_enabled_desc"] = "Increases portrait texture resolution. Enabling sets 128 x 128; disabling restores the standard 64 x 64.",

    ["ui.native.extension_unavailable"] = "The client extension required by this setting is unavailable.",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.system.extended.title"] = "Extended mode",

    ["ui.system.extended.active"] = "Extended mode is active",

    ["ui.system.extended.standard"] = "Standard mode is active",

    ["ui.system.extended.active_help"] = "Additional game client features are in use.",

    ["ui.system.extended.available_help"] = "Client modification detected. Extended mode is available to enable.",

    ["ui.system.extended.unavailable_help"] = "Extended mode requires an additional client modification.",

    ["ui.system.extended.reload"] = "Changing this setting requires a UI reload.",

    ["ui.system.extended.description"] = "Extended mode: additional client features, Sarych API, AwesomeWotlk, nameplate API.",

})



SarychUI.RegisterUIMap("enUS", { ["ui.system.extended.performance"] = "Maximum performance" })





SarychUI.RegisterUIMap("enUS", { ["ui.common.go_to"] = "Go to" })





SarychUI.RegisterUIMap("enUS", { ["ui.system.extended.required_for"] = "Extended mode must be enabled for “%s”." })



SarychUI.RegisterUIMap("enUS", { ["ui.common.reset"] = "Reset" })

SarychUI.RegisterUIMap("enUS", { ["ui.nameplates.flexible.reset_confirm"] = "Reset the settings in “%s” to their defaults?" })



SarychUI.RegisterUIMap("enUS", { ["ui.nameplates.flexible.deep_settings"] = "In-depth settings" })





SarychUI.RegisterUIMap("enUS", {

    ["ui.floating_text.native.general"] = "Main",

    ["ui.floating_text.native.title"] = "Combat Text",

    ["ui.floating_text.native.target_damage"] = "Target Damage",

    ["ui.floating_text.native.target_effects"] = "Target Effects",

    ["ui.floating_text.native.periodic_damage"] = "Periodic Damage",

    ["ui.floating_text.native.other_effects"] = "Show for Other Players’ Targets",

    ["ui.floating_text.native.pet_damage"] = "Pet Damage",

    ["ui.floating_text.native.healing"] = "Healing",

    ["ui.floating_text.native.enabled"] = "Show My Floating Combat Text",

    ["ui.floating_text.native.misses"] = "Dodge, Parry and Miss",

    ["ui.floating_text.native.low_resources"] = "Low Mana and Health",

    ["ui.floating_text.native.reduction"] = "Damage Reduction",

    ["ui.floating_text.native.energy"] = "Energy Gains",

    ["ui.floating_text.native.reputation"] = "Reputation Changes",

    ["ui.floating_text.native.periodic_energy"] = "Periodic Energy Gains",

    ["ui.floating_text.native.reactives"] = "Reactive Abilities",

    ["ui.floating_text.native.honor"] = "Honor Gains",

    ["ui.floating_text.native.healers"] = "Friendly Healers",

    ["ui.floating_text.native.auras"] = "Auras",

    ["ui.floating_text.native.combat_state"] = "Combat State",

    ["ui.floating_text.native.combo"] = "Combo Points",

    ["ui.floating_text.native.mode"] = "Mode",

    ["ui.floating_text.native.up"] = "Scroll Up",

    ["ui.floating_text.native.down"] = "Scroll Down",

    ["ui.floating_text.native.arc"] = "Arc",

})



SarychUI.RegisterUIMap("enUS", { ["ui.arena.tab_binding_description"] = "Tab targets the nearest enemy player, ignoring pets." })





SarychUI.RegisterUIMap("enUS", {

    ["ui.floating_text.style.title"] = "Text style",

    ["ui.floating_text.style.design"] = "Number style",

    ["ui.floating_text.style.plane"] = "Draw order",

    ["ui.floating_text.style.stroke"] = "Outline style",

    ["ui.floating_text.style.classic"] = "Classic",

    ["ui.floating_text.style.midnight"] = "Midnight",

    ["ui.floating_text.style.legion"] = "Legion",

    ["ui.floating_text.style.under"] = "Under nameplates",

    ["ui.floating_text.style.above"] = "Above nameplates",

    ["ui.floating_text.style.feel"] = "Motion and size",

    ["ui.floating_text.style.size"] = "Size, %",

    ["ui.floating_text.style.speed"] = "Speed, %",

    ["ui.floating_text.style.spread"] = "Spread, %",

    ["ui.floating_text.style.gravity"] = "Gravity, %",

    ["ui.floating_text.style.crit"] = "Critical hit pop, %",

    ["ui.floating_text.style.rainbow"] = "Rainbow speed, /s",

    ["ui.floating_text.style.reset_confirm"] = "Reset text style settings to their defaults?",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.floating_text.style.color"] = "Color",

    ["ui.floating_text.style.prism"] = "Rainbow color",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.floating_text.style.deep_settings"] = "Advanced controls",

    ["ui.floating_text.style.grouping"] = "Digit grouping",

    ["ui.floating_text.style.comma"] = "Comma (1,234,567)",

    ["ui.floating_text.style.dot"] = "Period (1.234.567)",

})



SarychUI.RegisterUIMap("enUS", {

    ["ui.unit_outlines.title"] = "Unit Outlines",

    ["ui.unit_outlines.who"] = "Show on",

    ["ui.unit_outlines.target"] = "Target",

    ["ui.unit_outlines.self"] = "Yourself",

    ["ui.unit_outlines.hostile"] = "Enemy players",

    ["ui.unit_outlines.friendly"] = "Friendly players",

    ["ui.unit_outlines.width"] = "Thickness, px",

    ["ui.unit_outlines.scale"] = "Scale with resolution",

    ["ui.unit_outlines.strength"] = "Strength, %",

    ["ui.unit_outlines.side"] = "Outline side",

    ["ui.unit_outlines.outside"] = "Outside",

    ["ui.unit_outlines.inside"] = "Inside",

    ["ui.unit_outlines.both"] = "Both sides",

    ["ui.unit_outlines.reset_confirm"] = "Reset unit outline settings to their defaults?",

    ["ui.bags.split_space"] = "A free slot in a compatible bag is required to split a stack for trading.",

    ["ui.bags.split_wait"] = "Wait for the stack split to finish.",

    ["ui.bags.split_incomplete"] = "Could not return the split stack to the cursor. Check the items in your bags.",

    ["ui.aura_tracking.compact_single"] = "Keep a single effect compact",

    ["ui.arena.hide_team_counts"] = "Hide team player counts",

    ["ui.arena.team_counts_on_change"] = "Briefly show the count when the number of players changes",
    ["ui.arena.hide_team_counts_note"] = "Hides both teams’ player counters at the top of the screen.",

    ["ui.party_abilities.trinkets_inside_frame"] = "Show trinkets inside the frame",

})



SarychUI.RegisterUIMap("enUS", {
    ["ui.unit_frames.vehicle.pet_note"] = "In Blizzard vehicle mode, the small frame uses its original position and scale relative to the player. Your settings are preserved.",
    ["ui.unit_frames.vehicle.status"] = "Player frame and vehicles",
})


SarychUI.RegisterUIMap("enUS", {
    ["ui.unit_frames.vehicle.anchor_conflict"] = "PlayerFrame anchor conflict: disable frame movement in another addon and reload the UI.",
    ["ui.unit_frames.vehicle.frames_pending"] = "Waiting for Blizzard frames to load.",
    ["ui.unit_frames.vehicle.combat_pending"] = "Position change is waiting for combat to end.",
    ["ui.loot.quick_disenchant"] = "Quick disenchant",
    ["ui.loot.quick_disenchant_desc"] = "Hold the selected key and click Disenchant on a loot roll to skip confirmation.",
    ["ui.unit_frames.vehicle.invalid_request"] = "Position request rejected: check the coordinate settings.",
})
