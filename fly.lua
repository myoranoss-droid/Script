local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- إعدادات الطيران الافتراضية
local flying = false
local flySpeed = 50
local minSpeed = 10
local maxSpeed = 250
local speedStep = 10

local bodyVelocity = nil
local bodyGyro = nil

-- دالة إيقاف الطيران وتنظيف العناصر الفيزيائية
local function stopFly()
	flying = false
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end
	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
end

-- دالة تفعيل الطيران
local function startFly()
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not rootPart or not humanoid then return end

	stopFly()
	flying = true
	humanoid.PlatformStand = true

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "FlyVelocity"
	bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = rootPart

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Name = "FlyGyro"
	bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bodyGyro.P = 1e4
	bodyGyro.CFrame = rootPart.CFrame
	bodyGyro.Parent = rootPart
end

-- تحديث حركة الطيران مع دعم عصا التحكم/الحركة في الهاتف والكاميرا
RunService.RenderStepped:Connect(function()
	if not flying then return end

	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local camera = workspace.CurrentCamera

	if not rootPart or not humanoid or not camera then return end

	if not bodyVelocity or not bodyGyro then
		startFly()
		return
	end

	humanoid.PlatformStand = true

	-- MoveDirection يقرأ اتجاه الحركة سواء من عصا الهاتف أو لوحة المفاتيح
	local moveDir = humanoid.MoveDirection
	local finalVelocity = Vector3.zero

	if moveDir.Magnitude > 0.05 then
		-- توجيه الحركة بحسب زاوية الكاميرا (يشمل الصعود والنزول عند رفع/خفض الكاميرا)
		local camForward = camera.CFrame.LookVector
		local camRight = camera.CFrame.RightVector

		local forwardFlat = Vector3.new(camForward.X, 0, camForward.Z)
		if forwardFlat.Magnitude > 0 then
			forwardFlat = forwardFlat.Unit
		end

		local rightFlat = Vector3.new(camRight.X, 0, camRight.Z)
		if rightFlat.Magnitude > 0 then
			rightFlat = rightFlat.Unit
		end

		-- حساب الاتجاه الأفقي + تأثير ميل الكاميرا للأعلى/للأسفل أثناء التحرك
		local horizontalDir = (rightFlat * moveDir:Dot(rightFlat) + forwardFlat * moveDir:Dot(forwardFlat))
		if horizontalDir.Magnitude > 0 then
			horizontalDir = horizontalDir.Unit
		end

		local verticalComponent = camForward.Y * moveDir:Dot(forwardFlat)
		local combinedDir = (horizontalDir + Vector3.new(0, verticalComponent, 0))
		if combinedDir.Magnitude > 0 then
			combinedDir = combinedDir.Unit
		end

		finalVelocity = combinedDir * flySpeed
	end

	bodyVelocity.Velocity = finalVelocity
	bodyGyro.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + camera.CFrame.LookVector)
end)

-- إعادة ضبط الطيران إذا مات اللاعب أو أعيد إنشاؤه
player.CharacterAdded:Connect(function()
	stopFly()
end)

-- حذف واجهة سابقة إن وُجدت عند إعادة تشغيل السكربت
local existingGui = playerGui:FindFirstChild("MobileFlyGui")
if existingGui then
	existingGui:Destroy()
end

-- إنشاء واجهة صغيرة وقابلة للسحب للهاتف
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobileFlyGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 175, 0, 92)
mainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 12)
frameCorner.Parent = mainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(70, 76, 92)
frameStroke.Thickness = 1.2
frameStroke.Parent = mainFrame

-- شريط علوي مخصص للسحب والتحريك في الشاشة
local dragBar = Instance.new("Frame")
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 26)
dragBar.BackgroundColor3 = Color3.fromRGB(36, 40, 49)
dragBar.BorderSizePixel = 0
dragBar.Active = true
dragBar.Parent = mainFrame

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 12)
dragCorner.Parent = dragBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -12, 1, 0)
titleLabel.Position = UDim2.new(0, 6, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "FLY PANEL"
titleLabel.TextColor3 = Color3.fromRGB(220, 225, 235)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = dragBar

-- منطق السحب باللمس (Touch) والماوس
local dragging = false
local dragStart = nil
local startPos = nil

dragBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- زر Fly
local flyButton = Instance.new("TextButton")
flyButton.Name = "FlyButton"
flyButton.Size = UDim2.new(0.56, -6, 0, 48)
flyButton.Position = UDim2.new(0, 8, 0, 34)
flyButton.BackgroundColor3 = Color3.fromRGB(52, 120, 246)
flyButton.BorderSizePixel = 0
flyButton.Text = "Fly: OFF"
flyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
flyButton.Font = Enum.Font.GothamBold
flyButton.TextSize = 14
flyButton.Parent = mainFrame

local flyCorner = Instance.new("UICorner")
flyCorner.CornerRadius = UDim.new(0, 8)
flyCorner.Parent = flyButton

-- أزرار السرعة (+ و -) ومؤشر السرعة
local minusButton = Instance.new("TextButton")
minusButton.Name = "MinusButton"
minusButton.Size = UDim2.new(0, 30, 0, 24)
minusButton.Position = UDim2.new(0.58, 0, 0, 34)
minusButton.BackgroundColor3 = Color3.fromRGB(58, 63, 77)
minusButton.BorderSizePixel = 0
minusButton.Text = "-"
minusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minusButton.Font = Enum.Font.GothamBold
minusButton.TextSize = 16
minusButton.Parent = mainFrame

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 6)
minusCorner.Parent = minusButton

local plusButton = Instance.new("TextButton")
plusButton.Name = "PlusButton"
plusButton.Size = UDim2.new(0, 30, 0, 24)
plusButton.Position = UDim2.new(0.58, 34, 0, 34)
plusButton.BackgroundColor3 = Color3.fromRGB(58, 63, 77)
plusButton.BorderSizePixel = 0
plusButton.Text = "+"
plusButton.TextColor3 = Color3.fromRGB(255, 255, 255)
plusButton.Font = Enum.Font.GothamBold
plusButton.TextSize = 16
plusButton.Parent = mainFrame

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 6)
plusCorner.Parent = plusButton

local speedLabel = Instance.new("TextLabel")
speedLabel.Name = "SpeedLabel"
speedLabel.Size = UDim2.new(0.4, -4, 0, 20)
speedLabel.Position = UDim2.new(0.58, 0, 0, 62)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "SPD: " .. tostring(flySpeed)
speedLabel.TextColor3 = Color3.fromRGB(185, 195, 210)
speedLabel.Font = Enum.Font.GothamMedium
speedLabel.TextSize = 12
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = mainFrame

local function updateSpeedUI()
	speedLabel.Text = "SPD: " .. tostring(flySpeed)
end

local function updateFlyUI()
	if flying then
		flyButton.Text = "Fly: ON"
		flyButton.BackgroundColor3 = Color3.fromRGB(40, 167, 69)
	else
		flyButton.Text = "Fly: OFF"
		flyButton.BackgroundColor3 = Color3.fromRGB(52, 120, 246)
	end
end

flyButton.MouseButton1Click:Connect(function()
	if flying then
		stopFly()
	else
		startFly()
	end
	updateFlyUI()
end)

minusButton.MouseButton1Click:Connect(function()
	flySpeed = math.max(minSpeed, flySpeed - speedStep)
	updateSpeedUI()
end)

plusButton.MouseButton1Click:Connect(function()
	flySpeed = math.min(maxSpeed, flySpeed + speedStep)
	updateSpeedUI()
end)
