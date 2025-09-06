import Foundation

@MainActor
class UserSettings: ObservableObject {
    static let shared = UserSettings()
    @Published var selectedTeamId: String? {
        didSet {
            UserDefaults.standard.set(selectedTeamId, forKey: "selectedTeamId")
        }
    }
    
    @Published var selectedSport: Sport? {
        didSet {
            if let sport = selectedSport {
                UserDefaults.standard.set(sport.rawValue, forKey: "selectedSport")
            } else {
                UserDefaults.standard.removeObject(forKey: "selectedSport")
            }
        }
    }
    
    init() {
        self.selectedTeamId = UserDefaults.standard.string(forKey: "selectedTeamId")
        
        if let sportRawValue = UserDefaults.standard.string(forKey: "selectedSport") {
            self.selectedSport = Sport(rawValue: sportRawValue)
        }
    }
    
    var hasSelectedTeam: Bool {
        selectedTeamId != nil && selectedSport != nil
    }
    
    var selectedTeam: Team? {
        guard let teamId = selectedTeamId,
              let sport = selectedSport else { return nil }
        
        return TeamDatabase.shared.team(withId: teamId, sport: sport)
    }
}