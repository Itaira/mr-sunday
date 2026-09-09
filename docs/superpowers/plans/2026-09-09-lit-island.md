# The Lit Island Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the paper island with a lit, rendered 3D island (plane → boat → island → gate), a playable plane prologue, a 3D menu, and the paper kit moved to Heaven, all on Godot 4.7.2 with the web build kept.

**Architecture:** A new `scenes/world/` base (physics player, world station with environment/moon/HUD, prop slots, terrain, forest) carries every 3D scene. Story logic and the JSON line files port from the old island onto the new base with the same zone/hotspot API names. The old paper kit moves whole to `scenes/heaven/paper/` and is used by one Heaven scene at the gate.

**Tech Stack:** Godot 4.7.2 (GDScript), Forward+ on desktop, GL Compatibility on web, GitHub Actions → Vercel.

**Spec:** `docs/superpowers/specs/2026-09-09-lit-island-design.md`

## Global Constraints

- Godot 4.7.2 standard build; web export without threads; the deploy workflow is unchanged.
- `rendering_method = forward_plus`, `.mobile = mobile`, `.web = gl_compatibility`.
- Scene changes only through `SceneRouter.blink_to()` / `reset_loop_to()`.
- `GameState` rules unchanged. Fuse never shown as a number.
- Lines in JSON per scene. Hotspot labels stable: `the door`, `the lamp`, `the old man`, `the locked door`, `the bread`, `the hatch`, `the sandwich`, `the clock`, `the sign`, `the fire`, `the traveler`, `the photograph`, `the photographs`.
- Red reserved for his hands. No jump-scares, no screen shake, no glitch overlays, no chromatic aberration, no stock models.
- Placeholders visibly marked (`placeholder` in material resource name; dev bar slot list).
- Run `godot --headless --path . res://tests/smoke.tscn` before every commit; expect `errors=0`.
- Godot binary: `/Applications/Godot.app/Contents/MacOS/Godot` (alias `godot` below).

---

### Task 1: Renderer, input map, `Look` autoload

**Files:**
- Modify: `project.godot`
- Create: `scripts/autoload/look.gd`
- Modify: `tests/smoke.gd` (new checks at the top of `_ready`)

**Interfaces:**
- Produces: `Look.method: String`, `Look.has_volumetric_fog: bool`, `Look.has_ssao: bool`, `Look.environment(kind: String) -> Environment` where kind is `"island"`, `"living"`, `"paper"`; `Look.is_web: bool`.
- Input actions: `move_forward/back/left/right` (WASD + arrows), `jump` (Space), `interact` (E), `squint` (right mouse button), `ui_debug_loop` (L, kept).

- [ ] **Step 1:** Add checks to `tests/smoke.gd` `_ready` before the scene loop:

```gdscript
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method.web") == "gl_compatibility", "web falls back to compatibility")
	for a in ["move_forward", "move_back", "move_left", "move_right", "jump", "interact", "squint"]:
		check(InputMap.has_action(a), "input action " + a)
	check((InputMap.action_get_events("jump")[0] as InputEventKey).physical_keycode == KEY_SPACE, "space jumps")
	check(InputMap.action_get_events("squint")[0] is InputEventMouseButton, "the squint is the right mouse button")
	var env := Look.environment("island")
	check(env.fog_enabled and env.glow_enabled, "the island environment has fog and glow")
	check(Look.environment("living").fog_enabled == false, "the living world has no fog")
```
- [ ] **Step 2:** Run smoke; expect FAILs for the new checks.
- [ ] **Step 3:** Edit `project.godot`: `config/features=PackedStringArray("4.7", "Forward Plus")`, `[rendering]` block per constraints, `[autoload] Look="*res://scripts/autoload/look.gd"` (before GameState), input actions. Write `look.gd`:

