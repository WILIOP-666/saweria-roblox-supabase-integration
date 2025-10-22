-- Donation Notification GUI System
-- Client-side script for displaying donation notifications

-- Configuration
local Config = require(game.ReplicatedStorage:WaitForChild("DonationClientConfig"))

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

-- Player
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remote Events
local donationEvent = game.ReplicatedStorage:WaitForChild("DonationNotification")
local leaderboardEvent = game.ReplicatedStorage:WaitForChild("LeaderboardUpdate")

-- GUI Components
local notificationGui = Instance.new("ScreenGui")
notificationGui.Name = "DonationNotifications"
notificationGui.ResetOnSpawn = false
notificationGui.Parent = playerGui

-- Notification queue system
local notificationQueue = {}
local isProcessingQueue = false
local currentNotification = nil

-- Sound system
local notificationSound = Instance.new("Sound")
notificationSound.SoundId = Config.NOTIFICATION_SOUND_ID
notificationSound.Volume = Config.NOTIFICATION_VOLUME
notificationSound.Parent = SoundService

-- Utility functions
local function createNotificationFrame()
	-- Main frame
	local frame = Instance.new("Frame")
	frame.Name = "NotificationFrame"
	frame.Size = Config.NOTIFICATION_SIZE
	frame.Position = UDim2.new(1.5, 0, Config.NOTIFICATION_POSITION.Y.Scale, Config.NOTIFICATION_POSITION.Y.Offset)
	frame.BackgroundColor3 = Config.BACKGROUND_COLOR
	frame.BorderSizePixel = 0
	frame.Parent = notificationGui

	-- Add rounded corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Config.CORNER_RADIUS)
	corner.Parent = frame

	-- Add shadow effect
	local shadow = Instance.new("ImageLabel")
	shadow.Name = "Shadow"
	shadow.Size = UDim2.new(1, 10, 1, 10)
	shadow.Position = UDim2.new(0, -5, 0, -5)
	shadow.BackgroundTransparency = 1
	shadow.Image = "rbxassetid://6014269934"
	shadow.ImageColor3 = Color3.new(0, 0, 0)
	shadow.ImageTransparency = 0.5
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(10, 10, 90, 90)
	shadow.ZIndex = frame.ZIndex - 1
	shadow.Parent = frame

	-- Gradient background
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Config.BACKGROUND_COLOR),
		ColorSequenceKeypoint.new(1, Config.BACKGROUND_GRADIENT_COLOR)
	})
	gradient.Rotation = 45
	gradient.Parent = frame

	-- Donor name label
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "DonorName"
	nameLabel.Size = UDim2.new(1, -20, 0, 25)
	nameLabel.Position = UDim2.new(0, 10, 0, 10)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Config.NAME_FONT
	nameLabel.Text = "Donor Name"
	nameLabel.TextColor3 = Config.NAME_COLOR
	nameLabel.TextSize = Config.NAME_TEXT_SIZE
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = frame

	-- Amount label
	local amountLabel = Instance.new("TextLabel")
	amountLabel.Name = "Amount"
	amountLabel.Size = UDim2.new(1, -20, 0, 30)
	amountLabel.Position = UDim2.new(0, 10, 0, 35)
	amountLabel.BackgroundTransparency = 1
	amountLabel.Font = Config.AMOUNT_FONT
	amountLabel.Text = "Rp 0"
	amountLabel.TextColor3 = Config.AMOUNT_COLOR
	amountLabel.TextSize = Config.AMOUNT_TEXT_SIZE
	amountLabel.TextXAlignment = Enum.TextXAlignment.Left
	amountLabel.Parent = frame

	-- Message label
	local messageLabel = Instance.new("TextLabel")
	messageLabel.Name = "Message"
	messageLabel.Size = UDim2.new(1, -20, 0, 20)
	messageLabel.Position = UDim2.new(0, 10, 0, 65)
	messageLabel.BackgroundTransparency = 1
	messageLabel.Font = Config.MESSAGE_FONT
	messageLabel.Text = ""
	messageLabel.TextColor3 = Config.MESSAGE_COLOR
	messageLabel.TextSize = Config.MESSAGE_TEXT_SIZE
	messageLabel.TextXAlignment = Enum.TextXAlignment.Left
	messageLabel.TextWrapped = true
	messageLabel.Parent = frame

	-- Time label
	local timeLabel = Instance.new("TextLabel")
	timeLabel.Name = "Time"
	timeLabel.Size = UDim2.new(1, -20, 0, 15)
	timeLabel.Position = UDim2.new(0, 10, 1, -20)
	timeLabel.BackgroundTransparency = 1
	timeLabel.Font = Config.TIME_FONT
	timeLabel.Text = "Just now"
	timeLabel.TextColor3 = Config.TIME_COLOR
	timeLabel.TextSize = Config.TIME_TEXT_SIZE
	timeLabel.TextXAlignment = Enum.TextXAlignment.Left
	timeLabel.Parent = frame

	-- Close button
	local closeButton = Instance.new("TextButton")
	closeButton.Name = "CloseButton"
	closeButton.Size = UDim2.new(0, 25, 0, 25)
	closeButton.Position = UDim2.new(1, -30, 0, 5)
	closeButton.BackgroundColor3 = Config.CLOSE_BUTTON_COLOR
	closeButton.BorderSizePixel = 0
	closeButton.Font = Enum.Font.SourceSans
	closeButton.Text = "×"
	closeButton.TextColor3 = Config.CLOSE_BUTTON_TEXT_COLOR
	closeButton.TextSize = 18
	closeButton.Parent = frame

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 12)
	closeCorner.Parent = closeButton

	-- Close button functionality
	closeButton.MouseEnter:Connect(function()
		TweenService:Create(closeButton, TweenInfo.new(0.2), {
			BackgroundColor3 = Config.CLOSE_BUTTON_HOVER_COLOR
		}):Play()
	end)

	closeButton.MouseLeave:Connect(function()
		TweenService:Create(closeButton, TweenInfo.new(0.2), {
			BackgroundColor3 = Config.CLOSE_BUTTON_COLOR
		}):Play()
	end)

	closeButton.MouseButton1Click:Connect(function()
		hideNotification(frame)
	end)

	return frame
