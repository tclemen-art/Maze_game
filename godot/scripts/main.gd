extends Node3D
## Runs the game: choose an age and an animal, look at the map, walk out of the maze, celebrate.

const Animal := preload("res://scripts/animal.gd")
const AnimalCard := preload("res://scripts/animal_card.gd")
const Config := preload("res://scripts/config.gd")
const Game := preload("res://scripts/game.gd")
const Maze := preload("res://scripts/maze.gd")
const Progress := preload("res://scripts/progress.gd")

enum State { AGE, ANIMAL, MAP, BUSY, WALKING, WON }
# In the same order as Maze.DIRECTIONS.
enum Arrow { NONE = -1, UP, RIGHT, DOWN, LEFT }

const KEYS := {
	KEY_UP: Arrow.UP, KEY_W: Arrow.UP,
	KEY_RIGHT: Arrow.RIGHT, KEY_D: Arrow.RIGHT,
	KEY_DOWN: Arrow.DOWN, KEY_S: Arrow.DOWN,
	KEY_LEFT: Arrow.LEFT, KEY_A: Arrow.LEFT,
}
const FOOTSTEP := 0.45  # Squares between two step sounds.
const MAP_FOV := 30.0
const WALK_FOV := 60.0
# Where the camera is, seen from the animal: how high (y) and how far behind (z).
const CAMERA_PLACE := Vector3(0, 2.15, 2.3)
# With a hedge right behind the animal, the camera looks over that hedge instead.
const CAMERA_PLACE_AT_HEDGE := Vector3(0, 3.1, 1.5)
const CAMERA_TARGET := Vector3(0, 0.5, -1.4)
const MESSAGES := {
	1: "Hooray! You found the way out!",
	2: "Great job! Only a few wrong turns!",
	3: "Perfect! No wrong turns!",
}

var game := Game.new()
var total_stars := 0
var state := State.MAP
var _held_keys: Array[Key] = []  # The newest one decides the direction.
var _arrow := Arrow.NONE
var _heading := Vector2i.UP  # Where the animal goes while the same arrow is held.
var _view := Vector2i.UP  # Where the camera looks. Arrows are meant from here.
var _view_yaw := 0.0
var _at_hedge := 0.0  # 1 when the camera has to look over a hedge.
var _speed := 0.0  # Rises and falls quickly but softly, so walking feels natural.
var _since_footstep := 0.0
var _camera_spot := Vector3.ZERO  # Follows the animal a little more slowly.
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
		_held_keys.append(key)
		if state == State.ANIMAL and KEYS[key] in [Arrow.LEFT, Arrow.RIGHT]:
			var step := 1 if KEYS[key] == Arrow.RIGHT else -1
			_highlight_animal(posmod(world.animal_kind + step, Animal.COUNT))
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		match state:
			State.ANIMAL: _pick_animal(world.animal_kind)
			State.MAP: _enter_maze()
			State.WON: _next_level()
	elif key == KEY_M:
		_look_at_map()


func _process(delta: float) -> void:
	if state == State.WALKING:
		_walk(delta)
	if _is_following:
		_follow(delta)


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
	_heading = Vector2i.UP
	_view = Vector2i.UP
	_view_yaw = 0.0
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
	_camera_spot = world.animal.position
	_arrow = Arrow.NONE
	_speed = 0.0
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

#endregion
#region Walking

func _held_arrow() -> Arrow:
	if %DirectionPad.held >= 0:
		return %DirectionPad.held
	_held_keys = _held_keys.filter(func(key: Key) -> bool: return Input.is_physical_key_pressed(key))
	return Arrow.NONE if _held_keys.is_empty() else KEYS[_held_keys.back()]


func _walk(delta: float) -> void:
	var arrow := _held_arrow()
	if arrow != _arrow:
		_arrow = arrow
		if arrow != Arrow.NONE:
			# Decided once per press. While the arrow is held, the animal keeps going that way,
			# even though the camera swings around behind it.
			_heading = Maze.DIRECTIONS[(Maze.DIRECTIONS.find(_view) + arrow) % 4]
	if arrow != Arrow.NONE and game.leads_somewhere(_heading):
		_view = _heading

	_speed = move_toward(_speed, 0.0 if arrow == Arrow.NONE else Config.WALK_SPEED, Config.WALK_SPEED * delta * 8.0)
	var before := game.position()
	var walked := game.walk(_heading, _speed * delta) if _speed > 0.0 else 0.0
	if game.won:
		_leave_maze()
		return
	# Before a corner the animal still looks where it walks, not where it will turn.
	var way := game.position() - before
	var is_before_corner := absf(way.dot(_heading)) < walked * 0.5
	world.move_animal(Vector2i(way.sign()) if is_before_corner else _heading, delta)
	world.animal.is_walking = walked > 0.0001
	_since_footstep += walked
	if _since_footstep > FOOTSTEP:
		_since_footstep = 0.0
		sounds.play("step")


