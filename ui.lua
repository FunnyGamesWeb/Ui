local cg = game:GetService("CoreGui")
if not pcall(function() return cg:GetChildren() end) then
	cg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
if cg:FindFirstChild("MyShortUI") then cg.MyShortUI:Destroy() end

local uis = game:GetService("UserInputService")
local lp = game:GetService("Players").LocalPlayer

local g = Instance.new("ScreenGui")
g.Name = "MyShortUI"
g.ResetOnSpawn = false
g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
g.Parent = cg

local W, topH, pad = 216, 28, 5

local m = Instance.new("Frame")
m.Size = UDim2.new(0, W, 0, topH + 12)
m.Position = UDim2.new(0.25, 0, 0.35, 0)
m.BackgroundColor3 = Color3.fromRGB(26, 26, 28)
m.BorderSizePixel = 0
m.Active = true
m.Draggable = true
m.Parent = g
Instance.new("UICorner", m).CornerRadius = UDim.new(0, 4)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, topH)
top.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
top.BorderSizePixel = 0
top.Parent = m
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 4)

local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1, 0, 0, 6)
topFix.Position = UDim2.new(0, 0, 1, -6)
topFix.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
topFix.BorderSizePixel = 0
topFix.Parent = top

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -56, 1, 0)
titleLbl.Position = UDim2.new(0, 28, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Combat"
titleLbl.TextColor3 = Color3.fromRGB(235, 235, 238)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 12
titleLbl.TextXAlignment = Enum.TextXAlignment.Center
titleLbl.Parent = top

local cfgBtn = Instance.new("TextButton")
cfgBtn.Size = UDim2.new(0, 20, 0, 20)
cfgBtn.Position = UDim2.new(1, -44, 0.5, -10)
cfgBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
cfgBtn.BorderSizePixel = 0
cfgBtn.Text = "S"
cfgBtn.TextColor3 = Color3.fromRGB(190, 190, 198)
cfgBtn.Font = Enum.Font.GothamBold
cfgBtn.TextSize = 11
cfgBtn.ZIndex = 10
cfgBtn.Parent = top
Instance.new("UICorner", cfgBtn).CornerRadius = UDim.new(0, 3)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 20, 0, 20)
minBtn.Position = UDim2.new(1, -22, 0.5, -10)
minBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(220, 220, 226)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.ZIndex = 10
minBtn.Parent = top
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 3)

local c = Instance.new("Frame")
c.Size = UDim2.new(1, -16, 0, 0)
c.Position = UDim2.new(0, 8, 0, topH + 6)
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
		c.Size = UDim2.new(1, -16, 0, contentH)
		m.Size = UDim2.new(0, W, 0, topH + 6 + contentH + 7)
	else
		c.Visible = false
		minBtn.Text = "+"
		topFix.Visible = false
		m.Size = UDim2.new(0, W, 0, topH)
	end
end

local function refreshSettingsView()
	cfgBtn.BackgroundColor3 = settingsMode and Color3.fromRGB(70, 150, 105) or Color3.fromRGB(36, 36, 40)
	cfgBtn.TextColor3 = settingsMode and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 198)
	for _, entry in ipairs(itemEntries) do
		if entry.normal then entry.normal.Visible = not settingsMode end
		if entry.setting then entry.setting.Visible = settingsMode end
	end
end

