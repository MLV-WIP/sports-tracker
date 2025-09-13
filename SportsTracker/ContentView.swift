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
                    
                    #if DEBUG
                    debugTestSection
                    
                    VStack(spacing: 8) {
                        Text("Live Activity Diagnostics")
                            .font(.headline)
                            .foregroundColor(.blue)
                        
                        Button("Check Requirements") {
                            gameManager.checkLiveActivityRequirements()
                        }
                        .buttonStyle(.bordered)
                        .font(.caption)
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                    #endif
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
                
                // Build info at bottom
                VStack(spacing: 4) {
                    Text(getCommitHash())
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Build information: \(getCommitHash())")
                }
                .padding(.bottom, 8)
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
            } else if gameManager.isWaitingForGameDay {
                // Waiting state - no games today (normal)
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    Text("Waiting for Game Day")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text("No games scheduled for today. Live Activities will start automatically when your team has a game.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Button("Check Again") {
                        Task {
                            await gameManager.startTrackingTodaysGame()
                        }
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 4)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            } else if let error = gameManager.lastError {
                // Error state - actual failures
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                    
                    Text("Unable to Check for Games")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                    
                    Text(error)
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
                .background(Color.red.opacity(0.1))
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
                    
                    if let activity = gameManager.currentActivity {
                        Text("Activity ID: \(activity.id)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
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
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Text("Following")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(settings.selectedTeam?.name ?? "Selected Team")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                
                Text(settings.selectedSport?.displayName ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Button("Change Team") {
                // Stop any active Live Activity when changing teams
                if gameManager.currentActivity != nil {
                    Task {
                        await gameManager.stopCurrentActivity()
                    }
                }
                showingTeamSelection = true
            }
            .font(.caption)
            .foregroundColor(.blue)
            .accessibilityLabel("Change selected team")
            .accessibilityHint("Opens team selection to choose a different team")
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    #if DEBUG
    @ViewBuilder
    private var debugTestSection: some View {
        VStack(spacing: 12) {
            Text("Debug Test Mode")
                .font(.headline)
                .foregroundColor(.orange)
            
            Text("Mock Game Testing")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 8) {
                Button("Starting in 1hr") {
                    Task {
                        await gameManager.startMockGameStartingInHour()
                    }
                }
                .buttonStyle(.bordered)
                .font(.caption)
                
                Button("In Progress") {
                    Task {
                        await gameManager.startMockGameInProgress()
                    }
                }
                .buttonStyle(.bordered)
                .font(.caption)
                
                Button("Just Finished") {
                    Task {
                        await gameManager.startMockGameJustFinished()
                    }
                }
                .buttonStyle(.bordered)
                .font(.caption)
            }
            
            if gameManager.isTestMode {
                Button("Stop Mock Game") {
                    Task {
                        await gameManager.stopMockGame()
                    }
                }
                .buttonStyle(.bordered)
                .font(.caption)
                .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
    #endif
    
    /// Get the current build info for display  
    private func getCommitHash() -> String {
        // Use current git commit hash (will be populated by build script)
        let commitHash = getCurrentCommitHash()
        return "Build \(commitHash)"
    }
    
    /// Get commit hash - will be updated by build script for production
    private func getCurrentCommitHash() -> String {
        // This will be replaced by the build script with actual commit hash
        // For now, return a development placeholder
        return "dev"
    }
    
    /// Get app version as fallback
    private func getCurrentAppVersion() -> String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            return version
        }
        return "1.0"
    }
    
}

#Preview {
    ContentView()
}