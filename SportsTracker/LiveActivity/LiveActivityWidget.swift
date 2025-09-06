import ActivityKit
import WidgetKit
import SwiftUI

struct GameLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: GameLiveActivityAttributes.self) { context in
            // Lock screen/banner UI goes here
            GameLiveActivityView(
                attributes: context.attributes,
                state: context.state,
                isLockScreen: true
            )
            .activityBackgroundTint(context.attributes.homeTeam.primaryUIColor)
            .activitySystemActionForegroundColor(.white)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here
                DynamicIslandExpandedRegion(.leading) {
                    TeamView(
                        team: context.attributes.homeTeam,
                        score: context.state.homeScore,
                        ranking: context.attributes.homeTeam.ranking
                    )
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TeamView(
                        team: context.attributes.awayTeam,
                        score: context.state.awayScore,
                        ranking: context.attributes.awayTeam.ranking
                    )
                }
                DynamicIslandExpandedRegion(.center) {
                    GameStatusView(
                        attributes: context.attributes,
                        state: context.state
                    )
                }
                DynamicIslandExpandedRegion(.bottom) {
                    TimeRemainingView(
                        clock: context.state.clock,
                        status: context.state.status
                    )
                }
            } compactLeading: {
                TeamScoreView(
                    abbreviation: context.attributes.homeTeam.abbreviation,
                    score: context.state.homeScore,
                    color: context.attributes.homeTeam.primaryUIColor
                )
            } compactTrailing: {
                TeamScoreView(
                    abbreviation: context.attributes.awayTeam.abbreviation,
                    score: context.state.awayScore,
                    color: context.attributes.awayTeam.primaryUIColor
                )
            } minimal: {
                ScoreDifferenceView(
                    homeScore: context.state.homeScore,
                    awayScore: context.state.awayScore,
                    homeTeam: context.attributes.homeTeam
                )
            }
        }
    }
}

struct GameLiveActivityView: View {
    let attributes: GameLiveActivityAttributes
    let state: GameLiveActivityAttributes.ContentState
    let isLockScreen: Bool
    
    var body: some View {
        HStack {
            // Home team
            VStack(alignment: .center, spacing: 4) {
                if let ranking = attributes.homeTeam.ranking {
                    Text("#\(ranking)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Ranked number \(ranking)")
                }
                
                Text(attributes.homeTeam.abbreviation)
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityLabel(attributes.homeTeam.name)
                
                Text("\(state.homeScore)")
                    .font(.title)
                    .fontWeight(.heavy)
                    .accessibilityLabel("\(attributes.homeTeam.name) score: \(state.homeScore)")
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            
            // Game status and time
            VStack(spacing: 2) {
                Text(state.status.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if state.status == .scheduled {
                    Text(attributes.startTime.formatted(date: .omitted, time: .shortened))
                        .font(.caption2)
                        .fontWeight(.medium)
                } else if let clock = state.clock {
                    Text(clock)
                        .font(.caption2)
                        .fontWeight(.medium)
                    
                    if let quarter = state.quarter {
                        Text(quarter)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityGameStatus)
            
            // Away team
            VStack(alignment: .center, spacing: 4) {
                if let ranking = attributes.awayTeam.ranking {
                    Text("#\(ranking)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Ranked number \(ranking)")
                }
                
                Text(attributes.awayTeam.abbreviation)
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityLabel(attributes.awayTeam.name)
                
                Text("\(state.awayScore)")
                    .font(.title)
                    .fontWeight(.heavy)
                    .accessibilityLabel("\(attributes.awayTeam.name) score: \(state.awayScore)")
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
        }
        .padding()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityGameSummary)
    }
    
    private var accessibilityGameStatus: String {
        if state.status == .scheduled {
            return "Game starts at \(attributes.startTime.formatted(date: .omitted, time: .shortened))"
        } else if let clock = state.clock, let quarter = state.quarter {
            return "\(clock) remaining in \(quarter)"
        } else {
            return state.status.displayName
        }
    }
    
    private var accessibilityGameSummary: String {
        let homeTeamName = attributes.homeTeam.name
        let awayTeamName = attributes.awayTeam.name
        
        if state.status == .scheduled {
            return "\(homeTeamName) versus \(awayTeamName). Game starts at \(attributes.startTime.formatted(date: .omitted, time: .shortened))."
        } else {
            return "\(homeTeamName) \(state.homeScore), \(awayTeamName) \(state.awayScore). \(accessibilityGameStatus)."
        }
    }
}

struct TeamView: View {
    let team: Team?
    let score: Int
    let ranking: Int?
    
    var body: some View {
        VStack(alignment: .center, spacing: 2) {
            if let ranking = ranking {
                Text("#\(ranking)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Text(team?.abbreviation ?? "")
                .font(.caption)
                .fontWeight(.semibold)
            
            Text("\(score)")
                .font(.title2)
                .fontWeight(.bold)
        }
    }
}

struct TeamScoreView: View {
    let abbreviation: String
    let score: Int
    let color: Color
    
    var body: some View {
        VStack(alignment: .center, spacing: 1) {
            Text(abbreviation)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(color)
            
            Text("\(score)")
                .font(.caption)
                .fontWeight(.bold)
        }
    }
}

struct GameStatusView: View {
    let attributes: GameLiveActivityAttributes
    let state: GameLiveActivityAttributes.ContentState
    
    var body: some View {
        VStack(spacing: 1) {
            Text(state.status.displayName)
                .font(.caption2)
                .fontWeight(.medium)
            
            if state.status == .inProgress, let quarter = state.quarter {
                Text(quarter)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct TimeRemainingView: View {
    let clock: String?
    let status: Game.GameStatus
    
    var body: some View {
        if status == .scheduled {
            Text("Scheduled")
                .font(.caption2)
                .fontWeight(.medium)
        } else if let clock = clock, status == .inProgress {
            Text(clock)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
    }
}

struct ScoreDifferenceView: View {
    let homeScore: Int
    let awayScore: Int
    let homeTeam: Team
    
    var body: some View {
        let difference = homeScore - awayScore
        let isWinning = difference > 0
        let isTied = difference == 0
        
        if isTied {
            Text("=")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
        } else {
            Text(isWinning ? "+\(difference)" : "\(difference)")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(isWinning ? .green : .red)
        }
    }
}

#Preview("Live Activity", as: .content, using: GameLiveActivityAttributes.preview) {
    GameLiveActivity()
} contentStates: {
    GameLiveActivityAttributes.ContentState.preview
}