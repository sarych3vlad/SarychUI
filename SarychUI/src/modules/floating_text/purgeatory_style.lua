

local PurgeatoryLocals = {
	["Alert defensive dispels"] = "Alert defensive dispels",
	["Alert failed dispels"] = "Alert failed dispels",
	["Alert interrupts"] = "Alert interrupts",
	["Alert offensive dispels"] = "Alert offensive dispels",
	["Alerts when a defensive dispel is successful"] = "Alerts when a defensive dispel is successful",
	["Alerts when a spell is successfully interrupted. Sometimes a spell will be announced as interrupted but it will not actually be due to server timing."] = "Alerts when a spell is successfully interrupted. Sometimes a spell will be announced as interrupted but it will not actually be due to server timing.",
	["Alerts when an offensive dispel is successful. Spell stealing is considered an offensive dispel."] = "Alerts when an offensive dispel is successful. Spell stealing is considered an offensive dispel.",
	["Allows you to disable the mod entirely while inside this zone type."] = "Allows you to disable the mod entirely while inside this zone type.",
	["Announcement location for dispels."] = "Announcement location for dispels.",
	["Announcement location for interrupts."] = "Announcement location for interrupts.",
	["Chat frame #%d"] = "Chat frame #%d",
	["Color"] = "Color",
	["Color to use for dispel announcements, only used if the output is local."] = "Color to use for dispel announcements, only used if the output is local.",
	["Color to use for interrupt announcements, only used if the output is local."] = "Color to use for interrupt announcements, only used if the output is local.",
	["Combat text"] = "Combat text",
	["Dispels"] = "Dispels",
	["Enable mod"] = "Enable mod",
	["Failed message"] = "Failed message",
	["General"] = "General",
	["Global"] = "Global",
	["Help"] = "Help",
	["Interrupts"] = "Interrupts",
	["Location"] = "Location",
	["Message"] = "Message",
	["Message to show when a dispel fails to remove anything."] = "Message to show when a dispel fails to remove anything.",
	["Message to show when a dispel is successful."] = "Message to show when a dispel is successful.",
	["Message to show when a spell is interrupted"] = "Message to show when a spell is interrupted",
	["Middle of screen"] = "Middle of screen",
	["Party"] = "Party",
	["Raid"] = "Raid",
	["Raid warning"] = "Raid warning",
	["Show icons in announcements"] = "Show icons in announcements",
	["Successful message"] = "Successful message",
	["The spell icon will be shown at the start of the announcement, only used if the output is local."] = "The spell icon will be shown at the start of the announcement, only used if the output is local.",
	["This only alerts for failed dispels if the parent type is enabled, it won't show defensive dispel failures if defensive dispels are disabled."] = "This only alerts for failed dispels if the parent type is enabled, it won't show defensive dispel failures if defensive dispels are disabled.",
	["You can set what kind of dispels and interrupts to monitor in the zone category to the left. Spell steals are considered offensive dispels.\n\nFor announcement messages you have access to a few variables:\n*target - Name of the person the announcement is targeted on\n*spell - The spell that was removed or interrupted\n*used - The spell that was used to either remove or interrupt"] = "You can set what kind of dispels and interrupts to monitor in the zone category to the left. Spell steals are considered offensive dispels.\n\nFor announcement messages you have access to a few variables:\n*target - Name of the person the announcement is targeted on\n*spell - The spell that was removed or interrupted\n*used - The spell that was used to either remove or interrupt",
	["Zones"] = "Zones",

	["zones"] = {
		["arena"] = "Arenas",
		["none"] = "Everywhere else",
		["party"] = "Party instances",
		["pvp"] = "Battlegrounds",
		["raid"] = "Raid instances",
	},
}

