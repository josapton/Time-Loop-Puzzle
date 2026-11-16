class_name ExitPortal
extends Area2D

## Exit portal for the chamber. Reaching this as the active player completes the level.

signal player_entered_exit

@export var is_unlocked: bool = true

var _anim_angle: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()

func _physics_process(delta: float) -> void:
	_anim_angle += delta * 3.0
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if not is_unlocked:
		return
	if body is TimeActor and not body.is_clone:
		player_entered_exit.emit()

func _draw() -> void:
	var ring_col := Color(0.2, 0.9, 0.7) if is_unlocked else Color(0.6, 0.3, 0.3)
	var glow_col := Color(0.3, 1.0, 0.8, 0.35) if is_unlocked else Color(0.8, 0.2, 0.2, 0.3)
	
	# Outer glow
	draw_circle(Vector2.ZERO, 28.0, glow_col)
	
	# Rotating portal rings
	for i in range(3):
		var r := 16.0 + float(i) * 5.0
		var a_offset := _anim_angle * (1.0 if i % 2 == 0 else -1.0) + float(i) * 1.5
		draw_arc(Vector2.ZERO, r, a_offset, a_offset + PI * 1.4, 20, ring_col, 2.5)
		
	# Portal inner core
	draw_circle(Vector2.ZERO, 10.0, Color.WHITE)
	draw_circle(Vector2.ZERO, 6.0, ring_col.lightened(0.3))
