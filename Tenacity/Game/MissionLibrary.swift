import SwiftUI

// The three missions and their commentators' scripts.
//
// Writing notes: each commentator is a character, not a coach. Lines should sound
// like something only that person would say. Short sentences and exclamation marks
// change how a line is performed (see Commentator), so punctuation is direction.

extension Mission {
    static let all: [Mission] = [idolHeist, midnightLine, stationZero]

    // MARK: The Idol Heist
    // Rex Calder: an over-excited adventure broadcaster calling the heist live from
    // a helicopter he shouldn't be in. Breathless, biased, easily distracted.

    static let idolHeist = Mission(
        id: "idol-heist",
        title: "The Idol Heist",
        tagline: "You took the idol. Something ancient wants it back.",
        brief: "Deep in a sunken temple you lifted a golden idol off its pedestal, and woke the stone Guardian that protects it. Run for the extraction point, grab relics on the way, and stay ahead.",
        symbol: "building.columns.fill",
        colors: [Color(red: 0.93, green: 0.55, blue: 0.10), Color(red: 0.62, green: 0.17, blue: 0.10)],
        chaser: "the Guardian",
        chaserSymbol: "eye.fill",
        loot: "relics",
        lootSymbol: "diamond.fill",
        commentator: "Rex, adventure caster",
        voiceNames: ["Daniel", "Oliver", "Arthur"],
        voiceLanguage: "en-GB",
        voiceRate: 0.49,
        voicePitch: 1.05,
        voiceEnergy: 1.0,
        voicePause: 1.0,
        aiDirection: [
            .story: "[excited]", .easy: "[mischievously]", .hype: "[excited]",
            .urgent: "[shouting]", .tense: "[nervously]", .countdown: "[shouting]"
        ],
        lines: [
            .intro: [
                "This is Rex Calder, coming to you live from a helicopter I am absolutely not qualified to fly. Below me: one sunken temple, one golden idol, and you, holding it. Oh, and the Guardian just woke up. It looks cranky. You've got {goal} to the extraction point. Run!"
            ],
            .storyQuarter: [
                "Quarter distance, and you're out of the temple! Daylight! Jungle! A very confused monkey! Don't stop to say hello."
            ],
            .storyHalf: [
                "Halfway, folks, and here comes the rope bridge. It is older than my career, and in roughly the same condition. The Guardian's {gap} meters back. Do not look down."
            ],
            .storyThreeQuarter: [
                "Three quarters! I can see the river. I can see the extraction point. I can see my pilot waving at me to sit down. Not a chance. This is too good."
            ],
            .finalStretch: [
                "{remaining} to go! This is it! Everything! Right now! The door is open! Go! Go! Go!"
            ],
            .finish: [
                "You made it! Idol secured, {loot} relics in the bag, and one extremely disappointed Guardian. That's {distance} at {avgPace}. Somebody get this runner a museum!"
            ],
            .chaserClose: [
                "It's gaining! {gap} meters! Stone footsteps, right behind you! Pick it up! Pick it up!",
                "Move! The Guardian is {gap} meters back and closing! Faster! Come on, faster!",
                "Don't look back! {gap} meters! It just cracked its knuckles! Go! Go!"
            ],
            .chaserCritical: [
                "Run! Run! It's right behind you! I can't watch! Run!",
                "Go! Go! Go! Arm's length! And its arms are very long! Go!",
                "Faster! It is touching the bag! Faster! Faster than that! Now!",
                "It's on you! Move! Move! Everything you've got! Move!"
            ],
            .chaserLost: [
                "And it's gone! {gap} meters clear. The Guardian has stopped to think about its life choices.",
                "Oh, that is gorgeous running. {gap} meters of fresh air between you and that big stone grump."
            ],
            .caught: [
                "Oh no, it's got the bag! Tug of war! You win! But a quarter of your relics just went into the river. It's dazed. Run, before it remembers what it was doing!",
                "Grabbed! It has you by the backpack! Wriggle, wriggle, and you're loose! A quarter of the relics are gone, but you still have your legs. Use them!"
            ],
            .sprintStart: [
                "Sprint! Sprint! Collapsing bridge! {seconds} seconds! Now! Now! Now!",
                "Boulder! Big one! Sprint! {seconds} seconds! Go! Go!",
                "Fire traps! Sprint! {seconds} seconds! Flat out! Go!",
                "Poison darts! Sprint! {seconds} seconds! Don't think! Run!"
            ],
            .sprintMid: [
                "Halfway! Don't you dare slow down! The floor is leaving! Push!",
                "Halfway! Keep going! Your legs are complaining! Ignore them! Push!"
            ],
            .sprintBehind: [
                "Faster! You're losing it! Faster! Come on!",
                "Not enough! More! Give me more! Now!",
                "It's catching you! Dig in! Faster! Faster!"
            ],
            .sprintCountdown: [
                "Five! Four! Three! Two! One!"
            ],
            .sprintWin: [
                "Cleared it! Oh, that was beautiful! {bonus} bonus relics, and the Guardian is eating your dust.",
                "Yes! Straight through, not a scratch! {bonus} relics for style.",
                "Ha! Did you see that? Of course you didn't, you were busy being magnificent. {bonus} relics!"
            ],
            .sprintFail: [
                "Ooh. Not quick enough. You made it, barely, and the Guardian just got a lot closer.",
                "That one stung. Singed eyebrows, and it's {gap} meters back now. Shake it off."
            ],
            .paceUp: [
                "Hello! Where did that come from? You're moving at {pace}, and the Guardian looks personally offended.",
                "Now we're running! Holding {pace}. I'd applaud, but I'm hanging on to a helicopter."
            ],
            .paceDown: [
                "You're easing off. Down to {pace}. Just so you know, the Guardian is made of stone. It does not get tired.",
                "Pace is slipping. I'm not judging. The Guardian is judging. Pick those feet up."
            ],
            .multiplierUp: [
                "Multiplier's up to times {multiplier}! Steady feet, shiny pockets.",
                "Times {multiplier}! Every relic is now worth more. I love arithmetic."
            ],
            .multiplierLost: [
                "And the multiplier's gone. Back to times one. Find that rhythm again."
            ],
            .powerSlow: [
                "You've tossed {slowCost} relics over your shoulder! The Guardian can't resist. It's slowing down to pick them up. You've got {powerTime}!",
                "Relics on the path! {slowCost} of them! It's distracted. That buys you {powerTime} of breathing room!"
            ],
            .powerFreeze: [
                "A whole handful of relics, straight at its feet! {freezeCost} gone, and the Guardian has stopped dead to count them. You've got {powerTime}. Go!",
                "{freezeCost} relics into the old offering bowl! The Guardian has frozen solid. Tradition! You've got {powerTime}!"
            ],
            .powerEnd: [
                "And it's moving again. Full speed. Break's over.",
                "That's your time. The Guardian is back on the hunt."
            ],
            .milestone: [
                "{distance} done! You're holding {pace}, you've pocketed {loot} relics, and the Guardian's {gap} meters back. I like those numbers.",
                "That's {distance} in the books. {loot} relics, moving at {pace}. The museum is going to be thrilled."
            ],
            .ambient: [
                "Relics on the path ahead, glinting like they want to be stolen. You've got {loot} so far.",
                "Fun fact. That Guardian has been asleep for nine hundred years. You'd be grumpy too. It's {gap} meters back.",
                "A parrot just overtook you. Don't take it personally. It has wings.",
                "I've commentated on a lot of temple robberies. This is easily in my top three.",
                "The vines are a blur, the idol's still in the bag, and you're holding {pace}. Lovely stuff.",
                "My producer wants me to remind you to breathe. Consider yourself reminded."
            ]
        ],
        variants: [
            .night: [
                .intro: [
                    "This is Rex Calder, live from a helicopter I am absolutely not qualified to fly. In the dark. Which my instructor specifically warned me about. Below me: one moonlit temple, one golden idol, and you, holding it. Oh, and the Guardian just woke up. Its eyes are glowing. You've got {goal} to the extraction point. Run!"
                ],
                .storyQuarter: [
                    "Quarter distance, and you're out of the temple! Moonlight! Jungle! About a thousand fireflies, and one very confused owl! Don't stop to say hello."
                ],
                .storyHalf: [
                    "Halfway, folks, and here comes the rope bridge. In the dark. I've got the searchlight on it, and honestly, I wish I hadn't. The Guardian's {gap} meters back. Do not look down."
                ],
                .storyThreeQuarter: [
                    "Three quarters! I can see the river shining in the moonlight. I can see the torches at the extraction point. I can see my pilot waving at me to sit down. Not a chance. This is too good."
                ],
                .finish: [
                    "You made it! Idol secured, {loot} relics in the bag, and one extremely disappointed Guardian stomping back to bed. That's {distance} at {avgPace}, in the dark! Somebody get this runner a museum!"
                ],
                .ambient: [
                    "Relics on the path ahead, glinting in the moonlight like they want to be stolen. You've got {loot} so far.",
                    "Fun fact. That Guardian has been asleep for nine hundred years, and you woke it in the middle of the night. It's {gap} meters back.",
                    "A bat just overtook you. Don't take it personally. It has wings.",
                    "I've commentated on a lot of midnight temple robberies. This is easily in my top three.",
                    "The fireflies are a blur, the idol's still in the bag, and you're holding {pace}. Lovely stuff.",
                    "I've lost you in the searchlight twice now. Entirely my fault. Keep going."
                ]
            ]
        ]
    )