if GetLocale() == "ruRU" then
    PurgeatoryLocals["Alert defensive dispels"] = "Рассеивания с союзников"
    PurgeatoryLocals["Alert failed dispels"] = "Неудачные рассеивания"
    PurgeatoryLocals["Alert interrupts"] = "Прерывания заклинаний"
    PurgeatoryLocals["Alert offensive dispels"] = "Рассеивания с противников"
    PurgeatoryLocals["Chat frame #%d"] = "Окно чата №%d"
    PurgeatoryLocals["Color"] = "Цвет"
    PurgeatoryLocals["Combat text"] = "Боевой текст"
    PurgeatoryLocals["Dispels"] = "Рассеивания"
    PurgeatoryLocals["Enable mod"] = "Включить в этой зоне"
    PurgeatoryLocals["Failed message"] = "Сообщение при неудаче"
    PurgeatoryLocals["General"] = "Основное"
    PurgeatoryLocals["Global"] = "Все зоны"
    PurgeatoryLocals["Help"] = "Помощь"
    PurgeatoryLocals["Interrupts"] = "Прерывания"
    PurgeatoryLocals["Location"] = "Куда выводить"
    PurgeatoryLocals["Message"] = "Сообщение"
    PurgeatoryLocals["Middle of screen"] = "По центру экрана"
    PurgeatoryLocals["Party"] = "Группа"
    PurgeatoryLocals["Raid"] = "Рейд"
    PurgeatoryLocals["Raid warning"] = "Объявление рейду"
    PurgeatoryLocals["Show icons in announcements"] = "Показывать иконки заклинаний"
    PurgeatoryLocals["Successful message"] = "Сообщение об успехе"
    PurgeatoryLocals["Zones"] = "Зоны"
    PurgeatoryLocals["Message to show when a dispel fails to remove anything."] = "Сообщение при неудачном рассеивании."
    PurgeatoryLocals["Message to show when a dispel is successful."] = "Сообщение об успешном рассеивании."
    PurgeatoryLocals["Message to show when a spell is interrupted"] = "Сообщение при прерывании заклинания."
    PurgeatoryLocals["Color to use for dispel announcements, only used if the output is local."] = "Цвет локальных уведомлений о рассеивании."
    PurgeatoryLocals["Color to use for interrupt announcements, only used if the output is local."] = "Цвет локальных уведомлений о прерывании."
    PurgeatoryLocals["Announcement location for dispels."] = "Куда выводить сообщения о рассеиваниях."
    PurgeatoryLocals["Announcement location for interrupts."] = "Куда выводить сообщения о прерываниях."
    PurgeatoryLocals["The spell icon will be shown at the start of the announcement, only used if the output is local."] = "Иконка в начале сообщения. Только для локальных уведомлений."
    PurgeatoryLocals["Allows you to disable the mod entirely while inside this zone type."] = "Включить уведомления в зонах этого типа."
    PurgeatoryLocals["Alerts when a defensive dispel is successful"] = "Уведомлять об успешном рассеивании с союзника."
    PurgeatoryLocals["Alerts when an offensive dispel is successful. Spell stealing is considered an offensive dispel."] = "Уведомлять о рассеивании или похищении эффекта у противника."
    PurgeatoryLocals["This only alerts for failed dispels if the parent type is enabled, it won't show defensive dispel failures if defensive dispels are disabled."] = "Неудачи показываются только для включённых типов рассеивания."
    PurgeatoryLocals["Alerts when a spell is successfully interrupted. Sometimes a spell will be announced as interrupted but it will not actually be due to server timing."] = "Уведомлять об успешном прерывании по данным журнала боя."
    PurgeatoryLocals["Removed *spell (*target)"] = "Рассеяно: *spell (*target)"
    PurgeatoryLocals["FAILED *spell (*target)"] = "Не удалось рассеять: *spell (*target)"
    PurgeatoryLocals["Interrupted *spell (*target)"] = "Прервано: *spell (*target)"
    PurgeatoryLocals.zones = { arena = "Арены", none = "Открытый мир", party = "Подземелья", pvp = "Поля боя", raid = "Рейдовые подземелья" }
end

-- Adapted from embedded Purgeatory 3 by Mayen. The module owns profile and events.
local module = SarychUI.modules.floating_text
local Purgeatory = {}
module.PurgeatoryStyle = Purgeatory
local L = PurgeatoryLocals
local function Copy(value)
    if type(value) ~= "table" then return value end
    local result = {}; for k,v in pairs(value) do result[k]=Copy(v) end; return result
