import Foundation

/// The score for one mission: tempo, chords, and a one-bar pattern for each
/// instrument, sixteen steps to the bar.
///
/// Each step holds a level: 0 never plays, 1 always plays, 2 joins in once the
/// chase heats up, 3 only plays when the chaser is right behind. So the same bar
/// goes from sparse to busy as the danger rises.
struct MusicStyle {
    enum Tone {
        /// Soft, hollow and quick to fade, like a marimba.
        case mallet
        /// Bright and buzzy, a synth lead.
        case synth
        /// A pure, slow-fading blip.
        case bleep
    }

    var bpm: Double
    /// One chord per entry: the bass note, then three notes for the melody and
    /// pads (all as MIDI note numbers).
    var chords: [[Int]]
    var barsPerChord: Int

    var kick: [UInt8]
    var snare: [UInt8]
    var hat: [UInt8]
    var bass: [UInt8]
    var melody: [UInt8]
    /// Which chord note each melody step plays: 0 to 2, plus 3 for each octave up.
    var melodyNotes: [Int]

    var melodyTone: Tone
    /// True for a round sub bass, false for a brighter one.
    var softBass: Bool
    /// How deep the kick drum is: its resting pitch in Hz, and how fast it fades.
    var kickPitch: Float
    var kickFade: Float

    var drumLevel: Float
    var bassLevel: Float
    var melodyLevel: Float
    var padLevel: Float
    /// How much echo and space to add, 0 to 100.
    var space: Float
}

extension MusicStyle {
    /// A pounding pulse, a gritty bass and lonely blips in a lot of empty space:
    /// something is following you through a dead city.
    static let deadCity = MusicStyle(
        bpm: 104,
        chords: [[40, 64, 67, 71], [36, 64, 67, 72], [33, 64, 69, 72], [35, 63, 66, 71]],
        barsPerChord: 2,
        kick: [1, 0, 0, 0, 2, 0, 0, 0, 1, 0, 1, 0, 2, 0, 0, 3],
        snare: [0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 2, 0, 3, 3],
        hat: [1, 0, 2, 0, 1, 0, 2, 3, 1, 0, 2, 0, 1, 3, 2, 3],
        bass: [1, 0, 1, 0, 1, 0, 1, 3, 1, 0, 1, 0, 1, 0, 1, 3],
        melody: [1, 0, 0, 2, 0, 0, 1, 0, 0, 3, 0, 2, 1, 0, 0, 3],
        melodyNotes: [0, 0, 0, 2, 0, 0, 1, 0, 0, 4, 0, 3, 2, 0, 0, 5],
        melodyTone: .bleep,
        softBass: false,
        kickPitch: 46,
        kickFade: 7,
        drumLevel: 0.85,
        bassLevel: 0.4,
        melodyLevel: 0.2,
        padLevel: 0.12,
        space: 32
    )

    /// A lurching pulse, uneasy chords that never settle and stray high blips:
    /// something not from here is in the field.
    static let theLanding = MusicStyle(
        bpm: 100,
        chords: [[38, 62, 66, 69], [36, 62, 66, 68], [41, 63, 66, 70], [37, 61, 65, 68]],
        barsPerChord: 2,
        kick: [1, 0, 0, 0, 0, 0, 2, 0, 1, 0, 0, 3, 0, 0, 2, 0],
        snare: [0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 3],
        hat: [2, 0, 1, 0, 2, 0, 1, 3, 2, 0, 1, 0, 2, 3, 1, 3],
        bass: [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 3, 1, 0],
        melody: [1, 0, 2, 0, 0, 1, 0, 3, 0, 2, 0, 0, 1, 0, 3, 2],
        melodyNotes: [0, 0, 2, 0, 0, 4, 0, 5, 0, 1, 0, 0, 3, 0, 5, 2],
        melodyTone: .bleep,
        softBass: true,
        kickPitch: 50,
        kickFade: 8,
        drumLevel: 0.7,
        bassLevel: 0.38,
        melodyLevel: 0.24,
        padLevel: 0.18,
        space: 45
    )

