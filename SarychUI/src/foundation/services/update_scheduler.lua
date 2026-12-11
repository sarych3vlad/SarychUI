-- Shared periodic updates for modules that need a single lightweight OnUpdate.
local Scheduler = { callbacks = {} }
SarychUI.UpdateScheduler = Scheduler

local frame = CreateFrame("Frame")
local running = false
local OnUpdate
local function Wake()
	if not running then frame:SetScript("OnUpdate", OnUpdate); running = true end
end
local function Idle()
	if running then frame:SetScript("OnUpdate", nil); running = false end
end
local queued, ready, free = {}, {}, {}
local function Release(entry)
	entry.callback, entry.payload = nil, nil
	if #free < 128 then free[#free + 1] = entry end
end
local function Invoke(callback, payload, key)
	local ok, err = pcall(callback, payload, key)
	if not ok then geterrorhandler()(err) end
end
OnUpdate = function(_, elapsed)
	-- Swap queues before callbacks: a nested request belongs to the next frame.
	-- CancelQueued can still cancel a sibling in the snapshot being processed.
	queued, ready = ready, queued
	for key, entry in pairs(ready) do
		ready[key] = nil
		local callback, payload = entry.callback, entry.payload
		Release(entry)
		Invoke(callback, payload, key)
	end
	for key, task in pairs(Scheduler.callbacks) do
		task.elapsed = task.elapsed + (elapsed or 0)
		if task.elapsed >= task.interval then
			task.elapsed = 0
			local ok, err = pcall(task.callback, GetTime())
			if not ok then geterrorhandler()(err) end
		end
	end
	if not next(queued) and not next(Scheduler.callbacks) then Idle() end
end

function Scheduler:RegisterUpdate(key, interval, callback)
	if not key or type(callback) ~= "function" then return end
	self.callbacks[key] = { interval = math.max(tonumber(interval) or 0.1, 0.01), elapsed = 0, callback = callback }
	Wake()
end

function Scheduler:UnregisterUpdate(key)
	self.callbacks[key] = nil
	if not next(self.callbacks) and not next(queued) and not next(ready) then Idle() end
end

function Scheduler:Queue(key, callback, payload)
	if key == nil or type(callback) ~= "function" then return end
	local entry = queued[key]
	if not entry then
		local count = #free
		entry = free[count]
		if entry then free[count] = nil else entry = {} end
		queued[key] = entry
	end
	entry.callback, entry.payload = callback, payload
	Wake()
end

function Scheduler:CancelQueued(key)
	local entry = queued[key]
	if entry then queued[key] = nil; Release(entry) end
	entry = ready[key]
	if entry then ready[key] = nil; Release(entry) end
	if not next(self.callbacks) and not next(queued) and not next(ready) then Idle() end
end

function Scheduler:Shutdown()
	for key, entry in pairs(queued) do queued[key] = nil; Release(entry) end
	for key, entry in pairs(ready) do ready[key] = nil; Release(entry) end
	for key in pairs(self.callbacks) do self.callbacks[key] = nil end
	Idle()
end
