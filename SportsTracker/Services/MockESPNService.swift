import Foundation

#if DEBUG
@MainActor
class MockESPNService: ObservableObject {
    static let shared = MockESPNService()
    
    private init() {}
    
    // MARK: - Mock Data
    
    private let mockFootballTeams = TeamDatabase.footballTeams.prefix(10).map { $0 }
    private let mockBasketballTeams = TeamDatabase.basketballTeams.prefix(10).map { $0 }
    
    func fetchTodaysGames(for teamId: String, sport: Sport) async throws -> [Game] {
        Logger.info("Mock: Fetching today's games for team: \(teamId), sport: \(sport)", category: .espnAPI)
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        guard let userTeam = TeamDatabase.team(withId: teamId, sport: sport) else {
            throw SportsTrackerError.invalidTeamData
        }
        
        // Create opponent team
        let opponents = TeamDatabase.teams(for: sport).filter { $0.id != teamId }
        guard let opponent = opponents.randomElement() else {
            throw SportsTrackerError.invalidTeamData
        }
        
        // Create mock game based on current time
        let now = Date()
        let calendar = Calendar.current
        
        // Create different game scenarios based on current hour
        let currentHour = calendar.component(.hour, from: now)
        let gameStatus: Game.GameStatus
        let homeScore: Int
        let awayScore: Int
        let timeRemaining: String?
        let currentPeriod: Int
        
        switch currentHour {
        case 0...11: // Morning - scheduled game
            gameStatus = .scheduled
            homeScore = 0
            awayScore = 0
            timeRemaining = nil
            currentPeriod = 1
            
        case 12...17: // Afternoon - live game
            gameStatus = .inProgress
            homeScore = Int.random(in: 35...85)
            awayScore = Int.random(in: 30...80)
            timeRemaining = "\(Int.random(in: 1...15)):\(String(format: "%02d", Int.random(in: 0...59)))"
            currentPeriod = sport == .basketball ? Int.random(in: 1...2) : Int.random(in: 1...4)
            
        case 18...20: // Evening - halftime
            gameStatus = .halftime
            homeScore = Int.random(in: 25...45)
            awayScore = Int.random(in: 20...40)
            timeRemaining = nil
            currentPeriod = sport == .basketball ? 1 : 2
            
        default: // Night - final game
            gameStatus = .final
            homeScore = Int.random(in: 65...95)
            awayScore = Int.random(in: 60...90)
            timeRemaining = nil
            currentPeriod = sport == .basketball ? 2 : 4
        }
        
        let gameTime = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: now) ?? now
        
        let game = Game(
            id: "mock-game-\(teamId)",
            homeTeam: Bool.random() ? userTeam : opponent,
            awayTeam: Bool.random() ? userTeam : opponent,
            sport: sport,
            scheduledDate: gameTime,
            status: gameStatus,
            homeScore: homeScore,
            awayScore: awayScore,
            currentPeriod: currentPeriod,
            timeRemaining: timeRemaining,
            lastUpdated: now
        )
        
        Logger.info("Mock: Created game - \(game.homeTeam.abbreviation) vs \(game.awayTeam.abbreviation), Status: \(game.status)", category: .espnAPI)
        
        return [game]
    }
    
    func fetchTeams(for sport: Sport) async throws -> [Team] {
        Logger.info("Mock: Fetching teams for sport: \(sport)", category: .espnAPI)
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        let teams = TeamDatabase.teams(for: sport)
        Logger.info("Mock: Returning \(teams.count) teams", category: .espnAPI)
        
        return teams
    }
    
    func fetchRankings(for sport: Sport) async throws -> [String: Int] {
        Logger.info("Mock: Fetching rankings for sport: \(sport)", category: .espnAPI)
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
        
        let teams = TeamDatabase.teams(for: sport)
        var rankings: [String: Int] = [:]
        
        // Assign random rankings to top 25 teams
        let topTeams = Array(teams.shuffled().prefix(25))
        for (index, team) in topTeams.enumerated() {
            rankings[team.id] = index + 1
        }
        
        Logger.info("Mock: Generated rankings for \(rankings.count) teams", category: .espnAPI)
        
        return rankings
    }
}
#endif