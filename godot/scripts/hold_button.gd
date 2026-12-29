extends Button
## A wide menu button with text. With a hold time, it only works when it is held that long,
## so that a child can't trigger it with a quick tap.

signal chosen

@export var color := Color("6d93b5")
@export var hold_time := 0.0

var _held_for := 0.0


func _ready() -> void:
	for look: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = color.darkened(0.1) if "pressed" in look else color
		box.set_corner_radius_all(24)
		add_theme_stylebox_override(look, box)
	for look: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		add_theme_color_override(look, Color("fdfaf3"))
	if hold_time == 0.0:
		pressed.connect(chosen.emit)


func _process(delta: float) -> void:
	if hold_time == 0.0:
		return
	var before := _held_for
	_held_for = _held_for + delta if is_pressed() and is_visible_in_tree() else 0.0
	if before != _held_for:
		queue_redraw()
	if before < hold_time and _held_for >= hold_time:
		chosen.emit()


# A bar that fills up while the button is held.
func _draw() -> void:
	if _held_for > 0.0:
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("fdfaf3")
		bar.set_corner_radius_all(5)
		var full := size.x - 48.0
		draw_style_box(bar, Rect2(24, size.y - 18, maxf(10.0, full * minf(_held_for / hold_time, 1.0)), 10))
