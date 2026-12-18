import SwiftUI

struct BriefingView: View {
    let mission: Mission
    /// Called with the mission length in meters and whether this is a demo run.
    let onStart: (Double, Bool) -> Void

    @StateObject private var sampleVoice = Commentator()
    @ObservedObject private var ai = AIVoiceService.shared
    @State private var lengthInUnits: Double = 3
    @State private var isDemo = BriefingView.runningInSimulator
    @State private var voices: [VoiceOption] = []
    /// The chosen voice: a built-in voice's identifier, or "ai:" plus an AI voice's.
    @State private var selectedVoice = ""
    @State private var tone = VoiceTone.natural
    @State private var showAISettings = false
    @State private var scene = SceneSetting.saved
    @State private var terrain = Terrain.saved
    @State private var useMiles = Units.useMiles
    @State private var musicOn = MusicBed.isEnabled
    @State private var isPremium = Premium.isUnlocked

    private let lengths: [Double] = [1, 2, 3, 5, 10]
    private let voiceColumns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    private static var runningInSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    private var goal: Double { lengthInUnits * Units.metersPerUnit }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                voicePicker
                howItWorks
                premiumCard
                scenePicker
                terrainPicker
                musicToggle
                lengthPicker
                demoToggle
            }
            .padding(20)
        }
        .background(MissionBackdrop(mission: mission))
        .safeAreaInset(edge: .bottom) { startBar }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            voices = VoiceCatalog.options()
            tone = VoiceCatalog.tone(for: mission)
            loadSelection()
        }
        .onChange(of: ai.status) { _, _ in loadSelection() }
        .onDisappear { sampleVoice.stop() }
        .sheet(isPresented: $showAISettings) {
            AIVoiceSettingsView()
        }
    }

    // MARK: Voice

    private var usingAIVoice: Bool { selectedVoice.hasPrefix("ai:") }

    private func loadSelection() {
        if ai.isConnected, let id = VoiceCatalog.aiVoiceID(for: mission), ai.voices.contains(where: { $0.id == id }) {
            selectedVoice = "ai:" + id
        } else {
            selectedVoice = VoiceCatalog.voice(for: mission)?.identifier ?? ""
        }
    }

    /// Speaks one of the mission's lines in the currently chosen voice and tone.
    private func playSample(_ kind: LineKind) {
        sampleVoice.stop()
        sampleVoice.configure(for: mission)
        let line = sampleVoice.line(kind, mission: mission, values: [
            "goal": Units.spokenDistance(goal),
            "seconds": "20"
        ])
        sampleVoice.speak(line, priority: .high, delivery: kind.delivery)
    }

    /// Saves the tone and plays a sample whenever the runner changes it.
    private var toneChoice: Binding<VoiceTone> {
        Binding(
            get: { tone },
            set: { newTone in
                tone = newTone
                VoiceCatalog.setTone(newTone, for: mission)
                playSample(.sprintStart)
            }
        )
    }

    private var voicePicker: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("COMMENTATOR VOICE").font(.label).tracking(1.5).foregroundStyle(Theme.dim)

            if ai.isConnected {
                aiVoices
                Label("Built-in voices", systemImage: "iphone")
                    .font(.footnote.weight(.bold))
                    .padding(.top, 6)
            }

            ForEach(VoiceOption.Group.allCases, id: \.self) { group in
                let options = voices.filter { $0.group == group }
                if !options.isEmpty {
                    voiceGroup(group.rawValue) {
                        ForEach(options) { option in
                            voiceChip(
                                key: option.id,
                                name: option.name,
                                detail: option.accent,
                                badge: option.isHighQuality ? "HD" : nil,
                                kind: "\(group.rawValue.lowercased()) voice"
                            ) {
                                VoiceCatalog.setVoice(option.id, for: mission)
                            }
                        }
                    }
                }
            }

            if !usingAIVoice {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tone")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.dim)
                    Picker("Tone", selection: toneChoice) {
                        ForEach(VoiceTone.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }

            Button {
                sampleVoice.stop()
                showAISettings = true
            } label: {
                Label(ai.isConnected ? "AI voice settings" : "Add AI voices", systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(mission.accent.opacity(0.35), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            Text(ai.isConnected
                 ? "Tap a voice to hear it call a sprint. AI voices use your ElevenLabs credits the first time each line is spoken; after that the line is saved on this phone."
                 : "Tap a voice to hear it call a sprint. AI voices are far more expressive and need an ElevenLabs account.")
                .font(.footnote)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    /// The voices from the runner's ElevenLabs account, grouped like the built-in ones.
    private var aiVoices: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("AI voices", systemImage: "sparkles")
                .font(.footnote.weight(.bold))
            ForEach(["female", "male", ""], id: \.self) { gender in
                let options = ai.voices.filter { voice in
                    gender.isEmpty ? !["female", "male"].contains(voice.gender) : voice.gender == gender
                }
                if !options.isEmpty {
                    voiceGroup(gender.isEmpty ? "Other" : gender.capitalized) {
                        ForEach(options) { voice in
                            voiceChip(
                                key: "ai:" + voice.id,
                                name: voice.name,
                                detail: [voice.accent, voice.detail].filter { !$0.isEmpty }.joined(separator: " · "),
                                badge: "AI",
                                kind: "AI voice"
                            ) {
                                VoiceCatalog.setAIVoice(voice.id, for: mission)
                            }
                        }
                    }
                }
            }
        }
    }

    private func voiceGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.dim)
            LazyVGrid(columns: voiceColumns, spacing: 8) {
                content()
            }
        }
    }

    private func voiceChip(
        key: String,
        name: String,
        detail: String,
        badge: String?,
        kind: String,
        save: @escaping () -> Void
    ) -> some View {
        let selected = key == selectedVoice
        return Button {
            selectedVoice = key
            save()
            playSample(.sprintStart)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(name).font(.subheadline.weight(.bold)).lineLimit(1)
                    if let badge {
                        Text(badge)
                            .font(.system(size: 9, weight: .heavy))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(lineWidth: 1))
                    }
                }
                Text(detail.isEmpty ? " " : detail).font(.caption).opacity(0.7).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .foregroundStyle(selected ? Color.black : Color.white)
            .background(
                selected ? Color.white : Color.white.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name), \(detail), \(kind)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: mission.symbol)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(mission.accent)
            Text(mission.title).font(.display(36))
            Text(mission.brief)
                .font(.body)
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            Button {
                if sampleVoice.isSpeaking {
                    sampleVoice.stop()
                } else {
                    playSample(.intro)
                }
            } label: {
                Label(
                    sampleVoice.isSpeaking ? "Stop" : "Hear \(mission.commentator)",
                    systemImage: sampleVoice.isSpeaking ? "stop.fill" : "play.fill"
                )
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.white.opacity(0.14), in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("HOW IT PLAYS").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            rule(mission.chaserSymbol, "Stay ahead of \(mission.chaser)",
                 "It matches the pace you settle into. Slow down and it closes in; get caught and you lose loot.")
            rule(mission.lootSymbol, "Collect \(mission.loot)",
                 "You pick them up as you cover ground. Hold a steady pace to build a multiplier up to ×5.")
            rule("bolt.heart.fill", "Beat the sprints",
                 "Every few minutes an obstacle appears. Sprint for 20 seconds to clear it and earn a bonus.")
            rule("hourglass", "Spend \(mission.loot) to buy time",
                 "\(PowerUp.slow.cost) slows \(mission.chaser) for \(isPremium ? "a minute" : "15 seconds"). \(PowerUp.freeze.cost) is a full stop. After one ends, they recharge for 3 minutes.")
        }
        .card()
    }

    private func rule(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(mission.accent)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Saves the setting and plays the opening line as it will now be told.
    private var sceneChoice: Binding<SceneSetting> {
        Binding(
            get: { scene },
            set: { newScene in
                scene = newScene
                SceneSetting.saved = newScene
                playSample(.intro)
            }
        )
    }

    private var scenePicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("STORY SETTING").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
                Spacer()
                Label(scene.timeOfDay.label, systemImage: scene.timeOfDay.symbol)
                    .font(.footnote.weight(.semibold))
            }
            Picker("Story setting", selection: sceneChoice) {
                ForEach(SceneSetting.allCases) { option in
                    Text(option.label).tag(option)
                }
            }
            .pickerStyle(.segmented)
            Text("The story changes with the light: what you run past, how \(mission.commentator.components(separatedBy: ",").first ?? "the commentator") greets you, what's out there with you. Auto follows the clock, with night from 7 pm to 6 am.")
                .font(.footnote)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    /// Saves the terrain and plays one of its obstacles being called.
    private var terrainChoice: Binding<Terrain> {
        Binding(
            get: { terrain },
            set: { newTerrain in
                terrain = newTerrain
                Terrain.saved = newTerrain
                playSample(.sprintStart)
            }
        )
    }

    private var terrainPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TERRAIN").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
                Spacer()
                Label(terrain.label, systemImage: terrain.symbol)
                    .font(.footnote.weight(.semibold))
            }
            Picker("Terrain", selection: terrainChoice) {
                ForEach(Terrain.allCases) { option in
                    Text(option.label).tag(option)
                }
            }
            .pickerStyle(.segmented)
            Text("Sprint from: " + mission.obstacles(on: terrain).map { $0.name.lowercased() }.joined(separator: ", ") + ".")
                .font(.footnote.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text("The terrain changes what gets in your way and what \(mission.commentator.components(separatedBy: ",").first ?? "the commentator") has to say about it. It doesn't make the run harder or easier.")
                .font(.footnote)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    /// Saves the choice; every distance and pace in the app follows it.
    private var unitChoice: Binding<Bool> {
        Binding(
            get: { useMiles },
            set: { miles in
                useMiles = miles
                Units.useMiles = miles
            }
        )
    }

    private var lengthPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("MISSION LENGTH").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
                Spacer()
                Picker("Distance units", selection: unitChoice) {
                    Text("km").tag(false)
                    Text("miles").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
            }
            HStack(spacing: 8) {
                ForEach(lengths, id: \.self) { length in
                    let selected = length == lengthInUnits
                    Button {
                        lengthInUnits = length
                    } label: {
                        VStack(spacing: 0) {
                            Text("\(Int(length))").font(.display(22))
                            Text(Units.abbreviation).font(.caption2.weight(.semibold)).opacity(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(selected ? Color.black : Color.white)
                        .background(
                            selected ? Color.white : Color.white.opacity(0.08),
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(Int(length)) \(Units.unitWord(length))")
                }
            }
        }
        .card()
    }

    /// Stands in for the paid upgrade until real purchases exist.
    private var premiumCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: isPremium ? "crown.fill" : "lock.fill")
                    .foregroundStyle(isPremium ? Color.yellow : Theme.dim)
                Text("PREMIUM").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            }
            Toggle(isOn: $isPremium) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("One-minute power-ups").font(.subheadline.weight(.semibold))
                    Text("Slow and Stop hold \(mission.chaser) off for a full minute instead of 15 seconds, at the same price.")
                        .font(.footnote)
                        .foregroundStyle(Theme.dim)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(.yellow)
            .onChange(of: isPremium) { _, unlocked in Premium.isUnlocked = unlocked }
            Text("Preview: payments aren't built yet, so this switch stands in for buying the upgrade.")
                .font(.caption)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private var musicToggle: some View {
        Toggle(isOn: $musicOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Mission music").font(.subheadline.weight(.semibold))
                Text("A score for this mission that builds as \(mission.chaser) closes in. Turn it off to keep your own music playing.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(mission.accent)
        .onChange(of: musicOn) { _, isOn in MusicBed.isEnabled = isOn }
        .card()
    }

    private var demoToggle: some View {
        Toggle(isOn: $isDemo) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Demo run").font(.subheadline.weight(.semibold))
                Text("Try it at your desk. A slider stands in for your legs, and events come faster.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(mission.accent)
        .card()
    }

    private var startBar: some View {
        Button {
            sampleVoice.stop()
            onStart(goal, isDemo)
        } label: {
            Text(isDemo ? "Start demo" : "Start mission")
                .font(.display(20))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(.white, in: Capsule())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }
}
