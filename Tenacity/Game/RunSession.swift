import Combine
import Foundation

/// One run from start to finish. Ties together the tracker (how you're moving),
/// the game engine (what that means) and the commentator (who tells you about it).
final class RunSession: ObservableObject, Identifiable {
    enum Phase { case ready, running, paused, autoPaused, finished }

    let id = UUID()
    let mission: Mission
    /// Mission length in meters.
    let goal: Double
    let isDemo: Bool
    /// Whether this run's story is told by day or by night; fixed when the run is set up.
    let timeOfDay = SceneSetting.saved.timeOfDay
    /// The ground and weather this run is set in; fixed when the run is set up.
    let terrain = Terrain.saved
    let tracker = RunTracker()
    let commentator = Commentator()
    var onFinish: ((RunRecord) -> Void)?

    @Published private(set) var phase = Phase.ready
    @Published private(set) var engine: GameEngine
    @Published private(set) var speed: Double = 0
    @Published private(set) var record: RunRecord?
    /// What the runner is sprinting from, while a sprint is on.
    @Published private(set) var obstacle: Obstacle?
    /// Simulated speed for demo runs, in m/s.
    @Published var demoSpeed: Double = 2.8
    /// Whether the mission's music is playing under this run.
    @Published private(set) var musicOn = MusicBed.shouldPlay

    /// Today's free uses of each power-up that are still unspent.
    @Published private(set) var freeCharges: [PowerUp: Int] = [
        .slow: DailySupply.charges(.slow),
        .freeze: DailySupply.charges(.freeze)
    ]

    private let alertPlayer = AlertPlayer()
    /// True while an alert has paused the runner's own music.
    private var alertHolding = false
    private var alertHoldUntil = Date.distantPast
    private var lastAlert = Date.distantPast
    private var nextCloseSound = Date.distantPast

    private lazy var music = MusicBed(missionID: mission.id)
    private var speaking: AnyCancellable?

    private var timer: Timer?
    private var lastTick = Date()
    private var stillTime: Double = 0

    init(mission: Mission, goal: Double, isDemo: Bool) {
        self.mission = mission
        self.goal = goal
        self.isDemo = isDemo
        engine = GameEngine(goal: goal, lively: isDemo, powerDuration: Premium.powerDuration)
    }

    deinit {
        timer?.invalidate()
    }

    // MARK: Controls

