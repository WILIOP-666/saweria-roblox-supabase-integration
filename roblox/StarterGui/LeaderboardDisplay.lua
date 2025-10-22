-- Client-side Leaderboard Display
-- Creates and manages the leaderboard GUI for players

-- Configuration
local Config = require(game.ReplicatedStorage:WaitForChild("DonationClientConfig"))

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Player
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remote Events
local leaderboardEvent = game.ReplicatedStorage:WaitForChild("LeaderboardUpdate")

-- GUI Components
local leaderboardGui = nil
local mainFrame = nil
local entriesContainer = nil
local isVisible = false

-- Leaderboard configuration
local LEADERBOARD_CONFIG = {
	-- Position and size
	POSITION = UDim2.new(1, -320, 0, 50), -- Top right corner
	SIZE = UDim2.new(0, 300, 0, 400),

	-- Display settings
	HEADER_TEXT = "🏆 TOP DONORS",
	MAX_ENTRIES = 10,
	TOGGLE_KEY = Enum.KeyCode.L, -- Press L to toggle leaderboard

	-- Colors
	BACKGROUND_COLOR = Color3.new(0.1, 0.1, 0.15),
	HEADER_COLOR = Color3.new(0.8, 0.2, 0.2),
	BORDER_COLOR = Color3.new(0.3, 0.3, 0.3),

	-- Text styling
	HEADER_TEXT_SIZE = 20,
	ENTRY_TEXT_SIZE = 14,
	TEXT_COLOR = Color3.new(1, 1, 1),
	AMOUNT_COLOR = Color3.new(0.2, 1, 0.2),

	-- Animation
	ANIMATION_DURATION = 0.3,
	AUTO_HIDE_DELAY = 30, -- seconds
}

-- Trophy emojis for ranks
local TROPHY_EMOJIS = {
	"🥇", "🥈", "🥉", "4️⃣", "5️⃣",
	"6️⃣", "7️⃣", "8️⃣", "9️⃣", "🔟"
}

-- Auto-hide timer
local autoHideTimer = nil

-- Utility functions
local function createLeaderboardGui()
	-- Create ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LeaderboardGUI"
	screenGui.ResetOnSpawn = false
	screenGui.Enabled = true
	screenGui.Parent = playerGui

	-- Main frame
	local frame = Instance.new("Frame")
	frame.Name = "MainFrame"
	frame.Size = LEADERBOARD_CONFIG.SIZE
	frame.Position = LEADERBOARD_CONFIG.POSITION
	frame.BackgroundColor3 = LEADERBOARD_CONFIG.BACKGROUND_COLOR
	frame.BorderSizePixel = 2
	frame.BorderColor3 = LEADERBOARD_CONFIG.BORDER_COLOR
	frame.Active = true
	frame.Draggable = true
	frame.Parent = screenGui

	-- Add rounded corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	-- Add gradient background
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.15, 0.15, 0.2)),
		ColorSequenceKeypoint.new(0.5, LEADERBOARD_CONFIG.BACKGROUND_COLOR),
		ColorSequenceKeypoint.new(1, Color3.new(0.15, 0.15, 0.2))
	})
	gradient.Rotation = 90
	gradient.Parent = frame

	-- Header frame
	local headerFrame = Instance.new("Frame")
	headerFrame.Name = "HeaderFrame"
	headerFrame.Size = UDim2.new(1, -10, 0, 50)
	headerFrame.Position = UDim2.new(0, 5, 0, 5)
	headerFrame.BackgroundColor3 = LEADERBOARD_CONFIG.HEADER_COLOR
	headerFrame.BorderSizePixel = 0
	headerFrame.Parent = frame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 8)
	headerCorner.Parent = headerFrame

	-- Header label
	local headerLabel = Instance.new("TextLabel")
	headerLabel.Name = "HeaderLabel"
	headerLabel.Size = UDim2.new(1, -80, 1, 0)
	headerLabel.Position = UDim2.new(0, 10, 0, 0)
	headerLabel.BackgroundTransparency = 1
	headerLabel.Font = Enum.Font.SourceSansBold
	headerLabel.Text = LEADERBOARD_CONFIG.HEADER_TEXT
	headerLabel.TextColor3 = LEADERBOARD_CONFIG.TEXT_COLOR
	headerLabel.TextSize = LEADERBOARD_CONFIG.HEADER_TEXT_SIZE
	headerLabel.TextXAlignment = Enum.TextXAlignment.Left
	headerLabel.TextStrokeTransparency = 0.2
	headerLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	headerLabel.Parent = headerFrame

	-- Close button
	local closeButton = Instance.new("TextButton")
	closeButton.Name = "CloseButton"
	closeButton.Size = UDim2.new(0, 30, 0, 30)
	closeButton.Position = UDim2.new(1, -35, 0, 10)
	closeButton.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
	closeButton.BorderSizePixel = 0
	closeButton.Font = Enum.Font.SourceSans
	closeButton.Text = "×"
	closeButton.TextColor3 = Color3.new(1, 1, 1)
	closeButton.TextSize = 18
	closeButton.Parent = headerFrame

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 15)
	closeCorner.Parent = closeButton

	-- Entries container (ScrollingFrame)
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "EntriesContainer"
	scrollingFrame.Size = UDim2.new(1, -10, 1, -65)
	scrollingFrame.Position = UDim2.new(0, 5, 0, 60)
	scrollingFrame.BackgroundColor3 = Color3.new(0, 0, 0)
	scrollingFrame.BackgroundTransparency = 0.7
	scrollingFrame.BorderSizePixel = 1
	scrollingFrame.BorderColor3 = LEADERBOARD_CONFIG.BORDER_COLOR
	scrollingFrame.ScrollBarThickness = 6
	scrollingFrame.ScrollBarImageColor3 = LEADERBOARD_CONFIG.BORDER_COLOR
	scrollingFrame.Parent = frame

	local scrollCorner = Instance.new("UICorner")
	scrollCorner.CornerRadius = UDim.new(0, 8)
	scrollCorner.Parent = scrollingFrame

	-- Layout for entries
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 2)
	layout.Parent = scrollingFrame

	-- Store references
	leaderboardGui = screenGui
	mainFrame = frame
	entriesContainer = scrollingFrame

	-- Initially hidden
	frame.Visible = false

	-- Event handlers
	closeButton.MouseButton1Click:Connect(function()
		hideLeaderboard()
	end)

	-- Add hover effect to close button
	closeButton.MouseEnter:Connect(function()
		TweenService:Create(closeButton, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.new(1, 0.3, 0.3)
		}):Play()
	end)

	closeButton.MouseLeave:Connect(function()
		TweenService:Create(closeButton, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
		}):Play()
	end)

	return screenGui
