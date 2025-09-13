import Foundation

@MainActor
class ESPNService: ObservableObject {
    static let shared = ESPNService()
    
    private let baseURL = "https://site.api.espn.com/apis/site/v2/sports"
    private let session = URLSession.shared
    
    #if DEBUG
    var mockMode: MockGameMode? = nil
    #endif
    
    private init() {}
    
    #if DEBUG
    enum MockGameMode {
        case upcomingInHour
        case inProgress
        case justFinished
    }
    #endif
    
    // MARK: - Game Data
    
    func fetchTodaysGames(for teamId: String, sport: Sport) async throws -> [Game] {
        Logger.info("Fetching today's games for team: \(teamId), sport: \(sport)", category: .espnAPI)
        
        // Get team abbreviation from our database for matching
        guard let selectedTeam = TeamDatabase.shared.team(withId: teamId, sport: sport) else {
            Logger.error("Team not found in database: \(teamId)", category: .espnAPI)
            throw SportsTrackerError.espnAPIError("Team not found: \(teamId)")
        }
        
        #if DEBUG
        if let mockMode = mockMode {
            Logger.info("Using mock mode: \(mockMode)", category: .espnAPI)
            return try await generateMockGames(for: selectedTeam, mockMode: mockMode)
        }
        #endif
        
        let teamAbbreviation = selectedTeam.abbreviation
        Logger.info("Looking for games with team abbreviation: \(teamAbbreviation)", category: .espnAPI)
        
        let endpoint = sportEndpoint(for: sport)
        // Try enhanced URL with groups parameter to get detailed team info including logos
        guard let url = URL(string: "\(baseURL)/\(endpoint)/scoreboard?groups=80") else {
            Logger.error("Invalid URL for endpoint: \(endpoint)", category: .espnAPI)
            throw SportsTrackerError.espnAPIError("Invalid URL")
        }

        print("🌐 Enhanced ESPN API URL: \(url)")
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                Logger.error("Invalid response type", category: .espnAPI)
                throw SportsTrackerError.espnAPIError("Invalid response")
            }
            
            guard httpResponse.statusCode == 200 else {
                Logger.error("HTTP error: \(httpResponse.statusCode)", category: LogCategory.espnAPI)
                throw SportsTrackerError.espnAPIError("HTTP \(httpResponse.statusCode)")
            }
            
            Logger.debug("Received \(data.count) bytes from ESPN API", category: LogCategory.espnAPI)
            
            let decoder = JSONDecoder()
            let scoreboardResponse = try decoder.decode(ESPNScoreboardResponse.self, from: data)

            // Debug: Log a sample team structure to understand the JSON format
            if let firstEvent = scoreboardResponse.events.first,
               let firstCompetitor = firstEvent.competitions.first?.competitors.first {
                print("🔍 Sample team JSON structure:")
                print("🔍 Team ID: \(firstCompetitor.team.id)")
                print("🔍 Team Name: \(firstCompetitor.team.displayName)")
                if let teamData = try? JSONEncoder().encode(firstCompetitor.team) {
                    if let jsonString = String(data: teamData, encoding: .utf8) {
                        print("🔍 Full Team JSON: \(jsonString)")
                    }
                }
            }
            
            // Define "today" as 12:00 AM to 11:59:59 PM in user's local timezone
            let calendar = Calendar.current
            let todayStart = calendar.startOfDay(for: Date())
            let todayEnd = calendar.date(byAdding: .day, value: 1, to: todayStart)!
            
            Logger.debug("Today range (local): \(todayStart) to \(todayEnd)", category: .espnAPI)
            
