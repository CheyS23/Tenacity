import AVFoundation

/// Plays a mission's sound effects. Each one is heard on its own: the
/// commentator waits for it, and it is faded out if something urgent must be said. Each effect has a few versions, and one is picked
/// at random each time so the same clip isn't heard twice running.
final class AlertPlayer {
    private struct Key: Hashable {
        let sound: AlertSound
        let version: Int
    }

    private let lock = NSLock()
    private var clips: [Key: Data] = [:]
    private var players: [AlertSound: AVAudioPlayer] = [:]
    private var lastVersion: [AlertSound: Int] = [:]
    private var loopPlayer: AVAudioPlayer?
    private var loopSound: AlertSound?
    private var loopVolume: Float = 0
    /// Changes whenever everything is stopped, so a sound that was still being
    /// made doesn't start playing afterwards.
    private var generation = 0

    /// Makes these sounds ahead of time, off the main thread, so the first play
    /// of each one is instant.
    func prepare(_ sounds: [AlertSound]) {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            for sound in sounds {
                for version in 0..<sound.versions { _ = self?.clip(sound, version) }
            }
        }
    }

    private func clip(_ sound: AlertSound, _ version: Int) -> Data {
        let key = Key(sound: sound, version: version)
        lock.lock()
        let ready = clips[key]
        lock.unlock()
        if let ready { return ready }
        // A recording is read from its file; everything else is generated.
        let made = sound.recording(version).flatMap { try? Data(contentsOf: $0) }
            ?? AlertSynth.wav(for: sound, version: version % 3)
        lock.lock()
        clips[key] = made
        lock.unlock()
        return made
    }

    private func nextVersion(of sound: AlertSound) -> Int {
        guard sound.versions > 1 else { return 0 }
        var version = Int.random(in: 0..<sound.versions)
        if version == lastVersion[sound] { version = (version + 1) % sound.versions }
        lastVersion[sound] = version
        return version
    }

    /// Plays a sound once and says for how many seconds it will be heard, so
    /// the commentator can wait for it.
    /// - Parameters:
    ///   - volume: how loud it is, 0 to 1.
    ///   - pan: -1 is the left ear, 1 the right, 0 both.
    ///   - limit: the longest it may run; a longer sound is faded out by then.
    @discardableResult
    func play(_ sound: AlertSound, volume: Float = 0.6, pan: Float = 0, limit: TimeInterval? = nil) -> TimeInterval {
        let version = nextVersion(of: sound)
        let key = Key(sound: sound, version: version)
        lock.lock()
        let ready = clips[key]
        lock.unlock()
        if let ready { return start(ready, sound, version, volume: volume, pan: pan, limit: limit) }
        // Not made yet (rare: they are prepared before the run): make it now.
        let started = generation
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let data = self?.clip(sound, version) else { return }
            DispatchQueue.main.async {
                guard let self, self.generation == started else { return }
                self.start(data, sound, version, volume: volume, pan: pan, limit: limit)
            }
        }
        return limit ?? 3
    }

    @discardableResult
    private func start(_ data: Data, _ sound: AlertSound, _ version: Int, volume: Float, pan: Float, limit: TimeInterval?) -> TimeInterval {
        guard let player = try? AVAudioPlayer(data: data) else { return 0 }
        try? AVAudioSession.sharedInstance().setActive(true)
        players[sound] = player
        player.volume = volume
        player.pan = pan
        player.play()
        var heard = player.duration
        if let limit, heard > limit {
            heard = limit
            let fade = 0.45
            DispatchQueue.main.asyncAfter(deadline: .now() + limit - fade) { [weak player] in
                guard let player, player.isPlaying else { return }
                player.setVolume(0, fadeDuration: fade)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + limit + 0.05) { [weak player] in player?.stop() }
        }
        #if DEBUG
        print("[Alert] \(String(format: "%.1f", ProcessInfo.processInfo.systemUptime)) playing \(sound.rawValue) v\(version) at volume \(String(format: "%.2f", volume)) for \(String(format: "%.1f", heard)) s")
        #endif
        return heard
    }

    /// Fades out whatever is sounding, because something urgent has to be said.
    func hush(over fade: TimeInterval = 0.25) {
        for player in players.values where player.isPlaying {
            player.setVolume(0, fadeDuration: fade)
            DispatchQueue.main.asyncAfter(deadline: .now() + fade + 0.05) { [weak player] in player?.stop() }
        }
        #if DEBUG
        print("[Alert] \(String(format: "%.1f", ProcessInfo.processInfo.systemUptime)) hushed for the commentator")
        #endif
    }

    // MARK: The weather under a run

    /// Starts a sound that repeats until stopped, fading it in.
    func startLoop(_ sound: AlertSound, volume: Float) {
        guard loopSound != sound || loopPlayer == nil else {
            setLoopVolume(volume)
            resumeLoop()
            return
        }
        stopLoop()
        loopSound = sound
        loopVolume = volume
        let started = generation
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let data = self?.clip(sound, 0) else { return }
            DispatchQueue.main.async {
                guard let self, self.generation == started, self.loopSound == sound,
                      let player = try? AVAudioPlayer(data: data) else { return }
                player.numberOfLoops = -1
                player.volume = 0
                player.play()
                player.setVolume(self.loopVolume, fadeDuration: 2)
                self.loopPlayer = player
                #if DEBUG
                print("[Alert] looping \(sound.rawValue) at volume \(String(format: "%.2f", self.loopVolume))")
                #endif
            }
        }
    }

    func setLoopVolume(_ volume: Float, fade: TimeInterval = 0.4) {
        loopVolume = volume
        loopPlayer?.setVolume(volume, fadeDuration: fade)
    }

    func pauseLoop() { loopPlayer?.pause() }

    func resumeLoop() {
        guard let loopPlayer, !loopPlayer.isPlaying else { return }
        loopPlayer.play()
    }

    func stopLoop() {
        loopPlayer?.stop()
        loopPlayer = nil
        loopSound = nil
    }

    func stop() {
        generation += 1
        players.values.forEach { $0.stop() }
        players = [:]
        stopLoop()
    }
}
