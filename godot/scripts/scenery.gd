extends Node3D
## The little world behind the exit: a castle, hills, trees, flowers, balloons and bunnies.
## It is built toward +Z, starting at the exit.

const Config := preload("res://scripts/config.gd")
const Shapes := preload("res://scripts/shapes.gd")

const CASTLE_DISTANCE := 24.0

var _balloons: Array[Node3D] = []
var _bunnies: Array[Node3D] = []
var _clouds: Array[Node3D] = []


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4  # Always the same pretty arrangement.
	_add_hills()
	_add_path()
	_add_castle()
	_add_trees()
	_add_flowers(rng)
	_add_clouds()
	_add_balloon(Vector3(-9, 7.5, 19), Color("e8433f"), Color("ffd93b"))
	_add_balloon(Vector3(10.5, 9, 23), Color("3f8fe0"), Color("fffaf0"))
	_add_bunny(Vector3(-2.3, 0, 5.4), Color("fffaf0"), 0.5)
	_add_bunny(Vector3(2.6, 0, 6.6), Color("c99b72"), -0.5)
	for mesh: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	var time := Time.get_ticks_msec() / 1000.0
	for i in _balloons.size():
		_balloons[i].position.y = _balloons[i].get_meta("height") + sin(time * 0.7 + i * 2.0) * 0.5
	for i in _bunnies.size():
		_bunnies[i].position.y = absf(sin(time * 3.0 + i)) * 0.35
	for i in _clouds.size():
		_clouds[i].position.x = _clouds[i].get_meta("side") + sin(time * 0.08 + i) * 2.5


func _add_hills() -> void:
	var greens: Array[Material] = [
		Shapes.material(Color("8ecb62")), Shapes.material(Color("77bb58")), Shapes.material(Color("9ad46e")),
	]
	var hills: Array[Vector4] = [  # x, z, radius, height
		Vector4(-30, 46, 20, 9), Vector4(28, 48, 22, 10), Vector4(0, 56, 26, 8), Vector4(-52, 38, 18, 7),
		Vector4(52, 40, 18, 8), Vector4(-15, 32, 9, 3), Vector4(16, 33, 10, 3.4),
	]
	for i in hills.size():
		var hill := Shapes.add(self, Shapes.ball(1.0), greens[i % 3], Vector3(hills[i].x, 0, hills[i].y))
		hill.scale = Vector3(hills[i].z, hills[i].w, hills[i].z)


func _add_path() -> void:
	var stone := Shapes.material(Config.FLOOR_COLORS[1])
	var z := 1.0
	var i := 0
	while z < CASTLE_DISTANCE - 3.0:
		var slab := Shapes.add(self, Shapes.cylinder(0.75, 0.04), stone, Vector3(sin(z * 0.35) * 0.9, 0.01, z))
		slab.scale = Vector3(1.0 + 0.12 * (i % 2), 1.0, 0.72)
		z += 1.25
		i += 1


func _add_castle() -> void:
	var castle := Node3D.new()
	castle.position.z = CASTLE_DISTANCE
	add_child(castle)
	var wall := Shapes.material(Color("fbe3ee"))
	var tower := Shapes.material(Color("f6cfe0"))
	var roofs: Array[Material] = [Shapes.material(Color("8f5bd0")), Shapes.material(Color("3f8fe0"))]
	var gold := Shapes.material(Config.STAR_COLOR)
	var window := Shapes.material(Color("5c6fae"))
	var door := Shapes.material(Color("9a5b33"))

	Shapes.add(castle, Shapes.box(Vector3(7.6, 3.0, 3.0)), wall, Vector3(0, 1.5, 0))
	for i in 7:
		Shapes.add(castle, Shapes.box(Vector3(0.6, 0.5, 0.4)), wall, Vector3(-3.3 + i * 1.1, 3.2, -1.3))
	var towers: Array[Vector4] = [  # x, z, radius, height
		Vector4(-4.1, -0.9, 0.95, 4.4), Vector4(4.1, -0.9, 0.95, 4.4),
		Vector4(-1.9, 0.6, 0.8, 5.8), Vector4(1.9, 0.6, 0.8, 5.8), Vector4(0, 0.9, 1.15, 7.0),
	]
	for i in towers.size():
		var at := Vector3(towers[i].x, 0, towers[i].y)
		var radius := towers[i].z
		var height := towers[i].w
		Shapes.add(castle, Shapes.cylinder(radius, height), tower, at + Vector3.UP * height / 2)
		var roof := Shapes.cylinder(radius * 1.35, radius * 2.4)
		roof.top_radius = 0.0
		Shapes.add(castle, roof, roofs[i % 2], at + Vector3.UP * (height + radius * 1.2))
		Shapes.add(castle, Shapes.ball(0.16), gold, at + Vector3.UP * (height + radius * 2.4))
		var pane := Shapes.add(castle, Shapes.ball(0.3), window, at + Vector3(0, height - 0.9, -radius))
		pane.scale = Vector3(1.0, 1.5, 0.3)
	Shapes.add(castle, Shapes.box(Vector3(1.6, 1.4, 0.2)), door, Vector3(0, 0.7, -1.5))
	var arch := Shapes.add(castle, Shapes.cylinder(0.8, 0.2), door, Vector3(0, 1.4, -1.5))
	arch.rotation.x = PI / 2
	Shapes.add(castle, Shapes.ball(0.1), gold, Vector3(0.45, 0.9, -1.65))


