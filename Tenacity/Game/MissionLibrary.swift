import SwiftUI

// The three missions and their commentators' scripts.
//
// Writing notes: each commentator is a character, not a coach. Lines should sound
// like something only that person would say. Short sentences and exclamation marks
// change how a line is performed (see Commentator), so punctuation is direction.

extension Mission {
    static let all: [Mission] = [deadCity, theLanding, stationZero]

    // MARK: Dead City
    // Sergeant Finch: a gruff watchtower sergeant talking a runner across a fallen
    // city. Barks orders, gallows humor, and proud of you in a way he'd never admit.

    static let deadCity = Mission(
        id: "dead-city",
        title: "Dead City",
        tagline: "The cure is in your backpack. The horde is right behind it.",
        brief: "The city fell three weeks ago. You're carrying the last cure samples from the hospital lab to the helicopter at the stadium, and every infected for ten blocks just heard you leave. Scavenge rations on the way and stay ahead of the horde.",
        symbol: "cross.vial.fill",
        colors: [Color(red: 0.42, green: 0.66, blue: 0.16), Color(red: 0.08, green: 0.24, blue: 0.16)],
        chaser: "the horde",
        chaserSymbol: "person.3.fill",
        loot: "rations",
        lootSymbol: "shippingbox.fill",
        commentator: "Sarge, watchtower",
        voiceNames: ["Daniel", "Arthur", "Oliver"],
        voiceLanguage: "en-GB",
        voiceRate: 0.49,
        voicePitch: 0.9,
        voiceEnergy: 1.0,
        voicePause: 0.9,
        aiDirection: [
            .story: "[sternly]", .easy: "[gruff]", .hype: "[excited]",
            .urgent: "[shouting]", .tense: "[sternly]", .countdown: "[shouting]"
        ],
        lines: [
            .intro: [
                "This is Sergeant Finch, on the stadium watchtower. Listen carefully, because I say things once. The city is gone. You are carrying the only cure samples left in it. The helicopter on my roof leaves when you arrive, and not before. It's {goal}. Every infected for ten blocks just heard that hospital door slam. Move!"
            ],
            .storyQuarter: [
                "Quarter distance. You're clear of the hospital district and onto the high street. Abandoned cars, both sides. Do not touch the cars. The cars have alarms, and the alarms have fans."
            ],
            .storyHalf: [
                "Halfway. That's the old market ahead. Used to do a lovely bacon roll. Now it does a lovely ambush, so stay in the middle of the road. The horde is {gap} {gapUnit} back."
            ],
            .storyThreeQuarter: [
                "Three quarters! I can see you from the tower now. You look terrible. Keep going. The pilot's spinning up, and I've told him he leaves without you over my dead body. Poor choice of words."
            ],
            .finalStretch: [
                "{remaining} to the gate! This is it! Everything you have left! The gate is open! Go! Go! Go!"
            ],
            .finish: [
                "Gate shut! Samples secured, {loot} rations in the pack, and a very disappointed horde on the wrong side of the wall. That's {distance} at {avgPace}. Outstanding work. I'll deny I said that."
            ],
            .chaserClose: [
                "They're gaining! {gap} {gapUnit}! I can hear them from up here! Pick it up! Pick it up!",
                "Move! The horde is {gap} {gapUnit} back and closing! Faster! Come on, faster!",
                "Don't look back! {gap} {gapUnit}! There's more of them than there was! Go! Go!"
            ],
            .chaserCritical: [
                "Run! Run! They're right behind you! Do not let them touch you! Run!",
                "Go! Go! Go! Arm's length! And they are all arms! Go!",
                "Faster! One's got a hand on your pack! Faster! Faster than that! Now!",
                "They're on you! Move! Move! Everything you've got! Move!"
            ],
            .chaserLost: [
                "And they've lost you. {gap} {gapUnit} clear. The dead have many qualities. Stamina isn't one of them.",
                "Good running. {gap} {gapUnit} of empty road behind you. Keep it that way."
            ],
            .caught: [
                "Contact! One's got your backpack! Twist! Twist out of it! You're loose! It's kept a quarter of your rations, and it has no idea what to do with them. Run, before the rest catch up!",
                "Grabbed! Elbow! Elbow! That's it! You're free! A quarter of the rations are gone, but you still have all your limbs. Use them!"
            ],
            .sprintMid: [
                "Halfway! Do not slow down! They're still coming! Push!",
                "Halfway! Keep going! Your legs are complaining! Overruled! Push!"
            ],
            .sprintBehind: [
                "Faster! That is not a sprint! Faster! Come on!",
                "Not enough! More! Give me more! Now!",
                "They're catching you! Dig in! Faster! Faster!"
            ],
            .sprintCountdown: [
                "Five! Four! Three! Two! One!"
            ],
            .sprintWin: [
                "Clear! That's how it's done! {bonus} bonus rations, and the horde is eating your dust.",
                "Yes! Straight through, not a scratch! {bonus} rations. Don't let it go to your head.",
                "Ha! Textbook! I'm putting that in the training manual. {bonus} rations!"
            ],
            .sprintFail: [
                "Too slow. You made it, barely, and the horde just got a lot closer.",
                "That was sloppy. They're {gap} {gapUnit} back now. Shake it off and fix it."
            ],
            .paceUp: [
                "Well, well. Where did that come from? You're moving at {pace}, and the horde can't keep up.",
                "Now that's running! Holding {pace}. Keep it there."
            ],
            .paceDown: [
                "You're easing off. Down to {pace}. A reminder. They do not get tired. They do not get bored. They do not stop.",
                "Pace is slipping. I'm not angry. I'm disappointed. The horde is delighted. Pick those feet up."
            ],
            .multiplierUp: [
                "Multiplier's up to times {multiplier}! Steady feet, full pack.",
                "Times {multiplier}! Every ration counts for more now. Hold that pace."
            ],
            .multiplierLost: [
                "And the multiplier's gone. Back to times one. Find your rhythm again."
            ],
            .powerSlow: [
                "You've lobbed {slowCost} ration tins down a side street! Clang! They're turning to look. That's slowed them. You've got {powerTime}!",
                "{slowCost} rations to the kids on the rooftops, and here come the fireworks! The horde is distracted. That buys you {powerTime} of breathing room!"
            ],
            .powerFreeze: [
                "{freezeCost} rations to the lads on the overpass, and they've dropped the barricade! The horde is stuck behind it. You've got {powerTime}. Go!",
                "I've spent {freezeCost} of your rations on a favor. Church bells, the far side of town! Every one of them has stopped to listen. You've got {powerTime}!"
            ],
            .powerSlowFree: [
                "Today's supply drop, coming in! Flares down the side street! They're turning to look. That's slowed them. You've got {powerTime}!"
            ],
            .powerFreezeFree: [
                "This one's on the house, and it's the only one today. The lads on the overpass have dropped the barricade! The horde is stuck. You've got {powerTime}. Go!"
            ],
            .powerEnd: [
                "And they're moving again. Full speed. Break's over.",
                "That's your time. The horde is back on your scent."
            ],
            .milestone: [
                "{distance} done. You're holding {pace}, you've scavenged {loot} rations, and the horde is {gap} {gapUnit} back. Acceptable numbers.",
                "That's {distance} behind you. {loot} rations, moving at {pace}. Carry on."
            ],
            .ambient: [
                "Ration packs on the road ahead. Grab what you can without stopping. You've got {loot} so far.",
                "For the record, the horde is {gap} {gapUnit} back. They're slow, but there are a great many of them, and they have nowhere else to be.",
                "A pigeon just overtook you. The pigeons are doing very well out of all this.",
                "I've talked a lot of runners across this city. You're in my top three. The other two aren't here to argue.",
                "Empty streets, clear skies, and you're holding {pace}. Almost a nice day out.",
                "Breathe. In through the nose. That's an order."
            ]
        ],
        variants: [
            .night: [
                .intro: [
                    "This is Sergeant Finch, on the stadium watchtower. Listen carefully, because I say things once. The city is gone, and so is the daylight. You are carrying the only cure samples left. The helicopter on my roof leaves when you arrive, and not before. It's {goal}. Keep your torch off. They can't see in the dark. Sadly, neither can you. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. You're clear of the hospital district and onto the high street. No street lights, cars both sides. Do not touch the cars. The cars have alarms, and the alarms have fans."
                ],
                .storyHalf: [
                    "Halfway. That's the old market ahead, black as a boot. I've got one searchlight, and I'm keeping it on you. Stay in the middle of the road. The horde is {gap} {gapUnit} back."
                ],
                .storyThreeQuarter: [
                    "Three quarters! See the floodlights? That's the stadium. That's me. Run at the light. The pilot's spinning up, and he leaves without you over my dead body. Poor choice of words."
                ],
                .finish: [
                    "Gate shut! Samples secured, {loot} rations in the pack, and a very disappointed horde out there in the dark. That's {distance} at {avgPace}, at night. Outstanding work. I'll deny I said that."
                ],
                .chaserClose: [
                    "They're gaining! {gap} {gapUnit}! I can hear them in the dark! Pick it up! Pick it up!",
                    "Move! The horde is {gap} {gapUnit} back and closing! Faster! Come on, faster!",
                    "Don't look back! {gap} {gapUnit}! There's more of them than there was! Go! Go!"
                ],
                .ambient: [
                    "Ration packs on the road ahead, in my searchlight. Grab what you can without stopping. You've got {loot} so far.",
                    "For the record, the horde is {gap} {gapUnit} back. You can't see them. Trust me, that's a kindness.",
                    "A fox just overtook you. The foxes are doing very well out of all this.",
                    "I've talked a lot of runners across this city at night. You're in my top three. The other two aren't here to argue.",
                    "Quiet streets, a bit of moon, and you're holding {pace}. Almost peaceful.",
                    "If you hear moaning, that's them. If you hear humming, that's me. I hum when I'm nervous."
                ]
            ]
        ],
        terrains: deadCityTerrains,
        alerts: [
            .sprintStart: [.siren, .ambulance],
            .chaserCritical: [.hordeAlarm],
            .caught: [.hordeAlarm]
        ],
        closeSounds: [.growl, .shuffle, .groan]
    )

