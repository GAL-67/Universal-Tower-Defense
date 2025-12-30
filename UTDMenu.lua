-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- PLAYER
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")

-- REMOTES
local RF = ReplicatedStorage
	:WaitForChild("Packages")
	:WaitForChild("_Index")
	:WaitForChild("sleitnick_knit@1.7.0")
	:WaitForChild("knit")
	:WaitForChild("Services")
	:WaitForChild("TowerService")
	:WaitForChild("RF")

local PlaceUnit = RF:WaitForChild("PlaceUnit")
local UpgradeUnit = RF:WaitForChild("UpgradeUnit")

-- STATE
local autoUpgrade = false
local upgradeTask

-- SPEEDWAGON ID DETECTION
local function findSpeedwagonId()
	local units = workspace:WaitForChild("Ignore"):WaitForChild("Units")

	for _, model in ipairs(units:GetChildren()) do
		if model:IsA("Model") then
			if model.Name:lower():find("speedwagon" or "miku") then
				return model.Name
			end
			for _, obj in ipairs(model:GetDescendants()) do
				if obj.Name:lower():find("speedwagon") then
					return model.Name
				end
			end
		end
	end
end

-- AUTO UPGRADE LOOP
local function startUpgradeLoop()
	if upgradeTask then return end

	upgradeTask = task.spawn(function()
		while autoUpgrade do
			local id = findSpeedwagonId()
			if id then
				pcall(function()
					UpgradeUnit:InvokeServer(id)
				end)
			end
			task.wait(0.6)
		end
		upgradeTask = nil
	end)
end

-- GUI ROOT
local gui = Instance.new("ScreenGui")
gui.Name = "TowerUI"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui

-- OPEN BUTTON
local openBtn = Instance.new("TextButton", gui)
openBtn.Size = UDim2.fromOffset(96, 34)
openBtn.Position = UDim2.fromScale(0.03, 0.45)
openBtn.Text = "Menu"
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.BackgroundColor3 = Color3.fromRGB(35,35,40)
openBtn.BorderSizePixel = 0
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 10)

-- MAIN FRAME
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(270, 245)
frame.Position = UDim2.fromScale(0.03, 0.52)
frame.Visible = false
frame.BackgroundColor3 = Color3.fromRGB(22,22,26)
frame.BorderSizePixel = 0
frame.Active = true

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
Instance.new("UIStroke", frame).Color = Color3.fromRGB(60,60,70)

-- TITLE BAR (DRAG HANDLE)
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -20, 0, 36)
title.Position = UDim2.fromOffset(10, 8)
title.Text = "Tower Control"
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left -- ✅ FIX
title.TextColor3 = Color3.fromRGB(230,230,230)
title.BackgroundTransparency = 1

-- DRAG LOGIC (NO CAMERA MOVE)
do
	local draggingInput
	local dragStart
	local startPos

	title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			draggingInput = input
			dragStart = input.Position
			startPos = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					draggingInput = nil
				end
			end)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if input == draggingInput then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- BUTTON FACTORY
local function makeButton(text, pos)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.fromOffset(110, 32)
	b.Position = pos
	b.Text = text
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(240,240,240)
	b.BackgroundColor3 = Color3.fromRGB(40,40,48)
	b.BorderSizePixel = 0

	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)

	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(60,60,70)
		}):Play()
	end)

	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(40,40,48)
		}):Play()
	end)

	return b
end

-- PLACE BUTTONS 1–6
for i = 1, 6 do
	local btn = makeButton(
  "Unit "..i,
		UDim2.fromOffset(((i-1)%2)*125 + 18, math.floor((i-1)/2)*38 + 54)
	)

	btn.MouseButton1Click:Connect(function()
		PlaceUnit:InvokeServer(i, hrp.CFrame)
	end)
end

-- AUTO UPGRADE TOGGLE
local toggle = Instance.new("TextButton", frame)
toggle.Size = UDim2.fromOffset(235, 40)
toggle.Position = UDim2.fromOffset(18, 190)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 14
toggle.TextColor3 = Color3.new(1,1,1)
toggle.BorderSizePixel = 0
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 12)

local function updateToggle()
	if autoUpgrade then
		toggle.Text = "AUTO UPGRADE: ON"
		toggle.BackgroundColor3 = Color3.fromRGB(45,160,100)
	else
		toggle.Text = "AUTO UPGRADE: OFF"
		toggle.BackgroundColor3 = Color3.fromRGB(160,60,60)
	end
end

updateToggle()

toggle.MouseButton1Click:Connect(function()
	autoUpgrade = not autoUpgrade
	updateToggle()
	if autoUpgrade then
		startUpgradeLoop()
	end
end)

-- OPEN / CLOSE MENU
openBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)
