-- 3D Leaderboard Part for Workspace
-- This script should be placed on a Part in the Workspace

-- Configuration
local Config = {
	-- Display settings
	HEADER_TEXT = "🏆 TOP DONORS 🏆",
	MAX_ENTRIES = 10,
	REFRESH_INTERVAL = 30, -- seconds

	-- Colors
	BACKGROUND_COLOR = Color3.new(0.05, 0.05, 0.1),
	HEADER_COLOR = Color3.new(0.8, 0.2, 0.2),
	ENTRY_ALTERNATE_COLOR = Color3.new(0.1, 0.1, 0.15),

	-- Text styling
	HEADER_TEXT_SIZE = 24,
	ENTRY_TEXT_SIZE = 14,
	TEXT_COLOR = Color3.new(1, 1, 1),

	-- Animation
	ANIMATION_DURATION = 0.5,
}

-- Trophy emojis for ranks
local TROPHY_EMOJIS = {
	"🥇", "🥈", "🥉", "4️⃣", "5️⃣",
	"6️⃣", "7️⃣", "8️⃣", "9️⃣", "🔟"
}

-- Services
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Get the part this script is attached to
local part = script.Parent
if not part or not part:IsA("Part") then
	error("This script must be placed on a Part in the Workspace")
end

-- Configure the part
part.Anchored = true
part.CanCollide = false
part.Transparency = 0.3
part.Material = Enum.Material.ForceField
part.BrickColor = BrickColor.new("Dark stone grey")

-- Create SurfaceGui on the front face
local surfaceGui = Instance.new("SurfaceGui")
surfaceGui.Name = "LeaderboardDisplay"
surfaceGui.Face = Enum.NormalId.Front
surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
surfaceGui.PixelsPerStud = 50
surfaceGui.Active = false
surfaceGui.Parent = part

-- Main frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(1, 0, 1, 0)
mainFrame.Position = UDim2.new(0, 0, 0, 0)
mainFrame.BackgroundColor3 = Config.BACKGROUND_COLOR
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Config.HEADER_COLOR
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

-- Header frame
local headerFrame = Instance.new("Frame")
headerFrame.Name = "Header"
headerFrame.Size = UDim2.new(1, -10, 0, 50)
headerFrame.Position = UDim2.new(0, 5, 0, 5)
headerFrame.BackgroundColor3 = Config.HEADER_COLOR
headerFrame.BorderSizePixel = 0
headerFrame.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 8)
headerCorner.Parent = headerFrame

local headerLabel = Instance.new("TextLabel")
headerLabel.Name = "HeaderLabel"
headerLabel.Size = UDim2.new(1, 0, 1, 0)
headerLabel.Position = UDim2.new(0, 0, 0, 0)
headerLabel.BackgroundTransparency = 1
headerLabel.Font = Enum.Font.SourceSansBold
headerLabel.Text = Config.HEADER_TEXT
headerLabel.TextColor3 = Config.TEXT_COLOR
headerLabel.TextSize = Config.HEADER_TEXT_SIZE
headerLabel.TextStrokeTransparency = 0
headerLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
headerLabel.Parent = headerFrame

-- Entries container
local entriesContainer = Instance.new("Frame")
entriesContainer.Name = "EntriesContainer"
entriesContainer.Size = UDim2.new(1, -10, 1, -65)
entriesContainer.Position = UDim2.new(0, 5, 0, 60)
entriesContainer.BackgroundTransparency = 1
entriesContainer.Parent = mainFrame

-- Layout for entries
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 2)
layout.Parent = entriesContainer

