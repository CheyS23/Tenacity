import Foundation

/// Something in the way that can only be beaten by sprinting.
struct Obstacle: Equatable {
    /// Shown on the sprint banner, e.g. "Car alarm".
    let name: String
    let symbol: String
    /// How the commentator calls it. May use `{seconds}`.
    let line: String

    init(_ name: String, _ symbol: String, _ line: String) {
        self.name = name
        self.symbol = symbol
        self.line = line
    }

    /// Whether obstacles make a sound as their sprint starts. On unless turned off.
    static var soundsEnabled: Bool {
        get { UserDefaults.standard.object(forKey: "obstacle.sounds") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "obstacle.sounds") }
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
        if has("laser") { return .zap }
        if has("crop circle", "losing air") { return .gust }
        return nil
    }
}
