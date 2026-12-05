--[[
	MyShortUI v2
	- Look wie im Screenshot (dunkles Panel, runde Toggles, Slider mit Wertfeld)
	- Neuer "C" Button (Theme) im kleinen GUI + "Theme" Tab im großen GUI
	- Farben live ändern: Fenster, Header, Buttons, Toggles, TextBox, Slider, Dropdown, S / C / - / X Buttons
	- Theme bleibt beim Neuladen erhalten (getgenv + optional writefile), kein Code speichern nötig
	- Beim erneuten Laden: alte Features stoppen, alte Events trennen, altes GUI löschen
]]

-- =========================================================
-- 0. SERVICES + ALTES UI STOPPEN / LÖSCHEN
-- =========================================================
local Players = game:GetService("Players")
local uis = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

local env = (type(getgenv) == "function") and getgenv() or _G

-- 1) alte Toggles/Loops sauber ausschalten (solange die alte Session noch aktiv ist)
if env.__MyUiResetHooks then
	for _, fn in ipairs(env.__MyUiResetHooks) do pcall(fn) end
end
env.__MyUiResetHooks = {}

-- 2) alte Session ungültig machen -> alles Alte hört auf
env.__MyUiSession = (env.__MyUiSession or 0) + 1
local mySession = env.__MyUiSession

-- 3) alte Events trennen
if env.__MyUiConns then
	for _, cn in ipairs(env.__MyUiConns) do pcall(function() cn:Disconnect() end) end
end
env.__MyUiConns = {}

-- 4) altes GUI überall löschen
local function wipe(parent)
	if not parent then return end
	pcall(function()
		for _, ch in ipairs(parent:GetChildren()) do
			if ch.Name == "MyShortUI" then ch:Destroy() end
		end
	end)
end
if env.__MyUiGui then pcall(function() env.__MyUiGui:Destroy() end) end
pcall(function() wipe(game:GetService("CoreGui")) end)
pcall(function() wipe(lp:FindFirstChild("PlayerGui")) end)
if type(gethui) == "function" then pcall(function() wipe(gethui()) end) end

local function guiParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local ok = pcall(function() return game:GetService("CoreGui"):GetChildren() end)
	if ok then return game:GetService("CoreGui") end
	return lp:WaitForChild("PlayerGui")
end

local g = Instance.new("ScreenGui")
g.Name = "MyShortUI"
g.ResetOnSpawn = false
g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
g.DisplayOrder = 999
g.Parent = guiParent()
env.__MyUiGui = g

local function track(cn)
	table.insert(env.__MyUiConns, cn)
	return cn
end

-- =========================================================
-- 1. HELPER + THEME-SYSTEM
-- =========================================================
local GB = Enum.Font.GothamBold
local TI = TweenInfo.new(0.12, Enum.EasingStyle.Quad)
local PLACEHOLDER = Color3.fromRGB(150, 150, 158)

local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, val in pairs(props) do o[k] = val end
	if parent then o.Parent = parent end
	return o
end

local function corner(inst, r)
	return mk("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
end

local function lighten(c, a)
	return c:Lerp(Color3.new(1, 1, 1), a)
end

local function rgb(r, gr, b) return Color3.fromRGB(r, gr, b) end

local DEFAULT = {
	window = rgb(33, 33, 36),
	header = rgb(26, 26, 29),
	text = rgb(235, 235, 238),
	tab = rgb(42, 42, 46),

	btnS = rgb(46, 46, 50),
	btnC = rgb(46, 46, 50),
	btnMin = rgb(46, 46, 50),
	btnX = rgb(70, 40, 43),
	btnText = rgb(215, 215, 220),
	btnXText = rgb(235, 110, 115),

	button = rgb(58, 58, 63),
	buttonText = rgb(230, 230, 234),

	toggleOff = rgb(70, 70, 75),
	toggleOn = rgb(45, 165, 85),

	box = rgb(58, 58, 63),
	boxText = rgb(230, 230, 234),
	field = rgb(24, 24, 27),

	sliderTrack = rgb(58, 58, 63),
	sliderFill = rgb(240, 240, 244),

	dropdown = rgb(58, 58, 63),
	dropdownText = rgb(230, 230, 234),
}

local GROUPS = {
	{ "Whole UI", { { "window", "Background" }, { "header", "Title bar" }, { "tab", "Tabs / Rows" }, { "text", "Text" } } },
	{ "Header Buttons", { { "btnS", "S Button" }, { "btnC", "C Button" }, { "btnMin", "- Button" }, { "btnX", "X Button (Big)" }, { "btnText", "Button Text" }, { "btnXText", "X Text" } } },
	{ "Buttons", { { "button", "Background" }, { "buttonText", "Text" } } },
	{ "Toggles", { { "toggleOff", "Off" }, { "toggleOn", "On" } } },
	{ "TextBox / ToggleBox", { { "box", "Background" }, { "boxText", "Text" }, { "field", "Inner fields" } } },
	{ "Slider", { { "sliderTrack", "Track" }, { "sliderFill", "Fill" } } },
	{ "Dropdown", { { "dropdown", "Background" }, { "dropdownText", "Text" } } },
}

local KEYS = {}
for _, grp in ipairs(GROUPS) do
	for _, it in ipairs(grp[2]) do table.insert(KEYS, it[1]) end
end

local THEME_FILE = "MyShortUI_theme.json"
local T = {}

local function loadTheme()
	local data = env.MyShortUiTheme
	if type(data) ~= "table" then
		pcall(function()
			if type(isfile) == "function" and isfile(THEME_FILE) then
				data = HttpService:JSONDecode(readfile(THEME_FILE))
			end
		end)
	end
	for k, v in pairs(DEFAULT) do
		local s = type(data) == "table" and data[k]
		if type(s) == "table" and #s == 3 then
			T[k] = Color3.fromRGB(s[1], s[2], s[3])
		else
			T[k] = v
		end
	end
end
loadTheme()

local function toByte(x) return math.floor(x * 255 + 0.5) end

local saveToken = 0
local function saveTheme()
	local data = {}
	for k, c in pairs(T) do data[k] = { toByte(c.R), toByte(c.G), toByte(c.B) } end
	env.MyShortUiTheme = data
	saveToken += 1
	local my = saveToken
	task.delay(1, function()
		if my ~= saveToken then return end
		pcall(function()
			if type(writefile) == "function" then
				writefile(THEME_FILE, HttpService:JSONEncode(data))
			end
		end)
	end)
end

local bindings = {}
local function bind(keys, fn)
	if type(keys) == "string" then keys = { keys } end
	for _, k in ipairs(keys) do
		bindings[k] = bindings[k] or {}
		table.insert(bindings[k], fn)
	end
	fn()
end

local function paint(inst, prop, key)
	bind(key, function() inst[prop] = T[key] end)
end

local function setColor(key, col, noSave)
	T[key] = col
	for _, fn in ipairs(bindings[key] or {}) do pcall(fn) end
	if not noSave then saveTheme() end
end

local function resetTheme()
	for k, v in pairs(DEFAULT) do setColor(k, v, true) end
	saveTheme()
end

local function themeToLua()
	local out = { "{" }
	for _, k in ipairs(KEYS) do
		local c = T[k]
		table.insert(out, string.format("\t%s = Color3.fromRGB(%d, %d, %d),", k, toByte(c.R), toByte(c.G), toByte(c.B)))
	end
	table.insert(out, "}")
	return table.concat(out, "\n")
end

local function hover(btn, baseFn)
	btn.AutoButtonColor = false
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TI, { BackgroundColor3 = lighten(baseFn(), 0.08) }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TI, { BackgroundColor3 = baseFn() }):Play()
	end)
