class_name TimeActor
extends CharacterBody2D

## Dual-mode temporal actor: acts either as the live player or as a recorded past clone.

signal paradox_triggered(actor: TimeActor)

const SPEED: float = 240.0
const JUMP_VELOCITY: float = -430.0
const GRAVITY_SCALE: float = 1.0

const CLONE_COLORS: Array[Color] = [
	Color(0.2, 0.85, 1.0),   # Clone 1: Cyan
	Color(1.0, 0.35, 0.85),  # Clone 2: Magenta
	Color(0.3, 1.0, 0.5),    # Clone 3: Neon Green
	Color(1.0, 0.75, 0.2)    # Clone 4: Warm Amber
]

@export var is_clone: bool = false
var clone_generation: int = 0
var is_interacting: bool = false
var facing_right: bool = true
var is_paradoxed: bool = false
var passenger: CharacterBody2D = null

# Platforming polish: coyote time & jump buffer
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
const COYOTE_DURATION: float = 0.12
const JUMP_BUFFER_DURATION: float = 0.12

# Animation states
var current_anim: StringName = &"idle"
var anim_time: float = 0.0
var was_on_floor_last_frame: bool = true

# Glitch visual timer
var glitch_offset: Vector2 = Vector2.ZERO

@onready var main_collision: CollisionShape2D = $MainCollision
@onready var head_platform: StaticBody2D = $HeadPlatform
@onready var passenger_detector: Area2D = $PassengerDetector
@onready var name_label: Label = $NameLabel
@onready var ghost_trail: CloneGhostTrail = $GhostTrail

func _ready() -> void:
	add_to_group("time_actors")
	if is_instance_valid(passenger_detector):
		passenger_detector.body_entered.connect(_on_passenger_entered)
		passenger_detector.body_exited.connect(_on_passenger_exited)
	if not is_clone:
		setup_as_player()
	queue_redraw()

func _on_passenger_entered(body: Node2D) -> void:
	if is_clone and body is CharacterBody2D and not (body is TimeActor and body.is_clone):
		passenger = body as CharacterBody2D

func _on_passenger_exited(body: Node2D) -> void:
	if passenger == body:
		passenger = null

func setup_as_player() -> void:
	is_clone = false
	clone_generation = -1
	modulate = Color.WHITE
	z_index = 10
	passenger = null
	if is_instance_valid(name_label):
		name_label.text = "YOU"
		name_label.modulate = Color(1.0, 1.0, 1.0, 0.9)
	if is_instance_valid(ghost_trail):
		ghost_trail.visible = false
	if is_instance_valid(main_collision):
		main_collision.set_deferred("disabled", false)
	if is_instance_valid(head_platform):
		head_platform.get_node("CollisionShape2D").set_deferred("disabled", true)
	if is_instance_valid(passenger_detector):
		passenger_detector.monitoring = false
	# Player layer 1, collides with walls(1), boxes(2), and clone head platforms(4)
	collision_layer = 1
	collision_mask = 1 | 2 | 4

func setup_as_clone(generation_index: int) -> void:
	is_clone = true
	clone_generation = generation_index
	var col: Color = CLONE_COLORS[generation_index % CLONE_COLORS.size()]
	modulate = col
	z_index = 5
	passenger = null
	if is_instance_valid(name_label):
		name_label.text = "CLONE #" + str(generation_index + 1)
		name_label.modulate = col
	if is_instance_valid(ghost_trail):
		ghost_trail.visible = true
		ghost_trail.set_clone_color(col)
		
	if is_instance_valid(main_collision):
		main_collision.set_deferred("disabled", false)
	if is_instance_valid(head_platform):
		head_platform.get_node("CollisionShape2D").set_deferred("disabled", false)
	if is_instance_valid(passenger_detector):
		passenger_detector.monitoring = true
		
	collision_layer = 8
	collision_mask = 1 | 2

