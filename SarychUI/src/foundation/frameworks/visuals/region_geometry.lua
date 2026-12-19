SarychUI.Frameworks = SarychUI.Frameworks or {}

-- Legacy Texture/FontString regions inherit their parent's scale but do not
-- expose GetEffectiveScale themselves. Keep unknown geometry unknown.
function SarychUI.Frameworks.RegionEffectiveScale(region)
    for _ = 1, 8 do
        if not region then return end
        if region.GetEffectiveScale then return region:GetEffectiveScale() end
        region = region.GetParent and region:GetParent()
    end
end

-- Detached overlays must follow the actual button, including fading parents.
function SarychUI.Frameworks.VisibleAlpha(button)
  if not button:IsVisible() then return 0 end
  local effective = button.GetEffectiveAlpha and button:GetEffectiveAlpha()
  if effective then return effective end
  local alpha = 1
  while button do
    alpha = alpha * (button.GetAlpha and button:GetAlpha() or 1)
    button = button.GetParent and button:GetParent()
  end
  return alpha
end
