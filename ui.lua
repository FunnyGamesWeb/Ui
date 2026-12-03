local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local function getRequestFunc()
	return (syn and syn.request)
		or (http and http.request)
		or http_request
		or request
		or (fluxus and fluxus.request)
		or (krnl and krnl.request)
end

local function hasFileIO()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

-- ============================================================================
-- WEBHOOK & MILESTONE MODULE
-- ============================================================================
local WebhookModule = {}
WebhookModule.__index = WebhookModule

function WebhookModule.new(config)
	config = config or {}
	local self = setmetatable({}, WebhookModule)
	self.Url = config.Url or config.Webhook or ""
	self.ChannelId = config.ChannelId or ""
	self.Color = config.Color or 15548997
	self.Title = config.Title or "Notification"
	self.UseAvatar = (config.UseAvatar ~= false)
	self._avatarCache = nil
	return self
end

function WebhookModule:GetAvatar(userId)
	if self._avatarCache then return self._avatarCache end
	local req = getRequestFunc()
	if not req or not userId then return nil end

	local ok, res = pcall(function()
		return req({
			Url = ("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false"):format(userId),
			Method = "GET"
		})
	end)
	if ok and res and res.Body then
		local decOk, dec = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if decOk and dec and dec.data and dec.data[1] and dec.data[1].imageUrl then
			self._avatarCache = dec.data[1].imageUrl
			return self._avatarCache
		end
	end
	return nil
end

function WebhookModule:Send(data)
	data = data or {}
	local req = getRequestFunc()
	if not req or self.Url == "" then return false end

	local lp = Players.LocalPlayer
	local fields = {}
	for _, f in ipairs(data.Fields or {}) do
		table.insert(fields, f)
	end

	if self.ChannelId ~= "" and data.ShowChannel then
		table.insert(fields, {
			name = "Channel ID",
			value = ("`%s`"):format(tostring(self.ChannelId)),
			inline = true
		})
	end

	local embed = {
		title = data.Title or self.Title,
		description = data.Description or "",
		color = data.Color or self.Color,
		fields = fields,
		footer = { text = ("UTC: %s"):format(os.date("!%Y-%m-%d %H:%M:%S")) }
	}

	if self.UseAvatar and lp then
		local thumb = self:GetAvatar(lp.UserId)
		if thumb then
			embed.thumbnail = { url = thumb }
		end
	end

	local ok = pcall(function()
		req({
			Url = self.Url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({ embeds = { embed } })
		})
	end)
	return ok
end

function WebhookModule:TrackMilestones(options)
	options = options or {}
	task.spawn(function()
		pcall(function()
			local lp = Players.LocalPlayer
			if not lp then return end

			local steps = options.Steps or { 100, 1000, 10000 }
			local statName = options.StatName or "Rebirths"
			local targetObj = options.Instance

			if not targetObj then
				local ls = lp:WaitForChild("leaderstats", 20)
				targetObj = ls and ls:WaitForChild(statName, 20)
			end
			if not targetObj then return end

			local function parseNum(raw)
				if type(raw) == "number" then return math.floor(raw) end
				local clean = tostring(raw):gsub(",", "")
				local numStr, suffix = clean:match("([%d%.]+)%s*([KkMmBbTt]?)")
				local num = tonumber(numStr) or tonumber(clean:match("(%d+)")) or 0
				suffix = (suffix or ""):upper()
				if suffix == "K" then num = num * 1e3
				elseif suffix == "M" then num = num * 1e6
				elseif suffix == "B" then num = num * 1e9
				elseif suffix == "T" then num = num * 1e12 end
				return math.floor(num)
			end

			local function formatTime(sec)
				if sec < 60 then
					return ("%.1f sec"):format(sec)
				elseif sec < 3600 then
					return ("%d min %.1f sec"):format(math.floor(sec / 60), sec % 60)
				else
					return ("%d hr %d min"):format(math.floor(sec / 3600), math.floor((sec % 3600) / 60))
				end
			end

			local function getCurrentVal()
				if targetObj:IsA("TextLabel") or targetObj:IsA("TextBox") or targetObj:IsA("TextButton") then
					return parseNum(targetObj.Text)
				end
				return parseNum(targetObj.Value)
			end

			local startVal = getCurrentVal()
			local now = os.clock()
			local trackers = {}
			for _, s in ipairs(steps) do
				trackers[s] = { last = math.floor(startVal / s) * s, time = now }
			end

			local function onUpdate()
				local val = getCurrentVal()
				local currentClock = os.clock()
				for i = #steps, 1, -1 do
					local step = steps[i]
					local tr = trackers[step]
					local curMilestone = math.floor(val / step) * step

					while curMilestone > tr.last do
						local prev = tr.last
						local nextM = prev + step
						local elapsed = currentClock - tr.time
						tr.last = nextM
						tr.time = currentClock

						self:Send({
							Title = ("%d %s Reached! (+%d)"):format(nextM, statName, step),
							Description = ("**Player:** [%s (@%s)](https://www.roblox.com/users/%d/profile)"):format(lp.DisplayName, lp.Name, lp.UserId),
							Fields = {
								{ name = "Range", value = ("`%d` -> `%d`"):format(prev, nextM), inline = true },
								{ name = ("Time (+%d)"):format(step), value = ("`%s`"):format(formatTime(elapsed)), inline = true },
								{ name = "Local Time", value = ("`%s`"):format(os.date("%H:%M:%S")), inline = true }
							}
						})
					end
				end
			end

			if targetObj:IsA("TextLabel") or targetObj:IsA("TextBox") or targetObj:IsA("TextButton") then
				targetObj:GetPropertyChangedSignal("Text"):Connect(onUpdate)
			else
				targetObj:GetPropertyChangedSignal("Value"):Connect(onUpdate)
			end
		end)
	end)
