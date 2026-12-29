extends Node3D
## Fireworks for a perfect round. Sits in front of the camera.

const Config := preload("res://scripts/config.gd")
const Shapes := preload("res://scripts/shapes.gd")

const ROCKETS := 6

var _rockets: Array[CPUParticles3D] = []
var _next := 0
var _timer := Timer.new()


func _ready() -> void:
	for i in ROCKETS:
		var rocket := CPUParticles3D.new()
		var look := Shapes.material(Config.RAINBOW[i])
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var spark := Shapes.ball(0.09)
		spark.radial_segments = 6
		spark.rings = 3
		spark.material = look
		rocket.mesh = spark
		rocket.emitting = false
		rocket.one_shot = true
		rocket.explosiveness = 1.0
		rocket.amount = 48
		rocket.lifetime = 1.5
		rocket.spread = 180.0
		rocket.gravity = Vector3(0, -1.6, 0)
		rocket.initial_velocity_min = 2.4
		rocket.initial_velocity_max = 3.0
		rocket.damping_min = 1.2
		rocket.damping_max = 1.2
		var fade := Curve.new()
		fade.add_point(Vector2(0, 1))
		fade.add_point(Vector2(0.6, 0.9))
		fade.add_point(Vector2(1, 0))
		rocket.scale_amount_curve = fade
		rocket.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rocket)
		_rockets.append(rocket)
	_timer.wait_time = 0.45
	_timer.timeout.connect(_launch)
	add_child(_timer)


func start() -> void:
	show()
	_launch()
	_timer.start()


func stop() -> void:
	_timer.stop()
	hide()


func _launch() -> void:
	var rocket := _rockets[_next]
	_next = (_next + 1) % ROCKETS
	rocket.position = Vector3(randf_range(-6.0, 6.0), randf_range(1.5, 4.5), -10)
	rocket.restart()