end

local function playNotificationSound()
	if Config.ENABLE_SOUND then
		notificationSound:Play()
	end
end

local function formatRelativeTime(timestamp)
	local currentTime = DateTime.now()
	local donationTime = DateTime.fromIsoDate(timestamp)
	local timeDiff = currentTime.UnixTimestamp - donationTime.UnixTimestamp

	if timeDiff < 60 then
		return "Just now"
	elseif timeDiff < 3600 then
		local minutes = math.floor(timeDiff / 60)
		return minutes == 1 and "1 minute ago" or minutes .. " minutes ago"
	elseif timeDiff < 86400 then
		local hours = math.floor(timeDiff / 3600)
		return hours == 1 and "1 hour ago" or hours .. " hours ago"
	else
		local days = math.floor(timeDiff / 86400)
		return days == 1 and "1 day ago" or days .. " days ago"
	end
end

local function showNotification(donationData)
	local frame = createNotificationFrame()
	currentNotification = frame

	-- Set donation data
	local nameLabel = frame:WaitForChild("DonorName")
	local amountLabel = frame:WaitForChild("Amount")
	local messageLabel = frame:WaitForChild("Message")
	local timeLabel = frame:WaitForChild("Time")

	nameLabel.Text = donationData.donor_name
	amountLabel.Text = donationData.formattedAmount
	timeLabel.Text = formatRelativeTime(donationData.timestamp)

	if donationData.message and donationData.message ~= "" then
		messageLabel.Text = donationData.message
		messageLabel.Visible = true
	else
		messageLabel.Visible = false
		-- Adjust layout if no message
		amountLabel.Size = UDim2.new(1, -20, 0, 40)
	end

	-- Animate in
	local slideIn = TweenService:Create(frame, TweenInfo.new(
		Config.ANIMATION_DURATION,
		Enum.EasingStyle.Back,
		Enum.EasingDirection.Out
	), {
		Position = Config.NOTIFICATION_POSITION
	})

	-- Play sound
	playNotificationSound()

	-- Show notification
	slideIn:Play()

	-- Auto-hide after duration
	task.delay(Config.NOTIFICATION_DURATION, function()
		if frame and frame.Parent then
			hideNotification(frame)
		end
	end)
end

local function hideNotification(frame)
	if not frame or not frame.Parent then
		return
	end

	local slideOut = TweenService:Create(frame, TweenInfo.new(
		Config.ANIMATION_DURATION,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	), {
		Position = UDim2.new(1.5, 0, frame.Position.Y.Scale, frame.Position.Y.Offset)
	}))

	slideOut.Completed:Connect(function()
		if frame and frame.Parent then
			frame:Destroy()
		end
		currentNotification = nil

		-- Process next notification in queue
		if #notificationQueue > 0 then
			task.delay(0.5, processNotificationQueue)
		else
			isProcessingQueue = false
		end
	end)

	slideOut:Play()
end

local function processNotificationQueue()
	if isProcessingQueue or #notificationQueue == 0 then
		return
	end

	isProcessingQueue = true
	local donationData = table.remove(notificationQueue, 1)

	showNotification(donationData)
end

local function queueNotification(donationData)
	-- Add to queue
	table.insert(notificationQueue, donationData)

	-- Limit queue size
	if #notificationQueue > Config.MAX_NOTIFICATION_QUEUE then
		table.remove(notificationQueue, 1)
	end

	-- Start processing if not already
	if not isProcessingQueue and not currentNotification then
		processNotificationQueue()
	end
end

-- Event handlers
local function onDonationReceived(donationData)
	print("Received donation notification: " .. donationData.donor_name .. " - " .. donationData.formattedAmount)
	queueNotification(donationData)
end

local function onLeaderboardUpdate(leaderboardData)
	print("Received leaderboard update with " .. #leaderboardData .. " entries")
	-- This will be handled by the leaderboard display script
end

-- Connect to remote events
donationEvent.OnClientEvent:Connect(onDonationReceived)
leaderboardEvent.OnClientEvent:Connect(onLeaderboardUpdate)

-- Initialize
print("Donation Notification Handler initialized")
print("Waiting for donation notifications...")

-- Cleanup on player leaving
player.CharacterRemoving:Connect(function()
	if notificationSound then
		notificationSound:Stop()
	end

	-- Clean up any remaining notifications
	for _, child in pairs(notificationGui:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end)