    // MARK: The Landing
    // Dot Pruitt: has run a late-night radio set from her farmhouse attic for forty
    // years, telling anyone who'd listen that they were coming. Warm, giddy,
    // vindicated, and a little frightened.

    static let theLanding = Mission(
        id: "the-landing",
        title: "The Landing",
        tagline: "They came down in the cornfield. You saw them. They saw you.",
        brief: "A ship has landed in Miller's field and its crew is hunting the only witness: you. Dot, on her attic radio, will talk you to the radio tower so the world can be warned. Pick up the glowing shards they drop as proof.",
        symbol: "antenna.radiowaves.left.and.right",
        colors: [Color(red: 0.42, green: 0.24, blue: 0.80), Color(red: 0.05, green: 0.42, blue: 0.48)],
        chaser: "the visitors",
        chaserSymbol: "eye.fill",
        loot: "shards",
        lootSymbol: "diamond.fill",
        commentator: "Dot, attic radio",
        voiceNames: ["Samantha", "Ava", "Allison"],
        voiceLanguage: "en-US",
        voiceRate: 0.49,
        voicePitch: 1.08,
        voiceEnergy: 1.0,
        voicePause: 1.0,
        aiDirection: [
            .story: "[excited]", .easy: "[warmly]", .hype: "[delighted]",
            .urgent: "[shouting]", .tense: "[worried]", .countdown: "[shouting]"
        ],
        lines: [
            .intro: [
                "Hello? Hello, is this thing on? This is Dot Pruitt, on the attic radio, and I have waited forty years to say this. They're here. A ship came down in Miller's field. You saw it, and they saw you. I can hear them clicking from my window. The radio tower is {goal} away. Get there, and the whole world hears about it. Run, sweetheart. Run!"
            ],
            .storyQuarter: [
                "Quarter of the way! You're out of the cornfield and onto the county road. Stay off the verge. Those crop circles are fresh, and I don't think they're decorative."
            ],
            .storyHalf: [
                "Halfway, and that's the old drive-in on your left. The screen's lit up. Nobody's run that projector since nineteen ninety-four. Don't look at it. The visitors are {gap} {gapUnit} back."
            ],
            .storyThreeQuarter: [
                "Three quarters! I can see the tower light from my attic. Red, blinking, beautiful. I've got the kettle on and the transmitter warm. Keep those legs going!"
            ],
            .finalStretch: [
                "{remaining} to the tower! This is it! Everything you've got! The door's open! Go! Go! Go!"
            ],
            .finish: [
                "You're in! Door bolted, transmitter live, and the whole world is listening. {loot} shards for proof, and {distance} at {avgPace}. Forty years they laughed at me. Nobody's laughing now. You did that."
            ],
            .chaserClose: [
                "They're gaining! {gap} {gapUnit}! I can hear the clicking! Pick it up! Pick it up!",
                "Move! The visitors are {gap} {gapUnit} back and closing! Faster! Come on, faster!",
                "Don't look back! {gap} {gapUnit}! That light on the road is not a car! Go! Go!"
            ],
            .chaserCritical: [
                "Run! Run! They're right behind you! Don't let it touch you! Run!",
                "Go! Go! Go! It's reaching for you! It has too many fingers! Go!",
                "Faster! The clicking's right on top of you! Faster! Faster than that! Now!",
                "They're on you! Move! Move! Everything you've got! Move!"
            ],
            .chaserLost: [
                "And they've lost you! {gap} {gapUnit} clear. They've stopped to examine a mailbox. Bless them.",
                "Lovely running. {gap} {gapUnit} of empty road behind you. I knew you had it in you."
            ],
            .caught: [
                "It's got you! The beam's on you! Kick! Kick! You're loose! It took a quarter of your shards, and it seems thrilled with them. Run, while it's busy!",
                "Grabbed! Oh, I can't look! Wriggle! Wriggle! That's it, you're free! A quarter of the shards are gone, but you've still got your legs. Use them!"
            ],
            .sprintMid: [
                "Halfway! Don't slow down! It's still coming! Push!",
                "Halfway! Keep going! You can ache tomorrow! Push!"
            ],
            .sprintBehind: [
                "Faster! That's a jog! Faster! Come on!",
                "Not enough! More! Give me more! Now!",
                "They're catching you! Dig in! Faster! Faster!"
            ],
            .sprintCountdown: [
                "Five! Four! Three! Two! One!"
            ],
            .sprintWin: [
                "Clear! Oh, well done! {bonus} bonus shards, and they're left standing.",
                "Yes! Right through it! {bonus} shards. I'm writing this down.",
                "Ha! Did you see that? I saw that! {bonus} shards!"
            ],
            .sprintFail: [
                "Oh. Not quick enough. You made it, just, and they're a lot closer now.",
                "That one hurt. They're {gap} {gapUnit} back now. Shake it off, sweetheart."
            ],
            .paceUp: [
                "Well now! Where did that come from? You're moving at {pace}, and they can't keep up.",
                "That's the stuff! Holding {pace}. Keep it right there."
            ],
            .paceDown: [
                "You're easing off. Down to {pace}. I don't think they get tired. I don't think they have lungs.",
                "Pace is slipping. I'm not nagging. I'm just an old woman with binoculars. Pick those feet up."
            ],
            .multiplierUp: [
                "Multiplier's up to times {multiplier}! Steady feet, full pockets.",
                "Times {multiplier}! Every shard counts for more now. Hold that pace."
            ],
            .multiplierLost: [
                "And the multiplier's gone. Back to times one. Find your rhythm again."
            ],
            .powerSlow: [
                "You've thrown {slowCost} shards into the ditch! Look at them go. They can't resist anything shiny. That's slowed them. You've got {powerTime}!",
                "{slowCost} shards on the road behind you! They've stopped to collect them. That buys you {powerTime} of breathing room!"
            ],
            .powerFreeze: [
                "I've used {freezeCost} of your shards to power the old air-raid horn. It works! They've frozen stiff. You've got {powerTime}. Go!",
                "{freezeCost} shards into my transmitter, and I'm playing them polka at full volume. They've stopped dead. They hate polka. You've got {powerTime}!"
            ],
            .powerSlowFree: [
                "Today's free one! I've switched on every porch light in the county. They're dazzled. That's slowed them. You've got {powerTime}!"
            ],
            .powerFreezeFree: [
                "This one's on me, and it's the only one today. Polka! Full volume! They've stopped dead. You've got {powerTime}. Go!"
            ],
            .powerEnd: [
                "And they're moving again. Full speed. Break's over.",
                "That's your time. They're back on your trail."
            ],
            .milestone: [
                "{distance} done. You're holding {pace}, you've picked up {loot} shards, and they're {gap} {gapUnit} back. I like those numbers.",
                "That's {distance} behind you. {loot} shards, moving at {pace}. Keep it coming."
            ],
            .ambient: [
                "Shards on the road ahead, glowing like fireflies. Grab what you can. You've got {loot} so far.",
                "For the record, they're {gap} {gapUnit} back. They don't run, exactly. They sort of glide. I don't care for it.",
                "The cows are all facing the same way. That's never a good sign.",
                "Forty years I've been on this radio. The best I ever got was a trucker called Earl. Now this. What a night.",
                "Quiet road, big sky, and you're holding {pace}. If it weren't for the visitors, it'd be a lovely evening.",
                "I've made sandwiches. They're here when you arrive. That's not a bribe. It is a little bit a bribe."
            ]
        ],
        variants: [
            .day: [
                .intro: [
                    "Hello? Hello, is this thing on? This is Dot Pruitt, on the attic radio, and I have waited forty years to say this. They're here. A ship came down in Miller's field in broad daylight, bold as brass. You saw it, and they saw you. I can hear them clicking from my window. The radio tower is {goal} away. Get there, and the whole world hears about it. Run, sweetheart. Run!"
                ],
                .ambient: [
                    "Shards on the road ahead, glittering in the sun. Grab what you can. You've got {loot} so far.",
                    "For the record, they're {gap} {gapUnit} back. They don't run, exactly. They sort of glide. I don't care for it.",
                    "The cows are all facing the same way. That's never a good sign.",
                    "Forty years I've been on this radio. The best I ever got was a trucker called Earl. Now this. What a day.",
                    "Quiet road, big sky, and you're holding {pace}. If it weren't for the visitors, it'd be a lovely afternoon.",
                    "I've made sandwiches. They're here when you arrive. That's not a bribe. It is a little bit a bribe."
                ]
            ]
        ],
        terrains: theLandingTerrains,
        alerts: [
            .sprintStart: [.squawk],
            .chaserCritical: [.squawk],
            .caught: [.squawk]
        ],
        closeSounds: [.clicks, .clicks, .squawk]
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
                "Halfway. You are crossing the observation bridge. The view of the planet is spectacular. The swarm is {gap} {gapUnit} behind you. Enjoy one of those facts."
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
                "Warning. The swarm is {gap} {gapUnit} behind you. Run faster. Now, please.",
                "Proximity alert. {gap} {gapUnit}. The numbers say run. So run. Faster.",
                "The swarm is closing. {gap} {gapUnit}. They do not get tired. You do. Faster."
            ],
            .chaserCritical: [
                "Run. Run. They are directly behind you. That was not a suggestion. Run!",
                "Critical proximity! Whatever you were saving your energy for. This is it. Go!",
                "Contact in three seconds. Faster. Faster! I am not exaggerating. Faster!",
                "Run! I do not raise my voice. I am raising my voice. Run!"
            ],
            .chaserLost: [
                "The swarm has lost your signature. {gap} {gapUnit} clear. I am experiencing something like relief.",
                "Separation restored. You may feel briefly pleased with yourself."
            ],
            .caught: [
                "Contact. A drone has attached itself to you. I have overloaded it. You are welcome. You have lost a quarter of your power cells. The swarm is rebooting. I suggest you leave.",
                "They have you. One moment. There. I vented that corridor. A quarter of your power cells went with it. Do not thank me. Run."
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
                "Insufficient speed. The swarm is {gap} {gapUnit} back now. Let us both pretend that did not happen."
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
            .powerSlowFree: [
                "Using today's complimentary shield charge. No power cells required. The swarm is slowed for {powerTime}. You are welcome."
            ],
            .powerFreezeFree: [
                "Using today's complimentary pulse. It is the only one until tomorrow. The swarm is frozen for {powerTime}. I suggest you use it."
            ],
            .powerEnd: [
                "The swarm is back to full speed. That was expensive. I hope it was worth it.",
                "Time elapsed. The swarm has resumed. So should you."
            ],
            .milestone: [
                "{distance} complete. You are holding {pace}, with {loot} power cells. Swarm at {gap} {gapUnit}. Acceptable.",
                "Status report. {distance} covered, {loot} cells collected, moving at {pace}. I have seen worse. Not often."
            ],
            .ambient: [
                "Power cells detected along this corridor. You have {loot}. The pod needs them. I simply enjoy counting.",
                "All systems are nominal. Except the reactor. And life support. And the lights. Continue.",
                "Fun fact. This station cost nine trillion credits. Please run carefully.",
                "The swarm is {gap} {gapUnit} behind you. I find it helps not to think about it. I cannot stop thinking about it.",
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
                    "Halfway. You are crossing the observation bridge. The sun is rising over the planet. It is spectacular. The swarm is {gap} {gapUnit} behind you. Enjoy one of those facts."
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
                    "Halfway. You are crossing the observation bridge. We are on the night side of the planet. There is nothing to see but the dark. And the swarm, {gap} {gapUnit} behind you. It glows. It is almost pretty."
                ],
                .ambient: [
                    "Power cells detected along this corridor. You have {loot}. They glow in the dark. So does the swarm. Do not confuse them.",
                    "All systems are nominal. Except the reactor. And life support. And the lights. Especially the lights. Continue.",
                    "It is the night cycle. The crew would normally be asleep. There is no crew. Please run quietly.",
                    "The swarm is {gap} {gapUnit} behind you. In the dark, it is easier not to think about it. I cannot stop thinking about it.",
                    "You are holding {pace}. In my simulations, you were slower. Well done for beating a pessimist.",
                    "I have been alone on this station for eleven years. The nights are the long part. It is nice to have someone to talk at."
                ]
            ]
        ],
        terrains: stationZeroTerrains
    )
}
