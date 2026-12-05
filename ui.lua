local Players = game:GetService("Players")
local uis = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

local env = (type(getgenv) == "function") and getgenv() or _G

if env.__MyUiResetHooks then
	for _, fn in ipairs(env.__MyUiResetHooks) do pcall(fn, true) end
end
env.__MyUiResetHooks = {}

env.__MyUiSession = (env.__MyUiSession or 0) + 1
local mySession = env.__MyUiSession

if env.__MyUiConns then
	for _, cn in ipairs(env.__MyUiConns) do pcall(function() cn:Disconnect() end) end
end
env.__MyUiConns = {}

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

local function shutdown()
	for _, fn in ipairs(env.__MyUiResetHooks) do pcall(fn, true) end
	env.__MyUiResetHooks = {}
	env.__MyUiSession += 1
	for _, cn in ipairs(env.__MyUiConns) do pcall(function() cn:Disconnect() end) end
	env.__MyUiConns = {}
	g:Destroy()
end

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

local function themeFrom(o)
	return {
		window = o.win, header = o.hdr, tab = o.tab, text = o.txt,
		btnS = o.btn, btnC = o.btn, btnMin = o.btn, btnX = o.xbg or rgb(70, 40, 43), btnText = o.txt, btnXText = rgb(235, 110, 115),
		button = o.btn, buttonText = o.txt,
		toggleOff = o.off, toggleOn = o.on,
		box = o.btn, boxText = o.txt, field = o.hdr,
		sliderTrack = o.btn, sliderFill = o.fill or o.on,
		dropdown = o.btn, dropdownText = o.txt,
	}
end

local BLUE = themeFrom({ win = rgb(20, 26, 42), hdr = rgb(13, 18, 32), tab = rgb(28, 38, 62), btn = rgb(38, 52, 88), txt = rgb(230, 238, 255), on = rgb(75, 145, 255), off = rgb(60, 72, 100) })

local TEMPLATES = {
	{ name = "Dark", colors = DEFAULT, alpha = 0 },
	{ name = "Red", colors = themeFrom({ win = rgb(40, 20, 22), hdr = rgb(30, 12, 14), tab = rgb(58, 28, 30), btn = rgb(82, 36, 40), txt = rgb(255, 235, 235), on = rgb(235, 70, 70), off = rgb(96, 56, 58) }), alpha = 0 },
	{ name = "Blue", colors = BLUE, alpha = 0 },
	{ name = "Green", colors = themeFrom({ win = rgb(20, 36, 26), hdr = rgb(12, 26, 17), tab = rgb(28, 54, 38), btn = rgb(38, 76, 52), txt = rgb(232, 255, 240), on = rgb(70, 195, 115), off = rgb(58, 92, 68) }), alpha = 0 },
	{ name = "Purple", colors = themeFrom({ win = rgb(32, 22, 44), hdr = rgb(23, 14, 34), tab = rgb(48, 32, 68), btn = rgb(68, 46, 96), txt = rgb(245, 235, 255), on = rgb(185, 95, 245), off = rgb(88, 68, 110) }), alpha = 0 },
	{ name = "Orange", colors = themeFrom({ win = rgb(42, 30, 20), hdr = rgb(32, 22, 13), tab = rgb(64, 44, 28), btn = rgb(92, 62, 36), txt = rgb(255, 242, 228), on = rgb(245, 150, 50), off = rgb(110, 84, 60) }), alpha = 0 },
	{ name = "Pink", colors = themeFrom({ win = rgb(44, 24, 36), hdr = rgb(34, 16, 27), tab = rgb(66, 36, 54), btn = rgb(94, 50, 76), txt = rgb(255, 236, 247), on = rgb(250, 110, 180), off = rgb(112, 70, 98) }), alpha = 0 },
	{ name = "Light", colors = themeFrom({ win = rgb(236, 236, 241), hdr = rgb(220, 220, 228), tab = rgb(206, 206, 215), btn = rgb(190, 190, 200), txt = rgb(30, 30, 34), on = rgb(45, 165, 85), off = rgb(150, 150, 160), fill = rgb(60, 60, 66), xbg = rgb(236, 200, 200) }), alpha = 0 },
	{ name = "Transparent", colors = themeFrom({ win = rgb(18, 18, 20), hdr = rgb(10, 10, 12), tab = rgb(40, 40, 44), btn = rgb(60, 60, 66), txt = rgb(240, 240, 244), on = rgb(45, 165, 85), off = rgb(90, 90, 96), fill = rgb(240, 240, 244) }), alpha = 0.55 },
	{ name = "Glass Blue", colors = BLUE, alpha = 0.5 },
}

