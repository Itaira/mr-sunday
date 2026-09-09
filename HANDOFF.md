# HANDOFF — Mr Sunday

Written 2026-09-08 at the end of the first build session; rewritten 2026-09-09 at the end of the
third. You are picking up an indie psychological-horror game in Godot 4.7.2. The design is in
`site/index.html` (the story bible). The art direction changed on 2026-09-09: the island is a real,
lit, rendered 3D place; the paper scrapbook is Heaven. Read in this order: `README.md`,
`docs/main.md`, `docs/art-direction.md`, `docs/scenes.md`, `docs/models.md`, then the bible's
"How it looks" (`site/index.html#look`).

## State of the repo

- GitHub `Itaira/mr-sunday`, branch `main`. Every push runs `.github/workflows/deploy.yml`: Godot
  export to Web, then a force-push of `dist/` to the `deploy` branch. Vercel's production branch is
  `deploy`. Live: https://mr-sunday-eight.vercel.app/ (bible) and `/play/` (game).
- Godot 4.7.2 standard. **Forward+ on desktop, GL Compatibility on web** via
  `rendering/renderer/rendering_method.web`. Web export without threads. Don't change these.
- `tools/smoke.sh` runs `tests/smoke.tscn` headless with a hard timeout (108 checks, expect
  `errors=0`). Run it before every push. Add each new scene to its list.
- `tools/shots.sh all` renders a PNG per spot into `build/shots/`. Look at them before every push.

Local (Godot at `/Applications/Godot.app/Contents/MacOS/Godot`):

```
tools/smoke.sh                                             # expect errors=0
tools/shots.sh all                                         # or: tools/shots.sh island:inside "look=island:inside,40,-10"
godot --headless --path . --export-debug "Web" build/web/index.html
cd build/web && python3 -m http.server 8060                # open http://127.0.0.1:8060/index.html#shore
```

## What exists

| Beat | Status | Where |
|---|---|---|
| Menu | built: the shore at night behind the title, clean and corrupted | `scenes/menu/` |
| The plane | built, playable: board, the boarding pass, find 14A, E to sit, the belt, the passenger who vanishes unseen, the window or your eyes | `scenes/prologue/plane.*`, `prologue.json` |
| The kitchen dream | built: seated, look only; her back, the dog, the plates, the jacket; ash; wakes on the boat | `scenes/prologue/kitchen.*` |
| Boat | built: seated on real water, the lantern, the island ahead, the bag choice | `scenes/island/boat.*` |
| The island | built: terrain, ~480 trees, the moon, lights per zone from JSON, the cabin with furniture, all the story beats of session 2 | `scenes/island/island.*`, `island.json` |
| Heaven's gate | built: the first paper scene; the loop ends here | `scenes/heaven/gate.*`, `heaven.json` |
| Heaven floors, hospital, home | not built | |

The shared kit:

- `scenes/world/` — `WorldStation` (the base: environment, player, HUD, hotspots by ray, zones, squint, dev bar), `Player` (free look, WASD, jump, `sit()`), `Prop` (model slots), `Shells` (box-built placeholders), `Terrain`, `Forest`, `Water`, `Moon`, `Lamp`.
- `scripts/autoload/look.gd` — renderer capabilities; `Look.environment("island" | "living" | "paper")`.
- `scripts/autoload/palette.gd` — the night set, the paper set, `RED` reserved.
- `scenes/heaven/paper/` — the 2026-09-08 paper kit, moved whole, for Heaven.
- `assets/models/` — empty. Drop glTF files named for slots here (`docs/models.md`).

## The rules that are load-bearing

