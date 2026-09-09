# State and routing

## GameState (`scripts/autoload/game_state.gd`)

Two tiers of state, saved as JSON to `user://sunday.save` (the `saved_at` stamp is deliberately 11 years early).

| Tier | Fields | Cleared by |
|---|---|---|
| Run | `bag`, `hunger`, `flags`, `mirror_looks` | `reset_run()` — his eyes closing |
| Loop | `loops_completed`, `launches`, `marks`, `player_name`, `ledger`, `chronicle` | never (only `wipe()`, dev only) |

`chronicle` (added 2026-09-10) is what the loop remembers about him: `tally(key)` counts, `record(key,
value)` sets, `counted(key)` reads. It holds `tidied`, `lies`, `cabin_storeys` and the `taught_*`
verbs. Anything the bible says accumulates **across** loops belongs here, not in `flags` — the cabin
"grows every time he lies to the Guide", which is impossible if his eyes closing wipes the count.

Rules that scenes must follow:

- `take(id)` — he picked something up. No moral weight. The bag, the mirror in loop 2, the lamp (the first thing he's allowed to take, because nobody offered it). The sandwich on the cabin step is never takeable: it's somebody's.
- `accept(id)` — he accepted an offer. Adds a permanent mark, resets hunger. The bread (built, on the road).
- `refuse()` — shortens the fuse (hunger +0.12). Leaving the bag, refusing a dish.
- `squint()` — a little fuse (hunger +0.04). Every time the eyes half-close.
- `earn(reward_id)` — the giver logs a debt in the ledger. A *later* scene checks `ledger` and puts the item in the bag itself.
- `set_flag(name)` / `has_flag(name)` — scene-to-scene facts: `squinted`, `fork_left`, `fork_right`, `followed_dog`, `prologue_choice_*`, `gate_reached`; island places said once: `island_shore_said`, `island_fork_said`, `inside_said`, `road_said`; cabin: `cabin_visits` (int, counted each time the yard is entered from elsewhere; `yard_now` is the hysteresis), `cabin_inside_done` (the door was opened), `humming_stopped`, `hatch_closed`, `third_line_said`, `saw_bedroom_door` (reached only in the squint); road: `showed_mirror`, `road_dog_said`. **`lies` and `cabin_storeys` moved to the chronicle** — the bible says the cabin grows across the whole game, which run state cannot hold. `set_flag` takes any JSON value, so counts are ints, not bools.
- `ledger` entries read so far: `third_line` unlocks the old man's third line. **Nothing earns it yet, and floor 5's lighthouse window is the one that should** — do not reassign it to the cabin clock; see the refuted list in [art-audit.md](art-audit.md).
- `fuse()` — 0–3. Never show hunger as a number; hide dialogue options, polite ones first.
- `is_corrupted()` — true once a loop has completed. Drives the corrupted menu and the loop-2 variants.

The chronicle currently holds: `tidied` (the tidy-up count), `lies`, `cabin_storeys`, `taught_*`
(one per verb already shown), and `photos` — the Polaroid record, one small dictionary per loop
(`items`, `fuse`, `marks`, `lies`, `tidied`), written by `take_photograph()` from `complete_loop()`
and pasted on the cabin wall next loop. Twelve are kept.

## SceneRouter (`scripts/autoload/scene_router.gd`)

A CanvasLayer with two sheets of black paper, cut edges and all. Every scene change is
`blink_to(path, hold)`. The end of a loop is `reset_loop_to(path)`, which also calls
`GameState.reset_run()`. Never call `change_scene_to_file` directly.

`set_squint(amount)` brings the lids to a fraction (0.5 = the halfway line) without a scene change
and without the busy lock; `WorldStation` drives it from the `squint` input action (hold the right mouse button; space
jumps). Held past 1.6 s, the station calls `reset_loop_to(plane)`: closing his eyes is a real reset.

The squint also does two things beyond the lids, both added 2026-09-09 (see [the audit](art-audit.md)):
it calls `Sound.muffle()`, and it shows the station's `squint_only` layer — the things that are only
there when his eyes are half-closed.

## Sound (`scripts/autoload/sound.gd`)

Six buses in `default_bus_layout.tres`. The routing *is* the sound design:

| Bus | Sends to | For |
|---|---|---|
| `Master` | — | everything |
| `Room` | Master | the world's acoustic: reverb, and the lowpass the squint closes |
| `World` | **Room** | positional sound (`AudioStreamPlayer3D`) |
| `Tone` | **Room** | the room-tone bed, one per scene |
| `Guide` | **Master** | his voice — *never* Room |
| `Score` | Master | parked at -80 dB |

`Guide` bypassing `Room` is the bible's "the Guide's voice has no room tone" made a fact you cannot
accidentally break: he never picks up the reverb and never muffles under the squint, so when the
world closes down he stays dry and close. `tests/smoke.gd` asserts the whole topology.

API: `at(stream, node)` positional · `flat(stream, bus)` · `guide(stream)` · `bed(name, stream)`
· `muffle(0..1)` · `lying(bool)` opens the Score. **Every call is a no-op on a null stream** and is
counted in `Sound.missing`, which the dev bar shows as "N silent" — there are no sound files yet and
stock or generated ones are forbidden, so silence is a placeholder and is counted like one.
`docs/art-audit.md` §4 lists the files to record, in value order.

## Step (`scripts/autoload/step.gd`)

The game's own clock, so nothing animates on the monitor's schedule. `paper_t` advances in twelfths,
`world_t` in fifteenths; `paper_ticked` is true only on the frame the paper clock moved; `notch(v,
size)` quantises a value; `held(frames)` says which of N poses is showing.

The render deliberately stays at full rate — a free-look 3D game at 12 fps feels broken at the mouse
— and the **content** steps instead. Read `Step.paper_t` rather than accumulating your own delta,
and gate a redraw on `Step.paper_ticked`.
