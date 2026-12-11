-- Shared tick presentation for arena, nameplates and personal-resource totems.
local Icon = {}
SarychUI.TremorIcon = Icon
local options = {
    arena = { periodic = true, compactUnits = true, context = "arena", decimalThreshold = 3 },
    nameplate = { periodic = true, compactUnits = true, context = "unitAuras", decimalThreshold = 3 },
    personalResources = { periodic = true, compactUnits = true, context = "personalResources", decimalThreshold = 3 },
}

function Icon:Create(parent, texture, context)
    local host = CreateFrame("Frame", nil, parent)
    host:SetAllPoints(parent)
    host:SetFrameLevel(parent:GetFrameLevel() + 2)
    host:EnableMouse(false)
    local round = context == "personalResources"
    local view = { host = host, parent = parent, icon = texture, round = round,
        timerOwner = round and parent.cooldown or parent }
    view.shade = host:CreateTexture(nil, "ARTWORK")
    if round then
        SetPortraitToTexture(view.shade, [[Interface\Buttons\WHITE8x8]])
        view.shade:SetVertexColor(0,0,0,.7)
    else view.shade:SetTexture(0, 0, 0, 0.7) end
    view.shade:SetPoint("TOPLEFT", texture, "TOPLEFT")
    view.edge = host:CreateTexture(nil, "OVERLAY")
    view.edge:SetTexture(1, 1, 1, 0.65)
    view.edge:SetPoint("TOPLEFT", view.shade, "BOTTOMLEFT")
    view.procBorder = host:CreateTexture(nil, "OVERLAY")
    view.procBorder:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    view.procBorder:SetBlendMode("ADD")
    view.procBorder:SetPoint("CENTER", texture, "CENTER")
    view.procBorder:SetVertexColor(1, 0.82, 0.28)
    local textHost = round and parent.textHost or host
    view.text = textHost:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    view.text:SetFontObject(GameFontHighlightSmall)
    view.text:SetJustifyH("CENTER")
    if round then view.text:SetPoint("CENTER",texture,"CENTER",0,0)
    else view.text:SetPoint("BOTTOM", texture, "TOP", 0, 3) end
    view.text:Hide()
    host:Hide()
    return view
end

function Icon:Draw(view, origin, now, context)
    local duration = 3
    local start, left = SarychUI.TotemPulses:GetPhase(origin,now,duration)
    local width, height = view.timerOwner:GetWidth(), view.timerOwner:GetHeight()
    local fraction = math.min(1,left/duration)
    view.host:SetFrameLevel(view.parent:GetFrameLevel() + 2)
    view.shade:SetSize(width, math.max(0.001, height * fraction))
    if view.round then
        -- Crop the full circular shade instead of stretching it into an oval.
        -- The horizontal leading edge is the chord at that circle height.
        view.shade:SetTexCoord(0,1,0,fraction)
        local chord = width*math.sqrt(math.max(0,1-(2*fraction-1)^2))
        view.edge:ClearAllPoints()
        view.edge:SetPoint("TOP",view.icon,"TOP",0,-height*fraction)
        view.edge:SetSize(math.max(.001,chord),1)
        view.edge:SetAlpha(fraction>0 and fraction<1 and 1 or 0)
        view.procBorder:Hide()
    else
        view.edge:SetSize(width, 1)
        view.procBorder:SetSize(width * 48 / 26, height * 48 / 26)
        view.procBorder:SetAlpha(0.65 + 0.35 * math.cos((now - start) / duration * 2 * math.pi))
        view.text:SetFontObject(GameFontHighlightSmall)
    end
    local cc = SarychUI.modules.cc
    if cc and cc.UpdateTimerText then
        cc:UpdateTimerText(view.text, left, duration, view.timerOwner, not view.round, options[context] or options.nameplate)
    else view.text:Hide() end
    view.host:Show()
end

function Icon:Hide(view)
    if view then view.text:Hide(); view.host:Hide() end
end
