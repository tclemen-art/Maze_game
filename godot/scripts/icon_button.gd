@tool
extends Button
## A big round button with a picture, for children who can't read yet.

enum Picture { UP, LEFT, RIGHT, DOWN, MAP, PLAY, ANIMAL, LABEL, GEAR }

@export var picture := Picture.UP:
	set(value):
		picture = value
		queue_redraw()
@export var color := Color("6d93b5"):
	set(value):
		color = value
		queue_redraw()

## Only shown with Picture.LABEL.
var label := "":
	set(value):
		label = value
		queue_redraw()


# When a button disappears under a finger, Godot never sees the release and would ignore the
# next press. Switching it off and on again makes it forget the old press.
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not Engine.is_editor_hint() and is_visible_in_tree():
		disabled = true
		disabled = false


func _draw() -> void:
	var middle := size / 2
	var radius := minf(size.x, size.y) / 2 - 4
	draw_circle(middle + Vector2(0, 4), radius, color.darkened(0.25), true, -1.0, true)
	if is_pressed():
		middle.y += 4
	draw_circle(middle, radius, color.lightened(0.1) if is_hovered() else color, true, -1.0, true)

	var white := Color("fdfaf3")
	var r := radius * 0.5
	match picture:
		Picture.UP: _arrow(middle, r, 0.0)
		Picture.RIGHT: _arrow(middle, r, PI / 2)
		Picture.DOWN: _arrow(middle, r, PI)
		Picture.LEFT: _arrow(middle, r, -PI / 2)
		Picture.PLAY:
			_shape(middle, r, 0.0, [Vector2(-0.6, -1), Vector2(1.05, 0), Vector2(-0.6, 1)])
		Picture.ANIMAL:  # A bear's head.
			for side: float in [-1.0, 1.0]:
				draw_circle(middle + Vector2(0.72 * side, -0.62) * r, r * 0.4, white, true, -1.0, true)
			draw_circle(middle + Vector2(0, 0.1) * r, r, white, true, -1.0, true)
			for side: float in [-1.0, 1.0]:
				draw_circle(middle + Vector2(0.36 * side, -0.08) * r, r * 0.13, color, true, -1.0, true)
			draw_circle(middle + Vector2(0, 0.36) * r, r * 0.2, color, true, -1.0, true)
		Picture.MAP:
			draw_rect(Rect2(middle - Vector2(r, r), Vector2(r, r) * 2), white, false, r * 0.22)
			for wall: Array in [[Vector2(-0.35, -1), Vector2(-0.35, 0.35)], [Vector2(0.35, 1), Vector2(0.35, -0.35)]]:
				draw_line(middle + wall[0] * r, middle + wall[1] * r, white, r * 0.22)
		Picture.GEAR:
			for i in 8:
				var tooth := Vector2.UP.rotated(TAU * i / 8) * r
				draw_line(middle + tooth * 0.6, middle + tooth * 1.1, white, r * 0.36)
			draw_circle(middle, r * 0.8, white, true, -1.0, true)
			draw_circle(middle, r * 0.34, color, true, -1.0, true)
		Picture.LABEL:
			var font := get_theme_default_font()
			var baseline := middle + Vector2(-radius, font.get_ascent(28) / 2 - 3)
			draw_string(font, baseline, label, HORIZONTAL_ALIGNMENT_CENTER, radius * 2, 28, white)


func _arrow(middle: Vector2, scale_by: float, angle: float) -> void:
	_shape(middle, scale_by, angle, [Vector2(0, -1), Vector2(1, 0.05), Vector2(0.4, 0.05), Vector2(0.4, 1),
			Vector2(-0.4, 1), Vector2(-0.4, 0.05), Vector2(-1, 0.05)])


func _shape(middle: Vector2, scale_by: float, angle: float, points: Array[Vector2]) -> void:
	var corners := PackedVector2Array()
	for point in points:
		corners.append(middle + point.rotated(angle) * scale_by)
	draw_colored_polygon(corners, Color("fdfaf3"))
