# Roblox Donation Notification System

## Overview
This system displays real-time donation notifications to players in your Roblox game when donations are received through Saweria.

## Components

### Server Scripts (ServerScriptService)
- `DonationConfig.lua` - Server configuration
- `DonationPoller.lua` - Main polling script

### Client Scripts (StarterGui)
- `DonationNotificationHandler.lua` - Client notification display

### Shared Scripts (ReplicatedStorage)
- `DonationClientConfig.lua` - Client appearance configuration

## Installation Steps

### 1. Setup Server Components
1. Place `DonationConfig.lua` in `ServerScriptService`
2. Place `DonationPoller.lua` in `ServerScriptService`
3. Update the configuration values in `DonationConfig.lua` with your Supabase credentials

### 2. Setup Client Components
1. Place `DonationNotificationHandler.lua` in `StarterGui`
2. Place `DonationClientConfig.lua` in `ReplicatedStorage`

### 3. Configure Game Settings
1. In Roblox Studio, go to Game Settings
2. Enable "Allow HTTP Requests" (Security section)
3. Save the game

### 4. Test the System
1. Add test donations to your Supabase database
2. Run the game in Roblox Studio
3. Check the Output window for logs
4. Verify notifications appear on screen

## Customization

### Server Configuration (DonationConfig.lua)
```lua
-- Required: Update with your Supabase details
SUPABASE_URL = "https://your-project-id.supabase.co",
SUPABASE_ANON_KEY = "your-anon-key",

-- Optional: Adjust polling behavior
POLLING_INTERVAL = 10, -- seconds
MAX_RETRIES = 3,
RETRY_DELAY = 5,
```

### Client Appearance (DonationClientConfig.lua)
```lua
-- Colors
BACKGROUND_COLOR = Color3.new(0.1, 0.1, 0.1),
NAME_COLOR = Color3.new(1, 1, 1),
AMOUNT_COLOR = Color3.new(0.2, 1, 0.2),

-- Text styling
NAME_TEXT_SIZE = 18,
AMOUNT_TEXT_SIZE = 22,
NAME_FONT = Enum.Font.SourceSansBold,

-- Animation
ANIMATION_DURATION = 0.5,
NOTIFICATION_DURATION = 5, -- seconds to show
```

### Theme Presets
Uncomment the PRESET line in `DonationClientConfig.lua` to use themes:
```lua
PRESET = "dark",    -- Dark theme (default)
-- PRESET = "light",   -- Light theme
-- PRESET = "colorful", -- Colorful theme
-- PRESET = "minimal",  -- Minimal theme
```

## Notification Features

### Visual Elements
- **Slide-in animation**: Notifications slide from the right side
- **Gradient background**: Modern gradient effect
- **Rounded corners**: Clean, modern appearance
- **Shadow effect**: Depth and visibility
- **Close button**: Manual dismissal option
- **Auto-hide**: Notifications disappear after set duration

### Information Displayed
- Donor name (prominent display)
- Donation amount (formatted as Indonesian Rupiah)
- Donor message (if provided)
- Relative time (e.g., "2 minutes ago")

### Sound Effects
- Configurable notification sound
- Adjustable volume
- Can be disabled completely

### Queue System
- Handles multiple simultaneous donations
- Sequential processing to prevent overlap
- Configurable queue size limit
- Smooth transitions between notifications

## API Reference

### Donation Data Format
```lua
{
    id = "uuid-string",
    donor_name = "John Doe",
    amount = 50000,
    message = "Good luck!",
    timestamp = "2024-01-15T10:30:00Z",
    formattedAmount = "Rp 50.000"
}
```

### Remote Events
- `DonationNotification` - Fired to clients with donation data
- `LeaderboardUpdate` - Fired to clients with leaderboard data

## Troubleshooting

### Common Issues

#### Notifications Not Appearing
1. Check Supabase configuration in `DonationConfig.lua`
2. Verify HTTP requests are enabled in Game Settings
3. Check the Output window for error messages
4. Ensure test data exists in the Supabase donations table

#### Authentication Errors
1. Verify `SUPABASE_ANON_KEY` is correct
2. Check Supabase project allows anonymous access
3. Ensure RLS policies permit read operations

#### Performance Issues
1. Increase `POLLING_INTERVAL` to reduce server load
2. Reduce `NOTIFICATION_DURATION` if queue builds up
3. Limit `MAX_NOTIFICATION_QUEUE` size

#### Visual Issues
1. Adjust `NOTIFICATION_POSITION` for better screen placement
2. Modify text sizes if text doesn't fit properly
3. Change colors if visibility is poor

### Debug Mode
Enable debug logging by setting `DEBUG_MODE = true` in both config files.

### Test Data
Insert test donations using this SQL in Supabase:
```sql
INSERT INTO donations (id, donor_name, amount, message, timestamp, processed)
VALUES
  ('test-1', 'Test User 1', 50000, 'Test donation 1', NOW(), false),
  ('test-2', 'Test User 2', 100000, 'Test donation 2', NOW(), false);
```

## Performance Considerations

### Server Impact
- Polling runs every 10 seconds (configurable)
- HTTP requests are minimal and efficient
- Data is not stored long-term on server
- Automatic retry logic handles network issues

### Client Impact
- Notifications use minimal GUI resources
- Tween animations are hardware-accelerated
- Sound effects are optional and lightweight
- Queue system prevents GUI buildup

### Network Usage
- Small JSON payloads (typically < 1KB)
- HTTPS encryption for security
- Efficient polling intervals
- Compression handled automatically by Roblox

## Best Practices

### For Production
1. Use conservative polling intervals (15+ seconds)
2. Limit notification queue size
3. Monitor server performance
4. Test with multiple players
5. Have a clear visual hierarchy

### For Customization
1. Keep text readable and accessible
2. Ensure notifications don't obstruct gameplay
3. Use appropriate colors for visibility
4. Test on different screen sizes
5. Consider mobile device limitations

### For Maintenance
1. Monitor Supabase usage limits
2. Keep an eye on error logs
3. Test webhook connectivity regularly
4. Update configuration as needed
5. Have backup notification methods