local cg = game:GetService("CoreGui")
if not pcall(function() return cg:GetChildren() end) then
	cg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
if cg:FindFirstChild("MyShortUI") then cg.MyShortUI:Destroy() end

local uis = game:GetService("UserInputService")
local g = Instance.new("ScreenGui")
g.Name = "MyShortUI"
g.ResetOnSpawn = false
g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
g.Parent = cg

local W, topH, pad = 216, 30, 6

local m = Instance.new("Frame")
m.Size = UDim2.new(0, W, 0, topH + 14)
m.Position = UDim2.new(0.4, 0, 0.25, 0)
m.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
m.BorderSizePixel = 0
m.Active = true
m.Draggable = true
m.Parent = g
Instance.new("UICorner", m).CornerRadius = UDim.new(0, 6)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, topH)
top.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
top.BorderSizePixel = 0
top.Parent = m
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 6)

local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1, 0, 0, 8)
topFix.Position = UDim2.new(0, 0, 1, -8)
topFix.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
topFix.BorderSizePixel = 0
topFix.Parent = top

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -68, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Combat"
titleLbl.TextColor3 = Color3.fromRGB(235, 235, 240)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 22, 0, 22)
minBtn.Position = UDim2.new(1, -26, 0.5, -11)
minBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 15
minBtn.ZIndex = 10
minBtn.Parent = top
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 4)

local cfgBtn = Instance.new("TextButton")
cfgBtn.Size = UDim2.new(0, 22, 0, 22)
cfgBtn.Position = UDim2.new(1, -52, 0.5, -11)
cfgBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
cfgBtn.BorderSizePixel = 0
cfgBtn.Text = "S"
cfgBtn.TextColor3 = Color3.fromRGB(210, 210, 220)
cfgBtn.Font = Enum.Font.GothamBold
cfgBtn.TextSize = 12
cfgBtn.ZIndex = 10
cfgBtn.Parent = top
Instance.new("UICorner", cfgBtn).CornerRadius = UDim.new(0, 4)

local c = Instance.new("Frame")
c.Size = UDim2.new(1, -18, 0, 0)
c.Position = UDim2.new(0, 9, 0, topH + 8)
c.BackgroundTransparency = 1
c.Parent = m

local open, settingsMode = true, false
local itemEntries = {}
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
		c.Visible = true
		minBtn.Text = "-"
		topFix.Visible = true
		c.Size = UDim2.new(1, -18, 0, contentH)
		m.Size = UDim2.new(0, W, 0, topH + 8 + contentH + 8)
	else
		c.Visible = false
		minBtn.Text = "+"
		topFix.Visible = false
		m.Size = UDim2.new(0, W, 0, topH)
	end
end

local function refreshSettingsView()
	cfgBtn.BackgroundColor3 = settingsMode and Color3.fromRGB(70, 150, 105) or Color3.fromRGB(38, 38, 44)
	cfgBtn.TextColor3 = settingsMode and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(210, 210, 220)
	for _, entry in ipairs(itemEntries) do
		if entry.normal then entry.normal.Visible = not settingsMode end
		if entry.setting then entry.setting.Visible = settingsMode end
	end
end

minBtn.MouseButton1Click:Connect(function()
	open = not open
	relayout()
end)

cfgBtn.MouseButton1Click:Connect(function()
	if not open then
		open = true
		relayout()
	end
	settingsMode = not settingsMode
	refreshSettingsView()
end)

local env = (type(getgenv) == "function") and getgenv() or _G
if env.__MyUiResetHooks then
	for _, fn in ipairs(env.__MyUiResetHooks) do pcall(fn) end
end
env.__MyUiResetHooks = {}
env.__MyUiSession = (env.__MyUiSession or 0) + 1
local mySession = env.__MyUiSession

local function attachSettingBox(row, normalHolder, labelText, defaultDelay, onDelayChange)
	local boxRow = Instance.new("Frame")
	boxRow.Size = UDim2.new(1, 0, 1, 0)
	boxRow.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
	boxRow.BorderSizePixel = 0
	boxRow.Visible = false
	boxRow.Parent = row
	Instance.new("UICorner", boxRow).CornerRadius = UDim.new(0, 4)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -68, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText or "Item"
	lbl.TextColor3 = Color3.fromRGB(225, 225, 232)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = boxRow

	local inp = Instance.new("TextBox")
	inp.Size = UDim2.new(0, 52, 0, 20)
	inp.Position = UDim2.new(1, -56, 0.5, -10)
	inp.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
	inp.BorderSizePixel = 0
	inp.Text = tostring(defaultDelay or 0.5)
	inp.TextColor3 = Color3.fromRGB(245, 245, 250)
	inp.Font = Enum.Font.GothamBold
	inp.TextSize = 11
	inp.ClearTextOnFocus = false
	inp.Parent = boxRow
	Instance.new("UICorner", inp).CornerRadius = UDim.new(0, 4)

	inp.FocusLost:Connect(function()
		local num = tonumber(inp.Text)
		if num ~= nil then
			num = math.max(0, num)
			inp.Text = tostring(num)
			if onDelayChange then onDelayChange(num) end
		else
			inp.Text = tostring(defaultDelay or 0.5)
		end
	end)

	table.insert(itemEntries, { normal = normalHolder, setting = boxRow })