            let games: [Game] = scoreboardResponse.events.compactMap { event in
                // Parse ESPN date (expected to be in UTC) - try multiple formats
                let gameStartUTC: Date
                
                // Create multiple formatters for different ESPN date formats
                let formatters = [
                    // ESPN format: "2025-09-13T23:45Z" (no seconds)
                    {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm'Z'"
                        formatter.timeZone = TimeZone(abbreviation: "UTC")
                        return formatter
                    }(),
                    // ESPN format with seconds: "2025-09-13T23:45:00Z"
                    {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss'Z'"
                        formatter.timeZone = TimeZone(abbreviation: "UTC")
                        return formatter
                    }(),
                    // Standard ISO8601 with fractional seconds
                    {
                        let formatter = ISO8601DateFormatter()
                        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                        return formatter
                    }(),
                    // ISO8601 without fractional seconds
                    {
                        let formatter = ISO8601DateFormatter()
                        formatter.formatOptions = [.withInternetDateTime]
                        return formatter
                    }(),
                    // Basic ISO8601
                    ISO8601DateFormatter()
                ]
                
                var parsedDate: Date?
                for formatter in formatters {
                    if let dateFormatter = formatter as? DateFormatter {
                        if let date = dateFormatter.date(from: event.date) {
                            parsedDate = date
                            break
                        }
                    } else if let isoFormatter = formatter as? ISO8601DateFormatter {
                        if let date = isoFormatter.date(from: event.date) {
                            parsedDate = date
                            break
                        }
                    }
                }
                
                guard let date = parsedDate else {
                    Logger.error("Failed to parse game date with any formatter: \(event.date)", category: .espnAPI)
                    return nil
                }
                
                gameStartUTC = date
                
                // Estimate game duration based on sport
                let estimatedDuration: TimeInterval
                switch sport {
                case .football:
                    estimatedDuration = 3.5 * 3600 // 3.5 hours in seconds
                case .basketball:
                    estimatedDuration = 2.5 * 3600 // 2.5 hours in seconds
                }
                
                let gameEndUTC = gameStartUTC.addingTimeInterval(estimatedDuration)
                
                Logger.debug("Game times - Start UTC: \(gameStartUTC), End UTC: \(gameEndUTC)", category: .espnAPI)
                
                // Check if either the start time OR end time falls within "today" in local timezone
                let gameStartFallsToday = gameStartUTC >= todayStart && gameStartUTC < todayEnd
                let gameEndFallsToday = gameEndUTC >= todayStart && gameEndUTC < todayEnd
                
                Logger.debug("Timezone check - Start falls today: \(gameStartFallsToday), End falls today: \(gameEndFallsToday)", category: .espnAPI)
                
                if gameStartFallsToday || gameEndFallsToday {
                    // Check if this game involves the user's team by comparing abbreviations
                    let homeTeamAbbr = event.competitions.first?.competitors.first(where: { $0.homeAway == "home" })?.team.abbreviation
                    let awayTeamAbbr = event.competitions.first?.competitors.first(where: { $0.homeAway == "away" })?.team.abbreviation
                    
                    Logger.debug("Game found: \(homeTeamAbbr ?? "?") vs \(awayTeamAbbr ?? "?"), looking for: \(teamAbbreviation)", category: .espnAPI)
                    
                    if homeTeamAbbr == teamAbbreviation || awayTeamAbbr == teamAbbreviation {
                        Logger.info("✅ Match found! Game involves \(teamAbbreviation)", category: .espnAPI)
                        return convertToGame(from: event, sport: sport)
                    }
                }
                return nil
            }
            
