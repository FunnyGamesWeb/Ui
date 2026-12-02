local cg = game:GetService("CoreGui")
if not pcall(function() return cg:GetChildren() end) then
	cg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
if cg:FindFirstChild("MyShortUI") then cg.MyShortUI:Destroy() end

local g = Instance.new("ScreenGui")
g.Name = "MyShortUI"
g.ResetOnSpawn = false
g.Parent = cg

local topH = 28
local pad = 5
local totalH = topH + 6

local m = Instance.new("Frame", g)
m.Size = UDim2.new(0, 220, 0, totalH)
m.Position = UDim2.new(0.4, 0, 0.25, 0)
m.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
m.Active = true
m.Draggable = true
Instance.new("UICorner", m).CornerRadius = UDim.new(0, 6)

local top = Instance.new("TextLabel", m)
top.Size = UDim2.new(1, 0, 0, topH)
top.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
top.Text = "  My UI"
top.TextColor3 = Color3.new(1, 1, 1)
top.Font = Enum.Font.GothamBold
top.TextSize = 13
top.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 6)

local min = Instance.new("TextButton", top)
min.Size = UDim2.new(0, topH, 1, 0)
min.Position = UDim2.new(1, -topH, 0, 0)
min.BackgroundTransparency = 1
min.Text = "-"
min.TextColor3 = Color3.new(1, 1, 1)
min.TextSize = 16

local c = Instance.new("Frame", m)
c.Size = UDim2.new(1, -12, 0, 0)
c.Position = UDim2.new(0, 6, 0, topH + 6)
c.BackgroundTransparency = 1

local lay = Instance.new("UIListLayout", c)
lay.Padding = UDim.new(0, pad)

local open = true
local function addHeight(h)
	totalH += h + pad
	c.Size = UDim2.new(1, -12, 0, totalH - topH - 6)
	if open then
		m.Size = UDim2.new(0, 220, 0, totalH)
	end
end

min.MouseButton1Click:Connect(function()
	open = not open
	c.Visible = open
	min.Text = open and "-" or "+"
	m.Size = open and UDim2.new(0, 220, 0, totalH) or UDim2.new(0, 220, 0, topH)
end)

local api = {}

function api:Button(txt, cb)
	local b = Instance.new("TextButton", c)
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	b.Text = txt
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 12
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
	addHeight(30)
end

function api:Toggle(txt, cb)
	local b = Instance.new("TextButton", c)
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	b.Text = txt .. ": OFF"
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 12
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
	local s = false
	b.MouseButton1Click:Connect(function()
		s = not s
		b.Text = txt .. (s and ": ON" or ": OFF")
		b.BackgroundColor3 = s and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(40, 40, 48)
		task.spawn(function() cb(s) end)
	end)
	addHeight(30)
end

function api:Box(ph, def, cb)
	local box = Instance.new("TextBox", c)
	box.Size = UDim2.new(1, 0, 0, 30)
	box.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
	box.Text = def or ""
	box.PlaceholderText = ph or ""
	box.TextColor3 = Color3.new(1, 1, 1)
	box.Font = Enum.Font.Gotham
	box.TextSize = 12
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
	box.FocusLost:Connect(function() cb(box.Text) end)
	addHeight(30)
end

function api:Slider(txt, minV, maxV, def, cb)
	local f = Instance.new("Frame", c)
	f.Size = UDim2.new(1, 0, 0, 36)
	f.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)

	local lbl = Instance.new("TextLabel", f)
	lbl.Size = UDim2.new(1, -10, 0, 18)
	lbl.Position = UDim2.new(0, 5, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local bar = Instance.new("TextButton", f)
	bar.Size = UDim2.new(1, -10, 0, 8)
	bar.Position = UDim2.new(0, 5, 0, 22)
	bar.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
	bar.Text = ""
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame", bar)
	fill.BackgroundColor3 = Color3.fromRGB(45, 160, 85)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local uis = game:GetService("UserInputService")
	local val = math.clamp(def or minV, minV, maxV)
	local drag = false

	local function setVal(v)
		val = math.clamp(math.round(v), minV, maxV)
		local pct = (val - minV) / math.max(1, (maxV - minV))
		fill.Size = UDim2.new(pct, 0, 1, 0)
		lbl.Text = txt .. ": " .. tostring(val)
		task.spawn(function() cb(val) end)
	end

	setVal(val)

	bar.MouseButton1Down:Connect(function() drag = true end)
	uis.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag = false
		end
	end)
	uis.InputChanged:Connect(function(inp)
		if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local pct = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			setVal(minV + (maxV - minV) * pct)
		end
	end)
	addHeight(36)
end

return api