```gdscript
## Look — what the renderer can do, and the one place every scene's Environment is built.
extends Node
var method := ""
var is_web := false
var has_volumetric_fog := false
var has_ssao := false
func _ready() -> void:
	method = RenderingServer.get_current_rendering_method()
	is_web = OS.has_feature("web")
	has_volumetric_fog = method == "forward_plus"
	has_ssao = method == "forward_plus"
func environment(kind: String) -> Environment:
	var e := Environment.new()
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	match kind:
		"island": _island(e)
		"living": _living(e)
		_: _paper(e)
	return e
```
`_island`: BG_SKY with ProceduralSkyMaterial (NIGHT top, FOG horizon), ambient from sky at low energy, fog_enabled with FOG colour and density 0.012, glow on (bloom 0.15, hdr threshold 1.0), adjustments contrast 1.08 saturation 0.9, ssao if `has_ssao`, volumetric fog if `has_volumetric_fog` (density 0.01, albedo FOG). `_living`: BG_COLOR pale, ambient light energy 1.0 from colour, no fog, glow off. `_paper`: BG_COLOR, ambient disabled.
- [ ] **Step 4:** Run smoke; expect the new checks pass and `errors=0` (old scenes still load).
- [ ] **Step 5:** Commit: `Renderer: Forward+ on desktop, Compatibility on web; Look autoload; new input map`.

### Task 2: Palette

**Files:**
- Modify: `scripts/autoload/palette.gd`
- Modify: `tests/smoke.gd`

**Interfaces:**
- Produces constants `NIGHT, FOG, MOON, COLD, SICK, TALLOW, BARK, MOSS, EARTH, STONE, PAPER, PAPER_DEEP, GRAPHITE, INK, INK_SOFT, PHOTOFADE, KITCHEN, BROWN_PAPER, AIRLINE, GREEN, RED`, `ALL`, `PAPER_ALL` (the Heaven set), `nearest()` unchanged.

- [ ] **Step 1:** Add to smoke: `check(Palette.COLD != Palette.SICK and Palette.PAPER_ALL.size() == 12, "palette has the night and the paper")`.
- [ ] **Step 2:** Rewrite the file with the values: NIGHT `0b0f1c`, FOG `1c2a44`, MOON `e8e2c4`, COLD `5aa0ff`, SICK `56d47a`, TALLOW `d9a441`, BARK `3a2b20`, MOSS `1e3a26`, EARTH `2b2a22`, STONE `4b4f55`; paper set unchanged; keep AIRLINE/GREEN for the count thread UI.
- [ ] **Step 3:** Run smoke, expect pass. Commit: `Palette: the night set, red stays reserved`.

### Task 3: Move the paper kit to Heaven

**Files:**
- Move: `scenes/island/island_station.gd` → `scenes/heaven/paper/paper_station.gd` (class_name `PaperStation`)
- Move: `scenes/island/station.tscn` → `scenes/heaven/paper/station.tscn`
- Move: `scenes/island/flat.gd`, `scenes/island/drawings/` → `scenes/heaven/paper/`
- Move: `assets/shaders/{paper,look,flat,sheet}.gdshader` stay in place (shared: the look shader is reused by the squint).
- Delete: `scenes/island/island.gd`, `scenes/island/island.tscn`, `scenes/island/boat.gd`, `scenes/island/boat.tscn` (rewritten in Tasks 7 and 9; git keeps the old ones).
- Modify: `tests/smoke.gd` (scene list: temporarily only menu, prologue, paper station), `scenes/menu/menu.gd` dev jump paths.

- [ ] **Step 1:** `git mv` the files; `sed` every `res://scenes/island/drawings/` → `res://scenes/heaven/paper/drawings/`, `res://scenes/island/flat.gd` → `res://scenes/heaven/paper/flat.gd`, `IslandStation` → `PaperStation`, `island_station.gd` → `paper_station.gd`. Delete the `.uid` files of deleted scripts.
- [ ] **Step 2:** In smoke, replace the island checks with `pass` stubs for now (they return in Task 7) and add `res://scenes/heaven/paper/station.tscn` to the instantiate list.
- [ ] **Step 3:** `godot --headless --path . --import` then smoke; expect `errors=0` and no script errors.
- [ ] **Step 4:** Commit: `Paper kit moves to scenes/heaven/paper; old island and boat removed`.

### Task 4: Player and world station

**Files:**
- Create: `scenes/world/player.gd`, `scenes/world/player.tscn`
- Create: `scenes/world/world_station.gd`, `scenes/world/world_station.tscn`
- Create: `scenes/world/lamp.gd`
- Create: `tests/world_probe.tscn` + `tests/world_probe.gd` (a minimal station used only by tests: flat ground, one wall, one hotspot, one zone)
- Modify: `tests/smoke.gd`

