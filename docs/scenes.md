# Scenes

In play order. Status: **built** = in the approved look and wired to the rules, **placeholder** = a
text stub that exercises the state rules, **not built**.

| Scene | Path | Status | Notes |
|---|---|---|---|
| Menu | `scenes/menu/menu.tscn` | built | Paper ground (`paper.gdshader`), system grotesque title with a pencil rule, pencil-drawn eyes, hand-drawn underline on hover (`scenes/ui/pencil.gd`), boat as a paper flat on a stick rowing at 12 fps. Corrupted: the sheet darkens and is taped; the weight line and options are typewriter; the Continue hint is the Guide's hand. Idle 60 s in corrupted state: boat rows in, eyes open smoothly. `L` toggles corruption in debug builds; `#boat` etc. in the URL jumps to a scene in web debug builds. |
| Prologue (the plane) | `scenes/prologue/prologue.tscn` | placeholder | Two choices that both close his eyes. Airline-blue flood, paper text. |
| Boat | `scenes/island/boat.tscn` | built | First island station (see below). Lines in `boat.json`: the opening subtitles, "You forgot your bag, sir.", three refusals (`refuse()` each), the take (`take("bag")`, plus `"mirror"` in loop 2), "She said you'd take it.", the aside to the player, "Sorry — I say things.", the turn toward the shore, blink to the fork. Squint: the sea is the kitchen floor. |
| The island | `scenes/island/island.tscn` | built | One continuous first-person space (`island.gd`, lines in `island.json`, one section per place). The shore with the Guide still in the boat behind you; the fork with the sign, the wood on the left where the dog leads only when unseen; the cabin as a real box you walk into through its door (the door opens when reached for, hinged on the left; walls block, the doorway doesn't); the yard with the ring wider per visit, the photograph never in the same place twice, the sandwich on the step the first time only, one more nailed hat per visit; inside, the old man (two lines, the mouth line once, a third from the ledger, turns toward the door while unseen), the locked door and the humming, the lamp (`take`, and the room and the window go dark), the hatch, the wall of her; the road with the fire, the traveler, the bread offer, the footprints, the dog far off; the Guide beside you after the bread with the bag question and "Fine"; the gate marked HEAVEN, which ends the loop the real way until Heaven exists. Places are `zone()`s: walking in fires the beat once. Nothing is a navigation button. Dev spawn points: `#shore #fork #yard #inside #road #gate` (via `island.gd`'s static `spawn`). |
| Heaven floors 1–7 | `scenes/heaven/<floor>/` | not built | One folder per floor, one genre each, per-floor animation style in the bible. |
| Hospital / home | `scenes/hospital/` | not built | The same station system with the settings turned right. |

Every new scene must be added to the list in `tests/smoke.gd`.

## The island station system

`scenes/island/station.tscn` + `island_station.gd` is the room every island scene stands in. A scene
is an inherited scene (`[node name="X" instance=ExtResource("station")]`) with a script that extends
`IslandStation` and overrides:

