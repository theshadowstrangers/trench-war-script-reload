local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Состояние функций
local auraActive = false
local auraThread = nil
local goldenAuraActive = false
local goldenAuraThread = nil
local spamDestructActive = false
local lastDestructFired = 0

local settingsRadius = 30
local settingsSpeed = 0.7
local goldenSlapEnabled = false

local speedValue = 20
local speedEnforced = false

-- Создание GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SlapBattlesLMAO"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local C = {
	BgMain = Color3.fromRGB(16, 16, 22),
	BgTop = Color3.fromRGB(24, 24, 34),
	BgLeft = Color3.fromRGB(19, 19, 27),
	BgRight = Color3.fromRGB(22, 22, 31),
	BgCard = Color3.fromRGB(28, 28, 40),
	BgBtn = Color3.fromRGB(36, 36, 50),
	Stroke = Color3.fromRGB(48, 48, 66),
	Gold = Color3.fromRGB(255, 215, 0),
	Text = Color3.fromRGB(240, 240, 248),
	TextMuted = Color3.fromRGB(155, 155, 175),
	On = Color3.fromRGB(55, 195, 105),
	Off = Color3.fromRGB(185, 52, 65),
	TabActive = Color3.fromRGB(52, 48, 86),
	Blue = Color3.fromRGB(58, 128, 215),
}

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = C.BgMain
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -170)
MainFrame.Size = UDim2.new(0, 380, 0, 340)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = C.Stroke
MainStroke.Thickness = 1.4

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.BackgroundColor3 = C.BgTop
TitleBar.BorderSizePixel = 0
TitleBar.Size = UDim2.new(1, 0, 0, 34)
TitleBar.ZIndex = 2

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Parent = TitleBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.Size = UDim2.new(1, -76, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Slap-Battles LMAO"
TitleLabel.TextColor3 = C.Gold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 3

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Parent = TitleBar
MinimizeButton.BackgroundColor3 = C.BgBtn
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Position = UDim2.new(1, -60, 0, 5)
MinimizeButton.Size = UDim2.new(0, 24, 0, 24)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Text = "<"
MinimizeButton.TextColor3 = C.Text
MinimizeButton.TextSize = 14
MinimizeButton.AutoButtonColor = false
MinimizeButton.ZIndex = 3
Instance.new("UICorner", MinimizeButton).CornerRadius = UDim.new(0, 5)

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Parent = TitleBar
CloseButton.BackgroundColor3 = C.Off
CloseButton.BorderSizePixel = 0
CloseButton.Position = UDim2.new(1, -30, 0, 5)
CloseButton.Size = UDim2.new(0, 24, 0, 24)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "×"
CloseButton.TextColor3 = C.Text
CloseButton.TextSize = 15
CloseButton.AutoButtonColor = false
CloseButton.ZIndex = 3
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 5)

local LeftPanel = Instance.new("Frame")
LeftPanel.Name = "LeftPanel"
LeftPanel.Parent = MainFrame
LeftPanel.BackgroundColor3 = C.BgLeft
LeftPanel.BorderSizePixel = 0
LeftPanel.Position = UDim2.new(0, 0, 0, 34)
LeftPanel.Size = UDim2.new(0, 92, 1, -34)

local RightPanel = Instance.new("Frame")
RightPanel.Name = "RightPanel"
RightPanel.Parent = MainFrame
RightPanel.BackgroundColor3 = C.BgRight
RightPanel.BorderSizePixel = 0
RightPanel.Position = UDim2.new(0, 98, 0, 40)
RightPanel.Size = UDim2.new(1, -104, 1, -46)
Instance.new("UICorner", RightPanel).CornerRadius = UDim.new(0, 8)

local RightStroke = Instance.new("UIStroke", RightPanel)
RightStroke.Color = C.Stroke
RightStroke.Thickness = 1

local LeftButtonContainer = Instance.new("Frame")
LeftButtonContainer.Name = "LeftButtonContainer"
LeftButtonContainer.Parent = LeftPanel
LeftButtonContainer.BackgroundTransparency = 1
LeftButtonContainer.Position = UDim2.new(0, 6, 0, 6)
LeftButtonContainer.Size = UDim2.new(1, -12, 1, -12)

local LeftButtonList = Instance.new("UIListLayout")
LeftButtonList.Name = "LeftButtonList"
LeftButtonList.Parent = LeftButtonContainer
LeftButtonList.Padding = UDim.new(0, 5)
LeftButtonList.SortOrder = Enum.SortOrder.LayoutOrder

