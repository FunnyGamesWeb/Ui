local cg = game:GetService("CoreGui")
if not pcall(function() return cg:GetChildren() end) then
	cg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
if cg:FindFirstChild("MyShortUI") then cg.MyShortUI:Destroy() end

local uis = game:GetService("UserInputService")
local lp = game:GetService("Players").LocalPlayer

local env = (type(getgenv) == "function") and getgenv() or _G
if env.__MyUiResetHooks then
	for _, fn in ipairs(env.__MyUiResetHooks) do pcall(fn) end
end
env.__MyUiResetHooks = {}
env.__MyUiSession = (env.__MyUiSession or 0) + 1
local mySession = env.__MyUiSession

local g = Instance.new("ScreenGui")
g.Name = "MyShortUI"
g.ResetOnSpawn = false
g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
g.Parent = cg

-- =========================================================
-- 1. KLEINES GUI (SCHWARZ + GRAUE ELEMENTE WIE IM SCREENSHOT)
-- =========================================================
local W, topH, pad = 216, 28, 5

local m = Instance.new("Frame")
m.Size = UDim2.new(0, W, 0, topH + 12)
m.Position = UDim2.new(0.25, 0, 0.35, 0)
m.BackgroundColor3 = Color3.fromRGB(16, 16, 17)
m.BorderSizePixel = 0
m.Active = true
m.Draggable = true
m.Parent = g
Instance.new("UICorner", m).CornerRadius = UDim.new(0, 4)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, topH)
top.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
top.BorderSizePixel = 0
top.Parent = m
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 4)

local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1, 0, 0, 6)
topFix.Position = UDim2.new(0, 0, 1, -6)
topFix.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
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
cfgBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 41)
cfgBtn.BorderSizePixel = 0
cfgBtn.Text = "S"
cfgBtn.TextColor3 = Color3.fromRGB(195, 195, 202)
cfgBtn.Font = Enum.Font.GothamBold
cfgBtn.TextSize = 11
cfgBtn.ZIndex = 10
cfgBtn.Parent = top
Instance.new("UICorner", cfgBtn).CornerRadius = UDim.new(0, 3)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 20, 0, 20)
minBtn.Position = UDim2.new(1, -22, 0.5, -10)
minBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 41)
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

local refreshBigView

local function refreshSettingsView()
	cfgBtn.BackgroundColor3 = settingsMode and Color3.fromRGB(92, 92, 98) or Color3.fromRGB(38, 38, 41)
	cfgBtn.TextColor3 = settingsMode and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 195, 202)
	for _, entry in ipairs(itemEntries) do
		if entry.normal then entry.normal.Visible = not settingsMode end
		if entry.setting then entry.setting.Visible = settingsMode end
	end
	if refreshBigView then refreshBigView() end
end

minBtn.MouseButton1Click:Connect(function() open = not open relayout() end)
cfgBtn.MouseButton1Click:Connect(function()
	if not open then open = true relayout() end
	settingsMode = not settingsMode
	refreshSettingsView()
end)

local function attachSettingBox(row, normalHolder, labelText, defaultDelay, onDelayChange)
	local boxRow = Instance.new("Frame")
	boxRow.Size = UDim2.new(1, 0, 1, 0)
	boxRow.BackgroundColor3 = Color3.fromRGB(32, 32, 35)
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
	inp.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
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

-- =========================================================
-- 2. GROSSES GUI (WIND-STIL, OBEN IN DER MITTE)
-- =========================================================
local bigW, bigH, bigTopH = 540, 360, 32
local bigCenterX = UDim2.new(0.5, -math.floor(bigW / 2), 0, 24)
local bigMiniX = UDim2.new(0.5, -120, 0, 24)

local bm = Instance.new("Frame")
bm.Name = "BigUI"
bm.Size = UDim2.new(0, bigW, 0, bigH)
bm.Position = bigCenterX
bm.BackgroundColor3 = Color3.fromRGB(16, 16, 17)
bm.BorderSizePixel = 0
bm.Active = true
bm.Draggable = true
bm.Visible = false
bm.Parent = g
Instance.new("UICorner", bm).CornerRadius = UDim.new(0, 6)

local bTop = Instance.new("Frame")
bTop.Size = UDim2.new(1, 0, 0, bigTopH)
bTop.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
bTop.BorderSizePixel = 0
bTop.Parent = bm
Instance.new("UICorner", bTop).CornerRadius = UDim.new(0, 6)

local bTopFix = Instance.new("Frame")
bTopFix.Size = UDim2.new(1, 0, 0, 6)
bTopFix.Position = UDim2.new(0, 0, 1, -6)
bTopFix.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
bTopFix.BorderSizePixel = 0
bTopFix.Parent = bTop

local bTitle = Instance.new("TextLabel")
bTitle.Size = UDim2.new(1, -82, 1, 0)
bTitle.Position = UDim2.new(0, 12, 0, 0)
bTitle.BackgroundTransparency = 1
bTitle.Text = "Combat"
bTitle.TextColor3 = Color3.fromRGB(235, 235, 238)
bTitle.Font = Enum.Font.GothamBold
bTitle.TextSize = 13
bTitle.TextXAlignment = Enum.TextXAlignment.Left
bTitle.Parent = bTop