end

local function buildContainerApi(addItemFn)
	local target = {}

	function target:IsActive()
		return env.__MyUiSession == mySession and g.Parent ~= nil
	end

	function target:OnReset(fn)
		table.insert(env.__MyUiResetHooks, fn)
	end

	function target:SetTitle(txt)
		titleLbl.Text = txt
	end

	function target:Section(txt)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Text = txt
		lbl.TextColor3 = Color3.fromRGB(225, 225, 230)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		addItemFn(lbl, 18)
	end

	function target:Button(txt, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 1, 0)
		b.BackgroundColor3 = Color3.fromRGB(43, 43, 48)
		b.BorderSizePixel = 0
		b.Text = txt
		b.TextColor3 = Color3.fromRGB(220, 220, 225)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
		b.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			task.spawn(cb)
		end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, b, txt, defD, onD)
		addItemFn(row, 28)
	end

	function target:Box(ph, def, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 1, 0)
		box.BackgroundColor3 = Color3.fromRGB(43, 43, 48)
		box.BorderSizePixel = 0
		box.Text = def or ""
		box.PlaceholderText = ph or "TextBox"
		box.PlaceholderColor3 = Color3.fromRGB(150, 150, 158)
		box.TextColor3 = Color3.fromRGB(220, 220, 225)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 12
		box.ClearTextOnFocus = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
		box.FocusLost:Connect(function()
			if not target:IsActive() then return end
			cb(box.Text)
		end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, box, ph or "Box", defD, onD)
		addItemFn(row, 28)
	end

	function target:Toggle(txt, cb, def, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -50, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = txt
		lbl.TextColor3 = Color3.fromRGB(225, 225, 230)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 40, 0, 20)
		pill.Position = UDim2.new(1, -40, 0.5, -10)
		pill.BorderSizePixel = 0
		pill.Text = ""
		pill.Parent = normal
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 14, 0, 14)
		knob.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local s = def and true or false
		local function setState(newState, fireCb)
			s = newState and true or false
			pill.BackgroundColor3 = s and Color3.fromRGB(70, 150, 105) or Color3.fromRGB(56, 56, 62)
			knob.Position = s and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
			if fireCb and target:IsActive() then task.spawn(function() cb(s) end) end
		end
		setState(s, false)

		pill.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			setState(not s, true)
		end)
		target:OnReset(function() setState(def and true or false, true) end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, normal, txt, defD, onD)
		addItemFn(row, 26)
	end

	function target:BoxToggle(ph, defText, onToggle, onText, defState, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundColor3 = Color3.fromRGB(43, 43, 48)
		normal.BorderSizePixel = 0
		normal.Parent = row
		Instance.new("UICorner", normal).CornerRadius = UDim.new(0, 4)

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -56, 1, 0)
		box.Position = UDim2.new(0, 8, 0, 0)
		box.BackgroundTransparency = 1
		box.Text = defText or ""
		box.PlaceholderText = ph or "..."
		box.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
		box.TextColor3 = Color3.fromRGB(235, 235, 240)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 12
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.ClearTextOnFocus = false
		box.Parent = normal

		local sqToggle = Instance.new("TextButton")
		sqToggle.Size = UDim2.new(0, 40, 0, 22)
		sqToggle.Position = UDim2.new(1, -44, 0.5, -11)
		sqToggle.BorderSizePixel = 0
		sqToggle.Text = ""
		sqToggle.Parent = normal
		Instance.new("UICorner", sqToggle).CornerRadius = UDim.new(0, 4)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 14, 0, 16)
		knob.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
		knob.BorderSizePixel = 0
		knob.Parent = sqToggle
		Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 3)

		local s = defState and true or false
		local function setState(newState, fireCb)
			s = newState and true or false
			sqToggle.BackgroundColor3 = s and Color3.fromRGB(70, 150, 105) or Color3.fromRGB(60, 60, 68)
			knob.Position = s and UDim2.new(1, -17, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
			if fireCb and target:IsActive() and onToggle then task.spawn(function() onToggle(s, box.Text) end) end
		end
		setState(s, false)

		box.FocusLost:Connect(function()
			if not target:IsActive() then return end
			if onText then onText(box.Text, s) end
		end)

		sqToggle.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			setState(not s, true)
		end)
		target:OnReset(function() setState(defState and true or false, true) end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, normal, ph or "BoxToggle", defD, onD)
		addItemFn(row, 30)
	end

	function target:Slider(txt, minV, maxV, def, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -48, 0, 18)
		lbl.Position = UDim2.new(0, 0, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = txt
		lbl.TextColor3 = Color3.fromRGB(225, 225, 230)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.new(0, 42, 0, 18)
		badge.Position = UDim2.new(1, -42, 0, 0)
		badge.BackgroundColor3 = Color3.fromRGB(43, 43, 48)
		badge.BorderSizePixel = 0
		badge.TextColor3 = Color3.fromRGB(220, 220, 225)
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 11
		badge.Parent = normal
		Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 4)

		local track = Instance.new("TextButton")
		track.Size = UDim2.new(1, 0, 0, 4)
		track.Position = UDim2.new(0, 0, 0, 25)
		track.BackgroundColor3 = Color3.fromRGB(52, 52, 58)
		track.BorderSizePixel = 0
		track.Text = ""
		track.Parent = normal
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
		fill.BorderSizePixel = 0
		fill.Parent = track
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local startVal = math.clamp(def or minV, minV, maxV)
		local val, drag = startVal, false

		local function setVal(v, fireCb)
			val = math.clamp(math.round(v), minV, maxV)
			local span = math.max(1, maxV - minV)
			fill.Size = UDim2.new((val - minV) / span, 0, 1, 0)
			badge.Text = tostring(val)
			if fireCb and target:IsActive() then task.spawn(function() cb(val) end) end
		end
		setVal(val, false)

		track.MouseButton1Down:Connect(function() if target:IsActive() then drag = true end end)
		uis.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
		end)
		uis.InputChanged:Connect(function(inp)
			if drag and target:IsActive() and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
				setVal(minV + (maxV - minV) * pct, true)
			end
		end)

		target:OnReset(function() drag = false setVal(startVal, true) end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, normal, txt, defD, onD)
		addItemFn(row, 34)
	end

	return target
