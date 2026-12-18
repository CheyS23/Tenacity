import SwiftUI

enum Theme {
    static let background = Color(red: 0.04, green: 0.04, blue: 0.07)
    static let card = Color.white.opacity(0.07)
    static let dim = Color.white.opacity(0.6)
}

extension Font {
    /// Heavy rounded type for titles and big numbers.
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }

    /// Small tracked capitals for labels.
    static var label: Font {
        .system(size: 11, weight: .bold, design: .rounded)
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

/// A mission's gradient fading into the dark background.
struct MissionBackdrop: View {
    let mission: Mission

    var body: some View {
        ZStack {
            Theme.background
            LinearGradient(
                colors: [mission.accent.opacity(0.45), mission.colors.last?.opacity(0.18) ?? .clear, .clear],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}