# Walks through the rainbow to the star. The camera stops behind the rainbow and watches.
func _leave_maze() -> void:
	total_stars += game.stars()
	Progress.save({_level_key(): game.level + 1, "stars": total_stars})
	_set_state(State.BUSY)
	_is_following = false
	var yaw: float = world.yaw_for(game.exit_direction)
	var animal: Animal = world.animal
	animal.is_walking = true
	animal.rotation.y = yaw + wrapf(animal.rotation.y - yaw, -PI, PI)  # Turns the short way.
	var view_start := camera.transform
	var view_end := Transform3D(Basis(Vector3.UP, yaw), world.outside(0.2, 0.0, 1.25))
	var tween := create_tween().set_parallel()
	tween.tween_property(animal, "rotation:y", yaw, 0.2)
	tween.tween_property(animal, "position", world.outside(2.8, 0.45), 1.6)
	tween.tween_method(func(amount: float) -> void:
		camera.transform = view_start.interpolate_with(view_end, amount), 0.0, 1.0, 1.9).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(world.collect_star).set_delay(0.7)
	tween.tween_callback(animal.set.bind("is_walking", false)).set_delay(1.6)
	await tween.finished
	var turn := create_tween()
	turn.tween_property(animal, "rotation:y", yaw + PI, 0.4)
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


# Moves the camera from high above the map down to the animal, while the hedges grow.
func _place_camera() -> void:
	var view := get_viewport().get_visible_rect().size
	var fits := minf(1.0, view.x / view.y) * 0.84
	var half_view: float = world.radius() / fits
	var height := half_view / tan(deg_to_rad(MAP_FOV / 2))
	var banner_space := half_view * 0.08  # Moves the map down a little, below the banner.
	var above := Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, height, -banner_space))
	_at_hedge = 1.0 if _is_hedge_behind() else 0.0
	var close := _view_from_behind(world.animal_spot())

	var down := smoothstep(0.0, 1.0, _swoop)
	camera.transform = above.interpolate_with(close, down)
	# Upright screens are narrow, so they need a wider view.
	camera.fov = lerpf(MAP_FOV, WALK_FOV if view.x > view.y else WALK_FOV + 14.0, down)
	var depth := smoothstep(0.1, 0.8, _swoop)
	world.set_depth(depth)
	world.place_animal(depth)


# Third person: close behind the animal, turning gently when it turns.
func _follow(delta: float) -> void:
	_camera_spot = _camera_spot.lerp(world.animal.position, 1.0 - exp(-10.0 * delta))
	_view_yaw = lerp_angle(_view_yaw, world.yaw_for(_view), 1.0 - exp(-4.5 * delta))
	_at_hedge = lerpf(_at_hedge, 1.0 if _is_hedge_behind() else 0.0, 1.0 - exp(-3.5 * delta))
	camera.transform = _view_from_behind(_camera_spot)


func _is_hedge_behind() -> bool:
	return not game.is_open(game.player, -_view)


func _view_from_behind(spot: Vector3) -> Transform3D:
	var turned := Basis(Vector3.UP, _view_yaw)
	var eye := spot + turned * CAMERA_PLACE.lerp(CAMERA_PLACE_AT_HEDGE, _at_hedge)
	return Transform3D(Basis.IDENTITY, eye).looking_at(spot + turned * CAMERA_TARGET)


func _set_state(new_state: State) -> void:
	state = new_state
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
	%DirectionPad.visible = state == State.WALKING
	%MapButton.visible = state == State.WALKING and Config.CAN_LOOK_AGAIN
	%NextButton.visible = state == State.WON
	%Reward.visible = state == State.WON
	%Sparkles.visible = state == State.WON
	if state != State.WON and _reward != null:
		_reward.kill()
	%TotalStars.text = str(total_stars)
	%LevelLabel.text = "Level %d" % game.level

#endregion
