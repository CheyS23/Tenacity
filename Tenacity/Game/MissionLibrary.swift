import SwiftUI

// The three missions and their commentators' scripts.
//
// Writing notes: each commentator is a character, not a coach. Lines should sound
// like something only that person would say. Short sentences and exclamation marks
// change how a line is performed (see Commentator), so punctuation is direction.
//
// Every mission tells a story across the run: what's at stake in the opening, a
// turn at the halfway mark that changes what the chase means, and a payoff at the
// finish. Each terrain tells its own version (see TerrainLibrary).
//
// The commentator is always on the runner's side. Urgent, yes; never belittling.
// A missed sprint or a slower stretch gets encouragement, not a telling-off.

extension Mission {
    static let all: [Mission] = [deadCity, theLanding, stationZero]

    // MARK: Dead City
    // Sergeant Finch: a gruff watchtower sergeant talking a runner across a fallen
    // city. Barks orders, dry humor, and openly proud of whoever is carrying the cure.
    //
    // The story: the runner carries the only cure. Halfway, Finch works out that the
    // horde isn't hunting the runner. It is following the cure, because some part of
    // the infected wants it. At the gate they stop and wait.

    static let deadCity = Mission(
        id: "dead-city",
        title: "Dead City",
        tagline: "The cure is in your backpack. The horde is right behind it.",
        brief: "Doctor Okafor finished the cure an hour ago: six vials, in your backpack. Three hundred survivors are waiting for them behind the stadium wall, and every infected for ten blocks just heard you leave the hospital. Sergeant Finch will talk you in from the watchtower. Scavenge rations on the way.",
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
                "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure at Saint Jude's an hour ago. Six vials. They're in your backpack. She held the lab door so you could get out. There are three hundred people behind my wall waiting on those vials, and it's {goal} from you to my gate. Every infected for ten blocks heard that door. I'll be with you every step. Move!"
            ],
            .storyQuarter: [
                "Quarter distance. You're out of the hospital district and onto the high street. Cars both sides. Stay off them, they've got alarms. Something odd, though. The horde isn't spreading out. Every one of them is on your road. Keep going. I'm working on it."
            ],
            .storyHalf: [
                "Halfway, and I've worked it out. I've got Okafor's last notes in front of me. She says the infected can smell the cure. They're not hunting you. They're following the vials. Some part of them knows what's in that bag, and wants it. Which means there's someone left in there to save. They're {gap} {gapUnit} back. Don't let them have it yet."
            ],
            .storyThreeQuarter: [
                "Three quarters! I can see you from the tower. The whole stadium's up on the wall, watching you come in. Three hundred people, and not one of them is sitting down. You've carried it this far. Bring it home."
            ],
            .finalStretch: [
                "{remaining} to the gate! It's open, and it stays open until you're through it! Everything you have left! Go! Go! Go!"
            ],
            .finish: [
                "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}. And the horde. They've stopped at the fence. They're just standing there. Waiting. Right. Then we'd better make enough for all of them. You did that. Well run."
            ],
            .chaserClose: [
                "Emergency! {gap} {gapUnit}! They're gaining on you! Pick it up! Pick it up now!",
                "Move! Move! The horde is {gap} {gapUnit} back and closing fast! I need more speed! Now!",
                "Don't look back! {gap} {gapUnit}! I can hear them from up here! Go! Go! Go!",
                "This is bad! {gap} {gapUnit} and dropping! The cure does not die on this road! Faster!",
                "{gap} {gapUnit}! That's all you've got left! Drive your arms! Knees up! Go!",
                "Red alert! They're {gap} {gapUnit} behind you, and they are not slowing! You have to go! Now!",
                "They're gaining! I can hear them from up here! Pick it up! Pick it up now!",
                "Move! Move! They're closing fast! I need more speed! Now!"
            ],
            .chaserCritical: [
                "Run! Run! They're right behind you! Do not let them touch you! Run!",
                "Go! Go! Go! Arm's length! And they are all arms! Go!",
                "Sprint! Now! One's got a hand on your pack! Sprint! Sprint!",
                "They're on you! Move! Everything you've got! Everything! Move!",
                "{gap} {gapUnit}! That is nothing! Run for your life! Run!",
                "Now! Now! Now! I can see fingers on your collar! Go!",
                "Mayday! Mayday! They're on my runner! Not on my watch! Run! Run!"
            ],
            .pullAway: [
                "That's it! It's working! {gap} {gapUnit} and growing! Stay on it! Keep going!",
                "Yes! You're pulling clear! {gap} {gapUnit}! Hold that speed! Hold it!",
                "There! Daylight between you and them! {gap} {gapUnit}! Keep driving!",
                "That's it! It's working! The gap's growing! Stay on it! Keep going!"
            ],
            .chaserNear: [
                "Listen to me. They've found some speed. {gap} {gapUnit}, and shrinking. Lift your pace now, before this turns into an emergency.",
                "I don't like what I'm seeing. The front of the horde is {gap} {gapUnit} back, and gaining. Pick it up. Now, while it's still easy.",
                "They're closing. {gap} {gapUnit}. That gap is the only thing between them and the cure. Stretch it out.",
                "Listen to me. They've found some speed, and the gap is shrinking. Lift your pace now, before this turns into an emergency."
            ],
            .chaserLost: [
                "And they've lost you. {gap} {gapUnit} clear. The dead have many qualities. Stamina isn't one of them.",
                "Good running. {gap} {gapUnit} of empty road behind you. That's all your doing."
            ],
            .caught: [
                "Contact! One's got your backpack! Twist! Twist out of it! You're loose! It's kept a quarter of your rations, and the vials are safe. Run, before the rest catch up!",
                "Grabbed! Elbow! Elbow! That's it! You're free! A quarter of the rations are gone. Never mind them. You've still got the cure, and your legs. Go!"
            ],
            .sprintMid: [
                "Halfway! Don't ease up! They're still coming! Push!",
                "Halfway! You're doing it! Hold that speed! Push!"
            ],
            .sprintBehind: [
                "Faster! You've got more than that! I've seen it! Come on!",
                "More! Give me a bit more! You can! Now!",
                "They're catching you! Dig in! Faster! Faster!",
                "More speed! It's right there! Everything you've got! Now!"
            ],
            .sprintCountdown: [
                "Five! Four! Three! Two! One!"
            ],
            .sprintWin: [
                "Clear! That's how it's done! {bonus} bonus rations, and the horde is eating your dust.",
                "Yes! Straight through, not a scratch! {bonus} rations. Brilliant.",
                "Ha! Textbook! I'm putting that in the training manual. {bonus} rations!"
            ],
            .sprintFail: [
                "Close. You're through, and the horde's gained a bit. No harm done. We'll get the next one.",
                "That one got away from us. They're {gap} {gapUnit} back now. Shake it off. You've got this."
            ],
            .paceUp: [
                "Look at that! You're moving at {pace}, and the horde can't keep up.",
                "Now that's running! Holding {pace}. Keep it there."
            ],
            .paceDown: [
                "You're easing off, down to {pace}. Deep breath, then bring it back up. They don't tire, so we stay ahead.",
                "Pace is dipping. That's all right. Find your rhythm, pick the feet up, and we go again."
            ],
            .multiplierUp: [
                "Multiplier's up to times {multiplier}! Steady feet, full pack.",
                "Times {multiplier}! Every ration counts for more now. Hold that pace."
            ],
            .multiplierLost: [
                "The multiplier's back to times one. We'll build it again. Find your rhythm."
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
                "Supply drop, on the house! Flares down the side street! They're turning to look. That's slowed them. You've got {powerTime}!",
                "A free one from the rooftops! Fireworks! The horde is distracted. That buys you {powerTime}!"
            ],
            .powerFreezeFree: [
                "This one's on the house. The lads on the overpass have dropped the barricade! The horde is stuck. You've got {powerTime}. Go!"
            ],
            .powerEnd: [
                "And they're moving again. Full speed. Off we go.",
                "That's your time. The horde is back on the scent."
            ],
            .milestone: [
                "{distance} done. You're holding {pace}, you've scavenged {loot} rations, and the horde is {gap} {gapUnit} back. Good numbers.",
                "That's {distance} behind you. {loot} rations, moving at {pace}. Carry on."
            ],
            .ambient: [
                "Ration packs on the road ahead. Grab what you can without stopping. You've got {loot} so far.",
                "For the record, the horde is {gap} {gapUnit} back. They're slow, but there are a great many of them, and they have nowhere else to be.",
                "A pigeon is keeping pace with you. I think it's impressed.",
                "I've talked a lot of runners across this city. You're one of the good ones.",
                "Empty streets, clear skies, and you're holding {pace}. Almost a nice day out.",
                "Breathe. In through the nose. That's an order."
            ]
        ],
        variants: [
            .night: [
                .intro: [
                    "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure at Saint Jude's an hour ago. Six vials. They're in your backpack. She held the lab door so you could get out. There are three hundred people behind my wall waiting on those vials, and it's {goal} from you to my gate, in the dark. Keep your torch off. They can't see at night. I've got one searchlight, and it's yours. Move!"
                ],
                .storyQuarter: [
                    "Quarter distance. You're out of the hospital district and onto the high street. No street lights, cars both sides. Stay off them, they've got alarms. Something odd, though. The horde isn't spreading out. Every one of them is on your road. Keep going. I'm working on it."
                ],
                .storyThreeQuarter: [
                    "Three quarters! See the floodlights? That's the stadium. That's me. The whole place is up on the wall, watching you come in. Three hundred people, and not one of them is sitting down. Run at the light. Bring it home."
                ],
                .finish: [
                    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}, at night. And the horde. They've stopped at the fence. They're just standing there in the dark. Waiting. Right. Then we'd better make enough for all of them. You did that. Well run."
                ],
                .chaserClose: [
                    "Emergency! {gap} {gapUnit}! They're gaining on you in the dark! Pick it up! Pick it up now!",
                    "Move! Move! The horde is {gap} {gapUnit} back and closing fast! I need more speed! Now!",
                    "Don't look back! {gap} {gapUnit}! You don't want to see what's in my searchlight! Go! Go! Go!",
                    "This is bad! {gap} {gapUnit} and dropping! The cure does not die on this road! Faster!",
                    "{gap} {gapUnit}! That's all you've got left! Drive your arms! Knees up! Go!",
                    "Red alert! They're {gap} {gapUnit} behind you, and they are not slowing! You have to go! Now!",
                    "They're gaining on you in the dark! I can hear them! Pick it up! Pick it up now!",
                    "Move! Move! They're closing fast! I need more speed! Now!"
                ],
                .ambient: [
                    "Ration packs on the road ahead, in my searchlight. Grab what you can without stopping. You've got {loot} so far.",
                    "For the record, the horde is {gap} {gapUnit} back. You can't see them. Trust me, that's a kindness.",
                    "A fox is trotting along beside you. I think it's impressed.",
                    "I've talked a lot of runners across this city at night. You're one of the good ones.",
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
    // years. Warm, giddy, brave, and entirely on the runner's side.
    //
    // The story: Dot's husband Walter vanished in 1984 after going to look at lights
    // over the same field. Halfway, Dot recognizes the visitors' clicking as Morse
    // code in Walter's own hand. At the tower, she answers.

    static let theLanding = Mission(
        id: "the-landing",
        title: "The Landing",
        tagline: "They came down in the cornfield. You saw them. They saw you.",
        brief: "A ship has landed in Miller's field, the same field where Dot Pruitt's husband vanished in 1984. Every phone in the county is dead. Dot, on her attic radio, will talk you to the old radio tower so the world can be told. Pick up the glowing shards they drop as proof.",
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
                "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. In nineteen eighty-four my husband Walter went out to look at some lights over Miller's field, and he never came home. Tonight the lights are back. A ship's come down in that same field. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away. Get there, and the whole world hears about this. Run, sweetheart. Run!"
            ],
            .storyQuarter: [
                "Quarter of the way! You're out of the corn and onto the county road. Now, that clicking they make. I've had it on the headphones. It isn't just noise. It's got a rhythm. Long and short. I know that rhythm from somewhere. Keep running. I need to think."
            ],
            .storyHalf: [
                "Halfway. Sweetheart, I know what it is. It's Morse code. And every operator keys it their own way. We call it a fist. I'd know that fist anywhere. I listened to it for twenty years across the kitchen table. That's Walter's. Either he's with them, or they learned it from him. Until I know which, you stay ahead of them. They're {gap} {gapUnit} back."
            ],
            .storyThreeQuarter: [
                "Three quarters! I can see the tower light from my window. I've written down what they're sending. It's two words, over and over. Dot. Tower. They're not after you, sweetheart. They're going where you're going. Get there first, and let me do the talking."
            ],
            .finalStretch: [
                "{remaining} to the tower! The door's open! Everything you've got! Go! Go! Go!"
            ],
            .finish: [
                "You're in! Switch thrown, transmitter live, and {loot} shards for proof. That's {distance} at {avgPace}. I've keyed one word to them. Walter, question mark. They've stopped at the fence. They're answering. Home. Soon. Put. Kettle. On. Forty years. Oh, you wonderful thing. You did that."
            ],
            .chaserClose: [
                "Oh no! Oh no! {gap} {gapUnit}! They're gaining on you! Pick it up! Pick it up now!",
                "Move! Move! They're {gap} {gapUnit} back and closing fast! Faster, sweetheart! Now!",
                "Don't look back! {gap} {gapUnit}! That light on the road is not a car! Go! Go! Go!",
                "This is an emergency! {gap} {gapUnit} and dropping! They are not taking you too! Faster!",
                "{gap} {gapUnit}! That's all there is! Arms! Legs! Everything! Go!",
                "Listen to me! They're {gap} {gapUnit} behind you, and they're not slowing down! You have to run! Now!",
                "Oh no! Oh no! They're gaining on you! Pick it up! Pick it up now!",
                "Move! Move! They're closing fast! Faster, sweetheart! Now!"
            ],
            .chaserCritical: [
                "Run! Run! They're right behind you! Don't let it touch you! Run!",
                "Go! Go! Go! It's reaching for you! It has too many fingers! Go!",
                "Sprint! Now! The clicking's right on top of you! Sprint! Sprint!",
                "They're on you! Move! Everything you've got! Everything! Move!",
                "{gap} {gapUnit}! That's nothing at all! Run for your life! Run!",
                "Now! Now! Now! The beam's on your heels! Go!",
                "No! No! Not this one! You leave this one alone! Run, sweetheart! Run!"
            ],
            .pullAway: [
                "That's it! It's working! {gap} {gapUnit} and growing! Don't stop now! Keep going!",
                "Yes! Yes! You're pulling away! {gap} {gapUnit}! Hold that speed! Hold it!",
                "Oh, thank goodness! There's road between you again! {gap} {gapUnit}! Keep it coming!",
                "That's it! It's working! You're pulling away! Don't stop now! Keep going!"
            ],
            .chaserNear: [
                "Oh, I don't like this. They've sped up. {gap} {gapUnit}, and shrinking. Pick it up now, sweetheart, before it gets any worse.",
                "Now listen. The clicking's getting louder in my headphones. They're {gap} {gapUnit} back, and gaining. A bit faster. Right now.",
                "They're closing on you. {gap} {gapUnit}. I am not losing another one to that field. Stretch it out.",
                "Oh, I don't like this. They've sped up, and they're gaining. Pick it up now, sweetheart, before it gets any worse."
            ],
            .chaserLost: [
                "And they've lost you! {gap} {gapUnit} clear. They've stopped to examine a mailbox. Bless them.",
                "Lovely running. {gap} {gapUnit} of empty road behind you. I knew you had it in you."
            ],
            .caught: [
                "It's got you! The beam's on you! Kick! Kick! You're loose! It took a quarter of your shards, and it seems thrilled with them. Run, while it's busy!",
                "Grabbed! Oh, I can't look! Wriggle! Wriggle! That's it, you're free! A quarter of the shards are gone. Never mind them. You've still got your legs. Go!"
            ],
            .sprintMid: [
                "Halfway! Don't ease up! It's still coming! Push!",
                "Halfway! You're doing it! Keep going! Push!"
            ],
            .sprintBehind: [
                "Faster, sweetheart! You've got more in you! Come on!",
                "A bit more! Just a bit more! Now!",
                "They're catching you! Dig in! Faster! Faster!",
                "More speed! It's right there! Everything you've got! Now!"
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
                "Oh, so close! You made it, and they've gained a little. Never mind. The next one's yours.",
                "That one got away. They're {gap} {gapUnit} back now. Shake it off, sweetheart. You're doing fine."
            ],
            .paceUp: [
                "Well now! Look at you go! You're moving at {pace}, and they can't keep up.",
                "That's the stuff! Holding {pace}. Keep it right there."
            ],
            .paceDown: [
                "You're easing off, down to {pace}. Catch your breath, then bring it back up. They don't seem to tire, the poor things.",
                "Pace is dipping a little. That's all right. Shake your arms out, pick your feet up, and off we go."
            ],
            .multiplierUp: [
                "Multiplier's up to times {multiplier}! Steady feet, full pockets.",
                "Times {multiplier}! Every shard counts for more now. Hold that pace."
            ],
            .multiplierLost: [
                "The multiplier's back to times one. We'll build it again. Find your rhythm."
            ],
            .powerSlow: [
                "You've thrown {slowCost} shards into the ditch! Look at them go. They can't resist anything shiny. That's slowed them. You've got {powerTime}!",
                "{slowCost} shards on the road behind you! They've stopped to collect them. That buys you {powerTime} of breathing room!"
            ],
            .powerFreeze: [
                "I've used {freezeCost} of your shards to power the old air-raid horn. It works! They've frozen stiff. You've got {powerTime}. Go!",
                "{freezeCost} shards into my transmitter, and I'm playing them polka at full volume. They've stopped dead. I don't think they've heard polka before. You've got {powerTime}!"
            ],
            .powerSlowFree: [
                "A free one! I've switched on every porch light in the county. They're dazzled. That's slowed them. You've got {powerTime}!",
                "This one's free! The church bells! They've stopped to listen. That buys you {powerTime}!"
            ],
            .powerFreezeFree: [
                "This one's on me. Polka! Full volume! They've stopped dead. You've got {powerTime}. Go!"
            ],
            .powerEnd: [
                "And they're moving again. Full speed. Off we go.",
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
                    "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. In nineteen eighty-four my husband Walter went out to look at some lights over Miller's field, and he never came home. Today, in broad daylight, the lights are back. A ship's come down in that same field. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away. Get there, and the whole world hears about this. Run, sweetheart. Run!"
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
    // ARIA: the station's AI. Precise, dry, calm, and quietly devoted to the runner.
    // Never raises her voice until it matters; the warmth is in what she notices.
    //
    // The story: the swarm has marked the runner as the threat. Halfway, ARIA admits
    // she told it to: she needed the swarm away from the reactor to repair it, and
    // the runner is the distraction keeping four hundred sleepers alive.

    static let stationZero = Mission(
        id: "station-zero",
        title: "Station Zero",
        tagline: "The reactor is failing. The swarm thinks it's your fault.",
        brief: "Station Zero's reactor is failing with four hundred crew in cryosleep, and its security swarm has marked you as the cause. ARIA, the station's intelligence, will talk you to the escape pod. Collect power cells on the way.",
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
        voiceEnergy: 0.55,
        voicePause: 1.5,
        aiDirection: [
            .story: "[calmly]", .easy: "[warmly]", .hype: "[pleased]",
            .urgent: "[urgently]", .alarm: "[shouting]", .tense: "[gently]"
        ],
        lines: [
            .intro: [
                "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. I will be with you for all of it. You can do this. Begin running now."
            ],
            .storyQuarter: [
                "Twenty five percent complete. You are leaving the reactor ring and entering hydroponics. Mind the tomatoes. I grew them myself. I should tell you that the swarm is behaving exactly as I predicted. That is good news. I will explain shortly."
            ],
            .storyHalf: [
                "Halfway. It is time I was honest with you. The swarm did not decide you were the threat. I told it you were. It was guarding the reactor, and I cannot repair the reactor with the swarm in the way. So I gave it something else to chase. You are the distraction. You are also doing it better than my best simulation. The swarm is {gap} {gapUnit} behind you. Please keep it there. Four hundred people in cryosleep are counting on us both."
            ],
            .storyThreeQuarter: [
                "Seventy five percent. Repairs are at ninety percent, and the swarm has not looked at the reactor once. That is entirely your doing. The pod bay is on this level. I have warmed the engines, in case I am wrong about the last ten percent. I do not think I am."
            ],
            .finalStretch: [
                "Final corridor! {remaining} to go! One last effort, and it is done. Go! Go now!"
            ],
            .finish: [
                "Stop. You can stop. The reactor is stable. The swarm has stood down. You covered {distance} at {avgPace}, with {loot} power cells, and four hundred sleepers will wake up because of it. You will not need the pod. I asked a great deal of you, and you did all of it. Thank you."
            ],
            .chaserClose: [
                "Warning! The swarm is {gap} {gapUnit} behind you! It is closing! Faster! Now!",
                "Proximity alert! {gap} {gapUnit}! This is an emergency! You have more speed! Use it!",
                "{gap} {gapUnit}, and falling! I cannot slow them from here! You must run faster! Go!",
                "Emergency! The swarm is closing fast! {gap} {gapUnit}! You have outrun it before! Do it again! Now!",
                "This is not a drill! {gap} {gapUnit}! Every door behind you is open! Run! Faster!",
                "Alert! Alert! {gap} {gapUnit}! I am out of tricks! It has to be your legs! Go!",
                "Warning! The swarm is closing on you! This is an emergency! Faster! Now!",
                "This is not a drill! The swarm is right behind you! Run! Faster!"
            ],
            .chaserCritical: [
                "Run! Run! They are directly behind you! Run!",
                "Critical proximity! Everything you have! This is the moment! Go!",
                "Contact in three seconds! Faster! Faster! You can do this! Faster!",
                "Run! I do not raise my voice! I am raising my voice! Run!",
                "{gap} {gapUnit}! That is no distance at all! Sprint! Sprint! Now!",
                "Now! Now! Now! They are at your heels! Go!",
                "No! I will not lose you! Not after all this! Run! Run!"
            ],
            .pullAway: [
                "Yes! It is working! {gap} {gapUnit}, and increasing! Do not stop! Keep going!",
                "Separation is growing! {gap} {gapUnit}! Hold this speed! Hold it!",
                "There! The gap is opening! {gap} {gapUnit}! That is you! Keep running!",
                "Yes! It is working! Separation is growing! Do not stop! Keep going!"
            ],
            .chaserNear: [
                "Attention. The swarm has accelerated. {gap} {gapUnit}, and decreasing. Increase your speed now, while the margin is still comfortable.",
                "I am watching the gap. I do not like it. {gap} {gapUnit}, and closing. Faster, please. Now.",
                "The swarm is closing. {gap} {gapUnit}. That distance is the one thing I cannot rebuild. Protect it.",
                "Attention. The swarm has accelerated, and the gap is closing. Increase your speed now, while the margin is still comfortable."
            ],
            .chaserLost: [
                "The swarm has lost your signature. {gap} {gapUnit} clear. I am experiencing something like relief.",
                "Separation restored. That was well run."
            ],
            .caught: [
                "Contact! A drone has attached itself to you! I have overloaded it. You have lost a quarter of your power cells. The swarm is rebooting. You are free. Go! Go!",
                "They have you! One moment. There! I vented that corridor. A quarter of your power cells went with it. You are clear. Run! Run!"
            ],
            .sprintMid: [
                "Halfway! Hold this speed! You are on target! Keep going!",
                "Half complete! This is working! Keep pushing!"
            ],
            .sprintBehind: [
                "Faster! You are just below target! You can close it! Now!",
                "More speed! A little more! Now!",
                "Do not let this one go! I know you can do it! Faster!",
                "You are so close to target! More speed! Everything! Now!"
            ],
            .sprintCountdown: [
                "Five! Four! Three! Two! One!"
            ],
            .sprintWin: [
                "You made it. {bonus} bonus power cells recovered. That was excellent.",
                "Cleared. Plus {bonus} cells. The swarm has fallen back. I am impressed."
            ],
            .sprintFail: [
                "Close. The door clipped you, and the swarm has gained a little. No lasting harm. We will take the next one.",
                "Just short. The swarm is {gap} {gapUnit} back now. Reset. You are still well in this."
            ],
            .paceUp: [
                "Speed increase detected. You are moving at {pace}. That is your best so far.",
                "Notable acceleration. Holding {pace}. Whatever you are thinking about, think about it more."
            ],
            .paceDown: [
                "Your speed has dropped to {pace}. Take a breath, then bring it back. The swarm has not slowed, so we should not for long.",
                "You are slowing a little. That is allowed. Find your rhythm. I will keep watch."
            ],
            .multiplierUp: [
                "Cell multiplier increased to times {multiplier}. Consistency. I admire it.",
                "Multiplier is times {multiplier}. Steady running is being rewarded. As it should be."
            ],
            .multiplierLost: [
                "Multiplier reset to times one. We will build it again."
            ],
            .powerSlow: [
                "Spending {slowCost} power cells. I am rerouting them to the corridor shields. The swarm is slowed for {powerTime}. You are welcome.",
                "{slowCost} power cells spent. I have thickened the air behind you. The swarm will struggle for {powerTime}."
            ],
            .powerFreeze: [
                "Spending {freezeCost} power cells. Electromagnetic pulse deployed. The swarm is frozen for {powerTime}. Use it well.",
                "{freezeCost} power cells spent. I have switched the swarm off and on again. It will take {powerTime}."
            ],
            .powerSlowFree: [
                "Using a complimentary shield charge. No power cells required. The swarm is slowed for {powerTime}. You are welcome.",
                "A free one. I have dimmed the lights behind you. The swarm is slowed for {powerTime}."
            ],
            .powerFreezeFree: [
                "Using a complimentary pulse. No power cells required. The swarm is frozen for {powerTime}. Use it well."
            ],
            .powerEnd: [
                "The swarm is back to full speed. That bought you good distance.",
                "Time elapsed. The swarm has resumed. So should we."
            ],
            .milestone: [
                "{distance} complete. You are holding {pace}, with {loot} power cells. Swarm at {gap} {gapUnit}. Good numbers.",
                "Status report. {distance} covered, {loot} cells collected, moving at {pace}. Better than my forecast."
            ],
            .ambient: [
                "Power cells detected along this corridor. You have {loot}. I enjoy counting them.",
                "All systems are nominal. Except the reactor. And life support. And the lights. You, however, are performing well.",
                "Fun fact. This station cost nine trillion credits. You are currently the most valuable thing on it.",
                "The swarm is {gap} {gapUnit} behind you. I am watching it, so that you do not have to.",
                "You are holding {pace}. In my simulations, you were slower. I am glad to be wrong.",
                "I have been awake on this station for eleven years. It is good to have someone to talk to."
            ]
        ],
        variants: [
            .day: [
                .intro: [
                    "Good morning. I am ARIA, the intelligence that runs Station Zero. It is the day cycle, and here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. I will be with you for all of it. You can do this. Begin running now."
                ]
            ],
            .night: [
                .intro: [
                    "Good evening. I am ARIA, the intelligence that runs Station Zero. It is the night cycle. I have left the lights on for you. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. I will be with you for all of it. You can do this. Begin running now."
                ],
                .storyQuarter: [
                    "Twenty five percent complete. You are entering hydroponics. The grow lamps are off for the night. Mind the tomatoes. They are sleeping, and I grew them myself. I should tell you that the swarm is behaving exactly as I predicted. That is good news. I will explain shortly."
                ],
                .ambient: [
                    "Power cells detected along this corridor. You have {loot}. They glow in the dark. So does the swarm. I will tell you which is which.",
                    "All systems are nominal. Except the reactor. And life support. And the lights. You, however, are performing well.",
                    "It is the night cycle. The crew are asleep. Four hundred of them. You are the only one I can talk to.",
                    "The swarm is {gap} {gapUnit} behind you. I am watching it, so that you do not have to.",
                    "You are holding {pace}. In my simulations, you were slower. I am glad to be wrong.",
                    "I have been awake on this station for eleven years. The nights are the long part. It is good to have someone to talk to."
                ]
            ]
        ],
        terrains: stationZeroTerrains
    )
}