    func start() {
        guard phase == .ready else { return }
        commentator.sharesAudioWithMusic = musicOn
        commentator.configure(for: mission, at: timeOfDay, terrain: terrain)
        // Pull the music back the moment the commentator opens their mouth.
        speaking = commentator.$isSpeaking.sink { [weak self] isSpeaking in
            guard let self = self, self.musicOn else { return }
            self.music.setDucked(isSpeaking)
        }
        if musicOn { music.start() }
        commentator.warmUp(values: [
            "goal": Units.spokenDistance(goal),
            "seconds": "20",
            "slowCost": "\(PowerUp.slow.cost)",
            "freezeCost": "\(PowerUp.freeze.cost)",
            "powerTime": powerTime
        ])
        tracker.demoSpeed = demoSpeed
        tracker.start(demo: isDemo)
        phase = .running
        lastTick = Date()
        say(.intro, priority: .high)

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func pause() {
        guard phase == .running || phase == .autoPaused else { return }
        phase = .paused
        tracker.pause()
        speed = 0
        if musicOn { music.pause() }
        releaseAlertHold()
        commentator.speak("Run paused.", priority: .high)
    }

    func resume() {
        guard phase == .paused else { return }
        phase = .running
        tracker.resume()
        lastTick = Date()
        stillTime = 0
        if musicOn { music.resume() }
        commentator.speak("Back in the chase.", priority: .high)
    }

    /// How long a power-up lasts in this run, as the commentator says it.
    private var powerTime: String {
        engine.powerDuration >= 60 ? "one minute" : "\(Int(engine.powerDuration)) seconds"
    }

    /// Turns the mission's music on or off, now and for future runs.
    func toggleMusic() {
        musicOn.toggle()
        MusicBed.isEnabled = musicOn
        guard phase != .ready, phase != .finished else { return }
        if musicOn {
            commentator.sharesAudioWithMusic = true
            music.setDucked(commentator.isSpeaking)
            if phase != .paused { music.start() }
        } else {
            music.stop()
            alertHolding = false
            commentator.sharesAudioWithMusic = false
        }
    }

    // MARK: Alerts

    /// The warning sound for this moment, if the mission has one and it's due.
    /// Sprints always get theirs; the others (the horde alarm) at most once every 45 seconds, so a
    /// chaser that stays close doesn't keep cutting into the runner's music.
    private func alertSound(for kind: LineKind) -> AlertSound? {
        guard AlertSound.isEnabled, let sounds = mission.alerts[kind], !sounds.isEmpty else { return nil }
        if kind != .sprintStart {
            guard Date().timeIntervalSince(lastAlert) >= 45 else { return nil }
            lastAlert = Date()
        }
        return sounds.randomElement()
    }

    /// Plays an alert. If the runner is listening to their own music, it is paused
    /// first and stays paused until the danger (and the talking) is over.
    private func raiseAlert(_ sound: AlertSound) {
        if !musicOn {
            alertHolding = true
            alertHoldUntil = Date().addingTimeInterval(6)
            commentator.claimAudio()
        }
        alertPlayer.play(sound)
    }

    /// Hands the audio back once the sprint is over and the commentator is quiet.
    private func updateAlertHold() {
        guard alertHolding else { return }
        if engine.sprint != nil {
            alertHoldUntil = max(alertHoldUntil, Date().addingTimeInterval(2))
        }
        if Date() >= alertHoldUntil && !commentator.isSpeaking { releaseAlertHold() }
    }

    /// Now and then, with the chaser close behind and nobody talking, lets the
    /// runner hear it: louder the nearer it is, and off to one side.
    private func playCloseSoundIfDue() {
        guard AlertSound.isEnabled, engine.isWarmedUp, engine.sprint == nil, engine.gap < 45,
              engine.activePower != .freeze, !commentator.isSpeaking, Date() >= nextCloseSound,
              let sound = mission.closeSounds.randomElement() else { return }
        nextCloseSound = Date().addingTimeInterval(Double.random(in: 8...16))
        let closeness = Float(1 - max(0, engine.gap) / 45)
        alertPlayer.play(sound, volume: 0.4 + 0.45 * closeness, pan: Bool.random() ? -0.55 : 0.55, dropsBack: false)
        // With the runner's own music playing, let it come back up afterwards.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { [weak self] in
            self?.commentator.releaseAudioIfIdle()
        }
    }

    private func releaseAlertHold() {
        guard alertHolding else { return }
        alertHolding = false
        commentator.sharesAudioWithMusic = musicOn
    }

    /// How tense the music should be: calm with the chaser far back, flat out
    /// with it on your heels or during a sprint.
    private var musicIntensity: Float {
        if engine.sprint != nil { return 1 }
        let closeness = Float(1 - min(1, max(0, (engine.gap - 10) / 60)))
        return engine.activePower == .freeze ? min(closeness, 0.2) : closeness
    }

    /// Spends loot to slow or stop the chaser for a while.
    func use(_ power: PowerUp) {
        guard phase == .running else { return }
        // The day's free one goes first; after that it costs loot.
        let free = (freeCharges[power] ?? 0) > 0
        guard engine.buy(power, free: free) else { return }
        if free {
            _ = DailySupply.spend(power)
            freeCharges[power] = DailySupply.charges(power)
        }
        let paid: LineKind = power == .slow ? .powerSlow : .powerFreeze
        let gift: LineKind = power == .slow ? .powerSlowFree : .powerFreezeFree
        say(free && mission.lines[gift] != nil ? gift : paid, priority: .high)
    }

