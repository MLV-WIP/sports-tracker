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
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Last Updated: \(context.state.lastUpdated.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                }
            } compactLeading: {
                VStack {
                    Text(context.attributes.homeTeam)
                        .font(.caption2)
                    if shouldShowScores(context) {
                        Text("\(context.state.homeScore)")
                            .font(.caption)
                            .fontWeight(.semibold)
                    } else if shouldShowCountdown(context) {
                        Text("vs")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            } compactTrailing: {
                VStack {
                    Text(context.attributes.awayTeam)
                        .font(.caption2)
                    if shouldShowScores(context) {
                        Text("\(context.state.awayScore)")
                            .font(.caption)
                            .fontWeight(.semibold)
                    } else if shouldShowCountdown(context) {
                        Text(getCountdownText(context))
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                }
            } minimal: {
                if shouldShowScores(context) {
                    Text("\(context.state.homeScore)-\(context.state.awayScore)")
                        .font(.caption2)
                } else if shouldShowCountdown(context) {
                    Text(getCountdownText(context))
                        .font(.caption2)
                } else {
                    Text(getPeriodDisplay(context))
                        .font(.caption2)
                }
            }
            .widgetURL(URL(string: "sportsTracker://game"))
            .keylineTint(Color.blue)
        }
    }
}

#Preview("Live Activity - Live Game", as: .content, using: SportsTrackerWidgetAttributes(gameId: "test", homeTeam: "ISU", awayTeam: "TEX")) {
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
        gameStartTime: Date().addingTimeInterval(3600),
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
}