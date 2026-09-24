## The gallery: every Workshop model on a turntable, so a model is judged by eye and not by
## reasoning. Two views each (front three-quarter and back three-quarter) into one PNG; a figure
## gets a row per motion, sampled at a few moments of it.
##
##   tools/gallery.sh                      every slot → build/gallery/<slot>.png
##   tools/gallery.sh cabin guide dog      just these
##   tools/gallery.sh night cabin          lit by the island's night instead of the studio
##   tools/gallery.sh export               every slot → build/models/<slot>.glb, to open in Blender
extends Node

const SIZE := Vector2i(560, 560)
## sizes to build the size-driven slots at, so they are judged at the size the island uses
const SIZES := {
	"tree_a": Vector3(1.7, 9.6, 1.7), "tree_b": Vector3(2.9, 8.0, 2.9), "tree_c": Vector3(1.5, 5.6, 1.5),
	"tree_d": Vector3(2.4, 7.0, 2.4), "dead_tree": Vector3(0.32, 7.0, 0.32), "stump": Vector3(0.42, 0.55, 0.42),
	"log": Vector3(0.32, 3.4, 0.32), "fern": Vector3(0.75, 0.5, 0.75), "rock_a": Vector3(0.9, 0.7, 1.0),
	"rock_b": Vector3(1.4, 0.7, 1.0), "rock_c": Vector3(0.55, 0.45, 0.6),
	"guide": Vector3(0.6, 1.85, 0.6), "old_man": Vector3(0.5, 1.3, 0.5), "traveler": Vector3(0.6, 1.7, 0.6),
	"her": Vector3(0.5, 1.65, 0.5), "attendant": Vector3(0.5, 1.7, 0.5), "passenger": Vector3(0.5, 1.2, 0.5),
	"dog": Vector3(0.4, 0.6, 1.0),
}

var night := false
var targets: Array = []

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var export := false
	for a in args:
		match a:
			"all": targets += Workshop.slots()
			"night": night = true
			"export": export = true
			_: targets.append(a)
	if targets.is_empty():
		targets = Workshop.slots()
	if export:
		_export()
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute("build/gallery")
	await get_tree().process_frame
	for slot in targets:
		await _shoot(slot)
	get_tree().quit()

func _prop(slot: String) -> Prop:
	return Prop.make(slot, "none", SIZES.get(slot, Vector3.ONE), Color.WHITE, false)

# --- pictures ----------------------------------------------------------------------------------------
func _stage() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = SIZE
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	var we := WorldEnvironment.new()
	if night:
		we.environment = Look.environment("island")
	else:
		var e := Environment.new()
		e.background_mode = Environment.BG_COLOR
		e.background_color = Palette.FOG.darkened(0.35)
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.ambient_light_color = Palette.FOG.lightened(0.5)
		e.ambient_light_energy = 0.55
		e.tonemap_mode = Environment.TONE_MAPPER_ACES
		e.tonemap_exposure = 1.25
		if Look.has_ssao:
			e.ssao_enabled = true
		we.environment = e
	vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.light_color = Palette.MOON
	key.light_energy = 1.3 if not night else 0.6
	key.shadow_enabled = true
	key.rotation_degrees = Vector3(-38, -40, 0)
	vp.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.light_color = Palette.COLD
	rim.light_energy = 0.45
	rim.rotation_degrees = Vector3(-20, 150, 0)
	vp.add_child(rim)
	var floor_ := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	floor_.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Palette.EARTH.lightened(0.1)
	fm.roughness = 1.0
	floor_.material_override = fm
	vp.add_child(floor_)
	return vp

