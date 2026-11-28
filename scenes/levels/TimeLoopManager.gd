class_name TimeLoopManager
extends Node2D

## Core temporal orchestrator managing timeline recordings, rewind playback, and paradox resolution.

signal loop_started(loop_index: int)
signal loop_rewinding
signal loop_reset_completed
signal chamber_completed

enum State { WAITING_INPUT, RECORDING, REWINDING, COMPLETED }

@export var chamber_name: String = "CHAMBER 1: ECHO DASAR"
@export var max_loop_duration: float = 15.0
@export var max_clones: int = 3
@export var actor_scene: PackedScene
@export_file("*.tscn") var next_chamber_path: String = ""

var current_state: State = State.WAITING_INPUT
var current_tick: int = 0
var max_ticks: int = 0
var cycles_count: int = 1
var has_active_paradox: bool = false
var chamber_elapsed_time: float = 0.0
var _camera: Camera2D
var _shake_strength: float = 0.0

# Array of Arrays containing TickFrames
var recorded_timelines: Array[Array] = []
var current_recording: Array[TickFrame] = []

var active_actor: TimeActor
var clone_actors: Array[TimeActor] = []

# Ticking sound helper
var _last_ticked_second: int = -1

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var clones_container: Node2D = $ClonesContainer
@onready var hud: ChamberHUD = $HUD
@onready var rewind_overlay: RewindOverlay = $RewindOverlay
@onready var complete_dialog: LevelCompleteDialog = $LevelCompleteDialog
@onready var exit_portal: ExitPortal = $ExitPortal

func _ready() -> void:
	max_ticks = int(max_loop_duration * Engine.physics_ticks_per_second)
	
	if is_instance_valid(hud):
		hud.set_chamber_info(chamber_name, max_clones)
		hud.update_clones(0, max_clones)
		hud.update_time(0.0, max_loop_duration, true)
		
	if is_instance_valid(exit_portal):
		exit_portal.player_entered_exit.connect(_on_level_completed)
		
	if is_instance_valid(complete_dialog):
		complete_dialog.next_chamber_requested.connect(_on_next_chamber)
		complete_dialog.retry_chamber_requested.connect(full_reset_chamber)
		complete_dialog.menu_requested.connect(_on_menu_requested)

	# Connect any hazards in the level
	for hazard in get_tree().get_nodes_in_group("temporal_hazards"):
		if hazard.has_signal("hazard_hit"):
			hazard.hazard_hit.connect(_on_hazard_hit)
			
	if is_instance_valid(rewind_overlay):
		rewind_overlay.set_rewind_active(false)
		
	_setup_camera()
	_spawn_new_cycle()

func _setup_camera() -> void:
	_camera = get_node_or_null("Camera2D") as Camera2D
	if _camera == null:
		_camera = Camera2D.new()
		_camera.position = Vector2(640, 360)
		add_child(_camera)
	_camera.make_current()

func trigger_shake(amount: float = 6.0) -> void:
	_shake_strength = maxf(_shake_strength, amount)

func _input(event: InputEvent) -> void:
	if current_state == State.COMPLETED:
		return
		
	# Manual Rewind (R)
	if event.is_action_pressed("rewind"):
		if current_state == State.RECORDING:
			start_rewind()
			get_viewport().set_input_as_handled()
			
	# Undo Last Clone (Z)
	elif event.is_action_pressed("undo_clone"):
		if current_state == State.RECORDING or current_state == State.WAITING_INPUT:
			undo_last_clone()
			get_viewport().set_input_as_handled()
			
	# Reset entire Chamber (X)
	elif event.is_action_pressed("restart_level"):
		full_reset_chamber()
		get_viewport().set_input_as_handled()
		
	# Return to Chamber Select (ESC)
	elif event.is_action_pressed("ui_cancel"):
		_on_menu_requested()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if current_state == State.RECORDING or current_state == State.REWINDING:
		chamber_elapsed_time += delta
	if is_instance_valid(_camera) and _shake_strength > 0.05:
		_camera.offset = Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
		_shake_strength = lerpf(_shake_strength, 0.0, minf(1.0, delta * 14.0))
	elif is_instance_valid(_camera) and _camera.offset != Vector2.ZERO:
		_camera.offset = Vector2.ZERO

