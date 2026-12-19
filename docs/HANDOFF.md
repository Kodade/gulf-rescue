# Gulf Rescue · orchestrator handoff

Open this repository as its own project in T3 Code. Select Astra 6.3 in a fresh thread and paste the prompt below.

```text
Orchestrate Gulf Rescue in Kodade/gulf-rescue. Work only in this checkout.
Read AGENTS.md, README.md, DESIGN.md, docs/PLAN.md and the current GitHub issues.
Verify the branch and run scripts/accept.sh before editing. Use the standard Godot 4.8 editor.
Verify milestone status against the current issues. M1 Hover School is playable from source.

Use the assisted flight test in docs/PLAN.md to reproduce the Pad A hover and Pad B landing. The live model uses a square pad with half-width 1.8 m, a 3.5–4.5 m height band and a steady 8-knot crosswind. Keep rotor and ground contact separate. The browser instrument study in assets/brand/hover.html replays illustrative data.

Compare calm hover with a steady gust. Record drift, altitude and landing speed. Test rotor clearance, ground contact and a clean restart.

Own integration and final verification. Keep independent worker changes in separate worktrees if delegating. Extend automated checks and play the result. Document controls, repeatable test steps, evidence and any unverified behavior. Review the full diff and include the test plan in the milestone PR. Follow the owner's merge workflow. Leave releases and deployments for explicit approval.
```

[Open issues](https://github.com/Kodade/gulf-rescue/issues) · [Build plan](PLAN.md) · [Design guide](../DESIGN.md) · [Acceptance script](../scripts/accept.sh)
