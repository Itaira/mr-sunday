# HANDOFF — Mr Sunday

Written 2026-09-08 at the end of the first build session; updated the same day at the end of the second. You are picking up an indie
psychological-horror game in Godot 4.7.2. The design is finished and lives in `site/index.html`
(the story bible, third draft). The art direction is decided and partly built. The pipeline is live.

Read in this order: `README.md`, `docs/main.md`, `docs/art-direction.md`, then the bible's sections
"How it looks" and "Third draft" (`site/index.html#look`, `#additions`). Everything in the bible is
decided unless it's under "Still open".

## State of the repo

- GitHub `Itaira/mr-sunday`, branch `main`. Every push runs `.github/workflows/deploy.yml`: Godot
  export to Web, then a force-push of `dist/` to the `deploy` branch. Vercel's production branch is
  `deploy`. Live: https://mr-sunday-eight.vercel.app/ (bible) and `/play/` (game). About three minutes
  from push to live.
- Godot 4.7.2 standard, GL Compatibility, Web export without threads. Don't change any of those.
- `tests/smoke.tscn` instantiates every scene headless and exercises `GameState` and `SceneRouter`.
  Run it before every push. Add each new scene to its list.

Local checks (Godot is at `/Applications/Godot.app/Contents/MacOS/Godot` on the original machine):

```
godot --headless --path . --import
godot --headless --path . res://tests/smoke.tscn          # expect errors=0
godot --headless --path . --export-debug "Web" build/web/index.html
cd build/web && python3 -m http.server 8060                # open http://127.0.0.1:8060/index.html#boat
```

## What exists

| Beat | Status | Where |
|---|---|---|
| Menu | built in the approved look, clean and corrupted | `scenes/menu/` |
| Prologue (the plane) | placeholder text, airline-blue flood | `scenes/prologue/` |
| Boat | built: first island station, seated, lines, bag choice, squint, the aside; blinks to the island | `scenes/island/boat.*` |
| The island | built: one continuous first-person space. Shore, fork, the wood and the dog, the cabin you walk into (door, old man, locked door, lamp, hatch, photo wall), the yard, the road and the fire, the bread offer, the Guide's return, the gate that ends the loop for now | `scenes/island/island.*`, `island.json` |
| Heaven floors, hospital, home, loop end | not built | |

The shared kit, all reusable:

- `scripts/autoload/palette.gd` — the only colours in Hell, by name. Three are reserved (airline blue, green, red) and tied to one thread each. Never type a hex in a scene.
- `assets/theme/sunday.tres` — one Theme. Libre Franklin is the system voice; `Typewriter` and `Guide` are Label type variations. No per-Label font overrides.
- `assets/shaders/` — `paper` (2D ground), `look` (the screen: posterize darks, palette pull, grain), `flat` (a cut-out in the room), `sheet` (sea, shore, sky; `lino` for the squint).
- `scenes/island/island_station.gd` + `station.tscn` — the room every island scene stands in: 960×540 SubViewport, camera with the high horizon and the slow roll, mouse-look, sea/sky sheets or an indoor room (`make_room`), ash (off indoors), subtitles, the Guide's line, choices (`offer`, `offer_list`), hotspots (`hotspot(flat, label, callable)`, `remove_hotspot`, `poke(label)`), the squint, a debug dev bar. A station is an inherited scene with a script that fills in `_build_world()`, `_opening()`, `_choose()`, `_on_squint()`. See `docs/scenes.md`.
- `scenes/island/flat.gd` — `Flat`: a quad whose picture is a `Crayon` drawing rendered to a SubViewport. Wrong-scale (`distance^wrong_scale`), three paper bands, billboard, reflection laid on the water, painted shadow, peripheral fade.
- `scenes/island/drawings/` — code placeholders for every drawing, all extending `Crayon`. Each is meant to be replaced by a scanned pencil/crayon drawing, one file per flat, without code changes to the station.
- `scenes/ui/guide_line.tscn` — one Guide line: a scanned drawing when it exists, the hand font with a "(placeholder)" mark until then.
- `scenes/ui/pencil.gd` — a hand-drawn line under a control; `pencil_points()` for any pencil stroke.

Dev shortcuts (debug builds): `L` on the menu toggles the corrupted state; in web debug builds
`index.html#boat`, `#fork`, `#cabin`, `#inside`, `#road`, `#prologue` land on a scene directly; every
station has a typewriter dev bar top-left (menu / boat / fork / cabin / inside / road / end loop).

## The rules that are load-bearing

