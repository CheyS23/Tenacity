import Foundation
import MapKit

/// How a stretch of the route is best run, going by its slope.
enum Effort: String {
    /// A climb: ease off, and no sprint is called here.
    case jog
    /// Level ground: the usual pace.
    case run
    /// Gently downhill: the best ground on the route for a sprint.
    case sprint

    var label: String {
        switch self {
        case .jog: return "Jog"
        case .run: return "Run"
        case .sprint: return "Sprint stretch"
        }
    }

    var ground: String {
        switch self {
        case .jog: return "climb"
        case .run: return "level"
        case .sprint: return "downhill"
        }
    }
}

/// One stretch of a planned route.
struct RouteStretch: Identifiable {
    let id = UUID()
    /// Meters from the start of the route.
    let start: Double
    let end: Double
    /// Rise over distance: 0.05 is a 5% climb. Zero if the heights aren't known.
    let grade: Double
    let effort: Effort
    let coordinates: [CLLocationCoordinate2D]
}

/// A loop planned on the map: where it goes, how long it is, and how each
/// stretch of it should be run.
struct RoutePlan {
    /// Where it starts, e.g. "Hyde Park".
    let name: String
    let coordinates: [CLLocationCoordinate2D]
    /// Meters.
    let distance: Double
    let stretches: [RouteStretch]
    /// Meters climbed over the whole route.
    let ascent: Double
    /// False if the heights couldn't be fetched, so every stretch is "run".
    let hasHeights: Bool

    func stretch(at meters: Double) -> RouteStretch? {
        stretches.first { meters >= $0.start && meters < $0.end } ?? stretches.last
    }

    var climbs: Int { stretches.filter { $0.effort == .jog }.count }

    var summary: String {
        var parts = ["\(Units.goal(distance)) loop"]
        if hasHeights {
            parts.append("\(Int(ascent.rounded())) m of climbing")
            parts.append(climbs == 0 ? "no real hills" : climbs == 1 ? "1 hill" : "\(climbs) hills")
        }
        return parts.joined(separator: " · ")
    }

    /// Said by the commentator at the start of the run.
    var spoken: String {
        let length = "Your route is a loop of \(Units.spokenDistance(distance))"
        guard hasHeights else { return length + "." }
        if climbs == 0 { return length + ", and it's close to flat." }
        return length + ", with \(climbs == 1 ? "one hill" : "\(climbs) hills") on it."
    }
}

enum RoutePlanError: LocalizedError {
    case noPlace, noRoute

    var errorDescription: String? {
        switch self {
        case .noPlace: return "That place couldn't be found. Try a park, a street or a town."
        case .noRoute: return "No walking route could be drawn there. Try a different place."
        }
    }
}

