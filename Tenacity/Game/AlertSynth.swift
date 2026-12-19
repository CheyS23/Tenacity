import Foundation

/// A short sound effect that cuts in during a mission.
enum AlertSound: String, CaseIterable {
    /// A fast, rising police-style yelp.
    case siren
    /// The two-note high-low of an ambulance.
    case ambulance
    /// A deep, slow, grinding wail with a dissonant edge: the horde is on you.
    case hordeAlarm
    /// Dragging, limping footsteps close behind.
    case shuffle
    /// A low groan, with a footstep or two.
    case groan
    /// A short, rattling snarl from deep in the throat.
    case growl
    /// A low bark, then a long, rasping, guttural screech from something large.
    case squawk
    /// Heavy, hollow clicks over a throat rumble: they speed up, stop to listen, start again.
    case clicks

    /// The runner's choice, remembered between runs. On unless they turn it off.
    static var isEnabled: Bool {
        get { UserDefaults.standard.object(forKey: "alerts.enabled") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "alerts.enabled") }
    }
}

/// Makes the sound effects from scratch, so the app ships no audio files.
/// These are placeholders for recorded sound effects.
enum AlertSynth {
    static let sampleRate = 44_100.0

    /// The sound as mono samples between -1 and 1.
    static func samples(for sound: AlertSound) -> [Float] {
        switch sound {
        case .siren: return finish(tonal(sound, length: 2.4), fadeOut: 0.5)
        case .ambulance: return finish(tonal(sound, length: 2.7), fadeOut: 0.5)
        case .hordeAlarm: return finish(tonal(sound, length: 4.6), fadeOut: 1.0)
        case .shuffle: return finish(steps(at: [0.15, 0.95, 1.45, 2.3], length: 3.0, seed: 7), fadeOut: 0.3)
        case .groan:
            var out = groan(length: 2.6, seed: 11)
            let feet = steps(at: [0.2, 1.5], length: 2.6, seed: 23)
            for i in 0..<min(out.count, feet.count) { out[i] += feet[i] * 0.5 }
            return finish(out, fadeOut: 0.4)
        case .growl: return finish(groan(length: 1.9, seed: 31, snarl: true), fadeOut: 0.3)
        case .squawk: return finish(squawk(seed: 17), fadeOut: 0.35)
        case .clicks: return finish(clicks(seed: 5), fadeOut: 0.25)
        }
    }

    // MARK: Sirens and the alarm

