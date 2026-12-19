# Gulf Rescue

Fly a rescue helicopter along a storm-battered Gulf Coast and bring stranded survivors home. M1 Hover School is playable from source. Start with [the handoff](docs/HANDOFF.md) and verify the [milestone plan](docs/PLAN.md) against current issues and source.

## Local workflow

Install the standard Godot 4.8 stable editor and put `godot` on PATH.

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, checks flight rules and a headless keyboard flight and boots the main scene for a few frames. Test controls and packaging separately.

## Architecture

Use the [design guide](DESIGN.md) and [instrument study](assets/brand/hover.html) for visual reference. Keep the flight model independent of the study's sample data.

`project.godot` boots `scenes/main.tscn`. Keep scene composition in `scenes/`, simulation math and rules in `scripts/` and headless tests in `tests/`. Use the physics tick for forces.

Use a fixed physics tick for thrust, gravity, wind and drag. Represent the hoist as a damped pendulum with a changing cable length. Track rotor clearance separately from fuselage contact.

## Review

- Compare calm hover with a steady gust. Record drift, altitude and landing speed. Test rotor clearance, ground contact and a clean restart.
- Extend `scripts/accept.sh` as behavior lands. Keep checks reproducible on a clean clone.
- Record actual devices, resolution, performance and playtest observations separately from automated results.
- Preserve single-player offline operation, local saves and MIT distribution. Keep runtime assets local and record their provenance.
- Work in this repository alone. Keep credentials, signing, hosting and releases out of gameplay changes.