func _physics_process(delta: float) -> void:
	anim_time += delta
	
	if is_clone:
		# Clone visual updates & glitch animation
		if is_paradoxed:
			glitch_offset = Vector2(randf_range(-4.0, 4.0), randf_range(-2.0, 2.0))
		else:
			glitch_offset = Vector2.ZERO
		queue_redraw()
		return

	# Live Player Logic
	var on_floor := is_on_floor()
	if on_floor:
		coyote_timer = COYOTE_DURATION
		if not was_on_floor_last_frame and velocity.y > 50.0:
			SoundManager.play_land()
			if get_parent() != null:
				ParticleBurst.spawn(get_parent(), global_position + Vector2(0, 14), Color(0.65, 0.85, 1.0, 0.7), 6, 65.0)
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)
		velocity += get_gravity() * delta * GRAVITY_SCALE
	
	was_on_floor_last_frame = on_floor

	# Jump buffer handling
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_DURATION
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		var jump_power := JUMP_VELOCITY
		# Springboard bounce if jumping from on top of a clone (or clone's HeadPlatform)
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			var collider := col.get_collider()
			if collider != null:
				var target_actor: TimeActor = null
				if collider is TimeActor:
					target_actor = collider
				elif collider.get_parent() is TimeActor:
					target_actor = collider.get_parent() as TimeActor
				if target_actor != null and target_actor.is_clone:
					# Subtle momentum transfer (capped to keep jump realistic and controllable)
					var upward_boost := minf(0.0, target_actor.velocity.y * 0.12)
					jump_power = clampf(JUMP_VELOCITY * 1.05 + upward_boost, -490.0, JUMP_VELOCITY)
					break
		velocity.y = jump_power
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		SoundManager.play_jump()

	# Horizontal movement
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = direction * SPEED
		facing_right = direction > 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 8.0 * delta)

	is_interacting = Input.is_action_pressed("interact")

	# Push Chrono-Boxes
	move_and_slide()
	_push_boxes()
	
	_update_animation_state()
	queue_redraw()

func _push_boxes() -> void:
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider is CharacterBody2D and collider.is_in_group("pushable_box"):
			var push_dir := -col.get_normal()
			if absf(push_dir.x) > 0.7:
				collider.push(push_dir * (SPEED * 0.65))

func _update_animation_state() -> void:
	if not is_on_floor():
		current_anim = &"jump"
	elif absf(velocity.x) > 15.0:
		current_anim = &"run"
	else:
		current_anim = &"idle"

func capture_frame() -> TickFrame:
	return TickFrame.new(
		global_position,
		velocity,
		facing_right,
		is_interacting,
		is_on_floor(),
		current_anim,
		false
	)

func apply_playback_frame(timeline: Array, tick: int) -> void:
	if timeline.is_empty():
		return
		
	var safe_tick: int = clampi(tick, 0, timeline.size() - 1)
	var frame: TickFrame = timeline[safe_tick]

	# Update ghost trail visualization
	if is_instance_valid(ghost_trail) and ghost_trail.visible:
		ghost_trail.set_path_from_timeline(timeline, safe_tick)

	# If already paradoxed, do not move forward
	if is_paradoxed:
		queue_redraw()
		return

	# Soft-glitch check: verify if the target position is blocked by a temporal barrier
	var delta_pos := frame.position - global_position
	if delta_pos.length_squared() > 1.0:
		# Cast a collision test to detect if newly closed doors or moved obstacles block this clone
		var collision := move_and_collide(delta_pos, true) # test_only = true
		if collision != null:
			var blocker := collision.get_collider()
			if blocker != null and (blocker.is_in_group("temporal_barrier") or blocker.is_in_group("closed_door")):
				is_paradoxed = true
				SoundManager.play_paradox()
				paradox_triggered.emit(self)
				queue_redraw()
				return

	# Carry passenger (live player) smoothly with the clone without double-applying jump velocity
	if is_instance_valid(passenger) and not is_paradoxed:
		passenger.global_position += delta_pos
		if frame.velocity.y < 0.0:
			# Zero out downward gravity while riding upward; delta_pos already lifts at clone's exact speed
			passenger.velocity.y = minf(passenger.velocity.y, 0.0)

	if is_instance_valid(head_platform):
		head_platform.constant_linear_velocity = frame.velocity

	global_position = frame.position
	velocity = frame.velocity
	facing_right = frame.facing_right
	is_interacting = frame.is_interacting
	current_anim = frame.anim_name
	
	queue_redraw()

