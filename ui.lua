local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local UILibrary = {}
UILibrary.__index = UILibrary

local TabClass = {}
TabClass.__index = TabClass

local function getGuiRoot()
	local root = CoreGui
	pcall(function()
		if type(gethui) == "function" and gethui() then
			root = gethui()
		end
	end)
	return root
end

local function round(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = parent
	return corner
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

local function makeDraggable(handle, frame)
	local dragging = false
	local activeInput = nil
	local startMouse = Vector2.zero
	local startPos = frame.Position

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startMouse = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput then
			local delta = input.Position - startMouse
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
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
	self._saveFile = "fg_ui_" .. tostring(game.PlaceId) .. ".json"
	self._saveHooks = {}

	local guiRoot = getGuiRoot()
	local old = guiRoot:FindFirstChild("FG_CombatUI")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "FG_CombatUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiRoot

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.Size = UDim2.new(0, 336, 0, 368)
	main.Position = UDim2.new(0.5, -168, 0.5, -184)
	main.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = gui
	round(main, 12)

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 50)
	header.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
	header.BorderSizePixel = 0
	header.Parent = main
	makeDraggable(header, main)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "Title"
	titleLbl.Size = UDim2.new(1, -110, 1, 0)
	titleLbl.Position = UDim2.new(0, 18, 0, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = self.Title
	titleLbl.TextColor3 = Color3.fromRGB(236, 236, 239)
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 16
	titleLbl.Parent = header

	local topBtns = Instance.new("Frame")
	topBtns.Name = "TopButtons"
	topBtns.Size = UDim2.new(0, 80, 0, 32)
	topBtns.Position = UDim2.new(1, -96, 0.5, -16)
	topBtns.BackgroundTransparency = 1
	topBtns.Parent = header

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.Padding = UDim.new(0, 8)
	topLayout.Parent = topBtns

	local sBtn = Instance.new("TextButton")
	sBtn.Name = "SaveBtn"
	sBtn.Size = UDim2.new(0, 32, 0, 32)
	sBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 49)
	sBtn.Text = "S"
	sBtn.TextColor3 = Color3.fromRGB(224, 224, 228)
	sBtn.Font = Enum.Font.GothamMedium
	sBtn.TextSize = 14
	sBtn.BorderSizePixel = 0
	sBtn.Parent = topBtns
	round(sBtn, 8)

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinBtn"
	minBtn.Size = UDim2.new(0, 32, 0, 32)
	minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 49)
	minBtn.Text = "-"
	minBtn.TextColor3 = Color3.fromRGB(224, 224, 228)
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 16
	minBtn.BorderSizePixel = 0
	minBtn.Parent = topBtns
	round(minBtn, 8)

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, -36, 0, 24)
	tabBar.Position = UDim2.new(0, 18, 0, 50)
	tabBar.BackgroundTransparency = 1
	tabBar.Visible = false
	tabBar.Parent = main

	local tabBarLayout = Instance.new("UIListLayout")
	tabBarLayout.FillDirection = Enum.FillDirection.Horizontal
	tabBarLayout.Padding = UDim.new(0, 8)
	tabBarLayout.Parent = tabBar

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -50)
	content.Position = UDim2.new(0, 0, 0, 50)
	content.BackgroundTransparency = 1
	content.Parent = main

	local isMin = false
	local fullSize = main.Size

	minBtn.MouseButton1Click:Connect(function()
		isMin = not isMin
		if isMin then
			fullSize = main.Size
			content.Visible = false
			tabBar.Visible = false
			main.Size = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 50)
		else
			main.Size = fullSize
			content.Visible = true
			if #self.Tabs > 1 then
				tabBar.Visible = true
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
	self._tabBar = tabBar
	self._content = content

	return self
end

