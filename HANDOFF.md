# HANDOFF — Mr Sunday

State of the build at the end of **session 4 (2026-09-10)**. You are picking up an indie
psychological-horror game in Godot 4.7.2. The design source of truth is `site/index.html` (the story
bible); this file is the state and the next moves.

Read in this order: `README.md`, `docs/main.md`, `docs/art-direction.md`,
[`docs/art-audit.md`](docs/art-audit.md), `docs/scenes.md`, `docs/models.md`, then the bible's
"How it looks" (`site/index.html#look`).

## State of the repo

- GitHub `Itaira/mr-sunday`, branch `main`. Every push runs `.github/workflows/deploy.yml`: Godot
  export to Web, then a force-push of `dist/` to the `deploy` branch. Vercel's production branch is
  `deploy`. Live: https://mr-sunday-eight.vercel.app/ (bible) and `/play/` (game).
- Godot 4.7.2 standard. **Forward+ on desktop, GL Compatibility on web** via
  `rendering/renderer/rendering_method.web`. Web export without threads. Don't change these.
- `tools/smoke.sh` — **177 checks, expect `errors=0`**. Run before every push; add each new scene.
- `tools/shots.sh all` renders a PNG per spot into `build/shots/`. Look at them before every push.

Local (Godot at `/Applications/Godot.app/Contents/MacOS/Godot`):

```
tools/smoke.sh                                             # expect errors=0
tools/shots.sh all                                         # or: tools/shots.sh island:inside "look=island:inside,40,-10"
tools/shots.sh island:inside "debug=squint"                # holds the squint, to judge the second layer
godot --headless --rendering-method gl_compatibility --path . res://tests/smoke.tscn   # what the web runs
godot --headless --path . --export-debug "Web" build/web/index.html
```

Verify on **both** renderers before a push: a shader can compile on Forward+ and fail on
Compatibility, and pushing deploys to the live site.

## What exists

| Beat | Status | Where |
|---|---|---|
| Menu | built — the shore at night behind the title, clean and corrupted | `scenes/menu/` |
| The plane | built — a **night cabin**; board, the pass, find 14A, E to sit, the passenger who vanishes unseen, the window or your eyes | `scenes/prologue/plane.*` |
| The kitchen dream | built — seated, look only; warm 1970s ochre; her back, the dog, the plates, the jacket | `scenes/prologue/kitchen.*` |
| Boat | built — seated on real water, the lantern, the island ahead, the bag choice | `scenes/island/boat.*` |
| The island | built — terrain, four tree silhouettes, 610 pieces of ground cover, the moon, the cabin and its room, all session-2 story beats | `scenes/island/island.*` |
| Heaven's gate | built — the first paper scene, drawn ground, the cabin and a door with a second drawing; the loop ends here | `scenes/heaven/gate.*` |
| Heaven floors, hospital, home | **not built** | |

Loop 1 is playable end to end: menu → plane → kitchen → boat → island → Heaven's gate → the loop
ends and the menu corrupts.

## The kit

- `scenes/world/` — `WorldStation` (environment, player, HUD, ray-picked hotspots, zones, the
  squint and its second layer, `tidy`, `teach`, dev bar), `Player`, `Prop` (model slots), `Shells`,
  `Terrain`, `Forest`, **`Scatter`** (ground cover), `Water`, `Moon`, `Lamp`.
- `scenes/heaven/paper/` — the paper kit: `PaperStation`, `Flat` (which carries a `squint_drawing`),
  `Crayon`, and the drawings.
- Autoloads: `Look` (environments), `Palette`, `GameState`, `SceneRouter`, **`Sound`**, **`Step`**.
  See [state-and-routing.md](docs/state-and-routing.md).
- `assets/models/` — **empty**. Drop glTF named for a slot ([models.md](docs/models.md)).
- `assets/audio/` — **empty**, deliberately. See "What to build next" below.

## The rules that are load-bearing

- Scene changes only via `SceneRouter.blink_to()` / `reset_loop_to()`.
- **Controls:** click grabs the mouse and reaches; full look; WASD; space jumps; **E reaches**;
  **F tidies**; **right mouse held squints**; Esc frees. Seated scenes only turn the head.
