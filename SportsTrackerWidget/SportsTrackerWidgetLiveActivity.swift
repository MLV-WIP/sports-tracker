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
    }

    // Fixed non-changing properties about your activity go here!
    var gameId: String
    var homeTeam: String
    var awayTeam: String
}

struct SportsTrackerWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SportsTrackerWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                HStack {
                    VStack {
                        Text(context.attributes.homeTeam)
                        Text("\(context.state.homeScore)")
                            .font(.title)
                    }
                    Spacer()
                    VStack {
                        Text(context.state.status)
                            .font(.caption)
                    }
                    Spacer()
                    VStack {
                        Text(context.attributes.awayTeam)
                        Text("\(context.state.awayScore)")
                            .font(.title)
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
                        Text("\(context.state.homeScore)")
                            .font(.title2)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack {
                        Text(context.attributes.awayTeam)
                            .font(.caption)
                        Text("\(context.state.awayScore)")
                            .font(.title2)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.status)
                        .font(.caption)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Last Updated: \(context.state.lastUpdated.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                }
            } compactLeading: {
                VStack {
                    Text(context.attributes.homeTeam)
                        .font(.caption2)
                    Text("\(context.state.homeScore)")
                        .font(.caption)
                }
            } compactTrailing: {
                VStack {
                    Text(context.attributes.awayTeam)
                        .font(.caption2)
                    Text("\(context.state.awayScore)")
                        .font(.caption)
                }
            } minimal: {
                Text("\(context.state.homeScore)-\(context.state.awayScore)")
                    .font(.caption2)
            }
            .widgetURL(URL(string: "sportsTracker://game"))
            .keylineTint(Color.blue)
        }
    }
}

#Preview("Live Activity", as: .content, using: SportsTrackerWidgetAttributes(gameId: "test", homeTeam: "ISU", awayTeam: "TEX")) {
    SportsTrackerWidgetLiveActivity()
} contentStates: {
    SportsTrackerWidgetAttributes.ContentState(homeScore: 14, awayScore: 7, status: "Q2", lastUpdated: Date())
}