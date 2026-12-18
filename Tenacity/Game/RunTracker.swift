import Combine
import CoreLocation
import Foundation

/// Measures how far and how fast the runner is moving.
/// Real runs use GPS; demo runs use a simulated speed set from the screen.
final class RunTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var authorization: CLAuthorizationStatus = .notDetermined

    /// Meters covered so far.
    private(set) var distance: Double = 0
    /// Smoothed speed in meters per second.
    private(set) var speed: Double = 0
    /// Target speed for demo runs.
    var demoSpeed: Double = 2.8

    private let manager = CLLocationManager()
    private var isDemo = false
    private var isActive = false
    private var lastLocation: CLLocation?
    private var lastFix = Date.distantPast

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.activityType = .fitness
        manager.distanceFilter = kCLDistanceFilterNone
        manager.pausesLocationUpdatesAutomatically = false
        authorization = manager.authorizationStatus
    }

    var isLocationBlocked: Bool {
        authorization == .denied || authorization == .restricted
    }

    func start(demo: Bool) {
        isDemo = demo
        isActive = true
        distance = 0
        speed = 0
        lastLocation = nil
        guard !demo else { return }
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
        // Keeps GPS (and so the commentary) alive with the phone locked in a pocket.
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
    }

    func pause() {
        isActive = false
        speed = 0
        lastLocation = nil
    }

    func resume() {
        isActive = true
        lastLocation = nil
    }

    func stop() {
        isActive = false
        guard !isDemo else { return }
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
    }

    /// Called once a second by the run session.
    func tick(dt: Double) {
        guard isActive else { return }
        if isDemo {
            let wobble = demoSpeed > 0.3 ? sin(Date().timeIntervalSinceReferenceDate / 7) * 0.12 : 0
            let target = max(0, demoSpeed + wobble)
            speed += (target - speed) * 0.5
            distance += speed * dt
        } else if Date().timeIntervalSince(lastFix) > 4 {
            // No GPS fix for a while: let the speed fall away instead of freezing.
            speed *= 0.6
        }
    }

    // MARK: CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        let allowed = authorization == .authorizedWhenInUse || authorization == .authorizedAlways
        if allowed && isActive && !isDemo {
            manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isActive, !isDemo else { return }
        for location in locations {
            guard location.horizontalAccuracy >= 0,
                  location.horizontalAccuracy <= 35,
                  abs(location.timestamp.timeIntervalSinceNow) < 10 else { continue }

            if let last = lastLocation {
                let dt = location.timestamp.timeIntervalSince(last.timestamp)
                guard dt > 0 else { continue }
                let step = location.distance(from: last)
                let measured = location.speed >= 0 ? location.speed : step / dt
                // Faster than 12 m/s is a GPS jump, not a runner.
                guard measured < 12 else {
                    lastLocation = location
                    continue
                }
                // Ignore drift while standing still.
                if measured > 0.4 { distance += step }
                speed = speed * 0.7 + measured * 0.3
            }
            lastLocation = location
            lastFix = Date()
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Transient failures are expected (tunnels, tall buildings); speed decays in tick().
    }
}