-- Function to create leaderboard entry
local function createEntry(rank, data)
	local entryFrame = Instance.new("Frame")
	entryFrame.Name = "Entry" .. rank
	entryFrame.Size = UDim2.new(1, 0, 0, 30)
	entryFrame.BackgroundColor3 = rank % 2 == 0 and Config.ENTRY_ALTERNATE_COLOR or Config.BACKGROUND_COLOR
	entryFrame.BorderSizePixel = 1
	entryFrame.BorderColor3 = Color3.new(0.3, 0.3, 0.3)
	entryFrame.LayoutOrder = rank
	entryFrame.Parent = entriesContainer

	local entryCorner = Instance.new("UICorner")
	entryCorner.CornerRadius = UDim.new(0, 4)
	entryCorner.Parent = entryFrame

	-- Rank label
	local rankLabel = Instance.new("TextLabel")
	rankLabel.Name = "Rank"
	rankLabel.Size = UDim2.new(0, 35, 1, 0)
	rankLabel.Position = UDim2.new(0, 5, 0, 0)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Font = Enum.Font.SourceSansBold
	rankLabel.Text = TROPHY_EMOJIS[rank] or tostring(rank)
	rankLabel.TextSize = 16
	rankLabel.TextColor3 = rank == 1 and Color3.new(1, 0.8, 0) or -- Gold
						  rank == 2 and Color3.new(0.8, 0.8, 0.8) or -- Silver
						  rank == 3 and Color3.new(0.8, 0.6, 0.2) or -- Bronze
						  Config.TEXT_COLOR
	rankLabel.TextStrokeTransparency = 0.5
	rankLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	rankLabel.Parent = entryFrame

	-- Donor name label
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Name"
	nameLabel.Size = UDim2.new(0, 200, 1, 0)
	nameLabel.Position = UDim2.new(0, 45, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.SourceSans
	nameLabel.Text = data.donor_name
	nameLabel.TextSize = Config.ENTRY_TEXT_SIZE
	nameLabel.TextColor3 = Config.TEXT_COLOR
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextStrokeTransparency = 0.7
	nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	nameLabel.Parent = entryFrame

	-- Amount label
	local amountLabel = Instance.new("TextLabel")
	amountLabel.Name = "Amount"
	amountLabel.Size = UDim2.new(0, 120, 1, 0)
	amountLabel.Position = UDim2.new(1, -125, 0, 0)
	amountLabel.BackgroundTransparency = 1
	amountLabel.Font = Enum.Font.SourceSansBold
	amountLabel.Text = data.formattedAmount
	amountLabel.TextSize = Config.ENTRY_TEXT_SIZE
	amountLabel.TextColor3 = Color3.new(0.2, 1, 0.2)
	amountLabel.TextXAlignment = Enum.TextXAlignment.Right
	amountLabel.TextStrokeTransparency = 0.5
	amountLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	amountLabel.Parent = entryFrame

	-- Donation count
	local countLabel = Instance.new("TextLabel")
	countLabel.Name = "Count"
	countLabel.Size = UDim2.new(0, 50, 1, 0)
	countLabel.Position = UDim2.new(1, -190, 0, 0)
	countLabel.BackgroundTransparency = 1
	countLabel.Font = Enum.Font.SourceSansItalic
	countLabel.Text = "(" .. data.donation_count .. ")"
	countLabel.TextSize = 10
	countLabel.TextColor3 = Color3.new(0.7, 0.7, 0.7)
	countLabel.TextXAlignment = Enum.TextXAlignment.Right
	countLabel.Parent = entryFrame

	return entryFrame
end

-- Function to update leaderboard
local function updateLeaderboard(leaderboardData)
	-- Clear existing entries
	for _, child in pairs(entriesContainer:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	-- Create new entries
	for i, entry in ipairs(leaderboardData) do
		if i <= Config.MAX_ENTRIES then
			local entryFrame = createEntry(i, entry)

			-- Animate entry appearance
			entryFrame.BackgroundTransparency = 1
			local fadeIn = TweenService:Create(entryFrame, TweenInfo.new(
				Config.ANIMATION_DURATION,
				Enum.EasingStyle.Quad,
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

	print("3D Leaderboard updated with " .. #leaderboardData .. " entries")
end

-- Function to get formatted currency
local function formatCurrency(amount)
	return "Rp " .. tostring(amount):reverse():gsub("%d%d%d", "%1."):reverse():gsub("^%.", "")
end

-- Connect to leaderboard updates
local leaderboardEvent = ReplicatedStorage:WaitForChild("LeaderboardUpdate")
leaderboardEvent.OnClientEvent:Connect(function(leaderboardData)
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

	updateLeaderboard(formattedData)
end)

-- Add click interaction
local clickDetector = Instance.new("ClickDetector")
clickDetector.MaxActivationDistance = 32
clickDetector.Parent = part

clickDetector.MouseClick:Connect(function(player)
	print(player.Name .. " clicked the leaderboard")
	-- Could add sound effect or other interactions here
end)

-- Initialize with empty leaderboard
updateLeaderboard({})

print("3D Leaderboard display initialized")