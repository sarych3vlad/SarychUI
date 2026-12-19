---
-- /@ loot toast; // s0h2x, pretty_wow @/

local select = select;
local unpack = unpack;
local next = next;
local pairs = pairs;
local ipairs = ipairs;
local tonumber = tonumber;
local tostring = tostring;
local format = string.format;
local match = string.match;
local gsub = string.gsub;
local sub = string.sub;
local tRemove = table.remove;
local tInsert = table.insert;
local tWipe = table.wipe;

local private = select(2,...);
local config = private.config;
local mixin = private.Mixin;

-- /* config */
local scale = config.scale;
local offset_x = config.offset_x;
local point_x = config.point_x;
local point_y = config.point_y;
local ignlevel = config.ignore_level;
local uptime = config.time;
local looting = config.looting;
local creating = config.creating;
local rolling =	config.rolling;
local currency_loot = config.money;
local recipes_learned = config.recipes;
local honor_award = config.honor;
local quality_low = config.low_level;
local quality_max = config.max_level;
local castbar_offset = config.castbar_offset;

local LOOTALERT_NUM_BUTTONS = config.numbuttons;

local function IsPlayerCastbarVisible()
    local module = SarychUI and SarychUI.modules and SarychUI.modules.castbar
    local bar
    if module and module.GetStyleFrame then
        bar = module:GetStyleFrame("player")
    else
        bar = CastingBarFrame
    end
    return bar and bar:IsVisible() and true or false
end

-- Смещение по Y при показе кастбара: из SarychUI (вкладка Аддоны) или из config по умолчанию
local function GetCastbarOffsetY()
	local a = SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons and SarychUI.db.profile.addons.pretty_lootalert
	if a then
		if a.castbarOffsetEnabled == false then
			return 0
		end
		local v = a.castbarOffsetY
		if v ~= nil then
			return v
		end
	end
	return castbar_offset
end

local function GetCastbarOffsetX()
    local a = SarychUI and SarychUI.db and SarychUI.db.profile.addons and SarychUI.db.profile.addons.pretty_lootalert
    if not a or a.castbarOffsetEnabled == false then return 0 end
    return tonumber(a.castbarOffsetX) or 0
end

-- /* api's */
local UnitName = UnitName;
local UnitLevel = UnitLevel;
local UnitFactionGroup = UnitFactionGroup;
local PlaySoundFile = PlaySoundFile;
local GetSpellInfo = GetSpellInfo;
local GetItemInfo = GetItemInfo;
local GetBattlefieldScore = GetBattlefieldScore;
local GetNumBattlefieldScores = GetNumBattlefieldScores;
local GetBattlefieldWinner = GetBattlefieldWinner;
local GetMoneyString = GetMoneyString;
local GameTooltip = GameTooltip;
local playerFaction = UnitFactionGroup("player");
local playerWinner = PLAYER_FACTION_GROUP[playerFaction];
local playerName = UnitName("player");
local GetAmountBattlefieldBonus = private.GetAmountBattlefieldBonus;

-- Global enabled state
pretty_lootalertEnabled = pretty_lootalertEnabled or true;

-- Function to check if addon is enabled
local function IsEnabled()
	if pretty_lootalertEnabled == false then return false end
	if SarychUI and SarychUI.db and SarychUI.db.profile and SarychUI.db.profile.addons and SarychUI.db.profile.addons.pretty_lootalert then
		return SarychUI.db.profile.addons.pretty_lootalert.enabled ~= false;
	end
	return pretty_lootalertEnabled;
end

-- /* assets */
local assets = [[Interface\AddOns\SarychUI\media\components\extensions\loot_management\alerts\assets\]];
local picn = assets.."UI-TradeSkill-Circle";
local SOUNDKIT = {
	UI_EPICLOOT_TOAST = assets.."ui_epicloot_toast_01.ogg",
	UI_GARRISON_FOLLOWER_LEARN_TRAIT = assets.."ui_garrison_follower_trait_learned_02.ogg",
	UI_LEGENDARY_LOOT_TOAST = assets.."ui_legendary_item_toast.ogg",
	UI_RAID_LOOT_TOAST_LESSER_ITEM_WON = assets.."ui_loot_toast_lesser_item_won_01.ogg",
};