- **There is no control strip.** `teach(verb, text)` shows a verb once per save, where it is first
  needed, then fades. Never name a key that is not bound to the action you are naming — smoke
  asserts it.
- `GameState`: run state (`bag`, `hunger`, `flags`) dies at `reset_run()`; loop state (`ledger`,
  **`chronicle`**) does not. Anything the bible says accumulates *across* loops belongs in the
  chronicle. Hunger is never a number: **the moon's grin is the fuse.**
- **The squint is not only a filter.** `squint_only` things exist and are reachable only while his
  eyes are half-closed (`squint_flat()`, `squint_hotspot()`).
- **Nothing animates on the monitor's clock.** Read `Step.paper_t` (12/s) or `Step.world_t` (15/s);
  gate redraws on `Step.paper_ticked`. Things that move only while unwatched **cut**, never slide.
- **Sound is routing before it is files.** `Guide` bypasses the `Room` bus, so he never picks up
  reverb and never muffles under the squint. Every `Sound` call no-ops on a null stream and is
  counted.
- Every thing is a `Prop` slot; placeholders keep `resource_name = "placeholder"` and are counted in
  the dev bar. Figure *placeholders* are dark capsules, never a face. Real figures follow
  art-direction rule 9: the Guide and the plane wear white face masks; only the old man has a face.
- **Grounded realism** (decided 2026-09-24): real materials, nothing glossy, nothing loud.
  `tools/forge/grade.py` enforces it on every model and smoke fails an ungraded one.
- **Models may be stock or generated** (decided 2026-09-24): AI image-to-3D, CC0 libraries, Mixamo
  and mocap are all allowed for models and animation. A rigged `.glb` gets an `Actor`; scenes ask
  for motions by name (`prop.act("sit")`). See [models.md](docs/models.md) and
  [the pipeline report](reports/Free%203D%20model%20pipeline%20for%20Godot.md).
- Lights have story reasons: cold blue and sick green for what should not be there, tallow for the
  window, the lamp, the fire. The moon is the only sky light. Fog is a material.
- Every colour goes through `palette.gd`. Heaven paints only from `Palette.SNAP_SET`.
- `teleport()` snaps to the ground and re-evaluates zones at once (a race here once counted cabin
  visits four times).

## What to build next, in order

1. **Your models.** `tree_a`…`tree_d` are now four genuinely different shapes — a spire, a squat
   one, a dead snag, a leaner — so model them as four trees, not one. Then `cabin`, `seat`, `boat`,
   the furniture, and the ground-cover slots (`stump`, `log`, `fern`). `docs/models.md` has the
   list; the dev bar counts what is left.
2. **Your sound files.** The largest single gap in the feel. The buses and the API exist and the
   game is wired for them; there are no recordings, and stock or generated assets are forbidden.
   [art-audit.md §4](docs/art-audit.md) lists them in value order — the three room-tone beds first,
   then her seven-note tune, then footsteps.
3. **A look pass with real models.** Fog density (`look.gd`), moonlight (`moon.gd`), per-zone lights
   (`island.json`). Judge with `tools/shots.sh all`, never by reasoning.
4. **Hospital → home → loop end**, on the world station with `kind = "living"`, so loop 1 closes
   properly. Heaven's gate currently ends the loop; keep that hand-off and put the floors before it.
5. **The squint's remaining content** (code is done, this is authoring): the boat's water showing
   the kitchen floor; the photo wall's cards becoming photographs.
6. **One tidy-up overlay drawing per object.** `drawings/tidied.gd` is a single honest placeholder
   standing in for all of them.
7. **The Puppet scene** and floor 3, on the paper kit.
8. **The third line.** `ledger.third_line` unlocks the old man's "It's in the bag." Floor 5's
   lighthouse window earns it. Nothing does yet — **and see the warnings below.**

## Decisions waiting on you

Two are structural and block nothing else; the rest are old open questions.

