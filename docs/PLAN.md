# Gulf Rescue build plan

[Game design](../README.md) · [Milestones](https://github.com/Kodade/gulf-rescue/milestones) · [Contributor guide](../AGENTS.md)

## First decision to test

A family waits on a roof between a water tower and a row of live oaks. Hold a hover in a crosswind, lower the basket and stop it swinging before it reaches the survivors.

Start with **hover school**. Lift off, hold a marked hover for ten seconds, translate through a steady crosswind and land on the second pad. Record assisted handling. Use simple geometry until the central interaction is convincing. Collect a reproducible playtest before adding content.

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

Run `scripts/accept.sh` in CI and locally. M0 checks project integrity. Expand coverage alongside each feature.

**M1 regression cases** — Compare calm hover with a steady gust. Record drift, altitude and landing speed. Test rotor clearance, ground contact and a clean restart.

**Playtest** — Use a controller or keyboard for cyclic, collective and pedals. Separate hoist up and down from flight axes. Provide a camera toggle and pause. Try a fresh start, pause and resume, failure and immediate retry. Record what felt controllable, what failed and the precise steps to reproduce it. Check frame pacing on real hardware before expanding visual effects.

Target macOS, Windows and Linux. A later web edition at `rescue.kodade.com` depends on measured browser performance. Release packaging, public deployment and DNS are separate decisions.
