import Foundation

/// The paid upgrade. There is no payment system yet, so for now a switch on the
/// mission screen stands in for buying it; everything that checks premium asks here,
/// so real purchases can replace the switch later without touching the game.
enum Premium {
    private static let key = "premium.unlocked"

    static var isUnlocked: Bool {
        get { UserDefaults.standard.bool(forKey: key) }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    /// How long a Slow or Stop lasts: fifteen seconds, or a minute with premium.
    static var powerDuration: Double {
        isUnlocked ? PowerUp.premiumDuration : PowerUp.standardDuration
    }
}
