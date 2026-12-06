local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local TargetEvent = ReplicatedStorage:WaitForChild("Knit", 10):WaitForChild("Knit", 10):WaitForChild("Services", 10):WaitForChild("DivergentFistService", 10):WaitForChild("RE", 10):WaitForChild("Activated", 10)

local GuiParent = CoreGui
pcall(function() if gethui then GuiParent = gethui() end end)

if GuiParent:FindFirstChild("ItadoriGui") then GuiParent.ItadoriGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ItadoriGui"
ScreenGui.Parent = GuiParent
ScreenGui.ResetOnSpawn = false

local Frame = Instance.new("Frame")
Frame.Parent = ScreenGui
Frame.Size = UDim2.new(0, 180, 0, 120)
Frame.Position = UDim2.new(0.5, -90, 0.5, -60)
Frame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
Frame.Active = true
Frame.Draggable = true
Frame.ClipsDescendants = true
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

local Title = Instance.new("TextLabel")
Title.Parent = Frame
Title.Size = UDim2.new(1, -50, 0, 24)
Title.Position = UDim2.new(0, 6, 0, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.Text = "itadori Gui"
Title.TextColor3 = Color3.fromRGB(230, 230, 240)
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left

local Min = Instance.new("TextButton")
Min.Parent = Frame
Min.Size = UDim2.new(0, 20, 0, 20)
Min.Position = UDim2.new(1, -46, 0, 2)
Min.Text = "-"
Min.Font = Enum.Font.GothamBold
Min.TextSize = 13
Min.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Min.TextColor3 = Color3.fromRGB(230, 230, 240)
Min.BorderSizePixel = 0
Min.AutoButtonColor = false
Instance.new("UICorner", Min).CornerRadius = UDim.new(0, 4)

local Close = Instance.new("TextButton")
Close.Parent = Frame
Close.Size = UDim2.new(0, 20, 0, 20)
Close.Position = UDim2.new(1, -24, 0, 2)
Close.Text = "×"
Close.Font = Enum.Font.GothamBold
Close.TextSize = 14
Close.BackgroundColor3 = Color3.fromRGB(145, 32, 42)
Close.TextColor3 = Color3.fromRGB(230, 230, 240)
Close.BorderSizePixel = 0
Close.AutoButtonColor = false
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 4)

local FlashBtn = Instance.new("TextButton")
FlashBtn.Parent = Frame
FlashBtn.Size = UDim2.new(1, -12, 0, 30)
FlashBtn.Position = UDim2.new(0, 6, 0, 30)
FlashBtn.Text = "BlackFlash ×"
FlashBtn.Font = Enum.Font.GothamBold
FlashBtn.TextSize = 12
FlashBtn.BackgroundColor3 = Color3.fromRGB(135, 35, 45)
FlashBtn.TextColor3 = Color3.fromRGB(230, 230, 240)
FlashBtn.BorderSizePixel = 0
FlashBtn.AutoButtonColor = false
Instance.new("UICorner", FlashBtn).CornerRadius = UDim.new(0, 5)

local DelayLabel = Instance.new("TextLabel")
DelayLabel.Parent = Frame
DelayLabel.Size = UDim2.new(1, -12, 0, 16)
DelayLabel.Position = UDim2.new(0, 6, 0, 66)
DelayLabel.BackgroundTransparency = 1
DelayLabel.Font = Enum.Font.GothamBold
DelayLabel.Text = "Delay: 0.40s"
DelayLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
DelayLabel.TextSize = 11
DelayLabel.TextXAlignment = Enum.TextXAlignment.Left

local Minus = Instance.new("TextButton")
Minus.Parent = Frame
Minus.Size = UDim2.new(0, 28, 0, 22)
Minus.Position = UDim2.new(0, 6, 0, 86)
Minus.Text = "-"
Minus.Font = Enum.Font.GothamBold
Minus.TextSize = 13
Minus.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Minus.TextColor3 = Color3.fromRGB(230, 230, 240)
Minus.BorderSizePixel = 0
Minus.AutoButtonColor = false
Instance.new("UICorner", Minus).CornerRadius = UDim.new(0, 4)

local Input = Instance.new("TextBox")
Input.Parent = Frame
Input.Size = UDim2.new(1, -80, 0, 22)
Input.Position = UDim2.new(0, 40, 0, 86)
Input.BackgroundColor3 = Color3.fromRGB(6, 6, 9)
Input.TextColor3 = Color3.fromRGB(110, 130, 255)
Input.Font = Enum.Font.GothamBold
Input.TextSize = 11
Input.Text = "0.40"
Input.ClearTextOnFocus = false
Input.BorderSizePixel = 0
Instance.new("UICorner", Input).CornerRadius = UDim.new(0, 4)

