-- 3D Leaderboard Creator
-- Automatically creates and manages the 3D leaderboard display in the workspace

-- Configuration
local Config = {
	-- Position where the leaderboard will be created
	LEADERBOARD_POSITION = Vector3.new(0, 15, -20),
	LEADERBOARD_SIZE = Vector3.new(12, 10, 1),

	-- Display settings
	HEADER_TEXT = "🏆 TOP DONORS 🏆",
	MAX_ENTRIES = 10,
	PIXELS_PER_STUD = 50,

	-- Visual settings
	BACKGROUND_COLOR = Color3.new(0.05, 0.05, 0.1),
	HEADER_COLOR = Color3.new(0.8, 0.2, 0.2),
	BORDER_COLOR = Color3.new(0.3, 0.3, 0.3),
	TEXT_COLOR = Color3.new(1, 1, 1),
	AMOUNT_COLOR = Color3.new(0.2, 1, 0.2),

	-- Animation
	ANIMATION_DURATION = 0.5,
	UPDATE_INTERVAL = 30, -- seconds between automatic updates
}

-- Services
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebrisService = game:GetService("Debris")

-- Remote Event
local leaderboardEvent = ReplicatedStorage:WaitForChild("LeaderboardUpdate")

-- Leaderboard components
local leaderboardPart = nil
local surfaceGui = nil
local entriesContainer = nil
local isUpdating = false

-- Trophy emojis for ranks
local TROPHY_EMOJIS = {
	"🥇", "🥈", "🥉", "4️⃣", "5️⃣",
	"6️⃣", "7️⃣", "8️⃣", "9️⃣", "🔟"
}

-- Utility functions
local function formatCurrency(amount)
	return "Rp " .. tostring(amount):reverse():gsub("%d%d%d", "%1."):reverse():gsub("^%.", "")
end

