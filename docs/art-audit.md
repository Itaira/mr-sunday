# Art audit: why it didn't combine, and what is left

The build measured against [visual references](research/visual-references.md) (Fran Bow, Little
Misfortune, Inscryption, The Hex) and the project's own [art direction](art-direction.md). Ten
dimension analysts, then two hostile verifiers per finding: 39 of 50 survived. Judged against the
screenshots in `build/shots/`, not against the docs.

Audited and largely acted on in **session 4 (2026-09-09/10)**.

## The diagnosis

The references' lessons were written into the docs and the palette but not into the frame: one font
spoke every voice, nothing had a motion rate, nothing existed only inside the squint, and there was
no sound at all. **The parts didn't combine because the rules meant to unify them were
documentation, not code.** Almost nothing needed inventing — `look.gdshader`, `Flat.squint_drawing`,
four fonts, `ph_bedroom_door.gd`, `cabin_front.gd`, `path.gd`, the palette file and the tidy-up spec
were all built, documented and unconnected. The work was wiring.

## Status

| # | Item | Status |
|---|---|---|
| 1 | `Palette.ALL` excluded the night, so Heaven went pink | **done** |
| 2 | One grotesque spoke every voice | **done** |
| 3 | Nothing existed only inside the squint | code **done**, content open |
| 4 | There is no sound | routing **done**, **files are yours** |
| 5 | Nothing had a motion rate | **done** |
| 6 | The plane contradicted its own caption | **done** |
| 7 | Objects were caption dispensers | largely **done** (tidy up + the Polaroid) |
| 8 | Two camera grammars, split at the gate | ground drawn; **the grammar is a hard call** |
| 9 | Four tree variants were one tree with four seeds | **done** |
| 10 | The photo wall read as a bug | **done** |
| 11 | Nothing carried across the loop | **done** |
| 12 | The permanent control strip | **done** |
| 13 | The squint sat below the HUD | **done** |

Smoke went from 108 to 168 checks, `errors=0`, over the course of this work.

## Still open

### The sound files — the biggest single gap left

The buses, the API and the wiring exist; there are no recordings, and stock or generated assets are
forbidden, so every `Sound` call no-ops on a null stream and is counted (the dev bar shows
"N silent"). Drop these in `assets/audio/`, in this order:

1. `room_cabin.ogg`, `room_island.ogg`, `room_inside.ogg` — one room-tone bed per place. **The
   single biggest one.** Inscryption's horror is *entirely* room tone; the music never stings.
2. `her_tune.ogg` — seven notes, hummed, close-mic'd, no reverb. Five puzzles wait on it, and only
   you can choose the melody.
3. `step_*.ogg` — four variants each for sand, needle litter, boards. Chosen from `zone_now`.
4. `fire.ogg`, `clock.ogg`, `hull.ogg`, `door.ogg`, `blink.ogg` — the five that already have a named
   position and an authored reason in the scenes.
5. `blip.ogg` — one short click for a per-character caption reveal, at the same twelve a second.

### Content, not code

- **The squint's remaining second layer.** The machinery is done. Still to author: the boat's water
  showing the kitchen floor, the photo wall's cards becoming photographs, floor 1's dining room.
- **One tidy-up overlay drawing per object.** `drawings/tidied.gd` is a single honest placeholder
  standing in for all of them, and says so on its face.
- **Paint the moon.** It is in every exterior shot as a thin-line clip-art crescent. A 1024²
  `assets/models/moon.png` with a wobbling edge, uneven line weight and visible tooth drops in with
  **zero code change** (`moon.gd:54` already looks for it). Export four grin states to keep the fuse.

### Small and worth doing

- **The fuse is invisible.** `moon.gd:84` snaps the grin to discrete `fuse()` tiers so it never
  appears to move. Drive it continuously off `GameState.hunger`, and enlarge the island moon to the
  boat's size.
- **Print captions letter by letter** at twelve a second with a per-character blip (Inscryption).
  Needs `blip.ogg` above.

### A design call deliberately not taken

Whether a **squint-only thing should be required to progress**. The audit asked for it; that gates
the game on a verb, which is an author's decision rather than a refactor.

## What shipped, and what it taught

Kept because the reasoning matters more than the diff.

- **The palette.** Reproduced numerically before touching anything: greys 0.35/0.45/0.55 all
  collapsed onto `INK_SOFT`, and grey 0.65 landed on `PHOTOFADE` — three flat values and then a
  pink. The paper set had no mid-tones. Fixed by *adding the ladder*
  (`PAPER_DARK`/`PAPER_MID`/`PAPER_SHADE`) and a `SNAP_SET` that omits `PHOTOFADE`, which stays a
  colour to **draw** faded photos with. Widening the snap set to include the night colours was
  rejected: it would let blue and green into a scrapbook.
- **The type.** The culprit was not the theme but that `Subtitle`, `Aside`, `Cursor` and the menu
  carried **no type variation**, so they fell through to `default_font`. Fixed at the root.
