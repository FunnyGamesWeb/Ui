local cg = game:GetService("CoreGui")
if cg:FindFirstChild("MyShortUI") then cg.MyShortUI:Destroy() end

local g = Instance.new("ScreenGui", cg)
g.Name = "MyShortUI"

local m = Instance.new("Frame", g)
m.Size, m.Position, m.BackgroundColor3, m.Active, m.Draggable = UDim2.new(0, 220, 0, 34), UDim2.new(0.4, 0, 0.25, 0), Color3.fromRGB(25, 25, 30), true, true
Instance.new("UICorner", m).CornerRadius = UDim.new(0, 6)

local top = Instance.new("TextLabel", m)
top.Size, top.BackgroundColor3, top.Text, top.TextColor3, top.Font, top.TextSize = UDim2.new(1, 0, 0, 28), Color3.fromRGB(35, 35, 42), "  My UI", Color3.new(1, 1, 1), Enum.Font.GothamBold, 13
top.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 6)

local min = Instance.new("TextButton", top)
min.Size, min.Position, min.BackgroundTransparency, min.Text, min.TextColor3, min.TextSize = UDim2.new(0, 28, 1, 0), UDim2.new(1, -28, 0, 0), 1, "-", Color3.new(1, 1, 1), 16

local c = Instance.new("Frame", m)
c.Size, c.Position, c.BackgroundTransparency = UDim2.new(1, -12, 0, 0), UDim2.new(0, 6, 0, 34), 1
local lay = Instance.new("UIListLayout", c)
lay.Padding = UDim.new(0, 5)

local open = true
local function resize()
	if not open then
		m.Size = UDim2.new(0, 220, 0, 28)
		return
	end
	local h = lay.AbsoluteContentSize.Y
	c.Size = UDim2.new(1, -12, 0, h)
	m.Size = UDim2.new(0, 220, 0, h + 40)
end

lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)

min.MouseButton1Click:Connect(function()
	open = not open
	c.Visible = open
	min.Text = open and "-" or "+"
	resize()
end)

local api = {}

function api:Button(txt, cb)
	local b = Instance.new("TextButton", c)
	b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize = UDim2.new(1, 0, 0, 30), Color3.fromRGB(45, 45, 55), txt, Color3.new(1, 1, 1), Enum.Font.Gotham, 12
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
	resize()
end

function api:Toggle(txt, cb)
	local b = Instance.new("TextButton", c)
	b.Size, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize = UDim2.new(1, 0, 0, 30), Color3.fromRGB(40, 40, 48), txt .. ": OFF", Color3.new(1, 1, 1), Enum.Font.Gotham, 12
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
	local s = false
	b.MouseButton1Click:Connect(function()
		s = not s
		b.Text = txt .. (s and ": ON" or ": OFF")
		b.BackgroundColor3 = s and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(40, 40, 48)
		task.spawn(function() cb(s) end)
	end)
	resize()
end

function api:Box(ph, def, cb)
	local box = Instance.new("TextBox", c)
	box.Size, box.BackgroundColor3, box.Text, box.PlaceholderText, box.TextColor3, box.Font, box.TextSize = UDim2.new(1, 0, 0, 30), Color3.fromRGB(32, 32, 38), def, ph, Color3.new(1, 1, 1), Enum.Font.Gotham, 12
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
	box.FocusLost:Connect(function() cb(box.Text) end)
	resize()
end

function api:Slider(txt, minV, maxV, def, cb)
	local f = Instance.new("Frame", c)
	f.Size, f.BackgroundColor3 = UDim2.new(1, 0, 0, 36), Color3.fromRGB(36, 36, 44)
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)

	local lbl = Instance.new("TextLabel", f)
	lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = UDim2.new(1, -10, 0, 18), UDim2.new(0, 5, 0, 0), 1, Color3.new(1, 1, 1), Enum.Font.Gotham, 11, Enum.TextXAlignment.Left

	local bar = Instance.new("TextButton", f)
	bar.Size, bar.Position, bar.BackgroundColor3, bar.Text = UDim2.new(1, -10, 0, 8), UDim2.new(0, 5, 0, 22), Color3.fromRGB(55, 55, 65), ""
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
	resize()
end

return api
