import Foundation
import CoreLocation

/// Asks where the runner is, once.
@MainActor
final class LocationOnce: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var done: ((CLLocationCoordinate2D?) -> Void)?

    func find() async -> CLLocationCoordinate2D? {
        await withCheckedContinuation { waiting in
            done = { waiting.resume(returning: $0) }
            manager.delegate = self
            manager.desiredAccuracy = kCLLocationAccuracyKilometer
            switch manager.authorizationStatus {
            case .notDetermined: manager.requestWhenInUseAuthorization()
            case .denied, .restricted: finish(nil)
            default: manager.requestLocation()
            }
        }
    }

    private func finish(_ place: CLLocationCoordinate2D?) {
        done?(place)
        done = nil
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            guard self.done != nil else { return }
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
            case .denied, .restricted: self.finish(nil)
            default: break
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let place = locations.last?.coordinate
        Task { @MainActor in self.finish(place) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.finish(nil) }
    }
}

/// Looks up the weather for the briefing screen: where the runner is, or in a
/// town they type.
@MainActor
final class WeatherLookup: ObservableObject {
    @Published var weather: LocalWeather?
    /// The town the weather is for, e.g. "Edinburgh, United Kingdom".
    @Published var place: String?
    @Published var working = false
    @Published var problem: String?
    private let locator = LocationOnce()

    func clear() {
        weather = nil
        place = nil
        problem = nil
    }

    func lookUpHere() async {
        working = true
        problem = nil
        defer { working = false }
        guard let here = await locator.find() else {
            problem = "Tenacity can't see where you are. Allow location for Tenacity in Settings, or type a town instead."
            return
        }
        await lookUp(at: here, name: "Where you are")
    }

    func lookUp(town: String) async {
        working = true
        problem = nil
        defer { working = false }
        do {
            let found = try await LocalWeather.find(town: town)
            await lookUp(at: found.coordinate, name: found.name)
        } catch {
            problem = "That town couldn't be found. Check the spelling, or try a bigger town nearby."
        }
    }

    private func lookUp(at coordinate: CLLocationCoordinate2D, name: String) async {
        do {
            weather = try await LocalWeather.near(coordinate)
            place = name
        } catch {
            problem = "The weather couldn't be looked up just now. The run will go ahead without it."
        }
    }
}

extension LocalWeather {
    /// Finds a town by name with Open-Meteo's free place search.
    static func find(town: String) async throws -> (name: String, coordinate: CLLocationCoordinate2D) {
        var parts = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        parts.queryItems = [
            URLQueryItem(name: "name", value: town),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        let (data, _) = try await URLSession.shared.data(from: parts.url!)
        struct Answer: Decodable {
            struct Place: Decodable { let name: String, latitude: Double, longitude: Double, country: String? }
            let results: [Place]?
        }
        guard let place = try JSONDecoder().decode(Answer.self, from: data).results?.first else {
            throw URLError(.resourceUnavailable)
        }
        let name = place.country.map { "\(place.name), \($0)" } ?? place.name
        return (name, CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude))
    }
}
