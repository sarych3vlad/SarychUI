-- Whole UI profiles. Action bars/macros and account-wide history belong to Transfer.
local Data = SarychUI.ProfileData
local Codec = SarychUI.TransferEncode
local PREFIX = "SUI-P1:"
local MAX_TEXT, MAX_DATA = 300000, 1000000
local API = {}
SarychUI.ProfileTransfer = API

local function valid(value, depth, budget)
	budget.n = budget.n + 1
	if budget.n > 60000 or depth > 40 then return false end
	local kind = type(value)
	if kind == "table" then
		for k, v in pairs(value) do
			if (type(k) ~= "string" and type(k) ~= "number")
				or (type(k) == "number" and (k ~= k or math.abs(k) == math.huge))
				or not valid(v, depth + 1, budget) then return false end
		end
		return true
	end
	return kind == "boolean" or (kind == "string" and #value <= 65536)
		or (kind == "number" and value == value and math.abs(value) < math.huge)
end

local function validShape(value, schema)
	for k, default in pairs(schema) do
		local item = value[k]
		if item ~= nil and type(default) == "table" then
			if type(item) ~= "table" or not validShape(item, default) then return false end
		end
	end
	return true
end

function API.Export(name, checkpoint)
	local db = SarychUI.db
	if not db then return nil, "ui.profiles.invalid" end
	name = name or db:GetCurrentProfile()
	local profile
	if name == db:GetCurrentProfile() then
		SarychUI:SnapshotLinkedAddonProfiles()
		profile = db.profile
	else
		profile = db.profiles[name]
	end
	if type(profile) ~= "table" then return nil, "ui.profiles.invalid" end
	-- Inactive AceDB profiles may be sparse after logout.
	profile = Data.Copy(profile, checkpoint)
	Data.Fill(profile, SarychUI.defaults.profile)
	if not valid(profile, 1, { n = 0 }) then return nil, "ui.profiles.too_large" end
	local envelope = {
		version = 1, baseline = SarychUI.ProfileBaselineVersion, name = name,
		delta = Data.Diff(SarychUI.ProfileBaseline, profile, checkpoint) or { "patch", {} },
	}
	local meta = SarychUI.BuiltinProfileMeta and SarychUI.BuiltinProfileMeta[name]
	if meta then envelope.name = SarychUI:T(meta.displayName) end
	if not valid(envelope, 1, { n = 0 }) then return nil, "ui.profiles.too_large" end
	local serialized = Codec.Serialize(envelope, checkpoint)
	if #serialized > MAX_DATA then return nil, "ui.profiles.too_large" end
	local text = PREFIX .. Codec.Encode(serialized, checkpoint)
	if #text > MAX_TEXT then return nil, "ui.profiles.too_large" end
	return text
end

function API.Import(text, checkpoint)
	if type(text) ~= "string" or #text > MAX_TEXT then return nil, "ui.profiles.too_large" end
	text = text:gsub("%s", "")
	if text:sub(1, #PREFIX) ~= PREFIX then return nil, "ui.profiles.invalid" end
	local serialized = Codec.Decode(text:sub(#PREFIX + 1), MAX_DATA, checkpoint)
	if not serialized then return nil, "ui.profiles.invalid" end
	local envelope = Codec.Deserialize(serialized, checkpoint)
	if type(envelope) ~= "table" or not valid(envelope, 1, { n = 0 }) then return nil, "ui.profiles.invalid" end
	local baseline = SarychUI.ProfileBaselines[envelope.baseline]
    if envelope.version ~= 1 or not baseline then return nil, "ui.profiles.version" end
	local name = envelope.name
	if type(name) ~= "string" or #name > 128 or name:find("[%c|]") then return nil, "ui.profiles.invalid" end
	name = name:match("^%s*(.-)%s*$")
	if name == "" then return nil, "ui.profiles.invalid" end
	local ok, profile = pcall(Data.Patch, baseline, envelope.delta)
	if not ok or type(profile) ~= "table" or type(profile.modules) ~= "table"
		or type(profile.addons) ~= "table" or not valid(profile, 1, { n = 0 })
		or not validShape(profile, SarychUI.defaults.profile)
		or not validShape(profile, baseline) then return nil, "ui.profiles.invalid" end
	if envelope.baseline == 1 then Data.Fill(profile, SarychUI.ProfileV1Inherited) end
    Data.Fill(profile, SarychUI.defaults.profile)
    SarychUI:FilterProfileCapabilities(profile)
    local profiles = SarychUI.db.profiles
	local requested, suffix = name, 1
	while profiles[name] or SarychUI:IsBuiltinProfile(name) do
		suffix = suffix + 1
		name = requested .. " (" .. suffix .. ")"
	end
	profile._suiBaselineVersion = SarychUI.ProfileBaselineVersion
	profiles[name] = profile
	SarychUI:SetImportedProfile(name, true)
	SarychUI:SelectProfileForApply(name)
	return name
end

-- Compression is time-sliced on the game thread; no decoding on every paste keystroke.
local worker
local busy = false
function API.Run(work, finished)
	if busy then finished(nil, "ui.profiles.busy"); return end
	busy = true
	local started = debugprofilestop()
	local thread = coroutine.create(function()
		return work(function()
			if debugprofilestop() - started >= 4 then coroutine.yield() end
		end)
	end)
	worker = worker or CreateFrame("Frame")
	worker:Show()
	worker:SetScript("OnUpdate", function(self)
		started = debugprofilestop()
		local ok, result, err = coroutine.resume(thread)
		if not ok or coroutine.status(thread) == "dead" then
			self:SetScript("OnUpdate", nil)
			self:Hide()
			busy = false
			if not ok then result, err = nil, "ui.profiles.invalid" end
			finished(result, err)
		end
	end)
end
