class_name ParticleBurst
extends CPUParticles2D

## Self-cleaning procedural 2D particle burst for landings, paradoxes, spawns, and portal clears.

static func spawn(parent: Node, pos: Vector2, col: Color, count: int = 12, speed: float = 110.0) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var p := ParticleBurst.new()
	p.global_position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = count
	p.lifetime = 0.4
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 260)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.5
	p.color = col
	parent.add_child(p)
	p.finished.connect(p.queue_free)
