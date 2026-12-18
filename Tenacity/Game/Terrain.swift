import Foundation

/// The ground and weather a mission is run through. Each one brings its own
/// obstacles (the things that set off a sprint) and its own small talk.
enum Terrain: String, CaseIterable, Identifiable {
    /// The mission as written: its own streets, tunnels or corridors.
    case standard
    case snow, sleet, desert

    var id: String { rawValue }

    var label: String {
        switch self {
        case .standard: return "Classic"
        case .snow: return "Snow"
        case .sleet: return "Sleet"
        case .desert: return "Desert"
        }
    }

    var symbol: String {
        switch self {
        case .standard: return "map.fill"
        case .snow: return "snowflake"
        case .sleet: return "cloud.sleet.fill"
        case .desert: return "sun.dust.fill"
        }
    }

    private static let key = "terrain.setting"

    /// The terrain the runner last chose; the mission as written until they pick one.
    static var saved: Terrain {
        get { Terrain(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .standard }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }
}

/// Something in the way that can only be beaten by sprinting.
struct Obstacle: Equatable {
    /// Shown on the sprint banner, e.g. "Avalanche".
    let name: String
    let symbol: String
    /// How the commentator calls it. May use `{seconds}`.
    let line: String

    init(_ name: String, _ symbol: String, _ line: String) {
        self.name = name
        self.symbol = symbol
        self.line = line
    }
}

/// What one mission sounds like on one terrain.
struct TerrainScript {
    /// Added to the end of the opening line, so the runner knows what they're in for.
    var intro = ""
    let obstacles: [Obstacle]
    /// Small talk about the conditions, mixed in with the mission's usual chatter.
    var ambient: [String] = []
}
