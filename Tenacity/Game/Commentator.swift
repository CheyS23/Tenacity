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

    private struct Line {
        let text: String
        let priority: SpeechPriority
        let delivery: Delivery
        /// When it was asked for, so a line that waited too long can be dropped.
        var asked = Date()

        /// A line that has waited this long is about a moment that has passed.
        var isStale: Bool {
            let waited = Date().timeIntervalSince(asked)
            switch delivery {
            case .countdown: return waited > 2
            // The story is never skipped, however long it waits its turn.
            case .story: return false
            default: return waited > (priority == .high ? 14 : 8)
            }
        }
    }

    /// The quiet between one line and the next, so they don't run together.
    private static let breath: TimeInterval = 0.35

    /// How long to wait for an AI clip before saying the line in the built-in voice.
    private static let aiPatience: TimeInterval = 4

    private let synthesizer = AVSpeechSynthesizer()
    private var mission: Mission?
    private var timeOfDay = TimeOfDay.day
    private var terrain = Terrain.standard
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
    /// Set when something urgent is waiting: stop at the end of this sentence.
    private var yieldAfterSentence = false
    /// The AI clip for the current line.
    private var player: AVAudioPlayer?
    private var awaitingAudio = false
    private var utterStarted = Date()
    private var lastIndex: [LineKind: Int] = [:]
    private var lastFinished = Date()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    /// Seconds since the commentator last said anything.
    var idleSeconds: Double {
        isSpeaking ? 0 : Date().timeIntervalSince(lastFinished)
    }

    func configure(for mission: Mission, at time: TimeOfDay = SceneSetting.saved.timeOfDay, terrain: Terrain = Terrain.saved) {
        self.mission = mission
        timeOfDay = time
        self.terrain = terrain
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
            for template in mission.lines(for: kind, at: timeOfDay, terrain: terrain) {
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
        let options = mission.lines(for: kind, at: timeOfDay, terrain: terrain)
        guard !options.isEmpty else { return "" }
        var index = Int.random(in: 0..<options.count)
        if options.count > 1, index == lastIndex[kind] {
            index = (index + 1) % options.count
        }
        lastIndex[kind] = index
        return Self.fill(options[index], with: values)
    }

    /// Picks the next thing to sprint from on this terrain, never the same one twice running.
    func nextObstacle(for mission: Mission) -> Obstacle? {
        var options = mission.obstacles(on: terrain)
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

    func speak(_ text: String, priority: SpeechPriority = .normal, delivery: Delivery = .easy) {
        guard !text.isEmpty else { return }
        if isMuted {
            caption = text
            lastFinished = Date()
            return
        }
        let line = Line(text: text, priority: priority, delivery: delivery)
        recoverIfStalled()
        guard isSpeaking else {
            perform(line)
            return
        }

        if delivery == .countdown {
            // A countdown can't wait: other sprint calls give way to it, and
            // whatever is being said stops at the end of its sentence.
            waiting.removeAll { $0.delivery == .alarm || $0.delivery == .urgent || $0.delivery == .countdown }
            log("next, after this sentence: \(text)")
            waiting.insert(line, at: 0)
            yieldSoon()
        } else if priority == .high && currentPriority != .high {
            // Urgent calls go next, but the sentence being spoken is allowed to finish.
            log("next, after this sentence: \(text)")
            let after = waiting.firstIndex { $0.priority != .high } ?? waiting.count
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
                waiting.append(line)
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
        log("speaking (\(line.delivery)): \(line.text)")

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
        // Each sentence carries its own lead-in pause, since they are sent one by one.
        for index in parts.indices.dropFirst() {
            parts[index].preUtteranceDelay = parts[index - 1].postUtteranceDelay
        }
        parts.forEach { $0.postUtteranceDelay = 0 }
        currentParts = parts
        yieldAfterSentence = false
        if let first = parts.first { synthesizer.speak(first) } else { advance() }
    }

    /// Makes room for an urgent line without cutting a word off: the built-in
    /// voice stops at the end of its sentence, and an AI clip is faded out.
    private func yieldSoon() {
        if awaitingAudio {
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

    /// One utterance per sentence, each with its own pitch and pause.
    ///
    /// Speed barely changes with the mood: a line the runner can't follow isn't
    /// urgent, it's noise. Urgency comes from pitch climbing through the line,
    /// tight gaps between sentences, volume, and the words themselves.
    private func utterances(for text: String, delivery: Delivery) -> [AVSpeechUtterance] {
        let sentences = Self.sentences(in: text)
        let mood = delivery.style
        let pressing = delivery == .urgent || delivery == .alarm || delivery == .countdown
        // Danger overrides a character's reserve: even the deadpan ones crack.
        let energy = delivery == .alarm ? max(self.energy, 0.85) : (delivery == .urgent ? max(self.energy, 0.6) : self.energy)
        return sentences.enumerated().map { index, sentence in
            // How far into the line we are, capped so long lines don't run away.
            let build = Float(min(index, 4))
            var rate = baseRate + mood.rate
            var pitch = basePitch + mood.pitch * energy
            var pause = mood.pause * (pressing ? min(pauseScale, 1) : pauseScale)
            let words = sentence.split(separator: " ").count

            switch delivery {
            case .alarm:
                // Climb hard: every sentence higher than the last.
                pitch += 0.06 * energy * build
            case .urgent, .hype, .countdown:
                // Build through the line: each sentence a notch higher.
                pitch += 0.05 * energy * build
            case .tense:
                // Sink through the line instead.
                pitch -= 0.02 * energy * build
            case .story, .easy:
                // People don't talk on one note: start a touch high, wander a
                // little sentence to sentence, and settle at the end.
                let last = index == sentences.count - 1
                let wander: Float = [0.05, -0.02, 0.03, -0.04, 0.02][index % 5]
                pitch += (last && sentences.count > 1 ? -0.05 : wander) * max(energy, 0.5)
                if last && sentences.count > 1 { rate -= 0.01 }
            }
            // Longer sentences are taken a shade quicker, short ones given room.
            rate += words >= 14 ? 0.008 : (words <= 5 ? -0.006 : 0)

            if delivery == .countdown {
                // One clean beat per number.
            } else if sentence.hasSuffix("!") {
                // Exclamations lift; short ones ("Run!") punch higher still.
                pitch += 0.09 * energy
                if words <= 3 {
                    pitch += 0.08 * energy
                    pause *= 0.6
                }
            } else if sentence.hasSuffix("?") {
                pitch += 0.08 * energy
            } else if words <= 3 && pressing {
                // Clipped orders ("Run. Now.") stay tight and firm under pressure.
                pitch += 0.03 * energy
                pause *= 0.7
            } else if words <= 3 {
                // Short flat statements land harder slower, lower, with a beat after.
                rate -= 0.02
                pitch -= 0.04
                pause = pause * 1.5 + (pressing ? 0.1 : 0)
            }
            // A little natural drift so a repeated line never sounds identical.
            pitch += Float.random(in: -0.03...0.03)
            rate += Float.random(in: -0.006...0.006)

            let utterance = AVSpeechUtterance(string: sentence)
            utterance.voice = voice
            // 0.5 is the system's normal speaking speed; never go meaningfully past it.
            utterance.rate = min(0.52, max(0.4, rate))
            utterance.pitchMultiplier = min(1.8, max(0.55, pitch))
            utterance.volume = mood.volume
            utterance.postUtteranceDelay = index == sentences.count - 1 ? 0 : pause
            return utterance
        }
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
        currentParts = []
        player = nil
        yieldAfterSentence = false
        // Anything that waited too long is about a moment that's gone.
        waiting.removeAll { $0.isStale }
        // Important lines go first, in the order they came.
        if let index = waiting.firstIndex(where: { $0.priority == .high }) ?? waiting.indices.first {
            let next = waiting.remove(at: index)
            // A breath between lines, shorter when the next one is urgent.
            let id = UUID()
            currentID = id
            utterStarted = Date()
            let pause = next.priority == .high ? Self.breath * 0.5 : Self.breath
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
        if cancelled || yieldAfterSentence || index == currentParts.count - 1 {
            if !cancelled, yieldAfterSentence, index < currentParts.count - 1, currentDelivery == .story {
                // The story made way for something urgent. It picks up where it
                // left off afterwards, so no part of the plot is lost.
                let rest = currentParts[(index + 1)...].map(\.speechString).joined(separator: " ")
                let after = waiting.firstIndex { $0.priority != .high } ?? waiting.count
                waiting.insert(Line(text: rest, priority: .high, delivery: .story), at: after)
                log("story continues after: \(rest)")
            }
            advance()
        } else {
            synthesizer.speak(currentParts[index + 1])
        }
    }

    /// Safety net: if playback went quiet without telling us, move on rather than
    /// leaving every later line waiting behind it.
    private func recoverIfStalled() {
        guard isSpeaking, !awaitingAudio, !synthesizer.isSpeaking, player?.isPlaying != true,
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

    private func log(_ message: String) {
        #if DEBUG
        print("[Commentator] \(message)")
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