end

-- ============================================================================
-- BASE UI LIBRARY WITH "S" AND EXTENSIBLE "A" BUTTON
-- ============================================================================
local UILibrary = {}
UILibrary.__index = UILibrary

local TabClass = {}
TabClass.__index = TabClass

function UILibrary.new(title)
	local self = setmetatable({}, UILibrary)
	self.Title = title or "FunnyGames UI"
	self.Tabs = {}
	self._autoConfig = { Enabled = true, States = {} }
	self._saveFile = "ui_autoload_" .. tostring(game.PlaceId) .. ".json"
	self._registeredControls = {}

	local parentGui = CoreGui
	pcall(function()
		if gethui then
			parentGui = gethui()
		end
	end)

	-- Bestehendes UI mit gleichem Namen entfernen
	if parentGui:FindFirstChild("FunnyGamesUI") then
		parentGui.FunnyGamesUI:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "FunnyGamesUI"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = parentGui

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 440, 0, 320)
	mainFrame.Position = UDim2.new(0.5, -220, 0.5, -160)
	mainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	mainFrame.BorderSizePixel = 0
	mainFrame.Active = true
	mainFrame.Draggable = true
	mainFrame.Parent = screenGui

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 34)
	topBar.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
	topBar.BorderSizePixel = 0
	topBar.Parent = mainFrame

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, -120, 1, 0)
	titleLabel.Position = UDim2.new(0, 12, 0, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = self.Title
	titleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 14
	titleLabel.Parent = topBar

	local topButtonsHolder = Instance.new("Frame")
	topButtonsHolder.Name = "TopButtons"
	topButtonsHolder.Size = UDim2.new(0, 100, 1, -6)
	topButtonsHolder.Position = UDim2.new(1, -106, 0, 3)
	topButtonsHolder.BackgroundTransparency = 1
	topButtonsHolder.Parent = topBar

	local btnLayout = Instance.new("UIListLayout")
	btnLayout.FillDirection = Enum.FillDirection.Horizontal
	btnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	btnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	btnLayout.Padding = UDim.new(0, 6)
	btnLayout.Parent = topButtonsHolder

	-- "S" (Save) Button oben rechts
	local saveBtn = Instance.new("TextButton")
	saveBtn.Name = "S"
	saveBtn.Size = UDim2.new(0, 26, 0, 26)
	saveBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
	saveBtn.Text = "S"
	saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	saveBtn.Font = Enum.Font.GothamBold
	saveBtn.TextSize = 13
	saveBtn.BorderSizePixel = 0
	saveBtn.Parent = topButtonsHolder

	saveBtn.MouseButton1Click:Connect(function()
		self:_saveAutoConfig()
	end)

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, 30)
	tabBar.Position = UDim2.new(0, 0, 0, 34)
	tabBar.BackgroundColor3 = Color3.fromRGB(29, 29, 34)
	tabBar.BorderSizePixel = 0
	tabBar.Parent = mainFrame

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 4)
	tabLayout.Parent = tabBar

	local contentArea = Instance.new("Frame")
	contentArea.Name = "ContentArea"
	contentArea.Size = UDim2.new(1, -16, 1, -74)
	contentArea.Position = UDim2.new(0, 8, 0, 68)
	contentArea.BackgroundTransparency = 1
	contentArea.Parent = mainFrame

	self._screenGui = screenGui
	self._mainFrame = mainFrame
	self._topButtonsHolder = topButtonsHolder
	self._saveBtn = saveBtn
	self._tabBar = tabBar
	self._contentArea = contentArea

	return self
