class_name EnergyWire
extends Node2D

## Visual circuit trace connecting a switch or sensor to its target door, laser, or lift.

@export var source_path: NodePath
@export var target_path: NodePath
@export var wire_color_active: Color = Color(0.2, 0.9, 1.0, 0.85)
@export var wire_color_inactive: Color = Color(0.25, 0.3, 0.4, 0.45)

var _source: Node2D
var _target: Node2D
var _is_active: bool = false
var _pulse_phase: float = 0.0

func _ready() -> void:
	z_index = -2
	if not source_path.is_empty():
		_source = get_node_or_null(source_path) as Node2D
		if _source and _source.has_signal("toggled"):
			_source.toggled.connect(_on_source_toggled)
			if "is_pressed" in _source:
				_is_active = bool(_source.is_pressed)
			elif "is_activated" in _source:
				_is_active = bool(_source.is_activated)
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node2D
	queue_redraw()

func _on_source_toggled(active: bool) -> void:
	_is_active = active
	queue_redraw()

func _process(delta: float) -> void:
	if _is_active:
		_pulse_phase = fmod(_pulse_phase + delta * 2.5, 1.0)
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(_source) or not is_instance_valid(_target):
		return
	var p0 := to_local(_source.global_position)
	var p3 := to_local(_target.global_position)
	var mid_x := (p0.x + p3.x) * 0.5
	var p1 := Vector2(mid_x, p0.y)
	var p2 := Vector2(mid_x, p3.y)

	var col := wire_color_active if _is_active else wire_color_inactive
	var width := 3.0 if _is_active else 2.0

	draw_line(p0, p1, col, width)
	draw_line(p1, p2, col, width)
	draw_line(p2, p3, col, width)

	draw_circle(p1, 3.0, col)
	draw_circle(p2, 3.0, col)

	if _is_active:
		# Draw traveling energy pulse along the 3 segments
		var total_pts := [p0, p1, p2, p3]
		var seg_idx := clampi(int(_pulse_phase * 3.0), 0, 2)
		var local_t := fmod(_pulse_phase * 3.0, 1.0)
		var pulse_pos: Vector2 = (total_pts[seg_idx] as Vector2).lerp(total_pts[seg_idx + 1] as Vector2, local_t)
		draw_circle(pulse_pos, 4.5, Color.WHITE)
