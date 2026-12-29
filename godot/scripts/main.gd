extends Node3D
## Runs the game: choose a character, look at the map, swoop down into the maze, walk out, celebrate.

const CharacterCard := preload("res://scripts/character_card.gd")
const Characters := preload("res://scripts/characters.gd")
const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Progress := preload("res://scripts/progress.gd")

enum State { PICKING, MAP, BUSY, WALKING, WON }

const NOTHING := ""
const KEYS := {
	KEY_UP: "forward", KEY_W: "forward",
	KEY_LEFT: "left", KEY_A: "left",
	KEY_RIGHT: "right", KEY_D: "right",
	KEY_DOWN: "around", KEY_S: "around",
}
const MAP_FOV := 30.0
const WALK_FOV := 75.0

const MESSAGES := {
	1: "Hooray! You found the way out!",
	2: "Great job! Only a few wrong turns!",
	3: "Perfect! No wrong turns!",
}

var game := Game.new()
var total_stars := 0
var state := State.MAP
var _next_action := NOTHING  # Remembers a press made while the last move is finishing.
var _yaw := 0.0
var _reward: Tween
var _swoop := 0.0  # 0 is the map, 1 is inside the maze.

@onready var world := $World
@onready var start_over_timer: Timer = $StartOverTimer
@onready var camera: Camera3D = $Camera
@onready var sounds := $Sounds


func _ready() -> void:
	%GoButton.pressed.connect(_enter_maze)
	%NextButton.pressed.connect(_next_level)
	%MapButton.pressed.connect(_look_at_map)
	%ForwardButton.button_down.connect(_ask_for.bind("forward"))
	%LeftButton.button_down.connect(_ask_for.bind("left"))
	%RightButton.button_down.connect(_ask_for.bind("right"))
	%CharacterButton.pressed.connect(_show_picker)
	%LevelLabel.gui_input.connect(_on_level_label_input)
	start_over_timer.timeout.connect(_start_over)
	get_viewport().size_changed.connect(_place_camera)
	total_stars = Progress.load_stars()
	game.start_level(Progress.load_level())
	world.character = mini(Progress.load_character(), Characters.COUNT - 1)
	for kind in Characters.COUNT:
		var card := CharacterCard.new(kind)
		card.pressed.connect(_pick_character.bind(kind))
		%Cards.add_child(card)
	_start_level()
	_show_picker()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	var key: Key = event.physical_keycode
	if state == State.PICKING and KEYS.get(key) in ["left", "right"]:
		var step := 1 if KEYS[key] == "right" else -1
		_highlight_card(posmod(world.character + step, Characters.COUNT))
	elif KEYS.has(key):
		_ask_for(KEYS[key])
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		if state == State.PICKING:
			_pick_character(world.character)
		elif state == State.MAP:
			_enter_maze()
		elif state == State.WON:
			_next_level()
	elif key == KEY_M:
		_look_at_map()


func _process(_delta: float) -> void:
	if state != State.WALKING:
		return
	var action := _next_action
	_next_action = NOTHING
	if action == NOTHING and _is_forward_held() and game.is_open(game.player, game.direction()):
		action = "forward"
	match action:
		"forward": _step()
		"left": _turn(-1)
		"right": _turn(1)
		"around": _turn(2)


func _ask_for(action: String) -> void:
	if %WalkButtons.visible:
		_next_action = action


func _is_forward_held() -> bool:
	return (%ForwardButton.is_pressed() or Input.is_physical_key_pressed(KEY_UP)
			or Input.is_physical_key_pressed(KEY_W))


func _show_picker() -> void:
	if state != State.MAP:
		return
	world.hide_footprints()
	_highlight_card(world.character)
	_set_state(State.PICKING)


func _highlight_card(kind: int) -> void:
	world.character = kind
	for card in %Cards.get_children():
		card.is_chosen = card.kind == kind


func _pick_character(kind: int) -> void:
	if state != State.PICKING:
		return
	state = State.BUSY
	_highlight_card(kind)
	Progress.save_character(kind)
	world.set_character(kind)
	sounds.play("go")
	await %Cards.get_child(kind).hop()
	_show_map()


func _start_level() -> void:
	world.build(game)
	_yaw = 0.0
	_swoop = 0.0
	_show_map()


func _next_level() -> void:
	if state == State.WON:
		game.next_level()
		_start_level()


# For grown-ups: holding the level number on the map goes back to level 1 with no stars.
func _on_level_label_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and state == State.MAP:
			start_over_timer.start()
		else:
			start_over_timer.stop()


func _start_over() -> void:
	if state == State.MAP:
		total_stars = 0
		Progress.save(1, total_stars)
		game.start_level(1)
		_start_level()


func _show_map() -> void:
	_set_state(State.MAP)
	_place_camera()
	if game.level <= Config.LAST_LEVEL_WITH_FOOTPRINTS:
		world.show_footprints()


