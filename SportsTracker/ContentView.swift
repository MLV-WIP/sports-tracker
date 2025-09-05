import SwiftUI
import ActivityKit

struct ContentView: View {
    @StateObject private var settings = UserSettings()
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
                    
                    Button("Start Live Activity") {
                        Task {
                            await gameManager.startTrackingTodaysGame()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(gameManager.currentActivity != nil)
                    .accessibilityLabel("Start tracking today's game")
                    .accessibilityHint("Begins live score tracking for your selected team's game")
                    
                    if gameManager.currentActivity != nil {
                        Button("Stop Live Activity") {
                            Task {
                                await gameManager.stopCurrentActivity()
                            }
                        }
                        .buttonStyle(.bordered)
                        .accessibilityLabel("Stop live activity")
                        .accessibilityHint("Stops the current live score tracking")
                    }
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
    private var selectedTeamView: some View {
        VStack(spacing: 8) {
            Text("Following")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // TODO: Get actual team data based on selectedTeamId
            Text("Your Selected Team")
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