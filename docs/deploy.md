# Deploy pipeline

    push to main
      → .github/workflows/deploy.yml: download Godot 4.7.2 + export templates, export the Web preset
      → assemble dist/: site/*.html at root, site/vercel.json, game under play/
      → force-push dist/ to the `deploy` branch
      → Vercel deploys `deploy` (production branch)

- Root `vercel.json` on `main` disables Vercel deployments from `main`.
- `site/vercel.json` (copied to the deploy branch root) sets COOP/COEP headers on `/play/*` and the wasm content type.
- Production URL: https://mr-sunday-eight.vercel.app/ (bible) and `/play/` (game).

## Local checks

    godot --headless --path . --import
    godot --headless --path . res://tests/smoke.tscn        # expect errors=0, exit 0
    godot --headless --path . --export-release "Web" build/web/index.html
    cd build/web && python3 -m http.server 8060

The Web preset exports without threads, so no special headers are needed locally.
