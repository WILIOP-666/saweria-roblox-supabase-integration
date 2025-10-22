-- 3D Leaderboard Display System
-- Creates and manages a physical leaderboard display in the game world

-- Configuration
local Config = require(script.Parent.DonationConfig)

-- Services
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local DebrisService = game:GetService("Debris")

-- Remote Event
local leaderboardEvent = ReplicatedStorage:WaitForChild("LeaderboardUpdate")

-- Leaderboard model and configuration
local leaderboardModel = nil
local leaderboardFrame = nil
local entriesFolder = nil
local isUpdating = false

-- Configuration for 3D display
local LEADERBOARD_CONFIG = {
	-- Position and size
	POSITION = Vector3.new(0, 10, 0),
	SIZE = Vector3.new(10, 8, 1),

	-- Visual settings
	BACKGROUND_COLOR = BrickColor.new("Really black"),
	FRAME_COLOR = BrickColor.new("Dark stone grey"),
	HEADER_COLOR = BrickColor.new("Really red"),

	-- Text settings
	HEADER_TEXT = "🏆 TOP DONORS 🏆",
	HEADER_TEXT_COLOR = Color3.new(1, 1, 1),
	ENTRY_TEXT_COLOR = Color3.new(1, 1, 1),
	SECOND_PLACE_COLOR = Color3.new(0.8, 0.8, 0.8),
	THIRD_PLACE_COLOR = Color3.new(0.7, 0.5, 0.2),

	-- Animation
	ANIMATION_DURATION = 0.3,
	REFRESH_INTERVAL = 30, -- seconds between auto-refreshes

	-- Display
	MAX_ENTRIES = 10,
	FONT_SIZE = Enum.FontSize.Size24,
	FONT = Enum.Font.SourceSansBold,
}

-- Trophy emojis for ranks
local TROPHY_EMOJIS = {
	"🥇", -- 1st place
	"🥈", -- 2nd place
	"🥉", -- 3rd place
	"4️⃣", -- 4th place
	"5️⃣", -- 5th place
	"6️⃣", -- 6th place
	"7️⃣", -- 7th place
	"8️⃣", -- 8th place
	"9️⃣", -- 9th place
	"🔟", -- 10th place
}

