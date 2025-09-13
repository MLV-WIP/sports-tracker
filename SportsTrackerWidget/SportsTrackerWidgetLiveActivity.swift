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

    // Fixed non-changing properties about your activity go here!
    var gameId: String
    var homeTeam: String
    var awayTeam: String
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
            VStack {
                HStack {
                    VStack {
                        Text(context.attributes.homeTeam)
                            .font(.headline)
                        if shouldShowScores(context) {
                            Text("\(context.state.homeScore)")
                                .font(.title)
                                .fontWeight(.bold)
                        } else if shouldShowCountdown(context) {
                            Text("vs")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    VStack {
                        if shouldShowCountdown(context) {
                            Text("Starts in")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(getCountdownText(context))
                                .font(.headline)
                                .fontWeight(.semibold)
                        } else {
                            Text(getPeriodDisplay(context))
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                    }
                    
                    Spacer()
                    
                    VStack {
                        Text(context.attributes.awayTeam)
                            .font(.headline)
                        if shouldShowScores(context) {
                            Text("\(context.state.awayScore)")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                    }
                }
            }
            .padding()
            .activityBackgroundTint(Color.blue)
            .activitySystemActionForegroundColor(Color.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here
                DynamicIslandExpandedRegion(.leading) {
                    VStack {
                        Text(context.attributes.homeTeam)
                            .font(.caption)
                        if shouldShowScores(context) {
                            Text("\(context.state.homeScore)")
                                .font(.title2)
                                .fontWeight(.bold)
                        } else if shouldShowCountdown(context) {
                            Text("vs")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack {
                        Text(context.attributes.awayTeam)
                            .font(.caption)
                        if shouldShowScores(context) {
                            Text("\(context.state.awayScore)")
                                .font(.title2)
                                .fontWeight(.bold)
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
                    Text(context.attributes.homeTeam)
                        .font(.system(size: 11, weight: .medium))
                        .lineLimit(1)
                    if shouldShowScores(context) {
                        Text("\(context.state.homeScore)")
                            .font(.system(size: 13, weight: .bold))
                    } else if shouldShowCountdown(context) {
                        Text("vs")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.leading, 4)
            } compactTrailing: {
                VStack(spacing: 1) {
                    if shouldShowScores(context) {
                        Text(context.attributes.awayTeam)
                            .font(.system(size: 11, weight: .medium))
                            .lineLimit(1)
                        Text("\(context.state.awayScore)")
                            .font(.system(size: 13, weight: .bold))
                    } else if shouldShowCountdown(context) {
                        Text(context.attributes.awayTeam)
                            .font(.system(size: 11, weight: .medium))
                            .lineLimit(1)
                        Text(getCompactCountdownText(context))
                            .font(.system(size: 10, weight: .semibold))
                    } else {
                        Text(context.attributes.awayTeam)
                            .font(.system(size: 11, weight: .medium))
                            .lineLimit(1)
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

#Preview("Live Activity - Different States", as: .content, using: SportsTrackerWidgetAttributes(gameId: "test", homeTeam: "IOWA ST", awayTeam: "TEXAS")) {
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