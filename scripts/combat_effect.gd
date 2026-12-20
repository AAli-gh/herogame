extends Node2D

var start_point: Vector2 = Vector2.ZERO
var end_point: Vector2 = Vector2.ZERO
var effect_color: Color = Color.WHITE
var effect_kind: String = "projectile"
var effect_radius: float = 120.0
var age: float = 0.0
var lifetime: float = 0.38

func setup(from: Vector2, to: Vector2, tint: Color, kind: String = "projectile", radius: float = 120.0) -> void:
	start_point = from
	end_point = to
	effect_color = tint
	effect_kind = kind
	effect_radius = radius
	match effect_kind:
		"slash":
			lifetime = 0.20
		"blast":
			lifetime = 0.58
		_:
			lifetime = 0.38
	position = start_point if effect_kind == "blast" else Vector2.ZERO
	z_index = 20
	queue_redraw()

func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var progress := clampf(age / lifetime, 0.0, 1.0)
	var fade := 1.0 - progress
	var tint := Color(effect_color.r, effect_color.g, effect_color.b, fade)
	match effect_kind:
		"slash":
			var direction := (end_point - start_point).normalized()
			var side := Vector2(-direction.y, direction.x) * (18.0 * fade)
			draw_line(start_point - side, end_point + side, tint, 7.0 * fade, true)
			draw_line(start_point, end_point, Color(1.0, 0.96, 0.78, fade), 2.5 * fade, true)
		"blast":
			var radius := effect_radius * progress
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 56, tint, 7.0 * fade, true)
			draw_arc(Vector2.ZERO, radius * 0.68, 0.0, TAU, 48, Color(1.0, 0.92, 0.62, fade * 0.7), 3.0 * fade, true)
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var ray_end := Vector2.RIGHT.rotated(angle) * radius
				draw_line(Vector2.ZERO, ray_end, tint, 2.0 * fade, true)
		_:
			var point := start_point.lerp(end_point, progress)
			draw_line(start_point, point, Color(effect_color.r, effect_color.g, effect_color.b, fade * 0.45), 4.0 * fade, true)
			draw_circle(point, 8.0 * fade + 2.0, tint)
			draw_circle(point, 3.5 * fade + 1.0, Color.WHITE)
