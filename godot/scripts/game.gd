extends RefCounted
## The rules: levels, movement and winning. Nothing here touches the screen.

const Config := preload("res://scripts/config.gd")
const Maze := preload("res://scripts/maze.gd")

var rng := RandomNumberGenerator.new()
var level := 1
var maze: Maze
var goal: Vector2i
var shortest_path := 0
var player: Vector2i
var trail: Array[Vector2i] = []
var moves := 0
var won := false


func _init() -> void:
	start_level(1)


static func size_for_level(number: int) -> int:
	return mini(Config.FIRST_LEVEL_SIZE + (number - 1) * Config.SIZE_GROWTH, Config.MAX_SIZE)


func start_level(number: int) -> void:
	level = number
	maze = Maze.new(Vector2i.ONE * size_for_level(number), rng)
	var farthest := maze.find_farthest(Vector2i.ZERO)
	goal = farthest["cell"]
	shortest_path = farthest["distance"]
	restart()


## Same maze, back to the start.
func restart() -> void:
	player = Vector2i.ZERO
	trail = [player]
	moves = 0
	won = false


func next_level() -> void:
	start_level(level + 1)


## Returns true if the player moved.
func move(direction: Vector2i) -> bool:
	if won or not maze.can_move(player, direction):
		return false
	player += direction
	trail.append(player)
	moves += 1
	won = player == goal
	return true
