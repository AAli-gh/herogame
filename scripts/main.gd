extends Node2D

const ACTOR_SCRIPT = preload("res://scripts/actor.gd")
const COMBAT_EFFECT = preload("res://scripts/combat_effect.gd")
const SAVE_PATH = "user://herogame_save.cfg"
const MAX_WAVES = 5
const MAX_STAGES = 10

var castle_health: float = 100.0
var energy: float = 60.0
var max_energy: float = 100.0
var elapsed: float = 0.0
var game_over: bool = false
var is_paused: bool = false
var battle_started: bool = false
var hero_actor: BattleActor
var hero_class: String = "archer"
var current_stage: int = 1
var wave_index: int = 0
var enemies_to_spawn: int = 0
var spawn_clock: float = 0.0
var wave_clear_clock: float = -1.0
var hero_respawn_clock: float = -1.0
var spell_cooldown: float = 0.0
var gold: int = 0
var experience: int = 0
var kills: int = 0

var hud: Control
var castle_label: Label
var hero_label: Label
var energy_label: Label
var wave_label: Label
var gold_label: Label
var message_label: Label
var spell_button: Button
var pause_button: Button
var spell_button_ref: Button
var restart_button_ref: Button
var summon_buttons: Array[Button] = []
var start_overlay: ColorRect
var pause_overlay: ColorRect
var class_label: Label

func _ready() -> void:
	_load_save()
	add_to_group("battle_controller")
	_build_hud()
	_update_hud()
	queue_redraw()

func _process(delta: float) -> void:
	if not battle_started or game_over or is_paused:
		return
	elapsed += delta
	energy = minf(max_energy, energy + 2.0 * delta)
	spell_cooldown = maxf(0.0, spell_cooldown - delta)

	if enemies_to_spawn > 0:
		spawn_clock -= delta
		if spawn_clock <= 0.0:
			_spawn_wave_enemy()
			enemies_to_spawn -= 1
			spawn_clock = maxf(0.65, 1.35 - float(current_stage) * 0.035)

	if enemies_to_spawn == 0 and get_tree().get_nodes_in_group("enemies").is_empty():
		if wave_clear_clock < 0.0:
			wave_clear_clock = 2.5
			message_label.text = "WAVE %d CLEARED!" % wave_index
			message_label.visible = true
		else:
			wave_clear_clock -= delta
			if wave_clear_clock <= 0.0:
				wave_clear_clock = -1.0
				if wave_index >= MAX_WAVES:
					_finish_victory()
				else:
					_begin_wave(wave_index + 1)

	if hero_respawn_clock >= 0.0:
		hero_respawn_clock -= delta
		if hero_respawn_clock <= 0.0:
			_spawn_actor("friendly", "hero", 245.0, hero_class)
			message_label.visible = false
			hero_respawn_clock = -1.0

	_update_hud()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#101b2d"))
	draw_rect(Rect2(0, 0, 1280, 420), Color("#172943"))
	for i in range(8):
		draw_circle(Vector2(100 + i * 165, 100 + (i % 3) * 55), 2.0, Color("#526780"))
	draw_rect(Rect2(0, 590, 1280, 130), Color("#263d3d"))
	draw_rect(Rect2(0, 590, 1280, 12), Color("#5d795f"))
	draw_rect(Rect2(28, 430, 105, 160), Color("#71849b"))
	draw_rect(Rect2(18, 405, 125, 35), Color("#91a4b9"))
	draw_rect(Rect2(45, 480, 28, 110), Color("#34465d"))
	draw_rect(Rect2(88, 470, 25, 25), Color("#34465d"))
	# Castle masonry, gate, battlements and a visible faction banner.
	for row in range(4):
		for column in range(3):
			draw_rect(Rect2(31 + column * 33, 448 + row * 34, 27, 25), Color("#8195a8"), false, 2.0)
	draw_rect(Rect2(72, 510, 34, 80), Color("#26384c"))
	draw_arc(Vector2(89, 510), 17, PI, TAU, 24, Color("#26384c"), 3.0)
	draw_rect(Rect2(121, 370, 5, 65), Color("#d6e0e8"))
	draw_colored_polygon(PackedVector2Array([Vector2(126, 372), Vector2(177, 386), Vector2(126, 402)]), Color("#d85e69"))
	# Distant hills and a warm horizon give the battlefield more depth.
	draw_colored_polygon(PackedVector2Array([Vector2(0, 410), Vector2(190, 335), Vector2(380, 410)]), Color("#203b4d"))
	draw_colored_polygon(PackedVector2Array([Vector2(280, 420), Vector2(570, 315), Vector2(850, 420)]), Color("#1c3548"))
	draw_colored_polygon(PackedVector2Array([Vector2(720, 425), Vector2(1000, 330), Vector2(1280, 420)]), Color("#203b4d"))
	draw_circle(Vector2(1080, 145), 42.0, Color("#e7bd78", 0.20))
	draw_circle(Vector2(1080, 145), 28.0, Color("#e7bd78", 0.65))
	for i in range(24):
		var grass_x := 18.0 + float(i) * 54.0
		draw_line(Vector2(grass_x, 590), Vector2(grass_x - 5.0, 575.0 - float(i % 4) * 3.0), Color("#73936d"), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(32, 390), "CASTLE", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)

