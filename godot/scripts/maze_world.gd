extends Node3D
## Builds the maze in 3D. With the walls squashed flat and seen from above, it is the map.

const Animal := preload("res://scripts/animal.gd")
const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Maze := preload("res://scripts/maze.gd")
const Scenery := preload("res://scripts/scenery.gd")
const Shapes := preload("res://scripts/shapes.gd")

const CELL := 2.0
const WALL_HEIGHT := 2.4
const WALL_THICKNESS := 0.3
const STAR_HEIGHT := 1.1
const DUCKED := 0.2  # How much of a hedge is left when it makes room for the view.
const FLAT := 0.02

# On the map the animal lies on its back, so children see its face.
const ON_MAP := Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
const ANIMAL_SCALE := 0.9
const ABOVE_OBJECTS := 2.2

var animal_kind := 0
var animal: Animal

var _game: Game
var _content: Node3D
var _walls: Node3D
var _landmarks: Node3D
var _footprints: Node3D
var _star: Node3D
var _scenery: Node3D
var _is_star_collected := false
var _yaw := 0.0
var _hedge := _make_hedge()


func _process(_delta: float) -> void:
	if is_instance_valid(_star) and not _is_star_collected:
		_star.scale = Vector3.ONE * (1.0 + 0.06 * sin(Time.get_ticks_msec() / 500.0))


func build(game: Game) -> void:
	_game = game
	if _content != null:
		_content.queue_free()
	_content = _new_group(self)
	_walls = _new_group(_content)
	_landmarks = _new_group(_content)
	_footprints = _new_group(_content)

	var ground := PlaneMesh.new()
	ground.size = Vector2.ONE * 300
	Shapes.add(_content, ground, Shapes.material(Config.GRASS_COLOR), Vector3(0, -0.02, 0))

	for cell in game.maze.cells():
		_add_floor(cell)
		for direction in Maze.DIRECTIONS:
			# Neighbors share a wall, so only one of them builds it.
			var shared := game.maze.contains(cell + direction)
			if not game.is_open(cell, direction) and not (shared and direction in [Vector2i.UP, Vector2i.LEFT]):
				_add_wall(cell, direction)

	for cell: Vector2i in game.landmarks:
		var landmark := Node3D.new()
		landmark.add_child(Shapes.landmark(game.landmarks[cell]))
		landmark.position = to_world(cell)
		_landmarks.add_child(landmark)

	_add_exit()
	animal = null
	_yaw = 0.0
	set_animal(animal_kind)
	set_depth(0.0)


## 0 is flat like a drawing, 1 is the full 3D maze.
func set_depth(amount: float) -> void:
	_walls.scale.y = lerpf(FLAT, 1.0, amount)
	# The world behind the exit pops up with the walls, so it never covers the map.
	_scenery.visible = amount > 0.0
	_scenery.scale.y = maxf(amount, FLAT)
	# Objects are bigger on the map, then shrink into a corner so there is room to walk past.
	for landmark: Node3D in _landmarks.get_children():
		var shape: Node3D = landmark.get_child(0)
		shape.position = Vector3(0.62, 0, -0.62) * lerpf(0.5, 1.0, amount)
		shape.scale = Vector3.ONE * lerpf(1.6, 0.75, amount)


func set_animal(kind: int) -> void:
	animal_kind = kind
	if animal != null:
		animal.queue_free()
	animal = Animal.new(kind)
	_content.add_child(animal)
	place_animal(0.0)


## Lies flat on the map at 0 and stands in the maze at 1.
func place_animal(standing: float) -> void:
	var spot := animal_spot()
	var turned := Quaternion(ON_MAP).slerp(Quaternion.from_euler(Vector3(0, _yaw, 0)), standing)
	animal.basis = Basis(turned).scaled(Vector3.ONE * ANIMAL_SCALE)
	animal.position = spot + Vector3(0, ABOVE_OBJECTS, 0.75 * ANIMAL_SCALE) * (1.0 - standing)
	animal.has_shadow = standing > 0.5  # On the map it floats, so a shadow would confuse.


func animal_spot() -> Vector3:
	return to_world(_game.position())


## Puts the animal where the game says it is and turns it smoothly.
func move_animal(direction: Vector2i, delta: float) -> void:
	_yaw = lerp_angle(_yaw, yaw_for(direction), 1.0 - exp(-12.0 * delta))
	animal.position = animal_spot()
	animal.rotation = Vector3(0, _yaw, 0)


## Hedges between the camera and the animal sink down, so the animal is always visible.
func duck_hedges(camera_position: Vector3, delta: float) -> void:
	var sideways := (animal.position - camera_position).cross(Vector3.UP).normalized() * 0.45
	var targets: Array[Vector3] = [
		animal.position + sideways, animal.position - sideways, animal.position + Vector3.UP,
	]
	for hedge: Node3D in _walls.get_children():
		var space: AABB = hedge.get_meta("space")
		var blocks := false
		for target in targets:
			if space.intersects_segment(camera_position, target):
				blocks = true
		hedge.scale.y = move_toward(hedge.scale.y, DUCKED if blocks else 1.0, delta * 3.0)
		hedge.position.y = WALL_HEIGHT / 2 * hedge.scale.y


