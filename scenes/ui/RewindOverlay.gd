class_name RewindOverlay
extends CanvasLayer

## Fullscreen shader overlay providing VCR rewind aesthetic.

@export var is_active: bool = false

@onready var color_rect: ColorRect = $ColorRect
@onready var rewind_label: Label = $RewindLabel

func _ready() -> void:
	layer = 20
	set_rewind_active(false)

func set_rewind_active(active: bool) -> void:
	is_active = active
	visible = active
	if is_instance_valid(rewind_label):
		rewind_label.visible = active
	_update_shader_intensity(1.0 if active else 0.0)

func _process(_delta: float) -> void:
	if not is_active:
		return
	# Pulse rewind label only while active
	if is_instance_valid(rewind_label):
		var blink := int(Time.get_ticks_msec() / 200) % 2 == 0
		rewind_label.modulate.a = 1.0 if blink else 0.35

func _update_shader_intensity(val: float) -> void:
	if is_instance_valid(color_rect) and color_rect.material is ShaderMaterial:
		(color_rect.material as ShaderMaterial).set_shader_parameter("intensity", val)