func _load_save() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		gold = int(config.get_value("profile", "gold", 0))
		experience = int(config.get_value("profile", "xp", 0))
		current_stage = int(config.get_value("campaign", "unlocked_stage", 1))
	current_stage = clampi(current_stage, 1, MAX_STAGES)

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "gold", gold)
	config.set_value("profile", "xp", experience)
	config.set_value("campaign", "unlocked_stage", current_stage)
	config.save(SAVE_PATH)

func _start_battle() -> void:
	if battle_started:
		return
	battle_started = true
	start_overlay.visible = false
	_spawn_actor("friendly", "hero", 245.0, hero_class)
	_begin_wave(1)
	_update_hud()

func _select_hero(hero_name: String) -> void:
	hero_class = hero_name
	class_label.text = "Selected Hero: " + hero_name.capitalize()
	_update_class_buttons()

func _begin_wave(number: int) -> void:
	wave_index = number
	if wave_index == MAX_WAVES:
		enemies_to_spawn = 1
	else:
		enemies_to_spawn = 2 + wave_index + int(current_stage / 3)
	spawn_clock = 0.35
	message_label.visible = false
	_update_hud()

func _spawn_wave_enemy() -> void:
	var variant := "grunt"
	if wave_index == MAX_WAVES:
		variant = "boss"
	elif wave_index >= 3 and kills % 3 == 0:
		variant = "ranger"
	elif wave_index >= 2 and kills % 2 == 0:
		variant = "brute"
	_spawn_actor("enemy", "enemy", randf_range(1180.0, 1240.0), variant)

func _spawn_actor(actor_team: String, actor_role: String, x_position: float, variant: String = "") -> BattleActor:
	var actor := ACTOR_SCRIPT.new() as BattleActor
	actor.setup(actor_team, actor_role, variant)
	actor.position = Vector2(x_position, 555.0)
	actor.died.connect(_on_actor_died)
	add_child(actor)
	if actor_role == "hero":
		hero_actor = actor
	return actor

func _on_actor_died(team: String, role: String) -> void:
	if team == "enemy":
		kills += 1
		energy = minf(max_energy, energy + 2.0)
		gold += 8
		experience += 10
		_save_progress()
	elif role == "hero":
		hero_actor = null
		hero_respawn_clock = 4.0
		message_label.text = "HERO DOWN  •  Returning in 4 seconds"
		message_label.visible = true
	_update_hud()

func damage_castle(amount: float) -> void:
	if game_over:
		return
	castle_health = maxf(0.0, castle_health - amount)
	if castle_health <= 0.0:
		_finish_defeat()
	_update_hud()

func _summon_unit(unit_type: String, cost: float) -> void:
	if game_over or is_paused or not battle_started:
		return
	if energy < cost:
		message_label.text = "Not enough energy!"
		message_label.visible = true
		return
	energy -= cost
	_spawn_actor("friendly", unit_type, randf_range(175.0, 250.0))
	message_label.visible = false
	_update_hud()