end

local function newText(parent, v, text, key)
	local l = mk("TextLabel", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Text = text, Font = GB,
		TextSize = v.ts, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 1, 0),
	}, parent)
	paint(l, "TextColor3", key or "text")
	return l
end

-- Globaler Drag-Handler (Fenster + Slider), nur 2 Events insgesamt
local activeDrag = nil
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
track(uis.InputChanged:Connect(function(i)
	if activeDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		activeDrag(i.Position)
	end
end))
track(uis.InputEnded:Connect(function(i)
	if isPress(i) then activeDrag = nil end
end))

local function dragger(bar, fn)
	bar.InputBegan:Connect(function(i)
		if isPress(i) then
			activeDrag = function(p)
				fn(math.clamp((p.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1))
			end
			activeDrag(i.Position)
		end
	end)
end

local function makeDraggable(frame, handle)
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			local sp, st = frame.Position, i.Position
			activeDrag = function(p)
				local d = p - st
				frame.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
			end
		end
	end)
end

-- Größen für kleines / großes GUI
local VIEWS = {
	{ id = "small", ts = 11, r = 3, lpad = 0, ipad = 7, rowBg = false, btnH = 24, togH = 22, slH = 26, secH = 16, pickH = 22,
		dot = 14, inW = 48, inH = 18, slTopY = 0, slTrY = 21, slTrH = 3, pickW = 22, pickBH = 14 },
	{ id = "big", ts = 12, r = 4, lpad = 10, ipad = 10, rowBg = true, btnH = 28, togH = 28, slH = 34, secH = 20, pickH = 28,
		dot = 16, inW = 54, inH = 20, slTopY = 3, slTrY = 24, slTrH = 4, pickW = 26, pickBH = 16 },
}

-- Gemeinsamer Zustand
local settingsMode, themeMode = false, false
local settingEntries = {}
local hdrRefresh = {}
local modeBtns = {}
local themeEntry = nil
local activeBigTab = nil

local function refreshHdr()
	for _, f in ipairs(hdrRefresh) do f() end
end

local function hdrButton(parent, text, key, size, xOff, ts, getOn, textKey)
	local b = mk("TextButton", {
		Size = UDim2.new(0, size, 0, size), Position = UDim2.new(1, xOff, 0.5, -size / 2),
		BorderSizePixel = 0, Text = text, Font = GB, TextSize = ts, ZIndex = 10,
	}, parent)
	corner(b, 3)
	paint(b, "TextColor3", textKey or "btnText")
	local function base()
		if getOn and getOn() then return lighten(T[key], 0.3) end
		return T[key]
	end
	local function refresh() b.BackgroundColor3 = base() end
	bind(key, refresh)
	table.insert(hdrRefresh, refresh)
	hover(b, base)
	return b
end

-- =========================================================
-- 2. KLEINES GUI
-- =========================================================
local W, topH, pad = 216, 28, 5

local m = mk("Frame", {
	Name = "Small", Size = UDim2.new(0, W, 0, topH + 12), Position = UDim2.new(0.25, 0, 0.35, 0),
	BorderSizePixel = 0, Active = true,
}, g)
corner(m, 4)
paint(m, "BackgroundColor3", "window")

local top = mk("Frame", { Size = UDim2.new(1, 0, 0, topH), BorderSizePixel = 0 }, m)
corner(top, 4)
paint(top, "BackgroundColor3", "header")

