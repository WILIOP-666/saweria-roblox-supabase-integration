-- Roblox Server Donation Polling System
-- Polls Supabase REST API for new donations and leaderboard data

-- Configuration
local Config = require(script.Parent.DonationConfig)

-- Services
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Create RemoteEvent for client communication
local donationEvent = Instance.new("RemoteEvent")
donationEvent.Name = "DonationNotification"
donationEvent.Parent = ReplicatedStorage

-- Create RemoteEvent for leaderboard updates
local leaderboardEvent = Instance.new("RemoteEvent")
leaderboardEvent.Name = "LeaderboardUpdate"
leaderboardEvent.Parent = ReplicatedStorage

-- Utility functions
local function formatCurrency(amount)
	return Config:FormatCurrency(amount)
end

local function log(message)
	Config:Log(message)
	print("[DonationPoller] " .. message)
end

-- HTTP request wrapper with retry logic
local function makeHttpRequest(url, method, headers, body)
	local attempt = 0

	while attempt < Config.MAX_RETRIES do
		attempt = attempt + 1

		local success, response = pcall(function()
			return HttpService:RequestAsync({
				Url = url,
				Method = method,
				Headers = headers,
				Body = body
			})
		end)

		if success then
			if response.Success then
				return true, response
			else
				log("HTTP Error: " .. response.StatusCode .. " - " .. (response.StatusMessage or "Unknown error"))
				if response.StatusCode == 401 or response.StatusCode == 403 then
					log("Authentication error - check SUPABASE_ANON_KEY")
					return false, response
				end
			end
		else
			log("Request failed: " .. tostring(response))
		end

		if attempt < Config.MAX_RETRIES then
			log("Retrying in " .. Config.RETRY_DELAY .. " seconds... (Attempt " .. attempt .. "/" .. Config.MAX_RETRIES .. ")")
			wait(Config.RETRY_DELAY)
		end
	end

	log("Max retries reached for URL: " .. url)
	return false, nil
end

