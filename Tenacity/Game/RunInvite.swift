import Foundation

/// A run set up to send to a friend: the same mission and distance.
/// It travels as a link the app can open, e.g.
/// `tenacity://run?mission=dead-city&meters=3000`.
struct RunInvite: Equatable {
    let missionID: String
    /// Mission length in meters.
    let meters: Double

    /// An invite that has just been opened and is waiting for its briefing screen
    /// to pick it up.
    static var pending: RunInvite?

    init(missionID: String, meters: Double) {
        self.missionID = missionID
        self.meters = meters
    }

    /// Reads an invite link. Anything that isn't a well-formed invite is ignored.
    init?(url: URL) {
        guard url.scheme == "tenacity", url.host == "run",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return nil }
        func value(_ name: String) -> String? { items.first { $0.name == name }?.value }
        guard let id = value("mission"), Mission.all.contains(where: { $0.id == id }),
              let meters = value("meters").flatMap(Double.init), (500...50_000).contains(meters) else { return nil }
        missionID = id
        self.meters = meters
    }

    var mission: Mission? { Mission.all.first { $0.id == missionID } }

    var url: URL {
        var parts = URLComponents()
        parts.scheme = "tenacity"
        parts.host = "run"
        parts.queryItems = [
            URLQueryItem(name: "mission", value: missionID),
            URLQueryItem(name: "meters", value: String(Int(meters.rounded())))
        ]
        return parts.url ?? URL(fileURLWithPath: "/")
    }

    /// What gets sent: a line of invitation, then the link.
    var message: String {
        let title = mission?.title ?? "a mission"
        let chaser = mission?.chaser ?? "something"
        return "Run \(title) with me on Tenacity: \(Units.goal(meters)), with \(chaser) behind us. "
            + "Same mission, same distance. Let's see who does better.\n\(url.absoluteString)"
    }
}
