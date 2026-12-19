# Gulf Rescue

![Gulf Rescue. A red and ivory rescue helicopter flies along the coast as the sky clears over a marina.](assets/brand/repo-header.png)

**Stormbreak** · A patch of sun catches the helicopter while the next rain band turns the water dark. Give the player a moment to read the wind, spot the approach and bring someone home.

## Hover School

![A helicopter above Pad A, with a yellow line leading to Pad B. The hover has held for 6.4 seconds under an eight-knot crosswind.](assets/brand/hover-school.png)

Open the [instrument study](assets/brand/hover.html) locally. Choose **Play from start** or scrub to the gust. Watch the position dot leave the square, the timer reset and the target switch to Pad B after a full hold. The chase illustration stays fixed while the instruments replay sample data. The Godot scaffold still uses simple shapes. Follow the [build plan](docs/PLAN.md) for gameplay.

### One flight, four questions

| Player question | Placement at 1280 × 720 | Display |
| --- | --- | --- |
| What do I do next? | Upper left, 40 px inset | One active instruction. Give each second of the hold its own segment. Show elapsed time to tenths, with 10.0 reserved for completion. |
| Which way am I being pushed? | Upper right | Point the crosswind arrow downwind, matching the windsock. Show speed in knots. Keep the arrow, scenery and camera in the same frame of reference. |
| Am I climbing or settling? | Lower left | Show height above ground in metres, a tape index, vertical speed in m/s and an up or down arrow. At rest show a dash in place of the arrow. |
| Where am I over the pad? | Lower right, 182 px square | Let the dot move over a fixed, square pad. Show offset in metres, a solid aqua edge and **On station**. Outside it use a dashed gold edge and **Off target**. |

Label the destination pin with the pad letter alone. Pad B turns gold and the instruction changes to **Proceed to Pad B** only on completion. Keep the approach path, landing zone, rotor tips and horizon clear of permanent UI.

### Pad geometry and timing

The [scaffold](scripts/study.gd) places the pads at x = −5 and +5, both at z = 0. A pad spans 3.6 units on each horizontal axis. Test each offset against ±1.8 inclusively. The displayed radial distance helps the pilot estimate drift. Use the square bounds for the actual inside test. Height is a separate check.

The study treats one unit as one metre and samples at 60 Hz. It illustrates an assisted hover near 4 m, a tolerance of ±0.5 m and an 8-knot crosswind rising briefly to 18 knots. A continuous hold takes 600 tick intervals. Crossing the edge resets the sample timer. These values and reset behavior are design proposals for playtesting. In M1, drive the instruments from the physics state and record the actual handling values alongside the test flight.

## Flight and rescue

- **M1 · Hover school.** Start with the two marked pads, yellow route dashes, moving windsock and clear horizon. Let the pilot feel drift and correction before adding clutter. Support keyboard and controller for cyclic, collective and pedals. Show the current input bindings. Make assistance visible. Track blade clearance, fuselage contact and touchdown speed separately.
- **M2 · First rooftop.** Show where the cable attaches, its angle and the basket's projected position. Give the hoist dedicated controls. Keep the pickup point visible in chase and cockpit views. Only show **Ready to lift** when the basket meets the simulation's pickup conditions. Distinguish excessive swing from a missed position.
- **M3 · Storm patrol.** Put wind, fuel and the abort path in the briefing. Align rain streaks, pennants and spray with the same wind field. At night, keep the searchlight footprint readable against reflected highlights. Pair radio warnings with captions and a persistent direction cue.
- **M4 · Coastal career.** Carry the same stripe pattern, heading hierarchy and icon set through assignment selection, aircraft selection and debrief. Make the two aircraft distinct in silhouette. Record local progress and verify controls after restart.

Use a fixed physics step for wind, gravity, drag and thrust. Keep the hoist's damped swing responsive to changing cable length. Never derive clearance from the apparent shape of a blurred rotor. A quiet camera, readable shadow and moving ground detail should provide enough cues to judge height with sound off.

### Camera, materials and sound

