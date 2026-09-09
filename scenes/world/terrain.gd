## Terrain — the ground of the island: a noise heightfield with the paths and the yard pressed
## flat, a slope into the water along the shore, vertex colours for earth, moss and sand.
class_name Terrain
extends MeshInstance3D

const P := preload("res://scripts/autoload/palette.gd")

var rect := Rect2(-80, -200, 160, 210)   ## x from, z from, width, depth (z runs negative inland)
var amplitude := 1.6
var cell := 2.0
var paths: Array = []                     ## PackedVector2Array polylines, flattened and darkened
var path_half_width := 1.6
var flats: Array = []                     ## Rect2 in xz, pressed flat (the cabin, the yard)
var shore_z := 6.0                        ## z where the sand starts sloping into the water
var shore_depth := 10.0                   ## metres of slope until the ground is under water
var seed_ := 7
var _noise := FastNoiseLite.new()
var _noise2 := FastNoiseLite.new()

static func make(rect_: Rect2, seed_v: int, paths_: Array, flats_: Array, shore_z_ := 6.0) -> Terrain:
	var t := Terrain.new()
	t.name = "Terrain"
	t.rect = rect_
	t.seed_ = seed_v
	t.paths = paths_
	t.flats = flats_
	t.shore_z = shore_z_
	t._build()
	return t

func _build() -> void:
	_noise.seed = seed_
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 0.028
	_noise2.seed = seed_ + 11
	_noise2.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise2.frequency = 0.11
	var nx := int(ceil(rect.size.x / cell))
	var nz := int(ceil(rect.size.y / cell))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts := []
	for j in nz + 1:
		for i in nx + 1:
			var x := rect.position.x + i * cell
			var z := rect.position.y + j * cell
			verts.append(Vector3(x, height_at(x, z), z))
	for j in nz:
		for i in nx:
			var a: Vector3 = verts[j * (nx + 1) + i]
			var b: Vector3 = verts[j * (nx + 1) + i + 1]
			var c: Vector3 = verts[(j + 1) * (nx + 1) + i]
			var d: Vector3 = verts[(j + 1) * (nx + 1) + i + 1]
			_tri(st, a, b, c)
			_tri(st, b, d, c)
	st.generate_normals()
	mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.resource_name = "terrain"
	material_override = mat
	create_trimesh_collision()

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for v in [a, b, c]:
		st.set_color(colour_at(v.x, v.z))
		st.add_vertex(v)

func _path_distance(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best := INF
	for poly in paths:
		var pts: PackedVector2Array = poly
		for i in pts.size() - 1:
			best = minf(best, _seg_dist(p, pts[i], pts[i + 1]))
	for r in flats:
		var rr: Rect2 = r
		if rr.has_point(p):
			return 0.0
		var q := Vector2(clampf(p.x, rr.position.x, rr.end.x), clampf(p.y, rr.position.y, rr.end.y))
		best = minf(best, p.distance_to(q))
	return best

static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)

func height_at(x: float, z: float) -> float:
	var h := absf(_noise.get_noise_2d(x, z)) * amplitude * 1.4 + (_noise2.get_noise_2d(x, z) + 0.5) * amplitude * 0.2
	var d := _path_distance(x, z)
	var press := smoothstep(path_half_width, path_half_width + 3.0, d)
	h *= press
	if z > shore_z:
		var t := clampf((z - shore_z) / shore_depth, 0.0, 1.0)
		h = lerpf(h, -1.2, t * t)
	return h

func colour_at(x: float, z: float) -> Color:
	var d := _path_distance(x, z)
	var c := P.MOSS.lerp(P.EARTH, 0.5 + 0.5 * _noise2.get_noise_2d(x * 2.0, z * 2.0))
	c = c.lerp(P.EARTH.darkened(0.2), 1.0 - smoothstep(path_half_width * 0.6, path_half_width + 1.5, d))
	if z > shore_z - 3.0:
		c = c.lerp(P.SAND, clampf((z - shore_z + 3.0) / 6.0, 0.0, 1.0))
	return c
