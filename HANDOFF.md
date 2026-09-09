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
- `tools/smoke.sh` runs `tests/smoke.tscn` headless with a hard timeout (118 checks, expect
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

## Session 4 (2026-09-09): the art audit

`docs/art-audit.md` measures the build against the Fran Bow / Inscryption research — ten analysts,
two hostile verifiers per finding, 39 of 50 survived. Read its diagnosis and its two **hard calls**
before doing look work.

One warning it records: an early draft led with "mount `look.gdshader` on every scene." That was
**refuted** — `superpowers/plans/2026-09-09-lit-island.md:138` deliberately built the world station
"without the SubViewport/Screen", spec rule 7 makes the squint the only way the Heaven look reaches
the island, and Inscryption's half-res reconciles *finished* mismatched art, not greybox. Do not
re-propose it until hero models exist.

Done this session (items 1 and 2): `Palette.SNAP_SET` with the new paper ladder, ending the pink;
the typewriter as `default_font` with LibreFranklin demoted to a fallback; the gate's HEAVEN in
Schoolbell; the ash billboard scale. Smoke is now **118 checks, errors=0**.

Also done: §6, the plane and kitchen (see the audit). The plane is `kind = "living_night"` and its
median luma went 233 -> 35; the kitchen's hardcoded near-whites moved into a new house palette
block (`BONE`/`CLOTH`/`LINO`/`ENAMEL`). This settles the old open question about the plane's
brightness, which is struck from the list below.

Also done: §4's **spine**. `default_bus_layout.tres` (Master / Room / World / Tone / Guide / Score)
and a `Sound` autoload. World and Tone send through Room; **Guide sends straight to Master**, so
"the Guide's voice has no room tone" is now routing, not a note, and the squint's `Sound.muffle()`
closes the world down while he stays dry. Asserted in smoke.

**There are still no sound files, on purpose** — stock and generated assets are forbidden, and that
includes audio. Every `Sound` call no-ops on a null stream and is counted in `Sound.missing`; the
dev bar shows "N silent". `docs/art-audit.md` §4 lists the exact files to record, in order; the
room-tone beds are the highest-value ones.

Also done: **§3's machinery and first two beats**, and §13. The find worth knowing: `Flat` always
had `squint_drawing` + `set_squint()`, and `paper_station.gd` always called it on every flat — but
**no flat had ever set a squint drawing**, so Heaven's duality was wired to nothing.
`WorldStation` now has `squint_only` / `squint_hotspot()` / `squint_flat()`; the cabin's locked
door has the bedroom door behind it (reachable only while squinting) and Heaven's gate door carries
the first real `squint_drawing`. `SquintRect` moved to a `Post` CanvasLayer so the HUD posterizes
with the world. `tools/shots.sh <spot> debug=squint` holds the squint for a screenshot.

§3's remainder is **content, not code**: the boat's water as the kitchen floor, the photo wall as
photographs. And one design call was deliberately left to you — whether a squint-only thing should
be *required* to progress. That gates the game on a verb and is yours to decide.

Also done: **§5, the motion rate**. A `Step` autoload (`paper_t` 12/s, `world_t` 15/s, plus
`notch()` and `held()`). The render stays at full rate — 12fps free-look feels broken at the mouse
— and the *content* steps: the paper camera's roll and bob, the head turning in two-degree notches,
the flats holding their transform between frames, the guide as two real drawings held six frames
each (it was a +/-1.5px offset of the same figure), and the dog cutting between four stations
instead of drifting. Read `Step.paper_t`; gate redraws on `Step.paper_ticked`.

Also done: **tidy up** (the approved proposal §3, "cabin first"), and `GameState.chronicle`.
`tidy` on F, `WorldStation.tidy()`, the stove/bed/shelf, a `tidied` count that survives
`reset_run()`. Smoke asserts it changes the image and never the outcome.

**A warning, because the audit got this one wrong and a later session might repeat it:** do NOT
have the cabin clock earn `third_line`. `docs/state-and-routing.md` assigns that to floor 5's
lighthouse window, and **11:47 is the correct time** — the bible's floor-6 draft pile uses "the
clock at 11:48" as a flaw that marks a page as fabricated. Moving those hands would write a lie
into the world as a reward.

Also done: **§9, the assets pass**. `Prop.tree_parts()` branches on the slot name, so the four
variants are four silhouettes (spire / squat / dead snag / leaner) rather than four seeds; part
counts 5/3/3/4 are asserted so the wood cannot collapse back to one shape. New `Scatter`
(`scenes/world/scatter.gd`) puts 610 non-blocking things on the forest floor — stumps, logs, ferns,
stones — kept off the paths. Watch out: a variant's width belongs in its dims OR its tier
multiplier, never both; compounding them made 12 m canopies on 5 m trees.

The cover is deliberately dark (MOSS/BARK) and does not read in a wide night shot. That is the
palette being obeyed. If you want it visible across a clearing, that is a lighting decision.

Also done: **§12, §10, and the useful half of §8.**

- The permanent control strip is gone. `teach(verb, text)` on both station bases shows a verb once
  ever (recorded in the chronicle) and fades. Walk on arrival; **E and F are taught on the first
  hover over a thing they apply to**, so the verb appears on the object; squint at the fork.
- It uncovered a lie: three hints said "hold space to squint", but `squint` is bound to **mouse
  button 2 only** and space is `jump`, which PaperStation does not have. Heaven was naming a dead
  key. Smoke now asserts space is not bound to the squint, so nothing may claim it is.
- The photo wall is a strict 9x6 grid of bordered cards with a couple of millimetres of jitter.
  It is "the wall of her, the same photograph hundreds of times" — order is what makes it
  obsessive. Do NOT gate it on loop count; that is the Polaroid, a different feature.
- Heaven's ground is drawn on (`path.gd` + `footprints.gd`, both of which existed and had never
  been laid down). The camera was NOT moved: `paper_station.gd:98` says "the horizon two-thirds up,
  where a child puts it" — the framing is authored, and the fault was a blank floor, not a high
  horizon.

