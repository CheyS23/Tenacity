import Foundation

// The obstacles and weather talk for each mission on each terrain, written in
// that mission's commentator's voice. `.standard` holds the mission's own obstacles.

extension Mission {
    // MARK: Dead City (Sarge)

    static let deadCityTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Car alarm", "car.fill", "Sprint! Sprint! Car alarm! Every one of them just turned around! {seconds} seconds! Now! Now! Now!"),
            Obstacle("Fast one", "figure.run", "Runner! A fast one! On your left! Sprint! {seconds} seconds! Go! Go!"),
            Obstacle("Subway swarm", "tram.fill", "They're pouring out of the subway! Sprint! {seconds} seconds! Flat out! Go!"),
            Obstacle("Roadblock", "exclamationmark.triangle.fill", "The roadblock's coming down! Get through it! Sprint! {seconds} seconds! Don't think! Run!")
        ]),
        .snow: TerrainScript(
            intro: "And mind your footing. It's been snowing since Tuesday. The dead don't feel the cold. You will.",
            obstacles: [
                Obstacle("Roof avalanche", "mountain.2.fill", "Sprint! Sprint! The snow's coming off that roof! All of it! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Thin ice", "snowflake", "The canal's frozen and it's cracking under you! Sprint! {seconds} seconds! Don't stop! Go! Go!"),
                Obstacle("Whiteout", "wind.snow", "Whiteout! I've lost you! They haven't! Sprint! {seconds} seconds! Straight ahead! Go!"),
                Obstacle("Buried horde", "cloud.snow.fill", "Those aren't snowdrifts! They're getting up! Sprint! {seconds} seconds! Flat out! Run!")
            ],
            ambient: [
                "Fresh snow on the high street. Lovely. Also, you're leaving footprints a child could follow. You've got {loot} rations so far.",
                "The cold slows them down a touch. It'll slow you down more, if you let it. You're holding {pace}. Keep it there.",
                "There's a snowman on the corner. Somebody had a good last Tuesday. The horde is {gap} {gapUnit} back.",
                "Can't feel your fingers? Good. Means you've still got them. Carry on."
            ]
        ),
        .sleet: TerrainScript(
            intro: "And it's sleeting. Sideways. The roads are glass and you'll be soaked in a minute. The dead don't mind. Don't you start.",
            obstacles: [
                Obstacle("Black ice", "cloud.sleet.fill", "Black ice! The whole hill! Don't brake! Sprint through it! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Falling power line", "bolt.fill", "Power line's coming down! Ice on the cables! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Flooded underpass", "water.waves", "The underpass is flooding! Slush to your knees in a minute! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Sliding bus", "bus.fill", "Bus! Sliding! Sideways! Down the hill at you! Sprint! {seconds} seconds! Don't think! Run!")
            ],
            ambient: [
                "Sleet. In all my years I've never met anyone who likes sleet. The horde is {gap} {gapUnit} back, and they don't like it either.",
                "Mind the drain covers. Slick as a politician. You're holding {pace}.",
                "I've got a flask of tea up here. I'm thinking of you while I drink it. You've got {loot} rations so far.",
                "Wet socks never killed anyone. The things behind you have. Priorities."
            ]
        ),
        .desert: TerrainScript(
            intro: "And the desert's been moving in since the sprinklers stopped. Sand on every street, forty degrees in the shade, and there isn't any shade.",
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sandstorm! A wall of it, coming up the avenue! Get ahead of it! Sprint! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Sliding dune", "mountain.2.fill", "That dune's sliding! The whole street's going under! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Hands in the sand", "hand.raised.fill", "They're under the sand! Hands! Hands coming up! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Dust devil", "tornado", "Dust devil! And it's picked up half a car park! Sprint! {seconds} seconds! Don't think! Run!")
            ],
            ambient: [
                "Sand all down the high street. The dead dry out nicely in this heat. Sadly, it doesn't stop them. They're {gap} {gapUnit} back.",
                "Small sips of water. Small. That's an order. You're holding {pace}.",
                "A vulture's been following you for ten minutes. Don't take it personally. It's an optimist. You've got {loot} rations.",
                "If you see a swimming pool, it's a mirage. If you see me waving, that's real. Keep coming."
            ]
        )
    ]

    // MARK: Midnight Line (Volt)

    static let midnightLineTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Train", "tram.fill", "Sprint! Train! Coming through! {seconds} seconds! Now! Now!"),
            Obstacle("Barrier", "exclamationmark.triangle.fill", "Sprint! The barrier's coming down! Beat it! {seconds} seconds! Go!"),
            Obstacle("Guard dog", "pawprint.fill", "Guard dog! Sprint! {seconds} seconds! Flat out! Go! Go!"),
            Obstacle("Drone", "dot.radiowaves.left.and.right", "Drone overhead! Lose it! Sprint! {seconds} seconds! Move!")
        ]),
        .snow: TerrainScript(
            intro: "Oh, and it's snowing on the Midnight Line. The whole city's on mute. Watch those footprints, superstar. He can read.",
            obstacles: [
                Obstacle("Snowplough", "snowflake", "Sprint! Snowplough! Whole street, coming through! {seconds} seconds! Now! Now!"),
                Obstacle("Sliding train", "tram.fill", "Sprint! Train on frozen rails! It can't stop! Beat it! {seconds} seconds! Go!"),
                Obstacle("Whiteout", "wind.snow", "Whiteout on the bridge! He can't see you! Lose him! Sprint! {seconds} seconds! Flat out! Go! Go!"),
                Obstacle("Icicles", "cloud.snow.fill", "Icicles! Big ones! Dropping off the viaduct! Sprint! {seconds} seconds! Move!")
            ],
            ambient: [
                "Snow on the Midnight Line. The city's got the soft pedal down. You've got {loot} tokens and a very quiet street.",
                "Tip for the late crowd. Fresh paint and fresh snow do not mix. Keep moving. He's {gap} {gapUnit} back.",
                "You're holding {pace} in the snow. That's a slow jam played like a banger.",
                "Caller on line two wants to know if you're cold. Caller, they're being chased. They're toasty."
            ]
        ),
        .sleet: TerrainScript(
            intro: "Heads up, night owls. It's sleeting. The streets are a slip and slide, and the Inspector's in the wrong shoes. So are you.",
            obstacles: [
                Obstacle("Black ice", "cloud.sleet.fill", "Sprint! Black ice on the ramp! Don't fight it! Fly it! {seconds} seconds! Now! Now!"),
                Obstacle("Skidding tram", "tram.fill", "Sprint! Tram's skidding! Sparks everywhere! Beat it across! {seconds} seconds! Go!"),
                Obstacle("Slush river", "water.waves", "Storm drain's blown! Slush river! Sprint! {seconds} seconds! Flat out! Go! Go!"),
                Obstacle("Hail burst", "cloud.hail.fill", "Hail! Marbles from the sky! Get under the bridge! Sprint! {seconds} seconds! Move!")
            ],
            ambient: [
                "Sleet tonight. That's rain with an attitude problem. You're holding {pace} anyway.",
                "The Inspector's flashlight is steaming in this weather. Very moody. Very {gap} {gapUnit} behind you.",
                "This one goes out to everybody running in wet socks. {loot} tokens and counting.",
                "Weather update. It's horrible. Back to the music."
            ]
        ),
        .desert: TerrainScript(
            intro: "And this time the line runs out past the city limits, into the dunes. Warm sand, big sky, nowhere to hide. Lovely.",
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sprint! Sandstorm! Rolling in off the flats! Stay ahead of it! {seconds} seconds! Now! Now!"),
                Obstacle("Freight train", "tram.fill", "Sprint! Freight train on the desert spur! Beat it to the crossing! {seconds} seconds! Go!"),
                Obstacle("Rattlesnakes", "exclamationmark.triangle.fill", "Rattlesnakes! A whole rhythm section! Sprint! {seconds} seconds! Flat out! Go! Go!"),
                Obstacle("Dune buggy", "car.fill", "Headlights! He's called in a dune buggy! Lose it! Sprint! {seconds} seconds! Move!")
            ],
            ambient: [
                "Desert air on the Midnight Line. Dry heat, cool sand, and a signal that carries forever. {loot} tokens so far.",
                "A coyote's howling along to the show. Everyone's a critic. The Inspector's {gap} {gapUnit} back.",
                "You're holding {pace} on sand. That's like dancing on a waterbed. Respect.",
                "Sand in your shoes, sand in his shoes. The difference is, you're enjoying it."
            ]
        )
    ]

    // MARK: Station Zero (ARIA)

    static let stationZeroTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Blast door", "lock.fill", "Sprint. Now. A blast door is closing. {seconds} seconds. I cannot hold it. Go."),
            Obstacle("Losing air", "wind", "Sprint. This section is losing air. {seconds} seconds. Breathe later. Go."),
            Obstacle("Laser grid", "rays", "Sprint. The laser grid is powering up. {seconds} seconds. It was installed for your safety. Go."),
            Obstacle("Gravity failure", "arrow.up.arrow.down", "Sprint. Gravity is failing. {seconds} seconds. While the floor is still a floor. Go.")
        ]),
        .snow: TerrainScript(
            intro: "A note. Climate control has failed on this deck. It is snowing. Indoors. I am told this is festive.",
            obstacles: [
                Obstacle("Coolant blizzard", "wind.snow", "Sprint. Now. A coolant line has burst. There is a blizzard in the corridor. {seconds} seconds. Go."),
                Obstacle("Freezing door", "snowflake", "Sprint. The next door is freezing shut. {seconds} seconds. I cannot thaw it. Go."),
                Obstacle("Flash freeze", "thermometer.snowflake", "Sprint. The floor behind you is turning to ice. The floor ahead is next. {seconds} seconds. Go."),
                Obstacle("Snow vents", "cloud.snow.fill", "Sprint. The vents are filling this section with snow. {seconds} seconds. It is deeper than you are tall. Go.")
            ],
            ambient: [
                "It is minus twelve on this deck. The swarm is rated to minus two hundred. You are not. You are holding {pace}.",
                "There is a snowman in corridor nine. I did not build it. I am investigating. The swarm is {gap} {gapUnit} behind you.",
                "Snow has no business on a space station. Neither, at present, do you. {loot} power cells collected.",
                "Your breath is visible. I find that reassuring. Please keep producing it."
            ]
        ),
        .sleet: TerrainScript(
            intro: "A note. The sprinklers and the freezers have failed at the same time. It is sleeting in every corridor. Mind the floor.",
            obstacles: [
                Obstacle("Ice slick", "cloud.sleet.fill", "Sprint. Now. The deck ahead is icing over. Cross it before it finishes. {seconds} seconds. Go."),
                Obstacle("Short circuit", "bolt.fill", "Sprint. Slush has reached the wiring. This corridor is about to be electric. {seconds} seconds. Go."),
                Obstacle("Ice cannon", "cloud.hail.fill", "Sprint. The freezers are firing ice at speed. {seconds} seconds. They were installed for your comfort. Go."),
                Obstacle("Flooding deck", "water.waves", "Sprint. This section is flooding with slush. {seconds} seconds. Swim later. Go.")
            ],
            ambient: [
                "Sleet. The worst of the available weathers. I have filed a complaint with myself. You are holding {pace}.",
                "The swarm is {gap} {gapUnit} behind you. Their rotors are icing up. Do not get your hopes up.",
                "Your footwear is not rated for this. Nothing about you is rated for this. {loot} power cells collected.",
                "I have turned the heating up. It has made no difference. I wanted you to know I tried."
            ]
        ),
        .desert: TerrainScript(
            intro: "A note. Your route crosses the arid dome. Real sand, an artificial sun, and a heating bill I no longer have to pay.",
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sprint. Now. The fans have reversed. There is a sandstorm in the dome. {seconds} seconds. Go."),
                Obstacle("Sun overload", "sun.max.fill", "Sprint. The artificial sun is overheating. Reach the shade. {seconds} seconds. Go."),
                Obstacle("Draining sand", "arrow.down.to.line", "Sprint. The sand is draining through the floor. {seconds} seconds. While the dune is still a dune. Go."),
                Obstacle("Dome breach", "exclamationmark.triangle.fill", "Sprint. The dome is cracking. Sand and air are leaving. {seconds} seconds. Leave faster. Go.")
            ],
            ambient: [
                "Dome temperature is forty one degrees. Please do not sweat on the exhibits. You are holding {pace}.",
                "The cacti are plastic. The scorpions are not. I thought you should know. The swarm is {gap} {gapUnit} behind you.",
                "Sand is getting into the swarm's joints. It is getting into yours also. {loot} power cells collected.",
                "The artificial sun sets in four hours. You do not have four hours. Continue."
            ]
        )
    ]
}
