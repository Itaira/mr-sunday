# Scenes

In play order. Status: **built** = playable in the current look and wired to the rules,
**not built**.

| Scene | Path | Status | Notes |
|---|---|---|---|
| Menu | `scenes/menu/menu.tscn` | built | The shore at night rendered live behind the title (`menu.gd` extends `WorldStation`). The camera drifts along the sand; the moon grins over the water; the boat waits out on it with its lantern; the cabin window is lit up the hill. Buttons and the pencil underline as before. Corrupted: the lantern is out, the moon's grin is full, the weight line, the options say what they say, the Continue hint is the Guide's hand. Idle 60 s in the corrupted state: the boat rows in over a minute, the grin opens over six seconds. `L` toggles corruption in debug builds; `#plane #kitchen #boat #island #heaven` and the island spots in the URL jump straight there in web debug builds. |
| The plane | `scenes/prologue/plane.tscn` | built | A night cabin (`kind = "living_night"`). He boards at the door with the boarding pass in the corner of the screen (14A, window). Rows 10–21 of airline-blue seats, each a hotspot: wrong seats read `not yours`, his reads `yours`; E sits him and the belt does itself. The passenger in 14B is asleep with his eyes open; look away and back and the seat is empty, belted. Then the choice: the window or your eyes. Both close his eyes and go to the kitchen. Lines in `prologue.json`. |
| The kitchen | `scenes/prologue/kitchen.tscn` | built | The dream, in warm 1970s ochre. Seated at the table, look only. Her back at the counter, humming (she sways, never turns). The dog under the table. His plate empty, hers with bread. A jacket on the other chair, not his size. Three things looked at, or fourteen seconds, and the ash starts and he wakes on the boat. |
| Boat | `scenes/island/boat.tscn` | built | Seated on the thwart of a real boat on real water, rocking. The Guide at the oars, back to him. The lantern at the bow, cold. The island a black wood ahead with one warm window; the moon over it with its streak on the water. `boat.json`: the opening, "You forgot your bag, sir.", three refusals (`refuse()` each), the take (`take("bag")`, plus `"mirror"` in loop 2), "She said you'd take it.", the aside, "Sorry — I say things.", the boat turns and blinks to the shore. |
| The island | `scenes/island/island.tscn` | built | One continuous place (`island.gd`, lines and lights in `island.json`). Terrain 180 × 248 m with the paths pressed flat and a shore sloping into the water; about 480 trees in four distinct silhouettes (220 on web) over ~610 pieces of non-blocking ground cover; the moon and its shadows; ash falling. The shore with the boat behind him; the fork with the sign, the dead trees, the dog that leads only unseen; the wood on the left with a green light off the path; the cabin as a real log building with a glowing window, a hinged door, a porch step, the ring of the yard, hats on posts, the photograph never in the same place twice, the sandwich on the step the first time only, the well behind it lit sick green from below; inside, the stove, bed, table and chairs, shelf, the lamp on the table (take it and the room and the window go dark), the clock, the wall of her, the old man who turns unseen, the locked door and the humming (**squint and the bedroom door is behind it**), the wall of her as a strict grid with each loop's Polaroid pasted over it, the hatch with green light through the boards; the road with the fire, the traveler, the bread offer, the footprints; the Guide beside him after the bread with the bag question and "Fine"; the gate marked HEAVEN with the black castle beyond, which blinks into Heaven's gate. Places are `zone()`s. Nothing is a navigation button. Spawn spots: `shore fork wood yard inside road gate`. |
| Heaven's gate | `scenes/heaven/gate.tscn` | built | The first paper scene, on the paper kit (`PaperStation`): the crayon moon with the same grin, the castle, the Guide, a drawn path and footprints on the ground, the cabin redrawn one storey taller per lie, and a door with a second drawing behind it in the squint. Twelve frames a second, for real (`Step`). Then `complete_loop()` and the real reset to the menu. Proof of the shift; Heaven itself is not built. |
| Heaven floors 1–7 | `scenes/heaven/<floor>/` | not built | One folder per floor, one genre each, on the paper kit. |
| Hospital / home | `scenes/hospital/` | not built | The world station with the `"living"` environment. |

Every new scene must be added to the list in `tests/smoke.gd`.

## The world station (`scenes/world/`)

`world_station.tscn` + `world_station.gd` is the base of every rendered scene. A scene is an
inherited scene with a script that extends `WorldStation` and overrides:

- `_build_world()` — set `kind` (`"island"`, `"living"`, `"paper"`), build the world under `world`,
  `load_lines(path)`, set `spawn_spots` and `hint.text`.
