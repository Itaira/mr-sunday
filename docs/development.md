# Development notes

Moved here from the old README on 2026-12-17, unchanged. The project overview is in [../README.md](../README.md).

The story bible lives at `site/index.html` and is published at the root of the site.
The game is Godot 4.7 and is published under `/play/`.

## Run it locally

1. Install [Godot 4.7.2](https://godotengine.org/download) (standard build, not .NET).
2. Open Godot → Import → pick `project.godot` in this folder.
3. Press F5. The menu is the main scene.

Dev shortcuts (debug builds only):

- On the menu, press **L** to toggle the corrupted state without playing a loop.
- In a web debug build, open `index.html#plane`, `#kitchen`, `#boat`, `#island` or `#heaven` to land on a scene, or `#shore`, `#fork`, `#wood`, `#yard`, `#inside`, `#road`, `#gate` to land on a spot on the island.
- Every scene shows a typewriter dev bar top-left with the same scenes and spots, `heaven`, `end loop` (completes the loop and resets to the menu the real way), how many slots still wear a placeholder, and how many sounds were asked for and were silent.
- Controls: click once to take the mouse, then look with it (full turn, look up and down), walk with **WASD** (arrows too), **space** jumps, **E** or a click reaches for what the crosshair names, **F** tidies a domestic thing, hold the **right mouse button** to squint, **Esc** frees the mouse. Seated scenes (the plane once seated, the kitchen, the boat) only turn the head.
- There is no permanent control strip: a verb is shown once, where it is first needed, then fades. Hold the squint (don't tap it) — some things exist only while his eyes are half-closed.
- Screenshots of every spot: `tools/shots.sh all` → `build/shots/`; add `"debug=squint"` to hold the squint. Smoke test: `tools/smoke.sh` (177 checks, expects `errors=0`) — and check the web renderer too: `godot --headless --rendering-method gl_compatibility --path . res://tests/smoke.tscn`.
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

    project.godot          Godot project (Forward+ on desktop; the web override is GL Compatibility)
    export_presets.cfg     the Web preset
    HANDOFF.md             where things stand and what to build next
    docs/                  living documentation; start at docs/main.md
    scripts/autoload/
      look.gd              what the renderer can do; builds every scene's Environment
      palette.gd           every colour in the game, by name
      game_state.gd        everything that survives a scene change; save file that's dated too early
      scene_router.gd      every scene change is his eyes closing — use SceneRouter.blink_to()
    assets/
      fonts/               Libre Franklin (system), Special Elite (typewriter), Schoolbell (the Guide's hand)
      theme/sunday.tres    the one Theme
      models/              drop your glTF files here, named after their slot (see docs/models.md)
      animations/          shared clips for rigged figures: humanoid.glb, dog.glb
      shaders/             water, moon, squint_paper (the island); paper, look, flat, sheet (Heaven)
    scenes/
      world/               the base of every rendered scene: world_station, player, prop, actor, shells, terrain, forest, water, moon, lamp
      menu/                the main menu: the shore at night. clean first; corrupted after loop 1
      prologue/            the plane (playable) and the kitchen dream
      island/              the boat, and the island in one piece
      ui/                  guide_line, pencil
      heaven/              gate.tscn (the first paper scene); paper/ is the scrapbook kit for floors 1–7
      hospital/            waking up, the walk home
    tools/                 smoke.sh, shots.sh (screenshots per spot), look_probe
    site/                  the story bible + vercel.json for the deploy branch
    tests/smoke.tscn       headless smoke test: godot --headless --path . res://tests/smoke.tscn
    .github/workflows/     the export + deploy action

## Rules for code

- Scene changes go through `SceneRouter.blink_to()` or `SceneRouter.reset_loop_to()`. Never `change_scene_to_file` directly.
- Things he takes: `GameState.take(id)`. Things he *accepts* from someone: `GameState.accept(id)` — that binds him. Things he refuses: `GameState.refuse()`.
- Rewards are never handed over. The giving scene calls `GameState.earn(id)`; the receiving scene checks `GameState.ledger` and puts it in the bag itself, a floor later.
- Rendered scenes are world stations: inherit `scenes/world/world_station.tscn`, extend `WorldStation`, put the lines in a JSON next to the scene. Heaven's scenes inherit `scenes/heaven/paper/station.tscn` and extend `PaperStation`.
- Every object is a `Prop` slot; the placeholder's material is named `placeholder` and a glTF replaces it by name. Rigged figures are asked for motions by name: `prop.act("sit")`. Colours come from `Palette`, fonts from the Theme.
- Nothing jump-scares. See `docs/art-direction.md` for the checklist.
