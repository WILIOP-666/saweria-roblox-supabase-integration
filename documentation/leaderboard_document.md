# Leaderboard System Documentation

## Overview
This document describes the leaderboard display system for showing top donors in both 3D world space and 2D GUI format.

## Components

### Server Components (ServerScriptService)
- `DonationPoller.lua` - Main polling system that sends leaderboard data to clients
- `LeaderboardCreator.lua` - Creates 3D leaderboard display in the workspace

### Client Components (StarterGui)
- `LeaderboardDisplay.lua` - GUI leaderboard that players can toggle
- `DonationNotificationHandler.lua` - Handles donation notifications

### Shared Components (ReplicatedStorage)
- `DonationClientConfig.lua` - Client configuration for both notifications and leaderboard

## Features

### 3D World Leaderboard
- **Physical Display**: Creates a visible part in the game world
- **Automatic Updates**: Updates when new donation data is available
- **Visual Effects**: Glowing effect, borders, and smooth animations
- **Interactive**: Players can click on the leaderboard
- **Positioning**: Configurable position in the workspace

### 2D GUI Leaderboard
- **Toggle Display**: Players can press 'L' key to show/hide
- **Draggable Window**: Players can move the leaderboard window
- **Auto-hide**: Automatically hides after 30 seconds of inactivity
- **Scrolling**: Supports more than 10 entries with scrolling
- **Responsive**: Adapts to different screen sizes

### Display Information
- **Rank**: Trophy emojis for top 3, numbers for others
- **Donor Name**: Full name of the donor
- **Total Amount**: Cumulative donation amount formatted as IDR
- **Donation Count**: Number of donations made
- **Real-time Updates**: Updates automatically when donations are processed

## Installation

### Step 1: Place Server Scripts
1. Place `LeaderboardCreator.lua` in `ServerScriptService`
2. Ensure `DonationPoller.lua` is already in `ServerScriptService`

### Step 2: Place Client Scripts
1. Place `LeaderboardDisplay.lua` in `StarterGui`
2. Place `DonationNotificationHandler.lua` in `StarterGui`
3. Place `DonationClientConfig.lua` in `ReplicatedStorage`

### Step 3: Configure
1. Adjust position of 3D leaderboard in `LeaderboardCreator.lua`
2. Customize appearance in `DonationClientConfig.lua`
3. Set toggle key and other preferences in `LeaderboardDisplay.lua`

## Configuration

### 3D Leaderboard Position (LeaderboardCreator.lua)
```lua
local Config = {
    LEADERBOARD_POSITION = Vector3.new(0, 15, -20), -- World position
    LEADERBOARD_SIZE = Vector3.new(12, 10, 1),      -- Physical size
    PIXELS_PER_STUD = 50,                           -- UI density
    HEADER_TEXT = "🏆 TOP DONORS 🏆",              -- Header text
    MAX_ENTRIES = 10,                               -- Maximum entries to show
}
```

### GUI Leaderboard Settings (LeaderboardDisplay.lua)
```lua
local LEADERBOARD_CONFIG = {
    POSITION = UDim2.new(1, -320, 0, 50),  -- Screen position (top-right)
    SIZE = UDim2.new(0, 300, 0, 400),       -- Window size
    TOGGLE_KEY = Enum.KeyCode.L,            -- Key to toggle display
    AUTO_HIDE_DELAY = 30,                   -- Seconds before auto-hide
    HEADER_TEXT = "🏆 TOP DONORS",          -- Header text
    MAX_ENTRIES = 10,                       -- Maximum entries to show
}
```

### Visual Customization (DonationClientConfig.lua)
```lua
-- Colors
BACKGROUND_COLOR = Color3.new(0.1, 0.1, 0.15),
HEADER_COLOR = Color3.new(0.8, 0.2, 0.2),
AMOUNT_COLOR = Color3.new(0.2, 1, 0.2),

-- Text styling
TEXT_COLOR = Color3.new(1, 1, 1),
HEADER_TEXT_SIZE = 20,
ENTRY_TEXT_SIZE = 14,
```

## Data Format

### Leaderboard Entry Structure
```lua
{
    rank = 1,                              -- Rank position
    donor_name = "John Doe",                -- Donor's name
    total_amount = 150000,                  -- Total donated amount
    donation_count = 3,                     -- Number of donations
    last_donation = "2024-01-15T10:30:00Z", -- Last donation time
    formattedAmount = "Rp 150.000"          -- Formatted currency string
}
```

## Visual Features

### Trophy System
- 🥇 Gold medal for 1st place
- 🥈 Silver medal for 2nd place
- 🥉 Bronze medal for 3rd place
- 4️⃣-🔟 Number emojis for 4th-10th place

