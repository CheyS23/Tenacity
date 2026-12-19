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
- **[Demo video](https://cheys23.github.io/Tenacity/demo/tenacity-demo.mp4)** (1 min 56 s):
  the iPhone app in the iOS Simulator. Recorded without sound; the commentator's
  lines appear on screen.

## Screenshots

<p>
  <img src="docs/screenshots/home-streak.png" width="140" alt="Home screen with a 1-day streak, today's free power-ups, and the Dead City and The Landing missions">
  <img src="docs/screenshots/landing-briefing.png" width="140" alt="Briefing for The Landing with a Female or Male commentator voice choice">
  <img src="docs/screenshots/alert-sounds.png" width="140" alt="Terrain picker set to Snow, the mission music switch, and the alert sounds card with buttons to hear the visitors and the warning">
  <img src="docs/screenshots/landing-run.png" width="140" alt="A run of The Landing in miles with the visitors 49 yards behind and a free Stop ready">
  <img src="docs/screenshots/free-power-ups.png" width="140" alt="A Dead City run with the day's free Slow and Stop power-ups">
  <img src="docs/screenshots/desert-sprint.png" width="140" alt="A desert run in miles during a sprint from a sliding dune, with the horde 70 yards behind">
</p>

Pick a mission, choose the commentator's voice, the terrain and kilometres or miles,
then run: sprint when an obstacle appears, and the commentator reacts to how it went.

## What's in it

- **Three missions**, each with its own commentator, chaser, loot and story:
  Dead City (zombies; Sarge on the watchtower), The Landing (aliens; Dot on her
  attic radio) and Station Zero (a failing space station; ARIA, the station AI).
- **Live game**: an adaptive pace baseline, a chaser gap, loot with a multiplier,
  20-second sprint challenges with a spoken countdown, and story beats along the way.
- **Power-ups**: spend loot to slow or stop the chaser for 15 seconds, then a
  3-minute recharge. A premium preview switch makes them last a minute. Every day
  starts with one free Slow and one free Stop.
- **Voices**: each commentator can be read by a female or a male English voice,
  with a tone setting. Optional AI voices through ElevenLabs, using your own API
  key, with the built-in voice as a fallback.
  These are placeholders for the final voices (see the note above).
- **Day and night**: each mission is narrated differently by day and by night,
  following the clock or set by hand.
- **Terrain**: run any mission in its classic setting or through snow, sleet or
  desert. Each terrain has its own obstacles to sprint from (an avalanche, black
  ice, a sandstorm) and its own commentary, and the obstacle shows on the sprint banner.
- **Kilometres or miles**: one switch changes every distance and pace, on screen
  and spoken. In miles, the chaser's gap is given in yards.
- **Music**: a generated score per mission that dips under the commentator and
  builds as the chaser closes in. If your own music (Spotify, Apple Music or any
  other app) is already playing when you start, it keeps playing and the score
  stays off.
- **Alert sounds** (Dead City and The Landing): a siren, an ambulance or a low
  horde alarm in Dead City, and an alien screech in The Landing, cut in when a
  sprint starts or the chaser is on you. They pause your own music until the danger
  has passed, then it carries on. When the chaser is close you hear it behind you:
  growls, groans and shuffling feet, or heavy clicking. The briefing has buttons to
  hear each sound, and a switch to turn them off. All of these sounds are generated
  placeholders.
- **Daily streak**: run on consecutive days to build a streak, shown on the home
  screen and after each run.
- **Invite a friend**: share a link that opens the same mission, distance and
  terrain on a friend's phone. It needs the app installed there; running together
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
- `Tenacity/Game` holds the rules, missions, commentary, voices and music.
- `Tenacity/Views` holds the screens.
- `Tenacity/Support` holds units, theme, keychain and the premium switch.

## Status

A prototype. It has been exercised in the iOS Simulator only; a real outdoor run
on a phone, AI voice generation with a real key, and App Store payments are still
to do. Pausing and resuming another music app has not been tried on a real phone yet.
The music and sound effects are placeholders for composed ones. Friends can be
invited to the same run by link; running together live is planned and not built yet.
