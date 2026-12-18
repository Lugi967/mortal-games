@tool
extends Node2D
## Arena urbana panorâmica, piso de cimento, câmera dinâmica e combate local.

@onready var p1: ArenaFighter = $Degustador
@onready var p2: ArenaFighter = $DougXbox
var font: Font = ThemeDB.fallback_font
var paused: bool = false
var cpu: bool = true
var show_boxes: bool = false
var show_refs: bool = false
var winner: String = ""
var effects: Array[Dictionary] = []
const HitEffects = preload("res://scripts/hit_effects.gd")
var impact_serial: int = 0
var elapsed: float = 0.0
var cpu_clock: float = 0.0
var cpu_guard: bool = false
var cpu_move: float = 0.0
var hit_message: String = "APROXIME-SE PARA TESTAR OS GOLPES"
var message_time: float = 0.0
var combo: int = 0
var combo_time: float = 0.0
var ref_layer: CanvasLayer
var capture_frames: int = 0
var cpu_button: Button
var pause_button: Button
const CharacterSelect = preload("res://scripts/character_select.gd")
var selector: Control
var main_menu: Control
var menu_ambient: Control
var choosing: bool = false
var delayed_health: Array[float] = [ArenaFighter.MAX_HEALTH, ArenaFighter.MAX_HEALTH]
var damage_delay: Array[float] = [0.0, 0.0]
const XboxControls = preload("res://scripts/xbox_input.gd")
var gamepads = XboxControls.new()
var pad_transition_delay: float = 0.0
const Moves = preload("res://scripts/move_database.gd")
var move_list: Control
var show_moves: bool = false
var hit_pause: float = 0.0
var combo_owner: int = -1
var capture_clock: float = 0.0
var capture_after: float = 0.10
var status_panel: PanelContainer
var status_title: Label
var status_hint: Label
var status_layer: CanvasLayer
const MAP_WIDTH: float = 3840.0
const MAP_LEFT: float = 100.0
const MAP_RIGHT: float = MAP_WIDTH-100.0
const MAX_FIGHTER_DISTANCE: float = 900.0
var world: Node2D
var stage: Node2D
var night_map: bool = true
var street_props: Node2D
var map_button: Button
var camera_center: float = MAP_WIDTH*0.5
var camera_zoom: float = 1.0
const SpecialInput = preload("res://scripts/special_input.gd")
const SpecialProjectiles = preload("res://scripts/special_projectiles.gd")
var special_inputs: Array = [SpecialInput.new(),SpecialInput.new()]
var special_projectiles = SpecialProjectiles.new()
const VictorySequence = preload("res://scripts/victory_sequence.gd")
var victory
var victory_layer: CanvasLayer
const GrappleEntry = preload("res://scripts/grapple_entry.gd")
var entrance: Node2D

func _ready() -> void:
	stage = Node2D.new()
	stage.set_script(preload("res://scripts/night_street.gd"))
	stage.z_index = -2
	add_child(stage)
	if Engine.is_editor_hint():
		stage.progress = 0.5
		queue_redraw()
		return
	world = Node2D.new()
	world.name = "Mundo"
	world.z_index = -1
	add_child(world)
	special_projectiles.setup(world)
	for fighter in [p1,p2]:
		fighter.reparent(world,false)
		fighter.arena_left = MAP_LEFT
		fighter.arena_right = MAP_RIGHT
	street_props = Node2D.new()
	street_props.set_script(preload("res://scripts/street_props.gd"))
	street_props.arena = self
	street_props.z_index = 2
	world.add_child(street_props)
	entrance = GrappleEntry.new()
	entrance.name = "EntradaComGancho"
	entrance.z_index = 0
	world.add_child(entrance)
	victory_layer = CanvasLayer.new()
	victory_layer.layer = 1
	add_child(victory_layer)
	victory = VictorySequence.new()
	victory_layer.add_child(victory)
	configure_input()
	make_buttons()
	make_status_panel()
	make_references()
	var move_layer := CanvasLayer.new()
	move_layer.layer = 7
	add_child(move_layer)
	move_list = Control.new()
	move_list.set_script(preload("res://scripts/move_list.gd"))
	move_layer.add_child(move_list)
	move_list.hide()
	move_list.close_requested.connect(toggle_moves)
	move_list.demo_requested.connect(demo_move)
	var selection_layer := CanvasLayer.new()
	selection_layer.layer = 10
	add_child(selection_layer)
	menu_ambient = Control.new()
	menu_ambient.set_script(preload("res://scripts/menu_ambient.gd"))
	selection_layer.add_child(menu_ambient)
	selector = Control.new()
	selector.set_script(CharacterSelect)
	selection_layer.add_child(selector)
	selector.fight_requested.connect(start_match_intro)
	selector.menu_requested.connect(open_main_menu)
	main_menu = Control.new()
	main_menu.set_script(preload("res://scripts/main_menu.gd"))
	selection_layer.add_child(main_menu)
	main_menu.selected.connect(select_main_menu)
	main_menu.hide()
	Input.joy_connection_changed.connect(on_joy_connection_changed)
	refresh_gamepads()
	open_selection()
	if "--arena" in OS.get_cmdline_user_args():
		start_match_intro(0, 1, false)
		if "--damage-preview" in OS.get_cmdline_user_args():
			entrance.finish()
			p1.receive_hit(24.0, -1.0, false)
			p2.receive_hit(52.0, 1.0, false)
			damage_delay = [0.6, 0.6]
	if "--moves" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		toggle_moves()
	if "--walk-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		Input.action_press("p1_right")
		Input.action_press("p2_left")
	if "--fall-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		p1.receive_hit(ArenaFighter.MAX_HEALTH,-1,false,200,-320,true)
		p2.receive_hit(ArenaFighter.MAX_HEALTH,1,false,200,-320,true)
		winner = "EMPATE"
	if "--crouch-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		Input.action_press("p1_duck")
		Input.action_press("p2_duck")
	if "--special-gun-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		p1.position.x = 1400
		p2.position.x = 2080
		p1.skill_charge = 100
		p1.begin_special("gun",1)
		for step in range(90):
			_physics_process(1.0/120.0)
		set_physics_process(false)
	if "--sword-preview" in OS.get_cmdline_user_args() or "--sword-summon-preview" in OS.get_cmdline_user_args() or "--sword-attack-preview" in OS.get_cmdline_user_args():
		demo_move("special_sword")
		p1.position.x = 1670
		p2.position.x = 1900
		var preview_time := 0.30 if "--sword-summon-preview" in OS.get_cmdline_user_args() else 0.65
		for step in range(ceili(preview_time*120.0)):
			_physics_process(1.0/120.0)
		if "--sword-attack-preview" in OS.get_cmdline_user_args():
			p2.position.x = 1820
			p1.begin_attack("punch_heavy")
			for step in range(38):
				_physics_process(1.0/120.0)
		set_physics_process(false)
	if "--skill-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		p1.gain_skill_from_damage(128)
		p2.gain_skill_from_damage(200)
	if "--dizzy-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		for hit in range(4):
			p1.advance(0.2,0,false,true,false)
			p2.advance(0.2,0,false,true,false)
			p1.receive_hit(8,-1,true)
			p2.receive_hit(8,1,true)
		p1.dizzy_age = 0.18
		p2.dizzy_age = 0.35
		set_physics_process(false)
	if "--block-preview" in OS.get_cmdline_user_args() or "--block-low-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		var low_preview := "--block-low-preview" in OS.get_cmdline_user_args()
		p1.advance(0.5,0,false,true,low_preview)
		p2.advance(0.5,0,false,true,not low_preview)
		p1.receive_hit(8,-1,true)
		p2.receive_hit(13,1,true)
		set_physics_process(false)
	if "--idle-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
	if "--jump-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		p1.advance(1.0/120.0,1,true,false,false)
		p2.advance(1.0/120.0,-1,true,false,false)
		for frame in range(42):
			p1.advance(1.0/120.0,1,false,false,false)
			p2.advance(1.0/120.0,-1,false,false,false)
		set_physics_process(false)
	if "--hurt-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		p1.receive_hit(8,-1,false,420,0,false,"high")
		p2.receive_hit(8,1,false,420,0,false,"mid")
		p1.hurt_age = 0.12
		p2.hurt_age = 0.12
		set_physics_process(false)
	if "--pause-preview" in OS.get_cmdline_user_args():
		start_match(0,1,false)
		p1.position.x = 535.0
		p2.position.x = 730.0
		toggle_pause()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-after="):
			capture_after = argument.trim_prefix("--capture-after=").to_float()
		if argument.begins_with("--demo="):
			demo_move(argument.trim_prefix("--demo="))
			pad_transition_delay = 0.0
		if argument.begins_with("--doug-victory-stage="):
			demo_doug_victory()
			var duration := argument.trim_prefix("--doug-victory-stage=").to_float()
			for step in range(ceili(duration*120.0)):
				_physics_process(1.0/120.0)
			set_physics_process(false)
		if argument.begins_with("--victory-stage="):
			demo_victory()
			var duration := argument.trim_prefix("--victory-stage=").to_float()
			for step in range(ceili(duration*120.0)):
				_physics_process(1.0/120.0)
			set_physics_process(false)
	if OS.get_cmdline_user_args().is_empty() or "--menu-preview" in OS.get_cmdline_user_args():
		open_main_menu()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--ambient-age="):
			menu_ambient.age = argument.trim_prefix("--ambient-age=").to_float()
	queue_redraw()

