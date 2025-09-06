import ActivityKit
import Foundation

struct GameLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var homeScore: Int
        var awayScore: Int
        var clock: String?
        var quarter: String?
        var status: Game.GameStatus
        var lastUpdated: Date
        
        init(homeScore: Int = 0, awayScore: Int = 0, clock: String? = nil, quarter: String? = nil, status: Game.GameStatus = .scheduled, lastUpdated: Date = Date()) {
            self.homeScore = homeScore
            self.awayScore = awayScore
            self.clock = clock
            self.quarter = quarter
            self.status = status
            self.lastUpdated = lastUpdated
        }
    }
    
    var gameId: String
    var homeTeam: Team
    var awayTeam: Team
    var startTime: Date
    var sport: Sport
    
    init(gameId: String, homeTeam: Team, awayTeam: Team, startTime: Date, sport: Sport) {
        self.gameId = gameId
        self.homeTeam = homeTeam
        self.awayTeam = awayTeam
        self.startTime = startTime
        self.sport = sport
    }
}

extension GameLiveActivityAttributes {
    static var preview: GameLiveActivityAttributes {
        let homeTeam = Team(
            id: "1",
            name: "Alabama Crimson Tide",
            abbreviation: "ALA",
            sport: .football,
            conference: "SEC",
            division: nil,
            primaryColor: "#9E1B32",
            secondaryColor: "#FFFFFF",
            ranking: 1
        )
        
        let awayTeam = Team(
            id: "2",
            name: "Georgia Bulldogs",
            abbreviation: "UGA",
            sport: .football,
            conference: "SEC",
            division: nil,
            primaryColor: "#BA0C2F",
            secondaryColor: "#000000",
            ranking: 3
        )
        
        return GameLiveActivityAttributes(
            gameId: "preview-game",
            homeTeam: homeTeam,
            awayTeam: awayTeam,
            startTime: Date().addingTimeInterval(3600),
            sport: .football
        )
    }
}

extension GameLiveActivityAttributes.ContentState {
    static var preview: GameLiveActivityAttributes.ContentState {
        GameLiveActivityAttributes.ContentState(
            homeScore: 14,
            awayScore: 21,
            clock: "8:42",
            quarter: "2nd",
            status: Game.GameStatus.inProgress,
            lastUpdated: Date()
        )
    }
    
    static var previewFinal: GameLiveActivityAttributes.ContentState {
        GameLiveActivityAttributes.ContentState(
            homeScore: 31,
            awayScore: 24,
            clock: "Final",
            quarter: String?.none,
            status: Game.GameStatus.final,
            lastUpdated: Date()
        )
    }
    
    static var previewScheduled: GameLiveActivityAttributes.ContentState {
        GameLiveActivityAttributes.ContentState(
            homeScore: 0,
            awayScore: 0,
            clock: String?.none,
            quarter: String?.none,
            status: Game.GameStatus.scheduled,
            lastUpdated: Date()
        )
    }
}