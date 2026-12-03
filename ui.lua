local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local UILibrary = {}
UILibrary.__index = UILibrary

local TabClass = {}
TabClass.__index = TabClass

local function getGuiParent()
	local root = CoreGui
	pcall(function()
		if type(gethui) == "function" and gethui() then
			root = gethui()
		end
	end)
	return root
end

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
	return c
end

local function pad(parent, top, bottom, left, right)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or 0)
	p.PaddingBottom = UDim.new(0, bottom or 0)
	p.PaddingLeft = UDim.new(0, left or 0)
	p.PaddingRight = UDim.new(0, right or 0)
	p.Parent = parent
	return p
end

local function dragify(handle, target)
	local dragging = false
	local moveInput = nil
	local startPos = Vector2.zero
	local startFramePos = target.Position

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = input.Position
			startFramePos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			moveInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == moveInput then
			local delta = input.Position - startPos
			target.Position = UDim2.new(
				startFramePos.X.Scale,
				startFramePos.X.Offset + delta.X,
				startFramePos.Y.Scale,
				startFramePos.Y.Offset + delta.Y
			)
		end
	end)
end

function UILibrary.new(title)
	local self = setmetatable({}, UILibrary)
	self.Title = tostring(title or "Combat")
	self.Tabs = {}
	self.ActiveTab = nil
	self._saveData = {}
	self._saveFile = "combat_ui_" .. tostring(game.PlaceId) .. ".json"
	self._saveHooks = {}

	local parent = getGuiParent()
	local existing = parent:FindFirstChild("CombatUI")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CombatUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.Size = UDim2.new(0, 540, 0, 615)
	main.Position = UDim2.new(0.5, -270, 0.5, -307)
	main.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = gui
	corner(main, 14)

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 75)
	header.BackgroundColor3 = Color3.fromRGB(26, 26, 29)
	header.BorderSizePixel = 0
	header.Parent = main
	dragify(header, main)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "Title"
	titleLbl.Size = UDim2.new(1, -180, 1, 0)
	titleLbl.Position = UDim2.new(0, 25, 0, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = self.Title
	titleLbl.TextColor3 = Color3.fromRGB(238, 238, 240)
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 25
	titleLbl.Parent = header

	local topBtns = Instance.new("Frame")
	topBtns.Name = "TopButtons"
	topBtns.Size = UDim2.new(0, 122, 0, 55)
	topBtns.Position = UDim2.new(1, -140, 0.5, -27)
	topBtns.BackgroundTransparency = 1
	topBtns.Parent = header

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.Padding = UDim.new(0, 12)
	topLayout.Parent = topBtns

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "-"
	minBtn.Size = UDim2.new(0, 55, 0, 55)
	minBtn.BackgroundColor3 = Color3.fromRGB(46, 46, 50)
	minBtn.Text = "-"
	minBtn.TextColor3 = Color3.fromRGB(225, 225, 228)
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 25
	minBtn.BorderSizePixel = 0
	minBtn.Parent = topBtns
	corner(minBtn, 10)

	local sBtn = Instance.new("TextButton")
	sBtn.Name = "S"
	sBtn.Size = UDim2.new(0, 55, 0, 55)
	sBtn.BackgroundColor3 = Color3.fromRGB(46, 46, 50)
	sBtn.Text = "S"
	sBtn.TextColor3 = Color3.fromRGB(225, 225, 228)
	sBtn.Font = Enum.Font.GothamMedium
	sBtn.TextSize = 25
	sBtn.BorderSizePixel = 0
	sBtn.Parent = topBtns
	corner(sBtn, 10)

	local tabRow = Instance.new("Frame")
	tabRow.Name = "TabRow"
	tabRow.Size = UDim2.new(1, -50, 0, 34)
	tabRow.Position = UDim2.new(0, 25, 0, 82)
	tabRow.BackgroundTransparency = 1
	tabRow.Visible = false
	tabRow.Parent = main

	local tabRowLayout = Instance.new("UIListLayout")
	tabRowLayout.FillDirection = Enum.FillDirection.Horizontal
	tabRowLayout.Padding = UDim.new(0, 10)
	tabRowLayout.Parent = tabRow

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, 0, 1, -75)
	body.Position = UDim2.new(0, 0, 0, 75)
	body.BackgroundTransparency = 1
	body.Parent = main

	local minimized = false
	local savedSize = main.Size

	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			savedSize = main.Size
			body.Visible = false
			tabRow.Visible = false
			main.Size = UDim2.new(savedSize.X.Scale, savedSize.X.Offset, 0, 75)
		else
			main.Size = savedSize
			body.Visible = true
			if #self.Tabs > 1 then
				tabRow.Visible = true
			end
		end
	end)

	sBtn.MouseButton1Click:Connect(function()
		for _, fn in ipairs(self._saveHooks) do
			pcall(fn)
		end
		if type(writefile) == "function" then
			pcall(function()
				writefile(self._saveFile, HttpService:JSONEncode(self._saveData))
			end)
		end
	end)

	self._gui = gui
	self._main = main
	self._tabRow = tabRow
	self._body = body

	return self