local function createLeaderboardPart()
	-- Remove existing leaderboard if it exists
	local existingLeaderboard = Workspace:FindFirstChild("DonationLeaderboard")
	if existingLeaderboard then
		existingLeaderboard:Destroy()
	end

	-- Create main part
	local part = Instance.new("Part")
	part.Name = "DonationLeaderboard"
	part.Size = Config.LEADERBOARD_SIZE
	part.Position = Config.LEADERBOARD_POSITION
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 0.1
	part.Material = Enum.Material.ForceField
	part.BrickColor = BrickColor.new("Dark stone grey")
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = Workspace

	-- Add glowing effect for visibility
	local glow = Instance.new("PointLight")
	glow.Name = "LeaderboardGlow"
	glow.Color = Config.HEADER_COLOR
	glow.Brightness = 0.5
	glow.Range = 20
	glow.Enabled = true
	glow.Parent = part

	-- Add selection box for visibility
	local selectionBox = Instance.new("SelectionBox")
	selectionBox.Name = "LeaderboardSelectionBox"
	selectionBox.Adornee = part
	selectionBox.LineThickness = 0.05
	selectionBox.Color3 = Config.BORDER_COLOR
	selectionBox.SurfaceColor3 = Config.BORDER_COLOR
	selectionBox.Visible = true
	selectionBox.Parent = part

	-- Create click detector for interaction
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.Name = "LeaderboardClickDetector"
	clickDetector.MaxActivationDistance = 50
	clickDetector.Parent = part

	clickDetector.MouseClick:Connect(function(player)
		print(player.Name .. " clicked the donation leaderboard")
		-- Could add more interactions here
	end)

	-- Create SurfaceGui
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "LeaderboardDisplay"
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = Config.PIXELS_PER_STUD
	surfaceGui.Active = false
	surfaceGui.Parent = part

	-- Create main frame
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(1, 0, 1, 0)
	mainFrame.Position = UDim2.new(0, 0, 0, 0)
	mainFrame.BackgroundColor3 = Config.BACKGROUND_COLOR
	mainFrame.BorderSizePixel = 3
	mainFrame.BorderColor3 = Config.BORDER_COLOR
	mainFrame.Parent = surfaceGui

	-- Add gradient background
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.1, 0.1, 0.15)),
		ColorSequenceKeypoint.new(0.5, Config.BACKGROUND_COLOR),
		ColorSequenceKeypoint.new(1, Color3.new(0.1, 0.1, 0.15))
	})
	gradient.Rotation = 90
	gradient.Parent = mainFrame

	-- Create header
	local headerFrame = Instance.new("Frame")
	headerFrame.Name = "HeaderFrame"
	headerFrame.Size = UDim2.new(1, -10, 0, 60)
	headerFrame.Position = UDim2.new(0, 5, 0, 5)
	headerFrame.BackgroundColor3 = Config.HEADER_COLOR
	headerFrame.BorderSizePixel = 0
	headerFrame.Parent = mainFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 10)
	headerCorner.Parent = headerFrame

	local headerLabel = Instance.new("TextLabel")
	headerLabel.Name = "HeaderLabel"
	headerLabel.Size = UDim2.new(1, 0, 1, 0)
	headerLabel.Position = UDim2.new(0, 0, 0, 0)
	headerLabel.BackgroundTransparency = 1
	headerLabel.Font = Enum.Font.SourceSansBold
	headerLabel.Text = Config.HEADER_TEXT
	headerLabel.TextColor3 = Config.TEXT_COLOR
	headerLabel.TextSize = 28
	headerLabel.TextStrokeTransparency = 0
	headerLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	headerLabel.Parent = headerFrame

	-- Create entries container
	local entriesContainer = Instance.new("ScrollingFrame")
	entriesContainer.Name = "EntriesContainer"
	entriesContainer.Size = UDim2.new(1, -10, 1, -75)
	entriesContainer.Position = UDim2.new(0, 5, 0, 70)
	entriesContainer.BackgroundColor3 = Color3.new(0, 0, 0)
	entriesContainer.BackgroundTransparency = 0.5
	entriesContainer.BorderSizePixel = 1
	entriesContainer.BorderColor3 = Config.BORDER_COLOR
	entriesContainer.ScrollBarThickness = 8
	entriesContainer.ScrollBarImageColor3 = Config.BORDER_COLOR
	entriesContainer.Parent = mainFrame

	local containerCorner = Instance.new("UICorner")
	containerCorner.CornerRadius = UDim.new(0, 8)
	containerCorner.Parent = entriesContainer

	-- Add layout for entries
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 3)
	layout.Parent = entriesContainer

	-- Store references
	leaderboardPart = part
	surfaceGui = surfaceGui
	entriesContainer = entriesContainer

	print("3D Leaderboard part created at position:", Config.LEADERBOARD_POSITION)
	return part
end