            Logger.info("Found \(games.count) games for team \(teamId) today", category: LogCategory.espnAPI)
            return games
            
        } catch let decodingError as DecodingError {
            Logger.error("JSON decoding error: \(decodingError)", category: LogCategory.espnAPI)
            throw SportsTrackerError.dataParsingError(decodingError.localizedDescription)
        } catch {
            Logger.error("Network error: \(error)", category: LogCategory.espnAPI)
            throw SportsTrackerError.networkUnavailable
        }
    }
    
    func fetchTeams(for sport: Sport) async throws -> [Team] {
        let endpoint = sportEndpoint(for: sport)
        let url = URL(string: "\(baseURL)/\(endpoint)/teams")!
        
        let (data, _) = try await session.data(from: url)
        let response = try JSONDecoder().decode(ESPNTeamsResponse.self, from: data)
        
        return response.sports.first?.leagues.first?.teams?.compactMap { teamWrapper in
            convertToTeam(from: teamWrapper.team, sport: sport)
        } ?? []
    }
    
    // MARK: - Rankings
    
    func fetchRankings(for sport: Sport) async throws -> [String: Int] {
        // ESPN rankings endpoint varies by sport
        let endpoint: String
        switch sport {
        case .football:
            endpoint = "football/college-football/rankings"
        case .basketball:
            endpoint = "basketball/mens-college-basketball/rankings"
        }
        
        let url = URL(string: "\(baseURL)/\(endpoint)")!
        
        do {
            let (data, _) = try await session.data(from: url)
            let response = try JSONDecoder().decode(ESPNRankingsResponse.self, from: data)
            
            var rankingsDict: [String: Int] = [:]
            
            // Get AP Poll rankings (usually the first ranking type)
            if let apPoll = response.rankings.first?.ranks {
                for rank in apPoll {
                    rankingsDict[rank.team.id] = rank.current
                }
            }
            
            return rankingsDict
        } catch {
            print("Rankings fetch failed: \(error)")
            return [:]
        }
    }
    
    // MARK: - Private Helpers
    
    private func sportEndpoint(for sport: Sport) -> String {
        switch sport {
        case .football:
            return "football/college-football"
        case .basketball:
            return "basketball/mens-college-basketball"
        }
    }
    
    private func convertToGame(from event: ESPNEvent, sport: Sport) -> Game? {
        guard let competition = event.competitions.first,
              let homeCompetitor = competition.competitors.first(where: { $0.homeAway == "home" }),
              let awayCompetitor = competition.competitors.first(where: { $0.homeAway == "away" }) else {
            return nil
        }
        
        let homeTeam = convertToTeam(from: homeCompetitor.team, sport: sport)
        let awayTeam = convertToTeam(from: awayCompetitor.team, sport: sport)
        
        // Use the same robust date parsing as in fetchTodaysGames
        let gameDate: Date = {
            let formatters = [
                // ESPN format: "2025-09-13T23:45Z" (no seconds)
                {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm'Z'"
                    formatter.timeZone = TimeZone(abbreviation: "UTC")
                    return formatter
                }(),
                // ESPN format with seconds: "2025-09-13T23:45:00Z"
                {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss'Z'"
                    formatter.timeZone = TimeZone(abbreviation: "UTC")
                    return formatter
                }(),
                {
                    let formatter = ISO8601DateFormatter()
                    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                    return formatter
                }(),
                {
                    let formatter = ISO8601DateFormatter()
                    formatter.formatOptions = [.withInternetDateTime]
                    return formatter
                }(),
                ISO8601DateFormatter()
            ]
            
            for formatter in formatters {
                if let dateFormatter = formatter as? DateFormatter {
                    if let date = dateFormatter.date(from: event.date) {
                        return date
                    }
                } else if let isoFormatter = formatter as? ISO8601DateFormatter {
                    if let date = isoFormatter.date(from: event.date) {
                        return date
                    }
                }
            }
            
            Logger.error("Could not parse date in convertToGame: \(event.date)", category: .espnAPI)
            return Date() // Fallback to current date
        }()
        
        let status = convertGameStatus(from: competition.status.type.name)
        
        return Game(
            id: event.id,
            homeTeam: homeTeam,
            awayTeam: awayTeam,
            sport: sport,
            scheduledDate: gameDate,
            status: status,
            homeScore: Int(homeCompetitor.score) ?? 0,
            awayScore: Int(awayCompetitor.score) ?? 0,
            currentPeriod: competition.status.period ?? 1,
            timeRemaining: competition.status.displayClock,
            lastUpdated: Date()
        )
    }
    
    private func convertToTeam(from espnTeam: ESPNTeam, sport: Sport) -> Team {
        // Extract logo URL - prefer smaller logos for better performance
        print("🔍 Processing team: \(espnTeam.displayName) (\(espnTeam.abbreviation))")
        print("🔍 Available logos: \(espnTeam.logos?.count ?? 0)")

        if let logos = espnTeam.logos {
            for (index, logo) in logos.enumerated() {
                print("🔍 Logo \(index): \(logo.href) (size: \(logo.width ?? 0)x\(logo.height ?? 0))")
            }
        } else {
            print("🔍 No logos array found for team \(espnTeam.abbreviation)")
        }

        let logoURL = espnTeam.logos?.first(where: { logo in
            // Prefer logos around 64-128px for optimal performance
            if let width = logo.width {
                return width >= 64 && width <= 128
            }
            return true
        })?.href ?? espnTeam.logos?.first?.href

        if let logoURL = logoURL {
            print("✅ Selected logo URL for \(espnTeam.abbreviation): \(logoURL)")
        } else {
            print("❌ No logo URL available for team \(espnTeam.abbreviation)")
        }

        return Team(
            id: espnTeam.id,
            name: espnTeam.displayName,
            abbreviation: espnTeam.abbreviation,
            sport: sport,
            conference: nil, // Would need additional API call
            division: nil,
            primaryColor: espnTeam.color ?? "000000",
            secondaryColor: espnTeam.alternateColor ?? "FFFFFF",
            logoURL: logoURL,
            ranking: nil // Set separately from rankings API
        )
    }
    
    private func convertGameStatus(from espnStatus: String) -> Game.GameStatus {
        switch espnStatus.lowercased() {
        case "status_scheduled":
            return .scheduled
        case "status_in_progress":
            return .inProgress
        case "status_halftime":
            return .halftime
        case "status_final":
            return .final
        case "status_postponed":
            return .postponed
        case "status_canceled":
            return .cancelled
        default:
            return .scheduled
        }
    }
}