Also done: **§11**. The bible says the cabin "grows every time he lies to the Guide", across the
whole game — but `cabin_storeys` was set into `flags` (wiped by `reset_run()`) and read by
`drawings/cabin_front.gd`, which was never hung on anything. A three-link dead chain. `lies` and
`cabin_storeys` now live in `GameState.chronicle`; the gate hangs the cabin, so Heaven quotes the
island back at him, one storey taller per lie. `cabin_visits` deliberately stays run state — it is
not what the bible says accumulates.

Also done: **the Polaroid** (approved proposal §2). `complete_loop()` calls
`GameState.take_photograph()`, which records what he was TOLD — items, fuse, marks, lies, tidied —
into `chronicle["photos"]`. `island.gd:_paste_polaroids()` hangs one `Flat` per photograph on the
cabin wall over the wall of her, newest proudest, oldest deepest and most burned;
`drawings/polaroid.gd` draws the facts as marks, never numbers. He keeps twelve.

The hatch turned out to be a mechanic already. **The well and the bread were left alone on
purpose**: neither is specified as a mechanic in the bible or the proposals — the audit invented
that, and three of its recommendations have already contradicted the project's own design. If the
well should do something, decide it in the bible first.

Next, and both need YOU:
1. **The camera grammar.** Free-look on the island vs walk-to in Heaven. The cheap middle path is
   in the audit's §8: `approach()`, `look_to()`, fov 75 -> 55, delete jump, walk 3.2 -> 1.9.
2. **Whether `look.gdshader` ever comes to the island.** Recommendation: revisit after the first
   hero models land, not before — half-res reconciles finished art, not greybox.

Then: your models and the sound files (audit §4 lists them in value order, room-tone beds first),
and one tidy-up overlay drawing per object.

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
