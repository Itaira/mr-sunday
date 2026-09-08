# HANDOFF — Mr Sunday

Written 2026-09-08 at the end of the first build session. You are picking up an indie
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
| Boat | built: first island station, lines, bag choice, squint, the aside | `scenes/island/boat.*` |
| Fork | built: mouse-look, the sign, the dog at the edge of the lens, both paths go to the cabin | `scenes/island/fork.*` |
| Cabin | placeholder with the dev buttons | `scenes/island/cabin.*` |
| Road, Heaven floors, hospital, home, loop end | not built | |

The shared kit, all reusable:

- `scripts/autoload/palette.gd` — the only colours in Hell, by name. Three are reserved (airline blue, green, red) and tied to one thread each. Never type a hex in a scene.
- `assets/theme/sunday.tres` — one Theme. Libre Franklin is the system voice; `Typewriter` and `Guide` are Label type variations. No per-Label font overrides.
- `assets/shaders/` — `paper` (2D ground), `look` (the screen: posterize darks, palette pull, grain), `flat` (a cut-out in the room), `sheet` (sea, shore, sky; `lino` for the squint).
- `scenes/island/island_station.gd` + `station.tscn` — the room every island scene stands in: 960×540 SubViewport, camera with the high horizon and the slow roll, mouse-look, sea/sky sheets, ash, subtitles, the Guide's line, two choices, the squint. A station is an inherited scene with a script that fills in `_build_world()`, `_opening()`, `_choose()`, `_on_squint()`.
- `scenes/island/flat.gd` — `Flat`: a quad whose picture is a `Crayon` drawing rendered to a SubViewport. Wrong-scale (`distance^wrong_scale`), three paper bands, billboard, reflection laid on the water, painted shadow, peripheral fade.
- `scenes/island/drawings/` — code placeholders for every drawing, all extending `Crayon`. Each is meant to be replaced by a scanned pencil/crayon drawing, one file per flat, without code changes to the station.
- `scenes/ui/guide_line.tscn` — one Guide line: a scanned drawing when it exists, the hand font with a "(placeholder)" mark until then.
- `scenes/ui/pencil.gd` — a hand-drawn line under a control; `pencil_points()` for any pencil stroke.

Dev shortcuts (debug builds): `L` on the menu toggles the corrupted state; in web debug builds
`index.html#boat`, `#fork`, `#cabin`, `#prologue` land on a scene directly; the cabin placeholder has
buttons to end the loop, go to the menu, the boat, the fork.

## The rules that are load-bearing

- Scene changes only via `SceneRouter.blink_to()` / `reset_loop_to()`. The squint is `SceneRouter.set_squint(0.5)`.
- `GameState.take(id)` = picked up. `accept(id)` = accepted an offer (permanent mark). `refuse()` = shortens the fuse. `squint()` = a little fuse. Never show hunger as a number; `fuse()` is 0–3 and hides dialogue options, polite ones first.
- Rewards are never handed over: the giver calls `GameState.earn(id)`; a later scene checks `ledger` and puts it in the bag.
- Lines live in a JSON per scene (`boat.json`, `fork.json`). No nested ifs for dialogue.
- The art direction's anti-template checklist in `docs/art-direction.md` applies to every asset: no gradients, no glitch overlays, no screen shake, no lights or fog in Hell, no colours outside the palette, faces never photographed, every figure has one over-precise wrong thing.
- Nothing jump-scares. Hell is domestic. Airline blue is the only blue.

## What to build next, in order

1. **The cabin** (`scenes/island/cabin.*`, replace the placeholder with a station). The old man's two lines (a third unlocked by the `third_line` ledger entry), the locked door with humming that stops on touch, the night lamp (`GameState.take("lamp")`, allowed because nobody offered it), the hatch that closes early. Outside: the warding circle, the burned photo, the clock at 11:47, the nailed hat, the sandwich on the step. The photo wall is where the Polaroid mechanic lands (see 5). The cabin grows on later visits (`GameState.flags` counts lies to the Guide).
2. **The road** (`scenes/island/road.*`). The traveler by the fire offers bread: `accept("bread")` vs `refuse()`. A second set of footprints. The Guide reappears and asks what's in the bag: a dialogue that reads `GameState.bag` and lets the player choose what to show. "How did you slept?" → only "Fine".
3. **The camera rail.** Stations currently blink between each other. The bible wants real camera moves through the diorama between stations; `IslandStation` has the camera, add a rail path and a `walk_to()`.
4. **Hospital → home → loop end**, so loop 1 can be walked without dev buttons. The hospital and home use the same station system with the settings turned right (true scale, true perspective, photographic sheets). At loop end: `GameState.complete_loop()`, `SceneRouter.reset_loop_to(menu)`.
5. **The Polaroid** (approved, in the bible): at loop end the Guide "takes a photograph" — store a small dictionary per loop in loop state (bag, fuse, lies, floors) and paste a drawn photo of it on the cabin wall next loop, oldest at the bottom.
6. **Tidy up** (approved): a free verb on domestic objects that pastes a child's drawing of the clean object over it and counts silently. Cabin and floor 3 first.
7. **The Puppet scene** for the per-floor animation styles, then floor 3.
8. **Placeholders → real assets**: the user will photograph their own kitchen and draw the cast on paper. Every `Crayon` script is a slot for a scan. Placeholders must stay visibly marked (`ph_` filenames, the pencil "placeholder" word) until then.

## Open questions (ask, don't decide)

- Her tune. Needs composing; it carries five puzzles. Placeholder: any 7-note motif, flagged as temp.
- Sound in general. Nothing exists. The bible's rules: no music while he's calm, music only when he's lying; the Guide's voice has no room tone.
- Hebrew version of the bible page.
- Whether the nurse decoy is too loud.
- The exact three reserved colour values, to be sampled from photographs (a boarding pass, a leaf, a hand).

## Gotchas learned the hard way

- **Chrome throttles the game in an unfocused tab.** Timers and tweens only advance while the tab is in front. When testing through browser automation, only immediate reactions are verifiable; timed dialogue is not. Play it by hand for that.
- **The first click on a fresh Godot web canvas is often eaten** by focus. Click twice when testing.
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