end

local function createLeaderboardEntry(rank, data)
	local entryFrame = Instance.new("Frame")
	entryFrame.Name = "Entry_" .. rank
	entryFrame.Size = UDim2.new(1, -6, 0, 32)
	entryFrame.BackgroundColor3 = rank % 2 == 0 and Color3.new(0.08, 0.08, 0.12) or Color3.new(0.12, 0.12, 0.16)
	entryFrame.BorderSizePixel = 1
	entryFrame.BorderColor3 = Color3.new(0.2, 0.2, 0.2)
	entryFrame.LayoutOrder = rank
	entryFrame.Parent = entriesContainer

	local entryCorner = Instance.new("UICorner")
	entryCorner.CornerRadius = UDim.new(0, 6)
	entryCorner.Parent = entryFrame

	-- Rank with trophy
	local rankLabel = Instance.new("TextLabel")
	rankLabel.Name = "RankLabel"
	rankLabel.Size = UDim2.new(0, 40, 1, 0)
	rankLabel.Position = UDim2.new(0, 5, 0, 0)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Font = Enum.Font.SourceSansBold
	rankLabel.Text = TROPHY_EMOJIS[rank] or tostring(rank)
	rankLabel.TextSize = 16
	rankLabel.TextColor3 = rank == 1 and Color3.new(1, 0.8, 0) or -- Gold
						  rank == 2 and Color3.new(0.8, 0.8, 0.8) or -- Silver
						  rank == 3 and Color3.new(0.8, 0.6, 0.2) or -- Bronze
						  LEADERBOARD_CONFIG.TEXT_COLOR
	rankLabel.TextStrokeTransparency = 0.5
	rankLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	rankLabel.Parent = entryFrame

	-- Donor name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(0, 140, 1, 0)
	nameLabel.Position = UDim2.new(0, 50, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.SourceSans
	nameLabel.Text = data.donor_name
	nameLabel.TextSize = LEADERBOARD_CONFIG.ENTRY_TEXT_SIZE
	nameLabel.TextColor3 = LEADERBOARD_CONFIG.TEXT_COLOR
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextStrokeTransparency = 0.7
	nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	nameLabel.Parent = entryFrame

	-- Donation count
	local countLabel = Instance.new("TextLabel")
	countLabel.Name = "CountLabel"
	countLabel.Size = UDim2.new(0, 50, 1, 0)
	countLabel.Position = UDim2.new(1, -115, 0, 0)
	countLabel.BackgroundTransparency = 1
	countLabel.Font = Enum.Font.SourceSansItalic
	countLabel.Text = "(" .. data.donation_count .. ")"
	countLabel.TextSize = 10
	countLabel.TextColor3 = Color3.new(0.7, 0.7, 0.7)
	countLabel.TextXAlignment = Enum.TextXAlignment.Right
	countLabel.Parent = entryFrame

	-- Amount
	local amountLabel = Instance.new("TextLabel")
	amountLabel.Name = "AmountLabel"
	amountLabel.Size = UDim2.new(0, 100, 1, 0)
	amountLabel.Position = UDim2.new(1, -105, 0, 0)
	amountLabel.BackgroundTransparency = 1
	amountLabel.Font = Enum.Font.SourceSansBold
	amountLabel.Text = data.formattedAmount
	amountLabel.TextSize = LEADERBOARD_CONFIG.ENTRY_TEXT_SIZE
	amountLabel.TextColor3 = LEADERBOARD_CONFIG.AMOUNT_COLOR
	amountLabel.TextXAlignment = Enum.TextXAlignment.Right
	amountLabel.TextStrokeTransparency = 0.5
	amountLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	amountLabel.Parent = entryFrame

	return entryFrame
end

local function updateLeaderboard(leaderboardData)
	if not entriesContainer then
		return
	end

	-- Clear existing entries
	for _, child in pairs(entriesContainer:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	-- Create new entries
	for i, entry in ipairs(leaderboardData) do
		if i <= LEADERBOARD_CONFIG.MAX_ENTRIES then
			createLeaderboardEntry(i, entry)
		end
	end

	-- Update canvas size
	local totalHeight = math.min(#leaderboardData, LEADERBOARD_CONFIG.MAX_ENTRIES) * 34 -- 32 height + 2 padding
	entriesContainer.CanvasSize = UDim2.new(0, 0, 0, totalHeight)

	print("Leaderboard GUI updated with " .. #leaderboardData .. " entries")
end

local function showLeaderboard()
	if not mainFrame then
		return
	end

	isVisible = true
	mainFrame.Visible = true

	-- Animate in
	mainFrame.Position = UDim2.new(1, 320, 0, 50) -- Start off-screen
	local slideIn = TweenService:Create(mainFrame, TweenInfo.new(
		LEADERBOARD_CONFIG.ANIMATION_DURATION,
		Enum.EasingStyle.Back,
		Enum.EasingDirection.Out
	), {
		Position = LEADERBOARD_CONFIG.POSITION
	})

	slideIn:Play()

	-- Start auto-hide timer
	resetAutoHideTimer()
end

local function hideLeaderboard()
	if not mainFrame then
		return
	end

	isVisible = false

	-- Cancel auto-hide timer
	if autoHideTimer then
		autoHideTimer:Disconnect()
		autoHideTimer = nil
	end

	-- Animate out
	local slideOut = TweenService:Create(mainFrame, TweenInfo.new(
		LEADERBOARD_CONFIG.ANIMATION_DURATION,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	), {
		Position = UDim2.new(1, 320, 0, 50) -- Move off-screen
	})

	slideOut.Completed:Connect(function()
		mainFrame.Visible = false
	end)

	slideOut:Play()
end

local function toggleLeaderboard()
	if isVisible then
		hideLeaderboard()
	else
		showLeaderboard()
	end
end

local function resetAutoHideTimer()
	-- Cancel existing timer
	if autoHideTimer then
		autoHideTimer:Disconnect()
	end

	-- Start new timer
	autoHideTimer = task.delay(LEADERBOARD_CONFIG.AUTO_HIDE_DELAY, function()
		if isVisible then
			hideLeaderboard()
		end
	end)
end

-- Event handlers
local function onLeaderboardUpdate(leaderboardData)
	print("Received leaderboard update for GUI")
	updateLeaderboard(leaderboardData)

	-- Show leaderboard briefly when updated (if not already visible)
	if not isVisible then
		showLeaderboard()
		-- Auto-hide after 5 seconds for updates
		task.delay(5, function()
			if isVisible and not autoHideTimer then -- Only auto-hide if not manually opened
				hideLeaderboard()
			end
		end)
	else
		-- Reset auto-hide timer if leaderboard is already visible
		resetAutoHideTimer()
	end
end

local function onInputBegan(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == LEADERBOARD_CONFIG.TOGGLE_KEY then
		toggleLeaderboard()
	end
end

-- Initialize
local function initialize()
	print("Initializing Leaderboard Display GUI...")

	-- Create GUI
	createLeaderboardGui()

	-- Connect to leaderboard updates
	leaderboardEvent.OnClientEvent:Connect(onLeaderboardUpdate)

	-- Connect to input for toggle key
	UserInputService.InputBegan:Connect(onInputBegan)

	print("Leaderboard Display GUI initialized")
	print("Press " .. LEADERBOARD_CONFIG.TOGGLE_KEY.Name .. " to toggle leaderboard")
end

-- Initialize when player loads
initialize()

-- Cleanup on player leaving
player.CharacterRemoving:Connect(function()
	if autoHideTimer then
		autoHideTimer:Disconnect()
	end
end)