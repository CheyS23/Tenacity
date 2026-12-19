import Foundation

// What each commentator says about the real weather where the runner is.
// Short, in character, and on the runner's side.
extension Mission {
    /// A remark about the weather, said once after the opening.
    func weatherLine(_ kind: LocalWeather.Kind) -> String {
        switch (id, kind) {
        case ("dead-city", .hot): return "It's a hot one out there. Drink when you can and hold a pace you can keep. I've spaced the sprints out."
        case ("dead-city", .cold): return "It's bitter out. Keep moving and you'll warm up. The cold slows them more than it slows you."
        case ("dead-city", .rain): return "Rain's coming down. Watch your footing on the corners. Wet roads don't bother the dead."
        case ("dead-city", .snow): return "Snow on the ground. Short steps, stay upright. At least I can track them by their prints."
        case ("dead-city", .wind): return "Wind's up. Tuck in when it's against you, and use it when it's behind."
        case ("dead-city", .fair): return "Clear out there. Good running weather."

        case ("the-landing", .hot): return "Oh, it's a scorcher where you are, sweetheart. Sip some water. I've spread the sprints out for you."
        case ("the-landing", .cold): return "It's cold enough to freeze the pump handle. Keep moving, dear, you'll warm right up."
        case ("the-landing", .rain): return "It's raining on you, isn't it? Mind the slick spots, dear. They don't seem to like the wet either."
        case ("the-landing", .snow): return "Snow! Careful steps, sweetheart. At least we'll see their tracks."
        case ("the-landing", .wind): return "That wind's fierce. Lean into it, and let it carry you when it turns."
        case ("the-landing", .fair): return "Lovely clear weather for it."

        case (_, .hot): return "It is hot where you are. I recommend water and a pace you can hold. I have spaced the sprints further apart."
        case (_, .cold): return "It is cold where you are. Your muscles will take longer to warm. I have allowed for that."
        case (_, .rain): return "It is raining where you are. Traction is reduced. Corner with care."
        case (_, .snow): return "Snow where you are. Shorter strides are advised. The swarm's traction is, regrettably, excellent."
        case (_, .wind): return "Strong wind where you are. Expect resistance. It changes nothing about my confidence in you."
        case (_, .fair): return "Conditions where you are are ideal. I have no notes."
        }
    }
}
