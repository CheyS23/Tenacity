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
    /// The second sound of a sprint warning (the zombies after the siren),
    /// waiting for the first to finish.
    private var onsetDue: DispatchWorkItem?
    /// An obstacle's own sound, waiting for the commentator to finish the sprint call.
    private var obstacleSoundDue: AlertSound?

    private lazy var music = MusicBed(missionID: mission.id)
    private var speaking: AnyCancellable?

    private var timer: Timer?
    private var lastTick = Date()
    private var stillTime: Double = 0

    /// The loop planned on the map for this run, if there is one.
    let route: RoutePlan?
    /// The weather where the runner is, if it was looked up.
    let weather: LocalWeather?
    /// The stretch of the route the runner is on now.
    @Published private(set) var stretch: RouteStretch?
    private var lastClimb: UUID?

    init(mission: Mission, goal: Double, isDemo: Bool, route: RoutePlan? = nil, weather: LocalWeather? = nil) {
        self.mission = mission
        self.goal = goal
        self.isDemo = isDemo
        self.route = route
        self.weather = weather
        engine = GameEngine(goal: goal, lively: isDemo, powerDuration: Premium.powerDuration)
        if let weather {
            engine.sprintSpacing = weather.sprintSpacing
            engine.delayFirstSprint(by: isDemo ? weather.warmUp / 3 : weather.warmUp)
        }
        stretch = route?.stretch(at: 0)
    }

    deinit {
        timer?.invalidate()
    }

    // MARK: Controls

    func start() {
        guard phase == .ready else { return }
        commentator.sharesAudioWithMusic = musicOn
        commentator.configure(for: mission, at: timeOfDay)
        // Pull the music back the moment the commentator opens their mouth.
        speaking = commentator.$isSpeaking.sink { [weak self] isSpeaking in
            guard let self = self, self.musicOn else { return }
            self.music.setDucked(isSpeaking)
        }
        commentator.hushSounds = { [weak self] in
            self?.onsetDue?.cancel()
            self?.alertPlayer.hush()
        }
        if musicOn { music.start() }
        prepareSounds()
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
        // The real place: what the route is like and what the weather is doing.
        let place = [route?.spoken, weather.map { mission.weatherLine($0.kind) }].compactMap { $0 }.joined(separator: " ")
        if !place.isEmpty { commentator.speak(place, priority: .high, delivery: .story) }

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

    /// Story beats that came up during a sprint or with the chaser right
    /// behind, waiting for the danger to pass.
    private var heldStory: [(LineKind, SpeechPriority)] = []
    private var heldSince = Date.distantPast
    private var dangerSince: Date?

    /// True while the chaser is close enough that nothing else matters.
    private var inDanger: Bool {
        engine.isWarmedUp && engine.gap < 25 && engine.activePower != .freeze
    }

    // MARK: The planned route

    /// Keeps track of which stretch of the planned route the runner is on. On
    /// a climb no sprint is called, and the commentator says so once.
    private func followRoute() {
        guard let route, let now = route.stretch(at: tracker.distance) else { return }
        if stretch?.id != now.id { stretch = now }
        engine.holdSprints = now.effort == .jog
        guard now.effort == .jog, lastClimb != now.id, engine.sprint == nil, !inDanger, !commentator.isSpeaking else { return }
        lastClimb = now.id
        if let line = mission.climbLines.randomElement() { commentator.speak(line, delivery: .tense) }
    }

    // MARK: Obstacles

    /// Makes this run's sound effects before they're needed.
    private func prepareSounds() {
        var sounds = mission.closeSounds + mission.sprintOnset + mission.alerts.values.flatMap { $0 }
        if Obstacle.soundsEnabled { sounds += mission.obstacles.compactMap(\.sound) }
        var seen = Set<AlertSound>()
        alertPlayer.prepare(sounds.filter { seen.insert($0).inserted })
    }

    /// The sound of whatever set off the sprint (a car alarm, a stampede),
    /// when the mission's warning went first. It is heard once the commentator
    /// has made the call, in the quiet before the countdown.
    private func playObstacleSoundIfDue() {
        guard let sound = obstacleSoundDue else { return }
        guard phase == .running, let sprint = engine.sprint, !sprint.started || sprint.remaining > 9 else {
            obstacleSoundDue = nil
            return
        }
        guard sprint.started, !commentator.isSpeaking else { return }
        obstacleSoundDue = nil
        commentator.makeWay(for: raiseAlert(sound, volume: 0.75, limit: 3.5))
    }

    // MARK: Alerts

    /// The warning sound for this moment, if the mission has one and it's due.
    /// Most always get theirs. The alarm for a chaser that is right behind
    /// sounds at most once every 45 seconds, so one that stays close doesn't
    /// keep cutting into the runner's music.
    private func alertSound(for kind: LineKind) -> AlertSound? {
        guard AlertSound.isEnabled, let sounds = mission.alerts[kind], !sounds.isEmpty else { return nil }
        if kind == .chaserCritical {
            // With the runner's own music playing, don't keep cutting into it.
            guard Date().timeIntervalSince(lastAlert) >= (musicOn ? 25 : 45) else { return nil }
            lastAlert = Date()
        }
        return sounds.randomElement()
    }

    /// True when a sprint's obstacle brings its own sound and the mission's
    /// warning should sit this one out, so sprints don't all start the same way.
    /// A mission whose warning is followed by the chaser's own sounds always
    /// gets both.
    private func obstacleSpeaksForItself(_ obstacle: Obstacle?) -> Bool {
        guard mission.sprintOnset.isEmpty, Obstacle.soundsEnabled, obstacle?.sound != nil else { return false }
        return Bool.random()
    }

    /// How long a sound is given at the start of a sprint. An air-raid siren
    /// needs one whole rise and fall, four seconds; the zombies are heard for
    /// a full three.
    private func sprintSoundLimit(_ sound: AlertSound) -> TimeInterval {
        sound == .siren ? 4 : (sound == .zombieMoan || sound == .zombieCall) ? 3.2 : 2.6
    }

    /// The sounds that open a sprint, one after the other, before the call:
    /// the warning (a siren), then the chaser itself (the zombies). Returns how
    /// long they take in all, so the commentator waits for both.
    private func sprintCue(first: AlertSound?, firstVolume: Float, onset: AlertSound?) -> (() -> TimeInterval)? {
        guard first != nil || onset != nil else { return nil }
        return { [weak self] in
            guard let self else { return 0 }
            var total: TimeInterval = 0
            if let first { total = self.raiseAlert(first, volume: firstVolume, limit: self.sprintSoundLimit(first)) }
            guard let onset else { return total }
            let length = self.sprintSoundLimit(onset)
            let play = DispatchWorkItem { [weak self] in
                guard let self, self.phase == .running, self.engine.sprint != nil else { return }
                self.raiseAlert(onset, volume: 0.75, limit: length)
            }
            self.onsetDue?.cancel()
            self.onsetDue = play
            DispatchQueue.main.asyncAfter(deadline: .now() + total, execute: play)
            return total + length
        }
    }

    /// Plays an alert. If the runner is listening to their own music, it is paused
    /// first and stays paused until the danger (and the talking) is over.
    /// Returns how many seconds the sound will be heard.
    @discardableResult
    private func raiseAlert(_ sound: AlertSound, volume: Float = 0.6, limit: TimeInterval? = nil) -> TimeInterval {
        if !musicOn {
            alertHolding = true
            alertHoldUntil = Date().addingTimeInterval(6)
            commentator.claimAudio()
        }
        return alertPlayer.play(sound, volume: volume, limit: limit)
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
        // Heard more often the nearer it gets.
        nextCloseSound = Date().addingTimeInterval(engine.gap < 15 ? Double.random(in: 4...8) : Double.random(in: 8...16))
        let closeness = Float(1 - max(0, engine.gap) / 45)
        let heard = alertPlayer.play(sound, volume: 0.4 + 0.45 * closeness, pan: Bool.random() ? -0.55 : 0.55, limit: 4)
        // The commentator lets it be heard: only a warning cuts in on it.
        commentator.makeWay(for: heard)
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

        followRoute()
        let events = engine.tick(dt: dt, speed: speed, distance: tracker.distance)
        for event in events {
            // Keep the air clear for the sprint itself: no small talk mid-sprint.
            if event.priority == .low && engine.sprint != nil { continue }
            say(event.kind, priority: event.priority, extra: event.values)
        }

        if engine.sprint == nil, obstacle != nil { obstacle = nil }
        // No storytelling during a sprint, or (for a while) with the chaser this close.
        dangerSince = inDanger ? (dangerSince ?? Date()) : nil
        commentator.storyOnHold = engine.sprint != nil || dangerSince.map { Date().timeIntervalSince($0) < 40 } == true
        // The story comes back once the danger has passed (or, if the chaser
        // just won't be shaken, after a while anyway).
        if engine.sprint == nil, !heldStory.isEmpty, !inDanger || Date().timeIntervalSince(heldSince) > 40 {
            let held = heldStory
            heldStory = []
            held.forEach { say($0.0, priority: $0.1, released: true) }
        }
        updateAlertHold()
        playCloseSoundIfDue()
        playObstacleSoundIfDue()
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
        onsetDue?.cancel()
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

    private func say(_ kind: LineKind, priority: SpeechPriority, extra: [String: String] = [:], released: Bool = false) {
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
        // The story waits for a sprint to finish rather than compete with it,
        // and nobody tells a story with the chaser at the runner's heels.
        if (kind.waitsForSprint && engine.sprint != nil) || (kind.delivery == .story && kind != .intro && inDanger && !released) {
            if heldStory.isEmpty { heldSince = Date() }
            heldStory.append((kind, priority))
            return
        }
        // A sprint has its own calls; the chaser's wait until it is over, and
        // the score and the small talk are dropped, so the halfway call and
        // the countdown come exactly when they should.
        if engine.sprint != nil, [.chaserNear, .chaserClose, .chaserCritical, .pullAway, .powerEnd].contains(kind) || kind.isChatter { return }
        // With the chaser this close, the score and the small talk can wait.
        // So can the debrief of a lost sprint: the warning says it all.
        if kind.isChatter || kind == .sprintFail, inDanger { return }
        // The last seconds of a sprint belong to the countdown: nothing else is
        // started that could push it late, apart from a power-up the runner just used.
        if let sprint = engine.sprint, sprint.remaining <= 8.5, kind != .sprintCountdown, !kind.isPowerUp {
            return
        }
        if kind == .sprintStart, let next = commentator.nextObstacle(for: mission) {
            obstacle = next
            let warning = obstacleSpeaksForItself(next) ? nil : alertSound(for: kind)
            let own = Obstacle.soundsEnabled ? next.sound : nil
            // After the warning comes the chaser itself: the obstacle's own
            // sound if it is one of those (a fast one, the subway swarm), or
            // any of them. Then the call.
            var onset: AlertSound?
            if warning != nil, !mission.sprintOnset.isEmpty {
                onset = own.flatMap { mission.sprintOnset.contains($0) ? $0 : nil } ?? mission.sprintOnset.randomElement()
            }
            // Any other sound the obstacle has (a car alarm) is heard after the call.
            obstacleSoundDue = warning != nil && own != onset ? own : nil
            let first = warning ?? own
            // The clock starts when the call has been said, so the "20 seconds"
            // in it and the countdown at the end agree.
            commentator.speak(Commentator.fill(next.line, with: values), priority: priority, delivery: kind.delivery,
                              cue: sprintCue(first: first, firstVolume: warning != nil ? 0.6 : 0.75, onset: onset),
                              done: { [weak self] in self?.engine.startSprintClock() })
            return
        }
        let text = commentator.line(kind, mission: mission, values: values)
        if kind == .intro {
            // The opening is two things: the danger, said as a warning, and
            // then the job, told as the start of the story.
            let (danger, job) = Self.opening(of: text)
            commentator.speak(danger, priority: priority, delivery: job.isEmpty ? kind.delivery : .urgent)
            if !job.isEmpty { commentator.speak(job, priority: priority, delivery: kind.delivery) }
            return
        }
        commentator.speak(text, priority: priority, delivery: kind.delivery,
                          cue: soundCue(alertSound(for: kind), volume: 0.6, limit: kind == .chaserNear ? 4 : 3))
    }

    /// Wraps a warning sound so the commentator can play it right before the
    /// line it belongs to, and wait for it.
    private func soundCue(_ sound: AlertSound?, volume: Float, limit: TimeInterval) -> (() -> TimeInterval)? {
        guard let sound else { return nil }
        return { [weak self] in self?.raiseAlert(sound, volume: volume, limit: limit) ?? 0 }
    }

    /// Splits an opening line after the sentence that names the danger: the
    /// first sentence of five words or more ("Warning." alone doesn't count).
    static func opening(of text: String) -> (danger: String, job: String) {
        var start = text.startIndex
        while let stop = text[start...].firstIndex(where: { ".!?".contains($0) }) {
            let next = text.index(after: stop)
            if text[start...stop].split(separator: " ").count >= 5 {
                let job = text[next...].trimmingCharacters(in: .whitespaces)
                return (String(text[..<next]), job)
            }
            start = next
        }
        return (text, "")
    }
}
