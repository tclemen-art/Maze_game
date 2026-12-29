extends Control
## Starts the game and connects the rules, the drawing and the controls.

const Game := preload("res://scripts/game.gd")

const KEYS := {
	KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP,
	KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT,
	KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN,
	KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT,
}
const SWIPE_STEP := 24.0  # How far a finger travels for each move.

var game := Game.new()
var _swipe := Vector2.ZERO
var _swiping := false

@onready var maze_view: Control = %MazeView
@onready var win_screen: Control = %WinScreen


func _ready() -> void:
	maze_view.game = game
	%RestartButton.pressed.connect(_on_restart_pressed)
	%NewMazeButton.pressed.connect(_on_new_maze_pressed)
	%NextLevelButton.pressed.connect(_on_next_level_pressed)
	_refresh()


func _input(event: InputEvent) -> void:
	if win_screen.visible:
		return
	if event is InputEventKey:
		if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
			return
		if event.pressed and KEYS.has(event.physical_keycode):
			get_viewport().set_input_as_handled()  # Keeps arrows from changing button focus.
			_move(KEYS[event.physical_keycode])
	elif event is InputEventScreenTouch:
		_swiping = event.pressed and maze_view.get_global_rect().has_point(event.position)
		_swipe = Vector2.ZERO
	elif event is InputEventScreenDrag and _swiping:
		_swipe += event.relative
		if maxf(absf(_swipe.x), absf(_swipe.y)) >= SWIPE_STEP:
			var horizontal := absf(_swipe.x) > absf(_swipe.y)
			_move(Vector2i(int(signf(_swipe.x)), 0) if horizontal else Vector2i(0, int(signf(_swipe.y))))
			_swipe = Vector2.ZERO


func _move(direction: Vector2i) -> void:
	if not game.move(direction):
		return
	_refresh()
	if game.won:
		_swiping = false
		%ResultLabel.text = "You took %d moves. The shortest route was %d." % [game.moves, game.shortest_path]
		win_screen.show()
		%NextLevelButton.grab_focus()


func _refresh() -> void:
	%LevelLabel.text = "Level %d" % game.level
	%MovesLabel.text = "Moves %d" % game.moves
	maze_view.queue_redraw()


func _on_restart_pressed() -> void:
	game.restart()
	_refresh()


func _on_new_maze_pressed() -> void:
	game.start_level(game.level)
	_refresh()


func _on_next_level_pressed() -> void:
	win_screen.hide()
	game.next_level()
	_refresh()
