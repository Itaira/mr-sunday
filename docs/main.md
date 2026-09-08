# Mr Sunday — project docs

Index of the living documentation for the Godot project. The story bible (`site/index.html`) is the design source of truth; these docs cover the code and pipeline.

## Current state (2026-09-08)

- Godot 4.7.2 skeleton: menu (clean + corrupted), prologue placeholder, boat placeholder.
- Autoloads: `GameState` (run + loop state, save file) and `SceneRouter` (eyelid transitions).
- Headless smoke test at `tests/smoke.tscn`.
- Deploy: GitHub Actions exports Web on push to `main`, force-pushes `dist/` to the `deploy` branch, Vercel serves `deploy`. Pipeline is green; Vercel production branch switch is pending (see [deploy](deploy.md)).

## Design

- [Art direction](art-direction.md) — proposal: Hell as a scrapbook drawn by someone who has never seen anything; palette, type, pipeline, anti-template checklist.
- [Mechanics proposals](mechanics-proposals.md) — eight additions drawn from the references (squint, Polaroid per loop, tidy-up, and more). Not in the bible until approved.
- [Visual references](research/visual-references.md) and [mechanics references](research/mechanics-references.md) — Fran Bow, Little Misfortune, Inscryption, The Hex: full descriptions, sources, steal-this lists.

## Architecture

- [State & routing](state-and-routing.md) — `GameState` rules (take / accept / refuse / earn), `SceneRouter.blink_to()`.
- [Deploy pipeline](deploy.md) — the Actions workflow, Vercel branch setup, local web export.
- [Scenes](scenes.md) — one entry per scene, in play order, with what is real and what is placeholder.

## Key decisions

- GL Compatibility renderer, standard (non-.NET) build, web export without threads. Do not change without asking.
- Text-forward first; art and 3D are open questions for the user.
- No jump-scares. Hell is domestic. Airline blue is the only blue.

## Tooling

Reviewed game-dev / 3D / shader skills are staged one folder up, in `../skills-to-install/` (see its README for the one-line install). They are Unity-centric reference material; the Godot rules that matter live in this docs folder.

## Next milestone

Build the island: boat → fork → cabin → road (see `handoff` step 4 and the bible's `#build` section).
