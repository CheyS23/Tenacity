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

    /// The weather heard quietly under the whole run.
    var ambience: AlertSound? {
        switch self {
        case .standard: return nil
        case .snow: return .snowWind
        case .sleet: return .sleetRain
        case .desert: return .desertWind
        }
    }

    /// Whether the weather and the obstacles make a sound. On unless turned off.
    static var soundsEnabled: Bool {
        get { UserDefaults.standard.object(forKey: "terrain.sounds") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "terrain.sounds") }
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

    /// What this obstacle sounds like as it arrives, worked out from its name.
    var sound: AlertSound? {
        let name = name.lowercased()
        func has(_ words: String...) -> Bool { words.contains { name.contains($0) } }
        if has("stampede") { return .stampede }
        if has("car alarm") { return .carAlarm }
        if has("tractor beam") { return .beam }
        if has("scout") { return .clicks }
        if has("fast one") { return .zombieCall }
        if has("swarm") { return .zombieMoan }
        if has("flood") { return .flood }
        if has("power line", "lightning", "short circuit", "laser") { return .zap }
        if has("avalanche", "dune", "sinkhole", "draining", "buried") { return .avalanche }
        if has("whiteout", "blizzard", "snow", "beam", "cannon", "freez", "flash", "crop circle", "losing air", "breach") { return .gust }
        if has("ice", "frozen", "sliding bus") { return .iceCrack }
        if has("sand", "dust", "tumbleweed", "sun") { return .sandstorm }
        return nil
    }
}

/// What one mission sounds like on one terrain.
struct TerrainScript {
    /// Added to the end of the opening line, so the runner knows what they're in for.
    var intro = ""
    let obstacles: [Obstacle]
    /// Small talk about the conditions, mixed in with the mission's usual chatter.
    var ambient: [String] = []
    /// This terrain's own telling of the story: the opening, the beats along the
    /// way and the ending. Where a moment is given here it replaces the mission's.
    var story: [LineKind: [String]] = [:]
    /// What the time of day adds to this terrain's story: a sentence slotted into
    /// a story line wherever it says `{time}`.
    var times: [TimeOfDay: [LineKind: String]] = [:]
}
