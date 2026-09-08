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
- Vercel already builds `deploy` as a preview (SSO-protected). **Pending:** switch the project's Production Branch to `deploy` in the Vercel dashboard (Settings → Git). Until then, the production URL still serves the old static site and `/play/` is 404.
- Local Web export verified in Chrome: menu renders, New Game blinks into the prologue, no console errors. Note the Web preset is a release export, so debug-only dev shortcuts (`L`, `[dev]` buttons) are absent in the browser build.

## Local checks

    godot --headless --path . --import
    godot --headless --path . res://tests/smoke.tscn        # expect errors=0, exit 0
    godot --headless --path . --export-release "Web" build/web/index.html
    cd build/web && python3 -m http.server 8060

The Web preset exports without threads, so no special headers are needed locally.
