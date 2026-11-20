class_name ChronoBox
extends CharacterBody2D

## Heavy metal box that records its temporal movement history (Time-Bound) and replays in sync with past clones.

@export var box_size: Vector2 = Vector2(36, 36)
@export var friction: float = 600.0

var initial_level_position: Vector2
var push_velocity_x: float = 0.0
var is_controlled_by_player: bool = false
var last_push_time: float = 0.0

# Temporal recordings
var recorded_timelines: Array[Array] = [] # Array of Array[Vector2] per loop cycle
var current_recording: Array[Vector2] = []

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	initial_level_position = global_position
	add_to_group("pushable_box")
	add_to_group("time_bound_objects")
	queue_redraw()

func push(force: Vector2) -> void:
	push_velocity_x = force.x
	is_controlled_by_player = true
	last_push_time = 0.25

func _physics_process(delta: float) -> void:
	if is_controlled_by_player:
		last_push_time -= delta
		if not is_on_floor():
			velocity += get_gravity() * delta
		
		if absf(push_velocity_x) > 0.1:
			velocity.x = push_velocity_x
			push_velocity_x = move_toward(push_velocity_x, 0.0, friction * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
			
		move_and_slide()
	else:
		# If we have a recorded timeline and not currently pushed by player,
		# playback is synchronized via record_tick() from TimeLoopManager.
		# Apply basic floor settling if before loop start.
		if recorded_timelines.is_empty():
			if not is_on_floor():
				velocity += get_gravity() * delta
				move_and_slide()
				
	queue_redraw()

func record_tick(tick: int) -> void:
	if not is_controlled_by_player and not recorded_timelines.is_empty():
		# Replay the recorded movement trajectory from the past clone
		var timeline: Array = recorded_timelines.back()
		if not timeline.is_empty():
			var safe_tick := clampi(tick, 0, timeline.size() - 1)
			global_position = timeline[safe_tick]
			velocity = Vector2.ZERO
			push_velocity_x = 0.0
			
	current_recording.append(global_position)

func rewind_tick(tick: int) -> void:
	if current_recording.is_empty():
		return
	var safe_tick := clampi(tick, 0, current_recording.size() - 1)
	global_position = current_recording[safe_tick]
	velocity = Vector2.ZERO
	push_velocity_x = 0.0
	queue_redraw()

func reset_for_new_cycle() -> void:
	# If box was moved in this cycle, save its recording for clone playback
	if is_controlled_by_player or recorded_timelines.is_empty():
		recorded_timelines.append(current_recording.duplicate())
	else:
		# Retain active timeline
		recorded_timelines.append(recorded_timelines.back().duplicate())
		
	current_recording.clear()
	is_controlled_by_player = false
	push_velocity_x = 0.0
	velocity = Vector2.ZERO
	global_position = initial_level_position
	queue_redraw()

func undo_last_timeline() -> void:
	if not recorded_timelines.is_empty():
		recorded_timelines.pop_back()
	current_recording.clear()
	is_controlled_by_player = false
	global_position = initial_level_position
	velocity = Vector2.ZERO
	push_velocity_x = 0.0
	queue_redraw()

func full_reset_to_start() -> void:
	recorded_timelines.clear()
	current_recording.clear()
	is_controlled_by_player = false
	global_position = initial_level_position
	velocity = Vector2.ZERO
	push_velocity_x = 0.0
	queue_redraw()

func _draw() -> void:
	var half := box_size * 0.5
	var r := Rect2(-half.x, -half.y, box_size.x, box_size.y)
	
	# Metal border & body
	draw_rect(r, Color(0.22, 0.25, 0.32))
	draw_rect(Rect2(-half.x + 3, -half.y + 3, box_size.x - 6, box_size.y - 6), Color(0.3, 0.35, 0.45))
	
	# Corner reinforcements
	var corner_col := Color(0.15, 0.17, 0.22)
	draw_rect(Rect2(-half.x, -half.y, 6, 6), corner_col)
	draw_rect(Rect2(half.x - 6, -half.y, 6, 6), corner_col)
	draw_rect(Rect2(-half.x, half.y - 6, 6, 6), corner_col)
	draw_rect(Rect2(half.x - 6, half.y - 6, 6, 6), corner_col)
	
	# Chrono Core Indicator
	var core_col := Color(0.2, 0.85, 1.0, 0.9)
	draw_circle(Vector2.ZERO, 7.0, core_col)
	draw_circle(Vector2.ZERO, 4.0, Color.WHITE)
	
	# Hourglass glyph lines in center
	draw_line(Vector2(-4, -4), Vector2(4, 4), Color(0.1, 0.2, 0.3, 0.8), 1.5)
	draw_line(Vector2(4, -4), Vector2(-4, 4), Color(0.1, 0.2, 0.3, 0.8), 1.5)
