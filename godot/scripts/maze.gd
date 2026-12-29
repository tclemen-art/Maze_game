extends RefCounted
## Builds mazes. Nothing here touches the screen, so it is easy to test.

# Clockwise from the top of the map, so turning right is the next one in the list.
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
		_openings[[cell, chosen]] = true
		_openings[[cell + chosen, -chosen]] = true
		visited[cell + chosen] = true
		path.append(cell + chosen)


func contains(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(cell)


func can_move(cell: Vector2i, direction: Vector2i) -> bool:
	return _openings.has([cell, direction])


func cells() -> Array[Vector2i]:
	var all: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			all.append(Vector2i(x, y))
	return all


## The cells to walk through from `start` to `end`, including both.
func find_route(start: Vector2i, end: Vector2i) -> Array[Vector2i]:
	var came_from := {start: start}
	var queue: Array[Vector2i] = [start]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for direction in DIRECTIONS:
			if can_move(cell, direction) and not came_from.has(cell + direction):
				came_from[cell + direction] = cell
				queue.append(cell + direction)

	var route: Array[Vector2i] = []
	if came_from.has(end):
		route.append(end)
		while route[0] != start:
			route.push_front(came_from[route[0]])
	return route
