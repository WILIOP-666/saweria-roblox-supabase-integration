-- Configuration for Saweria-Roblox Donation System
-- Update these values with your Supabase project details

local Donations = {
	-- Supabase Configuration
	SUPABASE_URL = "https://your-project-id.supabase.co",
	SUPABASE_ANON_KEY = "your-supabase-anon-key",

	-- Polling Configuration
	POLLING_INTERVAL = 10, -- seconds between polls
	MAX_RETRIES = 3, -- maximum HTTP request retries
	RETRY_DELAY = 5, -- seconds between retries

	-- Display Configuration
	NOTIFICATION_DURATION = 5, -- seconds to show notification
	MAX_NOTIFICATION_QUEUE = 10, -- max notifications in queue
	LEADERBOARD_SIZE = 10, -- number of donors to show on leaderboard

	-- Sound Configuration
	NOTIFICATION_SOUND_ID = "rbxassetid://1813845624", -- Default "ding" sound
	NOTIFICATION_VOLUME = 0.5, -- Volume level (0-1)

	-- UI Configuration
	NOTIFICATION_POSITION = UDim2.new(0.7, 0, 0.2, 0), -- Position on screen
	NOTIFICATION_SIZE = UDim2.new(0, 300, 0, 120), -- Size of notification frame
	ANIMATION_DURATION = 0.5, -- Animation duration in seconds

	-- Debug Configuration
	DEBUG_MODE = false, -- Set to true for verbose logging
	HTTP_REQUEST_TIMEOUT = 30, -- seconds
}

-- Helper function to get formatted currency
function Donations:FormatCurrency(amount)
	-- Format as Indonesian Rupiah
	return "Rp " .. tostring(amount):reverse():gsub("%d%d%d", "%1."):reverse():gsub("^%.", "")
end

-- Helper function to log messages (if debug mode is enabled)
function Donations:Log(message)
	if self.DEBUG_MODE then
		print("[Donations] " .. message)
	end
end

-- Validate configuration
function Donations:ValidateConfig()
	local errors = {}

	if not self.SUPABASE_URL or self.SUPABASE_URL == "https://your-project-id.supabase.co" then
		table.insert(errors, "SUPABASE_URL must be configured")
	end

	if not self.SUPABASE_ANON_KEY or self.SUPABASE_ANON_KEY == "your-supabase-anon-key" then
		table.insert(errors, "SUPABASE_ANON_KEY must be configured")
	end

	if self.POLLING_INTERVAL < 5 then
		table.insert(errors, "POLLING_INTERVAL should be at least 5 seconds to avoid rate limits")
	end

	if #errors > 0 then
		warn("Donation System Configuration Errors:")
		for _, error in ipairs(errors) do
			warn("  - " .. error)
		end
		return false
	end

	return true
end

-- Auto-validate configuration when script loads
if not Donations:ValidateConfig() then
	warn("Please fix configuration errors before using the donation system")
end

return Donations