func open_main_menu() -> void:
	open_selection()
	selector.hide()
	main_menu.show()
	main_menu.buttons[main_menu.row].grab_focus()

func select_main_menu(mode: int) -> void:
	if mode == 0:
		return
	if mode < 2:
		cpu = mode == 0
	open_selection()
	selector.set_cpu_mode(cpu)

func refresh_gamepads() -> void:
	gamepads.sync(Input.get_connected_joypads())
	selector.connected_pads = gamepads.slots.filter(func(device: int): return device >= 0).size()
	selector.queue_redraw()
	queue_redraw()

func on_joy_connection_changed(device: int, connected: bool) -> void:
	var used_in_match: bool = gamepads.slots[0] == device or (gamepads.slots[1] == device and not cpu)
	if not connected and used_in_match and not choosing and winner.is_empty() and not paused:
		toggle_pause()
		hit_message = "CONTROLE DESCONECTADO · RECONECTE E PRESSIONE MENU"
		message_time = 5.0
	refresh_gamepads()

func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if entrance.active and entrance.age > 0.2 and not paused and not show_moves and not show_refs:
		var skip_key: bool = event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ENTER,KEY_SPACE]
		var skip_pad: bool = event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A
		if skip_key or skip_pad:
			entrance.finish()
			pad_transition_delay = 0.18
			get_viewport().set_input_as_handled()
			return
	if main_menu.visible:
		if event is InputEventJoypadMotion:
			main_menu.gamepad_axis(event.axis,event.axis_value)
		elif event is InputEventJoypadButton and event.pressed:
			main_menu.gamepad_button(event.button_index)
		elif event is InputEventKey and event.pressed and not event.echo:
			main_menu.key(event)
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadMotion and choosing:
		selector.gamepad_axis(event.axis, event.axis_value)
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed:
		if show_moves:
			if event.button_index in [JOY_BUTTON_B, JOY_BUTTON_START, JOY_BUTTON_BACK]:
				toggle_moves()
				get_viewport().set_input_as_handled()
			return
		elif paused and event.button_index == JOY_BUTTON_X:
			toggle_moves()
			get_viewport().set_input_as_handled()
		elif choosing:
			selector.gamepad_button(event.button_index)
			if not choosing:
				pad_transition_delay = 0.18
			get_viewport().set_input_as_handled()
		elif show_refs and event.button_index in [JOY_BUTTON_B, JOY_BUTTON_BACK, JOY_BUTTON_START]:
			toggle_references()
			get_viewport().set_input_as_handled()
		elif not winner.is_empty() and event.button_index == JOY_BUTTON_A:
			restart_match()
			pad_transition_delay = 0.18
			get_viewport().set_input_as_handled()
		elif event.button_index == JOY_BUTTON_START:
			if winner.is_empty():
				toggle_pause()
			else:
				restart_match()
			get_viewport().set_input_as_handled()
		elif event.button_index == JOY_BUTTON_BACK:
			open_selection()
			get_viewport().set_input_as_handled()

func fighter_name(fighter: ArenaFighter) -> String:
	return "DEGUSTADOR" if fighter.identity == 0 else CharacterSelect.CHARACTER_NAMES[fighter.identity]

func start_match(first: int, second: int, against_cpu: bool) -> void:
	main_menu.hide()
	menu_ambient.hide()
	p1.identity = clampi(first, 0, CharacterSelect.CHARACTER_COUNT-1)
	p2.identity = clampi(second, 0, CharacterSelect.CHARACTER_COUNT-1)
	cpu = against_cpu
	cpu_button.text = "CPU: %s · C" % ("SIM" if cpu else "NÃO")
	choosing = false
	selector.hide()
	p1.show()
	p2.show()
	reset_match()

func start_match_intro(first: int, second: int, against_cpu: bool) -> void:
	start_match(first,second,against_cpu)
	entrance.begin([p1,p2])
	queue_redraw()

func restart_match() -> void:
	reset_match()
	entrance.begin([p1,p2])
	queue_redraw()

func open_selection() -> void:
	p1.enzo_form.stop()
	p2.enzo_form.stop()
	special_projectiles.meatballs.reset()
	if is_instance_valid(entrance):
		entrance.reset()
	if is_instance_valid(main_menu):
		main_menu.hide()
	menu_ambient.show()
	if is_instance_valid(victory):
		victory.reset()
	if show_moves:
		toggle_moves()
	if show_refs:
		toggle_references()
	choosing = true
	selector.set_choices(p1.identity, p2.identity, cpu)
	selector.show()
	p1.hide()
	p2.hide()
	queue_redraw()

func toggle_moves() -> void:
	show_moves = not show_moves
	move_list.visible = show_moves
	if show_moves:
		move_list.first_button.grab_focus()
	else:
		pad_transition_delay = 0.18
	queue_redraw()