local tabButtonsMap = {}
local tabContentsMap = {}

local function selectTab(tabName)
	for name, btn in pairs(tabButtonsMap) do
		local active = (name == tabName)
		btn.BackgroundColor3 = active and C.TabActive or C.BgBtn
		btn.TextColor3 = active and C.Gold or C.Text
	end
	for name, content in pairs(tabContentsMap) do
		content.Visible = (name == tabName)
	end
end

local function createTab(tabName, displayName)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.Text = displayName or tabName
	btn.TextColor3 = C.Text
	btn.BackgroundColor3 = C.BgBtn
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Parent = LeftButtonContainer
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local bStroke = Instance.new("UIStroke", btn)
	bStroke.Color = C.Stroke
	bStroke.Thickness = 1

	local content = Instance.new("ScrollingFrame")
	content.Size = UDim2.new(1, -12, 1, -12)
	content.Position = UDim2.new(0, 6, 0, 6)
	content.BackgroundTransparency = 1
	content.Visible = false
	content.ScrollBarThickness = 3
	content.CanvasSize = UDim2.new(0, 0, 0, 0)
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = RightPanel

	local layout = Instance.new("UIListLayout", content)
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	tabButtonsMap[tabName] = btn
	tabContentsMap[tabName] = content

	btn.MouseButton1Click:Connect(function()
		selectTab(tabName)
	end)

	return btn, content
end

local infoBtn, infoTab = createTab("Info", "Info")
local playerBtn, playerTab = createTab("Player", "Player")
local auraBtn, auraTab = createTab("Aura", "Aura")
local spamBtn, spamTab = createTab("Spam", "Spam")
local farmBtn, farmTab = createTab("Farm", "Farm")
local teleportBtn, teleportTab = createTab("Teleport", "Teleport")
local settingsBtn, settingsTab = createTab("Settings", "Settings")

selectTab("Info")

-- ==================== INFO TAB ====================
local infoCard = Instance.new("Frame")
infoCard.Size = UDim2.new(1, 0, 0, 175)
infoCard.BackgroundColor3 = C.BgCard
infoCard.BorderSizePixel = 0
infoCard.Parent = infoTab
Instance.new("UICorner", infoCard).CornerRadius = UDim.new(0, 7)

local infoCardStroke = Instance.new("UIStroke", infoCard)
infoCardStroke.Color = C.Stroke
infoCardStroke.Thickness = 1

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -16, 1, -14)
infoLabel.Position = UDim2.new(0, 8, 0, 7)
infoLabel.Text = "Loading info..."
infoLabel.TextColor3 = C.Text
infoLabel.TextSize = 13
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.BackgroundTransparency = 1
infoLabel.Parent = infoCard

-- ==================== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ПЕРЧАТОК И АУРЫ ====================
local function getGloveName()
	local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
	if not leaderstats then return nil end
	local glove = leaderstats:FindFirstChild("Glove")
	if not glove then return nil end
	return tostring(glove.Value)
end

local function findEventForGlove(gloveName)
	local event = nil
	local extraArg = nil

	if gloveName == "Extended" then
		event = ReplicatedStorage:FindFirstChild("b")
	elseif gloveName == "Golden" then
		event = ReplicatedStorage:FindFirstChild("GoldenHit")
		extraArg = true
	elseif gloveName == "MR" then
		event = ReplicatedStorage:FindFirstChild("MisterHit")
	elseif gloveName == "Za Hando" then
		event = ReplicatedStorage:FindFirstChild("zhramt")
	elseif gloveName == "Orbit" then
		event = ReplicatedStorage:FindFirstChild("Orbihit")
	else
		local eventNames = {
			gloveName .. "Hit",
			string.lower(gloveName) .. "hit",
			gloveName,
			string.lower(gloveName),
			string.upper(gloveName) .. "HIT",
			string.lower(gloveName) .. "Hit",
			gloveName .. "HIT",
			string.lower(gloveName) .. "HIT",
			"Hit" .. gloveName,
			"Hit" .. string.lower(gloveName),
			"HIT" .. gloveName,
			"HIT" .. string.lower(gloveName),
			"hit" .. gloveName,
			"hit" .. string.lower(gloveName),
			"H" .. gloveName,
			"H" .. string.lower(gloveName),
			"h" .. gloveName,
			"h" .. string.lower(gloveName),
		}
		for _, name in ipairs(eventNames) do
			local ev = ReplicatedStorage:FindFirstChild(name)
			if ev then
				event = ev
				break
			end
		end
	end

	if not event then
		event = ReplicatedStorage:FindFirstChild("GeneralHit")
	end

	return event, extraArg
