# Deploy pipeline

    push to main
      → .github/workflows/deploy.yml: download Godot 4.7.2 + export templates, export the Web preset
      → assemble dist/: site/*.html at root, site/vercel.json, game under play/
      → force-push dist/ to the `deploy` branch
      → Vercel deploys `deploy` (production branch)

- Root `vercel.json` on `main` disables Vercel deployments from `main`.
- `site/vercel.json` (copied to the deploy branch root) sets COOP/COEP headers on `/play/*` and the wasm content type.
- Production URL: https://mr-sunday-eight.vercel.app/ (bible) and `/play/` (game).

## Status (2026-09-09)

- Session 3's rebuild (Forward+ desktop, Compatibility web) deployed by the same workflow, run 34335612415, green. `/play/` serves the lit island on the Compatibility renderer; verified in Chrome locally (menu, island shore; no console errors). The cabin interior on web was not checked by eye.

## Status (2026-09-08)

- First run of the action succeeded: the `deploy` branch exists with `index.html`, `old.html`, `vercel.json`, and `play/` (wasm ≈ 39 MB).
- Production Branch switched to `deploy` on 2026-09-08 (dashboard; the public API has no field for it). Switching does not promote existing builds, so the workflow was re-run once (`gh workflow run "Export web and deploy"`) to produce the first production deployment. Both https://mr-sunday-eight.vercel.app/ (bible, third draft) and `/play/` (game, wasm served as `application/wasm`) are live.
- Local Web export verified in Chrome: menu renders, New Game blinks into the prologue, no console errors. Note the action's Web export is a release export, so debug-only dev shortcuts (`L`, `[dev]` buttons, `#shore` hashes) are absent in the live browser build; export with `--export-debug` locally to get them.

## Local checks

    tools/smoke.sh                                          # imports, then the smoke test; expect errors=0
    tools/shots.sh all                                      # a PNG per spot in build/shots/
    godot --headless --path . --export-debug "Web" build/web/index.html
    python3 tools/serve.py 8060                             # serves build/web with Cache-Control: no-store

The Web preset exports without threads, so no special headers are needed locally. Serve with
`tools/serve.py`, not a plain `http.server`: Chrome caches `index.pck` and will show last session's build.
