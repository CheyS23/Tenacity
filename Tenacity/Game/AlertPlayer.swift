import AVFoundation

/// Plays a mission's sound effects. Several can overlap: a siren doesn't cut off
/// the footsteps behind you.
final class AlertPlayer {
    private var clips: [AlertSound: Data] = [:]
    private var players: [AlertSound: AVAudioPlayer] = [:]

    /// - Parameters:
    ///   - volume: how loud it starts, 0 to 1.
    ///   - pan: -1 is the left ear, 1 the right, 0 both.
    ///   - dropsBack: starts loud, then sinks so the commentator can be heard over it.
    func play(_ sound: AlertSound, volume: Float = 0.6, pan: Float = 0, dropsBack: Bool = true) {
        let clip = clips[sound] ?? AlertSynth.wav(for: sound)
        clips[sound] = clip
        guard let player = try? AVAudioPlayer(data: clip) else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        players[sound] = player
        player.volume = volume
        player.pan = pan
        player.play()
        if dropsBack { player.setVolume(volume * 0.3, fadeDuration: 1.1) }
        #if DEBUG
        print("[Alert] playing \(sound.rawValue) at volume \(String(format: "%.2f", volume))")
        #endif
    }

    func stop() {
        players.values.forEach { $0.stop() }
        players = [:]
    }
}