local GROUPS = {
	{ "Whole UI", { { "window", "Background" }, { "header", "Title bar" }, { "tab", "Tabs / Rows" }, { "text", "Text" } } },
	{ "Header Buttons", { { "btnC", "Gear Button" }, { "btnS", "Clock Button" }, { "btnMin", "- Button" }, { "btnX", "X Button" }, { "btnText", "Icon / Text" }, { "btnXText", "X Text" } } },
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
local OPT_FILE = "MyShortUI_options.json"
local T = {}
local ALPHA = 0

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
	if type(data) == "table" and type(data.alpha) == "number" then
		ALPHA = math.clamp(data.alpha, 0, 0.9)
	end
end
loadTheme()

local function toByte(x) return math.floor(x * 255 + 0.5) end

local saveToken = 0
local function saveTheme()
	local data = { alpha = ALPHA }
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

local NO_ALPHA = { toggleOff = true, toggleOn = true, sliderFill = true }

local function paint(inst, prop, key, noAlpha)
	bind(key, function() inst[prop] = T[key] end)
	if prop == "BackgroundColor3" and not noAlpha and not NO_ALPHA[key] then
		bind("alpha", function() inst.BackgroundTransparency = ALPHA end)
	end
end

local function setColor(key, col, noSave)
	T[key] = col
	for _, fn in ipairs(bindings[key] or {}) do pcall(fn) end
	if not noSave then saveTheme() end
end

local function setAlpha(a, noSave)
	ALPHA = math.clamp(a, 0, 0.9)
	for _, fn in ipairs(bindings.alpha or {}) do pcall(fn) end
	if not noSave then saveTheme() end
end

local function applyTemplate(tpl)
	for k, v in pairs(DEFAULT) do setColor(k, tpl.colors[k] or v, true) end
	setAlpha(tpl.alpha, true)
	saveTheme()
end

local function resetTheme()
	applyTemplate(TEMPLATES[1])
end

local function themeToLua()
	local out = { "{" }
	for _, k in ipairs(KEYS) do
		local c = T[k]
		table.insert(out, string.format("\t%s = Color3.fromRGB(%d, %d, %d),", k, toByte(c.R), toByte(c.G), toByte(c.B)))
	end
	table.insert(out, string.format("\talpha = %.2f,", ALPHA))
	table.insert(out, "}")
	return table.concat(out, "\n")
end

local saved = {}
local optRegistry = {}
local idCount = {}

local function loadSaved()
	local data = env.MyShortUiSaved
	if type(data) ~= "table" then
		pcall(function()
			if type(isfile) == "function" and isfile(OPT_FILE) then
				data = HttpService:JSONDecode(readfile(OPT_FILE))
			end
		end)
	end
	saved = (type(data) == "table") and data or {}
end
loadSaved()

local function writeOptions(data)
	pcall(function()
		if type(writefile) == "function" then
			writefile(OPT_FILE, HttpService:JSONEncode(data))
		end
	end)
end

local function saveOptions()
	local data = {}
	local n = 0
	for _, e in ipairs(optRegistry) do
		local ok, val = pcall(e.get)
		if ok and val ~= nil then
			data[e.id] = val
			n += 1
		end
	end
	saved = data
	env.MyShortUiSaved = data
	writeOptions(data)
	return n
end

local function clearSaved()
	saved = {}
	env.MyShortUiSaved = nil
	writeOptions({})
end

local function makeId(scope, kind, label)
	local base = scope .. "|" .. kind .. "|" .. label
	idCount[base] = (idCount[base] or 0) + 1
	if idCount[base] > 1 then return base .. "#" .. idCount[base] end
	return base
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

local VIEWS = {
	{ id = "small", ts = 11, r = 3, lpad = 0, ipad = 7, rowBg = false, btnH = 24, togH = 22, slH = 26, secH = 16, pickH = 22,
		dot = 14, inW = 48, inH = 18, slTopY = 0, slTrY = 21, slTrH = 3, pickW = 22, pickBH = 14 },
	{ id = "big", ts = 12, r = 4, lpad = 10, ipad = 10, rowBg = true, btnH = 28, togH = 28, slH = 34, secH = 20, pickH = 28,
		dot = 16, inW = 54, inH = 20, slTopY = 3, slTrY = 24, slTrH = 4, pickW = 26, pickBH = 16 },
}

local settingsMode, themeMode = false, false
local settingEntries = {}
local hdrRefresh = {}
local modeBtns = {}
local themeEntry = nil
local activeBigTab = nil
local currentMode = (env.MyShortUiMode == "big") and "big" or "small"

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
	bind("alpha", function() b.BackgroundTransparency = ALPHA end)
	table.insert(hdrRefresh, refresh)
	hover(b, base)
	return b
end

local function ringIcon(btn, diameter)
	local ring = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, diameter, 0, diameter),
		BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 11,
	}, btn)
	corner(ring, diameter)
	local st = mk("UIStroke", { Thickness = 2, Color = T.btnText }, ring)
	bind("btnText", function() st.Color = T.btnText end)