local function createLeaderboardEntry(rank, data)
	local entryFrame = Instance.new("Frame")
	entryFrame.Name = "Entry_" .. rank
	entryFrame.Size = UDim2.new(1, -6, 0, 35)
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
	rankLabel.Size = UDim2.new(0, 45, 1, 0)
	rankLabel.Position = UDim2.new(0, 8, 0, 0)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Font = Enum.Font.SourceSansBold
	rankLabel.Text = TROPHY_EMOJIS[rank] or tostring(rank)
	rankLabel.TextSize = 20
	rankLabel.TextColor3 = rank == 1 and Color3.new(1, 0.8, 0) or -- Gold
						  rank == 2 and Color3.new(0.8, 0.8, 0.8) or -- Silver
						  rank == 3 and Color3.new(0.8, 0.6, 0.2) or -- Bronze
						  Config.TEXT_COLOR
	rankLabel.TextStrokeTransparency = 0.3
	rankLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	rankLabel.Parent = entryFrame

	-- Donor name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(0, 250, 1, 0)
	nameLabel.Position = UDim2.new(0, 58, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.SourceSans
	nameLabel.Text = data.donor_name
	nameLabel.TextSize = 16
	nameLabel.TextColor3 = Config.TEXT_COLOR
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextStrokeTransparency = 0.5
	nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	nameLabel.Parent = entryFrame

	-- Donation count
	local countLabel = Instance.new("TextLabel")
	countLabel.Name = "CountLabel"
	countLabel.Size = UDim2.new(0, 60, 1, 0)
	countLabel.Position = UDim2.new(1, -180, 0, 0)
	countLabel.BackgroundTransparency = 1
	countLabel.Font = Enum.Font.SourceSansItalic
	countLabel.Text = "(" .. data.donation_count .. " donations)"
	countLabel.TextSize = 12
	countLabel.TextColor3 = Color3.new(0.7, 0.7, 0.7)
	countLabel.TextXAlignment = Enum.TextXAlignment.Right
	countLabel.Parent = entryFrame

	-- Amount
	local amountLabel = Instance.new("TextLabel")
	amountLabel.Name = "AmountLabel"
	amountLabel.Size = UDim2.new(0, 160, 1, 0)
	amountLabel.Position = UDim2.new(1, -165, 0, 0)
	amountLabel.BackgroundTransparency = 1
	amountLabel.Font = Enum.Font.SourceSansBold
	amountLabel.Text = data.formattedAmount
	amountLabel.TextSize = 18
	amountLabel.TextColor3 = Config.AMOUNT_COLOR
	amountLabel.TextXAlignment = Enum.TextXAlignment.Right
	amountLabel.TextStrokeTransparency = 0.3
	amountLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	amountLabel.Parent = entryFrame

	return entryFrame
end

local function updateLeaderboardDisplay(leaderboardData)
	if not entriesContainer or isUpdating then
		return
	end

	isUpdating = true

	-- Clear existing entries with animation
	for _, child in pairs(entriesContainer:GetChildren()) do
		if child:IsA("Frame") then
			local fadeOut = TweenService:Create(child, TweenInfo.new(0.2), {
				BackgroundTransparency = 1
			})
			fadeOut.Completed:Connect(function()
				child:Destroy()
			end)
			fadeOut:Play()
		end
	end

	-- Wait for clear animation
	task.wait(0.3)

	-- Create new entries
	for i, entry in ipairs(leaderboardData) do
		if i <= Config.MAX_ENTRIES then
			local entryFrame = createLeaderboardEntry(i, entry)

			-- Animate entry appearance
			entryFrame.BackgroundTransparency = 1
			local fadeIn = TweenService:Create(entryFrame, TweenInfo.new(
				Config.ANIMATION_DURATION,
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			), {
				BackgroundTransparency = 0
			})

			-- Stagger animations
			task.delay((i - 1) * 0.1, function()
				fadeIn:Play()
			end)
		end
	end

	-- Update canvas size
	local totalHeight = math.min(#leaderboardData, Config.MAX_ENTRIES) * 38 -- 35 height + 3 padding
	entriesContainer.CanvasSize = UDim2.new(0, 0, 0, totalHeight)

	isUpdating = false
	print("3D Leaderboard updated with " .. #leaderboardData .. " entries")
end

-- Event handlers
local function onLeaderboardUpdate(leaderboardData)
	print("Received leaderboard update for 3D display")

	-- Format amounts if not already formatted
	local formattedData = {}
	for _, entry in ipairs(leaderboardData) do
		table.insert(formattedData, {
			rank = entry.rank,
			donor_name = entry.donor_name,
			total_amount = entry.total_amount,
			donation_count = entry.donation_count,
			last_donation = entry.last_donation,
			formattedAmount = entry.formattedAmount or formatCurrency(entry.total_amount)
		})
	end

	updateLeaderboardDisplay(formattedData)
end

-- Initialize
local function initialize()
	print("Initializing 3D Leaderboard Creator...")

	-- Create the leaderboard part
	createLeaderboardPart()

	-- Connect to leaderboard updates
	leaderboardEvent.OnClientEvent:Connect(onLeaderboardUpdate)

	-- Set up automatic cleanup of old leaderboards
	game.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("Part") and descendant.Name == "DonationLeaderboard" and descendant ~= leaderboardPart then
			print("Removing duplicate leaderboard part")
			descendant:Destroy()
		end
	end)

	print("3D Leaderboard Creator initialized")
end

-- Initialize the system
initialize()

-- Cleanup on game end
game:BindToClose(function()
	if leaderboardPart then
		leaderboardPart:Destroy()
	end
end)