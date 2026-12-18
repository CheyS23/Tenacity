import SwiftUI

/// Where the runner connects their own ElevenLabs account for AI voices.
struct AIVoiceSettingsView: View {
    @ObservedObject private var ai = AIVoiceService.shared
    @Environment(\.dismiss) private var dismiss
    @State private var key = ""

    private var isConnecting: Bool { ai.status == .connecting }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("AI voices act the lines instead of reading them: they shout when it's urgent, laugh when you nail a sprint, and stay dry when the character is. They come from ElevenLabs and use your own account.")
                        .font(.subheadline)
                }

                if ai.isConnected {
                    Section("Account") {
                        Label("Connected · \(ai.voices.count) voices", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Button("Disconnect", role: .destructive) {
                            ai.disconnect()
                        }
                    }
                } else {
                    Section {
                        SecureField("Paste your API key", text: $key)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Button(isConnecting ? "Connecting…" : "Connect") {
                            let entered = key
                            Task {
                                await ai.connect(key: entered)
                                if ai.isConnected { key = "" }
                            }
                        }
                        .disabled(key.trimmingCharacters(in: .whitespaces).isEmpty || isConnecting)
                    } header: {
                        Text("ElevenLabs API key")
                    } footer: {
                        Text("Create a key at elevenlabs.io under Developers › API Keys. It is stored in this phone's keychain and sent only to ElevenLabs.")
                    }

                    if case .failed(let message) = ai.status {
                        Section {
                            Label(message, systemImage: "exclamationmark.triangle.fill")
                                .foregroundStyle(.red)
                        }
                    }
                }

                Section("Good to know") {
                    note("creditcard", "Each new line uses credits from your ElevenLabs plan. Lines are saved on this phone after the first time, so repeats are free.")
                    note("wifi", "New lines need a data connection during the run. If one is slow or unavailable, the built-in voice says that line instead.")
                    note("person.wave.2", "Pick a voice for each commentator on the mission screen once you're connected.")
                }
            }
            .navigationTitle("AI voices")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func note(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text).font(.footnote)
        } icon: {
            Image(systemName: symbol)
        }
    }
}
