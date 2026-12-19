import SwiftUI
import UIKit

/// The live run screen. Everything here is also spoken, so the runner never
/// needs to look at it.
struct RunView: View {
    @ObservedObject private var session: RunSession
    @ObservedObject private var commentator: Commentator
    @ObservedObject private var tracker: RunTracker
    private let onClose: () -> Void

    @State private var confirmEnd = false

    init(session: RunSession, onClose: @escaping () -> Void) {
        _session = ObservedObject(wrappedValue: session)
        _commentator = ObservedObject(wrappedValue: session.commentator)
        _tracker = ObservedObject(wrappedValue: session.tracker)
        self.onClose = onClose
    }

    private var mission: Mission { session.mission }
    private var engine: GameEngine { session.engine }

    var body: some View {
        ZStack {
            MissionBackdrop(mission: mission)
            if session.phase == .finished, let record = session.record {
                SummaryView(record: record, mission: mission, onDone: onClose)
            } else {
                hud
            }
        }
        .foregroundStyle(.white)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            session.start()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .confirmationDialog("End this run?", isPresented: $confirmEnd, titleVisibility: .visible) {
            Button("End run", role: .destructive) {
                session.end()
                if session.record == nil { onClose() }
            }
            Button("Keep running", role: .cancel) {}
        }
    }

    // MARK: HUD