    /// A heartbeat, a slow wash of chords and far-off blips: alone in space.
    static let stationZero = MusicStyle(
        bpm: 92,
        chords: [[36, 60, 63, 67], [32, 60, 63, 68], [39, 58, 63, 67], [34, 58, 62, 65]],
        barsPerChord: 2,
        kick: [1, 0, 1, 0, 0, 0, 0, 0, 2, 0, 2, 0, 0, 0, 3, 0],
        snare: [0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0],
        hat: [0, 3, 2, 3, 0, 3, 2, 3, 0, 3, 2, 3, 0, 3, 2, 3],
        bass: [1, 0, 3, 0, 2, 0, 3, 0, 1, 0, 3, 0, 2, 0, 3, 0],
        melody: [1, 0, 3, 0, 2, 0, 0, 1, 0, 0, 1, 0, 3, 0, 2, 0],
        melodyNotes: [3, 0, 4, 0, 2, 0, 0, 5, 0, 0, 4, 0, 1, 0, 3, 0],
        melodyTone: .bleep,
        softBass: true,
        kickPitch: 44,
        kickFade: 6,
        drumLevel: 0.8,
        bassLevel: 0.5,
        melodyLevel: 0.22,
        padLevel: 0.16,
        space: 45
    )

    static func style(for missionID: String) -> MusicStyle {
        switch missionID {
        case "dead-city": return .deadCity
        case "station-zero": return .stationZero
        default: return .theLanding
        }
    }
}

/// Plays a `MusicStyle`, one audio sample at a time. Everything is made from
/// simple waves and noise, so there are no audio files to ship or license.
///
/// `intensity` (0 calm, 1 the chaser is on top of you) brings in more of the
/// pattern, brightens the sound and nudges the tempo up. `gain` is the overall
/// volume; both glide to new values so nothing jumps.
final class MusicSynth {
    var intensity: Float = 0
    var gain: Float = 1

    private let style: MusicStyle
    private let sampleRate: Float
    private let twoPi = Float.pi * 2

    private var liveIntensity: Float = 0
    private var liveGain: Float = 0
    private var step = -1
    private var samplesUntilStep: Float = 0

    // Each voice: a phase that runs the wave, and an age in seconds since it was hit.
    private var kickAge: Float = 10, kickPhase: Float = 0
    private var snareAge: Float = 10, snarePhase: Float = 0
    private var hatAge: Float = 10, lastNoise: Float = 0
    private var bassAge: Float = 10, bassPhase: Float = 0, bassStep: Float = 0, bassFilter: Float = 0
    private var melodyAge: Float = 10, melodyPhase: Float = 0, melodyStep: Float = 0, melodyPan: Float = 0.5
    private var padPhase = [Float](repeating: 0, count: 6)
    private var padStep = [Float](repeating: 0, count: 6)
    private var padSwell: Float = 0
    private var seed: UInt32 = 0x2545F491

    init(style: MusicStyle, sampleRate: Double) {
        self.style = style
        self.sampleRate = Float(sampleRate)
        setChord(style.chords[0])
    }

