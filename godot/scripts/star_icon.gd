@tool
extends Control
## A star for the reward: gold when earned, pale when not.

const Config := preload("res://scripts/config.gd")

@export var earned := true:
	set(value):
		earned = value
		queue_redraw()


func _draw() -> void:
	var radius := minf(size.x, size.y) / 2
	_draw_star(radius, Color("fffaf0"))
	_draw_star(radius * 0.8, Config.STAR_COLOR if earned else Color("cbd3dc"))


func _draw_star(radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var length := radius if i % 2 == 0 else radius * 0.55
		points.append(size / 2 + Vector2.UP.rotated(TAU * i / 10) * length)
	draw_colored_polygon(points, color)
