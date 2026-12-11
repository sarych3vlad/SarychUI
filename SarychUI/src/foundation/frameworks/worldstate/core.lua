-- Shared post-update filtering; Blizzard owns row creation, reuse and restoration.
local Filters = {}
SarychUI.WorldStateFilters = Filters
local predicates, installed, driver = {}, false, nil
local function Apply()
    if not next(predicates) then return end
    for i = 1, NUM_ALWAYS_UP_UI_FRAMES or 0 do
        local name = "AlwaysUpFrame" .. i
        local frame, label = _G[name], _G[name .. "Text"]
        if frame and label and frame:IsShown() then
            local text = label:GetText()
            for _, predicate in pairs(predicates) do
                if predicate(text) then frame:Hide(); break end
            end
        end
    end
end
function Filters:Refresh()
    if WorldStateAlwaysUpFrame_Update then WorldStateAlwaysUpFrame_Update() end
end
function Filters:SetFilter(owner, predicate)
    if not predicate and not predicates[owner] then return end
    predicates[owner] = predicate
    if next(predicates) then
        if not installed and WorldStateAlwaysUpFrame_Update then
            hooksecurefunc("WorldStateAlwaysUpFrame_Update", Apply)
            installed = true
        end
        if not driver then
            driver = CreateFrame("Frame")
            driver:SetScript("OnEvent", function() Filters:Refresh() end)
        end
        driver:RegisterEvent("PLAYER_ENTERING_WORLD")
    elseif driver then
        driver:UnregisterAllEvents()
    end
    self:Refresh()
end
