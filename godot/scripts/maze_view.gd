extends Control
## Draws the current state of the game. Call queue_redraw() after a change.

const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Maze := preload("res://scripts/maze.gd")

var game: Game


func _draw() -> void:
	if game == null:
		return

	# The largest square that fits, centered.
	var side := minf(size.x, size.y)
	var origin := (size - Vector2.ONE * side) / 2
	var wall := maxf(2.0, side / game.maze.size.x / 9)
	var cell := (side - wall) / game.maze.size.x
	origin += Vector2.ONE * wall / 2

	draw_rect(Rect2(origin, Vector2.ONE * cell * game.maze.size.x), Config.FLOOR_COLOR)

	var trail_width := cell * 0.3
	for i in game.trail.size():
		var point := _center(game.trail[i], origin, cell)
		draw_circle(point, trail_width / 2, Config.TRAIL_COLOR)
		if i > 0:
			draw_line(_center(game.trail[i - 1], origin, cell), point, Config.TRAIL_COLOR, trail_width)

	var goal_size := Vector2.ONE * cell * 0.5
	draw_rect(Rect2(_center(game.goal, origin, cell) - goal_size / 2, goal_size), Config.GOAL_COLOR)
	draw_circle(_center(game.player, origin, cell), cell * 0.28, Config.PLAYER_COLOR, true, -1.0, true)

	for y in game.maze.size.y:
		for x in game.maze.size.x:
			_draw_walls(Vector2i(x, y), origin, cell, wall)


func _draw_walls(at: Vector2i, origin: Vector2, cell: float, wall: float) -> void:
	for direction in Maze.DIRECTIONS:
		if game.maze.can_move(at, direction):
			continue
		var middle := _center(at, origin, cell) + Vector2(direction) * cell / 2
		# Extends half a wall past each end so corners join up.
		var along := Vector2(direction).orthogonal().abs() * (cell + wall)
		var thickness := Vector2(direction).abs() * wall
		draw_rect(Rect2(middle - (along + thickness) / 2, along + thickness), Config.WALL_COLOR)


func _center(at: Vector2i, origin: Vector2, cell: float) -> Vector2:
	return origin + (Vector2(at) + Vector2.ONE / 2) * cell