end
function Purgeatory:OnInitialize()
	self.defaults = self.defaults or {
		profile = {
			showIcon = true,
			dispelSuccessMsg = L["Removed *spell (*target)"] or "Removed *spell (*target)",
			dispelFailMsg = L["FAILED *spell (*target)"] or "FAILED *spell (*target)",
			dispelColor = {r = 1, g = 1, b = 1},
			dispelLocation = "1",
			interruptMsg = L["Interrupted *spell (*target)"] or "Interrupted *spell (*target)",
			interruptColor = {r = 1, g = 1, b = 1},
			interruptLocation = "1",
			zones = {
				["none"] = {},
				["party"] = {},
				["raid"] = {},
				["arena"] = {
					enabled = true,
					dispelOffensive = true,
					interrupt = true,
				},
				["pvp"] = {
					enabled = true,
					dispelOffensive = true,
					interrupt = true,
				},
			},
		},
	}


    local db = SarychUI.db.profile.modules.floating_text
    if not db.purgeatory then
        local old = PurgeatoryDB
        local key = UnitName("player") .. " - " .. GetRealmName()
        local selected = old and old.profileKeys and old.profileKeys[key] or "Default"
        db.purgeatory = Copy(old and old.profiles and old.profiles[selected] or self.defaults.profile)
    end
    local function Fill(to, from)
        for k,v in pairs(from) do
            if to[k]==nil then to[k]=Copy(v)
            elseif type(v)=="table" and type(to[k])=="table" then Fill(to[k],v) end
        end
    end
    Fill(db.purgeatory,self.defaults.profile)
    self.db=self.db or {}
    self.db.profile=db.purgeatory
    self.enabled=db.enabled and db.combatEventsEnabled and db.combatEventsStyle=="purgeatory"
end
function Purgeatory:Reload() self:OnInitialize() end
function Purgeatory:RefreshPosition()
    local x,y=module:CombatEventPosition(SarychUI.db.profile.modules.floating_text,"purgeatory")
    for _,key in ipairs({"alertFrame","testFrame"}) do
        local frame=self[key]
        if frame then
            frame:ClearAllPoints()
            frame:SetPoint("CENTER",UIParent,"CENTER",x,y)
        end
    end
end
function Purgeatory:Clear()
    if self.testFrame then self.testFrame:Hide() end
    if self.alertFrame then self.alertFrame:Hide() end
end
function Purgeatory:Test()
    self:OnInitialize()
    if self.testFrame then self.testFrame:Hide() end
    self:ToggleTest()
end
function Purgeatory:Handle(event, source, flags, destFlags, spellID, spellName, usedName, target)
    self:OnInitialize()
    if not self.enabled or not source then return end
    if source~=UnitGUID("player") and source~=UnitGUID("pet") and bit.band(flags or 0,1)==0 then return end
    local zone=self.db.profile.zones[select(2,IsInInstance()) or "none"]
    if not zone or not zone.enabled then return end
    local db=self.db.profile
    if event=="SPELL_INTERRUPT" then
        if zone.interrupt then self:SendMessage(db.interruptMsg,spellID,spellName,usedName,target,db.interruptLocation,db.interruptColor) end
    elseif event=="SPELL_DISPEL" or event=="SPELL_STOLEN" or event=="SPELL_DISPEL_FAILED" then
        local hostile=bit.band(destFlags or 0,64)~=0
        if not (hostile and zone.dispelOffensive or not hostile and zone.dispelDefensive) then return end
        local failed=event=="SPELL_DISPEL_FAILED"
        if failed and not zone.dispelFail then return end
        self:SendMessage(failed and db.dispelFailMsg or db.dispelSuccessMsg,spellID,spellName,usedName,target,db.dispelLocation,db.dispelColor)
    end
end
-- Strips server name
function Purgeatory:StripServer(text)
	local name, server = string.match(text, "(.-)%-(.*)$")
	if( not name and not server ) then
		return text
	end

	return name
end

-- Wrap the message with an icon if needed
function Purgeatory:WrapIcon(msg, spellID)
	if( not self.db.profile.showIcon or not spellID ) then
		return msg
	end

	local icon = select(3, GetSpellInfo(spellID))
	return icon and string.format("|T%s:0:0|t %s", icon, msg) or msg
