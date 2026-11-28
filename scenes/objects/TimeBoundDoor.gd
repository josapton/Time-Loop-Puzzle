class_name TimeBoundDoor
extends StaticBody2D

## Temporal security gate that opens when linked switches are pressed and records its state.

@export var door_id: String = "door_1"
@export var linked_switch_path: NodePath
@export var door_height: float = 72.0
@export var door_width: float = 16.0
@export var open_speed: float = 5.0 # how fast it opens/closes (units per sec)

var open_ratio: float = 0.0 # 0.0 = closed, 1.0 = fully open
var target_open_ratio: float = 0.0
var recorded_ratios: Array[float] = []

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
var _linked_switch: Node

func _ready() -> void:
	add_to_group("time_bound_objects")
	add_to_group("temporal_barrier")
	add_to_group("closed_door")
	
	if not linked_switch_path.is_empty():
		_linked_switch = get_node_or_null(linked_switch_path)
		if _linked_switch and _linked_switch.has_signal("toggled"):
			_linked_switch.toggled.connect(_on_switch_toggled)
			
	_update_collision()
	queue_redraw()

func _on_switch_toggled(is_pressed: bool) -> void:
	target_open_ratio = 1.0 if is_pressed else 0.0

func _physics_process(delta: float) -> void:
	# Smooth door motion
	if absf(open_ratio - target_open_ratio) > 0.001:
		open_ratio = move_toward(open_ratio, target_open_ratio, open_speed * delta)
		_update_collision()
		queue_redraw()

func _update_collision() -> void:
	# When door is more than 85% open, it can be passed through
	var is_solid := open_ratio < 0.85
	collision_shape.set_deferred("disabled", not is_solid)
	if is_solid:
		add_to_group("closed_door")
		add_to_group("temporal_barrier")
	else:
		remove_from_group("closed_door")
		remove_from_group("temporal_barrier")

func record_tick(tick: int) -> void:
	if recorded_ratios.size() <= tick:
		recorded_ratios.append(open_ratio)
	else:
		recorded_ratios[tick] = open_ratio

func rewind_tick(tick: int) -> void:
	if recorded_ratios.is_empty():
		return
	var safe_tick := clampi(tick, 0, recorded_ratios.size() - 1)
	open_ratio = recorded_ratios[safe_tick]
	target_open_ratio = open_ratio
	_update_collision()
	queue_redraw()

func reset_for_new_cycle() -> void:
	recorded_ratios.clear()
	var active := false
	if _linked_switch != null:
		if "is_pressed" in _linked_switch:
			active = bool(_linked_switch.is_pressed)
		elif "is_activated" in _linked_switch:
			active = bool(_linked_switch.is_activated)
	if active:
		open_ratio = 1.0
		target_open_ratio = 1.0
	else:
		open_ratio = 0.0
		target_open_ratio = 0.0
	_update_collision()
	queue_redraw()

func _draw() -> void:
	var half_w := door_width * 0.5
	var closed_h := door_height
	var current_h := closed_h * (1.0 - open_ratio)
	
	# Door Frame Pillars
	draw_rect(Rect2(-half_w - 4, -door_height, 4, door_height), Color(0.18, 0.22, 0.28))
	draw_rect(Rect2(half_w, -door_height, 4, door_height), Color(0.18, 0.22, 0.28))
	# Top frame
	draw_rect(Rect2(-half_w - 4, -door_height - 6, door_width + 8, 6), Color(0.24, 0.28, 0.35))
	
	# Sliding door panel retracting upwards
	if current_h > 1.0:
		var panel_y := -door_height + (door_height - current_h)
		var panel_rect := Rect2(-half_w, panel_y, door_width, current_h)
		
		# Door panel body
		draw_rect(panel_rect, Color(0.28, 0.34, 0.42))
		
		# Glowing status light / energy strip in middle
		var light_col := Color(0.2, 0.85, 1.0) if open_ratio > 0.5 else Color(1.0, 0.3, 0.2)
		draw_line(Vector2(0, panel_y + 4), Vector2(0, panel_y + current_h - 4), light_col, 2.0)
		
		# Caution hazard stripes
		var stripe_count := int(current_h / 12.0)
		for i in range(stripe_count):
			var sy := panel_y + float(i) * 12.0 + 4.0
			draw_line(Vector2(-half_w + 2, sy), Vector2(half_w - 2, sy + 4.0), Color(0.9, 0.7, 0.1, 0.4), 1.5)
