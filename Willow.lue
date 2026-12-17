local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local TARGET_ID = "G21"

-- دالة البحث عن أداة/عنصر مطابق لـ G21 في الأماكن المتاحة للعميل
local function findTargetItem()
	local searchRoots = {
		ReplicatedStorage,
		Lighting,
		workspace
	}

	for _, root in ipairs(searchRoots) do
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("Tool") then
				local idAttr = obj:GetAttribute("Id") or obj:GetAttribute("ID") or obj:GetAttribute("ItemId")
				if tostring(obj.Name) == TARGET_ID or tostring(idAttr) == TARGET_ID then
					return obj
				end
			end
		end
	end

	return nil
end

-- دالة جلب العنصر إلى حقيبة اللاعب (Backpack)
local function giveBlueWillowItem()
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		warn("لم يتم العثور على Backpack الخاص باللاعب.")
		return false
	end

	-- تجنب التكرار إذا كان العنصر موجوداً بالفعل في الحقيبة أو اليد
	local character = player.Character
	local existingInBackpack = backpack:FindFirstChild(TARGET_ID)
	local existingInChar = character and character:FindFirstChild(TARGET_ID)
	if existingInBackpack or existingInChar then
		print("العنصر " .. TARGET_ID .. " موجود بالفعل لديك.")
		return true
	end

	local template = findTargetItem()
	if template then
		local success, err = pcall(function()
			local clone = template:Clone()
			clone.Parent = backpack
		end)

		if success then
			print("تم جلب العنصر (" .. TARGET_ID .. ") إلى حقيبتك بنجاح.")
			return true
		else
			warn("تعذر نسخ العنصر إلى الحقيبة: " .. tostring(err))
			return false
		end
	else
		warn("لم يتم العثور على عنصر بالمعرف/الاسم (" .. TARGET_ID .. ") في المصادر المتاحة للعميل.")
		return false
	end
end

-- إزالة واجهة سابقة إن وُجدت عند إعادة التشغيل
local existingGui = playerGui:FindFirstChild("BlueWillowGui")
if existingGui then
	existingGui:Destroy()
end

-- إنشاء واجهة صغيرة وقابلة للسحب في الشاشة
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BlueWillowGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 180, 0, 82)
mainFrame.Position = UDim2.new(0.05, 0, 0.4, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim2.new(0, 12)
frameCorner.Parent = mainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(70, 76, 92)
frameStroke.Thickness = 1.2
frameStroke.Parent = mainFrame

-- شريط علوي لتحريك الواجهة باللمس أو الماوس
local dragBar = Instance.new("Frame")
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 26)
dragBar.BackgroundColor3 = Color3.fromRGB(36, 40, 49)
dragBar.BorderSizePixel = 0
dragBar.Active = true
dragBar.Parent = mainFrame

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim2.new(0, 12)
dragCorner.Parent = dragBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -12, 1, 0)
titleLabel.Position = UDim2.new(0, 6, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "ITEM PANEL (G21)"
titleLabel.TextColor3 = Color3.fromRGB(220, 225, 235)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = dragBar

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

-- زر Blue Willow
local blueWillowButton = Instance.new("TextButton")
blueWillowButton.Name = "BlueWillowButton"
blueWillowButton.Size = UDim2.new(1, -16, 0, 40)
blueWillowButton.Position = UDim2.new(0, 8, 0, 34)
blueWillowButton.BackgroundColor3 = Color3.fromRGB(48, 115, 232)
blueWillowButton.BorderSizePixel = 0
blueWillowButton.Text = "Blue Willow"
blueWillowButton.TextColor3 = Color3.fromRGB(255, 255, 255)
blueWillowButton.Font = Enum.Font.GothamBold
blueWillowButton.TextSize = 13
blueWillowButton.Parent = mainFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim2.new(0, 8)
btnCorner.Parent = blueWillowButton

blueWillowButton.MouseButton1Click:Connect(function()
	local ok = giveBlueWillowItem()
	if ok then
		blueWillowButton.BackgroundColor3 = Color3.fromRGB(40, 167, 69)
		blueWillowButton.Text = "Blue Willow (Added)"
		task.delay(1.5, function()
			if blueWillowButton and blueWillowButton.Parent then
				blueWillowButton.BackgroundColor3 = Color3.fromRGB(48, 115, 232)
				blueWillowButton.Text = "Blue Willow"
			end
		end)
	else
		blueWillowButton.BackgroundColor3 = Color3.fromRGB(190, 60, 60)
		blueWillowButton.Text = "Not Found / Blocked"
		task.delay(1.5, function()
			if blueWillowButton and blueWillowButton.Parent then
				blueWillowButton.BackgroundColor3 = Color3.fromRGB(48, 115, 232)
				blueWillowButton.Text = "Blue Willow"
			end
		end)
	end
end)