- Scene changes only via `SceneRouter.blink_to()` / `reset_loop_to()`. The squint is `SceneRouter.set_squint(0.5)`, on **space** (S walks).
- The island is dark on purpose (user's call, evening of 2026-09-08): grey paper ground, ink sky, painted lights only (`light()`), three lit steps, no `Light3D`, no widening of the palette. Free roam is first person inside each station (`roam`, `roam_bounds`, `grab_mouse`): click to take the mouse, mouse turns, WASD walks, crosshair picks, Esc frees. Not one continuous island.
- Creepy details go through the ambient list in each scene's JSON, or as a specific mechanism (the photo that moves, the old man who turns unseen, the dog that leads only unseen). Never a sting, never a lunge.
- `GameState.take(id)` = picked up. `accept(id)` = accepted an offer (permanent mark). `refuse()` = shortens the fuse. `squint()` = a little fuse. Never show hunger as a number; `fuse()` is 0–3 and hides dialogue options, polite ones first.
- Rewards are never handed over: the giver calls `GameState.earn(id)`; a later scene checks `ledger` and puts it in the bag.
- Lines live in a JSON per scene (`boat.json`, `fork.json`, `cabin.json`, `road.json`). No nested ifs for dialogue.
- Anything he can reach is a hotspot on a flat, named in the system voice under the crosshair. Tests poke hotspots by name; keep labels stable (`the door`, `the lamp`, `the old man`, `the locked door`, `the bread`).
- Flats are placed by their centre; `island.gd`'s `_stand()` places by the feet. Getting this wrong buries everything half underground (it happened; the smoke test does not catch it, only eyes do).
- The art direction's anti-template checklist in `docs/art-direction.md` applies to every asset: no gradients, no glitch overlays, no screen shake, no lights or fog in Hell, no colours outside the palette, faces never photographed, every figure has one over-precise wrong thing.
- Nothing jump-scares. Hell is domestic. Airline blue is the only blue.

## What to build next, in order

1. **Polish the island as a place.** The cabin's side walls are plain dark sheets; the roof is only on the front drawing; the path is a laid drawing. A drawn side/back for the cabin, a roof flat on top, and a few more things to reach for (the well behind the cabin from the bible, the boat you arrived in) would make the walk richer. The wrong-scale is clamped now; tune `scale_min`/`scale_max` per flat. The bible wants the walks *between* stations through the diorama too: `IslandStation` has the camera, add a rail path and a `walk_to()`, and let the fork's cabin flat become the cabin station's front without a cut.
2. **Hospital → home → loop end**, so loop 1 closes properly. Right now the gate zone ends the loop with `complete_loop()` + `reset_loop_to(menu)` because Heaven doesn't exist; keep that hand-off point (`island.gd`, `_enter_gate`) and put the castle there. The hospital and home use the same station system with the settings turned right (true scale, true perspective, photographic sheets).
3. **The Polaroid** (approved, in the bible): at loop end the Guide "takes a photograph". Store a small dictionary per loop in loop state (bag, fuse, lies, floors) and paste a drawn photo of it on the cabin wall next loop, oldest at the bottom. `photo_wall.gd` is where it lands (the right wall inside the cabin); `Flat.canvas().set()` + `redraw()` is how a drawing takes data.
4. **Tidy up** (approved): a free verb on domestic objects that pastes a child's drawing of the clean object over it and counts silently. Cabin and floor 3 first. The hotspot system is the hook; a tidied flat swaps its drawing.
5. **The Puppet scene** for the per-floor animation styles, then floor 3.
6. **The third line.** `ledger.third_line` unlocks the old man's "It's in the bag." Nothing earns it yet; floor 5's lighthouse window does.
7. **Placeholders → real assets**: the user will photograph their own kitchen and draw the cast on paper. Every `Crayon` script is a slot for a scan. Placeholders must stay visibly marked (`ph_` filenames, the pencil "placeholder" word) until then.

## Open questions (ask, don't decide)

- Her tune. Needs composing; it carries five puzzles. Placeholder: any 7-note motif, flagged as temp.
- Sound in general. Nothing exists. The bible's rules: no music while he's calm, music only when he's lying; the Guide's voice has no room tone.
- Hebrew version of the bible page.
- Whether the nurse decoy is too loud.
- The exact three reserved colour values, to be sampled from photographs (a boarding pass, a leaf, a hand).

## Gotchas learned the hard way

- **Chrome throttles the game in an unfocused tab.** Timers and tweens only advance while the tab is in front. When testing through browser automation, only immediate reactions are verifiable; timed dialogue is not. Play it by hand for that.
- **The first click on a fresh Godot web canvas is often eaten** by focus. Click twice when testing.
- **Chrome caches `index.pck`.** After a local re-export, `python3 -m http.server` still serves the old game to a tab that has seen it. Serve with `Cache-Control: no-store` (a ten-line handler) and hard-reload, or you'll test last session's build. Cost half an hour on 2026-09-08.
- **In an unfocused tab Godot reports the mouse at (0,0)** and can hold stale key state, so mouse-look stations drift and free-roam stations can spin between screenshots. Click the canvas first. Not a bug: `tests/smoke.gd` checks the body never turns on its own.
- **Ground sheets darker than `PAPER_DEEP.darkened(0.06)` turn pink**: the look shader snaps them to photo-fade. The fork keeps its slightly pink shore on purpose; the cabin and the road are paper.
- **Hung sheets need grain in two axes**: `sheet.gdshader` uses `x + z` for hung planes so side walls don't streak.
- **Vercel's production branch can't be set through the public API**; it's a dashboard setting. Switching it does not promote old builds: re-run the workflow (`gh workflow run "Export web and deploy"`).
- **Preview deployments are behind Vercel SSO**, so `curl` can't verify them. Verify on the production URL or locally.
- **The permission classifier blocks writing third-party files into `.claude/skills`.** A reviewed set of game-dev skills is staged one folder up in `../skills-to-install/` with a README; the user installs them.
- **Special Elite lacks block glyphs**; the typewriter font falls back to DejaVu Sans Mono for `▚▞`.
- **Flats behind a shore strip are hidden** (the shore is a vertical quad). Put things that stand on the shore in front of it.
- **A polygon with jitter deeper than its height fails triangulation** (the lids mid-blink). Clamp jitter to height.

## What not to do

- Don't add jump-scares, screen shake, glitch overlays, bloom, vignette, chromatic aberration, lights or fog in Hell.
- Don't rewrite the bible's content; extend it, and keep new lore consistent with "The night".
- Don't switch renderer, engine version, or the deploy pipeline without asking.
- Don't use stock photos or generated images as placeholders. Flat colour with a pencilled "placeholder" is the rule.
