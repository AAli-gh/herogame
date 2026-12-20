extends Node2D

const ACTOR_SCRIPT = preload("res://scripts/actor.gd")

var castle_health: float = 100.0
var energy: float = 60.0
var max_energy: float = 100.0
var enemy_clock: float = 1.5
var elapsed: float = 0.0
var game_over: bool = false

var hud: Control
var castle_label: Label
var energy_label: Label
var wave_label: Label
var message_label: Label
var summon_button: Button

func _ready() -> void:
	add_to_group("battle_controller")
	_build_hud()
	_spawn_actor("friendly", "hero", 245.0)
	_spawn_enemy()
	queue_redraw()

func _process(delta: float) -> void:
	if game_over:
		return
	elapsed += delta
	energy = minf(max_energy, energy + 2.0 * delta)
	enemy_clock -= delta
	if enemy_clock <= 0.0:
		enemy_clock = maxf(1.25, 3.2 - elapsed * 0.012)
		_spawn_enemy()
	_update_hud()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#111d32"))
	draw_rect(Rect2(0, 0, 1280, 420), Color("#172943"))
	for i in range(8):
		draw_circle(Vector2(100 + i * 165, 100 + (i % 3) * 55), 2.0, Color("#526780"))
	draw_rect(Rect2(0, 590, 1280, 130), Color("#263d3d"))
	draw_rect(Rect2(0, 590, 1280, 12), Color("#5d795f"))
	# Friendly castle
	draw_rect(Rect2(28, 430, 105, 160), Color("#71849b"))
	draw_rect(Rect2(18, 405, 125, 35), Color("#91a4b9"))
	draw_rect(Rect2(45, 480, 28, 110), Color("#34465d"))
	draw_rect(Rect2(88, 470, 25, 25), Color("#34465d"))
	draw_string(ThemeDB.fallback_font, Vector2(32, 390), "CASTLE", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)

func _spawn_actor(actor_team: String, actor_role: String, x_position: float) -> BattleActor:
	var actor := ACTOR_SCRIPT.new() as BattleActor
	actor.setup(actor_team, actor_role)
	actor.position = Vector2(x_position, 555.0)
	actor.died.connect(_on_actor_died)
	add_child(actor)
	return actor

func _spawn_enemy() -> void:
	if game_over:
		return
	var x_position := randf_range(1180.0, 1240.0)
	_spawn_actor("enemy", "enemy", x_position)

func _on_actor_died(team: String) -> void:
	if team == "enemy":
		energy = minf(max_energy, energy + 2.0)

func damage_castle(amount: float) -> void:
	castle_health = maxf(0.0, castle_health - amount)
	if castle_health <= 0.0:
		game_over = true
		message_label.text = "CASTLE FALLEN  •  Tap Restart"
		message_label.visible = true
		summon_button.disabled = true
	_update_hud()

func _summon_minion() -> void:
	if game_over:
		return
	const SUMMON_COST := 25.0
	if energy < SUMMON_COST:
		message_label.text = "Not enough energy!"
		message_label.visible = true
		return
	energy -= SUMMON_COST
	_spawn_actor("friendly", "minion", randf_range(175.0, 250.0))
	message_label.visible = false
	_update_hud()

func _restart() -> void:
	get_tree().reload_current_scene()

func _build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(hud)

	castle_label = _make_label("Castle: 100%", Vector2(24, 18), 28)
	energy_label = _make_label("Energy: 60 / 100", Vector2(24, 54), 22)
	wave_label = _make_label("DEFEND THE CASTLE", Vector2(470, 20), 26)
	wave_label.size = Vector2(360, 40)
	message_label = _make_label("", Vector2(420, 300), 30)
	message_label.size = Vector2(440, 60)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.visible = false

	var left_button := _make_button("◀", Vector2(32, -112), Vector2(100, 76), Control.PRESET_BOTTOM_LEFT)
	var right_button := _make_button("▶", Vector2(144, -112), Vector2(100, 76), Control.PRESET_BOTTOM_LEFT)
	left_button.button_down.connect(func(): Input.action_press("move_left"))
	left_button.button_up.connect(func(): Input.action_release("move_left"))
	left_button.mouse_exited.connect(func(): Input.action_release("move_left"))
	right_button.button_down.connect(func(): Input.action_press("move_right"))
	right_button.button_up.connect(func(): Input.action_release("move_right"))
	right_button.mouse_exited.connect(func(): Input.action_release("move_right"))

	summon_button = _make_button("SUMMON  •  25", Vector2(-210, -112), Vector2(180, 76), Control.PRESET_BOTTOM_RIGHT)
	summon_button.pressed.connect(_summon_minion)
	var restart_button := _make_button("RESTART", Vector2(-210, -202), Vector2(180, 58), Control.PRESET_BOTTOM_RIGHT)
	restart_button.pressed.connect(_restart)

func _make_label(text_value: String, at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	hud.add_child(label)
	return label

func _make_button(text_value: String, offset: Vector2, button_size: Vector2, preset: Control.LayoutPreset) -> Button:
	var button := Button.new()
	button.text = text_value
	button.set_anchors_and_offsets_preset(preset)
	button.position = offset
	button.size = button_size
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color("#315c75")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#427d91")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#1c4058")))
	hud.add_child(button)
	return button

func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color("#8ad8d0")
	return style

func _update_hud() -> void:
	castle_label.text = "Castle: %d%%" % int(castle_health)
	energy_label.text = "Energy: %d / %d" % [int(energy), int(max_energy)]
	summon_button.disabled = energy < 25.0 or game_over
