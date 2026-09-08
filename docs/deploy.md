# Deploy pipeline

    push to main
      → .github/workflows/deploy.yml: download Godot 4.7.2 + export templates, export the Web preset
      → assemble dist/: site/*.html at root, site/vercel.json, game under play/
      → force-push dist/ to the `deploy` branch
      → Vercel deploys `deploy` (production branch)

- Root `vercel.json` on `main` disables Vercel deployments from `main`.
- `site/vercel.json` (copied to the deploy branch root) sets COOP/COEP headers on `/play/*` and the wasm content type.
- Production URL: https://mr-sunday-eight.vercel.app/ (bible) and `/play/` (game).

## Status (2026-09-08)

- First run of the action succeeded: the `deploy` branch exists with `index.html`, `old.html`, `vercel.json`, and `play/` (wasm ≈ 39 MB).
- Production Branch switched to `deploy` on 2026-09-08 (dashboard; the public API has no field for it). Switching does not promote existing builds, so the workflow was re-run once (`gh workflow run "Export web and deploy"`) to produce the first production deployment. Both https://mr-sunday-eight.vercel.app/ (bible, third draft) and `/play/` (game, wasm served as `application/wasm`) are live.
- Local Web export verified in Chrome: menu renders, New Game blinks into the prologue, no console errors. Note the Web preset is a release export, so debug-only dev shortcuts (`L`, `[dev]` buttons) are absent in the browser build.

## Local checks

    godot --headless --path . --import
    godot --headless --path . res://tests/smoke.tscn        # expect errors=0, exit 0
    godot --headless --path . --export-release "Web" build/web/index.html
    cd build/web && python3 -m http.server 8060

The Web preset exports without threads, so no special headers are needed locally.
