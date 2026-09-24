# Models: the slots and how to fill them

Every object in the rendered world is a **slot** (`scenes/world/prop.gd`, class `Prop`). A slot
shows a placeholder built from simple shapes until a file named `assets/models/<slot>.glb` exists;
then it shows that file. Nothing else changes. The dev bar (top-left in debug builds) counts how
many slots on the current scene still wear a placeholder, and how many motions had no clip.

## Where models come from (2026-09-24)

Stock and generated models and animation are allowed. The researched pipeline, with licences to
check, is in [`reports/Free 3D model pipeline for Godot.md`](../reports/Free%203D%20model%20pipeline%20for%20Godot.md).
In short: concept image → image-to-3D (Meshy / Tripo, or open weights) → remesh → auto-rig →
`.glb`; stock clips from Mixamo and the CC0 Quaternius Universal Animation Library; odd clips
(rowing, stirring) from video mocap; props from CC0 libraries (Poly Haven) or phone scans.

## The forge: sources into slots, without Blender

`tools/forge/` turns a source model into a slot-ready `.glb`: it bakes every mesh into one model,
turns and scales it, puts the origin at the feet, cuts it to a triangle budget with Godot's own
mesh simplifier, and embeds the textures. One manifest, `tools/forge/models.json`, says which
source fills which slot (`src`, `tris`, `yaw`, `height`, `scale`, `scale_xyz`, `keep`,
`image_format`).

    tools/forge/polyhaven.py barrel_stove Lantern_01      # CC0 downloads → build/sources/
    godot --headless --path . res://tools/forge/forge.tscn -- stove lamp
    godot --path . res://tools/forge/look.tscn -- stove    # turntable PNGs → build/look/

Filled from Poly Haven (CC0, photo-scanned): stove, bed, table, chair, lamp, fire, bag,
log, fern, rocks, the kitchen's table and chair. See `assets/models/CREDITS.md`. Poly Haven's
trees are millions of triangles and its stumps read as mounds, so trees, stumps, the cabin, the
boat, the gate and every figure still wait for generated models.

**The Meshy route (paid, the one in use).** `tools/forge/meshy.py` needs `MESHY_API_KEY`:

    tools/forge/meshy.py concept guide cabin     # a concept image each (6 credits): look first
    tools/forge/meshy.py model guide cabin       # model (30); figures also rig (5) and motions (3 each)
    tools/forge/meshy.py balance

A thing's model lands in `build/sources/meshy/` and in the forge manifest; forge it as above. A
figure is rigged and written straight to `assets/models/<slot>.glb` with its clips inside, each
named after the motion it plays (`idle`, `sit`, `row`), so the Actor finds it without aliases. A
figure's `motions` in `prompts.json` maps a motion to a Meshy animation-library id (a number) or
to a Text to Motion prompt (`{"prompt", "duration"}`, 13 credits) for what the library lacks:
rowing, stirring, warming hands, clasped hands. Task ids are kept in `build/sources/meshy/<slot>.json`,
so an interrupted run resumes without paying twice. Meshy deletes outputs after 3 days; the script
downloads at once. The dog has `"rig": false` until quadruped rigging is tried: the library has
no dog motions.

**The free route.** `tools/forge/generate.py <slot>…`: FLUX.1-schnell (Apache-2.0) draws the
concept, TRELLIS.2 (MIT) makes the model, both on free Hugging Face Spaces with `HF_TOKEN`. The
free GPU quota covers about one model a day, and its figures come out unrigged.

## Figures: rigs, motions and clips

A `.glb` with a skeleton gets an **Actor** (`scenes/world/actor.gd`). Scenes never name clips; they
ask for a **motion**, and the Actor finds a clip that plays it:

| Motion | Who | Clip names it accepts (case, spaces and dashes ignored) |
|---|---|---|
| `idle` | the Guide on the shore and the road | idle, breathing idle, standing idle |
| `walk` | (spare) | walk, walking |
| `sit` | the passenger, any seated figure | sit, sitting, sitting idle, seated idle |
| `sit_ground` | the old man (held still) | sit ground, sitting on ground |
| `warm` | the traveler at the fire | warm, warming hands (falls back to sit_ground) |
| `row` | the Guide in the boat | row, rowing |
| `stir` | her, at the stove | stir, stirring, cooking |
| `clasp` | the attendant | clasp, hands clasped (falls back to idle) |
| `stand` / `sit` / `lie` / `look_back` | the dog | stand/idle, sit, lie/lying/lie down, look back |

