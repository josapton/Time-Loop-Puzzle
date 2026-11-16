class_name TickFrame
extends RefCounted

## Snapshot of actor state for a single physics tick (1/60th second).

var position: Vector2
var velocity: Vector2
var facing_right: bool
var is_interacting: bool
var is_on_floor: bool
var anim_name: StringName
var is_paradoxed: bool

func _init(
	pos: Vector2 = Vector2.ZERO,
	vel: Vector2 = Vector2.ZERO,
	right: bool = true,
	interact: bool = false,
	on_floor: bool = true,
	anim: StringName = &"idle",
	paradox: bool = false
) -> void:
	position = pos
	velocity = vel
	facing_right = right
	is_interacting = interact
	is_on_floor = on_floor
	anim_name = anim
	is_paradoxed = paradox
