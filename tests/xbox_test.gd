extends SceneTree
var failures: int = 0
var checks: int = 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		push_error(label)

func button_event(device: int, button: JoyButton, pressed: bool = true) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = pressed
	return event

func axis_event(device: int, axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = axis
	event.axis_value = value
	return event

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	print("Controles físicos detectados pelo Godot neste teste: ", Input.get_connected_joypads())
	var scene: PackedScene = load("res://scenes/arena.tscn")
	var arena = scene.instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.open_selection()
	arena.gamepads.sync([0, 2])
	check(arena.gamepads.slots == [0, 2], "Dois controles recebem lados diferentes")
	check(InputMap.event_is_action(button_event(0,JOY_BUTTON_Y),"p1_agent_pad") and InputMap.event_is_action(button_event(2,JOY_BUTTON_Y),"p2_agent_pad"),"Y do Agente 101 em ambos os controles")
	for mapping in [[JOY_BUTTON_A, "jump"], [JOY_BUTTON_X, "punch"], [JOY_BUTTON_B, "kick"], [JOY_BUTTON_RIGHT_SHOULDER, "punch_heavy"], [JOY_BUTTON_DPAD_LEFT, "left"], [JOY_BUTTON_DPAD_RIGHT, "right"], [JOY_BUTTON_DPAD_DOWN, "duck"]]:
		check(InputMap.event_is_action(button_event(0, mapping[0]), "p1_" + mapping[1]), "Controle P1: " + mapping[1])
	check(not InputMap.event_is_action(button_event(2, JOY_BUTTON_X), "p1_punch"), "Controle P2 não aciona P1")
	check(InputMap.event_is_action(button_event(2, JOY_BUTTON_X), "p2_punch"), "Controle P2 tem seu próprio soco")
	check(InputMap.event_is_action(axis_event(0, JOY_AXIS_LEFT_X, -1.0), "p1_left"), "Analógico para esquerda")
	check(InputMap.event_is_action(axis_event(0, JOY_AXIS_LEFT_X, 1.0), "p1_right"), "Analógico para direita")
	check(InputMap.event_is_action(axis_event(0, JOY_AXIS_TRIGGER_LEFT, 1.0), "p1_guard"), "Gatilho LT defende")
	check(InputMap.event_is_action(axis_event(0, JOY_AXIS_TRIGGER_RIGHT, 1.0), "p1_kick_heavy"), "Gatilho RT dá chute pesado")
	for mapping in [[JOY_BUTTON_Y,"punch_medium"],[JOY_BUTTON_LEFT_SHOULDER,"kick_medium"],[JOY_BUTTON_DPAD_UP,"technique"],[JOY_BUTTON_LEFT_STICK,"run"],[JOY_BUTTON_RIGHT_STICK,"grab"]]:
		check(InputMap.event_is_action(button_event(0,mapping[0]),"p1_"+mapping[1]), "Novo comando Xbox: " + mapping[1])
	check(is_equal_approx(InputMap.action_get_deadzone("p1_right"), 0.24), "Zona morta evita movimento por desvio leve")
	var keyboard := InputEventKey.new()
	keyboard.physical_keycode = KEY_F
	check(InputMap.event_is_action(keyboard, "p1_punch"), "Teclado continua funcionando")
	arena.gamepads.sync([2])
	check(arena.gamepads.slots == [-1, 2], "Desconectar P1 não transfere P2 de lado")
	check(not InputMap.event_is_action(button_event(0, JOY_BUTTON_X), "p1_punch"), "Remove mapeamento do controle desconectado")
	arena.gamepads.sync([2, 5])
	check(arena.gamepads.slots == [5, 2], "Novo controle ocupa o lado livre")
	arena.gamepads.sync([0, 2])
	arena.selector.gamepad_row = 0
	arena._input(button_event(0, JOY_BUTTON_DPAD_RIGHT))
	check(arena.selector.p1_choice.get_selected_id() == 1, "Direcional escolhe Doug em P1")
	arena._input(button_event(0, JOY_BUTTON_DPAD_DOWN))
	arena._input(button_event(0, JOY_BUTTON_DPAD_LEFT))
	check(arena.selector.p2_choice.get_selected_id() == 0, "Direcional escolhe Degustador como rival")
	arena._input(button_event(0, JOY_BUTTON_DPAD_DOWN))
	arena._input(button_event(0, JOY_BUTTON_DPAD_RIGHT))
	check(not arena.selector.cpu_mode, "Controle alterna CPU e duelo local")
	arena._input(button_event(0, JOY_BUTTON_DPAD_DOWN))
	arena._input(button_event(0, JOY_BUTTON_A))
	check(not arena.choosing and arena.p1.identity == 1 and arena.p2.identity == 0, "Botão A inicia com as escolhas feitas no controle")
	check(arena.pad_transition_delay > 0.0, "Confirmar com A não provoca pulo ao entrar")
	arena.pad_transition_delay = 0.0
	Input.parse_input_event(button_event(0, JOY_BUTTON_A))
	await process_frame
	check(Input.is_action_pressed("p1_jump") and not Input.is_action_pressed("p2_jump"), "Evento real do Godot mapeia A apenas para P1")
	Input.parse_input_event(button_event(0, JOY_BUTTON_A, false))
	await process_frame
	check(not Input.is_action_pressed("p1_jump"), "Soltar A libera a ação")
	arena._input(button_event(0, JOY_BUTTON_START))
	check(arena.paused, "Menu pausa a luta")
	arena._input(button_event(0, JOY_BUTTON_START))
	check(not arena.paused, "Menu retoma a luta")
	arena.gamepads.slots[0] = 7
	arena.gamepads.slots[1] = -1
	arena.on_joy_connection_changed(7, false)
	check(arena.paused, "Desconectar controle ativo pausa a luta")
	arena._input(button_event(0, JOY_BUTTON_BACK))
	check(arena.choosing, "View volta à seleção de personagens")
	arena._input(button_event(0, JOY_BUTTON_START))
	check(not arena.choosing, "Menu também inicia pela tela de escolha")
	arena.winner = "DOUG XBOX VENCEU"
	arena._input(button_event(0, JOY_BUTTON_A))
	check(arena.winner.is_empty() and arena.p1.health == 500.0, "A inicia revanche após nocaute")
	print("XBOX: %d verificações, %d falhas" % [checks, failures])
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
