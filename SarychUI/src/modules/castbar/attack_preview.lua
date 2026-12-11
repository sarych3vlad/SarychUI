local SUI=SarychUI
local module=SUI.modules.castbar
local bucket={_instances={}}
function module:RefreshAttackPreviews()
    for _,host in ipairs(bucket._instances) do if host:IsShown() then host:Refresh() end end
end
SUI.OptionsPreviews:Register("AttackTimingPreview",function(parent)
    local host,stage=SUI.OptionsPreviews:CreateHost(parent,160)
    host.bars={}
    local kinds={"mainhand","offhand","ranged"}
    for _,kind in ipairs(kinds) do host.bars[kind]=SUI.TimingBars:Create(stage,kind,SUI.OptionsPool.CreateFrame) end
    function host:Refresh()
        if self.refreshing then return end
        self.refreshing=true
        local cfg=module.AttackTimers:Config("swing")
        local pad=self._contentPad or 8
        local available=math.max(80,(self:GetWidth() or 400)-pad*2-16)
        local cursor=20
        for _,kind in ipairs(kinds) do
            local bar=self.bars[kind]
            local width,height=SUI.TimingBars:Size(cfg)
            local left,right,top,bottom=SUI.TimingBars:TextMargins(cfg,width)
            if cfg.icon and SUI.TimingBars:Style(cfg)=="dragonflight" then left=math.max(left,height+4) end
            local scale=math.min(SUI.TimingBars:Scale(cfg),available/(width+left+right))
            SUI.TimingBars:Layout(bar,width,height,cfg,
                (cfg.icon or SUI.TimingBars:Style(cfg)=="icon") and module.AttackTimers:WeaponIcon(kind,true))
            bar:SetScale(scale)
            bar:ClearAllPoints();bar:SetPoint("TOP",stage,"TOP",(left-right)/2,-cursor/scale-top)
            cursor=cursor+(height+top+bottom)*scale+14
            bar.label:SetText(" "..module.AttackTimers:HandLabel(kind).." ")
            SUI.TimingBars:Draw(bar,.6,1.2)
            bar:SetAlpha((cfg.alpha or 1)*(module:IsEnabled() and cfg.enabled and cfg[kind]~=false and 1 or .25))
            bar:Show()
        end
        self:SetHeight(math.max(160,cursor+20+pad*2))
        self.refreshing=nil
    end
    function host:MeasureHeight(width)
        if width then self:SetWidth(width) end
        self:Refresh()
        return self:GetHeight()
    end
    host:SetScript("OnSizeChanged",function(self)self:Refresh()end)
    SUI.OptionsPool:TrackPreview(bucket,host)
    host:Refresh()
    return host
end)
