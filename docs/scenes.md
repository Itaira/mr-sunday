# Scenes

In play order. Status: **real** = matches the bible, **placeholder** = text stub that exercises the state rules.

| Scene | Path | Status | Notes |
|---|---|---|---|
| Menu | `scenes/menu/menu.tscn` | real, in the approved look | Paper ground (`assets/shaders/paper.gdshader`), system grotesque title with a pencil rule, pencil-drawn eyes, hand-drawn underline on hover (`scenes/ui/pencil.gd`), boat as a paper flat on a stick rowing at 12 fps. Corrupted: the sheet darkens and is taped; the weight line and options are typewriter; the Continue hint is the Guide's hand. Idle 60 s in corrupted state: boat rows in, eyes open smoothly. `L` toggles corruption in debug builds. |
| Prologue (the plane) | `scenes/prologue/prologue.tscn` | placeholder | Two choices that both close his eyes. Airline-blue flood, paper text, per the art direction. |
| Boat | `scenes/island/boat.tscn` | real, first pass | The first island station: a 960×540 SubViewport rendered through `look.gdshader` (posterize darks, palette pull, grain); paper flats (`scenes/island/flat.gd`) standing in a 3D room with authored wrong perspective (camera pitched so the horizon sits two-thirds up, a slow roll, flats scaled by distance^`wrong_scale`, three paper bands for depth, reflections laid flat on the water, painted shadows). Drawings are code placeholders in `scenes/island/drawings/` (Guide from behind rowing at 12 fps, cabin, moon of a random size, shore with graves and lamps, the bag marked placeholder). Lines in `boat.json`: the opening subtitles, "You forgot your bag, sir.", three refusals, the take, "She said you'd take it.", the aside to the player, "Sorry — I say things.", the turn toward the shore. `take("bag")` (+`"mirror"` in loop 2), `refuse()` per Leave. Hold S to squint: lids to the halfway line, the sea becomes the kitchen floor; each squint costs fuse; held past 1.6 s the lids close fully and the run resets to the prologue. Ends with a camera move and a blink to the fork. |
| Fork | `scenes/island/fork.tscn` | placeholder | Brown paper, a line about the bag, and the dev buttons (end loop / menu / back to the boat). |
| Cabin | `scenes/island/cabin.tscn` | not built | |
| Road | `scenes/island/road.tscn` | not built | |
| Heaven floors 1–7 | `scenes/heaven/<floor>/` | not built | One folder per floor, one genre each. |
| Hospital / home | `scenes/hospital/` | not built | |

Every new scene must be added to the list in `tests/smoke.gd`.

## Shared look kit

- `scripts/autoload/palette.gd` — the only colours in Hell, by name. `Palette.nearest()` snaps runtime colours.
- `assets/theme/sunday.tres` — one Theme: Libre Franklin as the system voice (default), `Typewriter` and `Guide` type variations for Labels. No per-Label font overrides anywhere.
- `assets/fonts/` — Libre Franklin (OFL), Special Elite and Schoolbell (Apache 2.0), DejaVu Sans Mono as a glyph fallback for block characters. Licenses alongside.
- `assets/shaders/paper.gdshader` — paper ground with screen-fixed grain; `darken` turns it into the taped photograph of paper.
- `scenes/ui/pencil.gd` — a hand-drawn line under a target control; `pencil_points()` is reusable for any pencil stroke.
- `SceneRouter` lids are cut paper: black sheets with a jagged scissor edge. `set_squint(0.5)` brings them to the halfway line without a scene change.
- `assets/shaders/look.gdshader` (the screen), `flat.gdshader` (a cut-out in the room), `sheet.gdshader` (sea, shore, sky; `lino` for the squint).
- `scenes/island/flat.gd` — `Flat`: a quad whose picture is a `Crayon` drawing script rendered to a SubViewport; wrong-scale, bands, billboard, reflection, shadow, peripheral fade.
- `scenes/island/drawings/crayon.gd` — base for drawings from description: wobbling strokes, hatch fills, cut edges, a hand-lettered label.
- `scenes/ui/guide_line.tscn` — one Guide line: a scanned drawing when it exists, the hand font with a "(placeholder)" mark until then.
- Debug web builds: open `index.html#boat` (or `#fork`, `#prologue`) to land on a scene directly.
