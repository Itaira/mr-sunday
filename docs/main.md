# Mr Sunday — project docs

Index of the living documentation. The story bible (`site/index.html`) is the design source of
truth; these docs cover the code, the look and the pipeline. For the state of the build and what to
do next, see [HANDOFF.md](../HANDOFF.md).

## Current state (2026-09-10, end of session 4)

- Godot 4.7.2, **Forward+ on desktop, GL Compatibility on web**. Pushing `main` deploys the site and
  the game from the `deploy` branch — see [deploy](deploy.md). Verify on both renderers first.
- **Loop 1 is playable end to end**: menu → plane → kitchen dream → boat → island → Heaven's gate →
  the loop ends and the menu corrupts.
- The island is a lit, rendered 3D place; Heaven past the gate is the Guide's scrapbook at twelve
  frames a second. The squint bridges them. See [art direction](art-direction.md).
- Verbs: **E reaches**, **F tidies**, **right mouse held squints**. There is no control strip — a
  verb is taught once, on the thing it applies to.
- `tests/smoke.gd` walks every scene headless — **177 checks, `errors=0`**. `tools/shots.sh` takes a
  screenshot per spot; `debug=squint` holds the squint so the second layer can be judged.
- Everything on screen is still a placeholder: `assets/models/` and `assets/audio/` are both empty,
  by the no-stock-assets rule. The dev bar counts the model slots and the silent sounds.

### What session 4 changed

An [art audit](art-audit.md) against the Fran Bow / Inscryption research, then fourteen of its items
plus the approved Polaroid. The finding that kept repeating: **the unifying rules were written down
and never wired.** `look.gdshader`, `Flat.squint_drawing`, four fonts, `ph_bedroom_door.gd`,
`cabin_front.gd`, `path.gd`, the palette file and the tidy-up spec were all built, documented and
unconnected. The work was wiring, not authoring.

| | |
|---|---|
| **Palette** | Heaven paints only from `Palette.SNAP_SET`, a monotonic eight-step paper ladder. `PHOTOFADE` is out of it — it was what turned every lit mid-grey pink. |
| **Type** | The typewriter is the default and speaks for the record; Schoolbell is the hand. |
| **Light** | One shared grade for every world. The plane is a night cabin (median luma 233 → 35); the kitchen is warm ochre, not a white box. |
| **Sound** | Six buses, the Guide routed past the room. No files yet, on purpose. |
| **The squint** | A second *drawn* layer, not only a filter: the cabin's locked door has the bedroom door behind it, reachable only while his eyes are half-closed. |
| **Motion** | A `Step` clock — paper at twelve a second, the island's moving things at fifteen. Things that move unwatched **cut**, never slide. |
| **Verbs** | `F` tidies (cabin first); the permanent control strip is gone. |
| **The loop remembers** | `GameState.chronicle` survives his eyes closing: the cabin grows a storey per lie, Heaven draws it back at him, and each loop's Polaroid lands on the cabin wall. |
| **The wood** | Four tree silhouettes instead of one cone stamped 480 times, with 610 non-blocking things on the floor under it. |

## Design

- [Art direction](art-direction.md) — the island's rules, the moon, the living world, Heaven as the
  scrapbook, and the four rules now enforced in code.
- [Art audit](art-audit.md) — the build measured against the references. **Read its hard calls and
  its refuted list before doing look work**: four of its own findings turned out to contradict the
  project's design.
- [Models](models.md) — the slot list, where models come from, motions and clips, the export checklist.
- [Mechanics proposals](mechanics-proposals.md) — the eight approved additions and which are built.
- [Visual references](research/visual-references.md) and [mechanics references](research/mechanics-references.md).
- Specs and plans: `superpowers/specs/`, `superpowers/plans/`.

## Architecture

- [State & routing](state-and-routing.md) — `GameState` (run vs loop state, the chronicle),
  `SceneRouter`, `Sound`, `Step`.
- [Scenes](scenes.md) — every scene in play order, the world station API, the paper kit.
- [Deploy pipeline](deploy.md) — the Actions workflow, Vercel, local export.

## Key decisions

- Engine stays Godot (Unreal and Unity declined 2026-09-09).
- Forward+ desktop, Compatibility web; `Look` hides the difference. Effects the web lacks are
  skipped, never faked.
- The island is real; Heaven is paper. **The squint is the only way the Heaven look reaches the
  island** — that is specified, not an oversight.
- Red is reserved for his hands. The moon's grin is the fuse; hunger is never a number.
- No jump-scares, screen shake, glitch overlays, or stock and generated **audio**.
- Models and animation may be stock or generated (2026-09-24): AI image-to-3D, CC0 libraries,
  Mixamo, mocap. See [models](models.md) and the [pipeline report](../reports/Free%203D%20model%20pipeline%20for%20Godot.md).

## Next milestone

Your models and your sound files. They are what the build is waiting on, and between them they are
most of the remaining gap in the feel. Then hospital → home so loop 1 closes properly. The two
structural decisions still open — the camera grammar, and whether the filter ever comes to the
island — are in [HANDOFF.md](../HANDOFF.md).
