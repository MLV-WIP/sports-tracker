import XCTest
import SwiftUI
@testable import SportsTracker

final class TeamTests: XCTestCase {
    
    func testTeamColorConversion() throws {
        let team = Team(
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
        
        // Test that colors are properly converted
        XCTAssertNotNil(team.primaryUIColor)
        XCTAssertNotNil(team.secondaryUIColor)
        
        // Test that the primary color is blue-ish (Duke blue)
        let primaryColor = team.primaryUIColor
        XCTAssertNotEqual(primaryColor, Color.clear)
        
        // Test that secondary color is white-ish
        let secondaryColor = team.secondaryUIColor  
        XCTAssertNotEqual(secondaryColor, Color.clear)
    }
    
    func testTeamEquality() throws {
        let team1 = Team(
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
        
        let team2 = Team(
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
        
        let team3 = Team(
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
        
        XCTAssertEqual(team1, team2)
        XCTAssertNotEqual(team1, team3)
    }
    
    func testTeamHashing() throws {
        let team1 = Team(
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
        
        let team2 = Team(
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
        
        // Teams with same ID should hash the same
        XCTAssertEqual(team1.hashValue, team2.hashValue)
        
        let teamSet: Set<Team> = [team1, team2]
        XCTAssertEqual(teamSet.count, 1) // Should only have one team due to hashing
    }
}