- **The light.** One shared `_grade()` before the per-kind branch. The kitchen taught the real
  lesson: dimming the environment barely moved it, because the room was four hardcoded near-whites
  — including a stove at luma 242. Colours belong in `palette.gd`.
- **The squint.** `Flat` always had `squint_drawing` and `set_squint()`, and `PaperStation` always
  called it on every flat — but **no flat had ever set one**, so the duality was wired to nothing.
- **Motion.** Fran Bow's lock is not the number 30; it is that the game has *one rate and it is not
  the display's*. The render stays at full rate (12 fps free-look feels broken at the mouse) and the
  **content** steps. Things that move only while unwatched **cut** — a slide reads as physics.
- **The loop.** `cabin_storeys` was set into `flags` (which `reset_run()` wipes) and read by
  `cabin_front.gd`, which was never hung on anything: a dead chain three links long.
- **The wood.** Four variants must be four *silhouettes*. Repetition is what reads as generated, and
  the island has no textures to hide behind.
- **The photo wall.** Order is what makes it obsessive; randomness only made it look broken.

### Traps met on the way

- `Shells.glow()` is `SHADING_MODE_UNSHADED`, so **the albedo is the pixel** and `energy` only
  drives bloom. To dim a glowing thing, dim its colour.
- `billboard_mode` without `billboard_keep_scale` **discards the particle's scale**.
- A tree variant's width belongs in its dims **or** its tier multiplier, never both — compounding
  them made 12 m canopies on 5 m trees.
- Ground cover in `MOSS`/`BARK` correctly does **not** read in a wide night shot. That is the
  palette being obeyed; making it visible across a dark clearing is a lighting decision.

## Refuted — do not re-propose

Four of this audit's own recommendations were checked against the project's design and **failed**.
They are plausible, and anyone reading the references cold will suggest them again.

1. **Mount `look.gdshader` on every scene.** The audit originally *led* with this. But
   `superpowers/plans/2026-09-09-lit-island.md:138` builds the world station "without the
   SubViewport/Screen" deliberately; spec rule 7 makes the squint the only route for the Heaven
   look; `art-direction.md` permits "grain **in the squint**". And Inscryption's half-res "hides the
   seams between **mismatched assets**" while Mullins "builds with **final assets** rather than
   greybox" — it reconciles clashing finished art, it is not a substitute for art. Posterising
   untextured primitives yields posterised untextured primitives, and it retires rule 8,
   *placeholders are honest*.
2. **The cabin clock earns `third_line`.** That key belongs to floor 5's lighthouse window
   (`state-and-routing.md`), and **11:47 is the correct time** — the bible's floor-6 draft pile uses
   "the clock at 11:48" as one of the flaws marking a page as a *fabrication*. Moving those hands
   rewards the player with a lie. The clock is right; it just isn't going.
3. **Lower Heaven's horizon.** `paper_station.gd:98` reads "the horizon two-thirds up, **where a
   child puts it**". The framing is authored. The fault was a blank floor — now drawn on.
4. **Fill one photo-wall card per loop.** That wall is "the wall of her, the same photograph
   hundreds of times", full from loop 1. The per-loop record is the Polaroid, a separate feature.

The well and the bread were also left alone: neither is specified as a mechanic anywhere, and after
three of these, inventing a fourth would be the same mistake.

## The hard calls

Neither is a bug. Both are forks to take deliberately.

### 1. Free first-person, or a composed camera

The island is full free-look with WASD and jump, so no shot is ever composed and the dread the
references generate through framing has nowhere to live. Both reference games refuse a free camera:
Inscryption cuts between fixed stations, Fran Bow is fixed painted screens — and this build's own
best-composed frame (`boat.png`) is its one seated scene. Keeping free-look means committing to earn
atmosphere through light, sound and rate instead of framing: possible, but the harder road.

The cheap middle: port `_walk_then` from `paper_station.gd` into `WorldStation` as `approach(h)`;
add `look_to(target, seconds)` so story beats can compose a shot; `fov 75 → 55` with a `seated_fov`
of 45 tweened in `sit()`; delete jump; walk `3.2 → ~1.9`.

### 2. Whether the Heaven filter ever comes to the island

`look.gdshader` plus a 960×540 SubViewport is a correct Inscryption pipeline sitting on one scene.
The current design says it reaches the island **only through the squint**, and that is coherent: the
filter is what the Guide sees, not what the game looks like.

**Recommendation: revisit after the first three or four hero models land, not before** — see
refutation 1. If it is taken up, the same decision should settle whether `squint_paper.gdshader` is
retired in favour of one shader for both looks; maintaining two paper renderers is the cost of the
split today.

## Method

Ten parallel dimension analysts (render pipeline, palette, typography, composition, motion, assets,
the squint duality, mechanics, audio, cohesion), each reading the code, the shaders and the rendered
screenshots against `research/visual-references.md`. Every finding then faced two hostile verifiers —
a fact-checker with filesystem access and an art director rejecting generic advice — and was dropped
if either refuted it.