end

function Purgeatory:FormatMessage(msg, spellName, usedSpellName, destName)
	-- Do special things to the message
	msg = string.gsub(msg, "%*target", function() return self:StripServer(destName or "") end)
	msg = string.gsub(msg, "%*spell", function() return spellName or "" end)
	msg = string.gsub(msg, "%*used", function() return usedSpellName or "" end)

	-- Strip out any () leftover from no name being given
	msg = string.trim(string.gsub(msg, "%(%)", ""))

    return msg
end

local chatFrames = {}
local _G = getfenv(0)
function Purgeatory:SendMessage(msg, spellID, spellName, usedSpellName, destName, dest, color)
	-- We're undergrouped, so redirect it to our fake alert frame
	if( dest == "rw" and GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0 ) then
		dest = "rwframe"
	-- We're grouped, in a raid and not leader or assist
	elseif( dest == "rw" and not IsRaidLeader() and not IsRaidOfficer() and GetNumRaidMembers() > 0 ) then
		dest = "party"
	end

    msg = self:FormatMessage(msg, spellName, usedSpellName, destName)

	-- Chat frame
	if( tonumber(dest) ) then
		chatFrames[dest] = chatFrames[dest] or _G["ChatFrame" .. dest] or DEFAULT_CHAT_FRAME
		chatFrames[dest]:AddMessage(string.format("|cff33ff99Purgeatory|r|cffffffff:|r %s", self:WrapIcon(msg, spellID)), color.r, color.g, color.b)
	-- Raid warning announcement to raid/party
	elseif( dest == "rw" ) then
		SendChatMessage(msg, "RAID_WARNING")
	-- Party chat
	elseif( dest == "raid" ) then
        SendChatMessage(msg, "RAID")
	elseif( dest == "party" ) then
		SendChatMessage(msg, "PARTY")
	-- Raid warning frame, will not send it out to the party
	elseif( dest == "rwframe" ) then
		if( not self.alertFrame ) then
			self.alertFrame = CreateFrame("MessageFrame", nil, UIParent)
			self.alertFrame:SetInsertMode("TOP")
			self.alertFrame:SetFrameStrata("HIGH")
			self.alertFrame:SetWidth(UIParent:GetWidth())
			self.alertFrame:SetHeight(60)
			self.alertFrame:SetFadeDuration(0.5)
			self.alertFrame:SetTimeVisible(2)
			self.alertFrame:SetFont((GameFontNormal:GetFont()), 20, "OUTLINE")
			self.alertFrame:SetPoint("CENTER", 0, 60)
		end

		self:RefreshPosition()
		self.alertFrame:Show()
		self.alertFrame:AddMessage(self:WrapIcon(msg, spellID), color.r, color.g, color.b)
	-- Combat text
	elseif( dest == "ct" ) then
		msg = self:WrapIcon(msg)

		if( IsAddOnLoaded("Blizzard_CombatText") ) then
			-- Haven't cached the movement function yet
			if( not COMBAT_TEXT_SCROLL_FUNCTION ) then
				CombatText_UpdateDisplayedMessages()
			end

			CombatText_AddMessage(msg, COMBAT_TEXT_SCROLL_FUNCTION, color.r, color.g, color.b)
		end
	end
end

-- Local preview only: a test never sends announcements to party or raid.
function Purgeatory:ToggleTest()
    if not self.enabled then return end
    if self.testFrame and self.testFrame:IsShown() then self.testFrame:Hide(); return end
    if not self.testFrame then
        local preview = CreateFrame("Frame", nil, UIParent)
        preview:SetSize(700, 110)
        preview:SetPoint("TOP", UIParent, "TOP", 0, -180)
        preview:SetFrameStrata("DIALOG")
        preview.lines = {}
        for i = 1, 3 do
            local line = preview:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            line:SetPoint("TOP", 0, -(i - 1) * 32)
            line:SetWidth(700)
            preview.lines[i] = line
        end
        self.testFrame = preview
    end
    local spell = GetSpellInfo(118) or "Превращение"
    local used = GetSpellInfo(2139) or "Антимагия"
    local target = UnitName("player") or "Игрок"
    local db = self.db.profile
    for i, entry in ipairs({ {db.dispelSuccessMsg, db.dispelColor},
        {db.dispelFailMsg, db.dispelColor}, {db.interruptMsg, db.interruptColor} }) do
        local line = self.testFrame.lines[i]
        line:SetText(self:WrapIcon(self:FormatMessage(entry[1], spell, used, target), 118))
        line:SetTextColor(entry[2].r, entry[2].g, entry[2].b)
    end
    self:RefreshPosition()
    self.testFrame:Show()
