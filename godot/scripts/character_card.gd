extends Button
## A card that shows one character in 3D. Children tap it to choose who they want to be.

const Characters := preload("res://scripts/characters.gd")
const Config := preload("res://scripts/config.gd")

const COLORS: Array[Color] = [
	Color("ffe3a8"), Color("ffd0e0"), Color("cdeffb"), Color("e3d4fa"), Color("c9ecc0"), Color("ffd3b8"),
]

var kind := 0
var is_chosen := false:
	set(value):
		is_chosen = value
		queue_redraw()

var _figure: Node3D
var _is_hopping := false


func _init(character_kind: int) -> void:
	kind = character_kind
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
	light.light_energy = 0.4
	stage.add_child(light)

	var surroundings := Environment.new()
	surroundings.background_mode = Environment.BG_COLOR
	surroundings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	surroundings.ambient_light_color = Color.WHITE
	surroundings.ambient_light_energy = 0.6
	var camera := Camera3D.new()
	camera.environment = surroundings
	camera.fov = 30
	camera.position = Vector3(0, 1.05, -4.1)
	camera.rotation_degrees = Vector3(-2, 180, 0)
	stage.add_child(camera)

	_figure = Characters.build(kind)
	stage.add_child(_figure)


func _process(_delta: float) -> void:
	if is_visible_in_tree() and not _is_hopping:
		_figure.rotation.y = sin(Time.get_ticks_msec() / 900.0 + kind) * 0.3


func _draw() -> void:
	var card := StyleBoxFlat.new()
	card.bg_color = COLORS[kind].lightened(0.35) if is_hovered() else COLORS[kind]
	card.set_corner_radius_all(36)
	card.set_border_width_all(8)
	card.border_color = Config.STAR_COLOR if is_chosen else Color("fffaf0")
	draw_style_box(card, Rect2(Vector2.ZERO, size))


## Two happy jumps. Wait for this before leaving the screen.
func hop() -> void:
	_is_hopping = true
	_figure.rotation.y = 0.0
	var jump := create_tween()
	for i in 2:
		jump.tween_property(_figure, "position:y", 0.3, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		jump.tween_property(_figure, "position:y", 0.0, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await jump.finished
	_is_hopping = false
