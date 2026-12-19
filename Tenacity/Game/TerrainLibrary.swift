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

    // MARK: The Landing (Dot)

    static let theLandingTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Tractor beam", "rays", "Sprint! Sprint! Tractor beam! It's sweeping the road! {seconds} seconds! Now! Now! Now!"),
            Obstacle("Scout", "dot.radiowaves.left.and.right", "Scout! A little fast one! On your right! Sprint! {seconds} seconds! Go! Go!"),
            Obstacle("Crop circle", "circle.dashed", "The corn's flattening! A circle, right around you! Get out of it! Sprint! {seconds} seconds! Flat out! Go!"),
            Obstacle("Stampede", "exclamationmark.triangle.fill", "Stampede! The cows have had enough! Sprint! {seconds} seconds! Don't think! Run!")
        ]),
        .snow: TerrainScript(
            intro: "Oh, and it's snowing, so you'll leave tracks. Mind you, so will they. Theirs have three toes.",
            obstacles: [
                Obstacle("Ice beam", "snowflake", "Sprint! They're freezing the road! It's turning to glass behind you! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Whiteout", "wind.snow", "Whiteout! I've lost you! They can see your heat! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Frozen pond", "water.waves", "That's the pond! It's cracking! Don't stop! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Snow shapes", "cloud.snow.fill", "Those snowmen weren't there yesterday! They're moving! Sprint! {seconds} seconds! Don't think! Run!")
            ],
            ambient: [
                "Snow on the fields, and their footprints glow blue. Three toes. I'm drawing a diagram. You've got {loot} shards.",
                "The cold doesn't seem to bother them. It bothers me, and I'm indoors. You're holding {pace}.",
                "Their ship has melted a perfect circle in the snow. Tidy, I'll give them that. They're {gap} {gapUnit} back.",
                "I've put the heater on in the tower for you. Small comforts."
            ]
        ),
        .sleet: TerrainScript(
            intro: "And it's sleeting, I'm sorry to say. The road's slick as a greased pig, and it's fizzing on their ship. I can hear it from here.",
            obstacles: [
                Obstacle("Black ice", "cloud.sleet.fill", "Black ice! The whole hill! Don't brake! Sprint through it! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Downed power line", "bolt.fill", "Power line's down! It's dancing! They did that on purpose! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Flooded culvert", "water.waves", "The culvert's flooding! Slush to your knees in a minute! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Ball lightning", "cloud.bolt.fill", "Ball lightning! Following the fence! Following you! Sprint! {seconds} seconds! Don't think! Run!")
            ],
            ambient: [
                "Sleet. They don't like it either. It makes them steam. They're {gap} {gapUnit} back, steaming.",
                "Mind the cattle grid. It's slippery, and it's humming. You're holding {pace}.",
                "I've got soup on. Tomato. It'll be hot when you get here. You've got {loot} shards so far.",
                "My binoculars keep fogging up. Don't do anything impressive until I've wiped them."
            ]
        ),
        .desert: TerrainScript(
            intro: "And you're out on the old salt flats road, flat as a griddle and twice as hot. Nowhere to hide. Mind you, nowhere for them to hide either.",
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sandstorm! Their ship's kicking up the whole desert! Get ahead of it! Sprint! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Melting sand", "sun.max.fill", "The beam's melting the sand! It's turning to glass! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Sinkhole", "arrow.down.to.line", "Sinkhole! Something's tunnelling under you! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Tumbleweeds", "tornado", "Those tumbleweeds are rolling uphill! Against the wind! Sprint! {seconds} seconds! Don't think! Run!")
            ],
            ambient: [
                "Hot out on the flats. Their ship shimmers like a mirage. Sadly, it isn't one. They're {gap} {gapUnit} back.",
                "Little sips of water. Not too much. You're holding {pace}.",
                "A roadrunner just passed you. Don't take it to heart. You've got {loot} shards.",
                "The cacti have all turned to face the ship. I didn't know they could do that."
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
