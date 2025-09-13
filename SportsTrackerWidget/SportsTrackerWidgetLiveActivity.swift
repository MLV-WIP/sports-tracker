import ActivityKit
import WidgetKit
import SwiftUI

struct SportsTrackerWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var homeScore: Int
        var awayScore: Int
        var status: String
        var lastUpdated: Date
        var currentPeriod: Int
        var timeRemaining: String?
        var gameStartTime: Date?
        var sport: String
    }

    public struct TeamInfo: Codable, Hashable {
        var id: String
        var name: String
        var abbreviation: String
        var primaryColor: String
        var secondaryColor: String
        var logoURL: String?
    }

    // Fixed non-changing properties about your activity go here!
    var gameId: String
    var homeTeam: TeamInfo
    var awayTeam: TeamInfo
}

struct SportsTrackerWidgetLiveActivity: Widget {
    
    // MARK: - Helper Functions
    
    private func shouldShowCountdown(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> Bool {
        return context.state.status == "Scheduled" && context.state.gameStartTime != nil
    }
    
    private func shouldShowScores(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> Bool {
        let status = context.state.status
        return status == "Live" || status == "Final" || status == "Halftime"
    }
    
    private func getCountdownText(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> String {
        guard let startTime = context.state.gameStartTime else { return "Game Time" }
        
        let timeInterval = startTime.timeIntervalSince(Date())
        if timeInterval <= 0 { return "Game Time" }
        
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "Starting"
        }
    }
    
    private func getCompactCountdownText(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> String {
        guard let startTime = context.state.gameStartTime else { return "Soon" }
        
        let timeInterval = startTime.timeIntervalSince(Date())
        if timeInterval <= 0 { return "Now" }
        
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h\(minutes > 0 ? String(minutes) : "")"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "Now"
        }
    }
    
    private func getPeriodDisplay(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> String {
        let period = context.state.currentPeriod
        let sport = context.state.sport
        let timeRemaining = context.state.timeRemaining ?? ""
        
        if context.state.status == "Halftime" {
            return "Halftime"
        }
        
        if context.state.status == "Final" {
            return "Final"
        }
        
        guard context.state.status == "Live" else {
            return context.state.status
        }
        
        let periodName: String
        if sport == "football" {
            switch period {
            case 1: periodName = "1st"
            case 2: periodName = "2nd"  
            case 3: periodName = "3rd"
            case 4: periodName = "4th"
            case 5: periodName = "OT"
            default: periodName = "OT\(period - 4)"
            }
        } else { // basketball
            switch period {
            case 1: periodName = "1st Half"
            case 2: periodName = "2nd Half"
            case 3: periodName = "OT"
            default: periodName = "OT\(period - 2)"
            }
        }
        
        if !timeRemaining.isEmpty && timeRemaining != "0:00" {
            return "\(periodName) • \(timeRemaining)"
        } else {
            return periodName
        }
    }
    
    private func getCompactPeriodDisplay(_ context: ActivityViewContext<SportsTrackerWidgetAttributes>) -> String {
        let period = context.state.currentPeriod
        let sport = context.state.sport
        let timeRemaining = context.state.timeRemaining ?? ""
        
        if context.state.status == "Halftime" {
            return "HT"
        }
        
        if context.state.status == "Final" {
            return "Final"
        }
        
        guard context.state.status == "Live" else {
            return context.state.status
        }
        
        let periodName: String
        if sport == "football" {
            switch period {
            case 1: periodName = "Q1"
            case 2: periodName = "Q2"  
            case 3: periodName = "Q3"
            case 4: periodName = "Q4"
            case 5: periodName = "OT"
            default: periodName = "OT\(period - 4)"
            }
        } else { // basketball
            switch period {
            case 1: periodName = "H1"
            case 2: periodName = "H2"
            case 3: periodName = "OT"
            default: periodName = "OT\(period - 2)"
            }
        }
        
        if !timeRemaining.isEmpty && timeRemaining != "0:00" {
            return timeRemaining
        } else {
            return periodName
        }
    }

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SportsTrackerWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            let homeColor = Color(hex: context.attributes.homeTeam.primaryColor) ?? .blue
            let awayColor = Color(hex: context.attributes.awayTeam.primaryColor) ?? .red

            VStack {
                HStack(spacing: 20) {
                    // Left team section
                    VStack(spacing: 6) {
                        // Team logo
                        CachedAsyncImage(
                            teamId: context.attributes.homeTeam.id,
                            size: 32
                        )

                        // Team name
                        Text(context.attributes.homeTeam.abbreviation)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }

                    Spacer()

                    // Center content (countdown or period info)
                    VStack(spacing: 4) {
                        if shouldShowCountdown(context) {
                            Text("VS")
                                .font(.system(size: 9))
                                .fontWeight(.ultraLight)
                                .foregroundColor(.white.opacity(0.5))
                            Text("Starts in")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.8))
                            Text(getCountdownText(context))
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        } else {
                            Text(getPeriodDisplay(context))
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                        }
                    }

                    Spacer()

                    // Right team section
                    VStack(spacing: 6) {
                        // Team logo
                        CachedAsyncImage(
                            teamId: context.attributes.awayTeam.id,
                            size: 32
                        )

                        // Team name
                        Text(context.attributes.awayTeam.abbreviation)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                }

                // Scores row (if showing scores)
                if shouldShowScores(context) {
                    HStack {
                        Text("\(context.state.homeScore)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(homeColor)

                        Spacer()

                        Text("\(context.state.awayScore)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(awayColor)
                    }
                    .padding(.top, 8)
                }
            }
            .padding()
            .background(
                // Team color gradient: HomeColor -> Black -> AwayColor
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: homeColor, location: 0.0),
                        .init(color: .black, location: 0.5),
                        .init(color: awayColor, location: 1.0)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .opacity(0.8)
            )
            .activitySystemActionForegroundColor(Color.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        VStack(spacing: 4) {
                            // Team logo
                            CachedAsyncImage(
                                teamId: context.attributes.homeTeam.id,
                                size: 24
                            )

                            // Team name
                            Text(context.attributes.homeTeam.abbreviation)
                                .font(.caption2)
                                .fontWeight(.medium)
                        }

                        // VS text positioned to the right of home team
                        if shouldShowCountdown(context) {
                            Text("VS")
                                .font(.system(size: 9, weight: .light))
                                .foregroundColor(.secondary.opacity(0.8))
                        }

                        // Score (if applicable)
                        if shouldShowScores(context) {
                            Text("\(context.state.homeScore)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: context.attributes.homeTeam.primaryColor) ?? .blue)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    HStack(spacing: 8) {
                        // Score (if applicable)
                        if shouldShowScores(context) {
                            Text("\(context.state.awayScore)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: context.attributes.awayTeam.primaryColor) ?? .red)
                        }

                        VStack(spacing: 4) {
                            // Team logo
                            CachedAsyncImage(
                                teamId: context.attributes.awayTeam.id,
                                size: 24
                            )

                            // Team name
                            Text(context.attributes.awayTeam.abbreviation)
                                .font(.caption2)
                                .fontWeight(.medium)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        if shouldShowCountdown(context) {
                            Text("Starts in")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                            Text(getCountdownText(context))
                                .font(.system(size: 16, weight: .semibold))
                        } else {
                            Text(getPeriodDisplay(context))
                                .font(.system(size: 13, weight: .medium))
                        }
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Last Updated: \(context.state.lastUpdated.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                }
            } compactLeading: {
                VStack(spacing: 1) {
                    // Mini team logo (omit if not available)
                    CachedAsyncImage(
                        teamId: context.attributes.homeTeam.id,
                        size: 16
                    )

                    if shouldShowScores(context) {
                        Text("\(context.state.homeScore)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(hex: context.attributes.homeTeam.primaryColor) ?? .blue)
                    } else if shouldShowCountdown(context) {
                        Text("vs")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.leading, 4)
            } compactTrailing: {
                VStack(spacing: 1) {
                    // Mini team logo (omit if not available)
                    CachedAsyncImage(
                        teamId: context.attributes.awayTeam.id,
                        size: 16
                    )

                    if shouldShowScores(context) {
                        Text("\(context.state.awayScore)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(hex: context.attributes.awayTeam.primaryColor) ?? .red)
                    } else if shouldShowCountdown(context) {
                        Text(getCompactCountdownText(context))
                            .font(.system(size: 10, weight: .semibold))
                    } else {
                        Text(getCompactPeriodDisplay(context))
                            .font(.system(size: 10, weight: .semibold))
                    }
                }
                .padding(.trailing, 4)
            } minimal: {
                HStack(spacing: 2) {
                    if shouldShowScores(context) {
                        Text("\(context.state.homeScore)")
                            .font(.system(size: 12, weight: .bold))
                        Text("-")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                        Text("\(context.state.awayScore)")
                            .font(.system(size: 12, weight: .bold))
                    } else if shouldShowCountdown(context) {
                        Text(getCompactCountdownText(context))
                            .font(.system(size: 11, weight: .semibold))
                    } else {
                        Text(getCompactPeriodDisplay(context))
                            .font(.system(size: 11, weight: .semibold))
                    }
                }
                .padding(.horizontal, 2)
            }
            .widgetURL(URL(string: "sportsTracker://game"))
            .keylineTint(Color.blue)
        }
    }
}

#Preview("Live Activity - Different States", as: .content, using: SportsTrackerWidgetAttributes(
    gameId: "test",
    homeTeam: SportsTrackerWidgetAttributes.TeamInfo(
        id: "iowa-state",
        name: "Iowa State Cyclones",
        abbreviation: "ISU",
        primaryColor: "CC0000",
        secondaryColor: "FFCC00",
        logoURL: nil
    ),
    awayTeam: SportsTrackerWidgetAttributes.TeamInfo(
        id: "texas",
        name: "Texas Longhorns",
        abbreviation: "TEX",
        primaryColor: "BF5700",
        secondaryColor: "FFFFFF",
        logoURL: nil
    )
)) {
    SportsTrackerWidgetLiveActivity()
} contentStates: {
    SportsTrackerWidgetAttributes.ContentState(
        homeScore: 14, 
        awayScore: 7, 
        status: "Live", 
        lastUpdated: Date(),
        currentPeriod: 2,
        timeRemaining: "8:32",
        gameStartTime: nil,
        sport: "football"
    )
    SportsTrackerWidgetAttributes.ContentState(
        homeScore: 0, 
        awayScore: 0, 
        status: "Scheduled", 
        lastUpdated: Date(),
        currentPeriod: 1,
        timeRemaining: nil,
        gameStartTime: Date().addingTimeInterval(1800),
        sport: "football"
    )
    SportsTrackerWidgetAttributes.ContentState(
        homeScore: 78, 
        awayScore: 82, 
        status: "Live", 
        lastUpdated: Date(),
        currentPeriod: 2,
        timeRemaining: "12:45",
        gameStartTime: nil,
        sport: "basketball"
    )
    SportsTrackerWidgetAttributes.ContentState(
        homeScore: 24, 
        awayScore: 31, 
        status: "Halftime", 
        lastUpdated: Date(),
        currentPeriod: 2,
        timeRemaining: nil,
        gameStartTime: nil,
        sport: "football"
    )
}