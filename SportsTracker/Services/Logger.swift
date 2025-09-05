import Foundation
import os.log

enum LogCategory: String, CaseIterable {
    case general = "com.sportsTracker.general"
    case liveActivity = "com.sportsTracker.liveActivity"
    case espnAPI = "com.sportsTracker.espnAPI"
    case gameManager = "com.sportsTracker.gameManager"
    case userSettings = "com.sportsTracker.userSettings"
}

struct Logger {
    private static let subsystem = "com.sportsTracker.app"
    
    static func log(_ message: String, category: LogCategory = .general, type: OSLogType = .default) {
        let logger = os.Logger(subsystem: subsystem, category: category.rawValue)
        logger.log(level: type, "\(message)")
    }
    
    static func info(_ message: String, category: LogCategory = .general) {
        log(message, category: category, type: .info)
    }
    
    static func error(_ message: String, category: LogCategory = .general) {
        log(message, category: category, type: .error)
    }
    
    static func debug(_ message: String, category: LogCategory = .general) {
        log(message, category: category, type: .debug)
    }
    
    static func fault(_ message: String, category: LogCategory = .general) {
        log(message, category: category, type: .fault)
    }
}

// MARK: - Error Types

enum SportsTrackerError: LocalizedError {
    case networkUnavailable
    case espnAPIError(String)
    case invalidTeamData
    case liveActivityFailed(String)
    case backgroundTaskFailed
    case dataParsingError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "Network connection is unavailable. Please check your internet connection."
        case .espnAPIError(let message):
            return "ESPN API Error: \(message)"
        case .invalidTeamData:
            return "Invalid team data received. Please try selecting a different team."
        case .liveActivityFailed(let message):
            return "Live Activity failed to start: \(message)"
        case .backgroundTaskFailed:
            return "Background task failed. Live scores may not update when app is closed."
        case .dataParsingError(let message):
            return "Data parsing error: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkUnavailable:
            return "Check your WiFi or cellular connection and try again."
        case .espnAPIError:
            return "The ESPN service may be temporarily unavailable. Try again in a few minutes."
        case .invalidTeamData:
            return "Try reselecting your team or restart the app."
        case .liveActivityFailed:
            return "Make sure Live Activities are enabled in Settings and try again."
        case .backgroundTaskFailed:
            return "Enable Background App Refresh for Sports Tracker in Settings."
        case .dataParsingError:
            return "This may be a temporary issue. Try again in a few minutes."
        }
    }
}