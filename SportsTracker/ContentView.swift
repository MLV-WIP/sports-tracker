import SwiftUI
import ActivityKit

struct ContentView: View {
    @StateObject private var settings = UserSettings.shared
    @EnvironmentObject private var gameManager: GameManager
    @State private var showingTeamSelection = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "sportscourt")
                    .imageScale(.large)
                    .foregroundStyle(.tint)
                    .font(.system(size: 60))
                    .accessibilityLabel("Sports court icon")
                    .accessibilityHidden(true) // Decorative icon
                
                Text("Sports Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .accessibilityAddTraits(.isHeader)
                
                if settings.hasSelectedTeam {
                    selectedTeamView
                    
                    liveActivitySection
                } else {
                    Text("Select a team to get started")
                        .foregroundColor(.secondary)
                    
                    Button("Select Team") {
                        showingTeamSelection = true
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Select your team")
                    .accessibilityHint("Choose which sports team you want to follow")
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingTeamSelection) {
            TeamSelectionView()
        }
    }
    
    @ViewBuilder
    private var liveActivitySection: some View {
        VStack(spacing: 12) {
            if gameManager.isLoading {
                // Loading state
                VStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("Checking for games...")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else if let error = gameManager.lastError {
                // Error state
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.title2)
                        .foregroundColor(.orange)
                    
                    Text("Unable to start Live Activity")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(error.contains("No games") ? 
                         "No games scheduled for today. Live Activities will start automatically when your team has a game." : 
                         error)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Button("Try Again") {
                        Task {
                            await gameManager.startTrackingTodaysGame()
                        }
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 4)
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            } else if gameManager.currentActivity != nil {
                // Active state
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                    
                    Text("Live Activity Active")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                    
                    Text("You'll see live scores on your Lock Screen and Dynamic Island during the game.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Stop Live Activity") {
                        Task {
                            await gameManager.stopCurrentActivity()
                        }
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 4)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            } else {
                // Default state - ready to start
                VStack(spacing: 8) {
                    Button("Start Live Activity") {
                        Task {
                            await gameManager.startTrackingTodaysGame()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Start tracking today's game")
                    .accessibilityHint("Begins live score tracking for your selected team's game")
                    
                    Text("Live Activities show real-time scores on your Lock Screen and Dynamic Island during games.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
        }
    }
    
    @ViewBuilder
    private var selectedTeamView: some View {
        VStack(spacing: 8) {
            Text("Following")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(settings.selectedTeam?.name ?? "Selected Team")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(settings.selectedSport?.displayName ?? "")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
}

#Preview {
    ContentView()
}