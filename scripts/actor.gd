extends Node2D
class_name BattleActor

signal died(team: String)

var team: String = "friendly"
var role: String = "minion"
var max_health: float = 50.0
var health: float = 50.0
var move_speed: float = 80.0
var attack_range: float = 58.0
var attack_damage: float = 10.0
var attack_interval: float = 1.0
var attack_clock: float = 0.0
var target: Node2D
var breached: bool = false

func setup(actor_team: String, actor_role: String) -> void:
	team = actor_team
	role = actor_role
	match role:
		"hero":
			max_health = 150.0
			move_speed = 260.0
			attack_range = 190.0
			attack_damage = 18.0
			attack_interval = 0.65
		"minion":
			max_health = 55.0
			move_speed = 88.0
			attack_range = 58.0
			attack_damage = 12.0
			attack_interval = 0.9
		"enemy":
			max_health = 42.0
			move_speed = 72.0
			attack_range = 58.0
			attack_damage = 9.0
			attack_interval = 1.0
	health = max_health
	add_to_group("heroes" if role == "hero" else ("friendlies" if team == "friendly" else "enemies"))
	queue_redraw()

func _process(delta: float) -> void:
	if not is_inside_tree():
		return

	if role == "hero":
		var axis := Input.get_axis("move_left", "move_right")
		position.x += axis * move_speed * delta
		position.x = clampf(position.x, 120.0, 1120.0)
		target = _nearest_in_group("enemies")
	else:
		if team == "friendly":
			target = _nearest_in_group("enemies")
		else:
			target = _nearest_opponent()

		if is_instance_valid(target):
			var distance := global_position.distance_to(target.global_position)
			if distance > attack_range:
				var direction := signf(target.global_position.x - global_position.x)
				position.x += direction * move_speed * delta
			else:
				attack_clock -= delta
				if attack_clock <= 0.0:
					attack_clock = attack_interval
					if target.has_method("take_damage"):
						target.take_damage(attack_damage)
		elif team == "enemy":
			position.x -= move_speed * delta

	if role == "enemy" and position.x <= 125.0 and not breached:
		breached = true
		get_tree().call_group("battle_controller", "damage_castle", 10.0)
		queue_free()

	if role == "hero" or role == "minion":
		if is_instance_valid(target) and global_position.distance_to(target.global_position) <= attack_range:
			attack_clock -= delta
			if attack_clock <= 0.0:
				attack_clock = attack_interval
				if target.has_method("take_damage"):
					target.take_damage(attack_damage)

	queue_redraw()

func _nearest_in_group(group_name: String) -> Node2D:
	var nearest: Node2D
	var best_distance := INF
	for candidate in get_tree().get_nodes_in_group(group_name):
		if candidate == self or not is_instance_valid(candidate):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = candidate
	return nearest

func _nearest_opponent() -> Node2D:
	var hero := _nearest_in_group("heroes")
	var minion := _nearest_in_group("friendlies")
	if is_instance_valid(hero) and is_instance_valid(minion):
		return hero if global_position.distance_to(hero.global_position) <= global_position.distance_to(minion.global_position) else minion
	if is_instance_valid(hero):
		return hero
	return minion

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		died.emit(team)
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var body_color := Color("#4aa3ff")
	if team == "enemy":
		body_color = Color("#e85b68")
	elif role == "minion":
		body_color = Color("#57d68d")
	draw_rect(Rect2(-17, -34, 34, 48), body_color)
	draw_circle(Vector2(0, -43), 13, Color("#f0c7a5"))
	draw_rect(Rect2(-20, -55, 40, 5), Color("#263247"))
	draw_rect(Rect2(-20, -55, 40.0 * clampf(health / max_health, 0.0, 1.0), 5), Color("#72e39a"))