end

local api = buildContainerApi(function(obj, h)
	obj.Size = UDim2.new(1, 0, 0, h)
	obj.Parent = c
	table.insert(rootBlocks, { type = "item", obj = obj, h = h })
	relayout()
end)

function api:Tab(name, defaultOpen)
	local headerH = 26
	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, headerH)
	header.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
	header.BorderSizePixel = 0
	header.Text = ""
	header.AutoButtonColor = false
	header.Parent = c
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 5)

	local tabLbl = Instance.new("TextLabel")
	tabLbl.Size = UDim2.new(1, -30, 1, 0)
	tabLbl.Position = UDim2.new(0, 9, 0, 0)
	tabLbl.BackgroundTransparency = 1
	tabLbl.Text = name
	tabLbl.TextColor3 = Color3.fromRGB(235, 235, 242)
	tabLbl.Font = Enum.Font.GothamBold
	tabLbl.TextSize = 12
	tabLbl.TextXAlignment = Enum.TextXAlignment.Left
	tabLbl.Parent = header

	local toggleSign = Instance.new("TextLabel")
	toggleSign.Size = UDim2.new(0, 22, 1, 0)
	toggleSign.Position = UDim2.new(1, -24, 0, 0)
	toggleSign.BackgroundTransparency = 1
	toggleSign.Text = (defaultOpen == false) and "+" or "-"
	toggleSign.TextColor3 = Color3.fromRGB(210, 210, 220)
	toggleSign.Font = Enum.Font.GothamBold
	toggleSign.TextSize = 15
	toggleSign.Parent = header

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, 0, 0, 0)
	body.BackgroundTransparency = 1
	body.ClipsDescendants = true
	body.Parent = c

	local block = {
		type = "tab",
		header = header,
		headerH = headerH,
		body = body,
		isOpen = (defaultOpen == nil) and true or defaultOpen,
		children = {}
	}
	table.insert(rootBlocks, block)

	header.MouseButton1Click:Connect(function()
		block.isOpen = not block.isOpen
		toggleSign.Text = block.isOpen and "-" or "+"
		relayout()
	end)

	relayout()

	return buildContainerApi(function(obj, h)
		obj.Size = UDim2.new(1, 0, 0, h)
		obj.Parent = body
		table.insert(block.children, { obj = obj, h = h })
		relayout()
	end)
end

return api