function UILibrary:Tab(name, isDefault)
	local page = Instance.new("ScrollingFrame")
	page.Name = tostring(name) .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = Color3.fromRGB(70, 70, 76)
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = self._content
	pad(page, 6, 16, 18, 18)

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 14)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page

	local btn = Instance.new("TextButton")
	btn.Name = tostring(name) .. "Tab"
	btn.Size = UDim2.new(0, 72, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	btn.Text = tostring(name)
	btn.TextColor3 = Color3.fromRGB(185, 185, 192)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.BorderSizePixel = 0
	btn.Parent = self._tabBar
	round(btn, 6)

	local tab = setmetatable({
		_ui = self,
		_name = name,
		_page = page,
		_btn = btn
	}, TabClass)

	table.insert(self.Tabs, tab)

	if #self.Tabs > 1 then
		self._tabBar.Visible = true
		self._content.Position = UDim2.new(0, 0, 0, 78)
		self._content.Size = UDim2.new(1, 0, 1, -78)
	end

	local function selectTab()
		for _, t in ipairs(self.Tabs) do
			t._page.Visible = false
			t._btn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
			t._btn.TextColor3 = Color3.fromRGB(185, 185, 192)
		end
		page.Visible = true
		btn.BackgroundColor3 = Color3.fromRGB(58, 58, 64)
		btn.TextColor3 = Color3.fromRGB(245, 245, 248)
		self.ActiveTab = tab
	end

	btn.MouseButton1Click:Connect(selectTab)

	if isDefault or not self.ActiveTab then
		selectTab()
	end

	return tab
end

local function buildSwitch(parent, text, onChange)
	local row = Instance.new("Frame")
	row.Name = tostring(text) .. "Switch"
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -64, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = tostring(text)
	label.TextColor3 = Color3.fromRGB(224, 224, 228)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.Parent = row

	local track = Instance.new("TextButton")
	track.Name = "Track"
	track.Size = UDim2.new(0, 52, 0, 28)
	track.Position = UDim2.new(1, -52, 0.5, -14)
	track.BackgroundColor3 = Color3.fromRGB(58, 58, 63)
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.Parent = row
	round(track, 14)

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.new(0, 22, 0, 22)
	knob.Position = UDim2.new(0, 3, 0.5, -11)
	knob.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
	knob.BorderSizePixel = 0
	knob.Parent = track
	round(knob, 11)

	local enabled = false
	local function setState(v)
		enabled = (v == true)
		track.BackgroundColor3 = enabled and Color3.fromRGB(96, 108, 124) or Color3.fromRGB(58, 58, 63)
		knob.Position = enabled and UDim2.new(1, -25, 0.5, -11) or UDim2.new(0, 3, 0.5, -11)
		if onChange then
			onChange(enabled)
		end
	end

	track.MouseButton1Click:Connect(function()
		setState(not enabled)
	end)

	return {
		Set = setState,
		Get = function() return enabled end
	}
end

function TabClass:Loop(label, delayTime, callback)
	local active = false
	local uiRef = self._ui

	local sw = buildSwitch(self._page, label, function(isOn)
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

function TabClass:BoxLoop(label, defaultText, delayTime, callback)
	local current = tostring(defaultText or "")
	local active = false
	local uiRef = self._ui

	local boxFrame = Instance.new("Frame")
	boxFrame.Name = tostring(label) .. "Box"
	boxFrame.Size = UDim2.new(1, 0, 0, 44)
	boxFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	boxFrame.BorderSizePixel = 0
	boxFrame.Parent = self._page
	round(boxFrame, 8)

	local inputBox = Instance.new("TextBox")
	inputBox.Size = UDim2.new(1, -114, 1, 0)
	inputBox.Position = UDim2.new(0, 12, 0, 0)
	inputBox.BackgroundTransparency = 1
	inputBox.Text = current
	inputBox.PlaceholderText = tostring(label)
	inputBox.TextColor3 = Color3.fromRGB(220, 220, 224)
	inputBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 136)
	inputBox.TextXAlignment = Enum.TextXAlignment.Left
	inputBox.Font = Enum.Font.GothamMedium
	inputBox.TextSize = 14
	inputBox.ClearTextOnFocus = false
	inputBox.Parent = boxFrame

	local setBtn = Instance.new("TextButton")
	setBtn.Size = UDim2.new(0, 96, 0, 32)
	setBtn.Position = UDim2.new(1, -102, 0.5, -16)
	setBtn.BackgroundColor3 = Color3.fromRGB(54, 54, 59)
	setBtn.Text = "Set " .. tostring(label):gsub(" Name$", "")
	setBtn.TextColor3 = Color3.fromRGB(235, 235, 238)
	setBtn.Font = Enum.Font.GothamMedium
	setBtn.TextSize = 13
	setBtn.BorderSizePixel = 0
	setBtn.Parent = boxFrame
	round(setBtn, 6)

	inputBox.FocusLost:Connect(function()
		current = inputBox.Text
		uiRef._saveData[label .. "_text"] = current
	end)

	setBtn.MouseButton1Click:Connect(function()
		current = inputBox.Text
		uiRef._saveData[label .. "_text"] = current
		active = not active
		setBtn.BackgroundColor3 = active and Color3.fromRGB(82, 92, 108) or Color3.fromRGB(54, 54, 59)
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

	local sw = buildSwitch(self._page, label, function(isOn)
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
	wrap.Size = UDim2.new(1, 0, 0, 52)
	wrap.BackgroundTransparency = 1
	wrap.Parent = self._page

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 34)
	top.BackgroundTransparency = 1
	top.Parent = wrap

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -70, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(label)
	lbl.TextColor3 = Color3.fromRGB(224, 224, 228)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 14
	lbl.Parent = top

	local numBox = Instance.new("TextBox")
	numBox.Size = UDim2.new(0, 56, 0, 32)
	numBox.Position = UDim2.new(1, -56, 0.5, -16)
	numBox.BackgroundColor3 = Color3.fromRGB(45, 45, 49)
	numBox.Text = tostring(curS)
	numBox.TextColor3 = Color3.fromRGB(236, 236, 239)
	numBox.Font = Enum.Font.GothamMedium
	numBox.TextSize = 14
	numBox.ClearTextOnFocus = false
	numBox.BorderSizePixel = 0
	numBox.Parent = top
	round(numBox, 8)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 4)
	bar.Position = UDim2.new(0, 0, 1, -6)
	bar.BackgroundColor3 = Color3.fromRGB(62, 62, 68)
	bar.BorderSizePixel = 0
	bar.Parent = wrap
	round(bar, 2)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((curS - minS) / math.max(maxS - minS, 1), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(145, 150, 160)
	fill.BorderSizePixel = 0
	fill.Parent = bar
	round(fill, 2)

	local function setSpeed(v)
		curS = math.clamp(math.floor(tonumber(v) or minS), minS, maxS)
		numBox.Text = tostring(curS)
		fill.Size = UDim2.new(math.clamp((curS - minS) / math.max(maxS - minS, 1), 0, 1), 0, 1, 0)
		uiRef._saveData[label] = curS
		pcall(function()
			local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = curS
			end
		end)
	end

	numBox.FocusLost:Connect(function()
		setSpeed(numBox.Text)
	end)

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