-- Utility functions
local function createLeaderboardModel()
	-- Create main part
	local mainPart = Instance.new("Part")
	mainPart.Name = "LeaderboardMain"
	mainPart.Size = LEADERBOARD_CONFIG.SIZE
	mainPart.Position = LEADERBOARD_CONFIG.POSITION
	mainPart.Anchored = true
	mainPart.CanCollide = false
	mainPart.BrickColor = LEADERBOARD_CONFIG.BACKGROUND_COLOR
	mainPart.Material = Enum.Material.SmoothPlastic
	mainPart.TopSurface = Enum.SurfaceType.Smooth
	mainPart.BottomSurface = Enum.SurfaceType.Smooth
	mainPart.Parent = Workspace

	-- Add corners for visual appeal
	local cornerSize = 0.5
	local corners = {}
	for i = 1, 4 do
		local corner = Instance.new("Part")
		corner.Name = "Corner" .. i
		corner.Size = Vector3.new(cornerSize, cornerSize, cornerSize + 0.1)
		corner.BrickColor = LEADERBOARD_CONFIG.FRAME_COLOR
		corner.Material = Enum.Material.Neon
		corner.Anchored = true
		corner.CanCollide = false
		corner.TopSurface = Enum.SurfaceType.Smooth
		corner.BottomSurface = Enum.SurfaceType.Smooth
		corner.Parent = mainPart

		-- Position corners
		local offsetX = (LEADERBOARD_CONFIG.SIZE.X / 2 - cornerSize / 2) * (i % 2 == 1 and -1 or 1)
		local offsetY = (LEADERBOARD_CONFIG.SIZE.Y / 2 - cornerSize / 2) * (i <= 2 and -1 or 1)
		corner.Position = Vector3.new(offsetX, offsetY, 0.1)

		table.insert(corners, corner)
	end

	-- Create frame for the leaderboard display
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "LeaderboardDisplay"
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 50
	surfaceGui.Active = false -- Make it non-interactive
	surfaceGui.Parent = mainPart

	-- Create main frame
	local frame = Instance.new("Frame")
	frame.Name = "MainFrame"
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.Position = UDim2.new(0, 0, 0, 0)
	frame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.05)
	frame.BorderSizePixel = 2
	frame.BorderColor3 = LEADERBOARD_CONFIG.FRAME_COLOR.Color
	frame.Parent = surfaceGui

	-- Add gradient background
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.1, 0.1, 0.15)),
		ColorSequenceKeypoint.new(0.5, Color3.new(0.05, 0.05, 0.1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.1, 0.1, 0.15))
	})
	gradient.Rotation = 90
	gradient.Parent = frame

	-- Create header
	local headerFrame = Instance.new("Frame")
	headerFrame.Name = "HeaderFrame"
	headerFrame.Size = UDim2.new(1, -10, 0, 60)
	headerFrame.Position = UDim2.new(0, 5, 0, 5)
	headerFrame.BackgroundColor3 = LEADERBOARD_CONFIG.HEADER_COLOR.Color
	headerFrame.BorderSizePixel = 0
	headerFrame.Parent = frame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 8)
	headerCorner.Parent = headerFrame

	local headerLabel = Instance.new("TextLabel")
	headerLabel.Name = "HeaderLabel"
	headerLabel.Size = UDim2.new(1, 0, 1, 0)
	headerLabel.Position = UDim2.new(0, 0, 0, 0)
	headerLabel.BackgroundTransparency = 1
	headerLabel.Font = LEADERBOARD_CONFIG.FONT
	headerLabel.Text = LEADERBOARD_CONFIG.HEADER_TEXT
	headerLabel.TextColor3 = LEADERBOARD_CONFIG.HEADER_TEXT_COLOR
	headerLabel.TextSize = 28
	headerLabel.TextStrokeTransparency = 0
	headerLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	headerLabel.Parent = headerFrame

	-- Create scrolling frame for entries
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "EntriesFrame"
	scrollingFrame.Size = UDim2.new(1, -10, 1, -75)
	scrollingFrame.Position = UDim2.new(0, 5, 0, 70)
	scrollingFrame.BackgroundColor3 = Color3.new(0, 0, 0)
	scrollingFrame.BackgroundTransparency = 0.3
	scrollingFrame.BorderSizePixel = 1
	scrollingFrame.BorderColor3 = LEADERBOARD_CONFIG.FRAME_COLOR.Color
	scrollingFrame.ScrollBarThickness = 8
	scrollingFrame.Parent = frame

	local scrollingCorner = Instance.new("UICorner")
	scrollingCorner.CornerRadius = UDim.new(0, 6)
	scrollingCorner.Parent = scrollingFrame

	-- Create layout for entries
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 5)
	layout.Parent = scrollingFrame

	-- Create folder for entry labels
	local entriesFolder = Instance.new("Folder")
	entriesFolder.Name = "Entries"
	entriesFolder.Parent = scrollingFrame

	-- Add click detector for interaction (optional)
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.Name = "LeaderboardClick"
	clickDetector.MaxActivationDistance = 50
	clickDetector.Parent = mainPart

	clickDetector.MouseClick:Connect(function(player)
		print(player.Name .. " clicked the leaderboard")
		-- Could add interactions like opening detailed view, playing sound, etc.
	end)

	-- Store references
	leaderboardModel = mainPart
	leaderboardFrame = frame
	entriesFolder = entriesFolder

	return mainPart
end

