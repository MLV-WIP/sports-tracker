import Foundation

enum Sport: String, CaseIterable, Codable {
    case football = "football"
    case basketball = "basketball"
    
    var displayName: String {
        switch self {
        case .football:
            return "Football"
        case .basketball:
            return "Basketball"
        }
    }
    
    var periodName: String {
        switch self {
        case .football:
            return "Quarter"
        case .basketball:
            return "Half"
        }
    }
    
    var totalPeriods: Int {
        switch self {
        case .football:
            return 4
        case .basketball:
            return 2
        }
    }
    
    var periodDuration: TimeInterval {
        switch self {
        case .football:
            return 15 * 60 // 15 minutes
        case .basketball:
            return 20 * 60 // 20 minutes
        }
    }
}