class_name ReflectiveLaser
extends Node2D

## Laser emitter that can be reflected by a TimeActor holding [E] (Chrono Shield) onto LaserSensors.

signal hazard_hit(player: Node2D)

@export var beam_direction: Vector2 = Vector2.DOWN
@export var max_length: float = 800.0
@export var laser_color: Color = Color(1.0, 0.25, 0.25, 1.0)
@export var is_lethal_to_unshielded: bool = true

var beam_segments: Array[PackedVector2Array] = []
var _anim_phase: float = 0.0

func _ready() -> void:
	add_to_group("temporal_hazards")

func _physics_process(delta: float) -> void:
	_anim_phase += delta * 14.0
	_trace_beam()
	queue_redraw()

func _trace_beam() -> void:
	beam_segments.clear()
	var origin := global_position
	var dir := beam_direction.normalized()
	var space := get_world_2d().direct_space_state
	var hit_actors: Array[TimeActor] = []

	var actor_rids: Array[RID] = []
	for node in get_tree().get_nodes_in_group("time_actors"):
		if node is CollisionObject2D:
			actor_rids.append((node as CollisionObject2D).get_rid())

	for _bounce in range(3):
		var end_pt := origin + dir * max_length

		# 1. Raycast against solid walls/doors (layer 1), excluding TimeActors
		var query := PhysicsRayQueryParameters2D.create(origin, end_pt, 1, actor_rids)
		var wall_hit := space.intersect_ray(query)
		if not wall_hit.is_empty():
			end_pt = wall_hit["position"]

		# 2. Check closest intersection with any TimeActor
		var best_actor: TimeActor = null
		var best_t: float = origin.distance_to(end_pt)
		var seg_vec := end_pt - origin
		var seg_len := seg_vec.length()
		if seg_len > 1.0:
			for node in get_tree().get_nodes_in_group("time_actors"):
				var actor := node as TimeActor
				if actor == null or hit_actors.has(actor):
					continue
				var center := actor.global_position + Vector2(0, -4)
				var to_center := center - origin
				var proj := to_center.dot(dir)
				if proj > 4.0 and proj < best_t:
					var closest := origin + dir * proj
					var perp := closest.distance_to(center)
					if perp <= 18.0:
						best_t = proj
						best_actor = actor

		# 3. Check LaserSensor hits along [origin, best_hit]
		var final_end := origin + dir * best_t if best_actor != null else end_pt
		for s_node in get_tree().get_nodes_in_group("laser_sensors"):
			var sensor := s_node as LaserSensor
			if sensor == null:
				continue
			var s_pos := sensor.global_position
			var proj := (s_pos - origin).dot(dir)
			if proj >= 0.0 and proj <= origin.distance_to(final_end) + 8.0:
				var closest_s := origin + dir * clampf(proj, 0.0, origin.distance_to(final_end))
				if closest_s.distance_to(s_pos) <= sensor.sensor_radius + 6.0:
					sensor.register_laser_hit()

		beam_segments.append(PackedVector2Array([to_local(origin), to_local(final_end)]))

		if best_actor != null:
			hit_actors.append(best_actor)
			if best_actor.is_interacting:
				# Reflected by Chrono Shield! Redirect horizontally in actor's facing direction (or vertical if already horizontal)
				if absf(dir.y) > 0.5:
					dir = Vector2.RIGHT if best_actor.facing_right else Vector2.LEFT
				else:
					dir = Vector2.UP
				origin = best_actor.global_position + Vector2(14.0 * (1.0 if best_actor.facing_right else -1.0), -6.0)
				continue
			else:
				if is_lethal_to_unshielded and not best_actor.is_clone:
					hazard_hit.emit(best_actor)
				break
		else:
			break

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(0.2, 0.25, 0.35))
	draw_circle(Vector2.ZERO, 4.0, laser_color)
	var pulse := (sin(_anim_phase) + 1.0) * 0.5
	var outer_col := Color(laser_color.r, laser_color.g, laser_color.b, 0.45 + pulse * 0.2)
	for seg in beam_segments:
		if seg.size() >= 2:
			draw_line(seg[0], seg[1], outer_col, 8.0 + pulse * 2.5)
			draw_line(seg[0], seg[1], Color.WHITE, 2.5)
			draw_circle(seg[1], 4.5, Color(0.4, 0.95, 1.0, 0.9))
