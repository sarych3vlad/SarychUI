-- SarychUI UI locale system
-- UI language is independent of client GetLocale() (game APIs still use client locale).

SarychUI = SarychUI or {}
SarychUI.Locales = SarychUI.Locales or {}
SarychUI.UIMaps = SarychUI.UIMaps or {} -- [locale] = { [ruSource] = translated }
SarychUI._localePack = SarychUI._localePack or {}

-- Presentation only: the input binding is owned by AltMode / individual features.
-- AltMode updates this label when the visibility binding or profile changes.
SarychUI.ModifierHint = SarychUI.ModifierHint or {
    label = "Alt",
    color = "FFFFD700",
}

function SarychUI:GetModifierHintText()
    local hint = self.ModifierHint
    return "|c" .. hint.color .. hint.label .. "|r"
end

function SarychUI:FormatModifierHint(text)
    if type(text) ~= "string" then return text end
    if not string.find(text, "{SUI_MODIFIER}", 1, true) then return text end
    return (string.gsub(text, "{SUI_MODIFIER}", function() return self:GetModifierHintText() end))
end

function SarychUI:SetModifierHintLabel(label)
    if type(label) ~= "string" or label == "" or string.find(label, "[|{}\r\n]") then return false end
    if self.ModifierHint.label == label then return true end
    self.ModifierHint.label = label
    self._tExactCache = nil
    -- Modifier labels resolve at display time. Changing the key leaves the
    -- navigation, scroll position and current option instances intact.
    if self.NotifySarychUIOptionsChange then self:NotifySarychUIOptionsChange() end
    return true
end

-- Stable proxy so `local L = SarychUI.L` in modules always reads the active pack.
-- ApplyUILocale only swaps _localePack; it must NOT replace SarychUI.L.
-- Missing keys MUST return nil so `L["Key"] or "Русский fallback"` keeps working.
if not SarychUI._lProxyInstalled then
	SarychUI._lProxyInstalled = true
	SarychUI.L = setmetatable({}, {
		__index = function(_, key)
			local pack = SarychUI._localePack
			if type(pack) == "table" and pack[key] ~= nil then
				return SarychUI:FormatModifierHint(pack[key])
			end
			return nil
		end,
		__newindex = function(_, key, value)
			SarychUI._tExactCache = nil
			SarychUI._localePack = SarychUI._localePack or {}
			SarychUI._localePack[key] = value
		end,
	})
end

local VALID = {
	ruRU = true, enUS = true, esES = true, ukUA = true,
}

local DISPLAY_ORDER = {
	"ruRU", "enUS", "esES", "ukUA",
}

local DISPLAY_NAMES = {
	ruRU = "Русский",
	enUS = "English",
	esES = "Español",
	ukUA = "Українська",
}

-- Flag textures for language select (Texture widgets, not |T markup).
local FLAG_PATH = [[Interface\AddOns\SarychUI\media\flags\]]

function SarychUI.GetLocaleDisplayOrder()
	return DISPLAY_ORDER
end

function SarychUI.GetLocaleDisplayNames()
	return DISPLAY_NAMES
end

function SarychUI.GetLocaleFlagPath(code)
	if not SarychUI.IsValidUILocale(code) then
		return nil
	end
	return FLAG_PATH .. code .. ".tga"
end

function SarychUI.GetLocaleDisplayLabel(code)
	return DISPLAY_NAMES[code] or code
end

function SarychUI.IsValidUILocale(code)
	return type(code) == "string" and VALID[code] == true
end

local function NormalizeLocaleCode(code)
	if code == "enGB" then
		return "enUS"
	end
	if code == "esMX" then
		return "esES"
	end
	return code
end

local function LocaleFromSavedTable(db)
	if type(db) ~= "table" then
		return nil
	end
	local candidates = {
		db.uiLocale,
		db.global and db.global.uiLocale,
		db.global and db.global.general and db.global.general.uiLocale,
	}
	for i = 1, #candidates do
		local saved = NormalizeLocaleCode(candidates[i])
		if type(saved) == "string" and SarychUI.IsValidUILocale(saved) then
			return saved
		end
	end
	return nil
