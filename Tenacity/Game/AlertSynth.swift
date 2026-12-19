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
    /// A long moan that opens from a hum into an "aah" and sags, with a footstep or two.
    case groan
    /// A growl from deep in the throat: slow pulses, every other one half swallowed.
    case growl
    /// A roar from a throat much bigger than a person's: a few slow knocks
    /// that run together into a deep, rough bellow. Nothing in it is high.
    case squawk
    /// Hollow clicks from deep in a big throat, over a purr: they speed up,
    /// stop to listen, start again.
    case clicks

    // Weather and ground. The first three loop quietly under a run; the rest
    // play once when an obstacle sets off a sprint.
    /// A howling snowstorm.
    case snowWind
    /// Icy rain rattling down, with a cold wind under it.
    case sleetRain
    /// A dry desert wind carrying hissing sand.
    case desertWind
    /// A crack, then a deep rumble that grows and rolls past.
    case avalanche
    /// A roar of wind and sand that builds as it arrives.
    case sandstorm
    /// Sharp cracks and pings of ice giving way.
    case iceCrack
    /// A sudden blast of blizzard wind.
    case gust
    /// Electricity spitting and buzzing.
    case zap
    /// A surge of rushing water.
    case flood
    /// Cattle at full gallop: drumming hooves, bellowing, a clanking bell.
    case stampede
    /// A car alarm: six fast whoops, over and over.
    case carAlarm
    /// A rising, throbbing hum, like something powering up overhead.
    case beam

    // Recordings of people doing zombie voices, all released as CC0 on
    // OpenGameArt (see CREDITS.md). They are files in the app, not generated.
    /// A long moan: the horde somewhere behind. Recorded by Darsycho.
    case zombieMoan
    /// A short zombie call, close by. Recorded by saturn91.
    case zombieCall
    /// One zombie, right at your shoulder: a sprint was lost. Recorded by artisticdude.
    case zombieSnarl
    /// Several zombies at once: they have hold of you. Recordings by artisticdude, layered.
    case zombieAttack

    /// How many recordings there are of this sound, or nil if it is generated.
    var recordings: Int? {
        switch self {
        case .zombieMoan: return 7
        case .zombieCall: return 6
        case .zombieSnarl: return 4
        case .zombieAttack: return 3
        default: return nil
        }
    }

    /// The file in the app that holds one recording of this sound.
    func recording(_ version: Int) -> URL? {
        guard recordings != nil else { return nil }
        let name = "\(rawValue)-\(version)"
        return Bundle.main.url(forResource: name, withExtension: "m4a")
            ?? Bundle.main.url(forResource: name, withExtension: "m4a", subdirectory: "Sounds")
    }

    /// How many different versions of this sound there are. One is picked at
    /// random each time, so the same clip isn't heard twice running.
    var versions: Int { recordings ?? (loops ? 1 : 3) }

    /// True for the sounds that are made to repeat without a seam.
    var loops: Bool { self == .snowWind || self == .sleetRain || self == .desertWind }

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

    /// The sound as mono samples between -1 and 1. Each version differs in
    /// pitch, length and pattern.
    static func samples(for sound: AlertSound, version: Int = 0) -> [Float] {
        let v = ((version % 3) + 3) % 3
        // How much higher or lower this version is pitched.
        let k = [1.0, 0.88, 1.13][v]
        let seed = UInt64(v) * 1000
        switch sound {
        case .siren: return finish(tonal(sound, length: [2.4, 2.9, 2.0][v], v: v), fadeOut: 0.5)
        case .ambulance: return finish(tonal(sound, length: [2.7, 3.3, 2.3][v], v: v), fadeOut: 0.5)
        case .hordeAlarm: return finish(tonal(sound, length: [4.6, 5.2, 4.0][v], v: v), fadeOut: 1.0)
        case .shuffle:
            let times = [[0.15, 0.95, 1.45, 2.3], [0.1, 0.7, 1.6, 2.05, 2.7], [0.3, 1.25, 1.8]][v]
            return finish(steps(at: times, length: [3.0, 3.4, 2.6][v], seed: 7 + seed, k: k), fadeOut: 0.3)
        case .groan:
            let length = [2.6, 3.2, 2.1][v]
            var out = level(strain(groan(length: length, seed: 11 + seed, k: k), by: 1.8))
            let feet = steps(at: [[0.2, 1.5], [0.6, 1.3, 2.4], [1.1]][v], length: length, seed: 23 + seed, k: k)
            for i in 0..<min(out.count, feet.count) { out[i] += feet[i] * 0.3 }
            return finish(out, fadeOut: 0.4)
        case .growl: return finish(strain(snarl(length: [1.9, 1.4, 2.5][v], seed: 31 + seed, k: k), by: 2.6), fadeOut: 0.3)
        case .squawk: return finish(squawk(seed: 17 + seed, k: k, v: v), fadeOut: 0.35)
        case .clicks: return finish(clicks(seed: 5 + seed, k: k, v: v), fadeOut: 0.25)
        case .snowWind: return finishLoop(length: 10) { snowWind(length: $0) }
        case .sleetRain: return finishLoop(length: 8) { sleetRain(length: $0) }
        case .desertWind: return finishLoop(length: 10) { desertWind(length: $0) }
        case .avalanche: return finish(avalanche(seed: seed, k: k), fadeOut: 1.4)
        case .sandstorm: return finish(sandstorm(seed: seed, k: k), fadeOut: 1.0)
        case .iceCrack: return finish(iceCrack(seed: seed, k: k, v: v), fadeOut: 0.5)
        case .gust: return finish(gust(seed: seed, k: k), fadeOut: 1.2)
        case .zap: return finish(zap(seed: seed, k: k), fadeOut: 0.2)
        case .flood: return finish(flood(seed: seed, k: k), fadeOut: 1.0)
        case .stampede: return finish(stampede(seed: seed, k: k, v: v), fadeOut: 1.2)
        case .carAlarm: return finish(carAlarm(k: k, v: v), fadeOut: 0.2)
        case .beam: return finish(beam(k: k, v: v), fadeOut: 0.6)
        // Recordings. These stand-ins are only heard if a file is missing.
        case .zombieMoan, .zombieAttack:
            return finish(strain(groan(length: 2.4, seed: 11 + seed, k: k), by: 1.8), fadeOut: 0.4)
        case .zombieCall, .zombieSnarl:
            return finish(strain(snarl(length: 1.2, seed: 31 + seed, k: k), by: 2.6), fadeOut: 0.3)
        }
    }

    // MARK: Sirens and the alarm

    private static func tonal(_ sound: AlertSound, length: Double, v: Int) -> [Double] {
        let count = Int(length * sampleRate)
        var out = [Double](repeating: 0, count: count)
        var phase = 0.0, tritone = 0.0, sub = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let frequency = pitch(of: sound, at: t, v: v, length: length)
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
            let throb = 0.78 + 0.22 * sin(2 * Double.pi * [1.1, 0.8, 1.5][v] * t)
            out[i] = tanh(voices * 1.6) * throb
        }
        return out
    }

    private static func pitch(of sound: AlertSound, at t: Double, v: Int, length: Double) -> Double {
        let k = [1.0, 0.9, 1.1][v]
        switch sound {
        case .siren:
            // Quick climbs: a yelp, a slower wail, or a frantic one.
            let climb = (t * [3.0, 1.6, 4.2][v]).truncatingRemainder(dividingBy: 1)
            return (650 + 850 * climb) * k
        case .ambulance:
            return (Int(t / [0.45, 0.6, 0.36][v]) % 2 == 0 ? 960 : 770) * k
        default:
            // Wind up slowly from very low, hold, then sag, like a hand-cranked siren.
            let rise = min(1, t / (length * 0.65))
            let sag = max(0, t - length * 0.78) * 25
            return (72 + 92 * (1 - (1 - rise) * (1 - rise))) * k - sag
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
    private static func steps(at times: [Double], length: Double, seed: UInt64, k: Double = 1) -> [Double] {
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        var scrape = Filter(frequency: 900 * k, q: 0.8)
        var out = [Double](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            var thump = 0.0, drag = 0.0
            for (index, start) in times.enumerated() where t >= start {
                let since = t - start
                // Every other step is the bad leg: softer landing, longer drag.
                let limp = index % 2 == 1
                thump += sin(2 * Double.pi * 62 * k * since) * exp(-since / 0.05) * (limp ? 0.5 : 0.9)
                let hold = limp ? 0.24 : 0.14
                drag += min(1, since / 0.04) * exp(-since / hold) * (limp ? 1.0 : 0.7)
            }
            out[i] = thump + scrape.run(random.next()) * drag * 1.6
        }
        return out
    }

    /// What a throat is like. Low, slow pulses, low resonances and very
    /// little hiss are what make a sound guttural rather than a buzz or a screech.
    private struct Throat {
        /// 1 is a human throat. Bigger is a bigger animal: every resonance is lower.
        var size = 1.0
        /// How much weaker every other pulse is: the rattle in a growl.
        var roughness = 0.4
        /// How uneven the timing of the pulses is.
        var jitter = 0.06
        /// How much air is heard.
        var breath = 0.1
    }

    /// A creature's voice, made the way a real one is: pulses from the throat,
    /// never quite even, ringing in the hollow of the chest and mouth.
    /// `pitch` is pulses a second, `open` how wide the mouth is (0 shut, 1 wide)
    /// and `loudness` the volume, each over time.
    private static func voice(
        _ throat: Throat, length: Double, seed: UInt64,
        pitch: (Double) -> Double, open: (Double) -> Double, loudness: (Double) -> Double
    ) -> [Double] {
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        let size = throat.size
        // The resonances of a mouth that is shut (a hum) and one that is wide
        // open at the back ("aah"); the sound slides between the two.
        var shut = [Filter(frequency: 400 / size, q: 3.5), Filter(frequency: 900 / size, q: 5)]
        var wide = [Filter(frequency: 640 / size, q: 4.5), Filter(frequency: 1020 / size, q: 6), Filter(frequency: 2350 / size, q: 6)]
        let shutLevel = [1.0, 0.55], wideLevel = [1.0, 0.85, 0.3]
        func mix(_ cutoff: Double) -> Double { 1 - exp(-2 * Double.pi * cutoff / sampleRate) }
        let chestMix = mix(170), hissMix = mix(1100), smoothMix = mix(3800)
        var out = [Double](repeating: 0, count: count)
        var phase = 1.0, since = 0.0, width = 0.008, strength = 1.0, drift = 1.0
        var pulse = 0, lastFlow = 0.0, chest = 0.0, hiss = 0.0, smooth = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let rate = max(1, pitch(t))
            phase += rate * drift / sampleRate
            since += 1 / sampleRate
            if phase >= 1 {
                phase -= 1
                since = 0
                pulse += 1
                drift = 1 + throat.jitter * random.next()
                // Every other pulse is weaker, and none is quite like the last.
                let weak = pulse % 2 == 1 ? 1 - throat.roughness * (0.7 + 0.3 * random.next()) : 1
                strength = weak * (1 + 0.12 * random.next())
                // A pulse is short even when they come slowly, so slow ones are
                // heard one at a time, as knocks in the throat.
                width = min(0.55 / rate, 0.009)
            }
            let x = since / width
            let flow = x < 0.69 ? 0.5 * (1 - cos(Double.pi * x / 0.69)) : (x < 1 ? cos(Double.pi / 2 * (x - 0.69) / 0.31) : 0)
            // What is heard is the change in flow: a snap each time the throat shuts.
            let snap = (flow - lastFlow) * width * sampleRate / 5
            lastFlow = flow
            hiss += (random.next() - hiss) * hissMix
            let source = snap * strength + hiss * throat.breath * (0.3 + 0.7 * flow)
            chest += (source - chest) * chestMix
            let o = min(1, max(0, open(t)))
            var hum = 0.0, aah = 0.0
            for band in shut.indices { hum += shut[band].run(source) * shutLevel[band] }
            for band in wide.indices { aah += wide[band].run(source) * wideLevel[band] }
            // Rounded off at the top, so nothing in it is sharp or hissy.
            // Only a little of the deepest part: small earphones can't play it,
            // and the throat is what should be heard.
            smooth += (chest * 0.1 + hum * (1 - o) + aah * o - smooth) * smoothMix
            out[i] = smooth * loudness(t)
        }
        return out
    }

    /// Brings a sound to full level, so two can be mixed in a known balance.
    private static func level(_ samples: [Double]) -> [Double] {
        let peak = samples.reduce(0) { max($0, abs($1)) }
        return peak > 0 ? samples.map { $0 / peak } : samples
    }

    /// Presses a voice harder, the way a throat under strain sounds fuller
    /// and rougher without getting any higher. It also makes it carry: a sound
    /// that is all short pulses is quiet for its peak level.
    private static func strain(_ samples: [Double], by drive: Double = 2.2) -> [Double] {
        level(samples).map { tanh($0 * drive) }
    }

    /// A long moan from a ruined throat: it starts as a hum, opens into an
    /// "aah", and sags as the breath runs out.
    private static func groan(length: Double, seed: UInt64, k: Double = 1) -> [Double] {
        voice(
            Throat(size: 1.15, roughness: 0.45, jitter: 0.05, breath: 0.1), length: length, seed: seed,
            pitch: { t in (84 - 32 * (t / length)) * k + 3 * sin(2 * Double.pi * 4.5 * t) + 2 * sin(2 * Double.pi * 1.3 * t) },
            open: { t in
                let x = t / length
                return x < 0.35 ? 0.9 * x / 0.35 : 0.9 - 0.7 * (x - 0.35) / 0.65
            },
            loudness: { t in min(1, t / 0.4) * min(1, (length - t) / 0.8) }
        )
    }

    /// A growl: pulses too slow for a voice to hold steady, so each one is
    /// felt, every other one half swallowed, through a mouth that is barely open.
    private static func snarl(length: Double, seed: UInt64, k: Double = 1) -> [Double] {
        voice(
            Throat(size: 1.2, roughness: 0.7, jitter: 0.1, breath: 0.13), length: length, seed: seed,
            pitch: { t in (46 - 10 * (t / length)) * k + 2 * sin(2 * Double.pi * 3.1 * t) },
            open: { t in 0.5 + 0.2 * sin(2 * Double.pi * 2.2 * t) },
            loudness: { t in
                min(1, t / 0.1) * min(1, (length - t) / 0.5) * (0.78 + 0.22 * sin(2 * Double.pi * 7.5 * t))
            }
        )
    }

    // MARK: The visitors

    /// A roar from something much bigger than a person. A few slow knocks in
    /// the throat speed up until they run together, the mouth opens, and the
    /// roar swells and sags. Two throats sound at once, which is what makes it
    /// not of this world; both are deep, so nothing in it screeches.
    private static func squawk(seed: UInt64, k: Double, v: Int) -> [Double] {
        let length = [2.3, 2.9, 1.8][v]
        let knocks = 0.45
        let turn = knocks + [0.25, 0.4, 0.2][v] * (length - knocks)
        let pitch: (Double) -> Double = { t in
            if t < knocks { return (9 + 50 * pow(t / knocks, 2)) * k }
            if t < turn { return (59 + 14 * (t - knocks) / (turn - knocks)) * k }
            return (73 - 31 * (t - turn) / (length - turn)) * k
        }
        let open: (Double) -> Double = { t in
            t < knocks ? 0.3 : 0.3 + 0.7 * sin(Double.pi * (t - knocks) / (length - knocks))
        }
        let loudness: (Double) -> Double = { t in
            min(1, t / 0.02) * min(1, (length - t) / 0.5) * (t < knocks ? 0.8 : 1)
        }
        let big = voice(Throat(size: 1.75, roughness: 0.55, jitter: 0.08, breath: 0.07), length: length, seed: seed,
                        pitch: pitch, open: open, loudness: loudness)
        let second = voice(Throat(size: 1.42, roughness: 0.55, jitter: 0.08, breath: 0.05), length: length, seed: seed,
                           pitch: pitch, open: open, loudness: loudness)
        let a = level(big), b = level(second)
        return strain(a.indices.map { a[$0] + 0.5 * b[$0] })
    }

    /// Clicking from deep in a big throat: hollow knocks that start slow,
    /// quicken and slow again, stopping once as if listening for an answer,
    /// over a low purr.
    private static func clicks(seed: UInt64, k: Double, v: Int) -> [Double] {
        let length = [2.8, 3.3, 2.2][v]
        let stop = [1.25, 1.9, 0.7][v]
        let slowest = [6.0, 5.0, 8.0][v], quicken = [18.0, 13.0, 24.0][v]
        let knocks = voice(
            Throat(size: 1.35 / k, roughness: 0.2, jitter: 0.2, breath: 0), length: length, seed: seed,
            pitch: { t in
                let swell = sin(Double.pi * t / length)
                return slowest + quicken * swell * swell
            },
            open: { _ in 0.75 },
            loudness: { t in
                // Silent for a moment in the middle.
                let before = min(1, max(0, (stop - t) / 0.03)), after = min(1, max(0, (t - stop - 0.35) / 0.03))
                return max(before, after) * min(1, (length - t) / 0.25)
            }
        )
        let purr = voice(
            Throat(size: 1.6 / k, roughness: 0.5, jitter: 0.08, breath: 0.05), length: length, seed: seed + 1,
            pitch: { t in (27 - 4 * t / length) * k },
            open: { _ in 0.1 },
            loudness: { t in min(1, t / 0.3) * min(1, (length - t) / 0.5) }
        )
        let a = level(knocks), b = level(purr)
        return strain(a.indices.map { a[$0] + 0.3 * b[$0] }, by: 2.6)
    }

    // MARK: Weather and ground

    /// Hiss pushed through several bands of pitch at once. `level` says how loud
    /// each band is at each moment, which is what turns hiss into wind, a rumble
    /// or a roar.
    private static func bands(
        _ shapes: [(frequency: Double, q: Double)], length: Double, seed: UInt64, k: Double = 1,
        level: (Int, Double) -> Double
    ) -> [Double] {
        let count = Int(length * sampleRate)
        var random = Noise(seed: seed)
        var filters = shapes.map { Filter(frequency: $0.frequency * k, q: $0.q) }
        var out = [Double](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let hiss = random.next()
            var sum = 0.0
            for band in filters.indices { sum += filters[band].run(hiss) * level(band, t) }
            out[i] = sum
        }
        return out
    }

    /// A slow rise and fall between 0 and 1, `cycles` times over a sound `length` long.
    private static func sway(_ t: Double, _ length: Double, cycles: Double, shift: Double = 0) -> Double {
        0.5 + 0.5 * sin(2 * Double.pi * (cycles * t / length + shift))
    }

    private static func snowWind(length: Double) -> [Double] {
        let shapes = [(260.0, 2.0), (480.0, 3.0), (820.0, 4.0), (1500.0, 14.0)]
        return bands(shapes, length: length, seed: 41) { band, t in
            let gust = 0.45 + 0.55 * sway(t, 10, cycles: 1)
            switch band {
            case 0: return 1.0 * gust
            case 1: return 0.9 * gust * (0.4 + 0.6 * sway(t, 10, cycles: 2, shift: 0.3))
            case 2: return 0.8 * gust * (0.2 + 0.8 * sway(t, 10, cycles: 3, shift: 0.6))
            // The whistle through a gap, only at the top of a gust.
            default: return 2.2 * pow(sway(t, 10, cycles: 1), 4) * (0.5 + 0.5 * sway(t, 10, cycles: 7))
            }
        }
    }

    private static func sleetRain(length: Double) -> [Double] {
        let shapes = [(5200.0, 0.7), (2600.0, 1.0), (340.0, 2.0)]
        var out = bands(shapes, length: length, seed: 43) { band, t in
            switch band {
            case 0: return 0.55 * (0.75 + 0.25 * sway(t, 8, cycles: 2))
            case 1: return 0.35 * (0.6 + 0.4 * sway(t, 8, cycles: 3, shift: 0.4))
            default: return 1.3 * (0.35 + 0.65 * sway(t, 8, cycles: 1, shift: 0.2))
            }
        }
        // Pellets of ice hitting something hard.
        var random = Noise(seed: 47)
        var t = 0.0
        while t < length {
            let start = Int(t * sampleRate)
            let pitch = 3200 + 1800 * random.next()
            let weight = 0.25 + 0.2 * random.next()
            for offset in 0..<Int(0.012 * sampleRate) where start + offset < out.count {
                let since = Double(offset) / sampleRate
                out[start + offset] += weight * sin(2 * Double.pi * pitch * since) * exp(-since / 0.0025)
            }
            t += 0.012 + 0.03 * abs(random.next())
        }
        return out
    }

    private static func desertWind(length: Double) -> [Double] {
        let shapes = [(130.0, 1.2), (400.0, 2.0), (3600.0, 1.0), (6500.0, 1.5)]
        return bands(shapes, length: length, seed: 53) { band, t in
            let gust = 0.35 + 0.65 * sway(t, 10, cycles: 1, shift: 0.1)
            switch band {
            case 0: return 1.6 * (0.6 + 0.4 * sway(t, 10, cycles: 2))
            case 1: return 0.9 * gust
            // Sand in the air: it hisses loudest when the gust peaks.
            case 2: return 0.5 * gust * gust
            default: return 0.3 * gust * gust * (0.5 + 0.5 * sway(t, 10, cycles: 9))
            }
        }
    }

    private static func avalanche(seed: UInt64, k: Double) -> [Double] {
        let length = 5.0 / k
        let shapes = [(55.0, 1.0), (110.0, 1.2), (210.0, 1.5), (1900.0, 2.0)]
        var out = bands(shapes, length: length, seed: 59 + seed, k: k) { band, t in
            // Builds for two seconds, then rolls away.
            let roll = t < 2 ? pow(t / 2, 1.6) : exp(-(t - 2) / 1.4)
            switch band {
            case 0: return 3.0 * roll
            case 1: return 2.2 * roll
            case 2: return 1.2 * roll * (0.6 + 0.4 * sin(2 * Double.pi * 9 * t))
            // The crack as the slab lets go.
            default: return 2.5 * exp(-abs(t - 0.12) / 0.03) + 0.25 * roll
            }
        }
        // Blocks of snow and rock landing, thickest at the peak.
        var random = Noise(seed: 61 + seed)
        var t = 0.5
        while t < length - 0.6 {
            let start = Int(t * sampleRate)
            let pitch = 48 + 30 * abs(random.next())
            let weight = (t < 2 ? t / 2 : exp(-(t - 2) / 1.6)) * (1.2 + 0.6 * random.next())
            for offset in 0..<Int(0.3 * sampleRate) where start + offset < out.count {
                let since = Double(offset) / sampleRate
                out[start + offset] += weight * 0.12 * sin(2 * Double.pi * pitch * since) * exp(-since / 0.07)
            }
            t += 0.07 + 0.18 * abs(random.next())
        }
        return out.map { tanh($0 * 6) }
    }

    private static func sandstorm(seed: UInt64, k: Double) -> [Double] {
        let length = 5.0
        let shapes = [(180.0, 1.0), (600.0, 1.2), (1700.0, 1.2), (4200.0, 1.2)]
        return bands(shapes, length: length, seed: 67 + seed, k: k) { band, t in
            // Far off and low at first; bright and loud as it arrives.
            let near = min(1, t / 3.4)
            let swell = pow(near, 2.2) * (t > 3.8 ? exp(-(t - 3.8) / 0.7) : 1)
            let flutter = 0.7 + 0.3 * sin(2 * Double.pi * (6 + 5 * near) * t)
            switch band {
            case 0: return 2.4 * (0.25 + 0.75 * swell)
            case 1: return 1.6 * swell * flutter
            case 2: return 1.3 * swell * near * flutter
            default: return 1.2 * swell * near * near
            }
        }
    }

    private static func iceCrack(seed: UInt64, k: Double, v: Int) -> [Double] {
        let length = 2.8
        let count = Int(length * sampleRate)
        var random = Noise(seed: 71 + seed)
        var snap = Filter(frequency: 2600 * k, q: 2)
        var body = Filter(frequency: 900 * k, q: 3)
        var out = [Double](repeating: 0, count: count)
        let cracks = [[0.08, 0.55, 0.78, 1.5, 1.95], [0.1, 0.3, 1.1, 1.3, 1.42, 2.1], [0.08, 0.9, 1.7]][v]
        var ping = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            var burst = 0.0, ring = 0.0
            for (index, start) in cracks.enumerated() where t >= start {
                let since = t - start
                burst += exp(-since / 0.012) * (index == 0 ? 1.4 : 1)
                // The long falling "pew" that travels through a sheet of ice.
                if since < 0.5 {
                    let pitch = (2200 * exp(-since / 0.09) + 260) * k
                    ping += pitch / sampleRate
                    ring += sin(2 * Double.pi * ping) * exp(-since / 0.16) * 0.5
                }
            }
            let hiss = random.next() * burst
            // The sheet groaning under your weight.
            let groan = 0.25 * sin(2 * Double.pi * (72 + 10 * sin(2 * Double.pi * 0.9 * t)) * t) * min(1, t / 0.4)
            out[i] = snap.run(hiss) * 3 + body.run(hiss) * 2 + ring + groan
        }
        return out
    }

    private static func gust(seed: UInt64, k: Double) -> [Double] {
        let length = 3.6 / k
        let shapes = [(380.0, 2.0), (760.0, 3.0), (1500.0, 4.0), (1800.0, 12.0)]
        return bands(shapes, length: length, seed: 73 + seed, k: k) { band, t in
            let blast = t < 0.7 ? pow(t / 0.7, 1.5) : exp(-(t - 0.7) / 1.2)
            switch band {
            case 0: return 1.3 * blast
            case 1: return 1.2 * blast
            case 2: return 1.0 * blast * blast
            default: return 2.4 * blast * blast * (0.5 + 0.5 * sin(2 * Double.pi * 5 * t))
            }
        }
    }

    private static func zap(seed: UInt64, k: Double) -> [Double] {
        let length = 2.4
        let count = Int(length * sampleRate)
        var random = Noise(seed: 79 + seed)
        var spit = Filter(frequency: 3400 * k, q: 1.5)
        var out = [Double](repeating: 0, count: count)
        var live = false
        var until = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            // The arc catches and lets go at random.
            if t >= until {
                live.toggle()
                until = t + (live ? 0.05 + 0.22 * abs(random.next()) : 0.02 + 0.09 * abs(random.next()))
            }
            let hum = sin(2 * Double.pi * 100 * k * t) > 0 ? 1.0 : -1.0
            let buzz = hum * 0.5 + sin(2 * Double.pi * 200 * k * t) * 0.3
            let crackle = spit.run(random.next()) * 3
            let gate = live ? 1.0 : 0.04
            out[i] = tanh((buzz + crackle * (0.6 + 0.4 * hum)) * gate * 1.6)
        }
        return out
    }

    private static func flood(seed: UInt64, k: Double) -> [Double] {
        let length = 4.0
        let shapes = [(90.0, 1.0), (520.0, 0.8), (1300.0, 1.0), (2800.0, 1.0)]
        var bubble = Noise(seed: 89 + seed)
        var churn = 0.5, target = 0.5, next = 0.0
        return bands(shapes, length: length, seed: 83 + seed, k: k) { band, t in
            if band == 0, t >= next {
                target = 0.3 + 0.7 * abs(bubble.next())
                next = t + 0.05 + 0.04 * abs(bubble.next())
            }
            if band == 0 { churn += (target - churn) * 0.002 }
            let surge = t < 1.6 ? pow(t / 1.6, 1.4) : exp(-(t - 1.6) / 1.5)
            switch band {
            case 0: return 2.2 * surge
            case 1: return 1.4 * surge * churn
            case 2: return 1.0 * surge * churn
            default: return 0.7 * surge * surge
            }
        }
    }

    // MARK: Things that set off a sprint

    /// A herd going past at full gallop. Each animal drums its own three-beat
    /// gallop at its own speed; the herd swells, peaks and thunders by, with the
    /// ground shaking under it, cattle bellowing and a bell clanking.
    private static func stampede(seed: UInt64, k: Double, v: Int) -> [Double] {
        let length = [5.2, 6.0, 4.6][v]
        let count = Int(length * sampleRate)
        var random = Noise(seed: 97 + seed)
        var out = [Double](repeating: 0, count: count)
        func herd(_ t: Double) -> Double {
            let peak = length * 0.45
            return t < peak ? pow(t / peak, 1.3) : exp(-(t - peak) / (length * 0.3))
        }
        // Hooves.
        for _ in 0..<([9, 11, 8][v]) {
            let stride = 0.34 + 0.1 * abs(random.next())
            let weight = 0.5 + 0.5 * abs(random.next())
            let thud = (58 + 40 * abs(random.next())) * k
            var t = 0.4 * abs(random.next())
            while t < length - 0.3 {
                // Three quick beats, then the leap.
                for (beat, gap) in [0.0, 0.09, 0.2].enumerated() {
                    let start = Int((t + gap + 0.012 * random.next()) * sampleRate)
                    let hit = weight * herd(t) * (beat == 2 ? 1.0 : 0.7)
                    for offset in 0..<Int(0.12 * sampleRate) where start + offset < count && start + offset >= 0 {
                        let since = Double(offset) / sampleRate
                        out[start + offset] += hit * (
                            sin(2 * Double.pi * thud * since) * exp(-since / 0.035)
                                + 0.35 * random.next() * exp(-since / 0.006)
                        )
                    }
                }
                t += stride * (1 + 0.06 * random.next())
            }
        }
        // The ground.
        let ground = bands([(48.0, 1.0), (95.0, 1.2), (700.0, 0.8)], length: length, seed: 101 + seed, k: k) { band, t in
            [5.0, 3.0, 0.25][band] * herd(t)
        }
        for i in 0..<count { out[i] = out[i] * 0.5 + ground[i] }
        // Bellowing: a buzzing voice that slides up and falls away, shaped like "mooo".
        let calls: [(start: Double, length: Double, pitch: Double)] = [
            [(0.5, 1.0, 118), (2.0, 1.3, 96), (3.4, 0.9, 132)],
            [(0.3, 1.4, 92), (1.9, 0.8, 140), (3.0, 1.2, 108), (4.4, 1.0, 124)],
            [(0.9, 1.1, 128), (2.5, 1.4, 100)]
        ][v]
        for call in calls {
            var low = Filter(frequency: 330 * k, q: 4), mid = Filter(frequency: 760 * k, q: 4), nose = Filter(frequency: 2300 * k, q: 6)
            var phase = 0.0
            let start = Int(call.start * sampleRate)
            for offset in 0..<Int(call.length * sampleRate) where start + offset < count {
                let x = Double(offset) / (call.length * sampleRate)
                let glide = x < 0.25 ? 0.8 + 0.5 * (x / 0.25) : 1.3 - 0.45 * ((x - 0.25) / 0.75)
                let now = Double(offset) / sampleRate
                phase += call.pitch * k * glide * (1 + 0.02 * sin(2 * Double.pi * 6 * now)) / sampleRate
                let buzz = 2 * (phase - phase.rounded(.down)) - 1 + 0.15 * random.next()
                let voice = low.run(buzz) * 1.2 + mid.run(buzz) * (0.4 + 0.8 * x) + nose.run(buzz) * 0.25
                let shape = min(1, x / 0.08) * min(1, (1 - x) / 0.25)
                out[start + offset] += voice * shape * 2.6 * (0.5 + 0.5 * herd(call.start))
            }
        }
        // A bell on one of them, clanking as it runs.
        var t = 0.7
        while t < length - 0.8 {
            let start = Int(t * sampleRate)
            let loud = 0.35 * herd(t)
            for offset in 0..<Int(0.25 * sampleRate) where start + offset < count {
                let since = Double(offset) / sampleRate
                let clank = sin(2 * Double.pi * 587 * k * since) + 0.7 * sin(2 * Double.pi * 845 * k * since)
                    + 0.4 * sin(2 * Double.pi * 1310 * k * since)
                out[start + offset] += loud * clank * exp(-since / 0.06)
            }
            t += 0.3 + 0.12 * abs(random.next())
        }
        return out.map { tanh($0 * 1.4) }
    }

    private static func carAlarm(k: Double, v: Int) -> [Double] {
        let length = [3.2, 3.8, 2.6][v]
        let count = Int(length * sampleRate)
        var out = [Double](repeating: 0, count: count)
        var phase = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let frequency: Double
            switch v {
            case 0:
                // Fast rising whoops.
                frequency = 900 + 900 * (t * 5).truncatingRemainder(dividingBy: 1)
            case 1:
                // The two-tone honk.
                frequency = Int(t / 0.25) % 2 == 0 ? 1100 : 0
            default:
                // Falling sweeps.
                frequency = 1900 - 900 * (t * 3.5).truncatingRemainder(dividingBy: 1)
            }
            guard frequency > 0 else { continue }
            phase += frequency * k / sampleRate
            let angle = 2 * Double.pi * phase
            out[i] = tanh((sin(angle) + 0.5 * sin(2 * angle) + 0.3 * sin(3 * angle)) * 1.8)
        }
        return out
    }

    private static func beam(k: Double, v: Int) -> [Double] {
        let length = [3.6, 4.2, 3.0][v]
        let count = Int(length * sampleRate)
        var out = [Double](repeating: 0, count: count)
        var low = 0.0, high = 0.0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let x = t / length
            // Two tones climbing together, a tense interval apart, throbbing faster as they rise.
            let base = (70 + 260 * x * x) * k
            low += base / sampleRate
            high += base * [2.83, 3.0, 2.67][v] / sampleRate
            let throb = 0.55 + 0.45 * sin(2 * Double.pi * (4 + 14 * x) * t)
            let hum = sin(2 * Double.pi * low) + 0.5 * sin(4 * Double.pi * low) + 0.6 * sin(2 * Double.pi * high)
            out[i] = tanh(hum * 1.3) * throb * min(1, x / 0.15)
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

    /// Levels a sound made to repeat, and blends its end into its start so the
    /// repeat can't be heard.
    private static func finishLoop(length: Double, make: (Double) -> [Double]) -> [Float] {
        let overlap = 1.0
        let raw = make(length + overlap)
        let count = Int(length * sampleRate), blend = Int(overlap * sampleRate)
        var out = Array(raw[0..<count])
        for i in 0..<blend {
            let mix = Double(i) / Double(blend)
            out[i] = raw[i] * mix + raw[count + i] * (1 - mix)
        }
        let peak = out.map { abs($0) }.max() ?? 1
        let scale = peak > 0 ? 0.8 / peak : 0
        return out.map { Float($0 * scale) }
    }

    /// The sound packed as a WAV file, ready to hand to an audio player.
    static func wav(for sound: AlertSound, version: Int = 0) -> Data {
        let pcm = samples(for: sound, version: version).map { Int16(max(-1, min(1, $0)) * 32_767) }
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
