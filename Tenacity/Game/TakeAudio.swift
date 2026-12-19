import AVFoundation

/// Cleans up a raw microphone recording so it can stand in for a spoken line:
/// the silence before and after is cut off, so an urgent line starts the instant
/// it is needed, and the level is evened out so every take is as loud as the next.
enum TakeAudio {
    enum Problem: Error {
        /// The file couldn't be read back.
        case unreadable
        /// Nothing louder than room noise was recorded.
        case silent
    }

    /// What the microphone is recorded as: plain uncompressed mono, so a take
    /// can be trimmed exactly.
    static let recorderSettings: [String: Any] = [
        AVFormatIDKey: kAudioFormatLinearPCM,
        AVSampleRateKey: 24_000,
        AVNumberOfChannelsKey: 1,
        AVLinearPCMBitDepthKey: 16,
        AVLinearPCMIsFloatKey: false,
        AVLinearPCMIsBigEndianKey: false
    ]

    /// Trims the quiet at both ends and brings the loudest moment up to just
    /// under full volume. Returns nil if there was nothing to hear.
    static func tidy(_ samples: [Float], rate: Double) -> [Float]? {
        let peak = samples.reduce(Float(0)) { max($0, abs($1)) }
        guard peak >= 0.02 else { return nil }
        let threshold = max(0.015, peak * 0.06)
        guard let first = samples.firstIndex(where: { abs($0) > threshold }),
              let last = samples.lastIndex(where: { abs($0) > threshold }) else { return nil }
        // Keep a sliver before the first sound and the tail of the last word.
        let from = max(0, first - Int(rate * 0.06))
        let to = min(samples.count, last + Int(rate * 0.2))
        guard to - from > Int(rate * 0.15) else { return nil }
        let gain = min(0.9 / peak, 6)
        var result = samples[from..<to].map { $0 * gain }
        // Ease in and out so the cut can't click.
        let fade = min(Int(rate * 0.01), result.count / 2)
        for index in 0..<fade {
            let amount = Float(index) / Float(fade)
            result[index] *= amount
            result[result.count - 1 - index] *= amount
        }
        return result
    }

    /// Reads a raw recording, tidies it and writes it where takes are kept.
    /// Returns how long the finished take is, in seconds.
    @discardableResult
    static func save(recording source: URL, to destination: URL) throws -> TimeInterval {
        let file = try AVAudioFile(forReading: source)
        let format = file.processingFormat
        guard file.length > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length)) else {
            throw Problem.unreadable
        }
        try file.read(into: buffer)
        guard let channel = buffer.floatChannelData?[0] else { throw Problem.unreadable }
        let samples = Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
        guard let tidied = tidy(samples, rate: format.sampleRate) else { throw Problem.silent }

        var settings = recorderSettings
        settings[AVSampleRateKey] = format.sampleRate
        try FileManager.default.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? FileManager.default.removeItem(at: destination)
        do {
            let writer = try AVAudioFile(forWriting: destination, settings: settings)
            guard let out = AVAudioPCMBuffer(pcmFormat: writer.processingFormat, frameCapacity: AVAudioFrameCount(tidied.count)),
                  let target = out.floatChannelData?[0] else { throw Problem.unreadable }
            out.frameLength = AVAudioFrameCount(tidied.count)
            tidied.withUnsafeBufferPointer { target.update(from: $0.baseAddress!, count: tidied.count) }
            try writer.write(from: out)
        }
        return Double(tidied.count) / format.sampleRate
    }
}
