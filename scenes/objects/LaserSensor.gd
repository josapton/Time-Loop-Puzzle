class_name LaserSensor
extends Area2D

## Optical target activated when struck by a primary or shield-reflected ReflectiveLaser beam.

signal toggled(is_active: bool)

@export var sensor_id: String = "sensor_1"
@export var sensor_radius: float = 16.0

var is_activated: bool = false
var _hit_this_frame: bool = false
var recorded_states: Array[bool] = []

func _ready() -> void:
	add_to_group("laser_sensors")
	add_to_group("time_bound_objects")
	queue_redraw()

func register_laser_hit() -> void:
	_hit_this_frame = true

func _physics_process(_delta: float) -> void:
	if _hit_this_frame != is_activated:
		is_activated = _hit_this_frame
		SoundManager.play_switch(is_activated)
		toggled.emit(is_activated)
		queue_redraw()
	_hit_this_frame = false

func record_tick(tick: int) -> void:
	if recorded_states.size() <= tick:
		recorded_states.append(is_activated)
	else:
		recorded_states[tick] = is_activated

func rewind_tick(tick: int) -> void:
	if recorded_states.is_empty():
		return
	var safe_tick := clampi(tick, 0, recorded_states.size() - 1)
	var state := recorded_states[safe_tick]
	if state != is_activated:
		is_activated = state
		toggled.emit(is_activated)
		queue_redraw()

func reset_for_new_cycle() -> void:
	recorded_states.clear()
	is_activated = false
	_hit_this_frame = false
	toggled.emit(false)
	queue_redraw()

func _draw() -> void:
	var outer := Color(0.2, 0.25, 0.35)
	var core := Color(0.2, 1.0, 0.6) if is_activated else Color(1.0, 0.55, 0.15)
	draw_circle(Vector2.ZERO, sensor_radius, outer)
	draw_arc(Vector2.ZERO, sensor_radius, 0.0, TAU, 24, core, 2.5)
	draw_circle(Vector2.ZERO, sensor_radius * 0.45, core)
	if is_activated:
		draw_circle(Vector2.ZERO, sensor_radius * 0.25, Color.WHITE)
