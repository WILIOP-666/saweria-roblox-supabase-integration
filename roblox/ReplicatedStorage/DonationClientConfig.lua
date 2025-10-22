-- Client-side Configuration for Donation Notification System
-- Customize the appearance and behavior of donation notifications

local DonationsClient = {
	-- Notification Appearance
	BACKGROUND_COLOR = Color3.new(0.1, 0.1, 0.1),
	BACKGROUND_GRADIENT_COLOR = Color3.new(0.2, 0.2, 0.2),
	CORNER_RADIUS = 12,

	-- Text Colors
	NAME_COLOR = Color3.new(1, 1, 1),
	AMOUNT_COLOR = Color3.new(0.2, 1, 0.2),
	MESSAGE_COLOR = Color3.new(0.8, 0.8, 0.8),
	TIME_COLOR = Color3.new(0.6, 0.6, 0.6),

	-- Text Fonts
	NAME_FONT = Enum.Font.SourceSansBold,
	AMOUNT_FONT = Enum.Font.SourceSansBold,
	MESSAGE_FONT = Enum.Font.SourceSans,
	TIME_FONT = Enum.Font.SourceSansItalic,

	-- Text Sizes
	NAME_TEXT_SIZE = 18,
	AMOUNT_TEXT_SIZE = 22,
	MESSAGE_TEXT_SIZE = 14,
	TIME_TEXT_SIZE = 12,

	-- Animation Settings
	ANIMATION_DURATION = 0.5,
	NOTIFICATION_DURATION = 5, -- seconds before auto-hide
	NOTIFICATION_POSITION = UDim2.new(0.7, 0, 0.2, 0),
	NOTIFICATION_SIZE = UDim2.new(0, 300, 0, 100),

	-- Close Button
	CLOSE_BUTTON_COLOR = Color3.new(0.8, 0.2, 0.2),
	CLOSE_BUTTON_HOVER_COLOR = Color3.new(1, 0.3, 0.3),
	CLOSE_BUTTON_TEXT_COLOR = Color3.new(1, 1, 1),

	-- Sound Settings
	ENABLE_SOUND = true,
	NOTIFICATION_SOUND_ID = "rbxassetid://1813845624", -- Default "ding" sound
	NOTIFICATION_VOLUME = 0.5,

	-- Queue Settings
	MAX_NOTIFICATION_QUEUE = 10,
	QUEUE_DELAY = 0.5, -- seconds between notifications

	-- Debug Settings
	DEBUG_MODE = false,

	-- Theme Presets (uncomment to use)
	-- PRESET = "dark", -- Options: "dark", "light", "colorful", "minimal"
}

-- Theme Presets
local THEMES = {
	dark = {
		BACKGROUND_COLOR = Color3.new(0.1, 0.1, 0.1),
		BACKGROUND_GRADIENT_COLOR = Color3.new(0.2, 0.2, 0.2),
		NAME_COLOR = Color3.new(1, 1, 1),
		AMOUNT_COLOR = Color3.new(0.2, 1, 0.2),
		MESSAGE_COLOR = Color3.new(0.8, 0.8, 0.8),
		TIME_COLOR = Color3.new(0.6, 0.6, 0.6)
	},

	light = {
		BACKGROUND_COLOR = Color3.new(0.95, 0.95, 0.95),
		BACKGROUND_GRADIENT_COLOR = Color3.new(0.85, 0.85, 0.85),
		NAME_COLOR = Color3.new(0.1, 0.1, 0.1),
		AMOUNT_COLOR = Color3.new(0, 0.5, 0),
		MESSAGE_COLOR = Color3.new(0.3, 0.3, 0.3),
		TIME_COLOR = Color3.new(0.5, 0.5, 0.5)
	},

	colorful = {
		BACKGROUND_COLOR = Color3.new(0.1, 0.05, 0.2),
		BACKGROUND_GRADIENT_COLOR = Color3.new(0.3, 0.1, 0.4),
		NAME_COLOR = Color3.new(1, 0.9, 0.3),
		AMOUNT_COLOR = Color3.new(0.3, 1, 0.8),
		MESSAGE_COLOR = Color3.new(0.9, 0.9, 0.9),
		TIME_COLOR = Color3.new(0.7, 0.7, 0.7)
	},

	minimal = {
		BACKGROUND_COLOR = Color3.new(0, 0, 0),
		BACKGROUND_GRADIENT_COLOR = Color3.new(0.1, 0.1, 0.1),
		NAME_COLOR = Color3.new(1, 1, 1),
		AMOUNT_COLOR = Color3.new(1, 1, 1),
		MESSAGE_COLOR = Color3.new(0.8, 0.8, 0.8),
		TIME_COLOR = Color3.new(0.5, 0.5, 0.5)
	}
}

-- Apply theme preset if specified
local function applyTheme(themeName)
	local theme = THEMES[themeName]
	if theme then
		for key, value in pairs(theme) do
			DonationsClient[key] = value
		end
		print("Applied theme: " .. themeName)
	else
		warn("Theme not found: " .. tostring(themeName))
	end
end

-- Auto-apply preset if specified
if DonationsClient.PRESET then
	applyTheme(DonationsClient.PRESET)
end

-- Helper function to get screen-safe position
function DonationsClient:GetSafePosition(basePosition)
	local screenSize = workspace.CurrentCamera.ViewportSize
	local notificationWidth = self.NOTIFICATION_SIZE.X.Offset
	local notificationHeight = self.NOTIFICATION_SIZE.Y.Offset

	local safeX = math.max(0, math.min(basePosition.X.Scale * screenSize.X + basePosition.X.Offset,
										screenSize.X - notificationWidth))
	local safeY = math.max(0, math.min(basePosition.Y.Scale * screenSize.Y + basePosition.Y.Offset,
										screenSize.Y - notificationHeight))

	return UDim2.new(0, safeX, 0, safeY)
end

-- Helper function to validate configuration
function DonationsClient:ValidateConfig()
	local errors = {}

	if self.NOTIFICATION_DURATION < 1 then
		table.insert(errors, "NOTIFICATION_DURATION should be at least 1 second")
	end

	if self.ANIMATION_DURATION < 0.1 then
		table.insert(errors, "ANIMATION_DURATION should be at least 0.1 seconds")
	end

	if self.MAX_NOTIFICATION_QUEUE < 1 then
		table.insert(errors, "MAX_NOTIFICATION_QUEUE should be at least 1")
	end

	if self.NOTIFICATION_VOLUME < 0 or self.NOTIFICATION_VOLUME > 1 then
		table.insert(errors, "NOTIFICATION_VOLUME should be between 0 and 1")
	end

	if #errors > 0 then
		warn("Donation Notification Configuration Errors:")
		for _, error in ipairs(errors) do
			warn("  - " .. error)
		end
		return false
	end

	return true
end

-- Helper function for debug logging
function DonationsClient:Debug(message)
	if self.DEBUG_MODE then
		print("[DonationClient] " .. message)
	end
end

-- Auto-validate configuration
if not DonationsClient:ValidateConfig() then
	warn("Please fix configuration errors before using the notification system")
end

return DonationsClient