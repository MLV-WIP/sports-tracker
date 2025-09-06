import Foundation
import ActivityKit
import BackgroundTasks
import UIKit

@MainActor
class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var currentGame: Game?
    @Published var currentActivity: Activity<GameLiveActivityAttributes>?
    @Published var isLoading: Bool = false
    @Published var lastError: String?
    
    private let espnService = ESPNService.shared
    private let userSettings = UserSettings()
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
                lastError = nil // Clear any previous errors
                await startLiveActivity(for: game)
                startPeriodicUpdates()
            } else {
                let message = "No games scheduled for today"
                Logger.info("No games today that should show Live Activity", category: .gameManager)
                lastError = message
            }
        } catch let error as SportsTrackerError {
            Logger.error("Sports Tracker error: \(error.localizedDescription)", category: .gameManager)
            lastError = error.localizedDescription
        } catch {
            Logger.error("Unexpected error fetching games: \(error)", category: .gameManager)
            lastError = error.localizedDescription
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
        // End any existing activity first
        await endLiveActivity()
        
        let attributes = GameLiveActivityAttributes(
            gameId: game.id,
            homeTeam: game.homeTeam,
            awayTeam: game.awayTeam,
            startTime: game.scheduledDate,
            sport: game.sport
        )
        
        let contentState = GameLiveActivityAttributes.ContentState(
            homeScore: game.homeScore,
            awayScore: game.awayScore,
            clock: game.timeRemaining,
            quarter: game.currentPeriod > 0 ? "\(game.currentPeriod)" : nil,
            status: game.status,
            lastUpdated: Date()
        )
        
        do {
            currentActivity = try Activity<GameLiveActivityAttributes>.request(
                attributes: attributes,
                content: .init(state: contentState, staleDate: nil),
                pushType: nil
            )
            currentGame = game
            
            Logger.info("Started Live Activity for game: \(game.homeTeam.abbreviation) vs \(game.awayTeam.abbreviation)", category: .gameManager)
        } catch {
            Logger.error("Error starting Live Activity: \(error)", category: .gameManager)
        }
    }
    
    private func updateLiveActivity(with game: Game) async {
        guard let activity = currentActivity else { return }
        
        let contentState = GameLiveActivityAttributes.ContentState(
            homeScore: game.homeScore,
            awayScore: game.awayScore,
            clock: game.timeRemaining,
            quarter: game.currentPeriod > 0 ? "\(game.currentPeriod)" : nil,
            status: game.status,
            lastUpdated: Date()
        )
        
        await activity.update(.init(state: contentState, staleDate: nil))
        currentGame = game
        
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
            }
        } catch {
            print("Error updating game: \(error)")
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
        currentActivity = Activity<GameLiveActivityAttributes>.activities.first
        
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
}