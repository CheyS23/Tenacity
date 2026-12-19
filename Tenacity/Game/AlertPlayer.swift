import AVFoundation

/// Plays a mission's sound effects. Several can overlap: a siren doesn't cut off
/// the footsteps behind you. Each effect has a few versions, and one is picked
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
        let made = AlertSynth.wav(for: sound, version: version)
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

    /// - Parameters:
    ///   - volume: how loud it starts, 0 to 1.
    ///   - pan: -1 is the left ear, 1 the right, 0 both.
    ///   - dropsBack: starts loud, then sinks so the commentator can be heard over it.
    func play(_ sound: AlertSound, volume: Float = 0.6, pan: Float = 0, dropsBack: Bool = true) {
        let version = nextVersion(of: sound)
        let started = generation
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let data = self?.clip(sound, version) else { return }
            DispatchQueue.main.async {
                guard let self, self.generation == started, let player = try? AVAudioPlayer(data: data) else { return }
                try? AVAudioSession.sharedInstance().setActive(true)
                self.players[sound] = player
                player.volume = volume
                player.pan = pan
                player.play()
                if dropsBack { player.setVolume(volume * 0.3, fadeDuration: max(1.1, player.duration * 0.6)) }
                #if DEBUG
                print("[Alert] playing \(sound.rawValue) v\(version) at volume \(String(format: "%.2f", volume))")
                #endif
            }
        }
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
