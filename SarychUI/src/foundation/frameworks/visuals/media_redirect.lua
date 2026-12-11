SarychUI.Frameworks = SarychUI.Frameworks or {}

-- An explicit component font takes precedence over the system-wide fallback.
local fontOverrides = setmetatable({}, { __mode = "k" })
function SarychUI.Frameworks.SetFontOverride(region, path)
    fontOverrides[region] = path
end
function SarychUI.Frameworks.GetFontOverride(region)
    return fontOverrides[region]
end

-- Redirect resource arguments before the native setter runs. Unlike a post-hook,
-- this requires one native write and can be removed when the feature is disabled.
function SarychUI.Frameworks.CreateMediaRedirector()
    local methods = setmetatable({}, { __mode = "k" })
    local redirector = {}

    function redirector:Wrap(object, method, handler)
        local entries = methods[object]
        if entries and entries[method] then return end
        local original = object[method]
        if type(original) ~= "function" then return end
        entries = entries or {}
        methods[object] = entries
        local entry = { own = rawget(object, method) }
        entry.wrapper = function(region, ...)
            return handler(original, region, ...)
        end
        entries[method] = entry
        object[method] = entry.wrapper
    end

    function redirector:Restore()
        for object, entries in pairs(methods) do
            for method, entry in pairs(entries) do
                -- Do not remove another addon's later wrapper. Our handler is a
                -- passthrough while disabled, and re-enable must not stack it.
                if object[method] == entry.wrapper then
                    object[method] = entry.own
                    entries[method] = nil
                end
            end
            if not next(entries) then methods[object] = nil end
        end
    end

    return redirector
end
