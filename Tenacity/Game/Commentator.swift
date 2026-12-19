import AVFoundation
import Combine

enum SpeechPriority: Int, Comparable {
    case low, normal, high

    static func < (lhs: SpeechPriority, rhs: SpeechPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// The voice in the runner's ears. Speaks mission lines over whatever music is
/// playing (the music dips while it talks), and keeps working with the phone locked.
///
/// There are two ways a line gets performed:
/// - **AI voice** (when the runner has connected ElevenLabs and picked one): the
///   line is sent with an acting direction for the moment, and the returned audio
///   is played. Clips are cached, and common urgent lines are generated ahead of
///   time, so most calls are instant.
/// - **Built-in voice** (the default, and the fallback whenever the AI voice is
///   slow, offline or out of credits): the phone's own speech, performed sentence
///   by sentence with pitch, volume and pauses shaped by the mood.
final class Commentator: NSObject, ObservableObject, AVSpeechSynthesizerDelegate, AVAudioPlayerDelegate {
    /// The line being spoken, or the last one spoken. Shown on screen as a caption.
    @Published private(set) var caption = ""
    @Published private(set) var isSpeaking = false
    @Published var isMuted = false {
        didSet { if isMuted { stop() } }
    }

    /// What to do when the line being said is over.
    private var currentDone: (() -> Void)?

    private struct Line {
        let text: String
        let priority: SpeechPriority
        let delivery: Delivery
        /// A sound that belongs with the line (a siren before "Sprint!"). It is
        /// started just before the line and says how long it will be heard;
        /// the line waits that long.
        var cue: (() -> TimeInterval)? = nil
        /// Called when the line has been said to the end.
        var done: (() -> Void)? = nil
        /// When it was asked for, so a line that waited too long can be dropped.
        var asked = Date()

        /// A line that has waited this long is about a moment that has passed.
        var isStale: Bool {
            let waited = Date().timeIntervalSince(asked)
            switch delivery {
            case .countdown: return waited > 2
            // The story is never skipped, however long it waits its turn.
            case .story: return false
            // "It's right behind you" is only true for a moment.
            case .alarm: return waited > 8
            default: return waited > (priority == .high ? 14 : 8)
            }
        }
    }

    /// The quiet between one line and the next, so they don't run together.
    private static let breath: TimeInterval = 0.35

    /// How long to wait for an AI clip before saying the line in the built-in voice.
    private static let aiPatience: TimeInterval = 4

    /// Nothing is said over a sound effect. This is when the one playing ends.
    private var soundEnds = Date.distantPast
    /// True while a line is waiting for a sound to finish before it is said.
    private var holdingForSound = false
    /// Something more urgent arrived while a line waited for a sound.
    private var yieldAskedWhileHolding = false
    /// Fades out the sound effects, for a warning that can't wait for them.
    var hushSounds: (() -> Void)?

    private let synthesizer = AVSpeechSynthesizer()
    private var mission: Mission?
    private var timeOfDay = TimeOfDay.day
    private var lastObstacle: Obstacle?
    private var voice: AVSpeechSynthesisVoice?
    private var baseRate: Float = AVSpeechUtteranceDefaultSpeechRate
    private var basePitch: Float = 1
    private var energy: Float = 1
    private var pauseScale: Double = 1

    private var aiVoiceID: String?
    private var aiFailures = 0
    private var aiPausedUntil = Date.distantPast

    /// Lines waiting for the current one to finish. Important lines each keep
    /// their place; ordinary ones share a single slot, newest wins.
    private var waiting: [Line] = []
    private var currentPriority = SpeechPriority.low
    private var currentDelivery = Delivery.easy
    /// Identifies the line being performed, so late results for older lines are ignored.
    private var currentID: UUID?
    /// The built-in voice's sentences for the current line. They are spoken one
    /// at a time, so an urgent line can come in at the end of a sentence
    /// instead of chopping a word in half.
    private var currentParts: [AVSpeechUtterance] = []
    /// Which of those end a sentence (a sentence may be spoken in several clauses).
    private var sentenceEnds: Set<Int> = []
    /// Set when something urgent is waiting: stop at the end of this sentence.
    private var yieldAfterSentence = false
    /// The AI clip for the current line.
    private var player: AVAudioPlayer?
    private var awaitingAudio = false
    private var utterStarted = Date()
    private var lastIndex: [LineKind: Int] = [:]
    private var lastFinished = Date()

    /// Set while a sprint is on or the chaser is right behind: the story
    /// (including one that was interrupted) waits until it is over.
    var storyOnHold = false {
        didSet {
            guard oldValue, !storyOnHold, !isSpeaking, !waiting.isEmpty else { return }
            isSpeaking = true
            advance()
        }
    }

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    /// Seconds since the commentator last said anything.
    var idleSeconds: Double {
        isSpeaking ? 0 : Date().timeIntervalSince(lastFinished)
    }

    func configure(for mission: Mission, at time: TimeOfDay = SceneSetting.saved.timeOfDay) {
        self.mission = mission
        timeOfDay = time
        voice = VoiceCatalog.voice(for: mission)
        baseRate = mission.voiceRate
        basePitch = mission.voicePitch + VoiceCatalog.tone(for: mission).pitchOffset
        energy = mission.voiceEnergy
        pauseScale = mission.voicePause
        aiVoiceID = AIVoiceService.shared.isConnected ? VoiceCatalog.aiVoiceID(for: mission) : nil
        aiFailures = 0
        aiPausedUntil = .distantPast
        lastIndex = [:]
        log("voice: \(aiVoiceID.map { "AI \($0)" } ?? voice?.name ?? "none")")
        applyAudioMode()
    }

    /// True while the app's own music is playing under the commentary. The app
    /// then keeps the audio to itself for the whole run; otherwise it only dips
    /// the runner's own music while a line is spoken.
    var sharesAudioWithMusic = false {
        didSet {
            guard sharesAudioWithMusic != oldValue else { return }
            if isSpeaking && !sharesAudioWithMusic {
                // Switching mid-sentence would cut the line off; do it once it ends.
                audioModeIsStale = true
            } else {
                applyAudioMode()
                if !sharesAudioWithMusic { releaseAudioSoon() }
            }
        }
    }

    private var audioModeIsStale = false

    /// Takes the phone's audio for this app alone, right now. Any other app that
    /// is playing (the runner's own music) is paused by the system until
    /// `sharesAudioWithMusic` is switched back off.
    func claimAudio() {
        sharesAudioWithMusic = true
        try? AVAudioSession.sharedInstance().setActive(true)
        log("claimed audio: other apps pause")
    }

    private func applyAudioMode() {
        let session = AVAudioSession.sharedInstance()
        if sharesAudioWithMusic {
            try? session.setCategory(.playback, mode: .default, options: [])
        } else {
            try? session.setCategory(
                .playback,
                mode: .voicePrompt,
                options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers]
            )
        }
    }

    /// With an AI voice, generates every line that doesn't depend on live numbers
    /// (sprint calls, countdowns, "it's right behind you") before it is needed,
    /// most urgent first. `values` fills in what is already known, like the goal.
    func warmUp(values: [String: String]) {
        guard let mission = mission, let voiceID = aiVoiceID else { return }
        let urgentFirst: [LineKind] = [.sprintStart, .sprintCountdown, .sprintBehind, .sprintMid, .chaserCritical, .caught]
        let kinds = urgentFirst + LineKind.allCases.filter { !urgentFirst.contains($0) }
        var requests: [AISpeechRequest] = []
        for kind in kinds {
            for template in mission.lines(for: kind, at: timeOfDay) {
                let text = Self.fill(template, with: values)
                guard !text.contains("{") else { continue }
                requests.append(aiRequest(for: text, delivery: kind.delivery, voiceID: voiceID))
            }
        }
        log("warming up \(requests.count) AI lines")
        AIVoiceService.shared.prefetch(requests)
    }

    /// Picks one of the mission's lines for this moment (avoiding an immediate
    /// repeat) and fills in the live numbers.
    func line(_ kind: LineKind, mission: Mission, values: [String: String]) -> String {
        let options = mission.lines(for: kind, at: timeOfDay)
        guard !options.isEmpty else { return "" }
        var pool = Array(options.indices)
        if VoiceTakes.isEnabled {
            let recorded = pool.filter { VoiceTakes.has(Self.fill(options[$0], with: values), missionID: mission.id) }
            // With a couple of takes for this moment it is always the runner's
            // own voice; a single take shares the moment so it doesn't wear out.
            if recorded.count >= 2 || (recorded.count == 1 && Bool.random()) { pool = recorded }
        }
        var index = pool.randomElement() ?? 0
        if pool.count > 1, index == lastIndex[kind], let place = pool.firstIndex(of: index) {
            index = pool[(place + 1) % pool.count]
        }
        lastIndex[kind] = index
        return Self.fill(options[index], with: values)
    }

    /// Picks the next thing to sprint from, never the same one twice running.
    func nextObstacle(for mission: Mission) -> Obstacle? {
        var options = mission.obstacles
        if options.count > 1, let last = lastObstacle {
            options.removeAll { $0 == last }
        }
        lastObstacle = options.randomElement()
        return lastObstacle
    }

    static func fill(_ template: String, with values: [String: String]) -> String {
        var text = template
        for (key, value) in values {
            text = text.replacingOccurrences(of: "{\(key)}", with: value)
        }
        return text
    }

    /// A sound effect has started on its own (a growl close behind): the next
    /// line waits until it is over.
    func makeWay(for seconds: TimeInterval) {
        soundEnds = max(soundEnds, Date().addingTimeInterval(seconds))
    }

    /// - Parameter cue: a sound to play first. The line is said once it is over.
    /// - Parameter done: called once the line has been said to the end.
    func speak(_ text: String, priority: SpeechPriority = .normal, delivery: Delivery = .easy,
               cue: (() -> TimeInterval)? = nil, done: (() -> Void)? = nil) {
        guard !text.isEmpty else { return }
        if isMuted {
            // With the commentator off, the sound still says what's happening.
            let heard = cue?() ?? 0
            caption = text
            lastFinished = Date()
            if let done { DispatchQueue.main.asyncAfter(deadline: .now() + heard) { done() } }
            return
        }
        let line = Line(text: text, priority: priority, delivery: delivery, cue: cue, done: done)
        recoverIfStalled()
        guard isSpeaking else {
            perform(line)
            return
        }

        // A warning sweeps away the calm remarks waiting behind it: by the time
        // they'd be said, they would be about a moment that's gone.
        if delivery.pressure >= 2 { waiting.removeAll { $0.delivery == .tense || $0.delivery == .easy } }

        if delivery == .countdown {
            // A countdown can't wait: other sprint calls give way to it, and
            // whatever is being said stops at the end of its sentence.
            waiting.removeAll { $0.delivery == .alarm || $0.delivery == .urgent || $0.delivery == .countdown }
            log("next, after this sentence: \(text)")
            waiting.insert(line, at: 0)
            yieldSoon()
        } else if priority == .high && (currentPriority != .high || delivery.pressure > currentDelivery.pressure) {
            // Urgent calls go next, whatever is being said: a story, a score,
            // even another warning that matters less. Only the sentence being
            // spoken is allowed to finish.
            log("next, after this sentence: \(text)")
            if delivery == .alarm { waiting.removeAll { $0.delivery == .alarm } }
            let after = waiting.firstIndex { $0.priority != .high || $0.delivery.pressure < delivery.pressure } ?? waiting.count
            waiting.insert(line, at: after)
            yieldSoon()
        } else if priority != .low {
            // Hold one line to say next; small talk is simply dropped.
            if priority == .high {
                // Never drop an important line for another; just don't let a backlog build.
                if waiting.filter({ $0.priority == .high }).count >= 3 {
                    waiting.removeAll { $0.priority != .high && $0.delivery != .story }
                    if let oldest = waiting.firstIndex(where: { $0.delivery != .story }) { waiting.remove(at: oldest) }
                }
                // A newer shout of the same kind replaces one still waiting.
                if delivery == .alarm { waiting.removeAll { $0.delivery == .alarm } }
                // The most pressing line waiting is the next one said.
                let after = waiting.firstIndex { $0.priority != .high || $0.delivery.pressure < delivery.pressure } ?? waiting.count
                waiting.insert(line, at: after)
            } else {
                // One ordinary line waits at a time. The story is never the one dropped.
                waiting.removeAll { $0.priority != .high && $0.delivery != .story }
                waiting.append(line)
            }
            log("queued: \(text)")
        }
    }

    func stop() {
        waiting = []
        halt()
        isSpeaking = false
        lastFinished = Date()
        releaseAudioSoon()
    }

    // MARK: Performance

    private func perform(_ line: Line) {
        try? AVAudioSession.sharedInstance().setActive(true)
        let id = UUID()
        currentID = id
        currentPriority = line.priority
        currentDelivery = line.delivery
        utterStarted = Date()
        isSpeaking = true
        caption = line.text
        currentDone = line.done

        // Nothing is said over a sound effect. A warning cuts the sound short;
        // anything else waits for it to finish.
        var wait = soundEnds.timeIntervalSinceNow
        if wait > 0.05, line.delivery.pressure >= 2 {
            hushSounds?()
            wait = 0.3
            soundEnds = Date().addingTimeInterval(wait)
        }
        guard wait > 0.05 || line.cue != nil else {
            deliver(line, id: id)
            return
        }
        holdingForSound = true
        yieldAskedWhileHolding = false
        if wait > 0.05 { log("waiting \(String(format: "%.1f", wait)) s for a sound to finish") }
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0, wait)) { [weak self] in
            guard let self, self.currentID == id else { return }
            // The line's own sound (a siren, the horde alarm) is heard first.
            let lead = line.cue?() ?? 0
            if lead > 0 {
                self.soundEnds = Date().addingTimeInterval(lead)
                self.log("sound first, \(String(format: "%.1f", lead)) s")
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + lead) { [weak self] in
                guard let self, self.currentID == id else { return }
                self.holdingForSound = false
                self.utterStarted = Date()
                self.deliver(line, id: id)
            }
        }
    }

    /// Says the line, in the runner's own voice, an AI voice or the built-in one.
    private func deliver(_ line: Line, id: UUID) {
        log("speaking (\(line.delivery)): \(line.text)")

        // The runner's own recording of this line comes before any other voice.
        if let missionID = mission?.id, let take = VoiceTakes.take(for: line.text, missionID: missionID) {
            log("your own take")
            play(take, for: line)
            return
        }

        guard let voiceID = aiVoiceID, Date() >= aiPausedUntil else {
            speakBuiltIn(line)
            return
        }

        let service = AIVoiceService.shared
        let request = aiRequest(for: line.text, delivery: line.delivery, voiceID: voiceID)
        if let clip = service.cachedAudio(for: request) {
            play(clip, for: line)
            return
        }

        // Not generated yet: ask for it now, but don't keep the runner waiting long.
        awaitingAudio = true
        Task { [weak self] in
            let result: Result<Data, Error>
            do {
                result = .success(try await service.audio(for: request))
            } catch {
                result = .failure(error)
            }
            DispatchQueue.main.async {
                guard let self = self, self.currentID == id, self.awaitingAudio else { return }
                self.awaitingAudio = false
                switch result {
                case .success(let clip):
                    self.aiFailures = 0
                    self.play(clip, for: line)
                case .failure(let error):
                    self.noteAIFailure(error.localizedDescription)
                    self.speakBuiltIn(line)
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.aiPatience) { [weak self] in
            guard let self = self, self.currentID == id, self.awaitingAudio else { return }
            self.awaitingAudio = false
            self.noteAIFailure("too slow")
            self.speakBuiltIn(line)
        }
    }

    // MARK: AI voice

    /// The line plus an acting direction for the moment, and voice settings that
    /// loosen up for big moments and steady for calm ones.
    private func aiRequest(for text: String, delivery: Delivery, voiceID: String) -> AISpeechRequest {
        let direction = mission?.aiDirection[delivery]
            ?? (delivery == .alarm ? mission?.aiDirection[.urgent] : nil) ?? ""
        let mood = delivery.aiStyle
        let reserve = Double(1 - min(1, max(0, energy)))
        return AISpeechRequest(
            text: direction.isEmpty ? text : "\(direction) \(text)",
            voiceID: voiceID,
            stability: ((mood.stability + reserve * 0.3) * 100).rounded() / 100,
            style: (mood.style * Double(energy) * 100).rounded() / 100,
            speed: mood.speed
        )
    }

    private func play(_ clip: Data, for line: Line) {
        do {
            let newPlayer = try AVAudioPlayer(data: clip)
            newPlayer.delegate = self
            newPlayer.volume = line.delivery.style.volume
            player = newPlayer
            if !newPlayer.play() {
                player = nil
                speakBuiltIn(line)
            }
        } catch {
            speakBuiltIn(line)
        }
    }

    /// After two failures in a row, stop trying for a minute so a dead connection
    /// doesn't delay every line.
    private func noteAIFailure(_ reason: String) {
        aiFailures += 1
        log("AI voice unavailable (\(reason)); using the built-in voice for this line")
        if aiFailures >= 2 {
            aiFailures = 0
            aiPausedUntil = Date().addingTimeInterval(60)
        }
    }

    // MARK: Built-in voice

    private func speakBuiltIn(_ line: Line) {
        let parts = utterances(for: line.text, delivery: line.delivery)
        currentParts = parts.map(\.utterance)
        sentenceEnds = Set(parts.indices.filter { parts[$0].endsSentence })
        // If something urgent came in while this line waited for a sound, it
        // gives way after its first sentence.
        yieldAfterSentence = yieldAskedWhileHolding
        yieldAskedWhileHolding = false
        if parts.isEmpty { advance() } else { speakSentence(from: 0) }
    }

    /// Hands the built-in voice one whole sentence (every clause of it), so
    /// there is no gap inside a sentence. The next sentence waits its turn, so
    /// an urgent line can still come in between two sentences.
    private func speakSentence(from index: Int) {
        var at = index
        while at < currentParts.count {
            synthesizer.speak(currentParts[at])
            if sentenceEnds.contains(at) { break }
            at += 1
        }
    }

    /// Makes room for an urgent line without cutting a word off: the built-in
    /// voice stops at the end of its sentence, and an AI clip is faded out.
    private func yieldSoon() {
        if holdingForSound {
            yieldAskedWhileHolding = true
        } else if awaitingAudio {
            halt()
            advance()
        } else if let player, player.isPlaying {
            if player.duration - player.currentTime > 1.5 {
                player.setVolume(0, fadeDuration: 0.35)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                    guard let self, self.player === player else { return }
                    player.stop()
                    self.advance()
                }
            }
        } else {
            yieldAfterSentence = true
        }
    }

    /// One utterance per clause, each with its own pitch, volume and pause, so
    /// the voice rises and falls the way a person's does.
    ///
    /// Speed barely changes with the mood: a line the runner can't follow isn't
    /// urgent, it's noise. Urgency comes from the shape of the line: orders
    /// ("Run!") jump out high and loud, a repeated order climbs each time, the
    /// explanation between them drops, and the last word is the peak.
    private func utterances(for text: String, delivery: Delivery) -> [(utterance: AVSpeechUtterance, endsSentence: Bool)] {
        let sentences = Self.sentences(in: text)
        let mood = delivery.style
        let pressing = delivery == .urgent || delivery == .alarm
        // Danger overrides a character's reserve: even the deadpan ones crack.
        let energy = delivery == .alarm ? max(self.energy, 0.95) : (delivery == .urgent ? max(self.energy, 0.8) : self.energy)
        var result: [(utterance: AVSpeechUtterance, endsSentence: Bool)] = []
        var repeats = 0
        var previousPause: Double = 0

        for (index, sentence) in sentences.enumerated() {
            // How far into the line we are, capped so long lines don't run away.
            let build = Float(min(index, 3))
            let last = index == sentences.count - 1
            let words = sentence.split(separator: " ").count
            // An order: "Run!", "Pick it up now!"
            let short = words <= (pressing ? 4 : 3)
            var rate = baseRate + mood.rate
            var pitch = basePitch + mood.pitch * energy
            var volume = mood.volume
            var pause = mood.pause * (pressing || delivery == .countdown ? min(pauseScale, 1) : pauseScale)

            // The same order again ("Run! Run!", "Go! Go! Go!") steps up each time.
            let sameAsBefore = index > 0 && sentence.lowercased() == sentences[index - 1].lowercased()
            repeats = sameAsBefore ? repeats + 1 : 0

            switch delivery {
            case .alarm, .urgent:
                let punch: Float = delivery == .alarm ? 0.22 : 0.16
                pitch += 0.04 * energy * build
                if short {
                    // Orders jump out of the line, tight against each other.
                    pitch += (punch + 0.07 * Float(min(repeats, 2))) * energy
                    pause *= 0.6
                    if last {
                        // The last order is the peak, and it is held, not rushed.
                        pitch += 0.07 * energy
                        rate -= 0.02
                    }
                } else if words >= 6 {
                    // What's happening is said lower and a shade quieter, so the
                    // order after it lands; a beat first to set it up.
                    pitch -= 0.08 * energy
                    volume = min(volume, 0.93)
                    rate -= 0.008
                    if !last { pause += 0.1 }
                } else if sentence.hasSuffix("!") {
                    pitch += 0.04 * energy
                }
            case .hype:
                // Builds through the line, bouncing a little as it goes.
                pitch += 0.05 * energy * build + [0.03, -0.03, 0.04, -0.02][index % 4] * energy
                if sentence.hasSuffix("!") { pitch += (short ? 0.14 : 0.08) * energy }
                if short { pause *= 0.6 }
            case .countdown:
                // One clean beat per number, climbing.
                pitch += 0.05 * energy * build
            case .tense:
                // Starts level and sinks: bad news lands low, with room after it.
                pitch += (index == 0 ? 0.05 : -0.02 * build) * max(energy, 0.5)
                if last && sentences.count > 1 {
                    pitch -= 0.03
                    rate -= 0.012
                }
                if short { pause = pause * 1.4 }
                volume = min(1, volume + (index == 0 ? 0.04 : 0))
            case .story, .easy:
                // People don't talk on one note: start a touch high, wander
                // from sentence to sentence, and settle at the end.
                let swing = max(energy, 0.6)
                let wander: Float = [0.07, -0.04, 0.05, -0.07, 0.03][index % 5]
                pitch += (last && sentences.count > 1 ? -0.07 : wander) * swing
                volume = max(0.7, min(1, volume + [0.03, -0.03, 0.02, -0.05, 0][index % 5]))
                if last && sentences.count > 1 { rate -= 0.01 }
                if sentence.hasSuffix("!") {
                    pitch += (short ? 0.14 : 0.08) * swing
                } else if short {
                    // Short flat statements land harder slower, lower, with a beat after.
                    rate -= 0.02
                    pitch -= 0.05
                    pause = pause * 1.5
                }
            }
            // Longer sentences are taken a shade quicker, short ones given room.
            rate += words >= 14 && !pressing ? 0.008 : (words <= 5 ? -0.006 : 0)
            // A little natural drift so a repeated line never sounds identical.
            pitch += Float.random(in: -0.02...0.02)
            rate += Float.random(in: -0.005...0.005)

            // Within a sentence, the voice lifts towards each comma and comes
            // down at the full stop (or up, for a question).
            let clauses = delivery == .countdown ? [sentence] : Self.clauses(in: sentence)
            for (place, clause) in clauses.enumerated() {
                let final = place == clauses.count - 1
                var bend: Float = 0
                if clauses.count > 1 {
                    bend = final ? -0.05 : (place % 2 == 0 ? 0.06 : 0.02)
                }
                if final && sentence.hasSuffix("?") { bend += 0.12 }
                let utterance = AVSpeechUtterance(string: clause)
                utterance.voice = voice
                // 0.5 is the system's normal speaking speed; never go meaningfully past it.
                utterance.rate = min(0.51, max(0.4, rate))
                utterance.pitchMultiplier = min(1.95, max(0.5, pitch + bend * max(energy, 0.6)))
                utterance.volume = volume
                // Each sentence carries its own lead-in pause, since they are sent one by one.
                utterance.preUtteranceDelay = place == 0 && index > 0 ? previousPause : 0
                result.append((utterance, final))
            }
            previousPause = last ? 0 : pause
        }
        // Keep the whole line inside the voice's range without flattening its
        // shape: if the top would hit the ceiling, squeeze the line to fit under it.
        let floor = max(0.6, basePitch - 0.22), ceiling: Float = 1.72
        let pitches = result.map(\.utterance.pitchMultiplier)
        if let top = pitches.max(), let bottom = pitches.min(), top > bottom {
            let middle = basePitch + mood.pitch * energy
            for part in result {
                var value = part.utterance.pitchMultiplier
                if top > ceiling, value > middle { value = middle + (value - middle) * (ceiling - middle) / (top - middle) }
                if bottom < floor, value < middle { value = middle - (middle - value) * (middle - floor) / (middle - bottom) }
                part.utterance.pitchMultiplier = value
            }
        }
        if isLogging {
            let shape = result.map { String(format: "%.2f", $0.utterance.pitchMultiplier) + ($0.endsSentence ? "" : "~") }
            log("voice shape (\(delivery)): \(shape.joined(separator: " "))")
        }
        return result
    }

    /// Splits a long sentence where a speaker would take a half-breath: at a
    /// comma, semicolon or colon with a real clause on either side.
    private static func clauses(in sentence: String) -> [String] {
        guard sentence.split(separator: " ").count >= 10 else { return [sentence] }
        var pieces: [String] = []
        var current = ""
        let characters = Array(sentence)
        for (index, character) in characters.enumerated() {
            current.append(character)
            guard ",;:".contains(character), index + 1 < characters.count, characters[index + 1] == " " else { continue }
            pieces.append(current.trimmingCharacters(in: .whitespaces))
            current = ""
        }
        let rest = current.trimmingCharacters(in: .whitespaces)
        if !rest.isEmpty { pieces.append(rest) }
        // Too short to stand alone ("Now, ...", "..., sweetheart"): keep it with its neighbour.
        var merged: [String] = []
        for piece in pieces {
            if let previous = merged.last, previous.split(separator: " ").count < 4 {
                merged[merged.count - 1] = previous + " " + piece
            } else {
                merged.append(piece)
            }
        }
        if merged.count > 1, let tail = merged.last, tail.split(separator: " ").count < 4 {
            merged.removeLast()
            merged[merged.count - 1] += " " + tail
        }
        // No more than four bends in a sentence: fold any extra into the last.
        if merged.count > 4 {
            merged = Array(merged.prefix(3)) + [merged[3...].joined(separator: " ")]
        }
        return merged
    }

    /// Splits at sentence ends, leaving decimals like "2.5" alone.
    private static func sentences(in text: String) -> [String] {
        var result: [String] = []
        var current = ""
        let characters = Array(text)
        for (index, character) in characters.enumerated() {
            current.append(character)
            guard ".!?".contains(character) else { continue }
            let atEnd = index == characters.count - 1
            if atEnd || characters[index + 1].isWhitespace {
                let trimmed = current.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { result.append(trimmed) }
                current = ""
            }
        }
        let rest = current.trimmingCharacters(in: .whitespaces)
        if !rest.isEmpty { result.append(rest) }
        return result
    }

    // MARK: Queue

    /// Silences whatever is playing or loading, without touching the queue.
    private func halt() {
        currentID = nil
        currentDone = nil
        holdingForSound = false
        awaitingAudio = false
        player?.stop()
        player = nil
        currentParts = []
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    /// The current line is over: say the waiting one, or go quiet.
    private func advance() {
        holdingForSound = false
        log("line over")
        let done = currentDone
        currentDone = nil
        done?()
        currentParts = []
        player = nil
        yieldAfterSentence = false
        // Anything that waited too long is about a moment that's gone.
        waiting.removeAll { $0.isStale }
        // Important lines go first, in the order they came. The story sits out
        // while it is on hold.
        let ready = waiting.indices.filter { !(storyOnHold && waiting[$0].delivery == .story) }
        if let index = ready.first(where: { waiting[$0].priority == .high }) ?? ready.first {
            let next = waiting.remove(at: index)
            let id = UUID()
            currentID = id
            utterStarted = Date()
            // A breath between lines; next to none when the next one is a warning.
            let pause = next.delivery.pressure > 0 ? 0.08 : (next.priority == .high ? Self.breath * 0.5 : Self.breath)
            DispatchQueue.main.asyncAfter(deadline: .now() + pause) { [weak self] in
                guard let self, self.currentID == id, self.isSpeaking else { return }
                self.perform(next)
            }
            return
        }
        currentID = nil
        isSpeaking = false
        lastFinished = Date()
        if audioModeIsStale {
            audioModeIsStale = false
            applyAudioMode()
        }
        releaseAudioSoon()
    }

    /// Called when the built-in voice finishes or cancels a sentence. Only sentences
    /// of the current line count; late callbacks for older lines are ignored.
    private func partEnded(_ utterance: AVSpeechUtterance, cancelled: Bool) {
        guard let index = currentParts.firstIndex(where: { $0 === utterance }) else { return }
        if cancelled {
            // Everything queued with it is cancelled too; move on once.
            currentParts = []
            advance()
            return
        }
        // Mid-sentence: the next clause is already on its way.
        guard sentenceEnds.contains(index) || index == currentParts.count - 1 else { return }
        if yieldAfterSentence || index == currentParts.count - 1 {
            if yieldAfterSentence, index < currentParts.count - 1, currentDelivery == .story {
                // The story made way for something urgent. It picks up where it
                // left off afterwards, so no part of the plot is lost.
                let rest = currentParts[(index + 1)...].map(\.speechString).joined(separator: " ")
                // A scrap ("Move!") isn't worth coming back for.
                if rest.split(separator: " ").count >= 4 {
                    let after = waiting.firstIndex { $0.priority != .high } ?? waiting.count
                    waiting.insert(Line(text: rest, priority: .high, delivery: .story), at: after)
                    log("story continues after: \(rest)")
                }
            }
            advance()
        } else {
            speakSentence(from: index + 1)
        }
    }

    /// Safety net: if playback went quiet without telling us, move on rather than
    /// leaving every later line waiting behind it.
    private func recoverIfStalled() {
        guard isSpeaking, !awaitingAudio, !holdingForSound, !synthesizer.isSpeaking, player?.isPlaying != true,
              Date().timeIntervalSince(utterStarted) > 3 else { return }
        log("recovered from a stalled line")
        advance()
    }

    /// Hands the audio back so the runner's music returns to full volume.
    /// Hands the audio back to other apps if nothing is being said. Call after
    /// playing a sound effect outside of a spoken line.
    func releaseAudioIfIdle() {
        releaseAudioSoon()
    }

    private func releaseAudioSoon() {
        // The music needs the audio for the whole run.
        guard !sharesAudioWithMusic else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self, !self.isSpeaking, !self.sharesAudioWithMusic else { return }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            self.log("released audio: other apps resume")
        }
    }

    private var isLogging: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    private func log(_ message: String) {
        #if DEBUG
        print("[Commentator] \(String(format: "%.1f", ProcessInfo.processInfo.systemUptime)) \(message)")
        #endif
    }

    // MARK: AVSpeechSynthesizerDelegate

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in self?.partEnded(utterance, cancelled: false) }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in self?.partEnded(utterance, cancelled: true) }
    }

    // MARK: AVAudioPlayerDelegate

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, player === self.player else { return }
            self.advance()
        }
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, player === self.player else { return }
            self.advance()
        }
    }
}
