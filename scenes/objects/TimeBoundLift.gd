class_name TimeBoundLift
extends StaticBody2D

## Moving elevator platform controlled by a TimeBoundSwitch or LaserSensor.

@export var linked_switch_path: NodePath
@export var move_offset: Vector2 = Vector2(0, -160)
@export var move_speed: float = 120.0
@export var platform_size: Vector2 = Vector2(120, 20)

var start_position: Vector2
var progress: float = 0.0
var is_active: bool = false
var recorded_progress: Array[float] = []
var _linked_source: Node

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	start_position = global_position
	add_to_group("time_bound_objects")
	_update_shape()

	if not linked_switch_path.is_empty():
		_linked_source = get_node_or_null(linked_switch_path)
		if _linked_source and _linked_source.has_signal("toggled"):
			_linked_source.toggled.connect(_on_switch_toggled)
	queue_redraw()

func _update_shape() -> void:
	if is_instance_valid(collision_shape):
		var rect := RectangleShape2D.new()
		rect.size = platform_size
		collision_shape.shape = rect

func _on_switch_toggled(active: bool) -> void:
	is_active = active

func _physics_process(delta: float) -> void:
	var target := 1.0 if is_active else 0.0
	var dist := maxf(1.0, move_offset.length())
	var step := (move_speed / dist) * delta
	var prev_pos := global_position

	if absf(progress - target) > 0.0005:
		progress = move_toward(progress, target, step)
		var new_pos := start_position + move_offset * progress
		if delta > 0.0:
			constant_linear_velocity = (new_pos - prev_pos) / delta
		global_position = new_pos
		queue_redraw()
	else:
		constant_linear_velocity = Vector2.ZERO

func record_tick(tick: int) -> void:
	if recorded_progress.size() <= tick:
		recorded_progress.append(progress)
	else:
		recorded_progress[tick] = progress

func rewind_tick(tick: int) -> void:
	if recorded_progress.is_empty():
		return
	var safe_tick := clampi(tick, 0, recorded_progress.size() - 1)
	progress = recorded_progress[safe_tick]
	global_position = start_position + move_offset * progress
	constant_linear_velocity = Vector2.ZERO
	queue_redraw()

func reset_for_new_cycle() -> void:
	recorded_progress.clear()
	is_active = false
	if _linked_source:
		if "is_pressed" in _linked_source:
			is_active = bool(_linked_source.is_pressed)
		elif "is_activated" in _linked_source:
			is_active = bool(_linked_source.is_activated)
	progress = 0.0
	global_position = start_position
	constant_linear_velocity = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	var half := platform_size * 0.5
	# Subtle guide rail in background
	var end_rel := move_offset * (1.0 - progress)
	var start_rel := -move_offset * progress
	draw_line(start_rel, end_rel, Color(0.25, 0.35, 0.5, 0.35), 2.0)

	# Platform body
	var r := Rect2(-half.x, -half.y, platform_size.x, platform_size.y)
	draw_rect(r, Color(0.16, 0.22, 0.32))
	var accent := Color(0.2, 0.9, 1.0) if is_active else Color(0.9, 0.6, 0.2)
	draw_line(Vector2(-half.x, -half.y), Vector2(half.x, -half.y), accent, 3.0)
	draw_rect(r, accent * Color(1, 1, 1, 0.4), false, 1.5)
