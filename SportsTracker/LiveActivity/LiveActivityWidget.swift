import ActivityKit
import WidgetKit
import SwiftUI

struct GameLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: GameLiveActivityAttributes.self) { context in
            // Lock screen/banner UI goes here
            GameLiveActivityView(
                game: context.state.game,
                isLockScreen: true
            )
            .activityBackgroundTint(context.state.game.userTeam?.primaryUIColor ?? .blue)
            .activitySystemActionForegroundColor(.white)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here
                DynamicIslandExpandedRegion(.leading) {
                    TeamView(
                        team: context.state.game.userTeam,
                        score: context.state.game.userTeamScore,
                        ranking: context.state.game.userTeam?.ranking
                    )
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TeamView(
                        team: context.state.game.opponentTeam,
                        score: context.state.game.opponentScore,
                        ranking: context.state.game.opponentTeam?.ranking
                    )
                }
                DynamicIslandExpandedRegion(.center) {
                    GameStatusView(game: context.state.game)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    TimeRemainingView(game: context.state.game)
                }
            } compactLeading: {
                TeamScoreView(
                    abbreviation: context.state.game.userTeam?.abbreviation ?? "",
                    score: context.state.game.userTeamScore,
                    color: context.state.game.userTeam?.primaryUIColor ?? .blue
                )
            } compactTrailing: {
                TeamScoreView(
                    abbreviation: context.state.game.opponentTeam?.abbreviation ?? "",
                    score: context.state.game.opponentScore,
                    color: context.state.game.opponentTeam?.primaryUIColor ?? .red
                )
            } minimal: {
                ScoreDifferenceView(game: context.state.game)
            }
        }
    }
}

struct GameLiveActivityView: View {
    let game: Game
    let isLockScreen: Bool
    
    var body: some View {
        HStack {
            // User's team
            VStack(alignment: .center, spacing: 4) {
                if let ranking = game.userTeam?.ranking {
                    Text("#\(ranking)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Ranked number \(ranking)")
                }
                
                Text(game.userTeam?.abbreviation ?? "")
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityLabel(game.userTeam?.name ?? "Team")
                
                Text("\(game.userTeamScore)")
                    .font(.title)
                    .fontWeight(.heavy)
                    .accessibilityLabel("\(game.userTeam?.name ?? "Team") score: \(game.userTeamScore)")
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            
            // Game status and time
            VStack(spacing: 2) {
                Text(game.status.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if game.status == .scheduled {
                    Text(game.formattedTimeUntilGame)
                        .font(.caption2)
                        .fontWeight(.medium)
                } else if let timeRemaining = game.timeRemaining {
                    Text(timeRemaining)
                        .font(.caption2)
                        .fontWeight(.medium)
                    
                    Text("\(game.sport.periodName) \(game.currentPeriod)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityGameStatus)
            
            // Opponent team
            VStack(alignment: .center, spacing: 4) {
                if let ranking = game.opponentTeam?.ranking {
                    Text("#\(ranking)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Ranked number \(ranking)")
                }
                
                Text(game.opponentTeam?.abbreviation ?? "")
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityLabel(game.opponentTeam?.name ?? "Team")
                
                Text("\(game.opponentScore)")
                    .font(.title)
                    .fontWeight(.heavy)
                    .accessibilityLabel("\(game.opponentTeam?.name ?? "Team") score: \(game.opponentScore)")
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
        }
        .padding()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityGameSummary)
    }
    
    private var accessibilityGameStatus: String {
        if game.status == .scheduled {
            return "Game starts in \(game.formattedTimeUntilGame)"
        } else if let timeRemaining = game.timeRemaining {
            return "\(timeRemaining) remaining in \(game.sport.periodName.lowercased()) \(game.currentPeriod)"
        } else {
            return game.status.displayName
        }
    }
    
    private var accessibilityGameSummary: String {
        let userTeamName = game.userTeam?.name ?? "Your team"
        let opponentName = game.opponentTeam?.name ?? "Opponent"
        
        if game.status == .scheduled {
            return "\(userTeamName) versus \(opponentName). Game starts in \(game.formattedTimeUntilGame)."
        } else {
            return "\(userTeamName) \(game.userTeamScore), \(opponentName) \(game.opponentScore). \(accessibilityGameStatus)."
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
                Text("\(game.sport.periodName) \(game.currentPeriod)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct TimeRemainingView: View {
    let game: Game
    
    var body: some View {
        if game.status == .scheduled {
            Text(game.formattedTimeUntilGame)
                .font(.caption2)
                .fontWeight(.medium)
        } else if let timeRemaining = game.timeRemaining, game.status == .inProgress {
            Text(timeRemaining)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
    }
}

struct ScoreDifferenceView: View {
    let game: Game
    
    var body: some View {
        let difference = game.userTeamScore - game.opponentScore
        let isWinning = difference > 0
        let isTied = difference == 0
        
        if game.status == .scheduled {
            Text("⏰")
                .font(.caption)
        } else {
            Text(isTied ? "=" : (isWinning ? "+\(difference)" : "\(difference)"))
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(isTied ? .secondary : (isWinning ? .green : .red))
        }
    }
}

#Preview("Live Activity", as: .content, using: GameLiveActivityAttributes.preview) {
    GameLiveActivity()
} contentStates: {
    GameLiveActivityAttributes.previewContentState
}