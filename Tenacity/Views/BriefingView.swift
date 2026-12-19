import SwiftUI

struct BriefingView: View {
    let mission: Mission
    /// Called with the mission length in meters, whether this is a demo run,
    /// and the local weather if it was looked up.
    let onStart: (Double, Bool, LocalWeather?) -> Void

    @StateObject private var sampleVoice = Commentator()
    @ObservedObject private var ai = AIVoiceService.shared
    @State private var lengthInUnits: Double = 3
    @State private var isDemo = BriefingView.runningInSimulator
    /// The chosen voice: a built-in voice's identifier, or "ai:" plus an AI voice's.
    @State private var selectedVoice = ""
    @State private var tone = VoiceTone.natural
    @State private var showAISettings = false
    @State private var showStudio = false
    /// The weather where the runner is, if they asked for it.
    @StateObject private var sky = WeatherLookup()
    @State private var town = ""
    @FocusState private var typingTown: Bool
    @State private var takeCount = 0
    @State private var scene = SceneSetting.saved
    @State private var useMiles = Units.useMiles
    @State private var musicOn = MusicBed.isEnabled
    @State private var alertsOn = AlertSound.isEnabled
    @State private var obstacleSoundsOn = Obstacle.soundsEnabled
    /// True when this screen was opened from a friend's invite link.
    @State private var invited = false
    private let alertSample = AlertPlayer()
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
                if invited { inviteBanner }
                voicePicker
                howItWorks
                premiumCard
                scenePicker
                obstacleCard
                musicToggle
                if !mission.alerts.isEmpty { alertToggle }
                lengthPicker
                weatherCard
                inviteCard
                demoToggle
            }
            .padding(20)
        }
        .background(MissionBackdrop(mission: mission))
        .safeAreaInset(edge: .bottom) { startBar }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            tone = VoiceCatalog.tone(for: mission)
            takeCount = VoiceTakes.count(missionID: mission.id)
            loadSelection()
            applyInvite()
        }
        .onChange(of: ai.status) { _, _ in loadSelection() }
        .onDisappear {
            sampleVoice.stop()
            alertSample.stop()
        }
        .sheet(isPresented: $showAISettings) {
            AIVoiceSettingsView()
        }
        .sheet(isPresented: $showStudio, onDismiss: { takeCount = VoiceTakes.count(missionID: mission.id) }) {
            VoiceStudioView(mission: mission, time: scene.timeOfDay)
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

            HStack(spacing: 8) {
                ForEach([VoiceOption.Group.female, .male], id: \.self) { group in
                    if let voice = VoiceCatalog.voice(for: group) {
                        voiceChip(
                            key: voice.identifier,
                            name: group.rawValue,
                            detail: "English",
                            badge: nil,
                            kind: "voice"
                        ) {
                            VoiceCatalog.setGroup(group, for: mission)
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

            Button {
                sampleVoice.stop()
                alertSample.stop()
                showStudio = true
            } label: {
                Label(takeCount > 0 ? "Your voice: \(takeCount) \(takeCount == 1 ? "line" : "lines") recorded" : "Record your own voice", systemImage: "mic.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            Text(ai.isConnected
                 ? "Tap a voice to hear it call a sprint. AI voices use your ElevenLabs credits the first time each line is spoken; after that the line is saved on this phone."
                 : "Tap a voice to hear it call a sprint. AI voices are far more expressive and need an ElevenLabs account. Or read the lines yourself: your recordings replace the voice for those lines.")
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
                 "What's chasing you matches the pace you settle into. Slow down and the gap closes; get caught and you lose loot.")
            rule(mission.lootSymbol, "Collect \(mission.loot)",
                 "You pick them up as you cover ground. Hold a steady pace to build a multiplier up to ×5.")
            rule("bolt.heart.fill", "Beat the sprints",
                 "Every few minutes an obstacle appears. Sprint for 20 seconds to clear it and earn a bonus.")
            rule("hourglass", "Spend \(mission.loot) to buy time",
                 "\(PowerUp.slow.cost) slows \(mission.chaser) for \(isPremium ? "a minute" : "15 seconds"). \(PowerUp.freeze.cost) is a full stop. After one ends, they recharge for 3 minutes. You get \(DailySupply.perDay(.slow)) free Slows and \(DailySupply.perDay(.freeze)) free Stops every day.")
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

    /// What sets off a sprint in this mission, and whether it is heard.
    private var obstacleCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("OBSTACLES").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            Text("Sprint from: " + mission.obstacles.map { $0.name.lowercased() }.joined(separator: ", ") + ".")
                .font(.footnote.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Toggle(isOn: $obstacleSoundsOn) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Obstacle sounds").font(.subheadline.weight(.bold))
                    Text("Each obstacle has its own sound as its sprint starts.")
                        .font(.footnote)
                        .foregroundStyle(Theme.dim)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(mission.accent)
            .onChange(of: obstacleSoundsOn) { _, isOn in
                Obstacle.soundsEnabled = isOn
                if !isOn { alertSample.stop() }
            }
            if obstacleSoundsOn {
                previewButton("Hear the obstacles", symbol: "ear.fill", sounds: mission.obstacles.compactMap(\.sound))
            }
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
                Text("A score for this mission that builds with \(mission.chaser) closing in. If your own music (Spotify, Apple Music or any other app) is already playing when you start, it keeps playing and this score stays off.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(mission.accent)
        .onChange(of: musicOn) { _, isOn in MusicBed.isEnabled = isOn }
        .card()
    }

    // MARK: Weather

    private var weatherCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WEATHER WHERE YOU RUN").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            if let weather = sky.weather {
                Text(sky.place ?? "Where you are").font(.subheadline.weight(.bold))
                Text(weather.summary).font(.footnote.weight(.semibold))
                Text(weather.advice).font(.footnote).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                Button {
                    sky.clear()
                } label: {
                    Text("Run without the weather")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Text("Optional. The commentator mentions the weather where you are, sprints come further apart in heat, rain or snow, and in the cold the first one waits until you're warm.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    TextField("Your town", text: $town)
                        .focused($typingTown)
                        .submitLabel(.search)
                        .onSubmit(lookUpTown)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button("Check", action: lookUpTown)
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .buttonStyle(.plain)
                        .disabled(town.trimmingCharacters(in: .whitespaces).isEmpty || sky.working)
                }
                Button {
                    typingTown = false
                    Task { await sky.lookUpHere() }
                } label: {
                    Label("Use where I am", systemImage: "location.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(sky.working)
                if sky.working {
                    HStack(spacing: 10) { ProgressView(); Text("Checking the weather.").font(.footnote) }
                }
                if let problem = sky.problem {
                    Text(problem).font(.footnote).fixedSize(horizontal: false, vertical: true)
                }
                Text("Weather data by Open-Meteo. It is sent the town you type, or your position rounded to about a kilometer. Nothing else leaves the phone.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    private func lookUpTown() {
        let wanted = town.trimmingCharacters(in: .whitespaces)
        guard !wanted.isEmpty else { return }
        typingTown = false
        Task { await sky.lookUp(town: wanted) }
    }

    // MARK: Invites

    /// Sets this screen up the way the friend's run was: the closest length on
    /// offer in this runner's own units.
    private func applyInvite() {
        guard let invite = RunInvite.pending, invite.missionID == mission.id else { return }
        RunInvite.pending = nil
        invited = true
        lengthInUnits = lengths.min {
            abs($0 * Units.metersPerUnit - invite.meters) < abs($1 * Units.metersPerUnit - invite.meters)
        } ?? lengthInUnits
    }

    private var inviteBanner: some View {
        Label("A friend invited you to this run. It's set to the same distance as theirs.",
              systemImage: "person.2.fill")
            .font(.footnote.weight(.semibold))
            .fixedSize(horizontal: false, vertical: true)
            .card(padding: 14)
    }

    private var inviteCard: some View {
        let sending = RunInvite(missionID: mission.id, meters: goal)
        return VStack(alignment: .leading, spacing: 12) {
            Text("RUN IT WITH A FRIEND").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            Text("Send a friend this exact run: \(mission.title), \(Units.goal(goal)). You each run it wherever you are, then compare how you did.")
                .font(.footnote)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
            ShareLink(item: sending.message) {
                Label("Invite a friend", systemImage: "person.badge.plus")
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .card()
    }

    /// Plays a few of the mission's sounds one after another, so they can be judged.
    private func preview(_ sounds: [AlertSound]) {
        sampleVoice.stop()
        alertSample.stop()
        var seen: [AlertSound] = []
        for sound in sounds where !seen.contains(sound) { seen.append(sound) }
        // One after the other, each heard out: the siren gets its four seconds.
        var at = 0.0
        for sound in seen {
            let limit: TimeInterval = sound == .siren ? 4 : 3.2
            DispatchQueue.main.asyncAfter(deadline: .now() + at) {
                alertSample.play(sound, volume: 0.8, limit: limit)
            }
            at += limit + 0.2
        }
    }

    private func previewButton(_ title: String, symbol: String, sounds: [AlertSound]) -> some View {
        Button {
            preview(sounds)
        } label: {
            Label(title, systemImage: symbol)
                .font(.footnote.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var alertToggle: some View {
        VStack(alignment: .leading, spacing: 12) {
            alertSwitch
            HStack(spacing: 8) {
                previewButton("Hear \(mission.chaser)", symbol: "ear.fill",
                              sounds: mission.closeSounds + (mission.alerts[.sprintFail] ?? []) + (mission.alerts[.caught] ?? []))
                previewButton("Hear the warning", symbol: "bell.fill",
                              sounds: (mission.alerts[.sprintStart] ?? []) + mission.sprintOnset.prefix(1) + (mission.alerts[.chaserCritical] ?? []))
            }
        }
        .card()
    }

    private var alertSwitch: some View {
        Toggle(isOn: $alertsOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Alert sounds").font(.subheadline.weight(.semibold))
                Text("Warning sounds cut in at the start of a sprint and with \(mission.chaser) right on you. If your own music is playing, a warning pauses it until the danger has passed, then it carries on. Now and then you'll also hear \(mission.chaser) close behind you.")
                    .font(.footnote)
                    .foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(mission.accent)
        .onChange(of: alertsOn) { _, isOn in
            AlertSound.isEnabled = isOn
            if !isOn { alertSample.stop() }
        }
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
            onStart(goal, isDemo, sky.weather)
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
