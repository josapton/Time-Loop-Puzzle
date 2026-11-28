class_name TimeBoundLaser
extends Area2D

## Deadly temporal laser beam that forces rewind if the live player steps through it while active.

signal hazard_hit(player: Node2D)

@export var laser_id: String = "laser_1"
@export var linked_switch_path: NodePath
@export var beam_length: float = 120.0
@export var is_vertical: bool = false
@export var active_default: bool = true # active when switch is unpressed
@export var laser_color: Color = Color(1.0, 0.15, 0.2)

var is_beam_active: bool = true
var recorded_states: Array[bool] = []
var _anim_phase: float = 0.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
var _linked_switch: Node

func _ready() -> void:
	add_to_group("time_bound_objects")
	add_to_group("temporal_hazards")
	body_entered.connect(_on_body_entered)
	
	if not linked_switch_path.is_empty():
		_linked_switch = get_node_or_null(linked_switch_path)
		if _linked_switch and _linked_switch.has_signal("toggled"):
			_linked_switch.toggled.connect(_on_switch_toggled)
			
	is_beam_active = active_default
	_update_laser_shape()
	_update_laser_state()

func _update_laser_shape() -> void:
	if not is_instance_valid(collision_shape):
		return
	var rect_shape := RectangleShape2D.new()
	if is_vertical:
		rect_shape.size = Vector2(10.0, beam_length)
		collision_shape.position = Vector2(0, beam_length * 0.5)
	else:
		rect_shape.size = Vector2(beam_length, 10.0)
		collision_shape.position = Vector2(beam_length * 0.5, 0)
	collision_shape.shape = rect_shape

func _on_switch_toggled(is_switch_pressed: bool) -> void:
	# Holding switch turns laser OFF
	is_beam_active = not is_switch_pressed if active_default else is_switch_pressed
	_update_laser_state()

func _physics_process(delta: float) -> void:
	_anim_phase += delta * 15.0
	queue_redraw()

func _update_laser_state() -> void:
	if is_instance_valid(collision_shape):
		collision_shape.set_deferred("disabled", not is_beam_active)
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if not is_beam_active:
		return
	if body is TimeActor and not body.is_clone:
		# Live player touched active laser!
		hazard_hit.emit(body)

func record_tick(tick: int) -> void:
	if recorded_states.size() <= tick:
		recorded_states.append(is_beam_active)
	else:
		recorded_states[tick] = is_beam_active

func rewind_tick(tick: int) -> void:
	if recorded_states.is_empty():
		return
	var safe_tick := clampi(tick, 0, recorded_states.size() - 1)
	is_beam_active = recorded_states[safe_tick]
	_update_laser_state()

func reset_for_new_cycle() -> void:
	recorded_states.clear()
	var active := false
	if _linked_switch != null:
		if "is_pressed" in _linked_switch:
			active = bool(_linked_switch.is_pressed)
		elif "is_activated" in _linked_switch:
			active = bool(_linked_switch.is_activated)
	if active:
		is_beam_active = not active_default
	else:
		is_beam_active = active_default
	_update_laser_state()

func _draw() -> void:
	var end_point := Vector2(0, beam_length) if is_vertical else Vector2(beam_length, 0)
	
	# Emitter Base
	draw_circle(Vector2.ZERO, 7.0, Color(0.2, 0.25, 0.35))
	draw_circle(Vector2.ZERO, 3.5, laser_color if is_beam_active else Color(0.2, 0.8, 0.4))
	
	# Receiver Base
	draw_circle(end_point, 7.0, Color(0.2, 0.25, 0.35))
	draw_circle(end_point, 3.5, laser_color if is_beam_active else Color(0.2, 0.8, 0.4))
	
	# Laser Beam
	if is_beam_active:
		var pulse := (sin(_anim_phase) + 1.0) * 0.5
		var outer_col := Color(laser_color.r, laser_color.g, laser_color.b, 0.4 + pulse * 0.2)
		var inner_col := Color(1.0, 1.0, 1.0, 0.95)
		
		# Outer glow line
		draw_line(Vector2.ZERO, end_point, outer_col, 8.0 + pulse * 3.0)
		# Core bright beam
		draw_line(Vector2.ZERO, end_point, inner_col, 2.5)