    private var hud: some View {
        VStack(spacing: 16) {
            topBar
            if !session.isDemo && tracker.isLocationBlocked {
                locationNotice
            }
            Spacer(minLength: 0)
            distanceBlock
            stats
            ChaseTrack(mission: mission, gap: engine.gap)
            PowerUpBar(mission: mission, engine: engine, free: session.freeCharges) { session.use($0) }
            if let sprint = engine.sprint {
                SprintBanner(mission: mission, sprint: sprint, obstacle: session.obstacle)
            } else {
                captionCard
            }
            Spacer(minLength: 0)
            if session.isDemo { demoSlider }
            controls
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .animation(.easeInOut(duration: 0.3), value: engine.sprint != nil)
    }

    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(mission.title).font(.headline)
                Text(mission.commentator).font(.caption).foregroundStyle(Theme.dim)
            }
            Spacer()
            Button {
                session.toggleMusic()
            } label: {
                Image(systemName: "music.note")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(session.musicOn ? Color.white : Theme.dim)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(session.musicOn ? 0.18 : 0.06), in: Circle())
                    .overlay {
                        if !session.musicOn {
                            Rectangle().fill(Theme.dim).frame(width: 22, height: 2).rotationEffect(.degrees(-45))
                        }
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(session.musicOn ? "Turn music off" : "Turn music on")
            Image(systemName: session.timeOfDay.symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.dim)
                .accessibilityLabel("\(session.timeOfDay.label) story")
            Text(phaseLabel)
                .font(.label)
                .tracking(1.2)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(phaseColor.opacity(0.9), in: Capsule())
        }
    }

    private var phaseLabel: String {
        switch session.phase {
        case .paused: return "PAUSED"
        case .autoPaused: return "WAITING"
        default: return session.isDemo ? "DEMO" : "LIVE"
        }
    }

    private var phaseColor: Color {
        switch session.phase {
        case .paused, .autoPaused: return .gray
        default: return session.isDemo ? .indigo : .red
        }
    }

    private var locationNotice: some View {
        Label("Location is off for Tenacity. Turn it on in Settings, or end this run and try a demo.",
              systemImage: "location.slash.fill")
            .font(.footnote)
            .card(padding: 12)
    }

    private var distanceBlock: some View {
        VStack(spacing: 6) {
            Text(Units.distance(engine.distance))
                .font(.display(88))
                .monospacedDigit()
                .contentTransition(.numericText())
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text("\(Units.abbreviation.uppercased()) OF \(Units.goal(session.goal).uppercased())")
                .font(.label)
                .tracking(1.5)
                .foregroundStyle(Theme.dim)
            if let stretch = session.stretch, session.route?.hasHeights == true {
                // Where the runner is on the planned route, and how to run it.
                Label("\(stretch.effort.ground.uppercased()) · \(stretch.effort.label.uppercased())",
                      systemImage: stretch.effort == .jog ? "arrow.up.right" : stretch.effort == .sprint ? "arrow.down.right" : "arrow.right")
                    .font(.label)
                    .tracking(1.5)
                    .foregroundStyle(stretch.effort == .jog ? Color.orange : Color.white.opacity(0.85))
                    .padding(.top, 2)
            }
            ProgressView(value: engine.progress)
                .tint(mission.accent)
                .padding(.top, 4)
        }
    }

    private var stats: some View {
        HStack(spacing: 10) {
            StatTile(label: "PACE", value: Units.pace(speed: session.speed), detail: "/\(Units.abbreviation)")
            StatTile(label: "TIME", value: Units.duration(engine.elapsed), detail: nil)
            StatTile(label: mission.loot.uppercased(), value: "\(engine.loot)", detail: "×\(engine.multiplier)")
        }
    }

    private var captionCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: commentator.isMuted ? "speaker.slash.fill" : "waveform")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(mission.accent)
                .symbolEffect(.variableColor.iterative, isActive: commentator.isSpeaking)
                .frame(width: 22)
            Text(commentator.caption.isEmpty ? "Waiting for the first call…" : commentator.caption)
                .font(.callout)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card()
    }

    private var demoSlider: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("YOUR LEGS (DEMO)").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
                Spacer()
                Text("\(Units.pace(speed: session.demoSpeed)) /\(Units.abbreviation)")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(Theme.dim)
            }
            HStack(spacing: 10) {
                Image(systemName: "figure.walk")
                Slider(value: $session.demoSpeed, in: 0...6, step: 0.1)
                    .tint(mission.accent)
                    .accessibilityLabel("Simulated speed")
                Image(systemName: "figure.run")
            }
        }
        .card(padding: 12)
    }

    private var controls: some View {
        HStack {
            Button {
                commentator.isMuted.toggle()
            } label: {
                Image(systemName: commentator.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 56, height: 56)
                    .background(.white.opacity(0.1), in: Circle())
            }
            .accessibilityLabel(commentator.isMuted ? "Unmute commentary" : "Mute commentary")

            Spacer()

            Button {
                if session.phase == .paused { session.resume() } else { session.pause() }
            } label: {
                Image(systemName: session.phase == .paused ? "play.fill" : "pause.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 84, height: 84)
                    .background(.white, in: Circle())
            }
            .accessibilityLabel(session.phase == .paused ? "Resume run" : "Pause run")

            Spacer()

            Button {
                confirmEnd = true
            } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 56, height: 56)
                    .background(.white.opacity(0.1), in: Circle())
            }
            .accessibilityLabel("End run")
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Pieces

struct StatTile: View {
    let label: String
    let value: String
    let detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.label)
                .tracking(1.2)
                .foregroundStyle(Theme.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.display(24))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if let detail {
                    Text(detail)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.dim)
                }
            }
        }
        .card(padding: 12)
    }
}

/// Shows how far behind the chaser is: its icon slides toward the runner as the gap closes.
struct ChaseTrack: View {
    let mission: Mission
    let gap: Double

    private var inDanger: Bool { gap < 25 }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(mission.chaser.uppercased())
                    .font(.label)
                    .tracking(1.5)
                    .foregroundStyle(inDanger ? Color.red : Theme.dim)
                Spacer()
                Text("\(Units.gap(gap)) \(Units.gapAbbreviation) behind")
                    .font(.footnote.weight(.semibold).monospacedDigit())
                    .foregroundStyle(inDanger ? Color.red : Color.white)
                    .contentTransition(.numericText())
            }
            GeometryReader { proxy in
                let width = proxy.size.width
                let runnerX = width - 16
                let fraction = CGFloat(min(max(gap, 0), GameEngine.maxGap) / GameEngine.maxGap)
                let chaserX = runnerX - 30 - fraction * (width - 62)
                let midY = proxy.size.height / 2

                Capsule()
                    .fill(.white.opacity(0.1))
                    .frame(height: 6)
                    .position(x: width / 2, y: midY)
                Capsule()
                    .fill(inDanger ? Color.red : mission.accent)
                    .frame(width: max(0, runnerX - chaserX), height: 6)
                    .position(x: (runnerX + chaserX) / 2, y: midY)
                Image(systemName: mission.chaserSymbol)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(inDanger ? Color.red : mission.accent)
                    .frame(width: 30, height: 30)
                    .background(Theme.background, in: Circle())
                    .position(x: chaserX, y: midY)
                Image(systemName: "figure.run")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 30, height: 30)
                    .background(.white, in: Circle())
                    .position(x: runnerX, y: midY)
            }
            .frame(height: 32)
            .animation(.easeInOut(duration: 1), value: gap)
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(mission.chaser), \(Units.gap(gap)) \(Units.gapWord) behind")
    }
}

