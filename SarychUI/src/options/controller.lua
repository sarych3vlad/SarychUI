-- SarychUI Options Core - custom Details-like settings (perf-first).
-- AceConfig tables = DATA only. No AceGUI visuals. No ENP in this window.
local SUI = SarychUI
local ADDON_NAME = "SarychUI"

SUI.OptionsCore = SUI.OptionsCore or {}
local OC = SUI.OptionsCore

local pairs = pairs
local ipairs = ipairs
local type = type
local tostring = tostring
local tonumber = tonumber
local tinsert = table.insert
local sort = table.sort
local pcall = pcall
local math = math
local CreateFrame = SarychUI.OptionsPool and SarychUI.OptionsPool.CreateFrame or CreateFrame

local T = SUI.OptionsTheme
local R = SUI.OptionsRenderer
local OW = SUI.OptionsWindow

OC._sections = OC._sections or {}
OC._sectionOrder = OC._sectionOrder or {}
OC._tabState = OC._tabState or {} -- [sectionId] = tabKey
OC._subTabState = OC._subTabState or {} -- [sectionId .. "/" .. tabKey] = subTabKey
OC._addonListSelected = nil -- selected addon key inside Аддоны -> Список
OC._addonListTabState = OC._addonListTabState or {} -- [addonKey] = nested tab key
OC._addonListScroll = 0 -- left list vertical scroll offset
OC._extensionAddonView = OC._extensionAddonView or "extensions"
OC._twoPaneSelected = OC._twoPaneSelected or {} -- [pathKey] = selected child key
OC._twoPaneScroll = OC._twoPaneScroll or {} -- [pathKey] = scroll offset
OC._currentId = nil
OC._currentTabKey = nil
OC._currentSubTabKey = nil
OC._open = false
OC._navBuilt = false
OC._structureDirty = true


