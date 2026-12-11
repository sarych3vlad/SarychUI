-- Adapted from ElvUI (WoW 3.3.5), Modules/DataTexts/Coordinates.lua.
local DT = _G.SarychUI_ChatDataTexts
local E, L = DT.Engine, DT.L

--Lua functions
local join = string.join
--WoW API / Variables
local GetPlayerMapPosition = GetPlayerMapPosition
local ToggleFrame = ToggleFrame

local displayString = ""
local x, y = 0, 0

local timeSinceUpdate = 0
local mapDirty = true

local function OnEvent()
	mapDirty = true
end
-- Browsing another zone then closing the map also invalidates coordinates.
WorldMapFrame:HookScript("OnHide", OnEvent)

local function OnUpdate(self, elapsed)
	timeSinceUpdate = timeSinceUpdate + elapsed

	if timeSinceUpdate > 0.2 then
		timeSinceUpdate = 0

		-- Map selection is shared with every map addon. Re-select only after a
		-- zone change or map close, never on every coordinate sample. Do not
		-- subscribe to WORLD_MAP_UPDATE: our own setter emits that event too.
		if mapDirty and not WorldMapFrame:IsShown() then
			SetMapToCurrentZone()
			mapDirty = false
		end
		x, y = GetPlayerMapPosition("player")

		self.text:SetFormattedText(displayString, x * 100, y * 100)
	end
end

local function OnClick()
	ToggleFrame(WorldMapFrame)
end

local function ValueColorUpdate(hex)
	displayString = join("", hex, "%.2f|r", " , ", hex, "%.2f|r")
end
E.valueColorUpdateFuncs[ValueColorUpdate] = true

DT:RegisterDatatext("Coords", {"PLAYER_ENTERING_WORLD", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS",
	"ZONE_CHANGED_NEW_AREA"}, OnEvent, OnUpdate, OnClick, nil, nil, L["Coords"])
