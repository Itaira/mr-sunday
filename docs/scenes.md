# Scenes

In play order. Status: **real** = matches the bible, **placeholder** = text stub that exercises the state rules.

| Scene | Path | Status | Notes |
|---|---|---|---|
| Menu | `scenes/menu/menu.tscn` | real, in the approved look | Paper ground (`assets/shaders/paper.gdshader`), system grotesque title with a pencil rule, pencil-drawn eyes, hand-drawn underline on hover (`scenes/ui/pencil.gd`), boat as a paper flat on a stick rowing at 12 fps. Corrupted: the sheet darkens and is taped; the weight line and options are typewriter; the Continue hint is the Guide's hand. Idle 60 s in corrupted state: boat rows in, eyes open smoothly. `L` toggles corruption in debug builds. |
| Prologue (the plane) | `scenes/prologue/prologue.tscn` | placeholder | Two choices that both close his eyes. Airline-blue flood, paper text, per the art direction. |
| Boat | `scenes/island/boat.tscn` | placeholder | Brown-paper ground for now. Bag choice that isn't one; `take("bag")`, plus `take("mirror")` in loop 2. Dev buttons to end the loop / return to menu. |
| Fork | `scenes/island/fork.tscn` | not built | |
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
- `SceneRouter` lids are cut paper: black sheets with a jagged scissor edge.