local function Safe(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, a = pcall(fn, ...)
	if ok then return a end
	return nil
end

local function ResolveName(opt)
	if not opt then return "" end
	local n = opt.name
	if type(n) == "function" then n = Safe(n) end
	n = n and tostring(n) or ""
	if n ~= "" and SUI and SUI.T then
		n = SUI:T(n)
	end
	return n
end

local function IsHidden(opt)

	if not opt then return true end
	local h = opt.hidden
	if type(h) == "function" then
		local hidden = Safe(h) and true or false
		-- Recorded while rendering so an appearing/vanishing tab rebuilds the page.
		OC:WatchHidden(opt, nil, hidden)
		return hidden
	end
	return h and true or false
end

-----------------------------------------------------------------------
-- Data source
-----------------------------------------------------------------------
function OC:GetRootOptionsTable()
	if SUI._customOptionsRoot then
		return SUI._customOptionsRoot
	end
	local reg = LibStub and LibStub("AceConfigRegistry-3.0", true)
	if not reg or not reg.GetOptionsTable then
		return nil
	end
	return reg:GetOptionsTable(ADDON_NAME, "dialog", "SarychUIOptionsCore")
end

local function SortedGroupArgs(args, includeHidden)
	local list = {}
	if type(args) ~= "table" then return list end
	for k, v in pairs(args) do
		if type(v) == "table" and v.type == "group" and not v.inline and (includeHidden or not IsHidden(v)) then
			tinsert(list, { key = k, order = tonumber(v.order) or 100, opt = v })
		end
	end
	sort(list, function(a, b)
		if a.order == b.order then return tostring(a.key) < tostring(b.key) end
		return a.order < b.order
	end)
	return list
end

-- Nested groups that should become content tabs (not left-nav children).
function OC:GetTabGroups(opt, includeHidden)
	if not opt or type(opt.args) ~= "table" then return {} end
	if opt.childGroups == "tree" then return {} end
	local groups = SortedGroupArgs(opt.args, includeHidden)
	if #groups < 1 then return {} end
	if opt.childGroups == "tab" or opt.childGroups == "tabs" or #groups >= 2 then
		for _, g in ipairs(groups) do
			g.label = ResolveName(g.opt)
		end
		return groups
	end
	return {}
end

-----------------------------------------------------------------------
-- Section registry (SarychUI only - never ENP)
-----------------------------------------------------------------------
function OC:ClearSections()
	for k in pairs(self._sections) do
		self._sections[k] = nil
	end
	for i = #self._sectionOrder, 1, -1 do
		self._sectionOrder[i] = nil
	end
	self._navBuilt = false
end

function OC:RegisterSection(id, data)
	if not id or not data then return end
	if not self._sections[id] then
		tinsert(self._sectionOrder, id)
	end
	self._sections[id] = data
end

function OC:BuildSectionsFromAce()

	self:ClearSections()

	local root = self:GetRootOptionsTable()
	if root and root.args then
		local tops = SortedGroupArgs(root.args)
		-- Also include top-level groups that SortedGroupArgs already filters.
		-- Re-scan tops from root.args with group type (SortedGroupArgs skips inline).
		for _, top in ipairs(tops) do
			local topId = "sui:" .. top.key
			local childGroups = top.opt.childGroups
			local children = SortedGroupArgs(top.opt.args)

			-- Both lists share one navigation item; their Ace paths stay separate.
			if top.key == "addons" then
				-- Available through the switcher inside the Extensions list.
			elseif top.key == "extensions" then
				local listKey = top.opt.args and (top.opt.args.ported and "ported" or top.opt.args.registered and "registered")
				local list = listKey and top.opt.args[listKey]
				self:RegisterSection(topId, {
					id = topId,
					label = ResolveName(top.opt),
					depth = 0,
					opt = list or top.opt,
					path = list and { top.key, listKey } or { top.key },
					isAddonList = true,
				})
			-- Left nav: children of tree/src/modules/general become nav items.
			-- Система (system) stays one nav item with content tabs.
			elseif #children > 0 and (childGroups == "tree" or top.key == "modules" or top.key == "general") then
				self:RegisterSection(topId, {
					id = topId,
					label = ResolveName(top.opt),
					depth = 0,
					opt = top.opt,
					path = { top.key },
					isParent = true,
				})
				for _, child in ipairs(children) do
					local childId = topId .. "/" .. child.key
					local navTip = child.opt and child.opt.suiNavTip
					if type(navTip) ~= "string" or navTip == "" then
						navTip = nil
					end
					self:RegisterSection(childId, {
						id = childId,
						label = ResolveName(child.opt),
						depth = 1,
						opt = child.opt,
						path = { top.key, child.key },
						navTip = navTip,
					})
				end
			else
				self:RegisterSection(topId, {
					id = topId,
					label = ResolveName(top.opt),
					depth = 0,
					opt = top.opt,
					path = { top.key },
				})
			end
		end
	else
		self:RegisterSection("sui:fallback", {
			id = "sui:fallback",
			label = "SarychUI",
			depth = 0,
			opt = { type = "group", args = {}, name = "ui.options_60b22f8754" },
			path = {},
		})
	end

	self._structureDirty = false

end

function OC:RebuildNav()

	local OW = SUI.OptionsWindow
	if not OW then return end
	OW:CreateRoot()
	OW:ClearNav()
	for _, id in ipairs(self._sectionOrder) do
		local sec = self._sections[id]
		if sec then
			OW:AddNavItem(id, sec.label, sec.depth or 0, function(clickedId)
				OC:SelectSection(clickedId)
			end, sec.navTip)
		end
	end
	self._navBuilt = true

end

function OC:InvalidateStructure()
	self._structureDirty = true
	self._navBuilt = false
	if SUI.OptionsSearch then SUI.OptionsSearch:Invalidate() end
end

-----------------------------------------------------------------------
-- Content render (section + optional tabs)
-----------------------------------------------------------------------
function OC:_RenderContent()
	local id = self._currentId
	local sec = id and self._sections[id]
	if not sec then
		return
	end

	local OW = SUI.OptionsWindow
	local R = SUI.OptionsRenderer
	if not OW or not R then
		return
	end

	-- AceConfig inheritance (parent get/set/disabled) needs the live root table.
	local root = self:GetRootOptionsTable()
	if type(root) == "function" then
		local ok, tbl = pcall(root, "dialog", "SarychUIOptionsCore")
		if ok and type(tbl) == "table" then
			root = tbl
		end
	end
	if type(root) == "table" then
		SUI._activeAceOptionsRoot = root
	end
	SUI._activeOptionsCore = self

	local opt = sec.opt
	local sharedPreview = opt and opt.suiSharedPreview and #self:GetTabGroups(opt) > 0 and opt.suiSharedPreview or nil
	OW:ClearContent(sharedPreview)
	local child = OW.contentChild
	if child then
		local sw = OW.contentScroll and OW.contentScroll:GetWidth()
		if not sw or sw < 80 then
			sw = (OW.GetScrollPixelWidth and OW:GetScrollPixelWidth()) or 680
		end
		child:SetWidth(math.max(200, sw))
	end

	local path = sec.path or {}

	OW:SetFooterGlow(id == "sui:general/overview")

	-- Extensions and embedded addons use the same two-pane page.
	if sec.isAddonList or id == "sui:addons" or id == "sui:src/vendor/addons/ported" then
		local switcher
		if id == "sui:extensions" then
			local addonRoot = type(root) == "table" and root.args and root.args.addons
			local ported = addonRoot and addonRoot.args and addonRoot.args.ported
			local view = self._extensionAddonView == "addons" and ported and "addons" or "extensions"
			if view == "addons" then
				opt, path = ported, { "addons", "ported" }
			end
			switcher = {
				active = view,
				tabs = {
					{ key = "extensions", label = SUI.L["Extensions_Title"] },
					{ key = "addons", label = ResolveName(addonRoot) },
				},
				onSelect = function(viewKey) OC:SelectExtensionAddonView(viewKey) end,
			}
		end
		if switcher then
			OW:SetTabs(switcher.tabs, switcher.active, switcher.onSelect)
		else
			OW:HideTabs()
		end
		OW:SetSubTabs(nil)
		self._currentTabKey = nil
		self._currentSubTabKey = nil
		R:RenderTwoPaneAddonList(OW.contentChild, opt, path)

		return
	end

	local tabs = self:GetTabGroups(opt)
	local tabBarExtra = opt and (opt.suiTabBarExtras or opt.suiTabBarExtra) or nil

	if #tabs > 0 then
		local saved = self._tabState[id]
		local activeKey = self._currentTabKey
		if not activeKey then
			activeKey = saved
		end
		local found
		for _, tab in ipairs(tabs) do
			if tab.key == activeKey then found = tab break end
		end
		if not found then
			activeKey = tabs[1].key
			found = tabs[1]
		end
		self._currentTabKey = activeKey
		self._tabState[id] = activeKey

		-- Keep the module master at the far right, then append active-tab controls.
		local activeTabExtra = found and found.opt and (found.opt.suiTabBarExtras or found.opt.suiTabBarExtra) or nil
		local effectiveTabBarExtra = {}
        local seen = {}
        local function AppendExtras(extras)
            if not extras then return end
            local list = extras.type and { extras } or extras
            for _, item in ipairs(list) do
                if not seen[item] then
                    seen[item] = true
                    effectiveTabBarExtra[#effectiveTabBarExtra + 1] = item
                end
            end
        end
        AppendExtras(tabBarExtra)
        AppendExtras(activeTabExtra)

		OW:SetTabs(opt.suiHideSingleTab and #tabs == 1 and {} or tabs, activeKey, function(tabKey)
			if OC._currentTabKey == tabKey then
				return
			end
			OC._currentTabKey = tabKey
			OC._tabState[id] = tabKey
			OC._currentSubTabKey = nil -- resolve from saved subtab state for new tab
			OC:RenderCurrentContent()
		end, effectiveTabBarExtra)
		OW:SetTabBarPreview(found.opt and found.opt.suiTabBarPreview)
		OW:SetTabBarStatus(found.opt and found.opt.suiTabBarStatus, activeKey)
		OW:SetSharedPreview(sharedPreview, opt.suiLayoutPreviewNotice)

		local tabPath = {}
		for i = 1, #path do tabPath[i] = path[i] end
		tinsert(tabPath, found.key)
		if found.opt.suiInlineTabs then
			OW:SetSubTabs(nil)
			local filter = found.opt.suiInlineTabFilter
			local edit
			local function RenderTabs()
				local section = found.opt
				if section._filterView then section = section._filterView(self, tabPath) end
				R:RenderSection(OW.contentChild, section, tabPath, edit)
			end
			if filter then
				edit = SUI.OptionsWidgets:TabFilter(OW.contentChild, SUI:T(filter.name), filter.get, function(text)
					if self._currentId ~= id or self._currentTabKey ~= activeKey then return end
					filter.set(nil, text)
					self:RenderInlineBranch(tabPath, function()
						SUI.OptionsWidgets:CloseOpenDropdown({fromClearContent=true})
						-- Keep the focused edit box alive while rebuilding its sibling tabs.
						edit:ClearAllPoints()
						local pool = SUI.OptionsPool
						pool:Own(nil, edit)
						pool:ReleaseChildren(OW.contentChild)
						pool:Own(OW.contentChild, edit)
						OW.contentScroll:SetVerticalScroll(0)
						RenderTabs()
					end)
				end)
				-- Measure the complete category row even when reopening a filtered view.
				edit._fullTabs = self:GetTabGroups(found.opt, true)
			end
			RenderTabs()
			return
		end
		if sharedPreview and SUI[sharedPreview] and SUI[sharedPreview].SetSelectedGroup then
			SUI[sharedPreview]:SetSelectedGroup(nil)
		end

		-- Two-pane list tabs (e.g. Миникарта -> Кнопки аддонов).
		if found.opt and found.opt.suiTwoPane then
			OW:SetSubTabs(nil)
			self._currentSubTabKey = nil
			R:RenderTwoPaneAddonList(OW.contentChild, found.opt, tabPath)

			return
		end

		-- Second-level subtabs inside the selected tab (non-inline groups only).
		local subtabs = self:GetTabGroups(found.opt)
		if #subtabs > 0 then
			local subStateKey = id .. "/" .. activeKey
			local savedSub = self._subTabState[subStateKey]
			local subKey = self._currentSubTabKey or savedSub
			local subFound
			for _, st in ipairs(subtabs) do
				if st.key == subKey then subFound = st break end
			end
			if not subFound then
				subKey = subtabs[1].key
				subFound = subtabs[1]
			end
			self._currentSubTabKey = subKey
			self._subTabState[subStateKey] = subKey

			local subPath = {}
			for i = 1, #tabPath do subPath[i] = tabPath[i] end
			tinsert(subPath, subFound.key)

			-- Subtab two-pane with shared header (Ауры -> Настройки заклинаний):
			-- add-spell row first, then type subtabs in content, then two-pane list.
			if found.opt and found.opt.suiTopControlsAboveSubtabs then
				OW:SetSubTabs(nil)
				local child = OW.contentChild
				local contentPad = (T and T.sizes and T.sizes.contentPad) or 4
				local y = -contentPad
				local controls = {}
				for key, opt in pairs(found.opt.args or {}) do
					if type(opt) == "table" and opt.type and opt.type ~= "group" then
						tinsert(controls, { key = key, opt = opt, order = tonumber(opt.order) or 100 })
					end
				end
				sort(controls, function(a, b) return a.order < b.order end)
				for _, entry in ipairs(controls) do
					local controlPath = {}
					for i = 1, #tabPath do controlPath[i] = tabPath[i] end
					tinsert(controlPath, entry.key)
					y = R:RenderControl(child, entry.key, entry.opt, controlPath, y, contentPad)
				end
				local barHeight = OW:RenderInlineSubTabs(child, y - T.sizes.tabContentGap, subtabs, subKey, function(nextKey)
					if OC._currentSubTabKey == nextKey then return end
					OC._currentSubTabKey = nextKey
					OC._subTabState[subStateKey] = nextKey
					OC:RenderCurrentContent()
				end) or 0
				local host = CreateFrame("Frame", nil, child, nil, "controller:1")
				host:SetPoint("TOPLEFT", child, "TOPLEFT", 0, y - barHeight - 2 * T.sizes.tabContentGap)
				host:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, y - barHeight - 2 * T.sizes.tabContentGap)
				host:SetWidth(child:GetWidth())
				R:RenderSection(host, subFound.opt, subPath)
				child:SetHeight(math.max(40, -(y - barHeight - 2 * T.sizes.tabContentGap) + (host:GetHeight() or 40) + contentPad))
			elseif subFound.opt and subFound.opt.suiTwoPane then
				OW:SetSubTabs(nil) -- subtabs live inside content, under the add block
				local theme = SUI.OptionsTheme
				local contentPad = (theme and theme.sizes and theme.sizes.contentPad) or 4
				local y = -contentPad
				local child = OW.contentChild

				-- Shared parent controls (add spell one-row).
				if found.opt and type(found.opt.args) == "table" then
					local shared = {}
					for k, v in pairs(found.opt.args) do
						if type(v) == "table" and v.type then
							local isTabGroup = v.type == "group" and not v.inline and not v.dialogInline and not v.guiInline
							if not isTabGroup then
								tinsert(shared, { key = k, order = tonumber(v.order) or 100, opt = v })
							end
						end
					end
					sort(shared, function(a, b)
						if a.order == b.order then return tostring(a.key) < tostring(b.key) end
						return a.order < b.order
					end)
					for _, entry in ipairs(shared) do
						local childPath = {}
						for i = 1, #tabPath do childPath[i] = tabPath[i] end
						tinsert(childPath, entry.key)
						y = R:RenderControl(child, entry.key, entry.opt, childPath, y, contentPad)
					end
					y = y - T.sizes.rowGap
				end

				-- Type subtabs (cc / cast / ...) under the add block.
				local subBarH = 0
				if OW.RenderInlineSubTabs then
					subBarH = OW:RenderInlineSubTabs(child, y, subtabs, subKey, function(subTabKey)
						if OC._currentSubTabKey == subTabKey then
							return
						end
						OC._currentSubTabKey = subTabKey
						OC._subTabState[subStateKey] = subTabKey
						OC:RenderCurrentContent()
					end) or 0
				end
				y = y - subBarH - T.sizes.tabContentGap

				local listOpt = { type = "group", args = {} }
				if type(subFound.opt.args) == "table" then
					for k, v in pairs(subFound.opt.args) do
						listOpt.args[k] = v
					end
				end
				-- Host frame for the two-pane so it starts below add+subtabs.
				local listHost = CreateFrame("Frame", nil, child, nil, "controller:2")
				listHost:SetPoint("TOPLEFT", child, "TOPLEFT", 0, y)
				listHost:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, y)
				local hostW = child:GetWidth()
				if hostW and hostW > 80 then
					listHost:SetWidth(hostW)
				end
				R:RenderTwoPaneAddonList(listHost, listOpt, subPath)
				-- Keep page height = scroll viewport so only the two panes scroll.
				local scrollH = (OW.contentScroll and OW.contentScroll:GetHeight()) or 0
				if scrollH > 40 then
					child:SetHeight(scrollH)
				else
					local lh = listHost:GetHeight() or 40
					child:SetHeight(math.max(40, -y + lh))
				end
				if OW.SetContentScrollLocked then
					OW:SetContentScrollLocked(true)
				end
			else
				OW:SetSubTabs(subtabs, subKey, function(subTabKey)
					if OC._currentSubTabKey == subTabKey then
						return
					end
					OC._currentSubTabKey = subTabKey
					OC._subTabState[subStateKey] = subTabKey
					OC:RenderCurrentContent()
				end)
				R:RenderSection(OW.contentChild, subFound.opt, subPath)
			end
		else
			OW:SetSubTabs(nil)
			self._currentSubTabKey = nil
			R:RenderSection(OW.contentChild, found.opt, tabPath)
		end
	elseif tabBarExtra then
		-- No content tabs, but enable (and maybe other extras) stay on the tab bar.
		-- If the module is on, render root inline blocks / controls in the body.
		-- If everything is hidden (module off), show the disabled notice on the bar.
		OW:SetTabs({}, nil, nil, tabBarExtra)
		self._currentTabKey = nil
		self._currentSubTabKey = nil

		local hasVisibleContent = false
		if opt and type(opt.args) == "table" then
			for k, v in pairs(opt.args) do
				if k ~= "disabledNotice" and type(v) == "table" and v.type and not IsHidden(v) then
					hasVisibleContent = true
					break
				end
			end
		end

		if hasVisibleContent then
			local title = opt and opt.suiTabBarTitle
			if type(title) == "function" then
				local ok, v = pcall(title)
				title = ok and v or nil
			end
			if type(title) ~= "string" or title == "" then
				title = nil
			end
			OW._tabBarNoticeText = title
			if title and OW.SetTabBarNotice then
				OW:SetTabBarNotice(title, opt.suiTitleAccent)
			elseif OW.ClearTabBarNotice then
				OW:ClearTabBarNotice()
			end
			if opt.suiTwoPane then
				R:RenderTwoPaneAddonList(OW.contentChild, opt, path)
			else
				R:RenderSection(OW.contentChild, opt, path)
			end
		else
			local notice
			if opt and opt.args and opt.args.disabledNotice then
				local n = opt.args.disabledNotice.name
				if type(n) == "function" then
					local ok, v = pcall(n)
					notice = ok and v or nil
				else
					notice = n
				end
			end
			notice = notice or (SUI.L and SUI.L["Module_Disabled_Notice"])
				or SarychUI:T("ui.options_135ba7633b")
			OW._tabBarNoticeText = notice
			if OW.SetTabBarNotice then
				OW:SetTabBarNotice(notice)
			end
			if OW.contentChild then
				OW.contentChild:SetHeight(1)
			end
		end
	else
		OW:HideTabs()
		self._currentTabKey = nil
		self._currentSubTabKey = nil
		if opt and opt.suiTwoPane then
			R:RenderTwoPaneAddonList(OW.contentChild, opt, path)
		else
			R:RenderSection(OW.contentChild, opt, path)
		end
	end

