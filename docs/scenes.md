# Scenes

In play order. Status: **real** = matches the bible, **placeholder** = text stub that exercises the state rules.

| Scene | Path | Status | Notes |
|---|---|---|---|
| Menu | `scenes/menu/menu.tscn` | real | Clean vs corrupted from `GameState.is_corrupted()`. Idle 60 s in corrupted state: boat rows in, eyes open. `L` toggles corruption in debug builds. |
| Prologue (the plane) | `scenes/prologue/prologue.tscn` | placeholder | Two choices that both close his eyes. |
| Boat | `scenes/island/boat.tscn` | placeholder | Bag choice that isn't one; `take("bag")`, plus `take("mirror")` in loop 2. Dev buttons to end the loop / return to menu. |
| Fork | `scenes/island/fork.tscn` | not built | |
| Cabin | `scenes/island/cabin.tscn` | not built | |
| Road | `scenes/island/road.tscn` | not built | |
| Heaven floors 1–7 | `scenes/heaven/<floor>/` | not built | One folder per floor, one genre each. |
| Hospital / home | `scenes/hospital/` | not built | |

Every new scene must be added to the list in `tests/smoke.gd`.
