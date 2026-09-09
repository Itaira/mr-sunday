# Models: the slots and how to fill them

Every object in the rendered world is a **slot** (`scenes/world/prop.gd`, class `Prop`). A slot
shows a placeholder built from simple shapes until a file named `assets/models/<slot>.glb` exists;
then it shows that file. Nothing else changes. The dev bar (top-left in debug builds) counts how
many slots on the current scene still wear a placeholder.

## Export checklist (Blender)

- File → Export → glTF 2.0, format **glTF Binary (.glb)**.
- **+Y up** (the exporter's default), **metres**, apply scale and rotation before exporting.
- **Origin at the feet**: the object's origin sits on the ground plane, centred. The game places
  every slot by its feet.
- One object (or one small group) per file. Materials embedded. No cameras or lights in the file.
- Faces: the figures never have one. Keep them dark and simple.
- Name the file exactly as the slot below. Lower case, underscores.

Repeated slots (`tree_a`, `seat`, `chair`) use one mesh for every instance; the trees go into a
MultiMesh, so keep `tree_*` under ~2k triangles each.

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

Figures are placeholders of a special kind: an unlit dark capsule. They must never get a face.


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
