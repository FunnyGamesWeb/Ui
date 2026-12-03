local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local UILibrary = {}
UILibrary.__index = UILibrary

local TabClass = {}
TabClass.__index = TabClass

local function getParentGui()
	local target = CoreGui
	pcall(function()
		if type(gethui) == "function" and gethui() then
			target = gethui()
		end
	end)
	return target
end

local function makeCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
	return c
end

local function makePadding(parent, top, bottom, left, right)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or 0)
	p.PaddingBottom = UDim.new(0, bottom or 0)
	p.PaddingLeft = UDim.new(0, left or 0)
	p.PaddingRight = UDim.new(0, right or 0)
	p.Parent = parent
	return p
end

local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = targetFrame.Position

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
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
	self.Title = title or "Combat"
	self.Tabs = {}
	self.ActiveTab = nil
	self._saveData = {}
	self._saveFile = "funnygames_ui_" .. tostring(game.PlaceId) .. ".json"
	self._onSaveCallbacks = {}

	local parentGui = getParentGui()
	if parentGui:FindFirstChild("FunnyGamesOldUI") then
		parentGui.FunnyGamesOldUI:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "FunnyGamesOldUI"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = parentGui

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 340, 0, 390)
	mainFrame.Position = UDim2.new(0.5, -170, 0.5, -195)
	mainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = screenGui
	makeCorner(mainFrame, 12)

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 48)
	header.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
	header.BorderSizePixel = 0
	header.Parent = mainFrame
	makeDraggable(header, mainFrame)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, -110, 1, 0)
	titleLabel.Position = UDim2.new(0, 18, 0, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = self.Title
	titleLabel.TextColor3 = Color3.fromRGB(235, 235, 238)
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 16
	titleLabel.Parent = header

	local topControls = Instance.new("Frame")
	topControls.Name = "TopControls"
	topControls.Size = UDim2.new(0, 84, 0, 32)
	topControls.Position = UDim2.new(1, -98, 0.5, -16)
	topControls.BackgroundTransparency = 1
	topControls.Parent = header

	local topList = Instance.new("UIListLayout")
	topList.FillDirection = Enum.FillDirection.Horizontal
	topList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	topList.VerticalAlignment = Enum.VerticalAlignment.Center
	topList.Padding = UDim.new(0, 8)
	topList.Parent = topControls

	local sBtn = Instance.new("TextButton")
	sBtn.Name = "SaveButton"
	sBtn.Size = UDim2.new(0, 32, 0, 32)
	sBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 49)
	sBtn.Text = "S"
	sBtn.TextColor3 = Color3.fromRGB(225, 225, 228)
	sBtn.Font = Enum.Font.GothamMedium
	sBtn.TextSize = 14
	sBtn.BorderSizePixel = 0
	sBtn.Parent = topControls
	makeCorner(sBtn, 8)

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeButton"
	minBtn.Size = UDim2.new(0, 32, 0, 32)
	minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 49)
	minBtn.Text = "-"
	minBtn.TextColor3 = Color3.fromRGB(225, 225, 228)
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 16
	minBtn.BorderSizePixel = 0
	minBtn.Parent = topControls
	makeCorner(minBtn, 8)

	local tabStrip = Instance.new("Frame")
	tabStrip.Name = "TabStrip"
	tabStrip.Size = UDim2.new(1, -36, 0, 24)
	tabStrip.Position = UDim2.new(0, 18, 0, 48)
	tabStrip.BackgroundTransparency = 1
	tabStrip.Visible = false
	tabStrip.Parent = mainFrame

	local tabStripList = Instance.new("UIListLayout")
	tabStripList.FillDirection = Enum.FillDirection.Horizontal
	tabStripList.Padding = UDim.new(0, 8)
	tabStripList.Parent = tabStrip

	local bodyHolder = Instance.new("Frame")
	bodyHolder.Name = "BodyHolder"
	bodyHolder.Size = UDim2.new(1, 0, 1, -48)
	bodyHolder.Position = UDim2.new(0, 0, 0, 48)
	bodyHolder.BackgroundTransparency = 1
	bodyHolder.Parent = mainFrame

	local minimized = false
	local expandedSize = mainFrame.Size

	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			expandedSize = mainFrame.Size
			bodyHolder.Visible = false
			tabStrip.Visible = false
			mainFrame.Size = UDim2.new(expandedSize.X.Scale, expandedSize.X.Offset, 0, 48)
		else
			mainFrame.Size = expandedSize
			bodyHolder.Visible = true
			if #self.Tabs > 1 then
				tabStrip.Visible = true
			end
		end
	end)

	sBtn.MouseButton1Click:Connect(function()
		for _, cb in ipairs(self._onSaveCallbacks) do
			pcall(cb)
		end
		if type(writefile) == "function" then
			pcall(function()
				writefile(self._saveFile, HttpService:JSONEncode(self._saveData))
			end)
		end
	end)

	self._screenGui = screenGui
	self._mainFrame = mainFrame
	self._titleLabel = titleLabel
	self._tabStrip = tabStrip
	self._bodyHolder = bodyHolder

	return self