## Draws footprints from the child to the exit, one after another.
func show_footprints() -> void:
	hide_footprints()
	var points: Array[Vector3] = []
	for cell in _game.route_to_exit():
		points.append(to_world(cell))
	points.append(to_world(_game.exit_cell) + _to_3d(_game.exit_direction) * CELL * 0.5)

	var look := Shapes.material(Config.FOOTPRINT_COLOR)
	var appear := _footprints.create_tween()
	appear.tween_interval(0.6)
	for i in points.size() - 1:
		for part: float in [0.33, 0.67, 1.0]:
			var dot := Shapes.add(_footprints, Shapes.cylinder(0.15, 0.05), look, points[i].lerp(points[i + 1], part))
			dot.position.y = 0.05
			dot.scale = Vector3.ONE * 0.001
			appear.tween_property(dot, "scale", Vector3.ONE, 0.12)


func collect_star() -> void:
	_is_star_collected = true
	var fly := _star.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fly.tween_property(_star, "position:y", _star.position.y + 1.4, 0.7)
	fly.tween_property(_star, "scale", Vector3.ONE * 0.001, 0.7)


func hide_footprints() -> void:
	_footprints.queue_free()
	_footprints = _new_group(_content)


## The middle of a square. The whole maze is centered on zero.
func to_world(cell: Vector2) -> Vector3:
	var offset := cell - Vector2(_game.maze.size - Vector2i.ONE) / 2
	return Vector3(offset.x, 0, offset.y) * CELL


## A point outside the exit: `ahead` along the path to the castle and `aside` from its middle.
func outside(ahead: float, aside := 0.0, height := 0.0) -> Vector3:
	return _scenery.transform * Vector3(aside, height, ahead)


## How far the maze and its star reach from the center.
func radius() -> float:
	return _game.maze.size.x * CELL / 2 + CELL * 1.4


static func yaw_for(direction: Vector2i) -> float:
	return atan2(-direction.x, -direction.y)


func _add_floor(cell: Vector2i) -> void:
	# Two colors, like a game board, so children can count the squares.
	var color := Config.FLOOR_COLORS[(cell.x + cell.y) % 2]
	Shapes.add(_content, Shapes.box(Vector3(CELL, 0.02, CELL)), Shapes.material(color), to_world(cell))


func _add_wall(cell: Vector2i, direction: Vector2i) -> void:
	var length := CELL + WALL_THICKNESS  # Overlaps at the corners, so there are no gaps.
	var size := Vector3(length, WALL_HEIGHT, WALL_THICKNESS)
	if direction.x != 0:
		size = Vector3(WALL_THICKNESS, WALL_HEIGHT, length)
	var middle := to_world(cell) + _to_3d(direction) * CELL / 2 + Vector3.UP * WALL_HEIGHT / 2
	var hedge := Shapes.add(_walls, Shapes.box(size), _hedge, middle)
	hedge.set_meta("space", AABB(middle - size / 2, size))


func _add_exit() -> void:
	var outward := _to_3d(_game.exit_direction)
	var edge := to_world(_game.exit_cell) + outward * CELL / 2
	var rainbow := Shapes.rainbow(CELL)
	rainbow.position = edge
	rainbow.rotation.y = atan2(outward.x, outward.z)
	_content.add_child(rainbow)

	_scenery = Scenery.new()
	_scenery.position = edge
	_scenery.rotation.y = rainbow.rotation.y
	_content.add_child(_scenery)

	_is_star_collected = false
	_star = Shapes.star(0.65)
	_star.position = to_world(_game.exit_cell) + outward * CELL * 1.45 + Vector3.UP * STAR_HEIGHT
	_content.add_child(_star)


func _make_hedge() -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.06
	var shades := Gradient.new()
	shades.set_color(0, Color(0.78, 0.78, 0.78))
	shades.set_color(1, Color.WHITE)
	var leaves := NoiseTexture2D.new()
	leaves.width = 128
	leaves.height = 128
	leaves.seamless = true
	leaves.noise = noise
	leaves.color_ramp = shades
	var hedge := Shapes.material(Config.HEDGE_COLOR)
	hedge.albedo_texture = leaves
	hedge.uv1_triplanar = true
	hedge.uv1_world_triplanar = true
	return hedge


static func _new_group(parent: Node) -> Node3D:
	var group := Node3D.new()
	parent.add_child(group)
	return group


static func _to_3d(direction: Vector2i) -> Vector3:
	return Vector3(direction.x, 0, direction.y)
