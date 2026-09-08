# State and routing

## GameState (`scripts/autoload/game_state.gd`)

Two tiers of state, saved as JSON to `user://sunday.save` (the `saved_at` stamp is deliberately 11 years early).

| Tier | Fields | Cleared by |
|---|---|---|
| Run | `bag`, `hunger`, `flags`, `mirror_looks` | `reset_run()` — his eyes closing |
| Loop | `loops_completed`, `launches`, `marks`, `player_name`, `ledger` | never (only `wipe()`, dev only) |

Rules that scenes must follow:

- `take(id)` — he picked something up. No moral weight.
- `accept(id)` — he accepted an offer. Adds a permanent mark, resets hunger.
- `refuse()` — shortens the fuse (hunger +0.12). Never show hunger as a number. Use `fuse()` (0–3) to hide dialogue options, polite ones first.
- `earn(reward_id)` — the giver logs a debt in the ledger. A *later* scene checks `ledger` and puts the item in the bag itself.
- `is_corrupted()` — true once a loop has completed. Drives the corrupted menu.

## SceneRouter (`scripts/autoload/scene_router.gd`)

A CanvasLayer with two black lids. Every scene change is `blink_to(path, hold)`. The end of a loop is `reset_loop_to(path)`, which also calls `GameState.reset_run()`. Never call `change_scene_to_file` directly.