**Interfaces:**
- `Player` (CharacterBody3D): `camera: Camera3D`, `speed := 3.2`, `jump_speed := 4.2`, `yaw_limit := 0.0` (0 = free), `seated := false`, `can_move := true`, `func sit(seat: Node3D, yaw_limit := 70.0)`, `func stand()`, `func look(yaw_deg: float, pitch_deg := 0.0)`, `func grab_mouse(on: bool)`, `func captured() -> bool`, `signal interact_pressed`, `var yaw: float`, `var pitch: float`.
- `WorldStation` (Node3D): nodes `World` (Node3D, the scene content), `Player`, `Env` (WorldEnvironment), `Moon` (Node3D, Task 6 fills), `UI` (CanvasLayer with Strip, Subtitle, GuideLine, Aside, Choices, Hover, Cursor, Hint, Crosshair, SquintRect). API: `zone(name, centre: Vector2, radius, on_enter: Callable, rect := Rect2()) -> Zone`, `in_zone`, `zone_now`, `teleport(pos: Vector3, yaw := 0.0)`, `hotspot(node: Node3D, label: String, on_click: Callable, reach := 2.6) -> Hotspot`, `remove_hotspot(label)`, `hotspot_names()`, `poke(label)`, `hovered: Hotspot`, `say`, `say_aside`, `offer`, `offer_list`, `close_choices`, `_choose(i)` override, `wait(s)`, `load_lines(path)`, `lines`, `ambient`, `ambient_by_zone`, `light(at: Vector3, colour: Color, energy := 4.0, radius := 8.0, flicker := 0.0, shadows := false) -> Lamp`, `looking_at(pos) -> float`, `done`, `kind := "island"` (environment kind), `_build_world()`, `_opening()`, `_on_squint(on)`, `spawn_spots: Dictionary` (name → [Vector3, yaw]) for the dev bar and `#hash` jumps, `static var spawn := ""` handled in `_opening` of subclasses via `take_spawn() -> String`.
- Hotspot picking: the player's camera ray (`PhysicsRayQueryParameters3D`, length = reach, collision mask layer 2 "interact"). `hotspot()` sets the node's collision layer bit 2 on every `CollisionObject3D` under it, or adds a `StaticBody3D` with a box shape sized from the node's AABB if none exists. The hit body maps back to the hotspot through `hotspot_by_body: Dictionary`.
- Squint: `squint` action held → `GameState.squint()`, `SceneRouter.set_squint(0.5)`, `SquintRect` (a full-screen ColorRect with `look.gdshader` on a `BackBufferCopy`) fades in over 0.2 s; held > 1.6 s → `reset_loop_to(plane)`.

- [ ] **Step 1:** Write `tests/world_probe.gd`:

