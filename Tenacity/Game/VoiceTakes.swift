import AVFoundation
import CryptoKit

/// A line the runner can record in their own voice.
struct ScriptLine: Identifiable, Hashable {
    let kind: LineKind
    /// Exactly what is said, word for word.
    let text: String
    var id: String { text }
}

/// A group of lines for the same kind of moment, with a note on how to say them.
struct ScriptSection: Identifiable {
    let title: String
    let direction: String
    let lines: [ScriptLine]
    var id: String { title }
}

/// The runner's own recordings of a commentator's lines. A recorded line is
/// played in place of the phone's voice whenever that exact line comes up.
///
/// Only lines that are the same every time can be recorded. A line with a live
/// number in it (the gap, the pace, the loot) is still spoken by the phone.
enum VoiceTakes {
    private static let enabledKey = "takes.enabled"

    /// Whether recorded takes are used in runs.
    static var isEnabled: Bool {
        get { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: enabledKey) }
    }

    // MARK: Files

    private static func folder(for missionID: String) -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Takes", isDirectory: true).appendingPathComponent(missionID, isDirectory: true)
    }

    /// Where the take for this exact line is kept.
    static func url(for text: String, missionID: String) -> URL {
        let digest = SHA256.hash(data: Data(text.utf8))
        let name = digest.prefix(10).map { String(format: "%02x", $0) }.joined()
        return folder(for: missionID).appendingPathComponent(name + ".wav")
    }

    static func has(_ text: String, missionID: String) -> Bool {
        FileManager.default.fileExists(atPath: url(for: text, missionID: missionID).path)
    }

    /// The runner's recording of this line, if there is one and takes are switched on.
    static func take(for text: String, missionID: String) -> Data? {
        guard isEnabled else { return nil }
        return try? Data(contentsOf: url(for: text, missionID: missionID))
    }

    static func delete(_ text: String, missionID: String) {
        try? FileManager.default.removeItem(at: url(for: text, missionID: missionID))
    }

    /// How many lines have been recorded for a mission.
    static func count(missionID: String) -> Int {
        let files = try? FileManager.default.contentsOfDirectory(atPath: folder(for: missionID).path)
        return files?.filter { $0.hasSuffix(".wav") }.count ?? 0
    }

    // MARK: Script

    /// The numbers that never change during a run, filled in so that lines
    /// using only these can be recorded.
    static var fixedValues: [String: String] {
        let duration = Premium.powerDuration
        return [
            "seconds": "20",
            "slowCost": "\(PowerUp.slow.cost)",
            "freezeCost": "\(PowerUp.freeze.cost)",
            "powerTime": duration >= 60 ? "one minute" : "\(Int(duration)) seconds"
        ]
    }

    private static let outline: [(title: String, direction: String, kinds: [LineKind])] = [
        ("It's on you", "Shout it. Short orders, each one harder than the last. The final word is the peak.", [.chaserCritical]),
        ("It's close", "Loud and urgent, but still in control. You can see it coming and they can't.", [.chaserClose]),
        ("It's starting to gain", "Low and serious, as if you've just spotted something you don't like.", [.chaserNear]),
        ("They're pulling away", "Relief, at full volume. You're cheering them on.", [.pullAway, .chaserLost]),
        ("Caught", "Panic first, then quick relief once they're free.", [.caught]),
        ("Sprint calls", "A sudden emergency. Name it, then give the order. Hit the last word.", [.sprintStart]),
        ("During a sprint", "Push them. For the countdown, one number a second, getting louder.", [.sprintBehind, .sprintMid, .sprintCountdown]),
        ("After a sprint", "Out of breath with them. Proud if they made it, steady if they didn't.", [.sprintWin, .sprintFail]),
        ("The story", "Take your time. You're telling them something they need to know.", [.storyQuarter, .storyHalf, .storyThreeQuarter]),
        ("Power-ups", "Delighted. They've just bought themselves some room.", [.powerSlow, .powerFreeze, .powerSlowFree, .powerFreezeFree, .powerEnd]),
        ("In between", "Easy and warm. This is the chat that keeps them company.", [.paceUp, .paceDown, .multiplierUp, .multiplierLost, .ambient])
    ]

    /// Every line of this mission that can be recorded, as it is told on this
    /// terrain at this time of day, grouped by the moment it belongs to.
    static func script(for mission: Mission, at time: TimeOfDay, terrain: Terrain) -> [ScriptSection] {
        var seen = Set<String>()
        return outline.compactMap { part in
            var lines: [ScriptLine] = []
            for kind in part.kinds {
                for template in mission.lines(for: kind, at: time, terrain: terrain) {
                    let text = Commentator.fill(template, with: fixedValues)
                    // A placeholder left over means a live number: not recordable.
                    guard !text.contains("{"), seen.insert(text).inserted else { continue }
                    lines.append(ScriptLine(kind: kind, text: text))
                }
            }
            return lines.isEmpty ? nil : ScriptSection(title: part.title, direction: part.direction, lines: lines)
        }
    }
}