Where the Actor looks, in order: the model's own clips; then `assets/animations/<slot>.glb`; then
the shared `assets/animations/humanoid.glb` (or `dog.glb` for the dog). Shared clips only fit
models whose skeletons match, so import every humanoid — the characters **and** the animation
files — with the same **BoneMap** (Advanced Import → Skeleton3D → Retarget → Bone Map, profile
`SkeletonProfileHumanoid`). Mixamo files map automatically.

- Clips are sampled on the world clock (`Step.world_t`, 15 a second), like everything that moves.
- Changing motion **cuts**; it never blends. The dog is found in a new pose at each place.
- Figures **face +Z**, the glTF convention (Mixamo, Meshy and Tripo all export that way).
- Seated motions (`sit`, `row`) are played with the prop at the **seat's surface**; the Actor drops
  the model by `seat_height` (0.45, the thwart 0.38), so export sitting clips with the feet on the
  floor, as Mixamo does.
- Use **In Place** clips. The scenes move figures by cutting between places, never by root motion.

## Parts the scenes look for by name

- `boat.glb`: `oar_l` and `oar_r`, each with its **origin at the oarlock** and the oar lying along
  ±X. `Actor.row()` sweeps, dips and feathers them in time with the Guide's `row` clip. Optional:
  `lantern_glow`, the lit glass, which the corrupted menu hides.

## Collision

A model's own collision wins: name a mesh `…-col`, `…-colonly` or `…-convcolonly` in Blender and
the importer builds the body. Otherwise a figure gets a capsule, anything bigger than
2.5 × 3 × 2.5 m (the cabin, the boat, the gate) gets its real shape, and everything else gets one
box. The cabin **needs** its doorway open: if its trimesh blocks the door, give it `-colonly` walls.

## Export checklist (Blender)

