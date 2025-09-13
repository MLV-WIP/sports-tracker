# Sports Tracker - Implementation Guide

## 1. Architecture Overview

### 1.1 High-Level Architecture

Sports Tracker follows a modern iOS architecture using SwiftUI and the MVVM pattern:

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   SwiftUI Views │────│   View Models   │────│     Models      │
│                 │    │                 │    │                 │
│ • ContentView   │    │ • UserSettings  │    │ • Game          │
│ • TeamSelection │    │ • GameManager   │    │ • Team          │
│ • LiveActivity  │    │                 │    │ • Sport         │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Services Layer                             │
│                                                                 │
│  ┌─────────────────┐              ┌─────────────────┐          │
│  │   GameManager   │              │   ESPNService   │          │
│  │                 │              │                 │          │
│  │ • Live Activity │              │ • API Calls     │          │
│  │   Management    │              │ • Data Parsing  │          │
│  │ • Timer Control │              │ • Error Handling│          │
│  │ • Background    │              │                 │          │
│  │   Tasks         │              │                 │          │
│  └─────────────────┘              └─────────────────┘          │
└─────────────────────────────────────────────────────────────────┘
         │                                     │
         ▼                                     ▼
┌─────────────────┐                  ┌─────────────────┐
│   ActivityKit   │                  │   ESPN API      │
│                 │                  │                 │
│ • Live Activity │                  │ • Scoreboard    │
│ • Dynamic Island│                  │ • Teams         │
│ • Lock Screen   │                  │ • Rankings      │
└─────────────────┘                  └─────────────────┘
```

### 1.2 Key Design Patterns

**MVVM (Model-View-ViewModel)**
- Clean separation of concerns
- SwiftUI's natural data binding
- Testable business logic

**Singleton Services**
- `GameManager.shared`: Central activity management
- `ESPNService.shared`: API communication
- `UserSettings`: Persistent user preferences

**Observer Pattern**
- `@Published` properties for reactive UI updates
- `@StateObject` and `@ObservedObject` for view updates
- Timer-based periodic updates

## 2. Project Structure

```
SportsTracker/
├── SportsTrackerApp.swift          # App entry point
├── ContentView.swift               # Main app interface
├── Models/
│   ├── Sport.swift                 # Sport enumeration and properties
│   ├── Team.swift                  # Team data model
│   ├── Game.swift                  # Game data model and logic
│   └── UserSettings.swift          # User preferences management
├── Views/
│   └── TeamSelectionView.swift     # Team selection interface
├── LiveActivity/
│   ├── LiveActivityAttributes.swift # ActivityKit configuration
│   └── LiveActivityWidget.swift    # Dynamic Island & lock screen UI
├── Services/
│   ├── GameManager.swift           # Live Activity & timer management
│   └── ESPNService.swift           # ESPN API integration
└── Assets.xcassets                 # App icons and images
```

## 3. Core Components Implementation

### 3.1 Data Models

**Sport Enum** (`Models/Sport.swift`)
```swift
enum Sport: String, CaseIterable, Codable {
    case football = "football"
    case basketball = "basketball"
    