func demo_move(id: String) -> void:
	if id in ["hook","sleep"]:
		show_moves = false
		move_list.hide()
		start_match(4,p2.identity,false)
		p1.skill_charge = 100
		p1.begin_special(id)
		return
	if id == "special_enzo":
		show_moves = false
		move_list.hide()
		start_match(3,0,false)
		p1.skill_charge = 100.0
		p1.enzo_form.toggle(p1)
		update_camera(0.0,true)
		return
	if id == "special_wall":
		show_moves = false
		move_list.hide()
		start_match(1,0,false)
		p1.position.x = 1500
		p2.position.x = 1910
		p1.skill_charge = 100
		p1.begin_special("wall",1)
		update_camera(0.0,true)
		return
	if id == "special_bread":
		show_moves = false
		move_list.hide()
		start_match(2,0,false)
		p1.position.x = 1500
		p2.position.x = 1740
		p1.skill_charge = 100
		p1.begin_special("bread",1)
		update_camera(0.0,true)
		return
	if id == "victory_doug":
		demo_doug_victory()
		return
	if id == "special_sword":
		show_moves = false
		move_list.hide()
		start_match(1,0,false)
		p1.position.x = 1500
		p2.position.x = 1750
		p1.skill_charge = 100
		p1.toggle_sword()
		update_camera(0.0,true)
		return
	if id == "victory_onix":
		demo_victory()
		return
	if id == "special_bomb":
		show_moves = false
		move_list.hide()
		start_match(0,1,false)
		p1.position.x = 1500
		p2.position.x = 1840
		p1.skill_charge = ArenaFighter.SPECIAL_COST
		p1.begin_special("bomb",1)
		update_camera(0.0,true)
		return
	if id == "special_gun":
		show_moves = false
		move_list.hide()
		start_match(0,p2.identity,false)
		p1.position.x = 1400
		p2.position.x = 2000
		p1.skill_charge = ArenaFighter.SPECIAL_COST
		p1.begin_special("gun",1)
		update_camera(0.0,true)
		return
	var definition := Moves.get_move(id)
	if definition.is_empty():
		return
	show_moves = false
	move_list.hide()
	start_match(p1.identity, p2.identity, false)
	p1.position.x = 480.0
	p2.position.x = p1.position.x + p1.body_radius() + p2.body_radius()
	if int(definition["group"]) == 1:
		p1.position.y = 470.0
		p1.velocity.y = -180.0
		if definition["type"] == "air_grab":
			p2.position.y = 465.0
			p2.velocity.y = -180.0
	p1.begin_attack(id)
	pad_transition_delay = 0.18

func update_health_bars(dt: float) -> void:
	for index in range(2):
		var fighter: ArenaFighter = p1 if index == 0 else p2
		damage_delay[index] = maxf(0.0, damage_delay[index] - dt)
		if damage_delay[index] <= 0.0:
			delayed_health[index] = move_toward(delayed_health[index], fighter.health, dt * 55.0)

