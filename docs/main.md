# Mr Sunday — project docs

Index of the living documentation for the Godot project. The story bible (`site/index.html`) is the
design source of truth; these docs cover the code, the look and the pipeline. For a
session-to-session summary see [HANDOFF.md](../HANDOFF.md).

## Current state (2026-09-09, end of session 3)

- Godot 4.7.2, **Forward+ on desktop, GL Compatibility on web** (per-platform override). Pipeline unchanged; the site and the game deploy from the `deploy` branch (see [deploy](deploy.md)).
- The island is a **lit, rendered 3D place** (terrain, a wood of ~480 trees, the moon and its shadows, coloured fog, a furnished cabin), played in full first person with jump. The paper look moved to Heaven and appears past the gate. See [art direction](art-direction.md).
- Playable end to end for loop 1: **menu → plane (board, find 14A, sit, the passenger, the choice) → the kitchen dream → the boat → the island → Heaven's gate → the loop ends** and the menu corrupts.
- Every object is a model slot waiting for the user's Blender glTF; placeholders are honest and counted in the dev bar. See [models](models.md).
- `tests/smoke.gd` walks every scene headless (108 checks, `errors=0`). `tools/shots.sh` takes screenshots per spot for judging the look.

## Design

- [Art direction](art-direction.md) — the real island and its rules, the moon, the living world, Heaven as the scrapbook, the pipeline, the checklist.
- [Models](models.md) — the slot list and the Blender export checklist.
- [Mechanics proposals](mechanics-proposals.md) — eight approved additions; canonical text in the bible.
- [Visual references](research/visual-references.md) and [mechanics references](research/mechanics-references.md).
- Specs and plans: `superpowers/specs/`, `superpowers/plans/`.

## Architecture

- [State & routing](state-and-routing.md) — `GameState` rules, `SceneRouter.blink_to()`, the squint.
- [Scenes](scenes.md) — every scene in play order, the world station API, the pieces, the paper kit.
- [Deploy pipeline](deploy.md) — the Actions workflow, Vercel, local export.

## Key decisions

- Engine stays Godot (Unreal and Unity declined 2026-09-09; may be revisited).
- Forward+ desktop, Compatibility web; `Look` hides the difference. Effects the web lacks are skipped, never faked.
- The island is real; Heaven is paper. The squint shows the paper from the island.
- Red is the only reserved colour (his hands). The moon's grin is the fuse; hunger is never a number.
- No jump-scares, no screen shake, no glitch overlays, no stock or generated assets.

## Next milestone

The user's models replacing placeholders (start with `tree_a`, `cabin`, `seat`); then hospital → home so
loop 1 closes properly; then the Polaroid and tidy up. Order and detail in [HANDOFF.md](../HANDOFF.md).
