import Foundation
import CoreLocation

/// The weather where the runner is, right now, from Open-Meteo's free forecast
/// service. The position sent is rounded to about a kilometer.
struct LocalWeather {
    enum Kind { case hot, cold, rain, snow, wind, fair }

    /// Degrees Celsius.
    let temperature: Double
    let feelsLike: Double
    /// Kilometers an hour.
    let wind: Double
    /// Millimeters in the last quarter of an hour.
    let rain: Double
    /// The World Meteorological Organization's weather code.
    let code: Int
    let isDay: Bool

    /// The one thing about it that matters most to a runner.
    var kind: Kind {
        if (71...77).contains(code) || code == 85 || code == 86 { return .snow }
        if (51...67).contains(code) || (80...82).contains(code) || code >= 95 || rain >= 0.3 { return .rain }
        if feelsLike >= 28 { return .hot }
        if feelsLike <= 2 { return .cold }
        if wind >= 35 { return .wind }
        return .fair
    }

    var sky: String {
        switch code {
        case 0: return isDay ? "clear" : "clear night"
        case 1...3: return "cloudy"
        case 45, 48: return "fog"
        case 51...57: return "drizzle"
        case 61...67: return "rain"
        case 71...77, 85, 86: return "snow"
        case 80...82: return "showers"
        case 95...99: return "thunderstorm"
        default: return "mixed"
        }
    }

    /// Follows the runner's units: Fahrenheit and miles an hour with miles.
    private func degrees(_ celsius: Double) -> String {
        Units.useMiles ? "\(Int((celsius * 9 / 5 + 32).rounded()))°F" : "\(Int(celsius.rounded()))°C"
    }

    var summary: String {
        let speed = Units.useMiles ? "\(Int((wind / 1.609).rounded())) mph" : "\(Int(wind.rounded())) km/h"
        return "\(degrees(temperature)), feels like \(degrees(feelsLike)) · \(sky) · wind \(speed)"
    }

    /// What the weather changes about the run.
    var advice: String {
        switch kind {
        case .hot: return "Hot: sprints are spaced half as far apart again, and the commentator tells you to drink."
        case .cold: return "Cold: the first sprint waits longer, so you start warm."
        case .rain: return "Wet: sprints are spaced a little further apart, with a warning about footing."
        case .snow: return "Snow: sprints are spaced further apart, with a warning about footing."
        case .wind: return "Windy: the commentator tells you when to tuck in."
        case .fair: return "Good running weather: nothing changes."
        }
    }

    /// How much further apart sprints come in this weather.
    var sprintSpacing: Double {
        switch kind {
        case .hot: return 1.5
        case .snow: return 1.4
        case .rain: return 1.25
        default: return 1
        }
    }

    /// Extra seconds before the first sprint, to warm up in the cold.
    var warmUp: Double { kind == .cold || kind == .snow ? 45 : 0 }

    static func near(_ place: CLLocationCoordinate2D) async throws -> LocalWeather {
        var parts = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        parts.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.2f", place.latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.2f", place.longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m,is_day")
        ]
        let (data, _) = try await URLSession.shared.data(from: parts.url!)
        struct Answer: Decodable {
            struct Now: Decodable {
                let temperature_2m: Double, apparent_temperature: Double, precipitation: Double
                let weather_code: Int, wind_speed_10m: Double, is_day: Int
            }
            let current: Now
        }
        let now = try JSONDecoder().decode(Answer.self, from: data).current
        return LocalWeather(temperature: now.temperature_2m, feelsLike: now.apparent_temperature, wind: now.wind_speed_10m,
                            rain: now.precipitation, code: now.weather_code, isDay: now.is_day == 1)
    }
}
