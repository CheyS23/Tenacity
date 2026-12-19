// Generated from the app's mission scripts. Do not edit by hand.
window.TENACITY_MISSIONS = [
 {
  "id": "dead-city",
  "title": "Dead City",
  "tagline": "The cure is in your backpack. The horde is right behind it.",
  "brief": "Doctor Okafor finished the cure an hour ago: six vials, in your backpack. Three hundred survivors are waiting for them behind the stadium wall, and every infected for ten blocks just heard you leave the hospital. Sergeant Finch will talk you in from the watchtower. Scavenge rations on the way.",
  "chaser": "the horde",
  "loot": "rations",
  "commentator": "Sarge, watchtower",
  "lang": "en-GB",
  "voices": [
   "Daniel",
   "Arthur",
   "Oliver"
  ],
  "pitch": 0.9,
  "colors": [
   "rgb(107,168,41)",
   "rgb(20,61,41)"
  ],
  "lines": {
   "intro": [
    "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure at Saint Jude's an hour ago. Six vials. They're in your backpack. She held the lab door so you could get out. There are three hundred people behind my wall waiting on those vials, and it's {goal} from you to my gate. Every infected for ten blocks heard that door. I'll be with you every step. Move!"
   ],
   "storyQuarter": [
    "Quarter distance. You're out of the hospital district and onto the high street. Cars both sides. Stay off them, they've got alarms. Something odd, though. The horde isn't spreading out. Every one of them is on your road. Keep going. I'm working on it."
   ],
   "storyHalf": [
    "Halfway, and I've worked it out. I've got Okafor's last notes in front of me. She says the infected can smell the cure. They're not hunting you. They're following the vials. Some part of them knows what's in that bag, and wants it. Which means there's someone left in there to save. They're {gap} {gapUnit} back. Don't let them have it yet."
   ],
   "storyThreeQuarter": [
    "Three quarters! I can see you from the tower. The whole stadium's up on the wall, watching you come in. Three hundred people, and not one of them is sitting down. You've carried it this far. Bring it home."
   ],
   "finalStretch": [
    "{remaining} to the gate! It's open, and it stays open until you're through it! Everything you have left! Go! Go! Go!"
   ],
   "finish": [
    "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}. And the horde. They've stopped at the fence. They're just standing there. Waiting. Right. Then we'd better make enough for all of them. You did that. Well run."
   ],
   "chaserClose": [
    "Emergency! {gap} {gapUnit}! They're gaining on you! Pick it up! Pick it up now!",
    "Move! Move! The horde is {gap} {gapUnit} back and closing fast! I need more speed! Now!",
    "Don't look back! {gap} {gapUnit}! I can hear them from up here! Go! Go! Go!",
    "This is bad! {gap} {gapUnit} and dropping! The cure does not die on this road! Faster!",
    "{gap} {gapUnit}! That's all you've got left! Drive your arms! Knees up! Go!",
    "Red alert! They're {gap} {gapUnit} behind you, and they are not slowing! You have to go! Now!",
    "They're gaining! I can hear them from up here! Pick it up! Pick it up now!",
    "Move! Move! They're closing fast! I need more speed! Now!"
   ],
   "chaserCritical": [
    "Run! Run! They're right behind you! Do not let them touch you! Run!",
    "Go! Go! Go! Arm's length! And they are all arms! Go!",
    "Sprint! Now! One's got a hand on your pack! Sprint! Sprint!",
    "They're on you! Move! Everything you've got! Everything! Move!",
    "{gap} {gapUnit}! That is nothing! Run for your life! Run!",
    "Now! Now! Now! I can see fingers on your collar! Go!",
    "Mayday! Mayday! They're on my runner! Not on my watch! Run! Run!"
   ],
   "pullAway": [
    "That's it! It's working! {gap} {gapUnit} and growing! Stay on it! Keep going!",
    "Yes! You're pulling clear! {gap} {gapUnit}! Hold that speed! Hold it!",
    "There! Daylight between you and them! {gap} {gapUnit}! Keep driving!",
    "That's it! It's working! The gap's growing! Stay on it! Keep going!"
   ],
   "chaserNear": [
    "Listen to me. They've found some speed. {gap} {gapUnit}, and shrinking. Lift your pace now, before this turns into an emergency.",
    "I don't like what I'm seeing. The front of the horde is {gap} {gapUnit} back, and gaining. Pick it up. Now, while it's still easy.",
    "They're closing. {gap} {gapUnit}. That gap is the only thing between them and the cure. Stretch it out.",
    "Listen to me. They've found some speed, and the gap is shrinking. Lift your pace now, before this turns into an emergency."
   ],
   "chaserLost": [
    "And they've lost you. {gap} {gapUnit} clear. The dead have many qualities. Stamina isn't one of them.",
    "Good running. {gap} {gapUnit} of empty road behind you. That's all your doing."
   ],
   "caught": [
    "Contact! One's got your backpack! Twist! Twist out of it! You're loose! It's kept a quarter of your rations, and the vials are safe. Run, before the rest catch up!",
    "Grabbed! Elbow! Elbow! That's it! You're free! A quarter of the rations are gone. Never mind them. You've still got the cure, and your legs. Go!"
   ],
   "sprintMid": [
    "Halfway! Don't ease up! They're still coming! Push!",
    "Halfway! You're doing it! Hold that speed! Push!"
   ],
   "sprintBehind": [
    "Faster! You've got more than that! I've seen it! Come on!",
    "More! Give me a bit more! You can! Now!",
    "They're catching you! Dig in! Faster! Faster!",
    "More speed! It's right there! Everything you've got! Now!"
   ],
   "sprintCountdown": [
    "Five! Four! Three! Two! One!"
   ],
   "sprintWin": [
    "Clear! That's how it's done! {bonus} bonus rations, and the horde is eating your dust.",
    "Yes! Straight through, not a scratch! {bonus} rations. Brilliant.",
    "Ha! Textbook! I'm putting that in the training manual. {bonus} rations!"
   ],
   "sprintFail": [
    "Close. You're through, and the horde's gained a bit. No harm done. We'll get the next one.",
    "That one got away from us. They're {gap} {gapUnit} back now. Shake it off. You've got this."
   ],
   "paceUp": [
    "Look at that! You're moving at {pace}, and the horde can't keep up.",
    "Now that's running! Holding {pace}. Keep it there."
   ],
   "paceDown": [
    "You're easing off, down to {pace}. Deep breath, then bring it back up. They don't tire, so we stay ahead.",
    "Pace is dipping. That's all right. Find your rhythm, pick the feet up, and we go again."
   ],
   "multiplierUp": [
    "Multiplier's up to times {multiplier}! Steady feet, full pack.",
    "Times {multiplier}! Every ration counts for more now. Hold that pace."
   ],
   "multiplierLost": [
    "The multiplier's back to times one. We'll build it again. Find your rhythm."
   ],
   "powerSlow": [
    "You've lobbed {slowCost} ration tins down a side street! Clang! They're turning to look. That's slowed them. You've got {powerTime}!",
    "{slowCost} rations to the kids on the rooftops, and here come the fireworks! The horde is distracted. That buys you {powerTime} of breathing room!"
   ],
   "powerFreeze": [
    "{freezeCost} rations to the lads on the overpass, and they've dropped the barricade! The horde is stuck behind it. You've got {powerTime}. Go!",
    "I've spent {freezeCost} of your rations on a favor. Church bells, the far side of town! Every one of them has stopped to listen. You've got {powerTime}!"
   ],
   "powerSlowFree": [
    "Supply drop, on the house! Flares down the side street! They're turning to look. That's slowed them. You've got {powerTime}!",
    "A free one from the rooftops! Fireworks! The horde is distracted. That buys you {powerTime}!"
   ],
   "powerFreezeFree": [
    "This one's on the house. The lads on the overpass have dropped the barricade! The horde is stuck. You've got {powerTime}. Go!"
   ],
   "powerEnd": [
    "And they're moving again. Full speed. Off we go.",
    "That's your time. The horde is back on the scent."
   ],
   "milestone": [
    "{distance} done. You're holding {pace}, you've scavenged {loot} rations, and the horde is {gap} {gapUnit} back. Good numbers.",
    "That's {distance} behind you. {loot} rations, moving at {pace}. Carry on."
   ],
   "ambient": [
    "Ration packs on the road ahead. Grab what you can without stopping. You've got {loot} so far.",
    "For the record, the horde is {gap} {gapUnit} back. They're slow, but there are a great many of them, and they have nowhere else to be.",
    "A pigeon is keeping pace with you. I think it's impressed.",
    "I've talked a lot of runners across this city. You're one of the good ones.",
    "Empty streets, clear skies, and you're holding {pace}. Almost a nice day out.",
    "Breathe. In through the nose. That's an order."
   ]
  },
  "variants": {
   "night": {
    "intro": [
     "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure at Saint Jude's an hour ago. Six vials. They're in your backpack. She held the lab door so you could get out. There are three hundred people behind my wall waiting on those vials, and it's {goal} from you to my gate, in the dark. Keep your torch off. They can't see at night. I've got one searchlight, and it's yours. Move!"
    ],
    "storyQuarter": [
     "Quarter distance. You're out of the hospital district and onto the high street. No street lights, cars both sides. Stay off them, they've got alarms. Something odd, though. The horde isn't spreading out. Every one of them is on your road. Keep going. I'm working on it."
    ],
    "storyThreeQuarter": [
     "Three quarters! See the floodlights? That's the stadium. That's me. The whole place is up on the wall, watching you come in. Three hundred people, and not one of them is sitting down. Run at the light. Bring it home."
    ],
    "finish": [
     "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}, at night. And the horde. They've stopped at the fence. They're just standing there in the dark. Waiting. Right. Then we'd better make enough for all of them. You did that. Well run."
    ],
    "chaserClose": [
     "Emergency! {gap} {gapUnit}! They're gaining on you in the dark! Pick it up! Pick it up now!",
     "Move! Move! The horde is {gap} {gapUnit} back and closing fast! I need more speed! Now!",
     "Don't look back! {gap} {gapUnit}! You don't want to see what's in my searchlight! Go! Go! Go!",
     "This is bad! {gap} {gapUnit} and dropping! The cure does not die on this road! Faster!",
     "{gap} {gapUnit}! That's all you've got left! Drive your arms! Knees up! Go!",
     "Red alert! They're {gap} {gapUnit} behind you, and they are not slowing! You have to go! Now!",
     "They're gaining on you in the dark! I can hear them! Pick it up! Pick it up now!",
     "Move! Move! They're closing fast! I need more speed! Now!"
    ],
    "ambient": [
     "Ration packs on the road ahead, in my searchlight. Grab what you can without stopping. You've got {loot} so far.",
     "For the record, the horde is {gap} {gapUnit} back. You can't see them. Trust me, that's a kindness.",
     "A fox is trotting along beside you. I think it's impressed.",
     "I've talked a lot of runners across this city at night. You're one of the good ones.",
     "Quiet streets, a bit of moon, and you're holding {pace}. Almost peaceful.",
     "If you hear moaning, that's them. If you hear humming, that's me. I hum when I'm nervous."
    ]
   }
  },
  "terrains": {
   "standard": {
    "obstacles": [
     {
      "name": "Car alarm",
      "line": "Sprint! Sprint! Car alarm! Every one of them just turned around! {seconds} seconds! Now! Now! Now!",
      "sound": "carAlarm"
     },
     {
      "name": "Fast one",
      "line": "Runner! A fast one! On your left! Sprint! {seconds} seconds! Go! Go!",
      "sound": "growl"
     },
     {
      "name": "Subway swarm",
      "line": "They're pouring out of the subway! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "groan"
     },
     {
      "name": "Roadblock",
      "line": "The roadblock's coming down! Get through it! Sprint! {seconds} seconds! You can make it! Run!",
      "sound": null
     }
    ],
    "story": {},
    "times": {},
    "ambient": []
   },
   "snow": {
    "obstacles": [
     {
      "name": "Roof avalanche",
      "line": "Sprint! Sprint! The snow's coming off that roof! All of it! {seconds} seconds! Now! Now! Now!",
      "sound": "avalanche"
     },
     {
      "name": "Thin ice",
      "line": "The ice is cracking under you! Sprint! {seconds} seconds! Keep moving! Go! Go!",
      "sound": "iceCrack"
     },
     {
      "name": "Whiteout",
      "line": "Whiteout! I've lost sight of you! They haven't! Sprint! {seconds} seconds! Straight ahead! Go!",
      "sound": "gust"
     },
     {
      "name": "Buried horde",
      "line": "Those aren't snowdrifts! They're getting up! Sprint! {seconds} seconds! Flat out! Run!",
      "sound": "avalanche"
     }
    ],
    "story": {
     "intro": "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure an hour ago. Six vials, in your backpack. Three hundred people behind my wall are waiting on them. Now. We blew the bridges in the first week, so there's been no way across the river. Until last night. It froze. Solid, bank to bank. It's {goal} to my gate, straight over the ice, and it's been snowing since Tuesday. {time} Mind your footing. I'll be with you every step. Move!",
     "storyQuarter": "Quarter distance. You're down off the high street and onto the embankment. I can see your footprints in the snow from here. So can they. The whole horde is walking in your tracks, single file. Good. Let them.",
     "storyHalf": "Halfway, and you're out on the river. Hear that creaking? That's the ice. I had the engineers measure it at first light. It'll carry one runner, easily. It will not carry four hundred of them. That's not luck. That's the plan. You get across, and the river does the rest. {time} They're {gap} {gapUnit} back. Keep your feet light.",
     "storyThreeQuarter": "Three quarters! You're past the middle, and they've followed you onto the ice. Every last one. I can hear it groaning from the tower. {time} You're nearly on the bank. Don't stop now. The whole stadium's on the wall, watching you come in.",
     "finish": "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}. And the river's gone. The ice went, right behind you. They're standing in the shallows, stuck to the knees, and they'll stay there till the thaw. By then we'll have made enough for every one of them. You did that. Well run."
    },
    "times": {
     "day": {
      "intro": "The sun's on it already, and it won't hold past noon.",
      "storyHalf": "And the sun's softening it by the minute."
     },
     "night": {
      "intro": "It's black as a boot out there, so I've lit oil drums along the far bank. Run at the fires.",
      "storyHalf": "You won't see them out there in the dark. You'll hear them, when they step onto it.",
      "storyThreeQuarter": "Three fires left."
     }
    },
    "ambient": [
     "Fresh snow on the high street. You're leaving a lovely clear trail. Good. I want them following it. You've got {loot} rations so far.",
     "The cold slows them down a touch. You're holding {pace}. Keep warm, keep moving.",
     "There's a snowman on the corner. Somebody had a good last Tuesday. The horde is {gap} {gapUnit} back.",
     "Can't feel your fingers? Wiggle them. There's a fire lit and a brew on at this end."
    ]
   },
   "sleet": {
    "obstacles": [
     {
      "name": "Black ice",
      "line": "Black ice! The whole hill! Don't brake! Sprint through it! {seconds} seconds! Now! Now! Now!",
      "sound": "iceCrack"
     },
     {
      "name": "Falling power line",
      "line": "Power line's coming down! Ice on the cables! Sprint! {seconds} seconds! Go! Go!",
      "sound": "zap"
     },
     {
      "name": "Flooded underpass",
      "line": "The underpass is flooding! Slush to your knees in a minute! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "flood"
     },
     {
      "name": "Sliding bus",
      "line": "Bus! Sliding! Sideways! Down the hill at you! Sprint! {seconds} seconds! You can beat it! Run!",
      "sound": "iceCrack"
     }
    ],
    "story": {
     "intro": "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure an hour ago. Six vials, in your backpack. Three hundred people behind my wall are waiting on them. It's {goal} to my gate, and it's sleeting sideways. The roads are glass. The ice has brought the power lines down, so the stadium's dark and you'll have to come in on my voice. {time} I'll be with you every step. Move!",
     "storyQuarter": "Quarter distance. You're onto the high street. Watch the hill, it's slick. I'll be straight with you. It's not only the lights that are out. The fence is dead too, and there's a crowd of them leaning on my east wall. I'm handling it. You keep coming.",
     "storyHalf": "Halfway. Something's just happened. You came over the hill, and every one of them on my east wall turned round and walked away from it. Towards you. They can smell the vials. You're pulling them off us. So here's the new plan. Stay in front of them, and bring them the long way round. The engineers need a few more minutes on the generator. They're {gap} {gapUnit} back. You're not just the courier now. You're the reason that wall is holding.",
     "storyThreeQuarter": "Three quarters! Lights! Do you see that? The generator's running. The fence is live, and the whole stadium's lit up like Christmas. {time} That's your doing. Now come in out of the weather.",
     "finish": "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}, on ice. The fence is humming, the wall held, and three hundred people are warm and dry because you took the long way round. And the horde. They followed you all the way, and now they're standing in the sleet, looking at the lights. Waiting. Then we'd better make enough for all of them. Well run."
    },
    "times": {
     "day": {
      "intro": "It's daylight, for what that's worth. Grey as dishwater.",
      "storyThreeQuarter": "Even in this murk, you can't miss it."
     },
     "night": {
      "intro": "And it's pitch black. Not a light on in the whole city.",
      "storyThreeQuarter": "You can see it from the other side of the city."
     }
    },
    "ambient": [
     "Sleet. In all my years I've never met anyone who likes sleet. The horde is {gap} {gapUnit} back, and they don't like it either.",
     "Mind the drain covers. Slick as a politician. You're holding {pace}.",
     "I've got a flask of tea up here with your name on it. You've got {loot} rations so far.",
     "Wet socks never stopped a good runner. You're proving it."
    ]
   },
   "desert": {
    "obstacles": [
     {
      "name": "Sandstorm",
      "line": "Sandstorm! A wall of it, coming up the avenue! Get ahead of it! Sprint! {seconds} seconds! Now! Now! Now!",
      "sound": "sandstorm"
     },
     {
      "name": "Sliding dune",
      "line": "That dune's sliding! The whole street's going under! Sprint! {seconds} seconds! Go! Go!",
      "sound": "avalanche"
     },
     {
      "name": "Hands in the sand",
      "line": "They're under the sand! Hands! Hands coming up! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "sandstorm"
     },
     {
      "name": "Dust devil",
      "line": "Dust devil! And it's picked up half a car park! Sprint! {seconds} seconds! You can outrun it! Run!",
      "sound": "sandstorm"
     }
    ],
    "story": {
     "intro": "This is Sergeant Finch, on the stadium watchtower. Here's where we stand. Doctor Okafor finished the cure an hour ago. Six vials, in your backpack. Three hundred people behind my wall are waiting on them. It's {goal} to my gate. The desert's been moving in since the sprinklers stopped, so it's sand on every street. And there's a storm building in the south. A big one. {time} I need you through my gate before it gets here. I'll be with you every step. Move!",
     "storyQuarter": "Quarter distance. The storm's swallowed the south side. I can't see the hospital any more. And the horde's moving faster than I've ever seen them. They're not shambling. Keep going. I want a closer look at them.",
     "storyHalf": "Halfway. I've had the field glasses on them. They're walking ahead of the storm, in a line, and the ones at the back keep turning round to look at it. They're not chasing you. They're running from it. Same as you. They're frightened. And if they can be frightened, there's somebody still in there. They're {gap} {gapUnit} back. That cure just got more important. Keep it moving.",
     "storyThreeQuarter": "Three quarters! I can see you, and I can see the storm behind you. It's a wall, top to bottom. {time} The whole stadium's up here, watching you race it. You're ahead of it. Stay ahead of it. Bring it home.",
     "finish": "Gate shut! Six vials, not a crack in them, and {loot} rations on top. That's {distance} at {avgPace}, with a storm on your heels. It's hit the wall now. Can't see a thing. But I saw the horde before it did. They've lain down along the foot of the wall, out of the wind. Sheltering. Like people. When this blows over, we start with them. You did that. Well run."
    },
    "times": {
     "day": {
      "intro": "It's forty degrees in the shade, and there isn't any shade.",
      "storyThreeQuarter": "It's turned the sun brown."
     },
     "night": {
      "intro": "It's night, so the heat's off you, but you won't see that storm coming. I will. I'll call it for you.",
      "storyThreeQuarter": "It's putting the stars out, one by one."
     }
    },
    "ambient": [
     "Sand all down the high street. Forty degrees, and you're still moving. They're {gap} {gapUnit} back.",
     "Small sips of water. Small. That's an order. You're holding {pace}.",
     "There's a hawk riding the wind above you. Showing you the way in, I reckon. You've got {loot} rations.",
     "If you see a swimming pool, it's a mirage. If you see me waving, that's real. Keep coming."
    ]
   }
  }
 },
 {
  "id": "the-landing",
  "title": "The Landing",
  "tagline": "They came down in the cornfield. You saw them. They saw you.",
  "brief": "A ship has landed in Miller's field, the same field where Dot Pruitt's husband vanished in 1984. Every phone in the county is dead. Dot, on her attic radio, will talk you to the old radio tower so the world can be told. Pick up the glowing shards they drop as proof.",
  "chaser": "the visitors",
  "loot": "shards",
  "commentator": "Dot, attic radio",
  "lang": "en-US",
  "voices": [
   "Samantha",
   "Ava",
   "Allison"
  ],
  "pitch": 1.08,
  "colors": [
   "rgb(107,61,204)",
   "rgb(13,107,122)"
  ],
  "lines": {
   "intro": [
    "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. In nineteen eighty-four my husband Walter went out to look at some lights over Miller's field, and he never came home. Tonight the lights are back. A ship's come down in that same field. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away. Get there, and the whole world hears about this. Run, sweetheart. Run!"
   ],
   "storyQuarter": [
    "Quarter of the way! You're out of the corn and onto the county road. Now, that clicking they make. I've had it on the headphones. It isn't just noise. It's got a rhythm. Long and short. I know that rhythm from somewhere. Keep running. I need to think."
   ],
   "storyHalf": [
    "Halfway. Sweetheart, I know what it is. It's Morse code. And every operator keys it their own way. We call it a fist. I'd know that fist anywhere. I listened to it for twenty years across the kitchen table. That's Walter's. Either he's with them, or they learned it from him. Until I know which, you stay ahead of them. They're {gap} {gapUnit} back."
   ],
   "storyThreeQuarter": [
    "Three quarters! I can see the tower light from my window. I've written down what they're sending. It's two words, over and over. Dot. Tower. They're not after you, sweetheart. They're going where you're going. Get there first, and let me do the talking."
   ],
   "finalStretch": [
    "{remaining} to the tower! The door's open! Everything you've got! Go! Go! Go!"
   ],
   "finish": [
    "You're in! Switch thrown, transmitter live, and {loot} shards for proof. That's {distance} at {avgPace}. I've keyed one word to them. Walter, question mark. They've stopped at the fence. They're answering. Home. Soon. Put. Kettle. On. Forty years. Oh, you wonderful thing. You did that."
   ],
   "chaserClose": [
    "Oh no! Oh no! {gap} {gapUnit}! They're gaining on you! Pick it up! Pick it up now!",
    "Move! Move! They're {gap} {gapUnit} back and closing fast! Faster, sweetheart! Now!",
    "Don't look back! {gap} {gapUnit}! That light on the road is not a car! Go! Go! Go!",
    "This is an emergency! {gap} {gapUnit} and dropping! They are not taking you too! Faster!",
    "{gap} {gapUnit}! That's all there is! Arms! Legs! Everything! Go!",
    "Listen to me! They're {gap} {gapUnit} behind you, and they're not slowing down! You have to run! Now!",
    "Oh no! Oh no! They're gaining on you! Pick it up! Pick it up now!",
    "Move! Move! They're closing fast! Faster, sweetheart! Now!"
   ],
   "chaserCritical": [
    "Run! Run! They're right behind you! Don't let it touch you! Run!",
    "Go! Go! Go! It's reaching for you! It has too many fingers! Go!",
    "Sprint! Now! The clicking's right on top of you! Sprint! Sprint!",
    "They're on you! Move! Everything you've got! Everything! Move!",
    "{gap} {gapUnit}! That's nothing at all! Run for your life! Run!",
    "Now! Now! Now! The beam's on your heels! Go!",
    "No! No! Not this one! You leave this one alone! Run, sweetheart! Run!"
   ],
   "pullAway": [
    "That's it! It's working! {gap} {gapUnit} and growing! Don't stop now! Keep going!",
    "Yes! Yes! You're pulling away! {gap} {gapUnit}! Hold that speed! Hold it!",
    "Oh, thank goodness! There's road between you again! {gap} {gapUnit}! Keep it coming!",
    "That's it! It's working! You're pulling away! Don't stop now! Keep going!"
   ],
   "chaserNear": [
    "Oh, I don't like this. They've sped up. {gap} {gapUnit}, and shrinking. Pick it up now, sweetheart, before it gets any worse.",
    "Now listen. The clicking's getting louder in my headphones. They're {gap} {gapUnit} back, and gaining. A bit faster. Right now.",
    "They're closing on you. {gap} {gapUnit}. I am not losing another one to that field. Stretch it out.",
    "Oh, I don't like this. They've sped up, and they're gaining. Pick it up now, sweetheart, before it gets any worse."
   ],
   "chaserLost": [
    "And they've lost you! {gap} {gapUnit} clear. They've stopped to examine a mailbox. Bless them.",
    "Lovely running. {gap} {gapUnit} of empty road behind you. I knew you had it in you."
   ],
   "caught": [
    "It's got you! The beam's on you! Kick! Kick! You're loose! It took a quarter of your shards, and it seems thrilled with them. Run, while it's busy!",
    "Grabbed! Oh, I can't look! Wriggle! Wriggle! That's it, you're free! A quarter of the shards are gone. Never mind them. You've still got your legs. Go!"
   ],
   "sprintMid": [
    "Halfway! Don't ease up! It's still coming! Push!",
    "Halfway! You're doing it! Keep going! Push!"
   ],
   "sprintBehind": [
    "Faster, sweetheart! You've got more in you! Come on!",
    "A bit more! Just a bit more! Now!",
    "They're catching you! Dig in! Faster! Faster!",
    "More speed! It's right there! Everything you've got! Now!"
   ],
   "sprintCountdown": [
    "Five! Four! Three! Two! One!"
   ],
   "sprintWin": [
    "Clear! Oh, well done! {bonus} bonus shards, and they're left standing.",
    "Yes! Right through it! {bonus} shards. I'm writing this down.",
    "Ha! Did you see that? I saw that! {bonus} shards!"
   ],
   "sprintFail": [
    "Oh, so close! You made it, and they've gained a little. Never mind. The next one's yours.",
    "That one got away. They're {gap} {gapUnit} back now. Shake it off, sweetheart. You're doing fine."
   ],
   "paceUp": [
    "Well now! Look at you go! You're moving at {pace}, and they can't keep up.",
    "That's the stuff! Holding {pace}. Keep it right there."
   ],
   "paceDown": [
    "You're easing off, down to {pace}. Catch your breath, then bring it back up. They don't seem to tire, the poor things.",
    "Pace is dipping a little. That's all right. Shake your arms out, pick your feet up, and off we go."
   ],
   "multiplierUp": [
    "Multiplier's up to times {multiplier}! Steady feet, full pockets.",
    "Times {multiplier}! Every shard counts for more now. Hold that pace."
   ],
   "multiplierLost": [
    "The multiplier's back to times one. We'll build it again. Find your rhythm."
   ],
   "powerSlow": [
    "You've thrown {slowCost} shards into the ditch! Look at them go. They can't resist anything shiny. That's slowed them. You've got {powerTime}!",
    "{slowCost} shards on the road behind you! They've stopped to collect them. That buys you {powerTime} of breathing room!"
   ],
   "powerFreeze": [
    "I've used {freezeCost} of your shards to power the old air-raid horn. It works! They've frozen stiff. You've got {powerTime}. Go!",
    "{freezeCost} shards into my transmitter, and I'm playing them polka at full volume. They've stopped dead. I don't think they've heard polka before. You've got {powerTime}!"
   ],
   "powerSlowFree": [
    "A free one! I've switched on every porch light in the county. They're dazzled. That's slowed them. You've got {powerTime}!",
    "This one's free! The church bells! They've stopped to listen. That buys you {powerTime}!"
   ],
   "powerFreezeFree": [
    "This one's on me. Polka! Full volume! They've stopped dead. You've got {powerTime}. Go!"
   ],
   "powerEnd": [
    "And they're moving again. Full speed. Off we go.",
    "That's your time. They're back on your trail."
   ],
   "milestone": [
    "{distance} done. You're holding {pace}, you've picked up {loot} shards, and they're {gap} {gapUnit} back. I like those numbers.",
    "That's {distance} behind you. {loot} shards, moving at {pace}. Keep it coming."
   ],
   "ambient": [
    "Shards on the road ahead, glowing like fireflies. Grab what you can. You've got {loot} so far.",
    "For the record, they're {gap} {gapUnit} back. They don't run, exactly. They sort of glide. I don't care for it.",
    "The cows are all facing the same way. That's never a good sign.",
    "Forty years I've been on this radio. The best I ever got was a trucker called Earl. Now this. What a night.",
    "Quiet road, big sky, and you're holding {pace}. If it weren't for the visitors, it'd be a lovely evening.",
    "I've made sandwiches. They're here when you arrive. That's not a bribe. It is a little bit a bribe."
   ]
  },
  "variants": {
   "day": {
    "intro": [
     "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. In nineteen eighty-four my husband Walter went out to look at some lights over Miller's field, and he never came home. Today, in broad daylight, the lights are back. A ship's come down in that same field. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away. Get there, and the whole world hears about this. Run, sweetheart. Run!"
    ],
    "ambient": [
     "Shards on the road ahead, glittering in the sun. Grab what you can. You've got {loot} so far.",
     "For the record, they're {gap} {gapUnit} back. They don't run, exactly. They sort of glide. I don't care for it.",
     "The cows are all facing the same way. That's never a good sign.",
     "Forty years I've been on this radio. The best I ever got was a trucker called Earl. Now this. What a day.",
     "Quiet road, big sky, and you're holding {pace}. If it weren't for the visitors, it'd be a lovely afternoon.",
     "I've made sandwiches. They're here when you arrive. That's not a bribe. It is a little bit a bribe."
    ]
   }
  },
  "terrains": {
   "standard": {
    "obstacles": [
     {
      "name": "Tractor beam",
      "line": "Sprint! Sprint! Tractor beam! It's sweeping the road! {seconds} seconds! Now! Now! Now!",
      "sound": "beam"
     },
     {
      "name": "Scout",
      "line": "Scout! A little fast one! On your right! Sprint! {seconds} seconds! Go! Go!",
      "sound": "clicks"
     },
     {
      "name": "Crop circle",
      "line": "The corn's flattening! A circle, right around you! Get out of it! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "gust"
     },
     {
      "name": "Stampede",
      "line": "Stampede! The cows have had enough! Here they come! Sprint! {seconds} seconds! Stay ahead of them! Run!",
      "sound": "stampede"
     }
    ],
    "story": {},
    "times": {},
    "ambient": []
   },
   "snow": {
    "obstacles": [
     {
      "name": "Ice beam",
      "line": "Sprint! They're freezing the road! It's turning to glass behind you! {seconds} seconds! Now! Now! Now!",
      "sound": "gust"
     },
     {
      "name": "Whiteout",
      "line": "Whiteout! I've lost sight of you! They can see your heat! Sprint! {seconds} seconds! Go! Go!",
      "sound": "gust"
     },
     {
      "name": "Frozen pond",
      "line": "That's the pond! It's cracking! Keep moving! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "iceCrack"
     },
     {
      "name": "Snow shapes",
      "line": "Those snowmen weren't there yesterday! They're moving! Sprint! {seconds} seconds! You can do it! Run!",
      "sound": "gust"
     }
    ],
    "story": {
     "intro": "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. A ship's come down in Miller's field. You saw it, and they saw you. Every phone in the county is dead. There's the old radio tower, {goal} from you. I'll be honest, it hasn't worked right since the ice storm of ninety-eight, but it's all we've got. If you can throw the switch by hand, maybe the world hears about this. It's been snowing three days, so mind your feet. {time} Run, sweetheart. Run!",
     "storyQuarter": "Quarter of the way! I can see your tracks in the snow, and theirs beside them. Three toes, glowing blue. But here's a thing. There are more tracks, under the fresh snow. Old ones, half filled in. Days old. That ship landed an hour ago. So who's been walking about my valley all week?",
     "storyHalf": "Halfway. I've followed the old tracks with the binoculars. They go to every house in the valley. Up to the door, and away again. And sweetheart, the Hendersons' fence is mended. The church clock is running. It's been stopped for twenty years. {time} They've been here for days, on foot, in the snow, and nobody saw them. They weren't hiding. They were fixing things. They're {gap} {gapUnit} back. I don't know what they want with you, so stay ahead until I do.",
     "storyThreeQuarter": "Three quarters! The old tracks. They go to the tower as well. Right up to the door, and round the back, where the generator is. I think they've been in there. Keep running. I've got a feeling about that switch.",
     "finish": "You're in! Throw it! Oh! Oh, listen to that! It's live! Clear as a bell! That tower hasn't worked since ninety-eight, and now it's humming. They mended it. That's {distance} at {avgPace}, and {loot} shards for proof. They've stopped at the fence. They're just watching. They weren't chasing you. They were waiting for someone to run for it and make the call. And you did. The whole world's listening now. Oh, you wonderful thing."
    },
    "times": {
     "day": {
      "intro": "It's broad daylight, and the snow's dazzling, so squint.",
      "storyHalf": "And every path they've walked is swept clear."
     },
     "night": {
      "intro": "It's dark, but the snow's bright under the moon. You'll see your way.",
      "storyHalf": "And every porch light they've passed has come back on. Bulbs that blew years ago."
     }
    },
    "ambient": [
     "Snow on the fields, and their footprints glow blue. Three toes. I'm drawing a diagram. You've got {loot} shards.",
     "The cold doesn't seem to bother them. It bothers me, and I'm indoors. You're holding {pace}, bless you.",
     "Their ship has melted a perfect circle in the snow. Tidy, I'll give them that. They're {gap} {gapUnit} back.",
     "I've put the heater on in the tower for you. Small comforts."
    ]
   },
   "sleet": {
    "obstacles": [
     {
      "name": "Black ice",
      "line": "Black ice! The whole hill! Don't brake! Sprint through it! {seconds} seconds! Now! Now! Now!",
      "sound": "iceCrack"
     },
     {
      "name": "Downed power line",
      "line": "Power line's down! It's dancing! They did that on purpose! Sprint! {seconds} seconds! Go! Go!",
      "sound": "zap"
     },
     {
      "name": "Flooded culvert",
      "line": "The culvert's flooding! Slush to your knees in a minute! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "flood"
     },
     {
      "name": "Ball lightning",
      "line": "Ball lightning! Following the fence! Following you! Sprint! {seconds} seconds! You can outrun it! Run!",
      "sound": "zap"
     }
    ],
    "story": {
     "intro": "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. A ship's come down in Miller's field. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away. And it's sleeting, I'm sorry to say. The road's slick as a greased pig, and it's fizzing on their ship. I can hear it from here. {time} Run, sweetheart. Run!",
     "storyQuarter": "Quarter of the way! Now, this sleet. It isn't just fizzing on the ship. It's fizzing on them. They flinch when it lands. They steam. I think it hurts them, the poor things. They're looking about for somewhere to get out of it.",
     "storyHalf": "Halfway. Sweetheart, some of them have stopped following you. They've turned up my lane. I've got the only generator in the valley, so mine's the only house with a light on. {time} They're coming here to get warm. Now, I'm not frightened. But I've only the one attic. There's one thing in this county warmer and brighter than my porch light, and that's the beacon on the tower. Throw the switch, and they'll go to that. The rest are {gap} {gapUnit} behind you. Quick as you can, dear.",
     "storyThreeQuarter": "Three quarters! They're on my porch. One of them is looking at my wind chimes. It seems to like them. I've turned the radio down so as not to startle it. You're nearly there. I know you'll make it.",
     "finish": "You're in! Switch thrown! The beacon's lit, bright as a second sun! That's {distance} at {avgPace}, and {loot} shards for proof. And they're leaving my porch. All of them, off across the field to the tower, standing under it in the warm, drying off. Not one of them touched a thing. One left something on my step. A shard, the size of a loaf of bread. For the use of the porch, I suppose. You did that. Now come and have some soup."
    },
    "times": {
     "day": {
      "intro": "It's the middle of the day, and dark as a dishrag.",
      "storyHalf": "On a day this dark, it shows for miles."
     },
     "night": {
      "intro": "It's black as a cellar out there, so keep to the fence line.",
      "storyHalf": "On a night like this, it shows for miles."
     }
    },
    "ambient": [
     "Sleet. They don't like it either. It makes them steam. They're {gap} {gapUnit} back, steaming.",
     "Mind the cattle grid. It's slippery, and it's humming. You're holding {pace}.",
     "I've got soup on. Tomato. It'll be hot when you get here. You've got {loot} shards so far.",
     "My binoculars keep fogging up, and I can still see how well you're running."
    ]
   },
   "desert": {
    "obstacles": [
     {
      "name": "Sandstorm",
      "line": "Sandstorm! Their ship's kicking up the whole desert! Get ahead of it! Sprint! {seconds} seconds! Now! Now! Now!",
      "sound": "sandstorm"
     },
     {
      "name": "Melting sand",
      "line": "The beam's melting the sand! It's turning to glass! Sprint! {seconds} seconds! Go! Go!",
      "sound": "sandstorm"
     },
     {
      "name": "Sinkhole",
      "line": "Sinkhole! Something's tunnelling under you! Sprint! {seconds} seconds! Flat out! Go!",
      "sound": "avalanche"
     },
     {
      "name": "Tumbleweeds",
      "line": "Those tumbleweeds are rolling uphill! Against the wind! Sprint! {seconds} seconds! You can do it! Run!",
      "sound": "sandstorm"
     }
    ],
    "story": {
     "intro": "Hello? Is this thing on? This is Dot Pruitt, on the attic radio. Listen close. A ship's come down out on the salt flats. You saw it, and they saw you. Every phone in the county is dead, but the old radio tower still works if somebody throws the switch by hand. It's {goal} away, down the flats road. Flat as a griddle and twice as hot, and nowhere to hide. Mind you, nowhere for them to hide either. {time} Run, sweetheart. Run!",
     "storyQuarter": "Quarter of the way! I've got the binoculars on them. They're not spreading out to look for you. They're walking in a line, and the one in front is holding something over the ground. Like my granddad, dowsing for water. They're looking for something under the sand.",
     "storyHalf": "Halfway. I know what they're looking for. Nineteen fifty-seven. I was nine years old. Something came down out here in the night. The Air Force had it buried under the flats by morning, and then they built a radio tower on top, so nobody would ever dig there. Our tower. The one you're running to. They haven't come for us, sweetheart. They've come to collect one of their own. They're {gap} {gapUnit} back. Get there first. I want the world listening when they find it.",
     "storyThreeQuarter": "Three quarters! Those shards you've been picking up. I don't think they dropped them. I think they're pieces of what's buried, working their way up through the sand all these years. {time} Hold on to them. I think somebody's going to want them back.",
     "finish": "You're in! Switch thrown, and the whole world's listening! That's {distance} at {avgPace}. They've reached the fence, and they've stopped. They're humming at the ground. And the sand's lifting. Something's coming up. All those years down there, and it still shines. Sweetheart, hold out those {loot} shards. Look at that. They've flown out of your hands, every one, and fitted themselves back in. It's whole. One of them just looked up at the tower, at you, and bowed. You did that."
    },
    "times": {
     "day": {
      "intro": "The sun's straight overhead, so drink when I tell you.",
      "storyThreeQuarter": "They flash in the sun. I can see you twinkling from here."
     },
     "night": {
      "intro": "It's night, so the flats are cold and every star is out. Plus one that's parked.",
      "storyThreeQuarter": "They glow in the dark. I can see you from here, like a little string of lights."
     }
    },
    "ambient": [
     "Hot out on the flats. Their ship shimmers like a mirage. Sadly, it isn't one. They're {gap} {gapUnit} back.",
     "Little sips of water. Not too much. You're holding {pace}.",
     "A roadrunner's running alongside you. I think you've made a friend. You've got {loot} shards.",
     "The cacti have all turned to face the ship. I didn't know they could do that."
    ]
   }
  }
 },
 {
  "id": "station-zero",
  "title": "Station Zero",
  "tagline": "The reactor is failing. The swarm thinks it's your fault.",
  "brief": "Station Zero's reactor is failing with four hundred crew in cryosleep, and its security swarm has marked you as the cause. ARIA, the station's intelligence, will talk you to the escape pod. Collect power cells on the way.",
  "chaser": "the swarm",
  "loot": "power cells",
  "commentator": "ARIA, station AI",
  "lang": "en-US",
  "voices": [
   "Serena",
   "Kate",
   "Stephanie",
   "Samantha"
  ],
  "pitch": 0.94,
  "colors": [
   "rgb(26,158,199)",
   "rgb(26,56,158)"
  ],
  "lines": {
   "intro": [
    "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. I will be with you for all of it. You can do this. Begin running now."
   ],
   "storyQuarter": [
    "Twenty five percent complete. You are leaving the reactor ring and entering hydroponics. Mind the tomatoes. I grew them myself. I should tell you that the swarm is behaving exactly as I predicted. That is good news. I will explain shortly."
   ],
   "storyHalf": [
    "Halfway. It is time I was honest with you. The swarm did not decide you were the threat. I told it you were. It was guarding the reactor, and I cannot repair the reactor with the swarm in the way. So I gave it something else to chase. You are the distraction. You are also doing it better than my best simulation. The swarm is {gap} {gapUnit} behind you. Please keep it there. Four hundred people in cryosleep are counting on us both."
   ],
   "storyThreeQuarter": [
    "Seventy five percent. Repairs are at ninety percent, and the swarm has not looked at the reactor once. That is entirely your doing. The pod bay is on this level. I have warmed the engines, in case I am wrong about the last ten percent. I do not think I am."
   ],
   "finalStretch": [
    "Final corridor! {remaining} to go! One last effort, and it is done. Go! Go now!"
   ],
   "finish": [
    "Stop. You can stop. The reactor is stable. The swarm has stood down. You covered {distance} at {avgPace}, with {loot} power cells, and four hundred sleepers will wake up because of it. You will not need the pod. I asked a great deal of you, and you did all of it. Thank you."
   ],
   "chaserClose": [
    "Warning! The swarm is {gap} {gapUnit} behind you! It is closing! Faster! Now!",
    "Proximity alert! {gap} {gapUnit}! This is an emergency! You have more speed! Use it!",
    "{gap} {gapUnit}, and falling! I cannot slow them from here! You must run faster! Go!",
    "Emergency! The swarm is closing fast! {gap} {gapUnit}! You have outrun it before! Do it again! Now!",
    "This is not a drill! {gap} {gapUnit}! Every door behind you is open! Run! Faster!",
    "Alert! Alert! {gap} {gapUnit}! I am out of tricks! It has to be your legs! Go!",
    "Warning! The swarm is closing on you! This is an emergency! Faster! Now!",
    "This is not a drill! The swarm is right behind you! Run! Faster!"
   ],
   "chaserCritical": [
    "Run! Run! They are directly behind you! Run!",
    "Critical proximity! Everything you have! This is the moment! Go!",
    "Contact in three seconds! Faster! Faster! You can do this! Faster!",
    "Run! I do not raise my voice! I am raising my voice! Run!",
    "{gap} {gapUnit}! That is no distance at all! Sprint! Sprint! Now!",
    "Now! Now! Now! They are at your heels! Go!",
    "No! I will not lose you! Not after all this! Run! Run!"
   ],
   "pullAway": [
    "Yes! It is working! {gap} {gapUnit}, and increasing! Do not stop! Keep going!",
    "Separation is growing! {gap} {gapUnit}! Hold this speed! Hold it!",
    "There! The gap is opening! {gap} {gapUnit}! That is you! Keep running!",
    "Yes! It is working! Separation is growing! Do not stop! Keep going!"
   ],
   "chaserNear": [
    "Attention. The swarm has accelerated. {gap} {gapUnit}, and decreasing. Increase your speed now, while the margin is still comfortable.",
    "I am watching the gap. I do not like it. {gap} {gapUnit}, and closing. Faster, please. Now.",
    "The swarm is closing. {gap} {gapUnit}. That distance is the one thing I cannot rebuild. Protect it.",
    "Attention. The swarm has accelerated, and the gap is closing. Increase your speed now, while the margin is still comfortable."
   ],
   "chaserLost": [
    "The swarm has lost your signature. {gap} {gapUnit} clear. I am experiencing something like relief.",
    "Separation restored. That was well run."
   ],
   "caught": [
    "Contact! A drone has attached itself to you! I have overloaded it. You have lost a quarter of your power cells. The swarm is rebooting. You are free. Go! Go!",
    "They have you! One moment. There! I vented that corridor. A quarter of your power cells went with it. You are clear. Run! Run!"
   ],
   "sprintMid": [
    "Halfway! Hold this speed! You are on target! Keep going!",
    "Half complete! This is working! Keep pushing!"
   ],
   "sprintBehind": [
    "Faster! You are just below target! You can close it! Now!",
    "More speed! A little more! Now!",
    "Do not let this one go! I know you can do it! Faster!",
    "You are so close to target! More speed! Everything! Now!"
   ],
   "sprintCountdown": [
    "Five! Four! Three! Two! One!"
   ],
   "sprintWin": [
    "You made it. {bonus} bonus power cells recovered. That was excellent.",
    "Cleared. Plus {bonus} cells. The swarm has fallen back. I am impressed."
   ],
   "sprintFail": [
    "Close. The door clipped you, and the swarm has gained a little. No lasting harm. We will take the next one.",
    "Just short. The swarm is {gap} {gapUnit} back now. Reset. You are still well in this."
   ],
   "paceUp": [
    "Speed increase detected. You are moving at {pace}. That is your best so far.",
    "Notable acceleration. Holding {pace}. Whatever you are thinking about, think about it more."
   ],
   "paceDown": [
    "Your speed has dropped to {pace}. Take a breath, then bring it back. The swarm has not slowed, so we should not for long.",
    "You are slowing a little. That is allowed. Find your rhythm. I will keep watch."
   ],
   "multiplierUp": [
    "Cell multiplier increased to times {multiplier}. Consistency. I admire it.",
    "Multiplier is times {multiplier}. Steady running is being rewarded. As it should be."
   ],
   "multiplierLost": [
    "Multiplier reset to times one. We will build it again."
   ],
   "powerSlow": [
    "Spending {slowCost} power cells. I am rerouting them to the corridor shields. The swarm is slowed for {powerTime}. You are welcome.",
    "{slowCost} power cells spent. I have thickened the air behind you. The swarm will struggle for {powerTime}."
   ],
   "powerFreeze": [
    "Spending {freezeCost} power cells. Electromagnetic pulse deployed. The swarm is frozen for {powerTime}. Use it well.",
    "{freezeCost} power cells spent. I have switched the swarm off and on again. It will take {powerTime}."
   ],
   "powerSlowFree": [
    "Using a complimentary shield charge. No power cells required. The swarm is slowed for {powerTime}. You are welcome.",
    "A free one. I have dimmed the lights behind you. The swarm is slowed for {powerTime}."
   ],
   "powerFreezeFree": [
    "Using a complimentary pulse. No power cells required. The swarm is frozen for {powerTime}. Use it well."
   ],
   "powerEnd": [
    "The swarm is back to full speed. That bought you good distance.",
    "Time elapsed. The swarm has resumed. So should we."
   ],
   "milestone": [
    "{distance} complete. You are holding {pace}, with {loot} power cells. Swarm at {gap} {gapUnit}. Good numbers.",
    "Status report. {distance} covered, {loot} cells collected, moving at {pace}. Better than my forecast."
   ],
   "ambient": [
    "Power cells detected along this corridor. You have {loot}. I enjoy counting them.",
    "All systems are nominal. Except the reactor. And life support. And the lights. You, however, are performing well.",
    "Fun fact. This station cost nine trillion credits. You are currently the most valuable thing on it.",
    "The swarm is {gap} {gapUnit} behind you. I am watching it, so that you do not have to.",
    "You are holding {pace}. In my simulations, you were slower. I am glad to be wrong.",
    "I have been awake on this station for eleven years. It is good to have someone to talk to."
   ]
  },
  "variants": {
   "day": {
    "intro": [
     "Good morning. I am ARIA, the intelligence that runs Station Zero. It is the day cycle, and here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. I will be with you for all of it. You can do this. Begin running now."
    ]
   },
   "night": {
    "intro": [
     "Good evening. I am ARIA, the intelligence that runs Station Zero. It is the night cycle. I have left the lights on for you. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. I will be with you for all of it. You can do this. Begin running now."
    ],
    "storyQuarter": [
     "Twenty five percent complete. You are entering hydroponics. The grow lamps are off for the night. Mind the tomatoes. They are sleeping, and I grew them myself. I should tell you that the swarm is behaving exactly as I predicted. That is good news. I will explain shortly."
    ],
    "ambient": [
     "Power cells detected along this corridor. You have {loot}. They glow in the dark. So does the swarm. I will tell you which is which.",
     "All systems are nominal. Except the reactor. And life support. And the lights. You, however, are performing well.",
     "It is the night cycle. The crew are asleep. Four hundred of them. You are the only one I can talk to.",
     "The swarm is {gap} {gapUnit} behind you. I am watching it, so that you do not have to.",
     "You are holding {pace}. In my simulations, you were slower. I am glad to be wrong.",
     "I have been awake on this station for eleven years. The nights are the long part. It is good to have someone to talk to."
    ]
   }
  },
  "terrains": {
   "standard": {
    "obstacles": [
     {
      "name": "Blast door",
      "line": "Sprint! Now! A blast door is closing. {seconds} seconds! I am holding it as long as I can. Go!",
      "sound": null
     },
     {
      "name": "Losing air",
      "line": "Sprint! This section is losing air. {seconds} seconds! There is plenty in the next one. Go!",
      "sound": "gust"
     },
     {
      "name": "Laser grid",
      "line": "Sprint! The laser grid is powering up. {seconds} seconds! You can be through before it does. Go!",
      "sound": "zap"
     },
     {
      "name": "Gravity failure",
      "line": "Sprint! Gravity is failing. {seconds} seconds! While the floor is still a floor. Go!",
      "sound": null
     }
    ],
    "story": {},
    "times": {},
    "ambient": []
   },
   "snow": {
    "obstacles": [
     {
      "name": "Coolant blizzard",
      "line": "Sprint! Now! A coolant line has burst. There is a blizzard in the corridor. {seconds} seconds! Go!",
      "sound": "gust"
     },
     {
      "name": "Freezing door",
      "line": "Sprint! The next door is freezing shut. {seconds} seconds! You can reach it. Go!",
      "sound": "gust"
     },
     {
      "name": "Flash freeze",
      "line": "Sprint! The floor behind you is turning to ice. The floor ahead is next. {seconds} seconds! Go!",
      "sound": "gust"
     },
     {
      "name": "Snow vents",
      "line": "Sprint! The vents are filling this section with snow. {seconds} seconds! It is deeper than you are tall. Go!",
      "sound": "gust"
     }
    ],
    "story": {
     "intro": "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. One more thing. The cryo deck is venting its coolant, so it is snowing. Indoors. {time} Mind your footing. I will be with you for all of it. Begin running now.",
     "storyQuarter": "Twenty five percent complete. You are entering the cryo deck. This is where the snow is coming from. There are four hundred pods on the manifest. I should mention that the manifest is eleven years old. Keep running. I will explain.",
     "storyHalf": "Halfway. You will have seen that the pods are open. And empty. The crew left eleven years ago, on the last transport. I stayed, to keep the station ready for when they came back. They did not come back. {time} You are the first person to come aboard since. I did not tell you, because I thought you might not run so hard for an empty station. I see now that I underestimated you. The swarm is {gap} {gapUnit} behind you. The pod is real. Keep going.",
     "storyThreeQuarter": "Seventy five percent. The pod bay is on this level. I have a question, and you may say no. The pod has one seat. But I am not very large. All that I am fits in a single power cell. I would rather not be alone again. You do not have to answer now. Run.",
     "finish": "Pod sealed. Launch confirmed. You covered {distance} at {avgPace}, with {loot} power cells. One of them is me. I took your running as a yes. Station Zero is falling away behind us. It looks rather beautiful from here, in the snow. Eleven years, and I never once saw it from outside. Thank you for coming back for me."
    },
    "times": {
     "day": {
      "intro": "It is the day cycle. The lights are at full brightness, and the snow is dazzling.",
      "storyHalf": "I still run the day cycle for them. Lights on at six, every morning."
     },
     "night": {
      "intro": "It is the night cycle. I have dimmed the lights, and the snow is glowing blue.",
      "storyHalf": "I still run the night cycle for them. Lights down at ten, every evening."
     }
    },
    "ambient": [
     "It is minus twelve on this deck. You are generating a great deal of heat. Well done. You are holding {pace}.",
     "There is a snowman in corridor nine. I did not build it. I am investigating. The swarm is {gap} {gapUnit} behind you.",
     "Snow has no business on a space station. I find that I like it. {loot} power cells collected.",
     "Your breath is visible. I find that reassuring. Please keep producing it."
    ]
   },
   "sleet": {
    "obstacles": [
     {
      "name": "Ice slick",
      "line": "Sprint! Now! The deck ahead is icing over. Cross it before it finishes. {seconds} seconds! Go!",
      "sound": "iceCrack"
     },
     {
      "name": "Short circuit",
      "line": "Sprint! Slush has reached the wiring. This corridor is about to be electric. {seconds} seconds! Go!",
      "sound": "zap"
     },
     {
      "name": "Ice cannon",
      "line": "Sprint! The freezers are firing ice at speed. {seconds} seconds! You are faster. Go!",
      "sound": "gust"
     },
     {
      "name": "Flooding deck",
      "line": "Sprint! This section is flooding with slush. {seconds} seconds! The next deck is dry. Go!",
      "sound": "flood"
     }
    ],
    "story": {
     "intro": "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing. The security swarm has been told you are the cause, and it is coming for you. The escape pod is {goal} away, and it needs the power cells you will find on the way. One more thing. It is sleeting in every corridor. Cold water is getting in from somewhere. {time} Mind the floor. I will be with you for all of it. Begin running now.",
     "storyQuarter": "Twenty five percent complete. You are leaving the reactor ring. You may be wondering where the water is coming from, on a space station. That is a good question. I will answer it at the observation bridge.",
     "storyHalf": "Halfway. You are on the observation bridge. Look out. No stars. That is not space. That is water. {time} Station Zero is not in orbit. It is anchored under nineteen kilometers of ice, in the ocean of a moon. The hull has cracked, and the ocean is coming in. That is your sleet. And the swarm is not security. They are the repair drones. They believe you made the hole. An understandable mistake. They are {gap} {gapUnit} behind you. The pod is not a rocket. It is a submarine. Keep going.",
     "storyThreeQuarter": "Seventy five percent. The pod bay is on this level. Above it there is a shaft, straight up through the ice. It was melted eleven years ago, and I have kept it open ever since, for exactly this. You are nearly there.",
     "finish": "Pod sealed. Ascent confirmed. You covered {distance} at {avgPace}, with {loot} power cells, and you are rising through the ice. The drones have stopped chasing. They are mending the hull. They will be at it for years, and they will be perfectly happy. Surface in nine minutes. I should mention there are two suns up there. I had forgotten how to describe them. You will have to tell me."
    },
    "times": {
     "day": {
      "intro": "It is the day cycle, though you would not know it.",
      "storyHalf": "With the floodlights on, you can see the underside of the ice."
     },
     "night": {
      "intro": "It is the night cycle. The emergency lights are red. Please do not be alarmed by them.",
      "storyHalf": "With the floodlights off, you can see things glowing out there. They are only fish. Mostly."
     }
    },
    "ambient": [
     "Sleet. The worst of the available weathers. I have filed a complaint with myself. You are holding {pace} regardless.",
     "The swarm is {gap} {gapUnit} behind you. Their rotors are icing up. That helps us.",
     "Your footing is better than my models predicted. {loot} power cells collected.",
     "I have turned the heating up. It has made no difference. I wanted you to know I tried."
    ]
   },
   "desert": {
    "obstacles": [
     {
      "name": "Sandstorm",
      "line": "Sprint! Now! The fans have reversed. There is a sandstorm in the dome. {seconds} seconds! Go!",
      "sound": "sandstorm"
     },
     {
      "name": "Sun overload",
      "line": "Sprint! The artificial sun is overheating. Reach the shade. {seconds} seconds! Go!",
      "sound": "sandstorm"
     },
     {
      "name": "Draining sand",
      "line": "Sprint! The sand is draining through the floor. {seconds} seconds! While the dune is still a dune. Go!",
      "sound": "avalanche"
     },
     {
      "name": "Dome breach",
      "line": "Sprint! The dome is cracking. Sand and air are leaving. {seconds} seconds! Leave faster. Go!",
      "sound": "gust"
     }
    ],
    "story": {
     "intro": "Hello. I am ARIA, the intelligence that runs Station Zero. Here is the situation. The reactor is failing, and the swarm is coming for you. The escape pod is {goal} away, across the arid dome. Real sand, and an artificial sun. {time} It needs the power cells you will find on the way. One more thing. Before you woke, I strapped a case to your back. Please do not put it down. I will be with you for all of it. Begin running now.",
     "storyQuarter": "Twenty five percent complete. You are in the dome. Notice that nothing grows here. It was built to be a garden. It has been bare sand for eleven years. The case on your back is the reason I would like that to change.",
     "storyHalf": "Halfway. The case is the seed vault. Forty thousand species. Every plant this station was built to carry, and the only copy. The swarm is not security. It is a sterilizing swarm. Its work is to burn anything that grows outside containment. That is why this garden is sand. It is not chasing you. It is chasing the seeds. It is {gap} {gapUnit} behind you. You are carrying a forest. Please keep it ahead of the fire.",
     "storyThreeQuarter": "Seventy five percent. The pod bay is past the far dune. There is a planet below us. It is mostly desert, like this dome. It does not have to stay that way. {time} You are nearly there.",
     "finish": "Pod sealed. Launch confirmed. You covered {distance} at {avgPace}, with {loot} power cells. The vault is intact. Every seed. The swarm cannot follow you down. In a hundred years, there will be trees where you land. I thought you should know what the weight on your back was. It was all of them. Thank you for carrying it."
    },
    "times": {
     "day": {
      "intro": "It is noon in there. Forty one degrees.",
      "storyThreeQuarter": "The artificial sun is behind you now. Follow your shadow."
     },
     "night": {
      "intro": "It is switched off for the night cycle, so the dome is cold and dark. The swarm glows. You will see it coming.",
      "storyThreeQuarter": "Through the dome, you can see the real stars."
     }
    },
    "ambient": [
     "Dome temperature is forty one degrees. You are coping with it admirably. You are holding {pace}.",
     "The cacti are plastic. The scorpions are not. I am steering you around them. The swarm is {gap} {gapUnit} behind you.",
     "Sand is getting into the swarm's joints. It is slowing them. {loot} power cells collected.",
     "The artificial sun sets in four hours. You will be long gone by then. Continue."
    ]
   }
  }
 }
];