-- Fetch unprocessed donations from Supabase
local function fetchUnprocessedDonations()
	local url = Config.SUPABASE_URL .. "/rest/v1/donations?processed=eq.false&order=timestamp.desc"
	local headers = {
		apikey = Config.SUPABASE_ANON_KEY,
		Authorization = "Bearer " .. Config.SUPABASE_ANON_KEY,
		["Content-Type"] = "application/json"
	}

	local success, response = makeHttpRequest(url, "GET", headers)

	if not success then
		return nil
	end

	if response.ResponseCode == 200 then
		local success, data = pcall(function()
			return HttpService:JSONDecode(response.Body)
		end)

		if success and type(data) == "table" then
			log("Fetched " .. #data .. " unprocessed donations")
			return data
		else
			log("Failed to parse donations JSON response")
			return nil
		end
	else
		log("Failed to fetch donations. Status: " .. response.ResponseCode)
		return nil
	end
end

-- Fetch leaderboard data from Supabase
local function fetchLeaderboard()
	local url = Config.SUPABASE_URL .. "/rest/v1/leaderboard?order=total_amount.desc&limit=10"
	local headers = {
		apikey = Config.SUPABASE_ANON_KEY,
		Authorization = "Bearer " .. Config.SUPABASE_ANON_KEY,
		["Content-Type"] = "application/json"
	}

	local success, response = makeHttpRequest(url, "GET", headers)

	if not success then
		return nil
	end

	if response.ResponseCode == 200 then
		local success, data = pcall(function()
			return HttpService:JSONDecode(response.Body)
		end)

		if success and type(data) == "table" then
			log("Fetched leaderboard with " .. #data .. " entries")
			return data
		else
			log("Failed to parse leaderboard JSON response")
			return nil
		end
	else
		log("Failed to fetch leaderboard. Status: " .. response.ResponseCode)
		return nil
	end
end

-- Mark donations as processed
local function markDonationsAsProcessed(donationIds)
	if #donationIds == 0 then
		return true
	end

	-- Create IN clause filter (comma-separated IDs)
	local idFilter = "id=eq." .. table.concat(donationIds, "&id=eq.")
	local url = Config.SUPABASE_URL .. "/rest/v1/donations?" .. idFilter

	local headers = {
		apikey = Config.SUPABASE_ANON_KEY,
		Authorization = "Bearer " .. Config.SUPABASE_ANON_KEY,
		["Content-Type"] = "application/json",
		Prefer = "return=representation"
	}

	local body = HttpService:JSONEncode({processed = true})

	local success, response = makeHttpRequest(url, "PATCH", headers, body)

	if success and response.ResponseCode == 200 then
		log("Marked " .. #donationIds .. " donations as processed")
		return true
	else
		log("Failed to mark donations as processed")
		return false
	end
end

-- Send donation notifications to all clients
local function sendDonationNotifications(donations)
	for _, donation in ipairs(donations) do
		-- Format donation data for client
		local donationData = {
			id = donation.id,
			donor_name = donation.donor_name,
			amount = donation.amount,
			message = donation.message or "",
			timestamp = donation.timestamp,
			formattedAmount = formatCurrency(donation.amount)
		}

		-- Send to all players
		for _, player in ipairs(Players:GetPlayers()) do
			local success, error = pcall(function()
				donationEvent:FireClient(player, donationData)
			end)

			if not success then
				log("Failed to send donation notification to " .. player.Name .. ": " .. tostring(error))
			end
		end

		-- Add small delay between notifications to prevent spam
		wait(0.5)
	end
end

-- Send leaderboard updates to all clients
local function sendLeaderboardUpdate(leaderboard)
	-- Format leaderboard data for client
	local leaderboardData = {}
	for i, entry in ipairs(leaderboard) do
		table.insert(leaderboardData, {
			rank = i,
			donor_name = entry.donor_name,
			total_amount = entry.total_amount,
			donation_count = entry.donation_count,
			last_donation = entry.last_donation,
			formattedAmount = formatCurrency(entry.total_amount)
		})
	end

	-- Send to all players
	for _, player in ipairs(Players:GetPlayers()) do
		local success, error = pcall(function()
			leaderboardEvent:FireClient(player, leaderboardData)
		end)

		if not success then
			log("Failed to send leaderboard update to " .. player.Name .. ": " .. tostring(error))
		end
	end
end

-- Main polling loop
local function pollForUpdates()
	log("Starting donation poll...")

	-- Fetch unprocessed donations
	local donations = fetchUnprocessedDonations()

	if donations and #donations > 0 then
		log("Processing " .. #donations .. " new donations")

		-- Send notifications to clients
		sendDonationNotifications(donations)

		-- Collect donation IDs to mark as processed
		local donationIds = {}
		for _, donation in ipairs(donations) do
			table.insert(donationIds, donation.id)
		end

		-- Mark donations as processed
		markDonationsAsProcessed(donationIds)
	else
		log("No new donations found")
	end

	-- Fetch updated leaderboard
	local leaderboard = fetchLeaderboard()

	if leaderboard then
		-- Send leaderboard update to clients
		sendLeaderboardUpdate(leaderboard)
	end

	log("Poll cycle completed")
end

-- Handle new players joining
local function onPlayerAdded(player)
	log("Player joined: " .. player.Name)

	-- Send current leaderboard to new player
	local leaderboard = fetchLeaderboard()
	if leaderboard then
		local leaderboardData = {}
		for i, entry in ipairs(leaderboard) do
			table.insert(leaderboardData, {
				rank = i,
				donor_name = entry.donor_name,
				total_amount = entry.total_amount,
				donation_count = entry.donation_count,
				last_donation = entry.last_donation,
				formattedAmount = formatCurrency(entry.total_amount)
			})
		end

		local success, error = pcall(function()
			leaderboardEvent:FireClient(player, leaderboardData)
		end)

		if not success then
			log("Failed to send leaderboard to new player " .. player.Name .. ": " .. tostring(error))
		end
	end
end

-- Initialize
log("Donation Poller starting...")
log("Supabase URL: " .. Config.SUPABASE_URL)
log("Polling interval: " .. Config.POLLING_INTERVAL .. " seconds")

-- Connect player events
Players.PlayerAdded:Connect(onPlayerAdded)

-- Send initial data to existing players
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

-- Start polling loop
while true do
	local success, error = pcall(pollForUpdates)

	if not success then
		log("Polling error: " .. tostring(error))
	end

	wait(Config.POLLING_INTERVAL)
end