func reset_paradox() -> void:
	is_paradoxed = false
	glitch_offset = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	var draw_pos := glitch_offset
	var flip_mul := 1.0 if facing_right else -1.0
	
	# If paradoxed, draw glitch artifacts
	if is_paradoxed:
		for i in range(4):
			var rx := randf_range(-14.0, 14.0)
			var ry := randf_range(-24.0, 10.0)
			var rw := randf_range(8.0, 20.0)
			var rh := randf_range(2.0, 4.0)
			draw_rect(Rect2(draw_pos.x + rx, draw_pos.y + ry, rw, rh), Color(1.0, 0.2, 0.2, 0.8))
	
	# Character Base Colors
	var suit_color := Color(0.18, 0.22, 0.3) if is_clone else Color(0.9, 0.92, 0.96)
	var accent_color := CLONE_COLORS[clone_generation % CLONE_COLORS.size()] if is_clone else Color(0.2, 0.85, 1.0)
	
	if is_paradoxed:
		suit_color = Color(0.8, 0.2, 0.2, 0.7)
		accent_color = Color(1.0, 0.1, 0.1, 0.9)

	# Shadow
	draw_circle(draw_pos + Vector2(0, 14), 10.0, Color(0.0, 0.0, 0.0, 0.35))

	# Cyber Backpack / Chrono Battery
	var pack_x := -7.0 * flip_mul
	draw_rect(Rect2(draw_pos.x + pack_x - 3.0, draw_pos.y - 12.0, 6.0, 14.0), suit_color.darkened(0.3))
	draw_rect(Rect2(draw_pos.x + pack_x - 2.0, draw_pos.y - 10.0, 4.0, 10.0), accent_color)

	# Body / Torso
	draw_circle(draw_pos + Vector2(0, -2), 9.0, suit_color)
	draw_rect(Rect2(draw_pos.x - 7.0, draw_pos.y - 6.0, 14.0, 14.0), suit_color)

	# Animated Legs
	var leg_swing := 0.0
	if current_anim == &"run":
		leg_swing = sin(anim_time * 16.0) * 6.0
	elif current_anim == &"jump":
		leg_swing = -3.0

	# Left Leg
	draw_line(
		draw_pos + Vector2(-3.0 * flip_mul, 8.0),
		draw_pos + Vector2((-3.0 + leg_swing) * flip_mul, 16.0),
		suit_color.darkened(0.2),
		3.5
	)
	# Right Leg
	draw_line(
		draw_pos + Vector2(3.0 * flip_mul, 8.0),
		draw_pos + Vector2((3.0 - leg_swing) * flip_mul, 16.0),
		suit_color.darkened(0.2),
		3.5
	)

	# Head / Helmet
	draw_circle(draw_pos + Vector2(0, -16), 8.0, suit_color)
	
	# Visor (Glows with accent color)
	var visor_offset_x := 3.0 * flip_mul
	draw_rect(Rect2(draw_pos.x + visor_offset_x - 3.0, draw_pos.y - 19.0, 7.0, 6.0), accent_color)
	draw_rect(Rect2(draw_pos.x + visor_offset_x - 2.0, draw_pos.y - 18.0, 5.0, 4.0), Color.WHITE)

	# Interaction Shield (when holding interact key [E])
	if is_interacting:
		var pulse := (sin(anim_time * 20.0) + 1.0) * 0.5
		draw_arc(draw_pos + Vector2(0, -5), 18.0 + pulse * 3.0, 0.0, TAU, 16, accent_color * Color(1, 1, 1, 0.45), 1.5)
		# Angled energy reflector shield in front of actor
		var sx := 14.0 * flip_mul
		var shield_top := draw_pos + Vector2(sx - 6.0 * flip_mul, -22.0)
		var shield_bot := draw_pos + Vector2(sx + 6.0 * flip_mul, 6.0)
		draw_line(shield_top, shield_bot, Color(0.4, 0.95, 1.0, 0.95), 5.0)
		draw_line(shield_top, shield_bot, Color.WHITE, 2.0)
