# Art direction: "drawn by someone who has never seen anything"

Approved in principle 2026-09-08 and written into the bible (`site/index.html`, section "How it looks",
third draft). This doc is the working version with production detail; the bible has the canonical
short form. References and sources: [research/visual-references.md](research/visual-references.md).

## Decisions taken (2026-09-08)

| Question | Decision |
|---|---|
| Whose house is photographed | The user's own, later. Placeholders until then: flat kitchen colour with paper grain and a pencilled "placeholder", filenames prefixed `ph_`. No stock photos. |
| The Guide's lettering | Hand-drawn per line, scanned. Not a font. A placeholder hand font stands in until each line is drawn. |
| The eight mechanics | All eight go into the bible. The slice carries the squint, the Polaroid, the aside and tidy up. |
| The island | 2D on 3D: paper flats standing in a real 3D space, with authored wrong perspective. Not first-person free-look, not flat plates. |
| Animation | Changes per floor (see the table below), on top of two constant rules. |

## The thesis

The Guide has no eyes and has never looked at anything. The moon is drawn by someone who's never seen
one. Floor 7 is a child telling his father's story the way his father told it. The cabin walls are
hundreds of the same photograph. "Hell is made of his house." Taken literally:

**Hell is a scrapbook assembled by a boy who was never born, out of the only real things he has (his
father's photographs and his father's house) and drawings made from his father's descriptions. Nothing
in Hell was ever seen.**

## Medium

- **Ground: photographs of the house.** Real photographs of one apartment, flash on: linoleum, tablecloth, fridge door, plaster, the underside of a chair, a stove top, a bag's zip, tape. Printed and re-photographed for print grain. Used as cut-outs with visible edges, scissor jitter, tape strips, layered over each other.
- **Figure: drawn from description.** The Guide, the Fingers, the Waiters, the whales, the boat: pencil and crayon on paper, scanned. Head first and too big, hands as five lines, one detail over-specified. Each figure has exactly one feature drawn with adult precision, and that is the wrong thing.
- **His hands** are the only photographed human element in Hell. Real, clean, smooth. Floor 4's win screens tint them redder.
- **Faces are never photographed.** Hers is burned out of the one photograph. The Guide has none. The mirror's final beat is the first and only photographed face in the game.
- **The living world is the opposite medium.** Plane, hospital, walk home: clean photography, correct perspective, no cut edges. Intrusions are collage cutting into photography.

## The island: flats in a room, wrong perspective

