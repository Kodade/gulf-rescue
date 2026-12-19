# Gulf Rescue

Fly a rescue helicopter along a storm-battered Gulf Coast and bring stranded survivors home.

**Single-player** · Godot 4.8 · GDScript · Desktop first · 3D · [MIT](LICENSE)

> **Development status — M0**
> The starter scene and automated checks are ready. The features below describe upcoming milestones. There is no published build yet.

A family waits on a roof between a water tower and a row of live oaks. Hold a hover in a crosswind, lower the basket and stop it swinging before it reaches the survivors.

## How a session plays

1. Brief at a coastal airfield and choose a route with enough fuel to return.
2. Manage collective, yaw and cyclic through gusts. Keep the rotor disk clear while positioning the hoist.
3. Recover stranded residents and boat crews, land at a safe zone and progress to night flights and offshore missions.

## Feel and controls

A fictional Gulf Coast with sun-bleached marinas, slate clouds, rain and sweeping searchlights. Preserve a clear horizon and show cable angle from the cockpit and chase camera.

**Proposed controls** — Use a controller or keyboard for cyclic, collective and pedals. Separate hoist up and down from flight axes. Provide a camera toggle and pause.

## Run the scaffold

Install the standard Godot 4.8 stable editor and put `godot` on PATH. From the repository root run

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, runs a headless scene test and boots the main scene for a few frames. Test controls and packaging separately.

## First playable build

Lift off, hold a marked hover for ten seconds, translate through a steady crosswind and land on the second pad. Record assisted handling.

## Roadmap

- **M1** · Hover school
- **M2** · First rooftop
- **M3** · Storm patrol
- **M4** · Coastal career

See the [build plan](docs/PLAN.md) for dependencies, the [issue tracker](https://github.com/Kodade/gulf-rescue/issues) for active work and the [orchestrator handoff](docs/HANDOFF.md) to start development.

## Technical direction

Use a fixed physics tick for thrust, gravity, wind and drag. Represent the hoist as a damped pendulum with a changing cable length. Track rotor clearance separately from fuselage contact.

Target macOS, Windows and Linux. A later web edition at `rescue.kodade.com` depends on measured browser performance. Keep saves and records on the player's device. No sign-in, multiplayer, telemetry or game server. Bundle runtime resources locally.

## Contributing and license

Read [AGENTS.md](AGENTS.md) for the project layout and checks. Include a repeatable test and describe the playtest in each gameplay PR.

Original project code and assets use the [MIT license](LICENSE). Use original designs, sounds and names. Document imported material, sources and redistribution terms in [credits](CREDITS.md).