    private static func tonal(_ sound: AlertSound, length: Double) -> [Double] {
        let count = Int(length * sampleRate)
        var out = [Double](repeating: 0, count: count)
        var phase = 0.0, tritone = 0.0, sub = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let frequency = pitch(of: sound, at: t)
            phase += frequency / sampleRate
            guard sound == .hordeAlarm else {
                out[i] = tanh(tone(phase) * 1.4)
                continue
            }
            // Two more voices under and against the main one: an octave below for
            // weight, and a tritone above, the interval that sounds like dread.
            tritone += frequency * 1.414 / sampleRate
            sub += frequency * 0.5 / sampleRate
            let voices = growl(phase) * 0.55 + growl(tritone) * 0.3 + growl(sub) * 0.35
            // A slow throb, like a siren turning.
            let throb = 0.78 + 0.22 * sin(2 * Double.pi * 1.1 * t)
            out[i] = tanh(voices * 1.6) * throb
        }
        return out
    }

    private static func pitch(of sound: AlertSound, at t: Double) -> Double {
        switch sound {
        case .siren:
            // Three quick climbs a second.
            let climb = (t * 3).truncatingRemainder(dividingBy: 1)
            return 650 + 850 * climb
        case .ambulance:
            return Int(t / 0.45) % 2 == 0 ? 960 : 770
        default:
            // Wind up slowly from very low, hold, then sag, like a hand-cranked siren.
            let rise = min(1, t / 3.0)
            let sag = max(0, t - 3.6) * 25
            return 72 + 92 * (1 - (1 - rise) * (1 - rise)) - sag
        }
    }

    /// A sine with a few harmonics: bright enough to cut through, not harsh.
    private static func tone(_ phase: Double) -> Double {
        let angle = 2 * Double.pi * phase
        return sin(angle) + 0.35 * sin(2 * angle) + 0.2 * sin(3 * angle)
    }

    /// A rougher tone with more harmonics, so a very low note still carries on
    /// small earbuds that can't reproduce the lowest part of it.
    private static func growl(_ phase: Double) -> Double {
        let angle = 2 * Double.pi * phase
        return sin(angle) + 0.6 * sin(2 * angle) + 0.45 * sin(3 * angle) + 0.3 * sin(4 * angle) + 0.2 * sin(5 * angle)
    }

    // MARK: The horde up close

    /// Dragging footsteps: a dull thump as each foot lands, then a scrape.
    private static func steps(at times: [Double], length: Double, seed: UInt64) -> [Double] {
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        var scrape = Filter(frequency: 900, q: 0.8)
        var out = [Double](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            var thump = 0.0, drag = 0.0
            for (index, start) in times.enumerated() where t >= start {
                let since = t - start
                // Every other step is the bad leg: softer landing, longer drag.
                let limp = index % 2 == 1
                thump += sin(2 * Double.pi * 62 * since) * exp(-since / 0.05) * (limp ? 0.5 : 0.9)
                let hold = limp ? 0.24 : 0.14
                drag += min(1, since / 0.04) * exp(-since / hold) * (limp ? 1.0 : 0.7)
            }
            out[i] = thump + scrape.run(random.next()) * drag * 1.6
        }
        return out
    }

    /// A low, rough voice: a buzzing source drooping in pitch, shaped by three
    /// resonances the way a throat shapes a moan, with breath mixed in.
    /// With `snarl`, it is lower, noisier and rattles fast: a growl.
    private static func groan(length: Double, seed: UInt64, snarl: Bool = false) -> [Double] {
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        var chest = Filter(frequency: 170, q: 2)
        var throat = Filter(frequency: snarl ? 600 : 430, q: snarl ? 3 : 4)
        var mouth = Filter(frequency: snarl ? 1500 : 950, q: snarl ? 4 : 5)
        var out = [Double](repeating: 0, count: count)
        var phase = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let droop = snarl ? 70 - 18 * (t / length) : 104 - 30 * (t / length)
            let waver = 3 * sin(2 * Double.pi * 4.5 * t) + 2 * sin(2 * Double.pi * 1.3 * t)
            phase += (droop + waver) / sampleRate
            let buzz = 2 * (phase - floor(phase)) - 1
            // Every other pulse is weaker: the rattle of a ruined voice.
            let rattle = snarl
                ? 0.3 + 0.7 * abs(sin(Double.pi * 27 * t))
                : (sin(Double.pi * phase) > 0 ? 1.0 : 0.45)
            let source = buzz * rattle + random.next() * (snarl ? 0.45 : 0.18)
            let voiced = chest.run(source) * 0.9 + throat.run(source) + mouth.run(source) * 0.6
            let swell = min(1, t / (snarl ? 0.12 : 0.4)) * min(1, (length - t) / (snarl ? 0.5 : 0.8))
            out[i] = voiced * swell
        }
        return out
    }

    // MARK: The visitors

    /// A short bark, then one long screech. Kept low and rough on purpose: a
    /// harsh buzz with a clashing second voice and a voice an octave below, a
    /// fast rattle in its loudness, breath noise, and heavy distortion.
    private static func squawk(seed: UInt64) -> [Double] {
        let length = 2.3
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        var chest = Filter(frequency: 260, q: 2)
        var throat = Filter(frequency: 620, q: 3)
        var mouth = Filter(frequency: 1350, q: 4)
        var rasp = Filter(frequency: 2600, q: 3)
        var out = [Double](repeating: 0, count: count)
        var phase = 0.0, clash = 0.0, under = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let pitch: Double
            let shape: Double
            if t < 0.24 {
                // The bark.
                let x = t / 0.24
                pitch = 210 - 60 * x
                shape = min(1, x / 0.1) * min(1, (1 - x) / 0.3)
            } else if t < 0.4 {
                pitch = 140
                shape = 0
            } else {
                // The screech: climbs, then sags a long way down.
                let x = (t - 0.4) / (length - 0.4)
                pitch = x < 0.3 ? 140 + 190 * (x / 0.3) : 330 - 230 * ((x - 0.3) / 0.7)
                shape = min(1, x / 0.04) * min(1, (1 - x) / 0.3)
            }
            let wobble = 1 + 0.04 * sin(2 * Double.pi * 11 * t) + 0.03 * random.next()
            phase += pitch * wobble / sampleRate
            clash += pitch * 1.43 * wobble / sampleRate
            under += pitch * 0.5 / sampleRate
            func saw(_ p: Double) -> Double { 2 * (p - p.rounded(.down)) - 1 }
            let rattle = 0.3 + 0.7 * abs(sin(Double.pi * 31 * t))
            let breath = random.next()
            let source = (saw(phase) + 0.7 * saw(clash) + 0.8 * saw(under)) * rattle + 0.5 * breath
            let driven = tanh(source * 3)
            let voiced = chest.run(driven) * 1.1 + throat.run(driven) + mouth.run(driven) * 0.7
                + rasp.run(breath * rattle) * 0.5
            out[i] = tanh(voiced * 0.9) * shape
        }
        return out
    }

    /// A run of heavy clicks: each a hollow knock with a short snap on top, over
    /// a low rattling rumble from the throat.
    private static func clicks(seed: UInt64) -> [Double] {
        let length = 2.8
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        var out = [Double](repeating: 0, count: count)
        var t = 0.08
        while t < length - 0.25 {
            // Stop in the middle, like something listening for an answer.
            if t > 1.25 && t < 1.6 { t = 1.6 }
            let knock = 190 + 60 * random.next()
            let snap = 950 + 150 * random.next()
            let weight = 0.8 + 0.2 * random.next()
            let start = Int(t * sampleRate)
            for offset in 0..<Int(0.09 * sampleRate) where start + offset < count {
                let since = Double(offset) / sampleRate
                out[start + offset] += weight * (
                    sin(2 * Double.pi * knock * since) * exp(-since / 0.016)
                        + 0.45 * sin(2 * Double.pi * snap * since) * exp(-since / 0.004)
                        + 0.3 * random.next() * exp(-since / 0.002)
                )
            }
            // Slow, then fast, then slow again.
            let swell = sin(Double.pi * t / length)
            let rate = 6 + 18 * swell * swell
            t += (1 / rate) * (1 + 0.2 * random.next())
        }
        // The rumble underneath.
        var chest = Filter(frequency: 180, q: 1.5)
        var phase = 0.0
        for i in 0..<count {
            let now = Double(i) / sampleRate
            phase += (58 - 8 * now / length) / sampleRate
            let buzz = 2 * (phase - phase.rounded(.down)) - 1
            let rattle = 0.4 + 0.6 * abs(sin(Double.pi * 19 * now))
            let swell = min(1, now / 0.3) * min(1, (length - now) / 0.5)
            out[i] = tanh((out[i] + chest.run(buzz) * rattle * swell * 1.6) * 1.8)
        }
        return out
    }

    /// Repeatable noise, so every build makes exactly the same sounds.
    private struct Noise {
        var state: UInt64
        init(seed: UInt64) { state = seed &* 2_862_933_555_777_941_757 &+ 3_037_000_493 }
        mutating func next() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(state >> 11) / Double(1 << 53) * 2 - 1
        }
    }

    /// Lets through a band of frequencies around one pitch.
    private struct Filter {
        private let b0: Double, a1: Double, a2: Double
        private var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0

        init(frequency: Double, q: Double) {
            let w = 2 * Double.pi * frequency / AlertSynth.sampleRate
            let alpha = sin(w) / (2 * q)
            b0 = alpha / (1 + alpha)
            a1 = -2 * cos(w) / (1 + alpha)
            a2 = (1 - alpha) / (1 + alpha)
        }

        mutating func run(_ x: Double) -> Double {
            let y = b0 * x - b0 * x2 - a1 * y1 - a2 * y2
            x2 = x1
            x1 = x
            y2 = y1
            y1 = y
            return y
        }
    }

    // MARK: Output

    /// Levels the sound to a safe peak, eases it in and fades it out.
    private static func finish(_ samples: [Double], fadeOut: Double) -> [Float] {
        let peak = samples.map { abs($0) }.max() ?? 1
        let scale = peak > 0 ? 0.8 / peak : 0
        let length = Double(samples.count) / sampleRate
        return samples.enumerated().map { index, value in
            let t = Double(index) / sampleRate
            return Float(value * scale * min(1, t / 0.03) * min(1, (length - t) / fadeOut))
        }
    }

    /// The sound packed as a WAV file, ready to hand to an audio player.
    static func wav(for sound: AlertSound) -> Data {
        let pcm = samples(for: sound).map { Int16(max(-1, min(1, $0)) * 32_767) }
        let byteCount = UInt32(pcm.count * 2)
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: Array("RIFF".utf8))
        append(UInt32(36) + byteCount)
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16))
        append(UInt16(1))
        append(UInt16(1))
        append(UInt32(sampleRate))
        append(UInt32(sampleRate) * 2)
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: Array("data".utf8))
        append(byteCount)
        for sample in pcm { append(sample) }
        return data
    }
}