local Plus = Instance.new("TextButton")
Plus.Parent = Frame
Plus.Size = UDim2.new(0, 28, 0, 22)
Plus.Position = UDim2.new(1, -34, 0, 86)
Plus.Text = "+"
Plus.Font = Enum.Font.GothamBold
Plus.TextSize = 13
Plus.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Plus.TextColor3 = Color3.fromRGB(230, 230, 240)
Plus.BorderSizePixel = 0
Plus.AutoButtonColor = false
Instance.new("UICorner", Plus).CornerRadius = UDim.new(0, 4)

local autoFlash = false
local busy = false
local delay = 0.4

local function setContentVisible(v)
	FlashBtn.Visible = v
	DelayLabel.Visible = v
	Minus.Visible = v
	Input.Visible = v
	Plus.Visible = v
end

FlashBtn.MouseButton1Click:Connect(function()
	autoFlash = not autoFlash
	FlashBtn.Text = autoFlash and "BlackFlash √" or "BlackFlash ×"
	FlashBtn.BackgroundColor3 = autoFlash and Color3.fromRGB(35, 130, 75) or Color3.fromRGB(135, 35, 45)
end)

local function setDelay(v)
	v = tonumber(v)
	if not v then return end
	delay = math.clamp(math.floor(v * 100 + 0.5) / 100, 0, 5)
	DelayLabel.Text = string.format("Delay: %.2fs", delay)
	Input.Text = string.format("%.2f", delay)
end

Minus.MouseButton1Click:Connect(function() setDelay(delay - 0.05) end)
Plus.MouseButton1Click:Connect(function() setDelay(delay + 0.05) end)
Input.FocusLost:Connect(function()
	setDelay(tonumber((string.gsub(Input.Text, ",", "."))) or delay)
end)

local function findBtn()
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	if not pg then return nil end
	local ok, b = pcall(function() return pg.Main.Controls.Moveset["Divergent Fist"] end)
	if ok and b then return b end
	for _, d in ipairs(pg:GetDescendants()) do
		if d.Name == "Divergent Fist" and (d:IsA("GuiButton") or d:FindFirstChildWhichIsA("GuiButton", true)) then
			return d
		end
	end
end

local function resolveArg()
	local c = LP.Character
	if c then
		local m = c:FindFirstChild("Moveset")
		if m and m:FindFirstChild("Divergent Fist") then return m["Divergent Fist"] end
		if c:FindFirstChild("Divergent Fist") then return c["Divergent Fist"] end
	end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp and bp:FindFirstChild("Divergent Fist") then return bp["Divergent Fist"] end
	return "Divergent Fist"
end

local function clickBtn(o)
	if not o then return end
	local b = o:IsA("GuiButton") and o or o:FindFirstChildWhichIsA("GuiButton", true)
	if not b then return end
	if firesignal then
		pcall(firesignal, b.MouseButton1Click)
		pcall(firesignal, b.Activated)
	elseif getconnections then
		for _, s in ipairs({ "MouseButton1Click", "Activated" }) do
			local sig = b[s]
			if sig then
				for _, cn in ipairs(getconnections(sig)) do
					pcall(function() if cn.Function then cn.Function() end end)
				end
			end
		end
	end
end

local function run()
	if busy or not autoFlash then return end
	busy = true
	task.wait(delay)
	if autoFlash then
		local b = findBtn()
		local a = resolveArg()
		task.spawn(clickBtn, b)
		task.spawn(function()
			if TargetEvent and TargetEvent.Parent then
				pcall(function() TargetEvent:FireServer(a) end)
			end
		end)
	end
	task.wait(0.05)
	busy = false
end

if getrawmetatable then
	local ok, mt = pcall(getrawmetatable, game)
	if ok and mt and mt.__namecall then
		local old = mt.__namecall
		local sro = setreadonly or (make_writeable and function(t, r) if r then make_readonly(t) else make_writeable(t) end end)
		pcall(function()
			if sro then sro(mt, false) end
			mt.__namecall = newcclosure(function(self, ...)
				if autoFlash and not busy and getnamecallmethod() == "FireServer" then
					if TargetEvent and self == TargetEvent then
						task.spawn(run)
					end
				end
				return old(self, ...)
			end)
			if sro then sro(mt, true) end
		end)
	end
end

local minimized = false
Min.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		Frame:TweenSize(UDim2.new(0, 180, 0, 24), "Out", "Quad", 0.15, true)
		setContentVisible(false)
		Min.Text = "+"
	else
		Frame:TweenSize(UDim2.new(0, 180, 0, 120), "Out", "Quad", 0.15, true)
		setContentVisible(true)
		Min.Text = "-"
	end
end)

Close.MouseButton1Click:Connect(function()
	autoFlash = false
	ScreenGui:Destroy()
end)
