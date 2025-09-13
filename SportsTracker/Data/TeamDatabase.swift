import Foundation

struct TeamDatabase {
    static let shared = TeamDatabase()
    static let footballTeams: [Team] = [
        // SEC
        Team(id: "alabama", name: "Alabama Crimson Tide", abbreviation: "ALA", sport: .football, conference: "SEC", division: "West", primaryColor: "9E1B32", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "auburn", name: "Auburn Tigers", abbreviation: "AUB", sport: .football, conference: "SEC", division: "West", primaryColor: "0C2340", secondaryColor: "FF8200", logoURL: nil, ranking: nil),
        Team(id: "arkansas", name: "Arkansas Razorbacks", abbreviation: "ARK", sport: .football, conference: "SEC", division: "West", primaryColor: "9D2235", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "lsu", name: "LSU Tigers", abbreviation: "LSU", sport: .football, conference: "SEC", division: "West", primaryColor: "461D7C", secondaryColor: "FDD023", logoURL: nil, ranking: nil),
        Team(id: "mississippi", name: "Mississippi Rebels", abbreviation: "MISS", sport: .football, conference: "SEC", division: "West", primaryColor: "CE1126", secondaryColor: "0F2C5C", logoURL: nil, ranking: nil),
        Team(id: "mississippi-state", name: "Mississippi State Bulldogs", abbreviation: "MSST", sport: .football, conference: "SEC", division: "West", primaryColor: "5D1725", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "texas-am", name: "Texas A&M Aggies", abbreviation: "A&M", sport: .football, conference: "SEC", division: "West", primaryColor: "500000", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        
        Team(id: "florida", name: "Florida Gators", abbreviation: "FLA", sport: .football, conference: "SEC", division: "East", primaryColor: "0021A5", secondaryColor: "FA4616", logoURL: nil, ranking: nil),
        Team(id: "georgia", name: "Georgia Bulldogs", abbreviation: "UGA", sport: .football, conference: "SEC", division: "East", primaryColor: "BA0C2F", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "kentucky", name: "Kentucky Wildcats", abbreviation: "UK", sport: .football, conference: "SEC", division: "East", primaryColor: "0033A0", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "missouri", name: "Missouri Tigers", abbreviation: "MIZ", sport: .football, conference: "SEC", division: "East", primaryColor: "F1B82D", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "south-carolina", name: "South Carolina Gamecocks", abbreviation: "SC", sport: .football, conference: "SEC", division: "East", primaryColor: "73000A", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "tennessee", name: "Tennessee Volunteers", abbreviation: "TENN", sport: .football, conference: "SEC", division: "East", primaryColor: "FF8200", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "vanderbilt", name: "Vanderbilt Commodores", abbreviation: "VANDY", sport: .football, conference: "SEC", division: "East", primaryColor: "866D4B", secondaryColor: "000000", logoURL: nil, ranking: nil),
        
        // Big Ten
        Team(id: "michigan", name: "Michigan Wolverines", abbreviation: "MICH", sport: .football, conference: "Big Ten", division: "East", primaryColor: "00274C", secondaryColor: "FFCB05", logoURL: nil, ranking: nil),
        Team(id: "ohio-state", name: "Ohio State Buckeyes", abbreviation: "OSU", sport: .football, conference: "Big Ten", division: "East", primaryColor: "BB0000", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "penn-state", name: "Penn State Nittany Lions", abbreviation: "PSU", sport: .football, conference: "Big Ten", division: "East", primaryColor: "041E42", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "michigan-state", name: "Michigan State Spartans", abbreviation: "MSU", sport: .football, conference: "Big Ten", division: "East", primaryColor: "18453B", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "maryland", name: "Maryland Terrapins", abbreviation: "MD", sport: .football, conference: "Big Ten", division: "East", primaryColor: "E03A3E", secondaryColor: "FFD520", logoURL: nil, ranking: nil),
        Team(id: "rutgers", name: "Rutgers Scarlet Knights", abbreviation: "RU", sport: .football, conference: "Big Ten", division: "East", primaryColor: "CC0033", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "indiana", name: "Indiana Hoosiers", abbreviation: "IU", sport: .football, conference: "Big Ten", division: "East", primaryColor: "7D110C", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        
        Team(id: "wisconsin", name: "Wisconsin Badgers", abbreviation: "WIS", sport: .football, conference: "Big Ten", division: "West", primaryColor: "C5050C", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "iowa", name: "Iowa Hawkeyes", abbreviation: "IOWA", sport: .football, conference: "Big Ten", division: "West", primaryColor: "FFCD00", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "minnesota", name: "Minnesota Golden Gophers", abbreviation: "MINN", sport: .football, conference: "Big Ten", division: "West", primaryColor: "7A0019", secondaryColor: "FFCC33", logoURL: nil, ranking: nil),
        Team(id: "nebraska", name: "Nebraska Cornhuskers", abbreviation: "NEB", sport: .football, conference: "Big Ten", division: "West", primaryColor: "D00000", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "northwestern", name: "Northwestern Wildcats", abbreviation: "NW", sport: .football, conference: "Big Ten", division: "West", primaryColor: "4E2A84", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "purdue", name: "Purdue Boilermakers", abbreviation: "PUR", sport: .football, conference: "Big Ten", division: "West", primaryColor: "B1810B", secondaryColor: "DAAA00", logoURL: nil, ranking: nil),
        Team(id: "illinois", name: "Illinois Fighting Illini", abbreviation: "ILL", sport: .football, conference: "Big Ten", division: "West", primaryColor: "13294B", secondaryColor: "FF552E", logoURL: nil, ranking: nil),
        
        // ACC
        Team(id: "clemson", name: "Clemson Tigers", abbreviation: "CLEM", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "F56600", secondaryColor: "522D80", logoURL: nil, ranking: nil),
        Team(id: "florida-state", name: "Florida State Seminoles", abbreviation: "FSU", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "782F40", secondaryColor: "CEB888", logoURL: nil, ranking: nil),
        Team(id: "louisville", name: "Louisville Cardinals", abbreviation: "LOU", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "AD0000", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "north-carolina-state", name: "NC State Wolfpack", abbreviation: "NCST", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "CC0000", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "syracuse", name: "Syracuse Orange", abbreviation: "SYR", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "F76900", secondaryColor: "002E62", logoURL: nil, ranking: nil),
        Team(id: "wake-forest", name: "Wake Forest Demon Deacons", abbreviation: "WAKE", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "9E7E38", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "boston-college", name: "Boston College Eagles", abbreviation: "BC", sport: .football, conference: "ACC", division: "Atlantic", primaryColor: "8B0000", secondaryColor: "FFCC00", logoURL: nil, ranking: nil),
        
        Team(id: "miami", name: "Miami Hurricanes", abbreviation: "MIA", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "F47321", secondaryColor: "046A38", logoURL: nil, ranking: nil),
        Team(id: "virginia-tech", name: "Virginia Tech Hokies", abbreviation: "VT", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "630031", secondaryColor: "FF6600", logoURL: nil, ranking: nil),
        Team(id: "north-carolina", name: "North Carolina Tar Heels", abbreviation: "UNC", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "7BAFD4", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "duke", name: "Duke Blue Devils", abbreviation: "DUKE", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "003087", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "georgia-tech", name: "Georgia Tech Yellow Jackets", abbreviation: "GT", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "B3A369", secondaryColor: "003057", logoURL: nil, ranking: nil),
        Team(id: "pittsburgh", name: "Pittsburgh Panthers", abbreviation: "PITT", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "003594", secondaryColor: "FFB81C", logoURL: nil, ranking: nil),
        Team(id: "virginia", name: "Virginia Cavaliers", abbreviation: "UVA", sport: .football, conference: "ACC", division: "Coastal", primaryColor: "232D4B", secondaryColor: "F84C1E", logoURL: nil, ranking: nil),
        
        // Big 12
        Team(id: "oklahoma", name: "Oklahoma Sooners", abbreviation: "OU", sport: .football, conference: "Big 12", division: nil, primaryColor: "841617", secondaryColor: "FDF9F5", logoURL: nil, ranking: nil),
        Team(id: "texas", name: "Texas Longhorns", abbreviation: "TEX", sport: .football, conference: "Big 12", division: nil, primaryColor: "BF5700", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "oklahoma-state", name: "Oklahoma State Cowboys", abbreviation: "OKST", sport: .football, conference: "Big 12", division: nil, primaryColor: "FF7300", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "baylor", name: "Baylor Bears", abbreviation: "BAY", sport: .football, conference: "Big 12", division: nil, primaryColor: "003015", secondaryColor: "FFB81C", logoURL: nil, ranking: nil),
        Team(id: "tcu", name: "TCU Horned Frogs", abbreviation: "TCU", sport: .football, conference: "Big 12", division: nil, primaryColor: "4D1979", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "texas-tech", name: "Texas Tech Red Raiders", abbreviation: "TTU", sport: .football, conference: "Big 12", division: nil, primaryColor: "CC0000", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "west-virginia", name: "West Virginia Mountaineers", abbreviation: "WVU", sport: .football, conference: "Big 12", division: nil, primaryColor: "002855", secondaryColor: "EAAA00", logoURL: nil, ranking: nil),
        Team(id: "kansas", name: "Kansas Jayhawks", abbreviation: "KU", sport: .football, conference: "Big 12", division: nil, primaryColor: "0051BA", secondaryColor: "E8000D", logoURL: nil, ranking: nil),
        Team(id: "kansas-state", name: "Kansas State Wildcats", abbreviation: "KSU", sport: .football, conference: "Big 12", division: nil, primaryColor: "512888", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "iowa-state", name: "Iowa State Cyclones", abbreviation: "ISU", sport: .football, conference: "Big 12", division: nil, primaryColor: "C8102E", secondaryColor: "F1BE48", logoURL: nil, ranking: nil)
    ]
    
    static let basketballTeams: [Team] = [
        // ACC
        Team(id: "duke", name: "Duke Blue Devils", abbreviation: "DUKE", sport: .basketball, conference: "ACC", division: nil, primaryColor: "003087", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "north-carolina", name: "North Carolina Tar Heels", abbreviation: "UNC", sport: .basketball, conference: "ACC", division: nil, primaryColor: "7BAFD4", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "virginia", name: "Virginia Cavaliers", abbreviation: "UVA", sport: .basketball, conference: "ACC", division: nil, primaryColor: "232D4B", secondaryColor: "F84C1E", logoURL: nil, ranking: nil),
        Team(id: "louisville", name: "Louisville Cardinals", abbreviation: "LOU", sport: .basketball, conference: "ACC", division: nil, primaryColor: "AD0000", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "florida-state", name: "Florida State Seminoles", abbreviation: "FSU", sport: .basketball, conference: "ACC", division: nil, primaryColor: "782F40", secondaryColor: "CEB888", logoURL: nil, ranking: nil),
        Team(id: "clemson", name: "Clemson Tigers", abbreviation: "CLEM", sport: .basketball, conference: "ACC", division: nil, primaryColor: "F56600", secondaryColor: "522D80", logoURL: nil, ranking: nil),
        Team(id: "north-carolina-state", name: "NC State Wolfpack", abbreviation: "NCST", sport: .basketball, conference: "ACC", division: nil, primaryColor: "CC0000", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "virginia-tech", name: "Virginia Tech Hokies", abbreviation: "VT", sport: .basketball, conference: "ACC", division: nil, primaryColor: "630031", secondaryColor: "FF6600", logoURL: nil, ranking: nil),
        Team(id: "syracuse", name: "Syracuse Orange", abbreviation: "SYR", sport: .basketball, conference: "ACC", division: nil, primaryColor: "F76900", secondaryColor: "002E62", logoURL: nil, ranking: nil),
        Team(id: "pittsburgh", name: "Pittsburgh Panthers", abbreviation: "PITT", sport: .basketball, conference: "ACC", division: nil, primaryColor: "003594", secondaryColor: "FFB81C", logoURL: nil, ranking: nil),
        Team(id: "wake-forest", name: "Wake Forest Demon Deacons", abbreviation: "WAKE", sport: .basketball, conference: "ACC", division: nil, primaryColor: "9E7E38", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "miami", name: "Miami Hurricanes", abbreviation: "MIA", sport: .basketball, conference: "ACC", division: nil, primaryColor: "F47321", secondaryColor: "046A38", logoURL: nil, ranking: nil),
        Team(id: "georgia-tech", name: "Georgia Tech Yellow Jackets", abbreviation: "GT", sport: .basketball, conference: "ACC", division: nil, primaryColor: "B3A369", secondaryColor: "003057", logoURL: nil, ranking: nil),
        Team(id: "boston-college", name: "Boston College Eagles", abbreviation: "BC", sport: .basketball, conference: "ACC", division: nil, primaryColor: "8B0000", secondaryColor: "FFCC00", logoURL: nil, ranking: nil),
        Team(id: "notre-dame", name: "Notre Dame Fighting Irish", abbreviation: "ND", sport: .basketball, conference: "ACC", division: nil, primaryColor: "0C2340", secondaryColor: "AE9142", logoURL: nil, ranking: nil),
        
        // Big East
        Team(id: "villanova", name: "Villanova Wildcats", abbreviation: "NOVA", sport: .basketball, conference: "Big East", division: nil, primaryColor: "00205B", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "georgetown", name: "Georgetown Hoyas", abbreviation: "GTWN", sport: .basketball, conference: "Big East", division: nil, primaryColor: "041E42", secondaryColor: "B3A369", logoURL: nil, ranking: nil),
        Team(id: "seton-hall", name: "Seton Hall Pirates", abbreviation: "SHU", sport: .basketball, conference: "Big East", division: nil, primaryColor: "00348E", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "providence", name: "Providence Friars", abbreviation: "PC", sport: .basketball, conference: "Big East", division: nil, primaryColor: "000000", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "marquette", name: "Marquette Golden Eagles", abbreviation: "MARQ", sport: .basketball, conference: "Big East", division: nil, primaryColor: "003DA5", secondaryColor: "FFC72C", logoURL: nil, ranking: nil),
        Team(id: "creighton", name: "Creighton Bluejays", abbreviation: "CREI", sport: .basketball, conference: "Big East", division: nil, primaryColor: "006A93", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "xavier", name: "Xavier Musketeers", abbreviation: "XAV", sport: .basketball, conference: "Big East", division: nil, primaryColor: "13294B", secondaryColor: "C4CED4", logoURL: nil, ranking: nil),
        Team(id: "butler", name: "Butler Bulldogs", abbreviation: "BUT", sport: .basketball, conference: "Big East", division: nil, primaryColor: "13294B", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "depaul", name: "DePaul Blue Demons", abbreviation: "DEP", sport: .basketball, conference: "Big East", division: nil, primaryColor: "1E41A5", secondaryColor: "C5282F", logoURL: nil, ranking: nil),
        Team(id: "st-johns", name: "St. John's Red Storm", abbreviation: "SJU", sport: .basketball, conference: "Big East", division: nil, primaryColor: "CE1141", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        
        // Big 12
        Team(id: "kansas", name: "Kansas Jayhawks", abbreviation: "KU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "0051BA", secondaryColor: "E8000D", logoURL: nil, ranking: nil),
        Team(id: "baylor", name: "Baylor Bears", abbreviation: "BAY", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "003015", secondaryColor: "FFB81C", logoURL: nil, ranking: nil),
        Team(id: "texas", name: "Texas Longhorns", abbreviation: "TEX", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "BF5700", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "oklahoma", name: "Oklahoma Sooners", abbreviation: "OU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "841617", secondaryColor: "FDF9F5", logoURL: nil, ranking: nil),
        Team(id: "texas-tech", name: "Texas Tech Red Raiders", abbreviation: "TTU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "CC0000", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "west-virginia", name: "West Virginia Mountaineers", abbreviation: "WVU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "002855", secondaryColor: "EAAA00", logoURL: nil, ranking: nil),
        Team(id: "oklahoma-state", name: "Oklahoma State Cowboys", abbreviation: "OKST", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "FF7300", secondaryColor: "000000", logoURL: nil, ranking: nil),
        Team(id: "tcu", name: "TCU Horned Frogs", abbreviation: "TCU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "4D1979", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "iowa-state", name: "Iowa State Cyclones", abbreviation: "ISU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "C8102E", secondaryColor: "F1BE48", logoURL: nil, ranking: nil),
        Team(id: "kansas-state", name: "Kansas State Wildcats", abbreviation: "KSU", sport: .basketball, conference: "Big 12", division: nil, primaryColor: "512888", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        
        // Other Top Programs
        Team(id: "gonzaga", name: "Gonzaga Bulldogs", abbreviation: "ZAGS", sport: .basketball, conference: "WCC", division: nil, primaryColor: "002856", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "kentucky", name: "Kentucky Wildcats", abbreviation: "UK", sport: .basketball, conference: "SEC", division: nil, primaryColor: "0033A0", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil),
        Team(id: "ucla", name: "UCLA Bruins", abbreviation: "UCLA", sport: .basketball, conference: "Pac-12", division: nil, primaryColor: "2D68C4", secondaryColor: "FFD100", logoURL: nil, ranking: nil),
        Team(id: "arizona", name: "Arizona Wildcats", abbreviation: "ARIZ", sport: .basketball, conference: "Pac-12", division: nil, primaryColor: "0C234B", secondaryColor: "AB0520", logoURL: nil, ranking: nil),
        Team(id: "michigan", name: "Michigan Wolverines", abbreviation: "MICH", sport: .basketball, conference: "Big Ten", division: nil, primaryColor: "00274C", secondaryColor: "FFCB05", logoURL: nil, ranking: nil),
        Team(id: "michigan-state", name: "Michigan State Spartans", abbreviation: "MSU", sport: .basketball, conference: "Big Ten", division: nil, primaryColor: "18453B", secondaryColor: "FFFFFF", logoURL: nil, ranking: nil)
    ]
    
    static func teams(for sport: Sport) -> [Team] {
        switch sport {
        case .football:
            return footballTeams
        case .basketball:
            return basketballTeams
        }
    }
    
    static func team(withId id: String, sport: Sport) -> Team? {
        return teams(for: sport).first { $0.id == id }
    }
    
    func team(withId id: String, sport: Sport) -> Team? {
        return Self.team(withId: id, sport: sport)
    }
}