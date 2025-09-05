import XCTest
@testable import SportsTracker

final class SportTests: XCTestCase {
    
    func testFootballProperties() throws {
        let football = Sport.football
        
        XCTAssertEqual(football.displayName, "Football")
        XCTAssertEqual(football.periodName, "Quarter")
        XCTAssertEqual(football.totalPeriods, 4)
        XCTAssertEqual(football.periodDuration, 15 * 60) // 15 minutes in seconds
    }
    
    func testBasketballProperties() throws {
        let basketball = Sport.basketball
        
        XCTAssertEqual(basketball.displayName, "Basketball")
        XCTAssertEqual(basketball.periodName, "Half")
        XCTAssertEqual(basketball.totalPeriods, 2)
        XCTAssertEqual(basketball.periodDuration, 20 * 60) // 20 minutes in seconds
    }
    
    func testSportCoding() throws {
        // Test encoding
        let football = Sport.football
        let encoder = JSONEncoder()
        let encodedData = try encoder.encode(football)
        
        // Test decoding
        let decoder = JSONDecoder()
        let decodedFootball = try decoder.decode(Sport.self, from: encodedData)
        
        XCTAssertEqual(football, decodedFootball)
    }
    
    func testAllCases() throws {
        let allSports = Sport.allCases
        XCTAssertEqual(allSports.count, 2)
        XCTAssertTrue(allSports.contains(.football))
        XCTAssertTrue(allSports.contains(.basketball))
    }
}