func _frame(vp: SubViewport, aabb: AABB, yaw_deg: float) -> Camera3D:
	var cam := Camera3D.new()
	cam.fov = 35.0
	vp.add_child(cam)
	var c := aabb.get_center()
	var r := maxf(aabb.size.length() * 0.5, 0.2)
	var dist := r / tan(deg_to_rad(cam.fov * 0.5)) * 1.05
	var yaw := deg_to_rad(yaw_deg)
	cam.position = c + Vector3(sin(yaw), 0.42, cos(yaw)).normalized() * dist
	cam.look_at(c, Vector3.UP)
	cam.far = dist * 4.0
	cam.near = 0.02
	cam.current = true
	return cam

func _aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi in Prop._meshes_under(n):
		var m: MeshInstance3D = mi
		var b := n.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out

func _shot(p: Prop, yaw: float, aabb: AABB) -> Image:
	var vp := _stage()
	vp.add_child(p.duplicate() if p.get_parent() else p)
	_frame(vp, aabb, yaw)
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return img

func _shoot(slot: String) -> void:
	var p := _prop(slot)
	var rows: Array = []      # Array of Array of Image
	if p.figure:
		for m in p.figure.motions():
			var row: Array = []
			for yaw in [35.0, 180.0 + 35.0]:
				for tt in [0.25, 0.85]:
					var q := _prop(slot)
					q.figure.play(m)
					q.figure.evaluate(tt * q.figure.period(m))
					var vp := _stage()
					vp.add_child(q)
					if m in ["sit", "row"]:
						q.position.y = q.figure.seat_height
						var bench := MeshInstance3D.new()
						var bm := BoxMesh.new()
						bm.size = Vector3(0.5, q.figure.seat_height, 0.45)
						bench.mesh = bm
						bench.position = Vector3(0, q.figure.seat_height * 0.5 - 0.02, 0)
						vp.add_child(bench)
					_frame(vp, _figure_box(q), yaw)
					for i in 4:
						await RenderingServer.frame_post_draw
					row.append(vp.get_texture().get_image())
					vp.queue_free()
			rows.append(row)
		p.free()
	else:
		add_child(p)
		var aabb := _aabb(p)
		remove_child(p)
		var row: Array = []
		for yaw in [35.0, 180.0 + 35.0]:
			var q := _prop(slot) if row.size() > 0 else p
			var vp := _stage()
			vp.add_child(q)
			_frame(vp, aabb, yaw)
			for i in 4:
				await RenderingServer.frame_post_draw
			row.append(vp.get_texture().get_image())
			vp.queue_free()
		rows.append(row)
	var w: int = (rows[0] as Array).size() * SIZE.x
	var sheet := Image.create(w, rows.size() * SIZE.y, false, Image.FORMAT_RGBA8)
	for ri in rows.size():
		var row: Array = rows[ri]
		for ci in row.size():
			var im: Image = row[ci]
			im.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(im, Rect2i(Vector2i.ZERO, SIZE), Vector2i(ci * SIZE.x, ri * SIZE.y))
	var path := "build/gallery/%s%s.png" % [slot, "_night" if night else ""]
	sheet.save_png(path)
	var m: Dictionary = Workshop.model(slot, SIZES.get(slot, Vector3.ONE))
	print("gallery %s (%s tris)" % [path, str(m.get("tris", "rigged"))])

func _figure_box(p: Prop) -> AABB:
	var h := p.figure.height
	return AABB(Vector3(-0.6, 0, -0.6), Vector3(1.2, maxf(h, 0.8), 1.2))

# --- export -------------------------------------------------------------------------------------------
func _export() -> void:
	DirAccess.make_dir_recursive_absolute("build/models")
	for slot in targets:
		var p := _prop(slot)
		add_child(p)
		var root := Node3D.new()
		root.name = slot
		add_child(root)
		var m := p.mesh_root.duplicate()
		root.add_child(m)
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		var err := doc.append_from_scene(root, st)
		if err == OK:
			err = doc.write_to_filesystem(st, "build/models/%s.glb" % slot)
		print("export build/models/%s.glb %s" % [slot, error_string(err)])
		root.queue_free()
		p.queue_free()
