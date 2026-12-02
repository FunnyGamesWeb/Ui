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

local W = 216
local topH = 30
local pad = 6
local curY = topH + 8

local m = Instance.new("Frame")
m.Size = UDim2.new(0, W, 0, curY + 8)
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
minBtn.Name = "MinRight"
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
cfgBtn.Name = "SettingsRight"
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

local open = true
local settingsMode = false
local itemEntries = {}

local function syncSize()
	if open then
		c.Visible = true
		minBtn.Text = "-"
		topFix.Visible = true
		c.Size = UDim2.new(1, -18, 0, math.max(0, curY - (topH + 8)))
		m.Size = UDim2.new(0, W, 0, curY + 6)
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
	syncSize()
end)

cfgBtn.MouseButton1Click:Connect(function()
	if not open then
		open = true
		syncSize()
	end
	settingsMode = not settingsMode
	refreshSettingsView()
end)

local function place(obj, h)
	obj.Position = UDim2.new(0, 0, 0, curY - (topH + 8))
	obj.Size = UDim2.new(1, 0, 0, h)
	obj.Parent = c
	curY += h + pad
	syncSize()
end

local function attachSettingBox(row, normalHolder, labelText, defaultDelay, onDelayChange)
	local boxRow = Instance.new("Frame")
	boxRow.Size = UDim2.new(1, 0, 1, 0)
	boxRow.BackgroundTransparency = 1
	boxRow.Visible = false
	boxRow.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -66, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = (labelText or "Item") .. " delay"
	lbl.TextColor3 = Color3.fromRGB(205, 205, 215)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = boxRow

	local inp = Instance.new("TextBox")
	inp.Size = UDim2.new(0, 58, 0, 22)
	inp.Position = UDim2.new(1, -58, 0.5, -11)
	inp.BackgroundColor3 = Color3.fromRGB(43, 43, 48)
	inp.BorderSizePixel = 0
	inp.Text = tostring(defaultDelay or 0.5)
	inp.TextColor3 = Color3.fromRGB(240, 240, 245)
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

local env = (type(getgenv) == "function") and getgenv() or _G
if env.__MyUiResetHooks then
	for _, fn in ipairs(env.__MyUiResetHooks) do
		pcall(fn)
	end
end
env.__MyUiResetHooks = {}
env.__MyUiSession = (env.__MyUiSession or 0) + 1
local mySession = env.__MyUiSession

local api = {}

function api:IsActive()
	return env.__MyUiSession == mySession and g.Parent ~= nil
end

function api:OnReset(fn)
	table.insert(env.__MyUiResetHooks, fn)
end

function api:SetTitle(txt)
	titleLbl.Text = txt
end

function api:Section(txt)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Text = txt
	lbl.TextColor3 = Color3.fromRGB(225, 225, 230)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	place(lbl, 18)
end

function api:Button(txt, cb, delayCfg)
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
		if not api:IsActive() then return end
		task.spawn(cb)
	end)

	local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
	local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
	attachSettingBox(row, b, txt, defD, onD)
	place(row, 28)
end

function api:Box(ph, def, cb, delayCfg)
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
		if not api:IsActive() then return end
		cb(box.Text)
	end)

	local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
	local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
	attachSettingBox(row, box, ph or "Box", defD, onD)
	place(row, 28)
end

function api:Toggle(txt, cb, def, delayCfg)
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
		if fireCb and api:IsActive() then
			task.spawn(function() cb(s) end)
		end
	end

	setState(s, false)

	pill.MouseButton1Click:Connect(function()
		if not api:IsActive() then return end
		setState(not s, true)
	end)

	api:OnReset(function()
		setState(def and true or false, true)
	end)

	local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
	local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
	attachSettingBox(row, normal, txt, defD, onD)
	place(row, 26)
end

function api:Dropdown(items, cb, def, delayCfg)
	local startIdx = 1
	if def and table.find(items, def) then
		startIdx = table.find(items, def)
	end
	local idx = startIdx

	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(43, 43, 48)
	btn.BorderSizePixel = 0
	btn.Text = items[idx] or ""
	btn.TextColor3 = Color3.fromRGB(220, 220, 225)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 20, 1, 0)
	arrow.Position = UDim2.new(1, -22, 0, 0)
	arrow.BackgroundTransparency = 1
	arrow.Text = ">"
	arrow.TextColor3 = Color3.fromRGB(210, 210, 218)
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 13
	arrow.Parent = btn

	btn.MouseButton1Click:Connect(function()
		if not api:IsActive() or #items == 0 then return end
		idx = (idx % #items) + 1
		btn.Text = items[idx]
		task.spawn(function() cb(items[idx]) end)
	end)

	api:OnReset(function()
		idx = startIdx
		btn.Text = items[idx] or ""
	end)

	local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
	local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
	attachSettingBox(row, btn, items[idx] or "Drop", defD, onD)
	place(row, 28)
end

function api:Slider(txt, minV, maxV, def, cb, delayCfg)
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
	local val = startVal
	local drag = false

	local function setVal(v, fireCb)
		val = math.clamp(math.round(v), minV, maxV)
		local span = math.max(1, maxV - minV)
		fill.Size = UDim2.new((val - minV) / span, 0, 1, 0)
		badge.Text = tostring(val)
		if fireCb and api:IsActive() then
			task.spawn(function() cb(val) end)
		end
	end

	setVal(val, false)

	track.MouseButton1Down:Connect(function()
		if api:IsActive() then drag = true end
	end)
	uis.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag = false
		end
	end)
	uis.InputChanged:Connect(function(inp)
		if drag and api:IsActive() and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			setVal(minV + (maxV - minV) * pct, true)
		end
	end)

	api:OnReset(function()
		drag = false
		setVal(startVal, true)
	end)

	local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
	local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
	attachSettingBox(row, normal, txt, defD, onD)
	place(row, 34)
end

function api:Picker(txt, def, cb, delayCfg)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1

	local normal = Instance.new("Frame")
	normal.Size = UDim2.new(1, 0, 1, 0)
	normal.BackgroundTransparency = 1
	normal.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -36, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = txt
	lbl.TextColor3 = Color3.fromRGB(225, 225, 230)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = normal

	local palette = {
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(235, 70, 70),
		Color3.fromRGB(70, 195, 115),
		Color3.fromRGB(75, 145, 255),
		Color3.fromRGB(245, 195, 65),
		Color3.fromRGB(185, 95, 245)
	}
	local idx = 1
	local startCol = def or palette[1]
	local curCol = startCol

	local box = Instance.new("TextButton")
	box.Size = UDim2.new(0, 26, 0, 26)
	box.Position = UDim2.new(1, -26, 0.5, -13)
	box.BackgroundColor3 = curCol
	box.BorderSizePixel = 0
	box.Text = ""
	box.Parent = normal
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)

	box.MouseButton1Click:Connect(function()
		if not api:IsActive() then return end
		idx = (idx % #palette) + 1
		curCol = palette[idx]
		box.BackgroundColor3 = curCol
		task.spawn(function() cb(curCol) end)
	end)

	api:OnReset(function()
		idx = 1
		curCol = startCol
		box.BackgroundColor3 = curCol
	end)

	local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
	local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
	attachSettingBox(row, normal, txt, defD, onD)
	place(row, 30)
end

return api
