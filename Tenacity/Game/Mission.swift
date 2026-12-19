import SwiftUI

/// The moments the commentator can call. Every mission supplies its own lines for each.
enum LineKind: String, CaseIterable {
    /// True for the parts of the story that are held until a sprint is over,
    /// so they are never talked over or cut short by it.
    var waitsForSprint: Bool {
        self == .storyQuarter || self == .storyHalf || self == .storyThreeQuarter || self == .finalStretch
    }

    /// True for chat that has no place while the chaser is right behind: the
    /// score, the pace, small talk. Danger calls take over until it's dealt with.
    var isChatter: Bool {
        switch self {
        case .milestone, .ambient, .multiplierUp, .multiplierLost, .paceUp, .paceDown: return true
        default: return false
        }
    }

    /// True for the lines spoken when the runner uses a power-up.
    var isPowerUp: Bool {
        self == .powerSlow || self == .powerFreeze || self == .powerSlowFree || self == .powerFreezeFree
    }

    case intro
    case storyQuarter, storyHalf, storyThreeQuarter, finalStretch, finish
    /// The chaser has started to gain: an early, low warning.
    case chaserNear
    case chaserClose, chaserCritical, chaserLost, caught
    /// The runner answered a danger call and the gap is opening again.
    case pullAway
    case sprintStart, sprintMid, sprintBehind, sprintCountdown, sprintWin, sprintFail
    case paceUp, paceDown
    case multiplierUp, multiplierLost
    case powerSlow, powerFreeze, powerEnd
    /// Using the day's free Slow or Stop; falls back to the paid line if a mission has none.
    case powerSlowFree, powerFreezeFree
    case milestone, ambient

    /// How a line for this moment should be performed.
    var delivery: Delivery {
        switch self {
        case .intro, .storyQuarter, .storyHalf, .storyThreeQuarter:
            return .story
        case .chaserCritical, .caught, .sprintBehind:
            return .alarm
        case .finalStretch, .sprintStart, .sprintMid, .chaserClose, .pullAway:
            return .urgent
        case .finish, .sprintWin, .paceUp, .multiplierUp, .chaserLost, .powerSlow, .powerFreeze,
             .powerSlowFree, .powerFreezeFree:
            return .hype
        case .sprintFail, .paceDown, .multiplierLost, .powerEnd, .chaserNear:
            return .tense
        case .sprintCountdown:
            return .countdown
        case .milestone, .ambient:
            return .easy
        }
    }
}

/// Whether a mission is told as a daytime or a night-time story.
enum TimeOfDay: String, CaseIterable {
    case day, night

    var label: String { self == .day ? "Day" : "Night" }
    var symbol: String { self == .day ? "sun.max.fill" : "moon.stars.fill" }

    /// Night runs from 7 in the evening to 6 in the morning.
    static func at(_ date: Date = Date()) -> TimeOfDay {
        let hour = Calendar.current.component(.hour, from: date)
        return (6..<19).contains(hour) ? .day : .night
    }
}

/// The runner's choice of story setting: follow the clock, or always one of them.
enum SceneSetting: String, CaseIterable, Identifiable {
    case auto, day, night

    var id: String { rawValue }

    var label: String {
        switch self {
        case .auto: return "Auto"
        case .day: return "Day"
        case .night: return "Night"
        }
    }

    /// The setting a run started now would use.
    var timeOfDay: TimeOfDay {
        switch self {
        case .auto: return TimeOfDay.at()
        case .day: return .day
        case .night: return .night
        }
    }

    private static let key = "scene.setting"

    static var saved: SceneSetting {
        get { SceneSetting(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .auto }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }
}

/// The mood a line is spoken in. Each one shifts the commentator's pitch and volume
/// away from their normal voice, and sets how long they pause between sentences.
enum Delivery {
    /// Scene-setting: unhurried, a little lower, room to breathe.
    case story
    /// Relaxed chat between events.
    case easy
    /// Celebration: brighter and louder.
    case hype
    /// Danger building: high and loud, sentences packed tight.
    case urgent
    /// It is on top of you: the highest and tightest of all. Even a deadpan
    /// character loses their composure here.
    case alarm
    /// Trouble brewing or bad news: slower and lower.
    case tense
    /// Counting a sprint down: one beat per number, climbing as it goes.
    case countdown

    /// How hard a line presses to be heard now. A line that presses harder than
    /// the one being spoken comes in at the end of the sentence, whatever is being said.
    var pressure: Int {
        switch self {
        case .alarm, .countdown: return 3
        case .urgent: return 2
        default: return 0
        }
    }

    var style: (rate: Float, pitch: Float, volume: Float, pause: Double) {
        switch self {
        // Speed (the first number) stays close to normal in every mood so each
        // line is easy to follow; pitch, volume and pauses carry the feeling.
        case .story: return (-0.02, -0.05, 0.85, 0.28)
        case .easy: return (-0.01, 0, 0.8, 0.18)
        case .hype: return (0, 0.2, 1, 0.1)
        // Danger lifts the voice, but leaves room above for the words that
        // matter ("Run!") to jump out of the line.
        case .urgent: return (0, 0.2, 1, 0.05)
        case .alarm: return (0, 0.26, 1, 0.03)
        case .tense: return (-0.03, -0.15, 0.9, 0.32)
        case .countdown: return (0, 0.24, 1, 0.45)
        }
    }

