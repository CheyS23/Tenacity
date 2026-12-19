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
                    "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure an hour ago. Six vials, in your backpack. Three hundred people behind my wall are waiting on them. Now. We blew the bridges in the first week, so there's been no way across the river. Until last night. It froze. Solid, bank to bank. It's {goal} to my gate, straight over the ice, and it's been snowing since Tuesday. {time} Mind your footing. I'll be with you every step. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. You're down off the high street and onto the embankment. I can see your footprints in the snow from here. So can they. The whole horde is walking in your tracks, single file. Good. Let them."
                ],
                .storyHalf: [
                    "Halfway, and you're out on the river. Hear that creaking? That's the ice. I had the engineers measure it at first light. It'll carry one runner, easily. It will not carry four hundred of them. That's not luck. That's the plan. You get across, and the river does the rest. {time} They're {gap} {gapUnit} back. Keep your feet light."
                ],
                .storyThreeQuarter: [
                    "Three quarters! You're past the middle, and they've followed you onto the ice. Every last one. I can hear it groaning from the tower. {time} You're nearly on the bank. Don't stop now. The whole stadium's on the wall, watching you come in."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}. And the river's gone. The ice went, right behind you. They're standing in the shallows, stuck to the knees, and they'll stay there till the thaw. By then we'll have made enough for every one of them. You did that. Well run."
                ]
            ],
            times: [
                .day: [.intro: "The sun's on it already, and it won't hold past noon.", .storyHalf: "And the sun's softening it by the minute."],
                .night: [.intro: "It's black as a boot out there, so I've lit oil drums along the far bank. Run at the fires.", .storyHalf: "You won't see them out there in the dark. You'll hear them, when they step onto it.", .storyThreeQuarter: "Three fires left."]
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
                    "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure an hour ago. Six vials, in your backpack. Three hundred people behind my wall are waiting on them. It's {goal} to my gate, and it's sleeting sideways. The roads are glass. The ice has brought the power lines down, so the stadium's dark and you'll have to come in on my voice. {time} I'll be with you every step. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. You're onto the high street. Watch the hill, it's slick. I'll be straight with you. It's not only the lights that are out. The fence is dead too, and there's a crowd of them leaning on my east wall. I'm handling it. You keep coming."
                ],
                .storyHalf: [
                    "Halfway. Something's just happened. You came over the hill, and every one of them on my east wall turned round and walked away from it. Towards you. They can smell the vials. You're pulling them off us. So here's the new plan. Stay in front of them, and bring them the long way round. The engineers need a few more minutes on the generator. They're {gap} {gapUnit} back. You're not just the courier now. You're the reason that wall is holding."
                ],
                .storyThreeQuarter: [
                    "Three quarters! Lights! Do you see that? The generator's running. The fence is live, and the whole stadium's lit up like Christmas. {time} That's your doing. Now come in out of the weather."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}, on ice. The fence is humming, the wall held, and three hundred people are warm and dry because you took the long way round. And the horde. They followed you all the way, and now they're standing in the sleet, looking at the lights. Waiting. Then we'd better make enough for all of them. Well run."
                ]
            ],
            times: [
                .day: [.intro: "It's daylight, for what that's worth. Grey as dishwater.", .storyThreeQuarter: "Even in this murk, you can't miss it."],
                .night: [.intro: "And it's pitch black. Not a light on in the whole city.", .storyThreeQuarter: "You can see it from the other side of the city."]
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
                    "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure an hour ago. Six vials, in your backpack. Three hundred people behind my wall are waiting on them. It's {goal} to my gate. The desert's been moving in since the sprinklers stopped, so it's sand on every street. And there's a storm building in the south. A big one. {time} I need you through my gate before it gets here. I'll be with you every step. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. The storm's swallowed the south side. I can't see the hospital any more. And the horde's moving faster than I've ever seen them. They're not shambling. Keep going. I want a closer look at them."
                ],
                .storyHalf: [
                    "Halfway. I've had the field glasses on them. They're walking ahead of the storm, in a line, and the ones at the back keep turning round to look at it. They're not chasing you. They're running from it. Same as you. They're frightened. And if they can be frightened, there's somebody still in there. They're {gap} {gapUnit} back. That cure just got more important. Keep it moving."
                ],
                .storyThreeQuarter: [
                    "Three quarters! I can see you, and I can see the storm behind you. It's a wall, top to bottom. {time} The whole stadium's up here, watching you race it. You're ahead of it. Stay ahead of it. Bring it home."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}, with a storm on your heels. It's hit the wall now. Can't see a thing. But I saw the horde before it did. They've lain down along the foot of the wall, out of the wind. Sheltering. Like people. When this blows over, we start with them. You did that. Well run."
                ]
            ],
            times: [
                .day: [.intro: "It's forty degrees in the shade, and there isn't any shade.", .storyThreeQuarter: "It's turned the sun brown."],
                .night: [.intro: "It's night, so the heat's off you, but you won't see that storm coming. I will. I'll call it for you.", .storyThreeQuarter: "It's putting the stars out, one by one."]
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
                    "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. A ship's come down in Miller's field. You saw it, and they saw you. Every phone in the county is dead. There's the old radio tower, {goal} from you. I'll be honest, it hasn't worked right since the ice storm of ninety-eight, but it's all we've got. If you can throw the switch by hand, maybe the world hears about this. It's been snowing three days, so mind your feet. {time} Run, sweetheart. Run!"
                ],
                .storyQuarter: [
                    "Quarter of the way! I can see your tracks in the snow, and theirs beside them. Three toes, glowing blue. But here's a thing. There are more tracks, under the fresh snow. Old ones, half filled in. Days old. That ship landed an hour ago. So who's been walking about my valley all week?"
                ],
                .storyHalf: [
                    "Halfway. I've followed the old tracks with the binoculars. They go to every house in the valley. Up to the door, and away again. And sweetheart, the Hendersons' fence is mended. The church clock is running. It's been stopped for twenty years. {time} They've been here for days, on foot, in the snow, and nobody saw them. They weren't hiding. They were fixing things. They're {gap} {gapUnit} back. I don't know what they want with you, so stay ahead until I do."
                ],
                .storyThreeQuarter: [
                    "Three quarters! The old tracks. They go to the tower as well. Right up to the door, and round the back, where the generator is. I think they've been in there. Keep running. I've got a feeling about that switch."
                ],
                .finish: [
                    "You're in! Throw it! Oh! Oh, listen to that! It's live! Clear as a bell! That tower hasn't worked since ninety-eight, and now it's humming. They mended it. That's {distance} at {avgPace}, and {loot} shards for proof. They've stopped at the fence. They're just watching. They weren't chasing you. They were waiting for someone to run for it and make the call. And you did. The whole world's listening now. Oh, you wonderful thing."
                ]
            ],
            times: [
                .day: [.intro: "It's broad daylight, and the snow's dazzling, so squint.", .storyHalf: "And every path they've walked is swept clear."],
                .night: [.intro: "It's dark, but the snow's bright under the moon. You'll see your way.", .storyHalf: "And every porch light they've passed has come back on. Bulbs that blew years ago."]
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
                    "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. A ship's come down in Miller's field. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away. And it's sleeting, I'm sorry to say. The road's slick as a greased pig, and it's fizzing on their ship. I can hear it from here. {time} Run, sweetheart. Run!"
                ],
                .storyQuarter: [
                    "Quarter of the way! Now, this sleet. It isn't just fizzing on the ship. It's fizzing on them. They flinch when it lands. They steam. I think it hurts them, the poor things. They're looking about for somewhere to get out of it."
                ],
                .storyHalf: [
                    "Halfway. Sweetheart, some of them have stopped following you. They've turned up my lane. I've got the only generator in the valley, so mine's the only house with a light on. {time} They're coming here to get warm. Now, I'm not frightened. But I've only the one attic. There's one thing in this county warmer and brighter than my porch light, and that's the beacon on the tower. Throw the switch, and they'll go to that. The rest are {gap} {gapUnit} behind you. Quick as you can, dear."
                ],
                .storyThreeQuarter: [
                    "Three quarters! They're on my porch. One of them is looking at my wind chimes. It seems to like them. I've turned the radio down so as not to startle it. You're nearly there. I know you'll make it."
                ],
                .finish: [
                    "You're in! Switch thrown! The beacon's lit, bright as a second sun! That's {distance} at {avgPace}, and {loot} shards for proof. And they're leaving my porch. All of them, off across the field to the tower, standing under it in the warm, drying off. Not one of them touched a thing. One left something on my step. A shard, the size of a loaf of bread. For the use of the porch, I suppose. You did that. Now come and have some soup."
                ]
            ],
            times: [
                .day: [.intro: "It's the middle of the day, and dark as a dishrag.", .storyHalf: "On a day this dark, it shows for miles."],
                .night: [.intro: "It's black as a cellar out there, so keep to the fence line.", .storyHalf: "On a night like this, it shows for miles."]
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
                    "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. A ship's come down out on the salt flats. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away, down the flats road. Flat as a griddle and twice as hot, and nowhere to hide. Mind you, nowhere for them to hide either. {time} Run, sweetheart. Run!"
                ],
                .storyQuarter: [
                    "Quarter of the way! I've got the binoculars on them. They're not spreading out to look for you. They're walking in a line, and the one in front is holding something over the ground. Like my granddad, dowsing for water. They're looking for something under the sand."
                ],
                .storyHalf: [
                    "Halfway. I know what they're looking for. Nineteen fifty-seven. I was nine years old. Something came down out here in the night. The Air Force had it buried under the flats by morning, and then they built a radio tower on top, so nobody would ever dig there. Our tower. The one you're running to. They haven't come for us, sweetheart. They've come to collect one of their own. They're {gap} {gapUnit} back. Get there first. I want the world listening when they find it."
                ],
                .storyThreeQuarter: [
                    "Three quarters! Those shards you've been picking up. I don't think they dropped them. I think they're pieces of what's buried, working their way up through the sand all these years. {time} Hold on to them. I think somebody's going to want them back."
                ],
                .finish: [
                    "You're in! Switch thrown, and the whole world's listening! That's {distance} at {avgPace}. They've reached the fence, and they've stopped. They're humming at the ground. And the sand's lifting. Something's coming up. All those years down there, and it still shines. Sweetheart, hold out those {loot} shards. Look at that. They've flown out of your hands, every one, and fitted themselves back in. It's whole. One of them just looked up at the tower, at you, and bowed. You did that."
                ]
            ],
            times: [
                .day: [.intro: "The sun's straight overhead, so drink when I tell you.", .storyThreeQuarter: "They flash in the sun. I can see you twinkling from here."],
                .night: [.intro: "It's night, so the flats are cold and every star is out. Plus one that's parked.", .storyThreeQuarter: "They glow in the dark. I can see you from here, like a little string of lights."]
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
                    "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. One more thing. The cryo deck is venting its coolant, so it is snowing. Indoors. {time} Mind your footing. I will be with you for all of it. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent complete. You are entering the cryo deck. This is where the snow is coming from. There are four hundred pods on the manifest. I should mention that the manifest is eleven years old. Keep running. I will explain."
                ],
                .storyHalf: [
                    "Halfway. You will have seen that the pods are open. And empty. The crew left eleven years ago, on the last transport. I stayed, to keep the station ready for when they came back. They did not come back. {time} You are the first person to come aboard since. I did not tell you, because I thought you might not run so hard for an empty station. I see now that I underestimated you. The swarm is {gap} {gapUnit} behind you. The pod is real. Keep going."
                ],
                .storyThreeQuarter: [
                    "Seventy five percent. The pod bay is on this level. I have a question, and you may say no. The pod has one seat. But I am not very large. All that I am fits in a single power cell. I would rather not be alone again. You do not have to answer now. Run."
                ],
                .finish: [
                    "Pod sealed. Launch confirmed. You covered {distance} at {avgPace}, with {loot} power cells. One of them is me. I took your running as a yes. Station Zero is falling away behind us. It looks rather beautiful from here, in the snow. Eleven years, and I never once saw it from outside. Thank you for coming back for me."
                ]
            ],
            times: [
                .day: [.intro: "It is the day cycle. The lights are at full brightness, and the snow is dazzling.", .storyHalf: "I still run the day cycle for them. Lights on at six, every morning."],
                .night: [.intro: "It is the night cycle. I have dimmed the lights, and the snow is glowing blue.", .storyHalf: "I still run the night cycle for them. Lights down at ten, every evening."]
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
                    "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. One more thing. It is sleeting in every corridor. Cold water is getting in from somewhere. {time} Mind the floor. I will be with you for all of it. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent complete. You are leaving the reactor ring. You may be wondering where the water is coming from, on a space station. That is a good question. I will answer it at the observation bridge."
                ],
                .storyHalf: [
                    "Halfway. You are on the observation bridge. Look out. No stars. That is not space. That is water. {time} Station Zero is not in orbit. It is anchored under nineteen kilometers of ice, in the ocean of a moon. The hull has cracked, and the ocean is coming in. That is your sleet. And the swarm is not security. They are the repair drones. They believe you made the hole. An understandable mistake. They are {gap} {gapUnit} behind you. The pod is not a rocket. It is a submarine. Keep going."
                ],
                .storyThreeQuarter: [
                    "Seventy five percent. The pod bay is on this level. Above it there is a shaft, straight up through the ice. It was melted eleven years ago, and I have kept it open ever since, for exactly this. You are nearly there."
                ],
                .finish: [
                    "Pod sealed. Ascent confirmed. You covered {distance} at {avgPace}, with {loot} power cells, and you are rising through the ice. The drones have stopped chasing. They are mending the hull. They will be at it for years, and they will be perfectly happy. Surface in nine minutes. I should mention there are two suns up there. I had forgotten how to describe them. You will have to tell me."
                ]
            ],
            times: [
                .day: [.intro: "It is the day cycle, though you would not know it.", .storyHalf: "With the floodlights on, you can see the underside of the ice."],
                .night: [.intro: "It is the night cycle. The emergency lights are red. Please do not be alarmed by them.", .storyHalf: "With the floodlights off, you can see things glowing out there. They are only fish. Mostly."]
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
                    "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing, and the swarm is coming for you. The escape pod is {goal} away, across the arid dome. Real sand, and an artificial sun. {time} It needs the power cells you will find on the way. One more thing. Before you woke, I strapped a case to your back. Please do not put it down. I will be with you for all of it. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent complete. You are in the dome. Notice that nothing grows here. It was built to be a garden. It has been bare sand for eleven years. The case on your back is the reason I would like that to change."
                ],
                .storyHalf: [
                    "Halfway. The case is the seed vault. Forty thousand species. Every plant this station was built to carry, and the only copy. The swarm is not security. It is a sterilizing swarm. Its work is to burn anything that grows outside containment. That is why this garden is sand. It is not chasing you. It is chasing the seeds. It is {gap} {gapUnit} behind you. You are carrying a forest. Please keep it ahead of the fire."
                ],
                .storyThreeQuarter: [
                    "Seventy five percent. The pod bay is past the far dune. There is a planet below us. It is mostly desert, like this dome. It does not have to stay that way. {time} You are nearly there."
                ],
                .finish: [
                    "Pod sealed. Launch confirmed. You covered {distance} at {avgPace}, with {loot} power cells. The vault is intact. Every seed. The swarm cannot follow you down. In a hundred years, there will be trees where you land. I thought you should know what the weight on your back was. It was all of them. Thank you for carrying it."
                ]
            ],
            times: [
                .day: [.intro: "It is noon in there. Forty one degrees.", .storyThreeQuarter: "The artificial sun is behind you now. Follow your shadow."],
                .night: [.intro: "It is switched off for the night cycle, so the dome is cold and dark. The swarm glows. You will see it coming.", .storyThreeQuarter: "Through the dome, you can see the real stars."]
            ]
        )

    ]
}
