extends SceneTree
## Run with: godot --headless --path godot --script res://tests/run_tests.gd

const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Maze := preload("res://scripts/maze.gd")

var _failures := 0


func _initialize() -> void:
	_test_mazes()
	_test_rules()
	_test_levels()
	print("All tests passed." if _failures == 0 else "%d checks failed." % _failures)
	quit(mini(_failures, 1))


func _check(passed: bool, description: String) -> void:
	if not passed:
		_failures += 1
		printerr("FAILED: " + description)


func _test_mazes() -> void:
	var rng := RandomNumberGenerator.new()
	for size: Vector2i in [Vector2i(1, 1), Vector2i(8, 8), Vector2i(12, 5), Vector2i(30, 30)]:
		var maze := Maze.new(size, rng)
		_check(maze.find_farthest(Vector2i.ZERO)["reached"] == size.x * size.y, "every cell can be reached")
		var openings := 0
		for y in size.y:
			for x in size.x:
				var cell := Vector2i(x, y)
				for direction in Maze.DIRECTIONS:
					if maze.can_move(cell, direction):
						openings += 1
						_check(maze.contains(cell + direction), "the outer edge is closed")
						_check(maze.can_move(cell + direction, -direction), "walls match on both sides")
		_check(openings / 2 == size.x * size.y - 1, "the maze has no loops")


func _test_rules() -> void:
	# A three-cell corridor: start, middle, goal.
	var game := Game.new()
	var maze := Maze.new(Vector2i(3, 1), game.rng)
	game.maze = maze
	game.goal = Vector2i(2, 0)
	game.restart()

	_check(not game.move(Vector2i.UP) and game.moves == 0, "walls block the player")
	_check(game.move(Vector2i.RIGHT) and not game.won, "the player moves")
	_check(game.move(Vector2i.RIGHT) and game.won and game.moves == 2, "reaching the goal wins")
	_check(not game.move(Vector2i.LEFT), "winning stops movement")
	game.restart()
	_check(game.maze == maze and game.player == Vector2i.ZERO and game.moves == 0, "restart keeps the maze")


func _test_levels() -> void:
	var game := Game.new()
	var first_size := game.maze.size.x
	game.next_level()
	_check(game.level == 2 and game.maze.size.x > first_size, "levels grow")
	_check(Game.size_for_level(1000) == Config.MAX_SIZE, "levels stop at the maximum size")