func _physics_process(_delta: float) -> void:
	match current_state:
		State.WAITING_INPUT:
			if _check_start_input():
				current_state = State.RECORDING
				loop_started.emit(recorded_timelines.size() + 1)
				_process_recording_tick()
				
		State.RECORDING:
			_process_recording_tick()
			_update_audio_ticks()
			
		State.REWINDING:
			_process_rewind_tick()

func _check_start_input() -> bool:
	return (
		Input.is_action_just_pressed("move_left") or
		Input.is_action_just_pressed("move_right") or
		Input.is_action_just_pressed("jump") or
		Input.is_action_just_pressed("interact") or
		absf(Input.get_axis("move_left", "move_right")) > 0.1
	)

func _process_recording_tick() -> void:
	if current_tick >= max_ticks:
		start_rewind()
		return
	
	# Capture live player frame
	if is_instance_valid(active_actor):
		current_recording.append(active_actor.capture_frame())
	
	# Playback recorded clones for this tick
	has_active_paradox = false
	for i in range(clone_actors.size()):
		var clone := clone_actors[i]
		if is_instance_valid(clone):
			clone.apply_playback_frame(recorded_timelines[i], current_tick)
			if clone.is_paradoxed:
				has_active_paradox = true
				
	# Record states of all Time-Bound Objects (switches, doors, lasers)
	for obj in get_tree().get_nodes_in_group("time_bound_objects"):
		if obj.has_method("record_tick"):
			obj.record_tick(current_tick)
			
	# Update HUD
	var current_time := float(current_tick) / float(Engine.physics_ticks_per_second)
	if is_instance_valid(hud):
		hud.update_time(current_time, max_loop_duration, false)
		hud.show_paradox_warning(has_active_paradox)
		
	current_tick += 1

func _update_audio_ticks() -> void:
	var remaining := max_loop_duration - (float(current_tick) / float(Engine.physics_ticks_per_second))
	var sec_int := int(ceil(remaining))
	if remaining <= 4.0 and sec_int != _last_ticked_second and sec_int > 0:
		_last_ticked_second = sec_int
		SoundManager.play_tick(remaining <= 2.5)

func start_rewind() -> void:
	if current_state != State.RECORDING:
		return
		
	current_state = State.REWINDING
	recorded_timelines.append(current_recording.duplicate())
	cycles_count += 1
	_last_ticked_second = -1
	
	SoundManager.play_rewind()
	if is_instance_valid(rewind_overlay):
		rewind_overlay.set_rewind_active(true)
		
	loop_rewinding.emit()

func _process_rewind_tick() -> void:
	# Rewind 4 physics ticks per frame for swift, responsive visual feedback
	current_tick = maxi(0, current_tick - 4)
	
	if is_instance_valid(active_actor):
		active_actor.apply_playback_frame(current_recording, current_tick)
		
	for i in range(clone_actors.size()):
		var clone := clone_actors[i]
		if is_instance_valid(clone):
			clone.apply_playback_frame(recorded_timelines[i], current_tick)
			
	# Rewind all Time-Bound Objects
	for obj in get_tree().get_nodes_in_group("time_bound_objects"):
		if obj.has_method("rewind_tick"):
			obj.rewind_tick(current_tick)
			
	var current_time := float(current_tick) / float(Engine.physics_ticks_per_second)
	if is_instance_valid(hud):
		hud.update_time(current_time, max_loop_duration, false)
		
	if current_tick == 0:
		_finish_rewind()

func _finish_rewind() -> void:
	if is_instance_valid(rewind_overlay):
		rewind_overlay.set_rewind_active(false)
		
	# If exceeded max clones quota, pop the oldest timeline
	if recorded_timelines.size() > max_clones:
		recorded_timelines.pop_front()
		
	if is_instance_valid(rewind_overlay):
		rewind_overlay.set_rewind_active(false)
		
	_spawn_new_cycle()
	loop_reset_completed.emit()

