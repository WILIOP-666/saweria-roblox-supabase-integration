# Roblox Server Polling System Documentation

## Overview
This document describes the Roblox server-side polling system that fetches donation data from Supabase and distributes it to clients.

## Components

### 1. DonationPoller.lua
Main server script that polls Supabase REST API for new donations and leaderboard updates.

### 2. DonationConfig.lua
Configuration file with all customizable settings for the donation system.

## Setup Instructions

### Step 1: Configure Supabase Connection
Edit `DonationConfig.lua` and update these values:

```lua
-- Replace with your actual Supabase project details
SUPABASE_URL = "https://your-project-id.supabase.co",
SUPABASE_ANON_KEY = "your-supabase-anon-key",
```

To get these values:
1. Go to your Supabase project dashboard
2. Navigate to Settings → API
3. Copy the Project URL and anon public key

### Step 2: Enable HTTP Requests
In Roblox Studio:
1. Go to Game Settings
2. Enable "Allow HTTP Requests" (in Security section)
3. Save the game

### Step 3: Place Scripts
- Place `DonationConfig.lua` in `ServerScriptService`
- Place `DonationPoller.lua` in `ServerScriptService`

## Configuration Options

### Supabase Settings
- `SUPABASE_URL`: Your Supabase project URL
- `SUPABASE_ANON_KEY`: Public API key for authentication

### Polling Settings
- `POLLING_INTERVAL`: Seconds between polls (minimum 5 recommended)
- `MAX_RETRIES`: Maximum HTTP request retries
- `RETRY_DELAY`: Seconds between retry attempts

### Display Settings
- `NOTIFICATION_DURATION`: How long notifications show
- `MAX_NOTIFICATION_QUEUE`: Max queued notifications
- `LEADERBOARD_SIZE`: Number of donors to display

### Sound Settings
- `NOTIFICATION_SOUND_ID`: Roblox asset ID for notification sound
- `NOTIFICATION_VOLUME`: Audio volume (0-1)

### UI Settings
- `NOTIFICATION_POSITION`: Screen position for notifications
- `NOTIFICATION_SIZE`: Size of notification frames
- `ANIMATION_DURATION`: Animation speed in seconds

## API Endpoints Used

### Get Unprocessed Donations
```
GET /rest/v1/donations?processed=eq.false&order=timestamp.desc
```
Fetches donations that haven't been processed by Roblox yet.

### Get Leaderboard
```
GET /rest/v1/leaderboard?order=total_amount.desc&limit=10
```
Fetches top 10 donors by total amount.

### Mark as Processed
```
PATCH /rest/v1/donations?id=eq.[donation-id]
Body: {"processed": true}
```
Marks donations as processed to prevent duplicate notifications.

## Communication with Clients

### RemoteEvents Created
1. `DonationNotification` - Sends donation data to clients
2. `LeaderboardUpdate` - Sends leaderboard data to clients

### Donation Data Format
```lua
{
    id = "donation-uuid",
    donor_name = "John Doe",
    amount = 50000,
    message = "Good luck!",
    timestamp = "2024-01-15T10:30:00Z",
    formattedAmount = "Rp 50.000"
}
```

### Leaderboard Data Format
```lua
{
    rank = 1,
    donor_name = "John Doe",
    total_amount = 150000,
    donation_count = 3,
    last_donation = "2024-01-15T10:30:00Z",
    formattedAmount = "Rp 150.000"
}
```

## Error Handling

### HTTP Request Errors
- **401/403**: Authentication issues - check SUPABASE_ANON_KEY
- **429**: Rate limiting - increase POLLING_INTERVAL
- **500+**: Server errors - check Supabase status

### Retry Logic
- Automatically retries failed HTTP requests
- Uses exponential backoff with configurable delay
- Logs retry attempts for debugging

### Connection Issues
- Graceful handling of network interruptions
- Continues polling even after failures
- Automatic reconnection when Supabase is available

## Performance Considerations

### Rate Limits
- Roblox HTTPService: 500 requests/minute per server
- Supabase: Based on your plan limits
- Recommended polling interval: 10+ seconds

### Memory Management
- Donation data is not stored long-term in memory
- Immediate distribution to clients prevents server buildup
- Configurable queue limits prevent memory issues

### Network Optimization
- JSON responses are parsed and data immediately distributed
- Minimal data transfer with specific API queries
- Efficient string formatting for currency display

## Security Features

### API Key Protection
- Uses anon key (not service role key) for read operations
- Server-side processing prevents client access to sensitive data
- No direct database access from clients

### Data Validation
- Validates HTTP response codes before processing
- JSON parsing with error handling
- Type checking for all received data

### Request Signing
- Uses proper Bearer token authentication
- HTTPS encrypted communication
- No sensitive data exposed in logs

## Monitoring and Debugging

### Logging System
- Configurable debug mode in DonationConfig.lua
- Logs important events and errors
- Request/response logging for troubleshooting

### Key Log Messages
- `[DonationPoller] Fetching X unprocessed donations`
- `[DonationPoller] Fetched leaderboard with X entries`
- `[DonationPoller] Marked X donations as processed`
- `[DonationPoller] HTTP Error: STATUS_CODE - MESSAGE`

### Debug Mode
Enable in `DonationConfig.lua`:
```lua
DEBUG_MODE = true
```

This enables verbose logging for:
- HTTP request details
- JSON parsing steps
- Client communication events
- Error stack traces

## Testing

### Local Testing
1. Test with a test Supabase project
2. Insert sample donation data via SQL Editor
3. Run script in Roblox Studio and check Output

### Monitoring Output
Look for these messages in Roblox Studio Output:
- `Donation Poller starting...`
- `Starting donation poll...`
- `Processing X new donations`
- `Poll cycle completed`

### Common Issues and Solutions

#### No donations received
- Check SUPABASE_URL and SUPABASE_ANON_KEY in config
- Verify HTTP requests are enabled in Game Settings
- Check Supabase database has unprocessed donations

#### HTTP 401/403 errors
- Verify SUPABASE_ANON_KEY is correct
- Check Supabase project allows anon access
- Ensure RLS policies permit read operations

#### Performance issues
- Increase POLLING_INTERVAL if hitting rate limits
- Check server memory usage with large donation volumes
- Monitor network bandwidth usage

## Production Deployment

### Before Publishing
1. Test with real Supabase project
2. Verify all configuration values
3. Test with multiple players
4. Monitor performance during testing

### Recommended Settings for Production
```lua
POLLING_INTERVAL = 15, -- Conservative polling
MAX_RETRIES = 5, -- More retries for reliability
DEBUG_MODE = false, -- Disable verbose logging
NOTIFICATION_VOLUME = 0.3, -- Lower volume for multiple players
```

### Scaling Considerations
- Multiple game servers will poll independently
- Consider implementing server coordination for large games
- Monitor Supabase usage limits with high player counts
- Consider caching leaderboard data for very frequent updates