A Godot 3D scene (GL Compatibility is fine for this on web). Every object is a flat: a quad with the
cut-out texture, standing upright on the ground like a stage flat. The sea and shore are photographed
sheets lying flat. The sky is a brown-paper backdrop with the moon taped to it. The camera is a real
`Camera3D`, low (a child's chest height), wide (vertical FOV around 95°), with a slow roll of about a
degree either way.

The perspective is wrong in authored ways:

- **Scale with distance is wrong.** A script scales each flat by its distance from the camera so near things read a little too small and far things a little too big. The cabin is huge from the shore and shrinks as you approach. "Uphill both ways" becomes a scaling curve.
- **The horizon sits two-thirds up the screen.** Camera pitch and the ground sheet's placement put it where a child draws it.
- **The ground is one photograph**, the tablecloth, stretched to the horizon, so the perspective grid is a real printed pattern converging to the wrong point.
- **Shadows are painted on each flat's paper**, always down-screen, regardless of the drawn lamp. Implemented as part of the flat's texture plus the screen shader's global shadow; no `Light3D` at all.
- **No fog.** Distance is three stepped bands of lighter paper, done in the flat's shader from camera distance.
- **Billboarding with exceptions.** Flats face the camera by default. The old man's flat turns a fixed amount more toward the door per visit. The dog is a flat that fades as the angle between camera forward and its direction shrinks, which is the handoff's peripheral-vision rule done in 3D.
- **The water reflects the flats and not the hands:** a mirrored copy of the flats under the waterline, no reflection for the hands layer (which is a 2D overlay above the 3D viewport anyway).

Movement is on rails between stations, but the walks are real camera moves through the diorama, so the
wrongness is felt in motion rather than cut between. The hospital and home use the same system with the
settings turned right: photographic flats at true scale, true perspective, horizon at the true height.
One renderer, two settings, which is why the front door can open onto floor 6 for one frame without a
scene change. Floor 6 is the diorama again, indoors. The other floors are 2D scenes in their genres.

Node sketch: `Island (Node3D)` → `Camera3D` with a `CameraRig` script (roll, rail path, station
list) → `Flats` (`MeshInstance3D` quads with a shared `flat.gdshader`: texture, edge mask, tape slot,
distance band, wrong-scale curve) → `Ground` and `Sea` (quads with photo textures) → `Sky` (a quad far
back) → `Hands` (a `CanvasLayer` above the SubViewport, 2D, full rate). The whole 3D view renders into
the 960×540 SubViewport described below.

## Palette

| Role | Colour | Where |
|---|---|---|
| Paper | warm off-white, never pure white | drawing ground, cut edges, subtitles |
| Tallow | candle yellow | Hell's light, floor 1, the night lamp |
| Kitchen | 1970s mustard, linoleum ochre | the house, everywhere in Hell |
| Brown paper | bag brown | the bag, floors, the boat, the sky |
| Graphite | pencil grey to black | all drawn lines, the Guide, the lids |
| Photo-fade | the magenta a colour print fades to | Paradiso, the whales, the pit's light, the living world's warmth |
| **Airline blue** | one exact value | the count only: plane, cushions, ticket, ticker |
| **Green** | one exact value | the plant, the Vine, the true text on floor 7 |
| **Red** | one exact value | his hands, progressively; no blood anywhere |

Cutscenes drop to paper, graphite and photo-fade. The corrupted menu uses less, never more. Values live
in one constants file and are referenced by name; the three reserved values are sampled from
photographs (a boarding pass, a leaf, a hand).

## Render pipeline

- Everything in Hell renders into a SubViewport at 960×540, scaled up nearest-neighbour.
- One screen-space shader, four jobs: paper grain fixed to the screen; posterize only the darks; the global down-screen shadow; a palette clamp that snaps stray colours to the nearest allowed entry.
- No bloom, no chromatic aberration, no vignette, no screen shake.
- The living world renders through a second, empty pipeline at full resolution.

## Typography: one voice, one hand

- **The Guide:** crayon, lowercase, mis-sized, copied from printed things he has seen. Every line is a hand-drawn scan. The dialogue data holds the text (subtitles, search, accessibility) and the path to its drawing; a `GuideLine` scene shows the drawing and falls back to the placeholder hand font when the file is missing, with a visible "placeholder" pencil mark so nothing ships undrawn by accident. Loop 2 variants are separate, steadier drawings.
- **System and UI:** a plain printed grotesque (safety card, hospital form). Carries airline blue only inside the count thread.
- **The narrator and the old man:** a worn typewriter face.
- **The second font:** pencil handwriting.
- **Her:** never text. Once, cursive, on the appointment card.
- **Floor title cards, logos and HUDs:** each in its genre's idiom, all drawn in crayon by the same hand.

One `Theme` resource, fonts under `assets/fonts/`, no per-Label overrides.

## Animation: two constant rules, seven changes

Constant: in the drawn world, whatever is alive moves smoothly and whatever isn't moves in steps. Each
floor contains exactly one photographed object, the real thing from that night's fragment. Corruption in
loop 2 is always a style change, never a glitch overlay.

| Where | Look | Motion | The one real thing |
|---|---|---|---|
| Prologue, hospital, home | Clean photography, correct perspective | Real, full rate | Everything |
| The island | Paper flats in a wrong-perspective room; tablecloth ground, brown-paper sky, crayon moon | Paper-theatre stop-motion at 12 fps, flats on visible sticks; the Guide's oars are the sticks. Each loop the island gains one fps | The bag; the night lamp |
| 1 Gluttony, cooking sim | Notepad drawing; the tablecloth stretched to a horizon with a chair on it; crayon guests with photographed hands (hers) | Flipbook at 8 fps, a page corner curling each frame; the hands are the only smooth thing; food never moves | The plate |
| 2 Greed, deckbuilder | Stalls of brown paper; cards are photographs on paper with crayon frames; the cushions in airline blue | Only the cards move, like real paper, full rate; the photo on *Her* loses a feature per play and never animates; the Merchant's pockets breathe in two frames | The job letter |
| 3 Lust, dating sim | The town at dusk as a faded print; every window the same photograph of the same taped couple | Rotoscope over video of real people at 6 fps, lines boiling; only the Seducer's face (hers) traced fully; windows loop in two frames | The appointment card |
| 4 Wrath, beat-'em-up | The tablecloth blown up until the print grain is fist-sized; crayon fighters; health bars are tape | Smear frames, three-frame punches, hit-stop, lines redrawn every frame; the crowd is one photograph scrolled; hands tint redder per win | The chair |
| 5 Sloth, puzzle-platformer | Photographed furniture sunk into a paper floor; paper and graphite only; dust rising | The inversion: everything tweened, slow, continuous, the only smooth drawn world in the game. The Sleeper's argument | The clock at 11:47 |
| 6 Violence, survival horror | The diorama indoors; every door the same photograph (the one allowed repetition); security-camera framing with a Sunday timestamp | Static camera per room; frame rate drops as the Hunter nears (12, 6, 3); the Hunter uses the protagonist's own run cycle at full rate | The bedroom door |
| 7 Deceit, text adventure | A typed page fills the screen; paper only; green where truth grows | Only letters move, one strike per frame, page pushed up not scrolled; the second font appears already written | The typed page |
| The menu | Paper; system grotesque; pencil eyes. Corrupted: a photograph of paper, taped | The eyes open as a photograph, smoothly, over six seconds | The eyes |
| Loop 2 | More burned photographs, yellowed tape, more confident drawings, stitched seams; a floor 3 sprite standing on floor 5 | Style change, never overlay | |

Implementation: a `Puppet` scene with a `frame_rate` export and replacement-part slots covers the
island, floors 1, 3 and 4 at different rates and part sets; floor 5 uses Tweens; floor 6 drives the
SubViewport's update rate from Hunter distance; floor 7 is a RichTextLabel with per-character reveal.

## The anti-template checklist

| Looks generated | Looks made |
|---|---|
| Smooth gradient or volumetric glow | A photographed surface or a flat paper fill |
| Detail evenly distributed | One over-drawn wrong thing, the rest blank |
| Tiled or repeating texture | A cut-out that ends, with a visible edge (floor 6's doors are the sole exception, and the point) |
| Symmetrical, complete face | A face absent, burned, or drawn from description |
| Colour outside the palette | Paper, tallow, kitchen, graphite, photo-fade, or one of the three reserved threads |
| Shadow from a drawn lamp | Shadow down-screen, toward floor 7 |
| Correct perspective in Hell | Wrong scale, high horizon, printed grid converging wrong |
| Glitch overlay, scanlines, chromatic aberration | A worse photograph, yellower tape, a more confident drawing |
| Generic horror serif, "distressed" display font | One of the five voices |
| Screen shake, sting, lunge | The camera holds. The thing was already there. |

## Built so far (2026-09-08)

- Palette autoload, Theme with the three voices, paper shader, pencil line, cut-paper lids, the menu in full (clean and corrupted), the boat flat rowing at 12 fps with its down-screen shadow.
- The island station system: the 960×540 SubViewport and the look shader (posterize darks, palette pull, grain), `Flat` (wrong-scale, bands, billboard, reflection laid on the water, shadow, peripheral fade), `sheet.gdshader` for sea/sky with the squint's linoleum, a room background so the lens never sees void, mouse-look, falling ash, `Crayon` drawings as code placeholders, `GuideLine`, the squint through `SceneRouter.set_squint`.
- Stations built: the boat, the fork (with the dog that leads only when unseen), the cabin outside (the circle wider each visit, the hut that grows a storey per lie) and inside (the old man as a cut-out turning toward the door, the door drawn correctly with a placeholder photograph behind the squint), the road (fire at 12 fps, the traveler with the sandwich drawn precisely, the Guide standing).
- Hotspots: a named label in the system voice follows the cursor over anything he can reach; no highlight, no glow.
- Night (decided 2026-09-08, evening): the island is dark. Ground sheets are grey paper (`PAPER_DEEP.darkened(0.42)`), the sky is ink, flats darken with distance toward ink, and the only warm light is painted: the window, the lamp, the fire, each with a tallow pool cut from paper on the ground. Three lit steps, never a gradient, no `Light3D`. The palette is unchanged; the user chose darkness within it over widening it.
- Free roam (revised the same evening, on the user's word): one continuous island, first person, no navigation buttons. The cabin is a real paper box you walk into. The wrong-scale rule is clamped (`scale_min`/`scale_max`) so walking up to a thing never turns it into a dollhouse; the roof and the castle keep the wrongness, the box itself is true size.
- A lesson from the cabin: any ground darker than `PAPER_DEEP.darkened(0.06)` gets pulled to photo-fade pink by the look shader's palette snap. Keep ground sheets near paper; use the pink on purpose or not at all.
- Not yet: the camera rail between stations, the Puppet scene with replacement parts, the hands, any photographed or scanned assets, sound.

## Production plan

1. **Placeholder kit now:** paper-grain sheets in the kitchen colours, a pencilled "placeholder" stamp, `ph_` filenames. The real shoot replaces them file for file.
2. **Draw the cast** on paper, then scan: the Guide, the old man, the dog, the traveler, one Waiter, the boat, three moons. Accept the first honest drawings.
3. **Build the kit in Godot:** the SubViewport and screen shader; palette constants; the Theme; the `Flat` mesh + shader; the `CameraRig`; the `Puppet` scene; the `GuideLine` scene.
4. **Assemble the boat station** end to end in the diorama with real dialogue and the squint, then the cabin. Judge the look on those two before drawing anything else.
5. **Keep both wrong versions** of key flats and squint plates as separate drawings, never filters.