// MARK: - ESPN API Response Models

struct ESPNScoreboardResponse: Codable {
    let events: [ESPNEvent]
}

struct ESPNEvent: Codable {
    let id: String
    let date: String
    let competitions: [ESPNCompetition]
}

struct ESPNCompetition: Codable {
    let competitors: [ESPNCompetitor]
    let status: ESPNStatus
}

struct ESPNCompetitor: Codable {
    let team: ESPNTeam
    let score: String
    let homeAway: String
}

struct ESPNTeam: Codable {
    let id: String
    let displayName: String
    let abbreviation: String
    let color: String?
    let alternateColor: String?
    let logos: [ESPNLogo]?
}

struct ESPNLogo: Codable {
    let href: String
    let width: Int?
    let height: Int?
}

struct ESPNStatus: Codable {
    let displayClock: String?
    let period: Int?
    let type: ESPNStatusType
}

struct ESPNStatusType: Codable {
    let name: String
}

struct ESPNTeamsResponse: Codable {
    let sports: [ESPNSport]
}

struct ESPNSport: Codable {
    let leagues: [ESPNLeague]
}

struct ESPNLeague: Codable {
    let teams: [ESPNTeamWrapper]?
}

struct ESPNTeamWrapper: Codable {
    let team: ESPNTeam
}

struct ESPNRankingsResponse: Codable {
    let rankings: [ESPNRanking]
}

struct ESPNRanking: Codable {
    let ranks: [ESPNRank]
}

struct ESPNRank: Codable {
    let current: Int
    let team: ESPNTeam
}

// MARK: - Mock Game Generation (Debug Only)

#if DEBUG
extension ESPNService {
    private func generateMockGames(for selectedTeam: Team, mockMode: MockGameMode) async throws -> [Game] {
        let mockOpponent = createMockOpponent(for: selectedTeam.sport)
        
        // Create mock ESPN response data that matches the real API structure
        let mockEvent = createMockESPNEvent(
            homeTeam: selectedTeam,
            awayTeam: mockOpponent,
            sport: selectedTeam.sport,
            mockMode: mockMode
        )
        
        // Use the existing parsing logic to convert ESPN data to Game
        guard let game = convertToGame(from: mockEvent, sport: selectedTeam.sport) else {
            throw SportsTrackerError.dataParsingError("Failed to parse mock game data")
        }
        
        return [game]
    }
    
    private func createMockESPNEvent(homeTeam: Team, awayTeam: Team, sport: Sport, mockMode: MockGameMode) -> ESPNEvent {
        let gameDate: Date
        let status: ESPNStatus
        let homeScore: String
        let awayScore: String
        
        switch mockMode {
        case .upcomingInHour:
            gameDate = Date().addingTimeInterval(3600) // 1 hour from now
            status = ESPNStatus(
                displayClock: nil,
                period: nil,
                type: ESPNStatusType(name: "STATUS_SCHEDULED")
            )
            homeScore = "0"
            awayScore = "0"
            
        case .inProgress:
            gameDate = Date().addingTimeInterval(-1800) // Started 30 minutes ago
            let (period, clock) = generateRandomGameState(for: sport)
            let statusName = period == 0 ? "STATUS_HALFTIME" : "STATUS_IN_PROGRESS"
            
            status = ESPNStatus(
                displayClock: clock,
                period: period > 0 ? period : nil,
                type: ESPNStatusType(name: statusName)
            )
            homeScore = String(Int.random(in: 0...35))
            awayScore = String(Int.random(in: 0...35))
            
        case .justFinished:
            gameDate = Date().addingTimeInterval(-7200) // Started 2 hours ago
            status = ESPNStatus(
                displayClock: "Final",
                period: sport == .football ? 4 : 2,
                type: ESPNStatusType(name: "STATUS_FINAL")
            )
            homeScore = String(Int.random(in: 14...42))
            awayScore = String(Int.random(in: 10...38))
        }
        
        let homeCompetitor = ESPNCompetitor(
            team: ESPNTeam(
                id: homeTeam.id,
                displayName: homeTeam.name,
                abbreviation: homeTeam.abbreviation,
                color: homeTeam.primaryColor,
                alternateColor: homeTeam.secondaryColor,
                logos: nil
            ),
            score: homeScore,
            homeAway: "home"
        )

        let awayCompetitor = ESPNCompetitor(
            team: ESPNTeam(
                id: awayTeam.id,
                displayName: awayTeam.name,
                abbreviation: awayTeam.abbreviation,
                color: awayTeam.primaryColor,
                alternateColor: awayTeam.secondaryColor,
                logos: nil
            ),
            score: awayScore,
            homeAway: "away"
        )
        
        let competition = ESPNCompetition(
            competitors: [homeCompetitor, awayCompetitor],
            status: status
        )
        
        // Create properly formatted ISO8601 date string that matches ESPN format
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]
        
