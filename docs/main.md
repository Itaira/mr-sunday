# Mr Sunday — project docs

Index of the living documentation for the Godot project. The story bible (`site/index.html`, third
draft) is the design source of truth; these docs cover the code, the look and the pipeline. For a
session-to-session summary see [HANDOFF.md](../HANDOFF.md).

## Current state (2026-09-08, end of session 2)

- Godot 4.7.2, GL Compatibility, Web export. Pipeline green; the site and the game are live from the `deploy` branch (see [deploy](deploy.md)).
- The bible is at its third draft: "How it looks" (medium, wrong-perspective island, palette, per-floor animation) and "Third draft" (eight approved mechanics).
- Built in the approved look: the menu (clean and corrupted), the boat, and the island as one continuous first-person space (shore, fork, wood, cabin you walk into, road, gate). Loop 1 plays from the boat to the gate with no navigation buttons; the gate ends the loop the real way until Heaven exists.
- The island station base now has hotspots (click a flat by name), free roam inside each station (WASD, bounds, walk-to-reach), night with painted lights, ambient lines on a timer, indoor rooms, list offers, and a debug dev bar. The island is dark: the window, the lamp and the fire are the only light. `tests/smoke.gd` pokes the cabin and road hotspots and checks the state rules.
- Placeholders: the prologue (airline-blue flood). Every drawing is code, waiting for scans; every "photograph" is flat colour marked placeholder (`ph_bedroom_door` is the first squint plate).

## Design

- [Art direction](art-direction.md) — approved: Hell as a scrapbook drawn by someone who has never seen anything; the island as paper flats in a wrong-perspective 3D room; palette, voices, per-floor animation, pipeline, anti-template checklist, what's built.
- [Mechanics proposals](mechanics-proposals.md) — eight approved additions; canonical text is in the bible. Status per mechanic inside.
- [Visual references](research/visual-references.md) and [mechanics references](research/mechanics-references.md) — Fran Bow, Little Misfortune, Inscryption, The Hex.

## Architecture

- [State & routing](state-and-routing.md) — `GameState` rules (take / accept / refuse / squint / earn), `SceneRouter.blink_to()` and the squint.
- [Scenes](scenes.md) — one entry per scene, in play order, plus the shared look kit and the island station system.
- [Deploy pipeline](deploy.md) — the Actions workflow, Vercel, local export.

## Key decisions

- GL Compatibility renderer, standard build, web export without threads. Do not change without asking.
- The island is 2D flats in a 3D room with authored wrong perspective; floors are 2D in their genres; floor 6 reuses the diorama. Hospital and home are the same renderer with the settings turned right.
- The Guide's lines are hand-drawn scans, one per line; a marked hand font stands in.
- No jump-scares. Hell is domestic. Airline blue is the only blue.

## Tooling

Reviewed game-dev / 3D / shader skills are staged one folder up, in `../skills-to-install/` (see its README for the one-line install). They are Unity-centric reference material; the Godot rules that matter live in this docs folder.

## Next milestone

Hospital → home → loop end so loop 1 closes properly, then the Polaroid on the cabin wall, then tidy up. Order and detail in [HANDOFF.md](../HANDOFF.md).
