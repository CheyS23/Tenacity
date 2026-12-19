import SwiftUI

/// Where the runner records a commentator's lines in their own voice. Each take
/// replaces the phone's voice for that line in every run.
struct VoiceStudioView: View {
    let mission: Mission
    let time: TimeOfDay
    let terrain: Terrain

    @Environment(\.dismiss) private var dismiss
    @StateObject private var recorder = VoiceRecorder()
    @State private var useTakes = VoiceTakes.isEnabled

    private var sections: [ScriptSection] {
        VoiceTakes.script(for: mission, at: time, terrain: terrain)
    }

    private var narrator: String {
        mission.commentator.components(separatedBy: ",").first ?? mission.commentator
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    intro
                    ForEach(sections) { section in
                        sectionCard(section)
                    }
                }
                .padding(20)
            }
            .background(MissionBackdrop(mission: mission))
            .navigationTitle("Record your voice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onDisappear { recorder.stopAll() }
            .alert("Recording", isPresented: problemShown) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(recorder.problem ?? "")
            }
        }
    }

    private var problemShown: Binding<Bool> {
        Binding(get: { recorder.problem != nil }, set: { if !$0 { recorder.problem = nil } })
    }

    private var intro: some View {
        // Reading `changes` keeps the count in step as takes are saved and deleted.
        let total = sections.reduce(0) { $0 + $1.lines.count }
        let done = recorder.changes >= 0 ? sections.reduce(0) { sum, section in
            sum + section.lines.filter { VoiceTakes.has($0.text, missionID: mission.id) }.count
        } : 0
        return VStack(alignment: .leading, spacing: 14) {
            Text("BE \(narrator.uppercased())").font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            Text("Read each line into the microphone the way \(narrator) would say it. Your take is played in place of the phone's voice whenever that line comes up in a run.")
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                ProgressView(value: total > 0 ? Double(done) / Double(total) : 0)
                    .tint(.white)
                Text("\(done) of \(total)")
                    .font(.footnote.weight(.bold))
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(done) of \(total) lines recorded")
            Toggle(isOn: $useTakes) {
                Text("Use my recordings in runs").font(.subheadline.weight(.semibold))
            }
            .tint(mission.accent)
            .onChange(of: useTakes) { _, on in VoiceTakes.isEnabled = on }
            Text("Lines with a live number in them (the gap, your pace, your \(mission.loot)) stay with the phone's voice, and so do any lines you haven't recorded. These are the lines for \(terrain == .standard ? "the classic setting" : terrain.rawValue), by \(time.label.lowercased()).")
                .font(.footnote)
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private func sectionCard(_ section: ScriptSection) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(section.title.uppercased()).font(.label).tracking(1.5).foregroundStyle(Theme.dim)
            Label(section.direction, systemImage: "theatermasks.fill")
                .font(.footnote.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            ForEach(section.lines) { line in
                row(line)
            }
        }
        .card()
    }

    private func row(_ line: ScriptLine) -> some View {
        let isRecording = recorder.recording == line.id
        let isPlaying = recorder.playing == line.id
        let hasTake = recorder.changes >= 0 && VoiceTakes.has(line.text, missionID: mission.id)
        let short = String(line.text.prefix(40))
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                Text(line.text)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if hasTake && !isRecording {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .accessibilityLabel("Recorded")
                }
            }
            HStack(spacing: 10) {
                Button {
                    recorder.toggleRecording(line, missionID: mission.id)
                } label: {
                    Label(isRecording ? "Stop" : (hasTake ? "Again" : "Record"), systemImage: isRecording ? "stop.fill" : "mic.fill")
                        .font(.footnote.weight(.bold))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(isRecording ? Color.red : Color.white.opacity(0.14), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(recorder.recording != nil && !isRecording)
                .accessibilityLabel(isRecording ? "Stop recording" : "Record: \(short)")

                if isRecording {
                    levelBar
                } else if hasTake {
                    Button {
                        recorder.play(line, missionID: mission.id)
                    } label: {
                        Label(isPlaying ? "Stop" : "Play", systemImage: isPlaying ? "stop.fill" : "play.fill")
                            .font(.footnote.weight(.bold))
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                            .background(Color.white.opacity(0.14), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isPlaying ? "Stop playing" : "Play my take: \(short)")
                    Spacer(minLength: 0)
                    Button {
                        recorder.delete(line, missionID: mission.id)
                    } label: {
                        Image(systemName: "trash")
                            .font(.footnote.weight(.bold))
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete my take: \(short)")
                }
            }
        }
        .padding(12)
        .background(
            isRecording ? Color.red.opacity(0.18) : Color.white.opacity(0.05),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
    }

    /// Shows the microphone is hearing something while a take is being recorded.
    private var levelBar: some View {
        GeometryReader { area in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.12))
                Capsule().fill(Color.red)
                    .frame(width: max(6, area.size.width * CGFloat(recorder.level)))
                    .animation(.linear(duration: 0.08), value: recorder.level)
            }
        }
        .frame(height: 8)
        .accessibilityLabel("Recording. Microphone level")
    }
}
