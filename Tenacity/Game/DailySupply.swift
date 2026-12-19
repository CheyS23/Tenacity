import Foundation

/// The free power-ups a runner gets each day: five Slows and two Stops. They refill
/// the first time the app looks on a new day, and unused ones don't pile up.
enum DailySupply {
    /// How many of each a day starts with.
    static func perDay(_ power: PowerUp) -> Int { power == .slow ? 5 : 2 }

    /// Changes when the daily amounts change, so today is topped up to the new ones.
    private static let plan = "5-2"
    private static let planKey = "supply.plan"

    private static let dayKey = "supply.day"
    private static func key(_ power: PowerUp) -> String { power == .slow ? "supply.slow" : "supply.freeze" }

    private static var today: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    private static func refillIfNewDay() {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: dayKey) != today || defaults.string(forKey: planKey) != plan else { return }
        defaults.set(today, forKey: dayKey)
        defaults.set(plan, forKey: planKey)
        defaults.set(perDay(.slow), forKey: key(.slow))
        defaults.set(perDay(.freeze), forKey: key(.freeze))
    }

    /// How many free uses of this power-up are left today.
    static func charges(_ power: PowerUp) -> Int {
        refillIfNewDay()
        return UserDefaults.standard.integer(forKey: key(power))
    }

    /// Uses one up. Returns false if there were none left.
    static func spend(_ power: PowerUp) -> Bool {
        let left = charges(power)
        guard left > 0 else { return false }
        UserDefaults.standard.set(left - 1, forKey: key(power))
        return true
    }
}
