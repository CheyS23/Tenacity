import AVFoundation

/// Shifts a voice lower or higher, so one installed voice can play several characters.
enum VoiceTone: String, CaseIterable, Identifiable {
    case deep, natural, bright

    var id: String { rawValue }
    var label: String { rawValue.capitalized }

    var pitchOffset: Float {
        switch self {
        case .deep: return -0.17
        case .natural: return 0
        case .bright: return 0.14
        }
    }
}

/// A voice the runner can pick for a commentator.
struct VoiceOption: Identifiable, Hashable {
    enum Group: String, CaseIterable {
        case female = "Female"
        case male = "Male"
        case other = "Other"
    }

    /// The system's identifier for the voice.
    let id: String
    let name: String
    let accent: String
    /// An enhanced or premium voice downloaded in Settings.
    let isHighQuality: Bool
    let group: Group
}

/// Which voices are on this phone, and which one each commentator uses.
/// Choices are remembered per mission.
enum VoiceCatalog {
    /// Every English voice installed, one entry per voice in its best quality.
    static func options() -> [VoiceOption] {
        var best: [String: AVSpeechSynthesisVoice] = [:]
        for voice in usableVoices() {
            let key = baseName(voice) + "|" + voice.language
            if let existing = best[key], existing.quality.rawValue >= voice.quality.rawValue { continue }
            best[key] = voice
        }
        return best.values
            .map { voice in
                let group: VoiceOption.Group
                switch voice.gender {
                case .female: group = .female
                case .male: group = .male
                default: group = .other
                }
                return VoiceOption(
                    id: voice.identifier,
                    name: baseName(voice),
                    accent: accent(for: voice.language),
                    isHighQuality: voice.quality != .default,
                    group: group
                )
            }
            .sorted { ($0.name, $0.accent) < ($1.name, $1.accent) }
    }

    /// The built-in voice to use for a mission: the runner's pick if they made one
    /// and it is still installed, otherwise the commentator's signature voice. Also
    /// the stand-in when an AI voice is picked but can't be reached.
    static func voice(for mission: Mission) -> AVSpeechSynthesisVoice? {
        voice(for: group(for: mission)) ?? signatureVoice(for: mission)
    }

    /// The one built-in voice offered for Female and for Male: the clearest
    /// English voice of that kind on this phone, in its best installed quality.
    static func voice(for group: VoiceOption.Group) -> AVSpeechSynthesisVoice? {
        let wanted: AVSpeechSynthesisVoiceGender = group == .male ? .male : .female
        let preferred = group == .male
            ? ["Daniel", "Alex", "Evan", "Nathan", "Tom", "Aaron", "Rishi"]
            : ["Samantha", "Ava", "Allison", "Susan", "Karen", "Moira", "Tessa"]
        let pool = usableVoices().filter { $0.gender == wanted }
        func best(_ voices: [AVSpeechSynthesisVoice]) -> AVSpeechSynthesisVoice? {
            voices.max { $0.quality.rawValue < $1.quality.rawValue }
        }
        for name in preferred {
            if let match = best(pool.filter { baseName($0) == name }) { return match }
        }
        return best(pool)
    }

    /// Whether a mission is read by the female or the male voice: the runner's
    /// pick, or else whichever suits the commentator as written.
    static func group(for mission: Mission) -> VoiceOption.Group {
        let saved = UserDefaults.standard.string(forKey: voiceKey(mission)) ?? ""
        if let group = VoiceOption.Group(rawValue: saved), group != .other { return group }
        // A choice saved before there were only two: keep its gender.
        let earlier = saved.hasPrefix(aiPrefix) ? nil : AVSpeechSynthesisVoice(identifier: saved)
        let gender = (earlier ?? signatureVoice(for: mission))?.gender
        return gender == .male ? .male : .female
    }

    static func setGroup(_ group: VoiceOption.Group, for mission: Mission) {
        UserDefaults.standard.set(group.rawValue, forKey: voiceKey(mission))
    }

    static func setVoice(_ id: String, for mission: Mission) {
        UserDefaults.standard.set(id, forKey: voiceKey(mission))
    }

    /// The AI voice picked for a mission, if the runner picked one.
    static func aiVoiceID(for mission: Mission) -> String? {
        guard let saved = UserDefaults.standard.string(forKey: voiceKey(mission)),
              saved.hasPrefix(aiPrefix) else { return nil }
        return String(saved.dropFirst(aiPrefix.count))
    }

    static func setAIVoice(_ id: String, for mission: Mission) {
        UserDefaults.standard.set(aiPrefix + id, forKey: voiceKey(mission))
    }

    static func tone(for mission: Mission) -> VoiceTone {
        let saved = UserDefaults.standard.string(forKey: toneKey(mission)) ?? ""
        return VoiceTone(rawValue: saved) ?? .natural
    }

    static func setTone(_ tone: VoiceTone, for mission: Mission) {
        UserDefaults.standard.set(tone.rawValue, forKey: toneKey(mission))
    }

    // MARK: Private

    /// The commentator's preferred voice if the phone has it, in the best quality
    /// installed; otherwise the best voice for their accent.
    private static func signatureVoice(for mission: Mission) -> AVSpeechSynthesisVoice? {
        let usable = usableVoices()
        func best(_ voices: [AVSpeechSynthesisVoice]) -> AVSpeechSynthesisVoice? {
            voices.max { $0.quality.rawValue < $1.quality.rawValue }
        }
        for name in mission.voiceNames {
            if let match = best(usable.filter { baseName($0) == name }) {
                return match
            }
        }
        if let match = best(usable.filter { $0.language == mission.voiceLanguage && $0.quality != .default }) {
            return match
        }
        return AVSpeechSynthesisVoice(language: mission.voiceLanguage) ?? AVSpeechSynthesisVoice(language: "en-US")
    }

    /// English voices, leaving out the novelty and retro robot ones.
    private static func usableVoices() -> [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.hasPrefix("en")
                && !$0.identifier.contains("speech.synthesis")
                && !$0.identifier.contains("eloquence")
        }
    }

    /// "Daniel (Enhanced)" → "Daniel".
    private static func baseName(_ voice: AVSpeechSynthesisVoice) -> String {
        voice.name.components(separatedBy: " (").first ?? voice.name
    }

    private static func accent(for language: String) -> String {
        switch language {
        case "en-US": return "American"
        case "en-GB": return "British"
        case "en-AU": return "Australian"
        case "en-IE": return "Irish"
        case "en-IN": return "Indian"
        case "en-ZA": return "South African"
        case "en-NZ": return "New Zealand"
        case "en-SG": return "Singaporean"
        case "en-CA": return "Canadian"
        default: return language
        }
    }

    /// Marks a saved choice as an AI voice rather than a built-in one.
    private static let aiPrefix = "ai:"

    private static func voiceKey(_ mission: Mission) -> String { "voice.\(mission.id)" }
    private static func toneKey(_ mission: Mission) -> String { "tone.\(mission.id)" }
}
