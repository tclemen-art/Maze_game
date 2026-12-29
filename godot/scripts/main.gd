extends Node3D
## Runs the game: choose an age and an animal, look at the map, walk out of the maze, celebrate.

const Animal := preload("res://scripts/animal.gd")
const AnimalCard := preload("res://scripts/animal_card.gd")
const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Progress := preload("res://scripts/progress.gd")

enum State { AGE, ANIMAL, MAP, BUSY, WALKING, WON }

const NOTHING := -100
# How far to turn before walking, in quarter turns to the right.
const KEYS := {
	KEY_UP: 0, KEY_W: 0,
	KEY_RIGHT: 1, KEY_D: 1,
	KEY_DOWN: 2, KEY_S: 2,
	KEY_LEFT: -1, KEY_A: -1,
}
const MAP_FOV := 30.0
const WALK_FOV := 58.0
const MESSAGES := {
	1: "Hooray! You found the way out!",
	2: "Great job! Only a few wrong turns!",
	3: "Perfect! No wrong turns!",
}

var game := Game.new()
var total_stars := 0
var state := State.MAP
var _next_step := NOTHING  # Remembers a press made while the last step is finishing.
var _yaw := 0.0  # Where the animal looks.
var _camera_yaw := 0.0  # Follows a little more slowly.
var _swoop := 0.0  # 0 is the map, 1 is inside the maze.
var _is_following := false
var _reward: Tween

@onready var world := $World
@onready var start_over_timer: Timer = $StartOverTimer
@onready var camera: Camera3D = $Camera
@onready var sounds := $Sounds


func _ready() -> void:
	%GoButton.pressed.connect(_enter_maze)
	%NextButton.pressed.connect(_next_level)
	%MapButton.pressed.connect(_look_at_map)
	%UpButton.button_down.connect(_ask_for.bind(0))
	%RightButton.button_down.connect(_ask_for.bind(1))
	%DownButton.button_down.connect(_ask_for.bind(2))
	%LeftButton.button_down.connect(_ask_for.bind(-1))
	%AnimalButton.pressed.connect(_show_animals)
	%AgeButton.pressed.connect(_show_ages)
	%LevelLabel.gui_input.connect(_on_level_label_input)
	start_over_timer.timeout.connect(_start_over)
	get_viewport().size_changed.connect(_on_size_changed)
	_add_cards()

	total_stars = Progress.load_number("stars", 0)
	world.animal_kind = mini(Progress.load_number("animal", 0), Animal.COUNT - 1)
	var saved_age := Progress.load_number("age_group", Config.AGE_GROUPS.size())
	var is_age_known := saved_age < Config.AGE_GROUPS.size()
	game.age_group = saved_age if is_age_known else 0
	_start_level(_saved_level())
	if is_age_known:
		_show_animals()
	else:
		_show_ages()


func _add_cards() -> void:
	for group in Config.AGE_GROUPS.size():
		# The same bear, growing up.
		var card := AnimalCard.new(0, Config.AGE_GROUPS[group]["name"], 0.45 + 0.14 * group)
		card.pressed.connect(_pick_age.bind(group))
		%AgeCards.add_child(card)
	for kind in Animal.COUNT:
		var card := AnimalCard.new(kind)
		card.pressed.connect(_pick_animal.bind(kind))
		%AnimalCards.add_child(card)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	var key: Key = event.physical_keycode
	if KEYS.has(key):
		if state == State.ANIMAL and absi(KEYS[key]) == 1:
			_highlight_animal(posmod(world.animal_kind + KEYS[key], Animal.COUNT))
		else:
			_ask_for(KEYS[key])
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		match state:
			State.ANIMAL: _pick_animal(world.animal_kind)
			State.MAP: _enter_maze()
			State.WON: _next_level()
	elif key == KEY_M:
		_look_at_map()


func _process(delta: float) -> void:
	if state == State.WALKING:
		var step := _next_step
		_next_step = NOTHING
		if step == NOTHING and _is_up_held() and game.is_open(game.player, game.direction()):
			step = 0
		if step == NOTHING:
			world.animal.is_walking = false
		else:
			_step(step)
	if _is_following:
		camera.transform = _view_from_behind(world.animal.position, _camera_yaw)
		world.duck_hedges(camera.position, delta)


func _ask_for(quarter_turns: int) -> void:
	if %WalkButtons.visible:
		_next_step = quarter_turns


func _is_up_held() -> bool:
	return (%UpButton.is_pressed() or Input.is_physical_key_pressed(KEY_UP)
			or Input.is_physical_key_pressed(KEY_W))


