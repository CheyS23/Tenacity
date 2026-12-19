import SwiftUI
import MapKit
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
            manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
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

/// Plans a route and looks up the weather for the briefing screen.
@MainActor
final class RoutePlanModel: ObservableObject {
    @Published var plan: RoutePlan?
    @Published var weather: LocalWeather?
    @Published var working = false
    @Published var problem: String?
    private let locator = LocationOnce()

    func planHere(meters: Double) async {
        working = true
        problem = nil
        guard let here = await locator.find() else {
            problem = "Tenacity can't see where you are. Allow location for Tenacity in Settings, or type a place instead."
            working = false
            return
        }
        await plan(from: here, name: "Where you are", meters: meters)
    }

    func plan(place: String, meters: Double) async {
        working = true
        problem = nil
        do {
            let found = try await RoutePlanner.find(place)
            await plan(from: found.coordinate, name: found.name, meters: meters)
        } catch {
            problem = error.localizedDescription
            working = false
        }
    }

    private func plan(from start: CLLocationCoordinate2D, name: String, meters: Double) async {
        async let sky = try? LocalWeather.near(start)
        do {
            plan = try await RoutePlanner.plan(from: start, name: name, meters: meters)
        } catch {
            problem = error.localizedDescription
        }
        weather = await sky
        working = false
    }
}

/// Plan a loop on the map, see where to jog, run and sprint on it, and what
/// the weather there is doing.
struct RoutePlanView: View {
    let mission: Mission
    /// The length to aim for, in meters.
    let meters: Double
    let onUse: (RoutePlan, LocalWeather?) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var model = RoutePlanModel()
    @State private var place = ""
    @FocusState private var typing: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ask
                    if model.working { working }
                    if let problem = model.problem { Text(problem).font(.subheadline).card() }
                    if let plan = model.plan, !model.working { result(plan) }
                }
                .padding(20)
            }
            .background(MissionBackdrop(mission: mission))
            .navigationTitle("Plan your route")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var ask: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("A \(Units.goal(meters).uppercased()) LOOP").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            Text("Tenacity draws a loop of this length on the map, starting and ending in the same place, then looks at the hills on it and the weather there.")
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                typing = false
                Task { await model.planHere(meters: meters) }
            } label: {
                Label("Plan it from where I am", systemImage: "location.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            HStack(spacing: 8) {
                TextField("Or a place: a park, a street, a town", text: $place)
                    .focused($typing)
                    .submitLabel(.search)
                    .onSubmit(search)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Button("Plan", action: search)
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .buttonStyle(.plain)
                    .disabled(place.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Text("The route comes from Apple Maps. Hills and weather come from Open-Meteo: it is sent points on the route, and the start rounded to about a kilometer. Nothing else leaves the phone.")
                .font(.footnote)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private func search() {
        let wanted = place.trimmingCharacters(in: .whitespaces)
        guard !wanted.isEmpty else { return }
        typing = false
        Task { await model.plan(place: wanted, meters: meters) }
    }

    private var working: some View {
        HStack(spacing: 12) {
            ProgressView()
            Text("Drawing the loop and checking the hills and the weather.").font(.subheadline)
        }
        .card()
    }

    private func color(_ effort: Effort) -> Color {
        switch effort {
        case .jog: return .orange
        case .run: return .white
        case .sprint: return mission.accent
        }
    }

    private func result(_ plan: RoutePlan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(plan.name.uppercased()).font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            Map(initialPosition: .automatic, interactionModes: [.pan, .zoom]) {
                ForEach(plan.stretches) { stretch in
                    MapPolyline(coordinates: stretch.coordinates)
                        .stroke(color(stretch.effort), lineWidth: 5)
                }
                if let start = plan.coordinates.first {
                    Marker("Start and finish", systemImage: "flag.checkered", coordinate: start)
                        .tint(mission.accent)
                }
            }
            .frame(height: 280)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityLabel("Map of the planned loop")

            Text(plan.summary).font(.subheadline.weight(.bold))
            if let weather = model.weather {
                VStack(alignment: .leading, spacing: 4) {
                    Label(weather.summary, systemImage: "thermometer.medium").font(.subheadline.weight(.semibold))
                    Text(weather.advice).font(.footnote).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                }
            }

            if plan.hasHeights {
                VStack(alignment: .leading, spacing: 8) {
                    Text("HOW TO RUN IT").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
                    ForEach(plan.stretches) { stretch in
                        HStack(spacing: 10) {
                            Capsule().fill(color(stretch.effort)).frame(width: 5, height: 30)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(stretch.effort.label).font(.subheadline.weight(.bold))
                                Text("\(Units.distance(stretch.start)) to \(Units.distance(stretch.end)) \(Units.abbreviation), \(stretch.effort.ground)\(abs(stretch.grade) >= 0.015 ? " \(Int((abs(stretch.grade) * 100).rounded()))%" : "")")
                                    .font(.footnote)
                                    .foregroundStyle(Theme.dim)
                            }
                        }
                    }
                    Text("No sprint is called on a climb. They wait for level or downhill ground.")
                        .font(.footnote)
                        .foregroundStyle(Theme.dim)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text("The hills couldn't be looked up, so sprints can come anywhere on this route.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
            }

            Button {
                onUse(plan, model.weather)
                dismiss()
            } label: {
                Text("Use this route")
                    .font(.display(18))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .card()
    }
}