end

local function iconPart(btn, w, h, ax, ay, px, py, rot)
	local f = mk("Frame", {
		AnchorPoint = Vector2.new(ax, ay), Position = UDim2.new(0.5, px, 0.5, py), Size = UDim2.new(0, w, 0, h),
		BorderSizePixel = 0, Rotation = rot or 0, ZIndex = 11,
	}, btn)
	paint(f, "BackgroundColor3", "btnText", true)
end

local function gearIcon(btn)
	ringIcon(btn, 9)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		iconPart(btn, 3, 3, 0.5, 0.5, math.cos(a) * 6.5, math.sin(a) * 6.5, i * 45)
	end
end

local function clockIcon(btn)
	ringIcon(btn, 12)
	iconPart(btn, 2, 5, 0.5, 1, 0, 0, 0)
	iconPart(btn, 4, 2, 0, 0.5, 0, 0, 0)
end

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
bind("header", function() topFix.BackgroundColor3 = T.header end)
bind("alpha", function() topFix.BackgroundTransparency = ALPHA > 0 and 1 or 0 end)

local titleLbl = mk("TextLabel", {
	Size = UDim2.new(1, -102, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1,
	Text = "Combat", Font = GB, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, top)
paint(titleLbl, "TextColor3", "text")

makeDraggable(m, top)

local gearBtn = hdrButton(top, "", "btnC", 20, -90, 11, function() return themeMode end)
gearIcon(gearBtn)
local clockBtn = hdrButton(top, "", "btnS", 20, -68, 11, function() return settingsMode end)
clockIcon(clockBtn)
local minBtn = hdrButton(top, "-", "btnMin", 20, -46, 14)
local xBtn = hdrButton(top, "X", "btnX", 20, -24, 11, nil, "btnXText")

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
clockBtn.MouseButton1Click:Connect(function()
	if not open then open = true end
	themeMode = false
	settingsMode = not settingsMode
	relayout()
	refreshSettingsView()
end)
gearBtn.MouseButton1Click:Connect(function()
	if not open then open = true end
	themeMode = not themeMode
	relayout()
	refreshHdr()
end)
xBtn.MouseButton1Click:Connect(shutdown)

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
bind("header", function() bTopFix.BackgroundColor3 = T.header end)
bind("alpha", function() bTopFix.BackgroundTransparency = ALPHA > 0 and 1 or 0 end)

makeDraggable(bm, bTop)

local bTitle = mk("TextLabel", {
	Size = UDim2.new(1, -118, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
	Text = "Combat", Font = GB, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
}, bTop)
paint(bTitle, "TextColor3", "text")

local bGearBtn = hdrButton(bTop, "", "btnC", 22, -99, 11, function() return activeBigTab ~= nil and activeBigTab == themeEntry end)
gearIcon(bGearBtn)
local bClockBtn = hdrButton(bTop, "", "btnS", 22, -74, 11, function() return settingsMode end)
clockIcon(bClockBtn)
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

local bigPill = mk("TextButton", {
	Name = "BigPill", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 150, 0, 30), Position = UDim2.new(0.5, 0, 0, 12),
	BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false,
}, g)
corner(bigPill, 15)
paint(bigPill, "BackgroundColor3", "header")
mk("UIStroke", { Thickness = 1, Color = rgb(80, 80, 88) }, bigPill)
local pillLbl = mk("TextLabel", {
	Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1,
	Text = "Combat", Font = GB, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
}, bigPill)
paint(pillLbl, "TextColor3", "text")
local pillPlus = mk("TextLabel", {
	Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -28, 0, 0), BackgroundTransparency = 1,
	Text = "+", Font = GB, TextSize = 16,
}, bigPill)
paint(pillPlus, "TextColor3", "btnText")

local bigOpen = true
local bigTabs, userTabs, prevTab, firstUserTab = {}, 0, nil, nil

local function refreshBigTabs()
	for _, t in ipairs(bigTabs) do
		local sel = (t == activeBigTab)
		t.btn.BackgroundColor3 = sel and lighten(T.tab, 0.15) or T.tab
		t.btn.BackgroundTransparency = ALPHA
		t.btn.TextColor3 = sel and T.text or T.text:Lerp(T.tab, 0.45)
		t.scroll.Visible = sel
	end
	refreshHdr()
end
bind({ "tab", "text", "alpha" }, refreshBigTabs)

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
	local isBig = currentMode == "big"
	bm.Visible = isBig and bigOpen
	bigPill.Visible = isBig and not bigOpen
end

bMinBtn.MouseButton1Click:Connect(function() setBigOpen(false) end)
bigPill.MouseButton1Click:Connect(function() setBigOpen(true) end)
bCloseBtn.MouseButton1Click:Connect(shutdown)

bClockBtn.MouseButton1Click:Connect(function()
	settingsMode = not settingsMode
	refreshSettingsView()
end)

bGearBtn.MouseButton1Click:Connect(function()
	if activeBigTab == themeEntry then
		selectBigTab(prevTab or firstUserTab or themeEntry)
	else
		prevTab = activeBigTab
		selectBigTab(themeEntry)
	end
end)

local function applyUiMode(modeStr)
	currentMode = (modeStr == "big") and "big" or "small"
	env.MyShortUiMode = currentMode
	local isBig = (currentMode == "big")
	m.Visible = not isBig
	bm.Visible = isBig and bigOpen
	bigPill.Visible = isBig and not bigOpen
	if isBig and not activeBigTab then selectBigTab(firstUserTab or themeEntry) end
	for _, b in ipairs(modeBtns) do
		b.Text = isBig and "Switch to Small UI" or "Switch to Big UI"
	end
end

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

	local function flashButton(text, fn)
		local b
		b = plainButton(text, function()
			local msg = fn()
			b.Text = msg
			task.delay(1.4, function() b.Text = text end)
		end)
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
		paint(sw, "BackgroundColor3", key, true)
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

	header("Options")
	flashButton("Save current options", function()
		return "Saved (" .. saveOptions() .. ")"
	end)
	flashButton("Clear saved options", function()
		clearSaved()
		return "Cleared"
	end)

	header("Templates")
	local grid = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nxt() }, parent)
	mk("UIGridLayout", {
		CellSize = UDim2.new(0.5, -2, 0, v.btnH), CellPadding = UDim2.new(0, 4, 0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	for i, tpl in ipairs(TEMPLATES) do
		local b = mk("TextButton", {
			BorderSizePixel = 0, Text = tpl.name, Font = GB, TextSize = v.ts, TextColor3 = tpl.colors.buttonText,
			BackgroundColor3 = tpl.colors.button, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i,
		}, grid)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b)
		corner(b, v.r)
		local d = mk("Frame", { Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(1, -14, 0.5, -4), BorderSizePixel = 0, BackgroundColor3 = tpl.colors.toggleOn }, b)
		corner(d, 8)
		b.MouseButton1Click:Connect(function() applyTemplate(tpl) end)
	end

	header("Transparency")
	local trow = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BorderSizePixel = 0, LayoutOrder = nxt() }, parent)
	corner(trow, v.r)
	paint(trow, "BackgroundColor3", "tab")
	local tl = newText(trow, v, "Amount", "text")
	tl.Size = UDim2.new(1, -60, 0, 16)
	tl.Position = UDim2.new(0, 8, 0, 3)
	local tv = mk("TextLabel", {
		Size = UDim2.new(0, 40, 0, 14), Position = UDim2.new(1, -48, 0, 4), BorderSizePixel = 0, Text = "", Font = GB, TextSize = v.ts,
	}, trow)
	corner(tv, v.r)
	paint(tv, "BackgroundColor3", "field")
	paint(tv, "TextColor3", "boxText")
	local tbar = mk("TextButton", { Size = UDim2.new(1, -16, 0, 4), Position = UDim2.new(0, 8, 0, 24), BorderSizePixel = 0, Text = "", AutoButtonColor = false }, trow)
	corner(tbar, 2)
	paint(tbar, "BackgroundColor3", "sliderTrack")
	local tfill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, tbar)
	corner(tfill, 2)
	paint(tfill, "BackgroundColor3", "sliderFill")
	dragger(tbar, function(p) setAlpha(math.floor(p * 90 + 0.5) / 100) end)
	bind("alpha", function()
		tfill.Size = UDim2.new(ALPHA / 0.9, 0, 1, 0)
		tv.Text = math.floor(ALPHA * 100 + 0.5) .. "%"
	end)

	for _, grp in ipairs(GROUPS) do
		header(grp[1])
		for _, it in ipairs(grp[2]) do colorRow(it[1], it[2]) end
	end

	plainButton("Reset Theme", resetTheme)
	flashButton("Copy Theme (Lua)", function()
		pcall(function() setclipboard(themeToLua()) end)
		return "Copied!"
	end)
