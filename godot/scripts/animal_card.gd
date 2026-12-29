extends Button
## A card that shows an animal in 3D, with an optional label. Used to choose the age and the animal.

const Animal := preload("res://scripts/animal.gd")
const Config := preload("res://scripts/config.gd")

var is_chosen := false:
	set(value):
		is_chosen = value
		queue_redraw()

var _caption := ""
var _animal: Animal


func _init(kind: int, caption := "", animal_size := 1.0) -> void:
	_caption = caption
	_animal = Animal.new(kind)
	_animal.scale = Vector3.ONE * animal_size
	custom_minimum_size = Vector2(210, 210)
	focus_mode = Control.FOCUS_NONE


func _ready() -> void:
	var frame := SubViewportContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.stretch = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)

	var stage := SubViewport.new()
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.handle_input_locally = false
	stage.gui_disable_input = true
	frame.add_child(stage)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, 205, 0)
	light.light_energy = 0.35
	stage.add_child(light)

	var surroundings := Environment.new()
	surroundings.background_mode = Environment.BG_COLOR
	surroundings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	surroundings.ambient_light_color = Color.WHITE
	surroundings.ambient_light_energy = 0.55
	var camera := Camera3D.new()
	camera.environment = surroundings
	camera.fov = 30
	camera.position = Vector3(0, 1.05, -4.1)
	camera.rotation_degrees = Vector3(-2, 180, 0)
	stage.add_child(camera)
	stage.add_child(_animal)

	if _caption != "":
		_animal.position.y = 0.55
		var label := Label.new()
		label.text = _caption
		label.add_theme_font_size_override("font_size", 46)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_top = -72
		label.offset_bottom = -12
		add_child(label)


func _draw() -> void:
	var card := StyleBoxFlat.new()
	card.bg_color = Color("faf5ea") if is_hovered() else Color("f1e9d9")
	card.set_corner_radius_all(36)
	card.set_border_width_all(8)
	card.border_color = Config.STAR_COLOR if is_chosen else Color("faf5ea")
	draw_style_box(card, Rect2(Vector2.ZERO, size))


## A happy little jump. Wait for this before leaving the screen.
func hop() -> void:
	_animal.is_jumping = true
	await get_tree().create_timer(0.7, false).timeout
	_animal.is_jumping = false
