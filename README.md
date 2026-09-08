# Mr Sunday

a game about a man who keeps opening his eyes.

The story bible lives at `site/index.html` and is published at the root of the site.
The game is Godot 4.7 and is published under `/play/`.

## Run it locally

1. Install [Godot 4.7.2](https://godotengine.org/download) (standard build, not .NET).
2. Open Godot → Import → pick `project.godot` in this folder.
3. Press F5. The menu is the main scene.

Dev shortcuts (debug builds only):

- On the menu, press **L** to toggle the corrupted state without playing a loop.
- In a web debug build, open `index.html#boat`, `#island` or `#prologue` to land on a scene, or `#shore`, `#fork`, `#yard`, `#inside`, `#road`, `#gate` to land on a spot on the island.
- The island shows a typewriter dev bar top-left with the same spots and `end loop`, which completes the loop and resets to the menu the real way — eyes close, run state wiped, menu corrupted.
- Click things: anything he can reach names itself under the cursor.
- On the island: click once to take the mouse, then look with it, walk with **WASD** (arrows turn), click what the crosshair rests on, **Esc** frees the mouse, hold **space** to squint.
- Save lives at `user://sunday.save` (on Linux: `~/.local/share/godot/app_userdata/Mr Sunday/`). Delete it to start clean, or call `GameState.wipe()` from a script.

## Test the web build locally

Editor → Project → Export → **Web** → Export Project → `build/web/index.html`, then:

    cd build/web && python3 -m http.server 8060

and open http://localhost:8060. The preset exports **without threads**, so no special headers are needed locally. (You can also use the editor's "Run in browser" button — the rocket icon — which does the same with a temporary server.)

## Pipeline

    push to main
      → GitHub Actions: download Godot 4.7.2 + templates, export Web
      → assemble dist/: site/*.html at root, game under play/
      → force-push dist/ to the `deploy` branch
      → Vercel deploys `deploy` (production branch)

One-time setup on Vercel, project settings → Git:

- **Production Branch:** `deploy`
- The root `vercel.json` on `main` turns off deployments from `main`, so only the built branch ships.

The first run of the action creates the `deploy` branch. If Vercel complains the branch doesn't exist, run the action once (Actions tab → Export web and deploy → Run workflow), then set the production branch.

## Layout

    project.godot          Godot project (GL Compatibility renderer — required for web)
    export_presets.cfg     the Web preset
    HANDOFF.md             where things stand and what to build next
    docs/                  living documentation; start at docs/main.md
    scripts/autoload/
      palette.gd           the only colours in Hell, by name
      game_state.gd        everything that survives a scene change; save file that's dated too early
      scene_router.gd      every scene change is his eyes closing — use SceneRouter.blink_to()
    assets/
      fonts/               Libre Franklin (system), Special Elite (typewriter), Schoolbell (the Guide's hand)
      theme/sunday.tres    the one Theme
      shaders/             paper, look (the screen), flat (a cut-out), sheet (sea/sky)
    scenes/
      menu/                the main menu. clean first; corrupted after loop 1
      prologue/            the plane (placeholder)
      island/              station.tscn + island_station.gd (the room), boat, fork (built), cabin (placeholder)
        drawings/          Crayon drawings: code placeholders for scanned art, one per flat
      ui/                  guide_line, pencil
      heaven/              floors 1–7, one folder each, one genre each
      hospital/            waking up, the walk home
    site/                  the story bible + vercel.json for the deploy branch
    tests/smoke.tscn       headless smoke test: godot --headless --path . res://tests/smoke.tscn
    .github/workflows/     the export + deploy action

## Rules for code

- Scene changes go through `SceneRouter.blink_to()` or `SceneRouter.reset_loop_to()`. Never `change_scene_to_file` directly.
- Things he takes: `GameState.take(id)`. Things he *accepts* from someone: `GameState.accept(id)` — that binds him. Things he refuses: `GameState.refuse()`.
- Rewards are never handed over. The giving scene calls `GameState.earn(id)`; the receiving scene checks `GameState.ledger` and puts it in the bag itself, a floor later.
- Island scenes are stations: inherit `scenes/island/station.tscn`, extend `IslandStation`, put the lines in a JSON next to the scene.
- Colours come from `Palette`, fonts from the Theme. Every drawing is a slot for a scan; placeholders stay marked.
- Nothing jump-scares. See `docs/art-direction.md` for the checklist.
