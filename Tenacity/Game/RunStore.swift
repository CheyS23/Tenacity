import SwiftUI

/// One finished (or abandoned) run.
struct RunRecord: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let missionID: String
    let distance: Double
    let duration: Double
    let loot: Int
    let caught: Int
    let sprintsWon: Int
    let sprintsTotal: Int
    let completed: Bool
    /// True for a desk demo. Missing on runs saved before this was recorded.
    var isDemo: Bool? = nil

    var mission: Mission? { Mission.all.first { $0.id == missionID } }
    var averageSpeed: Double { duration > 0 ? distance / duration : 0 }

    /// S: never caught and every sprint won. A: never caught. B: caught once. C: caught more.
    var grade: String {
        guard completed else { return "–" }
        if caught == 0 && sprintsTotal > 0 && sprintsWon == sprintsTotal { return "S" }
        if caught == 0 { return "A" }
        if caught == 1 { return "B" }
        return "C"
    }
}

/// Saved runs, newest first, kept in a small file on the phone.
final class RunStore: ObservableObject {
    @Published private(set) var runs: [RunRecord] = []

    private let fileURL: URL

    init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent("runs.json")
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode([RunRecord].self, from: data) {
            runs = saved
        }
    }

    /// The days that count toward the streak: real runs of a reasonable length.
    /// In the simulator every saved run counts, demos included, so it can be tried.
    private var streakDates: [Date] {
        #if targetEnvironment(simulator)
        return runs.map(\.date)
        #else
        return runs.filter { $0.isDemo != true && $0.distance >= Streak.minimumDistance }.map(\.date)
        #endif
    }

    /// Days in a row with a run, counting today or, if today's is still to come, yesterday.
    var streak: Int { Streak.days(on: streakDates) }
    var ranToday: Bool { Streak.ranToday(on: streakDates) }

    func add(_ record: RunRecord) {
        runs.insert(record, at: 0)
        save()
    }

    func delete(at offsets: IndexSet) {
        runs.remove(atOffsets: offsets)
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(runs) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