-- /* consts */
local LE_ITEM_QUALITY_COMMON = 1;
local LE_ITEM_QUALITY_EPIC = 4;
local LE_ITEM_QUALITY_HEIRLOOM = 7;
local LE_ITEM_QUALITY_LEGENDARY = 5;
local LE_ITEM_QUALITY_RARE = 3;
local LE_ITEM_QUALITY_UNCOMMON = 2;
local LE_ITEM_QUALITY_ARTIFACT = 6;

local LOOT_ROLL_TYPE_NEED = 1;
local LOOT_ROLL_TYPE_GREED = 2;
local LOOT_ROLL_TYPE_DISENCHANT = 3;

local LOOT_BORDER_BY_QUALITY = {
	[LE_ITEM_QUALITY_UNCOMMON] = {0.34082, 0.397461, 0.53125, 0.644531},
	[LE_ITEM_QUALITY_RARE] = {0.272461, 0.329102, 0.785156, 0.898438},
	[LE_ITEM_QUALITY_EPIC] = {0.34082, 0.397461, 0.882812, 0.996094},
	[LE_ITEM_QUALITY_LEGENDARY] = {0.34082, 0.397461, 0.765625, 0.878906},
	[LE_ITEM_QUALITY_HEIRLOOM] = {0.34082, 0.397461, 0.648438, 0.761719},
	[LE_ITEM_QUALITY_ARTIFACT] = {0.272461, 0.329102, 0.667969, 0.78125},
};
local HONOR_BACKGROUND_TCOORDS = {
	["Alliance"] = {277, 113, 0.001953, 0.542969, 0.460938, 0.902344},
	["Horde"] = {281, 115, 0.001953, 0.550781, 0.003906, 0.453125},
};
local SUB_COORDS = HONOR_BACKGROUND_TCOORDS[playerFaction];
local HONOR_BADGE = {SUB_COORDS[3], SUB_COORDS[4], SUB_COORDS[5], SUB_COORDS[6]};

local PROFESSION_ICON_TCOORDS = {
	[TOAST_PROFESSION_ENCHANTING]		= {0, 0.25, 0, 0.25},
	[TOAST_PROFESSION_ALCHEMY]		= {0.25, 0.49609375, 0, 0.25},
	[TOAST_PROFESSION_BLACKSMITHING]		= {0.49609375, 0.7421875, 0, 0.25},
	[TOAST_PROFESSION_COOKING]		= {0.7421875, 0.98828125, 0, 0.25},
	[TOAST_PROFESSION_ENGINEERING]		= {0, 0.25, 0.25, 0.5},
	[TOAST_PROFESSION_FIRST_AID]	 	= {0.25, 0.49609375, 0.25, 0.5},
	[TOAST_PROFESSION_FISHING]		= {0.49609375, 0.7421875, 0.25, 0.5},
	[TOAST_PROFESSION_TAILORING]		= {0.7421875, 0.98828125, 0.25, 0.5},
	[TOAST_PROFESSION_INSCRIPTION]		= {0, 0.25, 0.5, 0.75},
	[TOAST_PROFESSION_JEWELCRAFTING]	= {0.25, .5, 0.5, .75},
	[TOAST_PROFESSION_LEATHERWORKING]		= {0.5, 0.73828125, 0.5, .75},
	-- [TOAST_PROFESSION_MINING]	= {0.7421875, 0.98828125, 0.5, 0.75},
};

