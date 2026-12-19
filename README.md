![Gulf Rescue. A red and ivory rescue helicopter flies above a Gulf Coast marina as the storm clears.](assets/brand/repo-header.png)

# Gulf Rescue

Fly a rescue helicopter along a storm-battered Gulf Coast and bring stranded survivors home.

**Single-player** · Godot 4.8 · GDScript · Desktop first · 3D · [MIT](LICENSE)

> **Development status — M1**
> Hover School is playable from source. Rescue missions are planned. There is no published build yet.

A family waits on a roof between a water tower and a row of live oaks. Hold a hover in a crosswind, lower the basket and stop it swinging before it reaches the survivors.

[Design guide](DESIGN.md) · [Hover School concept](assets/brand/hover-school.png) · [Social card](assets/brand/gulf-rescue-social.png)

## Planned rescue missions

1. Brief at a coastal airfield and choose a route with enough fuel to return.
2. Manage collective, yaw and cyclic through gusts. Keep the rotor disk clear while positioning the hoist.
3. Recover stranded residents and boat crews, land at a safe zone and progress to night flights and offshore missions.

## Fly Hover School

Lift from Pad A. Release collective near 4 m and keep the dot in the square for ten continuous seconds between 3.5 and 4.5 m. The 8-knot wind pushes right. Tap left to correct with the initial heading. When B turns gold, fly forward and release cyclic early to brake. Descend on B at or below 1.2 m/s ground speed.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Cyclic | W A S D | Left stick |
| Climb / descend | Space / Ctrl | RT / LT |
| Turn left / right | Q / E | LB / RB |
| Chase / overhead | C | X |
| Pause / resume | Esc | Start |
| Restart | R | Y |

The cameras stay aligned with the course. Turning rotates the flight controls with the aircraft. Losing focus pauses the flight until you resume. See the [handling measurements and test flight](docs/PLAN.md#assisted-flight-test).

## Run Hover School

Install the standard Godot 4.8 stable editor and put `godot` on PATH. From the repository root run

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, checks flight rules, flies the course with simulated keyboard input and boots the main scene for a few frames. Test controls and packaging separately.

Open the [instrument study](assets/brand/hover.html) locally in a browser. Scrub through a gust, a correction and a ten-second hold. The instruments replay sample data over a fixed chase illustration.

## Roadmap

- **M1** · Hover School (playable)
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
