# Mr Sunday — project docs

Index of the living documentation for the Godot project. The story bible (`site/index.html`) is the
design source of truth; these docs cover the code, the look and the pipeline. For a
session-to-session summary see [HANDOFF.md](../HANDOFF.md).

## Current state (2026-09-10, session 4)

- Godot 4.7.2, **Forward+ on desktop, GL Compatibility on web** (per-platform override). Pipeline unchanged; the site and the game deploy from the `deploy` branch (see [deploy](deploy.md)).
- The island is a **lit, rendered 3D place** (terrain, a wood of ~480 trees, the moon and its shadows, coloured fog, a furnished cabin), played in full first person with jump. The paper look moved to Heaven and appears past the gate. See [art direction](art-direction.md).
- Free verbs: **E reaches**, **F tidies** (cabin), **right mouse squints** — and the squint now shows drawn things that are not otherwise there.
- Playable end to end for loop 1: **menu → plane (board, find 14A, sit, the passenger, the choice) → the kitchen dream → the boat → the island → Heaven's gate → the loop ends** and the menu corrupts.
- Every object is a model slot waiting for the user's Blender glTF; placeholders are honest and counted in the dev bar. See [models](models.md).
- `tests/smoke.gd` walks every scene headless (168 checks, `errors=0`). `tools/shots.sh` takes screenshots per spot for judging the look.

## Design

- [Art direction](art-direction.md) — the real island and its rules, the moon, the living world, Heaven as the scrapbook, the pipeline, the checklist.
- [Art audit](art-audit.md) — 2026-09-09: the build measured against the references. Ranked rework list, the order to do it in, and two hard calls. Records one refuted lead finding.
- [Models](models.md) — the slot list and the Blender export checklist.
- [Mechanics proposals](mechanics-proposals.md) — eight approved additions; canonical text in the bible.
- [Visual references](research/visual-references.md) and [mechanics references](research/mechanics-references.md).
- Specs and plans: `superpowers/specs/`, `superpowers/plans/`.

## Architecture

- [State & routing](state-and-routing.md) — `GameState` rules, `SceneRouter.blink_to()`, the squint.
- [Scenes](scenes.md) — every scene in play order, the world station API, the pieces, the paper kit.
- [Deploy pipeline](deploy.md) — the Actions workflow, Vercel, local export.

## Key decisions

- Engine stays Godot (Unreal and Unity declined 2026-09-09; may be revisited).
- Forward+ desktop, Compatibility web; `Look` hides the difference. Effects the web lacks are skipped, never faked.
- The island is real; Heaven is paper. The squint shows the paper from the island.
- Red is the only reserved colour (his hands). The moon's grin is the fuse; hunger is never a number.
- No jump-scares, no screen shake, no glitch overlays, no stock or generated assets.

## Latest work (session 4)

An [art audit](art-audit.md) against the Fran Bow / Inscryption research. Seven of its items are
done; the recurring finding was that the unifying rules were **written down and never wired**. **The palette**: Heaven's shader now snaps to a new `Palette.SNAP_SET` — a monotonic
eight-step paper ladder (`PAPER_DARK`/`PAPER_MID`/`PAPER_SHADE` added) that excludes `PHOTOFADE`,
which had been sitting alone near luma 0.65 and turning every lit mid-grey pink. **The type**:
LibreFranklin is demoted to a glyph fallback and the typewriter is the `default_font`, so the
subtitle and the menu read as a record; the gate's HEAVEN is Schoolbell, a child's hand, as its own
caption always claimed. Ash no longer draws as metre-wide squares. **The plane** is a night cabin now (`kind =
"living_night"`, median luma 233 -> 35) and the kitchen is warm 1970s ochre instead of a white box,
via a new house palette block. **Sound** has its spine: six buses with the Guide routed past the
room, a `Sound` autoload, and the squint muffling the world — but no files yet, by the
no-stock-assets rule. **The squint** finally shows a second drawn thing rather than only a filter: the cabin's locked
door has the bedroom door behind it, reachable only while his eyes are half-closed, and the HUD
posterizes with the world. **Motion has a rate**: a `Step` autoload steps the paper world at
twelve a second and the island's few moving things at fifteen, so the game no longer animates on
the monitor's schedule. See [the audit](art-audit.md).

## Next milestone

The user's models replacing placeholders (start with `tree_a`…`tree_d` as four distinct silhouettes,
then `cabin`, `seat`), and the sound files listed in [the audit](art-audit.md) §4 — the room-tone
beds first. Then hospital → home so loop 1 closes properly, and the Polaroid (the `chronicle` that
tidy up introduced is its foundation). Remaining audit items and two hard calls in
[art-audit.md](art-audit.md); order and detail in [HANDOFF.md](../HANDOFF.md).
