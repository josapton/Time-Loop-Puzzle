class_name ChamberPlatform
extends StaticBody2D

## Modular chamber platform with futuristic bevels and surface edge glow.

@export var platform_size: Vector2 = Vector2(200, 32)
@export var is_one_way: bool = false
@export var edge_color: Color = Color(0.2, 0.7, 0.9, 0.9)
@export var fill_color: Color = Color(0.12, 0.15, 0.22)

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	_update_shape()
	queue_redraw()

func _update_shape() -> void:
	if not is_instance_valid(collision_shape):
		return
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = platform_size
	collision_shape.shape = rect_shape
	collision_shape.one_way_collision = is_one_way

func _draw() -> void:
	var half := platform_size * 0.5
	var r := Rect2(-half.x, -half.y, platform_size.x, platform_size.y)
	
	# Solid fill
	draw_rect(r, fill_color)
	
	# Platform border
	draw_rect(r, fill_color.lightened(0.2), false, 1.5)
	
	# Glowing top edge
	draw_line(Vector2(-half.x, -half.y), Vector2(half.x, -half.y), edge_color, 2.5)
	
	# Subtle tech grid notches
	var notch_spacing := 40.0
	var count := int(platform_size.x / notch_spacing)
	for i in range(1, count):
		var nx := -half.x + float(i) * notch_spacing
		draw_line(Vector2(nx, -half.y), Vector2(nx, -half.y + 6.0), edge_color * Color(1, 1, 1, 0.5), 1.0)
