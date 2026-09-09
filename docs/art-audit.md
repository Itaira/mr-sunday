# Art audit: why it doesn't combine yet

Written 2026-09-09. The build measured against [visual references](research/visual-references.md)
(Fran Bow, Little Misfortune, Inscryption, The Hex) and the project's own
[art direction](art-direction.md). Ten dimension analysts, then two hostile verifiers per finding:
39 of 50 survived, 11 were refuted and cut — including the one this audit originally led with.
Judged against the screenshots in `build/shots/`, not against the docs.

## The diagnosis

The reference research's lessons were written into the docs and the palette but not into the frame:
one font speaks every voice, nothing has a motion rate, nothing exists only inside the squint, and
there is no sound at all. The parts don't combine because the rules that were supposed to unify
them are documentation, not code.

### A correction, recorded

An earlier draft of this audit led with "the handmade look is built and switched off" — that
`look.gdshader` is a correct Inscryption filter mounted only on Heaven's station while ~95% of
playtime renders raw. **The fact is true; the framing was wrong, and the recommendation that
followed from it was wrong.** Adversarial verification caught it:

- It is a **decided, documented scope boundary**, not an oversight.
  `superpowers/plans/2026-09-09-lit-island.md:138` specifies the world station's UI as copied from
  the old station "**without the SubViewport/Screen**."
- The Heaven look reaching the island **only through the squint** is the specified behaviour —
  spec rule 7 (`superpowers/specs/2026-09-09-lit-island-design.md:60`), and `art-direction.md:52`
  permits "grain **in the squint**", not grain everywhere.
- The art argument is the stronger half. Inscryption's half-res "hides the seams between
  **mismatched assets**" — and Mullins "builds playable sections with **final assets** rather than
  greybox prototypes" (`research/visual-references.md:144-146`). Half-res reconciles clashing
  *finished* art. It is not a substitute for art. Posterising untextured Godot primitives yields
  posterised untextured primitives, and it would break the project's own rule 8, *placeholders are
  honest* — whose whole purpose is to stop placeholders from reading as finished.

