extends SceneTree
var checks: int = 0
var failures: int = 0
var arena

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func pad(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	return event

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var ambient = arena.menu_ambient
	ambient.set_process(false)
	check(arena.main_menu.visible and not arena.selector.visible and arena.choosing,"Menu inicial aparece e congela combate")
	check(ambient.visible and ambient.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Ambientação visível não captura cliques")
	check(not arena.p1.visible and not arena.p2.visible,"Menu não deixa lutadores da arena visíveis")
	check(arena.main_menu.buttons[0].disabled,"História com cadeado fica desabilitada para mouse")
	check(arena.main_menu.row == 1,"Menu inicia na primeira opção disponível: Multiplayer")
	arena.main_menu.row = 0
	arena._input(pad(JOY_BUTTON_A))
	check(arena.main_menu.visible and not arena.selector.visible,"Controle não abre História bloqueada")
	var locked_key := InputEventKey.new()
	locked_key.physical_keycode = KEY_ENTER
	locked_key.pressed = true
	arena._input(locked_key)
	check(arena.main_menu.visible and not arena.selector.visible,"Enter não abre História bloqueada")
	arena.main_menu.buttons[0].pressed.emit()
	check(arena.main_menu.visible and not arena.selector.visible,"Callback do botão bloqueado não inicia modo anterior")
	arena.main_menu.row = 1
	ambient.age = 3.0
	var position_before: Vector2 = arena.p1.position
	var health_before: float = arena.p1.health
	ambient._process(0.5)
	check(arena.p1.position == position_before and arena.p1.health == health_before,"Movimento decorativo não afeta combate")
	ambient.age = 3.5
	arena._input(pad(JOY_BUTTON_DPAD_DOWN))
	check(arena.main_menu.row == 2,"Direcional navega até Personagens")
	arena._input(pad(JOY_BUTTON_DPAD_UP))
	arena._input(pad(JOY_BUTTON_A))
	check(not arena.main_menu.visible and arena.selector.visible and not arena.selector.cpu_mode,"Multiplayer abre seleção local")
	check(ambient.age == 3.5 and ambient.visible,"Trocar de tela mantém continuidade da ambientação")
	arena._input(pad(JOY_BUTTON_B))
	check(arena.main_menu.visible and not arena.selector.visible,"B na primeira linha retorna ao menu")
	arena.select_main_menu(0)
	check(arena.main_menu.visible and not arena.selector.visible,"História também bloqueada no roteamento da arena")
	arena.select_main_menu(2)
	arena.selector.set_choices(1,0,false)
	arena.selector.request_fight()
	check(not ambient.visible and not arena.main_menu.visible and not arena.selector.visible,"Iniciar luta oculta toda a ambientação dos menus")
	var age_before: float = ambient.age
	ambient._process(5.0)
	check(ambient.age == age_before,"Ambientação suspensa durante combate")
	arena.open_selection()
	check(ambient.visible and arena.selector.visible and ambient.age == age_before,"Reabrir seleção retoma a cidade sem reiniciar eventos")
	arena.open_main_menu()
	var key := InputEventKey.new()
	key.physical_keycode = KEY_UP
	key.pressed = true
	arena._input(key)
	check(arena.main_menu.row == 2,"Teclado pula História bloqueada e vai para Personagens")
	key.physical_keycode = KEY_ENTER
	arena._input(key)
	check(arena.selector.visible and not arena.main_menu.visible and arena.choosing,"Enter confirma menu e não pula diretamente para luta")
	arena.select_main_menu(2)
	check(arena.selector.p1_choice.get_selected_id() == 1 and arena.selector.p2_choice.get_selected_id() == 0,"Tela de personagens conserva escolhas atuais")
	arena.queue_free()
	await process_frame
	print("AMBIENTAÇÃO: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