### Color Coding
- **Gold**: Top donor with enhanced visibility
- **Silver**: Second place with subtle highlight
- **Bronze**: Third place with warm tone
- **Green**: Donation amounts for easy recognition
- **Alternating rows**: Better readability

### Animations
- **Slide-in effect**: Smooth appearance when toggled
- **Staggered updates**: Entries appear sequentially
- **Hover effects**: Interactive feedback on mouse hover
- **Fade transitions**: Smooth updates when data changes

## User Interaction

### GUI Controls
- **L Key**: Toggle leaderboard visibility
- **Drag**: Move the leaderboard window around
- **Close Button**: Manually hide the leaderboard
- **Scroll**: Navigate through more than 10 entries
- **Auto-hide**: Automatic hiding after inactivity

### 3D Interaction
- **Click**: Physical interaction with leaderboard part
- **Proximity**: Visible from distance with glowing effect
- **Always On**: 3D leaderboard is always visible in world

## Performance Considerations

### Network Efficiency
- Updates only when data changes
- Small JSON payload transfers
- Efficient client-side rendering
- Minimal server processing overhead

### Client Performance
- Optimized UI rendering with hardware acceleration
- Efficient layout calculations
- Memory-conscious entry management
- Smooth animations with TweenService

### Server Impact
- Automatic cleanup of duplicate leaderboard parts
- Efficient data broadcasting
- Minimal additional processing load
- Robust error handling

## Customization Options

### Positioning
- **3D Position**: Place anywhere in the game world
- **GUI Position**: Anchor to any screen corner
- **Sizing**: Adjust dimensions for different needs
- **Responsive**: Adapts to various screen sizes

### Appearance
- **Themes**: Dark, light, colorful, minimal presets
- **Colors**: Full color customization
- **Fonts**: Various font options and sizes
- **Effects**: Gradients, shadows, borders

### Behavior
- **Auto-hide timing**: Adjustable duration
- **Toggle keys**: Customizable key bindings
- **Entry limits**: Configurable maximum entries
- **Update frequency**: Server-controlled refresh rate

## Troubleshooting

### Common Issues

#### 3D Leaderboard Not Visible
1. Check `LEADERBOARD_POSITION` in `LeaderboardCreator.lua`
2. Verify part size is appropriate for your game scale
3. Ensure lighting makes the leaderboard visible
4. Check that the part isn't inside other objects

#### GUI Not Appearing
1. Verify `LeaderboardDisplay.lua` is in `StarterGui`
2. Check if `L` key conflicts with other game controls
3. Ensure `DonationClientConfig.lua` is in `ReplicatedStorage`
4. Check for GUI scaling issues in game settings

#### No Data Displayed
1. Verify server is sending leaderboard updates
2. Check Supabase database has leaderboard data
3. Ensure RemoteEvent is properly configured
4. Check for client-side script errors

#### Performance Issues
1. Reduce `MAX_ENTRIES` if displaying too many items
2. Increase update intervals for less frequent refreshes
3. Disable animations on lower-end devices
4. Optimize part size and rendering distance

### Debug Mode
Enable debug logging by setting `DEBUG_MODE = true` in configuration files.

### Testing with Sample Data
Use this SQL to add test data to Supabase:
```sql
INSERT INTO leaderboard (donor_name, total_amount, donation_count, last_donation)
VALUES
  ('Alpha Player', 500000, 5, NOW()),
  ('Beta Player', 350000, 3, NOW()),
  ('Gamma Player', 200000, 8, NOW());
```

## Best Practices

### For Game Integration
1. Position 3D leaderboard in high-traffic areas
2. Make GUI accessible but not intrusive
3. Ensure visibility across different lighting conditions
4. Test on various screen sizes and devices

### For Performance
1. Limit entry count to essential data
2. Use appropriate update intervals
3. Monitor client memory usage
4. Test with multiple players

### For User Experience
1. Clear visual hierarchy for rankings
2. Consistent styling with game theme
3. Responsive design for different screens
4. Intuitive controls and interactions

## Future Enhancements

### Potential Features
- **Historical Data**: Show donation trends over time
- **Achievement Badges**: Special badges for milestones
- **Donor Profiles**: Detailed donor information
- **Interactive Elements**: Click to see donor details
- **Export Function**: Save leaderboard data externally

### Advanced Options
- **Multiple Leaderboards**: Weekly, monthly, all-time
- **Team Leaderboards**: Group donations by teams
- **Challenge Modes**: Special donation competitions
- **Reward Integration**: Automatic rewards for top donors