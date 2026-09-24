# Art direction: a real island, and a scrapbook past the gate

Decided 2026-09-09, replacing the paper-island direction of 2026-09-08. The bible's short form is
`site/index.html#look`; this is the working version with production detail. The spec that drove
the rebuild is `superpowers/specs/2026-09-09-lit-island-design.md`.

## Decisions taken (2026-09-09)

| Question | Decision |
|---|---|
| Engine | Godot 4.7.2 stays. Unreal 5 and Unity were weighed and declined; "decide later". |
| Renderer | Forward+ on desktop; the web build falls back to GL Compatibility through the per-platform project setting. One `Environment` builder (`Look`) hides the difference. |
| The island | A real, rendered, lit 3D place in the manner of Firewatch and Outer Wilds: terrain, a wood by the hundred, real light and shadow, thick coloured fog, a furnished cabin you walk into. |
| Heaven | The scrapbook. Everything the eyeless Guide drew (the 2026-09-08 thesis) moves past the gate, at twelve frames a second. The old kit is intact in `scenes/heaven/paper/`. |
| The living world | Unchanged from the bible: clean, even, correct, full rate. The plane and the kitchen are built in it. **Same models and grade as the island** (2026-09-24); only the light is brighter and even. |
| The moon | A Soul Eater moon: fat crescent, one heavy-lidded eye, a long nose, a grin full of square teeth, drool at the corners. Its grin is the fuse. |
| Models | **Revised 2026-09-24:** stock and generated models and animation are allowed (AI image-to-3D, CC0 libraries, Mixamo, mocap), in **grounded realism**: rule 4 and rule 9 below. Every object is still a slot; a glTF named for the slot replaces the placeholder with no code change. See [models.md](models.md). |
| Controls | Full first person: free mouse-look, pitch, WASD, jump on space, E reaches, the squint on the held right mouse button. |
| Colours | Red stays reserved for his hands. Airline blue and green lose their reservation; the island is full of both. |

## The thesis, revised

He walks a real island. It has weight, weather-less night, a moon that watches, and lights that
should not be there. Nothing on it is drawn. Then he passes a gate marked HEAVEN in a child's
capitals and the world is paper: the Guide's scrapbook, made by a boy who never saw anything, out
of photographs and descriptions. The contrast is the point. The island is the last real place, and
it is already wrong. Heaven is honest about being made up.

The squint bridges them: hold it on the island and the paper bleeds through, a glimpse of what the
Guide sees.

## The island: rules

1. **One light rules the sky: the moon.** A directional light with shadows, cold, low over the
   sea. Everything else is a placed light with a story reason.
2. **Fog is the second material.** Blue-black depth fog thick enough that the far trees dissolve.
   On desktop, volumetric fog so the moon beams between trunks.
3. **Cold and warm.** Cold blue and sick green for the island's lights: lanterns in the trees, the
   well behind the cabin, under the hatch, the castle's foot. Warm tallow only from the cabin
   window, the lamp and the fire. Warm means someone is there.
4. **Grounded realism, hard shadows, painted sky** (decided 2026-09-24). Models are real things
   with real materials: photo-scanned or photoreal generated, weathered, with their own textures.
   Two limits hold them together, enforced by `tools/forge/grade.py` on every model: **nothing is
   glossy** (roughness never below 0.7; metal stays metal, dull) and **nothing is loud** (colour 20%
   toward grey). They must still read by silhouette and light first.
5. **Dark on purpose.** Exposure sits low. Three lit steps: the thing you can reach is lit; the
   thing you should notice is lit differently; the rest is fog.
6. **Nothing moves while watched.** The dog leads, the old man turns, the passenger vanishes, only
   when he looks away.
7. **The squint shows the paper.** Holding it posterizes the world onto paper and graphite with a
   crayon tint. It costs a little fuse. Held too long, a real reset.
8. **Placeholders are honest.** Every placeholder material is named `placeholder`; figures are
   dark unlit capsules with no face; the dev bar counts the slots still waiting for a model.
9. **Faces that aren't theirs** (decided 2026-09-24). The Guide and the people on the plane wear
   white porcelain masks shaped like a face, a little too large, tied on with black cord. The
   Guide's has closed carved eyelids and no eye holes: he has no face to see with. The passenger's
   and the attendant's have round eye holes, and behind the passenger's his real eyes are open
   and staring, asleep. **The old man is the one real face**: eighty, gaunt, frozen in terror, an
   old scar through one eyebrow and cheek. He is the protagonist from a later loop, so the scar's
   side must match the eyepatch man's patch (the concept put it on his right). Her face is never
   seen: her back is turned. The traveler's is in the shadow of her hood. None of these is
   photographed, so the mirror's face stays the first photographed face in the game.

Allowed post-processing: glow, ACES tonemap, contrast and saturation adjustment, light SSAO,
grain in the squint. Still forbidden: screen shake, glitch overlays, chromatic aberration,
jump-scares. (Stock and generated *models* are allowed since 2026-09-24; audio is not.)

### The moon

