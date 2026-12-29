extends Node3D
## Builds the maze in 3D. With the walls squashed flat and seen from above, it is the map.

const Characters := preload("res://scripts/characters.gd")
const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Maze := preload("res://scripts/maze.gd")
const Scenery := preload("res://scripts/scenery.gd")
const Shapes := preload("res://scripts/shapes.gd")

const CELL := 2.0
const WALL_HEIGHT := 2.1
const WALL_THICKNESS := 0.3
const EYE_HEIGHT := 1.0
const FLAT := 0.02

# On the map the character lies on its back, so children see its face.
const ON_MAP := Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
const CHARACTER_SCALE := 0.95
const ABOVE_OBJECTS := 2.2

var character := 0

var _game: Game
var _content: Node3D
var _walls: Node3D
var _landmarks: Node3D
var _footprints: Node3D
var _figure: Node3D
var _arrow: Node3D
var _star: Node3D
var _scenery: Node3D
var _is_star_collected := false
var _hedge := _make_hedge()


func _process(_delta: float) -> void:
	if is_instance_valid(_star) and not _is_star_collected:
		_star.scale = Vector3.ONE * (1.0 + 0.12 * sin(Time.get_ticks_msec() / 250.0))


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
	_arrow = Shapes.arrow()
	_content.add_child(_arrow)
	_figure = null
	set_character(character)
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
		shape.position = Vector3(0.5, 0, -0.5) * lerpf(0.5, 1.0, amount)
		shape.scale = Vector3.ONE * lerpf(1.6, 1.0, amount)


func set_character(kind: int) -> void:
	character = kind
	if _figure != null:
		_figure.queue_free()
	_figure = Characters.build(kind)
	_content.add_child(_figure)
	for part: GeometryInstance3D in _figure.get_children() + _arrow.get_children():
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # They float above the map.
	place_character(0.0, true)


## Lies flat on the map at 0 and stands in the maze at 1.
func place_character(standing: float, is_shown: bool) -> void:
	var spot := to_world(_game.player)
	var yaw := yaw_for(_game.facing)
	var turned := Quaternion(ON_MAP).slerp(Quaternion.from_euler(Vector3(0, yaw, 0)), standing)
	_figure.visible = is_shown
	_figure.basis = Basis(turned).scaled(Vector3.ONE * CHARACTER_SCALE)
	_figure.position = spot + Vector3(0, ABOVE_OBJECTS, 0.7 * CHARACTER_SCALE) * (1.0 - standing)
	_arrow.visible = is_shown and standing == 0.0
	_arrow.position = spot + Vector3.UP * ABOVE_OBJECTS
	_arrow.rotation.y = yaw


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


## The star flies up and away, and the character jumps for joy in front of the castle.
func collect_star() -> void:
	_cheer()
	_is_star_collected = true
	var fly := _star.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	fly.tween_property(_star, "position:y", _star.position.y + 1.6, 0.6)
	fly.tween_property(_star, "scale", Vector3.ONE * 0.001, 0.6)


func _cheer() -> void:
	var friend := Characters.build(character)
	friend.position = Vector3(0.7, 0, 3.3)
	friend.scale = Vector3.ONE * 0.001
	_scenery.add_child(friend)
	var appear := friend.create_tween()
	appear.tween_interval(0.5)
	appear.tween_property(friend, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var jump := friend.create_tween().set_loops()
	jump.tween_property(friend, "position:y", 0.4, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	jump.tween_property(friend, "position:y", 0.0, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	jump.tween_interval(0.12)


func hide_footprints() -> void:
	_footprints.queue_free()
	_footprints = _new_group(_content)


## The middle of a square. The whole maze is centered on zero.
func to_world(cell: Vector2i) -> Vector3:
	var offset := Vector2(cell) - Vector2(_game.maze.size - Vector2i.ONE) / 2
	return Vector3(offset.x, 0, offset.y) * CELL


## Where the child's eyes are. Outside the exit, they stop just in front of the star.
func eye_position() -> Vector3:
	var spot := to_world(_game.player)
	if _game.won:
		spot = to_world(_game.exit_cell) + _to_3d(_game.exit_direction) * CELL * 0.6
	return spot + Vector3.UP * EYE_HEIGHT


## How far the maze and its star reach from the center.
func radius() -> float:
	return _game.maze.size.x * CELL / 2 + CELL * 1.4


static func yaw_for(facing: int) -> float:
	return -facing * PI / 2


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
	Shapes.add(_walls, Shapes.box(size), _hedge, middle)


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
	_star.position = to_world(_game.exit_cell) + outward * CELL * 1.45 + Vector3.UP * EYE_HEIGHT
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
