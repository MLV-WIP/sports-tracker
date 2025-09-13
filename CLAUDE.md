# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Sports Tracker is an iOS app that displays live sports scores and game information via Live Activities (lock screen) and Dynamic Island integration. The app tracks one team at a time for football and basketball games.

## Core Features

- **Live Activities**: Persistent game tracking on lock screen
- **Dynamic Island**: Real-time score updates when unlocked
- **Timezone-aware scheduling**: Games detected based on local timezone
- **Auto-dismissal**: Activities end 5 minutes after game completion
- **Team selection**: Choose from college football/basketball teams
- **Real-time updates**: Score and time updates every 15 seconds during live games

## Architecture

### SwiftUI + MVVM Pattern
- **Models**: `Game`, `Team`, `Sport`, `UserSettings`
- **Views**: SwiftUI-based with team selection and main content views
- **Services**: Separate ESPN API service and game management

### Key Components

**GameManager** (`Services/GameManager.swift`)
- Centralized Live Activity management
- Handles timezone-aware game scheduling
- Manages periodic updates and auto-dismissal timers
- Background task integration

**ESPNService** (`Services/ESPNService.swift`)
- ESPN API integration for live scores and team data
- Handles football and basketball data separately
- Fetches rankings and team information

**Live Activities** (`LiveActivity/`)
- `GameLiveActivityAttributes`: ActivityKit configuration
- `LiveActivityWidget`: Dynamic Island and lock screen layouts
- Support for compact, minimal, and expanded Dynamic Island states

### Data Flow
1. User selects team → `UserSettings` persists choice
2. App fetches today's games → `ESPNService` queries API
3. Game detected → `GameManager` starts Live Activity
4. Periodic updates → Live Activity content refreshed every 15s
5. Game ends → 5-minute countdown, then auto-dismiss

## Common Commands

**Build and Run**
- `xcodebuild -scheme SportsTracker -destination 'platform=iOS Simulator,name=iPhone 15 Pro' build`
- Open `SportsTracker.xcodeproj` in Xcode and run normally

**Testing Live Activities**
- Requires physical device (iOS 16.1+)
- Live Activities don't work in Simulator
- Use Xcode previews for UI testing

## Development Requirements

- **iOS 16.1+** (for Live Activities)
- **ActivityKit framework** for Live Activities
- **WidgetKit framework** for Dynamic Island
- **Background App Refresh** permissions for updates

## API Integration

**ESPN API Endpoints Used:**
- Scoreboard: `/apis/site/v2/sports/{sport}/scoreboard`
- Teams: `/apis/site/v2/sports/{sport}/teams`  
- Rankings: `/apis/site/v2/sports/{sport}/rankings`

**Sports Supported:**
- `football/college-football`
- `basketball/mens-college-basketball`

## Recent Changes & Bug Fixes (September 2024)

### ✅ Major Fixes Completed
- **Team Selection Bug Fix**: Fixed UserSettings singleton usage - both ContentView and TeamSelectionView now use `UserSettings.shared` 
- **Teams List Persistence**: Fixed issue where teams list would disappear when navigating back/forth in team selection
- **Content Display**: Fixed ContentView to show actual selected team name instead of placeholder text
- **User Experience**: Added comprehensive loading states, error handling, and user feedback for Live Activity operations
- **Visual Feedback**: Implemented distinct UI states (loading, error, success) with appropriate colors and messaging

### 🕐 Time Display Features (Latest)
- **Pre-Game Countdown**: Live Activities now show countdown timers ("Starts in 2h 30m") instead of zero scores for upcoming games
- **Period Tracking**: Live games display current period and time remaining ("Q2 • 8:32")
- **Sport-Aware Formatting**: Football shows quarters (Q1-Q4), basketball shows halves (H1-H2), with overtime handling
- **Conditional Logic**: Smart display switching between countdown, live scores, and final results

### 📱 Dynamic Island Optimizations (Latest)
- **Compact Text Formatting**: Abbreviated periods (Q1, H2, HT) for space constraints
- **Smart Font Sizing**: 9-16pt system fonts with explicit sizing for consistent rendering
- **Layout Improvements**: 1pt spacing, horizontal layouts in minimal state, content prioritization
- **Enhanced UX**: Time remaining prioritized over period names when both available

### 🎨 User Experience Improvements
- **Loading States**: Added progress indicators when checking for games
- **Error Messages**: Clear, actionable error messages when no games found or API issues occur
- **Success Feedback**: Visual confirmation when Live Activities are active
- **Informational Text**: Helpful explanations of what Live Activities do and when they appear

### 🔧 Technical Improvements  
- **GameManager State Management**: Added `isLoading` and `lastError` @Published properties for UI binding
- **Comprehensive Error Handling**: GameManager now properly sets user-facing error messages
- **Shared State Management**: Fixed singleton pattern usage across all UserSettings instances
- **Enhanced ContentState**: Added `currentPeriod`, `timeRemaining`, `gameStartTime`, `sport` fields for time displays
- **Widget Architecture**: Aligned SportsTrackerWidgetAttributes between main app and widget extension

### 📱 App Icon Setup
- **Icon Generation Script**: Created automated script (`generate_app_icons.sh`) to convert SVG to all required PNG sizes
- **Asset Configuration**: App icon configuration prepared for all required iOS sizes (40px to 1024px)

### 🧩 Build System
- **Project File Recovery**: Completely regenerated corrupted project.pbxproj with clean structure
- **Missing Dependencies**: Fixed Logger and SportsTrackerError references
- **Live Activity Integration**: Updated GameLiveActivityAttributes and ContentState structure for proper ActivityKit usage
- **Type Alignment**: Main app and widget extension now use matching `SportsTrackerWidgetAttributes`

## Key Implementation Notes

- All game date comparisons use local timezone via `Calendar.current`
- Live Activities automatically handle system sleep/wake cycles
- Background tasks registered for score updates when app not active
- Team rankings fetched separately and merged with game data
- 5-minute post-game dismissal implemented via Timer in GameManager
- **UserSettings.shared** singleton ensures consistent state across all views
- Comprehensive error handling provides user feedback instead of silent failures
- Loading states and visual feedback create professional user experience