local bCfgBtn = Instance.new("TextButton")
bCfgBtn.Size = UDim2.new(0, 22, 0, 22)
bCfgBtn.Position = UDim2.new(1, -74, 0.5, -11)
bCfgBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 41)
bCfgBtn.BorderSizePixel = 0
bCfgBtn.Text = "S"
bCfgBtn.TextColor3 = Color3.fromRGB(195, 195, 202)
bCfgBtn.Font = Enum.Font.GothamBold
bCfgBtn.TextSize = 11
bCfgBtn.ZIndex = 10
bCfgBtn.Parent = bTop
Instance.new("UICorner", bCfgBtn).CornerRadius = UDim.new(0, 4)

local bMinBtn = Instance.new("TextButton")
bMinBtn.Size = UDim2.new(0, 22, 0, 22)
bMinBtn.Position = UDim2.new(1, -49, 0.5, -11)
bMinBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 41)
bMinBtn.BorderSizePixel = 0
bMinBtn.Text = "-"
bMinBtn.TextColor3 = Color3.fromRGB(220, 220, 226)
bMinBtn.Font = Enum.Font.GothamBold
bMinBtn.TextSize = 14
bMinBtn.ZIndex = 10
bMinBtn.Parent = bTop
Instance.new("UICorner", bMinBtn).CornerRadius = UDim.new(0, 4)

local bCloseBtn = Instance.new("TextButton")
bCloseBtn.Size = UDim2.new(0, 22, 0, 22)
bCloseBtn.Position = UDim2.new(1, -24, 0.5, -11)
bCloseBtn.BackgroundColor3 = Color3.fromRGB(48, 32, 34)
bCloseBtn.BorderSizePixel = 0
bCloseBtn.Text = "X"
bCloseBtn.TextColor3 = Color3.fromRGB(235, 110, 115)
bCloseBtn.Font = Enum.Font.GothamBold
bCloseBtn.TextSize = 11
bCloseBtn.ZIndex = 10
bCloseBtn.Parent = bTop
Instance.new("UICorner", bCloseBtn).CornerRadius = UDim.new(0, 4)

local bBody = Instance.new("Frame")
bBody.Size = UDim2.new(1, 0, 1, -bigTopH)
bBody.Position = UDim2.new(0, 0, 0, bigTopH)
bBody.BackgroundTransparency = 1
bBody.Parent = bm

local bSide = Instance.new("ScrollingFrame")
bSide.Size = UDim2.new(0, 145, 1, -12)
bSide.Position = UDim2.new(0, 8, 0, 6)
bSide.BackgroundColor3 = Color3.fromRGB(14, 14, 15)
bSide.BorderSizePixel = 0
bSide.ScrollBarThickness = 2
bSide.CanvasSize = UDim2.new(0, 0, 0, 0)
bSide.Parent = bBody
Instance.new("UICorner", bSide).CornerRadius = UDim.new(0, 4)

local bSideLayout = Instance.new("UIListLayout")
bSideLayout.Padding = UDim.new(0, 5)
bSideLayout.Parent = bSide

local bSidePad = Instance.new("UIPadding")
bSidePad.PaddingTop = UDim.new(0, 6)
bSidePad.PaddingBottom = UDim.new(0, 6)
bSidePad.PaddingLeft = UDim.new(0, 6)
bSidePad.PaddingRight = UDim.new(0, 6)
bSidePad.Parent = bSide

bSideLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	bSide.CanvasSize = UDim2.new(0, 0, 0, bSideLayout.AbsoluteContentSize.Y + 12)
end)

local bPageHost = Instance.new("Frame")
bPageHost.Size = UDim2.new(1, -167, 1, -12)
bPageHost.Position = UDim2.new(0, 159, 0, 6)
bPageHost.BackgroundTransparency = 1
bPageHost.Parent = bBody

local bigOpen = true
local bigTabs = {}
local bigRootItems = {}
local activeBigTab = nil
local bigDelayBoxes = {}

local function selectBigTab(tabEntry)
	activeBigTab = tabEntry
	for _, t in ipairs(bigTabs) do
		local isSel = (t == tabEntry)
		t.btn.BackgroundColor3 = isSel and Color3.fromRGB(58, 58, 63) or Color3.fromRGB(34, 34, 37)
		t.btn.TextColor3 = isSel and Color3.fromRGB(240, 240, 244) or Color3.fromRGB(175, 175, 182)
		t.scroll.Visible = isSel
	end
end

bMinBtn.MouseButton1Click:Connect(function()
	bigOpen = not bigOpen
	bBody.Visible = bigOpen
	bTopFix.Visible = bigOpen
	bMinBtn.Text = bigOpen and "-" or "+"
	if bigOpen then
		bm.Size = UDim2.new(0, bigW, 0, bigH)
		bm.Position = bigCenterX
	else
		bm.Size = UDim2.new(0, 240, 0, bigTopH)
		bm.Position = bigMiniX
	end
end)

