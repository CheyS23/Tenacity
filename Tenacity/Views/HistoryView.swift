import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: RunStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if store.runs.isEmpty {
                    ContentUnavailableView(
                        "No runs yet",
                        systemImage: "figure.run",
                        description: Text("Finish a mission and it will show up here.")
                    )
                } else {
                    List {
                        ForEach(store.runs) { run in
                            row(run)
                        }
                        .onDelete { store.delete(at: $0) }
                    }
                }
            }
            .navigationTitle("Run history")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func row(_ run: RunRecord) -> some View {
        HStack(spacing: 14) {
            Text(run.grade)
                .font(.display(22))
                .foregroundStyle(run.mission?.accent ?? .white)
                .frame(width: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text(run.mission?.title ?? "Run").font(.headline)
                Text(run.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(Units.distance(run.distance)) \(Units.abbreviation)")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                Text("\(Units.duration(run.duration))  ·  \(run.loot) \(run.mission?.loot ?? "loot")")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