local topFix = mk("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -6), BorderSizePixel = 0 }, top)
paint(topFix, "BackgroundColor3", "header")

local titleLbl = mk("TextLabel", {
	Size = UDim2.new(1, -144, 1, 0), Position = UDim2.new(0, 72, 0, 0), BackgroundTransparency = 1,
	Text = "Combat", Font = GB, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, top)
paint(titleLbl, "TextColor3", "text")

makeDraggable(m, top)

local sBtn = hdrButton(top, "S", "btnS", 20, -66, 11, function() return settingsMode end)
local cBtn = hdrButton(top, "C", "btnC", 20, -44, 11, function() return themeMode end)
local minBtn = hdrButton(top, "-", "btnMin", 20, -22, 14)

local c = mk("Frame", { Size = UDim2.new(1, -16, 0, 0), Position = UDim2.new(0, 8, 0, topH + 6), BackgroundTransparency = 1 }, m)

local themePanel = mk("ScrollingFrame", {
	Size = UDim2.new(1, -16, 0, 100), Position = UDim2.new(0, 8, 0, topH + 6), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, m)
local themeList = mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, themePanel)
mk("UIPadding", { PaddingRight = UDim.new(0, 5) }, themePanel)

local open = true
local rootBlocks = {}

local function relayout()
	local y = 0
	for _, blk in ipairs(rootBlocks) do
		if blk.type == "tab" then
			blk.header.Position = UDim2.new(0, 0, 0, y)
			y += blk.headerH + pad
			if blk.isOpen then
				local subY = 0
				for _, child in ipairs(blk.children) do
					child.obj.Position = UDim2.new(0, 0, 0, subY)
					subY += child.h + pad
				end
				local innerH = math.max(0, subY - pad)
				blk.body.Size = UDim2.new(1, 0, 0, innerH)
				blk.body.Position = UDim2.new(0, 0, 0, y)
				blk.body.Visible = true
				y += innerH + pad
			else
				blk.body.Visible = false
			end
		else
			blk.obj.Position = UDim2.new(0, 0, 0, y)
			y += blk.h + pad
		end
	end

	local contentH = math.max(0, y - pad)
	if open then
		topFix.Visible = true
		minBtn.Text = "-"
		if themeMode then
			c.Visible = false
			local h = math.clamp(themeList.AbsoluteContentSize.Y + 6, 40, 300)
			themePanel.Visible = true
			themePanel.Size = UDim2.new(1, -16, 0, h)
			m.Size = UDim2.new(0, W, 0, topH + 6 + h + 7)
		else
			themePanel.Visible = false
			c.Visible = true
			c.Size = UDim2.new(1, -16, 0, contentH)
			m.Size = UDim2.new(0, W, 0, topH + 6 + contentH + 7)
		end
	else
		c.Visible = false
		themePanel.Visible = false
		minBtn.Text = "+"
		topFix.Visible = false
		m.Size = UDim2.new(0, W, 0, topH)
	end
end

themeList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	if themeMode then relayout() end
end)

local function refreshSettingsView()
	for _, e in ipairs(settingEntries) do
		e.normal.Visible = not settingsMode
		e.setting.Visible = settingsMode
	end
	refreshHdr()
end

minBtn.MouseButton1Click:Connect(function()
	open = not open
	relayout()
end)
sBtn.MouseButton1Click:Connect(function()
	if not open then open = true end
	themeMode = false
	settingsMode = not settingsMode
	relayout()
	refreshSettingsView()
end)
cBtn.MouseButton1Click:Connect(function()
	if not open then open = true end
	themeMode = not themeMode
	relayout()
	refreshHdr()
end)

-- =========================================================
-- 3. GROSSES GUI (oben in der Mitte)
-- =========================================================
local bigW, bigH, bigTopH = 540, 360, 32

local bm = mk("Frame", {
	Name = "Big", Size = UDim2.new(0, bigW, 0, bigH), Position = UDim2.new(0.5, -math.floor(bigW / 2), 0, 24),
	BorderSizePixel = 0, Active = true, Visible = false,
}, g)
corner(bm, 6)
paint(bm, "BackgroundColor3", "window")

local bTop = mk("Frame", { Size = UDim2.new(1, 0, 0, bigTopH), BorderSizePixel = 0 }, bm)
corner(bTop, 6)
paint(bTop, "BackgroundColor3", "header")
local bTopFix = mk("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -6), BorderSizePixel = 0 }, bTop)
paint(bTopFix, "BackgroundColor3", "header")

makeDraggable(bm, bTop)

local bTitle = mk("TextLabel", {
	Size = UDim2.new(1, -118, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
	Text = "Combat", Font = GB, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
}, bTop)
paint(bTitle, "TextColor3", "text")

local bSBtn = hdrButton(bTop, "S", "btnS", 22, -99, 11, function() return settingsMode end)
local bCBtn = hdrButton(bTop, "C", "btnC", 22, -74, 11, function() return activeBigTab ~= nil and activeBigTab == themeEntry end)
local bMinBtn = hdrButton(bTop, "-", "btnMin", 22, -49, 14)
local bCloseBtn = hdrButton(bTop, "X", "btnX", 22, -24, 11, nil, "btnXText")

local bBody = mk("Frame", { Size = UDim2.new(1, 0, 1, -bigTopH), Position = UDim2.new(0, 0, 0, bigTopH), BackgroundTransparency = 1 }, bm)

local bSide = mk("ScrollingFrame", {
	Size = UDim2.new(0, 145, 1, -12), Position = UDim2.new(0, 8, 0, 6), BorderSizePixel = 0,
	ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, bBody)
corner(bSide, 4)
paint(bSide, "BackgroundColor3", "header")
mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, bSide)
mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, bSide)

local bPageHost = mk("Frame", { Size = UDim2.new(1, -167, 1, -12), Position = UDim2.new(0, 159, 0, 6), BackgroundTransparency = 1 }, bBody)

local bigOpen = true
local bigTabs, userTabs, prevTab, firstUserTab = {}, 0, nil, nil

local function refreshBigTabs()
	for _, t in ipairs(bigTabs) do
		local sel = (t == activeBigTab)
		t.btn.BackgroundColor3 = sel and lighten(T.tab, 0.15) or T.tab
		t.btn.TextColor3 = sel and T.text or T.text:Lerp(T.tab, 0.45)
		t.scroll.Visible = sel
	end
	refreshHdr()
end
bind({ "tab", "text" }, refreshBigTabs)

local function selectBigTab(entry)
	activeBigTab = entry
	refreshBigTabs()
end

local function createBigTab(name, order)
	local btn = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BorderSizePixel = 0, Text = name, Font = GB, TextSize = 12,
		AutoButtonColor = false, LayoutOrder = order,
	}, bSide)
	corner(btn, 4)
	local scroll = mk("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
		Visible = false, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, bPageHost)
	mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 8) }, scroll)
	local entry = { btn = btn, scroll = scroll, n = 0 }
	table.insert(bigTabs, entry)
	btn.MouseButton1Click:Connect(function() selectBigTab(entry) end)
	refreshBigTabs()
	return entry
