# Godot 4.7 import, animation and web-export pipeline for .glb/.fbx models

Method note: docs.godotengine.org, godotengine.org and forum.godotengine.org were blocked by the network proxy in this session. The official docs were read from their source repo instead (github.com/godotengine/godot-docs, `master` branch). Exact import-option names and defaults were read from the engine source (github.com/godotengine/godot, `master`). Engine `master` currently reports **4.8-dev** ([version.py](https://github.com/godotengine/godot/blob/master/version.py)). Everything below therefore reflects the docs and code *at or slightly after* 4.7. I found nothing suggesting the cited behaviour changed between 4.4 and 4.7, but I could not diff against the 4.7-stable tag. The 4.7 release notes could not be read directly (see Gaps).

URL shorthand: `DOCS` = `https://github.com/godotengine/godot-docs/blob/master/tutorials`, `SRC` = `https://github.com/godotengine/godot/blob/master`. The links below are written out in full.

---

## 1. glTF vs FBX in Godot 4.3+ (ufbx, recommended format, materials/textures)

### Takeaway
Use **glTF 2.0 binary (.glb)** as the canonical format; the docs mark it "(recommended)". FBX is imported natively through **ufbx** by default since 4.3, with no external tool needed, so Mixamo/AccuRig .fbx files work directly. Converting everything to .glb still gives one consistent pipeline, and it is required for the `user://` runtime path when files must also be *saved*. For textures, use **Embedded Texture Handling = Extract Textures** so each texture gets its own import settings (VRAM compression, size limit).

### Cited Findings
- Supported scene formats: glTF 2.0 (.gltf/.glb) is marked **"(recommended)"**. .blend works by calling Blender's glTF exporter, and needs Blender installed. DAE and OBJ are also supported (OBJ has no skeletons, animation, UV2 or PBR). FBX is supported "via the ufbx library". The older FBX2glTF workflow "requires installing an external program that links against the proprietary FBX SDK, so we recommend using the default ufbx method" — [Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)
- "By default any FBX file added to a Godot project in Godot 4.3 or later will use the ufbx import method." Files first added in 4.2 or earlier keep using FBX2glTF until you switch the importer to `ufbx` in their import settings. FBX import can be turned off with **Filesystem > Import > FBX > Enabled** — [Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)
- Import dock, **FBX** section: **Importer** (ufbx or FBX2glTF; "FBX2glTF is not recommended unless you have a specific reason"), **Allow Geometry Helper Nodes**, and **Embedded Texture Handling**. The **glTF** section has the same Embedded Texture Handling option — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Embedded Texture Handling modes:
  - **Discard All Textures**: use this to set up materials manually.
  - **Extract Textures**: "extracts textures to external images, resulting in smaller file sizes and more control over import options".
  - **Embed as Basis Universal** and **Embed as Uncompressed**: keep the textures inside the imported scene, with and without VRAM compression respectively.
  — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- In a .glb, "the textures are part of the object's material file". Separate .gltf+.bin+textures is only needed for text diffs, or when the textures must live outside the material — [Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)
- Blender export pitfalls:
  - Blender leaves backface culling off on materials by default, so Godot materials import with cull mode **Disabled**, which "can decrease performance". Enable **Backface Culling** in Blender and re-export.
  - Models with blend shapes need **Data > Armature > Export Deformation Bones Only** enabled, or shading is incorrect.
  — [Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)
- Runtime loading: `GLTFDocument` + `GLTFState` (`append_from_file()` then `generate_scene()`) load glTF in exported projects; .glb "should be preferred as it's faster to write and smaller". "Since Godot 4.3, FBX scenes can also be loaded (but not saved) at runtime using the FBXDocument and FBXState classes" — [Runtime file loading and saving](https://github.com/godotengine/godot-docs/blob/master/tutorials/io/runtime_file_loading_and_saving.rst)
- The same page warns: "Do **not** use this runtime loading approach to load resources that are part of the project, as it's less efficient and doesn't allow benefiting from Godot's resource handling functionality" — [Runtime file loading and saving](https://github.com/godotengine/godot-docs/blob/master/tutorials/io/runtime_file_loading_and_saving.rst)
- Editor import does two extra steps that runtime import does not. After the glTF becomes a Godot scene, "the ResourceImporterScene class is used to apply additional import settings, including settings you set through the Import dock and the Advanced Import Settings dialog. This is then saved as a Godot scene file, which is what gets used when you run/export your game" — [Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)
- `.blend` import "is also not available on the Android and web editors" — [Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)

### Inferences
- For the project's `load("res://assets/models/<slot>.glb")` path: that call returns the **imported** PackedScene, with LODs, shadow meshes, VRAM-compressed textures, BoneMap retargeting and post-import scripts already applied. The `user://` path through `GLTFDocument` gets **none** of the ResourceImporterScene steps (these follow from the docs' description of the two pipelines). Expect `user://` models to have no generated LODs, no retargeting and probably uncompressed textures, and budget them more conservatively on web.
- Mixamo, AccuRig and most AI generators output FBX or GLB. ufbx makes FBX usable directly, so converting to GLB is optional. Making **.glb the single slot format** still keeps editor and runtime (`GLTFDocument`) behaviour aligned. It also avoids FBX-specific quirks such as unit scale and helper nodes (the "Allow Geometry Helper Nodes" option exists for this).
- Prefer **Extract Textures** for hero assets. This lets you set per-texture VRAM compression, **Process > Size Limit** (important for the web) and normal-map mode. "Embed as Basis Universal" is a reasonable one-click option for many small props.

### Gaps
- I could not confirm whether `GLTFDocument` at runtime can VRAM-compress or Basis-encode images (a `GLTFState` image-handling setting may exist). Treat this as unverified.
- I found no official statement on ufbx bugs specific to 4.7. Community reports of Mixamo FBX scale or orientation problems under ufbx were not verified (the forum was blocked).

---

## 2. Import settings: Advanced Import dialog, root type, LODs, shadow meshes, UV2, collisions, compression, import scripts

### Takeaway
The per-file **Import dock** controls scene-wide options such as `meshes/generate_lods` and `meshes/create_shadow_meshes`. The **Advanced Import Settings** dialog (double-click the file) adds per-node, per-mesh, per-material and per-animation options, and holds the skeleton's **Retarget** section. Name suffixes (`-col`, `-colonly`, `-convcolonly`, `-occ`, `-noimp`, `-loop`, and others) automate collision and occluder setup from the DCC tool. An `EditorScenePostImport` script, set per file under **Import Script > Path**, can automate anything else per slot.

### Cited Findings
- Three interfaces: the **Import dock**, the **Advanced Import Settings** dialog ("double-clicking the 3D scene in the FileSystem dock or by clicking the Advanced… button"; allows "per-object options … and preview models and animations"), and **import hints** (name suffixes) — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Exact scene import option keys in the engine source:
  - `nodes/root_type`, `nodes/root_name`, `nodes/apply_root_scale`, `nodes/root_scale`, `nodes/root_script`, `nodes/import_as_skeleton_bones` (default false), `nodes/use_name_suffixes`, `nodes/use_node_type_suffixes`
  - `meshes/ensure_tangents`, `meshes/generate_lods`, `meshes/create_shadow_meshes`, `meshes/light_baking`, `meshes/lightmap_texel_size`, `meshes/force_disable_compression` (default false)
  - `skins/use_named_skins`
  - `animation/import`, `animation/fps`, `animation/trimming`, `animation/remove_immutable_tracks`
  — [resource_importer_scene.cpp](https://github.com/godotengine/godot/blob/master/editor/import/3d/resource_importer_scene.cpp)
- **Root Type**: "Using node types that inherit from Node3D is recommended." **Apply Root Scale**: applies Root Scale to the meshes and animations themselves, keeping the root node's scale at (1,1,1) — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- **Generate LODs**: "generates lower detail variants of the mesh which will be displayed in the distance". Disabling it reduces file size and import time — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst). LODs are generated with the meshoptimizer library — [Mesh LOD](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/mesh_lod.rst)
- The LOD warning: "The mesh LOD generation process is not perfect, and may occasionally introduce rendering issues (especially in skinned meshes)". It can be disabled per file or per mesh — [Mesh LOD](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/mesh_lod.rst)
- LOD threshold: project setting **Rendering > Mesh LOD > LOD Change > Threshold Pixels** (default 1 px, "tuned to look perceptually lossless"). It can be changed at runtime with `get_tree().root.mesh_lod_threshold = 4.0` — [Mesh LOD](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/mesh_lod.rst)
- **Create Shadow Meshes**: welds vertices to reduce shadow-pass bandwidth. It "doesn't support using a lower detail level than the source mesh (but shadow rendering will make use of LODs when relevant)" — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- **Light Baking = Static Lightmaps** sets GI mode to Static and **generates UV2 on import**. **Lightmap Texel Size** controls the resolution — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Animation import: **FPS** ("usually not much benefit in going above 30 FPS"), **Trimming**, **Remove Immutable Tracks** (both reduce size and memory) — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Import script: `@tool extends EditorScenePostImport` with `func _post_import(scene): ... return scene`. The returned scene "**must** be returned (even if the scene can be entirely different)". Set it under the Import dock's **Import Script > Path** — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Scene inheritance allows local edits to an imported scene. You can add nodes but not delete base nodes or edit subresources — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Name suffixes (usable with `-`, `$` or `_`; case-insensitive):
  - `-col`: child static body with a trimesh shape
  - `-convcol`: convex shape
  - `-colonly`: removes the mesh and creates a StaticBody3D
  - `-convcolonly`: convex decomposition, mesh removed
  - `-occ` / `-occonly`: Occluder3D
  - `-navmesh`, `-rigid`, `-vehicle`, `-wheel`
  - `-noimp`: skip the node
  - `loop` / `cycle` on an animation name: sets the loop flag
  - `-alpha` / `-vcol` on materials
  The docs add: "When possible, try to use a few primitive collision shapes instead of triangle mesh or convex shapes" — [Node type customization](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.rst)
- Suffixes can be turned off with `nodes/use_node_type_suffixes=false` or `nodes/use_name_suffixes=false`. "For an import workflow that works at runtime, gives more predictable results … consider setting these options to false and using GLTFDocumentExtension instead" — [Node type customization](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.rst)

### Inferences
- Suggested per-slot defaults:
  - **Props and furniture**: generate_lods ON, create_shadow_meshes ON, Extract Textures, `-colonly`/`-convcolonly` or primitive collision hulls authored in Blender.
  - **Interior shell** (if baking lightmaps): light_baking = Static Lightmaps.
  - **Rigged characters and the dog**: generate_lods ON but check for artefacts (the docs flag skinned-mesh issues); animation FPS 30; trimming ON.
- Downloaded models rarely carry the naming suffixes. A post-import script keyed on the file path (for example `assets/models/tree_*.glb`) can add collision shapes, set `visibility_range_end`, set `cast_shadow`, or swap materials. `.import` files are plain text, so per-slot import settings can also be templated by copying them.
- `meshes/force_disable_compression` defaults to false, so vertex attribute compression is on unless disabled. Consider disabling it only if precision artefacts appear on very large meshes. This is not verified against an official statement of what the compression does in 4.7.

### Gaps
- I could not fetch the Advanced Import Settings page ([advanced_import_settings.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/advanced_import_settings.rst) was not downloaded). Per-mesh LOD normal-split/merge-angle options and per-mesh "Save to File" are therefore not documented here.

---

## 3. Skeletal animation: Mixamo, BoneMap/SkeletonProfileHumanoid, Rest Fixer, animation libraries, root motion, AnimationTree, sharing, pitfalls

### Takeaway
The pipeline, in order:
1. Import each humanoid in the Advanced Import dialog.
2. Select its Skeleton3D and create a **BoneMap** with **SkeletonProfileHumanoid**. Auto-mapping recognises Mixamo names.
3. Leave the Rest Fixer defaults on. `retarget_method` defaults to **Overwrite Axis**; enable **Fix Silhouette** for A-pose rigs.
4. Import animation-only files (Mixamo "without skin" FBX/GLB) in **Animation Library** import mode with the same BoneMap and all **Remove Tracks** options enabled.
5. Add those libraries to each character's AnimationPlayer or AnimationTree.

Since 4.4 there is also `retarget_method = Use Retarget Modifier`, which keeps the original bone rests and retargets at runtime through **RetargetModifier3D**.

### Cited Findings
- Why retargeting is needed: Godot's bone transform tracks include the bone rest ("In Godot 4, [Bone Pose] includes Bone Rest"). Sharing animations "is necessary to match Bone Rests as well as Bone Names" — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- Setup: select the Skeleton3D in the Advanced Import dialog, then **Retarget > bone_map**, then a new BoneMap with **SkeletonProfileHumanoid**. "auto-mapping will be performed when the SkeletonProfile is set". Bad mappings show as magenta/red buttons and do not block import. "The auto-mapping uses pattern matching for the bone names" — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- Exact retarget option keys and defaults from source:
  - `retarget/rest_fixer/apply_node_transforms` = true
  - `retarget/rest_fixer/normalize_position_tracks` = true
  - `retarget/rest_fixer/reset_all_bone_poses_after_import` = true
  - `retarget/rest_fixer/retarget_method`, enum `None, Overwrite Axis, Use Retarget Modifier`, default **1 = Overwrite Axis**
  - `retarget/rest_fixer/keep_global_rest_on_leftovers` = true
  - `retarget/rest_fixer/copy_bone_skin_scale` = true
  - `retarget/rest_fixer/use_global_pose` = true
  - `retarget/rest_fixer/original_skeleton_name` = "OriginalSkeleton"
  - `retarget/rest_fixer/fix_silhouette/enable` = false
  - `fix_silhouette/filter`, `fix_silhouette/threshold` = 15, `fix_silhouette/base_height_adjustment` = 0.0
  — [post_import_plugin_skeleton_rest_fixer.cpp](https://github.com/godotengine/godot/blob/master/editor/import/3d/post_import_plugin_skeleton_rest_fixer.cpp)
- Other retarget keys:
  - `retarget/remove_tracks/except_bone_transform`, `retarget/remove_tracks/unimportant_positions`, `retarget/remove_tracks/unmapped_bones` — [post_import_plugin_skeleton_track_organizer.cpp](https://github.com/godotengine/godot/blob/master/editor/import/3d/post_import_plugin_skeleton_track_organizer.cpp)
  - `retarget/bone_renamer/rename_bones`, `retarget/bone_renamer/unique_node/make_unique`, `.../skeleton_name` — [post_import_plugin_skeleton_renamer.cpp](https://github.com/godotengine/godot/blob/master/editor/import/3d/post_import_plugin_skeleton_renamer.cpp)
- **Remove Tracks** options:
  - "If you import resources as an AnimationLibrary that will be shared, we recommend to enable these options". For a scene with animated accessories they can stop the accessories from animating.
  - **Unimportant Positions** removes position tracks other than Root and Hips. If it is disabled, "the animation may change the body shape unpredictably".
  — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- **Bone Renamer** renames mapped bones to profile names. **Unique Node** makes the Skeleton a unique-name node so "animation track paths [are] unified independent of the scene hierarchy" — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- SkeletonProfileHumanoid reference pose:
  - T-pose
  - facing +Z (right-handed, Y-up)
  - no node transform on the skeleton
  - +Y points from parent joint to child joint
  - +X rotation bends a joint like a contracting muscle
  — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- **Apply Node Transform** fixes rigs exported without "Apply Transform" (it "may have a negative effect" if the scene contains non-skeleton objects).
- **Normalize Position Tracks** divides position tracks by Hips height and stores that height as Skeleton `motion_scale`, which prevents foot sliding when sharing animations between characters of different heights.
- **Overwrite Axis** is "the most important option for sharing animations in Godot 4" but "can produce horrible results if the original Bone Rest set externally is important".
- **Fix Silhouette** "does not need to be enabled for T-pose models, but should be enabled for A-pose models". Feet may come out badly depending on heel height; add foot bones to the `filter` array, and use `base_height_adjustment` for bent knees.
  — all four from [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- **RetargetModifier3D** (added in 4.4): "A modifier to transfer parent skeleton poses (or global poses) to child skeletons in model space with different rests" — [RetargetModifier3D.xml](https://github.com/godotengine/godot/blob/master/doc/classes/RetargetModifier3D.xml). It "allows users to retarget animations without discarding the original bone rests set in the external DCC" — [RetargetModifier3D docs 4.4](https://docs.godotengine.org/en/4.4/classes/class_retargetmodifier3d.html) (via search snippet)
- Animation-only import: set the import mode to **Animation Library** in the Import dock, then Reimport and restart the editor. The file becomes an `AnimationLibrary` that "can then be referenced in an AnimationPlayer node", which lets "one set of animations [serve] several characters". There is also an **animation filter script** syntax (`@+*_Loop`, `+*`, `-Skeleton:*Control`) for keeping or dropping tracks — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)
- Blending: "for humanoid models, it is preferable to import them in a T-pose", because blending takes the shortest rotation path from the bone rests — [Using AnimationTree](https://github.com/godotengine/godot-docs/blob/master/tutorials/animation/animation_tree.rst)
- Root motion:
  - Select the root bone as the *root motion track*. This "will cancel the bone transformation visually (the animation will stay in place)".
  - Read the motion with `animation_tree.get_root_motion_position()`, `get_root_motion_rotation()`, `get_root_motion_scale()` and the `*_accumulator()` variants, then feed it to `CharacterBody3D.move_and_slide`.
  - A `RootMotionView` tool node previews it.
  — [Using AnimationTree](https://github.com/godotengine/godot-docs/blob/master/tutorials/animation/animation_tree.rst)
- 4.6 added `IKModifier3D` built on SkeletonModifier3D, with TwoBoneIK3D, SplineIK3D, FABRIK3D, CCDIK3D and JacobianIK3D plus twist constraints — [Godot 4.6 release page](https://godotengine.org/releases/4.6/) (via search snippet; page not directly fetched)
- Community resources:
  - A ready-made **Mixamo BoneMap.tres** — [catprisbrey/Godot4-OpenAnimationLibraries](https://github.com/catprisbrey/Godot4-OpenAnimationLibraries/blob/main/BoneMaps/Mixamo%20BoneMap.tres)
  - Ready-to-use Mixamo animation libraries — [Godot4-MixamoLibraries forks](https://github.com/jwelchgames/Godot4-MixamoLibraries)
  - A plugin that adds a "Retarget Mixamo Animation" right-click option for FBX files and sets import settings automatically — [RaidTheory/Godot-Mixamo-Animation-Retargeter](https://github.com/RaidTheory/Godot-Mixamo-Animation-Retargeter)
  - The usual cause of failed retargets is an incorrect bone map on either the source animation or the target model — [Godot forum thread](https://forum.godotengine.org/t/retargeting-mixamo-animations-fails/39619) (search snippet only)

### Inferences
- **Recommended Mixamo, AccuRig and MakeHuman flow for 4.7:**
  1. Save **one shared BoneMap .tres per rig family**: Mixamo, AccuRig/CC, MakeHuman (game_engine rig) and AI-generator rigs, which are often Mixamo-compatible.
  2. Apply that BoneMap to every character file and every animation file of the family.
  3. With the default Overwrite Axis, all mapped skeletons end up with normalised rests and profile bone names (if Rename Bones is on), so one AnimationLibrary plays on all of them.
- If Overwrite Axis breaks a particular model, try `retarget_method = Use Retarget Modifier`. This keeps the original rests; the importer builds an OriginalSkeleton plus a RetargetModifier3D (see `original_skeleton_name`). This is inferred from the option names; verify on the actual models.
- **Mixamo pitfalls** (practitioner knowledge, not verified in this session):
  - Bone names carry a `mixamorig:` prefix, which Godot's auto-mapper generally handles. Godot may sanitise `:` in node paths.
  - Mixamo FBX is in centimetres. ufbx should convert units, but if a model comes in 100x too large or small, fix it with Root Scale + Apply Root Scale or re-export via Blender.
  - Download animation-only clips "Without Skin" to save size, and tick "In Place" for locomotion unless you want root motion.
  - Mixamo rigs have no separate Root bone; translation lives on Hips. For root motion you would set `root_motion_track` to the Hips position track (`%GeneralSkeleton:Hips` after Rename + Unique Node). This also swallows vertical hip bob, so in-place clips plus code-driven movement are simpler for a solo developer.
  - Twisting or candy-wrapper forearms usually come from bad mapping or bone roll differences. Check the BoneMap, and try Fix Silhouette on A-pose rigs.
- AccuRig and MakeHuman exports are often in **A-pose**. Enable Fix Silhouette on those and filter the feet if needed. Mixamo characters are T-pose.
- `root_motion_track` is a property of AnimationMixer, the shared base of AnimationPlayer and AnimationTree since 4.2 (from memory; the class reference was not fetched). The docs page shows the AnimationTree API.
- AnimationTree: use an `AnimationNodeStateMachine` root with a `BlendSpace1D` (idle→walk→run by speed) and one-shot nodes for interactions. Share libraries by adding the same `AnimationLibrary` resource to each character's AnimationPlayer. Skeleton track paths only match if Unique Node / Rename Bones make them consistent.

### Gaps
- I did not fetch the official AnimationTree StateMachine/BlendSpace sections in detail. The file was downloaded, but only the root-motion section was reviewed.
- I found no authoritative 4.7-specific bug list for ufbx + Mixamo. Forum and GitHub issue pages were blocked or not fetched.
- I have not verified whether `nodes/import_as_skeleton_bones` (which exists in source, default false) is needed for animation-only files whose rig comes through as plain nodes. It appears aimed at exactly that case, but the doc text was not read.

---

## 4. Quadruped animations (rigged dog)

### Takeaway
Godot ships only the **SkeletonProfileHumanoid** preset. For the dog, **leave `retarget/bone_map` empty**: keep the original skeleton and rests, and use animations authored on the same rig, whether embedded in the .glb or in an AnimationLibrary imported from files with identical bone names and rests. To share animations across several dog rigs, export a custom **SkeletonProfile** and build BoneMaps against it.

### Cited Findings
- "If you need a profile that is different from SkeletonProfileHumanoid, you can export a SkeletonProfile from the editor by selecting a Skeleton3D and using the **Skeleton3D** menu in the 3D viewport's toolbar" — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- Without matching rests, animations cannot be shared by name alone: "you can't share animations between multiple Skeletons just by using the same bone names" — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- Remove-Tracks options need a bone map, and they strip unmapped-bone and non-root position tracks. They are recommended for shared libraries but "should be disabled in some cases" — [Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)

### Inferences
- Single-dog workflow: import the dog .glb with all its clips (walk, trot, sit, idle), with no BoneMap and generate_lods verified. If more clips arrive later as separate files exported from the **same rig**, import them as an Animation Library. Because the rests are identical, the tracks apply directly.
- A custom quadruped profile is only worth building if several dog or animal rigs from different sources must share clips. This is extra work for a solo developer.
- Tail and ear secondary motion can use `SpringBoneSimulator3D`/`LookAtModifier3D` (4.4+) or the 4.6 IK modifiers. Not verified in this session.

### Gaps
- I found no official or community guide specifically on quadruped retargeting in Godot 4.x, and did not search for one within the budget.

---

## 5. Web export performance (GL Compatibility, no threads)

### Takeaway
The web runs **only on Compatibility (WebGL 2)**. In a web build:

- There is **no automatic instancing**, so use **MultiMesh** for forests.
- **Occlusion culling is compiled out** of web templates (the raycast/Embree module is disabled), so OccluderInstance3D does nothing there.
- **Mesh LOD and visibility ranges do work**.
- Lights are limited to **8 omni/spot per mesh**, and shadowed lights are multi-pass.
- Lightmaps render but must be baked on desktop.
- Textures should be ≤ **4096** (use Size Limit), with VRAM compression for both desktop (S3TC) and mobile (ETC2) enabled in the export, or Basis Universal.
- Serve `.wasm`/`.pck` with gzip or Brotli. WASM SIMD is on by default since 4.5.

### Cited Findings
- "Godot 4 can only target WebGL 2.0 (using the Compatibility rendering method). Forward+/Mobile are not supported on the web platform … Godot currently does not support WebGPU". Safari has extra WebGL2 issues — [Exporting for the Web](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_web.rst)
- Single-threaded export (since 4.3) is "the preferred and now default way", but "is not as performant as the multi-threaded export". Web audio defaults to **Sample** playback, which does not support AudioEffects or reverb/doppler — [Exporting for the Web](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_web.rst)
- "If you plan to use VRAM compression make sure that **VRAM Texture Compression** is enabled for the targeted platforms (enabling both **For Desktop** and **For Mobile** will result in a bigger, but more compatible export)" — [Exporting for the Web](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_web.rst)
- Texture compression:
  - VRAM Compressed = "S3TC, BPTC or ETC2 depending on platform".
  - With High Quality off (the default), Godot uses "S3TC compression on desktop platforms and ETC2 on mobile/web platforms". "When using the Compatibility renderer, [High Quality] is always considered disabled", so there is no BPTC/ASTC in Compatibility.
  - **Basis Universal** "encodes the texture to a format that can be transcoded to most GPU-compressed formats at load-time. This provides very small files … at the cost of lower quality compared to VRAM Compressed and slow compression times. VRAM usage is usually the same as VRAM Compressed."
  — [Importing images](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_images.rst)
- VRAM compression ratio is 4:1 (6:1 for opaque S3TC). **Process > Size Limit** can "avoid issues with textures not displaying on mobile/web platforms (as these usually can't display textures larger than 4096×4096)" — [Importing images](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_images.rst). Mobile GPUs are "typically limited to 4096×4096 textures"; desktops may not support textures larger than 8192 — [3D rendering limitations](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/3d_rendering_limitations.rst)
- Automatic instancing "is only implemented in the Forward+ renderer, not Mobile or Compatibility". MultiMesh "allows the drawing of many thousands of objects at very little performance cost" — [Optimizing 3D performance](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/optimizing_3d_performance.rst)
- Skinning: "Animation and vertex animation such as skinning and morphing can be very expensive on some platforms. You may need to lower the polycount considerably for animated models, or limit the number of them on screen". It suggests reducing the animation rate for distant or occluded meshes using `VisibleOnScreenEnabler3D`/`VisibleOnScreenNotifier3D` — [Optimizing 3D performance](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/optimizing_3d_performance.rst)
- Baked lighting: set omni and spot lights to bake mode **Static** and keep the DirectionalLight3D **Dynamic** as a "good balance" — [Optimizing 3D performance](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/optimizing_3d_performance.rst)
- Compatibility renderer limits:
  - Omni and spot lights: "8 per mesh. Can be increased". "Lights with shadows use a multi-pass approach and less accurate blending".
  - ReflectionProbe: 2 per mesh.
  - LightmapGI: "Rendering of baked lightmaps is supported. Baking requires hardware with RenderingDevice support".
  - Not supported: VoxelGI, SDFGI, SSIL, SSAO, volumetric fog, decals, depth of field, FXAA/TAA, particle trails, subsurface scattering.
  - Supported: MSAA 3D, glow, depth/height fog.
  - Color precision RGBA8 (LDR).
  — [Renderers overview](https://github.com/godotengine/godot-docs/blob/master/tutorials/rendering/renderers.rst)
- **Occlusion culling on web**: `platform/web/detect.py` sets `"module_raycast_enabled": False` — [detect.py](https://github.com/godotengine/godot/blob/master/platform/web/detect.py). The occlusion culling rasteriser uses Embree, from that module — [Occlusion culling](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/occlusion_culling.rst). A search snippet from the official web demos page states "occlusion culling is disabled by default in web builds to decrease binary size" — [Official Godot demos exported to Web](https://godotengine.github.io/godot-demo-projects/) (snippet only; page blocked)
- **Mesh LOD in Compatibility**: the GLES3 driver uploads per-LOD index buffers (`"Mesh index buffer LOD[" + itos(i) + "]"`), so the auto-generated LODs are used there — [gles3 mesh_storage.cpp](https://github.com/godotengine/godot/blob/master/drivers/gles3/storage/mesh_storage.cpp)
- LOD selection uses the point of the AABB closest to the camera, so **all instances in a MultiMesh share one LOD level**. "If you have instances in a MultiMesh that are far away from each other, they should be placed in a separate MultiMeshInstance3D … frustum and occlusion culling … can't cull individual instances in a MultiMesh" — [Mesh LOD](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/mesh_lod.rst)
- Visibility ranges (HLOD):
  - They work on any GeometryInstance3D, including MultiMeshInstance3D, via **Begin/End/Begin Margin/End Margin/Fade Mode**.
  - Fade Mode **Disabled** "provides the best performance". **Self** and **Dependencies** use alpha blending and so force transparent rendering during the fade.
  - A `visibility_parent` sets up HLOD: for example, a house cluster replaced by one simplified mesh or a MultiMesh at distance.
  — [Visibility ranges](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/visibility_ranges.rst)
- Download size:
  - Server-side compression "is recommended especially for the .pck and .wasm". The wasm compresses "down to around a quarter of its original size with gzip"; consider Brotli.
  - GitHub Pages gzips on the fly. itch.io and GitLab Pages do not (GitLab supports manual precompression).
  - For faster loading, "compile an optimized export template with unused features disabled".
  — [Exporting for the Web](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_web.rst)
- Web builds use **WASM SIMD by default** since 4.5 dev 5, "meaning better performance with no changes needed" — [Godot Engine on X](https://x.com/godotengine/status/1930916531321336292)
- Blender direct import: "Skins: … 4 Influences (Compatible) imports skin data to be compatible with all renderers … All Influences (up to 8 in Godot) … may not be compatible with all renderers" — [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)

### Inferences
- **Forest plan for the web:**
  - Scatter trees into **chunked MultiMeshInstance3D nodes**, roughly one per 32–64 m grid cell. Chunking keeps frustum culling effective and lets LOD pick per chunk.
  - Give each tree species 2–3 import LODs, plus a far **billboard or impostor** MultiMesh chunk swapped in with visibility ranges (Fade Mode Disabled).
  - Use alpha-scissor leaves rather than alpha blend. Disable shadow casting on far chunks.
  - This matters more on web than desktop because Compatibility has no automatic instancing. Hundreds of individual MeshInstance3D trees cost one draw call per surface.
- **Interior plan:** no occlusion culling on web, so split the interior and exterior with visibility ranges or by toggling `visible` on room roots when the player is inside. Bake lightmaps in the Forward+ editor; they render in Compatibility. Use static omni lights and one dynamic directional light (or none indoors). Keep shadowed lights to 1–2.
- **Characters:** use 4-bone skin weights, one material per character where possible, and 1024–2048 px textures. Pause or slow the AnimationTree when a character is off-screen (VisibleOnScreenEnabler3D).
- **Texture format for the web:** enable both "For Desktop" (S3TC) and "For Mobile" (ETC2) VRAM compression in the web export preset if phones matter; this roughly doubles texture payload. Alternatively, set big textures to **Basis Universal**: one smaller payload that transcodes at load, at some quality and load-time cost. Desktop-only web can export S3TC alone.
- **Unverified rules of thumb** (not from an authoritative source; treat as starting points and profile):
  - desktop-browser web: roughly ≤ 300–500 draw calls and ≤ 1–2 M visible triangles per frame
  - mobile web: ≤ 100–200 draw calls and ≤ 200–500 k triangles
  - animated humanoids: 5–20 k triangles each
  - trees: LOD0 ≤ 5–15 k, impostor far LOD
  - total initial download ideally ≤ 50–100 MB compressed
  No official Godot numbers exist for these.

### Gaps
- I could not read the 4.7 release notes (godotengine.org was blocked), so web-specific 4.7 changes are unknown: loading, .pck streaming, Compatibility renderer improvements. A search snippet mentions 4.7 added area lights and more 3D particle control ([Godot 4.7 release page](https://godotengine.org/releases/4.7/), snippet via search); whether area lights work in Compatibility is unknown.
- I have not verified whether Basis Universal textures transcode to ETC2/S3TC/ASTC in the web build, or what that costs at load. The docs only say "most GPU-compressed formats".
- I found no official polycount or draw-call budgets for the web.
- I have not verified whether shadow meshes and LODs apply to MultiMesh shadows in Compatibility.

---

## 6. Useful free plugins and tools

### Takeaway
- **Scattering:** ProtonScatter (procedural scatter; outputs MultiMesh or instances) or Spatial Gardener (painting on arbitrary surfaces).
- **Impostors:** godot-imposter for far-tree impostors.
- **Mixamo:** community Mixamo BoneMap and retarget plugins.
- **Terrain:** Terrain3D.
- Compatibility of each plugin with 4.7 was not verified.

### Cited Findings
- **ProtonScatter**: "Godot engine addon to randomly fill an area with props or other scenes", rewritten for Godot 4. Canonical repo is on Codeberg with a GitHub mirror — [GitHub mirror](https://github.com/HungryProton/scatter), [Codeberg](https://codeberg.org/hungryproton/proton_scatter)
- **Spatial Gardener**: "A Godot plugin for painting plants and props on arbitrary 3D surfaces", with no heightmap terrain required — [GitHub](https://github.com/dreadpon/godot_spatial_gardener), [Asset Library #2037](https://godotengine.org/asset-library/asset/2037)
- **godot-imposter**: an impostor baker for Godot 4.x, exposed as an "Imposter" button in the 3D toolbar when a GeometryInstance3D is selected — [zhangjt93/godot-imposter](https://github.com/zhangjt93/godot-imposter)
- **Mixamo helpers**: the Mixamo BoneMap.tres and animation libraries in [catprisbrey/Godot4-OpenAnimationLibraries](https://github.com/catprisbrey/Godot4-OpenAnimationLibraries), and the [Godot-Mixamo-Animation-Retargeter](https://github.com/RaidTheory/Godot-Mixamo-Animation-Retargeter) plugin
- **Realtime Retarget Module** (TokageItLab), linked in the docs for keeping original rests — [realtime_retarget](https://github.com/TokageItLab/realtime_retarget)
- Official **Occlusion Culling and Mesh LOD demo** (Forward+) — [godot-demo-projects](https://github.com/godotengine/godot-demo-projects/tree/master/3d/occlusion_culling_mesh_lod)
- **Terrain3D** documents its own occlusion-culling approach — [Terrain3D docs](https://terrain3d.readthedocs.io/en/stable/docs/occlusion_culling.html)

### Inferences
- RetargetModifier3D (built in since 4.4) probably makes the external realtime_retarget module unnecessary. The module predates it.
- For a web target, check that the scatter tool outputs **MultiMeshInstance3D chunks** rather than individual instances. ProtonScatter has a MultiMesh mode; Spatial Gardener uses MultiMesh-based octree chunks. Both claims are from general knowledge, not verified here.
- `gltf-transform` (CLI) or Blender batch scripts can downscale textures and decimate AI-generated meshes before import. Tool-side details are out of scope and not verified here.

### Gaps
- Plugin compatibility with 4.7 (ProtonScatter, Spatial Gardener, godot-imposter) was not checked; review repo activity before adopting.
- I did not research dedicated LOD plugins (beyond the built-in importer LODs) or glTF validation tools for Godot.
