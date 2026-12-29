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
	_test_early_turns()
	_test_random_walking()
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


func _game_at(age_group: int, level: int) -> Game:
	var game := Game.new()
	game.age_group = age_group
	game.start_level(level)
	return game


# Holds one direction like a child would, until the animal reaches the next square.
func _walk_to(game: Game, next: Vector2i) -> bool:
	var direction := next - game.player
	for frame in 200:
		game.walk(direction, 0.02)
		_check(absf(game.offset.x) <= Game.SIDE_ROOM + 0.001 or absf(game.offset.y) <= Game.SIDE_ROOM + 0.001,
				"the animal never cuts through a corner")
		if game.player == next:
			return true
	return false


func _test_levels() -> void:
	for age_group in Config.AGE_GROUPS.size():
		var settings := Config.AGE_GROUPS[age_group]
		_check(_game_at(age_group, 1).maze.size.x == settings["first_size"], "each age starts at its own size")
		_check(_game_at(age_group, 500).maze.size.x == settings["max_size"], "mazes stop growing at the maximum size")
		if age_group > 0:
			_check(settings["first_size"] > Config.AGE_GROUPS[age_group - 1]["first_size"], "older children start bigger")
		for level in range(1, 60):
			var game := _game_at(age_group, level)
			_check(game.is_open(game.start, Vector2i.UP), "the path ahead is open at the start")
			_check(game.exit_cell != game.start, "the exit is not at the start")
			_check(not game.maze.contains(game.exit_cell + game.exit_direction), "the exit leads outside")
			_check(not game.landmarks.has(game.start), "the start is free of objects")


func _test_walking() -> void:
	for level in range(1, 60):
		var game := _game_at(level % Config.AGE_GROUPS.size(), level)
		var route := game.route_to_exit()
		route.append(game.exit_cell + game.exit_direction)
		for next in route.slice(1):
			_check(not game.won, "the game is not won early")
			_check(_walk_to(game, next), "the route can be walked")
		_check(game.stars() == 3, "the shortest way earns three stars")
		_check(game.won, "walking out of the exit wins")
		_check(game.walk(Vector2i.UP, 0.1) == 0.0, "winning stops movement")


func _test_stars() -> void:
	var found_long_dead_end := false
	for level in range(1, 60):
		var game := _game_at(2, level)
		var before := game.route_to_exit().size()
		# Leave the route wherever possible, up to two squares deep.
		for step in 2:
			for direction in Maze.DIRECTIONS:
				var next := game.player + direction
				if (game.maze.can_move(game.player, direction)
						and game.maze.find_route(next, game.exit_cell).size() > game.route_to_exit().size()):
					_walk_to(game, next)
					break
		if game.route_to_exit().size() == before + 2:
			found_long_dead_end = true
			_check(game.mistakes == 1, "a long wrong path is one mistake")
			_check(game.stars() == 2, "one mistake earns two stars")
			var dead_end := game.player
			_walk_to(game, game.route_to_exit()[1])
			_check(game.mistakes == 1, "coming back is not a mistake")
			_walk_to(game, dead_end)
			_check(game.mistakes == 2, "going the wrong way again is another mistake")
	_check(found_long_dead_end, "the test found a wrong path to try")

	var blocked := Game.new()
	for direction in Maze.DIRECTIONS:
		if not blocked.is_open(blocked.player, direction):
			var before := blocked.player
			for frame in 100:
				blocked.walk(direction, 0.05)
			_check(blocked.player == before, "hedges block the way")
			_check(blocked.offset.length() < 0.3, "the animal stops before the hedge")
	_check(blocked.mistakes == 0, "walking against a hedge is not a mistake")
	blocked.mistakes = 50
	_check(blocked.stars() == 1, "there is always at least one star")


# Pressing a side arrow a little early must turn at the next opening, not stop at the hedge.
func _test_early_turns() -> void:
	var tried := 0
	for level in range(1, 60):
		var game := _game_at(2, level)
		for cell in game.maze.cells():
			for way in Maze.DIRECTIONS:
				var side := Vector2i(-way.y, way.x)
				var next := cell + way
				if game.maze.can_move(cell, way) and not game.is_open(cell, side) and game.maze.can_move(next, side):
					game.player = cell
					game.offset = Vector2.ZERO
					while game.offset.dot(way) < 0.08:
						game.walk(way, 0.02)
					_check(game.leads_somewhere(side), "an early turn is understood")
					for frame in 150:
						game.walk(side, 0.02)
						if game.player == next + side:
							break
					_check(game.player == next + side, "an early turn takes the next opening")
					tried += 1
	_check(tried > 20, "the test found corners to try")


# Presses random directions for a long time, to look for ways to get stuck or slip through hedges.
func _test_random_walking() -> void:
	var rng := RandomNumberGenerator.new()
	for round in 40:
		var game := _game_at(round % 3, 1 + round)
		for press in 300:
			var direction := Maze.DIRECTIONS[rng.randi_range(0, 3)]
			for frame in rng.randi_range(1, 60):
				var before := game.player
				var old_position := game.position()
				var walked := game.walk(direction, 0.02)
				_check(walked <= 0.03, "the animal never jumps")
				if game.player != before:
					_check(game.is_open(before, game.player - before), "the animal only passes openings")
				_check(absf(game.offset.x) <= Game.SIDE_ROOM + 0.001 or absf(game.offset.y) <= Game.SIDE_ROOM + 0.001,
						"the animal stays between the hedges")
				_check((game.position() - old_position).dot(Vector2(direction)) > -0.001, "the animal never walks backward")
			if game.won:
				break
		if not game.won:
			var route := game.route_to_exit()
			route.append(game.exit_cell + game.exit_direction)
			for next in route.slice(1):
				_check(_walk_to(game, next), "the way out can always be walked")
			_check(game.won, "the animal never gets stuck")


func _test_progress() -> void:
	var path := "user://test_progress.cfg"
	DirAccess.remove_absolute(path)
	_check(Progress.load_number("stars", 0, path) == 0, "a new player starts fresh")
	Progress.save({"level_1": 6, "stars": 14}, path)
	Progress.save({"animal": 3}, path)
	_check(Progress.load_number("level_1", 1, path) == 6, "progress is remembered")
	_check(Progress.load_number("level_2", 1, path) == 1, "every age has its own level")
	_check(Progress.load_number("animal", 0, path) == 3, "the animal is remembered")
	FileAccess.open(path, FileAccess.WRITE).store_string("[progress]\nstars=\"oops\"\nlevel_1=-4\n")
	_check(Progress.load_number("stars", 0, path) == 0, "damaged text is ignored")
	_check(Progress.load_number("level_1", 1, path) == 1, "impossible numbers are ignored")
	Progress.save({"stars": 9, "age_group": 2}, path)
	Progress.clear(path)
	_check(Progress.load_number("stars", 0, path) == 0 and Progress.load_number("age_group", 5, path) == 5, "starting over forgets everything")