func _spawn_new_cycle() -> void:
	# Clean up previous live actor
	if is_instance_valid(active_actor):
		active_actor.queue_free()
		
	# Clean up previous clones
	for clone in clone_actors:
		if is_instance_valid(clone):
			clone.queue_free()
	clone_actors.clear()
	
	current_recording.clear()
	current_tick = 0
	_last_ticked_second = -1
	has_active_paradox = false
	
	# Spawn past clones
	for i in range(recorded_timelines.size()):
		var clone: TimeActor = actor_scene.instantiate()
		clones_container.add_child(clone)
		clone.setup_as_clone(i)
		clone.global_position = spawn_point.global_position
		clone.paradox_triggered.connect(_on_clone_paradox)
		clone_actors.append(clone)
		
	# Spawn new live active player
	active_actor = actor_scene.instantiate()
	add_child(active_actor)
	active_actor.setup_as_player()
	active_actor.global_position = spawn_point.global_position
	
	# Reset time bound objects for the new recording
	for obj in get_tree().get_nodes_in_group("time_bound_objects"):
		if obj.has_method("reset_for_new_cycle"):
			obj.reset_for_new_cycle()
			
	current_state = State.WAITING_INPUT
	
	if is_instance_valid(hud):
		hud.update_clones(recorded_timelines.size(), max_clones)
		hud.update_time(0.0, max_loop_duration, true)
		hud.show_paradox_warning(false)

func _on_clone_paradox(actor: TimeActor) -> void:
	has_active_paradox = true
	trigger_shake(6.0)
	if is_instance_valid(actor):
		ParticleBurst.spawn(self, actor.global_position, Color(1.0, 0.25, 0.25, 0.9), 14, 130.0)
	if is_instance_valid(hud):
		hud.show_paradox_warning(true)

func _on_hazard_hit(player: Node2D) -> void:
	# Hazard (laser/spike) touched: instant rewind
	if current_state == State.RECORDING:
		SoundManager.play_paradox()
		trigger_shake(9.0)
		if is_instance_valid(player):
			ParticleBurst.spawn(self, player.global_position, Color(1.0, 0.3, 0.2, 0.95), 18, 160.0)
		start_rewind()

func undo_last_clone() -> void:
	if recorded_timelines.is_empty():
		return
	recorded_timelines.pop_back()
	if is_instance_valid(rewind_overlay):
		rewind_overlay.set_rewind_active(false)
		
	for box in get_tree().get_nodes_in_group("pushable_box"):
		if box.has_method("undo_last_timeline"):
			box.undo_last_timeline()
		
	_spawn_new_cycle()

func full_reset_chamber() -> void:
	recorded_timelines.clear()
	cycles_count = 1
	chamber_elapsed_time = 0.0
	
	# Reset all boxes to initial positions and clear histories
	for box in get_tree().get_nodes_in_group("pushable_box"):
		if box.has_method("full_reset_to_start"):
			box.full_reset_to_start()
			
	if is_instance_valid(rewind_overlay):
		rewind_overlay.set_rewind_active(false)
		
	_spawn_new_cycle()
	if is_instance_valid(complete_dialog):
		complete_dialog.visible = false

func _on_level_completed() -> void:
	if current_state == State.COMPLETED:
		return
	current_state = State.COMPLETED
	SoundManager.play_win()
	chamber_completed.emit()
	
	var scene_path := scene_file_path
	var result := SaveManager.record_chamber_clear(
		scene_path,
		recorded_timelines.size(),
		cycles_count,
		chamber_elapsed_time
	)
	
	if is_instance_valid(complete_dialog):
		complete_dialog.show_dialog(
			chamber_name,
			recorded_timelines.size(),
			cycles_count,
			not next_chamber_path.is_empty(),
			int(result.get("stars", 3)),
			int(result.get("par_clones", 1)),
			chamber_elapsed_time,
			bool(result.get("is_new_best", false))
		)

func _on_next_chamber() -> void:
	if not next_chamber_path.is_empty():
		get_tree().change_scene_to_file(next_chamber_path)

func _on_menu_requested() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/ChamberSelect.tscn")
