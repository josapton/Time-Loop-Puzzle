class_name ChronoBox
extends CharacterBody2D

## Heavy metal box that is Chrono-Immune (does NOT reset position upon temporal rewind).

@export var box_size: Vector2 = Vector2(36, 36)
@export var friction: float = 600.0

var initial_level_position: Vector2
var push_velocity_x: float = 0.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	initial_level_position = global_position
	add_to_group("pushable_box")
	add_to_group("chrono_immune_objects")
	queue_redraw()

func push(force: Vector2) -> void:
	push_velocity_x = force.x

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if absf(push_velocity_x) > 0.1:
		velocity.x = push_velocity_x
		push_velocity_x = move_toward(push_velocity_x, 0.0, friction * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		
	move_and_slide()
	queue_redraw()

func full_reset_to_start() -> void:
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
	
	# Glowing Chrono-Immune Amber Core
	var core_col := Color(1.0, 0.72, 0.18, 0.9)
	draw_circle(Vector2.ZERO, 7.0, core_col)
	draw_circle(Vector2.ZERO, 4.0, Color.WHITE)
	
	# Hourglass / Infinity glyph lines in center
	draw_line(Vector2(-4, -4), Vector2(4, 4), Color(0.2, 0.1, 0.0, 0.6), 1.5)
	draw_line(Vector2(4, -4), Vector2(-4, 4), Color(0.2, 0.1, 0.0, 0.6), 1.5)