end

local function hitTargetWithGlove(gloveName, event, extraArg, otherChar, otherHrp)
	if gloveName == "Extended" then
		pcall(function()
			event:FireServer(otherHrp)
		end)
	elseif gloveName == "Golden" then
		local rightArm = otherChar:FindFirstChild("Right Arm")
		if rightArm then
			pcall(function()
				event:FireServer(rightArm, extraArg)
			end)
		end
	elseif gloveName == "MR" then
		local leftLeg = otherChar:FindFirstChild("Left Leg")
		if leftLeg then
			pcall(function()
				event:FireServer(leftLeg)
			end)
		end
	elseif gloveName == "Za Hando" then
		pcall(function()
			event:FireServer(otherHrp)
		end)
	elseif gloveName == "Orbit" then
		pcall(function()
			event:FireServer(otherHrp)
		end)
	else
		local rightArm = otherChar:FindFirstChild("Right Arm")
		if rightArm then
			pcall(function()
				event:FireServer(rightArm)
			end)
		end
	end
end

-- ==================== AURA TAB ====================
local allHitButton = Instance.new("TextButton")
allHitButton.Size = UDim2.new(1, 0, 0, 38)
allHitButton.Text = "AllHit ×"
allHitButton.TextColor3 = C.Text
allHitButton.BackgroundColor3 = C.Off
allHitButton.Font = Enum.Font.GothamBold
allHitButton.TextSize = 14
allHitButton.BorderSizePixel = 0
allHitButton.AutoButtonColor = false
allHitButton.Parent = auraTab
Instance.new("UICorner", allHitButton).CornerRadius = UDim.new(0, 6)

local goldenHitButton = Instance.new("TextButton")
goldenHitButton.Size = UDim2.new(1, 0, 0, 38)
goldenHitButton.Text = "GoldenHit ×"
goldenHitButton.TextColor3 = C.Text
goldenHitButton.BackgroundColor3 = C.Off
goldenHitButton.Font = Enum.Font.GothamBold
goldenHitButton.TextSize = 14
goldenHitButton.BorderSizePixel = 0
goldenHitButton.AutoButtonColor = false
goldenHitButton.Parent = auraTab
Instance.new("UICorner", goldenHitButton).CornerRadius = UDim.new(0, 6)

local function setAllHitVisual(on)
	if on then
		allHitButton.Text = "AllHit √"
		allHitButton.BackgroundColor3 = C.On
		allHitButton.TextColor3 = Color3.fromRGB(10, 15, 12)
	else
		allHitButton.Text = "AllHit ×"
		allHitButton.BackgroundColor3 = C.Off
		allHitButton.TextColor3 = C.Text
	end
end

local function setGoldenHitVisual(on)
	if on then
		goldenHitButton.Text = "GoldenHit √"
		goldenHitButton.BackgroundColor3 = C.On
		goldenHitButton.TextColor3 = Color3.fromRGB(10, 15, 12)
	else
		goldenHitButton.Text = "GoldenHit ×"
		goldenHitButton.BackgroundColor3 = C.Off
		goldenHitButton.TextColor3 = C.Text
	end
end

local function stopAura()
	auraActive = false
	if auraThread then
		task.cancel(auraThread)
		auraThread = nil
	end
	setAllHitVisual(false)
end

local function stopGoldenAura()
	goldenAuraActive = false
	if goldenAuraThread then
		task.cancel(goldenAuraThread)
		goldenAuraThread = nil
	end
	setGoldenHitVisual(false)
end

local function startAura()
	stopAura()
	auraActive = true
	setAllHitVisual(true)

	auraThread = task.spawn(function()
		while auraActive do
			local gloveName = getGloveName()
			if gloveName and gloveName ~= "" then
				local event, extraArg = findEventForGlove(gloveName)
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if event and hrp then
					for _, player in ipairs(Players:GetPlayers()) do
						if player ~= LocalPlayer then
							local otherChar = player.Character
							local otherHrp = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
							if otherHrp then
								local dist = (hrp.Position - otherHrp.Position).Magnitude
								if dist <= settingsRadius then
									hitTargetWithGlove(gloveName, event, extraArg, otherChar, otherHrp)
								end
							end
						end
					end
				end
			end
			task.wait(settingsSpeed)
		end
	end)
end