end

-- Read SavedVariables before AceDB init (available when TOC files run).
function SarychUI.ResolveSavedUILocale()
	local saved = LocaleFromSavedTable(SarychUIDB)
	if saved then
		return saved
	end
	local client = GetLocale and GetLocale() or "enUS"
	if client == "enGB" then
		client = "enUS"
	elseif client == "esMX" then
		client = "esES"
	end
	if SarychUI.IsValidUILocale(client) then
		return client
	end
	return "enUS"
end

function SarychUI:GetUILocale()
	local saved = LocaleFromSavedTable(self.db) or LocaleFromSavedTable(SarychUIDB)
	if saved then
		return saved
	end
	return SarychUI.ResolveSavedUILocale()
end

function SarychUI:SetUILocale(code)
	code = NormalizeLocaleCode(code)
	if not SarychUI.IsValidUILocale(code) then
		return false
	end
	local function writeGlobal(db)
		if type(db) ~= "table" then
			return
		end
		db.global = db.global or {}
		db.global.uiLocale = code
		db.global.general = db.global.general or {}
		db.global.general.uiLocale = code
	end
	if self.db then
		writeGlobal(self.db)
	end
	SarychUIDB = SarychUIDB or {}
	SarychUIDB.uiLocale = code
	writeGlobal(SarychUIDB)
	return true
end

local function DeepCopy(src)
	if type(src) ~= "table" then
		return src
	end
	local dst = {}
	for k, v in pairs(src) do
		dst[k] = DeepCopy(v)
	end
	return dst
end