end

local function newUserTab(name)
	userTabs += 1
	local entry = createBigTab(name, userTabs)
	if userTabs == 1 then
		firstUserTab = entry
		selectBigTab(entry)
	end
	return entry
end

local function addBig(entry, obj, h)
	entry.n += 1
	obj.Size = UDim2.new(1, 0, 0, h)
	obj.LayoutOrder = entry.n
	obj.Parent = entry.scroll
end

local function setBigOpen(state)
	bigOpen = state
	bBody.Visible = bigOpen
	bTopFix.Visible = bigOpen
	bMinBtn.Text = bigOpen and "-" or "+"
	bm.Size = bigOpen and UDim2.new(0, bigW, 0, bigH) or UDim2.new(0, 240, 0, bigTopH)
end

bMinBtn.MouseButton1Click:Connect(function() setBigOpen(not bigOpen) end)

bCloseBtn.MouseButton1Click:Connect(function()
	for _, fn in ipairs(env.__MyUiResetHooks) do pcall(fn) end
	env.__MyUiResetHooks = {}
	env.__MyUiSession += 1
	for _, cn in ipairs(env.__MyUiConns) do pcall(function() cn:Disconnect() end) end
	env.__MyUiConns = {}
	g:Destroy()
end)

bSBtn.MouseButton1Click:Connect(function()
	if not bigOpen then setBigOpen(true) end
	settingsMode = not settingsMode
	refreshSettingsView()
end)

bCBtn.MouseButton1Click:Connect(function()
	if not bigOpen then setBigOpen(true) end
	if activeBigTab == themeEntry then
		selectBigTab(prevTab or firstUserTab or themeEntry)
	else
		prevTab = activeBigTab
		selectBigTab(themeEntry)
	end
end)

-- =========================================================
-- 4. MODUS-WECHSEL
-- =========================================================
local currentMode = (env.MyShortUiMode == "big") and "big" or "small"

local function applyUiMode(modeStr)
	currentMode = (modeStr == "big") and "big" or "small"
	env.MyShortUiMode = currentMode
	local isBig = (currentMode == "big")
	m.Visible = not isBig
	bm.Visible = isBig
	if isBig and not activeBigTab then selectBigTab(firstUserTab or themeEntry) end
	for _, b in ipairs(modeBtns) do
		b.Text = isBig and "Switch to Small UI" or "Switch to Big UI"
	end
end

-- =========================================================
-- 5. THEME-EDITOR (klein: C Button, groß: Tab "Theme")
-- =========================================================
local PRESETS = {
	rgb(255, 255, 255), rgb(20, 20, 22), rgb(60, 60, 66), rgb(235, 70, 70),
	rgb(70, 195, 115), rgb(75, 145, 255), rgb(245, 195, 65), rgb(185, 95, 245),
}