bCloseBtn.MouseButton1Click:Connect(function()
	g:Destroy()
end)

bCfgBtn.MouseButton1Click:Connect(function()
	settingsMode = not settingsMode
	refreshSettingsView()
end)

refreshBigView = function()
	bCfgBtn.BackgroundColor3 = settingsMode and Color3.fromRGB(92, 92, 98) or Color3.fromRGB(38, 38, 41)
	bCfgBtn.TextColor3 = settingsMode and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 195, 202)
	for _, d in ipairs(bigDelayBoxes) do
		if d.normal then d.normal.Visible = not settingsMode end
		if d.setting then d.setting.Visible = settingsMode end
	end
end

local function attachBigDelayBox(parentHolder, normalFrame, labelText, defaultDelay, onDelayChange)
	local sFrame = Instance.new("Frame")
	sFrame.Size = UDim2.new(1, 0, 1, 0)
	sFrame.BackgroundColor3 = Color3.fromRGB(32, 32, 35)
	sFrame.BorderSizePixel = 0
	sFrame.Visible = false
	sFrame.Parent = parentHolder
	Instance.new("UICorner", sFrame).CornerRadius = UDim.new(0, 4)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -70, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText or "Item"
	lbl.TextColor3 = Color3.fromRGB(215, 215, 220)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = sFrame

	local inp = Instance.new("TextBox")
	inp.Size = UDim2.new(0, 54, 0, 20)
	inp.Position = UDim2.new(1, -60, 0.5, -10)
	inp.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
	inp.BorderSizePixel = 0
	inp.Text = tostring(defaultDelay or 0.5)
	inp.TextColor3 = Color3.fromRGB(240, 240, 244)
	inp.Font = Enum.Font.GothamBold
	inp.TextSize = 12
	inp.ClearTextOnFocus = false
	inp.Parent = sFrame
	Instance.new("UICorner", inp).CornerRadius = UDim.new(0, 4)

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

	table.insert(bigDelayBoxes, { normal = normalFrame, setting = sFrame })
end

-- =========================================================
-- 3. GEMEINSAME CONTAINER-LOGIK
-- =========================================================
local currentMode = (env.MyShortUiMode == "big") and "big" or "small"

local function applyUiMode(modeStr)
	currentMode = (modeStr == "big") and "big" or "small"
	env.MyShortUiMode = currentMode
	local isBig = (currentMode == "big")
	m.Visible = not isBig
	bm.Visible = isBig
	if isBig and not activeBigTab and #bigTabs > 0 then
		selectBigTab(bigTabs[1])
	end
end

-- Farbkonstanten für das kleine GUI (schwarzer Grund + graue Controls + Grün bei ON)
local SMALL_GRAY = Color3.fromRGB(58, 58, 62)
local SMALL_TOGGLE_TRACK = Color3.fromRGB(16, 16, 17)
local SMALL_TOGGLE_TRACK_ON = Color3.fromRGB(45, 165, 85)
local SMALL_TOGGLE_KNOB_ON = Color3.fromRGB(215, 245, 225)
local SMALL_TOGGLE_KNOB_OFF = Color3.fromRGB(110, 110, 116)

