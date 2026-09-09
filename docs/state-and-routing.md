# State and routing

## GameState (`scripts/autoload/game_state.gd`)

Two tiers of state, saved as JSON to `user://sunday.save` (the `saved_at` stamp is deliberately 11 years early).

| Tier | Fields | Cleared by |
|---|---|---|
| Run | `bag`, `hunger`, `flags`, `mirror_looks` | `reset_run()` — his eyes closing |
| Loop | `loops_completed`, `launches`, `marks`, `player_name`, `ledger` | never (only `wipe()`, dev only) |

Rules that scenes must follow:

- `take(id)` — he picked something up. No moral weight. The bag, the mirror in loop 2, the lamp (the first thing he's allowed to take, because nobody offered it). The sandwich on the cabin step is never takeable: it's somebody's.
- `accept(id)` — he accepted an offer. Adds a permanent mark, resets hunger. The bread (built, on the road).
- `refuse()` — shortens the fuse (hunger +0.12). Leaving the bag, refusing a dish.
- `squint()` — a little fuse (hunger +0.04). Every time the eyes half-close.
- `earn(reward_id)` — the giver logs a debt in the ledger. A *later* scene checks `ledger` and puts the item in the bag itself.
- `set_flag(name)` / `has_flag(name)` — scene-to-scene facts: `squinted`, `fork_left`, `fork_right`, `followed_dog`, `prologue_choice_*`, `gate_reached`; island places said once: `island_shore_said`, `island_fork_said`, `inside_said`, `road_said`; cabin: `cabin_visits` (int, counted each time the yard is entered from elsewhere; `yard_now` is the hysteresis), `cabin_inside_done` (the door was opened), `humming_stopped`, `hatch_closed`, `third_line_said`, `cabin_storeys` (1–3, the cabin grows); road: `lies` (int, "Nothing" with things in the bag), `showed_mirror`, `road_dog_said`. `set_flag` takes any JSON value, so counts are ints, not bools.
- `ledger` entries read so far: `third_line` unlocks the old man's third line (nothing earns it yet; floor 5's lighthouse window will).
- `fuse()` — 0–3. Never show hunger as a number; hide dialogue options, polite ones first.
- `is_corrupted()` — true once a loop has completed. Drives the corrupted menu and the loop-2 variants.

Planned (approved in the bible, not built): a per-loop record for the Polaroid, and a tidy-up counter.

## SceneRouter (`scripts/autoload/scene_router.gd`)

A CanvasLayer with two sheets of black paper, cut edges and all. Every scene change is
`blink_to(path, hold)`. The end of a loop is `reset_loop_to(path)`, which also calls
`GameState.reset_run()`. Never call `change_scene_to_file` directly.

`set_squint(amount)` brings the lids to a fraction (0.5 = the halfway line) without a scene change
and without the busy lock; `WorldStation` drives it from the `squint` input action (hold the right mouse button; space
jumps). Held past 1.6 s, the station calls `reset_loop_to(plane)`: closing his eyes is a real reset.