`scenes/world/moon.gd` draws the face at runtime into a 512² texture (crescent, lidded eye, nose,
grin, teeth, drool) and hangs it on an unlit billboard quad outside the fog. A `DirectionalLight3D`
child points from where it hangs, so the shadows agree with it. The grin follows
`GameState.fuse()`: closed lips at 0, teeth at 1, the full grin at 2, drool at 3. A `moon.png`
in `assets/models/` replaces the drawn face. Heaven has the same moon in crayon
(`scenes/heaven/paper/drawings/moon_grin.gd`).

### Palette (`scripts/autoload/palette.gd`)

| Name | Use |
|---|---|
| `NIGHT`, `FOG`, `MOON` | sky, fog and horizon, the moon's face and its light |
| `COLD`, `SICK` | the blue lanterns; the green from the well, the hatch, the castle |
| `TALLOW` | the window, the lamp, the fire |
| `BARK`, `MOSS`, `EARTH`, `STONE`, `SAND`, `WOOD` | trees, ground, rocks, shore, the cabin and the boat |
| `PAPER` … `PHOTOFADE`, `KITCHEN`, `BROWN_PAPER` | Heaven and the UI |
| `AIRLINE` | the plane's seats, the belt sign, the boarding pass |
| `RED` | his hands. reserved |

## The living world

The plane and the kitchen: no fog, no moon, an even pale ambient and one or two warm ceiling
lights. Airline blue on every seat. Figures are the same faceless placeholders. The kitchen is
warm, its window daylight. The hospital and home, when built, use the same `"living"` environment.

## Heaven

The scrapbook, unchanged from the 2026-09-08 direction: photographs of the developer's own house
as cut-outs, crayon figures drawn from description with one over-precise wrong thing each, the
Guide's lines hand-drawn and scanned, paper theatre at twelve frames a second, the per-floor
animation table in the bible. The kit: `scenes/heaven/paper/` (`PaperStation`, `Flat`, `Crayon`,
the drawings) and the paper shaders in `assets/shaders/`.

## Pipeline

- **Slots.** `Prop.make("stove", "box", size, colour)` makes a slot. The placeholder is built from
  primitives; `assets/models/stove.glb` replaces it. Bigger placeholders (the boat, seated figures)
  live in `scenes/world/shells.gd`.
- **The forest.** `Forest.make()` scatters four tree variants into MultiMeshes from noise, keeping
  off paths, rects and circles, with a trunk collider each. A `tree_a.glb` replaces every `tree_a`.
- **Terrain.** `Terrain.make()` builds a heightfield with paths and rects pressed flat, a shore
  slope into the water, vertex colours, trimesh collision.
- **Screenshots.** `tools/shots.sh all` writes a PNG per spot to `build/shots/`. Judge the look
  there before every push. `look=island:fork,35,-5` aims the camera; `debug=bright,nowater,moonface`
  helps diagnose.

## The rules that are now enforced in code (2026-09-09)

The [art audit](art-audit.md) found that most of this document was true of the docs and not of the
build. These four are now facts the code holds, not intentions:

1. **The paper ladder.** `Palette.SNAP_SET` is what Heaven's shader may paint with: eight neutral
   steps from `INK` to `PAPER`, monotonic, no gap wider than 0.17, plus the reserved story colours.
   `PHOTOFADE` is deliberately **not** in it — it is a colour to *draw* a faded photograph with, and
   as a snap target it sat alone near luma 0.65 and turned every lit mid-grey pink. Asserted in
   `tests/smoke.gd`.
2. **A font per voice.** The typewriter (`SpecialElite`) is the `default_font` and speaks for the
   record — perception captions, system text, the menu. `Schoolbell` is the hand: the Guide's line,
   and the gate that says HEAVEN "in a child's capitals". `LibreFranklin` survives only as a
   glyph-coverage fallback and speaks for nobody.
3. **One grade, three lights.** `Look._grade()` applies ACES, contrast 1.08 and saturation 0.90 to
   every world before the per-kind branch. The worlds differ in what is lit, never in how the frame
   responds — that shared response is most of what makes separate scenes read as one place.
   `"living"` is a warm daylight interior; `"living_night"` is the plane.
4. **A motion rate.** `Step` steps the paper world at twelve a second and the island's few moving
   things at fifteen. The render stays at full rate; the *content* steps. Things that move only
   while unwatched **cut** between held positions — a slide reads as physics.

## Anti-template checklist (per asset)

- Does it read by silhouette and light alone, with no texture? If it needs a texture to read, the
  shape is wrong.
- Is every light placed for a reason someone could say out loud?
- Is there a face? There must not be, until the mirror.
- Does anything move while he is looking at it that should not?
- Is it fog-coloured when it should be black (the castle), or black when it should be lit (the
  window)?
- Is any colour outside the palette? Is anything red that is not his hands?
- Does it jump-scare, shake, glitch, or bloom past the glow threshold? Remove it.
- Is it a hardcoded hex? Every colour goes through `palette.gd`. The kitchen was four near-whites
  and read as a white box until they had names (`BONE`, `CLOTH`, `LINO`, `ENAMEL`).
- Does it move on the display's clock? Read `Step.paper_t`, not your own accumulated delta.
- If it glows: `Shells.glow()` is **unshaded**, so the albedo is the pixel and `energy` only drives
  bloom. Dimming a glowing thing means dimming its colour.