    var periodName: String { /* quarter vs half */ }
    var totalPeriods: Int { /* 4 vs 2 */ }
    var periodDuration: TimeInterval { /* 15min vs 20min */ }
}
```

**Game Model** (`Models/Game.swift`)
- Central data structure for all game information
- Computed properties for timezone-aware scheduling
- Game status enumeration (scheduled, live, final, etc.)
- Team relationship management

**Team Model** (`Models/Team.swift`)
- Team identification and branding
- Color conversion utilities for SwiftUI
- Ranking information storage

### 3.2 Services Layer

**GameManager** (`Services/GameManager.swift`)
- **Responsibilities**:
  - Live Activity lifecycle management
  - Timer-based updates during games
  - 5-minute post-game auto-dismissal
  - Background task registration
  - Activity state synchronization

- **Key Methods**:
  ```swift
  func startTrackingTodaysGame() async
  func stopCurrentActivity() async
  func updateLiveActivity(with game: Game) async
  private func startDismissalTimer()
  ```

**ESPNService** (`Services/ESPNService.swift`)
- **Responsibilities**:
  - ESPN API communication
  - Data transformation from ESPN format to app models
  - Error handling and retry logic
  - Rate limiting management

- **Key Methods**:
  ```swift
  func fetchTodaysGames(for teamId: String, sport: Sport) async throws -> [Game]
  func fetchTeams(for sport: Sport) async throws -> [Team]
  func fetchRankings(for sport: Sport) async throws -> [String: Int]
  ```

### 3.3 Live Activities Implementation

**ActivityKit Integration** (`Services/GameManager.swift` and `SportsTrackerWidget/SportsTrackerWidgetLiveActivity.swift`)
```swift
struct SportsTrackerWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var homeScore: Int
        var awayScore: Int
        var status: String
        var lastUpdated: Date
        var currentPeriod: Int
        var timeRemaining: String?
        var gameStartTime: Date?  // For countdown calculations
        var sport: String         // For period formatting
    }
    
    // Immutable attributes  
    var gameId: String
    var homeTeam: String
    var awayTeam: String
}
```

**Widget Configuration** (`SportsTrackerWidget/SportsTrackerWidgetLiveActivity.swift`)
- **Lock Screen Layout**: 
  - **Conditional display logic**: Scores vs countdown based on game status
  - **Pre-game**: Countdown timer without zero scores
  - **Live game**: Scores with period and time information
- **Dynamic Island States**:
  - **Minimal**: Horizontal score layout ("14-7") or countdown ("30m") 
  - **Compact**: Optimized with 1pt spacing, 11-13pt fonts, abbreviated periods
  - **Expanded**: Full game information with enhanced period displays
- **Smart Text Formatting**:
  - **Football**: Q1, Q2, Q3, Q4, OT
  - **Basketball**: H1, H2, OT
  - **Halftime**: "HT" abbreviation
  - **Time prioritization**: Shows time remaining over period name when available

### 3.4 Time Display Implementation

**Helper Functions** (`SportsTrackerWidgetLiveActivity.swift`):
```swift
// Determines whether to show countdown vs scores
private func shouldShowCountdown(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> Bool {
    return context.state.status == "Scheduled" && context.state.gameStartTime != nil
}

// Compact countdown formatting for Dynamic Island
private func getCompactCountdownText(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> String {
    // Returns formats like "1h30", "30m", "Now"
}

// Sport-aware period formatting  
private func getCompactPeriodDisplay(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> String {
    // Returns "Q2", "H1", "HT", or time remaining based on context
}
```

**Content State Population** (`GameManager.swift`):
```swift
let contentState = SportsTrackerWidgetAttributes.ContentState(
    homeScore: game.homeScore,
    awayScore: game.awayScore,
    status: game.status.displayName,
    lastUpdated: Date(),
    currentPeriod: game.currentPeriod,           // From ESPN API
    timeRemaining: game.timeRemaining,           // From ESPN API
    gameStartTime: game.status == .scheduled ? game.scheduledDate : nil,
    sport: game.sport.rawValue                   // For period formatting
)
```

**Font and Spacing Optimizations**:
- System fonts with explicit sizes (9-16pt) for predictable rendering
- Reduced spacing (`spacing: 1`) in compact VStacks
- `.lineLimit(1)` on team names to prevent overflow
- Weight hierarchy: `.bold` for scores, `.medium` for teams, `.semibold` for times

## 4. Build Configuration

### 4.1 Xcode Project Setup

**Required Frameworks**:
- `ActivityKit`: Live Activities support
- `WidgetKit`: Dynamic Island integration  
- `BackgroundTasks`: Background updates
- `Foundation`: Core data types
- `SwiftUI`: User interface

**Project Settings** (in `project.pbxproj`):
```
IPHONEOS_DEPLOYMENT_TARGET = 16.1
INFOPLIST_KEY_NSSupportsLiveActivities = YES
TARGETED_DEVICE_FAMILY = "1,2" // iPhone and iPad
```

**Required Capabilities**:
- Background App Refresh
- Live Activities
- Network access

### 4.2 Build Commands

**Command Line Build**:
```bash
xcodebuild -scheme SportsTracker \
           -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
           build
```

**Clean Build**:
```bash
xcodebuild -scheme SportsTracker clean
xcodebuild -scheme SportsTracker \
           -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
           build
```

**Archive for Distribution**:
```bash
xcodebuild -scheme SportsTracker \
           -archivePath ./SportsTracker.xcarchive \
           archive
```

## 5. Testing Strategy

### 5.1 Unit Testing

**Test Structure**:
```
SportsTrackerTests/
├── ModelTests/
│   ├── GameTests.swift
│   ├── TeamTests.swift
│   └── SportTests.swift
├── ServiceTests/
│   ├── ESPNServiceTests.swift
│   └── GameManagerTests.swift
└── ViewTests/
    └── ContentViewTests.swift
```

**Key Test Areas**:
- Game scheduling logic (timezone handling)
- ESPN API response parsing
- Live Activity state transitions
- Timer management and auto-dismissal
- User settings persistence

**Example Test**:
```swift
func testGameIsToday() {
    let game = Game(scheduledDate: Date(), ...)
    XCTAssertTrue(game.isToday)
    
    let tomorrowGame = Game(scheduledDate: Date().addingTimeInterval(86400), ...)
    XCTAssertFalse(tomorrowGame.isToday)
}
```

### 5.2 Live Activity Testing

**Simulator Limitations**:
- Live Activities don't work in iOS Simulator
- Dynamic Island not available in Simulator
- Must test on physical device (iOS 16.1+)

**Physical Device Testing**:
1. **Setup**: Install app on iPhone 14 Pro or later
2. **Team Selection**: Choose a team with games today
3. **Live Activity Start**: Verify activity appears on lock screen
4. **Dynamic Island**: Test compact/minimal/expanded states
5. **Updates**: Verify score updates appear in real-time
6. **Dismissal**: Confirm 5-minute auto-dismissal after game ends

**Testing Checklist**:
```
□ Live Activity appears on lock screen
□ Dynamic Island shows in all three states
□ Score updates reflect actual game data
□ Time remaining updates correctly
□ Team colors display properly
□ Rankings show when available
□ Activity dismisses after 5 minutes post-game
□ No activities on non-game days
```

### 5.3 Integration Testing

**ESPN API Testing**:
```swift
func testFetchTodaysGames() async {
    let service = ESPNService.shared
    let games = try await service.fetchTodaysGames(for: "duke", sport: .basketball)
    XCTAssertGreaterThanOrEqual(games.count, 0)
}
```

**Background Task Testing**:
- Verify updates continue when app backgrounded
- Test battery usage during extended background operation
- Confirm background tasks don't exceed system limits

## 6. Configuration and Environment

### 6.1 ESPN API Configuration

**Base URLs**:
```swift
private let baseURL = "https://site.api.espn.com/apis/site/v2/sports"
```

**Endpoints**:
- Scoreboard: `/{sport}/scoreboard`
- Teams: `/{sport}/teams`
- Rankings: `/{sport}/rankings`

**Rate Limiting**: ESPN's public API has undocumented rate limits. The app implements:
- Request caching (15-second minimum intervals)
- Exponential backoff on failures
- Graceful degradation when API unavailable

### 6.2 Background Tasks

**Registration** (in `SportsTrackerApp.swift`):
```swift
func registerBackgroundTasks() {
    BGTaskScheduler.shared.register(
        forTaskWithIdentifier: "com.sportsTracker.gameUpdate",
        using: nil
    ) { task in
        self.handleGameUpdateTask(task: task as! BGAppRefreshTask)
    }
}
```

**Scheduling**:
- Updates scheduled every 15 minutes during active games
- Background tasks automatically managed by iOS
- Fallback to foreground updates when background unavailable

## 7. Deployment and Distribution

### 7.1 App Store Preparation

**Required Assets**:
- App Icon (1024x1024)
- Screenshots for iPhone 15 Pro (Dynamic Island visible)
- App Store description mentioning Live Activities
- Privacy policy (for ESPN API data usage)

**App Store Metadata**:
```
Category: Sports
Age Rating: 4+ (no objectionable content)
Required Device Capabilities: Live Activities
Supported Devices: iPhone (iOS 16.1+)
```

**Live Activity Permissions**:
The app automatically requests Live Activity permissions. No additional setup required.

### 7.2 Beta Testing

**TestFlight Distribution**:
1. Archive build in Xcode
2. Upload to App Store Connect
3. Configure TestFlight groups
4. Distribute to beta testers with iPhone 14 Pro or later

**Beta Testing Focus Areas**:
- Live Activity reliability during actual games
- Battery usage during extended operation  
- Network performance on cellular connections
- ESPN API accuracy and timeliness

## 8. Monitoring and Analytics

### 8.1 Performance Monitoring

**Key Metrics**:
- Live Activity creation success rate
- ESPN API response times
- Background task completion rates
- Battery usage per hour of operation

**Implementation**:
```swift
// Log Live Activity events
print("Live Activity started for game: \(game.id)")
print("ESPN API response time: \(responseTime)ms")
print("Background update completed: \(success)")
```

### 8.2 Error Tracking

**Common Error Scenarios**:
- ESPN API failures (network, rate limiting, parsing)
- Live Activity creation failures
- Background task expiration
- Invalid game data

**Error Handling Strategy**:
```swift
do {
    let games = try await espnService.fetchTodaysGames(for: teamId, sport: sport)
} catch {
    print("ESPN API error: \(error)")
    // Fallback to cached data or show user message
}
```

## 9. Maintenance and Updates

### 9.1 Regular Maintenance Tasks

**Daily**:
- Monitor ESPN API health and response times
- Check Live Activity success rates
- Review error logs for new issues

**Weekly**:
- Update team information for roster/coaching changes
- Verify ranking data accuracy
- Test with upcoming games

**Seasonally**:
- Update team lists for new season
- Refresh team colors and branding
- Add new teams (expansion, conference changes)

### 9.2 Feature Updates

**Version 1.1 Planned Features**:
- Professional sports support (NFL, NBA)
- Multiple team tracking
- Improved error messaging
- Performance optimizations

**Update Strategy**:
- Backward compatibility with existing Live Activities
- Gradual rollout of new features
- A/B testing for UI changes
- Staged deployment through TestFlight

## 10. Troubleshooting Guide

### 10.1 Common Issues

**Live Activities Not Appearing**:
- Verify iOS 16.1+ on device
- Check Live Activity permissions in Settings
- Ensure app has selected a team
- Confirm there are games scheduled for today

**Score Updates Not Working**:
- Check network connectivity
- Verify ESPN API accessibility
- Review background app refresh settings
- Check for app being terminated by iOS

**Dynamic Island Not Showing**:
- Requires iPhone 14 Pro or later
- Verify Live Activity is actually running
- Check for other Live Activities taking priority
- Ensure system is not in Do Not Disturb mode

### 10.2 Debug Tools

**Xcode Console Logging**:
```swift
print("Live Activity state: \(activity.activityState)")
print("Current game status: \(game.status)")
print("Next update scheduled: \(nextUpdateTime)")
```

**Network Debugging**:
- Use Charles Proxy to monitor ESPN API calls
- Check HTTP response codes and timing
- Verify JSON parsing with sample responses

**Background Task Debugging**:
- Use Xcode's background task debugger
- Monitor task expiration times
- Check system resource usage