- `_opening()` — the beat: `take_spawn()`, `teleport(pos, yaw)`, `await wait(s)`, `say()`,
  `guide_line.say()`, `say_aside()`, `offer(a, b)` / `offer_list(labels)`, `_line(text, s)`, `_lines(list, each)`.
- `_choose(index)` — the answer picked.
- `_on_squint(on)` — what the station says when the eyes half-close.

What the base provides:

- **The player** (`player.gd`): a `CharacterBody3D` with the camera at eye height. Click grabs
  the mouse; the mouse turns him fully and pitches ±85°; WASD walks; space jumps; E or a click
  reaches; Esc frees the mouse. `sit(seat, yaw_limit)` puts him in a seat (no walking, the head
  turns so far); `stand()`. `can_move` and `allow_capture` hold him still for cutscenes and menus.
- **The environment** from `Look.environment(kind)`: sky, fog, glow, tonemap; SSAO and volumetric
  fog on Forward+ only.
- **Lights**: `light(at, colour, energy, radius, flicker, shadows)` makes a `Lamp` (an `OmniLight3D`
  with a flicker and a visible bulb). The island reads its lights per zone from `island.json`.
- **Teaching a verb** (2026-09-10): `teach(verb, text)` shows a line once per save — recorded in
  `GameState.chronicle`, so a loop does not re-teach him to walk — then fades. There is no permanent
  control strip; `E` and `F` are taught on the first hover over a thing they apply to, which is
  Little Misfortune's eye-over-the-object rather than a HUD. Never name a key that is not bound to
  the action you are naming: `tests/smoke.gd` asserts it.
- **The second layer** (2026-09-09): `squint_flat(drawing, at, height, size, yaw)` hangs a drawing
  from the paper kit in the 3D world, and `squint_hotspot(node, label, on_click)` registers a thing
  that starts invisible and unreachable. Both join `squint_only`, which `_process_squint` shows and
  hides with the lids, so they exist **only** while his eyes are half-closed. This is the bible's
  "some hotspots exist only in the squint", and the reason the squint is not merely a filter: the
  cabin's locked door has the bedroom door behind it. `tools/shots.sh <spot> debug=squint` holds
  the squint for a screenshot so the layer can be judged by eye.
- **Hotspots**: `hotspot(node, label, callable, reach)`. A ray from the camera on the interact
  layer picks the thing under the crosshair; its label shows in the system voice; E or a click
  fires it. `remove_hotspot(label)`, `hotspot_names()`, `poke(label)` (tests and dev).
- **Places**: `zone(name, centre, radius, on_enter)` or a rect; the smallest containing zone is
  `zone_now`; entering fires the callable once and switches the ambient list. `teleport()`
  re-evaluates zones at once. `ground_at(pos)` finds the ground with a ray.
- **The squint**: hold the right mouse button. `GameState.squint()`, the lids to the halfway line,
  and `assets/shaders/squint_paper.gdshader` over the screen. Held past 1.6 s: a real reset to the plane.
- **Ambient** lines per zone from JSON, every 22–40 s while nothing else is on screen, never twice.
- A debug dev bar: every scene and spot, `heaven`, `end loop`, and the count of placeholder slots.

## The pieces

- `prop.gd` — `Prop.make(name, placeholder, size, colour, blocks)`: a model slot. See [models.md](models.md).
- `shells.gd` — placeholder bodies from boxes for the bigger slots: the boat, seated figures; `box_on()` and `glow()` for any scene.
- `terrain.gd`, `forest.gd`, `water.gd`, `moon.gd`, `lamp.gd` — the island's ingredients, all `make()`-able from any scene.
- `scripts/autoload/look.gd` — renderer capabilities and the environment builder.

## The paper kit (`scenes/heaven/paper/`)

The 2026-09-08 station, moved whole: `station.tscn` + `paper_station.gd` (`PaperStation`),
`flat.gd` (`Flat`), `drawings/` (`Crayon` and every drawing), with the paper shaders in
`assets/shaders/` (`paper`, `look`, `flat`, `sheet`). Its API is unchanged (`make_sea`, `make_sky`,
`flat(...)`, `hotspot`, `zone`, `roam`, painted `light()`); see the git history before
2026-09-09 for the full description. Heaven's scenes extend it.

## Shared UI

- `assets/theme/sunday.tres` — one Theme: Libre Franklin (system), `Typewriter` and `Guide` variations.
- `scenes/ui/guide_line.tscn` — one Guide line: a scanned drawing when it exists, the hand font marked placeholder until then.
- `scenes/ui/pencil.gd` — a hand-drawn line under a control.
- `SceneRouter` lids are cut paper; `set_squint(0.5)` brings them halfway.