local function startGoldenAura()
	stopGoldenAura()
	goldenAuraActive = true
	setGoldenHitVisual(true)

	goldenAuraThread = task.spawn(function()
		while goldenAuraActive do
			local currentGlove = getGloveName()
			if currentGlove ~= "Golden" then
				local lobby = workspace:FindFirstChild("Lobby")
				local goldenPad = lobby and lobby:FindFirstChild("Golden")
				local clickDetector = goldenPad and goldenPad:FindFirstChild("ClickDetector")
				if clickDetector and typeof(fireclickdetector) == "function" then
					pcall(fireclickdetector, clickDetector)
				end
				task.wait(0.25)
				continue
			end

			local event = ReplicatedStorage:FindFirstChild("GoldenHit")
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if event and hrp then
				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= LocalPlayer then
						local otherChar = player.Character
						local otherHrp = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
						if otherHrp then
							local dist = (hrp.Position - otherHrp.Position).Magnitude
							if dist <= settingsRadius then
								local rightArm = otherChar:FindFirstChild("Right Arm")
								if rightArm then
									pcall(function()
										event:FireServer(rightArm, true)
									end)
								end
							end
						end
					end
				end
			end

			task.wait(settingsSpeed)
		end
	end)
end

allHitButton.MouseButton1Click:Connect(function()
	if auraActive then
		stopAura()
	else
		startAura()
	end
end)

goldenHitButton.MouseButton1Click:Connect(function()
	if goldenAuraActive then
		stopGoldenAura()
	else
		startGoldenAura()
	end
end)

-- ==================== SPAM TAB (DESTRUCT) ====================
local spamDestructBtn = Instance.new("TextButton")
spamDestructBtn.Size = UDim2.new(1, 0, 0, 38)
spamDestructBtn.Text = "Spam-Destruct ×"
spamDestructBtn.TextColor3 = C.Text
spamDestructBtn.BackgroundColor3 = C.Off
spamDestructBtn.Font = Enum.Font.GothamBold
spamDestructBtn.TextSize = 14
spamDestructBtn.BorderSizePixel = 0
spamDestructBtn.AutoButtonColor = false
spamDestructBtn.Parent = spamTab
Instance.new("UICorner", spamDestructBtn).CornerRadius = UDim.new(0, 6)

local spamStatusLabel = Instance.new("TextLabel")
spamStatusLabel.Size = UDim2.new(1, 0, 0, 52)
spamStatusLabel.Text = "Target: *.Destruct.ClickDetector\nStatus: OFF | Fired: 0"
spamStatusLabel.TextColor3 = C.TextMuted
spamStatusLabel.TextSize = 12
spamStatusLabel.Font = Enum.Font.Gotham
spamStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
spamStatusLabel.TextYAlignment = Enum.TextYAlignment.Top
spamStatusLabel.BackgroundColor3 = C.BgCard
spamStatusLabel.Parent = spamTab
Instance.new("UICorner", spamStatusLabel).CornerRadius = UDim.new(0, 6)

local destructDetectors = {}
local knownDestructSet = {}