func _cast_spell() -> void:
	if game_over or is_paused or not battle_started or spell_cooldown > 0.0:
		return
	const SPELL_COST := 30.0
	if energy < SPELL_COST:
		message_label.text = "Need 30 energy for your skill!"
		message_label.visible = true
		return
	energy -= SPELL_COST
	spell_cooldown = 9.0
	var damage := 45.0
	var radius := 360.0
	match hero_class:
		"wizard":
			damage = 72.0
			radius = 430.0
		"knight":
			damage = 58.0
			radius = 230.0
		"archer":
			damage = 52.0
			radius = 380.0
	var center := hero_actor.global_position if is_instance_valid(hero_actor) else Vector2(245.0, 555.0)
	var blast := COMBAT_EFFECT.new() as Node2D
	get_tree().current_scene.add_child(blast)
	blast.setup(center, center, Color("#b58cff") if hero_class == "wizard" else Color("#8ee7b0"), "blast", radius)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and center.distance_to(enemy.global_position) <= radius:
			enemy.take_damage(damage)
	message_label.text = hero_class.to_upper() + " SPECIAL ATTACK!"
	message_label.visible = true
	_update_hud()

func _finish_victory() -> void:
	game_over = true
	var stars := 1
	if castle_health >= 50.0:
		stars = 2
	if castle_health >= 80.0:
		stars = 3
	gold += 100 + current_stage * 10
	experience += 150
	if current_stage < MAX_STAGES:
		current_stage += 1
	_save_progress()
	message_label.text = "VICTORY!  %d STARS  •  +%d GOLD" % [stars, 100 + (current_stage - 1) * 10]
	message_label.visible = true
	_disable_battle_buttons()

func _finish_defeat() -> void:
	game_over = true
	message_label.text = "CASTLE FALLEN  •  TRY AGAIN"
	message_label.visible = true
	_disable_battle_buttons()

func _disable_battle_buttons() -> void:
	for button in summon_buttons:
		button.disabled = true
	if is_instance_valid(spell_button):
		spell_button.disabled = true
	if is_instance_valid(pause_button):
		pause_button.disabled = true
	get_tree().paused = true

