import ActivityKit
import Foundation

struct GameLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var game: Game
        var lastUpdated: Date
    }
    
    // Fixed attributes that don't change during the activity
    var gameId: String
    var homeTeamId: String
    var awayTeamId: String
    var sport: Sport
    var scheduledDate: Date
}

extension GameLiveActivityAttributes {
    static var preview: GameLiveActivityAttributes {
        let homeTeam = Team(
            id: "duke",
            name: "Duke Blue Devils",
            abbreviation: "DUKE",
            sport: .basketball,
            conference: "ACC",
            division: nil,
            primaryColor: "003087",
            secondaryColor: "FFFFFF",
            logoURL: nil,
            ranking: 5
        )
        
        let awayTeam = Team(
            id: "unc",
            name: "North Carolina Tar Heels",
            abbreviation: "UNC",
            sport: .basketball,
            conference: "ACC",
            division: nil,
            primaryColor: "7BAFD4",
            secondaryColor: "FFFFFF",
            logoURL: nil,
            ranking: 8
        )
        
        return GameLiveActivityAttributes(
            gameId: "preview-game",
            homeTeamId: homeTeam.id,
            awayTeamId: awayTeam.id,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(3600) // 1 hour from now
        )
    }
    
    static var previewContentState: ContentState {
        let homeTeam = Team(
            id: "duke",
            name: "Duke Blue Devils",
            abbreviation: "DUKE",
            sport: .basketball,
            conference: "ACC",
            division: nil,
            primaryColor: "003087",
            secondaryColor: "FFFFFF",
            logoURL: nil,
            ranking: 5
        )
        
        let awayTeam = Team(
            id: "unc",
            name: "North Carolina Tar Heels",
            abbreviation: "UNC",
            sport: .basketball,
            conference: "ACC",
            division: nil,
            primaryColor: "7BAFD4",
            secondaryColor: "FFFFFF",
            logoURL: nil,
            ranking: 8
        )
        
        let game = Game(
            id: "preview-game",
            homeTeam: homeTeam,
            awayTeam: awayTeam,
            sport: .basketball,
            scheduledDate: Date(),
            status: .inProgress,
            homeScore: 67,
            awayScore: 72,
            currentPeriod: 2,
            timeRemaining: "8:24",
            lastUpdated: Date()
        )
        
        return ContentState(
            game: game,
            lastUpdated: Date()
        )
    }
}