    /// Ends the run early. Very short runs aren't saved.
    func end() {
        guard phase != .finished else { return }
        let worthSaving = engine.distance >= 50
        if worthSaving {
            commentator.speak("Run ended. You covered \(Units.spokenDistance(engine.distance)).", priority: .high)
        } else {
            commentator.stop()
        }
        finish(completed: false, save: worthSaving)
    }

    // MARK: Loop

    private func tick() {
        let now = Date()
        let dt = min(now.timeIntervalSince(lastTick), 5)
        lastTick = now
        guard phase == .running || phase == .autoPaused else { return }

        tracker.demoSpeed = demoSpeed
        tracker.tick(dt: dt)
        speed = tracker.speed

        if !isDemo && handleAutoPause(dt: dt) { return }

        let events = engine.tick(dt: dt, speed: speed, distance: tracker.distance)
        for event in events {
            // Keep the air clear for the sprint itself: no small talk mid-sprint.
            if event.priority == .low && engine.sprint != nil { continue }
            say(event.kind, priority: event.priority, extra: event.values)
        }

        if engine.sprint == nil, obstacle != nil { obstacle = nil }
        updateAlertHold()
        playCloseSoundIfDue()
        if musicOn { music.intensity = musicIntensity }

        if engine.finished {
            finish(completed: true, save: true)
        } else if events.isEmpty, engine.sprint == nil, commentator.idleSeconds > (isDemo ? 22 : 45) {
            say(.ambient, priority: .low)
        }
    }

    /// Stops the clock (and the chaser) while the runner is standing still, at a
    /// crossing for example. Returns true while paused.
    private func handleAutoPause(dt: Double) -> Bool {
        if phase == .autoPaused {
            guard speed > 0.8 else { return true }
            phase = .running
            stillTime = 0
            commentator.speak("And you're moving again.", priority: .normal)
            return false
        }
        stillTime = speed < 0.3 ? stillTime + dt : 0
        if stillTime >= 6 && engine.isWarmedUp {
            phase = .autoPaused
            commentator.speak("Holding here. I'll pick it back up when you move.", priority: .normal)
            return true
        }
        return false
    }

    private func finish(completed: Bool, save: Bool) {
        timer?.invalidate()
        timer = nil
        tracker.stop()
        music.stop()
        alertPlayer.stop()
        alertHolding = false
        commentator.sharesAudioWithMusic = false
        phase = .finished
        guard save else { return }
        let result = RunRecord(
            date: Date(),
            missionID: mission.id,
            distance: engine.distance,
            duration: engine.elapsed,
            loot: engine.loot,
            caught: engine.caughtCount,
            sprintsWon: engine.sprintsWon,
            sprintsTotal: engine.sprintsTotal,
            completed: completed,
            isDemo: isDemo
        )
        record = result
        onFinish?(result)
    }

    // MARK: Commentary

    private func say(_ kind: LineKind, priority: SpeechPriority, extra: [String: String] = [:]) {
        let averageSpeed = engine.elapsed > 0 ? engine.distance / engine.elapsed : 0
        var values: [String: String] = [
            "goal": Units.spokenDistance(goal),
            "distance": Units.spokenDistance(engine.distance),
            "remaining": Units.spokenDistance(max(0, goal - engine.distance)),
            "pace": Units.spokenPace(speed: speed),
            "avgPace": Units.spokenPace(speed: averageSpeed),
            "loot": "\(engine.loot)",
            "gap": "\(max(1, Units.gap(engine.gap)))",
            "gapUnit": Units.gapWord,
            "multiplier": "\(engine.multiplier)",
            "slowCost": "\(PowerUp.slow.cost)",
            "freezeCost": "\(PowerUp.freeze.cost)",
            "powerTime": powerTime
        ]
        values.merge(extra) { _, new in new }
        if let sound = alertSound(for: kind) { raiseAlert(sound) }
        if kind == .sprintStart, let next = commentator.nextObstacle(for: mission) {
            obstacle = next
            commentator.speak(Commentator.fill(next.line, with: values), priority: priority, delivery: kind.delivery)
            return
        }
        commentator.speak(commentator.line(kind, mission: mission, values: values), priority: priority, delivery: kind.delivery)
    }
}