Use the [chase illustration](assets/brand/pad-approach.png) as a framing target. From behind and slightly to one side, show the wheels, tail fan and pad shadow together. Place the destination ahead of the nose. Soften camera follow without delaying the instruments. Restore a level horizon after switching views. Expose controls for camera changes and pause.

Keep the coast low and recognizable through a few landmarks. Use a white water tower, short timber docks, pastel stilt houses, live oaks and windblown palms. Save the strongest contrast for the rescue aircraft. Use ivory cabin panels with two red diagonal bands, dark glazing, a red nose, a yellow tail tip and an enclosed tail rotor. Keep real agency names and insignia off the airframe.

Let the rotor note change with load and keep short radio calls clear above it. Caption calls and warnings. Provide individual sound controls. Reduced motion removes camera shake, lens rain and exaggerated banking. Avoid flashing rotor patterns. Test the full approach in grayscale, muted and at larger interface scales.

## Identity

The [badge](assets/icons/mark.svg) shows the helicopter head-on against a gold disc with two bands of Gulf water beneath. The [wordmark](assets/icons/wordmark.svg) leans forward like the livery stripes. Keep both title rows and the lower stripes together. Leave at least one stripe pair of clear space around the outside. Use the badge and live text below 180 px of available title width. The smallest icons drop the disc and simplify the cockpit.

| Color | Hex | Role |
| --- | --- | --- |
| Squadron navy | `#082540` | Page background, keylines and dark text on bright controls |
| Harbor blue | `#123C5B` | Secondary surfaces and instrument housings |
| Cabin ivory | `#FFF6DC` | Objective, gauges and main title |
| Shallows | `#6DE5DF` | Confirmed alignment and visible keyboard focus |
| Rescue red | `#F13B29` | Nose, stripes and high-visibility accents |
| Sky | `#68BDF5` | Glass highlights and secondary chart detail |
| Signal gold | `#FFCD46` | Active target, progress, position dot and primary action |

Use **Barlow** 800 for the objective and 700 for short labels. Set body copy in Barlow 400 or system-ui. Use **IBM Plex Mono** 600 with tabular figures for flight data. At 1280 × 720 aim for a 38 px objective, 36–38 px primary readings, 17 px capitals and 18 px secondary values. Allow wrapping in menus. Preserve full units at increased scale. Use Godot's built-in font or system fallbacks until font files and notices ship locally. The wordmark uses paths.

## Desktop and rescue.kodade.com

On desktop place the title against the storm clouds on the left of the [unlettered painting](assets/brand/stormbreak.png). Lead with **Hover School** for first flight. Put controls, assistance and settings within reach before takeoff. Keep pause, restart and return to briefing reachable by keyboard and controller. Freeze the simulation and timer together on lost focus.

For the proposed web page, lead with the helicopter and the line “Hold steady. Bring them home.” During development show the current milestone and a repository link. When downloads exist, lead with the appropriate desktop build and label its version. Browser play depends on measured performance. Keep the arcade return link visible.

Above 960 px reserve the left 38% for copy and action. Below that width move the title and action beneath the image and frame the helicopter around 70% horizontally. Keep a 16 px page gutter, 44 px minimum targets and a 3 px aqua focus ring with navy separation. Avoid autoplay and third-party requests.

## Asset handoff

| Use | Files |
| --- | --- |
| Repository and sharing | [1600 × 500 banner](assets/brand/repo-header.png) · [1200 × 630 card](assets/brand/gulf-rescue-social.png) |
| Browser | [SVG favicon](assets/brand/favicon.svg) · [16](assets/brand/icon-16.png) · [32](assets/brand/icon-32.png) |
| Desktop and home screen | [180](assets/brand/icon-180.png) · [192](assets/brand/icon-192.png) · [512](assets/icons/icon-512.png) · [1024](assets/brand/icon-1024.png) |
| Tintable symbols | [Controls](assets/icons/controls/) · [Flight instruments](assets/icons/hud/) |

Use the runtime textures in `assets/icons/` with their Godot import settings. Keep the poster art and browser study under `assets/brand/`, excluded via `.gdignore`. See [credits](CREDITS.md) for sources.
