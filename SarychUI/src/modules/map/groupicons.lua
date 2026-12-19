-- Ally markers share the world-map unit update in zoom.lua.
-- The plain class marker artwork comes from Mapster's GroupIcons module.
local Maps = SarychUI.Maps
local groupicons = Maps:RegisterComponent("groupicons", {})
local nativeTexture = "Interface\\WorldMap\\WorldMapPartyIcon"
local classTexture = Maps.MEDIA .. "group\\Normal"

function groupicons:ResetUnit(frame)
    if not frame or not frame.icon then return end
    frame.icon:SetVertexColor(1, 1, 1)
    frame.icon:SetTexture(nativeTexture)
end

function groupicons:UpdateUnit(frame, unit)
    if not frame or not frame.icon then return end
    if not self.enabled or Maps:Get("allyStyle") == "blizzard" or not unit then
        self:ResetUnit(frame)
        return
    end
    local _, class = UnitClass(unit)
    local color = class and ((CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[class]) or RAID_CLASS_COLORS[class])
    if not color then
        -- A recycled raid marker may now represent an unknown battleground ally.
        self:ResetUnit(frame)
        return
    end
    frame.icon:SetTexture(classTexture)
    if Maps:Get("allyCombatFlash") ~= false and UnitAffectingCombat(unit)
        and (GetTime() % 1) < 0.5 then
        frame.icon:SetVertexColor(0.8, 0, 0)
    else
        frame.icon:SetVertexColor(color.r, color.g, color.b)
    end
end

function groupicons:Refresh()
    for _, group in ipairs({ { "WorldMapParty", 4 }, { "WorldMapRaid", 40 } }) do
        for i = 1, group[2] do
            local frame = _G[group[1] .. i]
            if frame then self:UpdateUnit(frame, frame.unit) end
        end
    end
end

function groupicons:Enable()
    self.enabled = true
    self:Refresh()
end

function groupicons:Disable()
    self.enabled = false
    self:Refresh()
end

return groupicons