local function buildContainerApi(addSmallFn, addBigFn)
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
		local s = tostring(txt or "Combat")
		titleLbl.Text = s
		bTitle.Text = s
	end

	function target:SetMode(modeStr)
		applyUiMode(modeStr)
	end

	function target:Section(txt)
		local s = tostring(txt or "")

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Text = s
		lbl.TextColor3 = Color3.fromRGB(225, 225, 228)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		addSmallFn(lbl, 16)

		if addBigFn then
			local bLbl = Instance.new("TextLabel")
			bLbl.BackgroundTransparency = 1
			bLbl.Text = s
			bLbl.TextColor3 = Color3.fromRGB(190, 190, 196)
			bLbl.Font = Enum.Font.GothamBold
			bLbl.TextSize = 12
			bLbl.TextXAlignment = Enum.TextXAlignment.Left
			addBigFn(bLbl, 20)
		end
	end

	function target:Button(txt, cb, delayCfg)
		local labelStr = tostring(txt or "Button")
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local function fireBtn()
			if not target:IsActive() then return end
			if type(cb) == "function" then task.spawn(cb) end
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 1, 0)
		b.BackgroundColor3 = SMALL_GRAY
		b.BorderSizePixel = 0
		b.Text = labelStr
		b.TextColor3 = Color3.fromRGB(220, 220, 224)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 3)
		b.MouseButton1Click:Connect(fireBtn)

		attachSettingBox(row, b, labelStr, defD, onD)
		addSmallFn(row, 24)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundTransparency = 1

			local bb = Instance.new("TextButton")
			bb.Size = UDim2.new(1, 0, 1, 0)
			bb.BackgroundColor3 = SMALL_GRAY
			bb.BorderSizePixel = 0
			bb.Text = labelStr
			bb.TextColor3 = Color3.fromRGB(225, 225, 230)
			bb.Font = Enum.Font.GothamBold
			bb.TextSize = 12
			bb.Parent = bRow
			Instance.new("UICorner", bb).CornerRadius = UDim.new(0, 4)
			bb.MouseButton1Click:Connect(fireBtn)

			attachBigDelayBox(bRow, bb, labelStr, defD, onD)
			addBigFn(bRow, 28)
		end
	end

	function target:Box(ph, def, cb, delayCfg)
		local phStr = tostring(ph or "TextBox")
		local curVal = tostring(def or "")
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 1, 0)
		box.BackgroundColor3 = SMALL_GRAY
		box.BorderSizePixel = 0
		box.Text = curVal
		box.PlaceholderText = phStr
		box.PlaceholderColor3 = Color3.fromRGB(165, 165, 172)
		box.TextColor3 = Color3.fromRGB(225, 225, 230)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.ClearTextOnFocus = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)

		local bBox
		box.FocusLost:Connect(function()
			if not target:IsActive() then return end
			curVal = box.Text
			if bBox then bBox.Text = curVal end
			if type(cb) == "function" then cb(curVal) end
		end)

		attachSettingBox(row, box, phStr, defD, onD)
		addSmallFn(row, 24)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundTransparency = 1

			bBox = Instance.new("TextBox")
			bBox.Size = UDim2.new(1, 0, 1, 0)
			bBox.BackgroundColor3 = SMALL_GRAY
			bBox.BorderSizePixel = 0
			bBox.Text = curVal
			bBox.PlaceholderText = phStr
			bBox.PlaceholderColor3 = Color3.fromRGB(165, 165, 172)
			bBox.TextColor3 = Color3.fromRGB(225, 225, 230)
			bBox.Font = Enum.Font.GothamBold
			bBox.TextSize = 12
			bBox.ClearTextOnFocus = false
			bBox.Parent = bRow
			Instance.new("UICorner", bBox).CornerRadius = UDim.new(0, 4)

			bBox.FocusLost:Connect(function()
				if not target:IsActive() then return end
				curVal = bBox.Text
				box.Text = curVal
				if type(cb) == "function" then cb(curVal) end
			end)

			attachBigDelayBox(bRow, bBox, phStr, defD, onD)
			addBigFn(bRow, 28)
		end
	end

	function target:BoxToggle(ph, defText, onToggle, onText, defState, delayCfg)
		local phStr = tostring(ph or "...")
		local initText = tostring(defText or "")
		local s = defState and true or false
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local box, pill, knob
		local bBox, bPill, bKnob

		local function syncVisuals()
			if pill and knob then
				pill.BackgroundColor3 = s and SMALL_TOGGLE_TRACK_ON or SMALL_TOGGLE_TRACK
				knob.BackgroundColor3 = s and SMALL_TOGGLE_KNOB_ON or SMALL_TOGGLE_KNOB_OFF
				knob.Position = s and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
			end
			if bPill and bKnob then
				bPill.BackgroundColor3 = s and SMALL_TOGGLE_TRACK_ON or SMALL_TOGGLE_TRACK
				bKnob.BackgroundColor3 = s and SMALL_TOGGLE_KNOB_ON or SMALL_TOGGLE_KNOB_OFF
				bKnob.Position = s and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
			end
		end

		local function setState(newState, fireCb)
			s = newState and true or false
			syncVisuals()
			local curTxt = (box and box.Text) or (bBox and bBox.Text) or initText
			if fireCb and target:IsActive() and type(onToggle) == "function" then
				task.spawn(function() onToggle(s, curTxt) end)
			end
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundColor3 = SMALL_GRAY
		normal.BorderSizePixel = 0
		normal.Parent = row
		Instance.new("UICorner", normal).CornerRadius = UDim.new(0, 3)

		box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -46, 1, 0)
		box.Position = UDim2.new(0, 7, 0, 0)
		box.BackgroundTransparency = 1
		box.Text = initText
		box.PlaceholderText = phStr
		box.PlaceholderColor3 = Color3.fromRGB(165, 165, 172)
		box.TextColor3 = Color3.fromRGB(225, 225, 230)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.ClearTextOnFocus = false
		box.Parent = normal

		pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 34, 0, 16)
		pill.Position = UDim2.new(1, -38, 0.5, -8)
		pill.BackgroundColor3 = SMALL_TOGGLE_TRACK
		pill.BorderSizePixel = 0
		pill.Text = ""
		pill.Parent = normal
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		box.FocusLost:Connect(function()
			if not target:IsActive() then return end
			if bBox then bBox.Text = box.Text end
			if type(onText) == "function" then onText(box.Text, s) end
		end)

		pill.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			setState(not s, true)
		end)

		attachSettingBox(row, normal, phStr, defD, onD)
		addSmallFn(row, 24)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundTransparency = 1

			local bNormal = Instance.new("Frame")
			bNormal.Size = UDim2.new(1, 0, 1, 0)
			bNormal.BackgroundColor3 = SMALL_GRAY
			bNormal.BorderSizePixel = 0
			bNormal.Parent = bRow
			Instance.new("UICorner", bNormal).CornerRadius = UDim.new(0, 4)

			bBox = Instance.new("TextBox")
			bBox.Size = UDim2.new(1, -56, 1, 0)
			bBox.Position = UDim2.new(0, 10, 0, 0)
			bBox.BackgroundTransparency = 1
			bBox.Text = initText
			bBox.PlaceholderText = phStr
			bBox.PlaceholderColor3 = Color3.fromRGB(165, 165, 172)
			bBox.TextColor3 = Color3.fromRGB(225, 225, 230)
			bBox.Font = Enum.Font.GothamBold
			bBox.TextSize = 12
			bBox.TextXAlignment = Enum.TextXAlignment.Left
			bBox.ClearTextOnFocus = false
			bBox.Parent = bNormal

			bPill = Instance.new("TextButton")
			bPill.Size = UDim2.new(0, 38, 0, 18)
			bPill.Position = UDim2.new(1, -46, 0.5, -9)
			bPill.BackgroundColor3 = SMALL_TOGGLE_TRACK
			bPill.BorderSizePixel = 0
			bPill.Text = ""
			bPill.Parent = bNormal
			Instance.new("UICorner", bPill).CornerRadius = UDim.new(1, 0)

			bKnob = Instance.new("Frame")
			bKnob.Size = UDim2.new(0, 14, 0, 14)
			bKnob.BorderSizePixel = 0
			bKnob.Parent = bPill
			Instance.new("UICorner", bKnob).CornerRadius = UDim.new(1, 0)

			bBox.FocusLost:Connect(function()
				if not target:IsActive() then return end
				box.Text = bBox.Text
				if type(onText) == "function" then onText(bBox.Text, s) end
			end)

			bPill.MouseButton1Click:Connect(function()
				if not target:IsActive() then return end
				setState(not s, true)
			end)

			attachBigDelayBox(bRow, bNormal, phStr, defD, onD)
			addBigFn(bRow, 28)
		end

		setState(s, false)
		target:OnReset(function() setState(defState and true or false, true) end)
		return box
	end

	function target:Toggle(txt, cb, def, delayCfg)
		local labelStr = tostring(txt or "Toggle")
		local s = def and true or false
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local pill, knob
		local bPill, bKnob

		local function syncVisuals()
			if pill and knob then
				pill.BackgroundColor3 = s and SMALL_TOGGLE_TRACK_ON or SMALL_TOGGLE_TRACK
				knob.BackgroundColor3 = s and SMALL_TOGGLE_KNOB_ON or SMALL_TOGGLE_KNOB_OFF
				knob.Position = s and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
			end
			if bPill and bKnob then
				bPill.BackgroundColor3 = s and SMALL_TOGGLE_TRACK_ON or SMALL_TOGGLE_TRACK
				bKnob.BackgroundColor3 = s and SMALL_TOGGLE_KNOB_ON or SMALL_TOGGLE_KNOB_OFF
				bKnob.Position = s and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
			end
		end

		local function setState(newState, fireCb)
			s = newState and true or false
			syncVisuals()
			if fireCb and target:IsActive() and type(cb) == "function" then
				task.spawn(function() cb(s) end)
			end
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -46, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelStr
		lbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 36, 0, 18)
		pill.Position = UDim2.new(1, -36, 0.5, -9)
		pill.BackgroundColor3 = SMALL_TOGGLE_TRACK
		pill.BorderSizePixel = 0
		pill.Text = ""
		pill.Parent = normal
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		pill.MouseButton1Click:Connect(function()
			if not target:IsActive() then return end
			setState(not s, true)
		end)

		attachSettingBox(row, normal, labelStr, defD, onD)
		addSmallFn(row, 22)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
			bRow.BorderSizePixel = 0
			Instance.new("UICorner", bRow).CornerRadius = UDim.new(0, 4)

			local bNormal = Instance.new("Frame")
			bNormal.Size = UDim2.new(1, 0, 1, 0)
			bNormal.BackgroundTransparency = 1
			bNormal.Parent = bRow

			local bLbl = Instance.new("TextLabel")
			bLbl.Size = UDim2.new(1, -56, 1, 0)
			bLbl.Position = UDim2.new(0, 10, 0, 0)
			bLbl.BackgroundTransparency = 1
			bLbl.Text = labelStr
			bLbl.TextColor3 = Color3.fromRGB(225, 225, 230)
			bLbl.Font = Enum.Font.GothamBold
			bLbl.TextSize = 12
			bLbl.TextXAlignment = Enum.TextXAlignment.Left
			bLbl.Parent = bNormal

			bPill = Instance.new("TextButton")
			bPill.Size = UDim2.new(0, 38, 0, 18)
			bPill.Position = UDim2.new(1, -48, 0.5, -9)
			bPill.BackgroundColor3 = SMALL_TOGGLE_TRACK
			bPill.BorderSizePixel = 0
			bPill.Text = ""
			bPill.Parent = bNormal
			Instance.new("UICorner", bPill).CornerRadius = UDim.new(1, 0)

			bKnob = Instance.new("Frame")
			bKnob.Size = UDim2.new(0, 14, 0, 14)
			bKnob.BorderSizePixel = 0
			bKnob.Parent = bPill
			Instance.new("UICorner", bKnob).CornerRadius = UDim.new(1, 0)

			bPill.MouseButton1Click:Connect(function()
				if not target:IsActive() then return end
				setState(not s, true)
			end)

			attachBigDelayBox(bRow, bNormal, labelStr, defD, onD)
			addBigFn(bRow, 28)
		end

		setState(s, false)
		target:OnReset(function() setState(def and true or false, true) end)
	end

	function target:Dropdown(items, cb, def, delayCfg)
		local list = (type(items) == "table") and items or {}
		local startIdx = 1
		if def ~= nil and #list > 0 then
			local found = table.find(list, def)
			if found then startIdx = found end
		end
		local idx = startIdx
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local btn, bBtn

		local function stepDrop()
			if not target:IsActive() or #list == 0 then return end
			idx = (idx % #list) + 1
			local curTxt = tostring(list[idx])
			if btn then btn.Text = curTxt end
			if bBtn then bBtn.Text = curTxt end
			if type(cb) == "function" then
				task.spawn(function() cb(list[idx]) end)
			end
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.BackgroundColor3 = SMALL_GRAY
		btn.BorderSizePixel = 0
		btn.Text = tostring(list[idx] or "")
		btn.TextColor3 = Color3.fromRGB(220, 220, 224)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.Parent = row
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 3)

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.new(0, 18, 1, 0)
		arrow.Position = UDim2.new(1, -18, 0, 0)
		arrow.BackgroundTransparency = 1
		arrow.Text = ">"
		arrow.TextColor3 = Color3.fromRGB(215, 215, 220)
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 12
		arrow.Parent = btn

		btn.MouseButton1Click:Connect(stepDrop)
		attachSettingBox(row, btn, tostring(list[idx] or "Drop"), defD, onD)
		addSmallFn(row, 24)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundTransparency = 1

			bBtn = Instance.new("TextButton")
			bBtn.Size = UDim2.new(1, 0, 1, 0)
			bBtn.BackgroundColor3 = SMALL_GRAY
			bBtn.BorderSizePixel = 0
			bBtn.Text = tostring(list[idx] or "")
			bBtn.TextColor3 = Color3.fromRGB(225, 225, 230)
			bBtn.Font = Enum.Font.GothamBold
			bBtn.TextSize = 12
			bBtn.Parent = bRow
			Instance.new("UICorner", bBtn).CornerRadius = UDim.new(0, 4)

			local bArrow = Instance.new("TextLabel")
			bArrow.Size = UDim2.new(0, 22, 1, 0)
			bArrow.Position = UDim2.new(1, -22, 0, 0)
			bArrow.BackgroundTransparency = 1
			bArrow.Text = ">"
			bArrow.TextColor3 = Color3.fromRGB(215, 215, 220)
			bArrow.Font = Enum.Font.GothamBold
			bArrow.TextSize = 13
			bArrow.Parent = bBtn

			bBtn.MouseButton1Click:Connect(stepDrop)
			attachBigDelayBox(bRow, bBtn, tostring(list[idx] or "Drop"), defD, onD)
			addBigFn(bRow, 28)
		end

		target:OnReset(function()
			idx = startIdx
			local curTxt = tostring(list[idx] or "")
			if btn then btn.Text = curTxt end
			if bBtn then bBtn.Text = curTxt end
		end)
	end

	function target:Slider(txt, minV, maxV, def, cb, delayCfg)
		local labelStr = tostring(txt or "Slider")
		local lo = tonumber(minV) or 0
		local hi = tonumber(maxV) or 100
		local startVal = math.clamp(tonumber(def) or lo, lo, hi)
		local val = startVal
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.1
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local fill, valLbl
		local bFill, bValLbl

		local function setVal(v, fireCb)
			val = math.clamp(math.round(tonumber(v) or lo), lo, hi)
			local span = math.max(1, hi - lo)
			local pct = (val - lo) / span
			if fill then fill.Size = UDim2.new(pct, 0, 1, 0) end
			if valLbl then valLbl.Text = tostring(val) end
			if bFill then bFill.Size = UDim2.new(pct, 0, 1, 0) end
			if bValLbl then bValLbl.Text = tostring(val) end
			if fireCb and target:IsActive() and type(cb) == "function" then
				task.spawn(function() cb(val) end)
			end
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -36, 0, 16)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelStr
		lbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		valLbl = Instance.new("TextLabel")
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
		track.BackgroundColor3 = SMALL_GRAY
		track.BorderSizePixel = 0
		track.Text = ""
		track.Parent = normal

		fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = Color3.fromRGB(235, 235, 238)
		fill.BorderSizePixel = 0
		fill.Parent = track

		local drag = false
		track.MouseButton1Down:Connect(function() if target:IsActive() then drag = true end end)
		uis.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
		end)
		uis.InputChanged:Connect(function(inp)
			if drag and target:IsActive() and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
				setVal(lo + (hi - lo) * pct, true)
			end
		end)

		attachSettingBox(row, normal, labelStr, defD, onD)
		addSmallFn(row, 26)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
			bRow.BorderSizePixel = 0
			Instance.new("UICorner", bRow).CornerRadius = UDim.new(0, 4)

			local bNormal = Instance.new("Frame")
			bNormal.Size = UDim2.new(1, 0, 1, 0)
			bNormal.BackgroundTransparency = 1
			bNormal.Parent = bRow

			local bLbl = Instance.new("TextLabel")
			bLbl.Size = UDim2.new(1, -50, 0, 18)
			bLbl.Position = UDim2.new(0, 10, 0, 3)
			bLbl.BackgroundTransparency = 1
			bLbl.Text = labelStr
			bLbl.TextColor3 = Color3.fromRGB(225, 225, 230)
			bLbl.Font = Enum.Font.GothamBold
			bLbl.TextSize = 12
			bLbl.TextXAlignment = Enum.TextXAlignment.Left
			bLbl.Parent = bNormal

			bValLbl = Instance.new("TextLabel")
			bValLbl.Size = UDim2.new(0, 40, 0, 18)
			bValLbl.Position = UDim2.new(1, -50, 0, 3)
			bValLbl.BackgroundTransparency = 1
			bValLbl.TextColor3 = Color3.fromRGB(225, 225, 230)
			bValLbl.Font = Enum.Font.GothamBold
			bValLbl.TextSize = 12
			bValLbl.TextXAlignment = Enum.TextXAlignment.Right
			bValLbl.Parent = bNormal

			local bTrack = Instance.new("TextButton")
			bTrack.Size = UDim2.new(1, -20, 0, 4)
			bTrack.Position = UDim2.new(0, 10, 0, 24)
			bTrack.BackgroundColor3 = SMALL_GRAY
			bTrack.BorderSizePixel = 0
			bTrack.Text = ""
			bTrack.Parent = bNormal

			bFill = Instance.new("Frame")
			bFill.Size = UDim2.new(0, 0, 1, 0)
			bFill.BackgroundColor3 = Color3.fromRGB(235, 235, 238)
			bFill.BorderSizePixel = 0
			bFill.Parent = bTrack

			local bDrag = false
			bTrack.MouseButton1Down:Connect(function() if target:IsActive() then bDrag = true end end)
			uis.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then bDrag = false end
			end)
			uis.InputChanged:Connect(function(inp)
				if bDrag and target:IsActive() and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
					local pct = math.clamp((inp.Position.X - bTrack.AbsolutePosition.X) / math.max(1, bTrack.AbsoluteSize.X), 0, 1)
					setVal(lo + (hi - lo) * pct, true)
				end
			end)

			attachBigDelayBox(bRow, bNormal, labelStr, defD, onD)
			addBigFn(bRow, 34)
		end

		setVal(val, false)
		target:OnReset(function() drag = false setVal(startVal, true) end)
	end

	function target:Picker(txt, def, cb, delayCfg)
		local labelStr = tostring(txt or "Picker")
		local palette = {
			Color3.fromRGB(255, 255, 255), Color3.fromRGB(235, 70, 70), Color3.fromRGB(70, 195, 115),
			Color3.fromRGB(75, 145, 255), Color3.fromRGB(245, 195, 65), Color3.fromRGB(185, 95, 245)
		}
		local idx, startCol = 1, def or palette[1]
		local curCol = startCol
		local defD = (type(delayCfg) == "table" and delayCfg.default) or 0.5
		local onD = type(delayCfg) == "table" and delayCfg.onChange or nil

		local box, bBox

		local function stepCol()
			if not target:IsActive() then return end
			idx = (idx % #palette) + 1
			curCol = palette[idx]
			if box then box.BackgroundColor3 = curCol end
			if bBox then bBox.BackgroundColor3 = curCol end
			if type(cb) == "function" then
				task.spawn(function() cb(curCol) end)
			end
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1

		local normal = Instance.new("Frame")
		normal.Size = UDim2.new(1, 0, 1, 0)
		normal.BackgroundTransparency = 1
		normal.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -28, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelStr
		lbl.TextColor3 = Color3.fromRGB(220, 220, 224)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = normal

		box = Instance.new("TextButton")
		box.Size = UDim2.new(0, 20, 0, 14)
		box.Position = UDim2.new(1, -20, 0.5, -7)
		box.BackgroundColor3 = curCol
		box.BorderSizePixel = 0
		box.Text = ""
		box.Parent = normal
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 2)
		box.MouseButton1Click:Connect(stepCol)

		attachSettingBox(row, normal, labelStr, defD, onD)
		addSmallFn(row, 20)

		if addBigFn then
			local bRow = Instance.new("Frame")
			bRow.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
			bRow.BorderSizePixel = 0
			Instance.new("UICorner", bRow).CornerRadius = UDim.new(0, 4)

			local bNormal = Instance.new("Frame")
			bNormal.Size = UDim2.new(1, 0, 1, 0)
			bNormal.BackgroundTransparency = 1
			bNormal.Parent = bRow

			local bLbl = Instance.new("TextLabel")
			bLbl.Size = UDim2.new(1, -36, 1, 0)
			bLbl.Position = UDim2.new(0, 10, 0, 0)
			bLbl.BackgroundTransparency = 1
			bLbl.Text = labelStr
			bLbl.TextColor3 = Color3.fromRGB(225, 225, 230)
			bLbl.Font = Enum.Font.GothamBold
			bLbl.TextSize = 12
			bLbl.TextXAlignment = Enum.TextXAlignment.Left
			bLbl.Parent = bNormal

			bBox = Instance.new("TextButton")
			bBox.Size = UDim2.new(0, 24, 0, 16)
			bBox.Position = UDim2.new(1, -34, 0.5, -8)
			bBox.BackgroundColor3 = curCol
			bBox.BorderSizePixel = 0
			bBox.Text = ""
			bBox.Parent = bNormal
			Instance.new("UICorner", bBox).CornerRadius = UDim.new(0, 3)
			bBox.MouseButton1Click:Connect(stepCol)

			attachBigDelayBox(bRow, bNormal, labelStr, defD, onD)
			addBigFn(bRow, 28)
		end

		target:OnReset(function()
			idx = 1
			curCol = startCol
			if box then box.BackgroundColor3 = curCol end
			if bBox then bBox.BackgroundColor3 = curCol end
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

local api = buildContainerApi(
	function(obj, h)
		obj.Size = UDim2.new(1, 0, 0, h)
		obj.Parent = c
		table.insert(rootBlocks, { type = "item", obj = obj, h = h })
		relayout()
	end,
	function(bObj, bH)
		bObj.Size = UDim2.new(1, 0, 0, bH)
		bObj.Parent = bPageHost
		table.insert(bigRootItems, bObj)
	end
)

function api:Tab(name, defaultOpen)
	local tabName = tostring(name or "Tab")
	local headerH = 22

	-- Small Tab (dunkelgrau auf schwarzem GUI)
	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, headerH)
	header.BackgroundColor3 = Color3.fromRGB(36, 36, 39)
	header.BorderSizePixel = 0
	header.Text = ""
	header.AutoButtonColor = false
	header.Parent = c
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 3)

	local tabLbl = Instance.new("TextLabel")
	tabLbl.Size = UDim2.new(1, -24, 1, 0)
	tabLbl.Position = UDim2.new(0, 7, 0, 0)
	tabLbl.BackgroundTransparency = 1
	tabLbl.Text = tabName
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

	-- Big Tab
	local bTabBtn = Instance.new("TextButton")
	bTabBtn.Size = UDim2.new(1, 0, 0, 28)
	bTabBtn.BackgroundColor3 = Color3.fromRGB(34, 34, 37)
	bTabBtn.BorderSizePixel = 0
	bTabBtn.Text = tabName
	bTabBtn.TextColor3 = Color3.fromRGB(175, 175, 182)
	bTabBtn.Font = Enum.Font.GothamBold
	bTabBtn.TextSize = 12
	bTabBtn.AutoButtonColor = false
	bTabBtn.Parent = bSide
	Instance.new("UICorner", bTabBtn).CornerRadius = UDim.new(0, 4)

	local bScroll = Instance.new("ScrollingFrame")
	bScroll.Size = UDim2.new(1, 0, 1, 0)
	bScroll.BackgroundTransparency = 1
	bScroll.ScrollBarThickness = 3
	bScroll.Visible = false
	bScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	bScroll.Parent = bPageHost

	local bList = Instance.new("UIListLayout")
	bList.Padding = UDim.new(0, 6)
	bList.Parent = bScroll

	local bPad = Instance.new("UIPadding")
	bPad.PaddingTop = UDim.new(0, 2)
	bPad.PaddingBottom = UDim.new(0, 6)
	bPad.PaddingLeft = UDim.new(0, 2)
	bPad.PaddingRight = UDim.new(0, 6)
	bPad.Parent = bScroll

	bList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		bScroll.CanvasSize = UDim2.new(0, 0, 0, bList.AbsoluteContentSize.Y + 12)
	end)

	local bigTabEntry = { btn = bTabBtn, scroll = bScroll }
	table.insert(bigTabs, bigTabEntry)
	bTabBtn.MouseButton1Click:Connect(function()
		selectBigTab(bigTabEntry)
	end)

	if defaultOpen or #bigTabs == 1 then
		selectBigTab(bigTabEntry)
	end

	relayout()

	return buildContainerApi(
		function(obj, h)
			obj.Size = UDim2.new(1, 0, 0, h)
			obj.Parent = body
			table.insert(block.children, { obj = obj, h = h })
			relayout()
		end,
		function(bObj, bH)
			bObj.Size = UDim2.new(1, 0, 0, bH)
			bObj.Parent = bScroll
		end
	)
end

applyUiMode(currentMode)

return api
