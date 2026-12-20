extends Node2D
class_name BattleActor

signal died(team: String, role: String)

const COMBAT_EFFECT = preload("res://scripts/combat_effect.gd")

var team: String = "friendly"
var role: String = "guard"
var variant: String = ""
var max_health: float = 50.0
var health: float = 50.0
var move_speed: float = 80.0
var attack_range: float = 58.0
var attack_damage: float = 10.0
var attack_interval: float = 1.0
var attack_clock: float = 0.2
var target: Node2D
var breached: bool = false
var reward_given: bool = false

func setup(actor_team: String, actor_role: String, actor_variant: String = "") -> void:
	team = actor_team
	role = actor_role
	variant = actor_variant
	if role == "hero":
		match variant:
			"wizard":
				max_health = 135.0
				move_speed = 245.0
				attack_range = 225.0
				attack_damage = 23.0
				attack_interval = 0.85
			"knight":
				max_health = 220.0
				move_speed = 235.0
				attack_range = 78.0
				attack_damage = 34.0
				attack_interval = 0.72
			_:
				max_health = 155.0
				move_speed = 260.0
				attack_range = 270.0
				attack_damage = 22.0
				attack_interval = 0.78
	elif role == "guard":
		max_health = 95.0
		move_speed = 92.0
		attack_range = 62.0
		attack_damage = 16.0
		attack_interval = 0.85
	elif role == "ranged":
		max_health = 52.0
		move_speed = 62.0
		attack_range = 245.0
		attack_damage = 12.0
		attack_interval = 1.0
	elif role == "support":
		max_health = 62.0
		move_speed = 58.0
		attack_range = 205.0
		attack_damage = 18.0
		attack_interval = 1.2
	elif role == "enemy":
		match variant:
			"brute":
				max_health = 125.0
				move_speed = 43.0
				attack_range = 68.0
				attack_damage = 17.0
				attack_interval = 1.25
			"ranger":
				max_health = 58.0
				move_speed = 48.0
				attack_range = 205.0
				attack_damage = 11.0
				attack_interval = 1.05
			"boss":
				max_health = 560.0
				move_speed = 36.0
				attack_range = 105.0
				attack_damage = 28.0
				attack_interval = 1.0
			_:
			max_health = 48.0
			move_speed = 74.0
			attack_range = 60.0
			attack_damage = 10.0
			attack_interval = 1.0
	health = max_health
	if role == "hero":
		add_to_group("heroes")
	elif team == "friendly":
		add_to_group("friendlies")
	else:
		add_to_group("enemies")
	queue_redraw()

func _process(delta: float) -> void:
	if role == "hero":
		var axis := Input.get_axis("move_left", "move_right")
		position.x = clampf(position.x + axis * move_speed * delta, 120.0, 1120.0)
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
				_attack_target(delta)
		elif team == "enemy":
			position.x -= move_speed * delta

	if role == "hero" and is_instance_valid(target):
		if global_position.distance_to(target.global_position) <= attack_range:
			_attack_target(delta)

	if role == "enemy" and position.x <= 125.0 and not breached:
		breached = true
		get_tree().call_group("battle_controller", "damage_castle", attack_damage)
		queue_free()
	queue_redraw()

func _attack_target(delta: float) -> void:
	attack_clock -= delta
	if attack_clock <= 0.0:
		attack_clock = attack_interval
		if is_instance_valid(target) and target.has_method("take_damage"):
			_spawn_attack_effect(target)
			target.take_damage(attack_damage)

func _spawn_attack_effect(victim: Node2D) -> void:
	var kind := "slash"
	var tint := Color("#f5d28a")
	if role == "hero" and variant == "wizard":
		kind = "projectile"
		tint = Color("#b58cff")
	elif role in ["ranged", "support"] or (role == "enemy" and variant == "ranger"):
		kind = "projectile"
		tint = Color("#75d9ed") if team == "friendly" else Color("#e88bbd")
	elif role == "hero" and variant == "archer":
		kind = "projectile"
		tint = Color("#8ee7b0")
	elif role == "enemy" and variant == "boss":
		tint = Color("#ff7180")
	var effect := COMBAT_EFFECT.new() as Node2D
	get_tree().current_scene.add_child(effect)
	effect.setup(global_position + Vector2(0, -28), victim.global_position + Vector2(0, -25), tint, kind)

func _nearest_in_group(group_name: String) -> Node2D:
	var nearest: Node2D
	var best_distance := INF
	for candidate in get_tree().get_nodes_in_group(group_name):
		if candidate == self or not is_instance_valid(candidate):
			continue
		if candidate is BattleActor and candidate.health <= 0.0:
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = candidate
	return nearest

func _nearest_opponent() -> Node2D:
	var hero := _nearest_in_group("heroes")
	var friendly := _nearest_in_group("friendlies")
	if is_instance_valid(hero) and is_instance_valid(friendly):
		return hero if global_position.distance_to(hero.global_position) <= global_position.distance_to(friendly.global_position) else friendly
	if is_instance_valid(hero):
		return hero
	return friendly

func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	if health <= 0.0 and not reward_given:
		reward_given = true
		died.emit(team, role)
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var body_color := Color("#4aa3ff")
	var body_width := 34.0
	var body_height := 48.0
	if team == "enemy":
		body_color = Color("#e85b68")
		if variant == "brute":
			body_color = Color("#b84b56")
			body_width = 48.0
			body_height = 56.0
		elif variant == "ranger":
			body_color = Color("#c27bdb")
		elif variant == "boss":
			body_color = Color("#8e355d")
			body_width = 78.0
			body_height = 82.0
	elif role == "guard":
		body_color = Color("#57d68d")
	elif role == "ranged":
		body_color = Color("#69c8d8")
	elif role == "support":
		body_color = Color("#b38bea")
	draw_rect(Rect2(-body_width / 2.0, -body_height + 14.0, body_width, body_height), body_color)
	draw_circle(Vector2(0, -body_height - 1.0), 13 if role != "enemy" or variant != "boss" else 24, Color("#f0c7a5"))
	draw_rect(Rect2(-body_width / 2.0, -body_height - 23.0, body_width, 5), Color("#263247"))
	draw_rect(Rect2(-body_width / 2.0, -body_height - 23.0, body_width * clampf(health / max_health, 0.0, 1.0), 5), Color("#72e39a"))
