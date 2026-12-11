-- One policy transport and lifecycle for the existing Classic/ElvUI adapters.
local P = {collectors={}, adapters={}, suspended={}, textures={}, dirty=true,
    fallback={pets=setmetatable({}, {__mode="k"}), totems=setmetatable({}, {__mode="k"})}}
SarychUI.NameplateNativePresentation = P
local CVAR = "sarychAppearanceLedger"
local function Backend()
    local root = _G.Sarych
    local v = root and root.Visuals
    local p = v and v.Presentation
    if not root or root.provider ~= "warcraft-lab" or root.apiVersion ~= 1
        or not v or v.provider ~= "warcraft-lab" or v.revision ~= 1
        or not p or p.provider ~= "warcraft-lab" or p.revision ~= 1 then return end
    for _, name in ipairs({"IsReady", "IsApplied", "Read", "Listen"}) do
        if type(p[name]) ~= "function" then return end
    end
    local ok, ready = pcall(p.IsReady)
    return ok and ready and p or nil
end
function P:Register(owner, collect) self.collectors[owner]=collect; self.dirty=true end
function P:RegisterAdapter(owner, callback) self.adapters[owner]=callback end
function P:Invalidate() self.dirty=true end
function P:SetSuspended(owner, value) self.suspended[owner]=value or nil;self.dirty=true end
function P:Enabled()
    return not self.shuttingDown and SarychUI.Compatibility and SarychUI.Compatibility:IsAwesomeWotlkEnabled()
end
function P:Available()
    local api=Backend()
    if not api or not self:Enabled() or self.desired==nil or self.overflow then self.active=false;return false end
    local ok, ready=pcall(api.IsApplied,self.desired)
    self.active=ok and ready == true
    return self.active
end
function P:Fallback(owner,root,value)
    local set=self.fallback[owner]
    if set and root then set[root]=value or nil end
end
function P:NeedsFallback(owner)
    if not self:Available() then return true end
    for root in pairs(self.fallback[owner]) do
        if root:IsShown() then return true end
        self.fallback[owner][root]=nil
    end
    return false
end
function P:Get(owner,root)
    if not self:Available() or self.suspended[owner] then return end
    local api=Backend()
    local ok,state=pcall(api.Read,root)
    if not ok or not state or state.owner~=owner then return end
    local texture=self.textures[owner .. ":" .. state.kind]
    if state.mode=="icons" and not texture then return end
    self:Fallback(owner,root,false)
    return state.mode, state.mode=="icons" and texture or nil, state.kind
end
function P:Guid(root)
    local api=Backend()
    if not api then return end
    local ok,state=pcall(api.Read,root)
    return ok and state and state.guid
end
function P:HasOwner(root)
    if not self:Available() then return false end
    local api=Backend()
    local ok,state=pcall(api.Read,root)
    return ok and state and state.owner ~= "" and state.owner ~= nil or false
end
function P:Notify(root)
    self:Available()
    if not root then
        for _,owner in ipairs({"pets","totems"}) do self.fallback[owner]=setmetatable({}, {__mode="k"}) end
    end
    local current
    local api=Backend()
    if root and api then
        local ok,state=pcall(api.Read,root)
        if ok and state then current=state.owner end
    end
    -- Release the former renderer before the current owner applies its view.
    for _,owner in ipairs({"totems","pets"}) do
        if owner~=current and self.adapters[owner] then self.adapters[owner](root) end
    end
    if current and self.adapters[current] then self.adapters[current](root) end
end
function P:InvalidateVisual(owner)
    self.painted=self.painted or {}
    self.painted[owner]=setmetatable({}, {__mode="k"})
end
function P:ForgetVisual(owner,root)
    if self.painted and self.painted[owner] then self.painted[owner][root]=nil end
    self:Fallback(owner,root,false)
end
function P:ShouldPaint(owner,root)
    local mode=self:Get(owner,root)
    if not mode then return true end
    local api=Backend()
    local state=api.Read(root)
    self.painted=self.painted or {}
    local cache=self.painted[owner]
    if not cache then self:InvalidateVisual(owner);cache=self.painted[owner] end
    local host=root.UnitFrame or root._suiClassicVisual
    if not host then return true end
    local previous=cache[root]
    if previous and previous.state==state and previous.host==host then return false end
    cache[root]={state=state,host=host}
    return true
end
function P:Sync()
    self.dirty=false
    local api=Backend()
    local visual=SarychUI.NativeAPI and SarychUI.NativeAPI.Visuals
    if not api or not visual then
        if self.listener then pcall(self.listener.Listen,"SarychUI",nil);self.listener=nil end
        self.active=false;return false
    end
    if not self:Enabled() and self.listener then
        pcall(self.listener.Listen,"SarychUI",nil);self.listener=nil
    elseif self:Enabled() and self.listener~=api then
        if self.listener then pcall(self.listener.Listen,"SarychUI",nil) end
        self.listener=api
        api.Listen("SarychUI",function(root) P:Notify(root) end)
    end
    local rows, textures, seen={},{},{}
    local function add(owner, identity, kind, mode, texture, target)
        if not mode or not identity or not kind then return end
        if seen[identity] then return end
        seen[identity]=true
        local code=mode=="icons" and "i" or mode=="hide" and "h" or "p"
        rows[#rows+1]=identity..":"..owner..":"..kind..":"..code..":"..(target and "1" or "0")
        textures[owner..":"..kind]=texture
    end
    if self:Enabled() then
        for _,owner in ipairs({"totems","pets"}) do
            local collect=self.collectors[owner]
            if collect and not self.suspended[owner] then
                collect(function(...) add(owner,...) end)
            end
        end
    end
    table.sort(rows)
    local value=table.concat(rows,";")
    if #value>32768 then value="";self.overflow=true else self.overflow=nil end
    self.textures=textures
    self.desired=value
    if visual:ReadCVarString(CVAR)~=value then
        if not visual:WriteCVar(CVAR,value) then self.desired=nil;self.active=false;return false end
    end
    if not self.logout then
        self.logout=CreateFrame("Frame")
        self.logout:RegisterEvent("PLAYER_LOGOUT")
        self.logout:SetScript("OnEvent",function() self.shuttingDown=true;self:Sync() end)
    end
    return self:Available()
end
function P:SyncIfDirty() if self.dirty then self:Sync() end end

-- Geometry invalidations are finite changes; movement follows native parenting.
function P:WatchGeometry(frame, callback)
    if not frame or not hooksecurefunc then return end
    self.watched=self.watched or setmetatable({}, {__mode="k"})
    if self.watched[frame] then return end
    self.watched[frame]=true
    local running=false
    local function changed()
        if running or not P:Available() then return end
        running=true;local ok,err=pcall(callback);running=false
        if not ok and geterrorhandler then geterrorhandler()(err) end
    end
    for _,method in ipairs({"SetSize","SetWidth","SetHeight","SetScale","SetPoint","SetParent","SetFrameLevel","SetAlpha"}) do
        if type(frame[method])=="function" then hooksecurefunc(frame,method,changed) end
    end
    if frame.HookScript then frame:HookScript("OnShow",changed);frame:HookScript("OnHide",changed) end
end
