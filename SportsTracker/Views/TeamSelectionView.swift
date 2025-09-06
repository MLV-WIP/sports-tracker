import SwiftUI

struct TeamSelectionView: View {
    @StateObject private var settings = UserSettings.shared
    @State private var availableTeams: [Team] = []
    @State private var isLoading = false
    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss
    
    private var filteredTeams: [Team] {
        if searchText.isEmpty {
            return availableTeams
        }
        return availableTeams.filter { team in
            team.name.localizedCaseInsensitiveContains(searchText) ||
            team.abbreviation.localizedCaseInsensitiveContains(searchText) ||
            team.conference?.localizedCaseInsensitiveContains(searchText) ?? false
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if settings.selectedSport == nil {
                    sportSelectionView
                } else {
                    teamSelectionView
                }
            }
            .navigationTitle("Select Team")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if settings.selectedSport != nil {
                        Button("Back") {
                            settings.selectedSport = nil
                            // Don't clear teams - let them reload when sport is reselected
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .disabled(!settings.hasSelectedTeam)
                }
            }
        }
        .onChange(of: settings.selectedSport) { _, newSport in
            if newSport != nil {
                loadTeamsForSport()
            } else {
                // Clear teams when sport is deselected
                availableTeams = []
            }
        }
        .onAppear {
            // Load teams if we already have a sport selected
            if settings.selectedSport != nil && availableTeams.isEmpty {
                loadTeamsForSport()
            }
        }
    }
    
    private var sportSelectionView: some View {
        List {
            Section("Select Sport") {
                ForEach(Sport.allCases, id: \.self) { sport in
                    Button(action: {
                        settings.selectedSport = sport
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(sport.displayName)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("\(sport.totalPeriods) \(sport.periodName.lowercased())s")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
    
    private var teamSelectionView: some View {
        Group {
            if isLoading {
                VStack {
                    ProgressView()
                    Text("Loading teams...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    Section("Select Your Team") {
                        ForEach(filteredTeams) { team in
                            Button(action: {
                                settings.selectedTeamId = team.id
                                Logger.info("Selected team: \(team.name)", category: .userSettings)
                            }) {
                                TeamRowView(
                                    team: team,
                                    isSelected: settings.selectedTeamId == team.id
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Search teams...")
            }
        }
    }
    
    private func loadTeamsForSport() {
        guard let sport = settings.selectedSport else { return }
        
        isLoading = true
        
        // TODO: Replace with actual API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.availableTeams = mockTeams(for: sport)
            self.isLoading = false
        }
    }
    
    private func mockTeams(for sport: Sport) -> [Team] {
        Logger.info("Loading teams for sport: \(sport)", category: .userSettings)
        let teams = TeamDatabase.teams(for: sport).sorted { $0.name < $1.name }
        Logger.info("Loaded \(teams.count) teams", category: .userSettings)
        return teams
    }
}

struct TeamRowView: View {
    let team: Team
    let isSelected: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(team.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if let ranking = team.ranking {
                        Text("#\(ranking)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange)
                            .cornerRadius(8)
                    }
                }
                
                if let conference = team.conference {
                    Text(conference)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Text(team.abbreviation)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(team.primaryUIColor)
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    TeamSelectionView()
}