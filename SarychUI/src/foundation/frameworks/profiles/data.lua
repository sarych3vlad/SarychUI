-- Profile values are plain data. Collections are seeded once, never registered
-- as new AceDB defaults: deleting a spell must survive save/reload.
local Data = {}
SarychUI.ProfileData = Data

function Data.Copy(value, checkpoint)
	if type(value) ~= "table" then return value end
	if checkpoint then checkpoint() end
	local out = {}
	for k, v in pairs(value) do out[k] = Data.Copy(v, checkpoint) end
	return out
end

function Data.Overlay(base, overlay)
	if type(overlay) ~= "table" then return Data.Copy(base) end
	if type(base) ~= "table" then return Data.Copy(overlay) end
	local out = Data.Copy(base)
	for k, v in pairs(overlay) do
		out[k] = type(v) == "table" and Data.Overlay(out[k], v) or v
	end
	return out
end

function Data.Fill(target, defaults)
	if type(defaults) ~= "table" then return target end
	if type(target) ~= "table" then target = {} end
	for k, v in pairs(defaults) do
		if k ~= "*" and k ~= "**" then
			if type(v) == "table" then target[k] = Data.Fill(target[k], v)
			elseif target[k] == nil then target[k] = v end
		end
	end
	return target
end

-- Update only the existing default schema, not user-defined collection members.
function Data.Project(schema, source)
	local out = {}
	for k, v in pairs(schema) do
		local replacement = source and source[k]
		if type(v) == "table" then
			out[k] = Data.Project(v, type(replacement) == "table" and replacement or nil)
		else
			if replacement == nil then replacement = v end
			out[k] = replacement
		end
	end
	return out
end

-- Explicit operations distinguish false, empty tables and deleted entries.
function Data.Diff(base, value, checkpoint)
	if checkpoint then checkpoint() end
	if type(base) ~= "table" or type(value) ~= "table" then
        -- Older exports round numbers through Lua 5.1 tostring. Do not send
        -- hundreds of unrepresentable colour/anchor differences back out.
        if base ~= value and type(base) == "number" and type(value) == "number"
            and tostring(base) == tostring(value) then return nil end
		if base ~= value then return { "set", Data.Copy(value, checkpoint) } end
		return nil
	end
	local changes = {}
	for k, v in pairs(value) do
		local delta = Data.Diff(base[k], v, checkpoint)
		if delta then changes[k] = delta end
	end
	for k in pairs(base) do if value[k] == nil then changes[k] = { "delete" } end end
	if next(changes) then return { "patch", changes } end
end

function Data.Patch(base, delta, depth)
	depth = (depth or 0) + 1
	assert(depth <= 40 and type(delta) == "table", "invalid delta")
	if delta[1] == "delete" then return nil end
	if delta[1] == "set" then return Data.Copy(delta[2]) end
	assert(delta[1] == "patch" and type(delta[2]) == "table", "invalid delta")
	local out = type(base) == "table" and Data.Copy(base) or {}
	for k, v in pairs(delta[2]) do out[k] = Data.Patch(out[k], v, depth) end
	return out
end
