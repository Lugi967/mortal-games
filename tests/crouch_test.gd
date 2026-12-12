extends SceneTree
var checks: int = 0
var failures: int = 0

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
	var packed: PackedScene = load("res://scenes/fighter.tscn")
	var fighter: ArenaFighter = packed.instantiate()
	root.add_child(fighter)
	for identity in range(2):
		fighter.identity = identity
		fighter.reset_at(Vector2(400,560))
		check(fighter.illustrated_pose() == "idle", "Começa em pé: %d" % identity)
		for frame in range(12):
			fighter.advance(1.0/24.0,0,false,false,true)
			check(fighter.crouch_frame() == frame/2, "Desenho em duplas %d: %d" % [frame,identity])
		check(fighter.illustrated_pose() == "crouch" and fighter.crouch_frame() == 5, "Desce até a pose pronta: %d" % identity)
		check(is_equal_approx(fighter.hurt_rect().size.y,190.0), "Área de acerto acompanha agachamento: %d" % identity)
		var at := fighter.position
		fighter.advance(1.0,1.0,false,false,true)
		check(fighter.position == at and fighter.crouch_frame() == 5, "Segurar baixo mantém posição e último quadro: %d" % identity)
		fighter.advance(0.05,0,false,true,true)
		check(fighter.guard and fighter.crouch and fighter.illustrated_pose() == "block", "Defesa agachada usa animação de bloqueio: %d" % identity)
		fighter.advance(0.01,0,false,false,true)
		check(fighter.begin_attack("crouch_punch"), "Soco agachado continua disponível: %d" % identity)
		fighter.advance(0.15,0,false,false,true)
		check(fighter.illustrated_pose() == "low_punch", "Golpe baixo tem prioridade visual: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		fighter.advance(0.5,0,false,false,true)
		var observed := {}
		for frame in range(12):
			fighter.advance(1.0/24.0,0,false,false,false)
			observed[fighter.crouch_frame()] = true
		check(observed.size() == 6 and fighter.illustrated_pose() == "idle", "Soltar baixo reverte a sequência e levanta: %d" % identity)
		fighter.advance(0.25,0,false,false,true)
		check(fighter.hurt_rect().size.y < 265.0 and fighter.hurt_rect().size.y > 190.0, "Transição ajusta colisão gradualmente: %d" % identity)
		fighter.advance(0.01,1.0,false,false,false)
		check(fighter.is_walk_animating(), "Andar cancela subida sem prender movimento: %d" % identity)
		fighter.advance(0.01,0,true,false,false)
		check(fighter.crouch_time == 0.0 and fighter.illustrated_pose() != "crouch", "Pulo interrompe agachamento: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		fighter.advance(0.5,0,false,false,true)
		fighter.receive_hit(18,1,false,1050,-300,true)
		check(fighter.crouch_time == 0.0 and fighter.falling and fighter.illustrated_pose() == "hurt", "Derrubada interrompe agachamento com reação de dor: %d" % identity)
		fighter.reset_at(Vector2(400,560))
		check(fighter.crouch_time == 0.0, "Revanche limpa a animação: %d" % identity)
		var scale_value: float = fighter.CrouchAnimation.frame_data(identity,0)["scale"]
		for frame in range(6):
			var data: Dictionary = fighter.CrouchAnimation.frame_data(identity,frame)
			check(data["scale"] == scale_value and is_equal_approx(data["pivot"].y,data["bounds"].end.y-2), "Escala e pés fixos no quadro %d: %d" % [frame,identity])
	var scene: PackedScene = load("res://scenes/arena.tscn")
	var arena = scene.instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	arena.start_match(0,1,false)
	arena.gamepads.sync([0,2])
	var axis := InputEventJoypadMotion.new()
	axis.device = 0
	axis.axis = JOY_AXIS_LEFT_Y
	axis.axis_value = 0.85
	Input.parse_input_event(axis)
	await process_frame
	for frame in range(36):
		arena._physics_process(1.0/60.0)
	check(arena.p1.crouch_frame() == 5 and arena.p1.illustrated_pose() == "crouch", "Puxar analógico para baixo agacha P1 no jogo")
	check(not arena.p2.crouch, "Controle P1 não abaixa P2")
	axis.axis_value = 0.0
	Input.parse_input_event(axis)
	await process_frame
	for frame in range(36):
		arena._physics_process(1.0/60.0)
	check(arena.p1.illustrated_pose() == "idle", "Soltar analógico faz P1 levantar")
	var pad := InputEventJoypadButton.new()
	pad.device = 2
	pad.button_index = JOY_BUTTON_DPAD_DOWN
	pad.pressed = true
	Input.parse_input_event(pad)
	await process_frame
	for frame in range(36):
		arena._physics_process(1.0/60.0)
	check(arena.p2.crouch_frame() == 5 and arena.p2.illustrated_pose() == "crouch", "Direcional para baixo agacha P2")
	pad.pressed = false
	Input.parse_input_event(pad)
	await process_frame
	arena.toggle_pause()
	check(arena.status_panel.visible and arena.status_title.text == "PAUSADO", "Pausa mostra painel legível")
	check(arena.status_panel.get_parent() == arena.status_layer and arena.status_layer.layer > 0, "Painel de pausa fica em camada acima dos personagens")
	var before: float = arena.p2.crouch_time
	arena._physics_process(0.25)
	check(arena.p2.crouch_time == before, "Pausa congela animação de agachamento")
	arena.toggle_pause()
	check(not arena.status_panel.visible, "Retomar oculta painel de pausa")
	print("AGACHAMENTO: %d verificações, %d falhas" % [checks,failures])
	fighter.queue_free()
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