end

function UILibrary:_saveAutoConfig()
	if hasFileIO() then
		pcall(function()
			writefile(self._saveFile, HttpService:JSONEncode(self._autoConfig))
		end)
	end
end

function UILibrary:_loadAutoConfig()
	if hasFileIO() then
		local ok, exists = pcall(isfile, self._saveFile)
		if ok and exists then
			local rOk, raw = pcall(readfile, self._saveFile)
			if rOk and raw then
				local dOk, dec = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if dOk and type(dec) == "table" then
					self._autoConfig.Enabled = (dec.Enabled ~= false)
					self._autoConfig.States = dec.States or {}
				end
			end
		end
	end
end

-- Optionale Methode: "A"-Button neben "S" einfügen & Auto-Load nach Rejoin aktivieren
function UILibrary:EnableAutoSave(customFileName)
	if customFileName then
		self._saveFile = customFileName .. ".json"
	end
	self:_loadAutoConfig()

	if not self._topButtonsHolder:FindFirstChild("A") then
		local aBtn = Instance.new("TextButton")
		aBtn.Name = "A"
		aBtn.Size = UDim2.new(0, 26, 0, 26)
		aBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
		aBtn.Text = "A"
		aBtn.TextColor3 = self._autoConfig.Enabled and Color3.fromRGB(80, 255, 120) or Color3.fromRGB(255, 90, 90)
		aBtn.Font = Enum.Font.GothamBold
		aBtn.TextSize = 13
		aBtn.BorderSizePixel = 0
		aBtn.Parent = self._topButtonsHolder

		aBtn.MouseButton1Click:Connect(function()
			self._autoConfig.Enabled = not self._autoConfig.Enabled
			aBtn.TextColor3 = self._autoConfig.Enabled and Color3.fromRGB(80, 255, 120) or Color3.fromRGB(255, 90, 90)
			self:_saveAutoConfig()
		end)
	end

	task.spawn(function()
		task.wait(0.3)
		if not self._autoConfig.Enabled then return end
		for key, val in pairs(self._autoConfig.States) do
			if self._registeredControls[key] then
				pcall(function()
					self._registeredControls[key](val)
				end)
			end
		end
	end)
end

-- Optionale Methode: Webhook-Instanz erstellen
function UILibrary:CreateWebhook(config)
	return WebhookModule.new(config)
end

function UILibrary:Tab(tabName, isDefault)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = tabName .. "TabBtn"
	tabBtn.Size = UDim2.new(0, 90, 1, 0)
	tabBtn.BackgroundColor3 = isDefault and Color3.fromRGB(55, 55, 65) or Color3.fromRGB(38, 38, 45)
	tabBtn.Text = tabName
	tabBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
	tabBtn.Font = Enum.Font.GothamMedium
	tabBtn.TextSize = 12
	tabBtn.BorderSizePixel = 0
	tabBtn.Parent = self._tabBar

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = tabName .. "Page"
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 4
	scroll.Visible = (isDefault == true)
	scroll.Parent = self._contentArea

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = scroll

	local tabObj = setmetatable({
		_ui = self,
		_btn = tabBtn,
		_page = scroll
	}, TabClass)

	table.insert(self.Tabs, tabObj)

	tabBtn.MouseButton1Click:Connect(function()
		for _, t in ipairs(self._ui.Tabs) do
			t._page.Visible = false
			t._btn.BackgroundColor3 = Color3.fromRGB(38, 38, 45)
		end
		scroll.Visible = true
		tabBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
	end)

	return tabObj
end

-- Toggle + Loop Element
function TabClass:Loop(label, delayTime, callback)
	local state = false
	local uiRef = self._ui

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
	btn.Text = label .. " : OFF"
	btn.TextColor3 = Color3.fromRGB(235, 235, 240)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.Parent = self._page

	local function setState(newState)
		state = (newState == true)
		btn.Text = label .. (state and " : ON" or " : OFF")
		btn.BackgroundColor3 = state and Color3.fromRGB(45, 110, 65) or Color3.fromRGB(42, 42, 50)
		uiRef._autoConfig.States[label] = state
		uiRef:_saveAutoConfig()
	end

	btn.MouseButton1Click:Connect(function()
		setState(not state)
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.1) do
			if state then
				pcall(callback)
			end
		end
	end)

	uiRef._registeredControls[label] = function(savedVal)
		if savedVal == true then
			setState(true)
		end
	end

	return {
		Set = setState,
		Get = function() return state end
	}