local function createLeaderboardEntry(rank, data)
	local entryFrame = Instance.new("Frame")
	entryFrame.Name = "Entry_" .. rank
	entryFrame.Size = UDim2.new(1, -10, 0, 35)
	entryFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
	entryFrame.BackgroundTransparency = rank % 2 == 0 and 0.2 or 0
	entryFrame.BorderSizePixel = 1
	entryFrame.BorderColor3 = Color3.new(0.3, 0.3, 0.3)
	entryFrame.LayoutOrder = rank
	entryFrame.Parent = entriesFolder

	local entryCorner = Instance.new("UICorner")
	entryCorner.CornerRadius = UDim.new(0, 4)
	entryCorner.Parent = entryFrame

	-- Rank label with trophy
	local rankLabel = Instance.new("TextLabel")
	rankLabel.Name = "RankLabel"
	rankLabel.Size = UDim2.new(0, 40, 1, 0)
	rankLabel.Position = UDim2.new(0, 5, 0, 0)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Font = LEADERBOARD_CONFIG.FONT
	rankLabel.Text = TROPHY_EMOJIS[rank] or tostring(rank)
	rankLabel.TextSize = 20
	rankLabel.TextColor3 = rank == 1 and LEADERBOARD_CONFIG.HEADER_TEXT_COLOR or
						  rank == 2 and LEADERBOARD_CONFIG.SECOND_PLACE_COLOR or
						  rank == 3 and LEADERBOARD_CONFIG.THIRD_PLACE_COLOR or
						  LEADERBOARD_CONFIG.ENTRY_TEXT_COLOR
	rankLabel.TextStrokeTransparency = 0.3
	rankLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	rankLabel.Parent = entryFrame

	-- Donor name label
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(0, 150, 1, 0)
	nameLabel.Position = UDim2.new(0, 50, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = LEADERBOARD_CONFIG.FONT
	nameLabel.Text = data.donor_name
	nameLabel.TextSize = 16
	nameLabel.TextColor3 = LEADERBOARD_CONFIG.ENTRY_TEXT_COLOR
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextStrokeTransparency = 0.5
	nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	nameLabel.Parent = entryFrame

	-- Amount label
	local amountLabel = Instance.new("TextLabel")
	amountLabel.Name = "AmountLabel"
	amountLabel.Size = UDim2.new(0, 120, 1, 0)
	amountLabel.Position = UDim2.new(1, -125, 0, 0)
	amountLabel.BackgroundTransparency = 1
	amountLabel.Font = LEADERBOARD_CONFIG.FONT
	amountLabel.Text = data.formattedAmount
	amountLabel.TextSize = 16
	amountLabel.TextColor3 = LEADERBOARD_CONFIG.AMOUNT_COLOR or Color3.new(0.2, 1, 0.2)
	amountLabel.TextXAlignment = Enum.TextXAlignment.Right
	amountLabel.TextStrokeTransparency = 0.5
	amountLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	amountLabel.Parent = entryFrame

	-- Donation count (small text)
	local countLabel = Instance.new("TextLabel")
	countLabel.Name = "CountLabel"
	countLabel.Size = UDim2.new(0, 60, 1, 0)
	countLabel.Position = UDim2.new(1, -190, 0, 0)
	countLabel.BackgroundTransparency = 1
	countLabel.Font = Enum.Font.SourceSansItalic
	countLabel.Text = "(" .. data.donation_count .. ")"
	countLabel.TextSize = 12
	countLabel.TextColor3 = Color3.new(0.7, 0.7, 0.7)
	countLabel.TextXAlignment = Enum.TextXAlignment.Right
	countLabel.Parent = entryFrame

	-- Hover effect
	local originalBg = entryFrame.BackgroundColor3
	entryFrame.MouseEnter:Connect(function()
		TweenService:Create(entryFrame, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
		}):Play()
	end)

	entryFrame.MouseLeave:Connect(function()
		TweenService:Create(entryFrame, TweenInfo.new(0.2), {
			BackgroundColor3 = originalBg
		}):Play()
	end)

	return entryFrame
end

local function updateLeaderboardDisplay(leaderboardData)
	if not leaderboardModel or not entriesFolder or isUpdating then
		return
	end

	isUpdating = true

	-- Clear existing entries
	for _, child in pairs(entriesFolder:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	-- Create new entries
	for i, entry in ipairs(leaderboardData) do
		if i <= LEADERBOARD_CONFIG.MAX_ENTRIES then
			local entryFrame = createLeaderboardEntry(i, entry)

			-- Animate entry appearance
			entryFrame.Position = UDim2.new(-1, 0, 0, 0)
			local slideIn = TweenService:Create(entryFrame, TweenInfo.new(
				LEADERBOARD_CONFIG.ANIMATION_DURATION,
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			), {
				Position = UDim2.new(0, 0, 0, 0)
			})

			-- Stagger animations
			task.delay((i - 1) * 0.1, function()
				slideIn:Play()
			end)
		end
	end

	-- Update scrolling frame canvas size
	local entriesFrame = entriesFolder.Parent
	local totalHeight = #leaderboardData * 40 -- 35 height + 5 padding
	entriesFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(totalHeight, entriesFrame.AbsoluteSize.Y))

	isUpdating = false
	print("Leaderboard display updated with " .. #leaderboardData .. " entries")
end

local function onLeaderboardUpdate(leaderboardData)
	print("Received leaderboard update for 3D display")
	updateLeaderboardDisplay(leaderboardData)
end

local function autoRefresh()
	-- Request leaderboard refresh (this would be implemented if needed)
	-- For now, the server handles sending updates automatically
end

-- Initialize
local function initialize()
	print("Initializing 3D Leaderboard Display...")

	-- Create the leaderboard model
	leaderboardModel = createLeaderboardModel()

	-- Connect to leaderboard updates
	leaderboardEvent.OnClientEvent:Connect(onLeaderboardUpdate)

	-- Set up auto-refresh
	task.spawn(function()
		while true do
			task.wait(LEADERBOARD_CONFIG.REFRESH_INTERVAL)
			autoRefresh()
		end
	end)

	print("3D Leaderboard Display initialized successfully")
end

-- Clean up function
local function cleanup()
	if leaderboardModel then
		leaderboardModel:Destroy()
		leaderboardModel = nil
		leaderboardFrame = nil
		entriesFolder = nil
	end
end

-- Initialize when game loads
initialize()

-- Clean up when script is removed or game ends
game:BindToClose(function()
	cleanup()
end)