-- Decorative NPC card: the full native 256x128 rare texture, without unit-frame scripts.
local SUI = SarychUI
local CreateFrame = SUI.OptionsPool.CreateFrame
local PORTRAIT = "Interface\\AddOns\\SarychUI\\media\\portraits\\sarych.blp"
local TARGET = "Interface\\TargetingFrame\\"
local FRAME_SCALE = 1
-- The full texture is 128px tall, but the visible FrameXML artwork ends at 100.
local ART_HEIGHT, BOTTOM_TRANSPARENCY = 100, 28
local TEXT_BOTTOM = 36 -- Keep the quote 24px above its former footer baseline.

SUI.OptionsPreviews:Register("InfoTarget", function(parent)
    local window = SUI._activeOptionsWindow or SUI.OptionsWindow
    local viewport = window and window.content or parent
    local width = window and window.GetContentPixelWidth and window:GetContentPixelWidth() or viewport:GetWidth()
    width = math.max(280, width - 24)
    -- Visible under the window, owned by the page: fixed during scrolling,
    -- released with that page when switching tabs or rebuilding options.
    local host = CreateFrame("Frame", nil, viewport, nil, "info_target:host", parent)
    host._suiSkipRelayout = true
    -- Use the shell's resolved width before anchors receive their first layout.
    host:SetWidth(width)
    host:SetPoint("BOTTOMLEFT", viewport, "BOTTOMLEFT", 12, 0)
    host:SetPoint("BOTTOMRIGHT", viewport, "BOTTOMRIGHT", -12, 0)
    host:SetFrameLevel(math.max(viewport:GetFrameLevel() + 30, parent:GetFrameLevel() + 10))
    host:EnableMouse(false)
    local target = CreateFrame("Frame", nil, host, nil, "info_target:target")
    target:SetSize(256, 128)
    target:SetScale(FRAME_SCALE)
    target:EnableMouse(false)

    local background = target:CreateTexture(nil, "BACKGROUND")
    background:SetTexture(0, 0, 0, 0.5)
    background:SetSize(119, 41)
    background:SetPoint("TOPRIGHT", -106, -22)
    local nameBackground = target:CreateTexture(nil, "BORDER")
    nameBackground:SetTexture(TARGET .. "UI-TargetingFrame-LevelBackground")
    nameBackground:SetVertexColor(1, 0, 0)
    nameBackground:SetSize(119, 19)
    nameBackground:SetPoint("TOPRIGHT", -106, -22)
    local portrait = target:CreateTexture(nil, "ARTWORK")
    portrait:SetTexture(PORTRAIT)
    portrait:SetSize(64, 64)
    portrait:SetPoint("TOPRIGHT", -42, -12)

    local health = CreateFrame("StatusBar", nil, target, nil, "info_target:health")
    health:SetSize(119, 12)
    health:SetPoint("TOPRIGHT", -106, -41)
    health:SetStatusBarTexture(TARGET .. "UI-StatusBar")
    health:SetStatusBarColor(0, 1, 0)
    -- Decorative full HP: level 26 warrior base 750 * Vultros modifier 1.05, rounded up.
    health:SetMinMaxValues(0, 788)
    health:SetValue(788)
    health:EnableMouse(false)

    local overlay = CreateFrame("Frame", nil, target, nil, "info_target:overlay")
    overlay:SetAllPoints(target)
    overlay:SetFrameLevel(health:GetFrameLevel() + 1)
    overlay:EnableMouse(false)
    local border = overlay:CreateTexture(nil, "ARTWORK")
    border:SetAllPoints(overlay)
    border:SetTexture(TARGET .. "UI-TargetingFrame-Rare")
    border:SetTexCoord(0, 1, 0, 1)
    -- FrameXML crops 24px from the left and 28px from the bottom. Restoring
    -- that canvas keeps TOPRIGHT offsets intact; text uses full-texture pixels.
    local name = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    name:SetSize(100, 10)
    name:SetPoint("CENTER", overlay, "TOPLEFT", 90, -31)
    name:SetText(SUI:T("ui.info_target.name"))
    -- Pool acquisition resets vertex color; restore the Blizzard font color explicitly.
    name:SetTextColor(1, 0.82, 0)
    name:SetShadowColor(0, 0, 0)
    name:SetShadowOffset(1, -1)
    local level = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    level:SetPoint("CENTER", overlay, "TOPLEFT", 203, -66)
    level:SetText("26")
    level:SetTextColor(1, 0.82, 0)
    level:SetShadowColor(0, 0, 0)
    level:SetShadowOffset(1, -1)
    local hp = overlay:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
    hp:SetPoint("CENTER", overlay, "TOPLEFT", 90, -47)
    hp:SetText("788 / 788")

    local quote = SUI.OptionsWidgets:Description(host,
        "|cFFFFD700" .. SUI:T("ui.info_target.caption") .. "|r\n\n"
        .. SUI:T("ui.info_target.story") .. " |cFFFFFFFF"
        .. SUI:T("ui.info_target.conclusion") .. "|r")
    local font, size, flags = quote.label:GetFont()
    quote.label:SetFont(font, size + 1, flags)
    -- Description normally anchors text to the top of its measured wrapper.
    -- Here that wrapper grows upwards from the footer, so a late height update
    -- must not translate the glyphs. Let the FontString keep its own bottom.
    quote.label:ClearAllPoints()
    quote.label:SetPoint("BOTTOMLEFT", quote, "BOTTOMLEFT", 0, 0)
    quote.label:SetJustifyV("BOTTOM")
    local rule = host:CreateTexture(nil, "ARTWORK")
    rule:SetTexture(1, 215 / 255, 0, 1)
    rule:SetWidth(4)
    rule:SetPoint("TOPLEFT", quote.label, "TOPLEFT", -12, 0)
    rule:SetPoint("BOTTOMLEFT", quote.label, "BOTTOMLEFT", -12, 0)
    function host:MeasureHeight(width)
        width = math.max(280, width or self:GetWidth())
        self._footerWidth = width
        local frameWidth, artHeight = 256 * FRAME_SCALE, ART_HEIGHT * FRAME_SCALE
        local stacked = width < frameWidth + 288
        local textWidth = width - (stacked and 12 or frameWidth + 20)
        quote:SetWidth(textWidth)
        local textHeight = quote:MeasureHeight(textWidth)
        local height = stacked and (textHeight + artHeight + TEXT_BOTTOM + 24)
            or math.max(artHeight + 24, textHeight + TEXT_BOTTOM + 12)
        self:SetHeight(height)
        quote:ClearAllPoints()
        target:ClearAllPoints()
        if stacked then
            quote:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 12, TEXT_BOTTOM)
            target:SetPoint("BOTTOMRIGHT", quote, "TOPRIGHT", 0,
                12 / FRAME_SCALE - BOTTOM_TRANSPARENCY)
        else
            -- Text reflow may change host height; both visible bottoms stay put.
            quote:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 12, TEXT_BOTTOM)
            target:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 0,
                12 / FRAME_SCALE - BOTTOM_TRANSPARENCY)
        end
        return height
    end
    host:SetScript("OnSizeChanged", function(self, width)
        if width and width >= 280 and width ~= self._footerWidth then
            self:MeasureHeight(width)
        end
    end)
    host:MeasureHeight(width)
    return host
end)
