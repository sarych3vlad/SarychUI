-- Shared post-update filtering; Blizzard owns row creation, reuse and restoration.
local Filters = {}
SarychUI.WorldStateFilters = Filters
local predicates, installed, driver = {}, false, nil
-- A native refresh can recycle or reorder rows. Release temporary visuals
-- before matching this batch, and discard observations across world changes.
local prepare = {}
local function PrepareRows(worldChanged)
    for _, callback in pairs(prepare) do callback(worldChanged) end
end
local function Apply()
    if not next(predicates) then return end
    PrepareRows(false)
    for i = 1, NUM_ALWAYS_UP_UI_FRAMES or 0 do
        local name = "AlwaysUpFrame" .. i
        local frame, label = _G[name], _G[name .. "Text"]
        if frame and label and frame:IsShown() then
            local text = label:GetText()
            for _, predicate in pairs(predicates) do
                if predicate(text, frame) then frame:Hide(); break end
            end
        end
    end
end
function Filters:Refresh()
    if WorldStateAlwaysUpFrame_Update then WorldStateAlwaysUpFrame_Update() end
end
function Filters:SetFilter(owner, predicate, beforeRows)
    if not predicate and not predicates[owner] then return end
    predicates[owner] = predicate
    prepare[owner] = predicate and beforeRows or nil
    if next(predicates) then
        if not installed and WorldStateAlwaysUpFrame_Update then
            hooksecurefunc("WorldStateAlwaysUpFrame_Update", Apply)
            installed = true
        end
        if not driver then
            driver = CreateFrame("Frame")
            driver:SetScript("OnEvent", function(_, event)
                PrepareRows(true)
                if event == "PLAYER_ENTERING_WORLD" then Filters:Refresh() end
            end)
        end
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
        if next(prepare) then driver:RegisterEvent("PLAYER_LEAVING_WORLD")
        else driver:UnregisterEvent("PLAYER_LEAVING_WORLD") end
    elseif driver then
        driver:UnregisterAllEvents()
    end
    self:Refresh()
end
