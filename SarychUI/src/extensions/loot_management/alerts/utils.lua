---
-- /@ loot toast; // s0h2x, pretty_wow @/

local _, private = ...;
local next, pairs = next, pairs;

-- mixin frames to table
private.Mixin = function(object, ...)
	local mixins = {...};
	for _, mixin in pairs(mixins) do
		for k, v in next, mixin do
			object[k] = v;
		end
	end
	return object;
end

local GetNumBattlegroundTypes = GetNumBattlegroundTypes;
local GetBattlegroundInfo = GetBattlegroundInfo;
local GetRandomBGHonorCurrencyBonuses = GetRandomBGHonorCurrencyBonuses;
local GetHolidayBGHonorCurrencyBonuses = GetHolidayBGHonorCurrencyBonuses;

-- get info about battlefield rewards
private.GetAmountBattlefieldBonus = function()
	-- @param [boolean] hasWon - whether player has won bonus BG
	-- @param [numbers] winHonorAmount - bonus honor points on current BG
	-- @param [numbers] winArenaAmount - bonus arena points on current BG
	local name, canEnter, isHoliday, isRandom;
	local hasWon, winHonorAmount, winArenaAmount;
	for i=1, GetNumBattlegroundTypes() do
		name, canEnter, isHoliday, isRandom = GetBattlegroundInfo(i);
		if isRandom and name then
			hasWon, winHonorAmount, winArenaAmount = GetRandomBGHonorCurrencyBonuses();
		elseif isHoliday and name then
			hasWon, winHonorAmount, winArenaAmount = GetHolidayBGHonorCurrencyBonuses();
		end
	end
	-- returns: info about battlefield rewards
	return hasWon, winHonorAmount, winArenaAmount;
end

private.ItemMessagePattern = SarychUI.LootMessages.ItemMessagePattern