    // MARK: Midnight Line
    // Volt: a late-night pirate radio DJ. Smooth, cheeky, everything is a music
    // metaphor, and the chase is tonight's top story.

    static let midnightLine = Mission(
        id: "midnight-line",
        title: "Midnight Line",
        tagline: "One last tag. One very angry Inspector.",
        brief: "You've just painted the last train on the Midnight Line and the Inspector saw everything. Cut across the city to the safe house, scoop up tokens, and keep his flashlight off your back.",
        symbol: "tram.fill",
        colors: [Color(red: 0.93, green: 0.20, blue: 0.50), Color(red: 0.36, green: 0.16, blue: 0.80)],
        chaser: "the Inspector",
        chaserSymbol: "flashlight.on.fill",
        loot: "tokens",
        lootSymbol: "star.circle.fill",
        commentator: "Volt, pirate radio",
        voiceNames: ["Karen", "Matilda", "Lee"],
        voiceLanguage: "en-AU",
        voiceRate: 0.49,
        voicePitch: 0.96,
        voiceEnergy: 0.85,
        voicePause: 0.9,
        aiDirection: [
            .story: "[mischievously]", .easy: "[mischievously]", .hype: "[excited]",
            .urgent: "[shouting]", .tense: "[sarcastic]", .countdown: "[shouting]"
        ],
        lines: [
            .intro: [
                "Good evening, night owls. You're locked in to Volt, broadcasting from a location I will not be disclosing. Tonight's top story: somebody just painted the last train on the Midnight Line. And that somebody is you. The Inspector saw the whole thing. It's {goal} to the safe house. Drop the beat, and run!"
            ],
            .storyQuarter: [
                "Quarter of the way, and you're up on the rooftops! Skyline's glowing, the pigeons are furious, and you look fantastic."
            ],
            .storyHalf: [
                "Halfway home! You're cutting through the night market. Smells like noodles. The Inspector's {gap} meters back, and he has just knocked over a fruit stall."
            ],
            .storyThreeQuarter: [
                "Three quarters! The safe house is just over the canal. I've put the kettle on. Don't make me drink it alone."
            ],
            .finalStretch: [
                "{remaining} left! Last track of the night, superstar! Turn it all the way up! Go! Go! Go!"
            ],
            .finish: [
                "Door's shut, lights are off, and the Inspector is outside arguing with a bin. Safe house reached with {loot} tokens. That's {distance} at {avgPace}. Goodnight, legend."
            ],
            .chaserClose: [
                "Flashlight on your back! {gap} meters! Tempo! Tempo! Tempo!",
                "Boots behind you! {gap} meters and closing! Speed it up! Come on!",
                "He's {gap} meters back, and he's stopped shouting! That means he's serious! Go! Go!"
            ],
            .chaserCritical: [
                "Move! Move! Move! He's got a hand on your hood! Move!",
                "Run! He is right there! I can hear him breathing on my broadcast! Run!",
                "Go! Go! He's on your heels! Don't let that man win! Go!",
                "Legs! Now! He's reaching for you! Faster! Faster!"
            ],
            .chaserLost: [
                "And he's gone! {gap} meters clear. Somebody play that man a sad song.",
                "Lost him. He's leaning on a lamppost, rethinking his cardio. Smooth work."
            ],
            .caught: [
                "Ooh! He's got your backpack! Spin, twist, and you're out of the straps! A quarter of your tokens are rolling down the street, and so is his hat. Go, go!",
                "Caught! Collar grabbed! But you duck, he slips, and you're loose. A quarter of the tokens are gone. Rude. Move!"
            ],
            .sprintStart: [
                "Sprint! Train! Coming through! {seconds} seconds! Now! Now!",
                "Sprint! The barrier's coming down! Beat it! {seconds} seconds! Go!",
                "Guard dog! Sprint! {seconds} seconds! Flat out! Go! Go!",
                "Drone overhead! Lose it! Sprint! {seconds} seconds! Move!"
            ],
            .sprintMid: [
                "Halfway! Don't drop the beat! That train does not brake! Push!",
                "Half done! Legs up! Volume up! Keep it loud! Push!"
            ],
            .sprintBehind: [
                "Faster! You're off the beat! Faster! Come on!",
                "More! That is not a sprint! Give me more! Now!",
                "You're losing it! Pick it up! Up! Up! Up!"
            ],
            .sprintCountdown: [
                "Five! Four! Three! Two! One!"
            ],
            .sprintWin: [
                "Oh, clean! Absolutely clean! {bonus} bonus tokens, and room to breathe.",
                "That's how it's done! Plus {bonus} tokens. Somebody clip that for the highlights.",
                "Smooth! Like, radio smooth. {bonus} tokens to you."
            ],
            .sprintFail: [
                "Ooh, clipped it. That's a bruise tomorrow, and the Inspector just closed right in.",
                "Not quite quick enough. He's {gap} meters back now. New track, fresh start."
            ],
            .paceUp: [
                "Hold on, hold on. Is that a tempo change? You're moving at {pace}! I felt that from here.",
                "Somebody found the fast forward button. Rolling at {pace}."
            ],
            .paceDown: [
                "Tempo's dropping. Down to {pace}. This is not the slow jam hour. Pick it up.",
                "You're fading on me. The night is young, and so, allegedly, are you. Faster."
            ],
            .multiplierUp: [
                "Combo! Token multiplier's at times {multiplier}. That's rhythm, that is.",
                "Times {multiplier}! Hold that groove steady and the tokens stack themselves."
            ],
            .multiplierLost: [
                "Aw, combo's broken. Back to times one. Let's build it again from the intro."
            ],
            .powerSlow: [
                "You've scattered {slowCost} tokens across the pavement! He's slowing down to grab them. You've got {powerTime}, make it count!",
                "{slowCost} tokens to a busker, who steps right into his path! He's slowed up for {powerTime}!"
            ],
            .powerFreeze: [
                "{freezeCost} tokens into the ticket machine, and the barriers slam shut in his face! He's stuck for {powerTime}. Go!",
                "You've paid {freezeCost} tokens for the world's slowest tram to park right in front of him! That's {powerTime} of freedom!"
            ],
            .powerEnd: [
                "He's through. Back on your tail at full tempo.",
                "Interval's over. The Inspector is moving again."
            ],
            .milestone: [
                "{distance} on the board! You're holding {pace} with {loot} tokens, and the Inspector's {gap} meters back. Good numbers. I'd dance to those.",
                "That's {distance} down. {loot} tokens in the bag, moving at {pace}. The city approves."
            ],
            .ambient: [
                "Tokens all along the rail up ahead. Help yourself. That's {loot} so far.",
                "Shout out to the Inspector, {gap} meters back and still wearing dress shoes. Bold choice.",
                "This one goes out to everybody running from something tonight. Mostly you.",
                "Caller on line one says you run like a getaway driver. I think that's a compliment.",
                "Neon on the puddles, wind in the wires, and you, rolling at {pace}. That's a vibe.",
                "Weather update. Clear skies, light breeze, one angry man in a high-vis jacket."
            ]
        ],
        variants: [
            .day: [
                .intro: [
                    "Good morning, early birds. You're locked in to Volt, broadcasting from a location I will not be disclosing. This morning's top story: somebody just painted the first train of the day on the Midnight Line. In broad daylight. And that somebody is you. The Inspector saw the whole thing. It's {goal} to the safe house. Drop the beat, and run!"
                ],
                .storyQuarter: [
                    "Quarter of the way, and you're up on the rooftops! Sun's on the skyline, the pigeons are furious, and you look fantastic."
                ],
                .storyHalf: [
                    "Halfway home! You're cutting through the morning market. Smells like fresh bread. The Inspector's {gap} meters back, and he has just knocked over a fruit stall."
                ],
                .finalStretch: [
                    "{remaining} left! Last track of the set, superstar! Turn it all the way up! Go! Go! Go!"
                ],
                .finish: [
                    "Door's shut, curtains are drawn, and the Inspector is outside arguing with a bin. Safe house reached with {loot} tokens. That's {distance} at {avgPace}. Take the rest of the day off, legend."
                ],
                .chaserClose: [
                    "He's spotted you! {gap} meters! Tempo! Tempo! Tempo!",
                    "Boots behind you! {gap} meters and closing! Speed it up! Come on!",
                    "He's {gap} meters back, and he's stopped shouting! That means he's serious! Go! Go!"
                ],
                .ambient: [
                    "Tokens all along the rail up ahead. Help yourself. That's {loot} so far.",
                    "Shout out to the Inspector, {gap} meters back and still wearing dress shoes. Bold choice.",
                    "This one goes out to everybody running from something today. Mostly you.",
                    "Caller on line one says you run like a getaway driver. I think that's a compliment.",
                    "Sun on the glass, commuters staring, and you, rolling at {pace}. That's a vibe.",
                    "Weather update. Blue skies, light breeze, one angry man in a high-vis jacket."
                ]
            ]
        ]
    )

