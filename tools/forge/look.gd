## Turntable: every model in assets/models/ (or the slots given) from two sides, into
## build/look/<slot>.png, so a model is judged by eye before it goes into a scene.
##   godot --path . res://tools/forge/look.tscn            every .glb
##   godot --path . res://tools/forge/look.tscn -- stove    just these
## A rigged figure gets a row per motion it has a clip for.
extends Node

const SIZE := Vector2i(512, 512)

func _ready() -> void:
	var slots := Array(OS.get_cmdline_user_args())
	if slots.is_empty():
		for f in DirAccess.get_files_at("res://assets/models/"):
			if f.ends_with(".glb"):
				slots.append(f.get_basename())
	DirAccess.make_dir_recursive_absolute("build/look")
	await get_tree().process_frame
	for s in slots:
		await _shoot(s)
	get_tree().quit()

func _stage() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = SIZE
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.17, 0.2)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.72, 0.8)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = e
	vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.light_energy = 1.4
	key.shadow_enabled = true
	key.rotation_degrees = Vector3(-40, -35, 0)
	vp.add_child(key)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	fl.mesh = pm
	vp.add_child(fl)
	return vp

func _frame(vp: SubViewport, box: AABB, yaw_deg: float) -> void:
	var cam := Camera3D.new()
	cam.fov = 35.0
	vp.add_child(cam)
	var c := box.get_center()
	var r := maxf(box.size.length() * 0.5, 0.2)
	var dist := r / tan(deg_to_rad(cam.fov * 0.5)) * 1.1
	var yaw := deg_to_rad(yaw_deg)
	cam.position = c + Vector3(sin(yaw), 0.45, cos(yaw)).normalized() * dist
	cam.look_at(c, Vector3.UP)
	cam.near = 0.02
	cam.far = dist * 4.0
	cam.current = true

func _snap(slot: String, yaw: float, motion: String) -> Image:
	var vp := _stage()
	var p := Prop.make(slot, "box", Vector3.ONE, Color.WHITE, false)
	vp.add_child(p)
	if motion != "" and p.actor:
		p.actor.play(motion)
		p.actor.pose_at(0.6)
	var box := Prop._local_aabb(p.mesh_root.get_child(0))
	_frame(vp, box, yaw)
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return img

func _shoot(slot: String) -> void:
	var probe := Prop.make(slot, "box", Vector3.ONE, Color.WHITE, false)
	var rows: Array = [""]
	if probe.actor:
		rows = []
		for m in Actor.ALIASES:
			if probe.actor.has_motion(m):
				rows.append(m)
		if rows.is_empty():
			rows = [""]
	probe.free()
	var sheet := Image.create(SIZE.x * 2, SIZE.y * rows.size(), false, Image.FORMAT_RGBA8)
	for ri in rows.size():
		for ci in 2:
			var im: Image = await _snap(slot, [30.0, 210.0][ci], rows[ri])
			im.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(im, Rect2i(Vector2i.ZERO, SIZE), Vector2i(ci * SIZE.x, ri * SIZE.y))
	sheet.save_png("build/look/%s.png" % slot)
	print("look build/look/%s.png %s" % [slot, str(rows)])