-- Legacy concatenated descriptions need longest-prefix matching. Index only
-- eligible prefixes once per language; never scan the whole pack for a label.
local function BuildPrefixIndex(map)
	local index = {warnings = {}, notes = {}}
	local function Add(buckets, source)
		local head = string.sub(source, 1, 8)
		local bucket = buckets[head]
		if not bucket then bucket = {}; buckets[head] = bucket end
		bucket[#bucket + 1] = source
	end
	for source in pairs(map) do
		local n = #source
		if n >= 40 then Add(index.notes, source) end
		if n >= 12 and n <= 64
			and (string.find(source, "Внимание", 1, true) or string.find(source, "Пометка", 1, true))
			and (string.sub(source, -2) == "|r" or string.sub(source, -3) == "|r ") then
			Add(index.warnings, source)
		end
	end
	for _, buckets in pairs(index) do
		for _, bucket in pairs(buckets) do
			table.sort(bucket, function(a, b) return #a > #b end)
		end
	end
	return index
end

local function LookupPrefix(map, buckets, text)
	local bucket = buckets and buckets[string.sub(text, 1, 8)]
	if bucket then
		for i = 1, #bucket do
			local source = bucket[i]
			local n = #source
			if n < #text and string.sub(text, 1, n) == source then
				return map[source], n
			end
		end
	end
end

function SarychUI:ApplyUILocale(locale)
	locale = locale or self:GetUILocale()
	if not SarychUI.IsValidUILocale(locale) then
		locale = "enUS"
	end

	local base = self.Locales and self.Locales.enUS or {}
	local pack = (self.Locales and self.Locales[locale]) or base
	local L = DeepCopy(base)
	if locale == "ruRU" then
		-- TextKeys already contains the Russian translation. Seed it before
		-- explicit locale entries so an English fallback cannot mask it.
		-- Keep both T(key) and the stable L[key] proxy on the same values.
		local ruMap = self.UIMaps and self.UIMaps.ruRU or {}
		for key, source in pairs(self.TextKeys or {}) do
			L[key] = ruMap[source] or source
		end
	end
	if pack ~= base then
		for k, v in pairs(pack) do
			L[k] = v
		end
	end
	self._localePack = L
	-- Keep SarychUI.L as the stable proxy (installed at Locale.lua load).

	-- Russian source -> UI language map (hardcoded option strings)
	local map = {}
	if locale ~= "ruRU" then
		local enMap = self.UIMaps and self.UIMaps.enUS
		local locMap = self.UIMaps and self.UIMaps[locale]
		if type(enMap) == "table" then
			for ru, en in pairs(enMap) do
				map[ru] = en
			end
		end
		if type(locMap) == "table" and locale ~= "enUS" then
			for ru, tr in pairs(locMap) do
				map[ru] = tr
			end
		end
		-- Older options can pass already resolved Russian labels. Reuse the
		-- locale pack for these too, without duplicating every key in UIMaps.
		for key, source in pairs(self.Locales.ruRU or {}) do
			if type(source) == "string" and L[key] ~= nil and map[source] == nil then
				map[source] = L[key]
			end
		end
	end
	self._uiStringMap = map
	self._uiPrefixIndex = BuildPrefixIndex(map)
	self._activeUILocale = locale
	self._tExactCache = nil
	if self.Compatibility and self.Compatibility.InvalidateDllStatusCache then
		self.Compatibility:InvalidateDllStatusCache()
	end
	return locale
end

local function LookupMapped(map, text, prefixes)
	if not map or text == nil or text == "" then
		return nil
	end
	local hit = map[text]
	if hit then
		return hit
	end
	-- Texture markup prefix: |Tpath:size|t Label
	local tex, rest = string.match(text, "^(|T.-|[tT]%s*)(.*)$")
	if rest and rest ~= "" then
		local tr = LookupMapped(map, rest, prefixes)
		if tr then
			return tex .. tr
		end
	end
	-- Color prefix: |cAARRGGBB...
	local color, rest2 = string.match(text, "^(|c%x%x%x%x%x%x%x%x)(.*)$")
	if rest2 and rest2 ~= "" then
		local tr = LookupMapped(map, rest2, prefixes)
		if tr then
			return color .. tr
		end
	end
	-- Chat wheel labels: "Фраза 1 - текст"
	local num, tail = string.match(text, "^Фраза (%d+)( %- .+)$")
	if num then
		local phrase = map["Фраза " .. num] or ((map["Фраза "] or "Phrase ") .. num)
		local tailTr = map[tail]
		if phrase and tailTr then
			return phrase .. tailTr
		end
	end
	-- CVar / status lines: "Label: 0 -> 1" (single short line only).
	-- Addon notes contain "Автор:" / "Команды:" and must not be split here.
	if #text <= 96 and not string.find(text, "\n", 1, true) then
		local colon = string.find(text, ": ", 1, true)
		if colon and colon > 1 and colon <= 48 then
			local left = string.sub(text, 1, colon - 1)
			local tr = map[left]
			if tr then
				return tr .. string.sub(text, colon)
			end
		end
	end
	-- Prefix-aware: "Пометка:" / "Внимание:" labels (optionally followed by L[] text).
	local bestTr, bestLen = LookupPrefix(map, prefixes and prefixes.warnings, text)
	if bestTr then
		return bestTr .. string.sub(text, bestLen + 1)
	end
	-- Addon notes: static body + "Автор: Name\nВерсия: 1.0".
	-- Map keys usually include the trailing "Автор: " prefix.
	local authorLabel = "Автор: "
	local authorAt = string.find(text, authorLabel, 1, true)
	if authorAt and authorAt > 1 then
		local prefixWithAuthor = string.sub(text, 1, authorAt + #authorLabel - 1)
		local head = string.sub(text, 1, authorAt - 1)
		local headCore = string.gsub(head, "\n+$", "")
		local headTr = map[prefixWithAuthor] or map[head] or map[headCore]
			or map[headCore .. "\n\nАвтор: "] or map[headCore .. "\nАвтор: "]
		local tail = string.sub(text, authorAt)
		if map[prefixWithAuthor] or map[headCore .. "\n\nАвтор: "] or map[headCore .. "\nАвтор: "] then
			tail = string.sub(text, authorAt + #authorLabel)
		end
		tail = string.gsub(tail, "Автор: ", map["Автор: "] or "Author: ", 1)
		tail = string.gsub(tail, "Версия: ", map["Версия: "] or "Version: ", 1)
		tail = string.gsub(tail, "Неизвестен", map["Неизвестен"] or "Unknown")
		tail = string.gsub(tail, "Неизвестна", map["Неизвестна"] or "Unknown")
		if type(headTr) == "string" then
			return headTr .. tail
		end
		local noteTr, noteLen = LookupPrefix(map, prefixes and prefixes.notes, text)
		if noteTr then
			local rest = string.sub(text, noteLen + 1)
			rest = string.gsub(rest, "Автор: ", map["Автор: "] or "Author: ", 1)
			rest = string.gsub(rest, "Версия: ", map["Версия: "] or "Version: ", 1)
			return noteTr .. rest
		end
	end
	local enablePrefix = "Включить/выключить "
	if #text > #enablePrefix and string.sub(text, 1, #enablePrefix) == enablePrefix then
		local rest = string.sub(text, #enablePrefix + 1)
		local prefixTr = map[enablePrefix]
		if prefixTr then
			return prefixTr .. (map[rest] or rest)
		end
	end
	local openPrefixes = {
		"Открыть окно настроек ",
		"Открыть настройки ",
	}
	for i = 1, #openPrefixes do
		local prefix = openPrefixes[i]
		if #text > #prefix and string.sub(text, 1, #prefix) == prefix then
			local prefixTr = map[prefix]
			if prefixTr then
				return prefixTr .. string.sub(text, #prefix + 1)
			end
		end
	end
	-- Long notes / concatenated addon descriptions: longest mapped prefix.
	if #text >= 60 then
		local noteTr, noteLen = LookupPrefix(map, prefixes and prefixes.notes, text)
		if noteTr then
			local rest = string.sub(text, noteLen + 1)
			rest = string.gsub(rest, "Автор: ", map["Автор: "] or "Author: ", 1)
			rest = string.gsub(rest, "Версия: ", map["Версия: "] or "Version: ", 1)
			return noteTr .. rest
		end
	end
	return nil
end

-- Translate a hardcoded UI string (usually Russian source) into the active UI language.
-- Extra args are string.format replacements applied after lookup (templates with %s / %d).
function SarychUI:T(text, ...)
    local key = text
    local stable = type(key) == "string" and self.TextKeys and self.TextKeys[key] ~= nil
    local cached
    if stable and self._tExactCache then cached = self._tExactCache[key] end
    if cached ~= nil then
        if select("#", ...) > 0 then
            local ok, formatted = pcall(string.format, cached, ...)
            if ok then return formatted end
        end
        return cached
    end
    text = (self.TextKeys and self.TextKeys[text]) or text
    -- Only reverse already rendered labels. Stable templates can contain a
    -- literal gold Alt (e.g. the independent Alt + click announcements).
    if not stable and type(text) == "string" and string.find(text, "|c", 1, true) then
        local rendered = self:GetModifierHintText()
        local escaped = string.gsub(rendered, "(%W)", "%%%1")
        text = string.gsub(text, escaped, "{SUI_MODIFIER}")
    end
	if type(text) ~= "string" or text == "" then
		return text
	end
	local map = self._uiStringMap
	local pack = self._localePack
	local localePack = self.Locales and self.Locales[self._activeUILocale]
	local translated = type(localePack) == "table" and localePack[key] or nil
	if translated == nil then
		translated = LookupMapped(map, text, self._uiPrefixIndex)
	end
	if not translated then
		if type(pack) == "table" and (pack[key] ~= nil or pack[text] ~= nil) then
			translated = pack[key] or pack[text]
		else
			translated = text
		end
	end
	if translated == text and map and next(map) then
		local frags = {
			"При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации».",
			"Включение - сразу; выключение из списка Модификаций - после /reload.",
			"Включение - сразу; выключение - после /reload.",
			"Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI.",
			"будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload).",
			"будет убран из Интерфейс -> Модификации после перезагрузки (/reload).",
			"настройки недоступны. Проверьте Lua errors.",
			"обнаружена standalone-версия ",
			"обнаружена standalone-версия",
			"Включить/выключить ",
			"Открыть окно настроек ",
			"Открыть настройки ",
			"Автор: ",
			"Версия: ",
		}
		local out = text
		local changed
		for i = 1, #frags do
			local ru = frags[i]
			local tr = map[ru]
			if tr then
				local pos = string.find(out, ru, 1, true)
				if pos then
					out = string.sub(out, 1, pos - 1) .. tr .. string.sub(out, pos + #ru)
					changed = true
				end
			end
		end
		if changed then
			translated = out
		end
	end
	translated = self:FormatModifierHint(translated)
    -- Only stable settings keys are retained; player/chat strings cannot grow
    -- this cache. Locale and modifier changes invalidate the templates.
    if stable then
        self._tExactCache = self._tExactCache or {}
        self._tExactCache[key] = translated
    end
	if select("#", ...) > 0 then
		local ok, formatted = pcall(string.format, translated, ...)
		if ok then
			return formatted
		end
	end
	return translated
end

-- Cooltip / desc payloads: string or { {text, r, g, b}, ... }.
function SarychUI:TLines(value)
	if type(value) == "string" then
		return self:T(value)
	end
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	local n = #value
	if n == 0 then
		for k, v in pairs(value) do
			if type(v) == "string" then
				out[k] = self:T(v)
			else
				out[k] = v
			end
		end
		return out
	end
	for i = 1, n do
		local line = value[i]
		if type(line) == "string" then
			out[i] = self:T(line)
		elseif type(line) == "table" then
			local copy = {}
			for k, v in pairs(line) do
				copy[k] = v
			end
			if type(copy[1]) == "string" then
				copy[1] = self:T(copy[1])
			end
			if type(copy.text) == "string" then
				copy.text = self:T(copy.text)
			end
			out[i] = copy
		else
			out[i] = line
		end
	end
	for k, v in pairs(value) do
		if type(k) ~= "number" then
			out[k] = v
		end
	end
	return out
end

-- Rebuild Ace options trees that baked L["..."] strings at last GetOptions() call.
function SarychUI:RebuildLocalizedOptions()
	-- Tree not built yet: it will pick up the current locale when first requested.
	if not self._optionsTableBuilt then
		return
	end
	if type(self.AddModuleOptions) == "function" then
		self:AddModuleOptions()
	end
	if type(self.AddExtensionOptions) == "function" then
		self:AddExtensionOptions()
	end
	if type(self.AddAddOnOptions) == "function" then
		self._addonOptionsDirty = true
		self._addonOptionsBuilt = false
		self:AddAddOnOptions()
	end
	local AceDBOptions = LibStub and LibStub("AceDBOptions-3.0", true)
	local root = self._customOptionsRoot
	if AceDBOptions and self.db and root and root.args and root.args.general and root.args.general.args then
		local profileOpts = AceDBOptions:GetOptionsTable(self.db)
		if self.CustomizeProfileOptions then
			self:CustomizeProfileOptions(profileOpts)
		end
		profileOpts.name = self:T("Профили и перенос")
		profileOpts.order = 3
		root.args.general.args.profiles = profileOpts
	end
end

-- Register helpers for locale files
function SarychUI.RegisterLocale(code, tbl)
	if not SarychUI.IsValidUILocale(code) or type(tbl) ~= "table" then
		return
	end
	SarychUI.Locales[code] = tbl
end

function SarychUI.RegisterUIMap(code, tbl)
	if not SarychUI.IsValidUILocale(code) or type(tbl) ~= "table" then
		return
	end
	local dest = SarychUI.UIMaps[code]
	if type(dest) ~= "table" then
		dest = {}
		SarychUI.UIMaps[code] = dest
	end
	for k, v in pairs(tbl) do
		dest[(SarychUI.TextKeys and SarychUI.TextKeys[k]) or k] = v
	end
end