end

function UILibrary:Tab(name, isDefault)
	local page = Instance.new("ScrollingFrame")
	page.Name = tostring(name) .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = Color3.fromRGB(70, 70, 76)
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = self._body
	pad(page, 10, 20, 25, 25)

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 14)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page

	local btn = Instance.new("TextButton")
	btn.Name = tostring(name) .. "Tab"
	btn.Size = UDim2.new(0, 96, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	btn.Text = tostring(name)
	btn.TextColor3 = Color3.fromRGB(190, 190, 196)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 14
	btn.BorderSizePixel = 0
	btn.Parent = self._tabRow
	corner(btn, 8)

	local tab = setmetatable({
		_ui = self,
		_name = name,
		_page = page,
		_btn = btn
	}, TabClass)

	table.insert(self.Tabs, tab)

	if #self.Tabs > 1 then
		self._tabRow.Visible = true
		self._body.Position = UDim2.new(0, 0, 0, 124)
		self._body.Size = UDim2.new(1, 0, 1, -124)
	end

	local function activate()
		for _, t in ipairs(self.Tabs) do
			t._page.Visible = false
			t._btn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
			t._btn.TextColor3 = Color3.fromRGB(190, 190, 196)
		end
		page.Visible = true
		btn.BackgroundColor3 = Color3.fromRGB(58, 58, 64)
		btn.TextColor3 = Color3.fromRGB(245, 245, 248)
		self.ActiveTab = tab
	end

	btn.MouseButton1Click:Connect(activate)

	if isDefault or not self.ActiveTab then
		activate()
	end

	return tab
end

function TabClass:Section(titleText)
	local lbl = Instance.new("TextLabel")
	lbl.Name = tostring(titleText) .. "Section"
	lbl.Size = UDim2.new(1, 0, 0, 28)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(titleText)
	lbl.TextColor3 = Color3.fromRGB(215, 215, 220)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 16
	lbl.Parent = self._page
	return lbl
end

function TabClass:Button(labelText, callback)
	local btn = Instance.new("TextButton")
	btn.Name = tostring(labelText) .. "Button"
	btn.Size = UDim2.new(1, 0, 0, 52)
	btn.BackgroundColor3 = Color3.fromRGB(48, 48, 52)
	btn.Text = tostring(labelText)
	btn.TextColor3 = Color3.fromRGB(235, 235, 238)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 16
	btn.BorderSizePixel = 0
	btn.Parent = self._page
	corner(btn, 8)

	btn.MouseButton1Click:Connect(function()
		if callback then
			pcall(callback)
		end
	end)

	return btn
end

function TabClass:TextBox(placeholderText, defaultText, onEnter)
	local box = Instance.new("TextBox")
	box.Name = tostring(placeholderText) .. "Input"
	box.Size = UDim2.new(1, 0, 0, 52)
	box.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	box.Text = tostring(defaultText or "")
	box.PlaceholderText = tostring(placeholderText or "TextBox")
	box.TextColor3 = Color3.fromRGB(225, 225, 228)
	box.PlaceholderColor3 = Color3.fromRGB(130, 130, 136)
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 16
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.Parent = self._page
	corner(box, 8)

	box.FocusLost:Connect(function(enterPressed)
		if onEnter then
			pcall(onEnter, box.Text, enterPressed)
		end
	end)

	return box
end

local function makeSwitch(parent, labelText, onChange)
	local row = Instance.new("Frame")
	row.Name = tostring(labelText) .. "Row"
	row.Size = UDim2.new(1, 0, 0, 80)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -120, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(labelText)
	lbl.TextColor3 = Color3.fromRGB(228, 228, 232)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 21
	lbl.Parent = row

	local track = Instance.new("TextButton")
	track.Name = "Track"
	track.Size = UDim2.new(0, 100, 0, 50)
	track.Position = UDim2.new(1, -100, 0.5, -25)
	track.BackgroundColor3 = Color3.fromRGB(56, 56, 61)
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.Parent = row
	corner(track, 25)

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.new(0, 36, 0, 36)
	knob.Position = UDim2.new(0, 7, 0.5, -18)
	knob.BackgroundColor3 = Color3.fromRGB(248, 248, 250)
	knob.BorderSizePixel = 0
	knob.Parent = track
	corner(knob, 18)

	local state = false
	local function setVal(v)
		state = (v == true)
		track.BackgroundColor3 = state and Color3.fromRGB(48, 155, 95) or Color3.fromRGB(56, 56, 61)
		knob.Position = state and UDim2.new(1, -43, 0.5, -18) or UDim2.new(0, 7, 0.5, -18)
		if onChange then
			onChange(state)
		end
	end

	track.MouseButton1Click:Connect(function()
		setVal(not state)
	end)

	return {
		Set = setVal,
		Get = function() return state end
	}
end

function TabClass:Loop(label, delayTime, callback)
	local active = false
	local uiRef = self._ui

	local sw = makeSwitch(self._page, label, function(isOn)
		active = isOn
		uiRef._saveData[label] = isOn
	end)

	table.insert(uiRef._saveHooks, function()
		uiRef._saveData[label] = active
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.1) do
			if active then
				pcall(callback)
			end
		end
	end)

	return sw