/// Records takes from the microphone and plays them back.
final class VoiceRecorder: NSObject, ObservableObject, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    /// The line being recorded or played right now.
    @Published private(set) var recording: String?
    @Published private(set) var playing: String?
    /// How loud the microphone is hearing the runner, from 0 to 1.
    @Published private(set) var level: Float = 0
    /// Something to tell the runner: no microphone access, nothing heard.
    @Published var problem: String?
    /// Goes up whenever a take is saved or deleted, so lists refresh.
    @Published private(set) var changes = 0

    /// The longest a single take can be.
    static let longestTake: TimeInterval = 90

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var meter: Timer?
    private var target: (text: String, missionID: String)?
    private let scratch = FileManager.default.temporaryDirectory.appendingPathComponent("take-in-progress.wav")

    /// Starts recording this line, or stops if it is the one being recorded.
    func toggleRecording(_ line: ScriptLine, missionID: String) {
        if recording == line.id {
            recorder?.stop()
            return
        }
        guard recording == nil else { return }
        stopPlayback()
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            begin(line, missionID: missionID)
        case .denied:
            problem = "Tenacity isn't allowed to use the microphone. Turn it on in Settings, under Tenacity, then try again."
        default:
            AVAudioApplication.requestRecordPermission { [weak self] allowed in
                DispatchQueue.main.async {
                    if allowed {
                        self?.begin(line, missionID: missionID)
                    } else {
                        self?.problem = "Recording needs the microphone. You can allow it in Settings, under Tenacity."
                    }
                }
            }
        }
    }

    private func begin(_ line: ScriptLine, missionID: String) {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            try? FileManager.default.removeItem(at: scratch)
            let newRecorder = try AVAudioRecorder(url: scratch, settings: TakeAudio.recorderSettings)
            newRecorder.delegate = self
            newRecorder.isMeteringEnabled = true
            guard newRecorder.record(forDuration: Self.longestTake) else { throw TakeAudio.Problem.unreadable }
            recorder = newRecorder
            target = (line.text, missionID)
            recording = line.id
            level = 0
            let timer = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in
                guard let self, let recorder = self.recorder else { return }
                recorder.updateMeters()
                // Decibels (about -50 for quiet, 0 for full) to a 0 to 1 bar.
                self.level = max(0, min(1, (recorder.averagePower(forChannel: 0) + 50) / 50))
            }
            RunLoop.main.add(timer, forMode: .common)
            meter = timer
        } catch {
            endRecording()
            problem = "The microphone couldn't be started. Close any other app that is using it and try again."
        }
    }

    private func endRecording() {
        meter?.invalidate()
        meter = nil
        recorder = nil
        recording = nil
        level = 0
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
    }

    func play(_ line: ScriptLine, missionID: String) {
        if playing == line.id {
            stopPlayback()
            return
        }
        guard recording == nil else { return }
        stopPlayback()
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            let newPlayer = try AVAudioPlayer(contentsOf: VoiceTakes.url(for: line.text, missionID: missionID))
            newPlayer.delegate = self
            guard newPlayer.play() else { return }
            player = newPlayer
            playing = line.id
        } catch {
            problem = "That take couldn't be played. Try recording it again."
        }
    }

    func delete(_ line: ScriptLine, missionID: String) {
        if playing == line.id { stopPlayback() }
        VoiceTakes.delete(line.text, missionID: missionID)
        changes += 1
    }

    private func stopPlayback() {
        player?.stop()
        player = nil
        playing = nil
    }

    /// Stops everything; an unfinished take is thrown away.
    func stopAll() {
        target = nil
        recorder?.stop()
        endRecording()
        stopPlayback()
    }

    // MARK: AVAudioRecorderDelegate

    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let wanted = self.target
            self.target = nil
            self.endRecording()
            guard let wanted else { return }
            do {
                guard flag else { throw TakeAudio.Problem.unreadable }
                try TakeAudio.save(recording: self.scratch, to: VoiceTakes.url(for: wanted.text, missionID: wanted.missionID))
                self.changes += 1
            } catch TakeAudio.Problem.silent {
                self.problem = "Nothing was heard in that take. Check the microphone is on and not muted, then try again."
            } catch {
                self.problem = "That take couldn't be saved. Try recording it again."
            }
            try? FileManager.default.removeItem(at: self.scratch)
        }
    }

    // MARK: AVAudioPlayerDelegate

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self, player === self.player else { return }
            self.stopPlayback()
        }
    }
}
