-- BASpammer runtime control for the embedded engine.

BASpammerEnabled = false

function SarychUI_IsStandaloneBASpammerEnabled()
	if not GetNumAddOns or not GetAddOnInfo then
		return false
	end
	for i = 1, GetNumAddOns() do
		local name, _, _, enabled, loadable, reason = GetAddOnInfo(i)
		if name == "BASpammer" and reason ~= "MISSING" and enabled and loadable then
			return true
		end
	end
	return false
end

function SarychUI_IsBASpammerCoreLoaded()
    return _G.BASpammer and type(BASpammer.SetupFrames) == "function" and type(BASpammer.Stop) == "function"
end

function SarychUI_ApplyBASpammerRuntime(enable)
    BASpammerEnabled = enable and true or false
    if not SarychUI_IsBASpammerCoreLoaded() then return end
    if BASpammerEnabled then
        BASpammer:SetupFrames()
        BASpammer:Show()
    else
        if BASpammer.window then BASpammer.window:Hide() end
        BASpammer:Stop()
        BASpammer:Hide()
    end
end