end

function OC:RenderCurrentContent()
	if SUI.OptionsSearch then SUI.OptionsSearch:CancelReveal() end
	if self._rendering then
		return
	end
	if SUI.OptionsWindow then SUI.OptionsWindow:ClearTabBarPreview() end
	if SUI.OptionsWindow then SUI.OptionsWindow:ClearTabBarStatus() end
	if self._scrollRestoreDriver then
		self._scrollRestoreDriver:SetScript("OnUpdate", nil)
		self._scrollRestoreDriver:Hide()
	end
	if SUI.OptionsWindow and SUI.OptionsWindow._pageBackgroundArt then
		SUI.OptionsWindow._pageBackgroundArt:Hide()
	end
	if SUI.OptionsWindow and SUI.OptionsWindow._pageCornerImage then
		SUI.OptionsWindow._pageCornerImage:Hide()
	end
	if SUI.OptionsWindow and SUI.OptionsWindow._pageBottomImage then
		SUI.OptionsWindow._pageBottomImage:Hide()
	end
	self._rendering = true
	local renderingWindow = SUI.OptionsWindow
	if renderingWindow then
		renderingWindow._contentRendering = true
		if renderingWindow.UpdateContentScrollbar then renderingWindow.UpdateContentScrollbar() end
	end
	-- Destroying the page must drop the typing guard; otherwise later refreshes
	-- stay deferred forever and leftover FlushPending can rebuild the new page.
	SUI._optionsTextEditing = nil
	SUI._pendingOptionsRefresh = nil
	self._pendingSmartRefresh = nil
	-- Everything the page asks about hidden() while drawing lands in this snapshot.
	self._hiddenWatch = {}
	self._hiddenDetailSnapshot = nil
	local ok, err = pcall(self._RenderContent, self)
	self._hiddenSnapshot = self._hiddenWatch
	self._hiddenWatch = nil
	self._rendering = false
	if renderingWindow then
		renderingWindow._contentRendering = nil
		if renderingWindow.UpdateContentScrollbar then renderingWindow.UpdateContentScrollbar() end
	end
	if not ok then
		geterrorhandler()(err)
	end