- `_build_world()` — `make_sea(colour)`, `make_sky(colour)` (also sets the room's background so there is no void at the edge of the lens), `flat(drawing, position, height, pixel_size, wrong_scale, billboard, reflect, shadow, animated)`.
- `_opening()` — the beat, written with `await wait(s)`, `say()`, `guide_line.say()`, `say_aside()`, `offer(a, b)`.
- `_choose(index)` — 0 for the left button, 1 for the right.
- `_on_squint(on)` — what the station says when the eyes half-close; the sheets already switch to linoleum and flats to their `squint_drawing`.
- `make_room(floor_colour, wall_colour)` — indoors: a floor sheet and four hung wall sheets, the squint turns the floor to linoleum. Set `ash = false` in `_build_world()` indoors.
- `hotspot(flat, "the lamp", callable)` — a thing he can reach for. The base projects each flat's quad to the window every frame, the smallest rect under the mouse wins, its label follows the cursor (`UI/Cursor`) and a left click calls the callable. `remove_hotspot(label)` hides the flat and disables it; `hotspot_names()` lists what's live; `poke(label)` fires one by name (tests and dev use it).
- `offer(a, b = "")` — two answers or one; `offer_list(labels)` — any number, buttons made as needed; `_choose(i)` gets the index.
- A debug-only dev bar (top-left, typewriter) on every station: menu, boat, fork, cabin, inside, road, end loop.
- **Places** (`zone(name, centre, radius, on_enter)` or a rect): the smallest zone containing him is `zone_now`; entering one fires its callable and switches the ambient list (`ambient_by_zone`). `teleport(pos, yaw)` for spawns and tests.
- **Walls** (`wall(a, b, height, colour)`) are hung sheets that also block; `block(a, b)` and `pillar(centre, r)` block without drawing; `floor_sheet()` and `ceiling()` for rooms. `_resolve_blockers()` keeps him on the side he came from, so a doorway gap in a wall is a doorway.
- **Free roam** (`roam = true`, `roam_bounds` in x/z): first person. The first click grabs the mouse (`grab_mouse`), moving it turns him (yaw, a little pitch), W/S walk, A/D strafe, the arrows turn, Esc frees the mouse, and choices free it too. A crosshair at the centre picks hotspots while the mouse is grabbed (a ring when something is reachable); clicking one further than its `reach` walks him there first. The squint is **space**. The boat stays seated. Bounds are the whole yard / wood / road, not a fence around the beats.
- **Night** (`night` 0..1): the flat shader darkens with distance toward ink instead of lifting toward paper. `light(at, pool_radius)` registers a painted light: flats within 3.2 m stay bright, within 7 m half, beyond that dim, in steps, and a tallow pool (`light_pool.gd`) lies on the ground under it. No `Light3D`, still. The window outside and the lamp inside are the cabin's lights; the fire is the road's. Take the lamp and the room dims.
- **Ambient** (`"ambient": [...]` in a scene's JSON): a line every 22–40 s while nothing else is on screen, never the same one twice. The bible's random table, in the island's voice.
- Upright flats scale from their feet (`pivot_bottom`, converted on the first frame; positions are still given by the centre, so `island.gd` has `_stand()` for things placed by their feet; `scale_min`/`scale_max` keep the wrongness from becoming a dollhouse; `hinge_left` pivots on the edge for a door), so walking toward a wrong-scaled cabin shrinks it without lifting it off the ground. Laid-flat drawings set `pivot_bottom = false`.

The base provides the 960×540 SubViewport shown through `look.gdshader`, the camera (horizon two-thirds
up, a slow roll), mouse-look when `look_enabled`, `looking_at(pos)` in degrees, the squint (fuse cost,
1.6 s hold = a real reset to the prologue), and falling ash.

`Flat` (`scenes/island/flat.gd`): a quad whose picture is a `Crayon` drawing script rendered into a
SubViewport (animated drawings step themselves at their own frame rate). Scale follows
`distance^wrong_scale` (0 = correct; 0.5 near things too small; 1.3 the cabin huge from far). Three
paper bands for depth, billboard, a reflection laid flat on the water, a painted shadow, and a
`peripheral` mode that fades the flat as the camera turns toward it.

## Shared look kit

- `scripts/autoload/palette.gd` — the only colours in Hell, by name. `Palette.nearest()` snaps runtime colours.
- `assets/theme/sunday.tres` — one Theme: Libre Franklin as the system voice (default), `Typewriter` and `Guide` type variations for Labels. No per-Label font overrides anywhere.
- `assets/fonts/` — Libre Franklin (OFL), Special Elite and Schoolbell (Apache 2.0), DejaVu Sans Mono as a glyph fallback for block characters. Licenses alongside.
- `assets/shaders/paper.gdshader` — 2D paper ground with screen-fixed grain; `darken` turns it into the taped photograph of paper.
- `assets/shaders/look.gdshader` (the screen), `flat.gdshader` (a cut-out in the room), `sheet.gdshader` (sea, shore, sky; `lino` for the squint).
- `scenes/island/drawings/crayon.gd` — base for drawings from description: wobbling strokes, hatch fills, cut edges, a hand-lettered label, wobbly circles. Drawings so far: `guide_back`, `guide_stand`, `cabin` (far), `cabin_front`, `door`, `ph_bedroom_door` (a placeholder photograph, squint only), `moon`, `shore`, `bag`, `dog`, `tree`, `signpost`, `path`, `ring`, `talismans`, `hat_nailed`, `photo_burned`, `clock`, `sandwich`, `old_man`, `lamp`, `hatch` (`open`), `photo_wall`, `fire`, `traveler`, `bread`, `footprints`, `castle`. A drawing can carry state (`flat.canvas().set("open", false)`; `flat.redraw()`).
- `scenes/ui/guide_line.tscn` — one Guide line: a scanned drawing when it exists, the hand font with a "(placeholder)" mark until then.
- `scenes/ui/pencil.gd` — a hand-drawn line under a target control; `pencil_points()` is reusable for any pencil stroke.
- `SceneRouter` lids are cut paper: black sheets with a jagged scissor edge. `set_squint(0.5)` brings them to the halfway line without a scene change.