local function buildThemeEditor(parent, v)
	local order = 0
	local function nxt() order += 1 return order end

	local function plainButton(text, fn)
		local b = mk("TextButton", {
			Size = UDim2.new(1, 0, 0, v.btnH), BorderSizePixel = 0, Text = text, Font = GB, TextSize = v.ts, LayoutOrder = nxt(),
		}, parent)
		corner(b, v.r)
		paint(b, "BackgroundColor3", "button")
		paint(b, "TextColor3", "buttonText")
		hover(b, function() return T.button end)
		b.MouseButton1Click:Connect(fn)
		return b
	end

	local function header(text)
		local l = newText(parent, v, text, "text")
		l.Size = UDim2.new(1, 0, 0, v.secH + 4)
		l.LayoutOrder = nxt()
	end

	local function colorRow(key, label)
		local holder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, v.btnH), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nxt(),
		}, parent)
		mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, holder)

		local head = mk("TextButton", { Size = UDim2.new(1, 0, 0, v.btnH), BorderSizePixel = 0, Text = "", LayoutOrder = 1 }, holder)
		corner(head, v.r)
		paint(head, "BackgroundColor3", "tab")
		hover(head, function() return T.tab end)
		local lbl = newText(head, v, label, "text")
		lbl.Size = UDim2.new(1, -44, 1, 0)
		lbl.Position = UDim2.new(0, 8, 0, 0)
		local sw = mk("Frame", { Size = UDim2.new(0, 22, 0, 14), Position = UDim2.new(1, -30, 0.5, -7), BorderSizePixel = 0 }, head)
		corner(sw, 3)
		paint(sw, "BackgroundColor3", key)
		mk("UIStroke", { Color = rgb(95, 95, 102), Thickness = 1 }, sw)

		local ed = mk("Frame", { Size = UDim2.new(1, 0, 0, 98), BorderSizePixel = 0, Visible = false, LayoutOrder = 2 }, holder)
		corner(ed, v.r)
		paint(ed, "BackgroundColor3", "header")
		head.MouseButton1Click:Connect(function() ed.Visible = not ed.Visible end)

		local function setComp(i, n)
			local col = T[key]
			local r, gr, b = toByte(col.R), toByte(col.G), toByte(col.B)
			if i == 1 then r = n elseif i == 2 then gr = n else b = n end
			setColor(key, Color3.fromRGB(r, gr, b))
		end

		local names = { "R", "G", "B" }
		local cols = { rgb(235, 90, 90), rgb(90, 200, 120), rgb(90, 150, 255) }
		local fills, vals = {}, {}
		for i = 1, 3 do
			local y = 6 + (i - 1) * 16
			mk("TextLabel", {
				Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0, 6, 0, y), BackgroundTransparency = 1,
				Text = names[i], Font = GB, TextSize = 10, TextColor3 = cols[i],
			}, ed)
			local bar = mk("TextButton", {
				Size = UDim2.new(1, -66, 0, 5), Position = UDim2.new(0, 22, 0, y + 4), BorderSizePixel = 0, Text = "", AutoButtonColor = false,
			}, ed)
			corner(bar, 2)
			paint(bar, "BackgroundColor3", "sliderTrack")
			fills[i] = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0, BackgroundColor3 = cols[i] }, bar)
			corner(fills[i], 2)
			vals[i] = mk("TextLabel", {
				Size = UDim2.new(0, 28, 0, 12), Position = UDim2.new(1, -34, 0, y), BackgroundTransparency = 1,
				Text = "0", Font = GB, TextSize = 10,
			}, ed)
			paint(vals[i], "TextColor3", "text")
			dragger(bar, function(p) setComp(i, math.floor(p * 255 + 0.5)) end)
		end

		local hexLbl = mk("TextLabel", {
			Size = UDim2.new(0, 24, 0, 18), Position = UDim2.new(0, 6, 0, 54), BackgroundTransparency = 1,
			Text = "Hex", Font = GB, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
		}, ed)
		paint(hexLbl, "TextColor3", "text")
		local hex = mk("TextBox", {
			Size = UDim2.new(0, 86, 0, 18), Position = UDim2.new(0, 30, 0, 54), BorderSizePixel = 0,
			Text = "", Font = GB, TextSize = 10, ClearTextOnFocus = false,
		}, ed)
		corner(hex, 3)
		paint(hex, "BackgroundColor3", "field")
		paint(hex, "TextColor3", "boxText")

		local function refresh()
			local col = T[key]
			local comps = { toByte(col.R), toByte(col.G), toByte(col.B) }
			for i = 1, 3 do
				fills[i].Size = UDim2.new(comps[i] / 255, 0, 1, 0)
				vals[i].Text = tostring(comps[i])
			end
			hex.Text = "#" .. col:ToHex()
		end
		bind(key, refresh)

		hex.FocusLost:Connect(function()
			local ok, col = pcall(Color3.fromHex, hex.Text)
			if ok and col then setColor(key, col) else refresh() end
		end)

		for i, pc in ipairs(PRESETS) do
			local p = mk("TextButton", {
				Size = UDim2.new(0, 18, 0, 16), Position = UDim2.new(0, 6 + (i - 1) * 22, 0, 78),
				BorderSizePixel = 0, Text = "", BackgroundColor3 = pc, AutoButtonColor = false,
			}, ed)
			corner(p, 3)
			mk("UIStroke", { Color = rgb(95, 95, 102), Thickness = 1 }, p)
			p.MouseButton1Click:Connect(function() setColor(key, pc) end)
		end
	end

	local sw = plainButton("", function() applyUiMode(currentMode == "big" and "small" or "big") end)
	table.insert(modeBtns, sw)

	for _, grp in ipairs(GROUPS) do
		header(grp[1])
		for _, it in ipairs(grp[2]) do colorRow(it[1], it[2]) end
	end

	plainButton("Reset Theme", resetTheme)
	local copyBtn
	copyBtn = plainButton("Copy Theme (Lua)", function()
		pcall(function() setclipboard(themeToLua()) end)
		copyBtn.Text = "Copied!"
		task.delay(1.2, function() copyBtn.Text = "Copy Theme (Lua)" end)
	end)
end

buildThemeEditor(themePanel, VIEWS[1])

themeEntry = createBigTab("Theme", 9999)
buildThemeEditor(themeEntry.scroll, VIEWS[2])

-- =========================================================
-- 6. ELEMENTE (gleiche Logik für klein + groß)
-- =========================================================
local function shell(v)
	local row = mk("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 })
	if v.rowBg then
		row.BackgroundTransparency = 0
		corner(row, v.r)
		paint(row, "BackgroundColor3", "tab")
	end
	local normal = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0 }, row)
	return row, normal
end

-- S-Modus: Delay-Feld
local function delayBox(v, row, normal, labelText, defDelay, onChange)
	local sf = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Visible = false }, row)
	corner(sf, v.r)
	paint(sf, "BackgroundColor3", "box")

	local lbl = newText(sf, v, tostring(labelText or "Item"), "text")
	lbl.Size = UDim2.new(1, -(v.inW + v.ipad + 8), 1, 0)
	lbl.Position = UDim2.new(0, v.ipad, 0, 0)

	local inp = mk("TextBox", {
		Size = UDim2.new(0, v.inW, 0, v.inH), Position = UDim2.new(1, -(v.inW + 4), 0.5, -v.inH / 2),
		BorderSizePixel = 0, Text = tostring(defDelay or 0.5), Font = GB, TextSize = v.ts, ClearTextOnFocus = false,
	}, sf)
	corner(inp, v.r)
	paint(inp, "BackgroundColor3", "field")
	paint(inp, "TextColor3", "boxText")

	inp.FocusLost:Connect(function()
		local num = tonumber(inp.Text)
		if num ~= nil then
			num = math.max(0, num)
			inp.Text = tostring(num)
			if type(onChange) == "function" then onChange(num) end
		else
			inp.Text = tostring(defDelay or 0.5)
		end
	end)

	table.insert(settingEntries, { normal = normal, setting = sf })
