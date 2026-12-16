# Mr Sunday

*a game about a man who keeps opening his eyes.*

A first-person psychological mystery told in loops. You wake on a plane, drift into a kitchen dream, cross a dark sea by boat, and walk an island to a gate. Then the loop closes and starts again, slightly wrong. The island is a lit, rendered 3D world. What lies past the gate is drawn as a paper scrapbook animated at twelve frames a second. Half-closing his eyes, the squint, is how you cross between the two.

**Play in the browser:** [mr-sunday-eight.vercel.app/play](https://mr-sunday-eight.vercel.app/play/) · **Story bible:** [mr-sunday-eight.vercel.app](https://mr-sunday-eight.vercel.app/)

<p align="center">
  <img src=".github/readme/shots-1.jpg" alt="The main menu on the shore at night, and the gate marked HEAVEN on the island" width="100%">
</p>
<p align="center">
  <img src=".github/readme/shots-2.jpg" alt="Inside the island cabin, and Heaven drawn as a paper scrapbook" width="100%">
</p>

## The game

- **Loop 1 plays end to end:** menu → plane → kitchen dream → boat → island → Heaven's gate. Then the loop ends, and the menu itself is corrupted.
- **Three verbs, taught in place.** *Reach* (E), *tidy* (F) and *squint* (hold the right mouse button). There's no permanent control strip. Each verb is shown once, on the first thing it applies to, and some things only exist while his eyes are half-closed.
- **What you take, accept or refuse is remembered** across scene changes and loops, and the save file is dated slightly too early on purpose.

## How it's made

- **Godot 4.7, GDScript.** Forward+ rendering on desktop and GL Compatibility on the web. Every scene change goes through one router that plays it as his eyes closing.
- **An asset pipeline, "the forge".** Python scripts pull CC0 models from Poly Haven, or generate new ones from text prompts (FLUX for a concept image, then TRELLIS for image-to-3D). A Godot tool converts each one into its named slot in the game. Rigged figures share one set of animation clips.
- **Automated checks.** A headless smoke test walks every scene and spot (177 checks, `errors=0`) on both renderers. A screenshot tool captures every location, and an in-game dev bar counts the slots that still hold placeholders.
- **Continuous deployment.** Every push to `main` runs a GitHub Action that downloads Godot, exports the web build, bundles it with the story bible and publishes it to a `deploy` branch, which Vercel serves.
- **A written design source of truth.** The [story bible](https://mr-sunday-eight.vercel.app/) holds the lore, systems and floor design, and [docs/art-direction.md](docs/art-direction.md) holds the visual rules every scene is checked against.

## Tech

Godot 4.7 · GDScript · Godot shaders · Python · FLUX + TRELLIS (Hugging Face Spaces) · Poly Haven (CC0) · GitHub Actions · Vercel

## Development

Open `project.godot` in [Godot 4.7.2](https://godotengine.org/download) (standard build) and press F5. The dev shortcuts, the local web build, the deploy pipeline, the project layout and the code rules are in [docs/development.md](docs/development.md). The state of the build and what comes next are in [HANDOFF.md](HANDOFF.md).

Status: in development. Many models are still placeholders, and there's no audio yet.
