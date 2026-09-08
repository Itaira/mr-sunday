# Mr Sunday — project docs

Index of the living documentation for the Godot project. The story bible (`site/index.html`) is the design source of truth; these docs cover the code and pipeline.

## Current state (2026-09-08)

- Godot 4.7.2: the menu is built in the approved look (paper, pencil, typewriter, the boat flat, cut-paper lids); prologue and boat are placeholders restyled to the palette. The boat is the first island station, built for real: the 960×540 posterize pipeline, paper flats in a wrong-perspective 3D room, data-driven lines, the bag choice, the squint. Drawings are code placeholders until scanned art exists. Next: the fork, the cabin, the road.
- Bible is at its third draft: new sections "How it looks" (medium, wrong-perspective island, palette, per-floor animation) and "Third draft" (eight approved mechanics).
- Autoloads: `GameState` (run + loop state, save file) and `SceneRouter` (eyelid transitions).
- Headless smoke test at `tests/smoke.tscn`.
- Deploy: GitHub Actions exports Web on push to `main`, force-pushes `dist/` to the `deploy` branch, Vercel serves `deploy`. Pipeline is green and the production site is live from `deploy` (see [deploy](deploy.md)).

## Design

- [Art direction](art-direction.md) — approved: Hell as a scrapbook drawn by someone who has never seen anything; the island as paper flats in a wrong-perspective 3D room; palette, voices, per-floor animation, pipeline, anti-template checklist.
- [Mechanics proposals](mechanics-proposals.md) — eight approved additions (squint, Polaroid per loop, tidy up, the aside, and four more); canonical text is in the bible.
- [Visual references](research/visual-references.md) and [mechanics references](research/mechanics-references.md) — Fran Bow, Little Misfortune, Inscryption, The Hex: full descriptions, sources, steal-this lists.

## Architecture

- [State & routing](state-and-routing.md) — `GameState` rules (take / accept / refuse / earn), `SceneRouter.blink_to()`.
- [Deploy pipeline](deploy.md) — the Actions workflow, Vercel branch setup, local web export.
- [Scenes](scenes.md) — one entry per scene, in play order, with what is real and what is placeholder.

## Key decisions

- GL Compatibility renderer, standard (non-.NET) build, web export without threads. Do not change without asking.
- The island is 2D flats in a 3D room with authored wrong perspective; floors are 2D in their genres; floor 6 reuses the diorama. Hospital and home are the same renderer with the settings turned right.
- No jump-scares. Hell is domestic. Airline blue is the only blue.

## Tooling

Reviewed game-dev / 3D / shader skills are staged one folder up, in `../skills-to-install/` (see its README for the one-line install). They are Unity-centric reference material; the Godot rules that matter live in this docs folder.

## Next milestone

Build the island: boat → fork → cabin → road (see `handoff` step 4 and the bible's `#build` section).
