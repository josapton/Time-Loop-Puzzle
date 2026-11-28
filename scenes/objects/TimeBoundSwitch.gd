class_name TimeBoundSwitch
extends Area2D

## Pressure plate / switch that records its active state across time ticks.

signal toggled(is_active: bool)

@export var switch_id: String = "switch_1"
@export var is_toggle_type: bool = false # false = momentary pressure plate, true = toggle switch

var is_pressed: bool = false
var _was_physically_pressed: bool = false
var recorded_states: Array[bool] = []
var bodies_on_plate: Array[Node2D] = []

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	add_to_group("time_bound_objects")
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if not bodies_on_plate.has(body):
		bodies_on_plate.append(body)

func _on_body_exited(body: Node2D) -> void:
	bodies_on_plate.erase(body)

func _physics_process(_delta: float) -> void:
	# Active polling: combines Area2D overlaps and geometric proximity
	# Guarantees 100% reliable detection for live player, playback clones, and ChronoBoxes
	var should_press := false
	
	# 1. Check overlapping bodies from Area2D
	for b in get_overlapping_bodies():
		if is_instance_valid(b) and (b.is_in_group("time_actors") or b.is_in_group("pushable_box")):
			should_press = true
			break
			
	# 2. Geometric proximity fallback: check if any actor's feet are over the plate
	if not should_press:
		for actor: Node in get_tree().get_nodes_in_group("time_actors"):
			if actor is Node2D:
				var node2d := actor as Node2D
				var dx: float = absf(node2d.global_position.x - global_position.x)
				var dy: float = node2d.global_position.y - global_position.y
				# Actor standing on plate: feet near plate surface
				if dx < 28.0 and dy >= -26.0 and dy <= 16.0:
					should_press = true
					break
					
	if not should_press:
		for box: Node in get_tree().get_nodes_in_group("pushable_box"):
			if box is Node2D:
				var node2d := box as Node2D
				var dx: float = absf(node2d.global_position.x - global_position.x)
				var dy: float = absf(node2d.global_position.y - global_position.y)
				if dx < 30.0 and dy < 28.0:
					should_press = true
					break

	if is_toggle_type:
		if should_press and not _was_physically_pressed:
			is_pressed = not is_pressed
			SoundManager.play_switch(is_pressed)
			toggled.emit(is_pressed)
			queue_redraw()
		_was_physically_pressed = should_press
	else:
		if should_press != is_pressed:
			is_pressed = should_press
			SoundManager.play_switch(is_pressed)
			toggled.emit(is_pressed)
			queue_redraw()

func record_tick(tick: int) -> void:
	if recorded_states.size() <= tick:
		recorded_states.append(is_pressed)
	else:
		recorded_states[tick] = is_pressed

func rewind_tick(tick: int) -> void:
	if recorded_states.is_empty():
		return
	var safe_tick := clampi(tick, 0, recorded_states.size() - 1)
	var state_at_tick: bool = recorded_states[safe_tick]
	if state_at_tick != is_pressed:
		is_pressed = state_at_tick
		toggled.emit(is_pressed)
		queue_redraw()

func reset_for_new_cycle() -> void:
	recorded_states.clear()
	bodies_on_plate.clear()
	is_pressed = false
	_was_physically_pressed = false
	for box: Node in get_tree().get_nodes_in_group("pushable_box"):
		if box is Node2D:
			var node2d := box as Node2D
			var dx: float = absf(node2d.global_position.x - global_position.x)
			var dy: float = absf(node2d.global_position.y - global_position.y)
			if dx < 30.0 and dy < 28.0:
				is_pressed = true
				_was_physically_pressed = true
				break
	toggled.emit(is_pressed)
	queue_redraw()

func _draw() -> void:
	var base_color := Color(0.2, 0.25, 0.35)
	var inactive_col := Color(0.9, 0.72, 0.2) if is_toggle_type else Color(0.8, 0.4, 0.2)
	var plate_color := Color(0.2, 0.85, 1.0) if is_pressed else inactive_col
	
	# Base mount
	draw_rect(Rect2(-24, 0, 48, 8), base_color)
	draw_line(Vector2(-24, 0), Vector2(24, 0), Color.WHITE * 0.4, 1.5)
	
	# Depressable pad
	var pad_y := 2.0 if is_pressed else -4.0
	var pad_height := 4.0 if is_pressed else 6.0
	draw_rect(Rect2(-20, pad_y, 40, pad_height), plate_color)
	
	if is_toggle_type:
		# Toggle lever diamond glyph above plate
		var dy := pad_y - 6.0
		var pts := PackedVector2Array([
			Vector2(0, dy - 5),
			Vector2(5, dy),
			Vector2(0, dy + 5),
			Vector2(-5, dy)
		])
		draw_colored_polygon(pts, plate_color)
	else:
		# Energy glow in center
		var glow_radius := 6.0 if is_pressed else 3.0
		draw_circle(Vector2(0, pad_y + pad_height * 0.5), glow_radius, Color.WHITE if is_pressed else plate_color)