end

function TabClass:Selector(labelText, options, onSelect)
	local items = options or {}
	local idx = 1

	local btn = Instance.new("TextButton")
	btn.Name = tostring(labelText) .. "Selector"
	btn.Size = UDim2.new(1, 0, 0, 70)
	btn.BackgroundColor3 = Color3.fromRGB(46, 46, 50)
	btn.Text = tostring(items[idx] or labelText) .. "   >"
	btn.TextColor3 = Color3.fromRGB(232, 232, 236)
	btn.TextXAlignment = Enum.TextXAlignment.Right
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 22
	btn.BorderSizePixel = 0
	btn.Parent = self._page
	corner(btn, 10)
	pad(btn, 0, 0, 20, 20)

	btn.MouseButton1Click:Connect(function()
		if #items == 0 then return end
		idx = (idx % #items) + 1
		btn.Text = tostring(items[idx]) .. "   >"
		if onSelect then
			pcall(onSelect, items[idx], idx)
		end
	end)

	return btn
end

function TabClass:Picker(labelText, defaultColor, onPick)
	local palette = {
		Color3.fromRGB(248, 248, 250),
		Color3.fromRGB(225, 75, 75),
		Color3.fromRGB(65, 185, 115),
		Color3.fromRGB(75, 145, 235),
		Color3.fromRGB(235, 185, 65)
	}
	local idx = 1
	local curColor = defaultColor or palette[1]

	local row = Instance.new("Frame")
	row.Name = tostring(labelText) .. "Picker"
	row.Size = UDim2.new(1, 0, 0, 56)
	row.BackgroundTransparency = 1
	row.Parent = self._page

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(labelText)
	lbl.TextColor3 = Color3.fromRGB(228, 228, 232)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 18
	lbl.Parent = row

	local swatch = Instance.new("TextButton")
	swatch.Size = UDim2.new(0, 44, 0, 32)
	swatch.Position = UDim2.new(1, -44, 0.5, -16)
	swatch.BackgroundColor3 = curColor
	swatch.Text = ""
	swatch.BorderSizePixel = 0
	swatch.Parent = row
	corner(swatch, 6)

	swatch.MouseButton1Click:Connect(function()
		idx = (idx % #palette) + 1
		curColor = palette[idx]
		swatch.BackgroundColor3 = curColor
		if onPick then
			pcall(onPick, curColor)
		end
	end)

	return swatch
end

function TabClass:BoxLoop(label, defaultText, delayTime, callback)
	local current = tostring(defaultText or "")
	local active = false
	local uiRef = self._ui

	local boxFrame = Instance.new("Frame")
	boxFrame.Name = tostring(label) .. "Box"
	boxFrame.Size = UDim2.new(1, 0, 0, 66)
	boxFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	boxFrame.BorderSizePixel = 0
	boxFrame.Parent = self._page
	corner(boxFrame, 10)

	local textBox = Instance.new("TextBox")
	textBox.Size = UDim2.new(1, -165, 1, 0)
	textBox.Position = UDim2.new(0, 18, 0, 0)
	textBox.BackgroundTransparency = 1
	textBox.Text = current
	textBox.PlaceholderText = tostring(label)
	textBox.TextColor3 = Color3.fromRGB(225, 225, 228)
	textBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 136)
	textBox.TextXAlignment = Enum.TextXAlignment.Left
	textBox.Font = Enum.Font.GothamMedium
	textBox.TextSize = 18
	textBox.ClearTextOnFocus = false
	textBox.Parent = boxFrame

	local setBtn = Instance.new("TextButton")
	setBtn.Size = UDim2.new(0, 136, 0, 46)
	setBtn.Position = UDim2.new(1, -146, 0.5, -23)
	setBtn.BackgroundColor3 = Color3.fromRGB(54, 54, 59)
	setBtn.Text = "Set Egg"
	setBtn.TextColor3 = Color3.fromRGB(238, 238, 240)
	setBtn.Font = Enum.Font.GothamBold
	setBtn.TextSize = 16
	setBtn.BorderSizePixel = 0
	setBtn.Parent = boxFrame
	corner(setBtn, 8)

	textBox.FocusLost:Connect(function()
		current = textBox.Text
		uiRef._saveData[label .. "_text"] = current
	end)

	setBtn.MouseButton1Click:Connect(function()
		current = textBox.Text
		uiRef._saveData[label .. "_text"] = current
		active = not active
		setBtn.BackgroundColor3 = active and Color3.fromRGB(48, 155, 95) or Color3.fromRGB(54, 54, 59)
		if active and callback then
			pcall(callback, current)
		end
	end)

	table.insert(uiRef._saveHooks, function()
		uiRef._saveData[label .. "_text"] = current
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.5) do
			if active and callback then
				pcall(callback, current)
			end
		end
	end)

	return {
		GetText = function() return current end
	}
