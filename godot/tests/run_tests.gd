extends SceneTree
## Run with: godot --headless --path godot --script res://tests/run_tests.gd

const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Maze := preload("res://scripts/maze.gd")
const Progress := preload("res://scripts/progress.gd")

var _failures := 0


func _initialize() -> void:
	_test_mazes()
	_test_levels()
	_test_walking()
	_test_stars()
	_test_progress()
	print("All tests passed." if _failures == 0 else "%d checks failed." % _failures)
	quit(mini(_failures, 1))


func _check(passed: bool, description: String) -> void:
	if not passed:
		_failures += 1
		printerr("FAILED: " + description)


func _test_mazes() -> void:
	var rng := RandomNumberGenerator.new()
	for size: Vector2i in [Vector2i(3, 3), Vector2i(5, 4), Vector2i(12, 12)]:
		var maze := Maze.new(size, rng)
		var openings := 0
		for cell in maze.cells():
			_check(not maze.find_route(Vector2i.ZERO, cell).is_empty(), "every cell can be reached")
			for direction in Maze.DIRECTIONS:
				if maze.can_move(cell, direction):
					openings += 1
					_check(maze.contains(cell + direction), "the outer edge is closed")
					_check(maze.can_move(cell + direction, -direction), "walls match on both sides")
		_check(openings / 2 == size.x * size.y - 1, "the maze has no loops")


func _test_levels() -> void:
	_check(Game.size_for_level(1) == Config.FIRST_LEVEL_SIZE, "the first maze is small")
	_check(Game.size_for_level(1000) == Config.MAX_SIZE, "mazes stop growing at the maximum size")
	for level in range(1, 200):
		var game := Game.new()
		game.start_level(level)
		_check(game.is_open(game.start, Vector2i.UP), "the path ahead is open at the start")
		_check(game.exit_cell != game.start, "the exit is not at the start")
		_check(not game.maze.contains(game.exit_cell + game.exit_direction), "the exit leads outside")
		_check(not game.landmarks.has(game.start), "the start is free of objects")


func _test_walking() -> void:
	for level in range(1, 60):
		var game := Game.new()
		game.start_level(level)
		var route := game.route_to_exit()
		route.append(game.exit_cell + game.exit_direction)
		for next in route.slice(1):
			_check(not game.won, "the game is not won early")
			while game.player + game.direction() != next:
				game.turn(1)
			_check(game.step_forward(), "the route can be walked")
		_check(game.stars() == 3, "the shortest way earns three stars")
		_check(game.won, "walking out of the exit wins")
		_check(not game.step_forward(), "winning stops movement")

	var blocked := Game.new()
	while blocked.is_open(blocked.player, blocked.direction()):
		blocked.turn(1)
	var before := blocked.player
	_check(not blocked.step_forward() and blocked.player == before, "walls block the player")


func _test_stars() -> void:
	var found_long_dead_end := false
	for level in range(5, 60):
		var game := Game.new()
		game.start_level(level)
		var before := game.route_to_exit().size()
		# Walk ahead or turn off the route wherever possible, up to two squares deep.
		for step in 2:
			for quarter in 4:
				var next := game.player + game.direction()
				if (game.maze.can_move(game.player, game.direction())
						and game.maze.find_route(next, game.exit_cell).size() > game.route_to_exit().size()):
					game.step_forward()
					break
				game.turn(1)
		if game.route_to_exit().size() == before + 2:
			found_long_dead_end = true
			_check(game.mistakes == 1, "a long wrong path is one mistake")
			_check(game.stars() == 2, "one mistake earns two stars")
			game.turn(2)
			game.step_forward()
			_check(game.mistakes == 1, "coming back is not a mistake")
			game.turn(2)
			game.step_forward()
			_check(game.mistakes == 2, "going the wrong way again is another mistake")
	_check(found_long_dead_end, "the test found a wrong path to try")

	var bumping := Game.new()
	while bumping.is_open(bumping.player, bumping.direction()):
		bumping.turn(1)
	bumping.step_forward()
	_check(bumping.mistakes == 0, "bumping into a hedge is not a mistake")
	bumping.mistakes = 50
	_check(bumping.stars() == 1, "there is always at least one star")


func _test_progress() -> void:
	var path := "user://test_progress.cfg"
	DirAccess.remove_absolute(path)
	_check(Progress.load_level(path) == 1, "a new player starts at level 1")
	_check(Progress.load_stars(path) == 0, "a new player has no stars")
	Progress.save(6, 14, path)
	_check(Progress.load_stars(path) == 14, "stars are remembered")
	Progress.save_character(3, path)
	_check(Progress.load_level(path) == 6 and Progress.load_stars(path) == 14, "choosing a character keeps progress")
	_check(Progress.load_level(path) == 6, "progress is remembered")
	Progress.save(7, 17, path)
	_check(Progress.load_character(path) == 3, "progress keeps the character")
	FileAccess.open(path, FileAccess.WRITE).store_string("[progress]\nlevel=\"oops\"\n")
	_check(Progress.load_level(path) == 1, "a damaged file starts at level 1")
	DirAccess.remove_absolute(path)
