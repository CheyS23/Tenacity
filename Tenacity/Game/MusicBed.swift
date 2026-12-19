import AVFoundation

/// The score under a run. Plays the mission's generated music, drops back while
/// the commentator talks, and builds as the chaser closes in.
final class MusicBed {
    /// The runner's choice, remembered between runs. On unless they turn it off.
    static var isEnabled: Bool {
        get { UserDefaults.standard.object(forKey: "music.enabled") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "music.enabled") }
    }

    /// True when another app, such as Spotify or Apple Music, is already playing.
    static var runnerHasOwnMusic: Bool { AVAudioSession.sharedInstance().isOtherAudioPlaying }

    /// Whether a new run should start with the mission's score: only if the runner
    /// wants it and isn't already listening to something of their own.
    static var shouldPlay: Bool { isEnabled && !runnerHasOwnMusic }

    /// Volume with the commentator quiet, and while they are talking.
    private static let fullVolume: Float = 0.55
    private static let duckedVolume: Float = 0.16

    private let style: MusicStyle
    private let engine = AVAudioEngine()
    private let reverb = AVAudioUnitReverb()
    private var synth: MusicSynth?
    private var source: AVAudioSourceNode?
    private var shouldPlay = false
    private var isDucked = false
    private var observers: [NSObjectProtocol] = []

    init(missionID: String) {
        style = MusicStyle.style(for: missionID)
    }

    deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
        engine.stop()
    }

    /// 0 is calm, 1 is the chaser on your heels.
    var intensity: Float = 0 {
        didSet { synth?.intensity = min(1, max(0, intensity)) }
    }

    func setDucked(_ ducked: Bool) {
        isDucked = ducked
        synth?.gain = ducked ? Self.duckedVolume : Self.fullVolume
    }

    func start() {
        shouldPlay = true
        if source == nil { build() }
        run()
    }

    func pause() {
        shouldPlay = false
        engine.pause()
    }

    func resume() {
        shouldPlay = true
        run()
    }

    func stop() {
        shouldPlay = false
        engine.stop()
    }

    // MARK: Setup

    private func build() {
        try? AVAudioSession.sharedInstance().setActive(true)
        var sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
        if sampleRate < 8000 { sampleRate = 44100 }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else { return }

        let synth = MusicSynth(style: style, sampleRate: sampleRate)
        synth.intensity = min(1, max(0, intensity))
        synth.gain = isDucked ? Self.duckedVolume : Self.fullVolume
        self.synth = synth

        let source = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let left = buffers[0].mData?.assumingMemoryBound(to: Float.self)
            let right = buffers.count > 1 ? buffers[1].mData?.assumingMemoryBound(to: Float.self) : nil
            for frame in 0..<Int(frameCount) {
                let sample = synth.next()
                left?[frame] = sample.0
                right?[frame] = sample.1
            }
            return noErr
        }
        self.source = source

        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = style.space
        engine.attach(source)
        engine.attach(reverb)
        engine.connect(source, to: reverb, format: format)
        engine.connect(reverb, to: engine.mainMixerNode, format: format)

        // Come back after a phone call, or when headphones are plugged in or pulled out.
        let center = NotificationCenter.default
        observers.append(center.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            if raw == AVAudioSession.InterruptionType.ended.rawValue { self?.run() }
        })
        observers.append(center.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { [weak self] _ in
            self?.run()
        })
    }

    private func run() {
        guard shouldPlay, source != nil, !engine.isRunning else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        engine.prepare()
        do {
            try engine.start()
        } catch {
            #if DEBUG
            print("[Music] could not start: \(error.localizedDescription)")
            #endif
        }
        #if DEBUG
        if engine.isRunning { print("[Music] playing") }
        #endif
    }
}
