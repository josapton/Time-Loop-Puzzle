class_name CloneGhostTrail
extends Line2D

## Visual ghost trail displaying the recorded path of a clone.

var max_points_count: int = 240
var base_color: Color = Color(0.2, 0.8, 1.0, 0.5)

func _ready() -> void:
	width = 2.5
	begin_cap_mode = Line2D.LINE_CAP_ROUND
	end_cap_mode = Line2D.LINE_CAP_ROUND
	joint_mode = Line2D.LINE_JOINT_ROUND
	z_index = 2
	_update_gradient()

func set_clone_color(color: Color) -> void:
	base_color = color
	_update_gradient()

func _update_gradient() -> void:
	var grad := Gradient.new()
	grad.set_color(0, Color(base_color.r, base_color.g, base_color.b, 0.0))
	grad.set_color(1, Color(base_color.r, base_color.g, base_color.b, 0.55))
	gradient = grad

func set_path_from_timeline(timeline: Array, current_tick: int) -> void:
	clear_points()
	if timeline.is_empty() or current_tick <= 1:
		return
	var end_idx := mini(current_tick, timeline.size())
	# Show an elegant trailing ribbon of recent movement (~40 ticks)
	var start_idx := maxi(0, end_idx - 40)
	
	for i in range(start_idx, end_idx, 2):
		var frame: TickFrame = timeline[i]
		add_point(frame.position)
	if end_idx > 0 and end_idx <= timeline.size():
		var last_frame: TickFrame = timeline[end_idx - 1]
		add_point(last_frame.position)
