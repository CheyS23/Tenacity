import Combine
import CryptoKit
import Foundation

/// A voice from the runner's ElevenLabs account.
struct AIVoice: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    /// "female", "male", or empty when the service doesn't say.
    let gender: String
    let accent: String
    let detail: String
}

/// One line to generate: the words (with any performance direction in square
/// brackets), who says them, and how.
struct AISpeechRequest {
    let text: String
    let voiceID: String
    /// Lower is more emotional and varied; higher is steadier.
    let stability: Double
    /// How far to exaggerate the voice's style.
    let style: Double
    /// 1 is the voice's normal speed.
    let speed: Double
}

enum AIVoiceError: LocalizedError {
    case notConnected
    case server(code: Int, message: String)
    case badResponse

    var errorDescription: String? {
        switch self {
        case .notConnected:
            return "No ElevenLabs key is saved."
        case .server(let code, let message):
            if !message.isEmpty { return "ElevenLabs: \(message)" }
            if code == 401 { return "ElevenLabs didn't accept that key. Check it and try again." }
            if code == 429 { return "ElevenLabs is rate-limiting this account, or its credits have run out." }
            return "ElevenLabs returned an error (\(code))."
        case .badResponse:
            return "ElevenLabs sent back something unexpected."
        }
    }
}

/// Talks to ElevenLabs: lists the account's voices and turns lines into audio.
///
/// Every generated clip is kept on the phone, so a line that has been spoken once
/// (in the same voice and mood) never costs credits or needs a connection again.
final class AIVoiceService: ObservableObject {
    static let shared = AIVoiceService()

    enum Status: Equatable {
        case notConnected, connecting, connected
        case failed(String)
    }

    @Published private(set) var voices: [AIVoice] = []
    @Published private(set) var status = Status.notConnected

    /// The expressive real-time model, which follows directions like [excited].
    private static let expressiveModel = "eleven_v4_turbo"
    /// Used if the account can't use the expressive model. It reads directions
    /// aloud instead of acting on them, so they are stripped first.
    private static let plainModel = "eleven_flash_v2_5"

    private static let keyName = "elevenlabs-api-key"
    private static let voicesKey = "ai.voices"
    private static let host = "https://api.elevenlabs.io"

    private let cacheFolder: URL
    private let session: URLSession
    private let lock = NSLock()
    private var usePlainModel = false
    private var prefetchTask: Task<Void, Never>?

    private init() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        cacheFolder = caches.appendingPathComponent("ai-voice", isDirectory: true)
        try? FileManager.default.createDirectory(at: cacheFolder, withIntermediateDirectories: true)

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 12
        configuration.waitsForConnectivity = false
        session = URLSession(configuration: configuration)

