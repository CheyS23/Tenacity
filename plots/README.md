# Tenacity plots

Every story Tenacity tells, sorted by **theme** (the mission), then **terrain**, then **time of day**.

| Theme | Narrator | Chased by | File |
| --- | --- | --- | --- |
| Dead City | Sergeant Finch, on the stadium watchtower | the horde | [dead-city.md](dead-city.md) |
| The Landing | Dot Pruitt, on her attic radio | the visitors | [the-landing.md](the-landing.md) |
| Station Zero | ARIA, the station's intelligence | the swarm | [station-zero.md](station-zero.md) |

The lines that cut in when the chaser closes on the runner are the same in every story. They are in [danger-calls.md](danger-calls.md), in the order they build.

## How a plot is laid out

Each theme has four terrains (classic, snow, sleet, desert) and each terrain tells a different story. Every story has the same shape, tied to how far the runner has got:

| Moment in the run | What it does |
| --- | --- |
| Start | The danger first, then the job and the distance. Quoted in full under each terrain as the opening line |
| Quarter | A clue that something about the chase is not what it seems |
| Halfway | The turn: the runner learns what the chase is really about |
| Three quarters | The turn pays off or raises a last question |
| Finish | The ending, which only happens because the runner got there |

Under each terrain you will find:

- **Opening line**: the first thing the runner hears, word for word (for a 3 km run).
- **The table**: the other four moments, a sentence or two each.
- **Subplots**: the smaller threads that run alongside (the narrator's own story, running jokes, what the loot is).
- **By day / By night**: what the time of day changes. The app picks day or night from the clock, or the runner can choose.
- **Obstacles**: the four things that can set off a sprint on that terrain.

## Rules every plot follows

- The first sentence says what is chasing the runner. The job and the distance come next, and the narrator's name after that.
- Short. An opening is 35 to 55 words, and no story beat is over 60.
- The narrator is always on the runner's side. Urgent, never belittling. A missed sprint gets "we'll get the next one".
- Urgency comes from the character and the words, never from talking faster. The closer the chaser, the more it takes over: the story stops, and the warnings get shorter, higher and more often.
- The chase always turns out to mean something other than "they want to hurt you".
- The ending is something the runner caused.

## Where this lives in the app

The words themselves are in `Tenacity/Game/MissionLibrary.swift` (classic stories and everyday lines) and `Tenacity/Game/TerrainLibrary.swift` (snow, sleet and desert stories, obstacles and their day and night lines). These files are the outline; if a plot changes, change both.