end

local function parseDelay(cfg, fallback)
	local d = (type(cfg) == "table" and cfg.default) or fallback
	local o = (type(cfg) == "table" and cfg.onChange) or nil
	return d, o
end

-- runder Toggle-Punkt (wie im Screenshot)
local function indicator(parent, v, getS, syncers, pos)
	local d = v.dot
	local b = mk("TextButton", {
		Size = UDim2.new(0, d, 0, d), Position = pos, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, parent)
	corner(b, d)
	local function ap(instant)
		local col = getS() and T.toggleOn or T.toggleOff
		if instant then
			b.BackgroundColor3 = col
		else
			TweenService:Create(b, TI, { BackgroundColor3 = col }):Play()
		end
	end
	table.insert(syncers, ap)
	bind({ "toggleOff", "toggleOn" }, function() ap(true) end)
	return b
end

local function buildContainerApi(add)
	local target = {}

	function target:IsActive()
		return env.__MyUiSession == mySession and g.Parent ~= nil
	end

	function target:OnReset(fn)
		if type(fn) == "function" then table.insert(env.__MyUiResetHooks, fn) end
	end

	function target:SetTitle(txt)
		local s = tostring(txt or "Combat")
		titleLbl.Text = s
		bTitle.Text = s
	end

	function target:SetMode(modeStr)
		applyUiMode(modeStr)
	end

	function target:Section(txt)
		for _, v in ipairs(VIEWS) do
			local l = newText(nil, v, tostring(txt or ""), "text")
			add(v, l, v.secH)
		end
	end

	function target:Button(txt, cb, delayCfg)
		local label = tostring(txt or "Button")
		local defD, onD = parseDelay(delayCfg, 0.1)
		local function fire()
			if not target:IsActive() then return end
			if type(cb) == "function" then task.spawn(cb) end
		end
		for _, v in ipairs(VIEWS) do
			local row = mk("Frame", { BackgroundTransparency = 1 })
			local b = mk("TextButton", {
				Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Text = label, Font = GB, TextSize = v.ts,
			}, row)
			corner(b, v.r)
			paint(b, "BackgroundColor3", "button")
			paint(b, "TextColor3", "buttonText")
			hover(b, function() return T.button end)
			b.MouseButton1Click:Connect(fire)
			delayBox(v, row, b, label, defD, onD)
			add(v, row, v.btnH)
		end
	end

	function target:Box(ph, def, cb, delayCfg)
		local phStr = tostring(ph or "TextBox")
		local defD, onD = parseDelay(delayCfg, 0.5)
		local boxes = {}
		for _, v in ipairs(VIEWS) do
			local row = mk("Frame", { BackgroundTransparency = 1 })
			local box = mk("TextBox", {
				Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Text = tostring(def or ""), PlaceholderText = phStr,
				PlaceholderColor3 = PLACEHOLDER, Font = GB, TextSize = v.ts, ClearTextOnFocus = false,
			}, row)
			corner(box, v.r)
			paint(box, "BackgroundColor3", "box")
			paint(box, "TextColor3", "boxText")
			table.insert(boxes, box)
			box.FocusLost:Connect(function()
				if not target:IsActive() then return end
				for _, b in ipairs(boxes) do b.Text = box.Text end
				if type(cb) == "function" then cb(box.Text) end
			end)
			delayBox(v, row, box, phStr, defD, onD)
			add(v, row, v.btnH)
		end
	end

	function target:BoxToggle(ph, defText, onToggle, onText, defState, delayCfg)
		local phStr = tostring(ph or "...")
		local initText = tostring(defText or "")
		local s = defState and true or false
		local defD, onD = parseDelay(delayCfg, 0.5)
		local syncers, boxes = {}, {}

		local function setState(n, fire)
			s = n and true or false
			for _, f in ipairs(syncers) do f() end
			if fire and target:IsActive() and type(onToggle) == "function" then
				local txt = boxes[1] and boxes[1].Text or initText
				task.spawn(function() onToggle(s, txt) end)
			end
		end

		for _, v in ipairs(VIEWS) do
			local row = mk("Frame", { BackgroundTransparency = 1 })
			local normal = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0 }, row)
			corner(normal, v.r)
			paint(normal, "BackgroundColor3", "box")

			local box = mk("TextBox", {
				Size = UDim2.new(1, -(v.dot + v.ipad + 10), 1, 0), Position = UDim2.new(0, v.ipad, 0, 0),
				BackgroundTransparency = 1, Text = initText, PlaceholderText = phStr, PlaceholderColor3 = PLACEHOLDER,
				Font = GB, TextSize = v.ts, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
			}, normal)
			paint(box, "TextColor3", "boxText")
			table.insert(boxes, box)

			local dot = indicator(normal, v, function() return s end, syncers, UDim2.new(1, -(v.dot + 6), 0.5, -v.dot / 2))
			dot.MouseButton1Click:Connect(function()
				if target:IsActive() then setState(not s, true) end
			end)

			box.FocusLost:Connect(function()
				if not target:IsActive() then return end
				for _, b in ipairs(boxes) do b.Text = box.Text end
				if type(onText) == "function" then onText(box.Text, s) end
			end)

			delayBox(v, row, normal, phStr, defD, onD)
			add(v, row, v.btnH)
		end

		setState(s, false)
		target:OnReset(function() setState(defState and true or false, true) end)
		return boxes[1]
	end

	function target:Toggle(txt, cb, def, delayCfg)
		local label = tostring(txt or "Toggle")
		local s = def and true or false
		local defD, onD = parseDelay(delayCfg, 0.5)
		local syncers = {}

		local function setState(n, fire)
			s = n and true or false
			for _, f in ipairs(syncers) do f() end
			if fire and target:IsActive() and type(cb) == "function" then
				task.spawn(function() cb(s) end)
			end
		end

		for _, v in ipairs(VIEWS) do
			local row, normal = shell(v)
			local hit = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, normal)
			local lbl = newText(normal, v, label, "text")
			lbl.Size = UDim2.new(1, -(v.dot + v.lpad + 10), 1, 0)
			lbl.Position = UDim2.new(0, v.lpad, 0, 0)
			local dot = indicator(normal, v, function() return s end, syncers, UDim2.new(1, -(v.dot + v.lpad), 0.5, -v.dot / 2))
			local function click()
				if target:IsActive() then setState(not s, true) end
			end
			hit.MouseButton1Click:Connect(click)
			dot.MouseButton1Click:Connect(click)

			delayBox(v, row, normal, label, defD, onD)
			add(v, row, v.togH)
		end

		setState(s, false)
		target:OnReset(function() setState(def and true or false, true) end)
	end

	function target:Dropdown(items, cb, def, delayCfg)
		local list = (type(items) == "table") and items or {}
		local startIdx = 1
		if def ~= nil and #list > 0 then startIdx = table.find(list, def) or 1 end
		local idx = startIdx
		local defD, onD = parseDelay(delayCfg, 0.5)
		local btns = {}

		local function setTxt()
			local t = tostring(list[idx] or "")
			for _, b in ipairs(btns) do b.Text = t end
		end

		local function step()
			if not target:IsActive() or #list == 0 then return end
			idx = (idx % #list) + 1
			setTxt()
			if type(cb) == "function" then
				local val = list[idx]
				task.spawn(function() cb(val) end)
			end
		end

		for _, v in ipairs(VIEWS) do
			local row = mk("Frame", { BackgroundTransparency = 1 })
			local btn = mk("TextButton", {
				Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Text = tostring(list[idx] or ""), Font = GB, TextSize = v.ts,
			}, row)
			corner(btn, v.r)
			paint(btn, "BackgroundColor3", "dropdown")
			paint(btn, "TextColor3", "dropdownText")
			hover(btn, function() return T.dropdown end)
			table.insert(btns, btn)

			local arrow = mk("TextLabel", {
				Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -20, 0, 0), BackgroundTransparency = 1,
				Text = ">", Font = GB, TextSize = v.ts + 1,
			}, btn)
			paint(arrow, "TextColor3", "dropdownText")

			btn.MouseButton1Click:Connect(step)
			delayBox(v, row, btn, tostring(list[idx] or "Drop"), defD, onD)
			add(v, row, v.btnH)
		end

		target:OnReset(function()
			idx = startIdx
			setTxt()
		end)
	end

	function target:Slider(txt, minV, maxV, def, cb, delayCfg)
		local label = tostring(txt or "Slider")
		local lo = tonumber(minV) or 0
		local hi = tonumber(maxV) or 100
		local startVal = math.clamp(tonumber(def) or lo, lo, hi)
		local val = startVal
		local defD, onD = parseDelay(delayCfg, 0.1)
		local fills, vlabels = {}, {}

		local function setVal(x, fire)
			val = math.clamp(math.round(tonumber(x) or lo), lo, hi)
			local pct = (val - lo) / math.max(1, hi - lo)
			for _, f in ipairs(fills) do f.Size = UDim2.new(pct, 0, 1, 0) end
			for _, l in ipairs(vlabels) do l.Text = tostring(val) end
			if fire and target:IsActive() and type(cb) == "function" then
				local out = val
				task.spawn(function() cb(out) end)
			end
		end

		for _, v in ipairs(VIEWS) do
			local row, normal = shell(v)

			local lbl = newText(normal, v, label, "text")
			lbl.Size = UDim2.new(1, -(v.lpad * 2 + 40), 0, 16)
			lbl.Position = UDim2.new(0, v.lpad, 0, v.slTopY)

			local vb = mk("TextLabel", {
				Size = UDim2.new(0, 34, 0, 14), Position = UDim2.new(1, -(34 + v.lpad), 0, v.slTopY + 1),
				BorderSizePixel = 0, Text = "", Font = GB, TextSize = v.ts,
			}, normal)
			corner(vb, v.r)
			paint(vb, "BackgroundColor3", "field")
			paint(vb, "TextColor3", "boxText")
			table.insert(vlabels, vb)

			local bar = mk("TextButton", {
				Size = UDim2.new(1, -v.lpad * 2, 0, v.slTrH), Position = UDim2.new(0, v.lpad, 0, v.slTrY),
				BorderSizePixel = 0, Text = "", AutoButtonColor = false,
			}, normal)
			corner(bar, 2)
			paint(bar, "BackgroundColor3", "sliderTrack")

			local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, bar)
			corner(fill, 2)
			paint(fill, "BackgroundColor3", "sliderFill")
			table.insert(fills, fill)

			dragger(bar, function(p)
				if target:IsActive() then setVal(lo + (hi - lo) * p, true) end
			end)

			delayBox(v, row, normal, label, defD, onD)
			add(v, row, v.slH)
		end

		setVal(val, false)
		target:OnReset(function() setVal(startVal, true) end)
	end

	function target:Picker(txt, def, cb, delayCfg)
		local label = tostring(txt or "Picker")
		local palette = {
			rgb(255, 255, 255), rgb(235, 70, 70), rgb(70, 195, 115),
			rgb(75, 145, 255), rgb(245, 195, 65), rgb(185, 95, 245),
		}
		local idx, startCol = 1, def or palette[1]
		local curCol = startCol
		local defD, onD = parseDelay(delayCfg, 0.5)
		local boxes = {}

		local function step()
			if not target:IsActive() then return end
			idx = (idx % #palette) + 1
			curCol = palette[idx]
			for _, b in ipairs(boxes) do b.BackgroundColor3 = curCol end
			if type(cb) == "function" then
				local out = curCol
				task.spawn(function() cb(out) end)
			end
		end

		for _, v in ipairs(VIEWS) do
			local row, normal = shell(v)
			local lbl = newText(normal, v, label, "text")
			lbl.Size = UDim2.new(1, -(v.lpad * 2 + v.pickW + 6), 1, 0)
			lbl.Position = UDim2.new(0, v.lpad, 0, 0)

			local box = mk("TextButton", {
				Size = UDim2.new(0, v.pickW, 0, v.pickBH), Position = UDim2.new(1, -(v.pickW + v.lpad), 0.5, -v.pickBH / 2),
				BorderSizePixel = 0, Text = "", AutoButtonColor = false, BackgroundColor3 = curCol,
			}, normal)
			corner(box, 3)
			box.MouseButton1Click:Connect(step)
			table.insert(boxes, box)

			delayBox(v, row, normal, label, defD, onD)
			add(v, row, v.pickH)
		end

		target:OnReset(function()
			idx = 1
			curCol = startCol
			for _, b in ipairs(boxes) do b.BackgroundColor3 = curCol end
		end)
	end

	function target:Loop(txt, delay, fn)
		local active, waitTime, runId = false, delay or 0.5, 0
		target:Toggle(txt, function(v)
			active = v
			runId += 1
			local cur = runId
			if active and type(fn) == "function" then
				task.spawn(function()
					while active and cur == runId and target:IsActive() do
						pcall(fn)
						task.wait(waitTime)
					end
				end)
			end
		end, false, { default = waitTime, onChange = function(v) waitTime = v end })
	end

	function target:BoxLoop(ph, defText, delay, fn)
		local active, waitTime, runId, curText = false, delay or 0.5, 0, defText or ""
		target:BoxToggle(ph, curText,
			function(v, txt)
				if txt ~= "" then curText = txt end
				active = v
				runId += 1
				local cur = runId
				if active and type(fn) == "function" then
					task.spawn(function()
						while active and cur == runId and target:IsActive() do
							pcall(fn, curText)
							task.wait(waitTime)
						end
					end)
				end
			end,
			function(txt) if txt ~= "" then curText = txt end end,
			false,
			{ default = waitTime, onChange = function(v) waitTime = v end }
		)
	end

	function target:Waypoints(txt, delay, points)
		local list = (type(points) == "table") and points or {}
		local idx = 1
		target:Loop(txt, delay, function()
			if #list == 0 then return end
			local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.CFrame = CFrame.new(list[idx]) end
			idx = (idx % #list) + 1
		end)
	end

	function target:WalkSpeed(txt, minV, maxV, def)
		local spd = def or minV
		local function apply(char)
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = spd end
		end
		target:Slider(txt, minV, maxV, spd, function(v)
			spd = v
			apply(lp.Character)
		end)
		local conn = track(lp.CharacterAdded:Connect(function(char)
			if target:IsActive() then
				local hum = char:WaitForChild("Humanoid", 10)
				if hum then hum.WalkSpeed = spd end
			end
		end))
		target:OnReset(function()
			if conn then conn:Disconnect() end
		end)
	end

	return target
end

-- =========================================================
-- 7. ROOT-API + TABS
-- =========================================================
local mainEntry = nil
local api = buildContainerApi(function(v, obj, h)
	obj.Size = UDim2.new(1, 0, 0, h)
	if v.id == "small" then
		obj.Parent = c
		table.insert(rootBlocks, { type = "item", obj = obj, h = h })
		relayout()
	else
		mainEntry = mainEntry or newUserTab("Main")
		addBig(mainEntry, obj, h)
	end
end)

function api:Tab(name, defaultOpen)
	local tabName = tostring(name or "Tab")
	local headerH = 22

	-- kleines GUI
	local header = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, headerH), BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, c)
	corner(header, 3)
	paint(header, "BackgroundColor3", "tab")
	hover(header, function() return T.tab end)

	local tabLbl = mk("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 7, 0, 0), BackgroundTransparency = 1,
		Text = tabName, Font = GB, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, header)
	paint(tabLbl, "TextColor3", "text")

	local toggleSign = mk("TextLabel", {
		Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -20, 0, 0), BackgroundTransparency = 1,
		Text = (defaultOpen == false) and "+" or "-", Font = GB, TextSize = 13,
	}, header)
	paint(toggleSign, "TextColor3", "text")

	local body = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true }, c)

	local block = {
		type = "tab", header = header, headerH = headerH, body = body,
		isOpen = (defaultOpen == nil) and true or defaultOpen, children = {},
	}
	table.insert(rootBlocks, block)

	header.MouseButton1Click:Connect(function()
		block.isOpen = not block.isOpen
		toggleSign.Text = block.isOpen and "-" or "+"
		relayout()
	end)

	-- großes GUI
	local entry = newUserTab(tabName)
	if defaultOpen then selectBigTab(entry) end

	relayout()

	return buildContainerApi(function(v, obj, h)
		obj.Size = UDim2.new(1, 0, 0, h)
		if v.id == "small" then
			obj.Parent = body
			table.insert(block.children, { obj = obj, h = h })
			relayout()
		else
			addBig(entry, obj, h)
		end
	end)
end

refreshSettingsView()
relayout()
applyUiMode(currentMode)

return api