end

function TabClass:Waypoints(label, delayTime, waypoints)
	local active = false
	waypoints = waypoints or {}

	local sw = makeSwitch(self._page, label, function(isOn)
		active = isOn
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.5) do
			if active then
				pcall(function()
					local char = Players.LocalPlayer.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if root then
						for _, wp in ipairs(waypoints) do
							if not active then break end
							root.CFrame = CFrame.new(wp)
							task.wait(delayTime or 0.5)
						end
					end
				end)
			end
		end
	end)

	return sw
end

function TabClass:WalkSpeed(label, minVal, maxVal, defaultVal)
	local minS = tonumber(minVal) or 16
	local maxS = tonumber(maxVal) or 150
	local curS = math.clamp(tonumber(defaultVal) or 16, minS, maxS)
	local uiRef = self._ui

	local wrap = Instance.new("Frame")
	wrap.Name = tostring(label) .. "Slider"
	wrap.Size = UDim2.new(1, 0, 0, 70)
	wrap.BackgroundTransparency = 1
	wrap.Parent = self._page

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 40)
	top.BackgroundTransparency = 1
	top.Parent = wrap

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -90, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(label)
	lbl.TextColor3 = Color3.fromRGB(228, 228, 232)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 21
	lbl.Parent = top

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0, 80, 1, 0)
	valLbl.Position = UDim2.new(1, -80, 0, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = tostring(curS)
	valLbl.TextColor3 = Color3.fromRGB(228, 228, 232)
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 21
	valLbl.Parent = top

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 9)
	bar.Position = UDim2.new(0, 0, 1, -12)
	bar.BackgroundColor3 = Color3.fromRGB(58, 58, 64)
	bar.BorderSizePixel = 0
	bar.Parent = wrap
	corner(bar, 4)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((curS - minS) / math.max(maxS - minS, 1), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 4)

	local function setSpeed(v)
		curS = math.clamp(math.floor(tonumber(v) or minS), minS, maxS)
		valLbl.Text = tostring(curS)
		fill.Size = UDim2.new(math.clamp((curS - minS) / math.max(maxS - minS, 1), 0, 1), 0, 1, 0)
		uiRef._saveData[label] = curS
		pcall(function()
			local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = curS
			end
		end)
	end

	local dragging = false
	local function applyAtX(x)
		local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		setSpeed(minS + alpha * (maxS - minS))
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			applyAtX(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			applyAtX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	table.insert(uiRef._saveHooks, function()
		uiRef._saveData[label] = curS
	end)

	task.spawn(function()
		while task.wait(0.25) do
			pcall(function()
				local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.WalkSpeed ~= curS then
					hum.WalkSpeed = curS
				end
			end)
		end
	end)

	return {
		Set = setSpeed,
		Get = function() return curS end
	}
end

return function(title)
	return UILibrary.new(title)
end