- File → Export → glTF 2.0, format **glTF Binary (.glb)**.
- **+Y up** (the exporter's default), **metres**, apply scale and rotation before exporting.
- **Origin at the feet**: the object's origin sits on the ground plane, centred. The game places
  every slot by its feet.
- One object (or one small group) per file. Materials embedded. No cameras or lights in the file.
- Faces: the figures never have one. Keep them dark and simple.
- Name the file exactly as the slot below. Lower case, underscores.

Repeated slots (`tree_a`, `seat`, `chair`) use one mesh for every instance; the trees go into a
MultiMesh cut into 32 m squares, so keep `tree_*` under ~2k triangles each and export each tree
as **one mesh at the origin**, which lets the importer's LODs carry into the forest. Ground cover
is not drawn past 70 m.

Budgets for the web build (Compatibility renderer, unverified rules of thumb — profile it):
figures 3–8k triangles, props 0.3–2k, textures 1k (512 for small props). The web export ships
both desktop (S3TC) and mobile (ETC2) texture compression.

## Slots

| Slot | Where | Placeholder | Size (m, w × h × d) |
|---|---|---|---|
| `tree_a` … `tree_d` | the wood, hundreds | trunk + two crowns | ~2.4 × 7 × 2.4 |
| `dead_tree` | the fork, the road | bare trunk | 1 × 6 × 1 |
| `rock_a` … `rock_c` | shore, wood | lumpy sphere | 0.6–1.6 |
| `boat` | shore, the boat scene, the menu | hull from boxes | 1.6 × 0.8 × 4.2 |
| `lantern` | the boat's bow, in the trees, the traveler's pack | a small box with a light | 0.25 × 0.4 × 0.25 |
| `signpost` | the fork | post + two boards | 0.4 × 2.3 × 0.4 |
| `cabin` | the yard | log walls, gable roof, porch, door frame, window | 4.9 × 4.2 × 5.2 |
| `door` | the cabin's front (hinged on the left) | a plank door | 0.9 × 2.0 × 0.08 |
| `door_locked` | the cabin's back wall | a plank door | 0.9 × 2.0 × 0.08 |
| `window` | the cabin's front-left | frame | 0.9 × 0.9 × 0.1 |
| `stove` | inside, back-left | box + pipe | 0.7 × 1.0 × 0.6 |
| `bed` | inside, left wall | frame + mattress | 0.9 × 0.5 × 2.0 |
| `table` | inside, centre | top + four legs | 1.2 × 0.75 × 0.8 |
| `chair` | inside ×2, the kitchen ×2 | seat + back + legs | 0.45 × 0.9 × 0.45 |
| `shelf` | inside, right wall high | plank with things on it | 1.2 × 0.3 × 0.25 |
| `lamp` | inside, on the table | an oil lamp | 0.2 × 0.35 × 0.2 |
| `clock` | inside, over the door | a round wall clock | 0.4 × 0.4 × 0.08 |
| `photo_wall` | inside, right wall | a quad with the photographs | 2.6 × 2.0 × 0.02 |
| `hatch` | inside, floor | a lid with a ring | 1.0 × 0.06 × 1.0 |
| `well` | behind the cabin | a ring of stones | 1.4 × 0.9 × 1.4 |
| `hat` | posts around the yard | a nailed hat | 0.4 × 0.3 × 0.4 |
| `fire` | the road | logs; the flame is a light | 1.0 × 0.4 × 1.0 |
| `bread` | the road, the kitchen | a loaf | 0.3 × 0.15 × 0.2 |
| `sandwich` | the cabin's step | on a plate | 0.25 × 0.08 × 0.2 |
| `bag` | the boat | his bag | 0.5 × 0.4 × 0.3 |
| `gate` | the end of the road | two posts and a lintel, HEAVEN on it | 4 × 4 × 0.4 |
| `castle_far` | beyond the gate, unlit | a black silhouette | 40 × 40 × 40 |
| `guide` | the boat, the road | figure, robed | 0.6 × 1.85 × 0.6 |
| `old_man` | inside | figure, small | 0.5 × 1.3 × 0.5 |
| `traveler` | the road | figure with a pack | 0.6 × 1.7 × 0.6 |
| `dog` | the fork, the road, the kitchen | a low figure | 0.4 × 0.6 × 1.0 |
| `plane_cabin` | the plane | fuselage, floor, bins, windows, door | 3.4 × 2.2 × 30 |
| `seat` | the plane, rows of them | airline seat, AIRLINE blue | 0.5 × 1.1 × 0.6 |
| `belt_sign` | the plane, over the aisle | a lit sign | 0.3 × 0.15 × 0.05 |
| `boarding_pass` | in his hand | a card | 0.2 × 0.08 × 0.002 |
| `passenger`, `attendant` | the plane | figures, seated / standing | 0.5 × 1.2 / 1.7 × 0.5 |
| `kitchen` | the dream | walls, counter, window | 4 × 2.6 × 4 |
| `kitchen_table`, `kitchen_chair` | the dream | | 1.2 × 0.75 × 0.8, 0.45 × 0.9 × 0.45 |
| `her` | the dream, at the counter, back turned | figure | 0.5 × 1.65 × 0.5 |
| `jacket` | the dream, on the chair | a jacket, not his size | 0.5 × 0.6 × 0.3 |
| `plate` | the dream ×2 | | 0.28 × 0.02 × 0.28 |
| `moon` | the sky | drawn at runtime; a `moon.png` (512², face on transparent) replaces it | |

Figure placeholders are an unlit dark capsule. Real figures follow art-direction rule 9: the Guide
and the people on the plane wear white face masks, her back is turned, the traveler's face is in
her hood's shadow, and only the old man shows a face.

Every model is graded (`tools/forge/grade.py`: roughness at least 0.7, colour 20% toward grey)
after the forge; `meshy.py` grades its figures itself. Smoke fails a model that isn't graded, and
a rigged figure that isn't measured in metres.


## Ground cover slots (added 2026-09-10)

`Scatter.make()` puts these on the forest floor by the hundred; none of them block. A glTF named
for the slot replaces every instance at once, exactly like the trees.

| Slot | What it is | Rough size |
|---|---|---|
| `stump` | cut or snapped, a pale ring on top | 0.42 x 0.55 |
| `log` | a fallen trunk lying along its length | 0.32 x 3.4 |
| `fern` | three low flattened fronds | 0.75 x 0.5 |
| `rock_c` | a stone, already a slot | 0.55 x 0.45 |

The four tree slots are now four **silhouettes**, not four seeds — `tree_a` a tall narrow spire,
`tree_b` squat and broad, `tree_c` a dead snag with no canopy, `tree_d` a leaner. Model them as
four different trees; `tests/smoke.gd` asserts they stay distinct.