minBtn.MouseButton1Click:Connect(function() open = not open relayout() end)
cfgBtn.MouseButton1Click:Connect(function()
	if not open then open = true relayout() end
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
	boxRow.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
	boxRow.BorderSizePixel = 0
	boxRow.Visible = false
	boxRow.Parent = row
	Instance.new("UICorner", boxRow).CornerRadius = UDim.new(0, 3)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.new(0, 7, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText or "Item"
	lbl.TextColor3 = Color3.fromRGB(215, 215, 220)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = boxRow

	local inp = Instance.new("TextBox")
	inp.Size = UDim2.new(0, 48, 0, 18)
	inp.Position = UDim2.new(1, -52, 0.5, -9)
	inp.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
	inp.BorderSizePixel = 0
	inp.Text = tostring(defaultDelay or 0.5)
	inp.TextColor3 = Color3.fromRGB(240, 240, 244)
	inp.Font = Enum.Font.GothamBold
	inp.TextSize = 11
	inp.ClearTextOnFocus = false
	inp.Parent = boxRow
	Instance.new("UICorner", inp).CornerRadius = UDim.new(0, 3)

	inp.FocusLost:Connect(function()
		local num = tonumber(inp.Text)
		if num ~= nil then
			num = math.max(0, num)
			inp.Text = tostring(num)
			if type(onDelayChange) == "function" then onDelayChange(num) end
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
		if type(fn) == "function" then
			table.insert(env.__MyUiResetHooks, fn)
		end
	end

	function target:SetTitle(txt)
		titleLbl.Text = tostring(txt or "Combat")
	end

	function target:Section(txt)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Text = tostring(txt or "")
		lbl.TextColor3 = Color3.fromRGB(225, 225, 228)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		addItemFn(lbl, 16)
	end

	function target:Button(txt, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 1, 0)
		b.BackgroundColor3 = Color3.fromRGB(48, 48, 52)
		b.BorderSizePixel = 0
		b.Text = tostring(txt or "Button")
		b.TextColor3 = Color3.fromRGB(215, 215, 220)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 3)
		b.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			if type(cb) == "function" then task.spawn(cb) end
		end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, b, txt, defD, onD)
		addItemFn(row, 24)
	end

	function target:Box(ph, def, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 1, 0)
		box.BackgroundColor3 = Color3.fromRGB(48, 48, 52)
		box.BorderSizePixel = 0
		box.Text = tostring(def or "")
		box.PlaceholderText = tostring(ph or "TextBox")
		box.PlaceholderColor3 = Color3.fromRGB(145, 145, 152)
		box.TextColor3 = Color3.fromRGB(220, 220, 224)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.ClearTextOnFocus = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
		box.FocusLost:Connect(function()
			if not target:IsActive() then return end
			if type(cb) == "function" then cb(box.Text) end
		end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, box, ph or "Box", defD, onD)
		addItemFn(row, 24)
	end

	function target:BoxToggle(ph, defText, onToggle, onText, defState, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundColor3 = Color3.fromRGB(48, 48, 52)
		normal.BorderSizePixel = 0
		normal.Parent = row
		Instance.new("UICorner", normal).CornerRadius = UDim.new(0, 3)

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -46, 1, 0)
		box.Position = UDim2.new(0, 7, 0, 0)
		box.BackgroundTransparency = 1
		box.Text = tostring(defText or "")
		box.PlaceholderText = tostring(ph or "...")
		box.PlaceholderColor3 = Color3.fromRGB(145, 145, 152)
		box.TextColor3 = Color3.fromRGB(225, 225, 230)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.ClearTextOnFocus = false
		box.Parent = normal

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 34, 0, 16)
		pill.Position = UDim2.new(1, -38, 0.5, -8)
		pill.BorderSizePixel = 0
		pill.Text = ""
		pill.Parent = normal
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.BackgroundColor3 = Color3.fromRGB(240, 240, 244)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local s = defState and true or false
		local function setState(newState, fireCb)
			s = newState and true or false
			pill.BackgroundColor3 = s and Color3.fromRGB(70, 150, 105) or Color3.fromRGB(64, 64, 69)
			knob.Position = s and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
			if fireCb and target:IsActive() and type(onToggle) == "function" then
				task.spawn(function() onToggle(s, box.Text) end)
			end
		end
		setState(s, false)

		box.FocusLost:Connect(function()
			if not target:IsActive() then return end
			if type(onText) == "function" then onText(box.Text, s) end
		end)

		pill.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			setState(not s, true)
		end)
		target:OnReset(function() setState(defState and true or false, true) end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, normal, ph or "BoxToggle", defD, onD)
		addItemFn(row, 24)
		return box
	end

	function target:Toggle(txt, cb, def, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -46, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = tostring(txt or "Toggle")
		lbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 36, 0, 18)
		pill.Position = UDim2.new(1, -36, 0.5, -9)
		pill.BorderSizePixel = 0
		pill.Text = ""
		pill.Parent = normal
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.BackgroundColor3 = Color3.fromRGB(240, 240, 244)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local s = def and true or false
		local function setState(newState, fireCb)
			s = newState and true or false
			pill.BackgroundColor3 = s and Color3.fromRGB(70, 150, 105) or Color3.fromRGB(64, 64, 69)
			knob.Position = s and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
			if fireCb and target:IsActive() and type(cb) == "function" then
				task.spawn(function() cb(s) end)
			end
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
		addItemFn(row, 22)
	end

	function target:Dropdown(items, cb, def, delayCfg)
		local list = (type(items) == "table") and items or {}
		local startIdx = 1
		if def ~= nil and #list > 0 then
			local found = table.find(list, def)
			if found then startIdx = found end
		end
		local idx = startIdx

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.BackgroundColor3 = Color3.fromRGB(48, 48, 52)
		btn.BorderSizePixel = 0
		btn.Text = tostring(list[idx] or "")
		btn.TextColor3 = Color3.fromRGB(215, 215, 220)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.Parent = row
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 3)

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.new(0, 18, 1, 0)
		arrow.Position = UDim2.new(1, -18, 0, 0)
		arrow.BackgroundTransparency = 1
		arrow.Text = ">"
		arrow.TextColor3 = Color3.fromRGB(210, 210, 215)
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 12
		arrow.Parent = btn

		btn.MouseButton1Click:Connect(function()
			if not target:IsActive() or #list == 0 then return end
			idx = (idx % #list) + 1
			btn.Text = tostring(list[idx])
			if type(cb) == "function" then
				task.spawn(function() cb(list[idx]) end)
			end
		end)
		target:OnReset(function()
			idx = startIdx
			btn.Text = tostring(list[idx] or "")
		end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, btn, tostring(list[idx] or "Drop"), defD, onD)
		addItemFn(row, 24)
	end

	function target:Slider(txt, minV, maxV, def, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -36, 0, 16)
		lbl.BackgroundTransparency = 1
		lbl.Text = tostring(txt or "Slider")
		lbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0, 34, 0, 16)
		valLbl.Position = UDim2.new(1, -34, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 11
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.Parent = normal

		local track = Instance.new("TextButton")
		track.Size = UDim2.new(1, 0, 0, 3)
		track.Position = UDim2.new(0, 0, 0, 21)
		track.BackgroundColor3 = Color3.fromRGB(58, 58, 62)
		track.BorderSizePixel = 0
		track.Text = ""
		track.Parent = normal

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = Color3.fromRGB(235, 235, 238)
		fill.BorderSizePixel = 0
		fill.Parent = track

		local startVal = math.clamp(tonumber(def) or tonumber(minV) or 0, tonumber(minV) or 0, tonumber(maxV) or 100)
		local val, drag = startVal, false

		local function setVal(v, fireCb)
			local lo = tonumber(minV) or 0
			local hi = tonumber(maxV) or 100
			val = math.clamp(math.round(tonumber(v) or lo), lo, hi)
			local span = math.max(1, hi - lo)
			fill.Size = UDim2.new((val - lo) / span, 0, 1, 0)
			valLbl.Text = tostring(val)
			if fireCb and target:IsActive() and type(cb) == "function" then
				task.spawn(function() cb(val) end)
			end
		end
		setVal(val, false)

		track.MouseButton1Down:Connect(function() if target:IsActive() then drag = true end end)
		uis.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
		end)
		uis.InputChanged:Connect(function(inp)
			if drag and target:IsActive() and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local lo = tonumber(minV) or 0
				local hi = tonumber(maxV) or 100
				local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
				setVal(lo + (hi - lo) * pct, true)
			end
		end)

		target:OnReset(function() drag = false setVal(startVal, true) end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, normal, txt, defD, onD)
		addItemFn(row, 26)
	end

	function target:Picker(txt, def, cb, delayCfg)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -28, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = tostring(txt or "Picker")
		lbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		local palette = {
			Color3.fromRGB(255, 255, 255), Color3.fromRGB(235, 70, 70), Color3.fromRGB(70, 195, 115),
			Color3.fromRGB(75, 145, 255), Color3.fromRGB(245, 195, 65), Color3.fromRGB(185, 95, 245)
		}
		local idx, startCol = 1, def or palette[1]
		local curCol = startCol

		local box = Instance.new("TextButton")
		box.Size = UDim2.new(0, 20, 0, 14)
		box.Position = UDim2.new(1, -20, 0.5, -7)
		box.BackgroundColor3 = curCol
		box.BorderSizePixel = 0
		box.Text = ""
		box.Parent = normal
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 2)

		box.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			idx = (idx % #palette) + 1
			curCol = palette[idx]
			box.BackgroundColor3 = curCol
			if type(cb) == "function" then
				task.spawn(function() cb(curCol) end)
			end
		end)
		target:OnReset(function() idx = 1 curCol = startCol box.BackgroundColor3 = curCol end)

		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil
		attachSettingBox(row, normal, txt, defD, onD)
		addItemFn(row, 20)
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
		local conn = lp.CharacterAdded:Connect(function(char)
			if target:IsActive() then
				local hum = char:WaitForChild("Humanoid", 10)
				if hum then hum.WalkSpeed = spd end
			end
		end)
		target:OnReset(function()
			if conn then conn:Disconnect() end
		end)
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
	local headerH = 22
	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, headerH)
	header.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	header.BorderSizePixel = 0
	header.Text = ""
	header.AutoButtonColor = false
	header.Parent = c
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 3)

	local tabLbl = Instance.new("TextLabel")
	tabLbl.Size = UDim2.new(1, -24, 1, 0)
	tabLbl.Position = UDim2.new(0, 7, 0, 0)
	tabLbl.BackgroundTransparency = 1
	tabLbl.Text = tostring(name or "Tab")
	tabLbl.TextColor3 = Color3.fromRGB(230, 230, 234)
	tabLbl.Font = Enum.Font.GothamBold
	tabLbl.TextSize = 11
	tabLbl.TextXAlignment = Enum.TextXAlignment.Left
	tabLbl.Parent = header

	local toggleSign = Instance.new("TextLabel")
	toggleSign.Size = UDim2.new(0, 18, 1, 0)
	toggleSign.Position = UDim2.new(1, -20, 0, 0)
	toggleSign.BackgroundTransparency = 1
	toggleSign.Text = (defaultOpen == false) and "+" or "-"
	toggleSign.TextColor3 = Color3.fromRGB(205, 205, 212)
	toggleSign.Font = Enum.Font.GothamBold
	toggleSign.TextSize = 13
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
