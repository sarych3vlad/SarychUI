-- Screen bounds in the moved frame's SetPoint units, independent of its position.
SarychUI.ScreenPosition = {}
local ScreenPosition = SarychUI.ScreenPosition

local function AnchorFactors(point)
    point = point or "CENTER"
    local x = point:find("LEFT") and 0 or (point:find("RIGHT") and 1 or 0.5)
    local y = point:find("BOTTOM") and 0 or (point:find("TOP") and 1 or 0.5)
    return x, y
end

function ScreenPosition:GetOffsetBounds(frame, point, relativePoint)
    if not frame or not UIParent then return 0, 0, 0, 0 end
    local ratio = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
    local width, height = UIParent:GetWidth() * ratio, UIParent:GetHeight() * ratio
    local ax, ay = AnchorFactors(point)
    local rx, ry = AnchorFactors(relativePoint)
    local function Bounds(extent, size, anchor, relative)
        local low = size * anchor - extent * relative
        local high = extent * (1 - relative) - size * (1 - anchor)
        -- An oversized frame cannot fit: keep it centred on that axis.
        if low > high then
            local centre = math.floor((low + high) / 2 + 0.5)
            return centre, centre
        end
        return math.ceil(low), math.floor(high)
    end
    local minX, maxX = Bounds(width, frame:GetWidth(), ax, rx)
    local minY, maxY = Bounds(height, frame:GetHeight(), ay, ry)
    return minX, maxX, minY, maxY
end