- Scene changes only via `SceneRouter.blink_to()` / `reset_loop_to()`.
- Controls: click grabs the mouse; full look; WASD; **space jumps**; **E reaches**; **right mouse held squints**; Esc frees. Seated scenes only turn the head (`player.sit(seat, yaw_limit)`).
- `GameState.take / accept / refuse / squint / earn` as before. Hunger is never a number: **the moon's grin is the fuse.**
- Lights have story reasons. Cold blue and sick green for what should not be there; tallow for the window, the lamp, the fire. The moon is the only sky light. Fog is a material.
- Every thing is a `Prop` slot. Placeholders keep `resource_name = "placeholder"`; figures are dark capsules, never a face.
- Hotspot labels are stable: `the door`, `the lamp`, `the old man`, `the locked door`, `the bread`, `the hatch`, `the sandwich`, `the clock`, `the sign`, `the fire`, `the traveler`, `the photograph`, `the photographs`, `the well`, `the stove`, `the bed`, `the shelf`, `the bag`; on the plane `14A · yours`, `<seat> · not yours`, `the passenger`; in the kitchen `her`, `the dog`, `your plate`, `her plate`, `the jacket`.
- `teleport()` snaps to the ground and re-evaluates zones at once (a race here once counted cabin visits four times).
- Still forbidden: jump-scares, screen shake, glitch overlays, chromatic aberration, stock or generated assets, colours outside the palette, red on anything but his hands.

## What to build next, in order

1. **Models.** The user models in Blender. Start with `tree_a`…`tree_d` (the whole wood changes at once), `cabin`, `seat`, `boat`, then the furniture. The dev bar counts what is left. `docs/models.md` has the checklist.
2. **Look pass with real models.** Fog density (`look.gd`), moonlight energy (`moon.gd`), per-zone lights (`island.json`). Judge with `tools/shots.sh all`.
3. **Hospital → home → loop end**, on the world station with `kind = "living"`, so loop 1 closes properly. Heaven's gate currently ends the loop; keep that hand-off (`gate.gd`) and put the floors before it.
4. **The Polaroid** (approved): at loop end the Guide "takes a photograph". Store a small dictionary per loop and paste a drawn photo on the cabin's photo wall next loop (`_furnish()` in `island.gd`, the `photo_wall` slot).
5. **Tidy up** (approved): a free verb on domestic objects. The hotspot system is the hook.
6. **The Puppet scene** and floor 3, on the paper kit.
7. **The third line.** `ledger.third_line` unlocks the old man's "It's in the bag." Nothing earns it yet.
8. **Sound.** Nothing exists. The bible's rules: no music while he's calm, music only when he's lying; the Guide's voice has no room tone.

## Open questions (ask, don't decide)

- Her tune. Needs composing; it carries five puzzles.
- Whether the plane should be dimmer ("the cabin lights are low" in the bible; it is bright now).
- Whether the island's ground should be darker still. It is tuned pale enough to read the paths.
- Hebrew version of the bible page.
- Whether the nurse decoy is too loud.

## Gotchas learned the hard way

- **`--script` runs skip autoloads.** Tools that need `Look`/`GameState` must run as a scene (`godot --path . res://tools/shots.tscn`).
- **A new `class_name` needs `--import` before headless runs see it.** `tools/smoke.sh` imports first.
- **A parse error makes the smoke test hang** (the script never quits). The runner has a hard timeout and prints the parse error.
- **Terrain triangles wound backwards are invisible** (back-face culled) and you see the water through them as glossy streaks. Check winding with a screenshot, not by reasoning.
- **A billboard shader must not apply the model translation twice**; the moon ended up past the far plane.
- **Godot's `CharacterBody3D` does not climb steps.** The cabin's floor slab and porch step are non-blocking; he walks on the flat terrain under them.
- **Headless frame rate is not 60.** Tests that wait for physics (jumps, falls) must wait generously.
- **Chrome throttles the game in an unfocused tab**; the first click on a fresh canvas is often eaten; Chrome caches `index.pck` (serve with `Cache-Control: no-store`).
- **In an unfocused tab Godot reports the mouse at (0,0)**, so mouse-look drifts; click the canvas first.
- **Preview deployments are behind Vercel SSO**; verify on the production URL or locally.
- **Vercel's production branch can't be set through the public API**; re-run the workflow to promote.

## What not to do

- Don't add jump-scares, screen shake, glitch overlays, chromatic aberration.
- Don't rewrite the bible's content; extend it, and keep new lore consistent with "The night".
- Don't switch renderer, engine version, or the deploy pipeline without asking.
- Don't use stock or generated models or images as placeholders. Boxes with a `placeholder` material are the rule.
