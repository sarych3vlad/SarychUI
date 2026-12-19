-- Blizzard draws explored areas on ARTWORK. Keep only the undiscovered
-- tiles on BORDER, above the map background, without sharing Blizzard's pool.
local Maps = SarychUI.Maps
local fog = Maps:RegisterComponent("fog", {})

local styles = {
	standard = { 0.623, 0.623, 0.623 },
	leatrix = { 0.6, 0.6, 1 },
}
local tiles, discovered, layouts = {}, {}, {}
local used = 0
local hooked, enabled, painted = false, false, false

local function revealOn()
	return Maps:IsActive() and Maps:Get("revealFog") ~= false
end

function fog:HasOverlayData()
	local map = GetMapInfo()
	local data = map and Maps.OverlayGeometry[map]
	return revealOn() and data and next(data) ~= nil or false
end

-- Cache only immutable map geometry. Discovery is character-specific and
-- must be queried again after exploring, changing zones or reopening the map.
local function layoutFor(map, data)
	if layouts[map] then return layouts[map] end
	local layout = { names = {}, byName = {}, byRect = {} }
	for name, rect in pairs(data) do
		layout.names[#layout.names + 1] = name
		layout.byName[name:lower()] = name
		layout.byRect[rect] = name
	end
	table.sort(layout.names)
	layouts[map] = layout
	return layout
end

local function readDiscovery(layout)
	wipe(discovered)
	for i = 1, GetNumMapOverlays() do
		local path, w, h, x, y = GetMapOverlayInfo(i)
		local name = path and path:match("([^\\/]+)$")
		if name and name:lower() ~= "pixelfix" and w and h and x and y and w > 0 and h > 0 then
			local rect = w + h * 1024 + x * 1048576 + y * 1073741824
			-- A 128x128 placeholder at the origin is not an explored subzone.
			if rect ~= 131200 then
				local key = layout.byName[name:lower()] or layout.byRect[rect]
				if key then discovered[key] = true end
			end
		end
	end
end

local function trim(count)
	for i = count + 1, used do
		tiles[i]:Hide()
		tiles[i]:SetTexture(nil)
	end
	used = count
end

-- Last columns/rows use the smallest power-of-two file that fits, min 16.
local function extent(pixels)
	local file = 16
	while file < pixels do file = file * 2 end
	return pixels / file
end

local function drawArea(path, rect, count, color, alpha)
	local width, height = rect % 1024, math.floor(rect / 1024) % 1024
	local x, y = math.floor(rect / 1048576) % 1024, math.floor(rect / 1073741824)
	local index = 0
	for dy = 0, height - 1, 256 do
		local h = math.min(height - dy, 256)
		for dx = 0, width - 1, 256 do
			local w = math.min(width - dx, 256)
			index, count = index + 1, count + 1
			local tile = tiles[count]
			if not tile then
				tile = WorldMapDetailFrame:CreateTexture(nil, "BORDER")
				tiles[count] = tile
			end
			tile:ClearAllPoints()
			tile:SetPoint("TOPLEFT", WorldMapDetailFrame, "TOPLEFT", x + dx, -(y + dy))
			tile:SetWidth(w)
			tile:SetHeight(h)
			tile:SetTexture(path .. index)
			tile:SetTexCoord(0, extent(w), 0, extent(h))
			tile:SetVertexColor(color[1], color[2], color[3])
			tile:SetAlpha(alpha)
			tile:Show()
		end
	end
	return count
end

local function update()
	if not enabled or not Maps:IsActive() or not WorldMapFrame:IsShown() then return end
	painted = true
	Maps.worldmap:UpdateDetailTiles()
	local map = GetMapInfo()
	local data = revealOn() and map and Maps.OverlayGeometry[map]
	if not data then
		trim(0)
		return
	end

	local layout = layoutFor(map, data)
	readDiscovery(layout)
	local db = Maps:DB()
	local color = styles[db and db.fogStyle] or styles.leatrix
	local alpha = db and db.fogTintA or 1
	local prefix = "Interface\\WorldMap\\" .. map .. "\\"
	local count = 0
	for _, name in ipairs(layout.names) do
		if not discovered[name] then
			count = drawArea(prefix .. name, data[name], count, color, alpha)
		end
	end
	trim(count)
end

local function clear()
	painted = false
	trim(0)
end

function fog:Enable()
	enabled = true
	if hooked then return end
	hooked = true
	hooksecurefunc("WorldMapFrame_Update", update)
	WorldMapFrame:HookScript("OnHide", clear)
	WorldMapFrame:HookScript("OnShow", function()
		-- OnHide clears Blizzard's textures too. The same zone may be reopened
		-- without a map change, so restore both layers if no update ran yet.
		if enabled and revealOn() and not painted then WorldMapFrame_Update() end
	end)
end

function fog:Disable()
	enabled = false
	clear()
	Maps.worldmap:UpdateDetailTiles()
end

function fog:Refresh()
	update()
end

return fog
