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

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: PackedScene = load("res://scenes/arena.tscn")
	var arena = scene.instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	check(arena.choosing and arena.main_menu.visible, "Jogo abre no menu com combate congelado")
	arena.open_selection()
	check(not arena.p1.visible and not arena.p2.visible, "Lutadores ocultos durante a seleção")
	var before: Vector2 = arena.p1.position
	Input.action_press("p1_right")
	arena._physics_process(0.2)
	Input.action_release("p1_right")
	check(arena.p1.position == before, "Escolha bloqueia movimento da arena")
	arena.selector.set_choices(1, 0, true)
	arena.selector.start_button.pressed.emit()
	arena.entrance.finish()
	check(not arena.choosing and not arena.selector.visible, "Botão começar entra na arena")
	check(arena.p1.identity == 1 and arena.p2.identity == 0, "Doug pode ser P1 e Degustador o adversário")
	check(arena.cpu and arena.p1.visible and arena.p2.visible, "Modo CPU ativado com modelos visíveis")
	check(arena.p1.health == 500.0 and arena.p2.health == 500.0, "Partida inicia com vida cheia")
	arena.cpu = false
	arena.p1.position.x = 500.0
	arena.p2.position.x = 630.0
	arena.p1.begin_attack("punch")
	for i in range(18):
		arena._physics_process(1.0 / 60.0)
	check(is_equal_approx(arena.p2.health, 492.0), "Vida cai quando o personagem escolhido toma soco")
	check(arena.delayed_health[1] == 500.0, "Rastro azul conserva o dano recém-recebido")
	arena.update_health_bars(0.2)
	check(arena.delayed_health[1] == 500.0, "Dano permanece destacado por um instante")
	arena.update_health_bars(1.0)
	check(arena.delayed_health[1] == 492.0, "Rastro azul alcança a vida atual")
	arena.reset_match()
	check(arena.p1.identity == 1 and arena.p2.identity == 0, "Revanche conserva os personagens escolhidos")
	check(arena.delayed_health == [500.0, 500.0], "Revanche restaura barras de vida")
	arena.p1.position.x = 500.0
	arena.p2.position.x = 630.0
	arena.p2.health = 1.0
	arena.p1.begin_attack("punch")
	for i in range(18):
		arena._physics_process(1.0 / 60.0)
	check(arena.winner == "DOUG XBOX VENCEU", "Vitória usa a identidade selecionada em P1")
	check(arena.p2.health == 0.0, "Vida nunca fica negativa no nocaute")
	arena.open_selection()
	check(arena.choosing and arena.selector.p1_choice.get_selected_id() == 1, "Trocar personagens reabre com a escolha atual")
	arena.selector.set_choices(0, 0, false)
	arena.selector.start_button.pressed.emit()
	check(arena.p1.identity == 0 and arena.p2.identity == 0 and not arena.cpu, "Duelo local permite dois personagens iguais")
	check(arena.winner.is_empty() and arena.p1.health == 500.0, "Nova seleção limpa nocaute e vida anterior")
	arena.open_selection()
	check(not arena.selector.cpu_mode, "Reabrir imediatamente conserva o modo local")
	arena.queue_free()
	await process_frame
	print("PARTIDA: %d verificações, %d falhas" % [checks, failures])
	quit(0 if failures == 0 else 1)
