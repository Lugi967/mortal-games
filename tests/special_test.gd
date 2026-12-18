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

func setup(direction: float = 1.0) -> void:
	for prefix in ["p1_","p2_"]:
		for action in ["left","right","duck","guard","kick","kick_heavy","technique"]:
			Input.action_release(prefix+action)
	arena.start_match(0,1,false)
	arena.pad_transition_delay = 0.0
	arena.p1.position.x = 1500 if direction > 0 else 2200
	arena.p2.position.x = 2100 if direction > 0 else 1600
	arena.p1.facing = direction
	arena.p2.facing = -direction
	arena.p1.skill_charge = 100

func simulate(seconds: float) -> void:
	for step in range(ceili(seconds*120.0)):
		arena._physics_process(1.0/120.0)

func has_hook_label(node: Node, agent: bool = false) -> bool:
	if (node is Button or node is Label) and "gancho" in node.text.to_lower():
		return ("AGENTE 101" in node.text) == agent
	for child in node.get_children():
		if has_hook_label(child,agent):
			return true
	return false

func run() -> void:
	arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	setup()
	check(arena.p1.SpecialAnimation.GUN.get_image().get_pixel(4,4).a < 0.4,"Tiro mantém atlas transparente")
	for frame in range(8):
		var data: Dictionary = arena.p1.SpecialAnimation.frame_data("gun",frame)
		check(data["bounds"].size.y > 100,"Pose de tiro completa")
		check(data["scale"] == arena.p1.SpecialAnimation.frame_data("gun",0)["scale"],"Escala constante ao andar atirando")
	check(not arena.p1.begin_special("hook",1) and arena.p1.skill_charge == 100,"Habilidade removida não ativa nem consome barra")
	check(not has_hook_label(arena.move_list) and has_hook_label(arena.move_list,true),"Manual F2 oferece o gancho apenas para o Agente 101")
	arena.demo_move("special_hook")
	check(arena.p1.special_kind.is_empty() and arena.p1.skill_charge == 100,"Demonstração antiga não ativa habilidade removida")
	arena.p1.skill_charge = 24.99
	check(not arena.p1.begin_special("gun",1) and arena.p1.skill_charge == 24.99,"Sem 25 por cento não inicia nem gasta")
	arena.p2.skill_charge = 100
	check(not arena.p2.begin_special("gun",-1),"Tiro permanece exclusivo do Degustador")
	for direction in [-1.0,1.0]:
		setup(direction)
		var start_x: float = arena.p1.position.x
		check(arena.p1.begin_special("gun",direction),"Inicia tiro para cada lado")
		check(arena.p1.skill_charge == 75,"Rajada custa exatamente 25 por cento")
		check(not arena.p1.begin_special("gun",direction) and arena.p1.skill_charge == 75,"Botão segurado não cobra outra ativação")
		simulate(2.0)
		check(arena.p2.health == 440,"Três balas continuam causando vinte de dano cada")
		check(arena.p1.skill_charge == 75 and arena.p2.skill_charge == 0,"Habilidade não recarrega barra")
		check((arena.p1.position.x-start_x)*direction > 100,"Anda durante rajada")
		check(arena.p1.special_kind.is_empty(),"Rajada termina e devolve controle")
	setup()
	Input.action_press("p2_guard")
	arena.p1.begin_special("gun",1)
	simulate(2.0)
	check(is_equal_approx(arena.p2.health,492.8) and arena.p1.skill_charge == 75,"Defesa reduz balas sem gerar energia")
	setup()
	arena.p1.begin_special("gun",-1)
	simulate(2.0)
	check(arena.p2.health == 500 and arena.p1.skill_charge == 75,"Tiro errado não acerta e mantém custo")
	setup()
	arena.p1.begin_special("gun",1)
	arena.p1.receive_hit(8,-1,false)
	simulate(0.4)
	check(arena.p1.special_kind.is_empty() and arena.p2.health == 500,"Dano interrompe tiro antes do disparo")
	setup()
	arena.p1.begin_special("gun",1)
	simulate(0.2)
	var shot_before: Vector2 = arena.special_projectiles.shots[0]["at"]
	arena.paused = true
	arena._physics_process(0.5)
	check(arena.special_projectiles.shots[0]["at"] == shot_before,"Pausa congela balas")
	arena.paused = false
	arena.reset_match()
	check(arena.special_projectiles.shots.is_empty() and arena.p1.special_kind.is_empty(),"Revanche limpa projéteis")
	setup()
	Input.action_press("p1_duck")
	arena._physics_process(0.02)
	Input.action_release("p1_duck")
	Input.action_press("p1_right")
	arena._physics_process(0.02)
	check(arena.p1.special_kind == "gun" and arena.p1.skill_charge == 75,"Baixo e depois direita continua ativando tiro")
	setup()
	var buffer = arena.SpecialInput.new()
	buffer.update(0.02,true,0)
	check(buffer.update(0.02,false,-1).get("kind") == "gun","Baixo e esquerda também ativa")
	buffer.reset()
	check(buffer.update(0.02,true,1).is_empty(),"Comando exige sequência")
	check(buffer.update(0.6,false,-1).is_empty(),"Sequência expira")
	check(arena.SpecialProjectiles.segment_hits_rect(Vector2(0,0),Vector2(1000,0),Rect2(400,-20,10,40)),"Colisão varrida detecta bala rápida")
	check(not arena.SpecialProjectiles.segment_hits_rect(Vector2(0,100),Vector2(1000,100),Rect2(400,-20,10,40)),"Bala fora da altura não acerta")
	arena.demo_move("special_gun")
	check(arena.p1.special_kind == "gun" and arena.p1.skill_charge == 0,"Demonstração do tiro continua disponível")
	setup()
	arena.start_match(1,0,false)
	arena.p2.skill_charge = 50
	Input.action_press("p2_duck")
	arena._physics_process(0.02)
	Input.action_release("p2_duck")
	Input.action_press("p2_left")
	arena._physics_process(0.02)
	check(arena.p2.special_kind == "gun" and arena.p2.skill_charge == 25,"Degustador P2 também mantém tiro")
	Input.action_release("p2_left")
	setup()
	arena.gamepads.slots[0] = 2
	arena.gamepads.slots[1] = -1
	arena.gamepads.rebuild_bindings()
	for press in range(2):
		var up := InputEventJoypadButton.new()
		up.device = 2
		up.button_index = JOY_BUTTON_DPAD_UP
		up.pressed = true
		Input.parse_input_event(up)
		await process_frame
		arena._physics_process(0.02)
		up.pressed = false
		Input.parse_input_event(up)
		await process_frame
		arena._physics_process(0.02)
	var confirm := InputEventJoypadButton.new()
	confirm.device = 2
	confirm.button_index = JOY_BUTTON_B
	confirm.pressed = true
	Input.parse_input_event(confirm)
	await process_frame
	arena._physics_process(0.02)
	check(arena.p1.special_kind.is_empty() and arena.p1.skill_charge == 100,"Antigo comando Xbox não lança gancho nem gasta barra")
	confirm.pressed = false
	Input.parse_input_event(confirm)
	await process_frame
	arena.gamepads.slots[0] = -1
	arena.gamepads.rebuild_bindings()
	arena.queue_free()
	await process_frame
	print("ESPECIAIS: %d verificações, %d falhas" % [checks,failures])
	quit(0 if failures == 0 else 1)
