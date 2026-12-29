extends RefCounted
## The rules: levels, walking and getting out. Nothing here touches the screen.

const Config := preload("res://scripts/config.gd")
const Maze := preload("res://scripts/maze.gd")

const LANDMARK_KINDS := 5

# Measured in squares from the middle of the current one.
const SIDE_ROOM := 0.15  # How far the animal can go toward a hedge.
const CORNER_HELP := 0.3  # From here on, the animal slips around the corner into the next square.
const NEXT_SQUARE := 0.6  # A bit past the edge, so standing on the line does not flip back and forth.

var rng := RandomNumberGenerator.new()
var age_group := 0  # Index into Config.AGE_GROUPS.
var level := 1
var maze: Maze
var start: Vector2i
var player: Vector2i  # The square the animal is in.
var offset := Vector2.ZERO  # Where it stands, from the middle of that square.
var exit_cell: Vector2i
var exit_direction: Vector2i
var landmarks := {}  # Cell -> which kind of object stands there.
var won := false
var mistakes := 0

var _is_off_route := false


func _init() -> void:
	start_level(1)


func size_for_level(number: int) -> int:
	var settings := Config.AGE_GROUPS[age_group]
	return mini(settings["first_size"] + (number - 1) / int(settings["levels_per_size"]), settings["max_size"])


func has_footprints() -> bool:
	return level <= Config.AGE_GROUPS[age_group]["footprint_levels"]


func start_level(number: int) -> void:
	level = number
	maze = Maze.new(Vector2i.ONE * size_for_level(number), rng)
	won = false
	mistakes = 0
	_is_off_route = false
	_choose_start()
	_choose_exit()
	_place_landmarks()


func next_level() -> void:
	start_level(level + 1)


func position() -> Vector2:
	return Vector2(player) + offset


func is_open(cell: Vector2i, toward: Vector2i) -> bool:
	return maze.can_move(cell, toward) or (cell == exit_cell and toward == exit_direction)


## Walks up to `distance` squares in one of Maze.DIRECTIONS and returns how far the animal got.
## Children don't have to aim: near an opening, the animal moves around the corner by itself.
func walk(direction: Vector2i, distance: float) -> float:
	if won:
		return 0.0
	var before := position()
	var side := Vector2i(absi(direction.y), absi(direction.x))
	var ahead := offset.dot(direction)
	var aside := offset.dot(side)

	if absf(aside) > SIDE_ROOM + 0.001:  # The extra bit allows for rounding.
		# Between two squares, with hedges ahead. Slip toward the square that is open that way.
		var sideways := side * int(signf(aside))
		var next := player + sideways
		if is_open(player, direction):
			aside = move_toward(aside, 0.0, distance)
		elif absf(aside) > CORNER_HELP and maze.can_move(player, sideways) and is_open(next, direction):
			aside += signf(aside) * distance
		else:
			ahead = maxf(ahead, minf(ahead + distance, SIDE_ROOM))
	elif is_open(player, direction):
		ahead += distance
		aside = move_toward(aside, 0.0, distance * 0.4)
	else:
		ahead = maxf(ahead, minf(ahead + distance, SIDE_ROOM))

	offset = Vector2(direction) * ahead + Vector2(side) * aside
	if ahead > NEXT_SQUARE:
		_enter(direction)
	elif absf(aside) > NEXT_SQUARE:
		_enter(side * int(signf(aside)))
	return position().distance_to(before)


func _enter(direction: Vector2i) -> void:
	var steps_left := route_to_exit().size()
	player += direction
	offset -= Vector2(direction)
	won = not maze.contains(player)
	if not won:
		_count_mistake(route_to_exit().size() > steps_left)


## Always at least one star, because finding the way out is already great.
func stars() -> int:
	if mistakes == 0:
		return 3
	return 2 if mistakes <= Config.MISTAKES_FOR_TWO_STARS else 1


func route_to_exit() -> Array[Vector2i]:
	return maze.find_route(player, exit_cell)


# Walking on along a wrong path is still the same mistake, however long the path is.
func _count_mistake(is_wrong_way: bool) -> void:
	if is_wrong_way and not _is_off_route:
		mistakes += 1
	_is_off_route = is_wrong_way


# The animal starts at the bottom of the map with an open path straight up.
func _choose_start() -> void:
	var options: Array[Vector2i] = []
	for x in maze.size.x:
		var cell := Vector2i(x, maze.size.y - 1)
		if maze.can_move(cell, Vector2i.UP):
			options.append(cell)
	start = options[rng.randi_range(0, options.size() - 1)]
	player = start
	offset = Vector2.ZERO


# The exit is always at the top, so the castle behind it is in view while walking. Of the
# squares there, it takes the one with the longest way from the start.
func _choose_exit() -> void:
	exit_direction = Vector2i.UP
	var longest := 0
	for x in maze.size.x:
		var length := maze.find_route(start, Vector2i(x, 0)).size()
		if length > longest:
			longest = length
			exit_cell = Vector2i(x, 0)


func _place_landmarks() -> void:
	landmarks.clear()
	var free := maze.cells()
	free.erase(start)
	free.erase(exit_cell)
	for kind in mini(LANDMARK_KINDS, maze.size.x):
		var cell := free[rng.randi_range(0, free.size() - 1)]
		landmarks[cell] = kind
		free.erase(cell)