func configure_input() -> void:
	var bindings := {
		"p1_left": KEY_A, "p1_right": KEY_D, "p1_jump": KEY_W,
		"p1_duck": KEY_S, "p1_punch": KEY_F, "p1_kick": KEY_G, "p1_guard": KEY_H,
		"p2_left": KEY_LEFT, "p2_right": KEY_RIGHT, "p2_jump": KEY_UP,
		"p2_duck": KEY_DOWN, "p2_punch": KEY_J, "p2_kick": KEY_K, "p2_guard": KEY_L,
		"p1_punch_medium": KEY_T, "p1_punch_heavy": KEY_Y, "p1_kick_medium": KEY_V, "p1_kick_heavy": KEY_B,
		"p1_run": KEY_SHIFT, "p1_technique": KEY_Q, "p1_grab": KEY_E,
		"p2_punch_medium": KEY_U, "p2_punch_heavy": KEY_I, "p2_kick_medium": KEY_O, "p2_kick_heavy": KEY_SEMICOLON,
		"p2_run": KEY_PERIOD, "p2_technique": KEY_M, "p2_grab": KEY_N,
		"p1_sword": KEY_Z, "p2_sword": KEY_COMMA,
		"p1_agent_key": KEY_Y, "p2_agent_key": KEY_I,
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = bindings[action]
		InputMap.action_add_event(action, event)

func make_buttons() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var bar := HBoxContainer.new()
	bar.position = Vector2(416, 675)
	bar.add_theme_constant_override("separation", 8)
	layer.add_child(bar)
	add_button(bar, "PERSONAGENS · TAB", open_selection)
	add_button(bar, "GOLPES · F2", toggle_moves)
	add_button(bar, "FICHAS · F1", toggle_references)
	cpu_button = add_button(bar, "CPU: SIM · C", toggle_cpu)
	pause_button = add_button(bar, "PAUSAR · P", toggle_pause)
	add_button(bar, "REINICIAR · R", restart_match)
	map_button = add_button(layer,"MAPA: RUA DA TORCIDA · F4",toggle_map)
	map_button.position = Vector2(485,155)
	map_button.size = Vector2(310,32)
	map_button.tooltip_text = "Alternar entre Rua da Torcida e Arena Urbana. Reinicia a luta."

func toggle_map() -> void:
	night_map = not night_map
	stage.free()
	stage = Node2D.new()
	stage.set_script(preload("res://scripts/night_street.gd") if night_map else preload("res://scripts/city_stage.gd"))
	stage.z_index = -2
	add_child(stage)
	street_props.enabled = night_map
	map_button.text = "MAPA: %s · F4" % ("RUA DA TORCIDA" if night_map else "ARENA URBANA")
	reset_match()

func make_status_panel() -> void:
	# A mensagem fica acima dos sprites, em uma camada independente do mapa.
	status_layer = CanvasLayer.new()
	status_layer.layer = 2
	add_child(status_layer)
	status_panel = PanelContainer.new()
	status_panel.position = Vector2(345,260)
	status_panel.size = Vector2(590,130)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97,0.99,0.94,0.98)
	style.border_color = Color("b7c9ad")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(16)
	status_panel.add_theme_stylebox_override("panel",style)
	status_layer.add_child(status_panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation",14)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_child(box)
	status_title = Label.new()
	status_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_title.add_theme_font_size_override("font_size",26)
	status_title.add_theme_color_override("font_color",Color("243128"))
	box.add_child(status_title)
	status_hint = Label.new()
	status_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_hint.add_theme_font_size_override("font_size",13)
	status_hint.add_theme_color_override("font_color",Color("667760"))
	box.add_child(status_hint)
	status_panel.hide()

func sync_status_panel() -> void:
	if not is_instance_valid(status_panel):
		return
	status_panel.visible = not choosing and not show_refs and not show_moves and paused
	status_title.text = "PAUSADO"
	status_hint.text = "P / MENU PARA CONTINUAR"
	if is_instance_valid(victory):
		victory.visible = not choosing and not show_refs and not show_moves

func add_button(parent: Node, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(128, 35)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 11)
	button.add_theme_color_override("font_color", Color("edf7ff"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.05,0.09,0.16,0.88)
	normal.border_color = Color("456180")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", normal)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("24476b")
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	parent.add_child(button)
	button.pressed.connect(callback)
	return button

func make_references() -> void:
	ref_layer = CanvasLayer.new()
	ref_layer.layer = 5
	add_child(ref_layer)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.04, 0.06, 0.06, 0.96)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ref_layer.add_child(backdrop)
	var title := Label.new()
	title.text = "MODELOS OFICIAIS  /  REFERÊNCIA PARA OS PERSONAGENS"
	title.position = Vector2(40, 20)
	title.add_theme_font_size_override("font_size", 20)
	ref_layer.add_child(title)
	var sources := ["res://assets/references/degustador.png", "res://assets/references/doug-xbox.png"]
	for i in range(2):
		var texture := TextureRect.new()
		texture.texture = load(sources[i])
		texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture.position = Vector2(34 + i * 625, 72)
		texture.size = Vector2(590, 590)
		ref_layer.add_child(texture)
	var holder := HBoxContainer.new()
	holder.position = Vector2(1090, 20)
	ref_layer.add_child(holder)
	add_button(holder, "VOLTAR · F1 / ESC", toggle_references)
	ref_layer.hide()

func toggle_references() -> void:
	show_refs = not show_refs
	ref_layer.visible = show_refs
	queue_redraw()

func toggle_cpu() -> void:
	cpu = not cpu
	cpu_button.text = "CPU: %s · C" % ("SIM" if cpu else "NÃO")
	cpu_clock = 0.0
	cpu_guard = false
	cpu_move = 0.0
	queue_redraw()

func toggle_pause() -> void:
	paused = not paused
	pause_button.text = "CONTINUAR · P" if paused else "PAUSAR · P"
	sync_status_panel()
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if show_moves:
		if event.physical_keycode in [KEY_F2, KEY_ESCAPE]:
			toggle_moves()
		return
	if choosing:
		if event.physical_keycode == KEY_ENTER:
			selector.request_fight()
		elif event.physical_keycode == KEY_ESCAPE:
			open_main_menu()
		elif event.physical_keycode in [KEY_LEFT, KEY_A]:
			selector.gamepad_button(JOY_BUTTON_DPAD_LEFT)
		elif event.physical_keycode in [KEY_RIGHT, KEY_D]:
			selector.gamepad_button(JOY_BUTTON_DPAD_RIGHT)
		elif event.physical_keycode in [KEY_UP, KEY_W]:
			selector.gamepad_button(JOY_BUTTON_DPAD_UP)
		elif event.physical_keycode in [KEY_DOWN, KEY_S]:
			selector.gamepad_button(JOY_BUTTON_DPAD_DOWN)
		elif event.physical_keycode == KEY_O:
			selector.toggle_options()
		elif event.physical_keycode == KEY_SPACE:
			selector.confirm_selection()
		elif event.physical_keycode == KEY_R:
			selector.select_character(randi_range(0,1))
		return
	match event.physical_keycode:
		KEY_TAB: open_selection()
		KEY_R: restart_match()
		KEY_P: toggle_pause()
		KEY_C: toggle_cpu()
		KEY_F1: toggle_references()
		KEY_F2: toggle_moves()
		KEY_F3:
			show_boxes = not show_boxes
			queue_redraw()
		KEY_F4: toggle_map()
		KEY_ESCAPE:
			if show_refs:
				toggle_references()
			else:
				toggle_pause()

func reset_match() -> void:
	if is_instance_valid(entrance):
		entrance.reset()
	if is_instance_valid(victory):
		victory.reset()
	special_projectiles.reset()
	for buffer in special_inputs:
		buffer.reset()
	p1.reset_at(Vector2(MAP_WIDTH*0.5-250.0, 560))
	p2.reset_at(Vector2(MAP_WIDTH*0.5+250.0, 560))
	p1.facing = 1.0
	p2.facing = -1.0
	street_props.reset()
	if night_map:
		stage.age = 0.0
		stage.courier_age = -1.0
	winner = ""
	paused = false
	pause_button.text = "PAUSAR · P"
	elapsed = 0.0
	combo = 0
	combo_time = 0.0
	combo_owner = -1
	hit_pause = 0.0
	pad_transition_delay = 0.0
	effects.clear()
	hit_message = "APROXIME-SE PARA TESTAR OS GOLPES"
	message_time = 0.0
	delayed_health = [ArenaFighter.MAX_HEALTH, ArenaFighter.MAX_HEALTH]
	damage_delay = [0.0, 0.0]
	cpu_clock = 0.0
	cpu_move = 0.0
	cpu_guard = false
	update_camera(0.0,true)
	sync_status_panel()
	queue_redraw()

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint() or choosing or paused or show_refs or show_moves:
		return
	if entrance.active and winner.is_empty():
		p1.advance(dt,0,false,false,false)
		p2.advance(dt,0,false,false,false)
		if night_map:
			street_props.age += dt
			stage.age = street_props.age
			stage.queue_redraw()
		entrance.advance(dt)
		if not entrance.active:
			pad_transition_delay = 0.18
		queue_redraw()
		return
	var previous_p1 := p1.position
	var previous_p2 := p2.position
	# O impacto continua a se abrir durante a pausa curta de acerto e termina após KO.
	HitEffects.advance(effects,dt)
	if not winner.is_empty():
		begin_victory()
		p1.advance(dt,0.0,false,false,false)
		p2.advance(dt,0.0,false,false,false)
		limit_fighter_distance(previous_p1,previous_p2)
		victory.advance(dt)
		queue_redraw()
		return
	if hit_pause > 0.0:
		hit_pause = maxf(0.0,hit_pause-dt)
		return
	if pad_transition_delay > 0.0:
		pad_transition_delay = maxf(0.0, pad_transition_delay - dt)
		return
	elapsed += dt
	combo_time = maxf(0.0, combo_time - dt)
	if combo_time <= 0.0:
		combo = 0
	message_time = maxf(0.0, message_time - dt)
	if p1.special_kind.is_empty() and p1.attack_time <= 0.0 and p1.stun <= 0.0:
		p1.facing = 1.0 if p1.position.x < p2.position.x else -1.0
	if p2.special_kind.is_empty() and p2.attack_time <= 0.0 and p2.stun <= 0.0:
		p2.facing = 1.0 if p2.position.x < p1.position.x else -1.0
	process_player(p1, "p1_", dt)
	if cpu:
		advance_cpu(dt)
	else:
		process_player(p2, "p2_", dt)
	special_projectiles.update(self,dt)
	street_props.update(dt)
	separate_fighters(previous_p1,previous_p2)
	limit_fighter_distance(previous_p1,previous_p2)
	# Resolve os dois impactos a partir do mesmo instante, permitindo trocas.
	var hit1 := p1.active_hit() and p2.can_receive_move(p1.move) and p1.hit_rect().intersects(p2.melee_target())
	var hit2 := p2.active_hit() and p1.can_receive_move(p2.move) and p2.hit_rect().intersects(p1.melee_target())
	if hit1:
		resolve_hit(p1, p2)
	if hit2:
		resolve_hit(p2, p1)
	if p1.health <= 0.0 or p2.health <= 0.0:
		if p1.health <= 0.0 and p2.health <= 0.0:
			winner = "EMPATE"
		else:
			winner = fighter_name(p2 if p1.health <= 0.0 else p1) + " VENCEU"
		begin_victory()
		# Finaliza a pose de queda mesmo com o combate congelado.
		p1.queue_redraw()
		p2.queue_redraw()
	sync_status_panel()
	queue_redraw()

func begin_victory() -> void:
	if winner.is_empty() or not is_instance_valid(victory) or victory.active:
		return
	entrance.reset()
	special_projectiles.reset()
	street_props.barrels.clear()
	p1.stop_barrel_pose()
	p2.stop_barrel_pose()
	street_props.delivery.clear()
	street_props.debris.clear()
	street_props.queue_redraw()
	if night_map:
		stage.courier_age = -1.0
	p1.stop_sword()
	p2.stop_sword()
	p1.enzo_form.stop()
	p2.enzo_form.stop()
	# Preservar o último impacto do nocaute; sua duração curta termina normalmente.
	combo = 0
	combo_time = 0.0
	message_time = 0.0
	if winner == "EMPATE":
		victory.begin(null,"EMPATE",Vector2(640,560))
		return
	var winning_actor: ArenaFighter = p2 if p1.health <= 0.0 else p1
	if winning_actor.identity in [2,3,4,5,6,7]:
		winning_actor.cancel_special()
		winning_actor.attack_time = 0.0
		winning_actor.crouch_time = 0.0
		winning_actor.crouch = false
		winning_actor.walking = false
	var name_text: String = CharacterSelect.CHARACTER_NAMES[winning_actor.identity]
	var rival: ArenaFighter = p1 if winning_actor == p2 else p2
	victory.begin(winning_actor,name_text,world_to_screen(winning_actor.position),world_to_screen(rival.position).x)

func demo_doug_victory() -> void:
	show_moves = false
	move_list.hide()
	start_match(1,0,false)
	p1.position.x = 1690
	p2.position.x = 1900
	if "--doug-victory-right" in OS.get_cmdline_user_args():
		p1.position.x = 1900
		p2.position.x = 1690
	update_camera(0.0,true)
	p2.receive_hit(500,1,false,200,-220,true)
	winner = "DOUG XBOX VENCEU"
	begin_victory()
	sync_status_panel()

func demo_victory() -> void:
	show_moves = false
	move_list.hide()
	start_match(0,1,false)
	p2.receive_hit(500,1,false,200,-220,true)
	winner = "DEGUSTADOR VENCEU"
	begin_victory()
	sync_status_panel()

func agent_hold(fighter: ArenaFighter, prefix: String, dt: float, axis: float, duck: bool) -> bool:
	if not fighter.skill_ready() or not fighter.grounded() or fighter.stun > 0 or fighter.attack_time > 0 or fighter.down_time > 0 or fighter.dizzy_time > 0 or not fighter.special_kind.is_empty():
		fighter.clear_hold()
		return false
	if fighter.held_punch.is_empty():
		if Input.is_action_just_pressed(prefix+"agent_key"):
			fighter.held_punch = "agent_key"
		elif Input.is_action_just_pressed(prefix+"agent_pad"):
			fighter.held_punch = "agent_pad"
		else:
			return false
	if not Input.is_action_pressed(prefix+fighter.held_punch):
		var button := "punch_heavy" if fighter.held_punch == "agent_key" else "punch_medium"
		fighter.clear_hold()
		fighter.request_attack(Moves.choose(button,axis*fighter.facing,duck,fighter.running,Input.is_action_pressed(prefix+"technique"),false))
		return true
	fighter.hold_age += dt
	if fighter.hold_age >= ArenaFighter.AgentSkills.HOLD:
		fighter.clear_hold()
		fighter.begin_special("sleep")
	return true

func process_player(fighter: ArenaFighter, prefix: String, dt: float) -> void:
	if fighter.sleep_age >= 0:
		fighter.advance(dt,0,false,false,false)
		return
	var axis := Input.get_axis(prefix + "left", prefix + "right")
	var duck := Input.is_action_pressed(prefix + "duck")
	var carrying: bool = not street_props.held(fighter).is_empty()
	var using_barrel := false
	if Input.is_action_just_pressed(prefix+"grab") and street_props.available(fighter) and (fighter.identity != 3 or carrying or not Input.is_action_just_pressed(prefix+"sword")):
		using_barrel = true
		street_props.interact(fighter)
	if carrying or using_barrel or not fighter.barrel_pose.is_empty():
		fighter.clear_hold()
		fighter.running = false
		fighter.advance(dt,axis*0.65,false,false,false)
		return
	var sword_pressed := fighter.identity == 1 and Input.is_action_just_pressed(prefix+"sword")
	var enzo_pressed := fighter.identity == 3 and Input.is_action_just_pressed(prefix+"sword")
	if enzo_pressed:
		if not fighter.enzo_form.toggle(fighter):
			hit_message = "TRANSFORMAÇÃO / PRECISA DE ENERGIA E ESTAR LIVRE"
			message_time = 1.2
	if sword_pressed:
		if not fighter.toggle_sword():
			hit_message = "ESPADA / PRECISA DE ENERGIA E ESTAR LIVRE"
			message_time = 1.2
	var buffer = special_inputs[0 if fighter == p1 else 1]
	var command: Dictionary = buffer.update(dt,duck,axis,fighter.identity == 1 and Input.is_action_just_pressed(prefix+"kick"),fighter.identity == 4)
	if fighter.identity == 4:
		if command.get("kind") == "hook":
			if not fighter.begin_special("hook"):
				hit_message = "GANCHO / PRECISA DE 35% DE BARRA E ESTAR LIVRE"
				message_time = 1.2
		elif agent_hold(fighter,prefix,dt,axis,duck):
			fighter.advance(dt,0,false,false,false)
			return
	var bomb_chord := fighter.identity == 0 and Input.is_action_pressed(prefix+"jump") and Input.is_action_pressed(prefix+"punch_medium")
	var bomb_pressed := bomb_chord and (Input.is_action_just_pressed(prefix+"jump") or Input.is_action_just_pressed(prefix+"punch_medium"))
	if bomb_pressed:
		command = {"kind":"bomb","direction":fighter.facing}
	var attempted: bool = not command.is_empty() and (fighter.identity in [0,2] or (fighter.identity == 1 and command["kind"] == "wall"))
	if attempted:
		if not fighter.begin_special("bread" if fighter.identity == 2 else command["kind"],command["direction"]):
			hit_message = "ESPECIAL / PRECISA DE 25% DE BARRA E ESTAR LIVRE"
			message_time = 1.2
	fighter.running = Input.is_action_pressed(prefix + "run")
	fighter.advance(dt, axis, Input.is_action_just_pressed(prefix + "jump") and not bomb_chord, Input.is_action_pressed(prefix + "guard"), duck)
	if enzo_pressed: return
	if fighter.identity == 3 and fighter.enzo_form.active:
		if Input.is_action_just_pressed(prefix+"punch"): fighter.enzo_form.begin_throw(fighter)
		if fighter.enzo_form.busy(): return
	if sword_pressed or attempted or bomb_chord or not fighter.special_kind.is_empty():
		return
	var buttons := {"punch":"punch_light", "punch_medium":"punch_medium", "punch_heavy":"punch_heavy", "kick":"kick_light", "kick_medium":"kick_medium", "kick_heavy":"kick_heavy", "grab":"grab"}
	for action in buttons:
		if fighter.identity == 3 and fighter.enzo_form.active and action == "punch": continue
		if Input.is_action_just_pressed(prefix + action):
			var id := Moves.choose(buttons[action], axis * fighter.facing, duck, fighter.running, Input.is_action_pressed(prefix + "technique"), not fighter.grounded())
			fighter.request_attack(id)

func advance_cpu(dt: float) -> void:
	if p2.sleep_age >= 0:
		p2.advance(dt,0,false,false,false)
		return
	cpu_clock -= dt
	var distance := absf(p1.position.x - p2.position.x)
	var gap := distance - p1.body_radius() - p2.body_radius()
	if p2.barrel_pose == "throw":
		p2.advance(dt,0,false,false,false)
		return
	if not street_props.held(p2).is_empty():
		if distance > 180.0:
			street_props.interact(p2)
		p2.advance(dt,0,false,false,false)
		return
	if cpu_clock <= 0.0:
		cpu_clock = randf_range(0.20, 0.42)
		cpu_guard = gap < 100.0 and p1.attack_time > 0.0 and randf() < 0.5
		cpu_move = p2.facing if gap > 8.0 else 0.0
		if p1.sleep_age >= 0:
			if gap <= 8.0: p2.begin_attack("punch_light")
			p2.advance(dt,cpu_move,false,false,false)
			return
		if p2.identity == 4 and gap > 50.0:
			if p2.skill_ready(): p2.begin_special("sleep")
			elif p2.skill_charge >= 35 and randf() < 0.35: p2.begin_special("hook")
		if distance > 300.0 and street_props.enabled:
			for barrel in street_props.barrels:
				if barrel.state == "ground" and absf(barrel.at.x-p2.position.x) < 240.0:
					cpu_move = signf(barrel.at.x-p2.position.x)
					break
		if distance > 230.0 and street_props.available(p2) and street_props.interact(p2):
			p2.advance(dt,0,false,false,false)
			return
		if p2.identity == 0 and distance > 260.0 and randf() < 0.35:
			p2.begin_special("gun",p2.facing)
		if p2.identity == 2 and distance < 340.0 and randf() < 0.35:
			p2.begin_special("bread",p2.facing)
		if p2.identity == 1 and not p2.sword_active and p2.skill_charge >= 15.0 and randf() < 0.25:
			p2.toggle_sword()
		if p2.identity == 3:
			if not p2.enzo_form.active and p2.skill_charge >= 10.0: p2.enzo_form.toggle(p2)
			elif p2.enzo_form.active and distance > 180.0 and distance < 950.0: p2.enzo_form.begin_throw(p2)
		if gap < 50.0 and not cpu_guard:
			var choices := ["punch_light", "punch_medium", "kick_light", "kick_medium", "punch_heavy", "sweep", "uppercut"]
			if gap < 10.0:
				choices.append("advance_grab")
			p2.begin_attack(choices[randi() % choices.size()])
	p2.advance(dt, cpu_move, false, cpu_guard, false)

func separate_fighters(previous_p1: Vector2 = Vector2.INF, previous_p2: Vector2 = Vector2.INF) -> void:
	var height1 := p1.hurt_rect().size.y
	var height2 := p2.hurt_rect().size.y
	var dy := p1.position.y - p2.position.y
	if dy >= height1 or dy <= -height2:
		return
	# Manter a ordem anterior até que um lutador passe inteiramente por cima.
	var tracked := previous_p1.is_finite() and previous_p2.is_finite()
	var old_dy := previous_p1.y - previous_p2.y if tracked else dy
	var dx := p2.position.x - p1.position.x
	if tracked and old_dy < height1 and old_dy > -height2 and previous_p1.x != previous_p2.x:
		dx = previous_p2.x - previous_p1.x
	var side := 1.0 if dx >= 0.0 else -1.0
	var minimum := p1.body_radius() + p2.body_radius()
	var overlap := minimum - (p2.position.x - p1.position.x) * side
	if overlap <= 0.0:
		return
	# Desfazer apenas o avanço de cada um, dividindo a correção se já nasceram juntos.
	var advance1 := maxf(0.0,(p1.position.x-previous_p1.x)*side) if tracked else 0.0
	var advance2 := maxf(0.0,(previous_p2.x-p2.position.x)*side) if tracked else 0.0
	var share := advance1/(advance1+advance2) if advance1+advance2 > 0.0 else 0.5
	var left := p1 if side > 0 else p2
	var right := p2 if side > 0 else p1
	var shift := overlap * (share if side > 0 else 1.0-share)
	left.position.x = clampf(left.position.x-shift,MAP_LEFT,MAP_RIGHT-minimum)
	right.position.x = left.position.x + minimum
	left.velocity.x = minf(left.velocity.x,0.0)
	right.velocity.x = maxf(right.velocity.x,0.0)

func limit_fighter_distance(previous_p1: Vector2 = Vector2.INF, previous_p2: Vector2 = Vector2.INF) -> void:
	var dx := p2.position.x-p1.position.x
	var excess := absf(dx)-MAX_FIGHTER_DISTANCE
	if excess <= 0.0:
		return
	var direction := 1.0 if dx >= 0.0 else -1.0
	var outward_p1 := maxf(0.0,(previous_p1.x-p1.position.x)*direction) if previous_p1.is_finite() else 0.0
	var outward_p2 := maxf(0.0,(p2.position.x-previous_p2.x)*direction) if previous_p2.is_finite() else 0.0
	var total := outward_p1+outward_p2
	# Limitar quem se afasta, sem arrastar o adversário que ficou parado.
	var share := outward_p1/total if total > 0.0 else 0.5
	p1.position.x += direction*excess*share
	p2.position.x -= direction*excess*(1.0-share)
	if share > 0.0 and p1.velocity.x*direction < 0.0:
		p1.velocity.x = 0.0
	if share < 1.0 and p2.velocity.x*direction > 0.0:
		p2.velocity.x = 0.0

func world_to_screen(at: Vector2) -> Vector2:
	return Vector2(640.0+(at.x-camera_center)*camera_zoom,560.0+(at.y-560.0)*camera_zoom)

func update_camera(_dt: float, _snap: bool = false) -> void:
	if not is_instance_valid(world):
		return
	camera_zoom = 0.76 if night_map else 1.0
	var half_view := 640.0/camera_zoom
	var midpoint := (p1.position.x+p2.position.x)*0.5
	camera_center = clampf(midpoint,half_view,MAP_WIDTH-half_view) if half_view < MAP_WIDTH*0.5 else MAP_WIDTH*0.5
	world.scale = Vector2.ONE*camera_zoom
	world.position = Vector2(640.0-camera_center*camera_zoom,560.0*(1.0-camera_zoom))
	if is_instance_valid(entrance):
		world.position.y += entrance.shake_y()
	stage.progress = clampf((midpoint-MAP_LEFT)/(MAP_RIGHT-MAP_LEFT),0.0,1.0)
	if night_map:
		stage.view_center = camera_center
		stage.view_zoom = camera_zoom
	stage.queue_redraw()

func resolve_hit(attacker: ArenaFighter, defender: ArenaFighter, special_definition: Dictionary = {}) -> bool:
	var definition: Dictionary = attacker.move if special_definition.is_empty() else special_definition
	var ability := bool(definition.get("special",false))
	if not ability:
		attacker.attack_connected = true
	if special_projectiles.block_walls.blocks_hit(attacker,defender,definition):
		hit_message = "MURO DE BLOCOS / GOLPE BARRADO"
		message_time = 0.7
		return true
	var blocked := defender.blocks_move(definition)
	var damage: float = definition["damage"]
	var sword_hit := not ability and attacker.identity == 1 and attacker.sword_active and attacker.sword_summon_time <= 0.0
	if sword_hit:
		damage *= ArenaFighter.SWORD_DAMAGE_MULTIPLIER
		ability = true
	var direction: float = definition.get("direction",attacker.attack_facing)
	var health_before := defender.health
	defender.receive_hit(damage, direction, blocked, definition["push"], definition["lift"], definition["down"], definition["type"])
	# Carregar só pelo dano real: defesa reduz ganho e excesso no nocaute não conta.
	if not ability:
		attacker.gain_skill_from_damage(health_before-defender.health)
	damage_delay[0 if defender == p1 else 1] = 0.4
	if not blocked:
		var owner := 0 if attacker == p1 else 1
		combo = combo + 1 if combo_time > 0.0 and combo_owner == owner else 1
		combo_owner = owner
		combo_time = 1.4
	hit_pause = 0.025 if blocked else (0.065 if damage >= 18.0 else 0.035)
	if not ability and Moves.FLUID_LIGHT_TIMING.has(definition.get("id","")):
		hit_pause = 0.018 if blocked else 0.025
	elif not ability and Moves.FLUID_AIR_TIMING.has(definition.get("id","")):
		hit_pause = 0.018 if blocked else (0.035 if damage >= 18.0 else 0.025)
	hit_message = "DEFESA / IMPACTO REDUZIDO" if blocked else ("%s / %d DANO" % [definition["name"].to_upper(), damage])
	if sword_hit and not blocked:
		hit_message = "ESPADA DE ENERGIA / %.1f DANO (+10%%)" % damage
	if blocked and defender.dizzy_time > 0.0:
		hit_message = "4 BLOQUEIOS / DEFESA QUEBRADA / TONTO POR 2s"
	message_time = 1.4
	var impact_y: float = defender.hurt_rect().get_center().y if ability else attacker.hit_rect().get_center().y
	if definition.has("impact_at"): impact_y = definition["impact_at"].y
	impact_y = clampf(impact_y,defender.hurt_rect().position.y+12.0,defender.hurt_rect().end.y-8.0)
	var impact_at := Vector2(defender.position.x-direction*35.0,impact_y)
	var style := "sword" if sword_hit else String(definition.get("impact_style","hit"))
	impact_serial += 1
	if effects.size() >= HitEffects.MAX_EFFECTS: effects.pop_front()
	effects.append(HitEffects.create(impact_at,direction,blocked,damage,style,impact_serial))
	return blocked

func text_at(value: String, at: Vector2, size: int = 14, color: Color = Color("606d65")) -> void:
	draw_string_outline(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(0.02,0.04,0.09,0.85))
	draw_string(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func centered(value: String, y: float, size: int, color: Color) -> void:
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	text_at(value, Vector2(640.0 - width / 2.0, y), size, color)

func _draw() -> void:
	if not is_instance_valid(p1):
		return
	var dark := Color("f2f7ff")
	var muted := Color("c2d5ec")
	var amber := Color("b98237")
	var green := Color("518e3e")
	if is_instance_valid(entrance) and is_instance_valid(world):
		entrance.draw_dust(self,world)
	# HUD compacto e transparente: o cenário ocupa toda a tela.
	text_at("RUA DA TORCIDA" if night_map else "ARENA URBANA", Vector2(32, 700), 15, dark)
	if night_map and stage.courier_age < 0.0 and not agent_entering():
		centered("BARRIS · P1: E  /  P2: N  /  XBOX: RS · PEGAR E ARREMESSAR", 213, 12, Color("ffd499"))
	if is_instance_valid(entrance) and entrance.active:
		if entrance.phase() == "fight":
			centered("LUTEM!",260,27,Color("ffe1a0"))
		else:
			centered("ENTRADA · "+entrance.title(),610,14,Color("ffe1a0"))
		centered("ENTER / A · PULAR ENTRADA",628,11,Color("cbd7e8"))
	# Visão geral da arena de 3.840 unidades e posição real dos lutadores.
	draw_line(Vector2(470,599),Vector2(810,599),Color("5b6472"),4.0,true)
	for item in [[p1,amber],[p2,green]]:
		var marker := 470.0+340.0*clampf(item[0].position.x/MAP_WIDTH,0.0,1.0)
		draw_circle(Vector2(marker,599),5.0,item[1])
	# Barras de vida e identificação.
	draw_hud(p1, Vector2(64, 34), "P1", CharacterSelect.CHARACTER_NAMES[p1.identity], "JOGADOR 1", amber, 0)
	draw_hud(p2, Vector2(800, 34), "CPU" if cpu else "P2", CharacterSelect.CHARACTER_NAMES[p2.identity], "ADVERSÁRIO" if cpu else "JOGADOR 2", green, 1)
	centered("VS", 59, 27, Color.WHITE)
	# Marcas de posição e controles sob cada lado.
	for item in [[p1, amber, "P1"], [p2, green, "CPU" if cpu else "P2"]]:
		var fighter: ArenaFighter = item[0]
		var at := Vector2(world_to_screen(fighter.position).x, 584)
		draw_circle(at + Vector2(-21, -4), 3, item[1])
		text_at(item[2], at + Vector2(-10, 0), 11, item[1])
	text_at("P1 · Analógico mover · A pular · X/Y/RB socos · B/LB/RT chutes" if gamepads.slots[0] >= 0 else "P1 · A/D mover · W pular · S agachar · F/T/Y socos · G/V/B chutes", Vector2(32, 650), 11, dark)
	text_at("P2 · Analógico mover · A pular · X/Y/RB socos · B/LB/RT chutes" if gamepads.slots[1] >= 0 and not cpu else "P2 · ←/→ mover · ↑ pular · ↓ agachar · J/U/I socos · K/O/; chutes", Vector2(800, 650), 11, dark)
	if message_time > 0.0:
		centered(hit_message, 628, 12, muted)
	if combo > 1 and combo_time > 0.0:
		centered("%d ACERTOS" % combo, 610, 22, amber if combo_owner == 0 else green)
	if is_instance_valid(world):
		special_projectiles.draw(self,world)
	if show_boxes:
		draw_set_transform(world.position,0.0,world.scale)
		for fighter in [p1, p2]:
			draw_rect(fighter.melee_target(), Color("66e8ab"), false, 1.5)
			draw_rect(fighter.hurt_rect(), Color(0.2, 0.6, 0.9, 0.18))
			draw_rect(fighter.hurt_rect(), Color("5696bd"), false, 1.0)
			if fighter.active_hit():
				draw_rect(fighter.hit_rect(), Color(0.95, 0.4, 0.1, 0.25))
		draw_set_transform(Vector2.ZERO)
	if is_instance_valid(world): HitEffects.draw(self,effects,world)

func draw_hud(fighter: ArenaFighter, at: Vector2, number: String, name_text: String, subtitle: String, color: Color, index: int) -> void:
	text_at(number, at, 12, color)
	text_at(name_text, at + Vector2(47, 0), 20, Color.WHITE)
	draw_rect(Rect2(at.x-2,at.y+13,420,34),Color("76b7ed"))
	draw_rect(Rect2(at.x,at.y+15,416,30),Color("102237"))
	draw_rect(Rect2(at.x,at.y+15,416*health_ratio(delayed_health[index]),30),Color("275180"))
	draw_rect(Rect2(at.x,at.y+15,416*health_ratio(fighter.health),30),Color("178eea"))
	draw_rect(Rect2(at.x,at.y+15,416*health_ratio(fighter.health),4),Color("65cbff"))
	for i in range(1, 10):
		draw_line(at+Vector2(i*41.6,15),at+Vector2(i*41.6,45),Color(0.02,0.08,0.15,0.22),1)
	text_at("VIDA  %d / %d" % [ceili(fighter.health),int(ArenaFighter.MAX_HEALTH)],at+Vector2(12,36),14,Color.WHITE)
	if fighter.health <= ArenaFighter.MAX_HEALTH*0.25 and fighter.health > 0.0:
		text_at("VIDA BAIXA",at+Vector2(330,36),10,Color("fff0b8"))
	if fighter.identity in [5,6,7]:
		if fighter.sleep_age >= 0:
			text_at("DORMINDO · DANO ACORDA",at+Vector2(0,70),11,Color.WHITE)
		return
	draw_skill_bar(fighter,at+Vector2(0,55))
	if fighter.identity == 4:
		text_at("↓ ↓ GANCHO 35%%   ·   SEGURE %s 0,7s  SONO 100%%" % ("Y" if index == 0 else "Y / I"),at+Vector2(0,90),10,Color("ffdc86"))
		return
	if fighter.identity == 0:
		text_at("A+Y BOMBA (2s) · ↓ DEPOIS →/← TIROS · 25%",at+Vector2(0,90),10,Color("dfd4ff"))
	elif fighter.identity == 2:
		text_at("↓ DEPOIS →/← · PANCADA DE FORNO · CUSTO 25%",at+Vector2(0,90),10,Color("ffd06a"))
	elif fighter.identity == 3:
		var form_key := "Z" if index == 0 else "VÍRGULA"
		var throw_key := "F" if index == 0 else "J"
		text_at("RS / %s · TRANSFORMAR · CONSUMO 2%%/s" % form_key,at+Vector2(0,90),10,Color("ffad42"))
		text_at("TRANSFORMADO: X / %s · LANÇAR ALMÔNDEGA" % throw_key,at+Vector2(0,104),10,Color("ffcf62"))
	else:
		var sword_key := "Z" if index == 0 else "VÍRGULA"
		text_at("RS / %s · ESPADA +10%% DANO · CONSUMO 10%%/s" % sword_key,at+Vector2(0,90),10,Color("b4f5ff"))
		text_at("↓ ↓ B · MURO DE BLOCOS 3s · CUSTO 25%",at+Vector2(0,104),10,Color("b4f5ff"))

func draw_skill_bar(fighter: ArenaFighter, at: Vector2) -> void:
	var ready := fighter.skill_ready()
	var fill := Color("f2b640") if ready else Color("9664ef")
	var edge := Color("ffe595") if ready else Color("b09ae2")
	if fighter.sword_active:
		fill = Color("3acfe8")
		edge = Color("a4f7ff")
	if fighter.identity == 3 and fighter.enzo_form.active:
		fill = Color("ffc438")
		edge = Color("fff2a2")
	if ready:
		edge = edge.lerp(Color.WHITE,0.25+0.25*sin(elapsed*5.0))
	draw_rect(Rect2(at-Vector2(2,2),Vector2(420,22)),edge)
	draw_rect(Rect2(at,Vector2(416,18)),Color("211c39"))
	var width := 416.0*clampf(fighter.skill_charge/ArenaFighter.MAX_SKILL_CHARGE,0.0,1.0)
	if width > 0.0:
		draw_rect(Rect2(at,Vector2(width,18)),fill)
		draw_rect(Rect2(at,Vector2(width,3)),fill.lightened(0.3))
	var marks := [145.6] if fighter.identity == 4 else [104,208,312]
	for x in marks:
		draw_line(at+Vector2(x,0),at+Vector2(x,18),Color(0.08,0.05,0.16,0.5),1.0)
	var caption := "HABILIDADE PRONTA  100%" if ready else (("ESPECIAL DISPONÍVEL  %d%%" if fighter.skill_charge >= ArenaFighter.SPECIAL_COST else "HABILIDADE  %d%%") % floori(fighter.skill_charge))
	if fighter.identity == 4:
		caption = ("SONO DISPONÍVEL  %d%%" if ready else ("GANCHO DISPONÍVEL  %d%%" if fighter.skill_charge >= 35 else "HABILIDADE  %d%%")) % floori(fighter.skill_charge)
		if fighter.hold_age > 0:
			caption = "CARREGANDO SONO  %d%%" % floori(100*fighter.hold_age/ArenaFighter.AgentSkills.HOLD)
	if fighter.identity == 3:
		caption = ("TRANSFORMANDO · %d%%" if fighter.enzo_form.transform_left > 0.0 else ("FORMA ATIVA · 2%%/s · %d%%" if fighter.enzo_form.active else "ENERGIA DA TRANSFORMAÇÃO · %d%%")) % floori(fighter.skill_charge)
	if fighter.identity == 1 and fighter.sword_active:
		caption = ("GERANDO ESPADA  %d%%" if fighter.sword_summon_time > 0.0 else "ESPADA ATIVA +10%%  /  %d%%") % floori(fighter.skill_charge)
	elif fighter.identity == 1 and fighter.skill_charge > 0.0:
		caption = "ESPADA DISPONÍVEL  %d%%" % floori(fighter.skill_charge)
	if fighter.sleep_age >= 0:
		caption = "DORMINDO · %d s · DANO ACORDA" % ceili(ArenaFighter.SLEEP_DURATION-fighter.sleep_age)
	text_at(caption,at+Vector2(10,13),11,Color.WHITE)

func health_ratio(value: float) -> float:
	return clampf(value/ArenaFighter.MAX_HEALTH,0.0,1.0)

func agent_entering() -> bool:
	return is_instance_valid(entrance) and entrance.active and (p1.identity == 4 or p2.identity == 4)

func _process(dt: float) -> void:
	if Engine.is_editor_hint():
		return
	sync_status_panel()
	map_button.visible = not choosing and not show_moves and not show_refs and not agent_entering()
	street_props.visible = not choosing
	if not choosing and not paused and not show_refs and not show_moves:
		update_camera(dt)
		update_health_bars(dt)
		queue_redraw()
	if "--capture" in OS.get_cmdline_user_args():
		capture_frames += 1
		capture_clock += dt
		if capture_frames >= 12 and capture_clock >= capture_after:
			set_process(false)
			await RenderingServer.frame_post_draw
			var capture := get_viewport().get_texture().get_image()
			var destination := "res://preview-fall.png" if "--fall-preview" in OS.get_cmdline_user_args() else ("res://preview-walk.png" if "--walk-preview" in OS.get_cmdline_user_args() else ("res://preview-moves.png" if show_moves else ("res://preview-selection.png" if choosing else "res://preview-arena.png")))
			if main_menu.visible:
				destination = "res://preview-menu.png"
			elif Array(OS.get_cmdline_user_args()).any(func(argument: String): return argument.begins_with("--doug-victory-stage=")):
				destination = "res://preview-victory-doug.png"
			elif Array(OS.get_cmdline_user_args()).any(func(argument: String): return argument.begins_with("--victory-stage=")):
				destination = "res://preview-victory.png"
			elif "--sword-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-sword.png"
			elif "--sword-summon-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-sword-summon.png"
			elif "--sword-attack-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-sword-attack.png"
			elif "--special-gun-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-special-gun.png"
			elif "--skill-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-skill.png"
			elif "--dizzy-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-dizzy.png"
			elif "--block-low-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-block-low.png"
			elif "--block-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-block.png"
			elif "--idle-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-idle.png"
			elif "--jump-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-jump.png"
			elif "--hurt-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-hurt.png"
			elif "--crouch-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-crouch.png"
			elif "--pause-preview" in OS.get_cmdline_user_args():
				destination = "res://preview-pause.png"
			capture.save_png(destination)
			get_tree().quit()