local function tryRegisterDestruct(inst)
	if inst and inst:IsA("ClickDetector") and inst.Name == "ClickDetector" then
		local parentObj = inst.Parent
		if parentObj and parentObj.Name == "Destruct" and not knownDestructSet[inst] then
			knownDestructSet[inst] = true
			destructDetectors[#destructDetectors + 1] = inst
		end
	end
end

for _, desc in ipairs(workspace:GetDescendants()) do
	tryRegisterDestruct(desc)
end

workspace.DescendantAdded:Connect(function(desc)
	tryRegisterDestruct(desc)
end)

local function fireAllDestructs()
	if typeof(fireclickdetector) ~= "function" then return 0 end
	local count = 0
	for i = #destructDetectors, 1, -1 do
		local cd = destructDetectors[i]
		if cd and cd.Parent and cd.Parent.Name == "Destruct" and cd:IsDescendantOf(workspace) then
			pcall(fireclickdetector, cd)
			count = count + 1
		else
			knownDestructSet[cd] = nil
			table.remove(destructDetectors, i)
		end
	end
	return count
end

spamDestructBtn.MouseButton1Click:Connect(function()
	spamDestructActive = not spamDestructActive
	if spamDestructActive then
		spamDestructBtn.Text = "Spam-Destruct √"
		spamDestructBtn.BackgroundColor3 = C.On
		spamDestructBtn.TextColor3 = Color3.fromRGB(10, 15, 12)
	else
		spamDestructBtn.Text = "Spam-Destruct ×"
		spamDestructBtn.BackgroundColor3 = C.Off
		spamDestructBtn.TextColor3 = C.Text
		lastDestructFired = 0
	end
end)

-- ==================== SETTINGS TAB ====================
local radiusInput = Instance.new("TextBox")
radiusInput.Size = UDim2.new(1, 0, 0, 26)
radiusInput.PlaceholderText = "30"
radiusInput.Text = "30"
radiusInput.BackgroundColor3 = C.BgCard
radiusInput.TextColor3 = C.Text
radiusInput.Font = Enum.Font.Gotham
radiusInput.TextSize = 13
radiusInput.Parent = settingsTab
Instance.new("UICorner", radiusInput).CornerRadius = UDim.new(0, 5)

local radiusBtn = Instance.new("TextButton")
radiusBtn.Size = UDim2.new(1, 0, 0, 32)
radiusBtn.Text = "Set Studs"
radiusBtn.TextColor3 = C.Text
radiusBtn.BackgroundColor3 = C.Blue
radiusBtn.Font = Enum.Font.GothamBold
radiusBtn.TextSize = 13
radiusBtn.BorderSizePixel = 0
radiusBtn.AutoButtonColor = false
radiusBtn.Parent = settingsTab
Instance.new("UICorner", radiusBtn).CornerRadius = UDim.new(0, 5)

radiusBtn.MouseButton1Click:Connect(function()
	local val = tonumber(radiusInput.Text)
	if val and val > 0 then
		settingsRadius = val
		radiusInput.Text = tostring(val)
	else
		radiusInput.Text = tostring(settingsRadius)
	end
end)

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(1, 0, 0, 26)
speedInput.PlaceholderText = "0.7"
speedInput.Text = "0.7"
speedInput.BackgroundColor3 = C.BgCard
speedInput.TextColor3 = C.Text
speedInput.Font = Enum.Font.Gotham
speedInput.TextSize = 13
speedInput.Parent = settingsTab
Instance.new("UICorner", speedInput).CornerRadius = UDim.new(0, 5)

local speedBtn = Instance.new("TextButton")
speedBtn.Size = UDim2.new(1, 0, 0, 32)
speedBtn.Text = "Set Time"
speedBtn.TextColor3 = C.Text
speedBtn.BackgroundColor3 = C.Blue
speedBtn.Font = Enum.Font.GothamBold
speedBtn.TextSize = 13
speedBtn.BorderSizePixel = 0
speedBtn.AutoButtonColor = false
speedBtn.Parent = settingsTab
Instance.new("UICorner", speedBtn).CornerRadius = UDim.new(0, 5)

speedBtn.MouseButton1Click:Connect(function()
	local val = tonumber(speedInput.Text)
	if val and val > 0 then
		settingsSpeed = val
		speedInput.Text = tostring(val)
		if auraActive then
			startAura()
		end
		if goldenAuraActive then
			startGoldenAura()
		end
	else
		speedInput.Text = tostring(settingsSpeed)
	end
end)

local goldenSlapBtn = Instance.new("TextButton")
goldenSlapBtn.Size = UDim2.new(1, 0, 0, 34)
goldenSlapBtn.Text = "GoldenSlap: false"
goldenSlapBtn.TextColor3 = C.Text
goldenSlapBtn.BackgroundColor3 = C.Off
goldenSlapBtn.Font = Enum.Font.GothamBold
goldenSlapBtn.TextSize = 13
goldenSlapBtn.BorderSizePixel = 0
goldenSlapBtn.AutoButtonColor = false
goldenSlapBtn.Parent = settingsTab
Instance.new("UICorner", goldenSlapBtn).CornerRadius = UDim.new(0, 5)

local function applyGoldenSlap(state)
	goldenSlapEnabled = state
	if goldenSlapEnabled then
		goldenSlapBtn.Text = "GoldenSlap: true"
		goldenSlapBtn.BackgroundColor3 = C.On
		goldenSlapBtn.TextColor3 = Color3.fromRGB(10, 15, 12)
	else
		goldenSlapBtn.Text = "GoldenSlap: false"
		goldenSlapBtn.BackgroundColor3 = C.Off
		goldenSlapBtn.TextColor3 = C.Text
	end
	pcall(function()
		local ev = ReplicatedStorage:FindFirstChild("Goldify")
		if ev and ev:IsA("RemoteEvent") then
			ev:FireServer(goldenSlapEnabled)
		end
	end)
end

goldenSlapBtn.MouseButton1Click:Connect(function()
	applyGoldenSlap(not goldenSlapEnabled)
end)

local clearSettingsBtn = Instance.new("TextButton")
clearSettingsBtn.Size = UDim2.new(1, 0, 0, 32)
clearSettingsBtn.Text = "Reset Settings"
clearSettingsBtn.TextColor3 = C.Text
clearSettingsBtn.BackgroundColor3 = C.Off
clearSettingsBtn.Font = Enum.Font.GothamBold
clearSettingsBtn.TextSize = 13
clearSettingsBtn.BorderSizePixel = 0
clearSettingsBtn.AutoButtonColor = false
clearSettingsBtn.Parent = settingsTab
Instance.new("UICorner", clearSettingsBtn).CornerRadius = UDim.new(0, 5)

clearSettingsBtn.MouseButton1Click:Connect(function()
	settingsRadius = 30
	settingsSpeed = 0.7
	radiusInput.Text = "30"
	speedInput.Text = "0.7"
	applyGoldenSlap(false)
	if auraActive then
		startAura()
	end
	if goldenAuraActive then
		startGoldenAura()
	end
end)

-- ==================== FARM TAB ====================
local farmOneBtn = Instance.new("TextButton")
farmOneBtn.Size = UDim2.new(1, 0, 0, 36)
farmOneBtn.Text = "one-slap-get"
farmOneBtn.TextColor3 = C.Text
farmOneBtn.BackgroundColor3 = C.BgBtn
farmOneBtn.Font = Enum.Font.GothamBold
farmOneBtn.TextSize = 14
farmOneBtn.BorderSizePixel = 0
farmOneBtn.AutoButtonColor = false
farmOneBtn.Parent = farmTab
Instance.new("UICorner", farmOneBtn).CornerRadius = UDim.new(0, 6)

local farmAutoActive = false
local farmAutoThread = nil

local farmAutoBtn = Instance.new("TextButton")
farmAutoBtn.Size = UDim2.new(1, 0, 0, 36)
farmAutoBtn.Text = "auto-farm-slap OFF"
farmAutoBtn.TextColor3 = C.Text
farmAutoBtn.BackgroundColor3 = C.Off
farmAutoBtn.Font = Enum.Font.GothamBold
farmAutoBtn.TextSize = 14
farmAutoBtn.BorderSizePixel = 0
farmAutoBtn.AutoButtonColor = false
farmAutoBtn.Parent = farmTab
Instance.new("UICorner", farmAutoBtn).CornerRadius = UDim.new(0, 6)

local function getSlapTouchInterests()
	local arena = workspace:FindFirstChild("Arena")
	if not arena then return {} end
	local island5 = arena:FindFirstChild("island5")
	if not island5 then return {} end
	local slapples = island5:FindFirstChild("Slapples")
	if not slapples then return {} end

	local results = {}
	for _, obj in ipairs(slapples:GetDescendants()) do
		if obj:IsA("BasePart") and obj:FindFirstChildOfClass("TouchTransmitter") then
			table.insert(results, obj)
		end
	end
	return results
end

local function slapAll()
	local rootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	local objects = getSlapTouchInterests()
	for _, obj in ipairs(objects) do
		pcall(function()
			firetouchinterest(rootPart, obj, 0)
			task.wait()
			firetouchinterest(rootPart, obj, 1)
		end)
	end
end

farmOneBtn.MouseButton1Click:Connect(function()
	slapAll()
	farmOneBtn.Text = "Done!"
	task.wait(1.5)
	farmOneBtn.Text = "one-slap-get"
end)

local function stopFarmAuto()
	farmAutoActive = false
	if farmAutoThread then
		task.cancel(farmAutoThread)
		farmAutoThread = nil
	end
end

local function startFarmAuto()
	stopFarmAuto()
	farmAutoActive = true
	farmAutoBtn.Text = "auto-farm-slap ON"
	farmAutoBtn.BackgroundColor3 = C.On
	farmAutoBtn.TextColor3 = Color3.fromRGB(10, 15, 12)

	farmAutoThread = task.spawn(function()
		while farmAutoActive do
			slapAll()
			task.wait(0.5)
		end
	end)
end

farmAutoBtn.MouseButton1Click:Connect(function()
	if farmAutoActive then
		stopFarmAuto()
		farmAutoBtn.Text = "auto-farm-slap OFF"
		farmAutoBtn.BackgroundColor3 = C.Off
		farmAutoBtn.TextColor3 = C.Text
	else
		startFarmAuto()
	end
end)

-- ==================== TELEPORT TAB ====================
local function createTPButton(parent, name, cframe)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.Text = name
	btn.TextColor3 = C.Text
	btn.BackgroundColor3 = C.Blue
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.MouseButton1Click:Connect(function()
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			char.HumanoidRootPart.CFrame = cframe
		end
	end)
	return btn
end

createTPButton(teleportTab, "Arena", CFrame.new(-1.45848584, -5.17286634, 5.90687323, 0.980471313, 7.10163306e-08, -0.196662202, -5.78279327e-08, 1, 7.28035303e-08, 0.196662202, -6.00091994e-08, 0.980471313))
createTPButton(teleportTab, "Island5", CFrame.new(-397.40271, 48.655201, -16.2150345, -0.889724016, 2.2067983e-08, -0.456498861, 3.52799461e-08, 1, -2.0419396e-08, 0.456498861, -3.42728832e-08, -0.889724016))
createTPButton(teleportTab, "Island4", CFrame.new(-201.053955, -5.2782979, -3.01133037, -0.952727675, 9.04268216e-09, 0.303825587, 2.55092356e-08, 1, 5.0228401e-08, -0.303825587, 5.5604346e-08, -0.952727675))
createTPButton(teleportTab, "Island3", CFrame.new(3.15288162, -5.06742907, 175.115463, -0.981112599, 5.88456173e-09, -0.193437561, 7.35458583e-09, 1, -6.88136881e-09, 0.193437561, -8.17405077e-09, -0.981112599))
createTPButton(teleportTab, "Island2", CFrame.new(-6.93693304, -5.14445829, -195.899261, 0.937894583, -1.26653568e-08, -0.346920341, 4.15567882e-08, 1, 7.58402621e-08, 0.346920341, -8.55470716e-08, 0.937894583))

-- ==================== PLAYER TAB ====================
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 20)
speedLabel.Text = "WalkSpeed Loop: OFF (20)"
speedLabel.TextColor3 = C.Text
speedLabel.TextSize = 13
speedLabel.Font = Enum.Font.GothamBold
speedLabel.BackgroundTransparency = 1
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = playerTab

