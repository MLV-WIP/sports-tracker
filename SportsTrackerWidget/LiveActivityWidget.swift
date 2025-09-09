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
            .activityBackgroundTint(context.state.game.homeTeam.primaryUIColor)
            .activitySystemActionForegroundColor(.white)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here
                DynamicIslandExpandedRegion(.leading) {
                    TeamView(
                        team: context.state.game.homeTeam,
                        score: context.state.game.homeScore,
                        ranking: context.state.game.homeTeam.ranking
                    )
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TeamView(
                        team: context.state.game.awayTeam,
                        score: context.state.game.awayScore,
                        ranking: context.state.game.awayTeam.ranking
                    )
                }
                DynamicIslandExpandedRegion(.center) {
                    GameStatusView(
                        game: context.state.game
                    )
                }
                DynamicIslandExpandedRegion(.bottom) {
                    TimeRemainingView(
                        clock: context.state.game.timeRemaining,
                        status: context.state.game.status
                    )
                }
            } compactLeading: {
                TeamScoreView(
                    abbreviation: context.state.game.homeTeam.abbreviation,
                    score: context.state.game.homeScore,
                    color: context.state.game.homeTeam.primaryUIColor
                )
            } compactTrailing: {
                TeamScoreView(
                    abbreviation: context.state.game.awayTeam.abbreviation,
                    score: context.state.game.awayScore,
                    color: context.state.game.awayTeam.primaryUIColor
                )
            } minimal: {
                ScoreDifferenceView(
                    homeScore: context.state.game.homeScore,
                    awayScore: context.state.game.awayScore,
                    homeTeam: context.state.game.homeTeam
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
                if let ranking = state.game.homeTeam.ranking {
                    Text("#\(ranking)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Ranked number \(ranking)")
                }
                
                Text(state.game.homeTeam.abbreviation)
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityLabel(state.game.homeTeam.name)
                
                Text("\(state.game.homeScore)")
                    .font(.title)
                    .fontWeight(.heavy)
                    .accessibilityLabel("\(state.game.homeTeam.name) score: \(state.game.homeScore)")
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            
            // Game status and time
            VStack(spacing: 2) {
                Text(state.game.status.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if state.game.status == .scheduled {
                    Text(state.game.scheduledDate.formatted(date: .omitted, time: .shortened))
                        .font(.caption2)
                        .fontWeight(.medium)
                } else if let clock = state.game.timeRemaining {
                    Text(clock)
                        .font(.caption2)
                        .fontWeight(.medium)
                    
                    Text("Q\(state.game.currentPeriod)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityGameStatus)
            
            // Away team
            VStack(alignment: .center, spacing: 4) {
                if let ranking = state.game.awayTeam.ranking {
                    Text("#\(ranking)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Ranked number \(ranking)")
                }
                
                Text(state.game.awayTeam.abbreviation)
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityLabel(state.game.awayTeam.name)
                
                Text("\(state.game.awayScore)")
                    .font(.title)
                    .fontWeight(.heavy)
                    .accessibilityLabel("\(state.game.awayTeam.name) score: \(state.game.awayScore)")
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
        }
        .padding()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityGameSummary)
    }
    
    private var accessibilityGameStatus: String {
        if state.game.status == .scheduled {
            return "Game starts at \(state.game.scheduledDate.formatted(date: .omitted, time: .shortened))"
        } else if let clock = state.game.timeRemaining {
            return "\(clock) remaining in Q\(state.game.currentPeriod)"
        } else {
            return state.game.status.displayName
        }
    }
    
    private var accessibilityGameSummary: String {
        let homeTeamName = state.game.homeTeam.name
        let awayTeamName = state.game.awayTeam.name
        
        if state.game.status == .scheduled {
            return "\(homeTeamName) versus \(awayTeamName). Game starts at \(state.game.scheduledDate.formatted(date: .omitted, time: .shortened))."
        } else {
            return "\(homeTeamName) \(state.game.homeScore), \(awayTeamName) \(state.game.awayScore). \(accessibilityGameStatus)."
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
    let game: Game
    
    var body: some View {
        VStack(spacing: 1) {
            Text(game.status.displayName)
                .font(.caption2)
                .fontWeight(.medium)
            
            if game.status == .inProgress {
                Text("Q\(game.currentPeriod)")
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
    GameLiveActivityAttributes.previewContentState
}