end

function UILibrary:Tab(tabName, isDefault)
	local page = Instance.new("ScrollingFrame")
	page.Name = tabName .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = Color3.fromRGB(70, 70, 76)
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = self._bodyHolder
	makePadding(page, 6, 14, 18, 18)

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 14)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page

	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = tabName .. "Tab"
	tabBtn.Size = UDim2.new(0, 74, 1, 0)
	tabBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	tabBtn.Text = tabName
	tabBtn.TextColor3 = Color3.fromRGB(190, 190, 196)
	tabBtn.Font = Enum.Font.GothamMedium
	tabBtn.TextSize = 12
	tabBtn.BorderSizePixel = 0
	tabBtn.Parent = self._tabStrip
	makeCorner(tabBtn, 6)

	local tabObj = setmetatable({
		_ui = self,
		_name = tabName,
		_page = page,
		_btn = tabBtn
	}, TabClass)

	table.insert(self.Tabs, tabObj)

	if #self.Tabs > 1 then
		self._tabStrip.Visible = true
		self._bodyHolder.Position = UDim2.new(0, 0, 0, 76)
		self._bodyHolder.Size = UDim2.new(1, 0, 1, -76)
	end

	local function activate()
		for _, t in ipairs(self.Tabs) do
			t._page.Visible = false
			t._btn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
			t._btn.TextColor3 = Color3.fromRGB(190, 190, 196)
		end
		page.Visible = true
		tabBtn.BackgroundColor3 = Color3.fromRGB(58, 58, 64)
		tabBtn.TextColor3 = Color3.fromRGB(245, 245, 248)
		self.ActiveTab = tabObj
	end

	tabBtn.MouseButton1Click:Connect(activate)

	if isDefault or not self.ActiveTab then
		activate()
	end

	return tabObj
end

local function createSwitchRow(parent, labelText, initialState, onToggle)
	local row = Instance.new("Frame")
	row.Name = labelText .. "Row"
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(225, 225, 228)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 14
	lbl.Parent = row

	local track = Instance.new("TextButton")
	track.Name = "SwitchTrack"
	track.Size = UDim2.new(0, 52, 0, 28)
	track.Position = UDim2.new(1, -52, 0.5, -14)
	track.BackgroundColor3 = initialState and Color3.fromRGB(95, 105, 120) or Color3.fromRGB(58, 58, 63)
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.Parent = row
	makeCorner(track, 14)

	local knob = Instance.new("Frame")
	knob.Name = "SwitchKnob"
	knob.Size = UDim2.new(0, 22, 0, 22)
	knob.Position = initialState and UDim2.new(1, -25, 0.5, -11) or UDim2.new(0, 3, 0.5, -11)
	knob.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
	knob.BorderSizePixel = 0
	knob.Parent = track
	makeCorner(knob, 11)

	local state = (initialState == true)

	local function setVisual(val)
		state = (val == true)
		track.BackgroundColor3 = state and Color3.fromRGB(95, 105, 120) or Color3.fromRGB(58, 58, 63)
		knob.Position = state and UDim2.new(1, -25, 0.5, -11) or UDim2.new(0, 3, 0.5, -11)
	end

	track.MouseButton1Click:Connect(function()
		setVisual(not state)
		if onToggle then
			onToggle(state)
		end
	end)

	return {
		Set = function(val)
			setVisual(val)
			if onToggle then
				onToggle(state)
			end
		end,
		Get = function()
			return state
		end
	}
end

function TabClass:Loop(label, delayTime, callback)
	local active = false
	local uiRef = self._ui

	local ctrl = createSwitchRow(self._page, label, false, function(isOn)
		active = isOn
		uiRef._saveData[label] = isOn
	end)

	table.insert(uiRef._onSaveCallbacks, function()
		uiRef._saveData[label] = active
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.1) do
			if active then
				pcall(callback)
			end
		end
	end)

	return ctrl
end

