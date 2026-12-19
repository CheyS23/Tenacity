import SwiftUI

struct SummaryView: View {
    let record: RunRecord
    let mission: Mission
    let onDone: () -> Void

    @EnvironmentObject private var store: RunStore

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)

            VStack(spacing: 8) {
                Text(record.completed ? "MISSION COMPLETE" : "RUN ENDED")
                    .font(.label)
                    .tracking(2)
                    .foregroundStyle(Theme.dim)
                Text(mission.title).font(.display(34))
                if record.completed {
                    Text(record.grade)
                        .font(.display(96))
                        .foregroundStyle(mission.accent)
                        .accessibilityLabel("Grade \(record.grade)")
                }
                if store.streak > 0 {
                    Label("\(store.streak)-day streak", systemImage: "flame.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.orange)
                }
            }

            LazyVGrid(columns: columns, spacing: 10) {
                StatTile(label: "DISTANCE", value: Units.distance(record.distance), detail: Units.abbreviation)
                StatTile(label: "TIME", value: Units.duration(record.duration), detail: nil)
                StatTile(label: "AVG PACE", value: Units.pace(speed: record.averageSpeed), detail: "/\(Units.abbreviation)")
                StatTile(label: mission.loot.uppercased(), value: "\(record.loot)", detail: nil)
                StatTile(label: "SPRINTS WON", value: "\(record.sprintsWon)", detail: "of \(record.sprintsTotal)")
                StatTile(label: "TIMES CAUGHT", value: "\(record.caught)", detail: nil)
            }

            Spacer(minLength: 0)

            Button(action: onDone) {
                Text("Done")
                    .font(.display(20))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(20)
    }
}
