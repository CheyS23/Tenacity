import SwiftUI

@main
struct TenacityApp: App {
    @StateObject private var store = RunStore()

    var body: some Scene {
        WindowGroup {
            MissionSelectView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .tint(.white)
        }
    }
}
