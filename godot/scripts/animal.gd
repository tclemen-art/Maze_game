extends Node3D
## An animal to play with, built out of simple shapes. It looks toward -Z and can walk and jump.

const Shapes := preload("res://scripts/shapes.gd")

const COUNT := 6  # Bear, bunny, cat, dog, panda, penguin.

var is_walking := false
var is_jumping := false
var has_shadow := true:
	set(value):
		if value != has_shadow:
			has_shadow = value
			for part: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
				part.cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_ON if value
						else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

var _body := Node3D.new()
var _feet: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _tail: Node3D
var _time := 0.0
var _stride := 0.0  # Fades the walking movement in and out.


func _init(kind: int) -> void:
	add_child(_body)
	match kind:
		0: _build_bear()
		1: _build_bunny()
		2: _build_cat()
		3: _build_dog()
		4: _build_panda()
		_: _build_penguin()


func _process(delta: float) -> void:
	_time += delta
	_stride = move_toward(_stride, 1.0 if is_walking else 0.0, delta * 6.0)
	var swing := sin(_time * 13.0) * _stride
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		_feet[i].position.z = -0.07 + swing * side * 0.2
		_feet[i].position.y = 0.1 + maxf(0.0, cos(_time * 13.0) * -side) * 0.1 * _stride
		_arms[i].rotation.x = swing * side * 0.7
	_body.rotation.z = swing * 0.06
	_body.position.y = absf(cos(_time * 13.0)) * 0.04 * _stride
	if is_jumping:
		_body.position.y += absf(sin(_time * 4.5)) * 0.28
	if _tail != null:
		_tail.rotation.y = sin(_time * 3.0) * 0.3


func _build_bear() -> void:
	var fur := Color("a87850")
	var light := Color("e2c9a4")
	_build_body(fur, light, fur, fur)
	_build_face(light)
	_build_round_ears(fur, light)
	_build_round_tail(fur, 0.11)


func _build_bunny() -> void:
	var fur := Color("e9e2d8")
	var pink := Color("dbaeb4")
	_build_body(fur, Color("f3e3e0"), fur, fur)
	_build_face(Color("f6efe8"))
	for side: float in [-1.0, 1.0]:
		var ear := _ball(0.11, fur, Vector3(0.15 * side, 1.58, 0))
		ear.scale = Vector3(0.9, 2.7, 0.6)
		ear.rotation.z = -0.15 * side
		var inner := _ball(0.07, pink, Vector3(0.15 * side, 1.58, -0.045))
		inner.scale = Vector3(0.8, 3.0, 0.5)
		inner.rotation.z = -0.15 * side
	_build_round_tail(Color("fbf8f3"), 0.15)


func _build_cat() -> void:
	var fur := Color("cf9a62")
	var dark := Color("a9733f")
	_build_body(fur, Color("f0e2cc"), fur, fur)
	_build_face(Color("f0e2cc"))
	for side: float in [-1.0, 1.0]:
		var ear := Shapes.cylinder(0.16, 0.28)
		ear.top_radius = 0.0
		Shapes.add(_body, ear, Shapes.material(fur), Vector3(0.23 * side, 1.44, 0)).rotation.z = -0.25 * side
	for i in 3:
		_ball(0.06, dark, Vector3(0.12 * (i - 1), 1.39, 0.08)).scale = Vector3(0.6, 0.8, 2.2)
	for height: float in [0.42, 0.6]:
		_ball(0.2, dark, Vector3(0, height, 0.21)).scale = Vector3(1.1, 0.22, 0.8)
	_tail = _pivot(Vector3(0, 0.3, 0.32))
	for i in 7:
		_ball(0.07, dark if i == 6 else fur, Vector3(0, i * i * 0.014, 0.08 * i - i * i * 0.005), _tail)


func _build_dog() -> void:
	var fur := Color("dcc6a0")
	var brown := Color("8a6548")
	_build_body(fur, Color("f1e8d8"), fur, fur)
	_build_face(Color("f1e8d8"))
	for side: float in [-1.0, 1.0]:
		var ear := _ball(0.15, brown, Vector3(0.37 * side, 1.14, 0.02))
		ear.scale = Vector3(0.55, 1.7, 0.9)
		ear.rotation.z = 0.2 * side
	_ball(0.17, brown, Vector3(0.14, 0.62, 0.23)).scale.z = 0.6
	_tail = _pivot(Vector3(0, 0.42, 0.32))
	for i in 4:
		_ball(0.075, brown if i == 3 else fur, Vector3(0, 0.07 * i, 0.06 * i), _tail)