#region Choosing

func _show_ages() -> void:
	if state in [State.MAP, State.ANIMAL]:
		world.hide_footprints()
		_highlight(%AgeCards, game.age_group)
		_set_state(State.AGE)


func _pick_age(group: int) -> void:
	if state != State.AGE:
		return
	state = State.BUSY
	_highlight(%AgeCards, group)
	Progress.save({"age_group": group})
	sounds.play("go")
	await %AgeCards.get_child(group).hop()
	game.age_group = group
	_start_level(_saved_level())
	_show_animals()


func _show_animals() -> void:
	if state == State.MAP:
		world.hide_footprints()
		_highlight_animal(world.animal_kind)
		_set_state(State.ANIMAL)


func _highlight_animal(kind: int) -> void:
	world.animal_kind = kind
	_highlight(%AnimalCards, kind)


func _pick_animal(kind: int) -> void:
	if state != State.ANIMAL:
		return
	state = State.BUSY
	_highlight_animal(kind)
	Progress.save({"animal": kind})
	world.set_animal(kind)
	sounds.play("go")
	await %AnimalCards.get_child(kind).hop()
	_show_map()


func _highlight(cards: Node, index: int) -> void:
	for card in cards.get_children():
		card.is_chosen = card.get_index() == index

#endregion
#region Levels and map

# Every age group has its own level, so brothers and sisters can share a tablet.
func _level_key() -> String:
	return "level_%d" % game.age_group


func _saved_level() -> int:
	return maxi(Progress.load_number(_level_key(), 1), 1)


func _start_level(level: int) -> void:
	game.start_level(level)
	world.build(game)
	_yaw = 0.0
	_camera_yaw = 0.0
	_swoop = 0.0
	_show_map()


func _next_level() -> void:
	if state == State.WON:
		_start_level(game.level + 1)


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
		Progress.save({_level_key(): 1, "stars": 0})
		_start_level(1)


func _show_map() -> void:
	_is_following = false
	_set_state(State.MAP)
	_place_camera()
	if game.has_footprints():
		world.show_footprints()


func _enter_maze() -> void:
	if state != State.MAP:
		return
	_set_state(State.BUSY)
	sounds.play("go")
	world.hide_footprints()
	await _swoop_to(1.0)
	_camera_yaw = _yaw
	_is_following = true
	_set_state(State.WALKING)


func _look_at_map() -> void:
	if state != State.WALKING or not Config.CAN_LOOK_AGAIN:
		return
	_is_following = false
	world.animal.is_walking = false
	_set_state(State.BUSY)
	await _swoop_to(0.0)
	_show_map()


func _swoop_to(target: float) -> void:
	var tween := create_tween()
	tween.tween_method(_set_swoop, _swoop, target, Config.SWOOP_TIME)
	await tween.finished


func _set_swoop(amount: float) -> void:
	_swoop = amount
	_place_camera()
	world.duck_hedges(camera.position, get_process_delta_time())

#endregion
#region Walking

func _step(quarter_turns: int) -> void:
	state = State.BUSY
	var animal: Animal = world.animal
	var new_yaw := _yaw - quarter_turns * PI / 2
	if not game.step(quarter_turns):
		await _bump(new_yaw)
		state = State.WALKING
		return

	sounds.play("step")
	_yaw = new_yaw
	animal.is_walking = true
	if game.won:
		await _leave_maze()
		return
	# The animal turns quickly and walks. The camera swings around behind it more gently.
	var tween := create_tween().set_parallel()
	tween.tween_property(animal, "rotation:y", _yaw, 0.3)
	tween.tween_property(animal, "position", world.to_world(game.player), Config.STEP_TIME)
	if quarter_turns != 0:
		var turn_time := Config.TURN_TIME * (1.4 if quarter_turns == 2 else 1.0)
		tween.tween_property(self, "_camera_yaw", _yaw, turn_time).set_trans(Tween.TRANS_SINE)
	await tween.finished
	state = State.WALKING


# The animal looks at the hedge, bumps it softly and turns back.
func _bump(toward: float) -> void:
	var animal: Animal = world.animal
	animal.is_walking = false
	sounds.play("bump")
	var home: Vector3 = animal.position
	var nudge := Vector3.FORWARD.rotated(Vector3.UP, toward) * 0.3
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(animal, "rotation:y", toward, 0.18)
	tween.tween_property(animal, "position", home + nudge, 0.12)
	tween.tween_property(animal, "position", home, 0.18)
	tween.tween_property(animal, "rotation:y", _yaw, 0.18)
	await tween.finished