        if let data = UserDefaults.standard.data(forKey: Self.voicesKey),
           let saved = try? JSONDecoder().decode([AIVoice].self, from: data) {
            voices = saved
        }
        if apiKey != nil && !voices.isEmpty {
            status = .connected
        }
    }

    var isConnected: Bool { status == .connected }

    private var apiKey: String? { Keychain.get(Self.keyName) }

    // MARK: Account

    /// Checks a key by listing the account's voices, and saves it if that works.
    func connect(key: String) async {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        await update(status: .connecting)
        do {
            let list = try await fetchVoices(key: trimmed)
            guard !list.isEmpty else {
                await update(status: .failed("That key works, but the account has no voices to use."))
                return
            }
            Keychain.set(trimmed, for: Self.keyName)
            if let data = try? JSONEncoder().encode(list) {
                UserDefaults.standard.set(data, forKey: Self.voicesKey)
            }
            await update(status: .connected, voices: list)
        } catch {
            await update(status: .failed(error.localizedDescription))
        }
    }

    /// Forgets the key and the voice list. Clips already generated stay cached.
    func disconnect() {
        prefetchTask?.cancel()
        Keychain.set("", for: Self.keyName)
        UserDefaults.standard.removeObject(forKey: Self.voicesKey)
        voices = []
        status = .notConnected
    }

    private func update(status: Status, voices: [AIVoice]? = nil) async {
        await MainActor.run {
            if let voices { self.voices = voices }
            self.status = status
        }
    }

    private func fetchVoices(key: String) async throws -> [AIVoice] {
        struct Page: Decodable {
            struct Item: Decodable {
                let voiceID: String
                let name: String
                let labels: [String: String]
                let description: String

                enum CodingKeys: String, CodingKey {
                    case voiceID = "voice_id"
                    case name, labels, description
                }

                init(from decoder: Decoder) throws {
                    let container = try decoder.container(keyedBy: CodingKeys.self)
                    voiceID = try container.decode(String.self, forKey: .voiceID)
                    name = (try? container.decode(String.self, forKey: .name)) ?? "Voice"
                    labels = (try? container.decode([String: String].self, forKey: .labels)) ?? [:]
                    description = (try? container.decode(String.self, forKey: .description)) ?? ""
                }
            }
            let voices: [Item]
        }

        var request = URLRequest(url: URL(string: "\(Self.host)/v2/voices?page_size=100")!)
        request.setValue(key, forHTTPHeaderField: "xi-api-key")
        let data = try await send(request)
        guard let page = try? JSONDecoder().decode(Page.self, from: data) else {
            throw AIVoiceError.badResponse
        }
        return page.voices
            .map { item in
                AIVoice(
                    id: item.voiceID,
                    // "Daniel - Steady Broadcaster" → "Daniel"
                    name: item.name.components(separatedBy: " - ").first ?? item.name,
                    gender: (item.labels["gender"] ?? "").lowercased(),
                    accent: (item.labels["accent"] ?? "").capitalized,
                    detail: item.labels["descriptive"] ?? item.labels["description"] ?? ""
                )
            }
            .sorted { $0.name < $1.name }
    }

    // MARK: Speech

    /// A clip generated earlier, if there is one. Instant and free.
    func cachedAudio(for request: AISpeechRequest) -> Data? {
        try? Data(contentsOf: cacheURL(for: request))
    }

    /// The audio for a line: from the cache if possible, otherwise generated now.
    func audio(for request: AISpeechRequest) async throws -> Data {
        if let cached = cachedAudio(for: request) { return cached }
        guard let key = apiKey else { throw AIVoiceError.notConnected }
        let data = try await synthesize(request, key: key)
        try? data.write(to: cacheURL(for: request), options: .atomic)
        return data
    }

    /// Generates lines ahead of time, one after another, so they are ready the
    /// moment they are needed. Starting a new batch abandons the previous one.
    func prefetch(_ requests: [AISpeechRequest]) {
        prefetchTask?.cancel()
        prefetchTask = Task { [weak self] in
            for request in requests {
                guard let self = self, !Task.isCancelled else { return }
                if self.cachedAudio(for: request) != nil { continue }
                do {
                    _ = try await self.audio(for: request)
                } catch {
                    // No point hammering a service that is refusing us.
                    return
                }
            }
        }
    }

    private func synthesize(_ request: AISpeechRequest, key: String) async throws -> Data {
        let plain = plainModelOnly()

        if !plain {
            do {
                return try await generate(request, model: Self.expressiveModel, text: request.text, key: key)
            } catch AIVoiceError.server(let code, let message) where [400, 403, 404, 422].contains(code) {
                // This account or voice can't use the expressive model: use the
                // plain one for the rest of this session.
                print("[AIVoice] expressive model refused (\(code)): \(message). Using the plain model.")
                switchToPlainModel()
            }
        }
        return try await generate(request, model: Self.plainModel, text: Self.withoutDirections(request.text), key: key)
    }

    private func plainModelOnly() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return usePlainModel
    }

    private func switchToPlainModel() {
        lock.lock()
        defer { lock.unlock() }
        usePlainModel = true
    }

    private func generate(_ request: AISpeechRequest, model: String, text: String, key: String) async throws -> Data {
        var urlRequest = URLRequest(
            url: URL(string: "\(Self.host)/v1/text-to-speech/\(request.voiceID)?output_format=mp3_44100_64")!
        )
        urlRequest.httpMethod = "POST"
        urlRequest.setValue(key, forHTTPHeaderField: "xi-api-key")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("audio/mpeg", forHTTPHeaderField: "Accept")
        let body: [String: Any] = [
            "text": text,
            "model_id": model,
            "voice_settings": [
                "stability": request.stability,
                "similarity_boost": 0.75,
                "style": request.style,
                "use_speaker_boost": false,
                "speed": request.speed
            ]
        ]
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)
        let data = try await send(urlRequest)
        guard data.count > 500 else { throw AIVoiceError.badResponse }
        return data
    }

    /// Sends a request and returns the body, or throws the service's own message.
    private func send(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw AIVoiceError.badResponse }
        guard http.statusCode == 200 else {
            throw AIVoiceError.server(code: http.statusCode, message: Self.errorMessage(in: data))
        }
        return data
    }

    /// ElevenLabs errors look like {"detail": {"message": "..."}}.
    private static func errorMessage(in data: Data) -> String {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return "" }
        if let detail = object["detail"] as? [String: Any], let message = detail["message"] as? String {
            return message
        }
        if let detail = object["detail"] as? String { return detail }
        if let list = object["detail"] as? [[String: Any]], let message = list.first?["msg"] as? String {
            return message
        }
        return ""
    }

    /// "[excited] You made it!" → "You made it!"
    private static func withoutDirections(_ text: String) -> String {
        text.replacingOccurrences(of: #"\[[^\]]*\]\s*"#, with: "", options: .regularExpression)
    }

    private func cacheURL(for request: AISpeechRequest) -> URL {
        let key = "\(request.voiceID)|\(request.stability)|\(request.style)|\(request.speed)|\(request.text)"
        let digest = SHA256.hash(data: Data(key.utf8))
        let name = digest.map { String(format: "%02x", $0) }.joined()
        return cacheFolder.appendingPathComponent(name + ".mp3")
    }
}
