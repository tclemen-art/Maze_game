extends RefCounted
## Builds mazes. Nothing here touches the screen, so it is easy to test.

const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var size: Vector2i

# Openings between cells. The key is [cell, direction]; anything missing is a wall.
var _openings := {}


## Creates a maze in which every cell can be reached by exactly one route.
## Give `rng` a fixed seed to get the same maze every time.
func _init(maze_size: Vector2i, rng: RandomNumberGenerator) -> void:
	size = maze_size
	var visited := {Vector2i.ZERO: true}
	var path: Array[Vector2i] = [Vector2i.ZERO]

	# Carve into a random unvisited neighbor; at a dead end, step back.
	while not path.is_empty():
		var cell: Vector2i = path.back()
		var options: Array[Vector2i] = []
		for direction in DIRECTIONS:
			if contains(cell + direction) and not visited.has(cell + direction):
				options.append(direction)

		if options.is_empty():
			path.pop_back()
			continue

		var chosen := options[rng.randi_range(0, options.size() - 1)]
		open_wall(cell, chosen)
		visited[cell + chosen] = true
		path.append(cell + chosen)


func contains(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(cell)


## Removes the wall between a cell and its neighbor, on both sides.
func open_wall(cell: Vector2i, direction: Vector2i) -> void:
	_openings[[cell, direction]] = true
	_openings[[cell + direction, -direction]] = true


func can_move(cell: Vector2i, direction: Vector2i) -> bool:
	return _openings.has([cell, direction])


## Walks the whole maze and returns the farthest cell, its distance and the cells reached.
func find_farthest(start: Vector2i) -> Dictionary:
	var distances := {start: 0}
	var queue: Array[Vector2i] = [start]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for direction in DIRECTIONS:
			var next := cell + direction
			if can_move(cell, direction) and not distances.has(next):
				distances[next] = distances[cell] + 1
				queue.append(next)

	var farthest: Vector2i = queue.back()
	return {"cell": farthest, "distance": distances[farthest], "reached": queue.size()}
