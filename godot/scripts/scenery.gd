extends Node3D
## The quiet little world behind the exit. It is built toward +Z, starting at the exit.

const Config := preload("res://scripts/config.gd")
const Shapes := preload("res://scripts/shapes.gd")

const CASTLE_DISTANCE := 24.0


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4  # Always the same arrangement.
	_add_hills()
	_add_path()
	_add_castle()
	_add_trees()
	_add_flowers(rng)
	_add_clouds()
	for mesh: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _add_hills() -> void:
	var greens: Array[Material] = [Shapes.material(Color("9db588")), Shapes.material(Color("91ab80"))]
	var hills: Array[Vector4] = [  # x, z, radius, height
		Vector4(-30, 46, 20, 9), Vector4(28, 48, 22, 10), Vector4(0, 56, 26, 8),
		Vector4(-52, 38, 18, 7), Vector4(52, 40, 18, 8),
	]
	for i in hills.size():
		var hill := Shapes.add(self, Shapes.ball(1.0), greens[i % 2], Vector3(hills[i].x, 0, hills[i].y))
		hill.scale = Vector3(hills[i].z, hills[i].w, hills[i].z)


func _add_path() -> void:
	var stone := Shapes.material(Config.FLOOR_COLORS[1])
	var z := 1.0
	while z < CASTLE_DISTANCE - 3.0:
		var slab := Shapes.add(self, Shapes.cylinder(0.75, 0.04), stone, Vector3(sin(z * 0.35) * 0.9, 0.01, z))
		slab.scale.z = 0.72
		z += 1.25


func _add_castle() -> void:
	var castle := Node3D.new()
	castle.position.z = CASTLE_DISTANCE
	add_child(castle)
	var wall := Shapes.material(Color("e6ddd0"))
	var tower := Shapes.material(Color("dbd0c1"))
	var roof_color := Shapes.material(Color("8396ab"))
	var window := Shapes.material(Color("7c8797"))
	var door := Shapes.material(Color("8f7058"))

	Shapes.add(castle, Shapes.box(Vector3(7.6, 3.0, 3.0)), wall, Vector3(0, 1.5, 0))
	for i in 7:
		Shapes.add(castle, Shapes.box(Vector3(0.6, 0.5, 0.4)), wall, Vector3(-3.3 + i * 1.1, 3.2, -1.3))
	var towers: Array[Vector4] = [  # x, z, radius, height
		Vector4(-4.1, -0.9, 0.95, 4.4), Vector4(4.1, -0.9, 0.95, 4.4), Vector4(0, 0.9, 1.15, 6.4),
	]
	for spot in towers:
		var at := Vector3(spot.x, 0, spot.y)
		Shapes.add(castle, Shapes.cylinder(spot.z, spot.w), tower, at + Vector3.UP * spot.w / 2)
		var roof := Shapes.cylinder(spot.z * 1.35, spot.z * 2.4)
		roof.top_radius = 0.0
		Shapes.add(castle, roof, roof_color, at + Vector3.UP * (spot.w + spot.z * 1.2))
		var pane := Shapes.add(castle, Shapes.ball(0.3), window, at + Vector3(0, spot.w - 0.9, -spot.z))
		pane.scale = Vector3(1.0, 1.5, 0.3)
	Shapes.add(castle, Shapes.box(Vector3(1.6, 1.4, 0.2)), door, Vector3(0, 0.7, -1.5))
	Shapes.add(castle, Shapes.cylinder(0.8, 0.2), door, Vector3(0, 1.4, -1.5)).rotation.x = PI / 2


func _add_trees() -> void:
	var trunk := Shapes.material(Color("94775d"))
	var leaves := Shapes.material(Color("7a9f77"))
	var spots: Array[Vector3] = [Vector3(-6, 0, 10), Vector3(6.4, 0, 11.5), Vector3(-10.5, 0, 18), Vector3(11, 0, 20)]
	for i in spots.size():
		var tree := Node3D.new()
		tree.position = spots[i]
		tree.scale = Vector3.ONE * (1.1 + 0.2 * (i % 2))
		add_child(tree)
		Shapes.add(tree, Shapes.cylinder(0.2, 1.4), trunk, Vector3(0, 0.7, 0))
		for part: Vector4 in [Vector4(0, 2.1, 0, 0.95), Vector4(-0.6, 1.7, 0, 0.65), Vector4(0.6, 1.75, 0, 0.7)]:
			Shapes.add(tree, Shapes.ball(part.w), leaves, Vector3(part.x, part.y, part.z))


# One MultiMesh draws all petals at once, which keeps tablets fast.
func _add_flowers(rng: RandomNumberGenerator) -> void:
	var colors: Array[Color] = [Color("efe9df"), Color("d3a9b0")]
	var petals: Array[Transform3D] = []
	var petal_colors: Array[Color] = []
	while petals.size() < 24 * 6:
		var z := rng.randf_range(3.0, 16.0)
		var x := rng.randf_range(-3.0 - z * 0.5, 3.0 + z * 0.5)
		if absf(x - sin(z * 0.35) * 0.9) < 1.4:
			continue  # Keeps the path clear.
		var color := colors[rng.randi_range(0, colors.size() - 1)]
		for i in 6:
			var place := Vector3(x, 0.1, z)
			if i < 5:
				place += Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5) * 0.11
			petals.append(Transform3D(Basis.from_scale(Vector3(1, 0.6, 1)), place))
			petal_colors.append(color if i < 5 else Config.STAR_COLOR)

	var petal := Shapes.ball(0.08)
	petal.radial_segments = 8
	petal.rings = 4
	var flowers := MultiMesh.new()
	flowers.transform_format = MultiMesh.TRANSFORM_3D
	flowers.use_colors = true
	flowers.mesh = petal
	flowers.instance_count = petals.size()
	for i in petals.size():
		flowers.set_instance_transform(i, petals[i])
		flowers.set_instance_color(i, petal_colors[i])
	var look := Shapes.material(Color.WHITE)
	look.vertex_color_use_as_albedo = true
	look.vertex_color_is_srgb = true
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = flowers
	instance.material_override = look
	add_child(instance)


func _add_clouds() -> void:
	var white := Shapes.material(Color("f4f5f3"))
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for spot: Vector3 in [Vector3(-22, 19, 46), Vector3(20, 23, 50)]:
		for puff: Vector3 in [Vector3(0, 0, 2.6), Vector3(-2.7, -0.5, 1.9), Vector3(2.7, -0.4, 2.0)]:
			Shapes.add(self, Shapes.ball(puff.z), white, spot + Vector3(puff.x, puff.y, 0)).scale.y = 0.75
