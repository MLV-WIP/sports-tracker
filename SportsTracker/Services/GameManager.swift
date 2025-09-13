import Foundation
import ActivityKit
import BackgroundTasks
import UIKit

// Live Activity Attributes - must match widget extension
struct SportsTrackerWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var homeScore: Int
        var awayScore: Int
        var status: String
        var lastUpdated: Date
        var currentPeriod: Int
        var timeRemaining: String?
        var gameStartTime: Date?
        var sport: String
    }

    public struct TeamInfo: Codable, Hashable {
        var id: String
        var name: String
        var abbreviation: String
        var primaryColor: String
        var secondaryColor: String
        var logoURL: String?
    }

    var gameId: String
    var homeTeam: TeamInfo
    var awayTeam: TeamInfo
}

@MainActor
class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var currentGame: Game?
    @Published var currentActivity: Activity<SportsTrackerWidgetAttributes>?
    @Published var isLoading: Bool = false
    @Published var lastError: String?
    @Published var isWaitingForGameDay: Bool = false
    
    #if DEBUG
    @Published var isTestMode: Bool = false
    #endif
    
    private let espnService = ESPNService.shared
    private let userSettings = UserSettings.shared
    private var updateTimer: Timer?
    private var dismissalTimer: Timer?
    
    private init() {
        checkForActiveActivity()
    }
    
    // MARK: - Public Interface
    
    func startTrackingTodaysGame() async {
        guard let teamId = userSettings.selectedTeamId,
              let sport = userSettings.selectedSport else {
            Logger.error("No team selected", category: .gameManager)
            return
        }
        
        isLoading = true
        lastError = nil
        isWaitingForGameDay = false
        Logger.info("Starting to track today's game for team: \(teamId)", category: .gameManager)
        
        do {
            let games = try await espnService.fetchTodaysGames(for: teamId, sport: sport)
            
            // Get the most recent/upcoming game
            let sortedGames = games.sorted { game1, game2 in
                if game1.status == .inProgress && game2.status != .inProgress {
                    return true
                } else if game1.status != .inProgress && game2.status == .inProgress {
                    return false
                } else {
                    return game1.scheduledDate < game2.scheduledDate
                }
            }
            
            if let game = sortedGames.first, game.shouldShowLiveActivity {
                Logger.info("Found game to track: \(game.homeTeam.abbreviation) vs \(game.awayTeam.abbreviation)", category: .gameManager)
                lastError = nil
                isWaitingForGameDay = false
                await startLiveActivity(for: game)
                startPeriodicUpdates()
            } else {
                Logger.info("No games today that should show Live Activity", category: .gameManager)
                lastError = nil
                isWaitingForGameDay = true
            }
        } catch let error as SportsTrackerError {
            Logger.error("Sports Tracker error: \(error.localizedDescription)", category: .gameManager)
            lastError = error.localizedDescription
            isWaitingForGameDay = false
        } catch {
            Logger.error("Unexpected error fetching games: \(error)", category: .gameManager)
            lastError = error.localizedDescription
            isWaitingForGameDay = false
        }
        
        isLoading = false
    }
    
    func stopCurrentActivity() async {
        await endLiveActivity()
        stopPeriodicUpdates()
        stopDismissalTimer()
    }
    
    // MARK: - Live Activity Management
    
    private func startLiveActivity(for game: Game) async {
        Logger.info("🚀 Attempting to start Live Activity for game: \(game.homeTeam.abbreviation) vs \(game.awayTeam.abbreviation)", category: .gameManager)
        Logger.info("📱 Game status: \(game.status), scheduled: \(game.scheduledDate)", category: .gameManager)
        
        // Check ActivityKit availability
        if !ActivityAuthorizationInfo().areActivitiesEnabled {
            Logger.error("❌ Live Activities are not enabled in settings", category: .gameManager)
            lastError = "Live Activities disabled in Settings"
            return
        }
        
        // End any existing activity first
        await endLiveActivity()

        // TODO: Preload team logos for better performance
        // await LogoCacheService.shared.preloadLogos(for: game.homeTeam, awayTeam: game.awayTeam)

        // TODO: Clean up old logos, keeping only current teams
        // let currentTeamIds = Set([game.homeTeam.id, game.awayTeam.id])
        // LogoCacheService.shared.clearOldLogos(keepingTeamIds: currentTeamIds)

        // Debug team information being passed to Live Activity
        print("🏈 Creating Live Activity with teams:")
        print("🏠 Home: \(game.homeTeam.name) (\(game.homeTeam.abbreviation))")
        print("🏠 Home Logo URL: \(game.homeTeam.logoURL ?? "nil")")
        print("🏠 Home Colors: \(game.homeTeam.primaryColor) / \(game.homeTeam.secondaryColor)")
        print("✈️ Away: \(game.awayTeam.name) (\(game.awayTeam.abbreviation))")
        print("✈️ Away Logo URL: \(game.awayTeam.logoURL ?? "nil")")
        print("✈️ Away Colors: \(game.awayTeam.primaryColor) / \(game.awayTeam.secondaryColor)")

        let attributes = SportsTrackerWidgetAttributes(
            gameId: game.id,
            homeTeam: SportsTrackerWidgetAttributes.TeamInfo(
                id: game.homeTeam.id,
                name: game.homeTeam.name,
                abbreviation: game.homeTeam.abbreviation,
                primaryColor: game.homeTeam.primaryColor,
                secondaryColor: game.homeTeam.secondaryColor,
                logoURL: game.homeTeam.logoURL
            ),
            awayTeam: SportsTrackerWidgetAttributes.TeamInfo(
                id: game.awayTeam.id,
                name: game.awayTeam.name,
                abbreviation: game.awayTeam.abbreviation,
                primaryColor: game.awayTeam.primaryColor,
                secondaryColor: game.awayTeam.secondaryColor,
                logoURL: game.awayTeam.logoURL
            )
        )
        
        let contentState = SportsTrackerWidgetAttributes.ContentState(
            homeScore: game.homeScore,
            awayScore: game.awayScore,
            status: game.status.displayName,
            lastUpdated: Date(),
            currentPeriod: game.currentPeriod,
            timeRemaining: game.timeRemaining,
            gameStartTime: game.status == .scheduled ? game.scheduledDate : nil,
            sport: game.sport.rawValue
        )
        
        Logger.info("📊 Content state - Home: \(game.homeScore), Away: \(game.awayScore), Status: \(game.status)", category: .gameManager)
        
        do {
            currentActivity = try Activity<SportsTrackerWidgetAttributes>.request(
                attributes: attributes,
                content: .init(state: contentState, staleDate: nil),
                pushType: nil
            )
            currentGame = game
            
            Logger.info("✅ Successfully started Live Activity for game: \(game.homeTeam.abbreviation) vs \(game.awayTeam.abbreviation)", category: .gameManager)
            Logger.info("🔗 Activity ID: \(currentActivity?.id ?? "unknown")", category: .gameManager)
        } catch {
            Logger.error("❌ Error starting Live Activity: \(error)", category: .gameManager)
            lastError = "Failed to start Live Activity: \(error.localizedDescription)"
        }
    }
    
    private func updateLiveActivity(with game: Game) async {
        guard let activity = currentActivity else { return }
        
        let contentState = SportsTrackerWidgetAttributes.ContentState(
            homeScore: game.homeScore,
            awayScore: game.awayScore,
            status: game.status.displayName,
            lastUpdated: Date(), // Always use current time to trigger widget refresh
            currentPeriod: game.currentPeriod,
            timeRemaining: game.timeRemaining,
            gameStartTime: game.status == .scheduled ? game.scheduledDate : nil,
            sport: game.sport.rawValue
        )
        
        await activity.update(.init(state: contentState, staleDate: nil))
        currentGame = game
        
        Logger.info("🔄 Updated Live Activity - Status: \(game.status), Start: \(game.status == .scheduled ? game.scheduledDate.description : "N/A")", category: .gameManager)
        
        // If game just finished, start dismissal timer
        if game.status == .final && dismissalTimer == nil {
            startDismissalTimer()
        }
    }
    
    private func endLiveActivity() async {
        guard let activity = currentActivity else { return }
        
        await activity.end(nil, dismissalPolicy: .immediate)
        currentActivity = nil
        currentGame = nil
        
        print("Ended Live Activity")
    }
    
    // MARK: - Timers and Updates
    
    private func startPeriodicUpdates() {
        stopPeriodicUpdates()
        
        updateTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.fetchAndUpdateGame()
            }
        }
    }
    
    private func stopPeriodicUpdates() {
        updateTimer?.invalidate()
        updateTimer = nil
    }
    
    private func startDismissalTimer() {
        stopDismissalTimer()
        
        dismissalTimer = Timer.scheduledTimer(withTimeInterval: 5 * 60, repeats: false) { [weak self] _ in
            Task { @MainActor in
                await self?.endLiveActivity()
                self?.stopPeriodicUpdates()
            }
        }
    }
    
    private func stopDismissalTimer() {
        dismissalTimer?.invalidate()
        dismissalTimer = nil
    }
    
    private func fetchAndUpdateGame() async {
        guard let currentGame = currentGame,
              let teamId = userSettings.selectedTeamId,
              let sport = userSettings.selectedSport else {
            return
        }
        
        do {
            let games = try await espnService.fetchTodaysGames(for: teamId, sport: sport)
            
            if let updatedGame = games.first(where: { $0.id == currentGame.id }) {
                await updateLiveActivity(with: updatedGame)
            } else {
                // Game not found in API response, but still update Live Activity
                // to trigger countdown recalculation for scheduled games
                if currentGame.status == .scheduled {
                    await updateLiveActivity(with: currentGame)
                }
            }
        } catch {
            print("Error updating game: \(error)")
            
            // Even if API call fails, update Live Activity for scheduled games
            // to ensure countdown timers keep updating
            if currentGame.status == .scheduled {
                await updateLiveActivity(with: currentGame)
            }
        }
    }
    
    // MARK: - Timezone Helpers
    
    func isGameToday(_ gameDate: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(gameDate, inSameDayAs: Date())
    }
    
    func timeUntilNextGame() async -> TimeInterval? {
        guard let teamId = userSettings.selectedTeamId,
              let sport = userSettings.selectedSport else {
            return nil
        }
        
        do {
            let games = try await espnService.fetchTodaysGames(for: teamId, sport: sport)
            let upcomingGames = games.filter { $0.status == .scheduled && $0.scheduledDate > Date() }
            
            return upcomingGames.first?.timeUntilGame
        } catch {
            return nil
        }
    }
    
    // MARK: - Activity Check
    
    private func checkForActiveActivity() {
        currentActivity = Activity<SportsTrackerWidgetAttributes>.activities.first
        
        if currentActivity != nil {
            startPeriodicUpdates()
        }
    }
    
    // MARK: - Background Task Registration
    
    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.sportsTracker.gameUpdate",
            using: nil
        ) { task in
            self.handleGameUpdateTask(task: task as! BGAppRefreshTask)
        }
    }
    
    private func handleGameUpdateTask(task: BGAppRefreshTask) {
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        Task {
            await self.fetchAndUpdateGame()
            task.setTaskCompleted(success: true)
        }
    }
    
    func scheduleGameUpdateTask() {
        let request = BGAppRefreshTaskRequest(identifier: "com.sportsTracker.gameUpdate")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes
        
        try? BGTaskScheduler.shared.submit(request)
    }
    
    // MARK: - Mock Game Testing (Debug Only)
    
    #if DEBUG
    func checkLiveActivityRequirements() {
        Logger.info("🔍 Checking Live Activity Requirements", category: .gameManager)
        
        // Check authorization
        let authInfo = ActivityAuthorizationInfo()
        Logger.info("📱 Live Activities enabled: \(authInfo.areActivitiesEnabled)", category: .gameManager)
        
        // Check device capability
        Logger.info("📱 ActivityKit available: \(Activity<SportsTrackerWidgetAttributes>.activities.count >= 0)", category: .gameManager)
        
        // Check current activities
        let activeActivities = Activity<SportsTrackerWidgetAttributes>.activities
        Logger.info("📱 Current active activities: \(activeActivities.count)", category: .gameManager)
        
        for activity in activeActivities {
            Logger.info("📱 Active activity: \(activity.id), state: \(activity.activityState)", category: .gameManager)
        }
        
        if !authInfo.areActivitiesEnabled {
            lastError = "Live Activities are disabled. Enable in Settings > Sports Tracker > Live Activities"
        }
    }
    
    func startMockGameStartingInHour() async {
        guard let teamId = userSettings.selectedTeamId else { return }
        
        Logger.info("Starting mock game (upcoming in 1 hour) for team: \(teamId)", category: .gameManager)
        
        espnService.mockMode = .upcomingInHour
        isTestMode = true
        
        // Use the regular game tracking flow which will now use mock data
        await startTrackingTodaysGame()
    }
    
    func startMockGameInProgress() async {
        guard let teamId = userSettings.selectedTeamId else { return }
        
        Logger.info("Starting mock game (in progress) for team: \(teamId)", category: .gameManager)
        
        espnService.mockMode = .inProgress
        isTestMode = true
        
        // Use the regular game tracking flow which will now use mock data
        await startTrackingTodaysGame()
    }
    
    func startMockGameJustFinished() async {
        guard let teamId = userSettings.selectedTeamId else { return }
        
        Logger.info("Starting mock game (just finished) for team: \(teamId)", category: .gameManager)
        
        espnService.mockMode = .justFinished
        isTestMode = true
        
        // Use the regular game tracking flow which will now use mock data
        await startTrackingTodaysGame()
    }
    
    func stopMockGame() async {
        Logger.info("Stopping mock game mode", category: .gameManager)
        
        espnService.mockMode = nil
        isTestMode = false
        await stopCurrentActivity()
    }
    #endif
}