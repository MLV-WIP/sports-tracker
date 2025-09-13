# Sports Tracker - iOS Live Activities App

## Overview

Sports Tracker is a modern iOS app that provides real-time sports score tracking through Live Activities and Dynamic Island integration. Follow your favorite college football and basketball teams with persistent, contextual updates that respect your attention and device experience.

## Features

### 🏆 Core Features
- **Live Activities**: Persistent game tracking on lock screen
- **Dynamic Island**: Real-time score updates when unlocked  
- **Smart Scheduling**: Only shows activities on game days (local timezone)
- **Auto-Dismissal**: Activities end 5 minutes after game completion
- **Team Selection**: Choose from 50+ college football and basketball teams
- **Real-Time Updates**: Score and time updates every 15 seconds during live games

### 📱 Technical Features
- SwiftUI + MVVM architecture
- ESPN API integration for live data
- Background task support for updates
- Comprehensive error handling and logging
- Accessibility support (VoiceOver compatible)
- Unit tests for core functionality

## Requirements

- **iOS 16.1+** (Required for Live Activities)
- **iPhone 14 Pro or later** (Recommended for Dynamic Island)
- **Network connection** for live score data
- **Background App Refresh** enabled for best experience

## Installation

### Development Setup

1. **Clone the repository**
   ```bash
   git clone [repository-url]
   cd sports-tracker
   ```

2. **Open in Xcode**
   ```bash
   open SportsTracker.xcodeproj
   ```

3. **Configure signing**
   - Select your development team in project settings
   - Ensure Live Activities capability is enabled

4. **Build and run**
   - Connect a physical iOS device (iOS 16.1+)
   - Select your device as the build target
   - Run the project (⌘+R)

### Production Build

1. **Archive the app**
   ```bash
   xcodebuild -scheme SportsTracker -archivePath ./SportsTracker.xcarchive archive
   ```

2. **Export for App Store**
   - Use Xcode's Organizer window
   - Select "Distribute App" → "App Store Connect"
   - Follow the upload process

## Usage

### First-Time Setup
1. Launch the app
2. Tap "Select Team"
3. Choose your sport (Football or Basketball)
4. Select your team from the list
5. Tap "Done" - you'll return to the main screen showing your selected team

### Starting Live Activities
1. Tap "Start Live Activity" on the main screen
2. You'll see a loading indicator while the app checks for games
3. **If games found**: Activity will appear on your lock screen with success message
4. **If no games today**: You'll see an informative message explaining Live Activities will start automatically when your team has a game
5. Updates will continue automatically during live games

### Viewing Live Updates
- **Lock Screen**: Full game information with scores and time
- **Dynamic Island**: Compact score updates (iPhone 14 Pro+)
- **Notifications**: Tap to expand for detailed view

## Architecture

### Project Structure
```
SportsTracker/
├── Models/                 # Data models (Game, Team, Sport)
├── Views/                  # SwiftUI views
├── Services/              # API and business logic
├── LiveActivity/          # Live Activities implementation
├── Data/                  # Static team database
└── Assets.xcassets       # App icons and images
```

### Key Components

- **GameManager**: Centralized Live Activity management
- **ESPNService**: API integration for live scores
- **TeamDatabase**: Static team information and colors
- **UserSettings**: Persistent user preferences
- **Logger**: Structured logging throughout the app

## Testing

### Running Unit Tests
```bash
# Command line
xcodebuild test -scheme SportsTracker -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

# Or in Xcode
⌘+U
```

### Testing Live Activities
⚠️ **Important**: Live Activities only work on physical devices (iOS 16.1+)

1. Install app on iPhone 14 Pro or later
2. Select a team with games today
3. Start Live Activity
4. Lock device to see lock screen display
5. Unlock to see Dynamic Island integration

### Mock Data
For testing without real games, the app includes mock data that simulates different game states based on current time:
- **Morning (0-11)**: Scheduled games
- **Afternoon (12-17)**: Live games  
- **Evening (18-20)**: Halftime
- **Night (21-23)**: Final scores

## Configuration

