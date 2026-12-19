# Weather and hills

When the runner plans a route on the map, the commentator knows two real things
about where they are: what the weather is doing, and where the hills are. These
lines are the same by day and by night.

## When they are said

| Moment | What is said |
| --- | --- |
| Right after the opening | One sentence about the route ("Your route is a loop of 2 kilometers, with one hill on it."), then one weather line |
| Reaching a climb | One hill line. No sprint is called until the climb is over |

The weather line is picked from what matters most to a runner, in this order:
snow, rain, heat (feels like 28 °C or more), cold (feels like 2 °C or less),
strong wind (35 km/h or more), and otherwise fair.

What the weather changes in the game: sprints come half as far apart again in
heat, 40% further apart in snow and 25% in rain. In cold or snow the first sprint
waits longer, so the runner starts warm.

## Dead City: Sergeant Finch

| Weather | Line |
| --- | --- |
| Hot | It's a hot one out there. Drink when you can and hold a pace you can keep. I've spaced the sprints out. |
| Cold | It's bitter out. Keep moving and you'll warm up. The cold slows them more than it slows you. |
| Rain | Rain's coming down. Watch your footing on the corners. Wet roads don't bother the dead. |
| Snow | Snow on the ground. Short steps, stay upright. At least I can track them by their prints. |
| Wind | Wind's up. Tuck in when it's against you, and use it when it's behind. |
| Fair | Clear out there. Good running weather. |

Hills:

- Hill ahead. Shorten your stride and keep the rhythm. No sprints till you're over it.
- You're climbing. Steady. They hate hills more than you do.

## The Landing: Dot Pruitt

| Weather | Line |
| --- | --- |
| Hot | Oh, it's a scorcher where you are, sweetheart. Sip some water. I've spread the sprints out for you. |
| Cold | It's cold enough to freeze the pump handle. Keep moving, dear, you'll warm right up. |
| Rain | It's raining on you, isn't it? Mind the slick spots, dear. They don't seem to like the wet either. |
| Snow | Snow! Careful steps, sweetheart. At least we'll see their tracks. |
| Wind | That wind's fierce. Lean into it, and let it carry you when it turns. |
| Fair | Lovely clear weather for it. |

Hills:

- There's a hill coming, dear. Little steps, same breath. No sprints till you're on the flat, I promise.
- Up you go. Nice and steady. I'll save the excitement for the top.

## Station Zero: ARIA

| Weather | Line |
| --- | --- |
| Hot | It is hot where you are. I recommend water and a pace you can hold. I have spaced the sprints further apart. |
| Cold | It is cold where you are. Your muscles will take longer to warm. I have allowed for that. |
| Rain | It is raining where you are. Traction is reduced. Corner with care. |
| Snow | Snow where you are. Shorter strides are advised. The swarm's traction is, regrettably, excellent. |
| Wind | Strong wind where you are. Expect resistance. It changes nothing about my confidence in you. |
| Fair | Conditions where you are are ideal. I have no notes. |

Hills:

- Incline ahead. Shorten your stride. I will not ask for a sprint until it is behind you.
- You are climbing. Hold this effort. The gradient ends shortly.

## Where this lives in the app

The lines are in `Tenacity/Game/PlaceLines.swift`. The route planner is
`Tenacity/Game/RoutePlan.swift` and the weather is `Tenacity/Game/LocalWeather.swift`.
