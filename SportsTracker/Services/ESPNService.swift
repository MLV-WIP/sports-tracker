import Foundation

@MainActor
class ESPNService: ObservableObject {
    static let shared = ESPNService()
    
    private let baseURL = "https://site.api.espn.com/apis/site/v2/sports"
    private let session = URLSession.shared
    
    private init() {}
    
    // MARK: - Game Data
    
    func fetchTodaysGames(for teamId: String, sport: Sport) async throws -> [Game] {
        Logger.info("Fetching today's games for team: \(teamId), sport: \(sport)", category: .espnAPI)
        
        let endpoint = sportEndpoint(for: sport)
        guard let url = URL(string: "\(baseURL)/\(endpoint)/scoreboard") else {
            Logger.error("Invalid URL for endpoint: \(endpoint)", category: .espnAPI)
            throw SportsTrackerError.espnAPIError("Invalid URL")
        }
        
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
            
            let today = Calendar.current.startOfDay(for: Date())
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
            
            let games = scoreboardResponse.events.compactMap { event in
                let gameDate = ISO8601DateFormatter().date(from: event.date) ?? Date()
                
                // Only return games for today in local timezone
                if gameDate >= today && gameDate < tomorrow {
                    // Check if this game involves the user's team
                    let homeTeamId = event.competitions.first?.competitors.first(where: { $0.homeAway == "home" })?.team.id
                    let awayTeamId = event.competitions.first?.competitors.first(where: { $0.homeAway == "away" })?.team.id
                    
                    if homeTeamId == teamId || awayTeamId == teamId {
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
        
        let gameDate = ISO8601DateFormatter().date(from: event.date) ?? Date()
        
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
        Team(
            id: espnTeam.id,
            name: espnTeam.displayName,
            abbreviation: espnTeam.abbreviation,
            sport: sport,
            conference: nil, // Would need additional API call
            division: nil,
            primaryColor: espnTeam.color ?? "000000",
            secondaryColor: espnTeam.alternateColor ?? "FFFFFF",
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