import Foundation

struct Game: Codable, Identifiable, Hashable {
    let id: String
    let homeTeam: Team
    let awayTeam: Team
    let sport: Sport
    let scheduledDate: Date
    var status: GameStatus
    var homeScore: Int
    var awayScore: Int
    var currentPeriod: Int
    var timeRemaining: String?
    var lastUpdated: Date
    
    enum GameStatus: String, Codable, CaseIterable {
        case scheduled = "scheduled"
        case inProgress = "in_progress" 
        case halftime = "halftime"
        case final = "final"
        case postponed = "postponed"
        case cancelled = "cancelled"
        
        var displayName: String {
            switch self {
            case .scheduled:
                return "Scheduled"
            case .inProgress:
                return "Live"
            case .halftime:
                return "Halftime"
            case .final:
                return "Final"
            case .postponed:
                return "Postponed"
            case .cancelled:
                return "Cancelled"
            }
        }
    }
    
    var isToday: Bool {
        Calendar.current.isDate(scheduledDate, inSameDayAs: Date())
    }
    
    var isLive: Bool {
        status == .inProgress
    }
    
    var shouldShowLiveActivity: Bool {
        guard isToday else { return false }
        
        switch status {
        case .scheduled:
            // Show activity on game day
            return true
        case .inProgress, .halftime:
            // Show during live game
            return true
        case .final:
            // Show for 5 minutes after game ends
            let fiveMinutesAgo = Date().addingTimeInterval(-5 * 60)
            return lastUpdated >= fiveMinutesAgo
        case .postponed, .cancelled:
            return false
        }
    }
    
    var timeUntilGame: TimeInterval {
        scheduledDate.timeIntervalSince(Date())
    }
    
    var formattedTimeUntilGame: String {
        let interval = timeUntilGame
        if interval <= 0 { return "Game Started" }
        
        let hours = Int(interval) / 3600
        let minutes = Int(interval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var userTeam: Team? {
        // TODO: Get from user preferences
        // For now, return the home team as placeholder
        return homeTeam
    }
    
    var opponentTeam: Team? {
        guard let userTeam = userTeam else { return nil }
        return userTeam.id == homeTeam.id ? awayTeam : homeTeam
    }
    
    var userTeamScore: Int {
        guard let userTeam = userTeam else { return 0 }
        return userTeam.id == homeTeam.id ? homeScore : awayScore
    }
    
    var opponentScore: Int {
        guard let userTeam = userTeam else { return 0 }
        return userTeam.id == homeTeam.id ? awayScore : homeScore
    }
}
