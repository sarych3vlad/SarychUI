SarychUI.Frameworks = SarychUI.Frameworks or {}

function SarychUI.Frameworks.TextureColor(color, fallback)
	local function Channel(value, default)
		return math.max(0, math.min(1, tonumber(value) or default))
	end
	return Channel(color and color.r, fallback), Channel(color and color.g, fallback),
		Channel(color and color.b, fallback), Channel(color and color.a, 1)
end

function SarychUI.Frameworks.ButtonBorderAlpha(enabled, value)
	return enabled and math.max(0, math.min(1, tonumber(value) or 0.4)) or 1
end

-- Shared by live artwork and previews; brightness affects RGB, never opacity.
function SarychUI.Frameworks.ModulateTextureColor(r, g, b, a, brightness, original)
	brightness = brightness or 1
	if original then
		r, g, b = r * (original[1] or 1), g * (original[2] or 1), b * (original[3] or 1)
		a = a * (original[4] or 1)
	end
	return r * brightness, g * brightness, b * brightness, a
end

-- Use the saved native setter when a skin owns the public method. Comparing
-- actual color also handles legitimate external resets without polling writes.
function SarychUI.Frameworks.SetVertexColorIfChanged(region, setter, r, g, b, a)
	local x, y, z, w = region:GetVertexColor()
	a = a or 1
	if x and y and z and w and math.abs(x - r) < 0.00001 and math.abs(y - g) < 0.00001
		and math.abs(z - b) < 0.00001 and math.abs(w - a) < 0.00001 then return end
	return setter(region, r, g, b, a)
end

function SarychUI.Frameworks.SetAlphaIfChanged(region, setter, alpha)
	if math.abs(region:GetAlpha() - alpha) < 0.00001 then return end
	return setter(region, alpha)
end