func _enter_maze() -> void:
	if state != State.MAP:
		return
	_set_state(State.BUSY)
	sounds.play("go")
	world.hide_footprints()
	await _swoop_to(1.0)
	_set_state(State.WALKING)


func _look_at_map() -> void:
	if state != State.WALKING or not Config.CAN_LOOK_AGAIN:
		return
	_set_state(State.BUSY)
	await _swoop_to(0.0)
	_show_map()


func _step() -> void:
	var before := camera.position
	var moved := game.step_forward()
	state = State.BUSY
	var tween := create_tween()
	if moved:
		sounds.play("step")
		tween.tween_property(camera, "position", world.eye_position(), Config.STEP_TIME)
	else:
		sounds.play("bump")
		var ahead := before - camera.basis.z * 0.25
		tween.tween_property(camera, "position", ahead, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		tween.tween_property(camera, "position", before, 0.2).set_trans(Tween.TRANS_SINE)
	await tween.finished
	if game.won:
		total_stars += game.stars()
		Progress.save(game.level + 1, total_stars)
		_set_state(State.WON)
		_celebrate()
	else:
		state = State.WALKING


# Shows the earned stars one after another, with fireworks for a perfect round.
func _celebrate() -> void:
	sounds.play("win")
	world.collect_star()
	%Confetti.restart()
	_reward = create_tween()
	_reward.tween_interval(0.7)
	var icons := %Reward.get_children()
	for i in icons.size():
		var icon: Control = icons[i]
		icon.earned = i < game.stars()
		icon.pivot_offset = icon.size / 2
		icon.scale = Vector2.ZERO
		if icon.earned:
			_reward.tween_callback(sounds.play.bind("star%d" % (i + 1)))
		_reward.tween_property(icon, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if game.stars() == 3:
		_reward.tween_callback(%Fireworks.start)


func _turn(quarter_turns: int) -> void:
	game.turn(quarter_turns)
	state = State.BUSY
	_yaw -= quarter_turns * PI / 2
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera, "rotation:y", _yaw, Config.TURN_TIME * absi(quarter_turns))
	await tween.finished
	state = State.WALKING


func _swoop_to(target: float) -> void:
	var tween := create_tween()
	tween.tween_method(_set_swoop, _swoop, target, Config.SWOOP_TIME)
	await tween.finished


func _set_swoop(amount: float) -> void:
	_swoop = amount
	_place_camera()


# Moves the camera between high above the map and the child's eyes, while the walls grow.
func _place_camera() -> void:
	if state == State.WALKING or state == State.WON:
		return
	var view := get_viewport().get_visible_rect().size
	var fits := minf(1.0, view.x / view.y) * 0.84
	var half_view: float = world.radius() / fits
	var height := half_view / tan(deg_to_rad(MAP_FOV / 2))
	var banner_space := half_view * 0.08  # Moves the map down a little, below the banner.
	var eye: Vector3 = world.eye_position()

	# Sideways movement finishes first, so the camera drops in between the walls.
	var sideways := smoothstep(0.0, 0.65, _swoop)
	var down := smoothstep(0.0, 1.0, _swoop)
	camera.position = Vector3(eye.x * sideways, lerpf(height, eye.y, down), lerpf(-banner_space, eye.z, sideways))
	var looking_down := Quaternion.from_euler(Vector3(-PI / 2, 0, 0))
	var looking_ahead := Quaternion.from_euler(Vector3(0, _yaw, 0))
	camera.quaternion = looking_down.slerp(looking_ahead, smoothstep(0.35, 1.0, _swoop))
	camera.fov = lerpf(MAP_FOV, WALK_FOV, down)
	var depth := smoothstep(0.1, 0.7, _swoop)
	world.set_depth(depth)
	world.place_character(depth, camera.position.y > 4.0)


func _set_state(new_state: State) -> void:
	state = new_state
	_next_action = NOTHING
	%Banner.visible = state in [State.PICKING, State.MAP, State.WON]
	match state:
		State.PICKING: %Message.text = "Who do you want to be?"
		State.WON: %Message.text = MESSAGES[game.stars()]
		_: %Message.text = "Remember the way to the star!"
	%Picker.visible = state == State.PICKING
	%CharacterButton.visible = state == State.MAP
	%Reward.visible = state == State.WON
	if state != State.WON:
		%Fireworks.stop()
		if _reward != null:
			_reward.kill()
	%TotalStars.text = str(total_stars)
	%Confetti.visible = state == State.WON
	%GoButton.visible = state == State.MAP
	%NextButton.visible = state == State.WON
	%WalkButtons.visible = state == State.WALKING
	%MapButton.visible = state == State.WALKING and Config.CAN_LOOK_AGAIN
	%LevelLabel.text = "Level %d" % game.level
