extends RefCounted
## The rules: levels, walking and getting out. Nothing here touches the screen.

const Config := preload("res://scripts/config.gd")
const Maze := preload("res://scripts/maze.gd")

const LANDMARK_KINDS := 5

var rng := RandomNumberGenerator.new()
var age_group := 0  # Index into Config.AGE_GROUPS.
var level := 1
var maze: Maze
var start: Vector2i
var player: Vector2i
var facing := 0  # Index into Maze.DIRECTIONS.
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


func direction() -> Vector2i:
	return Maze.DIRECTIONS[facing]


func is_open(cell: Vector2i, toward: Vector2i) -> bool:
	return maze.can_move(cell, toward) or (cell == exit_cell and toward == exit_direction)


## Walks one square: 0 is ahead, 1 is to the right, -1 to the left and 2 is back.
## Returns false if a hedge is in the way. Walking through the exit wins.
func step(quarter_turns: int) -> bool:
	var new_facing := posmod(facing + quarter_turns, 4)
	if won or not is_open(player, Maze.DIRECTIONS[new_facing]):
		return false
	facing = new_facing
	var steps_left := route_to_exit().size()
	player += direction()
	won = not maze.contains(player)
	if not won:
		_count_mistake(route_to_exit().size() > steps_left)
	return true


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


# The child starts at the bottom of the map with an open path straight ahead, so that
# "up on the map" and "forward in the maze" are the same thing at the beginning.
func _choose_start() -> void:
	var options: Array[Vector2i] = []
	for x in maze.size.x:
		var cell := Vector2i(x, maze.size.y - 1)
		if maze.can_move(cell, Vector2i.UP):
			options.append(cell)
	start = options[rng.randi_range(0, options.size() - 1)]
	player = start
	facing = 0


# The exit is on the outer edge, as far from the start as possible.
func _choose_exit() -> void:
	var longest := 0
	for cell in maze.cells():
		for toward in Maze.DIRECTIONS:
			if maze.contains(cell + toward):
				continue
			var length := maze.find_route(start, cell).size()
			if length > longest:
				longest = length
				exit_cell = cell
				exit_direction = toward


func _place_landmarks() -> void:
	landmarks.clear()
	var free := maze.cells()
	free.erase(start)
	free.erase(exit_cell)
	for kind in mini(LANDMARK_KINDS, maze.size.x):
		var cell := free[rng.randi_range(0, free.size() - 1)]
		landmarks[cell] = kind
		free.erase(cell)
