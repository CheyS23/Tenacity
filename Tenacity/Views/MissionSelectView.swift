import SwiftUI

struct MissionSelectView: View {
    @EnvironmentObject private var store: RunStore
    @State private var briefing: Mission?
    @State private var session: RunSession?
    @State private var showHistory = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    ForEach(Mission.all) { mission in
                        Button {
                            briefing = mission
                        } label: {
                            MissionCard(mission: mission)
                        }
                        .buttonStyle(.plain)
                    }
                    if let last = store.runs.first {
                        lastRun(last)
                    }
                }
                .padding(20)
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    .accessibilityLabel("Run history")
                }
            }
            .navigationDestination(item: $briefing) { mission in
                BriefingView(mission: mission) { goal, demo in
                    let run = RunSession(mission: mission, goal: goal, isDemo: demo)
                    run.onFinish = { [store] record in store.add(record) }
                    session = run
                }
            }
            .sheet(isPresented: $showHistory) {
                HistoryView().environmentObject(store)
            }
            .fullScreenCover(item: $session) { run in
                RunView(session: run) {
                    session = nil
                    briefing = nil
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("TENACITY")
                .font(.display(44))
                .tracking(2)
            Text("Pick a mission. A commentator calls your run live, in your ears, while something chases you.")
                .font(.subheadline)
                .foregroundStyle(Theme.dim)
        }
        .padding(.bottom, 4)
    }

    private func lastRun(_ run: RunRecord) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("LAST RUN").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            HStack {
                Text(run.mission?.title ?? "Run").font(.headline)
                Spacer()
                Text("\(Units.distance(run.distance)) \(Units.abbreviation)  ·  \(Units.duration(run.duration))")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Theme.dim)
            }
        }
        .card()
    }
}

struct MissionCard: View {
    let mission: Mission

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Image(systemName: mission.symbol)
                    .font(.system(size: 30, weight: .bold))
                Spacer()
                Label(mission.commentator, systemImage: "waveform")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.28), in: Capsule())
            }
            Spacer(minLength: 18)
            Text(mission.title).font(.display(28))
            Text(mission.tagline)
                .font(.subheadline)
                .opacity(0.92)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                Label("Escape \(mission.chaser)", systemImage: mission.chaserSymbol)
                Label("Collect \(mission.loot)", systemImage: mission.lootSymbol)
            }
            .font(.caption.weight(.semibold))
            .padding(.top, 4)
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 190, alignment: .leading)
        .background(
            LinearGradient(colors: mission.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 26, style: .continuous)
        )
    }
}