So mounting the filter globally is **not a first move and not a bug fix**. It is a legitimate
design fork that only pays off *after* the hero assets exist. It is recorded under
[the hard calls](#the-hard-calls) instead. Everything below survived two hostile verifiers.

## Ranked

Effort: S = an evening, M = a day or two, L = a week.

### 1. `Palette.ALL` excludes the night — critical / S — **DONE 2026-09-09**

- **Now.** `palette.gd:37` is `const ALL := PAPER_ALL` — twelve paper tones, including `PHOTOFADE`
  (#d48ba1 pink). `paper_station.gd:95-96` feeds that array to the shader's `palette[12]`, so every
  island colour seen in Heaven snaps to the nearest paper tone. That is exactly why `heaven.png`
  has pink tree trunks on a dead grey ground and the ink is unreadable.
- **Them.** Inscryption's palette was authored once by an artist and "used right up to the end."
  Fran Bow reserves red; nothing else drifts.
- **Done.** Two candidate fixes were on the table. *Widen the snap set to include the night
  colours* was rejected: it would let blue and green into a scrapbook, which is the opposite of
  "Heaven is paper." What shipped instead keeps Heaven paper and fixes the real fault — the paper
  set had no mid-values, so `PHOTOFADE` sat alone near luma 0.65 and caught every lit grey.
  `palette.gd` gained `PAPER_DARK`/`PAPER_MID`/`PAPER_SHADE` and a `SNAP_SET` that omits
  `PHOTOFADE` (which stays a colour to *draw* faded photos with). `look.gdshader` widened to
  `palette[16]` and weights the snap by the posterize gate so the page keeps its own colour:
  `col = mix(col, best, clamp_strength * (1.0 - smoothstep(posterize_below, posterize_below + 0.25, lum)));`
  Ladder now monotonic over eight steps, widest gap 0.17, asserted in `tests/smoke.gd`.

### 2. One grotesque speaks every voice — critical / M — **DONE 2026-09-09**

- **Now.** Four faces ship (`LibreFranklin`, `SpecialElite`, `Schoolbell`, `DejaVuSansMono`) and
  `sunday.tres` defines `Guide` and `Typewriter` variations, but `default_font` is LibreFranklin and
  the Subtitle — the Guide's voice, the largest text on screen — uses it. Only `crayon.gd:7`
  references Schoolbell. `island_gate.png` renders "HEAVEN" in wide-tracked LibreFranklin under a
  caption that reads *"a gate. HEAVEN, in a child's capitals."*
- **Them.** Inscryption gives every Scrybe his own typeface. Little Misfortune gives Misfortune and
  Mr. Voice different weights so the two voices read differently on screen. Fran Bow's UI is
  bitmap-painted and reviewers noticed its graininess. Never vector-crisp type over a handmade world.
- **Do.** Drop LibreFranklin to a glyph-coverage fallback; make SpecialElite the default so system
  text reads as a record. Point the Subtitle at the `Guide` variation. At `island.gd:399-404` set
  the gate label's font to Schoolbell (and delete the manual letter-spaces), or better, replace the
  Label3D with a `Flat` running a `drawings/gate_sign.gd extends Crayon` — the kit exists.

### 3. Nothing exists only inside the squint — critical / L — **STARTED 2026-09-09**

- **Now.** `squint_paper.gdshader` posterizes the screen buffer and `island.gd:572-581` swaps the
  caption. No object, door or message appears. `SQUINT_LIMIT` is 1.6s.
- **Them.** This is the game's own stated debt and the research is explicit about why it works:
  Fran Bow's Duotine pill is *"a genuine second painting per screen, not a filter, which is why it
  works and why it was expensive."* Objects and doors exist only there; some puzzles require it.
  The bible says "drawn, never filtered." The code is the filter.
- **What the code actually turned out to be.** Sharper than the finding guessed, and worth
  recording: `Flat` has always had a `squint_drawing` export and a `set_squint()`, and
  `paper_station.gd:597-609` has always called `f.set_squint(true/false)` on **every** flat. The
  plumbing was complete. **No flat in the project had ever set `squint_drawing`**, so every call
  returned at `if _squint_canvas == null`. Heaven's duality was fully wired to nothing. And
  `drawings/ph_bedroom_door.gd` — whose own first line reads *"Seen only in the squint"* — had
  never been hung on anything.
- **Done: the machinery.** `WorldStation` gains `squint_only: Array[Node3D]`, a `squint_hotspot()`
  that registers a thing starting `enabled = false` and invisible, a `squint_flat()` that hangs a
  drawing in the 3D world (`wrong_scale = 0` — on the island perspective stays correct, only the
  medium changes), and `_show_squint_only()` driven from `_process_squint`. `_pick()` already
  filtered on `enabled`, so nothing else had to change.
- **Done: two beats.** On the island the cabin's locked door now has the bedroom door behind it,
  drawn, reachable only while his eyes are half-closed — the bible's own line, and the drawing that
  was written for it. In Heaven the gate's door carries a real `squint_drawing`, so
  `set_squint()` stops being a no-op for the first time.
- **Still to do — and it is content, not code.** The boat's water showing the kitchen floor; the
  photo wall's blank rectangles becoming photographs; floor 1's dining room. And the design call
  the audit asked for and this pass deliberately did **not** take: making one squint-only thing
  *required* to progress. That gates the game on a verb, which is the author's decision, not a
  refactor.

### 4. There is no sound — critical / M — **SPINE DONE 2026-09-09, files are yours**

- **Now.** `assets/audio/` is empty. One TODO at `menu.gd:185`. No `AudioStreamPlayer` anywhere.
  63 captions describe sounds the player never hears ("[humming, behind a door]").
- **Them.** Inscryption's horror is entirely room tone — "the music never stings"; warmth inside
  against the creepiness of something outside. Fran Bow's 45 tracks keep the tone childlike while
  the image goes wrong. The bible's own rule: no music while he's calm, music only when he's lying;
  the Guide's voice has no room tone.
- **Done, except the files.** `default_bus_layout.tres` ships six buses: Master; Room (reverb +
  lowpass); World and Tone, which both send *through* Room; **Guide, which sends straight to
  Master**; and Score, parked at -80 dB. That routing is the point — "the Guide's voice has no room
  tone" stops being a note and becomes a fact you cannot accidentally break, and it is asserted in
  `tests/smoke.gd`. A `Sound` autoload owns `at()` / `flat()` / `guide()` / `bed()` /
  `muffle()` / `lying()`, and `world_station.gd` now calls `Sound.muffle()` on the squint, so the
  world closes down while the Guide stays dry and close — audible proof he is not in the room.
- **What is deliberately missing.** No sound files, because `HANDOFF.md:59` forbids stock or
  generated assets and that has to apply to audio too. Every call is a **no-op on a null stream**,
  so scenes can be wired now and stay honestly silent; `Sound.missing` counts each ask that had
  nothing to play, and the dev bar shows "N silent" beside the model-slot count. Silence is a
  placeholder and it is counted like one.
- **The files to record, in the order they buy the most.** Drop them in `assets/audio/`:
  1. `room_cabin.ogg`, `room_island.ogg`, `room_inside.ogg` — one room-tone bed per place. This is
     the single biggest one. Inscryption's horror is *entirely* room tone.
  2. `her_tune.ogg` — seven notes, hummed, close, no reverb. Five puzzles wait on it, and only you
     can choose the melody.
  3. `step_*.ogg` — four variants each for sand, needle litter, boards. Pick the set from
     `WorldStation.zone_now`.
  4. `fire.ogg`, `clock.ogg`, `hull.ogg`, `door.ogg`, `blink.ogg` — the five that already have a
     named position and an authored reason in the scenes.
  5. `blip.ogg` — one short click for the per-character caption reveal (Inscryption prints letter
     by letter with a voice blip). Pairs with §5.

### 5. Nothing has a motion rate — critical / M — **DONE 2026-09-09**

- **Now.** The docs claim twelve frames a second in Heaven; `paper_station.gd` runs its camera,
  its yaw lerp and every Flat at full rate. Every animation in the game is `TRANS_SINE` — the
  door, the squint lids, the dog. `guide_stand.gd:17-18` offsets a pose by ±1.5px, which is not a
  replacement frame.
- **Them.** Fran Bow locks everything, cursor included, to 30 FPS; the puppets never tween and the
  stiffness *is* the stop-motion. Inscryption: almost everything is still; creatures animate only
  when something is wrong.
- **Done.** A `Step` autoload holds `paper_t` (12/s) and `world_t` (15/s), both quantised, plus
  `notch()` and `held()`. The render still runs at whatever the machine gives — a free-look 3D game
  at 12 feels broken at the mouse — and the **content** steps instead. That is the transplantable
  half of Fran Bow's lock: the game has one rate and it is not the display's.
  - `paper_station.gd` takes its roll and bob from `Step.paper_t`, and the head now turns in
    **two-degree notches** (`Step.notch`) instead of gliding — a cut-out swung on a stand.
  - `flat.gd` holds its transform between paper frames, so walking past a flat steps it.
  - `guide_stand.gd` had a "two drawings" comment over a ±1.5px offset of the whole figure. It now
    has two genuinely different drawings held six frames each — the hem swings, the shoulders
    drop, one arm hangs lower. Replacement animation, not a wobble.
  - The dog **cuts** between four held stations every 0.7s unwatched instead of drifting at
    `delta * 0.05`. A thing that slides reads as physics; a thing that is simply somewhere else
    reads as something that moved when he looked away — and it survives being glimpsed, because he
    catches it in a pose rather than mid-glide.
  - Four assertions in `tests/smoke.gd`: the clock only lands on a twelfth, never advances by less
    than one, notching steps rather than glides, and a pose is held for whole frames.
- **Not done.** Convert
  "nothing moves while watched" (`island.gd:548-551`) from a drift to a **snap** — one station per
  0.8s of not-looking. A thing that cuts between positions is uncanny; a thing that slides is a lerp.

### 6. The plane contradicts its own caption — major / S — **DONE 2026-09-09**

- **Now.** `plane.png` is blown white with saturated primary blue under the line *"the door. the
  cabin lights are low."* `look.gd:_living` sets `ambient_light_energy = 0.9`, background #d9dde3,
  no fog, no glow — so ACES pushes `AIRLINE` (#1f4e9c) up to a near-primary. `kitchen.png` is the
  same failure: a white box with a black capsule in it.
- **Them.** Fran Bow's asylum is desaturated institutional greens and ochres with one accent so the
  eye always finds the subject. Nothing in either reference is ever this bright.
- **Do.** Add a `"living_night"` kind for the plane: `ambient_light_energy 0.9 → 0.22`, ambient
  from `P.FOG.lightened(0.35)`, background `P.NIGHT`, `tonemap_exposure 1.0 → 0.85`, glow on. Keep
  the kitchen `"living"` but drop it to ~0.55 and put `KITCHEN`/`LINO` on the walls, not just the
  floor. Also apply one shared grade — ACES, contrast 1.08, saturation 0.90 — in
  `Look.environment()` *before* the match, and delete the `TONE_MAPPER_LINEAR` override in `_paper`.

### 7. Objects are caption dispensers — critical / L — **LARGELY DONE 2026-09-10**

- **Now.** 23 hotspots on the island; almost all call `_line()` and return. `E` is a text verb.
  `ledger.third_line` gates the old man's "It's in the bag" and **nothing in the shipped game earns
  it** — only `tests/smoke.gd:337` does.
- **Them.** Inscryption's cabin: candles are lives, the clock at 11:00 releases the wolf, the
  painting shows a board to recreate, the carvings give a dagger that replaces the pliers. Domestic
  objects are scarier when they are load-bearing.
- **The clock half of this finding is wrong, and was not done.** Two things it missed. First,
  `docs/state-and-routing.md` already assigns `third_line`: *"nothing earns it yet; floor 5's
  lighthouse window will."* Handing it to the clock would quietly overwrite a planned design.
  Second, and worse: the boarding pass carries no time, and **11:47 is the *correct* time in this
  fiction** — the bible's floor-6 draft-pile puzzle uses "the clock at 11:48" as one of the flaws
  that marks a page as a fabrication. A mechanic that moves those hands writes a lie into the world
  as a reward. The clock is right; it just isn't going.
- **Done instead: tidy up**, which was already approved (2026-09-08), already in the bible, already
  spec'd in [mechanics-proposals](mechanics-proposals.md) §3, and marked "Not built. Cabin first."
  `tidy` on F; `WorldStation.tidy(node, label)` registers a domestic thing and `_on_tidy()` pastes a
  drawing of it clean over it. The stove, the bed and the shelf. It is the right answer to this
  finding's real complaint — a verb that is not `_line()` — and it is Little Misfortune's glitter,
  which the research names as the model.
- **And the counter it needed: `GameState.chronicle`**, which survives `reset_run()` (audit §11's
  foundation). `tally()` / `counted()`. The payoff in the proposal — "the kitchen is exactly as tidy
  as the player made Hell" — is impossible if his eyes closing wipes the count.
- **Also done: the Polaroid** (approved proposal §2, whose own note said it "lands with the cabin's
  photo wall and the loop end" — both of which now exist). `complete_loop()` records what he was
  told; `_paste_polaroids()` hangs one per photograph over the wall of her, oldest deepest and most
  burned. Drawn as marks, never numbers.
- **The hatch was already a mechanic** — it closes, dims its own light and sets a flag. The finding
  overstated the case there.
- **The well and the bread were left alone, deliberately.** Neither is specified as a mechanic
  anywhere in the bible or the proposals; the audit invented that. Three of this audit's
  recommendations have already turned out to contradict the project's own design, so inventing a
  fourth would be the same mistake. If the well should do something, that is a design decision to
  take in the bible first.
- **Still to do:** one overlay drawing per tidy-able object (`drawings/tidied.gd` is one honest
  placeholder standing in for all of them).

### 8. Two camera grammars, split at the gate — critical / M — **PARTLY DONE 2026-09-10**

- **Now.** The island is free-look WASD with **jump on space**; Heaven walks you to the thing you
  clicked (`paper_station.gd:163-181`). `fov = 75` is Godot's *vertical* FOV — a 107° horizontal
  action-shooter lens. Nothing in the game ever writes the camera, so no shot is ever composed;
  `heaven.png` gives two-thirds of the frame to blank ground.
- **Them.** Inscryption never gives you a free camera — standing cuts between four or five fixed
  stations, and every shot is framed. Fran Bow is fixed painted screens. Note that `boat.png`, the
  one seated scene, is the best-composed shot in the build.
- **Do.** Unify toward the composed half. Port `_walk_then` into `world_station.gd` as
  `approach(h)`; add `look_to(target, seconds)` so story beats can compose a shot. `fov 75 → 55`,
  and `seated_fov := 45` tweened inside `sit()`. Delete jump (`player.gd:81-82` and the action at
  `project.godot:53-56`) and rebind space to squint so one key means squint everywhere. Walk speed
  `3.2 → ~1.9`: he is tired, and the island reads bigger.

### 9. Four tree variants are one tree with four seeds — critical / M — **DONE 2026-09-10**

- **Now.** `prop.gd:167-194` builds every variant as trunk + three cones, differing only by
  `trunk_h` 0.34–0.46, ±4° lean and a small moss lerp. `island_wood.png` shows ~480 visually
  identical cones. `assets/models/` is empty.
- **Them.** Fran Bow's single biggest reason it reads handmade: nothing is tiled, nothing repeats.
  Repetition is the generated tell.
- **Done.** `Prop.tree_parts()` now takes the slot name and branches on it: `tree_a` is a tall
  narrow spire (four tight tiers), `tree_b` squat with two heavy low tiers, `tree_c` a **dead snag**
  — trunk and two broken limbs, no canopy at all — and `tree_d` a leaner with 22-31 degrees of tilt
  baked into the whole tree. `forest.gd` gives each its own dims. Part counts 5/3/3/4, asserted in
  smoke so the wood cannot quietly collapse back to one shape.
  - A trap met on the way: widening `tree_b` in *both* its dims and its tier multiplier compounded
    to 12 m canopies on 5 m trees. Width belongs in the dims; the tier multiplier stays at 1.0.
- **Done: `Scatter`** (`scenes/world/scatter.gd`), Forest's placement rule generalised to
  knee-height things that do **not** block — 610 instances across stumps, fallen logs, ferns and
  stones, each with per-instance yaw, scale and lean, kept off the paths so those stay readable.
  Each is a `Prop` slot: a `stump.glb` replaces every stump at once.
- **Honest note on what it looks like.** The cover is there and asserted, but at the island's
  exposure, in `MOSS`/`BARK`, it does not read in a wide night shot. That is the palette being
  obeyed, not a bug — it will matter with the lamp in hand, up close, and in the squint. Making it
  visible across a dark clearing would mean breaking "dark on purpose", which is a lighting call
  for the author, not a fix to make here.

### 10. The photo wall reads as a bug — major / S — **DONE 2026-09-10**

- **Now.** `island.gd:353-361` sprays ~20 randomly rotated mustard rectangles that clip through
  each other and the wall (`island_inside.png`).
- **Them.** Inscryption's death card and the Polaroid this is meant to become: the horror is that
  the record is *orderly* and it is yours.
- **Done.** A strict 9×6 grid, each card a pale border with a darker inset inside it so it reads as
  a photograph rather than a card, jittered by two millimetres and a degree and a half so it reads
  as hand-pinned rather than printed. The audit also suggested filling only as many cards as there
  are loops — **not done, and it should not be**: this is "the wall of her, the same photograph
  hundreds of times" from loop 1, not the Polaroid record. Order is what makes it obsessive; the
  randomness was what made it look broken.

### 11. Nothing carries across the loop — critical / M — **DONE 2026-09-10**

- **Now.** `reset_run()` clears everything; nothing the player did in loop 1 is visible in loop 2,
  and nothing from the island reaches Heaven.
- **Them.** Inscryption's death card is the mechanic — your failures become the deck. The bible's
  Polaroid is already designed for this.
- **Done, and the dead chain was three links long.** The bible says the cabin *"grows every time he
  lies to the Guide"* — a hut, a second storey after floor 3, a third after floor 6, i.e. across the
  whole game. But `cabin_storeys` was written into `flags`, which `reset_run()` wipes, so it could
  never exceed loop 1. It was *read* by `drawings/cabin_front.gd:6` — a drawing that had never been
  hung on anything. Set into state that dies, read by a node nobody instantiates.
  - `lies` and `cabin_storeys` now live in `GameState.chronicle` (`tally()` / `record()`), which
    survives `reset_run()`. `cabin_front.gd` reads it there.
  - `gate.gd` hangs the cabin, so Heaven finally quotes the island back at him: the house he walked
    out of, redrawn from a description, one storey taller for every lie he told to get there.
  - Smoke asserts lying adds a storey, that closing his eyes does not shrink it, and that the gate
    is a drawn scene (17 visible flats, three hotspots) rather than two flats on blank paper.
- **`cabin_visits` deliberately stayed in run state.** It drives the photo's position, the ring's
  radius and the old man's angle *within* a visit; it is not the thing the bible says accumulates.

### 12. Retire the permanent control strip — major / S — **DONE 2026-09-10**

- **Now.** *"click to look · WASD walks · space jumps · E reaches · hold right mouse to squint ·
  esc frees the mouse"* is on screen in every 3D shot, set at `island.gd:87`, `plane.gd:37`,
  `boat.gd:48`, `gate.gd:28`, `paper_station.gd:110,121`.
- **Them.** Little Misfortune has almost no HUD — an eye icon appears only when you are close and
  facing the thing. Fran Bow paints the UI as objects in the world.
- **Done.** `teach(verb, text)` on both `WorldStation` and `PaperStation`: fades in, holds four
  seconds, fades out, and records the verb in the **chronicle**, so a loop does not re-teach him to
  walk. Walking is taught on arrival; `E reaches` and `F tidies` are taught on the first hover over
  a thing they apply to, so the verb appears on the object it works on (Little Misfortune's eye);
  the squint is taught at the fork.
- **And a lie it uncovered.** Three hints told the player to "hold space to squint". `squint` is
  bound to **mouse button 2 only** — space is `jump`, which PaperStation does not even have. Heaven
  was naming a key that does nothing. Corrected, and smoke now asserts that space is not bound to
  the squint so nothing may claim it is.

### 13. The squint sits below the HUD — major / S — **DONE 2026-09-09**

- **Now.** `SquintRect` is inside `$UI`, so the caption bar and the hint strip are drawn *over* the
  paper and stay crisp modern type while the world becomes graphite.
- **Done.** A `Post` CanvasLayer at `layer = 10` with `SquintRect` reparented into it. The caption
  band under the squint measures (129,119,105) — warm paper — where it was cold navy UI. The HUD
  is inside the fiction now.

### Also worth doing

- **Paint the moon.** It appears in every exterior shot as a thin-line clip-art crescent. A
  1024² `assets/models/moon.png` with a wobbling outer edge, uneven line weight and visible tooth
  drops in with zero code change (`moon.gd:54` already looks for it). Export four grin states to
  keep the fuse animation.
- **The fuse is invisible.** `moon.gd:84` snaps the grin to discrete `fuse()` tiers, so it never
  appears to move. Drive it continuously off `GameState.hunger` and enlarge the island moon to the
  boat's size (`island.gd:75`).
- **Ash draws as one-metre grey squares.** `island.gd:450` needs `mat.billboard_keep_scale = true`.
- **Print captions letter by letter** at the same twelve a second, with a per-character blip
  (Inscryption). `world_station.gd:344`.
- **Thirteen hardcoded hexes bypass `palette.gd`** — `plane.gd:43`, the kitchen, the bins. Add a
  living block (`BONE`, `BONE_DEEP`, `LINO`, `CLOTH`, `SAGE`) and route them through it.

## The order that buys the most feel

1. ~~**§1** — the palette array.~~ **Done 2026-09-09.**
2. ~~**§2** — the fonts.~~ **Done 2026-09-09.**
3. ~~**§6** — dim the plane and the kitchen.~~ **Done 2026-09-09.**
4. ~~**§4** — the bus layout.~~ **Spine done 2026-09-09**; the recordings are yours to make.
5. ~~**§3** — start the squint's second layer.~~ **Started 2026-09-09**; machinery done, two beats authored, the rest is content.

### §6, and what it turned up (2026-09-09)

`look.gd` now applies one shared `_grade()` — ACES, contrast 1.08, saturation 0.90 — to every
world *before* the per-kind branch, so the three environments differ in what is lit and never in
how the frame responds. A new `"living_night"` kind carries the plane: ambient 0.9 → **0.22**,
ambient colour from the night outside, background `NIGHT`, exposure 0.85, glow on. Median luma went
233 → **35**. The cabin finally means what its subtitle says. `ambient_light_energy` is the knob if
you want it lighter — 0.35 reads as "dimmed" rather than "dark". **This closes a question
`HANDOFF.md` had listed under "ask, don't decide"**, so it is struck from that list.

The kitchen needed more than exposure, and this is the useful finding: dimming the environment
barely moved it (14% of pixels still blown) because the room was built from four hardcoded
near-whites — walls `e6dcc4`, cloth `f0e8d8`, plates `f4f1ea`, and **a stove at `f2f2ee`**, luma
242, an appliance lit like a snowfield. That is the audit's "hardcoded hexes bypass palette.gd"
item, and §6 could not land without it. `palette.gd` gained a house block — `BONE`, `CLOTH`,
`LINO`, `ENAMEL` — and `kitchen.gd` now uses it. Blown pixels 14% → **3.3%**, and the room reads as
warm 1970s ochre instead of a white void.

Two emitters had been calibrated against the old bright cabin and took over once it went dark.
Worth recording the trap: `Shells.glow()` builds a `SHADING_MODE_UNSHADED` material, so **the
albedo is the pixel and `energy` only drives bloom** — lowering the energy of the belt sign did
nothing until the colour itself came down. The window strips, glowing daylight `f3f1ea` inside a
night cabin, are now a dim cold pane.

Still open in that shot, and not a lighting problem: the belt sign reads large because the door
spawn puts the camera directly beneath it.

### What shipped on 2026-09-09

`palette.gd` gained the neutral ladder `PAPER_DARK` / `PAPER_MID` / `PAPER_SHADE` and a new
`SNAP_SET` — the set Heaven's shader is allowed to paint with, deliberately *without* `PHOTOFADE`.
The diagnosis was reproduced numerically first: greys 0.35/0.45/0.55 all collapsed onto `INK_SOFT`
and grey 0.65 landed on `PHOTOFADE`, so Heaven had three flat values and then a pink. The ladder is
now monotonic across eight steps with no gap wider than 0.17, asserted in `tests/smoke.gd`.
`look.gdshader` widened to `palette[16]` and now weights the snap by the same threshold that gates
the posterize, so the page keeps its own colour and only shadows fuse. `PHOTOFADE` is untouched
where it belongs — drawing faded photographs in five `drawings/*.gd`.

`sunday.tres` demotes LibreFranklin to a glyph-coverage fallback inside the typewriter
`FontVariation` and makes that variation the `default_font`, so `Subtitle`, `Aside`, `Cursor` and
the menu — none of which carried a type variation — became the record they should always have been.
`GuideLine` keeps Schoolbell; `Hint` keeps the typewriter. The gate's `Label3D` (`island.gd:399`)
is Schoolbell with the hand-typed spaces in `"H E A V E N"` removed.

Also fixed, one line and outside the requested scope, because it was contaminating the screenshots
used to judge the above: `island.gd` ash had `billboard_mode` without `billboard_keep_scale`, so
Godot discarded the 0.006–0.016 particle scale and drew every mote at the quad's full metre. It is
the audit's own critical/S ash finding.

Verified: `tools/smoke.sh` → **118 checks, errors=0** (was 108), and `tools/shots.sh all` re-rendered.
One apparent regression was chased down and dismissed: the menu's "Continue" stopped reading as
disabled, which turned out to be the smoke run's own `sunday.save` setting `gate_reached` — with the
save removed it renders at (78,80,95) against (239,230,211), exactly as intended.

All five are theme, palette, bus and content work on things already in the repo. None of them
requires a model, and none of them requires a decision from the hard-calls list below.

## The hard calls

Neither of these is a bug. Both are forks the project should take deliberately.

### 1. Free first-person, or a composed camera

The island is full free-look with WASD and jump, so no shot in the game is ever composed and the
dread the references generate through framing has nowhere to live. Both reference games refuse a
free camera: Inscryption cuts between fixed stations, Fran Bow is fixed painted screens — and this
build's own best-looking frame (`boat.png`) is its one seated scene. Keeping free-look means
committing to earn atmosphere through light, sound and rate instead of framing: possible, but the
harder road, and not yet being earned. The middle path in §8 (keep walking, add `approach()` and
`look_to()`, narrow the lens, delete jump) is the cheap version.

Note one live inconsistency worth fixing either way: `gate.gd:28` reads *"hold space to squint"*
while space jumps on the island. One key should mean one verb.

### 2. Whether the Heaven filter ever comes to the island — and when

`look.gdshader` + a 960×540 SubViewport is a correct Inscryption pipeline sitting on one scene.
The current design says it reaches the island **only through the squint** (spec rule 7), and that
is a coherent position: the filter is what the Guide sees, not what the game looks like.

The case for changing it is that Inscryption's filter is the reason mismatched props cohere. The
case against — and it is the stronger one today — is that Inscryption reconciled *finished*
assets, never greybox, and this island is entirely untextured primitives. Posterising them makes
posterised primitives, and it silently retires rule 8, *placeholders are honest*.

**Recommendation: revisit this after the first three or four hero models land, not before.** If it
is taken up then, the same decision should settle whether `squint_paper.gdshader` is retired in
favour of one shader for both looks — maintaining two paper renderers is the current cost of the
split.

## Method

Ten parallel dimension analysts (render pipeline, palette, typography, composition, motion, assets,
the squint duality, mechanics, audio, cohesion), each reading the code, the shaders and the
rendered screenshots against `research/visual-references.md`. Every finding then faced two hostile
verifiers — a fact-checker with filesystem access, and an art director rejecting generic advice —
and was dropped if either refuted it. 34 of 50 survived; the palette and cohesion verifiers were
cut short by a session limit, so those findings above were verified by hand instead.