func _build_panda() -> void:
	var white := Color("ece9e2")
	var black := Color("4a4a50")
	_build_body(white, white, black, black)
	for side: float in [-1.0, 1.0]:
		var patch := _ball(0.12, black, Vector3(0.155 * side, 1.12, -0.29))
		patch.scale = Vector3(0.85, 1.15, 0.6)
		patch.rotation.z = -0.4 * side
	_build_face(white, Color("fbfaf6"))
	_build_round_ears(black, black)
	_ball(0.35, black, Vector3(0, 0.68, 0.02)).scale = Vector3(1.0, 0.36, 1.0)
	_build_round_tail(white, 0.1)


func _build_penguin() -> void:
	var navy := Color("56657d")
	var white := Color("f1eee6")
	var orange := Color("d9a05a")
	_build_body(navy, white, navy, orange)
	for side: float in [-1.0, 1.0]:
		_ball(0.2, white, Vector3(0.12 * side, 1.08, -0.225)).scale.z = 0.9
	_build_eyes(Color("2c2c34"), -0.385)
	var beak := Shapes.cylinder(0.09, 0.2)
	beak.top_radius = 0.0
	Shapes.add(_body, beak, Shapes.material(orange), Vector3(0, 1.01, -0.46)).rotation.x = -PI / 2
	_ball(0.12, navy, Vector3(0, 0.2, 0.33)).scale = Vector3(1.2, 0.5, 1.2)


func _build_body(fur: Color, belly: Color, hands: Color, feet: Color) -> void:
	_ball(0.36, fur, Vector3(0, 0.45, 0)).scale.y = 1.1
	_ball(0.27, belly, Vector3(0, 0.44, -0.14)).scale.y = 1.1
	_ball(0.39, fur, Vector3(0, 1.08, 0))
	for side: float in [-1.0, 1.0]:
		var shoulder := _pivot(Vector3(0.3 * side, 0.72, 0))
		var arm := _ball(0.11, hands, Vector3(0.09 * side, -0.13, -0.02), shoulder)
		arm.scale = Vector3(0.9, 1.8, 0.9)
		arm.rotation.z = 0.6 * side
		_arms.append(shoulder)
		var foot := _pivot(Vector3(0.17 * side, 0.1, -0.07))
		_ball(0.14, feet, Vector3.ZERO, foot).scale = Vector3(1.0, 0.8, 1.35)
		_feet.append(foot)


func _build_face(muzzle: Color, eyes := Color("2c2c34")) -> void:
	_ball(0.17, muzzle, Vector3(0, 0.99, -0.3)).scale = Vector3(1.1, 0.8, 0.8)
	_ball(0.055, Color("4a3a38"), Vector3(0, 1.06, -0.43)).scale = Vector3(1.3, 0.9, 0.8)
	_build_eyes(eyes, -0.345)
	for i in 7:  # A smile made of small dots.
		var across := (i - 3) / 3.0
		var dot := Vector3(across * 0.08, 0.905 + 0.035 * across * across, -0.43 + absf(across) * 0.02)
		_ball(0.013, Color("6b4540"), dot)


func _build_eyes(color: Color, depth: float) -> void:
	for side: float in [-1.0, 1.0]:
		_ball(0.05, color, Vector3(0.145 * side, 1.14, depth)).scale.y = 1.2


func _build_round_ears(outside: Color, inside: Color) -> void:
	for side: float in [-1.0, 1.0]:
		_ball(0.15, outside, Vector3(0.28 * side, 1.38, 0))
		_ball(0.09, inside, Vector3(0.28 * side, 1.38, -0.09))


func _build_round_tail(color: Color, radius: float) -> void:
	_ball(radius, color, Vector3(0, 0.33, 0.38))


func _pivot(at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	_body.add_child(pivot)
	return pivot


func _ball(radius: float, color: Color, at: Vector3, parent: Node3D = _body) -> MeshInstance3D:
	return Shapes.add(parent, Shapes.ball(radius), Shapes.material(color), at)