### ESPN API
The app uses ESPN's public API endpoints:
- Scoreboard: `/apis/site/v2/sports/{sport}/scoreboard`
- Teams: `/apis/site/v2/sports/{sport}/teams`
- Rankings: `/apis/site/v2/sports/{sport}/rankings`

No API key required for basic usage.

### Background Tasks
Background tasks are automatically registered in `Info.plist`:
- Identifier: `com.sportsTracker.gameUpdate`
- Purpose: Live score updates when app is backgrounded

## Deployment

### App Store Submission Checklist

- [x] App icons (all sizes included) - Use `generate_app_icons.sh` script
- [ ] Screenshots showing Live Activities
- [ ] Privacy policy (for ESPN data usage)
- [ ] App description mentioning Live Activities
- [ ] Tested on physical device
- [ ] Background App Refresh mentioned in description

### App Icon Generation
The project includes an automated icon generation script:
```bash
# Export sports icon from SF Symbols as SVG, then:
./generate_app_icons.sh ~/Downloads/sportscourt.fill.svg
```
This creates all required PNG sizes (20px to 1024px) in the correct AppIcon.appiconset format.

### Release Process

1. **Update version numbers** in `Info.plist`
2. **Create archive** with Release configuration
3. **Upload to App Store Connect**
4. **Configure app metadata**:
   - Category: Sports
   - Age Rating: 4+
   - Required capabilities: Live Activities
5. **Submit for review**

## Troubleshooting

### Common Issues

**Live Activities not appearing**
- Verify iOS 16.1+ on device
- Check Live Activity permissions in Settings
- If you see "No games scheduled for today" message, this is normal - Live Activities only appear on game days
- Try the "Try Again" button if you think there should be games
- Restart app and try again

**Dynamic Island not working**  
- Requires iPhone 14 Pro or later
- Ensure Live Activity is actually running
- Check for other Live Activities taking priority

**Scores not updating**
- Check network connection
- Verify Background App Refresh is enabled
- ESPN API may be temporarily unavailable

### Debug Information

Enable logging in Xcode console to see:
- Live Activity creation/update events
- ESPN API response times and errors
- Background task execution status

## Contributing

### Development Guidelines
- Follow SwiftUI best practices
- Add unit tests for new functionality
- Update documentation for API changes
- Test on physical device before submitting PRs

### Code Style
- Use meaningful variable names
- Add logging for important events
- Follow existing architecture patterns
- Include accessibility labels for UI elements

## Privacy

Sports Tracker:
- Only requests network access for ESPN data
- Stores team selection locally on device
- Does not collect personal information
- Does not share data with third parties

## Support

For issues and feature requests:
- Check the troubleshooting guide above
- Review existing GitHub issues
- Create a new issue with detailed information

## License

[License information - to be added based on project requirements]

## Changelog

### Version 1.0.2 (Current)
- **Added**: Comprehensive time display features for Live Activities
  - **Pre-game countdown timers** instead of zero scores
  - **Live game period tracking** (Q1-Q4 for football, H1-H2 for basketball) 
  - **Time remaining display** within periods ("Q2 • 8:32")
  - **Smart status handling** for halftime and final games
- **Enhanced**: Dynamic Island layout optimizations
  - **Compact text formatting** (Q1, H1, HT abbreviations)
  - **Improved font sizing** (9-16pt system fonts) 
  - **Reduced spacing** and better content prioritization
  - **Horizontal layouts** for better space usage in minimal state
- **Updated**: Live Activity ContentState structure with new fields:
  - `currentPeriod`, `timeRemaining`, `gameStartTime`, `sport`
- **Improved**: Real-time countdown calculations and period formatting

### Version 1.0.1
- **Fixed**: Team selection persistence bug - settings now properly shared between views
- **Fixed**: Teams list disappearing when navigating back/forth in team selection
- **Enhanced**: Added comprehensive user feedback for Live Activity operations
- **Added**: Loading states, error messages, and success confirmations
- **Added**: App icon generation script and asset preparation
- **Improved**: User experience with clear messaging when no games are scheduled

### Version 1.0.0
- Initial release
- Live Activities support
- Dynamic Island integration  
- College football and basketball teams
- ESPN API integration
- Comprehensive error handling and logging