        return ESPNEvent(
            id: "mock-\(UUID().uuidString)",
            date: isoFormatter.string(from: gameDate),
            competitions: [competition]
        )
    }
    
    private func createMockOpponent(for sport: Sport) -> Team {
        let opponents: [(name: String, abbreviation: String, color: String)] = {
            switch sport {
            case .football:
                return [
                    ("Oklahoma Sooners", "OU", "CC0000"),
                    ("Texas Longhorns", "TEX", "BF5700"),
                    ("Kansas Jayhawks", "KU", "0051BA"),
                    ("Baylor Bears", "BAY", "003015"),
                    ("TCU Horned Frogs", "TCU", "4D1979"),
                    ("West Virginia Mountaineers", "WVU", "002855")
                ]
            case .basketball:
                return [
                    ("Kansas Jayhawks", "KU", "0051BA"),
                    ("Baylor Bears", "BAY", "003015"),
                    ("Houston Cougars", "HOU", "C8102E"),
                    ("Cincinnati Bearcats", "CIN", "E00122"),
                    ("UCF Knights", "UCF", "000000"),
                    ("BYU Cougars", "BYU", "002654")
                ]
            }
        }()
        
        let opponent = opponents.randomElement()!
        
        return Team(
            id: "mock-\(opponent.abbreviation.lowercased())",
            name: opponent.name,
            abbreviation: opponent.abbreviation,
            sport: sport,
            conference: "Big 12",
            division: nil,
            primaryColor: opponent.color,
            secondaryColor: "FFFFFF",
            logoURL: nil, // Mock teams don't have logos
            ranking: nil
        )
    }
    
    private func generateRandomGameState(for sport: Sport) -> (period: Int, timeRemaining: String?) {
        switch sport {
        case .football:
            let periodType = Int.random(in: 1...6)
            switch periodType {
            case 1: // First quarter
                let minutes = Int.random(in: 0...15)
                let seconds = Int.random(in: 0...59)
                return (1, String(format: "%d:%02d", minutes, seconds))
            case 2: // Second quarter
                let minutes = Int.random(in: 0...15)
                let seconds = Int.random(in: 0...59)
                return (2, String(format: "%d:%02d", minutes, seconds))
            case 3: // Halftime
                return (0, "Halftime")
            case 4: // Third quarter
                let minutes = Int.random(in: 0...15)
                let seconds = Int.random(in: 0...59)
                return (3, String(format: "%d:%02d", minutes, seconds))
            case 5: // Fourth quarter
                let minutes = Int.random(in: 0...15)
                let seconds = Int.random(in: 0...59)
                return (4, String(format: "%d:%02d", minutes, seconds))
            case 6: // Overtime
                let minutes = Int.random(in: 0...15)
                let seconds = Int.random(in: 0...59)
                return (5, String(format: "%d:%02d OT", minutes, seconds))
            default:
                return (1, "15:00")
            }
            
        case .basketball:
            let half = Int.random(in: 1...2)
            let minutes = Int.random(in: 0...20)
            let seconds = Int.random(in: 0...59)
            return (half, String(format: "%d:%02d", minutes, seconds))
        }
    }
}
#endif