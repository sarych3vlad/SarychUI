local SUI = SarychUI
local module = SUI.modules.infinite_ignore

function module:GetOptions()
    local function Statistics()
        local total, server, extra = self:GetStatistics()
        return {
            string.format(SUI:T("ui.infinite_ignore.statistics_total"), total),
            string.format(SUI:T("ui.infinite_ignore.statistics_server"), server),
            string.format(SUI:T("ui.infinite_ignore.statistics_local"), extra),
        }
    end
    return {
        type = "group", name = "ui.infinite_ignore.title",
        suiPurpose = "ui.infinite_ignore.purpose",
        suiBodyDisabled = function() return not self:Configured() end,
        args = {
            enabled = {
                type = "toggle", name = "ui.enable_a54eaf37", order = 1,
                desc = "ui.infinite_ignore.enable_desc",
                get = function() return self:Configured() end,
                disabled = function() return self:HasConflict() and not self:Configured() end,
                set = function(_, value)
                    SUI.db.profile.modules.infinite_ignore.enabled = value and true or false
                    self:RefreshConfig()
                    if SUI.OptionsCore then SUI.OptionsCore:ScheduleSmartRefresh(true) end
                end,
            },
            clear = {
                type = "execute", name = "ui.infinite_ignore.clear", order = 2, width = "full",
                desc = "ui.infinite_ignore.clear_desc",
                disabled = function() return not self:Configured() or self:GetStatistics() == 0 or self:HasConflict() end,
                confirm = function() return SUI:T("ui.infinite_ignore.clear_confirm") end,
                func = function() self:ClearAll() end,
            },
            statistics = {
                type = "description", order = 3, width = "full", fontSize = "medium",
                name = function() return table.concat(Statistics(), " · ") end,
                suiTextColumns = Statistics,
            },
            conflict = {type = "description", name = "ui.infinite_ignore.conflict", order = 5, width = "full",
                hidden = function() return not self:HasConflict() end},
        },
    }
end
