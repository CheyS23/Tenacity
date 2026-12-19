# Tenacity
This is a workout app primarily focusing on running. Its target audience is runners who are looking for gamifying their running goals with options to link their running quests to their social circles.

A running app for iPhone that turns a run into a chase. Pick a mission, put your
headphones in, and a commentator calls your run live while something chases you.
It reacts to how you actually move: slow down and the chaser closes in, hold your
pace and your loot multiplies, and every few minutes you have to sprint.

> **About the voices:** the commentator voices in this prototype are placeholders.
> They are the phone's built-in voices, standing in while the scripts and each
> commentator's personality are still being written. Realistic voice models will
> replace them once the scripts and the personalities those voices will take on
> are final.

## Try it

- **[Live page with a playable demo](https://cheys23.github.io/Tenacity/)**: the app's
  game running in a browser, with the same rules, lines and sound effects. A slider
  stands in for your legs.
- **[Demo video](https://cheys23.github.io/Tenacity/demo/tenacity-demo.mp4)** (2 minutes,
  with sound): the iPhone app in the iOS Simulator. It opens with a route being
  planned on the map: a 2 km loop from Primrose Hill, with where to jog, run and
  sprint on it and the weather there. The run starts and Sergeant Finch remarks on
  the rain. Then a sprint from start to finish: the siren, the zombies, the call,
  and the countdown ending as the 20 seconds run out. He warns of the hill, a clean
  run ends with grade S, and a rough one follows: the horde closes in, catches the
  runner and takes rations, and the run ends with grade C.
- **[The plots](plots/README.md)**: every story the app tells, sorted by mission
  and time of day.

## Screenshots

<p>
  <img src="docs/screenshots/home-five-and-two.png" width="140" alt="Home screen with a 1-day streak, today's free power-ups (Slow times 5, Stop times 2), and the Dead City and The Landing missions">
  <img src="docs/screenshots/dead-city-short-briefing.png" width="140" alt="Briefing for Dead City: the horde is on your heels and the only cure is in your backpack, with a Female or Male commentator voice choice">
  <img src="docs/screenshots/obstacles-and-sounds.png" width="140" alt="The briefing's settings: the obstacles that set off a sprint, with buttons to hear them, the horde and the warning sounds">
  <img src="docs/screenshots/dead-city-opening-run.png" width="140" alt="The first seconds of a Dead City run: Sergeant Finch opens with The horde is right behind you, and free Slow and Stop buttons show how many are left">
  <img src="docs/screenshots/sprint-get-ready.png" width="140" alt="The start of a sprint in Dead City: the banner says Get ready, 20 seconds, while the siren and then the zombies are heard">
  <img src="docs/screenshots/sprint-clock-running.png" width="140" alt="The same sprint once the commentator has made the call: the banner says Sprint and the 20 seconds are counting down">
  <img src="docs/screenshots/briefing-route-and-weather.png" width="140" alt="The briefing with a planned route: Primrose Hill, a 2.0 km loop with 31 meters of climbing and 1 hill, and the weather there: 8 degrees, drizzle">
  <img src="docs/screenshots/route-plan-map.png" width="140" alt="Plan your route: a 2 km loop drawn on the map from Primrose Hill, orange where it climbs, white where it is level and green where it runs downhill">
  <img src="docs/screenshots/route-plan-how-to-run.png" width="140" alt="How to run the planned loop: sprint stretch on the downhill, run on the level, jog on the 6 percent climb, with the weather and what it changes">
  <img src="docs/screenshots/climb-on-route.png" width="140" alt="A run on the planned route reaching its hill: the screen says Climb, Jog and Sergeant Finch says You're climbing. Steady.">
  <img src="docs/screenshots/voice-choices.png" width="140" alt="The commentator voice choices: Female or Male, a tone, Add AI voices, and Record your own voice">
  <img src="docs/screenshots/record-your-voice.png" width="140" alt="The Record your voice screen for Dead City: read each of Sarge's lines into the microphone, with a note on how to say it and a Record button under every line">
  <img src="docs/screenshots/clean-run-grade-s.png" width="140" alt="The end of a clean Dead City run: grade S, all 3 sprints won, never caught, 200 rations">
  <img src="docs/screenshots/rough-run-grade-c.png" width="140" alt="The end of a rough Dead City run: grade C, 2 of 4 sprints won, caught twice, 99 rations">
</p>

Pick a mission, choose the commentator's voice and kilometres or miles, plan a
route on the map if you like, then run: sprint when an obstacle appears, and the commentator reacts to how it went.

## What's in it

- **Three missions**, each with its own commentator, chaser and loot:
  Dead City (zombies; Sarge on the watchtower), The Landing (aliens; Dot on her
  attic radio) and Station Zero (a failing space station; ARIA, the station AI).
- **Stories with a plot**: each run opens with the danger and the job in two
  sentences ("The horde is right behind you, and you're carrying the only cure there
  is!"), said as a warning. Then comes a twist at the halfway mark that changes what
  the chase means, and an ending the runner causes. Every beat is short: under 60 words, and each story is told differently by day and
  by night. They are outlined in the [plots folder](plots/README.md).
- **A commentator on your side**: urgent when it matters, never belittling. A missed
  sprint gets "we'll get the next one". Lines wait for the one before to finish, with
  a breath between them, and a story line that was interrupted picks up where it left off.
- **Sound first, then the voice**: the commentator never talks over a sound effect.
  A siren, the horde alarm or a car alarm is heard first, and the call comes when
  it is over. Two sounds in a row (the siren, then the zombies) are each heard out. A growl close behind is left to finish before the next remark; only a
  danger call cuts in, and it fades the sound out first.
- **Danger that builds**: when the chaser starts to gain, the commentator says so low
  and early. Under 25 meters the story stops and the calls turn urgent, every ten
  seconds; under 10 meters they are alarms, every six, with the chaser heard right
  behind. Speed up and the commentator tells you it is working. A danger call cuts
  in at the end of whatever sentence is being spoken. All of these lines are in
  [plots/danger-calls.md](plots/danger-calls.md).
- **A voice that rises and falls**: the built-in voice is shaped line by line. Orders
  ("Run!") jump out high, a repeated order climbs each time, what is happening is
  said lower, and a story wanders and settles the way speech does. It is never sped up.
- **Live game**: an adaptive pace baseline, a chaser gap, loot with a multiplier,
  20-second sprint challenges with a spoken countdown, and story beats along the way.
- **A sprint in order** (Dead City): the air-raid siren alone for 4 seconds, then the
  zombies for 3, then the commentator's call ("Sprint! 20 seconds! Go!"). The banner
  says "Get ready" until the call ends, and the 20 seconds start at that moment, so
  the halfway call lands at 10 and "Five! Four! Three! Two! One!" ends on zero.
  Nothing else is said during a sprint: the score and small talk wait.
- **Power-ups**: spend loot to slow or stop the chaser for 15 seconds, then a
  3-minute recharge. A premium preview switch makes them last a minute. Every day
  starts with five free Slows and two free Stops.
- **Voices**: each commentator can be read by a female or a male English voice,
  with a tone setting. Optional AI voices through ElevenLabs, using your own API
  key, with the built-in voice as a fallback.
  These are placeholders for the final voices (see the note above).
- **Record your own voice**: read a commentator's lines into the microphone, with a
  note on how to say each one. Your take is trimmed, evened out and played in place
  of the phone's voice whenever that exact line comes up in a run. Lines with a live
  number in them (the gap, the pace, the loot) stay with the phone's voice.
  Recordings stay on the phone.
- **Your real route and weather**: before a run, plan a loop of the mission's length
  on the map, from where you are or from any place you type. The route comes from
  Apple Maps. Tenacity then reads the hills along it and the weather there and
  shapes the run around them:
  - the route is split into stretches by slope: **jog** the climbs (3% or steeper),
    **run** the level ground, and the gentle downhills are marked as **sprint stretches**;
  - no sprint is ever called on a climb, and the commentator says so as you reach one;
  - sprints come further apart in heat, rain or snow, and in the cold the first one
    waits until you are warm;
  - the commentator opens with the route and the weather, in character ("Rain's
    coming down. Watch your footing on the corners. Wet roads don't bother the dead.").

  The web demo has the weather part: type a town and the commentator mentions it.
  Hills and weather come from Open-Meteo, which needs no key; see [CREDITS.md](CREDITS.md).
- **Day and night**: each story is told differently by day and by night,
  following the clock or set by hand.
- **Obstacles**: every few minutes something sets off a 20-second sprint (a car
  alarm, a fast one, a tractor beam, a stampede), named on the sprint banner. Each
  has its own sound as its sprint starts, with a button in the briefing to hear them
  and a switch to turn them off.
- **How a run ends**: every finished run gets a grade. S is every sprint won and
  never caught, A is never caught, B is caught once, C is caught more than that.
  Being caught costs a quarter of your loot each time.
- **Kilometres or miles**: one switch changes every distance and pace, on screen
  and spoken. In miles, the chaser's gap is given in yards.
- **Music**: a generated score per mission that dips under the commentator and
  builds as the chaser closes in. If your own music (Spotify, Apple Music or any
  other app) is already playing when you start, it keeps playing and the score
  stays off.
- **Alert sounds** (Dead City and The Landing): an air-raid siren (one slow wail
  that climbs and sinks, echoing across the city) opens every sprint in Dead City
  and a low horde alarm sounds when the horde is on you; The Landing has a deep
  alien roar for both. They pause your own music until the danger
  has passed, then it carries on. The briefing has buttons to hear each sound, and
  a switch to turn them off. The same clip never plays twice running.
- **Real zombie voices** (Dead City): the zombies are recordings of people, released
  as CC0 on OpenGameArt. Calls go up at the first sign the horde is gaining; moans
  and calls, each over three seconds long and growing louder, are heard behind
  you as it approaches; one is at your shoulder when a
  sprint is lost; and several pile on when you are caught. Authors and sources are
  in [CREDITS.md](CREDITS.md). The alien sounds, sirens, footsteps, obstacle sounds
  and music are generated by code and are placeholders.
- **Daily streak**: run on consecutive days to build a streak, shown on the home
  screen and after each run.
- **Invite a friend**: share a link that opens the same mission and distance
  on a friend's phone. It needs the app installed there; running together
  live is not built yet.
- **Demo mode**: a slider stands in for your legs so a run can be tried at a desk.
- **History**: finished runs are saved on the phone with a grade.

## Running it

You need a Mac with Xcode 15 or later.

1. Download or clone this repository.
2. Open `Tenacity.xcodeproj` in Xcode.
3. Pick an iPhone simulator (or your own iPhone, iOS 17 or later) and press Run.

In the simulator, demo mode is on by default: a slider stands in for your legs, so a
run can be tried at a desk. To hear the optional AI voices, paste your own
ElevenLabs key into the app; nothing else needs setting up.

## Layout

- `docs` holds the live page: the web demo, the demo video and the screenshots.
- `plots` holds the story outlines, by mission and time of day.
- `Tenacity/Sounds` holds the recorded zombie voices; `CREDITS.md` says whose they are.
- `Tenacity/Game` holds the rules, missions, commentary, voices and music, and
  the route planner and local weather (`RoutePlan.swift`, `LocalWeather.swift`).
- `Tenacity/Views` holds the screens.
- `Tenacity/Support` holds units, theme, keychain and the premium switch.

## Status

A prototype. It has been exercised in the iOS Simulator only; a real outdoor run
on a phone, planning a route from the phone's own location (typed places have been
tried), AI voice generation with a real key, and App Store payments are still
to do. Pausing and resuming another music app has not been tried on a real phone yet.
Recording from the microphone has not been tried yet either; trimming a take and
playing one back during a run have.
The music and sound effects are placeholders for composed ones. Friends can be
invited to the same run by link; running together live is planned and not built yet.

Route planning has limits worth knowing: the hills come from height data on a 90 meter
grid, so a short sharp rise can be missed; the plan assumes you follow the loop it
drew (there are no turn-by-turn directions yet); and the weather is what it is at
the moment you plan, not a forecast for later in the run.
