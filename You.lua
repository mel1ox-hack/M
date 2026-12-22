
-- MEL1OX COMBAT V1
-- Mobile + PC client

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Remote = ReplicatedStorage:WaitForChild("MEL1OX_Remote")

local aimEnabled = false
local espEnabled = true
local healthEnabled = true
local auraEnabled = false
local fov = 120
local attackRange = 15

local tapCount = 0
local lastTap = 0
local menuOpen = true

-- GUI

local gui = Instance.new("ScreenGui")
gui.Name = "MEL1OX_GUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(270, 390)
main.Position = UDim2.new(0.5, -135, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 145, 255)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 48)
title.BackgroundTransparency = 1
title.Text = "MEL1OX  |  COMBAT"
title.TextColor3 = Color3.fromRGB(0, 170, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = main

title.LayoutOrder = 0

local function makeButton(label, order, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0.88, 0, 0, 38)
	button.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
	button.TextColor3 = Color3.fromRGB(240, 240, 245)
	button.Font = Enum.Font.GothamMedium
	button.TextSize = 13
	button.Text = label
	button.LayoutOrder = order
	button.Parent = main

	Instance.new("UICorner", button).CornerRadius =
		UDim.new(0, 8)

	button.MouseButton1Click:Connect(callback)
	return button
end

local function update(button, name, enabled)
	button.Text = name .. ": " .. (enabled and "ON" or "OFF")
end

local aimButton = makeButton("", 1, function()
	aimEnabled = not aimEnabled
	update(aimButton, "Aim Assist", aimEnabled)
end)
update(aimButton, "Aim Assist", aimEnabled)

local espButton = makeButton("", 2, function()
	espEnabled = not espEnabled
	update(espButton, "ESP", espEnabled)
end)
update(espButton, "ESP", espEnabled)

local healthButton = makeButton("", 3, function()
	healthEnabled = not healthEnabled
	update(healthButton, "Health ESP", healthEnabled)
end)
update(healthButton, "Health ESP", healthEnabled)

local auraButton = makeButton("", 4, function()
	auraEnabled = not auraEnabled
	update(auraButton, "Melee Aura", auraEnabled)
end)
update(auraButton, "Melee Aura", auraEnabled)

local fovButton = makeButton("", 5, function()
	fov = math.clamp(fov + 20, 40, 300)
end)

local hitButton = makeButton("", 6, function()
	attackRange = math.clamp(attackRange + 5, 5, 35)
end)

local fovDown = makeButton("FOV -20", 7, function()
	fov = math.clamp(fov - 20, 40, 300)
end)

local rangeDown = makeButton("Range -5", 8, function()
	attackRange = math.clamp(attackRange - 5, 5, 35)
end)

local function updateValues()
	fovButton.Text = "FOV: " .. fov
	hitButton.Text = "Attack Range: " .. attackRange
end

updateValues()

-- Update value labels

RunService.RenderStepped:Connect(updateValues)

-- Menu toggle

local function toggleMenu()
	menuOpen = not menuOpen
	main.Visible = menuOpen
end

UIS.TouchTap:Connect(function(positions, processed)
	if processed then return end

	if #positions >= 4 then
		local now = os.clock()

		if now - lastTap > 2 then
			tapCount = 0
		end

		lastTap = now
		tapCount += 1

		if tapCount >= 4 then
			tapCount = 0
			toggleMenu()
		end
	end
end)

UIS.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.RightShift then
		toggleMenu()
	end
end)

-- FOV circle

local circle = Instance.new("Frame")
circle.Name = "FOV_Circle"
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Position = UDim2.fromScale(0.5, 0.5)
circle.Parent = gui

local circleStroke = Instance.new("UIStroke")
circleStroke.Color = Color3.fromRGB(0, 160, 255)
circleStroke.Thickness = 1.5
circleStroke.Parent = circle

Instance.new("UICorner", circle).CornerRadius =
	UDim.new(1, 0)

local function updateCircle()
	circle.Size = UDim2.fromOffset(fov * 2, fov * 2)
end

RunService.RenderStepped:Connect(updateCircle)

-- ESP

local function addESP(target)
	if target == player then return end

	local function setup(character)
		local old = character:FindFirstChild("MEL1OX_Highlight")
		if old then old:Destroy() end

		local highlight = Instance.new("Highlight")
		highlight.Name = "MEL1OX_Highlight"
		highlight.FillColor = Color3.fromRGB(0, 120, 255)
		highlight.OutlineColor = Color3.fromRGB(0, 190, 255)
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = character

		local head = character:FindFirstChild("Head")
		if not head then return end

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "MEL1OX_Health"
		billboard.Size = UDim2.fromOffset(120, 25)
		billboard.StudsOffset = Vector3.new(0, 3, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = head
		billboard.Parent = character

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.3
		label.Font = Enum.Font.GothamBold
		label.TextSize = 12
		label.Parent = billboard

		local hum = character:FindFirstChildOfClass("Humanoid")

		if hum then
			hum.HealthChanged:Connect(function()
				label.Text = "HP: " .. math.ceil(hum.Health)
			end)
			label.Text = "HP: " .. math.ceil(hum.Health)
		end
	end

	if target.Character then
		setup(target.Character)
	end

	target.CharacterAdded:Connect(setup)
end

for _, target in ipairs(Players:GetPlayers()) do
	addESP(target)
end

Players.PlayerAdded:Connect(addESP)

-- Visibility controls

RunService.Heartbeat:Connect(function()
	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= player and target.Character then
			local character = target.Character
			local highlight = character:FindFirstChild("MEL1OX_Highlight")
			local billboard = character:FindFirstChild("MEL1OX_Health")

			if highlight then
				highlight.Enabled = espEnabled
			end

			if billboard then
				billboard.Enabled = espEnabled and healthEnabled
			end
		end
	end
end)

-- Soft aim assist: selects the closest target
-- inside the visual FOV, rather than redirecting shots.

RunService.RenderStepped:Connect(function()
	if not aimEnabled then return end

	local myCharacter = player.Character
	if not myCharacter then return end

	local myRoot = myCharacter:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end

	local bestTarget
	local bestDistance = fov

	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= player and target.Character then
			local root = target.Character:FindFirstChild("HumanoidRootPart")
			local hum = target.Character:FindFirstChildOfClass("Humanoid")

			if root and hum and hum.Health > 0 then
				local point, visible = camera:WorldToViewportPoint(root.Position)

				if visible then
					local center = camera.ViewportSize / 2
					local distance = (
						Vector2.new(point.X, point.Y) - center
					).Magnitude

					if distance < bestDistance then
						bestDistance = distance
						bestTarget = root
					end
				end
			end
		end
	end

	if bestTarget then
		local desired = CFrame.lookAt(
			camera.CFrame.Position,
			bestTarget.Position
		)
		camera.CFrame = camera.CFrame:Lerp(desired, 0.08)
	end
end)

-- Melee aura

task.spawn(function()
	while task.wait(0.3) do
		if auraEnabled then
			Remote:FireServer("Attack", attackRange)
		end
	end
end)

print("MEL1OX Combat V1 loaded")