```gdscript
extends WorldStation
var wall_hit := 0
func _build_world() -> void:
	kind = "island"
	var g := StaticBody3D.new(); var cs := CollisionShape3D.new(); var bs := BoxShape3D.new()
	bs.size = Vector3(60, 1, 60); cs.shape = bs; cs.position.y = -0.5; g.add_child(cs); world.add_child(g)
	var w := StaticBody3D.new(); var wc := CollisionShape3D.new(); var wb := BoxShape3D.new()
	wb.size = Vector3(6, 3, 0.3); wc.shape = wb; w.add_child(wc); w.position = Vector3(0, 1.5, -4); world.add_child(w)
	var thing := MeshInstance3D.new(); thing.mesh = BoxMesh.new(); thing.position = Vector3(0, 1.0, -2.0); world.add_child(thing)
	hotspot(thing, "the thing", func(): wall_hit += 1)
	zone("here", Vector2(0, -2), 3.0, func(): GameState.set_flag("probe_here"))
```
and in smoke a `_world()` function: instantiate the probe; `teleport(Vector3(0,0,0), 0)`; `frames(3)`; check `player.yaw == 0` after 10 idle frames ("the body never turns on its own"); press W 12 frames, check `player.global_position.z < -0.05`; keep pressing W 90 frames, check `player.global_position.z > -3.7` ("the wall stops him"); teleport to `(0,0,-1.5)`, frames(3), check `zone_now == "here"` and flag set; `poke("the thing")`, check `wall_hit == 1`; check `hotspot_names() == ["the thing"]`; press jump, frames(6), check `player.global_position.y > 0.2`, frames(60), check `player.is_on_floor()`; `player.sit(thing)`, check `player.seated` and W for 10 frames does not move him; `player.stand()`.
- [ ] **Step 2:** Run smoke; expect FAIL (no WorldStation).
- [ ] **Step 3:** Write `player.gd` (mouse-look in `_unhandled_input`, `_physics_process` with gravity from `ProjectSettings.get_setting("physics/3d/default_gravity")`, `move_and_slide()`; seated mode disables movement and tweens the camera to `seat.global_position + Vector3(0, 0.55, 0)` facing the seat's `-Z`), `player.tscn` (CharacterBody3D → CollisionShape3D capsule radius 0.3 height 1.7 at y 0.85 → Camera3D at y 1.6, fov 75), `world_station.gd/.tscn` (UI nodes copied from the old `station.tscn`, without the SubViewport/Screen; a `Crosshair` Label centred; `SquintRect`), `lamp.gd` (OmniLight3D subclass with `flicker` amplitude and a noise clock in `_process`).
- [ ] **Step 4:** Run smoke; expect pass, `errors=0`.
- [ ] **Step 5:** Commit: `World station: physics player with free look and jump, ray-picked hotspots, zones, HUD`.

### Task 5: Prop slots and the models doc

**Files:**
- Create: `scenes/world/prop.gd` (class_name `Prop`)
- Create: `docs/models.md`
- Create: `assets/models/README.md`
- Modify: `tests/smoke.gd`

**Interfaces:**
- `Prop.make(model_name: String, placeholder: String, size := Vector3.ONE, colour := Color.WHITE, interact := false) -> Prop` (static). Placeholders: `box`, `cylinder`, `cone`, `tree`, `rock`, `plank`, `figure`, `none`. Instance: `is_placeholder: bool`, `model_name`, `body: StaticBody3D` (or null for `none`), `mesh_root: Node3D`. Loads `res://assets/models/<model_name>.glb` if `ResourceLoader.exists`, else builds. `Prop.registry: Array[Prop]` (static, cleared per station) for the dev bar list. Origin at the feet (y = 0 at the bottom), Y up, metres.
- `Prop.placeholder_material(colour) -> StandardMaterial3D` with `resource_name = "placeholder"`, roughness 1, no metallic.

- [ ] **Step 1:** Smoke: `var p := Prop.make("nothing_here", "box", Vector3(1,2,1), Color.RED)`; add to tree; check `p.is_placeholder`, a `MeshInstance3D` exists under it, its material `resource_name == "placeholder"`, and `p.body.get_child(0) is CollisionShape3D`. Then export a cube with `GLTFDocument` to `user://smoke_cube.glb` (`var doc := GLTFDocument.new(); var st := GLTFState.new(); doc.append_from_scene(cube_root, st); doc.write_to_filesystem(st, path)`), set `Prop.search_paths = ["user://"]` and `Prop.make("smoke_cube", "box")`, check `not p2.is_placeholder`.
- [ ] **Step 2:** Run; expect FAIL. Implement `prop.gd`. Tree placeholder: trunk cylinder (radius 0.18–0.3, height 1.6–2.4 m) + two stacked cones (canopy) with slight random skew, `MOSS` darkened; rock: a `SphereMesh` with `radial_segments 6, rings 4` scaled non-uniformly, `STONE`; figure: capsule 1.7 m, unlit black `StandardMaterial3D` (`shading_mode = UNSHADED`, albedo `INK`), no face.
- [ ] **Step 3:** Run; pass. Write `docs/models.md`: slot list (from the spec), export checklist (glTF Binary `.glb`, +Y up, metres, origin at the feet, apply transforms, one object per file, materials embedded, name = slot name), how the dev bar shows what is still placeholder. `assets/models/README.md` points there.
- [ ] **Step 4:** Commit: `Prop slots: placeholder now, glTF by name later; models doc`.

### Task 6: Terrain, forest, water, moon

**Files:**
- Create: `scenes/world/terrain.gd`, `scenes/world/forest.gd`, `scenes/world/water.gd`, `scenes/world/moon.gd`
- Create: `assets/shaders/water.gdshader`, `assets/shaders/moon.gdshader`
- Modify: `tests/smoke.gd`

**Interfaces:**
- `Terrain.make(size: Vector2, seed: int, paths: Array[PackedVector2Array], flats: Array[Rect2]) -> Terrain` (MeshInstance3D with a `StaticBody3D` + `ConcavePolygonShape3D`); `terrain.height_at(x, z) -> float`; noise `FastNoiseLite` amplitude 1.6 m, paths and flats blended to 0 within 3 m.
- `Forest.make(terrain: Terrain, count: int, exclusions: Array[Rect2], circles: Array[Vector4] (x, z, r, unused), seed) -> Forest` (Node3D with a MultiMeshInstance3D per variant and one `StaticBody3D` with a cylinder shape per trunk); `forest.count`; uses `Prop.make("tree_a".."tree_d", "tree")` meshes as the MultiMesh source (a user's `tree_a.glb` replaces every instance of that variant).
- `Water.make(size) -> MeshInstance3D` (plane, `water.gdshader`: two sine wave sets, fresnel-ish darkening, MOON specular streak).
- `Moon.make() -> Moon` (Node3D: a `MeshInstance3D` quad 60 m at distance 420 m, `moon.gdshader` with `grin: float` uniform and drool clock; a `DirectionalLight3D` child pointed from the quad at the origin). `moon.set_grin(f: float)`; `_process` reads `GameState.fuse() / 3.0` and lerps. `moon.face_texture()` draws the face into an `Image` 512² (crescent = big circle minus offset circle in MOON; eye = lid arc + slit; nose; grin polygon = wide crescent mouth; teeth = rectangles with gaps; drool = tapering polygons at the corners) unless `assets/models/moon.png` exists.

- [ ] **Step 1:** Smoke: `var t := Terrain.make(Vector2(40, 40), 7, [PackedVector2Array([Vector2(0,0), Vector2(0,-30)])], [])`; check `absf(t.height_at(0, -10)) < 0.05` ("the path is flat") and `t.height_at(15, -10) != 0.0`. `var f := Forest.make(t, 50, [Rect2(-5,-40,10,40)], [], 3)`; check `f.count == 50` and no trunk inside the exclusion. `var m := Moon.make()`; `GameState.hunger = 0.9`; frames(5); check `m.grin > 0.9`; `GameState.hunger = 0.0`.
- [ ] **Step 2:** FAIL, then implement all four. Run; pass.
- [ ] **Step 3:** Commit: `Terrain, forest, water and the moon that grins with his hunger`.

### Task 7: The island

**Files:**
- Create: `scenes/island/island.gd` (extends WorldStation), `scenes/island/island.tscn` (instance of world_station.tscn with the script)
- Modify: `scenes/island/island.json` (add per-zone `lights` arrays: `[{"at":[x,y,z],"colour":"COLD","energy":4,"radius":8,"flicker":0.3}]`)
- Modify: `tests/smoke.gd` (restore the island checks; replace `_resolve_blockers` checks with a physics walk into the cabin wall)

**Interfaces:**
- Constants kept: `C`, `CABIN_W`, `CABIN_D`, `FIRE`, `DOG_START`, `DOG_END`, `ROAD_DOG_START`, `ROAD_DOG_END`; `static var spawn`. Members tests read: `_door_open`, `subtitle`, `choices`, `zone_now`, `player`, `hotspot_names()`, `poke()`, `_choose()`, `teleport()`.
- Layout: terrain 160×200, shore at z ∈ [4, 10], water plane at y −0.3, path from (0,0) to the fork (1,−12), left branch into the wood to (−14,−32), right branch to the yard (14,−24), road from the yard to the fire (26,−46) and on to the gate (14,−100), castle silhouette at (12,0,−170) 40 m tall (`castle_far`, cone+box placeholders, unlit).
- Cabin: `Prop.make("cabin", ...)` builds walls from `plank` boxes (log courses, 0.28 m each), a doorway 0.9 wide, a window on the front-left (frame box + an emissive TALLOW quad + a `Lamp` outside), a gable roof from two rotated boxes, a porch step; interior floor and ceiling boxes; furniture props at fixed positions: `stove` (back-left, box + pipe), `bed` (left wall), `table` + 2 `chair` (centre), `shelf` (right wall, high), `lamp` (on the table hook, TALLOW light), `clock` (front wall inside, above the door), `photo_wall` (right wall: a quad with a generated grid texture of blank pale rectangles, one shifted per visit), `hatch` (floor, right of centre, SICK light beneath through a 1 cm gap), `door_locked` (back wall), `old_man` figure (left of centre, facing the wall, rotates unseen), `well` behind the cabin with SICK light rising from it, `sandwich` on the step (visit 1 only), `photograph` nailed by the door (moves per visit), hats on posts around the ring (`hat`), talismans.
- Story logic: copy every function from the old `island.gd` (in git at `ca128d2`) and adapt: `_stand(flat)` gone; `flat(...)` calls become `Prop.make` + `world.add_child` + positions; `_door` is the `door` Prop rotated on its hinge (pivot at the left jamb: the mesh is offset +0.45 in x inside the Prop); `_take_lamp` disables the lamp `Lamp` and the window light; `_hatch` swaps its lid mesh visibility; `_dog` is a `dog` figure Prop that moves when `looking_at > 30°`; `_old_man` rotates; `_guide` figure appears beside the player; the gate zone blinks to `res://scenes/heaven/gate.tscn` (Task 8) after `GameState.set_flag("gate_reached")`.
- Hints: `hint.text = "click to look   ·   WASD walks   ·   space jumps   ·   E reaches   ·   hold right mouse to squint   ·   esc frees the mouse"`.

- [ ] **Step 1:** Restore the smoke island checks from git (`git show ca128d2:tests/smoke.gd`), adapt: `isl.camera` → `isl.player.camera`; wall test: teleport to `(C.x - 1.5, 0, C.z + CABIN_D/2 + 1.0)` facing the cabin (yaw 180), hold W 60 frames, check `player.global_position.z > C.z + CABIN_D/2 + 0.2`; doorway test: teleport to `(C.x, 0, C.z + CABIN_D/2 + 1.0)` yaw 180, poke the door, hold W 60 frames, check `zone_now == "inside"`.
- [ ] **Step 2:** FAIL. Build `island.gd` in this order: `_build_world` (terrain, water, forest, moon, lights from JSON), `_build_shore`, `_build_fork`, `_build_cabin`, `_build_road`, `_build_gate`, then the ported story functions. Run smoke after each place; fix until pass.
- [ ] **Step 3:** Commit: `The island as a lit place: terrain, wood, cabin with furniture, road, gate`.

### Task 8: Heaven's gate and the shift

**Files:**
- Create: `scenes/heaven/gate.gd`, `scenes/heaven/gate.tscn` (extends PaperStation; inherits `scenes/heaven/paper/station.tscn`)
- Create: `scenes/heaven/heaven.json`
- Modify: `tests/smoke.gd`

**Interfaces:** `gate.gd` `_build_world`: `make_sea(P.BROWN_PAPER.darkened(0.42))`, `make_sky(P.INK)`, the crayon `moon.gd` flat with `grin` set from `GameState.fuse()`, the `castle.gd` flat; `_opening`: one Guide line from JSON (`"Here we are. Don't look at me like that. I drew it from what you told me."`), `wait(4)`, `GameState.complete_loop()`, `SceneRouter.reset_loop_to(MENU)`. `Engine.max_fps` untouched; the paper station's flats already step at 12 fps via the `animated` flag.

- [ ] **Step 1:** Smoke: add the gate scene to the instantiate list; in the island checks, teleport to the gate zone and check `GameState.has_flag("gate_reached")` after 3 frames.
- [ ] **Step 2:** FAIL; implement; pass. Commit: `Heaven's gate: the world turns to paper`.

### Task 9: The boat

**Files:**
- Create: `scenes/island/boat.gd`, `scenes/island/boat.tscn`; keep `boat.json`.
- Modify: `tests/smoke.gd`

**Interfaces:** extends WorldStation, `kind = "island"`; water, moon, a `boat` Prop (hull from boxes, a `lantern` at the bow: COLD Lamp), the `guide` figure at the oars facing away, the `bag` Prop at his feet (hotspot `the bag` → `_take`), the island as a dark terrain slab with the forest at z −60..−120 and one TALLOW window light; player seated via `player.sit(seat_marker, 60.0)` in `_opening`; the boat rocks: `world.rotation.z = sin(t) * 1.2°`, `position.y = sin(t*0.7) * 0.06`; on `_take` the boat turns (tween `world.rotation.y`) then `blink_to(island)`. Choices and refusal logic copied from the old boat.

- [ ] **Step 1:** Smoke: instantiate; frames(3); check `player.seated`; call `_choose(1)` then `_choose(0)`; check `GameState.has_item("bag")`.
- [ ] **Step 2:** FAIL; implement; pass. Commit: `The boat, seated on real water`.

### Task 10: The plane and the kitchen

**Files:**
- Create: `scenes/prologue/plane.gd`, `scenes/prologue/plane.tscn`, `scenes/prologue/kitchen.gd`, `scenes/prologue/kitchen.tscn`, `scenes/prologue/prologue.json`
- Delete: `scenes/prologue/prologue.gd`, `scenes/prologue/prologue.tscn` (`PROLOGUE` constants in menu, router users point to `plane.tscn`)
- Modify: `tests/smoke.gd`, `scenes/menu/menu.gd`, `scenes/world/world_station.gd` (squint reset path)

**Interfaces:**
- `plane.gd`: `kind = "living"`. `plane_cabin` Prop: floor 3.4 wide × 30 long, curved-ish walls from 6 angled boxes per side, ceiling, overhead bins, 12 rows × (2 + aisle + 2) `seat` Props in AIRLINE, windows as emissive pale quads, a `belt_sign` Prop lit, `attendant` figure at the galley, 9 `passenger` figures. `SEAT_ROW := 14`, `SEAT_LETTER := "A"` from JSON `seat`. Hotspots: `the boarding pass` (line `"14A. Window."`), every seat `"<row><letter>"` with `not yours` in the label suffix for wrong seats → `_line(L.wrong_seat)`; his seat label `"14A · yours"` → `_sit`. `_sit`: `player.sit(seat, 70)`, `say(L.belt)`, then `_passenger_watch` starts. The passenger beside (14B): `_watch`: when `looking_at(passenger) > 45°` accumulate `away_t`; when `away_t > 1.2` and `looking_at < 20°` → passenger hidden, `belt` mesh visible, `_line(L.empty)`, once. After 6 s seated: `say(L.choice_prompt)`, `offer(L.choices.window, L.choices.eyes)`; `_choose`: set flag, `close_choices`, `say(L.close)`, `wait(1.1)`, `blink_to(kitchen)`.
- `kitchen.gd`: `kind = "living"`, warm ambient (`Look.environment("living")` with `ambient_light_color` TALLOW-ish) + a TALLOW ceiling Lamp; `kitchen` Prop (room 4×4, counter, window pale), `kitchen_table`, 2 `kitchen_chair`, `her` figure at the counter, back to the player, sway tween ±2° yaw loop; `dog` figure under the table; `plate` × 2 (hers with a `bread` on it, his empty); `jacket` Prop on the far chair. Player seated at the table facing the counter. Hotspots: `her` → `_line(L.her)`, `the dog` → `L.dog`, `your plate` → `L.plate`, `the jacket` → `L.jacket` (`not your size`). After 3 distinct hotspots or 12 s: `say(L.ash)`, ash particles start (a `GPUParticles3D` of small grey quads falling, or `CPUParticles3D` on web), `wait(2)`, `blink_to(boat)`.
- Squint reset target in `world_station.gd`: `res://scenes/prologue/plane.tscn`.

- [ ] **Step 1:** Smoke: instantiate plane; frames(3); check `not player.seated`; `poke("13C · not yours")` → check `not player.seated`; `poke("14A · yours")` → frames(3) → check `player.seated`; `_choose(0)` → check `GameState.has_flag("prologue_choice_window")`. Instantiate kitchen; frames(3); check `player.seated` and `hotspot_names().has("the jacket")`; `poke("the jacket")` → check subtitle contains "size".
- [ ] **Step 2:** FAIL; implement; pass. Commit: `The plane is playable: board, find 14A, sit, the passenger, the choice; the kitchen dream`.

### Task 11: The menu

**Files:**
- Modify: `scenes/menu/menu.gd`, `scenes/menu/menu.tscn` (a `SubViewportContainer`? No: the menu becomes a `WorldStation` subclass with the UI drawn over the 3D view; the old paper ColorRect, eyes and boat drawings are removed; `eyes.gd`, `boat.gd` in `scenes/menu/` deleted)
- Modify: `tests/smoke.gd`

**Interfaces:** `menu.gd` extends WorldStation, `kind = "island"`, `_build_world`: water, a shore terrain slab, forest, moon, the boat Prop far out with its lantern, the cabin window light far up the hill; player hidden and `can_move = false`; a `Camera3D` drift: `camera.position` tweens along the shoreline over 60 s and back, looking out to sea. UI: title, buttons, options list, thud, hint as before, drawn over the world (subtitle strip hidden). `L` toggles corruption as before; corrupted: `moon.set_grin(1.0)` forced, lantern off, `weight` text. New Game → `res://scenes/prologue/plane.tscn`. `_dev_jump` hashes: `#plane #kitchen #boat #island #shore #fork #yard #inside #road #gate #gate_heaven`.

- [ ] **Step 1:** Smoke keeps instantiating the menu; add: check `menu.btn_new` exists and `menu.PROLOGUE == "res://scenes/prologue/plane.tscn"`.
- [ ] **Step 2:** Implement; pass. Commit: `The menu is the shore at night`.

### Task 12: Screenshot tool and the look pass

**Files:**
- Create: `tools/shots.gd` (extends SceneTree; `--` args: `spot=<name>` or all), `tools/shots.sh`
- Modify: whatever the pictures demand (`look.gd` fog density, light energies, `island.json` lights, tree density, moon size)

**Interfaces:** `godot --path . --script tools/shots.gd -- all` writes `build/shots/<spot>.png` for `plane, kitchen, boat, menu, shore, fork, wood, yard, inside, road, gate, gate_heaven` by loading each scene as the current scene, applying the spawn spot, waiting 30 frames, saving `get_root().get_texture().get_image()`.

- [ ] **Step 1:** Write the tool; run; view every PNG.
- [ ] **Step 2:** Tune until each spot reads: shore (moon on water, lantern, the black island), fork (two cold lanterns, the sign, the wood), wood (green light off the path, dense trunks), yard (warm window in the dark, the ring), inside (lamp, furniture, green through the hatch), road (fire warm, cold pack light), gate (castle black, green line), menu (title over the shore), plane (bright, blue seats), kitchen (warm, her back). Commit after each tuning round: `Look pass: <what changed>`.

### Task 13: Web export check

- [ ] **Step 1:** `godot --headless --path . --export-debug "Web" build/web/index.html`; serve with no-store; open `#shore` and `#inside` in Chrome (click the canvas twice); confirm fog, shadows and lights render and the console has no shader errors. If Compatibility rejects anything (e.g. `volumetric_fog`), guard it in `Look`.
- [ ] **Step 2:** Commit any guards: `Web fallback verified`.

### Task 14: Docs, bible, handoff, push

**Files:**
- Rewrite: `docs/art-direction.md`
- Modify: `docs/main.md`, `docs/scenes.md`, `docs/state-and-routing.md` (squint key), `HANDOFF.md`, `README.md` (controls, renderer), `site/index.html` (`#look` section, the squint paragraph in `#additions`, the "Island — first person, Firewatch light" line stays)
- Copy: `HANDOFF.md` → `../handoff.md`

- [ ] **Step 1:** Write them from the spec and what was built. The `#look` section: the living world (clean), the island (lit, the rules list, the moon), Heaven (the scrapbook, moved wholesale from the old text), the per-floor animation table kept.
- [ ] **Step 2:** Smoke `errors=0`; commit `Docs and bible: the lit island`; `git push origin main`; wait for the workflow; confirm `https://mr-sunday-eight.vercel.app/play/` loads.

## Self-review

- Spec coverage: renderer (T1), look rules (T1/T12), moon (T6), palette (T2), architecture (T3–T6), player/controls (T4), station API (T4), prop (T5), island layout/lights/cabin (T7), living look/plane/kitchen/seated (T10), boat (T9), menu (T11), Heaven gate (T8), testing (every task + T12/T13), docs/bible (T14). Sound: out of scope. Polaroid/tidy: out of scope.
- Names: `Prop.make`, `Terrain.make`, `Forest.make`, `Moon.make`, `player.sit/stand`, `hotspot/poke/zone/teleport` consistent across tasks.
