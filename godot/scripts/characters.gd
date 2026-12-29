extends RefCounted
## The characters children can choose from, built out of simple shapes. They look toward -Z.

const Shapes := preload("res://scripts/shapes.gd")

const COUNT := 6


static func build(kind: int) -> Node3D:
	match kind:
		0: return _bear()
		1: return _bunny()
		2: return _cat()
		3: return _girl_with_pigtails()
		4: return _boy_with_cap()
		_: return _child_with_curls()


static func _bear() -> Node3D:
	var fur := Color("b9793f")
	var root := _animal(fur, Color("f0cf9e"))
	for side: float in [-1.0, 1.0]:
		_ball(root, 0.15, fur, Vector3(0.28 * side, 1.38, 0))
		_ball(root, 0.09, Color("f0cf9e"), Vector3(0.28 * side, 1.38, -0.09))
	return root


static func _bunny() -> Node3D:
	var fur := Color("f7f1ea")
	var root := _animal(fur, Color("ffd9e4"))
	for side: float in [-1.0, 1.0]:
		var ear := _ball(root, 0.11, fur, Vector3(0.15 * side, 1.58, 0))
		ear.scale = Vector3(0.9, 2.7, 0.6)
		ear.rotation.z = -0.15 * side
		var inner := _ball(root, 0.07, Color("ff9dbf"), Vector3(0.15 * side, 1.58, -0.045))
		inner.scale = Vector3(0.8, 3.0, 0.5)
		inner.rotation.z = -0.15 * side
	return root


static func _cat() -> Node3D:
	var fur := Color("f59a3c")
	var root := _animal(fur, Color("fff0dc"))
	for side: float in [-1.0, 1.0]:
		var ear := Shapes.cylinder(0.15, 0.28)
		ear.top_radius = 0.0
		Shapes.add(root, ear, Shapes.material(fur), Vector3(0.23 * side, 1.44, 0)).rotation.z = -0.25 * side
		var inner := Shapes.cylinder(0.08, 0.18)
		inner.top_radius = 0.0
		Shapes.add(root, inner, Shapes.material(Color("ff9dbf")), Vector3(0.23 * side, 1.42, -0.09)).rotation.z = -0.25 * side
		for height: float in [0.98, 1.04]:
			var whisker := Shapes.box(Vector3(0.2, 0.014, 0.014))
			Shapes.add(root, whisker, Shapes.material(Color("fffaf0")), Vector3(0.33 * side, height, -0.29))
	for i in 3:
		var stripe := _ball(root, 0.05, Color("d3701c"), Vector3(0.11 * (i - 1), 1.36, -0.2))
		stripe.scale = Vector3(0.6, 1.8, 0.8)
	return root


static func _girl_with_pigtails() -> Node3D:
	var hair := Color("e9b13c")
	var root := _child(Color("f8d2b3"), hair, Color("ff6fae"), Color("8f5bd0"))
	for side: float in [-1.0, 1.0]:
		_ball(root, 0.07, Color("e8433f"), Vector3(0.38 * side, 1.2, 0.02))
		_ball(root, 0.16, hair, Vector3(0.5 * side, 1.12, 0.02)).scale.y = 1.4
	var skirt := Shapes.cylinder(0.42, 0.24)
	skirt.top_radius = 0.27
	Shapes.add(root, skirt, Shapes.material(Color("ff6fae")), Vector3(0, 0.36, 0))
	return root


static func _boy_with_cap() -> Node3D:
	var root := _child(Color("e3ab80"), Color("5a3822"), Color("3f8fe0"), Color("34405c"))
	var red := Shapes.material(Color("e8433f"))
	var cap := Shapes.add(root, Shapes.ball(0.41), red, Vector3(0, 1.29, 0.04))
	cap.scale.y = 0.62
	var peak := Shapes.add(root, Shapes.cylinder(0.25, 0.05), red, Vector3(0, 1.31, -0.38))
	peak.scale.z = 0.9
	_ball(root, 0.05, Color("fffaf0"), Vector3(0, 1.55, 0.04))
	return root


static func _child_with_curls() -> Node3D:
	var hair := Color("2e1d17")
	var root := _child(Color("8d5a3b"), hair, Color("ffc21a"), Color("4fae58"))
	for i in 9:
		var around := Vector3.BACK.rotated(Vector3.UP, TAU * (i - 4) / 11.0)
		_ball(root, 0.17, hair, Vector3(0, 1.22, 0.04) + around * 0.3)
	for x: float in [-0.2, 0.0, 0.2]:
		_ball(root, 0.16, hair, Vector3(x, 1.4 - absf(x) * 0.3, -0.12))
	_ball(root, 0.2, hair, Vector3(0, 1.45, 0.08))
	return root


static func _animal(fur: Color, light: Color) -> Node3D:
	var root := Node3D.new()
	_ball(root, 0.36, fur, Vector3(0, 0.45, 0)).scale.y = 1.1
	_ball(root, 0.27, light, Vector3(0, 0.44, -0.14)).scale.y = 1.1
	_ball(root, 0.39, fur, Vector3(0, 1.08, 0))
	_ball(root, 0.17, light, Vector3(0, 0.99, -0.3)).scale = Vector3(1.1, 0.8, 0.8)
	_ball(root, 0.055, Color("3a2a2a"), Vector3(0, 1.06, -0.43)).scale = Vector3(1.3, 0.9, 0.8)
	_add_limbs(root, fur, fur)
	_add_face(root, 0.94, -0.43)
	return root


static func _child(skin: Color, hair: Color, shirt: Color, trousers: Color) -> Node3D:
	var root := Node3D.new()
	_ball(root, 0.31, shirt, Vector3(0, 0.52, 0)).scale.y = 1.05
	_ball(root, 0.29, trousers, Vector3(0, 0.34, 0)).scale.y = 0.8
	_ball(root, 0.38, skin, Vector3(0, 1.08, 0))
	_ball(root, 0.395, hair, Vector3(0, 1.14, 0.06))
	_ball(root, 0.04, skin.darkened(0.08), Vector3(0, 1.03, -0.38))
	_add_limbs(root, skin, trousers.darkened(0.25))
	_add_face(root, 0.95, -0.36)
	return root


static func _add_limbs(root: Node3D, hands: Color, feet: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var arm := _ball(root, 0.11, hands, Vector3(0.38 * side, 0.6, -0.04))
		arm.scale = Vector3(0.9, 1.8, 0.9)
		arm.rotation.z = 0.7 * side
		_ball(root, 0.13, feet, Vector3(0.17 * side, 0.1, -0.07)).scale = Vector3(1.0, 0.8, 1.3)


static func _add_face(root: Node3D, mouth_height: float, mouth_depth: float) -> void:
	for side: float in [-1.0, 1.0]:
		_ball(root, 0.055, Color("22222c"), Vector3(0.145 * side, 1.14, -0.345)).scale.y = 1.25
		_ball(root, 0.018, Color.WHITE, Vector3(0.13 * side, 1.17, -0.395))
		_ball(root, 0.06, Color("ff9a9a"), Vector3(0.23 * side, 1.01, -0.29)).scale.z = 0.5
	for i in 7:  # A smile made of small dots.
		var across := (i - 3) / 3.0
		_ball(root, 0.014, Color("7a2e2e"), Vector3(across * 0.08, mouth_height - 0.035 * (1.0 - across * across), mouth_depth + absf(across) * 0.02))


static func _ball(root: Node3D, radius: float, color: Color, at: Vector3) -> MeshInstance3D:
	return Shapes.add(root, Shapes.ball(radius), Shapes.material(color), at)