    /// The next sample, left and right.
    func next() -> (Float, Float) {
        liveIntensity += (intensity - liveIntensity) * (1 / (sampleRate * 1.2))
        liveGain += (gain - liveGain) * (1 / (sampleRate * 0.12))

        samplesUntilStep -= 1
        if samplesUntilStep <= 0 {
            // Up to ten percent quicker when the chaser is close.
            let tempo = Float(style.bpm) * (1 + 0.1 * liveIntensity)
            samplesUntilStep += sampleRate * 60 / tempo / 4
            advance()
        }

        let dt = 1 / sampleRate
        var center: Float = 0

        // Kick: a low thump that drops in pitch as it fades.
        if kickAge < 0.6 {
            let pitch = style.kickPitch + 110 * exp(-kickAge * 32)
            kickPhase += pitch * dt
            center += sin(kickPhase * twoPi) * exp(-kickAge * style.kickFade) * style.drumLevel
            kickAge += dt
        }

        // Snare: a burst of noise over a short tone.
        if snareAge < 0.3 {
            snarePhase += 190 * dt
            let body = sin(snarePhase * twoPi) * exp(-snareAge * 30) * 0.4
            center += (noise() * exp(-snareAge * 20) * 0.5 + body) * style.drumLevel * 0.6
            snareAge += dt
        }

        // Hat or shaker: the hiss left when the low end of noise is taken away.
        var hat: Float = 0
        if hatAge < 0.12 {
            let fresh = noise()
            hat = (fresh - lastNoise) * exp(-hatAge * 55) * style.drumLevel * 0.16
            lastNoise = fresh
            hatAge += dt
        }

        // Bass: opens up and brightens with the danger.
        if bassAge < 1.2 {
            bassPhase += bassStep
            if bassPhase > 1 { bassPhase -= 1 }
            let angle = bassPhase * twoPi
            var wave = sin(angle)
            if !style.softBass {
                wave += 0.5 * sin(2 * angle) + 0.33 * sin(3 * angle) + 0.2 * sin(4 * angle)
            } else {
                wave += 0.25 * sin(2 * angle)
            }
            let open = 0.04 + 0.1 * liveIntensity
            bassFilter += (wave - bassFilter) * open
            let attack = min(1, bassAge * 200)
            center += bassFilter * attack * exp(-bassAge * 4.5) * style.bassLevel
            bassAge += dt
        }

        // Melody.
        var melody: Float = 0
        if melodyAge < 1.5 {
            melodyPhase += melodyStep
            if melodyPhase > 1 { melodyPhase -= 1 }
            let angle = melodyPhase * twoPi
            let attack = min(1, melodyAge * 300)
            switch style.melodyTone {
            case .mallet:
                melody = (sin(angle) + 0.35 * sin(4 * angle) * exp(-melodyAge * 30)) * exp(-melodyAge * 9)
            case .synth:
                melody = (sin(angle) + 0.5 * sin(2 * angle) + 0.3 * sin(3 * angle)) * exp(-melodyAge * 7)
            case .bleep:
                melody = sin(angle) * exp(-melodyAge * 3.5)
            }
            melody *= attack * style.melodyLevel
            melodyAge += dt
        }

        // Pads: a held chord, each note doubled slightly out of tune so it shimmers.
        var padLeft: Float = 0
        var padRight: Float = 0
        padSwell += dt * 0.08
        if padSwell > 1 { padSwell -= 1 }
        let swell = 0.75 + 0.25 * sin(padSwell * twoPi)
        for index in 0..<6 {
            padPhase[index] += padStep[index]
            if padPhase[index] > 1 { padPhase[index] -= 1 }
            let value = sin(padPhase[index] * twoPi)
            if index % 2 == 0 { padLeft += value } else { padRight += value }
        }
        let padGain = style.padLevel * swell
        padLeft *= padGain
        padRight *= padGain

        let left = center + hat * 0.8 + melody * (1 - melodyPan) * 1.4 + padLeft
        let right = center + hat * 1.2 + melody * melodyPan * 1.4 + padRight
        // Soft limit so stacked hits round off instead of crackling.
        return (tanh(left * 0.8) * liveGain, tanh(right * 0.8) * liveGain)
    }

    // MARK: Sequencer

    private func advance() {
        step += 1
        let stepInBar = step % 16
        let bar = step / 16
        let chord = style.chords[(bar / style.barsPerChord) % style.chords.count]
        if stepInBar == 0 { setChord(chord) }

        if plays(style.kick[stepInBar]) {
            kickAge = 0
            kickPhase = 0
        }
        if plays(style.snare[stepInBar]) {
            snareAge = 0
            snarePhase = 0
        }
        if plays(style.hat[stepInBar]) {
            hatAge = 0
        }
        if plays(style.bass[stepInBar]) {
            bassAge = 0
            // Every other off-beat note jumps an octave to keep the line moving.
            let lift = (!style.softBass && stepInBar % 4 == 2) ? 12 : 0
            bassStep = frequency(chord[0] + lift) / sampleRate
        }
        if plays(style.melody[stepInBar]) {
            let choice = style.melodyNotes[stepInBar]
            let note = chord[1 + choice % 3] + 12 * (choice / 3)
            melodyAge = 0
            melodyStep = frequency(note) / sampleRate
            melodyPan = melodyPan < 0.5 ? 0.65 : 0.35
        }
    }

    private func plays(_ level: UInt8) -> Bool {
        switch level {
        case 0: return false
        case 1: return true
        case 2: return liveIntensity > 0.3
        default: return liveIntensity > 0.65
        }
    }

    private func setChord(_ chord: [Int]) {
        for index in 0..<3 {
            let pitch = frequency(chord[1 + index] - 12)
            padStep[index * 2] = pitch * 0.997 / sampleRate
            padStep[index * 2 + 1] = pitch * 1.003 / sampleRate
        }
    }

    private func frequency(_ note: Int) -> Float {
        440 * pow(2, Float(note - 69) / 12)
    }

    /// Fast, repeatable random hiss between -1 and 1.
    private func noise() -> Float {
        seed ^= seed << 13
        seed ^= seed >> 17
        seed ^= seed << 5
        return Float(seed) / Float(UInt32.max) * 2 - 1
    }
}
