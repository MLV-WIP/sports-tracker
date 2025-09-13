# Sports Tracker - Functional Design Document

## 1. Overview

Sports Tracker is an iOS application that provides persistent, real-time sports score tracking through Live Activities and Dynamic Island integration. The app focuses on delivering an unobtrusive yet always-accessible way to follow your favorite college football and basketball teams.

## 2. Product Vision

**Primary Goal**: Eliminate the need to constantly check sports apps by providing persistent, contextual game information that respects the user's attention and device experience.

**Key Principles**:
- **Contextual Display**: Only show information when relevant (game days)
- **Respectful Notifications**: No spam - activities appear and disappear automatically
- **Glanceable Information**: Critical game data visible at a glance
- **Local Relevance**: All scheduling based on user's local timezone

## 3. User Personas

**Primary User: The Dedicated Fan**
- Follows one team closely throughout the season
- Wants to know scores without constantly opening apps
- Values real-time updates during live games
- Prefers minimal, contextual information over comprehensive stats

**Secondary User: The Casual Observer**
- Checks in on games occasionally
- Wants to be informed about important games/results
- Values simplicity and non-intrusive design
- Uses phone for other activities during games

## 4. Core Features

### 4.1 Team Selection
**Purpose**: Allow users to choose their primary team to follow

**User Flow**:
1. User launches app for first time
2. Selects sport (Football or Basketball)
3. Browses and selects their team from organized list
4. Selection persists across app sessions

**Business Rules**:
- One team per sport can be tracked
- Team selection can be changed anytime
- No activity starts without team selection

### 4.2 Live Activities (Lock Screen)
**Purpose**: Provide persistent game tracking without unlocking device

**Display Logic**:
- **Pre-Game**: Shows team matchup with countdown timer (no zero scores displayed)
- **Live Game**: Shows current scores with period and time remaining
- **Halftime**: Shows scores with "Halftime" status
- **Post-Game**: Shows final score for exactly 5 minutes
- **No Game Days**: No activity displayed

**Visual Elements**:
- Team abbreviations and full names
- **Conditional Content Display**:
  - **Pre-Game**: Countdown timer ("Starts in 2h 30m") instead of scores
  - **Live Game**: Current scores with period information ("Q2 • 8:32")
  - **Final Game**: Final scores with "Final" status
- Rankings (when available)
- Sport-specific period formatting (Q1-Q4 for football, H1-H2 for basketball)
- Team colors for visual identification

### 4.3 Dynamic Island Integration
**Purpose**: Provide score updates when device is unlocked

**Three States**:
1. **Minimal**: 
   - **Pre-Game**: Countdown timer ("30m")
   - **Live Game**: Score format ("14-7") 
   - **Period Info**: Abbreviated period ("Q2")
2. **Compact**: 
   - **Leading**: Team name + score/status
   - **Trailing**: Opposing team + countdown/period info
   - **Optimized spacing**: 1pt spacing, size 11-13 fonts
3. **Expanded**: 
   - **Full team names** and scores
   - **Center region**: Period/countdown information
   - **Bottom region**: Last updated timestamp

**Optimization Features**:
- **Compact text formatting**: Q1/Q2 instead of "1st"/"2nd", H1/H2 for basketball
- **Smart font sizing**: 9-16pt system fonts for optimal readability
- **Content prioritization**: Time remaining over period names when both available
- **Horizontal layouts**: Better space usage in minimal state

**Interaction Model**:
- Tap to expand to full view
- Automatic state transitions based on system behavior
- Updates reflect Live Activity content with enhanced time displays

### 4.4 Automatic Lifecycle Management
**Purpose**: Manage when activities appear and disappear without user intervention

**Lifecycle Rules**:
- Activities only appear on days when selected team has games
- Pre-game activities can start several hours before game time
- Live activities update every 15 seconds during games
- Post-game activities dismiss automatically after 5 minutes
- No activities on off-days (team not playing)

### 4.5 Real-Time Score Updates
**Purpose**: Keep displayed information current during live games

**Update Frequency**:
- Every 15 seconds during live games
- Less frequent during halftime/breaks
- Immediate updates for game status changes

**Data Sources**:
- ESPN API for live scores and game data
- Separate rankings API calls for current standings
- Timezone-aware game scheduling

## 5. User Experience Flows

### 5.1 First-Time Setup Flow
1. **App Launch** → Main screen with "Select Team" button
2. **Team Selection Modal** → Choose sport (Football/Basketball) first
3. **Team List** → Browse and select team from searchable list with rankings
4. **Selection Confirmation** → Team highlighted with checkmark, "Done" button enabled
5. **Return to Main** → Selected team displayed with "Start Live Activity" option

