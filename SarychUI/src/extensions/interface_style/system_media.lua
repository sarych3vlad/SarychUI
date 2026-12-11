-- The native style owner resolves resources and refreshes existing users once.
-- Lua only submits settings: no frame discovery, font wrappers or timer polling.
local Style = SarychUI_InterfaceStyle
local FONT_CVAR, BARS_CVAR = "sarychUIFont", "sarychUIBars"

local function Normalize(path)
    return type(path) == "string" and path:lower():gsub("/", "\\") or ""
end

local function Native()
    local native = _G.SarychNativeStyle
    return type(native) == "table" and native.apiVersion == 1 and native or nil
end

function Style:IsNativeMediaAvailable()
    local native = Native()
    return native ~= nil and native.ready == true
        and type(GetCVar) == "function" and type(SetCVar) == "function"
end

function Style:IsNativeMediaEnabled()
    local mode = SarychUI.ClientMode
    return self:IsNativeMediaAvailable() and mode and mode:GetState() == 1 or false
end

local function ResolveFont(value)
    if value == "default" or value == "Friz Quadrata TT" then return "default" end
    local native = Native()
    local catalog = native and native.fonts
    if type(catalog) ~= "table" then return end
    value = value or "Expressway"
    local literal = Normalize(value)
    for candidate, label in pairs(catalog) do
        if type(candidate) == "string" and Normalize(candidate) == literal then return candidate end
    end
    for candidate, label in pairs(catalog) do
        if type(candidate) == "string" and label == value then return candidate end
    end
    -- Resolve legacy LSM aliases only when registered. Fetch's default fallback
    -- must never silently turn a removed font or an unknown path into another one.
    local media = SarychUI.Media
    if media and media.GetFonts and media.GetFont then
        local ok, names = pcall(media.GetFonts)
        if ok and type(names) == "table" then
            for _, name in ipairs(names) do
                if name == value then
                    local found, path = pcall(media.GetFont, value)
                    if found then
                        for candidate in pairs(catalog) do
                            if Normalize(candidate) == Normalize(path) then return candidate end
                        end
                    end
                    return
                end
            end
        end
    end
end

function Style:GetNativeFontSelection()
    local db = self:GetDB()
    local value = db and db.systemFont or "Expressway"
    return ResolveFont(value) or value
end

function Style:GetNativeFontValues()
    local values = { default = "Default" }
    local native = Native()
    if native and type(native.fonts) == "table" then
        for path, label in pairs(native.fonts) do
            if type(path) == "string" and type(label) == "string" then values[path] = label end
        end
    end
    local selection = self:GetNativeFontSelection()
    if selection and not values[selection] then
        values[selection] = tostring(selection) .. " (недоступен)"
    end
    return values
end

function Style:GetNativeMediaStatus()
    if not self:IsNativeMediaAvailable() then
        return "Для смены шрифтов и полос включите Awesome / Sarych API в Control и установите новую DLL. Без DLL шрифт можно установить через Control → Шрифты."
    end
    if not self:IsNativeMediaEnabled() then
        return SarychUI:T("ui.system.extended.standard")
    end
    if self.nativeMediaError then return self.nativeMediaError end
    local native = Native()
    if native.status == "error" then
        return "Оформление не применено: " .. tostring(native.error or "ошибка загрузки ресурса")
    elseif native.status == "pending" then
        return "Применение выбранного оформления…"
    end
    return ""
end

local function ReadCVar(name)
    local ok, value = pcall(GetCVar, name)
    if ok and value ~= nil then return tostring(value) end
end

local function WriteCVar(name, value)
    local ok, result = pcall(SetCVar, name, value)
    -- WoW setters commonly return nil on success. A rejected or unknown CVar
    -- must not be reported as submitted just because the call did not throw.
    return ok and result ~= false and ReadCVar(name) == value
end

local function Submit(self, font, bars)
    if not self:IsNativeMediaAvailable() then
        self.systemMediaActive = false
        return false
    end
    local previousFont, previousBars = ReadCVar(FONT_CVAR), ReadCVar(BARS_CVAR)
    if not previousFont or not previousBars then
        self.nativeMediaError = "Настройки оформления недоступны в загруженной DLL."
        return false
    end
    local changedFont = previousFont ~= font
    if changedFont and not WriteCVar(FONT_CVAR, font) then
        if ReadCVar(FONT_CVAR) ~= previousFont then WriteCVar(FONT_CVAR, previousFont) end
        self.nativeMediaError = "Не удалось передать выбранный шрифт в DLL."
        return false
    end
    if previousBars ~= bars and not WriteCVar(BARS_CVAR, bars) then
        -- Both values are consumed by the native owner at the next paint.
        -- Restore the first write if the second failed before that boundary.
        local restoredBars = ReadCVar(BARS_CVAR) == previousBars or WriteCVar(BARS_CVAR, previousBars)
        local restored = (not changedFont or WriteCVar(FONT_CVAR, previousFont)) and restoredBars
        self.nativeMediaError = restored and "Не удалось передать оформление полос в DLL."
            or "Не удалось передать оформление полос и восстановить прежний выбор шрифта."
        return false
    end
    self.nativeMediaError = nil
    self.systemMediaActive = font ~= "default" or bars ~= "0"
    -- Requested values are separate from native.font/native.bars: the latter
    -- describe the applied state, which may change on the next native update.
    self.nativeRequestedFont, self.nativeRequestedBars = font, bars
    return true
end

function Style:ApplySystemMedia()
    local db = self:GetDB()
    if not (db and db.enabled) or not self:IsNativeMediaEnabled() then return self:RestoreSystemMedia() end
    local font = "default"
    if db.systemFontEnabled then
        font = ResolveFont(db.systemFont)
        if not font then
            self.nativeMediaError = "Выбранный шрифт отсутствует в папке SarychUI. Выберите другой шрифт или Default."
            return false
        end
    end
    local bars = db.barTexturesEnabled and db.barTexture ~= "blizzard" and "1" or "0"
    local ok = Submit(self, font, bars)
    if ok and db.systemFontEnabled then db.systemFont = font end
    return ok
end

function Style:RestoreSystemMedia()
    return Submit(self, "default", "0")
end

