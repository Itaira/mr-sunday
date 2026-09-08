# Scenes

In play order. Status: **built** = in the approved look and wired to the rules, **placeholder** = a
text stub that exercises the state rules, **not built**.

| Scene | Path | Status | Notes |
|---|---|---|---|
| Menu | `scenes/menu/menu.tscn` | built | Paper ground (`paper.gdshader`), system grotesque title with a pencil rule, pencil-drawn eyes, hand-drawn underline on hover (`scenes/ui/pencil.gd`), boat as a paper flat on a stick rowing at 12 fps. Corrupted: the sheet darkens and is taped; the weight line and options are typewriter; the Continue hint is the Guide's hand. Idle 60 s in corrupted state: boat rows in, eyes open smoothly. `L` toggles corruption in debug builds; `#boat` etc. in the URL jumps to a scene in web debug builds. |
| Prologue (the plane) | `scenes/prologue/prologue.tscn` | placeholder | Two choices that both close his eyes. Airline-blue flood, paper text. |
| Boat | `scenes/island/boat.tscn` | built | First island station (see below). Lines in `boat.json`: the opening subtitles, "You forgot your bag, sir.", three refusals (`refuse()` each), the take (`take("bag")`, plus `"mirror"` in loop 2), "She said you'd take it.", the aside to the player, "Sorry — I say things.", the turn toward the shore, blink to the fork. Squint: the sea is the kitchen floor. |
| Fork | `scenes/island/fork.tscn` | built | Mouse-look station. The path drawn on the ground, trees with bark on the inside, the sign (one arm says cabin, the other rubbed out), the cabin huge on the right, the dog on the left path with `peripheral = true`: it moves along the path only while the camera is not on it, with "[claws, off to the left]" the first time; look at it and it stops and fades. Both choices reach the cabin; flags `fork_left` / `fork_right` / `followed_dog`. |
| Cabin | `scenes/island/cabin.tscn` | placeholder | Brown paper, a line that reads the fork flags, the dev buttons (end loop / menu / boat / fork). Next to build. |
| Road | `scenes/island/road.tscn` | not built | The traveler, the bread, the Guide's bag question. |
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
- `scenes/island/drawings/crayon.gd` — base for drawings from description: wobbling strokes, hatch fills, cut edges, a hand-lettered label, wobbly circles. Drawings so far: `guide_back`, `cabin`, `moon`, `shore`, `bag`, `dog`, `tree`, `signpost`, `path`.
- `scenes/ui/guide_line.tscn` — one Guide line: a scanned drawing when it exists, the hand font with a "(placeholder)" mark until then.
- `scenes/ui/pencil.gd` — a hand-drawn line under a target control; `pencil_points()` is reusable for any pencil stroke.
- `SceneRouter` lids are cut paper: black sheets with a jagged scissor edge. `set_squint(0.5)` brings them to the halfway line without a scene change.