### 5.2 Live Activity Start Flow (Enhanced UX)
1. **User Taps "Start Live Activity"** → Loading spinner appears with "Checking for games..."
2. **Games Found** → Green success message: "Live Activity Active" with explanation
3. **No Games** → Orange info message: "No games scheduled for today" with "Try Again" button
4. **Error State** → Orange warning with specific error message and "Try Again" option
5. **Active State** → Green confirmation with "Stop Live Activity" option

### 5.3 Game Day Experience  
1. **Morning of Game** → User can start Live Activity, sees countdown
2. **Pre-Game Window** → Live Activity appears with countdown
3. **Game Starts** → Activity updates to live score format
4. **During Game** → Automatic score and time updates every 15 seconds
5. **Game Ends** → Activity shows "FINAL" status
6. **5 Minutes Later** → Activity automatically dismisses

### 5.4 Off-Day Experience
1. **No Scheduled Games** → "Start Live Activity" shows informative message
2. **App Launch** → Shows selected team with clear status
3. **Team Change** → "Select Team" button available anytime
4. **Passive State** → App waits for next game day with clear user feedback

## 6. Functional Requirements

### 6.1 Core Requirements
- **FR-001**: App must support iOS 16.1+ for Live Activities
- **FR-002**: Support college football and basketball only
- **FR-003**: One active team selection per sport
- **FR-004**: Local timezone-based game scheduling
- **FR-005**: Automatic 5-minute post-game dismissal
- **FR-006**: Background updates during live games

### 6.2 Display Requirements
- **FR-007**: Live Activities must show on lock screen
- **FR-008**: Dynamic Island integration required
- **FR-009**: Team rankings displayed when available
- **FR-010**: Real-time score updates during live games
- **FR-011**: Countdown timers for upcoming games (no zero scores displayed)
- **FR-012**: Period and time remaining display for live games
- **FR-013**: Sport-specific period formatting (quarters vs halves)
- **FR-014**: Compact text formatting for Dynamic Island space constraints

### 6.3 Data Requirements
- **FR-015**: ESPN API integration for live data
- **FR-016**: Team colors and branding support
- **FR-017**: Game status tracking (scheduled, live, final)
- **FR-018**: Multi-period game support (quarters, halves)
- **FR-019**: Current period and time remaining data from ESPN API
- **FR-020**: Game start time tracking for countdown calculations

## 7. Non-Functional Requirements

### 7.1 Performance
- **NFR-001**: Live Activity updates within 30 seconds of real events
- **NFR-002**: App launch time under 2 seconds
- **NFR-003**: Minimal battery impact from background updates
- **NFR-004**: Network requests cached appropriately

### 7.2 Reliability
- **NFR-005**: Activities must survive device restarts
- **NFR-006**: Graceful handling of network failures
- **NFR-007**: Automatic recovery from API rate limiting
- **NFR-008**: Data validation for all external API responses

### 7.3 Usability
- **NFR-009**: Team selection interface with search/filter
- **NFR-010**: Clear visual hierarchy in Live Activities
- **NFR-011**: Accessible design following iOS guidelines
- **NFR-012**: Consistent color schemes matching team branding
- **NFR-013**: Loading states and user feedback for all async operations
- **NFR-014**: Error messages must be actionable and user-friendly
- **NFR-015**: Visual distinction between different app states (loading, error, success)

## 8. Constraints and Limitations

### 8.1 Technical Constraints
- iOS 16.1+ required (Live Activities limitation)
- Physical device required for testing (Simulator limitation)
- ESPN API rate limits (specific limits TBD)
- ActivityKit maximum of 8 hours per Live Activity

### 8.2 Design Constraints
- One team per sport to maintain focus
- Limited information density in Dynamic Island
- Apple's Live Activity design guidelines
- Team branding usage rights and guidelines

### 8.3 Business Constraints
- Free ESPN API usage (may have limitations)
- College sports only (licensing considerations)
- No gambling-related features
- No social sharing initially

## 9. Success Metrics

### 9.1 User Engagement
- Daily active users during team's season
- Live Activity interaction rates
- Team selection retention rates
- App session duration and frequency

### 9.2 Technical Performance
- Live Activity reliability (uptime during games)
- Update accuracy and timeliness
- Battery usage impact measurements
- API response time and success rates

### 9.3 User Satisfaction
- App Store ratings and reviews
- User feedback on accuracy and timeliness
- Retention rate throughout sports seasons
- Feature usage analytics

## 10. Future Enhancements

### 10.1 Phase 2 Features
- Multiple team tracking
- Professional sports support (NFL, NBA)
- Customizable notification preferences
- Game highlights integration

### 10.2 Phase 3 Features
- Social features (friend's teams)
- Historical game data and statistics
- Playoff bracket tracking
- Widget support for iOS home screen

### 10.3 Advanced Features
- Apple Watch complications
- Siri integration for voice queries
- Machine learning for personalized timing
- Integration with calendar apps for game scheduling