# Walks through the rainbow to the star. The camera stops behind the rainbow and watches.
func _leave_maze() -> void:
	total_stars += game.stars()
	Progress.save({_level_key(): game.level + 1, "stars": total_stars})
	_set_state(State.BUSY)
	_is_following = false
	var animal: Animal = world.animal
	var view_start := camera.transform
	var view_end := Transform3D(Basis(Vector3.UP, _yaw), world.outside(0.2, 0.0, 1.25))
	var tween := create_tween().set_parallel()
	tween.tween_property(animal, "rotation:y", _yaw, 0.3)
	tween.tween_property(animal, "position", world.outside(3.1, 0.5), 1.9)
	tween.tween_method(func(amount: float) -> void:
		camera.transform = view_start.interpolate_with(view_end, amount), 0.0, 1.0, 1.9).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(world.collect_star).set_delay(1.1)
	await tween.finished
	animal.is_walking = false
	var turn := create_tween()
	turn.tween_property(animal, "rotation:y", _yaw + PI, 0.4)
	await turn.finished
	animal.is_jumping = true
	_set_state(State.WON)
	_celebrate()


# Shows the earned stars one after another.
func _celebrate() -> void:
	sounds.play("win")
	if game.stars() == 3:
		%Sparkles.restart()
	_reward = create_tween()
	_reward.tween_interval(0.4)
	var icons := %Reward.get_children()
	for i in icons.size():
		var icon: Control = icons[i]
		icon.earned = i < game.stars()
		icon.pivot_offset = icon.size / 2
		icon.scale = Vector2.ZERO
		if icon.earned:
			_reward.tween_callback(sounds.play.bind("star%d" % (i + 1)))
		_reward.tween_property(icon, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

#endregion
#region Camera and screen

func _on_size_changed() -> void:
	if state in [State.AGE, State.ANIMAL, State.MAP]:
		_place_camera()


# Moves the camera from high above the map to its place behind the animal, while the hedges grow.
func _place_camera() -> void:
	var view := get_viewport().get_visible_rect().size
	var fits := minf(1.0, view.x / view.y) * 0.84
	var half_view: float = world.radius() / fits
	var height := half_view / tan(deg_to_rad(MAP_FOV / 2))
	var banner_space := half_view * 0.08  # Moves the map down a little, below the banner.
	var above := Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, height, -banner_space))
	var behind := _view_from_behind(world.to_world(game.player), _yaw)

	var down := smoothstep(0.0, 1.0, _swoop)
	camera.transform = above.interpolate_with(behind, down)
	# Upright screens are narrow, so they need a wider view.
	camera.fov = lerpf(MAP_FOV, WALK_FOV if view.x > view.y else WALK_FOV + 14.0, down)
	var depth := smoothstep(0.1, 0.8, _swoop)
	world.set_depth(depth)
	world.place_animal(depth)


func _view_from_behind(spot: Vector3, yaw: float) -> Transform3D:
	var turned := Basis(Vector3.UP, yaw)
	var eye := spot + turned * Vector3(0, 3.2, 3.1)
	return Transform3D(Basis.IDENTITY, eye).looking_at(spot + turned * Vector3(0, 0.9, -1.3))


func _set_state(new_state: State) -> void:
	state = new_state
	_next_step = NOTHING
	%Banner.visible = state not in [State.BUSY, State.WALKING]
	match state:
		State.AGE: %Message.text = "How old are you?"
		State.ANIMAL: %Message.text = "Who do you want to be?"
		State.WON: %Message.text = MESSAGES[game.stars()]
		_: %Message.text = "Remember the way to the star!"
	%Picker.visible = state in [State.AGE, State.ANIMAL]
	%AgeCards.visible = state == State.AGE
	%AnimalCards.visible = state == State.ANIMAL
	%AgeButton.visible = state == State.ANIMAL
	%AgeButton.label = Config.AGE_GROUPS[game.age_group]["name"]
	%AnimalButton.visible = state == State.MAP
	%GoButton.visible = state == State.MAP
	%WalkButtons.visible = state == State.WALKING
	%MapButton.visible = state == State.WALKING and Config.CAN_LOOK_AGAIN
	%NextButton.visible = state == State.WON
	%Reward.visible = state == State.WON
	%Sparkles.visible = state == State.WON
	if state != State.WON and _reward != null:
		_reward.kill()
	%TotalStars.text = str(total_stars)
	%LevelLabel.text = "Level %d" % game.level

#endregion