end

buildThemeEditor(themePanel, VIEWS[1])

themeEntry = createBigTab("Settings", 9999)
buildThemeEditor(themeEntry.scroll, VIEWS[2])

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

local function buildContainerApi(add, scope)
	local target = {}

	local function register(kind, label, getFn)
		local id = makeId(scope, kind, label)
		table.insert(optRegistry, { id = id, get = getFn })
		return id, saved[id]
	end

	local function restoreCall(fn)
		task.defer(function()
			if target:IsActive() then pcall(fn) end
		end)
	end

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
		pillLbl.Text = s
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
		local id, sv = register("Box", phStr, function() return boxes[1] and boxes[1].Text or nil end)
		local initText = tostring(def or "")
		local restored = type(sv) == "string"
		if restored then initText = sv end
		for _, v in ipairs(VIEWS) do
			local row = mk("Frame", { BackgroundTransparency = 1 })
			local box = mk("TextBox", {
				Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Text = initText, PlaceholderText = phStr,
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
		if restored then
			restoreCall(function()
				if type(cb) == "function" then cb(initText) end
			end)
		end
	end

	function target:BoxToggle(ph, defText, onToggle, onText, defState, delayCfg)
		local phStr = tostring(ph or "...")
		local initText = tostring(defText or "")
		local s = defState and true or false
		local defD, onD = parseDelay(delayCfg, 0.5)
		local syncers, boxes = {}, {}

		local id, sv = register("BoxToggle", phStr, function()
			return { t = boxes[1] and boxes[1].Text or initText, on = s }
		end)
		local restored = type(sv) == "table"
		if restored then
			if type(sv.t) == "string" then initText = sv.t end
			if type(sv.on) == "boolean" then s = sv.on end
		end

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
		if restored then
			restoreCall(function()
				if type(onText) == "function" then onText(initText, s) end
				if s then setState(true, true) end
			end)
		end
		target:OnReset(function()
			local was = s
			setState(false, was)
		end)
		return boxes[1]
	end

	function target:Toggle(txt, cb, def, delayCfg)
		local label = tostring(txt or "Toggle")
		local s = def and true or false
		local defD, onD = parseDelay(delayCfg, 0.5)
		local syncers = {}

		local id, sv = register("Toggle", label, function() return s end)
		local restored = type(sv) == "boolean"
		if restored then s = sv end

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
		if restored and s then
			restoreCall(function() setState(true, true) end)
		end
		target:OnReset(function()
			local was = s
			setState(false, was)
		end)
	end

	function target:Dropdown(items, cb, def, delayCfg)
		local list = (type(items) == "table") and items or {}
		local startIdx = 1
		if def ~= nil and #list > 0 then startIdx = table.find(list, def) or 1 end
		local idx = startIdx
		local defD, onD = parseDelay(delayCfg, 0.5)
		local btns = {}

		local id, sv = register("Dropdown", tostring(list[1] or "Drop"), function() return idx end)
		local restored = false
		if type(sv) == "number" and sv >= 1 and sv <= #list and sv == math.floor(sv) then
			idx = sv
			restored = true
		end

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

		if restored then
			restoreCall(function()
				if type(cb) == "function" then cb(list[idx]) end
			end)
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

		local id, sv = register("Slider", label, function() return val end)
		local restored = type(sv) == "number"
		if restored then val = math.clamp(math.round(sv), lo, hi) end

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
		if restored then
			restoreCall(function() setVal(val, true) end)
		end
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

		local id, sv = register("Picker", label, function()
			return { toByte(curCol.R), toByte(curCol.G), toByte(curCol.B) }
		end)
		local restored = false
		if type(sv) == "table" and #sv == 3 then
			curCol = Color3.fromRGB(sv[1], sv[2], sv[3])
			restored = true
			for i, pc in ipairs(palette) do
				if toByte(pc.R) == sv[1] and toByte(pc.G) == sv[2] and toByte(pc.B) == sv[3] then idx = i end
			end
		end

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

		if restored then
			restoreCall(function()
				if type(cb) == "function" then cb(curCol) end
			end)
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
end, "Main")

function api:Tab(name, defaultOpen)
	local tabName = tostring(name or "Tab")
	local headerH = 22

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
	end, tabName)
end

refreshSettingsView()
relayout()
applyUiMode(currentMode)

return api
