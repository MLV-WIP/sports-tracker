import XCTest
@testable import SportsTracker

final class GameTests: XCTestCase {
    
    private var sampleTeam1: Team!
    private var sampleTeam2: Team!
    
    override func setUpWithError() throws {
        sampleTeam1 = Team(
            id: "duke",
            name: "Duke Blue Devils",
            abbreviation: "DUKE",
            sport: .basketball,
            conference: "ACC",
            division: nil,
            primaryColor: "003087",
            secondaryColor: "FFFFFF",
            ranking: 5
        )
        
        sampleTeam2 = Team(
            id: "unc",
            name: "North Carolina Tar Heels",
            abbreviation: "UNC",
            sport: .basketball,
            conference: "ACC",
            division: nil,
            primaryColor: "7BAFD4",
            secondaryColor: "FFFFFF",
            ranking: 8
        )
    }
    
    override func tearDownWithError() throws {
        sampleTeam1 = nil
        sampleTeam2 = nil
    }
    
    func testGameIsToday() throws {
        // Test game scheduled for today
        let todayGame = Game(
            id: "test-game-today",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date(),
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertTrue(todayGame.isToday)
        
        // Test game scheduled for tomorrow
        let tomorrowGame = Game(
            id: "test-game-tomorrow",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(24 * 60 * 60), // 24 hours from now
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertFalse(tomorrowGame.isToday)
    }
    
    func testGameIsLive() throws {
        let liveGame = Game(
            id: "test-game-live",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date(),
            status: .inProgress,
            homeScore: 45,
            awayScore: 38,
            currentPeriod: 2,
            timeRemaining: "12:45",
            lastUpdated: Date()
        )
        
        XCTAssertTrue(liveGame.isLive)
        
        let scheduledGame = Game(
            id: "test-game-scheduled",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(3600), // 1 hour from now
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertFalse(scheduledGame.isLive)
    }
    
    func testShouldShowLiveActivity() throws {
        // Test scheduled game today - should show
        let scheduledToday = Game(
            id: "test-1",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date(),
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertTrue(scheduledToday.shouldShowLiveActivity)
        
        // Test live game - should show
        let liveGame = Game(
            id: "test-2",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date(),
            status: .inProgress,
            homeScore: 45,
            awayScore: 38,
            currentPeriod: 2,
            timeRemaining: "12:45",
            lastUpdated: Date()
        )
        
        XCTAssertTrue(liveGame.shouldShowLiveActivity)
        
        // Test final game within 5 minutes - should show
        let recentFinal = Game(
            id: "test-3",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date(),
            status: .final,
            homeScore: 78,
            awayScore: 72,
            currentPeriod: 2,
            timeRemaining: nil,
            lastUpdated: Date().addingTimeInterval(-3 * 60) // 3 minutes ago
        )
        
        XCTAssertTrue(recentFinal.shouldShowLiveActivity)
        
        // Test final game over 5 minutes ago - should not show
        let oldFinal = Game(
            id: "test-4",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date(),
            status: .final,
            homeScore: 78,
            awayScore: 72,
            currentPeriod: 2,
            timeRemaining: nil,
            lastUpdated: Date().addingTimeInterval(-6 * 60) // 6 minutes ago
        )
        
        XCTAssertFalse(oldFinal.shouldShowLiveActivity)
        
        // Test game not today - should not show
        let notToday = Game(
            id: "test-5",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(24 * 60 * 60), // tomorrow
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertFalse(notToday.shouldShowLiveActivity)
    }
    
    func testFormattedTimeUntilGame() throws {
        // Test game in 2 hours
        let futureGame = Game(
            id: "test-future",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(2 * 60 * 60), // 2 hours from now
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertEqual(futureGame.formattedTimeUntilGame, "2h 0m")
        
        // Test game in 30 minutes
        let soonGame = Game(
            id: "test-soon",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(30 * 60), // 30 minutes from now
            status: .scheduled,
            homeScore: 0,
            awayScore: 0,
            currentPeriod: 1,
            timeRemaining: nil,
            lastUpdated: Date()
        )
        
        XCTAssertEqual(soonGame.formattedTimeUntilGame, "30m")
        
        // Test game that already started
        let pastGame = Game(
            id: "test-past",
            homeTeam: sampleTeam1,
            awayTeam: sampleTeam2,
            sport: .basketball,
            scheduledDate: Date().addingTimeInterval(-30 * 60), // 30 minutes ago
            status: .inProgress,
            homeScore: 25,
            awayScore: 22,
            currentPeriod: 1,
            timeRemaining: "8:45",
            lastUpdated: Date()
        )
        
        XCTAssertEqual(pastGame.formattedTimeUntilGame, "Game Started")
    }
}