    /// Settings for an AI voice in this mood: how steady it stays (lower is more
    /// emotional), how far it exaggerates, and its speed (1 is the voice's normal
    /// pace, which is never exceeded so lines stay easy to follow).
    var aiStyle: (stability: Double, style: Double, speed: Double) {
        switch self {
        case .story: return (0.45, 0.35, 0.96)
        case .easy: return (0.5, 0.25, 0.98)
        case .hype: return (0.35, 0.6, 1)
        case .urgent: return (0.3, 0.75, 1)
        case .alarm: return (0.22, 0.9, 1)
        case .tense: return (0.45, 0.45, 0.95)
        case .countdown: return (0.35, 0.6, 1)
        }
    }
}

/// A themed run: a story, something chasing you, something to collect, and a
/// commentator with their own voice and script.
///
/// Lines may use these placeholders, filled in live during the run:
/// `{goal}` `{distance}` `{remaining}` `{pace}` `{avgPace}` `{loot}` `{gap}`
/// `{gapUnit}` `{multiplier}` `{seconds}` `{bonus}` `{slowCost}` `{freezeCost}` `{powerTime}`
struct Mission: Identifiable, Hashable {
    let id: String
    let title: String
    let tagline: String
    let brief: String
    let symbol: String
    let colors: [Color]

    /// Reads naturally after "Escape", e.g. "the horde".
    let chaser: String
    let chaserSymbol: String
    /// Plural, e.g. "rations".
    let loot: String
    let lootSymbol: String

    let commentator: String
    /// Voices to try for this character, best fit first (names as shown in the
    /// phone's Spoken Content settings). The first one installed is used.
    let voiceNames: [String]
    /// Accent to fall back on if none of those voices are installed.
    let voiceLanguage: String
    /// Normal speaking speed (0.5 is the system default) and pitch (1 is neutral).
    let voiceRate: Float
    let voicePitch: Float
    /// How far the voice swings with the mood. 1 is theatrical; near 0 is deadpan.
    let voiceEnergy: Float
    /// Stretches or shrinks the pauses between sentences.
    let voicePause: Double
    /// Acting directions for an AI voice, by mood, e.g. "[excited]". The AI model
    /// performs the line that way instead of reading the brackets aloud.
    let aiDirection: [Delivery: String]
    let lines: [LineKind: [String]]
    /// Lines that replace the usual ones when the story is told by day or by night.
    /// Only the moments that change with the light need to be listed.
    var variants: [TimeOfDay: [LineKind: [String]]] = [:]

    /// Obstacles and weather talk for each terrain. `.standard` holds the
    /// mission's own obstacles, used wherever a terrain has none.
    var terrains: [Terrain: TerrainScript] = [:]

    /// Warning sounds that cut in at certain moments, e.g. a siren when a sprint
    /// starts. If the runner's own music is playing, an alert pauses it.
    var alerts: [LineKind: [AlertSound]] = [:]
    /// Sounds of the chaser itself, heard now and then when it is close behind.
    var closeSounds: [AlertSound] = []

    /// Words that give away fair weather; lines using them are left out when the
    /// run is set in snow, sleet or sand.
    private static let fairWeatherWords = ["skies", "puddles", "Sun on", "nice day", "big sky"]

    /// The things that can set off a sprint on this terrain.
    func obstacles(on terrain: Terrain) -> [Obstacle] {
        let own = terrains[terrain]?.obstacles ?? []
        return own.isEmpty ? (terrains[.standard]?.obstacles ?? []) : own
    }

    /// The lines for a moment, as told at this time of day on this terrain.
    func lines(for kind: LineKind, at time: TimeOfDay, terrain: Terrain = .standard) -> [String] {
        let usual = variants[time]?[kind] ?? lines[kind] ?? []
        if let script = terrains[terrain], let told = script.story[kind], !told.isEmpty {
            let note = script.times[time]?[kind] ?? ""
            return told.map { $0.replacingOccurrences(of: "{time} ", with: note.isEmpty ? "" : note + " ") }
        }
        switch kind {
        case .sprintStart:
            let calls = obstacles(on: terrain).map(\.line)
            return calls.isEmpty ? usual : calls
        case .intro:
            guard let extra = terrains[terrain]?.intro, !extra.isEmpty else { return usual }
            return usual.map { $0 + " " + extra }
        case .ambient:
            guard terrain != .standard, let talk = terrains[terrain]?.ambient, !talk.isEmpty else { return usual }
            let stillTrue = usual.filter { line in
                !Mission.fairWeatherWords.contains { line.contains($0) }
            }
            return talk + stillTrue
        default:
            return usual
        }
    }

    var accent: Color { colors.first ?? .white }

    static func == (lhs: Mission, rhs: Mission) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