end

-- TextBox + Loop Element
function TabClass:BoxLoop(label, defaultText, delayTime, callback)
	local state = false
	local currentText = tostring(defaultText or "")
	local uiRef = self._ui

	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 34)
	holder.BackgroundTransparency = 1
	holder.Parent = self._page

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.45, -4, 1, 0)
	box.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
	box.Text = currentText
	box.PlaceholderText = label
	box.TextColor3 = Color3.fromRGB(245, 245, 250)
	box.Font = Enum.Font.Gotham
	box.TextSize = 12
	box.BorderSizePixel = 0
	box.Parent = holder

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.new(0.55, 0, 1, 0)
	toggleBtn.Position = UDim2.new(0.45, 0, 0, 0)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
	toggleBtn.Text = label .. " : OFF"
	toggleBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
	toggleBtn.Font = Enum.Font.Gotham
	toggleBtn.TextSize = 12
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Parent = holder

	local function setState(newState)
		state = (newState == true)
		toggleBtn.Text = label .. (state and " : ON" or " : OFF")
		toggleBtn.BackgroundColor3 = state and Color3.fromRGB(45, 110, 65) or Color3.fromRGB(42, 42, 50)
		uiRef._autoConfig.States[label .. "_active"] = state
		uiRef:_saveAutoConfig()
	end

	box.FocusLost:Connect(function()
		currentText = box.Text
		uiRef._autoConfig.States[label .. "_text"] = currentText
		uiRef:_saveAutoConfig()
	end)

	toggleBtn.MouseButton1Click:Connect(function()
		setState(not state)
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.5) do
			if state then
				pcall(callback, currentText)
			end
		end
	end)

	uiRef._registeredControls[label .. "_text"] = function(savedText)
		if type(savedText) == "string" then
			currentText = savedText
			box.Text = savedText
		end
	end

	uiRef._registeredControls[label .. "_active"] = function(savedActive)
		if savedActive == true then
			setState(true)
		end
	end

	return {
		Set = setState,
		GetText = function() return currentText end
	}
end

-- Waypoints Loop Element
function TabClass:Waypoints(label, delayTime, waypoints)
	local state = false
	waypoints = waypoints or {}

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
	btn.Text = label .. " : OFF"
	btn.TextColor3 = Color3.fromRGB(235, 235, 240)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.Parent = self._page

	local function setState(newState)
		state = (newState == true)
		btn.Text = label .. (state and " : ON" or " : OFF")
		btn.BackgroundColor3 = state and Color3.fromRGB(45, 110, 65) or Color3.fromRGB(42, 42, 50)
	end

	btn.MouseButton1Click:Connect(function()
		setState(not state)
	end)

	task.spawn(function()
		while task.wait(delayTime or 0.5) do
			if state then
				pcall(function()
					local char = Players.LocalPlayer.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if root then
						for _, wp in ipairs(waypoints) do
							if not state then break end
							root.CFrame = CFrame.new(wp)
							task.wait(delayTime or 0.5)
						end
					end
				end)
			end
		end
	end)

	return {
		Set = setState
	}
end

-- WalkSpeed Slider/Control Element
function TabClass:WalkSpeed(label, minVal, maxVal, defaultVal)
	local currentSpeed = tonumber(defaultVal) or 16
	local uiRef = self._ui

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
	btn.Text = ("%s : %d (Click +10)"):format(label, currentSpeed)
	btn.TextColor3 = Color3.fromRGB(235, 235, 240)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 12
	btn.BorderSizePixel = 0
	btn.Parent = self._page

	local function applySpeed(val)
		currentSpeed = math.clamp(tonumber(val) or 16, minVal or 16, maxVal or 150)
		btn.Text = ("%s : %d (Click +10)"):format(label, currentSpeed)
		local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = currentSpeed
		end
		uiRef._autoConfig.States[label] = currentSpeed
		uiRef:_saveAutoConfig()
	end

	btn.MouseButton1Click:Connect(function()
		local nextVal = currentSpeed + 10
		if nextVal > (maxVal or 150) then
			nextVal = minVal or 16
		end
		applySpeed(nextVal)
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

	uiRef._registeredControls[label] = function(savedSpeed)
		if type(savedSpeed) == "number" then
			applySpeed(savedSpeed)
		end
	end

	return {
		Set = applySpeed,
		Get = function() return currentSpeed end
	}
end

-- Gibt eine fertig initialisierte UI-Instanz zurück
return function(title)
	return UILibrary.new(title)
end
