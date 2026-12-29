extends Control
## The menu for grown-ups: keep playing, start over or close the game. The game pauses meanwhile.

signal start_over_chosen


func _ready() -> void:
	%KeepPlaying.chosen.connect(close)
	%StartOver.chosen.connect(_on_start_over)
	%CloseGame.chosen.connect(func() -> void: get_tree().quit())


# Android's back button or gesture opens and closes the menu.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_toggle()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_ESCAPE:
		_toggle()


func open() -> void:
	show()
	get_tree().paused = true


func close() -> void:
	hide()
	get_tree().paused = false


func _toggle() -> void:
	if visible:
		close()
	else:
		open()


func _on_start_over() -> void:
	close()
	start_over_chosen.emit()