func _add_trees() -> void:
	var trunk := Shapes.material(Color("9a6a42"))
	var leaves: Array[Material] = [
		Shapes.material(Color("4fae58")), Shapes.material(Color("3c9b52")), Shapes.material(Color("6fbf4f")),
	]
	var fruit := Shapes.material(Color("e8433f"))
	var spots: Array[Vector3] = [
		Vector3(-4.8, 0, 8.5), Vector3(5.2, 0, 10), Vector3(-7.5, 0, 14), Vector3(8.2, 0, 15.5),
		Vector3(-11.5, 0, 11), Vector3(12.5, 0, 12), Vector3(-9.5, 0, 23), Vector3(9, 0, 26),
	]
	for i in spots.size():
		var tree := Node3D.new()
		tree.position = spots[i]
		tree.scale = Vector3.ONE * (1.0 + 0.2 * (i % 3))
		add_child(tree)
		Shapes.add(tree, Shapes.cylinder(0.2, 1.4), trunk, Vector3(0, 0.7, 0))
		for part: Vector4 in [Vector4(0, 2.1, 0, 0.95), Vector4(-0.6, 1.7, 0, 0.65), Vector4(0.6, 1.75, 0, 0.7)]:
			Shapes.add(tree, Shapes.ball(part.w), leaves[i % 3], Vector3(part.x, part.y, part.z))
		if i % 2 == 0:
			for apple: Vector3 in [Vector3(-0.4, 2.3, -0.88), Vector3(0.35, 1.9, -0.92), Vector3(0.1, 2.6, -0.82)]:
				Shapes.add(tree, Shapes.ball(0.12), fruit, apple)


# One MultiMesh draws hundreds of petals at once, which keeps tablets fast.
func _add_flowers(rng: RandomNumberGenerator) -> void:
	var colors: Array[Color] = [Color("ff6fae"), Color("e8433f"), Color("fffaf0"), Color("8f5bd0"), Color("ff9633")]
	var petals: Array[Transform3D] = []
	var petal_colors: Array[Color] = []
	while petals.size() < 90 * 6:
		var z := rng.randf_range(1.6, 17.0)
		var x := rng.randf_range(-3.0 - z * 0.7, 3.0 + z * 0.7)
		if absf(x - sin(z * 0.35) * 0.9) < 1.1:
			continue  # Keeps the path clear.
		var size := rng.randf_range(0.8, 1.4)
		var color := colors[rng.randi_range(0, colors.size() - 1)]
		for i in 6:
			var place := Vector3(x, 0.16, z)
			if i < 5:
				place += Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5) * 0.11 * size
			petals.append(Transform3D(Basis.from_scale(Vector3(1, 0.6, 1) * size), place))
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
	var white := Shapes.material(Color.WHITE)
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for spot: Vector3 in [Vector3(-24, 19, 46), Vector3(22, 23, 50), Vector3(2, 27, 54), Vector3(-46, 24, 44), Vector3(46, 18, 44)]:
		var cloud := Node3D.new()
		cloud.position = spot
		cloud.set_meta("side", spot.x)
		add_child(cloud)
		_clouds.append(cloud)
		for puff: Vector3 in [Vector3(0, 0, 2.6), Vector3(-2.7, -0.5, 1.9), Vector3(2.7, -0.4, 2.0), Vector3(4.6, -0.9, 1.2)]:
			var ball := Shapes.add(cloud, Shapes.ball(puff.z), white, Vector3(puff.x, puff.y, 0))
			ball.scale.y = 0.75


func _add_balloon(at: Vector3, main: Color, stripe: Color) -> void:
	var balloon := Node3D.new()
	balloon.position = at
	balloon.set_meta("height", at.y)
	add_child(balloon)
	_balloons.append(balloon)
	Shapes.add(balloon, Shapes.ball(1.5), Shapes.material(main)).scale.y = 1.15
	for i in 3:
		var band := Shapes.add(balloon, Shapes.ball(1.52), Shapes.material(stripe))
		band.scale = Vector3(1.0, 1.15, 0.22)
		band.rotation.y = PI * i / 3 + PI / 6
	var rope := Shapes.material(Color("7a5230"))
	for side: float in [-0.35, 0.35]:
		Shapes.add(balloon, Shapes.cylinder(0.03, 1.2), rope, Vector3(side, -2.0, 0))
	Shapes.add(balloon, Shapes.box(Vector3(0.9, 0.6, 0.9)), Shapes.material(Color("b97f45")), Vector3(0, -2.8, 0))


func _add_bunny(at: Vector3, color: Color, turn: float) -> void:
	var bunny := Node3D.new()
	bunny.position = at
	bunny.rotation.y = turn
	add_child(bunny)
	_bunnies.append(bunny)
	var fur := Shapes.material(color)
	var pink := Shapes.material(Color("ff9dbf"))
	var black := Shapes.material(Color("2a2a35"))
	Shapes.add(bunny, Shapes.ball(0.36), fur, Vector3(0, 0.36, 0.1))
	Shapes.add(bunny, Shapes.ball(0.27), fur, Vector3(0, 0.84, 0))
	Shapes.add(bunny, Shapes.ball(0.05), pink, Vector3(0, 0.82, -0.27))
	for side: float in [-1.0, 1.0]:
		var ear := Shapes.add(bunny, Shapes.ball(0.1), fur, Vector3(0.12 * side, 1.25, 0))
		ear.scale = Vector3(0.8, 2.8, 0.6)
		ear.rotation.z = -0.15 * side
		var inner := Shapes.add(bunny, Shapes.ball(0.06), pink, Vector3(0.12 * side, 1.25, -0.045))
		inner.scale = Vector3(0.8, 3.0, 0.5)
		inner.rotation.z = -0.15 * side
		Shapes.add(bunny, Shapes.ball(0.045), black, Vector3(0.11 * side, 0.92, -0.23))
		Shapes.add(bunny, Shapes.ball(0.11), fur, Vector3(0.18 * side, 0.09, -0.2))