struct SprintBanner: View {
    let mission: Mission
    let sprint: SprintState
    /// What's in the way, e.g. an avalanche; nil shows a plain sprint.
    var obstacle: Obstacle?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let obstacle = obstacle {
                Label(obstacle.name.uppercased(), systemImage: obstacle.symbol)
                    .font(.label)
                    .tracking(1.2)
                    .accessibilityLabel("Obstacle: \(obstacle.name)")
            }
            HStack(alignment: .firstTextBaseline) {
                Label(sprint.started ? "SPRINT" : "GET READY", systemImage: sprint.started ? "bolt.fill" : "exclamationmark.triangle.fill")
                    .font(.display(26))
                Spacer()
                Text("\(max(0, Int(sprint.remaining.rounded(.up))))s")
                    .font(.display(26))
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            ProgressView(value: max(0, min(1, sprint.remaining / sprint.duration)))
                .tint(.black)
        }
        .foregroundStyle(.black)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [.white, mission.accent], startPoint: .leading, endPoint: .trailing),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }
}

/// Spend loot to slow or stop the chaser. While one is running, shows its countdown.
struct PowerUpBar: View {
    let mission: Mission
    let engine: GameEngine
    /// Today's free uses still unspent.
    var free: [PowerUp: Int] = [:]
    let onUse: (PowerUp) -> Void

    var body: some View {
        if let active = engine.activePower {
            HStack(spacing: 10) {
                Image(systemName: active == .slow ? "tortoise.fill" : "snowflake")
                    .font(.system(size: 16, weight: .bold))
                Text(active == .slow ? "\(mission.chaser.uppercased()) SLOWED" : "\(mission.chaser.uppercased()) STOPPED")
                    .font(.label)
                    .tracking(1.2)
                Spacer()
                Text(Units.duration(max(0, engine.powerRemaining.rounded(.up))))
                    .font(.display(18))
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(mission.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else {
            HStack(spacing: 10) {
                button(.slow, title: "Slow", symbol: "tortoise.fill")
                button(.freeze, title: "Stop", symbol: "snowflake")
            }
        }
    }

    private func button(_ power: PowerUp, title: String, symbol: String) -> some View {
        let isFree = (free[power] ?? 0) > 0
        let available = engine.canBuy(power, free: isFree)
        let recharging = engine.powerCooldown > 0
        return Button {
            onUse(power)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 15, weight: .bold))
                Text(title).font(.subheadline.weight(.bold)).lineLimit(1).fixedSize()
                Spacer(minLength: 4)
                if recharging {
                    Image(systemName: "hourglass").font(.system(size: 11, weight: .bold))
                    Text(Units.duration(engine.powerCooldown.rounded(.up)))
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .contentTransition(.numericText())
                } else if isFree {
                    Text("FREE ×\(free[power] ?? 0)").font(.subheadline.weight(.bold).monospacedDigit()).lineLimit(1).fixedSize()
                } else {
                    Image(systemName: mission.lootSymbol).font(.system(size: 11, weight: .bold))
                    Text("\(power.cost)").font(.subheadline.weight(.bold).monospacedDigit())
                }
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(.white.opacity(available ? 0.16 : 0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(available ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(!available)
        .accessibilityLabel("\(title) \(mission.chaser) for \(engine.powerDuration >= 60 ? "1 minute" : "\(Int(engine.powerDuration)) seconds"), \(isFree ? "free today" : "costs \(power.cost) \(mission.loot)")")
        .accessibilityValue(recharging ? "Recharging" : "")
    }
}