-- /* patterns */
-- Check stacks first: a single %s can also consume the quantity suffix.
local receipts = {}
local function AddReceipt(template, source, label)
	local parse = private.ItemMessagePattern(template)
	if parse then receipts[#receipts+1] = { parse=parse, source=source, label=label } end
end
if looting then
	AddReceipt(LOOT_ITEM_SELF_MULTIPLE, "loot", YOU_RECEIVED_LABEL)
	AddReceipt(LOOT_ITEM_PUSHED_SELF_MULTIPLE, "push", YOU_RECEIVED_LABEL)
	AddReceipt(ERR_QUEST_REWARD_ITEM_MULT_IS, "reward", YOU_RECEIVED_LABEL)
	AddReceipt(LOOT_ITEM_SELF, "loot", YOU_RECEIVED_LABEL)
	AddReceipt(LOOT_ITEM_PUSHED_SELF, "push", YOU_RECEIVED_LABEL)
	AddReceipt(ERR_QUEST_REWARD_ITEM_S, "reward", YOU_RECEIVED_LABEL)
	if ERR_RECEIVE_ITEM_S ~= ERR_QUEST_REWARD_ITEM_S then
		AddReceipt(ERR_RECEIVE_ITEM_S, "reward", YOU_RECEIVED_LABEL)
	end
end
if creating then
	AddReceipt(LOOT_ITEM_CREATED_SELF_MULTIPLE, "craft", YOU_CREATED_LABEL)
	AddReceipt(LOOT_ITEM_CREATED_SELF, "craft", YOU_CREATED_LABEL)
end

local PATTERN_LEARN = ERR_LEARN_RECIPE_S:gsub("%%s", "(.+)");
local PATTERN_LOOT_MONEY = YOU_LOOT_MONEY:gsub("%%s", "(.*)");
local GOLD = GOLD_AMOUNT:gsub("%%d", "(%%d+)");
local SILVER = SILVER_AMOUNT:gsub("%%d", "(%%d+)");
local COPPER = COPPER_AMOUNT:gsub("%%d", "(%%d+)");

local expectations_list = {};
local patterns = {
	won = {
		[LOOT_ROLL_TYPE_NEED] = LOOT_ROLL_YOU_WON_NO_SPAM_NEED,
		[LOOT_ROLL_TYPE_GREED] = LOOT_ROLL_YOU_WON_NO_SPAM_GREED,
		[LOOT_ROLL_TYPE_DISENCHANT] = LOOT_ROLL_YOU_WON_NO_SPAM_DE,
	},
	rolled = {
		[LOOT_ROLL_TYPE_NEED] = LOOT_ROLL_ROLLED_NEED,
		[LOOT_ROLL_TYPE_GREED] = LOOT_ROLL_ROLLED_GREED,
		[LOOT_ROLL_TYPE_DISENCHANT] = LOOT_ROLL_ROLLED_DE,
	},
};

local prefix_table = {
	[TOAST_PROFESSION_ALCHEMY] = {ITEM_TYPE_RECIPE},
	[TOAST_PROFESSION_BLACKSMITHING] = {ITEM_TYPE_PLANS},
	[TOAST_PROFESSION_ENCHANTING] = {ITEM_TYPE_FORMULA},
	[TOAST_PROFESSION_ENGINEERING] = {ITEM_TYPE_SCHEMATIC},
	[TOAST_PROFESSION_INSCRIPTION] = {ITEM_TYPE_TECHNIQUE},
	[TOAST_PROFESSION_JEWELCRAFTING] = {ITEM_TYPE_DESIGN},
	[TOAST_PROFESSION_LEATHERWORKING] = {ITEM_TYPE_PATTERN},
	[TOAST_PROFESSION_TAILORING] = {ITEM_TYPE_PATTERN},
	[TOAST_PROFESSION_COOKING] = {ITEM_TYPE_RECIPE},
	[TOAST_PROFESSION_FIRST_AID] = {ITEM_TYPE_MANUAL},--[[ITEM_TYPE_FORMULA]]
	-- [TOAST_PROFESSION_FISHING] = {},
};

-- /* tables */
local LootAlertFrameMixIn = {};
LootAlertFrameMixIn.alertQueue = {};
LootAlertFrameMixIn.alertButton = {};

function LootAlertFrameMixIn:AddAlert(name, link, quality, texture, count, ignore, label, toast, rollType, rollLink, tip, money, subType)
	if not ignore then
		if UnitLevel("player") < 80 then
			if quality < quality_low then
				return;
			end
		else
			if quality < quality_max then
				return;
			end
		end
	end

	tInsert(self.alertQueue,{
		name 		= name,
		link 		= link,
		quality 	= quality,
		texture 	= texture,
		count 		= count,
		label 		= label,
		toast 		= toast,
		rollType 	= rollType,
		rollLink 	= rollLink,
		tip 		= tip,
		money		= money,
		subType 	= subType
	});
end

-- Some rewards are reported both as personal loot and as a quest/UI message.
-- Pair distinct notifications one-for-one, never suppress repeated loot lines.
local recent, pending = {}, {}
function LootAlertFrameMixIn:ClearReceipts()
	tWipe(recent)
	tWipe(pending)
	tWipe(expectations_list)
end

local function AlreadyAnnounced(link, count, source)
	local now = GetTime()
	local key = link:match("|H(item:[^|]+)") or link
	for i = #recent, 1, -1 do
		local prior = recent[i]
		if now - prior.time > 1 then
			tRemove(recent, i)
		elseif prior.key == key and prior.count == count and not prior.seen[source] then
			prior.seen[source] = true
			return true
		end
	end
	recent[#recent+1] = {time=now, key=key, count=count, seen={[source]=true}}
	return false
end

local function QueueItem(item, count, label, rollType, roll, fallback)
	local name, link, quality, iLevel, _, itemType, subType, _, _, texture = GetItemInfo(item)
	if not (name and link and quality and texture) then
		if not fallback then return false end
		-- The server link still has the display name even if the cache stays cold.
		name = item:match("|h%[(.-)%]|h")
		if not name then return end
		link, quality = item, quality or LE_ITEM_QUALITY_COMMON
		texture = texture or (GetItemIcon and GetItemIcon(tonumber(item:match("item:(%d+)")))) or "Interface\\Icons\\INV_Misc_QuestionMark"
	end
	local toast
	local legendary	  = quality == LE_ITEM_QUALITY_LEGENDARY;
	local average	  = quality >= LE_ITEM_QUALITY_UNCOMMON and not legendary;
	local common	  = quality <= LE_ITEM_QUALITY_COMMON;
	local heroic	  = (iLevel or 0) >= 271 and not legendary;
	local pets		  = subType and (subType == PET or subType == PETS);
	local mounts	  = subType and (subType == ITEM_TYPE_MOUNT or subType == ITEM_TYPE_MOUNTS);

	if average then toast = "defaulttoast"; end
	if common then toast = "commontoast"; end
	if heroic then toast = "heroictoast"; end

	if legendary then
		label = LEGENDARY_ITEM_LOOT_LABEL;
		toast = "legendarytoast";
	end
	if pets then
		toast = "pettoast";
	elseif mounts then
		toast = "mounttoast";
	end

	if config.filter then
		for _, ignored in ipairs(config.filter_type) do
			if tostring(itemType) == tostring(ignored) then
				return;
			end
		end
	end

	LootAlertFrameMixIn:AddAlert(name, link, quality, texture, count, ignlevel, label, toast, rollType, roll)
end

local function AnnounceItem(link, count, label, source, rollType, roll)
	count = tonumber(count) or 1
	if AlreadyAnnounced(link, count, source) then return end
	count = count > 1 and count or nil
	if QueueItem(link, count, label, rollType, roll) == false then
		pending[#pending+1] = {link=link, count=count, label=label, rollType=rollType, roll=roll, retries=5}
	end
end

-- Retry only uncached items on the existing toast queue tick.
local function RetryItems()
	local i = 1
	while i <= #pending do
		local item = pending[i]
		item.retries = item.retries - 1
		if QueueItem(item.link, item.count, item.label, item.rollType, item.roll, item.retries == 0) == false then
			i = i + 1
		else
			tRemove(pending, i)
		end
	end
end

function LootAlertFrameMixIn:CreateAlert()
	if #pending > 0 then RetryItems() end
	if #self.alertQueue > 0 then
		for i=1, LOOTALERT_NUM_BUTTONS do
			local button = self.alertButton[i];
			if button and not button:IsShown() then
				local data = tRemove(self.alertQueue, 1);
				button.data = data;
				return button;
			end
		end
	end
	return nil;
end

local previewButtons = {}

local function AnchorButtons(buttons, count, preview)
	-- Reserve the artwork outside the 276x96 template (legendary, recipe, PvP).
	local left, right, top, bottom = 25, 18, 12, 16
	local first, previous
	local rise = 0
	for i = 1, count do
		local button = buttons[i]
		button:ClearAllPoints()
		if button:IsShown() then
			if button.data and button.data.toast == "recipetoast" then
				-- The recipe glow is 400x171.
				left, right, top, bottom = 62, 62, 38, 38
			end
			if previous then
				button:SetClampedToScreen(false)
				button:SetPoint("BOTTOM", previous, "TOP", 0, -offset_x)
				rise = rise + previous:GetHeight() - offset_x
			else
				first = button
			end
			previous = button
		end
	end
	if not first then return end

	-- Clamp the whole stack through its bottom button, including fading rows
	-- until OnHide. Clamping each row separately would pile them up at the top.
	first:SetClampRectInsets(-left, right, rise + top, -bottom)
	first:SetClampedToScreen(true)
	local x, y = point_x, point_y
	if preview or IsPlayerCastbarVisible() then
		x, y = x + GetCastbarOffsetX(), y + GetCastbarOffsetY()
	end
	if DungeonCompletionAlertFrame1:IsShown() then
		first:SetPoint("BOTTOM", DungeonCompletionAlertFrame1, "TOP", x, y)
	else
		first:SetPoint("CENTER", DungeonCompletionAlertFrame1, "CENTER", x, y)
	end
end

function LootAlertFrameMixIn:AdjustAnchors()
	AnchorButtons(self.alertButton, LOOTALERT_NUM_BUTTONS, false)
	if previewButtons[1] and previewButtons[1]:IsShown() then
		AnchorButtons(previewButtons, #previewButtons, true)
	end
end

function LootAlertFrameMixIn:IsPreviewActive()
	return previewButtons[1] and previewButtons[1]:IsShown() or false
end

function LootAlertFrameMixIn:SetPreview(enabled)
	if not enabled then
		for _, button in ipairs(previewButtons) do button:Hide() end
		return
	end
	if not IsEnabled() or self:IsPreviewActive() then return end
	for i = 1, 2 do
		local button = previewButtons[i]
		if not button then
			button = CreateFrame("Button", "SarychUILootPreview"..i, UIParent, "LootAlertButtonTemplate")
			button:EnableMouse(false)
			button:SetScale(scale)
			button:SetFrameStrata("FULLSCREEN")
			previewButtons[i] = button
		end
		local data = SarychUI.LootRollPreview:GetSampleItem(i)
		data.label, data.toast = YOU_RECEIVED_LABEL, "defaulttoast"
		button.data = data
		-- The normal entrance animation chains into automatic dismissal.
		button:Show()
	end
	AnchorButtons(previewButtons, #previewButtons, true)
end

function LootAlertFrame_OnLoad(self)
	self.updateTime = uptime;
	
	self:RegisterEvent("CHAT_MSG_LOOT");
	self:RegisterEvent("UI_INFO_MESSAGE");
	self:RegisterEvent("CHAT_MSG_SYSTEM");
	self:RegisterEvent("CHAT_MSG_MONEY");
	self:RegisterEvent("UPDATE_BATTLEFIELD_STATUS");
	self:RegisterEvent("UNIT_SPELLCAST_START");
	self:RegisterEvent("UNIT_SPELLCAST_STOP");
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED");
	self:RegisterEvent("UNIT_SPELLCAST_FAILED");

	mixin(self, LootAlertFrameMixIn);
end

local function LootAlertFrame_HandleChatMessage(message)
	if not IsEnabled() then
		return;
	end
	local link, quantity, rollType, roll;

	link = message:cmatch(LOOT_ROLL_YOU_WON)
	if link and expectations_list[link] then
		rollType, roll = expectations_list[link][1], expectations_list[link][2];
		expectations_list[link] = nil
		-- The materials arrive separately as personal loot.
		if rollType == LOOT_ROLL_TYPE_DISENCHANT then return end
		return link, 1, rollType, roll
	end

	for rollType, pattern in pairs(patterns.rolled) do
		local roll, link, player = message:cmatch(pattern);
		if roll and player == playerName then
			expectations_list[link] = {rollType, roll};
			return;
		end
	end

	for rollType, pattern in pairs(patterns.won) do
		local roll, link = message:cmatch(pattern);
		if roll then
			if rollType == LOOT_ROLL_TYPE_DISENCHANT then return end
			return link, 1, rollType, roll;
		end
	end
  
	return link, quantity, rollType, roll;
end

function LootAlertFrame_OnEvent(self, event, ...)
	if not IsEnabled() then
		return;
	end
	if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
		local unit = ...;
		if unit == "player" then
			LootAlertFrameMixIn:AdjustAnchors();
		end
		return;
	end
	
	local arg1 = ...
	if event == "CHAT_MSG_LOOT" or event == "CHAT_MSG_SYSTEM" or event == "UI_INFO_MESSAGE" then
		if type(arg1) ~= "string" then return end
		for _, receipt in ipairs(receipts) do
			local link, count = receipt.parse(arg1)
			if link then
				-- Some quest messages contain the item name instead of a hyperlink.
				if not link:find("|Hitem:", 1, true) then
					link = select(2, GetItemInfo(link))
				end
				if link then AnnounceItem(link, count, receipt.label, event .. receipt.source) end
				return
			end
		end
		if event == "CHAT_MSG_LOOT" and rolling and arg1:find("|Hitem:", 1, true) then
			local link, count, rollType, roll = LootAlertFrame_HandleChatMessage(arg1)
			if link then AnnounceItem(link, count, YOU_WON_LABEL, "won", rollType, roll) end
		end
		if event ~= "CHAT_MSG_SYSTEM" then return end
	end

	-- [[ MoneyWonAlertFrameTemplate ]] --
	if event == "CHAT_MSG_MONEY" and currency_loot then
		local currency = arg1:match(PATTERN_LOOT_MONEY);
		local gold     = arg1:match(GOLD);
		local silver   = arg1:match(SILVER);
		local copper   = arg1:match(COPPER);
		
		gold   = (gold and tonumber(gold)) or 0;
		silver = (silver and tonumber(silver)) or 0;
		copper = (copper and tonumber(copper)) or 0;
		
		local money = copper + silver * 100 + gold * 10000;
		local amount = GetMoneyString(money, true);
		if currency then
			if playerName then
				local label		= YOU_RECEIVED_LABEL;
				local quality 	= LE_ITEM_QUALITY_ARTIFACT;
				local toast 	= "moneytoast";
				
				LootAlertFrameMixIn:AddAlert(amount, false, quality, false, false, true, label, toast, false, false, false, money);
			end
		end
	end
	
	-- [[ NewRecipeLearnedAlertFrameTemplate ]] --
	if event == "CHAT_MSG_SYSTEM" and recipes_learned then
		local skill = arg1:match(PATTERN_LEARN);
		if skill then
			for prof, prefixes in next, prefix_table do
				if GetSpellInfo(prof) then
					for key, prefix in next, prefixes do -- Glory to Ukraine!
						local recipe = prefix .. skill or skill;
						local label = NEW_RECIPE_LEARNED_TITLE;
						local toast = "recipetoast";
						local tip = ERR_LEARN_RECIPE_S:gsub("%%s", skill);
						local _, link, quality = GetItemInfo(recipe);
						if link then
							LootAlertFrameMixIn:AddAlert(skill, link, quality, picn, false, true, label, toast, false, false, tip, false, prof);
						end
					end
				end
			end
		end
	end

	-- [[ HonorAwardedAlertFrameTemplate ]] --
	if event == "UPDATE_BATTLEFIELD_STATUS" and honor_award then
		if (not GetBattlefieldWinner() or BATTLEFIELD_SHUTDOWN_TIMER <= 0 or IsActiveBattlefieldArena()) then return; end
		local link, entry, count, texture, quality, label, toast, tip;
		local honorIcon = assets.."PVPCurrency-Honor-"..playerFaction;
		local bonusIcon = assets.."achievement_legionpvptier4";
		local numScores = GetNumBattlefieldScores();
		local hasWon, winHonorAmount, winArenaAmount = GetAmountBattlefieldBonus();
		
		RequestBattlefieldScoreData();
		for i=1, numScores do
			local name, _, _, _, honorGained = GetBattlefieldScore(i);
			if name and name == playerName then
				link 	 	= "item:43308";
				entry 	  	= HONOR_POINTS;
				count	 	= honorGained;
				texture   	= honorIcon;
				quality   	= LE_ITEM_QUALITY_ARTIFACT;
				label 	  	= YOU_EARNED_LABEL;
				toast 		= "battlefieldtoast";
				tip 	  	= TOOLTIP_HONOR_POINTS;
				break;
			end
		end
		
		if link then
			LootAlertFrameMixIn:AddAlert(entry, link, quality, texture, count, true, label, toast, false, false, tip);
		end
		if not hasWon and GetBattlefieldWinner() == playerWinner then
			link	  	= "item:43307";
			entry	  	= ARENA_POINTS;
			count	  	= winArenaAmount;
			texture	  	= bonusIcon;
			tip 	  	= TOOLTIP_ARENA_POINTS;
			
			LootAlertFrameMixIn:AddAlert(entry, link, quality, texture, count, true, label, toast, false, false, tip);
		end
	end
end

function LootAlertFrame_OnUpdate(self, elapsed)
	if not IsEnabled() then
		return;
	end
    -- Visibility settles after spell events and can persist through fade-out.
    -- Follow the active style, including channels and delayed DF creation.
    local castbarVisible = IsPlayerCastbarVisible();
    if self.castbarVisible ~= castbarVisible then
        self.castbarVisible = castbarVisible;
        LootAlertFrameMixIn:AdjustAnchors();
    end
	self.updateTime = self.updateTime - elapsed;
	if self.updateTime <= 0 then
		local alert = LootAlertFrameMixIn:CreateAlert();
		if alert then
			alert:SetScale(scale);
			alert:ClearAllPoints();
			alert:Show();
			alert.animIn:Play();
			LootAlertFrameMixIn:AdjustAnchors();
		end
		self.updateTime = uptime;
	end
end

function LootAlertButtonTemplate_OnLoad(self)
	-- Only numbered XML slots belong to the live receipt queue.
	if self:GetID() == 0 then return end
	self:RegisterForClicks("LeftButtonUp", "RightButtonUp");
	tInsert(LootAlertFrameMixIn.alertButton, self);
end

-- [[ NewRecipeLearnedAlertFrame ]] --
local function NewRecipeLearnedAlertFrame_GetStarTextureFromRank(quality)
	if quality == 2 then
		return "|T"..assets.."toast-star:12:12:0:0:32:32:0:21:0:21|t";
	elseif quality == 3 then
		return "|T"..assets.."toast-star-2:12:24:0:0:64:32:0:42:0:21|t";
	elseif quality == 4 then
		return "|T"..assets.."toast-star-3:12:36:0:0:64:32:0:64:0:21|t";
	end
	return nil;
end

function LootAlertButtonTemplate_OnShow(self)
	if not self.data then
		self:Hide();
		return;
	end

	local data = self.data;
	if data.name then
		local defaultToast 		= data.toast == "defaulttoast";
		local recipeToast 		= data.toast == "recipetoast";
		local battlefieldToast  = data.toast == "battlefieldtoast";
		local moneyToast 		= data.toast == "moneytoast";
		local legendaryToast 	= data.toast == "legendarytoast";
		local commonToast 		= data.toast == "commontoast";
		local qualityColor 		= ITEM_QUALITY_COLORS[data.quality] or nil;
		local averageToast		= not recipeToast and not moneyToast and not commonToast;
	
		if data.count then
			self.Count:SetText(data.count);
		else
			self.Count:SetText(" ");
		end

		self.Icon:SetTexture(data.texture);
		SarychUI.Compat.Widgets.SetShown(self.Icon, averageToast);
		SarychUI.Compat.Widgets.SetShown(self.IconBorder, averageToast);
		self.LessIcon:SetTexture(data.texture);
		self.ItemName:SetText(data.name);
		SarychUI.Compat.Widgets.SetShown(self.ItemName, averageToast);
		self.LessItemName:SetText(data.name);
		self.Label:SetText(data.label);
		SarychUI.Compat.Widgets.SetShown(self.Label, averageToast);
		SarychUI.Compat.Widgets.SetShown(self.RollWon, data.rollLink);
		SarychUI.Compat.Widgets.SetShown(self.MoneyLabel, moneyToast);
		SarychUI.Compat.Widgets.SetShown(self.Amount, moneyToast);
		self.Amount:SetText(data.name);
		
		SarychUI.Compat.Widgets.SetShown(self.Background, defaultToast);
		SarychUI.Compat.Widgets.SetShown(self.HeroicBackground, data.toast == "heroictoast");
		SarychUI.Compat.Widgets.SetShown(self.PvPBackground, battlefieldToast);
		self.PvPBackground:SetSize(SUB_COORDS[1], SUB_COORDS[2]);
		self.PvPBackground:SetTexCoord(unpack(HONOR_BADGE));
		SarychUI.Compat.Widgets.SetShown(self.RecipeBackground, recipeToast);
		SarychUI.Compat.Widgets.SetShown(self.RecipeTitle, recipeToast);
		SarychUI.Compat.Widgets.SetShown(self.RecipeName, recipeToast);
		SarychUI.Compat.Widgets.SetShown(self.RecipeIcon, recipeToast);
		SarychUI.Compat.Widgets.SetShown(self.LessBackground, commonToast);
		SarychUI.Compat.Widgets.SetShown(self.LessItemName, commonToast);
		SarychUI.Compat.Widgets.SetShown(self.LessIcon, commonToast);
		SarychUI.Compat.Widgets.SetShown(self.LegendaryBackground, legendaryToast);
		SarychUI.Compat.Widgets.SetShown(self.RollWonTitle, data.rollLink);
		SarychUI.Compat.Widgets.SetShown(self.MoneyBackground, moneyToast);
		SarychUI.Compat.Widgets.SetShown(self.MoneyLabel, moneyToast);
		SarychUI.Compat.Widgets.SetShown(self.MoneyBackground, moneyToast);
		SarychUI.Compat.Widgets.SetShown(self.MoneyIconBorder, moneyToast);
		SarychUI.Compat.Widgets.SetShown(self.MoneyIcon, moneyToast);
		SarychUI.Compat.Widgets.SetShown(self.MountToastBackground, data.toast == "mounttoast");
		SarychUI.Compat.Widgets.SetShown(self.PetToastBackground, data.toast == "pettoast");
		
		if data.rollLink then
			if data.rollType == LOOT_ROLL_TYPE_NEED then
				self.RollWonTitle:SetTexture([[Interface\Buttons\UI-GroupLoot-Dice-Up]]);
			elseif data.rollType == LOOT_ROLL_TYPE_GREED then
				self.RollWonTitle:SetTexture([[Interface\Buttons\UI-GroupLoot-Coin-Up]]);
			else
				self.RollWonTitle:Hide();
			end
			self.RollWon:SetText(data.rollLink);
		end

		if recipeToast then
			self.RecipeIcon:SetTexture(data.texture);
			local craftIcon = PROFESSION_ICON_TCOORDS[data.subType];
			if craftIcon then
				self.RecipeIcon:SetTexCoord(unpack(craftIcon));
			end
			
			local rankTexture = NewRecipeLearnedAlertFrame_GetStarTextureFromRank(data.quality);
			if rankTexture then
				self.RecipeName:SetFormattedText("%s %s", data.name, rankTexture);
			else
				self.RecipeName:SetText(data.name);
			end
			self.RecipeTitle:SetText(data.label);
		end

		if qualityColor then
			self.ItemName:SetTextColor(qualityColor.r, qualityColor.g, qualityColor.b);
		end

		if LOOT_BORDER_BY_QUALITY[data.quality] then
			self.IconBorder:SetTexCoord(unpack(LOOT_BORDER_BY_QUALITY[data.quality]));
		end
		
		if config.sound and self:GetID() ~= 0 then
			if legendaryToast then
				PlaySoundFile(SOUNDKIT.UI_LEGENDARY_LOOT_TOAST);
			elseif commonToast then
				PlaySoundFile(SOUNDKIT.UI_RAID_LOOT_TOAST_LESSER_ITEM_WON);
			elseif recipeToast then
				PlaySoundFile(SOUNDKIT.UI_GARRISON_FOLLOWER_LEARN_TRAIT);
			else
				PlaySoundFile(SOUNDKIT.UI_EPICLOOT_TOAST);
			end
		end
		
		if config.anims then
			if legendaryToast then
				self.legendaryGlow.animIn:Play();
				self.legendaryShine.animIn:Play();
			elseif recipeToast then
				self.recipeGlow.animIn:Play();
				self.recipeShine.animIn:Play();
			else
				self.glow.animIn:Play();
				self.shine.animIn:Play();
			end
		end
		
		self.hyperLink 		= data.link;
		self.tip 			= data.tip;
		self.name 			= data.name;
		self.money			= data.money;
	end
end

function LootAlertButtonTemplate_OnHide(self)
	self:Hide();
	self.animIn:Stop();
	self.waitAndAnimOut:Stop();
	
	if config.anims then
		if self.data.toast == "legendarytoast" then
			self.legendaryGlow.animIn:Stop();
			self.legendaryShine.animIn:Stop();
		elseif self.data.toast == "recipetoast" then
			self.recipeGlow.animIn:Stop();
			self.recipeShine.animIn:Stop();
		else
			self.glow.animIn:Stop();
			self.shine.animIn:Stop();
		end
	end

	tWipe(self.data);
	if self:GetID() ~= 0 then LootAlertFrameMixIn:AdjustAnchors() end
end

function LootAlertButtonTemplate_OnClick(self, button)
	if button == "RightButton" then
		self:Hide();
	else
		if HandleModifiedItemClick(self.hyperLink) then
			return;
		end
	end
end

function LootAlertButtonTemplate_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT", -14, -6);
	if self.tip then
		GameTooltip:SetText(self.name, 1, 1, 1);
		GameTooltip:AddLine(self.tip, nil, nil, nil, 1);
	elseif self.money then
		GameTooltip:AddLine(YOU_RECEIVED_LABEL);
		SetTooltipMoney(GameTooltip, self.money, nil);
	else
		GameTooltip:SetHyperlink(self.hyperLink);
	end
	GameTooltip:Show();
end
