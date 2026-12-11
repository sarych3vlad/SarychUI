-- Resource consumers share the existing visual smoother. Values/text used by
-- gameplay and feedback remain actual; only StatusBar fill is interpolated.
local UFL = SarychUI.UnitFrameLayers
local smoother
local states = setmetatable({}, { __mode = "k" })

function UFL:StopResourceBarSmoothing(bar)
    if not bar or not states[bar] then return end
    smoother:SetSmoothing(bar, false)
    states[bar] = nil
end

function UFL:SetResourceBarValue(bar, value, powerType)
    if not self:IsEnabled() or (bar.IsVisible and not bar:IsVisible()) then
        self:StopResourceBarSmoothing(bar)
        bar:SetValue(value)
        return
    end
    if not smoother then
        smoother = {}
        SarychUI.Frameworks.InstallSmoothing(smoother)
    end
    local minimum, maximum = bar:GetMinMaxValues()
    local state = states[bar]
    -- Never animate between different resource types/ranges or from a stale
    -- value left behind while hidden. Repeated events preserve the transition.
    if not state or state.powerType ~= powerType
        or state.minimum ~= minimum or state.maximum ~= maximum then
        self:StopResourceBarSmoothing(bar)
        bar:SetValue(value)
        states[bar] = { powerType = powerType, minimum = minimum, maximum = maximum }
        smoother:SetSmoothing(bar, true)
        if not bar._uflResourceSmoothingHook then
            bar:HookScript("OnHide", function(hiddenBar)
                UFL:StopResourceBarSmoothing(hiddenBar)
            end)
            bar._uflResourceSmoothingHook = true
        end
    else
        bar:SetValue(value)
    end
end