end

-----------------------------------------------------------------------
-- Shared dependency mechanism
--
-- Every set() funnels into OnSettingChanged, so no module has to refresh the
-- window by hand. One coalesced pass per frame decides between:
--   * rebuild - the set of visible controls changed (hidden() flipped somewhere)
--   * sync    - same controls, only values / disabled / dynamic labels moved
-----------------------------------------------------------------------
function OC:WatchHidden(opt, info, hidden)
	local watch = self._hiddenWatch
	if not watch then return end
	watch[#watch + 1] = { opt = opt, info = info, hidden = hidden and true or false }
end

-- Panels that redraw independently (two-pane detail, its nested tabs) capture
-- their own snapshot. Nested captures join the one already recording.
function OC:BeginHiddenCapture()
	if self._hiddenWatch then
		return nil
	end
	self._hiddenWatch = {}
	return true
end

function OC:EndHiddenCapture(token)
	if not token then return end
	self._hiddenDetailSnapshot = self._hiddenWatch
	self._hiddenWatch = nil
end

-- Inline tab switches replace only their branch. Drop its old dependency
-- checks too, otherwise a hidden control on the previous tab can rebuild
-- the entire page on the next setting change.
function OC:RenderInlineBranch(path, render)
	if SUI.OptionsSearch then SUI.OptionsSearch:Dismiss() end
	if SUI.OptionsSearch then SUI.OptionsSearch:CancelReveal() end
	if self._rendering then return end
	self._rendering = true
	self._hiddenWatch = {}
	local ok, err = pcall(render)
	local captured = self._hiddenWatch
	self._hiddenWatch = nil
	local watch = {}
	local unscoped = {}
	local function Append(entry)
		local index = not entry.info and unscoped[entry.opt]
		if index then watch[index] = entry; return end
		watch[#watch + 1] = entry
		if not entry.info then unscoped[entry.opt] = #watch end
	end
	local function AppendOutsideBranch(entries)
		for _, entry in ipairs(entries or {}) do
			local inside = entry.info ~= nil
			for i, key in ipairs(path) do
				if not entry.info or entry.info[i] ~= key then inside = false; break end
			end
			if not inside then Append(entry) end
		end
	end
	AppendOutsideBranch(self._hiddenSnapshot)
	AppendOutsideBranch(self._hiddenDetailSnapshot)
	for _, entry in ipairs(captured) do Append(entry) end
	self._hiddenSnapshot, self._hiddenDetailSnapshot = watch, nil
	self._rendering = false
	if not ok then geterrorhandler()(err) end
end

local function WatchChanged(watch)
	if not watch then return false end
	local R = SUI.OptionsRenderer
	if not R or not R.EvalHidden then return false end
	for i = 1, #watch do
		local entry = watch[i]
		if R.EvalHidden(entry.opt, entry.info) ~= entry.hidden then
			return true
		end
	end
	return false
end

function OC:HiddenStateChanged()
	return WatchChanged(self._hiddenSnapshot) or WatchChanged(self._hiddenDetailSnapshot)
end

-- True while the user is mid-gesture: rebuilding now would eat the interaction.
local function ColorEditing()
	local widgets = SUI.OptionsWidgets
	return widgets and widgets.IsColorPickerOpen and widgets:IsColorPickerOpen()
end

local function InteractionBusy()
	if ColorEditing() then return true end
	if SUI.IsOptionsInteractBusy and SUI.IsOptionsInteractBusy() then
		return true
	end
	local W = SUI.OptionsWidgets
	if W and W.IsDropdownOpen and W:IsDropdownOpen() then
		return true
	end
	return false
end

function OC:SmartRefresh()
	self._pendingSmartRefresh = nil
	if self._rendering or not self:IsOpen() then
		return
	end
	if SUI.IsPlayerInCombat and SUI:IsPlayerInCombat() then
		SUI._pendingOptionsRefresh = true
		return
	end
	if InteractionBusy() then
		-- Retried from the text-edit / slider / dropdown release paths.
		SUI._pendingOptionsRefresh = true
		return
	end
	SUI._pendingOptionsRefresh = nil
	if self._forceSmartRebuild or self._structureDirty or not self._navBuilt
		or self:HiddenStateChanged() then
		self._forceSmartRebuild = nil
		self:EnsureStructure()
		-- Refresh (not RenderCurrentContent) keeps the scroll position, so revealing
		-- sub-options never throws the page back to the top.
		self:Refresh()
		return
	end
	if SUI.SyncOpenOptionsValues then
		SUI:SyncOpenOptionsValues()
	end
	local window = SUI._activeOptionsWindow or SUI.OptionsWindow
	if window and window.SetActiveNav then window:SetActiveNav(self._currentId) end
end

function OC:ScheduleSmartRefresh(force)
	if force then
		self._forceSmartRebuild = true
	end
	if self._rendering or self._pendingSmartRefresh or not self:IsOpen() then
		return
	end
	self._pendingSmartRefresh = true
	local driver = self._refreshDriver
	if not driver then
		driver = CreateFrame("Frame", nil, nil, nil, "controller:3")
		self._refreshDriver = driver
	end
	-- Next frame: lets a set() finish writing every key it owns before we look.
	driver:SetScript("OnUpdate", function(frame)
		frame:SetScript("OnUpdate", nil)
		OC:SmartRefresh()
	end)
	driver:Show()
end

function OC:SelectSection(id)
	if SUI.OptionsSearch then SUI.OptionsSearch:Dismiss() end
	if id == "sui:addons" or id == "sui:src/vendor/addons/ported" then
		self._extensionAddonView = "addons"
		id = "sui:extensions"
		self._renderedId = nil
	elseif id == "sui:extensions" and self._extensionAddonView ~= "extensions" then
		self._extensionAddonView = "extensions"
		self._renderedId = nil
	end
	local sec = self._sections[id]
	if not sec then return end
	-- Parent overview: jump to first child if any.
	if sec.isParent then
		local prefix = id .. "/"
		for _, sid in ipairs(self._sectionOrder) do
			if sid:sub(1, #prefix) == prefix then
				id = sid
				sec = self._sections[id]
				break
			end
		end
	end
	if not sec then return end

	if self._open and self._renderedId == id then
		local OW = SUI.OptionsWindow
		if OW and OW.SetActiveNav then
			OW:SetActiveNav(id)
		end
		return
	end

	self._currentId = id
	self._currentTabKey = self._tabState[id]
	self._currentSubTabKey = nil -- restored from _subTabState after main tab resolves

	local OW = SUI.OptionsWindow
	if OW then
		OW:SetActiveNav(id)
		-- Content section title removed everywhere (nav already shows the name).
		OW:SetSectionTitleVisible(false)
	end
	self:RenderCurrentContent()
	self._renderedId = id
end

function OC:SelectExtensionAddonView(view)
	if SUI.OptionsSearch then SUI.OptionsSearch:Dismiss() end
	if view ~= "extensions" and view ~= "addons" then return end
	if self._extensionAddonView == view then return end
	self._extensionAddonView = view
	if self._currentId == "sui:extensions" then
		self:RenderCurrentContent()
	end
end

-- Switch content tab inside the current section (e.g. Сумки -> Стандартные сумки).
function OC:SelectTab(tabKey)
	if SUI.OptionsSearch then SUI.OptionsSearch:Dismiss() end
	if not tabKey or not self._currentId then
		return
	end
	if self._currentTabKey == tabKey then
		return
	end
	self._currentTabKey = tabKey
	self._tabState[self._currentId] = tabKey
	self._currentSubTabKey = nil
	self:RenderCurrentContent()
end

-- Never full-rebuild on every set (was the main lag source) - SmartRefresh picks
-- the cheapest pass that still keeps dependent controls truthful.
function OC:OnSettingChanged()
	if SUI.OptionsSearch then SUI.OptionsSearch:Invalidate() end
	self:ScheduleSmartRefresh()
end

function OC:Refresh()
	if not self._open then return end
	-- Full rebuild mid-drag/edit destroys the active widget (slider capture / focus).
	if ColorEditing() then
		-- A direct refresh must still rebuild after the picker closes.
		self._forceSmartRebuild = true
		SUI._pendingOptionsRefresh = true
		return
	end
	if SUI._optionsSliderDragging or SUI._optionsTextEditing then
		SUI._pendingOptionsRefresh = true
		return
	end
	-- Full rebuild destroys open dropdown menus (Bags mode select, etc.).
	if SUI.OptionsWidgets and SUI.OptionsWidgets.IsDropdownOpen and SUI.OptionsWidgets:IsDropdownOpen() then
		self._refreshAfterDropdown = true
		return
	end
	SUI._pendingOptionsRefresh = nil
	local OW = SUI.OptionsWindow
	if OW and self._currentId and OW.SetActiveNav then
		OW:SetActiveNav(self._currentId)
	end

	-- Preserve content scroll across structure refreshes (toggles/rebuilds).
	-- Tab/section switches call RenderCurrentContent directly and correctly reset.
	local savedScroll
	if OW and OW.contentScroll and not OW._contentScrollLocked then
		savedScroll = OW.contentScroll:GetVerticalScroll() or 0
	end

	self:RenderCurrentContent()

	if savedScroll and OW and OW.contentScroll then
		local function applyScroll()
			local scroll = OW.contentScroll
			if not scroll or OW._contentScrollLocked then
				return
			end
			local max = scroll:GetVerticalScrollRange() or 0
			local y = savedScroll
			if y > max then y = max end
			if y < 0 then y = 0 end
			scroll:SetVerticalScroll(y)
		end
		applyScroll()
		-- Range/height often settles one frame after widgets layout.
		local f = self._scrollRestoreDriver or CreateFrame("Frame", nil, nil, nil, "controller:4")
		self._scrollRestoreDriver = f
		local frames = 0
		f:SetScript("OnUpdate", function(self)
			frames = frames + 1
			applyScroll()
			if frames >= 2 then
				self:SetScript("OnUpdate", nil)
				self:Hide()
			end
		end)
		f:Show()
	end
end

function OC:EnsureStructure()
	if self._structureDirty or not self._navBuilt or #self._sectionOrder == 0 then
		self._renderedId = nil
		self:BuildSectionsFromAce()
		self:RebuildNav()
	end
end

function OC:IsOpen()
	return self._open and SUI.OptionsWindow and SUI.OptionsWindow:IsShown()
end

function OC:EnsureDataReady()
	-- Register Ace tables once (src/modules/src/vendor/addons/profiles). Never touch ENP here.
	if SUI.InitializeOptions and not SUI._optionsTableRegistered then
		SUI:InitializeOptions()
	end
	if SUI.BuildOptionsTable then
		SUI:BuildOptionsTable()
	end
	if SUI.EnsureAddOnOptions then
		SUI:EnsureAddOnOptions()
	end
end

function OC:GetInitialSection()
	local first = self._currentId
	if first == "sui:addons" then
		self._extensionAddonView = "addons"
		first = "sui:extensions"
	end
	if not first or not self._sections[first] then
		for _, sid in ipairs(self._sectionOrder) do
			local section = self._sections[sid]
			if section and not section.isParent then first = sid; break end
		end
		first = first or self._sectionOrder[1]
	end
	return first
end

function OC:Warmup()
	-- A manual first open already did this work. Never change its selection.
	if self._renderedId then return true end
	local active = SUI._activeOptionsCore
	if active and active ~= self and active:IsOpen() then return false end
	self:EnsureDataReady()
	SUI.OptionsWindow:CreateRoot() -- remains hidden, including its children
	self:EnsureStructure()
	local first = self:GetInitialSection()
	local previousCore, previousWindow, previousRoot = SUI._activeOptionsCore,
		SUI._activeOptionsWindow, SUI._activeAceOptionsRoot
	SUI._activeOptionsWindow = SUI.OptionsWindow
	local ok, err = pcall(function()
		if first then self:SelectSection(first) end
	end)
	SUI._activeOptionsCore, SUI._activeOptionsWindow, SUI._activeAceOptionsRoot =
		previousCore, previousWindow, previousRoot
	if not ok then error(err) end
	return true
end

function OC:Open()
	if SUI.AuraTrackingOptionsCore then SUI.AuraTrackingOptionsCore:Close() end

	if SUI.IsOptionsBlockedByCombat and SUI:IsOptionsBlockedByCombat() then
		if SUI.PrintOptionsUnavailableInCombat then
			SUI:PrintOptionsUnavailableInCombat()
		end
		return
	end

	self:EnsureDataReady()
	if SUI.OptionsWindow and SUI.OptionsWindow.header then
		T:SetTextColor(SUI.OptionsWindow.header.title, "title")
	end

	if SUI.CloseMapsterConfig then SUI:CloseMapsterConfig() end
	if SUI.CloseCarboniteConfig then SUI:CloseCarboniteConfig() end
	if SUI.CloseNamePlatesConfig then SUI:CloseNamePlatesConfig() end
	local ACD = LibStub and LibStub("AceConfigDialog-3.0", true)
	if ACD and ACD.OpenFrames and ACD.OpenFrames[ADDON_NAME] then
		ACD:Close(ADDON_NAME)
	end

	local OW = SUI.OptionsWindow
	if not OW then
		print("|cffffd200SarychUI:|r OptionsWindow not loaded.")
		return
	end

	OW:CreateRoot()
	self:EnsureStructure()

	local first = self:GetInitialSection()

	-- Reopening may follow another custom settings window; retained widget
	-- callbacks must resolve their paths against this window's options again.
	SUI._activeOptionsCore = self
	SUI._activeOptionsWindow = OW
	SUI._activeAceOptionsRoot = self:GetRootOptionsTable()
	OW:Show()
	self._open = true
	if first then
		if self._renderedId == first then
			-- The hidden window retains its widgets. Sync values and rebuild only
			-- when visibility/structure changed while it was closed.
			self:SmartRefresh()
		else
			self:SelectSection(first)
		end
	end

end

function OC:Close()
	self._open = false
	if SUI.OptionsWindow then
		SUI.OptionsWindow:Hide()
	end
	if not SUI._optionsClosing and SUI.OnSarychUIConfigHidden then
		SUI:OnSarychUIConfigHidden()
	end
end

function OC:Toggle()
	if self:IsOpen() then
		self:Close()
	else
		self:Open()
	end
end

function SUI:OpenCustomOptions()
	self.OptionsCore:Open()
end

function SUI:CloseCustomOptions()
	self.OptionsCore:Close()
end

function SUI:ToggleCustomOptions()
	self.OptionsCore:Toggle()
end
