# Gulf Rescue build plan

[Game design](../README.md) · [Milestones](https://github.com/Kodade/gulf-rescue/milestones) · [Contributor guide](../AGENTS.md)

## First decision to test

A family waits on a roof between a water tower and a row of live oaks. Hold a hover in a crosswind, lower the basket and stop it swinging before it reaches the survivors.

**Hover School** is playable from source. Lift off, hold a marked hover for ten seconds, translate through a steady crosswind and land on the second pad. Record assisted handling. Use simple geometry until the central interaction is convincing. Collect a reproducible playtest before adding content.

## Delivery order

| ID | Deliverable | Depends on | Done when |
| --- | --- | --- | --- |
| M0 | Scaffold and acceptance checks | — | Run scripts/accept.sh and open the starter preview from a clean checkout. |
| M1 | Hover school | M0 | Lift off, hold a marked hover for ten seconds, translate through a steady crosswind and land on the second pad. Record assisted handling. |
| M2 | First rooftop | M1 | Lower a swinging basket, recover one survivor and return to base. Reject pickup outside the safe envelope. |
| M3 | Storm patrol | M2 | Plan fuel and fly a boat rescue in rain and gusts. Show warning and abort paths and a working night searchlight. |
| M4 | Coastal career | M3 | Link rooftop, offshore and night assignments. Unlock a second helicopter, save locally and verify desktop performance and controls. |

Use one issue and PR per gameplay milestone. Parallelize independent work inside a milestone after agreeing on shared data and ownership. Update the checklist and README as features become playable.

## Implementation

Godot 4.8 · GDScript · Desktop first · 3D

`project.godot` boots `scenes/main.tscn`. Keep scene composition in `scenes/`, simulation math and rules in `scripts/` and headless tests in `tests/`. Use the physics tick for forces.

Use a fixed physics tick for thrust, gravity, wind and drag. Represent the hoist as a damped pendulum with a changing cable length. Track rotor clearance separately from fuselage contact.

Save versioned records locally. Verify empty, corrupt and older saves without overwriting recoverable data. Pause safely on lost focus. Use original assets and maintain [credits](../CREDITS.md).

## Acceptance

Run `scripts/accept.sh` in CI and locally. M1 adds flight regression checks and a complete keyboard flight through the main scene.

**M1 regression cases** — Compare calm hover with a steady gust. Record drift, altitude and landing speed. Test rotor clearance, ground contact and a clean restart.

**Playtest** — Use a controller or keyboard for cyclic, collective and pedals. Separate hoist up and down from flight axes. Provide a camera toggle and pause. Try a fresh start, pause and resume, failure and immediate retry. Record what felt controllable, what failed and the precise steps to reproduce it. Check frame pacing on real hardware before expanding visual effects.

Target macOS, Windows and Linux. A later web edition at `rescue.kodade.com` depends on measured browser performance. Release packaging, public deployment and DNS are separate decisions.

## Assisted flight test

The 60 Hz model uses gravity of 9.81 m/s², damped cyclic input, 9.6 m/s² maximum horizontal thrust and linear drag of 2.4 per second. Each knot adds 0.075 m/s² of lateral acceleration after assistance. Releasing collective within 1 m of 4 m engages height capture. Elsewhere it brakes vertical motion. Full climb and descent command 2.4 and 1.25 m/s respectively.

The wheel position must stay within ±1.8 m on both horizontal axes and 3.5–4.5 m above A for 600 consecutive tick intervals. Leaving either range clears the timer. After completion B stays active. Maximum touchdown speeds are 1.6 m/s down and 1.2 m/s horizontally. A safe early touchdown on A allows another takeoff. Off-pad or hard landings end the flight. The 2.45 m rotor disk is checked against the windsock mast at hub height, separately from the body and wheels. Stay within the painted field and at or below 12 m.

### Reproduction and evidence

Run `scripts/accept.sh` with Godot 4.8 stable. [Flight tests](../tests/flight.gd) start stationary at 4 m over A. After 10 seconds hands-off, calm drift was 0.000 m and steady 8-knot drift was 2.400 m. Both ended at 4.000 m AGL. Wind alone took the aircraft outside the square and reset the hold.

[Scene test](../tests/smoke.gd) uses simulated key events. To repeat from the initial heading, hold Space 1.75 s, release for 2 s, then twice tap A for 0.30 s and coast for 4 s. The hold completed at 4.000 m with 0.588 m drift when sampled before departure. Hold W 2.50 s, A 0.30 s, coast 1 s and hold Ctrl to touchdown. The aircraft landed 1.183 m from B’s center at 1.250 m/s down and 0.250 m/s horizontally. Short corrections let the pilot keep height without holding collective. A sustained sideways input overshoots the narrow pad.

Switch cameras during the crossing. Pause or switch away during the hold and verify that elapsed time stays fixed until resume. For a failed approach, restart, climb for 0.83 s, fly forward 1 s and descend between pads. Retry with R or Y. To check the rotor, approach the striped mast below 2.4 m and keep the cabin clear.

Rendered checks used Godot 4.8 Compatibility on an Apple M2 Max at 1280 × 720. Scripted captures covered takeoff position, hover, pause, crossing, overhead, approach, completion and off-pad failure. Physical controller handling, human flight feel, sustained frame pacing and other platforms remain unverified.