end

local L = PurgeatoryLocals
local options

local announceDest = {["ct"] = L["Combat text"], ["party"] = L["Party"], ["raid"] = L["Raid"], ["rw"] = L["Raid warning"], ["rwframe"] = L["Middle of screen"], ["1"] = string.format(L["Chat frame #%d"], 1), ["2"] = string.format(L["Chat frame #%d"], 2), ["3"] = string.format(L["Chat frame #%d"], 3), ["4"] = string.format(L["Chat frame #%d"], 4), ["5"] = string.format(L["Chat frame #%d"], 5), ["6"] = string.format(L["Chat frame #%d"], 6), ["7"] = string.format(L["Chat frame #%d"], 7)}

-- General option
local function loadOptions()
	options = {
		type = "group",
		name = "Purgeatory",
		args = {},
	}


	options.args.general = {
		order = 0,
		type = "group",
		name = L["General"],
		set = function(info, ...)
			local config = Purgeatory.db.profile[info[#(info)]]
			if( type(config) == "table" ) then
				local r, g, b = select(1, ...)
				config.r = r
				config.g = g
				config.b = b
				return
			end

			Purgeatory.db.profile[info[#(info)]] = select(1, ...)
		end,
		get = function(info)
			local config = Purgeatory.db.profile[info[#(info)]]
			if( type(config) == "table" ) then
				return config.r, config.g, config.b
			end

			return config
		end,
		args = {
			general = {
				order = 2,
				type = "group",
				inline = true,
				name = L["General"],
				args = {
					showIcon = {
						order = 1,
						type = "toggle",
						name = L["Show icons in announcements"],
						desc = L["The spell icon will be shown at the start of the announcement, only used if the output is local."],
						width = "double",
					},
				},
			},
			dispel = {
				order = 3,
				type = "group",
				inline = true,
				name = L["Dispels"],
				args = {
					dispelSuccessMsg = {
						order = 3,
						type = "input",
						name = L["Successful message"],
						desc = L["Message to show when a dispel is successful."],
						width = "full",
					},
					dispelFailMsg = {
						order = 4,
						type = "input",
						name = L["Failed message"],
						desc = L["Message to show when a dispel fails to remove anything."],
						width = "full",
					},
					dispelColor = {
						order = 5,
						type = "color",
						name = L["Color"],
						desc = L["Color to use for dispel announcements, only used if the output is local."],
					},
					dispelLocation = {
						order = 6,
						type = "select",
						name = L["Location"],
						desc = L["Announcement location for dispels."],
						values = announceDest,
					},
				},
			},
			interrupt = {
				order = 4,
				type = "group",
				inline = true,
				name = L["Interrupts"],
				args = {
					interruptMsg = {
						order = 8,
						type = "input",
						name = L["Message"],
						desc = L["Message to show when a spell is interrupted"],
						width = "full",
					},
					interruptColor = {
						order = 9,
						type = "color",
						name = L["Color"],
						desc = L["Color to use for interrupt announcements, only used if the output is local."],
					},
					interruptLocation = {
						order = 10,
						type = "select",
						name = L["Location"],
						desc = L["Announcement location for interrupts."],
						values = announceDest,
					},
				},
			},
		},
	}


	local globalSettings = {}
	local zoneList = {"none", "party", "pvp", "raid", "arena"}
	local function loadZoneSettings(zoneType)
		local zoneGroup = {
			order = ({global=0, none=1, party=2, raid=3, pvp=4, arena=5})[zoneType],
			type = "group",
			name = L.zones[zoneType] or L["Global"],
			set = function(info, value)
				local zone = zoneType
				local key = info[#(info)]
				if( zone == "global" ) then
					globalSettings[key] = value

					for _, zoneType in pairs(zoneList) do
						Purgeatory.db.profile.zones[zoneType][key] = value
					end
				else
					Purgeatory.db.profile.zones[zone][key] = value
				end

				-- Might need to be enabled
				Purgeatory:Reload()
                if key == "enabled" and SarychUI.OptionsCore then
                    SarychUI.OptionsCore:ScheduleSmartRefresh(true)
                end
			end,
			get = function(info)
				local zone = zoneType
				local key = info[#(info)]
				if( zone == "global" ) then
					for _, zoneType in ipairs(zoneList) do
                        if not Purgeatory.db.profile.zones[zoneType][key] then return false end
                    end
                    return true
				end

				return Purgeatory.db.profile.zones[zone][key]
			end,
			args = {
				enabled = {
					order = 1,
					type = "toggle",
					name = L["Enable mod"],
					desc = L["Allows you to disable the mod entirely while inside this zone type."],
				},
				dispel = {
					order = 2,
					type = "header",
					name = L["Dispels"],
				},
				dispelFail = {
					order = 3,
					type = "toggle",
					name = L["Alert failed dispels"],
					desc = L["This only alerts for failed dispels if the parent type is enabled, it won't show defensive dispel failures if defensive dispels are disabled."],
				},
				sep = {
					order = 3.5,
					type = "description",
					name = "",
				},
				dispelOffensive = {
					order = 4,
					type = "toggle",
					name = L["Alert offensive dispels"],
					desc = L["Alerts when an offensive dispel is successful. Spell stealing is considered an offensive dispel."],
				},
				dispelDefensive = {
					order = 5,
					type = "toggle",
					name = L["Alert defensive dispels"],
					desc = L["Alerts when a defensive dispel is successful"],
				},
				interruptHeader = {
					order = 6,
					type = "header",
					name = L["Interrupts"],
				},
				interrupt = {
					order = 7,
					type = "toggle",
					name = L["Alert interrupts"],
					desc = L["Alerts when a spell is successfully interrupted. Sometimes a spell will be announced as interrupted but it will not actually be due to server timing."],
				},
			},
		}
        local controls = zoneGroup.args
        local function ZoneDisabled()
            if zoneType == "global" then
                for _, name in ipairs(zoneList) do
                    if not Purgeatory.db.profile.zones[name].enabled then return true end
                end
                return false
            end
            return not Purgeatory.db.profile.zones[zoneType].enabled
        end
        local enabled = controls.enabled
        controls.enabled = nil
        zoneGroup.suiBodyDisabled = ZoneDisabled
        zoneGroup.args = {
            enabled = enabled,
            settings = { type = "group", name = "", inline = true,
                order = 1, args = controls },
        }
        return zoneGroup
	end

	options.args.zones = {
		order = 2,
		type = "group",
		name = L["Zones"],
        childGroups = "tab",
        suiAlign = "flush",
		args = {
			global = loadZoneSettings("global"),
			none = loadZoneSettings("none"),
			arena = loadZoneSettings("arena"),
			pvp = loadZoneSettings("pvp"),
			party = loadZoneSettings("party"),
			raid = loadZoneSettings("raid"),
		},
	}

    for _, block in ipairs({options.args.general.args.dispel, options.args.general.args.interrupt}) do
        for _, option in pairs(block.args) do
            if option.type == "input" then
                option.desc = (option.desc or "") .. "\n*target — " .. (GetLocale() == "ruRU" and "цель; *spell — заклинание; *used — использованная способность." or "target; *spell — spell; *used — ability used.")
            end
        end
    end
end

function module:GetPurgeatoryOptions()
    Purgeatory:OnInitialize()
    loadOptions()
    -- Bind inherited handlers explicitly for the native options renderer.
    local function Bind(node,get,set)
        get,set=node.get or get,node.set or set
        if node.args then for _,child in pairs(node.args) do Bind(child,get,set) end
        else node.get=node.get or get; node.set=node.set or set end
    end
    Bind(options)
    options.childGroups="tab"
    return options
end