local speedInputPlayer = Instance.new("TextBox")
speedInputPlayer.Size = UDim2.new(1, 0, 0, 26)
speedInputPlayer.PlaceholderText = "20"
speedInputPlayer.Text = "20"
speedInputPlayer.BackgroundColor3 = C.BgCard
speedInputPlayer.TextColor3 = C.Text
speedInputPlayer.Font = Enum.Font.Gotham
speedInputPlayer.TextSize = 13
speedInputPlayer.Parent = playerTab
Instance.new("UICorner", speedInputPlayer).CornerRadius = UDim.new(0, 5)

local setSpeedBtn = Instance.new("TextButton")
setSpeedBtn.Size = UDim2.new(1, 0, 0, 32)
setSpeedBtn.Text = "Set Speed"
setSpeedBtn.TextColor3 = C.Text
setSpeedBtn.BackgroundColor3 = C.Blue
setSpeedBtn.Font = Enum.Font.GothamBold
setSpeedBtn.TextSize = 13
setSpeedBtn.BorderSizePixel = 0
setSpeedBtn.AutoButtonColor = false
setSpeedBtn.Parent = playerTab
Instance.new("UICorner", setSpeedBtn).CornerRadius = UDim.new(0, 5)

setSpeedBtn.MouseButton1Click:Connect(function()
	local val = tonumber(speedInputPlayer.Text)
	if val and val > 0 then
		speedValue = val
		speedEnforced = true
		speedInputPlayer.Text = tostring(val)
		speedLabel.Text = "WalkSpeed Loop: ON (" .. tostring(speedValue) .. ")"
		local char = LocalPlayer.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.WalkSpeed ~= speedValue then
			humanoid.WalkSpeed = speedValue
		end
	else
		speedInputPlayer.Text = tostring(speedValue)
	end
end)