func _toggle_pause() -> void:
	if game_over or not battle_started:
		return
	is_paused = not is_paused
	get_tree().paused = is_paused
	pause_overlay.visible = is_paused
	pause_button.text = "RESUME" if is_paused else "PAUSE"

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud)

	castle_label = _make_label("Castle: 100%", Vector2(24, 16), 23)
	hero_label = _make_label("Hero: Ready", Vector2(24, 48), 19)
	energy_label = _make_label("Energy: 60 / 100", Vector2(24, 76), 19)
	gold_label = _make_label("Gold: %d" % gold, Vector2(24, 104), 18)
	wave_label = _make_label("STAGE %d  •  WAVE 0/%d" % [current_stage, MAX_WAVES], Vector2(450, 18), 25)
	wave_label.size = Vector2(420, 42)
	message_label = _make_label("", Vector2(350, 285), 27)
	message_label.size = Vector2(580, 70)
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

	var guard_button := _make_button("GUARD  •  25", Vector2(-390, -112), Vector2(116, 72), Control.PRESET_BOTTOM_RIGHT)
	guard_button.pressed.connect(func(): _summon_unit("guard", 25.0))
	summon_buttons.append(guard_button)
	var archer_button := _make_button("ARCHER  •  35", Vector2(-265, -112), Vector2(124, 72), Control.PRESET_BOTTOM_RIGHT)
	archer_button.pressed.connect(func(): _summon_unit("ranged", 35.0))
	summon_buttons.append(archer_button)
	var mage_button := _make_button("MAGE  •  40", Vector2(-132, -112), Vector2(124, 72), Control.PRESET_BOTTOM_RIGHT)
	mage_button.pressed.connect(func(): _summon_unit("support", 40.0))
	summon_buttons.append(mage_button)
	spell_button = _make_button("SPECIAL  •  30", Vector2(-132, -194), Vector2(124, 66), Control.PRESET_BOTTOM_RIGHT)
	spell_button.pressed.connect(_cast_spell)
	pause_button = _make_button("PAUSE", Vector2(-145, 18), Vector2(120, 52), Control.PRESET_TOP_RIGHT)
	pause_button.pressed.connect(_toggle_pause)
	restart_button_ref = _make_button("RESTART", Vector2(-275, 18), Vector2(120, 52), Control.PRESET_TOP_RIGHT)
	restart_button_ref.pressed.connect(_restart)

	start_overlay = ColorRect.new()
	start_overlay.color = Color(0.025, 0.05, 0.09, 0.96)
	start_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	start_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_child(start_overlay)

	var title := Label.new()
	title.text = "HERO GAME"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title.position = Vector2(-250, -210)
	title.size = Vector2(500, 70)
	start_overlay.add_child(title)

	class_label = Label.new()
	class_label.text = "Selected Hero: Archer"
	class_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	class_label.add_theme_font_size_override("font_size", 26)
	class_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	class_label.position = Vector2(-250, -125)
	class_label.size = Vector2(500, 50)
	start_overlay.add_child(class_label)

	var archer_select := _make_overlay_button("ARCHER  •  RANGED", Vector2(-430, -45), Vector2(270, 72), start_overlay)
	archer_select.pressed.connect(func(): _select_hero("archer"))
	var wizard_select := _make_overlay_button("WIZARD  •  MAGIC", Vector2(-135, -45), Vector2(270, 72), start_overlay)
	wizard_select.pressed.connect(func(): _select_hero("wizard"))
	var knight_select := _make_overlay_button("KNIGHT  •  MELEE", Vector2(160, -45), Vector2(270, 72), start_overlay)
	knight_select.pressed.connect(func(): _select_hero("knight"))
	var start_button := _make_overlay_button("START STAGE %d" % current_stage, Vector2(-150, 70), Vector2(300, 78), start_overlay)
	start_button.pressed.connect(_start_battle)

	pause_overlay = ColorRect.new()
	pause_overlay.color = Color(0.025, 0.05, 0.09, 0.92)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	hud.add_child(pause_overlay)
	var pause_title := Label.new()
	pause_title.text = "PAUSED"
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_title.add_theme_font_size_override("font_size", 42)
	pause_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_title.position = Vector2(-180, -115)
	pause_title.size = Vector2(360, 60)
	pause_overlay.add_child(pause_title)
	var resume_button := _make_overlay_button("RESUME", Vector2(-140, -25), Vector2(280, 62), pause_overlay)
	resume_button.pressed.connect(_toggle_pause)
	var overlay_restart := _make_overlay_button("RESTART", Vector2(-140, 55), Vector2(280, 62), pause_overlay)
	overlay_restart.pressed.connect(_restart)

func _update_class_buttons() -> void:
	for child in start_overlay.get_children():
		if child is Button:
			child.disabled = false

func _make_overlay_button(text_value: String, at: Vector2, button_size: Vector2, parent: Control) -> Button:
	var button := Button.new()
	button.text = text_value
	button.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	button.position = at
	button.size = button_size
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color("#315c75")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#427d91")))
	parent.add_child(button)
	return button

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
	button.add_theme_font_size_override("font_size", 18)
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
	if is_instance_valid(hero_actor):
		hero_label.text = "%s: %d HP" % [hero_class.capitalize(), int(hero_actor.health)]
	elif hero_respawn_clock >= 0.0:
		hero_label.text = "Hero recovering..."
	else:
		hero_label.text = "Hero: Ready"
	energy_label.text = "Energy: %d / %d" % [int(energy), int(max_energy)]
	gold_label.text = "Gold: %d  •  XP: %d  •  Kills: %d" % [gold, experience, kills]
	wave_label.text = "STAGE %d  •  WAVE %d/%d" % [current_stage, wave_index, MAX_WAVES]
	spell_button.disabled = energy < 30.0 or spell_cooldown > 0.0 or not battle_started or game_over
	spell_button.text = "SPECIAL  •  %d" % ceili(spell_cooldown) if spell_cooldown > 0.0 else "SPECIAL  •  30"
