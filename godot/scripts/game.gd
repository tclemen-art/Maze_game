extends RefCounted
## The rules: levels, turning, walking and getting out. Nothing here touches the screen.

const Config := preload("res://scripts/config.gd")
const Maze := preload("res://scripts/maze.gd")

const LANDMARK_KINDS := 5

var rng := RandomNumberGenerator.new()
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


static func size_for_level(number: int) -> int:
	return mini(Config.FIRST_LEVEL_SIZE + (number - 1) / Config.LEVELS_PER_SIZE, Config.MAX_SIZE)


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


## Use 1 for right, -1 for left and 2 to turn around.
func turn(quarter_turns: int) -> void:
	facing = posmod(facing + quarter_turns, 4)


func is_open(cell: Vector2i, toward: Vector2i) -> bool:
	return maze.can_move(cell, toward) or (cell == exit_cell and toward == exit_direction)


## Returns true if the player moved. Walking through the exit wins.
func step_forward() -> bool:
	if won or not is_open(player, direction()):
		return false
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
