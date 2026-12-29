extends Control
## A round pad with four arrows. Hold it to walk. A finger can slide from one arrow to another.

const Maze := preload("res://scripts/maze.gd")

const PAD_COLOR := Color("6d93b5")
const ARROW_COLOR := Color("fdfaf3")
const DEAD_ZONE := 0.14  # The very middle does nothing, as a share of the pad's radius.

## The arrow that is held, as an index into Maze.DIRECTIONS, or -1 for none.
var held := -1


func _notification(what: int) -> void:
	# When the pad disappears under a finger, the release never arrives.
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_hold(-1)


func _has_point(point: Vector2) -> bool:
	return point.distance_to(size / 2) <= _radius()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_hold(_arrow_at(event.position) if event.pressed else -1)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_hold(_arrow_at(event.position))


func _arrow_at(point: Vector2) -> int:
	var from_middle := point - size / 2
	if from_middle.length() < _radius() * DEAD_ZONE:
		return held
	# Quarter turns clockwise from the top, the same order as Maze.DIRECTIONS.
	return posmod(roundi(Vector2.UP.angle_to(from_middle) / (PI / 2)), 4)


func _hold(arrow: int) -> void:
	if arrow != held:
		held = arrow
		queue_redraw()


func _radius() -> float:
	return minf(size.x, size.y) / 2 - 4


func _draw() -> void:
	var middle := size / 2
	var radius := _radius()
	draw_circle(middle + Vector2(0, 4), radius, PAD_COLOR.darkened(0.25), true, -1.0, true)
	draw_circle(middle, radius, PAD_COLOR, true, -1.0, true)
	for i in 4:
		var angle := i * PI / 2
		var at := middle + Vector2.UP.rotated(angle) * radius * 0.62
		if i == held:
			draw_circle(at, radius * 0.33, PAD_COLOR.darkened(0.25), true, -1.0, true)
		var corners := PackedVector2Array()
		for corner: Vector2 in [Vector2(0, -0.22), Vector2(0.24, 0.14), Vector2(-0.24, 0.14)]:
			corners.append(at + corner.rotated(angle) * radius)
		draw_colored_polygon(corners, ARROW_COLOR)
