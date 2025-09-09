import SwiftUI
import ActivityKit

struct MainGameStatusView: View {
    @StateObject private var gameManager = GameManager.shared
    @StateObject private var userSettings = UserSettings.shared
    
    var body: some View {
        VStack(spacing: 20) {
            if let selectedTeam = userSettings.selectedTeam {
                VStack(spacing: 12) {
                    HStack {
                        Circle()
                            .fill(selectedTeam.primaryUIColor)
                            .frame(width: 20, height: 20)
                        
                        Text(selectedTeam.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text(selectedTeam.sport.rawValue.capitalized)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.secondary.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    
                    Divider()
                    
                    if let game = gameManager.currentGame {
                        GameDetailStatusView(game: game)
                    } else {
                        NoGameView(sport: selectedTeam.sport)
                    }
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                if gameManager.isLoading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Checking for games...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let error = gameManager.lastError {
                    HStack {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(.orange)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                
                #if DEBUG
                VStack(spacing: 8) {
                    Text("Debug Test Mode")
                        .font(.headline)
                        .foregroundColor(.orange)
                    
                    HStack(spacing: 6) {
                        Button("Starting in 1hr") {
                            Task {
                                await gameManager.startMockGameStartingInHour()
                            }
                        }
                        .buttonStyle(.bordered)
                        .font(.caption2)
                        
                        Button("In Progress") {
                            Task {
                                await gameManager.startMockGameInProgress()
                            }
                        }
                        .buttonStyle(.bordered)
                        .font(.caption2)
                        
                        Button("Just Finished") {
                            Task {
                                await gameManager.startMockGameJustFinished()
                            }
                        }
                        .buttonStyle(.bordered)
                        .font(.caption2)
                    }
                    
                    if gameManager.isTestMode {
                        Button("Stop Mock Game") {
                            Task {
                                await gameManager.stopMockGame()
                            }
                        }
                        .buttonStyle(.bordered)
                        .font(.caption2)
                        .foregroundColor(.red)
                    }
                    
                    Button("Check LA Reqs") {
                        gameManager.checkLiveActivityRequirements()
                    }
                    .buttonStyle(.bordered)
                    .font(.caption2)
                    .foregroundColor(.blue)
                }
                .padding(8)
                .background(Color.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                #endif
                
            } else {
                EmptyStateView()
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Game Status")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await gameManager.startTrackingTodaysGame()
            }
        }
    }
}

struct GameDetailStatusView: View {
    let game: Game
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                GameTeamScoreView(
                    team: game.homeTeam,
                    score: game.homeScore,
                    isHome: true
                )
                
                VStack {
                    Text(game.status.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let timeRemaining = game.timeRemaining, !timeRemaining.isEmpty {
                        Text(timeRemaining)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                GameTeamScoreView(
                    team: game.awayTeam,
                    score: game.awayScore,
                    isHome: false
                )
            }
            
            GameStatusIndicatorView(game: game)
        }
    }
}

struct GameTeamScoreView: View {
    let team: Team
    let score: Int
    let isHome: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                if !isHome {
                    Text("@")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Circle()
                    .fill(team.primaryUIColor)
                    .frame(width: 12, height: 12)
                
                Text(team.abbreviation)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            
            Text("\(score)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct GameStatusIndicatorView: View {
    let game: Game
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            
            Text(statusText)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var statusColor: Color {
        switch game.status {
        case .scheduled:
            return .blue
        case .inProgress:
            return .green
        case .halftime:
            return .orange
        case .final:
            return .gray
        case .postponed, .cancelled:
            return .red
        }
    }
    
    private var statusText: String {
        switch game.status {
        case .scheduled:
            return "Scheduled for \(game.scheduledDate.formatted(date: .omitted, time: .shortened))"
        case .inProgress:
            return "Live Activity Active"
        case .halftime:
            return "Halftime"
        case .final:
            return "Game Final"
        case .postponed:
            return "Postponed"
        case .cancelled:
            return "Cancelled"
        }
    }
}

struct NoGameView: View {
    let sport: Sport
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: sport == .football ? "football" : "basketball")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            
            Text("No games today")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Check back on game days for live score tracking")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "sportscourt")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("Select Your Team")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Choose a team to start tracking live game scores with Dynamic Island and Live Activities")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }
}


#Preview {
    NavigationView {
        MainGameStatusView()
    }
}