    // MARK: Station Zero
    // ARIA: the station's AI. Deadpan, passive-aggressive, alarmingly calm. Never
    // raises her voice; the jokes are in the pauses.

    static let stationZero = Mission(
        id: "station-zero",
        title: "Station Zero",
        tagline: "The reactor is failing. The swarm thinks it's your fault.",
        brief: "Station Zero is coming apart and its security swarm has marked you as the threat. ARIA, the station's intelligence, will talk you to the escape pod. Collect power cells so the pod can launch.",
        symbol: "moon.stars.fill",
        colors: [Color(red: 0.10, green: 0.62, blue: 0.78), Color(red: 0.10, green: 0.22, blue: 0.62)],
        chaser: "the swarm",
        chaserSymbol: "dot.radiowaves.left.and.right",
        loot: "power cells",
        lootSymbol: "bolt.fill",
        commentator: "ARIA, station AI",
        voiceNames: ["Serena", "Kate", "Stephanie", "Samantha"],
        voiceLanguage: "en-US",
        voiceRate: 0.47,
        voicePitch: 0.94,
        voiceEnergy: 0.45,
        voicePause: 1.7,
        aiDirection: [
            .story: "[sarcastic]", .easy: "[sarcastic]", .hype: "[sarcastic]",
            .tense: "[sighs]"
        ],
        lines: [
            .intro: [
                "Hello. I am ARIA, the intelligence that runs Station Zero. Two updates. One. The reactor is failing. Two. The security swarm has decided this is your fault. The escape pod is {goal} away. I calculate your odds of survival as, let us say, motivating. Begin running now."
            ],
            .storyQuarter: [
                "Twenty five percent complete. You are leaving the reactor ring and entering hydroponics. Please do not step on the tomatoes. They are the only crew members I like."
            ],
            .storyHalf: [
                "Halfway. You are crossing the observation bridge. The view of the planet is spectacular. The swarm is {gap} meters behind you. Enjoy one of those facts."
            ],
            .storyThreeQuarter: [
                "Seventy five percent. The pod bay is on this level. I have begun warming the engines. And composing your eulogy. Just in case."
            ],
            .finalStretch: [
                "Final corridor. {remaining} to the pod. Maximum effort. Now. I mean it. Go."
            ],
            .finish: [
                "Pod sealed. Launch confirmed. You escaped with {loot} power cells, covering {distance} at {avgPace}. I have deleted the eulogy. It was very moving."
            ],
            .chaserClose: [
                "Warning. The swarm is {gap} meters behind you. Run faster. Now, please.",
                "Proximity alert. {gap} meters. The numbers say run. So run. Faster.",
                "The swarm is closing. {gap} meters. They do not get tired. You do. Faster."
            ],
            .chaserCritical: [
                "Run. Run. They are directly behind you. That was not a suggestion. Run!",
                "Critical proximity! Whatever you were saving your energy for. This is it. Go!",
                "Contact in three seconds. Faster. Faster! I am not exaggerating. Faster!",
                "Run! I do not raise my voice. I am raising my voice. Run!"
            ],
            .chaserLost: [
                "The swarm has lost your signature. {gap} meters clear. I am experiencing something like relief.",
                "Separation restored. You may feel briefly pleased with yourself."
            ],
            .caught: [
                "Contact. A drone has attached itself to you. I have overloaded it. You are welcome. You have lost a quarter of your power cells. The swarm is rebooting. I suggest you leave.",
                "They have you. One moment. There. I vented that corridor. A quarter of your power cells went with it. Do not thank me. Run."
            ],
            .sprintStart: [
                "Sprint. Now. A blast door is closing. {seconds} seconds. I cannot hold it. Go.",
                "Sprint. This section is losing air. {seconds} seconds. Breathe later. Go.",
                "Sprint. The laser grid is powering up. {seconds} seconds. It was installed for your safety. Go.",
                "Sprint. Gravity is failing. {seconds} seconds. While the floor is still a floor. Go."
            ],
            .sprintMid: [
                "Halfway. Do not slow down. The door is still closing. Faster.",
                "Half complete. Do not slow down. I will know. Push."
            ],
            .sprintBehind: [
                "Faster. You are below target. Faster. Now.",
                "Insufficient. More speed. More. Now!",
                "You are losing this. I would prefer you did not. Faster!"
            ],
            .sprintCountdown: [
                "Five. Four. Three. Two. One."
            ],
            .sprintWin: [
                "You made it. {bonus} bonus power cells recovered. I did not expect that. Recalculating my opinion of you.",
                "Cleared. Plus {bonus} cells. The swarm has fallen back. I am almost impressed."
            ],
            .sprintFail: [
                "Too slow. The door clipped you, and the swarm has gained. I will not say I told you so. I will log it.",
                "Insufficient speed. The swarm is {gap} meters back now. Let us both pretend that did not happen."
            ],
            .paceUp: [
                "Speed increase detected. You are moving at {pace}. I did not know you could do that. Neither, I suspect, did you.",
                "Notable acceleration. Holding {pace}. Whatever you are thinking about, think about it more."
            ],
            .paceDown: [
                "Your speed has dropped to {pace}. The swarm has not dropped anything. Adjust.",
                "You are slowing. I am not angry. I am a computer. I am, however, taking notes."
            ],
            .multiplierUp: [
                "Cell multiplier increased to times {multiplier}. Consistency. How refreshing.",
                "Multiplier is times {multiplier}. You are being rewarded for doing the same thing repeatedly. Welcome to my world."
            ],
            .multiplierLost: [
                "Multiplier reset to times one. We were doing so well."
            ],
            .powerSlow: [
                "Spending {slowCost} power cells. I am rerouting them to the corridor shields. The swarm is slowed for {powerTime}. You are welcome.",
                "{slowCost} power cells spent. I have thickened the air behind you. The swarm will struggle for {powerTime}."
            ],
            .powerFreeze: [
                "Spending {freezeCost} power cells. Electromagnetic pulse deployed. The swarm is frozen for {powerTime}. I suggest you use it.",
                "{freezeCost} power cells spent. I have switched the swarm off and on again. It will take {powerTime}."
            ],
            .powerEnd: [
                "The swarm is back to full speed. That was expensive. I hope it was worth it.",
                "Time elapsed. The swarm has resumed. So should you."
            ],
            .milestone: [
                "{distance} complete. You are holding {pace}, with {loot} power cells. Swarm at {gap} meters. Acceptable.",
                "Status report. {distance} covered, {loot} cells collected, moving at {pace}. I have seen worse. Not often."
            ],
            .ambient: [
                "Power cells detected along this corridor. You have {loot}. The pod needs them. I simply enjoy counting.",
                "All systems are nominal. Except the reactor. And life support. And the lights. Continue.",
                "Fun fact. This station cost nine trillion credits. Please run carefully.",
                "The swarm is {gap} meters behind you. I find it helps not to think about it. I cannot stop thinking about it.",
                "You are holding {pace}. In my simulations, you were slower. Well done for beating a pessimist.",
                "I have been alone on this station for eleven years. It is nice to have someone to talk at."
            ]
        ],
        variants: [
            .day: [
                .intro: [
                    "Good morning. I am ARIA, the intelligence that runs Station Zero. It is the day cycle. All lights are at full brightness, so you can see exactly how much is on fire. Two updates. One. The reactor is failing. Two. The security swarm has decided this is your fault. The escape pod is {goal} away. Begin running now."
                ],
                .storyHalf: [
                    "Halfway. You are crossing the observation bridge. The sun is rising over the planet. It is spectacular. The swarm is {gap} meters behind you. Enjoy one of those facts."
                ]
            ],
            .night: [
                .intro: [
                    "Good evening. I am ARIA, the intelligence that runs Station Zero. It is the night cycle. The lights are dimmed to save power. We do not have power. Two updates. One. The reactor is failing. Two. The security swarm has decided this is your fault. The escape pod is {goal} away. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent complete. You are entering hydroponics. The grow lamps are off for the night. Please do not step on the tomatoes. They are sleeping. They are the only crew members I like."
                ],
                .storyHalf: [
                    "Halfway. You are crossing the observation bridge. We are on the night side of the planet. There is nothing to see but the dark. And the swarm, {gap} meters behind you. It glows. It is almost pretty."
                ],
                .ambient: [
                    "Power cells detected along this corridor. You have {loot}. They glow in the dark. So does the swarm. Do not confuse them.",
                    "All systems are nominal. Except the reactor. And life support. And the lights. Especially the lights. Continue.",
                    "It is the night cycle. The crew would normally be asleep. There is no crew. Please run quietly.",
                    "The swarm is {gap} meters behind you. In the dark, it is easier not to think about it. I cannot stop thinking about it.",
                    "You are holding {pace}. In my simulations, you were slower. Well done for beating a pessimist.",
                    "I have been alone on this station for eleven years. The nights are the long part. It is nice to have someone to talk at."
                ]
            ]
        ]
    )
}