local invisiblePartActive = false
local invisiblePart = nil
local platformCFrame = CFrame.new(90.2251129, -17, -88.9260788, -0.384783238, 8.77443256e-08, 0.923006952, -8.72101413e-09, 1, -9.86991751e-08, -0.923006952, -4.60273455e-08, -0.384783238)

local invisiblePartBtn = Instance.new("TextButton")
invisiblePartBtn.Size = UDim2.new(1, 0, 0, 36)
invisiblePartBtn.Text = "invisible-part OFF"
invisiblePartBtn.TextColor3 = C.Text
invisiblePartBtn.BackgroundColor3 = C.Off
invisiblePartBtn.Font = Enum.Font.GothamBold
invisiblePartBtn.TextSize = 14
invisiblePartBtn.BorderSizePixel = 0
invisiblePartBtn.AutoButtonColor = false
invisiblePartBtn.Parent = playerTab
Instance.new("UICorner", invisiblePartBtn).CornerRadius = UDim.new(0, 6)

local function createPlatform()
	if invisiblePart then
		invisiblePart:Destroy()
		invisiblePart = nil
	end

	local char = LocalPlayer.Character
	if not char then return end

	local part = Instance.new("Part")
	part.Name = "InvisiblePlatform"
	part.Size = Vector3.new(1000, 0.5, 1000)
	part.CFrame = platformCFrame
	part.Anchored = true
	part.CanCollide = true
	part.Transparency = 0.7
	part.Color = Color3.fromRGB(100, 100, 100)
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = workspace

	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(100, 100, 100)
	highlight.FillTransparency = 0.3
	highlight.OutlineColor = Color3.fromRGB(100, 100, 100)
	highlight.OutlineTransparency = 0.5
	highlight.Parent = part

	invisiblePart = part
