import Foundation

/// Counts how many days in a row the runner has run.
enum Streak {
    /// A run has to cover this much ground (in meters) to count toward the streak.
    static let minimumDistance = 400.0

    /// The number of consecutive days with a run, ending today. A streak is still
    /// alive if the last run was yesterday: today's run just hasn't happened yet.
    static func days(on dates: [Date], now: Date = Date(), calendar: Calendar = .current) -> Int {
        let ranOn = Set(dates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: now)
        if !ranOn.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day), ranOn.contains(yesterday) else {
                return 0
            }
            day = yesterday
        }
        var count = 0
        while ranOn.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    static func ranToday(on dates: [Date], now: Date = Date(), calendar: Calendar = .current) -> Bool {
        dates.contains { calendar.isDate($0, inSameDayAs: now) }
    }
}