/// Plans a loop of a given length on Apple's map, then looks at the ground it
/// covers to say where to jog, run and sprint.
enum RoutePlanner {
    /// Finds a place by name. Needs no access to the runner's own location.
    static func find(_ place: String) async throws -> (name: String, coordinate: CLLocationCoordinate2D) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = place
        let found = try? await MKLocalSearch(request: request).start()
        guard let item = found?.mapItems.first else { throw RoutePlanError.noPlace }
        return (item.name ?? place, item.placemark.coordinate)
    }

    /// A loop that starts and ends at `start`: out to two points and back, on
    /// paths a walker can use. The loop is resized until it is close to `meters`.
    static func plan(from start: CLLocationCoordinate2D, name: String, meters: Double) async throws -> RoutePlan {
        var best: (legs: [MKRoute], distance: Double)?
        for bearing in [30.0, 150.0, 270.0] {
            var scale = 1.0
            for _ in 0..<3 {
                // Paths wander, so the straight sides are shorter than the legs walked.
                let side = meters / 3 * 0.72 * scale
                let a = point(from: start, bearing: bearing, meters: side)
                let b = point(from: start, bearing: bearing + 60, meters: side)
                guard let legs = try? await [leg(start, a), leg(a, b), leg(b, start)] else { break }
                let total = legs.reduce(0) { $0 + $1.distance }
                if best == nil || abs(total - meters) < abs(best!.distance - meters) { best = (legs, total) }
                if abs(total - meters) / meters < 0.1 { break }
                scale *= meters / max(total, 1)
            }
            if let best, abs(best.distance - meters) / meters < 0.25 { break }
        }
        guard let best else { throw RoutePlanError.noRoute }

        var line: [CLLocationCoordinate2D] = []
        for leg in best.legs {
            var points = [CLLocationCoordinate2D](repeating: CLLocationCoordinate2D(), count: leg.polyline.pointCount)
            leg.polyline.getCoordinates(&points, range: NSRange(location: 0, length: points.count))
            line.append(contentsOf: points)
        }
        let heights = try? await RouteHeights.along(line)
        return build(name: name, line: line, heights: heights)
    }

    private static func leg(_ from: CLLocationCoordinate2D, _ to: CLLocationCoordinate2D) async throws -> MKRoute {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: from))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: to))
        request.transportType = .walking
        guard let route = try await MKDirections(request: request).calculate().routes.first else { throw RoutePlanError.noRoute }
        return route
    }

    private static func point(from start: CLLocationCoordinate2D, bearing: Double, meters: Double) -> CLLocationCoordinate2D {
        let angle = bearing * .pi / 180
        let north = meters * cos(angle) / 111_320
        let east = meters * sin(angle) / (111_320 * cos(start.latitude * .pi / 180))
        return CLLocationCoordinate2D(latitude: start.latitude + north, longitude: start.longitude + east)
    }

    /// How far along the line each of its points is, in meters.
    static func distances(along line: [CLLocationCoordinate2D]) -> [Double] {
        var out = [0.0]
        for i in 1..<max(line.count, 1) {
            let a = CLLocation(latitude: line[i - 1].latitude, longitude: line[i - 1].longitude)
            let b = CLLocation(latitude: line[i].latitude, longitude: line[i].longitude)
            out.append(out[i - 1] + b.distance(from: a))
        }
        return out
    }

    /// Splits the route into stretches by slope. A climb of 3% or more is a jog;
    /// a fall of 1.5% or more is a sprint stretch; the rest is a run.
    static func build(name: String, line: [CLLocationCoordinate2D], heights: RouteHeights?) -> RoutePlan {
        let along = distances(along: line)
        let total = along.last ?? 0
        guard let heights, heights.meters.count > 2 else {
            let whole = RouteStretch(start: 0, end: total, grade: 0, effort: .run, coordinates: line)
            return RoutePlan(name: name, coordinates: line, distance: total, stretches: [whole], ascent: 0, hasHeights: false)
        }
        // Even out single odd readings: the height data is coarse.
        let raw = heights.meters
        let smooth = raw.indices.map { i in (raw[max(0, i - 1)] + raw[i] + raw[min(raw.count - 1, i + 1)]) / 3 }
        var ascent = 0.0
        var pieces: [(start: Double, end: Double, rise: Double, effort: Effort)] = []
        for i in 1..<smooth.count {
            let from = heights.at[i - 1], to = heights.at[i]
            let rise = smooth[i] - smooth[i - 1]
            if rise > 0 { ascent += rise }
            let grade = rise / max(to - from, 1)
            let effort: Effort = grade >= 0.03 ? .jog : grade <= -0.015 ? .sprint : .run
            if let last = pieces.last, last.effort == effort {
                pieces[pieces.count - 1] = (last.start, to, last.rise + rise, effort)
            } else {
                pieces.append((from, to, rise, effort))
            }
        }
        // A stretch too short to matter joins the one before it.
        var merged: [(start: Double, end: Double, rise: Double, effort: Effort)] = []
        for piece in pieces {
            if let last = merged.last, piece.end - piece.start < 120 || last.effort == piece.effort {
                merged[merged.count - 1] = (last.start, piece.end, last.rise + piece.rise, last.effort)
            } else {
                merged.append(piece)
            }
        }
        if !merged.isEmpty { merged[merged.count - 1].end = total }
        let stretches = merged.map { piece in
            RouteStretch(start: piece.start, end: piece.end, grade: piece.rise / max(piece.end - piece.start, 1), effort: piece.effort,
                         coordinates: zip(line, along).filter { $0.1 >= piece.start && $0.1 <= piece.end }.map(\.0))
        }
        return RoutePlan(name: name, coordinates: line, distance: total, stretches: stretches, ascent: ascent, hasHeights: true)
    }
}

/// The height of the ground at points along a route, from Open-Meteo's free
/// elevation service. Only points on the route are sent, rounded to about 10 meters.
struct RouteHeights {
    /// Meters along the route of each reading.
    let at: [Double]
    /// Height above sea level of each reading, in meters.
    let meters: [Double]

    static func along(_ line: [CLLocationCoordinate2D]) async throws -> RouteHeights {
        let along = RoutePlanner.distances(along: line)
        let total = along.last ?? 0
        // The data is on a 90 meter grid, and one request takes up to 100 points.
        let step = max(90, total / 90)
        var at: [Double] = [], points: [CLLocationCoordinate2D] = []
        var next = 0.0
        for (point, distance) in zip(line, along) where distance >= next {
            at.append(distance); points.append(point); next = distance + step
        }
        if let last = line.last, let end = along.last, (at.last ?? 0) < end - 20 { at.append(end); points.append(last) }
        var parts = URLComponents(string: "https://api.open-meteo.com/v1/elevation")!
        parts.queryItems = [
            URLQueryItem(name: "latitude", value: points.map { String(format: "%.4f", $0.latitude) }.joined(separator: ",")),
            URLQueryItem(name: "longitude", value: points.map { String(format: "%.4f", $0.longitude) }.joined(separator: ","))
        ]
        let (data, _) = try await URLSession.shared.data(from: parts.url!)
        struct Answer: Decodable { let elevation: [Double] }
        let answer = try JSONDecoder().decode(Answer.self, from: data)
        guard answer.elevation.count == points.count else { throw RoutePlanError.noRoute }
        return RouteHeights(at: at, meters: answer.elevation)
    }
}