function TabClass:BoxLoop(label, defaultText, delayTime, callback)
	local currentText = tostring(defaultText or "")
	local running = false
	local uiRef = self._ui

	local boxRow = Instance.new("Frame")
	boxRow.Name = label .. "BoxRow"
	boxRow.Size = UDim2.new(1, 0, 0, 44)
	boxRow.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	boxRow.BorderSizePixel = 0
	boxRow.Parent = self._page
	makeCorner(boxRow, 8)

	local textBox = Instance.new("TextBox")
	textBox.Size = UDim2.new(1, -116, 1, 0)
	textBox.Position = UDim2.new(0, 12, 0, 0)
	textBox.BackgroundTransparency = 1
	textBox.Text = currentText
	textBox.PlaceholderText = label
	textBox.TextColor3 = Color3.fromRGB(220, 220, 224)
	textBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 136)
	textBox.TextXAlignment = Enum.TextXAlignment.Left
	textBox.Font = Enum.Font.GothamMedium
	textBox.TextSize = 14
	textBox.ClearTextOnFocus = false
	textBox.Parent = boxRow

	local actionBtn = Instance.new("TextButton")
	actionBtn.Size = UDim2.new(0, 96, 0, 32)
	actionBtn.Position = UDim2.new(1, -102, 0.5, -16)
	actionBtn.BackgroundColor3 = Color3.fromRGB(54, 54, 59)
	actionBtn.Text = "Set " .. label:gsub(" Name$", "")
	actionBtn.TextColor3 = Color3.fromRGB(235, 235, 238)
	actionBtn.Font = Enum.Font.GothamMedium
	actionBtn.TextSize = 13
	actionBtn.BorderSizePixel = 0
	actionBtn.Parent = boxRow
	makeCorner(actionBtn, 6)

	textBox.FocusLost:Connect(function()
		currentText = textBox.Text
		uiRef._saveData[label .. "_text"] = currentText
	end)

	actionBtn.MouseButton1Click:Connect(function()
		currentText = textBox.Text
		uiRef._saveData[label .. "_text"] = currentText
		running = not running
		actionBtn.BackgroundColor3 = running and Color3.fromRGB(82, 92, 108) or Color3.fromRGB(54, 54, 59)
		if running and callback then
			pcall(callback, currentText)
		end
	end)

	table.insert(uiRef._onSaveCallbacks, function()
		uiRef._saveData[label .. "_text"] = currentText
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.5) do
			if running and callback then
				pcall(callback, currentText)
			end
		end
	end)

	return {
		GetText = function()
			return currentText
		end,
		SetRunning = function(val)
			running = (val == true)
			actionBtn.BackgroundColor3 = running and Color3.fromRGB(82, 92, 108) or Color3.fromRGB(54, 54, 59)
		end
	}
end

function TabClass:Waypoints(label, delayTime, waypoints)
	local active = false
	waypoints = waypoints or {}

	local ctrl = createSwitchRow(self._page, label, false, function(isOn)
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

	return ctrl
end

function TabClass:WalkSpeed(label, minVal, maxVal, defaultVal)
	local minSpeed = tonumber(minVal) or 16
	local maxSpeed = tonumber(maxVal) or 150
	local currentSpeed = math.clamp(tonumber(defaultVal) or 16, minSpeed, maxSpeed)
	local uiRef = self._ui

	local container = Instance.new("Frame")
	container.Name = label .. "Slider"
	container.Size = UDim2.new(1, 0, 0, 52)
	container.BackgroundTransparency = 1
	container.Parent = self._page

	local topRow = Instance.new("Frame")
	topRow.Size = UDim2.new(1, 0, 0, 34)
	topRow.BackgroundTransparency = 1
	topRow.Parent = container

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -70, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = Color3.fromRGB(225, 225, 228)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 14
	lbl.Parent = topRow

	local valBox = Instance.new("TextBox")
	valBox.Size = UDim2.new(0, 56, 0, 32)
	valBox.Position = UDim2.new(1, -56, 0.5, -16)
	valBox.BackgroundColor3 = Color3.fromRGB(45, 45, 49)
	valBox.Text = tostring(currentSpeed)
	valBox.TextColor3 = Color3.fromRGB(235, 235, 238)
	valBox.Font = Enum.Font.GothamMedium
	valBox.TextSize = 14
	valBox.ClearTextOnFocus = false
	valBox.BorderSizePixel = 0
	valBox.Parent = topRow
	makeCorner(valBox, 8)

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 4)
	track.Position = UDim2.new(0, 0, 1, -6)
	track.BackgroundColor3 = Color3.fromRGB(62, 62, 68)
	track.BorderSizePixel = 0
	track.Parent = container
	makeCorner(track, 2)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((currentSpeed - minSpeed) / math.max(maxSpeed - minSpeed, 1), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(145, 150, 160)
	fill.BorderSizePixel = 0
	fill.Parent = track
	makeCorner(fill, 2)

	local function applySpeed(newSpeed)
		currentSpeed = math.clamp(math.floor(tonumber(newSpeed) or minSpeed), minSpeed, maxSpeed)
		valBox.Text = tostring(currentSpeed)
		local alpha = (currentSpeed - minSpeed) / math.max(maxSpeed - minSpeed, 1)
		fill.Size = UDim2.new(math.clamp(alpha, 0, 1), 0, 1, 0)
		uiRef._saveData[label] = currentSpeed

		pcall(function()
			local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = currentSpeed
			end
		end)
	end

	valBox.FocusLost:Connect(function()
		applySpeed(valBox.Text)
	end)

	local sliding = false
	local function updateFromX(xPos)
		local rel = math.clamp((xPos - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		applySpeed(minSpeed + rel * (maxSpeed - minSpeed))
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromX(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	table.insert(uiRef._onSaveCallbacks, function()
		uiRef._saveData[label] = currentSpeed
	end)

	task.spawn(function()
		while task.wait(0.25) do
			pcall(function()
				local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.WalkSpeed ~= currentSpeed then
					hum.WalkSpeed = currentSpeed
				end
			end)
		end
	end)

	return {
		Set = applySpeed,
		Get = function()
			return currentSpeed
		end
	}
end

return function(title)
	return UILibrary.new(title)
end
