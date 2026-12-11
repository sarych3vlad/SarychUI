local SUI = SarychUI
local module = SUI and SUI.modules and SUI.modules.unit_outlines
if not module then return end
local prefix, ACTIVE = "ui.unit_outlines.", "sarychContourActive"
local DRAGON = "|TInterface\\AddOns\\SarychUI\\media\\components\\modules\\nameplates\\engines\\elvui\\Media\\Textures\\nameplates:20:20:0:0:256:128:0:38:45:81|t "
local function Heading() return DRAGON .. SUI:T(prefix .. "title") end
local function API() return module:NativeAPI() end
local function Available(name)
    local api = API()
    return api and api:HasExtensions() and api:IsCVarAvailable(name) or false
end
local function Enabled()
    return module:ProfileEnabled() and module:ModeAvailable() and Available(ACTIVE)
        and API():ReadCVarNumber(ACTIVE, 0) ~= 0 or false
end
local function Sync()
    if SUI.SyncOpenOptionsValues then SUI:SyncOpenOptionsValues() end
end
local definitions = {
    {name="sarychContourTarget", label="target", toggle=true, fallback=1},
    {name="sarychContourSelf", label="self", toggle=true, fallback=0},
    {name="sarychContourHostile", label="hostile", toggle=true, fallback=1},
    {name="sarychContourFriendly", label="friendly", toggle=true, fallback=0},
    {name="sarychContourWidth", label="width", min=0.5, max=8, step=0.5, fallback=2},
    {name="sarychContourScale", label="scale", toggle=true, fallback=0},
    {name="sarychContourStrength", label="strength", min=0, max=100, step=1, scale=100, fallback=1},
    {name="sarychContourSide", label="side", fallback=0,
        values={__order={0,1,2}, [0]=prefix.."outside", [1]=prefix.."inside", [2]=prefix.."both"}},
}
local function Control(definition, order)
    local name, scale = definition.name, definition.scale or 1
    local function CanEdit() return Enabled() and Available(name) end
    return {
        type=definition.toggle and "toggle" or definition.values and "select" or "range",
        name=prefix..definition.label, order=order, width="full", values=definition.values,
        min=definition.min, max=definition.max, step=definition.step,
        suiFadeDisabledRow=true, disabled=function() return not CanEdit() end,
        get=function()
            local value = Available(name) and API():ReadCVarNumber(name, definition.fallback) or definition.fallback
            if definition.toggle then return value ~= 0 end
            return value * scale
        end,
        set=function(_, value)
            if not CanEdit() then return end
            if definition.toggle then API():WriteCVar(name, value and 1 or 0); Sync(); return end
            value = tonumber(value)
            if not value or value ~= value or value == math.huge or value == -math.huge then return end
            if definition.values then
                if not definition.values[value] then return end
            else value = math.max(definition.min, math.min(definition.max, value)) end
            API():WriteCVar(name, value / scale)
        end,
    }
end

function module:GetOptions()
    local page = {
        type="group", name=Heading, order=1,
        suiDetailTitleHighlight=true, suiClientModeNote=true, suiTitleAccent=true,
        suiMuted=function() return not module:ModeAvailable() end,
        suiLiveBodyDisabled=true, suiBodyDisabled=function() return not Enabled() end,
        args={
            enabled={type="toggle", name="ui.enable_a54eaf37", order=0,
                disabled=function() return not module:ModeAvailable() or not Available(ACTIVE) end,
                get=Enabled,
                set=function(_, value)
                    if not module:ModeAvailable() or not Available(ACTIVE) then return end
                    if not API():WriteCVar(ACTIVE, value and 1 or 0) then return end
                    if value then SUI:EnableModule("unit_outlines") else SUI:DisableModule("unit_outlines") end
                    Sync()
                end},
            whoHeading={type="header", name=prefix.."who", order=1, suiTitleAccent=true},
            who={type="group", name="", inline=true, order=2, args={}},
        },
    }
    local names = {ACTIVE}
    for index, definition in ipairs(definitions) do
        local control = Control(definition, index)
        if index <= 4 then
            page.args.who.args[definition.name] = control
        elseif definition.toggle then
            page.args[definition.name.."Box"] = {type="group", name="", inline=true, order=index*2,
                args={[definition.name]=control}}
        else
            page.args[definition.name.."Heading"] = {type="header", name=control.name,
                order=index*2-1, suiTitleAccent=true}
            control.name = ""
            page.args[definition.name.."Box"] = {type="group", name="", inline=true, order=index*2,
                args={[definition.name]=control}}
        end
        names[#names+1] = definition.name
    end
    page.suiTabBarExtra = {
        type="execute", name="ui.common.reset",
        suiButtonStyle={fitTextWidth=true, paddingX=8, compact=true},
        disabled=function() return not Enabled() end,
        func=function()
            if not Enabled() or not SUI.ShowReloadPopup then return end
            local api, owner, backend = API(), SUI.NativeAPI, _G.Sarych
            local contract = backend and backend.UnitOutlines
            SUI:ShowReloadPopup(SUI:T(prefix.."reset_confirm"), nil, function()
                if not Enabled() or API() ~= api or SUI.NativeAPI ~= owner or _G.Sarych ~= backend
                    or not backend or backend.UnitOutlines ~= contract then return end
                for _, definition in ipairs(definitions) do
                    if Available(definition.name) then
                        local value = api:ReadCVarDefaultNumber(definition.name)
                        if value ~= nil then api:WriteCVar(definition.name, value) end
                    end
                end
                Sync()
            end)
        end,
    }
    if API() then API():WatchCVars(names) end
    -- The shared Extensions list supplies navigation and its detail pane.
    -- Return this page directly, without a duplicate one-item nested list.
    return page
end