end

local function removePlatform()
	if invisiblePart then
		invisiblePart:Destroy()
		invisiblePart = nil
	end
end

invisiblePartBtn.MouseButton1Click:Connect(function()
	invisiblePartActive = not invisiblePartActive
	if invisiblePartActive then
		invisiblePartBtn.Text = "invisible-part ON"
		invisiblePartBtn.BackgroundColor3 = C.On
		invisiblePartBtn.TextColor3 = Color3.fromRGB(10, 15, 12)
		createPlatform()
	else
		invisiblePartBtn.Text = "invisible-part OFF"
		invisiblePartBtn.BackgroundColor3 = C.Off
		invisiblePartBtn.TextColor3 = C.Text
		removePlatform()
	end
end)

-- ==================== REALTIME LOOP ====================
RunService.Heartbeat:Connect(function()
	if not ScreenGui.Parent then return end

	-- Контроль скорости в реальном времени
	if speedEnforced then
		local char = LocalPlayer.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.WalkSpeed ~= speedValue then
			humanoid.WalkSpeed = speedValue
		end
	end

	-- Спам Destruct.ClickDetector
	if spamDestructActive then
		lastDestructFired = fireAllDestructs()
	end

	spamStatusLabel.Text = "Target: *.Destruct.ClickDetector\n"
		.. "Status: " .. (spamDestructActive and "ON" or "OFF")
		.. " | Fired: " .. tostring(lastDestructFired)
		.. " (Found: " .. tostring(#destructDetectors) .. ")"

	-- Обновление вкладки Info
	local gloveName = getGloveName() or "None"
	if gloveName == "" then
		gloveName = "None"
	end

	infoLabel.Text = "Glove: " .. gloveName .. "\n"
		.. "AllHit: " .. (auraActive and "ON" or "OFF") .. "\n"
		.. "GoldenHit: " .. (goldenAuraActive and "ON" or "OFF") .. "\n"
		.. "GoldenSlap: " .. tostring(goldenSlapEnabled) .. "\n"
		.. "WalkSpeed: " .. (speedEnforced and ("ON (" .. tostring(speedValue) .. ")") or "OFF") .. "\n"
		.. "Radius / Delay: " .. tostring(settingsRadius) .. "st / " .. tostring(settingsSpeed) .. "s\n"
		.. "Spam-Destruct: " .. (spamDestructActive and "ON" or "OFF")
end)

-- ==================== WINDOW CONTROLS ====================
local isMinimized = false
MinimizeButton.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		MainFrame:TweenSize(UDim2.new(0, 380, 0, 34), "Out", "Quad", 0.2, true)
		LeftPanel.Visible = false
		RightPanel.Visible = false
		MinimizeButton.Text = ">"
	else
		MainFrame:TweenSize(UDim2.new(0, 380, 0, 340), "Out", "Quad", 0.2, true)
		LeftPanel.Visible = true
		RightPanel.Visible = true
		MinimizeButton.Text = "<"
	end
end)

CloseButton.MouseButton1Click:Connect(function()
	stopAura()
	stopGoldenAura()
	stopFarmAuto()
	spamDestructActive = false
	speedEnforced = false
	removePlatform()
	ScreenGui:Destroy()
	collectgarbage()
end)
