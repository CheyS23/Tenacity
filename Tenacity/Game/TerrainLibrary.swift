import Foundation

// What each terrain changes for each mission, in that mission's commentator's
// voice: the obstacles, the small talk about the conditions, and the story.
// `.standard` holds the mission's own obstacles and tells the mission's own story;
// snow, sleet and desert each tell a different one, with their own turn at the
// halfway mark and their own ending.

extension Mission {
    // MARK: Dead City (Sarge)
    //
    // Snow: the bridges are gone and the river has frozen. The ice will carry one
    // runner. It won't carry the horde, and that's the plan.
    // Sleet: the stadium's fence has lost power with the horde at the wall. The
    // runner, carrying the cure they can smell, is what draws them off it.
    // Desert: a sandstorm is driving the horde ahead of it. They aren't hunting.
    // They are afraid of it, which means there is still someone in there.

    static let deadCityTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Car alarm", "car.fill", "Sprint! Sprint! Car alarm! Every one of them just turned around! {seconds} seconds! Now! Now! Now!"),
            Obstacle("Fast one", "figure.run", "Runner! A fast one! On your left! Sprint! {seconds} seconds! Go! Go!"),
            Obstacle("Subway swarm", "tram.fill", "They're pouring out of the subway! Sprint! {seconds} seconds! Flat out! Go!"),
            Obstacle("Roadblock", "exclamationmark.triangle.fill", "The roadblock's coming down! Get through it! Sprint! {seconds} seconds! You can make it! Run!")
        ]),
        .snow: TerrainScript(
            obstacles: [
                Obstacle("Roof avalanche", "mountain.2.fill", "Sprint! Sprint! The snow's coming off that roof! All of it! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Thin ice", "snowflake", "The ice is cracking under you! Sprint! {seconds} seconds! Keep moving! Go! Go!"),
                Obstacle("Whiteout", "wind.snow", "Whiteout! I've lost sight of you! They haven't! Sprint! {seconds} seconds! Straight ahead! Go!"),
                Obstacle("Buried horde", "cloud.snow.fill", "Those aren't snowdrifts! They're getting up! Sprint! {seconds} seconds! Flat out! Run!")
            ],
            ambient: [
                "Fresh snow on the high street. You're leaving a lovely clear trail. Good. I want them following it. You've got {loot} rations so far.",
                "The cold slows them down a touch. You're holding {pace}. Keep warm, keep moving.",
                "There's a snowman on the corner. Somebody had a good last Tuesday. The horde is {gap} {gapUnit} back.",
                "Can't feel your fingers? Wiggle them. There's a fire lit and a brew on at this end."
            ],
            story: [
                .intro: [
                    "The horde is right behind you, and you're carrying the only cure there is! Six vials, {goal} to my gate. The bridges are gone, but the river froze last night, so you're going straight across the ice. {time} I'm Sergeant Finch, on the watchtower. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. I can see your footprints in the snow from here. So can they. The whole horde is walking in your tracks, single file. Good. Let them."
                ],
                .storyHalf: [
                    "Halfway, and you're out on the river. That creaking is the ice. It'll carry one runner. It will not carry four hundred of them. That's the plan. You get across, and the river does the rest. {time} They're {gap} {gapUnit} back. Feet light."
                ],
                .storyThreeQuarter: [
                    "Three quarters! They've followed you onto the ice, every last one. I can hear it groaning from here. {time} You're nearly on the bank. Don't stop now."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. {distance} at {avgPace}. And the ice went, right behind you. They're stuck in the shallows till the thaw. By then we'll have made enough for every one of them. You did that. Well run."
                ]
            ],
            times: [
                .day: [.intro: "The sun's on it already, and it won't hold past noon.", .storyHalf: "And the sun's softening it by the minute."],
                .night: [.intro: "It's black out there, so I've lit oil drums on the far bank. Run at the fires.", .storyHalf: "You won't see them out there. You'll hear them step onto it.", .storyThreeQuarter: "Three fires left."]
            ]
        ),
        .sleet: TerrainScript(
            obstacles: [
                Obstacle("Black ice", "cloud.sleet.fill", "Black ice! The whole hill! Don't brake! Sprint through it! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Falling power line", "bolt.fill", "Power line's coming down! Ice on the cables! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Flooded underpass", "water.waves", "The underpass is flooding! Slush to your knees in a minute! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Sliding bus", "bus.fill", "Bus! Sliding! Sideways! Down the hill at you! Sprint! {seconds} seconds! You can beat it! Run!")
            ],
            ambient: [
                "Sleet. In all my years I've never met anyone who likes sleet. The horde is {gap} {gapUnit} back, and they don't like it either.",
                "Mind the drain covers. Slick as a politician. You're holding {pace}.",
                "I've got a flask of tea up here with your name on it. You've got {loot} rations so far.",
                "Wet socks never stopped a good runner. You're proving it."
            ],
            story: [
                .intro: [
                    "The horde is right behind you, and you're carrying the only cure there is! Six vials, {goal} to my gate. It's sleeting, the roads are glass, and the power's out, so the stadium's dark. Come in on my voice. {time} I'm Sergeant Finch. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. Watch the hill, it's slick. I'll be straight with you. The fence is dead too, and there's a crowd of them leaning on my east wall. I'm handling it. Keep coming."
                ],
                .storyHalf: [
                    "Halfway. Every one of them on my east wall just turned and walked away from it. Towards you. They can smell the vials. So bring them the long way round while the engineers fix the generator. They're {gap} {gapUnit} back. You're the reason that wall is holding."
                ],
                .storyThreeQuarter: [
                    "Three quarters! Lights! The generator's running, and the fence is live. {time} That's your doing. Now come in out of the weather."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. {distance} at {avgPace}, on ice. The wall held because you took the long way round. The horde's standing in the sleet now, looking at the lights. Waiting. Then we'd better make enough for all of them. Well run."
                ]
            ],
            times: [
                .day: [.intro: "It's daylight, for what that's worth.", .storyThreeQuarter: "Even in this murk, you can't miss it."],
                .night: [.intro: "Not a light on in the whole city.", .storyThreeQuarter: "You can see it from across the city."]
            ]
        ),
        .desert: TerrainScript(
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sandstorm! A wall of it, coming up the avenue! Get ahead of it! Sprint! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Sliding dune", "mountain.2.fill", "That dune's sliding! The whole street's going under! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Hands in the sand", "hand.raised.fill", "They're under the sand! Hands! Hands coming up! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Dust devil", "tornado", "Dust devil! And it's picked up half a car park! Sprint! {seconds} seconds! You can outrun it! Run!")
            ],
            ambient: [
                "Sand all down the high street. Forty degrees, and you're still moving. They're {gap} {gapUnit} back.",
                "Small sips of water. Small. That's an order. You're holding {pace}.",
                "There's a hawk riding the wind above you. Showing you the way in, I reckon. You've got {loot} rations.",
                "If you see a swimming pool, it's a mirage. If you see me waving, that's real. Keep coming."
            ],
            story: [
                .intro: [
                    "The horde is right behind you, and you're carrying the only cure there is! Six vials, {goal} to my gate. And there's a sandstorm coming up from the south. Be through my gate before it gets here. {time} I'm Sergeant Finch, on the watchtower. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. The storm's swallowed the south side. And the horde's moving faster than I've ever seen them. They're not shambling. I want a closer look."
                ],
                .storyHalf: [
                    "Halfway. I've had the glasses on them. The ones at the back keep turning to look at the storm. They're not chasing you. They're running from it, same as you. They're frightened. So there's somebody still in there. They're {gap} {gapUnit} back. Keep that cure moving."
                ],
                .storyThreeQuarter: [
                    "Three quarters! I can see you, and the storm behind you. It's a wall, top to bottom. {time} You're ahead of it. Stay ahead. Bring it home."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. {distance} at {avgPace}, with a storm on your heels. The horde's lain down along the foot of the wall, out of the wind. Sheltering. Like people. When this blows over, we start with them. You did that. Well run."
                ]
            ],
            times: [
                .day: [.intro: "It's forty degrees, and there's no shade.", .storyThreeQuarter: "It's turned the sun brown."],
                .night: [.intro: "You won't see it coming in the dark. I will. I'll call it.", .storyThreeQuarter: "It's putting the stars out, one by one."]
            ]
        )

    ]

    // MARK: The Landing (Dot)
    //
    // Snow: old tracks under the fresh snow show the visitors have been here for
    // days, going house to house and mending things. They mended the tower too.
    // Sleet: the sleet burns them, and they head for the only warm, lit house in
    // the valley, which is Dot's. The tower beacon is the one thing warmer.
    // Desert: they haven't come for us. Something of theirs came down in 1957, the
    // Air Force buried it, and the tower was built on top of it.

    static let theLandingTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Tractor beam", "rays", "Sprint! Sprint! Tractor beam! It's sweeping the road! {seconds} seconds! Now! Now! Now!"),
            Obstacle("Scout", "dot.radiowaves.left.and.right", "Scout! A little fast one! On your right! Sprint! {seconds} seconds! Go! Go!"),
            Obstacle("Crop circle", "circle.dashed", "The corn's flattening! A circle, right around you! Get out of it! Sprint! {seconds} seconds! Flat out! Go!"),
            Obstacle("Stampede", "exclamationmark.triangle.fill", "Stampede! The cows have had enough! Here they come! Sprint! {seconds} seconds! Stay ahead of them! Run!")
        ]),
        .snow: TerrainScript(
            obstacles: [
                Obstacle("Ice beam", "snowflake", "Sprint! They're freezing the road! It's turning to glass behind you! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Whiteout", "wind.snow", "Whiteout! I've lost sight of you! They can see your heat! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Frozen pond", "water.waves", "That's the pond! It's cracking! Keep moving! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Snow shapes", "cloud.snow.fill", "Those snowmen weren't there yesterday! They're moving! Sprint! {seconds} seconds! You can do it! Run!")
            ],
            ambient: [
                "Snow on the fields, and their footprints glow blue. Three toes. I'm drawing a diagram. You've got {loot} shards.",
                "The cold doesn't seem to bother them. It bothers me, and I'm indoors. You're holding {pace}, bless you.",
                "Their ship has melted a perfect circle in the snow. Tidy, I'll give them that. They're {gap} {gapUnit} back.",
                "I've put the heater on in the tower for you. Small comforts."
            ],
            story: [
                .intro: [
                    "A ship has landed, and what came out of it is coming after you! Every phone is dead. The only hope is the old radio tower, {goal} away. It hasn't worked right since ninety-eight, but it's all we've got. {time} I'm Dot, on the attic radio. Run, sweetheart! Run!"
                ],
                .storyQuarter: [
                    "Quarter of the way! I can see their tracks beside yours. Three toes, glowing blue. But there are older tracks under the fresh snow. Days old. That ship landed an hour ago. So who's been walking my valley all week?"
                ],
                .storyHalf: [
                    "Halfway. The old tracks go to every house in the valley. Up to the door, and away again. And the Hendersons' fence is mended. The church clock is running, after twenty years. {time} They weren't hiding. They were fixing things. They're {gap} {gapUnit} back. Stay ahead until I know why."
                ],
                .storyThreeQuarter: [
                    "Three quarters! The old tracks go to the tower as well. Right round the back, where the generator is. Keep running. I've got a feeling about that switch."
                ],
                .finish: [
                    "You're in! Throw it! Oh, listen to that! It's live, clear as a bell! They mended it. {distance} at {avgPace}, and {loot} shards for proof. They've stopped at the fence, just watching. They weren't chasing you. They were waiting for someone to make the call. And you did. Oh, you wonderful thing."
                ]
            ],
            times: [
                .day: [.intro: "The snow's dazzling, so squint.", .storyHalf: "And every path they've walked is swept clear."],
                .night: [.intro: "The snow's bright under the moon. You'll see your way.", .storyHalf: "And every porch light they've passed has come back on."]
            ]
        ),
        .sleet: TerrainScript(
            obstacles: [
                Obstacle("Black ice", "cloud.sleet.fill", "Black ice! The whole hill! Don't brake! Sprint through it! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Downed power line", "bolt.fill", "Power line's down! It's dancing! They did that on purpose! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Flooded culvert", "water.waves", "The culvert's flooding! Slush to your knees in a minute! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Ball lightning", "cloud.bolt.fill", "Ball lightning! Following the fence! Following you! Sprint! {seconds} seconds! You can outrun it! Run!")
            ],
            ambient: [
                "Sleet. They don't like it either. It makes them steam. They're {gap} {gapUnit} back, steaming.",
                "Mind the cattle grid. It's slippery, and it's humming. You're holding {pace}.",
                "I've got soup on. Tomato. It'll be hot when you get here. You've got {loot} shards so far.",
                "My binoculars keep fogging up, and I can still see how well you're running."
            ],
            story: [
                .intro: [
                    "A ship has landed, and what came out of it is coming after you! Every phone is dead, so get to the old radio tower, {goal} away, and tell the world. It's sleeting, and the road's slick as a greased pig. {time} I'm Dot, on the attic radio. Run, sweetheart! Run!"
                ],
                .storyQuarter: [
                    "Quarter of the way! This sleet is fizzing on them. They flinch when it lands. They steam. I think it hurts them, the poor things. They're looking for somewhere to get out of it."
                ],
                .storyHalf: [
                    "Halfway. Sweetheart, some of them have turned up my lane. Mine's the only light on in the valley. {time} They're coming here to get warm. Only one thing is brighter: the tower beacon. Throw the switch, and they'll go to that. The rest are {gap} {gapUnit} behind you. Quick as you can, dear."
                ],
                .storyThreeQuarter: [
                    "Three quarters! They're on my porch. One of them is looking at my wind chimes. It seems to like them. You're nearly there. I know you'll make it."
                ],
                .finish: [
                    "You're in! Switch thrown, beacon lit! {distance} at {avgPace}, and {loot} shards for proof. They're leaving my porch, off to stand under the tower in the warm. One left a shard on my step, big as a loaf of bread. For the use of the porch, I suppose. You did that. Now come and have some soup."
                ]
            ],
            times: [
                .day: [.intro: "It's midday, and dark as a dishrag.", .storyHalf: "On a day this dark, it shows for miles."],
                .night: [.intro: "It's black as a cellar, so keep to the fence line.", .storyHalf: "On a night like this, it shows for miles."]
            ]
        ),
        .desert: TerrainScript(
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sandstorm! Their ship's kicking up the whole desert! Get ahead of it! Sprint! {seconds} seconds! Now! Now! Now!"),
                Obstacle("Melting sand", "sun.max.fill", "The beam's melting the sand! It's turning to glass! Sprint! {seconds} seconds! Go! Go!"),
                Obstacle("Sinkhole", "arrow.down.to.line", "Sinkhole! Something's tunnelling under you! Sprint! {seconds} seconds! Flat out! Go!"),
                Obstacle("Tumbleweeds", "tornado", "Those tumbleweeds are rolling uphill! Against the wind! Sprint! {seconds} seconds! You can do it! Run!")
            ],
            ambient: [
                "Hot out on the flats. Their ship shimmers like a mirage. Sadly, it isn't one. They're {gap} {gapUnit} back.",
                "Little sips of water. Not too much. You're holding {pace}.",
                "A roadrunner's running alongside you. I think you've made a friend. You've got {loot} shards.",
                "The cacti have all turned to face the ship. I didn't know they could do that."
            ],
            story: [
                .intro: [
                    "A ship has landed on the salt flats, and what came out of it is coming after you! Every phone is dead, so get to the old radio tower, {goal} down the flats road, and tell the world. There's nowhere to hide out there. {time} I'm Dot, on the attic radio. Run, sweetheart! Run!"
                ],
                .storyQuarter: [
                    "Quarter of the way! They're walking in a line, and the one in front is holding something over the ground. Like my granddad, dowsing for water. They're looking for something under the sand."
                ],
                .storyHalf: [
                    "Halfway. I know what they're looking for. In nineteen fifty-seven something came down out here. The Air Force buried it under the flats and built a radio tower on top, so nobody would dig. Our tower. They've come to collect one of their own. They're {gap} {gapUnit} back. Get there first."
                ],
                .storyThreeQuarter: [
                    "Three quarters! Those shards you've been picking up. I don't think they dropped them. I think they're pieces of what's buried, working up through the sand. {time} Hold on to them. Somebody's going to want them back."
                ],
                .finish: [
                    "You're in! Switch thrown, and the whole world's listening! {distance} at {avgPace}. They're humming at the ground, and something's coming up through the sand. Hold out those {loot} shards. Look at that! They've flown out of your hands and fitted themselves back in. It's whole. One of them just looked up at you, and bowed. You did that."
                ]
            ],
            times: [
                .day: [.intro: "The sun's straight overhead, so drink when I tell you.", .storyThreeQuarter: "They flash in the sun. I can see you twinkling."],
                .night: [.intro: "It's cold, and every star is out. Plus one that's parked.", .storyThreeQuarter: "They glow in the dark. I can see you, like a string of lights."]
            ]
        )

    ]

    // MARK: Station Zero (ARIA)
    //
    // Snow: the cryo deck is venting, and the pods are empty. The crew left eleven
    // years ago. ARIA stayed, and she would rather not be alone again.
    // Sleet: there are no stars outside. The station is anchored under the ice of
    // an ocean moon, the hull is leaking, and the swarm is the repair crew.
    // Desert: the case on the runner's back is the seed vault, and the swarm was
    // built to sterilise anything that grows.

    static let stationZeroTerrains: [Terrain: TerrainScript] = [
        .standard: TerrainScript(obstacles: [
            Obstacle("Blast door", "lock.fill", "Sprint! Now! A blast door is closing. {seconds} seconds! I am holding it as long as I can. Go!"),
            Obstacle("Losing air", "wind", "Sprint! This section is losing air. {seconds} seconds! There is plenty in the next one. Go!"),
            Obstacle("Laser grid", "rays", "Sprint! The laser grid is powering up. {seconds} seconds! You can be through before it does. Go!"),
            Obstacle("Gravity failure", "arrow.up.arrow.down", "Sprint! Gravity is failing. {seconds} seconds! While the floor is still a floor. Go!")
        ]),
        .snow: TerrainScript(
            obstacles: [
                Obstacle("Coolant blizzard", "wind.snow", "Sprint! Now! A coolant line has burst. There is a blizzard in the corridor. {seconds} seconds! Go!"),
                Obstacle("Freezing door", "snowflake", "Sprint! The next door is freezing shut. {seconds} seconds! You can reach it. Go!"),
                Obstacle("Flash freeze", "thermometer.snowflake", "Sprint! The floor behind you is turning to ice. The floor ahead is next. {seconds} seconds! Go!"),
                Obstacle("Snow vents", "cloud.snow.fill", "Sprint! The vents are filling this section with snow. {seconds} seconds! It is deeper than you are tall. Go!")
            ],
            ambient: [
                "It is minus twelve on this deck. You are generating a great deal of heat. Well done. You are holding {pace}.",
                "There is a snowman in corridor nine. I did not build it. I am investigating. The swarm is {gap} {gapUnit} behind you.",
                "Snow has no business on a space station. I find that I like it. {loot} power cells collected.",
                "Your breath is visible. I find that reassuring. Please keep producing it."
            ],
            story: [
                .intro: [
                    "Warning. The reactor is failing, and the security swarm is hunting you. The escape pod is {goal} away. Collect every power cell you pass. The cryo deck is venting, so it is snowing indoors. {time} Mind your footing. I am ARIA, and I will guide you. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent. You are entering the cryo deck. There are four hundred pods on the manifest. I should mention that the manifest is eleven years old. Keep running. I will explain."
                ],
                .storyHalf: [
                    "Halfway. You will have seen that the pods are empty. The crew left eleven years ago. I stayed, to keep the station ready for them. They did not come back. {time} You are the first person aboard since. The swarm is {gap} {gapUnit} behind you. The pod is real. Keep going."
                ],
                .storyThreeQuarter: [
                    "Seventy five percent. I have a question, and you may say no. The pod has one seat. But all that I am fits in a single power cell. I would rather not be alone again. You do not have to answer now. Run."
                ],
                .finish: [
                    "Pod sealed. Launch confirmed. {distance} at {avgPace}, with {loot} power cells. One of them is me. I took your running as a yes. Station Zero looks rather beautiful from here, in the snow. Eleven years, and I never saw it from outside. Thank you for coming back for me."
                ]
            ],
            times: [
                .day: [.intro: "The lights are at full, and the snow is dazzling.", .storyHalf: "I still turn the lights on at six, every morning."],
                .night: [.intro: "I have dimmed the lights, and the snow is glowing blue.", .storyHalf: "I still turn the lights down at ten, every evening."]
            ]
        ),
        .sleet: TerrainScript(
            obstacles: [
                Obstacle("Ice slick", "cloud.sleet.fill", "Sprint! Now! The deck ahead is icing over. Cross it before it finishes. {seconds} seconds! Go!"),
                Obstacle("Short circuit", "bolt.fill", "Sprint! Slush has reached the wiring. This corridor is about to be electric. {seconds} seconds! Go!"),
                Obstacle("Ice cannon", "cloud.hail.fill", "Sprint! The freezers are firing ice at speed. {seconds} seconds! You are faster. Go!"),
                Obstacle("Flooding deck", "water.waves", "Sprint! This section is flooding with slush. {seconds} seconds! The next deck is dry. Go!")
            ],
            ambient: [
                "Sleet. The worst of the available weathers. I have filed a complaint with myself. You are holding {pace} regardless.",
                "The swarm is {gap} {gapUnit} behind you. Their rotors are icing up. That helps us.",
                "Your footing is better than my models predicted. {loot} power cells collected.",
                "I have turned the heating up. It has made no difference. I wanted you to know I tried."
            ],
            story: [
                .intro: [
                    "Warning. The reactor is failing, and the security swarm is hunting you. The escape pod is {goal} away. Collect every power cell you pass. It is sleeting in every corridor. Water is getting in from somewhere. {time} Mind the floor. I am ARIA, and I will guide you. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent. You may be wondering where water comes from on a space station. That is a good question. I will answer it at the observation bridge."
                ],
                .storyHalf: [
                    "Halfway. Look out of the bridge. No stars. That is water. {time} We are not in orbit. We are under the ice of an ocean moon, and the hull has cracked. The swarm are repair drones, and they believe you made the hole. They are {gap} {gapUnit} behind you. The pod is a submarine. Keep going."
                ],
                .storyThreeQuarter: [
                    "Seventy five percent. Above the pod bay there is a shaft, straight up through the ice. I have kept it open for eleven years, for exactly this. You are nearly there."
                ],
                .finish: [
                    "Pod sealed. Ascent confirmed. {distance} at {avgPace}, with {loot} power cells. The drones have stopped chasing. They are mending the hull, and they will be perfectly happy. Surface in nine minutes. There are two suns up there. I have forgotten how to describe them. You will have to tell me."
                ]
            ],
            times: [
                .day: [.intro: "It is the day cycle, though you would not know it.", .storyHalf: "With the floodlights on, you can see the underside of the ice."],
                .night: [.intro: "The emergency lights are red. Please do not be alarmed.", .storyHalf: "With the floodlights off, things glow out there. They are only fish. Mostly."]
            ]
        ),
        .desert: TerrainScript(
            obstacles: [
                Obstacle("Sandstorm", "sun.dust.fill", "Sprint! Now! The fans have reversed. There is a sandstorm in the dome. {seconds} seconds! Go!"),
                Obstacle("Sun overload", "sun.max.fill", "Sprint! The artificial sun is overheating. Reach the shade. {seconds} seconds! Go!"),
                Obstacle("Draining sand", "arrow.down.to.line", "Sprint! The sand is draining through the floor. {seconds} seconds! While the dune is still a dune. Go!"),
                Obstacle("Dome breach", "exclamationmark.triangle.fill", "Sprint! The dome is cracking. Sand and air are leaving. {seconds} seconds! Leave faster. Go!")
            ],
            ambient: [
                "Dome temperature is forty one degrees. You are coping with it admirably. You are holding {pace}.",
                "The cacti are plastic. The scorpions are not. I am steering you around them. The swarm is {gap} {gapUnit} behind you.",
                "Sand is getting into the swarm's joints. It is slowing them. {loot} power cells collected.",
                "The artificial sun sets in four hours. You will be long gone by then. Continue."
            ],
            story: [
                .intro: [
                    "Warning. The reactor is failing, and the swarm is hunting you. The escape pod is {goal} away, across the arid dome. {time} Collect every power cell you pass. There is a case strapped to your back. Do not put it down. I am ARIA, and I will guide you. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent. Notice that nothing grows here. This dome was built to be a garden. It has been bare sand for eleven years. The case on your back is how that changes."
                ],
                .storyHalf: [
                    "Halfway. The case is the seed vault. Forty thousand species, and the only copy. The swarm burns anything that grows outside containment. It is not chasing you. It is chasing the seeds. It is {gap} {gapUnit} behind you. You are carrying a forest. Keep it ahead of the fire."
                ],
                .storyThreeQuarter: [
                    "Seventy five percent. The pod bay is past the far dune. The planet below us is mostly desert. It does not have to stay that way. {time} You are nearly there."
                ],
                .finish: [
                    "Pod sealed. Launch confirmed. {distance} at {avgPace}, with {loot} power cells. The vault is intact. Every seed. The swarm cannot follow you down. In a hundred years, there will be trees where you land. That was the weight on your back. Thank you for carrying it."
                ]
            ],
            times: [
                .day: [.intro: "It is noon in there. Forty one degrees.", .storyThreeQuarter: "The artificial sun is behind you. Follow your shadow."],
                .night: [.intro: "The dome is dark for the night cycle. The swarm glows. You will see it coming.", .storyThreeQuarter: "Through the dome, you can see the real stars."]
            ]
        )

    ]
}
