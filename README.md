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

## Screenshots

<p>
  <img src="docs/screenshots/dead-city-missions.png" width="160" alt="Mission list with Dead City, Midnight Line and Station Zero">
  <img src="docs/screenshots/dead-city-briefing.png" width="160" alt="Mission briefing for Dead City with the commentator voice picker">
  <img src="docs/screenshots/terrain-and-units.png" width="160" alt="Terrain picker set to Desert, listing its obstacles, above a mission length card set to miles">
  <img src="docs/screenshots/desert-sprint.png" width="160" alt="A desert run in miles during a sprint from a sliding dune, with the horde 70 yards behind">
  <img src="docs/screenshots/desert-commentary.png" width="160" alt="A run in progress showing the commentator's line after a sprint">
</p>

Pick a mission, choose the commentator's voice, the terrain and kilometres or miles,
then run: sprint when an obstacle appears, and the commentator reacts to how it went.

## What's in it

- **Three missions**, each with its own commentator, chaser, loot and story:
  Dead City (Sarge, watchtower), Midnight Line (Volt, pirate radio) and
  Station Zero (ARIA, station AI).
- **Live game**: an adaptive pace baseline, a chaser gap, loot with a multiplier,
  20-second sprint challenges with a spoken countdown, and story beats along the way.
- **Power-ups**: spend loot to slow or stop the chaser for 15 seconds, then a
  3-minute recharge. A premium preview switch makes them last a minute.
- **Voices**: a choice of the phone's built-in voices per commentator, with a tone
  setting. Optional AI voices through ElevenLabs, using your own API key, with the
  built-in voice as a fallback.
  These are placeholders for the final voices (see the note above).
- **Day and night**: each mission is narrated differently by day and by night,
  following the clock or set by hand.
- **Terrain**: run any mission in its classic setting or through snow, sleet or
  desert. Each terrain has its own obstacles to sprint from (an avalanche, black
  ice, a sandstorm) and its own commentary, and the obstacle shows on the sprint banner.
- **Kilometres or miles**: one switch changes every distance and pace, on screen
  and spoken. In miles, the chaser's gap is given in yards.
- **Music**: a generated score per mission that dips under the commentator and
  builds as the chaser closes in.
- **Demo mode**: a slider stands in for your legs so a run can be tried at a desk.
- **History**: finished runs are saved on the phone with a grade.

## Running it

Open `Tenacity.xcodeproj` in Xcode (iOS 17 or later) and run the `Tenacity` scheme on
a simulator or an iPhone. In the simulator, demo mode is on by default.

## Layout

- `Tenacity/Game` holds the rules, missions, commentary, voices and music.
- `Tenacity/Views` holds the screens.
- `Tenacity/Support` holds units, theme, keychain and the premium switch.

## Status

A prototype. It has been exercised in the iOS Simulator only; a real outdoor run
on a phone, AI voice generation with a real key, and App Store payments are still
to do. The music is a placeholder for a composed score. Linking runs to
friends is planned and not built yet.