1. **The camera grammar.** The island is free first-person; Heaven walks you to what you clicked. So
   no shot in the game is ever composed, which is where both reference games put their dread. The
   cheap middle path is in [art-audit.md §8](docs/art-audit.md): `approach()`, `look_to()`,
   fov 75 → 55, delete jump, walk 3.2 → 1.9. Keeping free-look is a legitimate choice, but it means
   committing to earn atmosphere through light, sound and rate instead of framing.
2. **Whether `look.gdshader` ever comes to the island.** Today it reaches the island only through
   the squint, which is the specified behaviour. Recommendation: revisit **after** the first hero
   models land — Inscryption's half-res reconciles *finished* mismatched art, not greybox.

Older open questions (ask, don't decide): her tune, which carries five puzzles; whether the island's
ground should be darker; a Hebrew bible page; whether the nurse decoy is too loud.

## Do not re-propose these

Four recommendations from the art audit were checked against the project's own design and
**refuted**. They look plausible and will be suggested again by anyone reading the references cold.

- **Mounting `look.gdshader` on every scene.** `superpowers/plans/2026-09-09-lit-island.md:138`
  builds the world station "without the SubViewport/Screen" deliberately; spec rule 7 makes the
  squint the only way the Heaven look reaches the island; `art-direction.md` permits "grain **in the
  squint**". And posterising untextured primitives yields posterised untextured primitives.
- **The cabin clock earning `third_line`.** That key belongs to floor 5's lighthouse window, and
  **11:47 is the correct time** — the bible's floor-6 draft pile uses "the clock at 11:48" as one of
  the flaws that marks a page as a *fabrication*. Moving those hands rewards the player with a lie.
- **Lowering Heaven's horizon.** `paper_station.gd:98` reads "the horizon two-thirds up, **where a
  child puts it**". The framing is authored; the fault was a blank floor, now drawn on.
- **Filling one photo-wall card per loop.** That wall is "the wall of her, the same photograph
  hundreds of times", full from loop 1. The per-loop record is the Polaroid, a separate feature.

## Gotchas learned the hard way

- **Two Godot processes share `user://sunday.save`.** `tests/smoke.gd` now wipes on entry so it is
  deterministic, but don't judge a save's contents while the game is open.
- **`--script` runs skip autoloads.** Tools needing `Look`/`GameState` must run as a scene.
- **A new `class_name` needs `--import` before headless runs see it.** `tools/smoke.sh` imports.
- **A parse error makes the smoke test hang.** The runner has a hard timeout and prints it.
- **`Shells.glow()` is `SHADING_MODE_UNSHADED`**, so the albedo is the pixel and `energy` only
  drives bloom. To dim a glowing thing, dim its **colour**.
- **`billboard_mode` without `billboard_keep_scale` discards the particle's scale** — ash drew at
  the quad's full metre.
- **A variant's width belongs in its dims OR its tier multiplier, never both.** Compounding them
  made 12 m canopies on 5 m trees.
- **Terrain triangles wound backwards are invisible** and you see water through them. Check with a
  screenshot, not by reasoning.
- **A billboard shader must not apply the model translation twice**; the moon went past the far plane.
- **`CharacterBody3D` does not climb steps.** The cabin's floor slab and porch step are non-blocking.
- **Headless frame rate is not 60.** Tests waiting on physics must wait generously.
- **Chrome throttles the game in an unfocused tab**, eats the first click on a fresh canvas, and
  caches `index.pck` (serve with `Cache-Control: no-store`). In an unfocused tab Godot reports the
  mouse at (0,0), so click the canvas first.
- **Preview deployments are behind Vercel SSO**; verify on the production URL or locally.
- **Vercel's production branch can't be set through the public API**; re-run the workflow to promote.

## What not to do

- Don't add jump-scares, screen shake, glitch overlays, chromatic aberration.
- Don't use stock or generated **audio**. Honest silence is the rule there. (Models and animation
  may be stock or generated since 2026-09-24; placeholders stay honest until they are replaced.)
- Don't rewrite the bible's content; extend it, consistent with "The night".
- Don't switch renderer, engine version, or the deploy pipeline without asking.
- Don't invent a mechanic for an object the bible doesn't give one to. Decide it in the bible first.
