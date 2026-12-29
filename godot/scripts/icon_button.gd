@tool
extends Button
## A big round button with a picture, for children who can't read yet.

enum Picture { FORWARD, LEFT, RIGHT, MAP, PLAY, CHARACTER }

@export var picture := Picture.FORWARD:
	set(value):
		picture = value
		queue_redraw()
@export var color := Color("3f8fe0"):
	set(value):
		color = value
		queue_redraw()


func _draw() -> void:
	var middle := size / 2
	var radius := minf(size.x, size.y) / 2 - 4
	var pressed_down := is_pressed()
	draw_circle(middle + Vector2(0, 4), radius, color.darkened(0.35), true, -1.0, true)
	if pressed_down:
		middle.y += 4
	draw_circle(middle, radius, color.lightened(0.12) if is_hovered() else color, true, -1.0, true)

	var r := radius * 0.5
	match picture:
		Picture.FORWARD:
			_shape(middle, r, [Vector2(0, -1), Vector2(1, 0.05), Vector2(0.4, 0.05), Vector2(0.4, 1),
					Vector2(-0.4, 1), Vector2(-0.4, 0.05), Vector2(-1, 0.05)])
		Picture.PLAY:
			_shape(middle, r, [Vector2(-0.6, -1), Vector2(1.05, 0), Vector2(-0.6, 1)])
		Picture.LEFT:
			_turn_arrow(middle, r, -1)
		Picture.RIGHT:
			_turn_arrow(middle, r, 1)
		Picture.CHARACTER:  # A bear's head.
			for side: float in [-1.0, 1.0]:
				draw_circle(middle + Vector2(0.72 * side, -0.62) * r, r * 0.4, Color.WHITE, true, -1.0, true)
			draw_circle(middle + Vector2(0, 0.1) * r, r, Color.WHITE, true, -1.0, true)
			for side: float in [-1.0, 1.0]:
				draw_circle(middle + Vector2(0.36 * side, -0.08) * r, r * 0.13, color, true, -1.0, true)
			draw_circle(middle + Vector2(0, 0.36) * r, r * 0.2, color, true, -1.0, true)
		Picture.MAP:
			draw_rect(Rect2(middle - Vector2(r, r), Vector2(r, r) * 2), Color.WHITE, false, r * 0.22)
			for wall: Array in [[Vector2(-0.35, -1), Vector2(-0.35, 0.35)], [Vector2(0.35, 1), Vector2(0.35, -0.35)]]:
				draw_line(middle + wall[0] * r, middle + wall[1] * r, Color.WHITE, r * 0.22)


func _shape(middle: Vector2, scale_by: float, points: Array[Vector2]) -> void:
	var corners := PackedVector2Array()
	for point in points:
		corners.append(middle + point * scale_by)
	draw_colored_polygon(corners, Color.WHITE)


# A road that goes up and then bends to one side (-1 for left, 1 for right).
func _turn_arrow(middle: Vector2, r: float, side: int) -> void:
	var road := PackedVector2Array([Vector2(-0.6 * side, 1) * r + middle])
	for i in 9:
		var angle := PI / 2 * i / 8
		road.append(middle + Vector2((-0.6 + 0.6 * (1 - cos(angle))) * side, 0.15 - 0.6 * sin(angle)) * r)
	road.append(middle + Vector2(0.3 * side, -0.45) * r)
	draw_polyline(road, Color.WHITE, r * 0.5)
	_shape(middle, r, [Vector2(0.25 * side, -1.1), Vector2(1.1 * side, -0.45), Vector2(0.25 * side, 0.2)])
